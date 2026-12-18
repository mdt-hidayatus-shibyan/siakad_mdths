<?php

namespace App\Http\Controllers\Ujian;

use App\Http\Controllers\Controller;
use App\Models\Arsip\ArsipDokumen;
use App\Models\Kepengurusan\Pengurus;
use App\Models\Murid;
use App\Models\PelanggaranMurid;
use App\Models\PresensiMurid;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\Ujian\NilaiUjian;
use App\Models\Ujian\PengecualianUjian;
use App\Models\Ujian\RiwayatKenaikan;
use App\Models\Ujian\Ujian;
use App\Models\Ustadz;
use App\Repositories\MuridRuanganRepository;
use App\Services\ArsipService;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class RaporController extends Controller
{
    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function index(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()->id;

        $daftarRuangan = Ruangan::where('tahun_pelajaran_id', $tahunPelajaranId)->berdasarkanHakAkses()->orderBy('id', 'asc')->get();

        $ruanganTerpilih = null;
        $ujianTerpilih = null;
        $daftarUjian = collect();
        $murids = collect();

        // Variabel tambahan untuk dikirim ke view
        $arsipRapor = collect();
        $riwayatKenaikans = collect();
        $pengecualianMurids = collect();
        $nilaiCountMap = [];
        $isAkhirTahun = false;

        if ($request->ruangan_id) {
            $ruanganTerpilih = Ruangan::with('level')->find($request->ruangan_id);
            if ($ruanganTerpilih) {
                $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($ruanganTerpilih->id, $tahunPelajaranId, ['waliMurid']);
                $ruanganTerpilih->setRelation('murids', $murids);

                $levelNama = $ruanganTerpilih->level->nama_level ?? '';

                // Filter Ujian Berdasarkan Kelas & Sasaran Tingkat
                $isKelasAkhir = in_array($levelNama, ['3 TPQ', '6 IBT', '3 TSA']);
                $queryUjian = Ujian::where('tahun_pelajaran_id', $tahunPelajaranId)
                    ->where('tipe_ujian', '!=', 'IMNI');

                if ($isKelasAkhir) {
                    $queryUjian->where('tipe_ujian', 'IMDA 1');
                } else {
                    $queryUjian->whereIn('tipe_ujian', ['IMDA 1', 'IMDA 2']);
                }

                $tingkatId = $ruanganTerpilih->level->tingkat_id ?? null;
                if ($tingkatId) {
                    $queryUjian->where(function ($q) use ($tingkatId) {
                        $q->whereNull('tingkat_id')
                          ->orWhere('tingkat_id', $tingkatId);
                    });
                }

                $daftarUjian = $queryUjian->get();
                $selectedUjianId = $request->filled('ujian_id') && $daftarUjian->contains('id', (int) $request->ujian_id)
                    ? (int) $request->ujian_id
                    : Ujian::defaultSelectedId($daftarUjian);

                if ($selectedUjianId) {
                    $ujianTerpilih = $daftarUjian->firstWhere('id', $selectedUjianId) ?? Ujian::find($selectedUjianId);

                    // Ekstrak semua ID murid untuk query massal
                    $muridIds = $murids->pluck('id')->toArray();

                    // 1. Ambil data Arsip secara massal lalu kelompokkan berdasarkan referensi_id (ID Murid)
                    $arsipRapor = ArsipDokumen::where('tipe_dokumen', 'rapor_murid')
                        ->where('referensi_tipe', Murid::class)
                        ->whereIn('referensi_id', $muridIds)
                        ->whereJsonContains('snapshot_data->nama_ujian', $ujianTerpilih->nama_ujian)
                        ->get()
                        ->keyBy('referensi_id');

                    // 2. Cek apakah ini ujian akhir tahun MENGGUNAKAN tipe_ujian
                    $isAkhirTahun = in_array($ujianTerpilih->tipe_ujian, ['IMDA 2', 'IMDA 3']);

                    // 3. Jika ini ujian akhir tahun, tarik data Riwayat Kenaikan secara massal
                    if ($isAkhirTahun) {
                        $riwayatKenaikans = RiwayatKenaikan::whereIn('murid_id', $muridIds)
                            ->where('tahun_pelajaran_id', $tahunPelajaranId)
                            ->get()
                            ->keyBy('murid_id');
                    }

                    // 4. Tarik data Murid yang Ditandai Tidak Mengikuti Ujian
                    $pengecualianMurids = PengecualianUjian::where('ujian_id', $ujianTerpilih->id)
                        ->whereIn('murid_id', $muridIds)
                        ->get()
                        ->keyBy('murid_id');

                    // 5. Tarik Jumlah Nilai Terpublikasi per Murid
                    $nilaiCountMap = NilaiUjian::where('ujian_id', $ujianTerpilih->id)
                        ->whereIn('murid_id', $muridIds)
                        ->where('is_published', true)
                        ->selectRaw('murid_id, count(*) as total')
                        ->groupBy('murid_id')
                        ->pluck('total', 'murid_id')
                        ->toArray();
                }
            }
        }

        return view('rapor.index', compact(
            'daftarTahun',
            'tahunPelajaranId',
            'daftarRuangan',
            'daftarUjian',
            'ruanganTerpilih',
            'ujianTerpilih',
            'murids',
            'arsipRapor',
            'riwayatKenaikans',
            'pengecualianMurids',
            'nilaiCountMap',
            'isAkhirTahun'
        ));
    }

    // FITUR: MENGESAHKAN DAN MEMBEKUKAN RAPOR (E-DOCUMENT)
    public function arsipkanRapor($murid_id, $ujian_id, ArsipService $arsipService)
    {
        try {
            // Kita serahkan seluruh beban pekerjaan ke ArsipService!
            $pesanSukses = $arsipService->prosesPengarsipan($murid_id, $ujian_id);

            return back()->with('success', $pesanSukses);
        } catch (\Exception $e) {
            return back()->with('error', 'Terjadi kesalahan sistem: ' . $e->getMessage());
        }
    }

    public function arsipkanBulk(Request $request, ArsipService $arsipService)
    {
        $request->validate([
            'ujian_id' => 'required',
            'selected_murid' => 'required|array|min:1',
        ]);

        try {
            $berhasil = 0;
            $dilewati = 0;

            // Looping dan sahkan rapor murid yang dicentang satu per satu
            foreach ($request->selected_murid as $murid_id) {
                try {
                    $arsipService->prosesPengarsipan($murid_id, $request->ujian_id);
                    $berhasil++;
                } catch (\Exception $e) {
                    $dilewati++;
                }
            }

            $pesan = "Berhasil mengesahkan $berhasil dokumen rapor murid secara permanen!";
            if ($dilewati > 0) {
                $pesan .= " ($dilewati murid dilewati karena belum memiliki nilai rilis / tidak mengikuti ujian).";
            }

            return back()->with('success', $pesan);
        } catch (\Exception $e) {
            return back()->with('error', 'Terjadi kesalahan sistem: ' . $e->getMessage());
        }
    }

    public function cetakArsip($id)
    {
        // Cari arsip berdasarkan UUID
        $arsip = ArsipDokumen::findOrFail($id);

        // Pastikan ini adalah dokumen rapor
        if ($arsip->tipe_dokumen === 'rapor_murid') {
            $data = $arsip->snapshot_data;
            return view('cetak-baru.cetak_rapor_arsip', compact('arsip', 'data'));
        }

        return abort(404, 'Jenis dokumen tidak didukung.');
    }

    public function downloadArsip($id)
    {
        $arsip = ArsipDokumen::findOrFail($id);

        if ($arsip->tipe_dokumen === 'rapor_murid') {
            $data = $arsip->snapshot_data;

            // Render view khusus arsip ke dalam format PDF ukuran A4
            $pdf = Pdf::loadView('cetak-baru.cetak_rapor_arsip', compact('arsip', 'data'))
                ->setPaper('a4', 'portrait');

            // Format nama file unduhan (Contoh: Rapor-Fathur-Rosi.pdf)
            $namaFile = 'Rapor-' . Str::slug($data['nama_murid']) . '-' . Str::slug($data['nama_ujian']) . '.pdf';

            // Mengunduh file PDF langsung ke komputer
            return $pdf->download($namaFile);
        }

        return abort(404, 'Dokumen tidak ditemukan.');
    }
}
