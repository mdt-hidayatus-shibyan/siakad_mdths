<?php

namespace App\Models\Ikhtibar;

use App\Models\TagihanWaliMurid;
use App\Models\TahunPelajaran;
use App\Models\WaliMurid;
use App\Models\User;
use App\Models\PembayaranTagihan;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PembayaranTagihanIkhtibar extends Model
{
    use HasFactory;

    protected $table = 'pembayaran_tagihan_ikhtibars';

    protected $fillable = [
        'tagihan_wali_murid_id',
        'kegiatan_ikhtibar_id',
        'tahun_pelajaran_id',
        'wali_murid_id',
        'no_transaksi',
        'metode_pembayaran',
        'tipe_pembayaran',
        'termin_ke',
        'nominal_tagihan',
        'nominal_bayar',
        'sisa_tagihan',
        'tanggal_bayar',
        'nomor_tabungan',
        'nama_nasabah',
        'ruangan_nasabah',
        'is_verified',
        'verified_at',
        'verified_by_id',
        'pembayaran_tagihan_id',
        'diterima_oleh_id',
        'nama_penyetor',
        'catatan',
    ];

    protected $casts = [
        'termin_ke'       => 'integer',
        'nominal_tagihan' => 'integer',
        'nominal_bayar'   => 'integer',
        'sisa_tagihan'    => 'integer',
        'tanggal_bayar'   => 'date',
        'is_verified'     => 'boolean',
        'verified_at'     => 'datetime',
    ];

    /**
     * Relasi ke Tagihan Wali Murid (KK)
     */
    public function tagihanWaliMurid()
    {
        return $this->belongsTo(TagihanWaliMurid::class, 'tagihan_wali_murid_id');
    }

    /**
     * Relasi ke Master Kegiatan Ikhtibar
     */
    public function kegiatanIkhtibar()
    {
        return $this->belongsTo(KegiatanIkhtibar::class, 'kegiatan_ikhtibar_id');
    }

    /**
     * Relasi ke Tahun Pelajaran
     */
    public function tahunPelajaran()
    {
        return $this->belongsTo(TahunPelajaran::class, 'tahun_pelajaran_id');
    }

    /**
     * Relasi ke Wali Murid (Kepala Keluarga)
     */
    public function waliMurid()
    {
        return $this->belongsTo(WaliMurid::class, 'wali_murid_id');
    }

    /**
     * Relasi ke User Petugas yang menerima
     */
    public function diterimaOleh()
    {
        return $this->belongsTo(User::class, 'diterima_oleh_id');
    }

    /**
     * Relasi ke User yang memverifikasi potong tabungan
     */
    public function verifiedBy()
    {
        return $this->belongsTo(User::class, 'verified_by_id');
    }

    /**
     * Relasi ke Kwitansi Utama Pembayaran Tagihan
     */
    public function pembayaranTagihan()
    {
        return $this->belongsTo(PembayaranTagihan::class, 'pembayaran_tagihan_id');
    }

    /**
     * Label Termin
     */
    public function getLabelTerminAttribute(): string
    {
        if ($this->tipe_pembayaran === 'Lunas' && $this->termin_ke === 1) {
            return 'Lunas Sekaligus';
        }
        return "Cicilan ke-{$this->termin_ke} (Maks. 3x)";
    }

    /**
     * Rekapitulasi penerimaan tagihan Ikhtibar per petugas BPH dan Administrator/Potong Tabungan.
     * Aturan konsisten dengan Dashboard & API Kasir Ikhtibar:
     * - Pembayaran metode Potong Tabungan (atau yang memiliki nomor_tabungan) diatribusikan ke Administrator.
     * - Pembayaran tunai/transfer yang diterima petugas BPH dihitung ke masing-masing petugas BPH.
     */
    public static function rekapPenerimaanBph(int $tahunId, ?int $kegiatanId = null): array
    {
        $bphQuery = PanitiaIkhtibar::where('kelompok_jabatan', 'BPH')
            ->with(['ustadz.user']);

        if ($kegiatanId) {
            $bphQuery->where('kegiatan_ikhtibar_id', $kegiatanId);
        } else {
            $bphQuery->where('tahun_pelajaran_id', $tahunId);
        }

        $bphList = $bphQuery->get();

        $bphUserMap = [];
        foreach ($bphList as $bp) {
            if ($bp->ustadz?->user_id) {
                $bphUserMap[$bp->ustadz->user_id] = [
                    'jabatan' => $bp->jabatan,
                    'nama'    => $bp->nama_tampil,
                ];
            }
        }

        $adminUser = User::whereHas('roles', function ($q) {
            $q->where('name', 'administrator');
        })->first() ?? User::first();
        $adminUserId = $adminUser?->id;

        $pembayarans = static::where('tahun_pelajaran_id', $tahunId)
            ->with(['diterimaOleh.ustadz'])
            ->get();

        $groups = [];
        $tabunganVerifiedNominal = 0.0;
        $tabunganVerifiedCount = 0;
        $tabunganPendingNominal = 0.0;
        $tabunganPendingCount = 0;

        foreach ($pembayarans as $p) {
            $isTabungan = in_array($p->metode_pembayaran, [
                'Potong Tabungan',
                'Tabungan Murid',
                'Tabungan Santri',
                'Potong Tabungan Manual',
            ], true) || !empty($p->nomor_tabungan);

            $nominal = (float) $p->nominal_bayar;

            if ($isTabungan) {
                if ($p->is_verified) {
                    $tabunganVerifiedNominal += $nominal;
                    $tabunganVerifiedCount++;
                } else {
                    $tabunganPendingNominal += $nominal;
                    $tabunganPendingCount++;
                }
            }

            $effectiveUserId = $isTabungan ? $adminUserId : $p->diterima_oleh_id;
            $effectiveKey = $effectiveUserId ?? 0;

            if (!isset($groups[$effectiveKey])) {
                $user = ($effectiveUserId && $effectiveUserId == $adminUserId)
                    ? $adminUser
                    : $p->diterimaOleh;

                $isUserAdmin = ($effectiveKey === $adminUserId) || ($effectiveKey === 0)
                    || ($user && method_exists($user, 'hasAnyRole') && $user->hasAnyRole(['administrator', 'staff']));

                $jabatan = $isUserAdmin
                    ? 'Administrator'
                    : ($bphUserMap[$effectiveUserId]['jabatan'] ?? 'BPH Panitia');

                $nama = $isUserAdmin
                    ? ($user?->name ?? 'Administrator')
                    : ($bphUserMap[$effectiveUserId]['nama'] ?? ($user?->ustadz?->nama_lengkap ?? ($user?->name ?? 'Kasir BPH')));

                $groups[$effectiveKey] = [
                    'user_id'           => $effectiveUserId,
                    'nama'              => $nama,
                    'jabatan'           => $jabatan,
                    'is_admin'          => $isUserAdmin,
                    'total_transaksi'   => 0,
                    'total_nominal'     => 0.0,
                    'nominal_tunai'     => 0.0,
                    'nominal_tabungan'  => 0.0,
                    'nominal_sah'       => 0.0,
                    'distribusi_keluar' => 0.0,
                    'tarik_kas_masuk'   => 0.0,
                    'sisa_uang'         => 0.0,
                ];
            }

            $groups[$effectiveKey]['total_transaksi'] += 1;
            $groups[$effectiveKey]['total_nominal'] += $nominal;
            if ($isTabungan) {
                $groups[$effectiveKey]['nominal_tabungan'] += $nominal;
                if ($p->is_verified) {
                    $groups[$effectiveKey]['nominal_sah'] += $nominal;
                }
            } else {
                $groups[$effectiveKey]['nominal_tunai'] += $nominal;
                $groups[$effectiveKey]['nominal_sah'] += $nominal;
            }
        }

        // Ambil distribusi anggaran keluar (Penyaluran Pagu) & pengembalian kas fisik masuk (Penarikan Sisa Kas)
        $penyaluranQuery = PenyaluranDanaIkhtibar::with(['disalurkanOleh.ustadz.user', 'penerima.ustadz.user'])
            ->whereIn('jenis_transaksi', ['Penyaluran Pagu', 'Penarikan Sisa Kas']);

        if ($kegiatanId) {
            $penyaluranQuery->where('kegiatan_ikhtibar_id', $kegiatanId);
        } else {
            $kegiatanIds = KegiatanIkhtibar::where('tahun_pelajaran_id', $tahunId)->pluck('id');
            $penyaluranQuery->whereIn('kegiatan_ikhtibar_id', $kegiatanIds);
        }

        $ensureAdminGroup = static function () use (&$groups, $adminUserId, $adminUser) {
            $adminKey = $adminUserId ?? 0;
            if (!isset($groups[$adminKey])) {
                $groups[$adminKey] = [
                    'user_id'           => $adminUserId,
                    'nama'              => $adminUser?->name ?? 'Administrator',
                    'jabatan'           => 'Administrator',
                    'is_admin'          => true,
                    'total_transaksi'   => 0,
                    'total_nominal'     => 0.0,
                    'nominal_tunai'     => 0.0,
                    'nominal_tabungan'  => 0.0,
                    'nominal_sah'       => 0.0,
                    'distribusi_keluar' => 0.0,
                    'tarik_kas_masuk'   => 0.0,
                    'sisa_uang'         => 0.0,
                ];
            }
            return $adminKey;
        };

        $ensureGroupForPanitia = static function ($panitia, $fallbackKey) use (&$groups, $adminUserId, $adminUser, $bphUserMap, $ensureAdminGroup) {
            if (!$panitia) {
                return $ensureAdminGroup();
            }

            $uid = $panitia->ustadz?->user_id;
            $key = $uid ?? ('panitia_' . ($panitia->id ?? $fallbackKey));

            if (!isset($groups[$key])) {
                $user = $panitia->ustadz?->user;
                $jabatan = $panitia->jabatan
                    ?? ($uid && isset($bphUserMap[$uid]) ? $bphUserMap[$uid]['jabatan'] : 'BPH Panitia');

                $nama = $panitia->nama_tampil
                    ?? ($uid && isset($bphUserMap[$uid]) ? $bphUserMap[$uid]['nama'] : ($user?->name ?? ($adminUser?->name ?? 'Kasir BPH')));

                $groups[$key] = [
                    'user_id'           => $uid,
                    'nama'              => $nama,
                    'jabatan'           => $jabatan,
                    'is_admin'          => false,
                    'total_transaksi'   => 0,
                    'total_nominal'     => 0.0,
                    'nominal_tunai'     => 0.0,
                    'nominal_tabungan'  => 0.0,
                    'nominal_sah'       => 0.0,
                    'distribusi_keluar' => 0.0,
                    'tarik_kas_masuk'   => 0.0,
                    'sisa_uang'         => 0.0,
                ];
            }

            return $key;
        };

        foreach ($penyaluranQuery->get() as $trx) {
            $nominalTrx = (float) $trx->nominal;
            if ($trx->jenis_transaksi === 'Penyaluran Pagu') {
                $key = empty($trx->disalurkan_oleh_id)
                    ? $ensureAdminGroup()
                    : $ensureGroupForPanitia($trx->disalurkanOleh, $trx->id);
                $groups[$key]['distribusi_keluar'] += $nominalTrx;
            } elseif ($trx->jenis_transaksi === 'Penarikan Sisa Kas') {
                $key = empty($trx->penerima_panitia_id)
                    ? $ensureAdminGroup()
                    : $ensureGroupForPanitia($trx->penerima, $trx->id);
                $groups[$key]['tarik_kas_masuk'] += $nominalTrx;
            }
        }

        // Fallback tagihan lunas lama yang belum tercatat di pembayaran_tagihan_ikhtibars (atribusikan ke Administrator)
        $tagihanIdsDiIkhtibar = $pembayarans->pluck('tagihan_wali_murid_id')->filter()->unique();
        $tagihanQuery = TagihanWaliMurid::where('tahun_pelajaran_id', $tahunId)
            ->where('status_bayar', 'Lunas');

        if ($kegiatanId) {
            $kegiatan = KegiatanIkhtibar::find($kegiatanId);
            if ($kegiatan?->pengaturan_tagihan_id) {
                $tagihanQuery->where('pengaturan_tagihan_id', $kegiatan->pengaturan_tagihan_id);
            }
        }

        if ($tagihanIdsDiIkhtibar->isNotEmpty()) {
            $tagihanQuery->whereNotIn('id', $tagihanIdsDiIkhtibar);
        }
        $nominalLunasLama = (float) $tagihanQuery->sum('nominal_tagihan');

        if ($nominalLunasLama > 0) {
            $adminKey = $adminUserId ?? 0;
            if (!isset($groups[$adminKey])) {
                $groups[$adminKey] = [
                    'user_id'           => $adminUserId,
                    'nama'              => $adminUser?->name ?? 'Administrator',
                    'jabatan'           => 'Administrator',
                    'is_admin'          => true,
                    'total_transaksi'   => 0,
                    'total_nominal'     => 0.0,
                    'nominal_tunai'     => 0.0,
                    'nominal_tabungan'  => 0.0,
                    'nominal_sah'       => 0.0,
                    'distribusi_keluar' => 0.0,
                    'tarik_kas_masuk'   => 0.0,
                    'sisa_uang'         => 0.0,
                ];
            }
            $groups[$adminKey]['nominal_sah'] += $nominalLunasLama;
        }

        // Hitung sisa uang di tangan masing-masing petugas BPH / Admin
        foreach ($groups as &$g) {
            $g['sisa_uang'] = $g['nominal_sah'] - $g['distribusi_keluar'] + $g['tarik_kas_masuk'];
        }
        unset($g);

        $sortOrder = static function ($item) {
            return match ($item['jabatan']) {
                'Ketua'            => 1,
                'Wakil Ketua'      => 2,
                'Sekretaris'       => 3,
                'Wakil Sekretaris' => 4,
                'Bendahara'        => 5,
                'Wakil Bendahara'  => 6,
                'BPH Panitia'      => 7,
                'Administrator'    => 8,
                'Admin Kasir'      => 9,
                default            => 10,
            };
        };

        $rekapSemua = collect(array_values($groups))->sortBy($sortOrder)->values();
        $rekapBphOnly = $rekapSemua->where('is_admin', false)->values();
        $rekapAdminOnly = $rekapSemua->where('is_admin', true)->values();

        $totalLewatBph = (float) $rekapBphOnly->sum('nominal_sah');
        $transaksiLewatBph = (int) $rekapBphOnly->sum('total_transaksi');
        $totalDistribusiBph = (float) $rekapBphOnly->sum('distribusi_keluar');
        $totalTarikKasBph = (float) $rekapBphOnly->sum('tarik_kas_masuk');
        $totalSisaDiBph = (float) $rekapBphOnly->sum('sisa_uang');

        $totalAdminTunai = (float) $rekapAdminOnly->sum('nominal_tunai');
        $totalAdminSah = (float) $rekapAdminOnly->sum('nominal_sah');
        $transaksiAdmin = (int) $rekapAdminOnly->sum('total_transaksi');
        $totalDistribusiAdmin = (float) $rekapAdminOnly->sum('distribusi_keluar');
        $totalTarikKasAdmin = (float) $rekapAdminOnly->sum('tarik_kas_masuk');
        $totalSisaDiAdmin = (float) $rekapAdminOnly->sum('sisa_uang');

        $totalPenerimaanSah = $totalLewatBph + $totalAdminSah;
        $totalDistribusiSemua = $totalDistribusiBph + $totalDistribusiAdmin;
        $totalTarikKasSemua = $totalTarikKasBph + $totalTarikKasAdmin;
        $totalSisaBphAdmin = $totalPenerimaanSah - $totalDistribusiSemua + $totalTarikKasSemua;

        return [
            'rekap_bph_only'            => $rekapBphOnly,
            'rekap_admin_only'          => $rekapAdminOnly,
            'rekap_semua'               => $rekapSemua,
            'total_lewat_bph'           => $totalLewatBph,
            'transaksi_lewat_bph'       => $transaksiLewatBph,
            'total_distribusi_bph'      => $totalDistribusiBph,
            'total_tarik_kas_bph'       => $totalTarikKasBph,
            'total_sisa_di_bph'         => $totalSisaDiBph,
            'total_admin_tunai'         => $totalAdminTunai,
            'total_admin_sah'           => $totalAdminSah,
            'transaksi_admin'           => $transaksiAdmin,
            'total_distribusi_admin'    => $totalDistribusiAdmin,
            'total_tarik_kas_admin'     => $totalTarikKasAdmin,
            'total_sisa_di_admin'       => $totalSisaDiAdmin,
            'nominal_lunas_lama'        => $nominalLunasLama,
            'tabungan_verified_nominal' => $tabunganVerifiedNominal,
            'tabungan_verified_count'   => $tabunganVerifiedCount,
            'tabungan_pending_nominal'  => $tabunganPendingNominal,
            'tabungan_pending_count'    => $tabunganPendingCount,
            'total_penerimaan_sah'      => $totalPenerimaanSah,
            'total_distribusi_semua'    => $totalDistribusiSemua,
            'total_tarik_kas_semua'     => $totalTarikKasSemua,
            'total_sisa_bph_admin'      => $totalSisaBphAdmin,
        ];
    }
}

