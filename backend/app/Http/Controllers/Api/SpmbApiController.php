<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kampung;
use App\Models\Level;
use App\Models\PendaftaranSpmb;
use App\Models\PengaturanTagihan;
use App\Models\TahunPelajaran;
use App\Models\WaliMurid;
use App\Rules\UniqueEncrypted;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class SpmbApiController extends Controller
{
    /**
     * Query standar Biaya Pendaftaran SPMB per Tahun Pelajaran (kode_tagihan diawali 'SPMB')
     */
    private function queryBiayaSpmb(int $tahunPelajaranId, ?int $levelId = null)
    {
        return PengaturanTagihan::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
            ->when($levelId !== null, function ($q) use ($levelId) {
                $q->where(function ($sub) use ($levelId) {
                    $sub->whereNull('level_id')->orWhere('level_id', $levelId);
                });
            })
            ->orderBy('id', 'asc')
            ->get();
    }

    /**
     * Metadata publik SPMB: Tahun Pelajaran aktif & daftar TP, Kampung, Level, & Biaya SPMB per Tahun Pelajaran
     */
    public function getMeta(Request $request)
    {
        $tahunPelajarans = TahunPelajaran::orderBy('is_active', 'desc')
            ->orderBy('id', 'desc')
            ->get();

        $requestedTpId = $request->query('tahun_pelajaran_id');
        $tahunAktif = $requestedTpId
            ? $tahunPelajarans->firstWhere('id', (int) $requestedTpId)
            : ($tahunPelajarans->firstWhere('is_active', true) ?? $tahunPelajarans->first());

        $kampungs = Kampung::orderBy('kode', 'asc')
            ->orderBy('nama_kampung', 'asc')
            ->get()
            ->map(fn($k) => [
                'id'           => $k->id,
                'kode'         => $k->kode,
                'nama_kampung' => $k->nama_kampung,
            ])
            ->values();

        $levels = Level::with('tingkat')
            ->orderBy('urutan_level', 'asc')
            ->get()
            ->map(fn($l) => [
                'id'           => $l->id,
                'nama_level'   => $l->nama_level,
                'nama_tingkat' => $l->tingkat?->nama_tingkat ?? '-',
                'kode_warna'   => $l->tingkat?->kode_warna,
            ])
            ->values();

        // Ambil seluruh pengaturan tagihan berkode SPMB* untuk semua Tahun Pelajaran
        $allBiayaSpmb = PengaturanTagihan::whereIn('tahun_pelajaran_id', $tahunPelajarans->pluck('id'))
            ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'")
            ->orderBy('id', 'asc')
            ->get()
            ->groupBy('tahun_pelajaran_id');

        $formatBiayaList = fn($items) => collect($items)->map(fn($b) => [
            'id'                 => $b->id,
            'tahun_pelajaran_id' => (int) $b->tahun_pelajaran_id,
            'kode_tagihan'       => $b->kode_tagihan,
            'nama_tagihan'       => $b->nama_tagihan,
            'nominal'            => (int) $b->nominal,
            'level_id'           => $b->level_id,
        ])->values();

        $biayaSpmbAktif = $tahunAktif
            ? $formatBiayaList($allBiayaSpmb->get($tahunAktif->id, collect()))
            : collect();

        return response()->json([
            'success' => true,
            'data'    => [
                'tahun_pelajaran' => $tahunAktif ? [
                    'id'            => $tahunAktif->id,
                    'nama_hijriyah' => $tahunAktif->nama_hijriyah,
                    'nama_masehi'   => $tahunAktif->nama_masehi,
                    'is_active'     => (bool) $tahunAktif->is_active,
                    'label'         => "{$tahunAktif->nama_hijriyah} H | {$tahunAktif->nama_masehi} M",
                ] : null,
                'tahun_pelajarans' => $tahunPelajarans->map(fn($tp) => [
                    'id'            => $tp->id,
                    'nama_hijriyah' => $tp->nama_hijriyah,
                    'nama_masehi'   => $tp->nama_masehi,
                    'is_active'     => (bool) $tp->is_active,
                    'label'         => "{$tp->nama_hijriyah} H | {$tp->nama_masehi} M",
                    'biaya_spmb'    => $formatBiayaList($allBiayaSpmb->get($tp->id, collect())),
                ])->values(),
                'kampungs'   => $kampungs,
                'levels'     => $levels,
                'biaya_spmb' => $biayaSpmbAktif,
            ],
        ], 200);
    }

    /**
     * Cek Nomor Kartu Keluarga (16 digit) — apakah keluarga sudah tercatat di madrasah
     */
    public function checkKk(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'no_kk' => 'required|string|size:16|regex:/^[0-9]+$/',
        ], [
            'no_kk.required' => 'Nomor Kartu Keluarga (KK) wajib diisi.',
            'no_kk.size'     => 'Nomor Kartu Keluarga (KK) harus tepat 16 digit angka.',
            'no_kk.regex'    => 'Nomor Kartu Keluarga (KK) hanya boleh berisi angka.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $noKk = trim((string) $request->input('no_kk'));
        $wali = WaliMurid::with('kampung')->whereNoKk($noKk)->first();

        if ($wali) {
            return response()->json([
                'success' => true,
                'found'   => true,
                'message' => "Data keluarga {$wali->nama_kepala_keluarga} ditemukan! Lanjutkan ke formulir calon murid.",
                'data'    => $this->formatWaliSummary($wali),
            ], 200);
        }

        return response()->json([
            'success' => true,
            'found'   => false,
            'message' => 'Nomor KK belum tercatat. Silakan lengkapi data profil keluarga terlebih dahulu.',
            'data'    => null,
        ], 200);
    }

    /**
     * Simpan Profil Keluarga / Wali Murid Baru (Jika Nomor KK belum terdaftar)
     */
    public function registerWali(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'no_kk'                => ['required', 'string', 'size:16', 'regex:/^[0-9]+$/', new UniqueEncrypted('wali_murids', 'no_kk_hash')],
            'kepala_keluarga'      => 'required|in:Ayah,Ibu,Wali',
            'nama_kepala_keluarga' => 'required|string|max:100',
            'no_hp'                => 'required|string|max:20',
            'kampung_id'           => 'required|exists:kampungs,id',
            'alamat_detail'        => 'nullable|string|max:500',
        ], [
            'no_kk.required'                => 'Nomor Kartu Keluarga (KK) wajib diisi.',
            'no_kk.size'                    => 'Nomor KK harus tepat 16 digit angka.',
            'no_kk.regex'                   => 'Nomor KK hanya boleh berisi angka.',
            'nama_kepala_keluarga.required' => 'Nama kepala keluarga wajib diisi.',
            'no_hp.required'                => 'Nomor HP / WhatsApp aktif wajib diisi.',
            'kampung_id.required'           => 'Pilihan zonasi dusun/kampung wajib dipilih.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        try {
            $wali = DB::transaction(function () use ($request) {
                $attempts = 0;
                while ($attempts < 5) {
                    try {
                        return WaliMurid::create([
                            'no_registrasi'        => WaliMurid::generateNoRegistrasi(),
                            'no_kk'                => trim((string) $request->no_kk),
                            'kepala_keluarga'      => $request->kepala_keluarga,
                            'nama_kepala_keluarga' => strtoupper(trim((string) $request->nama_kepala_keluarga)),
                            'no_hp'                => trim((string) $request->no_hp),
                            'alamat_detail'        => $request->alamat_detail ? trim((string) $request->alamat_detail) : null,
                            'kampung_id'           => $request->kampung_id,
                            'is_active'            => true,
                        ]);
                    } catch (\Illuminate\Database\QueryException $e) {
                        if (($e->errorInfo[1] ?? null) == 1062 && str_contains($e->getMessage(), 'no_registrasi')) {
                            $attempts++;
                            continue;
                        }
                        throw $e;
                    }
                }
                throw new \RuntimeException('Gagal menghasilkan nomor registrasi unik. Silakan coba lagi.');
            });

            $wali->load('kampung');

            return response()->json([
                'success' => true,
                'message' => 'Data profil keluarga berhasil disimpan! Lanjutkan pengisian formulir calon murid.',
                'data'    => $this->formatWaliSummary($wali),
            ], 201);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan data keluarga: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Simpan Formulir Pendaftaran Calon Murid Baru (SPMB)
     */
    public function registerMurid(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'wali_murid_id'      => 'required|exists:wali_murids,id',
            'tahun_pelajaran_id' => 'nullable|exists:tahun_pelajarans,id',
            'level_id'           => 'required|exists:levels,id',
            'nama_lengkap'       => 'required|string|max:100',
            'nama_panggilan'     => 'nullable|string|max:50',
            'jenis_kelamin'      => 'required|in:L,P',
            'nik'                => 'nullable|string|size:16|regex:/^[0-9]+$/',
            'nisn'               => 'nullable|string|max:20',
            'tempat_lahir'       => 'nullable|string|max:50',
            'tanggal_lahir'      => 'nullable|date',
            'anak_ke'            => 'nullable|integer|min:1',
            'hub_kel'            => 'required|in:Anak Kandung,Anak Tiri,Anak Angkat,Cucu,Lainnya',
            'nik_ayah'           => 'nullable|string|size:16|regex:/^[0-9]+$/',
            'nama_ayah'          => 'nullable|string|max:100',
            'status_ayah'        => 'required|in:Hidup,Meninggal',
            'nik_ibu'            => 'nullable|string|size:16|regex:/^[0-9]+$/',
            'nama_ibu'           => 'nullable|string|max:100',
            'status_ibu'         => 'required|in:Hidup,Meninggal',
            'foto'               => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ], [
            'wali_murid_id.required' => 'Data wali murid tidak valid.',
            'level_id.required'      => 'Pilihan jenjang/level masuk wajib ditentukan.',
            'nama_lengkap.required'  => 'Nama lengkap calon murid wajib diisi.',
            'jenis_kelamin.required' => 'Jenis kelamin wajib dipilih.',
            'nik.size'               => 'NIK calon murid harus tepat 16 digit angka.',
            'nik_ayah.size'          => 'NIK Ayah harus tepat 16 digit angka.',
            'nik_ibu.size'           => 'NIK Ibu harus tepat 16 digit angka.',
            'foto.max'               => 'Ukuran pas foto maksimal 2MB.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $tahunId = $request->input('tahun_pelajaran_id')
            ?: TahunPelajaran::where('is_active', true)->value('id')
            ?: TahunPelajaran::latest()->value('id');

        if (!$tahunId) {
            return response()->json([
                'success' => false,
                'message' => 'Tahun pelajaran aktif belum diatur oleh admin madrasah.',
            ], 422);
        }

        DB::beginTransaction();
        try {
            // Ambil biaya pendaftaran SPMB per tahun pelajaran berdasarkan kode_tagihan 'SPMB%'
            $tagihans = $this->queryBiayaSpmb((int) $tahunId, (int) $request->level_id);
            $nominalBiaya = $tagihans->isNotEmpty() ? (int) $tagihans->sum('nominal') : 0;

            $fotoPath = null;
            if ($request->hasFile('foto')) {
                $fotoPath = $request->file('foto')->store('uploads/spmb', 'public');
            }

            $pendaftaran = null;
            $attempts = 0;
            while ($attempts < 5) {
                try {
                    $nomorPendaftaran = PendaftaranSpmb::generateNomorPendaftaran($tahunId);

                    $pendaftaran = PendaftaranSpmb::create([
                        'nomor_pendaftaran'  => $nomorPendaftaran,
                        'tahun_pelajaran_id' => $tahunId,
                        'level_id'           => $request->level_id,
                        'wali_murid_id'      => $request->wali_murid_id,
                        'nama_lengkap'       => strtoupper(trim((string) $request->nama_lengkap)),
                        'nama_panggilan'     => $request->filled('nama_panggilan') ? ucwords(trim((string) $request->nama_panggilan)) : null,
                        'jenis_kelamin'      => $request->jenis_kelamin,
                        'nik'                => $request->filled('nik') ? trim((string) $request->nik) : null,
                        'nisn'               => $request->filled('nisn') ? trim((string) $request->nisn) : null,
                        'tempat_lahir'       => $request->filled('tempat_lahir') ? strtoupper(trim((string) $request->tempat_lahir)) : null,
                        'tanggal_lahir'      => $request->filled('tanggal_lahir') ? $request->tanggal_lahir : null,
                        'anak_ke'            => $request->filled('anak_ke') ? (int) $request->anak_ke : null,
                        'hub_kel'            => $request->hub_kel,
                        'nik_ayah'           => $request->filled('nik_ayah') ? trim((string) $request->nik_ayah) : null,
                        'nama_ayah'          => $request->filled('nama_ayah') ? strtoupper(trim((string) $request->nama_ayah)) : null,
                        'status_ayah'        => $request->status_ayah ?? 'Hidup',
                        'nik_ibu'            => $request->filled('nik_ibu') ? trim((string) $request->nik_ibu) : null,
                        'nama_ibu'           => $request->filled('nama_ibu') ? strtoupper(trim((string) $request->nama_ibu)) : null,
                        'status_ibu'         => $request->status_ibu ?? 'Hidup',
                        'foto'               => $fotoPath,
                        'status_pendaftaran' => 'Menunggu Verifikasi',
                        'nominal_biaya'      => $nominalBiaya,
                        'status_pembayaran'  => 'Belum Lunas',
                    ]);
                    break;
                } catch (\Illuminate\Database\QueryException $e) {
                    if (($e->errorInfo[1] ?? null) == 1062 && str_contains($e->getMessage(), 'nomor_pendaftaran')) {
                        $attempts++;
                        continue;
                    }
                    throw $e;
                }
            }

            if (!$pendaftaran) {
                throw new \RuntimeException('Gagal menghasilkan nomor pendaftaran unik. Silakan coba lagi.');
            }

            DB::commit();

            $pendaftaran->load(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung']);

            return response()->json([
                'success' => true,
                'message' => 'Pendaftaran SPMB berhasil dikirim! Simpan nomor pendaftaran untuk verifikasi di madrasah.',
                'data'    => $this->formatPendaftaran($pendaftaran),
            ], 201);
        } catch (\Throwable $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal memproses pendaftaran SPMB: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Cek Status Pendaftaran SPMB Publik (by Nomor Pendaftaran, NIK, Nama, atau No. KK)
     */
    public function checkStatus(Request $request)
    {
        $keyword = trim((string) $request->query('keyword', ''));

        if ($keyword === '') {
            return response()->json([
                'success' => false,
                'message' => 'Masukkan Nomor Pendaftaran, No. KK, NIK, atau Nama Calon Murid.',
            ], 422);
        }

        $keywordHash = hash_sensitive($keyword);

        $results = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung'])
            ->where(function ($q) use ($keyword, $keywordHash) {
                $q->where('nomor_pendaftaran', 'like', "%{$keyword}%")
                    ->orWhere('nik_hash', $keywordHash)
                    ->orWhere('nama_lengkap', 'like', "%{$keyword}%")
                    ->orWhereHas('waliMurid', function ($wq) use ($keyword, $keywordHash) {
                        $wq->where('no_kk_hash', $keywordHash)
                            ->orWhere('no_registrasi', $keyword);
                    });
            })
            ->latest()
            ->limit(20)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $results->map(fn($item) => $this->formatPendaftaran($item))->values(),
        ], 200);
    }

    /**
     * Riwayat Pendaftaran SPMB milik Wali Murid yang sedang login (Terautentikasi)
     */
    public function getWaliSpmbList(Request $request)
    {
        $user = $request->user();
        $wali = $user?->waliMurid;

        if (!$wali && $user && str_starts_with((string) $user->username, 'wali_')) {
            $noReg = substr((string) $user->username, 5);
            $wali = WaliMurid::where('no_registrasi', $noReg)->first();
        }

        if (!$wali) {
            return response()->json([
                'success' => false,
                'message' => 'Profil Wali Murid tidak ditemukan.',
            ], 404);
        }

        $wali->load('kampung');

        $list = PendaftaranSpmb::with(['tahunPelajaran', 'level.tingkat', 'waliMurid.kampung'])
            ->where('wali_murid_id', $wali->id)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data'    => [
                'wali'        => $this->formatWaliSummary($wali),
                'pendaftaran' => $list->map(fn($item) => $this->formatPendaftaran($item))->values(),
            ],
        ], 200);
    }

    private function formatWaliSummary(WaliMurid $wali): array
    {
        return [
            'id'                   => $wali->id,
            'no_registrasi'        => $wali->no_registrasi,
            'no_kk'                => $wali->no_kk,
            'kepala_keluarga'      => $wali->kepala_keluarga,
            'nama_kepala_keluarga' => $wali->nama_kepala_keluarga,
            'no_hp'                => $wali->no_hp ?? '',
            'alamat_detail'        => $wali->alamat_detail ?? '',
            'kampung_id'           => $wali->kampung_id,
            'nama_kampung'         => $wali->kampung?->nama_kampung ?? '-',
        ];
    }

    private function formatPendaftaran(PendaftaranSpmb $p): array
    {
        $rincianBiaya = $this->queryBiayaSpmb((int) $p->tahun_pelajaran_id, (int) $p->level_id)
            ->map(fn($b) => [
                'id'                 => $b->id,
                'tahun_pelajaran_id' => (int) $b->tahun_pelajaran_id,
                'kode_tagihan'       => $b->kode_tagihan,
                'nama_tagihan'       => $b->nama_tagihan,
                'nominal'            => (int) $b->nominal,
                'level_id'           => $b->level_id,
            ])
            ->values();

        return [
            'id'                  => $p->id,
            'nomor_pendaftaran'   => $p->nomor_pendaftaran,
            'tahun_pelajaran_id'  => (int) $p->tahun_pelajaran_id,
            'tahun_pelajaran'     => $p->tahunPelajaran
                ? "{$p->tahunPelajaran->nama_hijriyah} H | {$p->tahunPelajaran->nama_masehi} M"
                : '-',
            'level_id'            => $p->level_id,
            'nama_level'          => $p->level?->nama_level ?? '-',
            'nama_tingkat'        => $p->level?->tingkat?->nama_tingkat ?? '-',
            'nama_lengkap'        => $p->nama_lengkap,
            'nama_panggilan'      => $p->nama_panggilan,
            'jenis_kelamin'       => $p->jenis_kelamin,
            'tempat_lahir'        => $p->tempat_lahir,
            'tanggal_lahir'       => $p->tanggal_lahir?->format('Y-m-d'),
            'anak_ke'             => $p->anak_ke,
            'hub_kel'             => $p->hub_kel,
            'nama_ayah'           => $p->nama_ayah,
            'status_ayah'         => $p->status_ayah,
            'nama_ibu'            => $p->nama_ibu,
            'status_ibu'          => $p->status_ibu,
            'foto_url'            => $p->foto_url,
            'status_pendaftaran'  => $p->status_pendaftaran,
            'catatan_admin'       => $p->catatan_admin,
            'nism_diberikan'      => $p->nism_diberikan,
            'nominal_biaya'       => (int) $p->nominal_biaya,
            'rincian_biaya'       => $rincianBiaya,
            'status_pembayaran'   => $p->status_pembayaran,
            'tanggal_daftar'      => $p->created_at?->translatedFormat('d F Y, H:i') . ' WIB',
            'tanggal_verifikasi'  => $p->tanggal_verifikasi?->translatedFormat('d F Y, H:i'),
            'wali_nama'           => $p->waliMurid?->nama_kepala_keluarga ?? '-',
            'wali_no_registrasi'  => $p->waliMurid?->no_registrasi ?? '-',
            'wali_kampung'        => $p->waliMurid?->kampung?->nama_kampung ?? '-',
            'bukti_url'           => url('/spmb/bukti/' . $p->nomor_pendaftaran),
            'bukti_cetak_url'     => url('/spmb/bukti/' . $p->nomor_pendaftaran . '/cetak'),
        ];
    }
}
