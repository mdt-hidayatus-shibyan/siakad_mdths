<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\HariLibur;
use App\Models\JadwalPelajaran;
use App\Models\KalendarPendidikan;
use App\Models\Pengumuman;
use App\Models\PresensiKegiatanMurid;
use App\Models\PresensiKegiatanUstadz;
use App\Models\PresensiMurid;
use App\Models\PresensiUstadz;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\Ujian\JadwalUjian;
use App\Models\Ujian\PresensiPengawasUjian;
use App\Models\Ujian\PresensiUjian;
use App\Models\Ujian\Ujian;
use App\Traits\ResolvesMobileRuanganAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use ResolvesMobileRuanganAccess;

    public function index(Request $request)
    {
        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access);
            if ($guard) {
                return $guard;
            }
        }

        $ustadzId = $access['ustadz_id'];
        $ruanganSekretaris = $access['ruangan_sekretaris'];
        $ruanganSekretarisId = $access['ruangan_sekretaris_id'];
        $canInputPresensiMurid = $isSekretaris || !empty($access['ruangan_wali_ids']);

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

        // Total Jadwal Mingguan (Guru Utama maupun Pendamping, atau Ruangan Binaan untuk Sekretaris)
        if ($isSekretaris && $ruanganSekretarisId) {
            $totalJadwalMingguan = JadwalPelajaran::where('ruangan_id', $ruanganSekretarisId)->count();
        } else {
            $totalJadwalMingguan = $ustadzId
                ? JadwalPelajaran::forUstadz($ustadzId)->count()
                : 0;
        }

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
        $isEventHariIni = false;
        $eventInfoHariIni = null;

        if (!$isLiburHariIni) {
            // Cek apakah hari ini bertepatan dengan Event / Kegiatan Khusus (Hari Efektif Harian / Multi-Sesi)
            $eventPresensi = KalendarPendidikan::getActiveEventPresensi($todayDate);

            if ($eventPresensi) {
                $isEventHariIni = true;
                $sesiList = $eventPresensi->tipe_presensi === 'multi_sesi'
                    ? ($eventPresensi->sesi_kegiatan ?: ['Siang', 'Malam'])
                    : ['Harian'];
                if (empty($sesiList)) {
                    $sesiList = ['Harian'];
                }

                $kategoriKegiatan = $eventPresensi->kategoriKegiatan?->nama_kategori ?? 'Kegiatan';
                $eventInfoHariIni = [
                    'id'              => $eventPresensi->id,
                    'nama_kegiatan'   => $eventPresensi->nama_kegiatan,
                    'kategori'        => $kategoriKegiatan,
                    'tipe_presensi'   => $eventPresensi->tipe_presensi,
                    'sesi_list'       => array_values($sesiList),
                    'tanggal_mulai'   => $eventPresensi->tanggal_mulai?->format('Y-m-d'),
                    'tanggal_selesai' => $eventPresensi->tanggal_selesai?->format('Y-m-d'),
                    'keterangan'      => $eventPresensi->keterangan,
                ];

                if ($isSekretaris && $ruanganSekretaris) {
                    $ruanganWaliList = collect([$ruanganSekretaris->loadMissing('level')]);
                } else {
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
                }

                $ruanganWaliIds = $ruanganWaliList->pluck('id')->toArray();

                $presensiKegiatanUstadzBySesi = (!$isSekretaris && $ustadzId)
                    ? PresensiKegiatanUstadz::where('kalendar_pendidikan_id', $eventPresensi->id)
                        ->where('tanggal', $todayDate)
                        ->where('ustadz_id', $ustadzId)
                        ->get()
                        ->keyBy('sesi')
                    : collect();

                $presensiKegiatanMuridGrouped = !empty($ruanganWaliIds)
                    ? PresensiKegiatanMurid::where('kalendar_pendidikan_id', $eventPresensi->id)
                        ->where('tanggal', $todayDate)
                        ->whereIn('ruangan_id', $ruanganWaliIds)
                        ->get()
                        ->groupBy(fn($row) => $row->sesi . '_' . $row->ruangan_id)
                    : collect();

                $ustadzNama = $user->ustadz?->nama_lengkap ?? $user->name;
                $eventFormatted = [];

                foreach (array_values($sesiList) as $idx => $namaSesi) {
                    $jamText = match ($namaSesi) {
                        'Siang'  => '13:30 - 17:00 WIB',
                        'Malam'  => '19:30 - 23:00 WIB',
                        'Pagi'   => '08:00 - 11:30 WIB',
                        'Harian' => 'Hari Efektif Kegiatan',
                        default  => 'Sesi ' . $namaSesi,
                    };

                    $presUstadz = $presensiKegiatanUstadzBySesi->get($namaSesi);
                    $sudahAbsenUstadz = $presUstadz !== null;
                    $statusPresensiUstadz = $presUstadz ? $presUstadz->status : 'Belum Absen';

                    if ($ruanganWaliList->isNotEmpty()) {
                        foreach ($ruanganWaliList as $r) {
                            $muridRows = $presensiKegiatanMuridGrouped->get($namaSesi . '_' . $r->id, collect());
                            $sudahAbsenMurid = $muridRows->isNotEmpty();
                            $hadirCount = $muridRows->where('status', 'Hadir')->count();
                            $sakitCount = $muridRows->where('status', 'Sakit')->count();
                            $izinCount = $muridRows->where('status', 'Izin')->count();
                            $alphaCount = $muridRows->where('status', 'Alpha')->count();

                            if (($isSekretaris && $sudahAbsenMurid) || (!$isSekretaris && $sudahAbsenMurid && $sudahAbsenUstadz)) {
                                $presensiSelesaiCount++;
                            }

                            $eventFormatted[] = [
                                'id'                     => ($idx + 1) * 1000 + $eventPresensi->id,
                                'jam_ke'                 => $namaSesi,
                                'jam'                    => $jamText,
                                'mapel'                  => $eventPresensi->nama_kegiatan,
                                'kelas'                  => $r->nama_ruangan,
                                'guru'                   => $ustadzNama,
                                'is_utama'               => true,
                                'peran'                  => $isSekretaris ? 'Sekretaris Ruangan' : 'Wali Ruangan',
                                'is_team_teaching'       => false,
                                'sudah_absen'            => $sudahAbsenMurid,
                                'sudah_absen_murid'      => $sudahAbsenMurid,
                                'can_absen_murid'        => true,
                                'sudah_absen_ustadz'     => $sudahAbsenUstadz,
                                'status_presensi_ustadz' => $statusPresensiUstadz,
                                'is_bebas_kbm'           => false,
                                'keterangan_bebas_kbm'   => null,
                                'is_ujian'               => false,
                                'is_ujian_imni'          => false,
                                'nama_ujian'             => null,
                                'ujian_id'               => null,
                                'is_event'               => true,
                                'kalendar_pendidikan_id' => $eventPresensi->id,
                                'sesi'                   => $namaSesi,
                                'nama_kegiatan'          => $eventPresensi->nama_kegiatan,
                                'kategori_kegiatan'      => $kategoriKegiatan,
                                'tipe_presensi'          => $eventPresensi->tipe_presensi,
                                'ruangan_id'             => $r->id,
                                'hadir_count'            => $hadirCount,
                                'sakit_count'            => $sakitCount,
                                'izin_count'             => $izinCount,
                                'alpha_count'            => $alphaCount,
                            ];
                        }
                    } else {
                        if ($sudahAbsenUstadz) {
                            $presensiSelesaiCount++;
                        }

                        $eventFormatted[] = [
                            'id'                     => ($idx + 1) * 1000 + $eventPresensi->id,
                            'jam_ke'                 => $namaSesi,
                            'jam'                    => $jamText,
                            'mapel'                  => $eventPresensi->nama_kegiatan,
                            'kelas'                  => 'Agenda Madrasah',
                            'guru'                   => $ustadzNama,
                            'is_utama'               => true,
                            'peran'                  => 'Peserta Kegiatan',
                            'is_team_teaching'       => false,
                            'sudah_absen'            => false,
                            'sudah_absen_murid'      => false,
                            'can_absen_murid'        => false,
                            'sudah_absen_ustadz'     => $sudahAbsenUstadz,
                            'status_presensi_ustadz' => $statusPresensiUstadz,
                            'is_bebas_kbm'           => false,
                            'keterangan_bebas_kbm'   => null,
                            'is_ujian'               => false,
                            'is_ujian_imni'          => false,
                            'nama_ujian'             => null,
                            'ujian_id'               => null,
                            'is_event'               => true,
                            'kalendar_pendidikan_id' => $eventPresensi->id,
                            'sesi'                   => $namaSesi,
                            'nama_kegiatan'          => $eventPresensi->nama_kegiatan,
                            'kategori_kegiatan'      => $kategoriKegiatan,
                            'tipe_presensi'          => $eventPresensi->tipe_presensi,
                            'ruangan_id'             => null,
                            'hadir_count'            => 0,
                            'sakit_count'            => 0,
                            'izin_count'             => 0,
                            'alpha_count'            => 0,
                        ];
                    }
                }

                $formattedJadwal = collect($eventFormatted);
                $jadwalHariIniCount = $formattedJadwal->count();
            } else {
            $jadwalHariIniQuery = JadwalPelajaran::with(['mataPelajaran', 'ruangan.level', 'ustadz', 'ustadzs'])
                ->where('hari', $hariIni);

            if ($isSekretaris && $ruanganSekretarisId) {
                $jadwalHariIniQuery->where('ruangan_id', $ruanganSekretarisId);
            } elseif ($ustadzId) {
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
                // Jika tidak ada jadwal KBM reguler hari ini, cek apakah ruangan binaan sedang IMNI atau ujian global non-IMNI
                if ($isSekretaris && $ruanganSekretaris) {
                    $ruanganWaliList = collect([$ruanganSekretaris->loadMissing('level')]);
                } else {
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
                }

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

            $formattedJadwal = $jadwalHariIniList->map(function ($j) use ($sudahAbsenMuridMap, $presensiUstadzList, &$presensiSelesaiCount, $ustadzId, $isSekretaris, $todayDate, $ujianPerJadwal, $canInputPresensiMurid) {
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

                if ((($canInputPresensiMurid ? $sudahAbsenMurid : true) && $sudahAbsenUstadz) || $isBebasKbm || $isUjianItem) {
                    $presensiSelesaiCount++;
                }

                $jamText = match ($j->jam_ke) {
                    'Nadzoman' => '13:45 - 14:00 WIB',
                    '1' => '14:00 - 14:45 WIB',
                    '2' => '15:30 - 16:15 WIB',
                    'Ekstra' => '20:00 - 21:00 WIB',
                    default => 'Jam Ke-' . $j->jam_ke,
                };

                // Periksa peran user: apakah Guru Utama atau Guru Pendamping (atau Sekretaris Ruangan)
                $isUtama = false;
                $peranLabel = 'Guru Pendamping';
                if ($isSekretaris) {
                    $peranLabel = 'Sekretaris Ruangan';
                } elseif ($ustadzId) {
                    $isUtama = ($j->ustadz_id == $ustadzId);
                    $currentUserPivot = $j->ustadzs->firstWhere('id', $ustadzId);
                    if ($currentUserPivot && isset($currentUserPivot->pivot->is_utama)) {
                        $isUtama = (bool) $currentUserPivot->pivot->is_utama;
                    }
                    $peranLabel = $isUtama ? 'Guru Utama' : 'Guru Pendamping';
                }

                return [
                    'id'                     => $j->id,
                    'jam_ke'                 => $j->jam_ke,
                    'jam'                    => $jamText,
                    'mapel'                  => $j->mataPelajaran->nama_mapel ?? 'Pelajaran',
                    'kelas'                  => $j->ruangan->nama_ruangan ?? '-',
                    'guru'                   => $j->daftar_nama_pengampu,
                    'is_utama'               => $isUtama,
                    'peran'                  => $peranLabel,
                    'is_team_teaching'       => $j->daftar_ustadz->count() > 1,
                    'sudah_absen'            => $sudahAbsenMurid, // backward compatibility
                    'sudah_absen_murid'      => $sudahAbsenMurid,
                    'can_absen_murid'        => $canInputPresensiMurid,
                    'sudah_absen_ustadz'     => $sudahAbsenUstadz,
                    'status_presensi_ustadz' => $statusPresensiUstadz,
                    'is_bebas_kbm'           => $isBebasKbm,
                    'keterangan_bebas_kbm'   => $keteranganBebasKbm,
                    'is_ujian'               => $isUjianItem,
                    'is_ujian_imni'          => $isUjianImniItem,
                    'nama_ujian'             => $ujianItem?->nama_ujian,
                    'ujian_id'               => $ujianItem?->id,
                    'is_event'               => false,
                ];
            });
            }
        }

        // Total Murid Wali / Ruangan Sekretaris
        $totalMuridWali = 0;
        if ($isSekretaris && $ruanganSekretaris) {
            $totalMuridWali = $ruanganSekretaris->murids()->count();
        } elseif ($tahunAktif && $ustadzId) {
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
            ->when(
                $isSekretaris,
                fn($q) => $q->whereIn('target_audience', ['Ustadz', 'Murid', 'Semua']),
                fn($q) => $q->where('target_audience', 'Ustadz')
            )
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

        if ($isSekretaris && $ruanganSekretaris) {
            if ($isUjianHariIni) {
                $formattedJadwal = collect();
            }
            $jadwalUjianHariIni = $this->getJadwalUjianRuanganHariIni(
                $ruanganSekretaris,
                $tahunAktif?->id,
                $todayDate
            );
        } else {
            $jadwalUjianHariIni = $this->getJadwalUjianMengawasHariIni(
                $ustadzId,
                $tahunAktif?->id,
                $todayDate
            );
        }

        return response()->json([
            'success' => true,
            'data' => [
                'is_libur_hari_ini' => $isLiburHariIni,
                'keterangan_libur_hari_ini' => $keteranganLiburHariIni,
                'is_event_hari_ini' => $isEventHariIni,
                'event_info_hari_ini' => $eventInfoHariIni,
                'can_input_presensi_murid' => $canInputPresensiMurid,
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

        $hasActiveImda2 = Ujian::where('is_active', true)
            ->whereRaw("UPPER(COALESCE(tipe_ujian, '')) = 'IMDA 2'")
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->exists();

        $jadwalsToday = JadwalUjian::with(['ujian', 'mataPelajaran', 'level', 'pengawas'])
            ->whereDate('tanggal_ujian', $todayDate)
            ->whereHas('ujian', function ($u) use ($tahunId, $hasActiveImda2) {
                $u->when($tahunId, fn($tp) => $tp->where('tahun_pelajaran_id', $tahunId))
                    ->where(function ($scope) use ($hasActiveImda2) {
                        // 1. Ujian aktif non-IMNI (IMDA 1, IMDA 2, dll)
                        $scope->where(function ($reg) {
                            $reg->where('is_active', true)
                                ->whereRaw("UPPER(COALESCE(tipe_ujian, '')) != 'IMNI'");
                        })
                        // 2. IMNI TPQ (berjalan bersamaan dengan IMDA 2 atau saat diaktifkan langsung)
                        ->orWhere(function ($imniTpq) use ($hasActiveImda2) {
                            $imniTpq->whereRaw("UPPER(COALESCE(tipe_ujian, '')) = 'IMNI'")
                                ->where(function ($tpqCond) {
                                    $tpqCond->where('tingkat_id', 1)
                                        ->orWhere('nama_ujian', 'like', '%TPQ%');
                                });
                            if (!$hasActiveImda2) {
                                $imniTpq->where('is_active', true);
                            }
                        });
                    });
            })
            ->orderBy('waktu_mulai', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        if ($jadwalsToday->isEmpty()) {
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

        $tasks = [];

        // Tugas mengawas ujian aktif (IMDA 1, IMDA 2, dan IMNI TPQ) dari JadwalUjian hari ini
        foreach ($jadwalsToday as $j) {
            $isImni = $j->ujian?->isImni() ?? false;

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
                $peran = $isImni
                    ? (($presPengawas && $presPengawas->ustadz_pengganti_id == $ustadzId)
                        ? 'Badal Pengawas IMNI TPQ'
                        : 'Pengawas IMNI TPQ')
                    : (($presPengawas && $presPengawas->ustadz_pengganti_id == $ustadzId)
                        ? 'Badal Pengawas'
                        : 'Pengawas Ujian');

                $tasks[] = [
                    'id' => $j->id,
                    'ujian_id' => $j->ujian_id,
                    'nama_ujian' => $j->ujian?->nama_ujian ?? 'Ujian Madrasah',
                    'tipe_ujian' => $isImni ? 'IMNI TPQ' : ($j->ujian?->tipe_ujian ?? 'Ujian'),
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

    /**
     * Ambil daftar jadwal ujian / IMNI hari ini khusus untuk ruangan binaan Sekretaris.
     */
    private function getJadwalUjianRuanganHariIni(Ruangan $ruangan, ?int $tahunId, string $todayDate): array
    {
        $ruangan->loadMissing(['level', 'waliRuangan', 'ustadz']);
        $level = $ruangan->level;
        if (!$level) {
            return [];
        }

        $jadwalsToday = JadwalUjian::with(['ujian', 'mataPelajaran', 'level', 'pengawas'])
            ->whereDate('tanggal_ujian', $todayDate)
            ->where('level_id', $level->id)
            ->whereHas('ujian', function ($q) use ($tahunId) {
                $q->when($tahunId, fn($tp) => $tp->where('tahun_pelajaran_id', $tahunId));
            })
            ->orderBy('waktu_mulai', 'asc')
            ->orderBy('id', 'asc')
            ->get()
            ->filter(fn($j) => $j->ujian && $j->ujian->appliesToLevelInPresensi($level))
            ->values();

        if ($jadwalsToday->isEmpty()) {
            return [];
        }

        $jadwalKbmByMapel = JadwalPelajaran::with(['ustadz', 'ustadzs'])
            ->where('ruangan_id', $ruangan->id)
            ->get()
            ->keyBy('mata_pelajaran_id');

        $waliNama = $ruangan->waliRuangan?->nama_lengkap
            ?? $ruangan->ustadz?->nama_lengkap
            ?? 'Pengawas Ruangan';

        return $jadwalsToday->map(function ($j) use ($ruangan, $level, $jadwalKbmByMapel, $waliNama) {
            $isImni = $j->ujian?->isImni() ?? false;
            $waktuMulai = $j->jam_mulai_format;
            $waktuSelesai = $j->jam_selesai_format;
            $jamText = ($waktuMulai && $waktuSelesai)
                ? "{$waktuMulai} - {$waktuSelesai} WIB"
                : ($waktuMulai ? "{$waktuMulai} WIB" : 'Waktu Belum Diatur');

            if ($j->pengawas) {
                $namaPengawas = $j->pengawas->nama_lengkap;
            } elseif ($j->mata_pelajaran_id && isset($jadwalKbmByMapel[$j->mata_pelajaran_id])) {
                $namaPengawas = $jadwalKbmByMapel[$j->mata_pelajaran_id]->daftar_nama_pengampu ?: $waliNama;
            } else {
                $namaPengawas = $waliNama;
            }

            return [
                'id' => $j->id,
                'ujian_id' => $j->ujian_id,
                'nama_ujian' => $j->ujian?->nama_ujian ?? 'Ujian Madrasah',
                'tipe_ujian' => $j->ujian?->tipe_ujian ?? ($isImni ? 'IMNI' : 'Ujian'),
                'is_ujian_imni' => $isImni,
                'mata_pelajaran_id' => $j->mata_pelajaran_id,
                'nama_mapel' => $j->nama_mapel,
                'ruangan_id' => $ruangan->id,
                'ruangan_imni_id' => null,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'nama_level' => $level->nama_level ?? '-',
                'waktu_mulai' => $waktuMulai ?? '',
                'waktu_selesai' => $waktuSelesai ?? '',
                'jam' => $jamText,
                'sudah_absen' => false,
                'status_pengawas' => null,
                'peran_pengawas' => $namaPengawas,
            ];
        })->toArray();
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
