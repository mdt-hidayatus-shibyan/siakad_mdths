<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\HariLibur;
use App\Models\JadwalPelajaran;
use App\Models\KalendarPendidikan;
use App\Models\Pengumuman;
use App\Models\PresensiMurid;
use App\Models\PresensiUstadz;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\Ujian\JadwalUjian;
use App\Models\Ujian\PengawasRuanganImni;
use App\Models\Ujian\PresensiPengawasUjian;
use App\Models\Ujian\PresensiUjian;
use App\Models\Ujian\Ujian;
use Carbon\Carbon;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $ustadz = $user->ustadz;
        $ustadzId = $ustadz->id ?? null;

        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $todayDate = date('Y-m-d');

        $mapHari = [
            'Sunday'    => 'Ahad',
            'Monday'    => 'Senin',
            'Tuesday'   => 'Selasa',
            'Wednesday' => 'Rabu',
            'Thursday'  => 'Kamis',
            'Friday'    => 'Jumat',
            'Saturday'  => 'Sabtu'
        ];
        $hariIni = $mapHari[Carbon::now()->format('l')];

        // Total Jadwal Mingguan (Guru Utama maupun Pendamping)
        $totalJadwalMingguan = $ustadzId
            ? JadwalPelajaran::forUstadz($ustadzId)->count()
            : 0;

        // Cek Libur Hari Ini (Seharian Penuh atau Rutin Jumat)
        $checkLiburSeharian = HariLibur::checkBebasKbm($todayDate, null);
        $isLiburHariIni = $checkLiburSeharian['is_libur'] && $checkLiburSeharian['is_seharian'];
        $keteranganLiburHariIni = $isLiburHariIni ? $checkLiburSeharian['keterangan'] : null;

        // Preload data Ujian & JadwalUjian aktif hari ini (termasuk IMNI untuk kelas akhir)
        $activeUjians = Ujian::whereDate('tanggal_mulai', '<=', $todayDate)
            ->whereDate('tanggal_selesai', '>=', $todayDate)
            ->get();
        $jadwalUjiansOnDate = JadwalUjian::with('ujian')
            ->whereDate('tanggal_ujian', $todayDate)
            ->get();
        $hasActiveImniHariIni = Ujian::hasActiveImniForTanggal($todayDate);

        // Jadwal Hari Ini (Hanya jika bukan hari libur seharian penuh)
        $jadwalHariIniList = collect();
        $jadwalHariIniCount = 0;
        $presensiSelesaiCount = 0;
        $formattedJadwal = collect();

        $isUjianHariIni = false;
        $isUjianImniHariIni = false;
        $namaUjianHariIni = null;
        $ujianIdHariIni = null;

        if (!$isLiburHariIni) {
            $jadwalHariIniQuery = JadwalPelajaran::with(['mataPelajaran', 'ruangan.level', 'ustadz', 'ustadzs'])
                ->where('hari', $hariIni);

            if ($ustadzId) {
                $jadwalHariIniQuery->forUstadz($ustadzId);
            }

            $jadwalHariIniList = $jadwalHariIniQuery->get()->sortBy([
                fn($a, $b) => (match ((string) $a->jam_ke) {
                    'Nadzoman' => 1,
                    '1' => 2,
                    '2' => 3,
                    'Ekstra' => 4,
                    default => is_numeric($a->jam_ke) ? (int)$a->jam_ke + 10 : 99
                })
                    <=> (match ((string) $b->jam_ke) {
                        'Nadzoman' => 1,
                        '1' => 2,
                        '2' => 3,
                        'Ekstra' => 4,
                        default => is_numeric($b->jam_ke) ? (int)$b->jam_ke + 10 : 99
                    }),
                fn($a, $b) => strnatcasecmp($a->ruangan?->nama_ruangan ?? '', $b->ruangan?->nama_ruangan ?? ''),
            ])->values();

            $jadwalHariIniCount = $jadwalHariIniList->count();

            // Resolusi status Ujian / IMNI per jadwal hari ini
            $ujianPerJadwal = [];
            foreach ($jadwalHariIniList as $j) {
                $ujianPerJadwal[$j->id] = Ujian::resolveForTanggalAndLevel(
                    $todayDate,
                    $j->ruangan?->level,
                    $activeUjians,
                    $jadwalUjiansOnDate
                );
            }

            if ($jadwalHariIniList->isNotEmpty()) {
                $blockingUjians = collect($ujianPerJadwal)->filter();
                if ($blockingUjians->count() === $jadwalHariIniList->count()) {
                    $firstUjian = $blockingUjians->first();
                    $isUjianHariIni = true;
                    $isUjianImniHariIni = $blockingUjians->every(fn($u) => $u->isImni());
                    $namaUjianHariIni = $firstUjian->nama_ujian;
                    $ujianIdHariIni = $firstUjian->id;
                }
            } else {
                // Jika tidak ada jadwal KBM reguler hari ini, cek apakah wali ruangan sedang IMNI atau ujian global non-IMNI
                $ruanganWaliList = $ustadzId
                    ? Ruangan::with('level')
                        ->where('ustadz_id', $ustadzId)
                        ->when($tahunAktif, function ($q) use ($tahunAktif) {
                            $q->where(function ($sub) use ($tahunAktif) {
                                $sub->where('tahun_pelajaran_id', $tahunAktif->id)
                                    ->orWhereNull('tahun_pelajaran_id');
                            });
                        })
                        ->get()
                    : collect();

                if ($ruanganWaliList->isNotEmpty()) {
                    $waliExams = $ruanganWaliList->map(fn($rw) => Ujian::resolveForTanggalAndLevel(
                        $todayDate,
                        $rw->level,
                        $activeUjians,
                        $jadwalUjiansOnDate
                    ))->filter();
                    if ($waliExams->count() === $ruanganWaliList->count()) {
                        $firstUjian = $waliExams->first();
                        $isUjianHariIni = true;
                        $isUjianImniHariIni = $waliExams->every(fn($u) => $u->isImni());
                        $namaUjianHariIni = $firstUjian->nama_ujian;
                        $ujianIdHariIni = $firstUjian->id;
                    }
                } else {
                    $globalUjian = Ujian::findGlobalNonImniForTanggal($todayDate, $activeUjians, $jadwalUjiansOnDate);
                    if ($globalUjian) {
                        $isUjianHariIni = true;
                        $isUjianImniHariIni = false;
                        $namaUjianHariIni = $globalUjian->nama_ujian;
                        $ujianIdHariIni = $globalUjian->id;
                    }
                }
            }

            // Bulk query status presensi hari ini untuk eliminasi N+1
            $jadwalIds = $jadwalHariIniList->pluck('id')->toArray();
            $sudahAbsenMuridMap = !empty($jadwalIds)
                ? PresensiMurid::whereIn('jadwal_pelajaran_id', $jadwalIds)
                ->where('tanggal', $todayDate)
                ->pluck('jadwal_pelajaran_id')
                ->flip()
                ->toArray()
                : [];

            $presensiUstadzList = !empty($jadwalIds)
                ? PresensiUstadz::whereIn('jadwal_pelajaran_id', $jadwalIds)
                ->where('tanggal', $todayDate)
                ->get()
                : collect();

            $formattedJadwal = $jadwalHariIniList->map(function ($j) use ($sudahAbsenMuridMap, $presensiUstadzList, &$presensiSelesaiCount, $ustadzId, $todayDate, $ujianPerJadwal) {
                $checkSesi = HariLibur::checkBebasKbm($todayDate, $j->jam_ke, $j->ruangan_id, $j->ruangan?->level_id);
                $isBebasKbm = $checkSesi['is_libur'];
                $keteranganBebasKbm = $checkSesi['keterangan'];

                $ujianItem = $ujianPerJadwal[$j->id] ?? null;
                $isUjianItem = ($ujianItem !== null);
                $isUjianImniItem = $ujianItem ? $ujianItem->isImni() : false;

                $sudahAbsenMurid = isset($sudahAbsenMuridMap[$j->id]);

                // Presensi Ustadz: Cari apakah ustadz ini (atau ustadz jadwal) sudah ada presensinya
                $presUstadz = $presensiUstadzList->first(function ($p) use ($j, $ustadzId) {
                    if ($p->jadwal_pelajaran_id != $j->id) return false;
                    if ($ustadzId) {
                        return $p->ustadz_id == $ustadzId || $p->ustadz_pengganti_id == $ustadzId;
                    }
                    return true;
                });
                $sudahAbsenUstadz = ($presUstadz != null);
                $statusPresensiUstadz = $presUstadz ? $presUstadz->status : 'Belum Absen';

                if (($sudahAbsenMurid && $sudahAbsenUstadz) || $isBebasKbm || $isUjianItem) {
                    $presensiSelesaiCount++;
                }

                $jamText = match ($j->jam_ke) {
                    'Nadzoman' => '13:45 - 14:00 WIB',
                    '1' => '14:00 - 14:45 WIB',
                    '2' => '15:30 - 16:15 WIB',
                    'Ekstra' => '20:00 - 21:00 WIB',
                    default => 'Jam Ke-' . $j->jam_ke,
                };

                // Periksa peran user: apakah Guru Utama atau Guru Pendamping
                $isUtama = ($j->ustadz_id == $ustadzId);
                $currentUserPivot = $j->ustadzs->firstWhere('id', $ustadzId);
                if ($currentUserPivot && isset($currentUserPivot->pivot->is_utama)) {
                    $isUtama = (bool) $currentUserPivot->pivot->is_utama;
                }

                return [
                    'id'                     => $j->id,
                    'jam_ke'                 => $j->jam_ke,
                    'jam'                    => $jamText,
                    'mapel'                  => $j->mataPelajaran->nama_mapel ?? 'Pelajaran',
                    'kelas'                  => $j->ruangan->nama_ruangan ?? '-',
                    'guru'                   => $j->daftar_nama_pengampu,
                    'is_utama'               => $isUtama,
                    'peran'                  => $isUtama ? 'Guru Utama' : 'Guru Pendamping',
                    'is_team_teaching'       => $j->daftar_ustadz->count() > 1,
                    'sudah_absen'            => $sudahAbsenMurid, // backward compatibility
                    'sudah_absen_murid'      => $sudahAbsenMurid,
                    'sudah_absen_ustadz'     => $sudahAbsenUstadz,
                    'status_presensi_ustadz' => $statusPresensiUstadz,
                    'is_bebas_kbm'           => $isBebasKbm,
                    'keterangan_bebas_kbm'   => $keteranganBebasKbm,
                    'is_ujian'               => $isUjianItem,
                    'is_ujian_imni'          => $isUjianImniItem,
                    'nama_ujian'             => $ujianItem?->nama_ujian,
                    'ujian_id'               => $ujianItem?->id,
                ];
            });
        }

        // Total Murid Wali
        $totalMuridWali = 0;
        if ($tahunAktif && $ustadzId) {
            $ruanganWali = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id)
                ->where('ustadz_id', $ustadzId)
                ->first();

            if ($ruanganWali) {
                $totalMuridWali = $ruanganWali->murids()->count();
            }
        }

        // Pengumuman Aktif (Rentang tanggal terbit sampai tanggal selesai)
        $today = date('Y-m-d');
        $pengumuman = Pengumuman::with('user')
            ->where('status', 'Terbit')
            ->where(function ($q) use ($today) {
                $q->whereNull('tanggal_mulai')
                    ->orWhere('tanggal_mulai', '<=', $today);
            })
            ->where(function ($q) use ($today) {
                $q->whereNull('tanggal_selesai')
                    ->orWhere('tanggal_selesai', '>=', $today);
            })
            ->where('target_audience', 'Ustadz')
            ->latest()
            ->take(5)
            ->get()
            ->map(function ($p) {
                $penulis = $p->user?->name ?? 'Administrator';
                $tglMulai = $p->tanggal_mulai ? $p->tanggal_mulai->translatedFormat('d M Y') : null;
                $tglSelesai = $p->tanggal_selesai ? $p->tanggal_selesai->translatedFormat('d M Y') : null;
                $periodeBerlaku = 'Selamanya (Tanpa Batas)';
                if ($tglMulai || $tglSelesai) {
                    $periodeBerlaku = ($tglMulai ?? 'Seterusnya') . ' - ' . ($tglSelesai ?? 'Seterusnya');
                }

                return [
                    'id'                => $p->id,
                    'judul'             => $p->judul,
                    'konten_html'       => $p->konten,
                    'konten'            => strip_tags($p->konten ?? ''),
                    'tipe'              => $p->tipe ?? 'Informasi',
                    'status'            => $p->status ?? 'Terbit',
                    'target_audience'   => $p->target_audience ?? 'Ustadz',
                    'penulis'           => $penulis,
                    'periode_berlaku'   => $periodeBerlaku,
                    'lampiran_pdf_url'  => $p->lampiran_pdf_url,
                    'nama_file_pdf'     => $p->nama_file_pdf,
                    'tanggal_mulai'     => $p->tanggal_mulai ? $p->tanggal_mulai->format('d-m-Y') : ($p->created_at ? $p->created_at->format('d-m-Y') : date('d-m-Y')),
                    'created_at_format' => $p->created_at ? $p->created_at->translatedFormat('d F Y, H:i') : null,
                ];
            });

        // Cek Kepanitiaan IMNI Ustadz pada Tahun Pelajaran Aktif
        $panitiaImni = $ustadzId
            ? \App\Models\Ujian\PanitiaImni::with('tahunPelajaran')
                ->where('ustadz_id', $ustadzId)
                ->whereHas('tahunPelajaran', fn($tp) => $tp->where('is_active', true))
                ->where('is_active', true)
                ->first()
            : null;

        $panitiaImniData = $panitiaImni ? [
            'is_panitia' => true,
            'jabatan' => $panitiaImni->jabatan,
            'no_sk' => $panitiaImni->no_sk,
            'keterangan' => $panitiaImni->keterangan,
            'tahun_pelajaran' => $panitiaImni->tahunPelajaran?->nama_hijriyah . ' H / ' . $panitiaImni->tahunPelajaran?->nama_masehi . ' M',
        ] : [
            'is_panitia' => false,
            'jabatan' => null,
            'no_sk' => null,
            'keterangan' => null,
            'tahun_pelajaran' => null,
        ];

        $jadwalUjianHariIni = $this->getJadwalUjianMengawasHariIni(
            $ustadzId,
            $tahunAktif?->id,
            $todayDate
        );

        return response()->json([
            'success' => true,
            'data' => [
                'is_libur_hari_ini' => $isLiburHariIni,
                'keterangan_libur_hari_ini' => $keteranganLiburHariIni,
                'is_ujian_hari_ini' => $isUjianHariIni,
                'is_ujian_imni_hari_ini' => $isUjianImniHariIni,
                'nama_ujian_hari_ini' => $namaUjianHariIni,
                'ujian_id_hari_ini' => $ujianIdHariIni,
                'has_active_imni_hari_ini' => $hasActiveImniHariIni,
                'statistik' => [
                    'total_jadwal_mingguan' => $totalJadwalMingguan,
                    'jadwal_hari_ini' => $jadwalHariIniCount,
                    'presensi_selesai_hari_ini' => $presensiSelesaiCount,
                    'total_murid_wali' => $totalMuridWali,
                ],
                'jadwal_hari_ini' => $formattedJadwal,
                'jadwal_ujian_hari_ini' => $jadwalUjianHariIni,
                'pengumuman' => $pengumuman,
                'panitia_imni' => $panitiaImniData,
            ]
        ], 200);
    }

    /**
     * Ambil daftar jadwal / tugas mengawas ujian hari ini untuk ustadz yang login.
     */
    private function getJadwalUjianMengawasHariIni(?int $ustadzId, ?int $tahunId, string $todayDate): array
    {
        if (!$ustadzId) {
            return [];
        }

        $jadwalsToday = JadwalUjian::with(['ujian', 'mataPelajaran', 'level', 'pengawas'])
            ->whereDate('tanggal_ujian', $todayDate)
            ->when($tahunId, fn($q) => $q->whereHas('ujian', fn($u) => $u->where('tahun_pelajaran_id', $tahunId)))
            ->orderBy('waktu_mulai', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        $imniPlottedToday = PengawasRuanganImni::with(['ruanganImni.ruanganFisik.level', 'ustadz'])
            ->whereDate('tanggal_ujian', $todayDate)
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->get();

        if ($jadwalsToday->isEmpty() && $imniPlottedToday->isEmpty()) {
            return [];
        }

        $allRuangans = Ruangan::with(['waliRuangan', 'level'])
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get();
        $ruangansByLevel = $allRuangans->groupBy('level_id');

        $jadwalKbmList = JadwalPelajaran::with(['ustadz', 'ustadzs', 'ruangan'])
            ->when($tahunId, fn($q) => $q->whereHas('ruangan', fn($r) => $r->where('tahun_pelajaran_id', $tahunId)))
            ->get();

        $guruMapelRuanganMap = [];
        $guruMapelLevelMap = [];
        $guruMapelGeneralMap = [];
        foreach ($jadwalKbmList as $jk) {
            if (!$jk->mata_pelajaran_id) {
                continue;
            }
            $pengampus = $jk->daftar_ustadz;
            if ($pengampus->isEmpty()) {
                continue;
            }

            $rKey = $jk->mata_pelajaran_id . '_' . $jk->ruangan_id;
            $guruMapelRuanganMap[$rKey] = ($guruMapelRuanganMap[$rKey] ?? collect())->concat($pengampus)->unique('id')->values();

            if ($jk->ruangan && $jk->ruangan->level_id) {
                $lKey = $jk->mata_pelajaran_id . '_' . $jk->ruangan->level_id;
                $guruMapelLevelMap[$lKey] = ($guruMapelLevelMap[$lKey] ?? collect())->concat($pengampus)->unique('id')->values();
            }

            $guruMapelGeneralMap[$jk->mata_pelajaran_id] = ($guruMapelGeneralMap[$jk->mata_pelajaran_id] ?? collect())->concat($pengampus)->unique('id')->values();
        }

        $jadwalTodayIds = $jadwalsToday->pluck('id')->toArray();
        $presensiPengawasMap = !empty($jadwalTodayIds)
            ? PresensiPengawasUjian::whereIn('jadwal_ujian_id', $jadwalTodayIds)
                ->get()
                ->keyBy(fn($p) => $p->jadwal_ujian_id . '_' . $p->ruangan_id)
            : collect();

        $presensiMuridKeys = !empty($jadwalTodayIds)
            ? PresensiUjian::whereIn('jadwal_ujian_id', $jadwalTodayIds)
                ->whereNotNull('ruangan_id')
                ->select('jadwal_ujian_id', 'ruangan_id')
                ->distinct()
                ->get()
                ->mapWithKeys(fn($p) => [$p->jadwal_ujian_id . '_' . $p->ruangan_id => true])
                ->toArray()
            : [];

        $presensiImniRuanganKeys = PresensiUjian::whereDate('tanggal_ujian', $todayDate)
            ->whereNotNull('ruangan_imni_id')
            ->distinct()
            ->pluck('ruangan_imni_id')
            ->flip()
            ->toArray();

        $tasks = [];
        $hasImniPlottedToday = $imniPlottedToday->isNotEmpty();

        // 1. Tugas mengawas IMNI dari plotting harian (PengawasRuanganImni)
        if ($hasImniPlottedToday) {
            $imniJadwalsToday = $jadwalsToday->filter(fn($j) => $j->ujian && $j->ujian->isImni())->values();
            foreach ($imniPlottedToday->where('ustadz_id', $ustadzId) as $plotted) {
                $ruanganImni = $plotted->ruanganImni;
                $ruanganFisik = $ruanganImni?->ruanganFisik;
                $levelId = $ruanganFisik?->level_id;

                $matchedJadwal = $levelId
                    ? $imniJadwalsToday->firstWhere('level_id', $levelId)
                    : null;
                $matchedJadwal = $matchedJadwal ?? $imniJadwalsToday->first();

                $waktuMulai = $matchedJadwal?->jam_mulai_format ?? '19:45';
                $waktuSelesai = $matchedJadwal?->jam_selesai_format ?? '21:00';

                $tasks[] = [
                    'id' => $matchedJadwal?->id ?? 0,
                    'ujian_id' => $matchedJadwal?->ujian_id ?? 0,
                    'nama_ujian' => $matchedJadwal?->ujian?->nama_ujian ?? 'Ujian IMNI',
                    'tipe_ujian' => $matchedJadwal?->ujian?->tipe_ujian ?? 'IMNI',
                    'is_ujian_imni' => true,
                    'mata_pelajaran_id' => $matchedJadwal?->mata_pelajaran_id,
                    'nama_mapel' => $matchedJadwal?->nama_mapel ?? 'Ujian IMNI',
                    'ruangan_id' => $ruanganImni?->ruangan_id ?? 0,
                    'ruangan_imni_id' => $plotted->ruangan_imni_id,
                    'nama_ruangan' => $ruanganImni?->nama_ruangan ?? $ruanganFisik?->nama_ruangan ?? 'Ruangan IMNI',
                    'nama_level' => $ruanganFisik?->level?->nama_level ?? $matchedJadwal?->level?->nama_level ?? 'Kelas Akhir',
                    'waktu_mulai' => $waktuMulai,
                    'waktu_selesai' => $waktuSelesai,
                    'jam' => "{$waktuMulai} - {$waktuSelesai} WIB",
                    'sudah_absen' => isset($presensiImniRuanganKeys[$plotted->ruangan_imni_id]),
                    'status_pengawas' => null,
                    'peran_pengawas' => 'Pengawas IMNI',
                ];
            }
        }

        // 2. Tugas mengawas ujian dari JadwalUjian hari ini (IMDA 1, IMDA 2, atau IMNI bila belum diplotting terpisah)
        foreach ($jadwalsToday as $j) {
            $isImni = $j->ujian?->isImni() ?? false;
            if ($isImni && $hasImniPlottedToday) {
                continue;
            }

            $targetRooms = $ruangansByLevel[$j->level_id] ?? collect();
            $isCustomMapel = !empty($j->nama_mata_pelajaran_custom) || empty($j->mata_pelajaran_id);

            foreach ($targetRooms as $tr) {
                $key = $j->id . '_' . $tr->id;
                $presPengawas = $presensiPengawasMap->get($key);

                if ($presPengawas) {
                    $isMyTask = ($presPengawas->ustadz_id == $ustadzId || $presPengawas->ustadz_pengganti_id == $ustadzId);
                } else {
                    if ($j->pengawas) {
                        $resolvedPengawas = collect([$j->pengawas]);
                    } elseif ($isCustomMapel) {
                        $trWali = $tr->waliRuangan ?? ($tr->ustadz ?? null);
                        $resolvedPengawas = $trWali ? collect([$trWali]) : collect();
                    } else {
                        $rKey = $j->mata_pelajaran_id . '_' . $tr->id;
                        $lKey = $j->mata_pelajaran_id . '_' . $tr->level_id;
                        $resolvedPengawas = $guruMapelRuanganMap[$rKey]
                            ?? ($guruMapelLevelMap[$lKey]
                                ?? ($guruMapelGeneralMap[$j->mata_pelajaran_id]
                                    ?? collect([$tr->waliRuangan ?? ($tr->ustadz ?? null)])->filter()));
                    }

                    $isMyTask = $resolvedPengawas->contains('id', $ustadzId);
                }

                if (!$isMyTask) {
                    continue;
                }

                $waktuMulai = $j->jam_mulai_format;
                $waktuSelesai = $j->jam_selesai_format;
                $peran = ($presPengawas && $presPengawas->ustadz_pengganti_id == $ustadzId)
                    ? 'Badal Pengawas'
                    : 'Pengawas Ujian';

                $tasks[] = [
                    'id' => $j->id,
                    'ujian_id' => $j->ujian_id,
                    'nama_ujian' => $j->ujian?->nama_ujian ?? 'Ujian Madrasah',
                    'tipe_ujian' => $j->ujian?->tipe_ujian ?? 'Ujian',
                    'is_ujian_imni' => $isImni,
                    'mata_pelajaran_id' => $j->mata_pelajaran_id,
                    'nama_mapel' => $j->nama_mapel,
                    'ruangan_id' => $tr->id,
                    'ruangan_imni_id' => null,
                    'nama_ruangan' => $tr->nama_ruangan,
                    'nama_level' => $tr->level?->nama_level ?? $j->level?->nama_level ?? '-',
                    'waktu_mulai' => $waktuMulai,
                    'waktu_selesai' => $waktuSelesai,
                    'jam' => "{$waktuMulai} - {$waktuSelesai} WIB",
                    'sudah_absen' => isset($presensiMuridKeys[$key]),
                    'status_pengawas' => $presPengawas?->status,
                    'peran_pengawas' => $peran,
                ];
            }
        }

        usort($tasks, function ($a, $b) {
            $cmpTime = strcmp($a['waktu_mulai'] ?? '', $b['waktu_mulai'] ?? '');
            if ($cmpTime !== 0) {
                return $cmpTime;
            }
            return strnatcasecmp($a['nama_ruangan'] ?? '', $b['nama_ruangan'] ?? '');
        });

        return $tasks;
    }

    public function pengumuman()
    {
        $today = date('Y-m-d');
        $pengumuman = Pengumuman::with('user')
            ->where('status', 'Terbit')
            ->where(function ($q) use ($today) {
                $q->whereNull('tanggal_mulai')
                    ->orWhere('tanggal_mulai', '<=', $today);
            })
            ->where(function ($q) use ($today) {
                $q->whereNull('tanggal_selesai')
                    ->orWhere('tanggal_selesai', '>=', $today);
            })
            ->latest()
            ->get()
            ->map(function ($p) {
                $penulis = $p->user?->name ?? 'Administrator';
                $tglMulai = $p->tanggal_mulai ? $p->tanggal_mulai->translatedFormat('d M Y') : null;
                $tglSelesai = $p->tanggal_selesai ? $p->tanggal_selesai->translatedFormat('d M Y') : null;
                $periodeBerlaku = 'Selamanya (Tanpa Batas)';
                if ($tglMulai || $tglSelesai) {
                    $periodeBerlaku = ($tglMulai ?? 'Seterusnya') . ' - ' . ($tglSelesai ?? 'Seterusnya');
                }

                return [
                    'id'                => $p->id,
                    'judul'             => $p->judul,
                    'konten_html'       => $p->konten,
                    'konten'            => strip_tags($p->konten ?? ''),
                    'tipe'              => $p->tipe ?? 'Informasi',
                    'status'            => $p->status ?? 'Terbit',
                    'target_audience'   => $p->target_audience ?? 'Semua',
                    'penulis'           => $penulis,
                    'periode_berlaku'   => $periodeBerlaku,
                    'lampiran_pdf_url'  => $p->lampiran_pdf_url,
                    'nama_file_pdf'     => $p->nama_file_pdf,
                    'tanggal_mulai'     => $p->tanggal_mulai ? $p->tanggal_mulai->format('d-m-Y') : ($p->created_at ? $p->created_at->format('d-m-Y') : date('d-m-Y')),
                    'created_at_format' => $p->created_at ? $p->created_at->translatedFormat('d F Y, H:i') : null,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $pengumuman
        ], 200);
    }

    public function kalendar()
    {
        $kalendar = KalendarPendidikan::orderBy('tanggal_mulai')->get();
        return response()->json([
            'success' => true,
            'data' => $kalendar
        ], 200);
    }
}
