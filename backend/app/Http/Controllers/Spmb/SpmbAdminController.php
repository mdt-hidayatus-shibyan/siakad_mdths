<?php

namespace App\Http\Controllers\Spmb;

use App\Http\Controllers\Controller;
use App\Models\Administrator;
use App\Models\Kepengurusan\Pengurus;
use App\Models\Level;
use App\Models\Murid;
use App\Models\PembayaranTagihan;
use App\Models\PendaftaranSpmb;
use App\Models\PengaturanTagihan;
use App\Models\Ruangan;
use App\Models\TagihanMurid;
use App\Models\TahunPelajaran;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

class SpmbAdminController extends Controller
{
    /**
     * Tampilkan List Pendaftar SPMB di Admin Dashboard
     */
    public function index(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'desc')->get();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $request->input('tahun_pelajaran_id', $tahunAktif?->id ?? $daftarTahun->first()?->id);

        $status = $request->input('status', 'Semua');
        $levelId = $request->input('level_id');
        $search = $request->input('search');

        // Query Pendaftar
        $pendaftarQuery = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung', 'murid', 'verifier'])
            ->when($tahunId, function ($q) use ($tahunId) {
                return $q->where('tahun_pelajaran_id', $tahunId);
            })
            ->when($status !== 'Semua' && !empty($status), function ($q) use ($status) {
                return $q->where('status_pendaftaran', $status);
            })
            ->when($levelId, function ($q) use ($levelId) {
                return $q->where('level_id', $levelId);
            })
            ->when($search, function ($q) use ($search) {
                $searchHash = hash_sensitive($search);
                return $q->where(function ($query) use ($search, $searchHash) {
                    $query->where('nama_lengkap', 'like', "%{$search}%")
                        ->orWhere('nomor_pendaftaran', 'like', "%{$search}%")
                        ->orWhere('nik_hash', $searchHash)
                        ->orWhereHas('waliMurid', function ($w) use ($search, $searchHash) {
                            $w->where('no_kk_hash', $searchHash)
                                ->orWhere('nama_kepala_keluarga', 'like', "%{$search}%");
                        });
                });
            });

        // Hitung Statistik
        $stats = [
            'total'     => (clone $pendaftarQuery)->count(),
            'menunggu'  => PendaftaranSpmb::when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))->where('status_pendaftaran', 'Menunggu Verifikasi')->count(),
            'diterima'  => PendaftaranSpmb::when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))->where('status_pendaftaran', 'Diterima')->count(),
            'ditolak'   => PendaftaranSpmb::when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))->where('status_pendaftaran', 'Ditolak')->count(),
        ];

        $pendaftar = $pendaftarQuery->orderBy('created_at', 'desc')
            ->paginate(12)
            ->withQueryString();

        $levels = Level::with('tingkat')->orderBy('urutan_level', 'asc')->get();
        $ruangans = Ruangan::where('tahun_pelajaran_id', $tahunId)->get();

        // Hitung Next NISM Otomatis
        $maxMurid = Murid::orderByRaw('CAST(nism AS UNSIGNED) DESC')->first();
        $suggestedNism = $maxMurid && is_numeric($maxMurid->nism) ? (string)((int)$maxMurid->nism + 1) : '1001';

        return view('spmb-admin.index', compact(
            'pendaftar',
            'daftarTahun',
            'tahunId',
            'status',
            'levelId',
            'search',
            'stats',
            'levels',
            'ruangans',
            'suggestedNism'
        ));
    }

    /**
     * Ambil Detail Data Pendaftar (JSON untuk Modal Verifikasi)
     */
    public function getDetailJson($id)
    {
        $pendaftaran = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung', 'murid', 'verifier'])
            ->findOrFail($id);

        $maxMurid = Murid::orderByRaw('CAST(nism AS UNSIGNED) DESC')->first();
        $suggestedNism = $maxMurid && is_numeric($maxMurid->nism) ? (string)((int)$maxMurid->nism + 1) : '1001';

        // Tagihan SPMB terkait per tahun pelajaran (kode_tagihan diawali 'SPMB')
        $tagihans = PengaturanTagihan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
            ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
            ->where(function ($q) use ($pendaftaran) {
                $q->whereNull('level_id')->orWhere('level_id', $pendaftaran->level_id);
            })
            ->get();

        return response()->json([
            'status' => 'success',
            'data'   => $pendaftaran,
            'suggested_nism' => $suggestedNism,
            'tagihans' => $tagihans
        ]);
    }

    /**
     * Proses Verifikasi & Penerimaan Calon Murid Baru (Penerbitan NISM)
     */
    public function verifikasi(Request $request, $id)
    {
        $pendaftaran = PendaftaranSpmb::with(['waliMurid', 'level'])->findOrFail($id);

        if ($pendaftaran->status_pendaftaran === 'Diterima' && $pendaftaran->murid_id) {
            return back()->with('warning', 'Pendaftar ini sudah berstatus Diterima dengan NISM ' . $pendaftaran->nism_diberikan);
        }

        // Tentukan NISM
        $maxMurid = Murid::orderByRaw('CAST(nism AS UNSIGNED) DESC')->first();
        $defaultNism = $maxMurid && is_numeric($maxMurid->nism) ? (string)((int)$maxMurid->nism + 1) : '1001';
        $nism = trim($request->input('nism', $defaultNism));

        // Validasi NISM
        if (empty($nism)) {
            $nism = $defaultNism;
        }

        $nismEksis = Murid::where('nism', $nism)->exists();
        if ($nismEksis) {
            return back()->with('error', 'Gagal! NISM "' . $nism . '" sudah digunakan oleh murid lain. Silakan gunakan nomor NISM berikutnya.');
        }

        DB::beginTransaction();

        try {
            // 1. Pastikan data Wali Murid Aktif
            if ($pendaftaran->wali_murid_id) {
                $wali = $pendaftaran->waliMurid;
                if ($wali && !$wali->is_active) {
                    $wali->is_active = true;
                    $wali->save();
                }
            }

            // 2. Buat Record Murid Resmi di tabel murids
            $murid = Murid::create([
                'wali_murid_id'  => $pendaftaran->wali_murid_id,
                'nism'           => $nism,
                'nisn'           => $pendaftaran->nisn,
                'nik'            => $pendaftaran->nik,
                'nama_lengkap'   => $pendaftaran->nama_lengkap,
                'nama_panggilan' => $pendaftaran->nama_panggilan,
                'jenis_kelamin'  => $pendaftaran->jenis_kelamin,
                'tempat_lahir'   => $pendaftaran->tempat_lahir,
                'tanggal_lahir'  => $pendaftaran->tanggal_lahir,
                'anak_ke'        => $pendaftaran->anak_ke,
                'hub_kel'        => $pendaftaran->hub_kel,
                'nik_ayah'       => $pendaftaran->nik_ayah,
                'nama_ayah'      => $pendaftaran->nama_ayah,
                'status_ayah'    => $pendaftaran->status_ayah,
                'nik_ibu'        => $pendaftaran->nik_ibu,
                'nama_ibu'       => $pendaftaran->nama_ibu,
                'status_ibu'     => $pendaftaran->status_ibu,
                'foto'           => $pendaftaran->foto,
                'status'         => 'Aktif',
                'tahun_masuk'    => $pendaftaran->tahun_pelajaran_id,
                'level_masuk'    => $pendaftaran->level_id,
                'ruangan_masuk'  => $request->ruangan_masuk ?: null,
            ]);

            // Jika admin memilih ruangan masuk langsung, tautkan ke tabel pivot murid_ruangans
            if ($request->filled('ruangan_masuk')) {
                $murid->ruangans()->attach($request->ruangan_masuk, [
                    'tahun_pelajaran_id' => $pendaftaran->tahun_pelajaran_id
                ]);
            }

            // 3. Terbitkan Tagihan SPMB per tahun pelajaran (kode_tagihan diawali 'SPMB') jika ada
            $statusPembayaran = in_array($request->status_pembayaran, ['Lunas', 'Belum Lunas', 'Gratis'], true)
                ? $request->status_pembayaran
                : 'Belum Lunas';

            $tagihans = PengaturanTagihan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
                ->where(function ($q) use ($pendaftaran) {
                    $q->whereNull('level_id')->orWhere('level_id', $pendaftaran->level_id);
                })
                ->get();

            $nominalBiaya = $tagihans->isNotEmpty()
                ? (int) $tagihans->sum('nominal')
                : (int) ($pendaftaran->nominal_biaya ?? 0);

            if ($request->has('buat_tagihan') && $request->buat_tagihan == '1' && $statusPembayaran !== 'Gratis') {
                $ruanganIdForTagihan = $request->ruangan_masuk ?: Ruangan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)->value('id');

                if ($ruanganIdForTagihan && $tagihans->isNotEmpty()) {
                    $pembayaran = null;
                    if ($statusPembayaran === 'Lunas' && $nominalBiaya > 0) {
                        $kodeTagihan = $tagihans->first()->kode_tagihan ?? 'SPMB';
                        $namaPembayar = $pendaftaran->nama_ayah
                            ?: ($pendaftaran->waliMurid->nama_kepala_keluarga ?? $murid->nama_lengkap);

                        $pembayaran = PembayaranTagihan::create([
                            'no_transaksi'      => $this->generateNoKwitansiSpmb($kodeTagihan, $nism),
                            'tanggal_bayar'     => now(),
                            'tipe_pembayar'     => 'Wali Murid',
                            'nama_pembayar'     => $namaPembayar,
                            'metode_pembayaran' => $request->input('metode_pembayaran', 'Tunai'),
                            'total_nominal'     => $nominalBiaya,
                            'catatan'           => "Pembayaran Biaya SPMB ({$pendaftaran->nomor_pendaftaran}) a.n. {$murid->nama_lengkap} ({$nism})",
                            'diinput_oleh_id'   => auth()->id(),
                        ]);
                    }

                    foreach ($tagihans as $tagihan) {
                        TagihanMurid::create([
                            'murid_id'              => $murid->id,
                            'ruangan_id'            => $ruanganIdForTagihan,
                            'pengaturan_tagihan_id' => $tagihan->id,
                            'nama_tagihan_spesifik' => $tagihan->nama_tagihan,
                            'nominal_tagihan'       => $tagihan->nominal,
                            'status_bayar'          => $statusPembayaran,
                            'pembayaran_tagihan_id' => $pembayaran?->id,
                        ]);
                    }
                }
            }

            // 4. Update Status Pendaftaran SPMB
            $pendaftaran->update([
                'status_pendaftaran' => 'Diterima',
                'murid_id'           => $murid->id,
                'nism_diberikan'     => $nism,
                'tanggal_verifikasi' => now(),
                'verified_by'        => auth()->id(),
                'nominal_biaya'      => $statusPembayaran === 'Gratis' ? 0 : $nominalBiaya,
                'status_pembayaran'  => $statusPembayaran,
                'catatan_admin'      => $request->catatan_admin,
            ]);

            DB::commit();

            return redirect()->route('spmb-admin.index', ['tahun_pelajaran_id' => $pendaftaran->tahun_pelajaran_id])
                ->with('success', "Verifikasi Sukses! Murid \"{$murid->nama_lengkap}\" resmi diterima dengan NISM: {$nism}.");
        } catch (\Exception $e) {
            DB::rollBack();
            return back()->with('error', 'Gagal memverifikasi pendaftaran: ' . $e->getMessage());
        }
    }

    /**
     * Tolak Pendaftaran SPMB
     */
    public function tolak(Request $request, $id)
    {
        $request->validate([
            'catatan_admin' => 'required|string|max:500'
        ], [
            'catatan_admin.required' => 'Alasan penolakan wajib dicantumkan.'
        ]);

        $pendaftaran = PendaftaranSpmb::findOrFail($id);

        $pendaftaran->update([
            'status_pendaftaran' => 'Ditolak',
            'catatan_admin'      => $request->catatan_admin,
            'tanggal_verifikasi' => now(),
            'verified_by'        => auth()->id(),
        ]);

        return redirect()->back()->with('success', "Pendaftaran {$pendaftaran->nomor_pendaftaran} berhasil ditandai Ditolak.");
    }

    /**
     * Scan Barcode / QR Code Quick Lookup
     */
    public function scan(Request $request, $nomor)
    {
        $nomorClean = trim($nomor);

        // Jika nomor berupa URL, ekstrak nomor pendaftaran dari URI
        if (str_contains($nomorClean, '/spmb/bukti/')) {
            $parts = explode('/spmb/bukti/', $nomorClean);
            $nomorClean = end($parts);
        }

        $pendaftaran = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung', 'murid', 'verifier'])
            ->where('nomor_pendaftaran', $nomorClean)
            ->first();

        if ($pendaftaran) {
            return response()->json([
                'status' => 'success',
                'data'   => $pendaftaran
            ]);
        }

        return response()->json([
            'status'  => 'not_found',
            'message' => "Nomor pendaftaran \"{$nomorClean}\" tidak ditemukan di sistem SPMB."
        ], 404);
    }

    /**
     * Cetak Surat / Tanda Bukti Penerimaan Murid Baru Resmi
     */
    public function cetakBuktiPenerimaan($id)
    {
        $pendaftaran = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung', 'murid', 'verifier'])
            ->findOrFail($id);

        if ($pendaftaran->status_pendaftaran !== 'Diterima') {
            return back()->with('error', 'Surat Bukti Penerimaan hanya dapat dicetak untuk murid yang sudah diverifikasi dan diterima.');
        }

        // Ambil Tagihan SPMB murid yang terdaftar berdasarkan kode_tagihan SPMB%
        $tagihanList = collect();
        if ($pendaftaran->murid_id) {
            $tagihanList = TagihanMurid::with('pengaturanTagihan')
                ->where('murid_id', $pendaftaran->murid_id)
                ->whereHas('pengaturanTagihan', function ($q) use ($pendaftaran) {
                    $q->where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                        ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'");
                })
                ->get();
        }

        if ($tagihanList->isEmpty()) {
            $tagihanList = PengaturanTagihan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
                ->where(function ($q) use ($pendaftaran) {
                    $q->whereNull('level_id')->orWhere('level_id', $pendaftaran->level_id);
                })
                ->get();
        }

        $pengasuh = Pengurus::getAktifByJabatan('Pengasuh');
        $kepalaAdmin = Administrator::where('is_active', true)->whereNull('tingkat_id')->first()
            ?? Administrator::whereNull('tingkat_id')->first()
            ?? Administrator::getTandaTanganAdmin(null);

        return view('spmb-admin.cetak-tanda-diterima', compact('pendaftaran', 'pengasuh', 'kepalaAdmin', 'tagihanList'));
    }

    /**
     * Export Excel Data Pendaftar SPMB
     */
    public function exportExcel(Request $request)
    {
        $tahunId = $request->input('tahun_pelajaran_id');
        $tahun = TahunPelajaran::find($tahunId) ?? TahunPelajaran::where('is_active', true)->first();
        $status = $request->input('status', 'Semua');

        $pendaftar = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung'])
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->when($status !== 'Semua' && !empty($status), fn($q) => $q->where('status_pendaftaran', $status))
            ->orderBy('id', 'asc')
            ->get();

        $filename = "Data_Pendaftar_SPMB_" . ($tahun ? str_replace('/', '-', $tahun->nama_hijriyah) : 'Semua') . "_" . date('Ymd_His') . '.xls';

        $columns = [
            'No',
            'No Pendaftaran',
            'NISM Diberikan',
            'Nama Lengkap',
            'Gender',
            'NIK Murid',
            'No KK',
            'Nama Kepala Keluarga',
            'Zonasi / Kampung',
            'No HP / WA',
            'Kelas / Jenjang Masuk',
            'Nama Ayah',
            'Nama Ibu',
            'Status Pendaftaran',
            'Nominal Biaya SPMB',
            'Status Pembayaran',
            'Tanggal Daftar',
            'Tanggal Verifikasi'
        ];

        $callback = function () use ($pendaftar, $columns) {
            $file = fopen('php://output', 'w');
            fputcsv($file, $columns, "\t");

            $no = 1;
            foreach ($pendaftar as $row) {
                fputcsv($file, [
                    $no++,
                    $row->nomor_pendaftaran,
                    $row->nism_diberikan ?? '-',
                    $row->nama_lengkap,
                    $row->jenis_kelamin == 'L' ? 'Laki-laki' : 'Perempuan',
                    $row->nik ?? '-',
                    $row->waliMurid->no_kk ?? '-',
                    $row->waliMurid->nama_kepala_keluarga ?? '-',
                    $row->waliMurid->kampung->nama_kampung ?? '-',
                    $row->waliMurid->no_hp ?? '-',
                    $row->level->nama_level ?? '-',
                    $row->nama_ayah ?? '-',
                    $row->nama_ibu ?? '-',
                    $row->status_pendaftaran,
                    (int) ($row->nominal_biaya ?? 0),
                    $row->status_pembayaran ?? 'Belum Lunas',
                    $row->created_at->format('d/m/Y H:i'),
                    $row->tanggal_verifikasi ? $row->tanggal_verifikasi->format('d/m/Y H:i') : '-'
                ], "\t");
            }

            fclose($file);
        };

        $headers = [
            "Content-type"        => "application/vnd.ms-excel; charset=UTF-8",
            "Content-Disposition" => "attachment; filename={$filename}",
            "Pragma"              => "no-cache",
            "Cache-Control"       => "must-revalidate, post-check=0, pre-check=0",
            "Expires"             => "0"
        ];

        return response()->stream($callback, 200, $headers);
    }

    /**
     * Halaman Laporan Pembayaran SPMB (Web Admin)
     */
    public function laporanPembayaran(Request $request)
    {
        $data = $this->buildLaporanPembayaranData($request, true);

        return view('spmb-admin.laporan-pembayaran', $data);
    }

    /**
     * Cetak Laporan Pembayaran SPMB (Format A4 Resmi)
     */
    public function cetakLaporanPembayaran(Request $request)
    {
        $data = $this->buildLaporanPembayaranData($request, false);
        $data['pengasuh'] = Pengurus::getAktifByJabatan('Pengasuh');
        $data['kepalaAdmin'] = Administrator::where('is_active', true)->whereNull('tingkat_id')->first()
            ?? Administrator::whereNull('tingkat_id')->first()
            ?? Administrator::getTandaTanganAdmin(null);

        return view('spmb-admin.cetak-laporan-pembayaran', $data);
    }

    /**
     * Export Excel Laporan Pembayaran SPMB
     */
    public function exportLaporanPembayaranExcel(Request $request)
    {
        $data = $this->buildLaporanPembayaranData($request, false);
        $tahun = $data['tahunTerpilih'];
        $rows = $data['rowsAll'];

        $filename = "Laporan_Pembayaran_SPMB_" . ($tahun ? str_replace(['/', ' '], '-', $tahun->nama_hijriyah) : 'Semua') . "_" . date('Ymd_His') . '.xls';

        $columns = [
            'No',
            'No. Pendaftaran',
            'NISM',
            'Nama Calon Murid',
            'L/P',
            'Wali Murid (Kepala Keluarga)',
            'Kampung / Zonasi',
            'Jenjang / Level',
            'Status Pendaftaran',
            'Nominal Biaya (Rp)',
            'Status Pembayaran',
            'Nominal Terbayar (Rp)',
            'Sisa Belum Lunas (Rp)',
            'No. Kwitansi',
            'Metode Bayar',
            'Tanggal Bayar',
            'Petugas',
        ];

        $callback = function () use ($rows, $columns) {
            $file = fopen('php://output', 'w');
            fputcsv($file, $columns, "\t");

            $no = 1;
            foreach ($rows as $item) {
                $row = $item['pendaftaran'];
                fputcsv($file, [
                    $no++,
                    $row->nomor_pendaftaran,
                    $row->nism_diberikan ?? '-',
                    $row->nama_lengkap,
                    $row->jenis_kelamin,
                    $row->waliMurid->nama_kepala_keluarga ?? '-',
                    $row->waliMurid->kampung->nama_kampung ?? '-',
                    $row->level->nama_level ?? '-',
                    $row->status_pendaftaran,
                    $item['nominal_efektif'],
                    $item['status_pembayaran'],
                    $item['nominal_terbayar'],
                    $item['nominal_piutang'],
                    $item['no_transaksi'] ?? '-',
                    $item['metode_pembayaran'] ?? '-',
                    $item['tanggal_bayar'] ? Carbon::parse($item['tanggal_bayar'])->format('d/m/Y H:i') : '-',
                    $item['petugas_input'] ?? '-',
                ], "\t");
            }

            fclose($file);
        };

        $headers = [
            "Content-type"        => "application/vnd.ms-excel; charset=UTF-8",
            "Content-Disposition" => "attachment; filename={$filename}",
            "Pragma"              => "no-cache",
            "Cache-Control"       => "must-revalidate, post-check=0, pre-check=0",
            "Expires"             => "0"
        ];

        return response()->stream($callback, 200, $headers);
    }

    /**
     * Update / Verifikasi Pembayaran SPMB langsung dari Halaman Laporan Pembayaran
     */
    public function updatePembayaran(Request $request, $id)
    {
        $request->validate([
            'status_pembayaran' => 'required|in:Lunas,Belum Lunas,Gratis',
            'metode_pembayaran' => 'nullable|in:Tunai,Transfer',
            'tanggal_bayar'     => 'nullable|date',
            'nominal_biaya'     => 'nullable|integer|min:0',
            'catatan_admin'     => 'nullable|string|max:500',
        ]);

        $pendaftaran = PendaftaranSpmb::with(['waliMurid', 'murid', 'level'])->findOrFail($id);
        $statusBaru = $request->input('status_pembayaran');
        $metodeBayar = $request->input('metode_pembayaran', 'Tunai');
        $tanggalBayar = $request->filled('tanggal_bayar') ? Carbon::parse($request->tanggal_bayar) : now();

        DB::beginTransaction();
        try {
            // Ambil master biaya SPMB yang berlaku untuk pendaftar ini
            $masterTagihans = PengaturanTagihan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
                ->where(function ($q) use ($pendaftaran) {
                    $q->whereNull('level_id')->orWhere('level_id', $pendaftaran->level_id);
                })
                ->get();

            $defaultNominal = $masterTagihans->isNotEmpty()
                ? (int) $masterTagihans->sum('nominal')
                : (int) ($pendaftaran->nominal_biaya ?? 0);

            $nominalTarget = $request->filled('nominal_biaya')
                ? (int) $request->input('nominal_biaya')
                : $defaultNominal;

            // Cek tagihan murid SPMB jika pendaftar sudah punya murid_id
            $existingTagihans = collect();
            if ($pendaftaran->murid_id) {
                $existingTagihans = TagihanMurid::with(['pengaturanTagihan', 'pembayaranTagihan'])
                    ->where('murid_id', $pendaftaran->murid_id)
                    ->whereHas('pengaturanTagihan', function ($q) use ($pendaftaran) {
                        $q->where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                            ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'");
                    })
                    ->get();
            }

            if ($statusBaru === 'Lunas') {
                // Jika sudah diterima sebagai Murid, pastikan TagihanMurid & PembayaranTagihan tercatat sinkron
                if ($pendaftaran->murid_id) {
                    if ($existingTagihans->isEmpty() && $masterTagihans->isNotEmpty()) {
                        $ruanganId = $pendaftaran->murid?->ruangan_masuk
                            ?: $pendaftaran->murid?->ruangans()->where('ruangans.tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)->value('ruangans.id')
                            ?: Ruangan::where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)->value('id');

                        if ($ruanganId) {
                            foreach ($masterTagihans as $master) {
                                $created = TagihanMurid::create([
                                    'murid_id'              => $pendaftaran->murid_id,
                                    'ruangan_id'            => $ruanganId,
                                    'pengaturan_tagihan_id' => $master->id,
                                    'nama_tagihan_spesifik' => $master->nama_tagihan,
                                    'nominal_tagihan'       => $masterTagihans->count() === 1 && $nominalTarget > 0 ? $nominalTarget : $master->nominal,
                                    'status_bayar'          => 'Belum Lunas',
                                ]);
                                $created->setRelation('pengaturanTagihan', $master);
                                $existingTagihans->push($created);
                            }
                        }
                    }

                    $belumPunyaKwitansi = $existingTagihans->filter(fn($t) => !$t->pembayaran_tagihan_id);
                    if ($belumPunyaKwitansi->isNotEmpty()) {
                        $totalKwitansi = (int) $belumPunyaKwitansi->sum('nominal_tagihan');
                        if ($totalKwitansi <= 0 && $nominalTarget > 0) {
                            $totalKwitansi = $nominalTarget;
                        }

                        $pembayaran = null;
                        if ($totalKwitansi > 0) {
                            $kodeTagihan = $belumPunyaKwitansi->first()->pengaturanTagihan->kode_tagihan ?? 'SPMB';
                            $nism = $pendaftaran->nism_diberikan ?: ($pendaftaran->murid->nism ?? '0000');
                            $namaPembayar = $pendaftaran->nama_ayah
                                ?: ($pendaftaran->waliMurid->nama_kepala_keluarga ?? $pendaftaran->nama_lengkap);

                            $pembayaran = PembayaranTagihan::create([
                                'no_transaksi'      => $this->generateNoKwitansiSpmb($kodeTagihan, $nism, $tanggalBayar),
                                'tanggal_bayar'     => $tanggalBayar,
                                'tipe_pembayar'     => 'Wali Murid',
                                'nama_pembayar'     => $namaPembayar,
                                'metode_pembayaran' => $metodeBayar,
                                'total_nominal'     => $totalKwitansi,
                                'catatan'           => "Pelunasan Biaya SPMB ({$pendaftaran->nomor_pendaftaran}) a.n. {$pendaftaran->nama_lengkap}" . ($nism ? " ({$nism})" : ''),
                                'diinput_oleh_id'   => auth()->id(),
                            ]);
                        }

                        TagihanMurid::whereIn('id', $belumPunyaKwitansi->pluck('id'))->update([
                            'status_bayar'          => 'Lunas',
                            'pembayaran_tagihan_id' => $pembayaran?->id,
                            'updated_at'            => now(),
                        ]);
                    } elseif ($existingTagihans->isNotEmpty()) {
                        TagihanMurid::whereIn('id', $existingTagihans->pluck('id'))->update([
                            'status_bayar' => 'Lunas',
                            'updated_at'   => now(),
                        ]);
                    }

                    if ($existingTagihans->isNotEmpty()) {
                        $nominalTarget = (int) $existingTagihans->sum('nominal_tagihan');
                    }
                }

                $pendaftaran->update([
                    'status_pembayaran' => 'Lunas',
                    'nominal_biaya'     => $nominalTarget,
                    'catatan_admin'     => $request->filled('catatan_admin') ? $request->catatan_admin : $pendaftaran->catatan_admin,
                ]);
            } elseif ($statusBaru === 'Belum Lunas') {
                foreach ($existingTagihans as $tagihan) {
                    $this->batalkanKwitansiTagihanSpmb($tagihan);
                    $tagihan->update([
                        'status_bayar'          => 'Belum Lunas',
                        'pembayaran_tagihan_id' => null,
                    ]);
                }

                $pendaftaran->update([
                    'status_pembayaran' => 'Belum Lunas',
                    'nominal_biaya'     => $nominalTarget,
                    'catatan_admin'     => $request->filled('catatan_admin') ? $request->catatan_admin : $pendaftaran->catatan_admin,
                ]);
            } else {
                // Status Gratis / Bebas Biaya
                foreach ($existingTagihans as $tagihan) {
                    $this->batalkanKwitansiTagihanSpmb($tagihan);
                    $tagihan->delete();
                }

                $pendaftaran->update([
                    'status_pembayaran' => 'Gratis',
                    'nominal_biaya'     => 0,
                    'catatan_admin'     => $request->filled('catatan_admin') ? $request->catatan_admin : $pendaftaran->catatan_admin,
                ]);
            }

            DB::commit();

            return redirect()->back()->with('success', "Status pembayaran SPMB {$pendaftaran->nomor_pendaftaran} ({$pendaftaran->nama_lengkap}) berhasil diperbarui menjadi {$statusBaru}.");
        } catch (\Exception $e) {
            DB::rollBack();
            return redirect()->back()->with('error', 'Gagal memperbarui pembayaran SPMB: ' . $e->getMessage());
        }
    }

    /**
     * Bangun data lengkap Laporan Pembayaran SPMB (digunakan oleh View, Cetak, dan Excel)
     */
    private function buildLaporanPembayaranData(Request $request, bool $paginate = true): array
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'desc')->get();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $request->input('tahun_pelajaran_id', $tahunAktif?->id ?? $daftarTahun->first()?->id);
        $tahunTerpilih = $daftarTahun->firstWhere('id', (int) $tahunId) ?? $tahunAktif;

        $statusPembayaran = $request->input('status_pembayaran', 'Semua');
        $statusPendaftaran = $request->input('status_pendaftaran', 'Semua');
        $levelId = $request->input('level_id');
        $search = trim((string) $request->input('search', ''));

        $levels = Level::with('tingkat')->orderBy('urutan_level', 'asc')->get();

        // Master tarif SPMB untuk tahun pelajaran terpilih (strict kode_tagihan LIKE 'SPMB%')
        $masterSpmbTagihans = PengaturanTagihan::with('level')
            ->where('tahun_pelajaran_id', $tahunId)
            ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
            ->orderBy('level_id', 'asc')
            ->get();

        // Ambil semua pendaftar di tahun pelajaran terpilih untuk kalkulasi KPI & rekap per level
        $allPendaftar = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung', 'murid', 'verifier'])
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->orderBy('created_at', 'desc')
            ->get();

        // Eager load semua TagihanMurid berkode SPMB% milik murid-murid pendaftar pada tahun pelajaran ini
        $muridIds = $allPendaftar->pluck('murid_id')->filter()->unique()->values();
        $spmbTagihanByMurid = collect();
        if ($muridIds->isNotEmpty()) {
            $spmbTagihanByMurid = TagihanMurid::with(['pengaturanTagihan', 'pembayaranTagihan.diinputOleh'])
                ->whereIn('murid_id', $muridIds)
                ->whereHas('pengaturanTagihan', function ($q) use ($tahunId) {
                    $q->when($tahunId, fn($sq) => $sq->where('tahun_pelajaran_id', $tahunId))
                        ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'");
                })
                ->get()
                ->groupBy('murid_id');
        }

        // Helper tarif acuan per level dari master SPMB%
        $resolveTarifMaster = function (?int $lvlId) use ($masterSpmbTagihans): int {
            return (int) $masterSpmbTagihans
                ->filter(fn($m) => is_null($m->level_id) || (int) $m->level_id === (int) $lvlId)
                ->sum('nominal');
        };

        // Enrich setiap baris pendaftar dengan data pembayaran & kwitansi akurat
        $enrichedAll = $allPendaftar->map(function ($row) use ($spmbTagihanByMurid, $resolveTarifMaster) {
            $tagihans = $row->murid_id ? ($spmbTagihanByMurid->get($row->murid_id) ?? collect()) : collect();
            $tarifMaster = $resolveTarifMaster($row->level_id ? (int) $row->level_id : null);

            $statusBayar = $row->status_pembayaran ?: 'Belum Lunas';
            if ($statusBayar !== 'Gratis' && $tagihans->isNotEmpty()) {
                $semuaLunas = $tagihans->every(fn($t) => in_array($t->status_bayar, ['Lunas', 'Ditanggung Donatur'], true));
                $statusBayar = $semuaLunas ? 'Lunas' : 'Belum Lunas';
            }

            if ($statusBayar === 'Gratis') {
                $nominalEfektif = 0;
            } elseif ($tagihans->isNotEmpty()) {
                $nominalEfektif = (int) $tagihans->sum('nominal_tagihan');
            } elseif ((int) ($row->nominal_biaya ?? 0) > 0) {
                $nominalEfektif = (int) $row->nominal_biaya;
            } else {
                $nominalEfektif = $tarifMaster;
            }

            $isDitolak = $row->status_pendaftaran === 'Ditolak';
            $nominalTerbayar = (!$isDitolak && $statusBayar === 'Lunas') ? $nominalEfektif : 0;
            $nominalPiutang = (!$isDitolak && $statusBayar === 'Belum Lunas') ? $nominalEfektif : 0;

            $kwitansi = $tagihans->first(fn($t) => $t->pembayaranTagihan !== null)?->pembayaranTagihan;

            return [
                'pendaftaran'           => $row,
                'tarif_master'          => $tarifMaster,
                'nominal_efektif'       => $nominalEfektif,
                'nominal_terbayar'      => $nominalTerbayar,
                'nominal_piutang'       => $nominalPiutang,
                'status_pembayaran'     => $statusBayar,
                'has_tagihan_keuangan'  => $tagihans->isNotEmpty(),
                'pembayaran_tagihan_id' => $kwitansi?->id,
                'no_transaksi'          => $kwitansi?->no_transaksi,
                'metode_pembayaran'     => $kwitansi?->metode_pembayaran,
                'tanggal_bayar'         => $kwitansi?->tanggal_bayar ?? ($statusBayar === 'Lunas' ? $row->tanggal_verifikasi : null),
                'petugas_input'         => $kwitansi?->diinputOleh?->name ?? $row->verifier?->name,
            ];
        });

        // Ringkasan KPI (Tahun Pelajaran Terpilih; target keuangan mengecualikan pendaftar Ditolak)
        $aktifRows = $enrichedAll->filter(fn($item) => $item['pendaftaran']->status_pendaftaran !== 'Ditolak');
        $ditolakRows = $enrichedAll->filter(fn($item) => $item['pendaftaran']->status_pendaftaran === 'Ditolak');

        $lunasRows = $aktifRows->where('status_pembayaran', 'Lunas');
        $belumLunasRows = $aktifRows->where('status_pembayaran', 'Belum Lunas');
        $gratisRows = $aktifRows->where('status_pembayaran', 'Gratis');

        $nominalLunas = (int) $lunasRows->sum('nominal_terbayar');
        $nominalBelumLunas = (int) $belumLunasRows->sum('nominal_piutang');
        $totalTargetNominal = $nominalLunas + $nominalBelumLunas;

        $summary = [
            'total_pendaftar'    => $enrichedAll->count(),
            'total_aktif'        => $aktifRows->count(),
            'total_ditolak'      => $ditolakRows->count(),
            'jumlah_lunas'       => $lunasRows->count(),
            'nominal_lunas'      => $nominalLunas,
            'jumlah_belum_lunas' => $belumLunasRows->count(),
            'nominal_belum_lunas' => $nominalBelumLunas,
            'jumlah_gratis'      => $gratisRows->count(),
            'total_target'       => $totalTargetNominal,
            'persentase_lunas'   => $totalTargetNominal > 0
                ? round(($nominalLunas / $totalTargetNominal) * 100, 1)
                : ($lunasRows->count() > 0 && $belumLunasRows->count() === 0 ? 100.0 : 0.0),
        ];

        // Rekapitulasi per Jenjang / Level (dari pendaftar aktif)
        $rekapLevel = $aktifRows
            ->groupBy(fn($item) => $item['pendaftaran']->level_id ?? 0)
            ->map(function ($group) {
                $firstLevel = $group->first()['pendaftaran']->level;
                $terkumpul = (int) $group->sum('nominal_terbayar');
                $piutang = (int) $group->sum('nominal_piutang');
                $target = $terkumpul + $piutang;

                return [
                    'level_id'     => $firstLevel?->id,
                    'nama_level'   => $firstLevel?->nama_level ?? 'Belum Ditentukan',
                    'nama_tingkat' => $firstLevel?->tingkat?->nama_tingkat ?? '',
                    'urutan'       => $firstLevel?->urutan_level ?? 999,
                    'total'        => $group->count(),
                    'lunas'        => $group->where('status_pembayaran', 'Lunas')->count(),
                    'belum_lunas'  => $group->where('status_pembayaran', 'Belum Lunas')->count(),
                    'gratis'       => $group->where('status_pembayaran', 'Gratis')->count(),
                    'terkumpul'    => $terkumpul,
                    'piutang'      => $piutang,
                    'target'       => $target,
                    'persen'       => $target > 0 ? round(($terkumpul / $target) * 100, 1) : 0.0,
                ];
            })
            ->sortBy('urutan')
            ->values();

        // Terapkan filter untuk tabel detail
        $filtered = $enrichedAll->filter(function ($item) use ($statusPembayaran, $statusPendaftaran, $levelId, $search) {
            $row = $item['pendaftaran'];

            if ($statusPembayaran !== 'Semua' && $statusPembayaran !== '' && $item['status_pembayaran'] !== $statusPembayaran) {
                return false;
            }
            if ($statusPendaftaran !== 'Semua' && $statusPendaftaran !== '' && $row->status_pendaftaran !== $statusPendaftaran) {
                return false;
            }
            if ($levelId && (int) $row->level_id !== (int) $levelId) {
                return false;
            }
            if ($search !== '') {
                $q = mb_strtolower($search);
                $haystack = mb_strtolower(implode(' ', [
                    $row->nomor_pendaftaran ?? '',
                    $row->nama_lengkap ?? '',
                    $row->nism_diberikan ?? '',
                    $row->waliMurid->nama_kepala_keluarga ?? '',
                    $row->waliMurid->kampung->nama_kampung ?? '',
                    $item['no_transaksi'] ?? '',
                ]));
                if (!str_contains($haystack, $q)) {
                    return false;
                }
            }

            return true;
        })->values();

        // Total terfilter (untuk baris subtotal/grand total tabel)
        $filteredSummary = [
            'count'     => $filtered->count(),
            'target'    => (int) $filtered->sum(fn($i) => $i['pendaftaran']->status_pendaftaran === 'Ditolak' ? 0 : $i['nominal_efektif']),
            'terbayar'  => (int) $filtered->sum('nominal_terbayar'),
            'piutang'   => (int) $filtered->sum('nominal_piutang'),
        ];

        $rowsPaginated = null;
        if ($paginate) {
            $perPage = 15;
            $page = LengthAwarePaginator::resolveCurrentPage();
            $rowsPaginated = new LengthAwarePaginator(
                $filtered->forPage($page, $perPage)->values(),
                $filtered->count(),
                $perPage,
                $page,
                ['path' => $request->url(), 'query' => $request->query()]
            );
        }

        return [
            'daftarTahun'        => $daftarTahun,
            'tahunId'            => $tahunId,
            'tahunTerpilih'      => $tahunTerpilih,
            'levels'             => $levels,
            'levelId'            => $levelId,
            'statusPembayaran'   => $statusPembayaran,
            'statusPendaftaran'  => $statusPendaftaran,
            'search'             => $search,
            'masterSpmbTagihans' => $masterSpmbTagihans,
            'summary'            => $summary,
            'rekapLevel'         => $rekapLevel,
            'filteredSummary'    => $filteredSummary,
            'rows'               => $rowsPaginated,
            'rowsAll'            => $filtered,
        ];
    }

    /**
     * Generator nomor kwitansi standar transaksi tagihan untuk biaya SPMB
     */
    private function generateNoKwitansiSpmb(string $kodeTagihan, ?string $nism, ?Carbon $tanggal = null): string
    {
        $tgl = $tanggal ?? now();
        $kode = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', $kodeTagihan)) ?: 'SPMB';
        $nismClean = $nism ?: '0000';

        return 'TRX/' . $kode . '/' . $nismClean . '/' . $tgl->format('Y') . '/' . $tgl->format('dm') . '/' . mt_rand(10000, 99999);
    }

    /**
     * Helper aman untuk membatalkan/menyesuaikan kwitansi induk saat tagihan SPMB di-reset ke Belum Lunas/Gratis
     */
    private function batalkanKwitansiTagihanSpmb(TagihanMurid $tagihan): void
    {
        $pembayaranId = $tagihan->pembayaran_tagihan_id;
        if (!$pembayaranId) {
            return;
        }

        $pembayaran = PembayaranTagihan::find($pembayaranId);
        if (!$pembayaran) {
            return;
        }

        $sisaTagihan = TagihanMurid::where('pembayaran_tagihan_id', $pembayaranId)
            ->where('id', '!=', $tagihan->id)
            ->count();

        if ($sisaTagihan === 0) {
            $pembayaran->delete();
        } else {
            $pembayaran->decrement('total_nominal', $tagihan->nominal_tagihan);
        }
    }
}
