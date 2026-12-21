<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\KasRuangan\PembayaranKasRuangan;
use App\Models\KasRuangan\PengaturanKasRuangan;
use App\Models\KasRuangan\PengeluaranKasRuangan;
use App\Models\KasRuangan\SetoranKasRuangan;
use App\Models\Ruangan;
use App\Models\Tabungan\Tabungan;
use App\Models\Tabungan\TransaksiTabungan;
use App\Models\TahunPelajaran;
use App\Models\User;
use App\Repositories\MuridRuanganRepository;
use App\Traits\ResolvesMobileRuanganAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class KasRuanganController extends Controller
{
    use ResolvesMobileRuanganAccess;

    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function getRingkasan(Request $request)
    {
        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruangan = Ruangan::with('level')->find($access['ruangan_sekretaris_id']);
            $accessibleRuangans = collect([$ruangan])->filter();
        } else {
            $ustadz = $user->ustadz;
            $ustadzId = $ustadz->id ?? null;

            // Cari ruangan di mana ustadz ini adalah walinya
            $accessibleRuangans = Ruangan::with('level')
                ->where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                ->where('ustadz_id', $ustadzId)
                ->get();

            if ($accessibleRuangans->isEmpty()) {
                $accessibleRuangans = Ruangan::with('level')
                    ->where('ustadz_id', $ustadzId)
                    ->get();
            }

            if ($request->filled('ruangan_id')) {
                $ruangan = $accessibleRuangans->firstWhere('id', $request->ruangan_id) ?? Ruangan::with('level')->find($request->ruangan_id);
            } else {
                $ruangan = $accessibleRuangans->first();
            }

            if (!$ruangan) {
                // Fallback cari ruangan pertama jika admin / test
                $ruangan = Ruangan::with('level')->first();
            }
        }

        if (!$ruangan) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak terdaftar sebagai Wali Ruangan aktif.'
            ], 404);
        }

        $murids = $this->muridRuanganRepo->getMuridByRuanganAndTahun($ruangan->id, $tahunAktif->id ?? $ruangan->tahun_pelajaran_id, 'Aktif');
        $totalMurid = $murids->count();
        $totalTerkumpul = PembayaranKasRuangan::where('ruangan_id', $ruangan->id)->sum('jumlah_bayar');
        $totalSudahDisetor = SetoranKasRuangan::where('ruangan_id', $ruangan->id)->where('status', 'Diterima')->sum('jumlah_setor');
        $totalMenungguVerifikasi = SetoranKasRuangan::where('ruangan_id', $ruangan->id)->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');
        $totalPengeluaran = PengeluaranKasRuangan::where('ruangan_id', $ruangan->id)->sum('nominal');

        $pengaturan = PengaturanKasRuangan::where('ruangan_id', $ruangan->id)->first();
        $targetLaki = (int) ($pengaturan->nominal_laki ?? 0);
        $targetPerempuan = (int) ($pengaturan->nominal_perempuan ?? 0);

        $totalTargetKas = $murids->reduce(function ($carry, $m) use ($targetLaki, $targetPerempuan) {
            return $carry + (strtoupper($m->jenis_kelamin ?? 'L') === 'P' ? $targetPerempuan : $targetLaki);
        }, 0);

        // Rekening Tabungan Kas Ruangan
        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')
            ->where('ruangan_id', $ruangan->id)
            ->first();

        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $sisaDiTanganWali = max(0, ($totalTerkumpul + $totalDitarik) - $totalSudahDisetor - $totalMenungguVerifikasi - $totalPengeluaran);

        $ruanganList = $accessibleRuangans->map(fn($r) => [
            'id' => $r->id,
            'nama_ruangan' => $r->nama_ruangan,
            'level_nama' => $r->level->nama_level ?? '-',
        ]);

        return response()->json([
            'success' => true,
            'data' => [
                'ruangan_id' => $ruangan->id,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'level_nama' => $ruangan->level->nama_level ?? '-',
                'total_murid' => $totalMurid,
                'total_target_kas' => (int) $totalTargetKas,
                'total_terkumpul' => (int) $totalTerkumpul,
                'total_sudah_disetor' => (int) $totalSudahDisetor,
                'total_menunggu_verifikasi' => (int) $totalMenungguVerifikasi,
                'total_pengeluaran' => (int) $totalPengeluaran,
                'total_ditarik' => (int) $totalDitarik,
                'sisa_di_tangan_wali' => (int) $sisaDiTanganWali,
                'ruangan_list' => $ruanganList,
                'tabungan' => $tabunganKas ? [
                    'id' => $tabunganKas->id,
                    'nomor_rekening' => $tabunganKas->nomor_rekening,
                    'nama_rekening' => $tabunganKas->nama_rekening,
                    'saldo' => (int) $tabunganKas->saldo,
                    'total_setor' => (int) $tabunganKas->total_setor,
                    'total_tarik' => (int) $tabunganKas->total_tarik,
                    'status' => $tabunganKas->status,
                ] : null,
            ]
        ], 200);
    }

    public function getMuridList(Request $request)
    {
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruanganId = $access['ruangan_sekretaris_id'];
        } else {
            $ruanganId = $request->ruangan_id;
        }
        $ruangan = Ruangan::findOrFail($ruanganId);

        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $tahunAktif->id ?? $ruangan->tahun_pelajaran_id;

        $pengaturan = PengaturanKasRuangan::where('ruangan_id', $ruangan->id)->first();
        $targetLaki = $pengaturan->nominal_laki ?? 0;
        $targetPerempuan = $pengaturan->nominal_perempuan ?? 0;

        $murids = $this->muridRuanganRepo->getMuridByRuanganAndTahun($ruangan->id, $tahunId, 'Aktif');

        $bayarData = PembayaranKasRuangan::where('ruangan_id', $ruangan->id)
            ->select('murid_id', DB::raw('SUM(jumlah_bayar) as total_bayar'))
            ->groupBy('murid_id')
            ->pluck('total_bayar', 'murid_id');

        $data = $murids->map(function ($m) use ($targetLaki, $targetPerempuan, $bayarData) {
            $target = ($m->jenis_kelamin === 'P') ? $targetPerempuan : $targetLaki;
            $dibayar = (int) ($bayarData[$m->id] ?? 0);
            $status = ($dibayar >= $target && $target > 0) ? 'Lunas' : 'Belum Lunas';

            return [
                'murid_id' => $m->id,
                'nama' => $m->nama_lengkap ?? $m->nama,
                'nism' => $m->nism ?? '-',
                'jenis_kelamin' => $m->jenis_kelamin ?? 'L',
                'foto' => $m->foto ? asset('storage/' . $m->foto) : null,
                'target_kas' => (int) $target,
                'total_dibayar' => $dibayar,
                'sisa_tunggakan' => max(0, $target - $dibayar),
                'status' => $status,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $data
        ], 200);
    }

    public function simpanBayar(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'ruangan_id' => 'required|exists:ruangans,id',
            'murid_id' => 'required|exists:murids,id',
            'jumlah_bayar' => 'required|numeric|min:1000',
            'tanggal_bayar' => 'required|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input pembayaran kas tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan($user, $access, (int) $request->ruangan_id);
            if ($guard) {
                return $guard;
            }
            $validMurid = $this->muridRuanganRepo
                ->getMuridByRuanganAndTahun((int) $request->ruangan_id, $access['tahun_id'], 'Aktif')
                ->contains('id', (int) $request->murid_id);
            if (!$validMurid) {
                return response()->json([
                    'success' => false,
                    'message' => 'Murid tersebut bukan anggota aktif di ruangan binaan Anda.'
                ], 403);
            }
        }

        $userId = $user->id;

        try {
            PembayaranKasRuangan::create([
                'ruangan_id' => $request->ruangan_id,
                'murid_id' => $request->murid_id,
                'jumlah_bayar' => $request->jumlah_bayar,
                'tanggal_bayar' => $request->tanggal_bayar,
                'diinput_oleh' => $userId,
                'is_disetor' => false,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Pembayaran kas murid berhasil dicatat.'
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mencatat kas: ' . $e->getMessage()
            ], 500);
        }
    }

    public function updateBayar(Request $request, $id)
    {
        $bayar = PembayaranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $bayar->ruangan_id);
        if ($guard) {
            return $guard;
        }

        if ($bayar->is_disetor) {
            return response()->json([
                'success' => false,
                'message' => 'Pembayaran tidak dapat diedit karena sudah disetor ke Bendahara Madrasah.'
            ], 422);
        }

        $validator = Validator::make($request->all(), [
            'jumlah_bayar' => 'required|numeric|min:1000',
            'tanggal_bayar' => 'required|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input edit pembayaran tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $bayar->update([
                'jumlah_bayar' => $request->jumlah_bayar,
                'tanggal_bayar' => $request->tanggal_bayar,
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Catatan pembayaran kas berhasil diperbarui.'
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal memperbarui kas: ' . $e->getMessage()
            ], 500);
        }
    }

    public function hapusBayar(Request $request, $id)
    {
        $bayar = PembayaranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $bayar->ruangan_id);
        if ($guard) {
            return $guard;
        }

        if ($bayar->is_disetor) {
            return response()->json([
                'success' => false,
                'message' => 'Pembayaran tidak dapat dibatalkan karena sudah disetor ke Bendahara Madrasah.'
            ], 422);
        }

        $bayar->delete();

        return response()->json([
            'success' => true,
            'message' => 'Catatan pembayaran kas berhasil dibatalkan.'
        ], 200);
    }

    public function getRiwayatMurid(Request $request, $muridId)
    {
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);
        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access);
            if ($guard) {
                return $guard;
            }
            $validMurid = $this->muridRuanganRepo
                ->getMuridByRuanganAndTahun($access['ruangan_sekretaris_id'], $access['tahun_id'], 'Aktif')
                ->contains('id', (int) $muridId);
            if (!$validMurid) {
                return response()->json([
                    'success' => false,
                    'message' => 'Akses ditolak! Murid tidak berada di ruangan binaan Anda.'
                ], 403);
            }
        }

        $riwayat = PembayaranKasRuangan::where('murid_id', $muridId)
            ->when($isSekretaris, fn($q) => $q->where('ruangan_id', $access['ruangan_sekretaris_id']))
            ->latest('tanggal_bayar')
            ->latest('id')
            ->get();

        $data = $riwayat->map(function ($r) {
            $tgl = $r->tanggal_bayar;
            $hariTanggal = null;
            if ($tgl) {
                try {
                    $carbon = Carbon::parse($tgl)->locale('id');
                    $hariTanggal = $carbon->isoFormat('dddd, D MMMM YYYY');
                } catch (\Exception $e) {
                }
            }

            return [
                'id' => $r->id,
                'tanggal_bayar' => is_string($r->tanggal_bayar) ? $r->tanggal_bayar : ($r->tanggal_bayar?->format('Y-m-d') ?? date('Y-m-d')),
                'hari_tanggal' => $hariTanggal ?? ($r->tanggal_bayar ? (string)$r->tanggal_bayar : date('Y-m-d')),
                'jumlah_bayar' => (int) $r->jumlah_bayar,
                'is_disetor' => (bool) $r->is_disetor,
                'keterangan_status' => $r->is_disetor ? 'Terkunci (Sudah disetor ke Bendahara)' : 'Belum Disetor (Bisa diedit/dihapus)',
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $data
        ], 200);
    }

    // =========================================================================
    // SETORAN KAS KE TABUNGAN MADRASAH
    // =========================================================================

    public function getRiwayatSetoran(Request $request)
    {
        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruanganId = $access['ruangan_sekretaris_id'];
        } else {
            $ustadzId = $user->ustadz->id ?? null;
            $ruanganId = $request->ruangan_id;
            if (!$ruanganId) {
                $ruangan = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                    ->where('ustadz_id', $ustadzId)
                    ->first();
                $ruanganId = $ruangan->id ?? Ruangan::first()?->id;
            }
        }

        if (!$ruanganId) {
            return response()->json([
                'success' => false,
                'message' => 'Ruangan tidak ditemukan.'
            ], 404);
        }

        $ruangan = Ruangan::with('level')->findOrFail($ruanganId);

        $setorans = SetoranKasRuangan::with(['penyetor.ustadz', 'penerima.ustadz', 'verifikator.ustadz', 'transaksiTabungan'])
            ->where('ruangan_id', $ruanganId)
            ->latest('tanggal_setor')
            ->latest('id')
            ->get();

        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = $setorans->where('status', 'Diterima')->sum('jumlah_setor');
        $menunggu = $setorans->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');

        // Rekening Tabungan Kas Ruangan
        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')
            ->where('ruangan_id', $ruanganId)
            ->first();

        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $totalPengeluaran = PengeluaranKasRuangan::where('ruangan_id', $ruanganId)->sum('nominal');
        $diWali = max(0, ($terkumpul + $totalDitarik) - $disetor - $menunggu - $totalPengeluaran);

        $list = $setorans->map(function ($s) {
            $tgl = $s->tanggal_setor;
            $hariTanggal = null;
            if ($tgl) {
                try {
                    $carbon = Carbon::parse($tgl)->locale('id');
                    $hariTanggal = $carbon->isoFormat('dddd, D MMMM YYYY');
                } catch (\Exception $e) {
                }
            }

            return [
                'id' => $s->id,
                'ruangan_id' => $s->ruangan_id,
                'tanggal_setor' => is_string($s->tanggal_setor) ? $s->tanggal_setor : ($s->tanggal_setor?->format('Y-m-d') ?? date('Y-m-d')),
                'hari_tanggal' => $hariTanggal ?? ($s->tanggal_setor ? (string)$s->tanggal_setor : date('Y-m-d')),
                'jumlah_setor' => (int) $s->jumlah_setor,
                'status' => $s->status ?? 'Menunggu Verifikasi',
                'catatan_verifikasi' => $s->catatan_verifikasi,
                'diverifikasi_oleh_nama' => $s->verifikator?->ustadz?->nama_lengkap ?? $s->verifikator?->name,
                'diverifikasi_pada' => $s->diverifikasi_pada ? $s->diverifikasi_pada->format('d-m-Y H:i') : null,
                'keterangan' => $s->keterangan ?? '-',
                'penerima_id' => $s->penerima_id,
                'penerima_nama' => $s->penerima?->ustadz?->nama_lengkap ?? $s->penerima?->name ?? 'Petugas Tabungan',
                'disetor_oleh_nama' => $s->penyetor?->ustadz?->nama_lengkap ?? $s->penyetor?->name ?? 'Wali Ruangan',
                'can_edit' => ($s->status ?? 'Menunggu Verifikasi') === 'Menunggu Verifikasi',
                'can_delete' => ($s->status ?? 'Menunggu Verifikasi') === 'Menunggu Verifikasi',
            ];
        });

        // Riwayat Penarikan dari Tabungan Kas Ruangan
        $penarikanList = [];
        if ($tabunganKas) {
            $penarikans = TransaksiTabungan::with(['petugas.ustadz', 'kategoriPenarikan'])
                ->where('tabungan_id', $tabunganKas->id)
                ->where('jenis_transaksi', 'Tarik')
                ->latest('tanggal')
                ->latest('id')
                ->get();

            $penarikanList = $penarikans->map(function ($p) {
                $tgl = $p->tanggal;
                $hariTanggal = null;
                if ($tgl) {
                    try {
                        $carbon = Carbon::parse($tgl)->locale('id');
                        $hariTanggal = $carbon->isoFormat('dddd, D MMMM YYYY');
                    } catch (\Exception $e) {
                    }
                }

                return [
                    'id' => $p->id,
                    'kode_transaksi' => $p->kode_transaksi,
                    'tanggal' => is_string($p->tanggal) ? $p->tanggal : ($p->tanggal?->format('Y-m-d') ?? date('Y-m-d')),
                    'hari_tanggal' => $hariTanggal ?? ($p->tanggal ? (string)$p->tanggal : date('Y-m-d')),
                    'nominal' => (int) ($p->nominal_bersih ?? $p->nominal_kotor ?? $p->nominal ?? 0),
                    'keterangan' => $p->keterangan ?? '-',
                    'kategori' => $p->kategoriPenarikan?->nama ?? 'Penarikan Kas',
                    'petugas_nama' => $p->petugas?->ustadz?->nama_lengkap ?? $p->petugas?->name ?? 'Petugas Tabungan',
                ];
            })->values()->all();
        }

        return response()->json([
            'success' => true,
            'data' => [
                'ruangan_id' => $ruangan->id,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'level_nama' => $ruangan->level->nama_level ?? '-',
                'total_terkumpul' => (int) $terkumpul,
                'total_disetor' => (int) $disetor,
                'total_menunggu_verifikasi' => (int) $menunggu,
                'total_pengeluaran' => (int) $totalPengeluaran,
                'total_ditarik' => (int) $totalDitarik,
                'sisa_di_tangan_wali' => (int) $diWali,
                'tabungan' => $tabunganKas ? [
                    'id' => $tabunganKas->id,
                    'nomor_rekening' => $tabunganKas->nomor_rekening,
                    'nama_rekening' => $tabunganKas->nama_rekening,
                    'saldo' => (int) $tabunganKas->saldo,
                    'total_setor' => (int) $tabunganKas->total_setor,
                    'total_tarik' => (int) $tabunganKas->total_tarik,
                ] : null,
                'list' => $list,
                'penarikan_list' => $penarikanList,
            ]
        ], 200);
    }

    public function getPenerimaList(Request $request)
    {
        $users = User::role(['administrator', 'staff', 'petugas-tabungan', 'bendahara'])->get();
        if ($users->isEmpty()) {
            $users = User::all();
        }

        $data = $users->map(fn($u) => [
            'id' => $u->id,
            'name' => $u->ustadz?->nama_lengkap ?? $u->name,
            'username' => $u->username,
            'role' => $u->getRoleNames()->first() ?? 'Petugas Tabungan / Staf',
        ]);

        return response()->json([
            'success' => true,
            'data' => $data
        ], 200);
    }

    public function simpanSetoran(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'ruangan_id' => 'required|exists:ruangans,id',
            'jumlah_setor' => 'required|numeric|min:1000',
            'tanggal_setor' => 'required|date',
            'penerima_id' => 'nullable|exists:users,id',
            'keterangan' => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input setoran kas tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $request->ruangan_id);
        if ($guard) {
            return $guard;
        }

        $ruanganId = $request->ruangan_id;
        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Diterima')->sum('jumlah_setor');
        $menunggu = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');

        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')->where('ruangan_id', $ruanganId)->first();
        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $totalPengeluaran = PengeluaranKasRuangan::where('ruangan_id', $ruanganId)->sum('nominal');
        $diWali = max(0, ($terkumpul + $totalDitarik) - $disetor - $menunggu - $totalPengeluaran);

        if ($request->jumlah_setor > $diWali) {
            return response()->json([
                'success' => false,
                'message' => 'Jumlah setoran (' . number_format($request->jumlah_setor, 0, ',', '.') . ') melebihi sisa uang kas fisik di tangan Wali (' . number_format($diWali, 0, ',', '.') . ').'
            ], 422);
        }

        $userId = $request->user()->id;
        $penerimaId = $request->penerima_id;
        if (!$penerimaId) {
            $admin = User::role(['administrator', 'staff', 'petugas-tabungan'])->first() ?? User::first();
            $penerimaId = $admin->id ?? $userId;
        }

        DB::beginTransaction();
        try {
            $setoran = SetoranKasRuangan::create([
                'ruangan_id' => $ruanganId,
                'disetor_oleh' => $userId,
                'penerima_id' => $penerimaId,
                'tanggal_setor' => $request->tanggal_setor,
                'jumlah_setor' => $request->jumlah_setor,
                'keterangan' => $request->keterangan,
                'status' => 'Menunggu Verifikasi',
            ]);

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Alhamdulillah, pengajuan setoran kas ke Tabungan Madrasah berhasil dicatat. Menunggu verifikasi petugas tabungan.',
                'data' => [
                    'id' => $setoran->id,
                    'status' => $setoran->status,
                ]
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal mencatat setoran: ' . $e->getMessage()
            ], 500);
        }
    }

    public function updateSetoran(Request $request, $id)
    {
        $setoran = SetoranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $setoran->ruangan_id);
        if ($guard) {
            return $guard;
        }

        if ($setoran->status !== 'Menunggu Verifikasi') {
            return response()->json([
                'success' => false,
                'message' => 'Setoran tidak dapat diubah karena statusnya sudah ' . $setoran->status . '.'
            ], 422);
        }

        $validator = Validator::make($request->all(), [
            'jumlah_setor' => 'required|numeric|min:1000',
            'tanggal_setor' => 'required|date',
            'penerima_id' => 'nullable|exists:users,id',
            'keterangan' => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input update setoran tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $ruanganId = $setoran->ruangan_id;
        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Diterima')->sum('jumlah_setor');
        $menungguLain = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Menunggu Verifikasi')->where('id', '!=', $id)->sum('jumlah_setor');

        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')->where('ruangan_id', $ruanganId)->first();
        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $totalPengeluaran = PengeluaranKasRuangan::where('ruangan_id', $ruanganId)->sum('nominal');
        $diWali = max(0, ($terkumpul + $totalDitarik) - $disetor - $menungguLain - $totalPengeluaran);

        if ($request->jumlah_setor > $diWali) {
            return response()->json([
                'success' => false,
                'message' => 'Jumlah setoran baru (' . number_format($request->jumlah_setor, 0, ',', '.') . ') melebihi total kas di tangan Wali (' . number_format($diWali, 0, ',', '.') . ').'
            ], 422);
        }

        DB::beginTransaction();
        try {
            $setoran->update([
                'tanggal_setor' => $request->tanggal_setor,
                'jumlah_setor' => $request->jumlah_setor,
                'penerima_id' => $request->penerima_id ?? $setoran->penerima_id,
                'keterangan' => $request->keterangan,
            ]);

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Pengajuan setoran kas berhasil diperbarui!'
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal memperbarui setoran: ' . $e->getMessage()
            ], 422);
        }
    }

    public function hapusSetoran(Request $request, $id)
    {
        $setoran = SetoranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $setoran->ruangan_id);
        if ($guard) {
            return $guard;
        }

        if ($setoran->status !== 'Menunggu Verifikasi') {
            return response()->json([
                'success' => false,
                'message' => 'Setoran tidak dapat dibatalkan karena statusnya sudah ' . $setoran->status . '.'
            ], 422);
        }

        DB::beginTransaction();
        try {
            $setoran->delete();
            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Pengajuan setoran kas berhasil dibatalkan.'
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal membatalkan setoran: ' . $e->getMessage()
            ], 500);
        }
    }

    private function kunciCicilan($ruanganId, $nominal)
    {
        $sisa = $nominal;
        $cicilans = PembayaranKasRuangan::where('ruangan_id', $ruanganId)
            ->where('is_disetor', false)
            ->orderBy('tanggal_bayar', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        foreach ($cicilans as $c) {
            if ($sisa >= $c->jumlah_bayar) {
                $c->update(['is_disetor' => true]);
                $sisa -= $c->jumlah_bayar;
            } else {
                break;
            }
        }
    }

    private function bukaKunciCicilan($ruanganId, $nominal)
    {
        $sisaRefund = $nominal;
        // Ambil data yang dikunci, urutkan dari yang PALING BARU (Reverse FIFO)
        $cicilansTerkunci = PembayaranKasRuangan::where('ruangan_id', $ruanganId)
            ->where('is_disetor', true)
            ->orderBy('tanggal_bayar', 'desc')
            ->orderBy('id', 'desc')
            ->get();

        foreach ($cicilansTerkunci as $c) {
            if ($sisaRefund >= $c->jumlah_bayar) {
                $c->update(['is_disetor' => false]);
                $sisaRefund -= $c->jumlah_bayar;
            } else {
                break;
            }
        }
    }

    /**
     * Ambil Pengaturan Nominal Kas Ruangan Khusus Wali Ruangan
     */
    public function getPengaturan(Request $request)
    {
        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruangan = Ruangan::find($access['ruangan_sekretaris_id']);
        } else {
            $ustadz = $user->ustadz;
            $ustadzId = $ustadz->id ?? null;

            if ($request->filled('ruangan_id')) {
                $ruangan = Ruangan::find($request->ruangan_id);
            } else {
                // Cari ruangan di mana ustadz ini adalah walinya
                $ruangan = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                    ->where('ustadz_id', $ustadzId)
                    ->first();

                if (!$ruangan) {
                    $ruangan = Ruangan::where('ustadz_id', $ustadzId)->first();
                }
            }
        }

        if (!$ruangan) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak terdaftar sebagai Wali Ruangan aktif.'
            ], 403);
        }

        $pengaturan = PengaturanKasRuangan::firstOrCreate(
            ['ruangan_id' => $ruangan->id],
            [
                'nominal_laki' => 0,
                'nominal_perempuan' => 0,
            ]
        );

        return response()->json([
            'success' => true,
            'data' => [
                'ruangan_id' => $ruangan->id,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'nominal_laki' => (int) $pengaturan->nominal_laki,
                'nominal_perempuan' => (int) $pengaturan->nominal_perempuan,
            ]
        ], 200);
    }

    /**
     * Update Pengaturan Nominal Kas Ruangan Khusus Wali Ruangan
     */
    public function updatePengaturan(Request $request)
    {
        $user = $request->user();
        $ustadz = $user->ustadz;
        $ustadzId = $ustadz->id ?? null;

        $validator = Validator::make($request->all(), [
            'ruangan_id' => 'nullable|exists:ruangans,id',
            'nominal_laki' => 'required|integer|min:0',
            'nominal_perempuan' => 'required|integer|min:0',
        ], [
            'nominal_laki.required' => 'Nominal murid putra wajib diisi.',
            'nominal_perempuan.required' => 'Nominal murid putri wajib diisi.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors()
            ], 422);
        }

        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruanganId = $access['ruangan_sekretaris_id'];
        } else {
            $ruanganId = $request->ruangan_id;
            if (!$ruanganId) {
                $ruangan = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                    ->where('ustadz_id', $ustadzId)
                    ->first();
                $ruanganId = $ruangan->id ?? null;
            }
        }

        if (!$ruanganId) {
            return response()->json([
                'success' => false,
                'message' => 'Ruangan binaan tidak ditemukan.'
            ], 404);
        }

        $pengaturan = PengaturanKasRuangan::updateOrCreate(
            ['ruangan_id' => $ruanganId],
            [
                'nominal_laki' => $request->nominal_laki,
                'nominal_perempuan' => $request->nominal_perempuan,
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Pengaturan nominal kas ruangan berhasil diperbarui.',
            'data' => [
                'ruangan_id' => $pengaturan->ruangan_id,
                'nominal_laki' => (int) $pengaturan->nominal_laki,
                'nominal_perempuan' => (int) $pengaturan->nominal_perempuan,
            ]
        ], 200);
    }

    // =========================================================================
    // PENGELUARAN KAS RUANGAN (OPERASIONAL / SARANA KELAS)
    // =========================================================================

    public function getRiwayatPengeluaran(Request $request)
    {
        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        if ($this->isActingAsSekretaris($user, $access)) {
            $guard = $this->guardSekretarisRuangan(
                $user,
                $access,
                $request->filled('ruangan_id') ? (int) $request->ruangan_id : null
            );
            if ($guard) {
                return $guard;
            }
            $ruanganId = $access['ruangan_sekretaris_id'];
        } else {
            $ustadzId = $user->ustadz->id ?? null;
            $ruanganId = $request->ruangan_id;
            if (!$ruanganId) {
                $ruangan = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                    ->where('ustadz_id', $ustadzId)
                    ->first();
                $ruanganId = $ruangan->id ?? Ruangan::first()?->id;
            }
        }

        if (!$ruanganId) {
            return response()->json([
                'success' => false,
                'message' => 'Ruangan tidak ditemukan.'
            ], 404);
        }

        $ruangan = Ruangan::with('level')->findOrFail($ruanganId);

        $pengeluarans = PengeluaranKasRuangan::with(['pencatat.ustadz'])
            ->where('ruangan_id', $ruanganId)
            ->latest('tanggal_pengeluaran')
            ->latest('id')
            ->get();

        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Diterima')->sum('jumlah_setor');
        $menunggu = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');

        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')
            ->where('ruangan_id', $ruanganId)
            ->first();

        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $totalPengeluaran = $pengeluarans->sum('nominal');
        $diWali = max(0, ($terkumpul + $totalDitarik) - $disetor - $menunggu - $totalPengeluaran);

        $list = $pengeluarans->map(function ($p) {
            $tgl = $p->tanggal_pengeluaran;
            $hariTanggal = null;
            if ($tgl) {
                try {
                    $carbon = Carbon::parse($tgl)->locale('id');
                    $hariTanggal = $carbon->isoFormat('dddd, D MMMM YYYY');
                } catch (\Exception $e) {
                }
            }

            return [
                'id' => $p->id,
                'ruangan_id' => $p->ruangan_id,
                'judul' => $p->judul,
                'kategori' => $p->kategori ?? 'Operasional',
                'nominal' => (int) $p->nominal,
                'tanggal_pengeluaran' => is_string($p->tanggal_pengeluaran) ? $p->tanggal_pengeluaran : ($p->tanggal_pengeluaran?->format('Y-m-d') ?? date('Y-m-d')),
                'hari_tanggal' => $hariTanggal ?? ($p->tanggal_pengeluaran ? (string)$p->tanggal_pengeluaran : date('Y-m-d')),
                'keterangan' => $p->keterangan ?? '-',
                'bukti_nota' => $p->bukti_nota ? asset('storage/' . $p->bukti_nota) : null,
                'diinput_oleh_nama' => $p->pencatat?->ustadz?->nama_lengkap ?? $p->pencatat?->name ?? 'Wali Ruangan',
                'can_edit' => true,
                'can_delete' => true,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => [
                'ruangan_id' => $ruangan->id,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'level_nama' => $ruangan->level->nama_level ?? '-',
                'total_terkumpul' => (int) $terkumpul,
                'total_disetor' => (int) $disetor,
                'total_menunggu_verifikasi' => (int) $menunggu,
                'total_pengeluaran' => (int) $totalPengeluaran,
                'total_ditarik' => (int) $totalDitarik,
                'sisa_di_tangan_wali' => (int) $diWali,
                'list' => $list,
            ]
        ], 200);
    }

    public function simpanPengeluaran(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'ruangan_id' => 'required|exists:ruangans,id',
            'judul' => 'required|string|max:255',
            'nominal' => 'required|numeric|min:1000',
            'tanggal_pengeluaran' => 'required|date',
            'kategori' => 'nullable|string|max:100',
            'keterangan' => 'nullable|string|max:1000',
            'bukti_nota' => 'nullable|image|max:5120',
        ], [
            'judul.required' => 'Keperluan/judul pengeluaran wajib diisi.',
            'nominal.required' => 'Nominal pengeluaran wajib diisi.',
            'nominal.min' => 'Nominal pengeluaran minimal Rp 1.000.',
            'tanggal_pengeluaran.required' => 'Tanggal pengeluaran wajib diisi.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input pengeluaran kas tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $request->ruangan_id);
        if ($guard) {
            return $guard;
        }

        $ruanganId = $request->ruangan_id;
        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Diterima')->sum('jumlah_setor');
        $menunggu = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');
        $totalPengeluaran = PengeluaranKasRuangan::where('ruangan_id', $ruanganId)->sum('nominal');

        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')->where('ruangan_id', $ruanganId)->first();
        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $diWali = max(0, ($terkumpul + $totalDitarik) - $disetor - $menunggu - $totalPengeluaran);

        if ($request->nominal > $diWali) {
            return response()->json([
                'success' => false,
                'message' => 'Nominal pengeluaran (' . number_format($request->nominal, 0, ',', '.') . ') melebihi sisa uang kas fisik di tangan Wali (' . number_format($diWali, 0, ',', '.') . ').'
            ], 422);
        }

        $userId = $request->user()->id;
        $buktiPath = null;
        if ($request->hasFile('bukti_nota')) {
            $buktiPath = $request->file('bukti_nota')->store('pengeluaran_kas_ruangan', 'public');
        }

        DB::beginTransaction();
        try {
            $pengeluaran = PengeluaranKasRuangan::create([
                'ruangan_id' => $ruanganId,
                'judul' => $request->judul,
                'kategori' => $request->kategori ?? 'Operasional',
                'nominal' => $request->nominal,
                'tanggal_pengeluaran' => $request->tanggal_pengeluaran,
                'keterangan' => $request->keterangan,
                'bukti_nota' => $buktiPath,
                'diinput_oleh' => $userId,
            ]);

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Pengeluaran kas ruangan berhasil dicatat.',
                'data' => [
                    'id' => $pengeluaran->id,
                    'judul' => $pengeluaran->judul,
                    'nominal' => (int) $pengeluaran->nominal,
                    'bukti_nota' => $pengeluaran->bukti_nota ? asset('storage/' . $pengeluaran->bukti_nota) : null,
                ]
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            if ($buktiPath && Storage::disk('public')->exists($buktiPath)) {
                Storage::disk('public')->delete($buktiPath);
            }
            return response()->json([
                'success' => false,
                'message' => 'Gagal mencatat pengeluaran: ' . $e->getMessage()
            ], 500);
        }
    }

    public function updatePengeluaran(Request $request, $id)
    {
        $pengeluaran = PengeluaranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $pengeluaran->ruangan_id);
        if ($guard) {
            return $guard;
        }

        $validator = Validator::make($request->all(), [
            'judul' => 'required|string|max:255',
            'nominal' => 'required|numeric|min:1000',
            'tanggal_pengeluaran' => 'required|date',
            'kategori' => 'nullable|string|max:100',
            'keterangan' => 'nullable|string|max:1000',
            'bukti_nota' => 'nullable|image|max:5120',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input edit pengeluaran tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $ruanganId = $pengeluaran->ruangan_id;
        $terkumpul = PembayaranKasRuangan::where('ruangan_id', $ruanganId)->sum('jumlah_bayar');
        $disetor = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Diterima')->sum('jumlah_setor');
        $menunggu = SetoranKasRuangan::where('ruangan_id', $ruanganId)->where('status', 'Menunggu Verifikasi')->sum('jumlah_setor');
        $pengeluaranLain = PengeluaranKasRuangan::where('ruangan_id', $ruanganId)->where('id', '!=', $id)->sum('nominal');

        $tabunganKas = Tabungan::where('jenis_nasabah', 'Kas Ruangan')->where('ruangan_id', $ruanganId)->first();
        $totalDitarik = $tabunganKas ? (float) $tabunganKas->total_tarik : 0;
        $diWaliTersedia = max(0, ($terkumpul + $totalDitarik) - $disetor - $menunggu - $pengeluaranLain);

        if ($request->nominal > $diWaliTersedia) {
            return response()->json([
                'success' => false,
                'message' => 'Nominal pengeluaran baru (' . number_format($request->nominal, 0, ',', '.') . ') melebihi sisa uang kas fisik di tangan Wali (' . number_format($diWaliTersedia, 0, ',', '.') . ').'
            ], 422);
        }

        DB::beginTransaction();
        try {
            $buktiPath = $pengeluaran->bukti_nota;
            if ($request->hasFile('bukti_nota')) {
                if ($pengeluaran->bukti_nota && Storage::disk('public')->exists($pengeluaran->bukti_nota)) {
                    Storage::disk('public')->delete($pengeluaran->bukti_nota);
                }
                $buktiPath = $request->file('bukti_nota')->store('pengeluaran_kas_ruangan', 'public');
            }

            $pengeluaran->update([
                'judul' => $request->judul,
                'kategori' => $request->kategori ?? $pengeluaran->kategori,
                'nominal' => $request->nominal,
                'tanggal_pengeluaran' => $request->tanggal_pengeluaran,
                'keterangan' => $request->keterangan,
                'bukti_nota' => $buktiPath,
            ]);

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Catatan pengeluaran kas berhasil diperbarui!',
                'data' => [
                    'id' => $pengeluaran->id,
                    'judul' => $pengeluaran->judul,
                    'nominal' => (int) $pengeluaran->nominal,
                    'bukti_nota' => $pengeluaran->bukti_nota ? asset('storage/' . $pengeluaran->bukti_nota) : null,
                ]
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal memperbarui pengeluaran: ' . $e->getMessage()
            ], 500);
        }
    }

    public function hapusPengeluaran(Request $request, $id)
    {
        $pengeluaran = PengeluaranKasRuangan::findOrFail($id);
        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $guard = $this->guardSekretarisRuangan($user, $access, (int) $pengeluaran->ruangan_id);
        if ($guard) {
            return $guard;
        }

        DB::beginTransaction();
        try {
            if ($pengeluaran->bukti_nota && Storage::disk('public')->exists($pengeluaran->bukti_nota)) {
                Storage::disk('public')->delete($pengeluaran->bukti_nota);
            }

            $pengeluaran->delete();
            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Pengeluaran kas ruangan berhasil dihapus.'
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghapus pengeluaran: ' . $e->getMessage()
            ], 500);
        }
    }
}
