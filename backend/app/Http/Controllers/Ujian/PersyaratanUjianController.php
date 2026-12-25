<?php

namespace App\Http\Controllers\Ujian;

use App\Http\Controllers\Controller;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\Ujian\DispensasiUjian;
use App\Models\Ujian\JadwalUjian;
use App\Models\Ujian\PengecualianUjian;
use App\Models\Ujian\Ujian;
use App\Repositories\MuridRuanganRepository;
use App\Services\NilaiUjianService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class PersyaratanUjianController extends Controller
{
    protected $muridRuanganRepo;
    protected $nilaiUjianService;

    public function __construct(MuridRuanganRepository $muridRuanganRepo, NilaiUjianService $nilaiUjianService)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
        $this->nilaiUjianService = $nilaiUjianService;
    }

    public function index(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()->id;

        $daftarRuangan = Ruangan::where('tahun_pelajaran_id', $tahunPelajaranId)->berdasarkanHakAkses()->orderBy('id', 'asc')->get();

        $ruanganTerpilih = null;
        $daftarUjian = collect();
        $muridsWithStatus = collect();

        // WAJIB dideklarasikan di awal agar tidak error saat view di-load pertama kali
        $jadwals = collect();

        if ($request->ruangan_id) {
            $ruanganTerpilih = Ruangan::with('level')->find($request->ruangan_id);
            if ($ruanganTerpilih) {
                $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($ruanganTerpilih->id, $tahunPelajaranId, ['waliMurid']);
                $ruanganTerpilih->setRelation('murids', $murids);
                $levelNama = $ruanganTerpilih->level->nama_level ?? '';

                // FILTER UJIAN BERDASARKAN KELAS & SASARAN TINGKAT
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

                // JIKA AGENDA UJIAN TERPILIH
                if ($selectedUjianId) {
                    $ujian = $daftarUjian->firstWhere('id', $selectedUjianId) ?? Ujian::find($selectedUjianId);

                    // Mengambil jadwal
                    $jadwals = JadwalUjian::with('mataPelajaran')
                        ->where('ujian_id', $ujian->id)
                        ->where('level_id', $ruanganTerpilih->level_id)
                        ->orderBy('tanggal_ujian', 'asc')
                        ->get();

                    // Evaluasi Syarat Admin & Pengecualian melalui NilaiUjianService
                    $muridsWithStatus = $this->nilaiUjianService->evaluasiSyaratAdmin($ujian, $ruanganTerpilih, $ruanganTerpilih->murids);
                }
            }
        }

        $selectedUjianId = $selectedUjianId ?? null;

        return view('persyaratan-ujian.index', compact(
            'daftarTahun',
            'tahunPelajaranId',
            'daftarRuangan',
            'ruanganTerpilih',
            'daftarUjian',
            'selectedUjianId',
            'jadwals',
            'muridsWithStatus',
        ));
    }

    /**
     * Halaman Khusus Admin & Staff: Daftar Murid yang Belum Terpenuhi Syarat Ujian
     * Dilengkapi fitur pilih (select) untuk dispensasi masal oleh Administrator.
     */
    public function belumTerpenuhi(Request $request)
    {
        $user = Auth::user();
        if (!$user || !$user->hasAnyRole(['administrator', 'staff'])) {
            abort(403, 'Halaman ini hanya dapat diakses oleh Administrator atau Staff.');
        }

        $isAdmin = $user->hasRole('administrator');

        $daftarTahun = TahunPelajaran::orderBy('id', 'desc')->get();
        $tahunPelajaranId = $request->filled('tahun_id')
            ? (int) $request->tahun_id
            : (TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()?->id);

        // Daftar ujian non-IMNI untuk tahun pelajaran terpilih
        $queryUjian = Ujian::with('semester_relasi')
            ->where('tahun_pelajaran_id', $tahunPelajaranId)
            ->where('tipe_ujian', '!=', 'IMNI');

        if ($user->hasRole('staff') && $user->tingkat_id) {
            $queryUjian->where(function ($q) use ($user) {
                $q->whereNull('tingkat_id')
                    ->orWhere('tingkat_id', $user->tingkat_id);
            });
        }

        $daftarUjian = $queryUjian->orderBy('id', 'asc')->get();

        $selectedUjianId = $request->filled('ujian_id') && $daftarUjian->contains('id', (int) $request->ujian_id)
            ? (int) $request->ujian_id
            : Ujian::defaultSelectedId($daftarUjian, true);

        $ujianTerpilih = $selectedUjianId
            ? ($daftarUjian->firstWhere('id', $selectedUjianId) ?? Ujian::with('semester_relasi')->find($selectedUjianId))
            : null;

        // Ambil seluruh ruangan yang dapat diakses admin/staff lalu saring sesuai sasaran ujian
        $daftarRuangan = Ruangan::with('level')
            ->where('tahun_pelajaran_id', $tahunPelajaranId)
            ->berdasarkanHakAkses()
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get();

        if ($ujianTerpilih) {
            if ($ujianTerpilih->tingkat_id) {
                $daftarRuangan = $daftarRuangan->filter(
                    fn($r) => $r->level && (int) $r->level->tingkat_id === (int) $ujianTerpilih->tingkat_id
                );
            }
            if (in_array($ujianTerpilih->tipe_ujian, ['IMDA 2', 'IMDA 3'])) {
                $daftarRuangan = $daftarRuangan->reject(
                    fn($r) => Ujian::isKelasAkhir($r->level->nama_level ?? '')
                );
            }
            $daftarRuangan = $daftarRuangan->values();
        }

        $selectedRuanganId = $request->filled('ruangan_id') && $daftarRuangan->contains('id', (int) $request->ruangan_id)
            ? (int) $request->ruangan_id
            : null;

        $ruanganUntukDicek = $selectedRuanganId
            ? $daftarRuangan->where('id', $selectedRuanganId)->values()
            : $daftarRuangan;

        $muridBelumTerpenuhi = collect();
        $ruanganTerdampakIds = [];

        if ($ujianTerpilih) {
            foreach ($ruanganUntukDicek as $ruangan) {
                $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun(
                    $ruangan->id,
                    $tahunPelajaranId,
                    ['waliMurid.kampung']
                );

                if ($murids->isEmpty()) {
                    continue;
                }

                $evaluated = $this->nilaiUjianService->evaluasiSyaratAdmin($ujianTerpilih, $ruangan, $murids);

                foreach ($evaluated as $m) {
                    if (($m->is_locked ?? false) && !($m->tidak_ikut_ujian ?? false)) {
                        $m->ruangan_id_aktif = $ruangan->id;
                        $m->nama_ruangan_aktif = $ruangan->nama_ruangan;
                        $m->nama_level_aktif = $ruangan->level->nama_level ?? '-';
                        $muridBelumTerpenuhi->push($m);
                        $ruanganTerdampakIds[$ruangan->id] = true;
                    }
                }
            }
        }

        $totalBelumTerpenuhi = $muridBelumTerpenuhi->count();
        $totalRuanganTerdampak = count($ruanganTerdampakIds);
        $totalTunggakanSpp = (int) $muridBelumTerpenuhi->sum(fn($m) => (int) ($m->tunggakan_spp_nominal ?? 0));
        $totalTunggakanImda = (int) $muridBelumTerpenuhi->sum(fn($m) => (int) ($m->tunggakan_imda_nominal ?? 0));
        $totalTunggakanGabungan = $totalTunggakanSpp + $totalTunggakanImda;

        return view('persyaratan-ujian.belum-terpenuhi', compact(
            'isAdmin',
            'daftarTahun',
            'tahunPelajaranId',
            'daftarUjian',
            'selectedUjianId',
            'ujianTerpilih',
            'daftarRuangan',
            'selectedRuanganId',
            'muridBelumTerpenuhi',
            'totalBelumTerpenuhi',
            'totalRuanganTerdampak',
            'totalTunggakanSpp',
            'totalTunggakanImda',
            'totalTunggakanGabungan',
        ));
    }

    /**
     * Beri dispensasi administrasi keuangan murid
     */
    public function beriDispensasi(Request $request)
    {
        $request->validate([
            'ujian_id' => 'required',
            'murid_id' => 'required',
            'alasan_izin' => 'required|string|max:200'
        ]);

        DispensasiUjian::firstOrCreate(
            [
                'ujian_id' => $request->ujian_id,
                'murid_id' => $request->murid_id,
            ],
            [
                'alasan_izin' => $request->alasan_izin ?: 'Izin Orang Tua Keadaan Tidak Mampu',
                'diizinkan_oleh' => Auth::id()
            ]
        );

        // Jika murid sebelumnya berstatus tidak ikut ujian, batalkan pengecualian
        PengecualianUjian::where('ujian_id', $request->ujian_id)
            ->where('murid_id', $request->murid_id)
            ->delete();

        return redirect()->back()->with('success', 'Akses input nilai murid berhasil dibuka via kebijakan dispensasi administrator!');
    }

    /**
     * Beri dispensasi administrasi ujian secara masal (khusus Administrator)
     */
    public function beriDispensasiMasal(Request $request)
    {
        $user = Auth::user();
        if (!$user || !$user->hasRole('administrator')) {
            abort(403, 'Hanya Administrator yang dapat memberikan dispensasi masal.');
        }

        $validated = $request->validate([
            'ujian_id'    => 'required|exists:ujians,id',
            'murid_ids'   => 'required|array|min:1',
            'murid_ids.*' => 'required|integer|exists:murids,id',
            'alasan_izin' => 'required|string|max:200',
        ], [
            'ujian_id.required'    => 'Agenda ujian wajib dipilih.',
            'murid_ids.required'   => 'Pilih minimal satu murid untuk diberikan dispensasi masal.',
            'murid_ids.min'        => 'Pilih minimal satu murid untuk diberikan dispensasi masal.',
            'alasan_izin.required' => 'Alasan dispensasi masal wajib diisi.',
        ]);

        $ujianId = (int) $validated['ujian_id'];
        $muridIds = array_values(array_unique(array_map('intval', $validated['murid_ids'])));
        $alasan = trim($validated['alasan_izin']);
        $adminId = Auth::id();

        DB::transaction(function () use ($ujianId, $muridIds, $alasan, $adminId) {
            foreach ($muridIds as $muridId) {
                DispensasiUjian::updateOrCreate(
                    [
                        'ujian_id' => $ujianId,
                        'murid_id' => $muridId,
                    ],
                    [
                        'alasan_izin'    => $alasan,
                        'diizinkan_oleh' => $adminId,
                    ]
                );
            }

            PengecualianUjian::where('ujian_id', $ujianId)
                ->whereIn('murid_id', $muridIds)
                ->delete();
        });

        $ujian = Ujian::find($ujianId);
        $namaUjian = $ujian ? $ujian->nama_ujian : 'ujian terpilih';
        $jumlah = count($muridIds);

        return redirect()->back()->with(
            'success',
            "Berhasil memberikan dispensasi masal kepada {$jumlah} murid untuk {$namaUjian}."
        );
    }

    /**
     * Tandai murid tidak mengikuti agenda ujian ini
     */
    public function tandaiTidakIkut(Request $request)
    {
        $request->validate([
            'ujian_id' => 'required',
            'murid_id' => 'required',
            'alasan'   => 'nullable|string|max:200'
        ]);

        PengecualianUjian::updateOrCreate(
            [
                'ujian_id' => $request->ujian_id,
                'murid_id' => $request->murid_id,
            ],
            [
                'alasan'        => $request->alasan ?: 'Tidak Mengikuti Ujian',
                'ditandai_oleh' => Auth::id()
            ]
        );

        return redirect()->back()->with('success', 'Status murid berhasil ditandai sebagai TIDAK MENGIKUTI UJIAN pada agenda ini.');
    }

    /**
     * Batalkan status tidak mengikuti ujian (kembalikan murid menjadi peserta ujian)
     */
    public function batalkanTidakIkut(Request $request)
    {
        $request->validate([
            'ujian_id' => 'required',
            'murid_id' => 'required',
        ]);

        PengecualianUjian::where('ujian_id', $request->ujian_id)
            ->where('murid_id', $request->murid_id)
            ->delete();

        return redirect()->back()->with('success', 'Status tidak mengikuti ujian berhasil dibatalkan. Murid kembali menjadi peserta ujian.');
    }
}
