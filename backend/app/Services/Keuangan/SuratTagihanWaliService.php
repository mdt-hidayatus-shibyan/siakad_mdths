<?php

namespace App\Services\Keuangan;

use App\Models\Ikhtibar\KegiatanIkhtibar;
use App\Models\Murid;
use App\Models\PengaturanTagihan;
use App\Models\TagihanMurid;
use App\Models\TagihanWaliMurid;
use App\Models\TahunPelajaran;
use App\Models\Ujian\PembayaranImni;
use App\Models\WaliMurid;
use Illuminate\Support\Collection;

class SuratTagihanWaliService
{
    public const KATEGORI_LABELS = [
        'ikhtibar'   => 'Ikhtibar',
        'imni'       => 'IMNI',
        'spp'        => 'SPP / Syahriyah',
        'ujian'      => 'Ujian',
        'wali_lain'  => 'Tagihan KK Lainnya',
        'murid_lain' => 'Tagihan Murid Lainnya',
    ];

    /**
     * Mengumpulkan data surat sisa tagihan per Wali Murid berdasarkan filter.
     *
     * @param  int|null  $tahunPelajaranId
     * @param  array     $filters ['kampung_id'?, 'kategori'?, 'search'?, 'wali_ids'?, 'include_lunas'?, 'rincian_mode'?]
     * @return array{
     *     items: \Illuminate\Support\Collection,
     *     summary: array<string, int>,
     *     kategori_totals: array<string, int>
     * }
     */
    public function collect(?int $tahunPelajaranId, array $filters = []): array
    {
        $kampungId = !empty($filters['kampung_id']) ? (int) $filters['kampung_id'] : null;
        $kategoriFilter = !empty($filters['kategori']) ? trim((string) $filters['kategori']) : null;
        $search = trim((string) ($filters['search'] ?? ''));
        $waliIds = array_values(array_filter(array_map('intval', (array) ($filters['wali_ids'] ?? []))));
        $includeLunas = !empty($filters['include_lunas']);
        $rincianMode = ($filters['rincian_mode'] ?? 'ringkas') === 'detail' ? 'detail' : 'ringkas';

        $ikhtibarMasterIds = $this->getIkhtibarMasterIds();

        // 1. Ambil daftar Wali Murid yang relevan (Aktif di tahun ajaran ini atau punya wali_ids spesifik)
        $waliQuery = WaliMurid::with(['kampung'])
            ->when(!empty($waliIds), fn ($q) => $q->whereIn('id', $waliIds))
            ->when(empty($waliIds), function ($q) use ($tahunPelajaranId) {
                $q->where('is_active', true);
                if ($tahunPelajaranId) {
                    $q->where(function ($sub) use ($tahunPelajaranId) {
                        $sub->aktifDiTahun($tahunPelajaranId)
                            ->orWhereHas('tagihanWaliMurids', function ($tw) use ($tahunPelajaranId) {
                                $tw->where('tahun_pelajaran_id', $tahunPelajaranId);
                            });
                    });
                }
            })
            ->when($kampungId, fn ($q) => $q->where('kampung_id', $kampungId))
            ->when($search !== '', function ($q) use ($search) {
                $searchHash = function_exists('hash_sensitive') ? hash_sensitive($search) : null;
                $q->where(function ($sq) use ($search, $searchHash) {
                    $sq->where('nama_kepala_keluarga', 'LIKE', "%{$search}%")
                        ->orWhere('no_registrasi', 'LIKE', "%{$search}%")
                        ->orWhere('no_hp', 'LIKE', "%{$search}%")
                        ->orWhereHas('murids', function ($mq) use ($search) {
                            $mq->where('nama_lengkap', 'LIKE', "%{$search}%")
                                ->orWhere('nism', 'LIKE', "%{$search}%");
                        });
                    if ($searchHash) {
                        $sq->orWhere('no_kk_hash', $searchHash);
                    }
                });
            })
            ->orderBy('nama_kepala_keluarga', 'asc');

        $walis = $waliQuery->get();

        if ($walis->isEmpty()) {
            return $this->emptyResult();
        }

        $targetWaliIds = $walis->pluck('id')->all();

        // 2. Ambil semua Murid milik Wali Murid target beserta ruangannya pada tahun pelajaran ini
        $murids = Murid::with([
            'ruangans' => function ($q) use ($tahunPelajaranId) {
                if ($tahunPelajaranId) {
                    $q->where('murid_ruangans.tahun_pelajaran_id', $tahunPelajaranId);
                }
                $q->with('level.tingkat');
            },
        ])
            ->whereIn('wali_murid_id', $targetWaliIds)
            ->orderBy('nama_lengkap', 'asc')
            ->get()
            ->groupBy('wali_murid_id');

        $allMuridIds = $murids->flatten(1)->pluck('id')->all();

        // 3. Ambil seluruh sisa Tagihan Wali Murid (KK: Ikhtibar & Non-Ikhtibar)
        $tagihanWaliQuery = TagihanWaliMurid::with(['pengaturanTagihan'])
            ->whereIn('wali_murid_id', $targetWaliIds)
            ->when($tahunPelajaranId, fn ($q) => $q->where('tahun_pelajaran_id', $tahunPelajaranId))
            ->whereNotIn('status_bayar', ['Lunas', 'Bebas/Gratis', 'Ditanggung Donatur']);

        $tagihanWalisByWali = $tagihanWaliQuery->get()->groupBy('wali_murid_id');

        // 4. Ambil seluruh sisa Tagihan IMNI per Murid
        $imnisByMurid = collect();
        if (!empty($allMuridIds)) {
            $imnisByMurid = PembayaranImni::with(['peserta.level'])
                ->whereIn('murid_id', $allMuridIds)
                ->when($tahunPelajaranId, fn ($q) => $q->where('tahun_pelajaran_id', $tahunPelajaranId))
                ->whereNotIn('status_pembayaran', ['Lunas', 'Dispensasi'])
                ->get()
                ->groupBy('murid_id');
        }

        // 5. Ambil seluruh sisa Tagihan Murid (SPP, Ujian, Lainnya)
        $tagihanMuridsByMurid = collect();
        if (!empty($allMuridIds)) {
            $tagihanMuridsByMurid = TagihanMurid::with(['pengaturanTagihan', 'bulanHijriyah', 'semester', 'ruangan.level'])
                ->whereIn('murid_id', $allMuridIds)
                ->when($tahunPelajaranId, function ($q) use ($tahunPelajaranId) {
                    $q->whereHas('ruangan', fn ($rq) => $rq->where('tahun_pelajaran_id', $tahunPelajaranId));
                })
                ->whereNotIn('status_bayar', ['Lunas', 'Bebas/Gratis', 'Ditanggung Donatur'])
                ->get()
                ->groupBy('murid_id');
        }

        // 6. Rangkai item surat per Wali Murid
        $items = collect();
        $kategoriTotals = array_fill_keys(array_keys(self::KATEGORI_LABELS), 0);
        $grandTotalSisa = 0;

        foreach ($walis as $wali) {
            $waliMuridList = ($murids->get($wali->id) ?? collect())->values();
            $rows = collect();

            // 6A. Tagihan Wali Murid (KK) -> Ikhtibar & Tagihan KK Lainnya
            $waliTagihans = $tagihanWalisByWali->get($wali->id) ?? collect();
            foreach ($waliTagihans as $tw) {
                $sisa = (int) max(0, (float) $tw->nominal_tagihan - (float) ($tw->total_terbayar ?? 0));
                if ($sisa <= 0) {
                    continue;
                }

                $kategori = $this->classifyTagihanWali($tw, $ikhtibarMasterIds);
                if ($kategoriFilter && $kategori !== $kategoriFilter) {
                    continue;
                }

                $namaMaster = $tw->pengaturanTagihan?->nama_tagihan ?? 'Tagihan Wali Murid';
                $labelTagihan = $tw->nama_tagihan_spesifik ?: $namaMaster;
                $terbayar = (int) ($tw->total_terbayar ?? 0);

                $rows->push([
                    'kategori'        => $kategori,
                    'kategori_label'  => self::KATEGORI_LABELS[$kategori],
                    'sasaran'         => 'Wali Murid (KK)',
                    'murid_id'        => null,
                    'nama_murid'      => '-',
                    'ruangan'         => 'Keluarga',
                    'uraian'          => $labelTagihan,
                    'periode'         => $tw->status_bayar === 'Cicilan' ? 'Cicilan / Termin' : 'Tahunan (KK)',
                    'nominal_awal'    => (int) $tw->nominal_tagihan,
                    'sudah_bayar'     => $terbayar,
                    'sisa_tagihan'    => $sisa,
                    'status_bayar'    => $tw->status_bayar,
                ]);
            }

            // 6B. Tagihan Per Anak (IMNI & Tagihan Murid: SPP, Ujian, Lainnya)
            foreach ($waliMuridList as $anak) {
                $ruanganAnak = $anak->ruangans->first();
                $namaRuangan = $ruanganAnak?->nama_ruangan ?? ($anak->status === 'Aktif' ? 'Belum ada kelas' : $anak->status);

                // IMNI
                $anakImnis = $imnisByMurid->get($anak->id) ?? collect();
                foreach ($anakImnis as $imni) {
                    $sisaImni = (int) ($imni->sisa_tagihan > 0
                        ? $imni->sisa_tagihan
                        : max(0, (float) $imni->nominal_tagihan - (float) $imni->nominal_bayar));

                    if ($sisaImni <= 0) {
                        continue;
                    }
                    if ($kategoriFilter && $kategoriFilter !== 'imni') {
                        continue;
                    }

                    $levelImni = $imni->peserta?->level?->nama_level;
                    $rows->push([
                        'kategori'        => 'imni',
                        'kategori_label'  => self::KATEGORI_LABELS['imni'],
                        'sasaran'         => 'Murid',
                        'murid_id'        => $anak->id,
                        'nama_murid'      => $anak->nama_lengkap,
                        'ruangan'         => $namaRuangan,
                        'uraian'          => 'Ujian Akhir / IMNI' . ($levelImni ? " ({$levelImni})" : ''),
                        'periode'         => $imni->no_kwitansi ? 'No: ' . $imni->no_kwitansi : 'Tahun Berjalan',
                        'nominal_awal'    => (int) $imni->nominal_tagihan,
                        'sudah_bayar'     => (int) $imni->nominal_bayar,
                        'sisa_tagihan'    => $sisaImni,
                        'status_bayar'    => $imni->status_pembayaran,
                    ]);
                }

                // Tagihan Murid (SPP, Ujian, Lainnya)
                $anakTagihanMurid = $tagihanMuridsByMurid->get($anak->id) ?? collect();
                $sppBuffer = collect();

                foreach ($anakTagihanMurid as $tm) {
                    // Abaikan tagihan yang pengaturan level-nya tidak cocok dengan level ruangan anak/tagihan
                    $ptLevelId = $tm->pengaturanTagihan?->level_id;
                    if ($ptLevelId !== null) {
                        $activeLevelId = $ruanganAnak?->level_id ?? $tm->ruangan?->level_id;
                        if ($activeLevelId !== null && (int) $ptLevelId !== (int) $activeLevelId) {
                            continue;
                        }
                        if ($tm->ruangan?->level_id !== null && (int) $ptLevelId !== (int) $tm->ruangan->level_id) {
                            continue;
                        }
                    }

                    $sisa = (int) max(0, (float) $tm->nominal_tagihan);
                    if ($sisa <= 0) {
                        continue;
                    }

                    $kategori = $this->classifyTagihanMurid($tm);
                    if ($kategoriFilter && $kategori !== $kategoriFilter) {
                        continue;
                    }

                    if ($kategori === 'spp' && $rincianMode === 'ringkas') {
                        $sppBuffer->push($tm);
                        continue;
                    }

                    $rows->push($this->formatTagihanMuridRow($tm, $anak, $namaRuangan, $kategori));
                }

                // Ringkas SPP per (anak + pengaturan_tagihan) agar muat rapi di 1 lembar A4
                if ($sppBuffer->isNotEmpty()) {
                    $groupedSpp = $sppBuffer->groupBy(fn ($tm) => (int) ($tm->pengaturan_tagihan_id ?? 0));
                    foreach ($groupedSpp as $group) {
                        $sorted = $group->sortBy(fn ($tm) => (int) ($tm->bulanHijriyah?->urutan ?? $tm->id));
                        $first = $sorted->first();
                        $masterName = $first->pengaturanTagihan?->nama_tagihan ?? 'SPP / Syahriyah';
                        $bulanNames = $sorted->map(function ($tm) {
                            return $tm->bulanHijriyah?->nama_bulan
                                ?? $tm->semester?->nama_semester
                                ?? $tm->nama_tagihan_spesifik
                                ?? '-';
                        })->filter()->values();

                        $jumlahBulan = $sorted->count();
                        $totalSpp = (int) $sorted->sum('nominal_tagihan');

                        $rows->push([
                            'kategori'        => 'spp',
                            'kategori_label'  => self::KATEGORI_LABELS['spp'],
                            'sasaran'         => 'Murid',
                            'murid_id'        => $anak->id,
                            'nama_murid'      => $anak->nama_lengkap,
                            'ruangan'         => $namaRuangan,
                            'uraian'          => "{$masterName} ({$jumlahBulan} Bulan)",
                            'periode'         => $bulanNames->implode(', '),
                            'nominal_awal'    => $totalSpp,
                            'sudah_bayar'     => 0,
                            'sisa_tagihan'    => $totalSpp,
                            'status_bayar'    => 'Belum Lunas',
                        ]);
                    }
                }
            }

            $totalSisaWali = (int) $rows->sum('sisa_tagihan');

            if ($totalSisaWali <= 0 && !$includeLunas) {
                continue;
            }

            // Susun breakdown nominal per kategori untuk tampilan tabel & ringkasan surat
            $breakdown = [];
            foreach (array_keys(self::KATEGORI_LABELS) as $katKey) {
                $subTotal = (int) $rows->where('kategori', $katKey)->sum('sisa_tagihan');
                $breakdown[$katKey] = $subTotal;
                $kategoriTotals[$katKey] += $subTotal;
            }
            $grandTotalSisa += $totalSisaWali;

            // Susun daftar anak aktif / yang memiliki tagihan pada tahun pelajaran ini
            $daftarAnak = $waliMuridList->filter(function ($m) use ($rows) {
                return $m->status === 'Aktif'
                    || $m->ruangans->isNotEmpty()
                    || $rows->contains('murid_id', $m->id);
            })->map(function ($m) {
                $r = $m->ruangans->first();

                return [
                    'id'           => $m->id,
                    'nism'         => $m->nism,
                    'nama_lengkap' => $m->nama_lengkap,
                    'status'       => $m->status,
                    'ruangan'      => $r?->nama_ruangan ?? ($m->status === 'Aktif' ? 'Belum ada kelas' : $m->status),
                    'level'        => $r?->level?->nama_level ?? '-',
                ];
            })->values();

            $items->push([
                'wali'            => $wali,
                'daftar_anak'     => $daftarAnak,
                'rows'            => $rows->values(),
                'breakdown'       => $breakdown,
                'total_nominal'   => (int) $rows->sum('nominal_awal'),
                'total_terbayar'  => (int) $rows->sum('sudah_bayar'),
                'total_sisa'      => $totalSisaWali,
                'terbilang'       => $this->formatTerbilangRupiah($totalSisaWali),
            ]);
        }

        return [
            'items'           => $items->values(),
            'summary'         => [
                'jumlah_wali'       => $items->count(),
                'jumlah_item'       => (int) $items->sum(fn ($i) => $i['rows']->count()),
                'total_sisa_global' => $grandTotalSisa,
            ],
            'kategori_totals' => $kategoriTotals,
        ];
    }

    /**
     * Daftar ID master pengaturan tagihan yang termasuk Ikhtibar / Haflah.
     */
    public function getIkhtibarMasterIds(): array
    {
        $ids = KegiatanIkhtibar::whereNotNull('pengaturan_tagihan_id')
            ->pluck('pengaturan_tagihan_id')
            ->toArray();

        $masterIds = PengaturanTagihan::where('sasaran', 'wali_murid')
            ->where(function ($q) {
                $q->where('kode_tagihan', 'LIKE', '%IKH%')
                    ->orWhere('nama_tagihan', 'LIKE', '%Ikhtibar%')
                    ->orWhere('nama_tagihan', 'LIKE', '%Haflah%');
            })
            ->pluck('id')
            ->toArray();

        return array_values(array_unique(array_merge($ids, $masterIds)));
    }

    /**
     * Memformat angka ke teks terbilang rupiah.
     */
    public function formatTerbilangRupiah(int $angka): string
    {
        if ($angka <= 0) {
            return 'Nol Rupiah';
        }

        $kata = function_exists('terbilang') ? trim((string) terbilang($angka)) : number_format($angka, 0, ',', '.');

        return trim($kata) . ' Rupiah';
    }

    private function classifyTagihanWali(TagihanWaliMurid $tw, array $ikhtibarMasterIds): string
    {
        if (in_array((int) $tw->pengaturan_tagihan_id, $ikhtibarMasterIds, true)) {
            return 'ikhtibar';
        }

        $haystack = strtolower(
            ($tw->pengaturanTagihan?->kode_tagihan ?? '') . ' ' .
            ($tw->pengaturanTagihan?->nama_tagihan ?? '') . ' ' .
            ($tw->nama_tagihan_spesifik ?? '')
        );

        if (str_contains($haystack, 'ikh') || str_contains($haystack, 'haflah')) {
            return 'ikhtibar';
        }

        return 'wali_lain';
    }

    private function classifyTagihanMurid(TagihanMurid $tm): string
    {
        $haystack = strtolower(
            ($tm->pengaturanTagihan?->kode_tagihan ?? '') . ' ' .
            ($tm->pengaturanTagihan?->nama_tagihan ?? '') . ' ' .
            ($tm->nama_tagihan_spesifik ?? '')
        );

        if (str_contains($haystack, 'spp') || str_contains($haystack, 'syahriyah')) {
            return 'spp';
        }

        if (
            str_contains($haystack, 'ujian') ||
            str_contains($haystack, 'imda') ||
            str_contains($haystack, 'evaluasi') ||
            str_contains($haystack, 'rapor')
        ) {
            return 'ujian';
        }

        return 'murid_lain';
    }

    private function formatTagihanMuridRow(TagihanMurid $tm, Murid $anak, string $namaRuangan, string $kategori): array
    {
        $masterName = $tm->pengaturanTagihan?->nama_tagihan ?? 'Tagihan Murid';
        $spesifik = $tm->nama_tagihan_spesifik;
        $periode = $tm->bulanHijriyah?->nama_bulan
            ?? $tm->semester?->nama_semester
            ?? ($tm->pengaturanTagihan?->tipe === 'insidental' ? 'Insidental' : 'Tahunan');

        $uraian = $masterName;
        if ($spesifik && strtolower(trim($spesifik)) !== strtolower(trim($masterName))) {
            $uraian = $spesifik;
        }

        $nominal = (int) $tm->nominal_tagihan;

        return [
            'kategori'        => $kategori,
            'kategori_label'  => self::KATEGORI_LABELS[$kategori],
            'sasaran'         => 'Murid',
            'murid_id'        => $anak->id,
            'nama_murid'      => $anak->nama_lengkap,
            'ruangan'         => $namaRuangan,
            'uraian'          => $uraian,
            'periode'         => $periode,
            'nominal_awal'    => $nominal,
            'sudah_bayar'     => 0,
            'sisa_tagihan'    => $nominal,
            'status_bayar'    => $tm->status_bayar,
        ];
    }

    private function emptyResult(): array
    {
        return [
            'items'           => collect(),
            'summary'         => [
                'jumlah_wali'       => 0,
                'jumlah_item'       => 0,
                'total_sisa_global' => 0,
            ],
            'kategori_totals' => array_fill_keys(array_keys(self::KATEGORI_LABELS), 0),
        ];
    }
}
