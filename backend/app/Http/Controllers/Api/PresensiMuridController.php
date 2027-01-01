<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BulanHijriyah;
use App\Models\HariLibur;
use App\Models\JadwalPelajaran;
use App\Models\KalendarPendidikan;
use App\Models\PresensiKegiatanMurid;
use App\Models\PresensiKegiatanUstadz;
use App\Models\PresensiMurid;
use App\Models\PresensiUstadz;
use App\Models\Ruangan;
use App\Models\Semester;
use App\Models\TahunPelajaran;
use App\Repositories\MuridRuanganRepository;
use App\Traits\ResolvesMobileRuanganAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class PresensiMuridController extends Controller
{
    use ResolvesMobileRuanganAccess;

    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    /**
     * Ambil daftar sesi KBM murid untuk presensi kelas harian
     */
    public function getSesi(Request $request)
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
        } elseif (!$access['ustadz_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak terhubung dengan data Ustadz/Pengajar.',
                'data' => []
            ], 403);
        }

        $ustadzId = $access['ustadz_id'];
        $ruanganSekretarisId = $access['ruangan_sekretaris_id'];

        $tanggal = $request->tanggal ? Carbon::parse($request->tanggal)->format('Y-m-d') : date('Y-m-d');

        $mapHari = [
            'Sunday'    => 'Ahad',
            'Monday'    => 'Senin',
            'Tuesday'   => 'Selasa',
            'Wednesday' => 'Rabu',
            'Thursday'  => 'Kamis',
            'Friday'    => 'Jumat',
            'Saturday'  => 'Sabtu'
        ];
        $hari = $mapHari[Carbon::parse($tanggal)->format('l')];

        // 1. Cek Hari Libur / Bebas KBM Seharian Penuh & Libur Rutin Jumat
        $checkLiburSeharian = HariLibur::checkBebasKbm($tanggal, null);
        $isLibur = $checkLiburSeharian['is_libur'] && $checkLiburSeharian['is_seharian'];
        $keteranganLibur = $isLibur ? $checkLiburSeharian['keterangan'] : null;

        // Jika hari libur seharian penuh, sesi presensi murid TIDAK DITAMPILKAN (kosong)
        if ($isLibur) {
            return response()->json([
                'success' => true,
                'is_libur' => true,
                'keterangan_libur' => $keteranganLibur,
                'data' => []
            ], 200);
        }

        // 2. Cek apakah ustadz yang login adalah Wali Ruangan (atau Sekretaris Ruangan)
        if ($isSekretaris) {
            $ruanganWaliList = collect([$access['ruangan_sekretaris']?->loadMissing('level')])->filter();
            $ruanganWaliIds = [$ruanganSekretarisId];
            $ruanganWaliNama = $access['ruangan_sekretaris']?->nama_ruangan ?? '';

            // 3. Query Jadwal Hari Aktif: Sekretaris dikunci ketat ke ruangan binaannya
            $query = JadwalPelajaran::with(['mataPelajaran', 'ruangan.level', 'ustadz', 'ustadzs'])
                ->where('hari', $hari)
                ->where('ruangan_id', $ruanganSekretarisId);
        } else {
            $ruanganWaliList = Ruangan::with('level')
                ->where('ustadz_id', $ustadzId)
                ->when($tahunAktif, function ($q) use ($tahunAktif) {
                    $q->where(function ($sub) use ($tahunAktif) {
                        $sub->where('tahun_pelajaran_id', $tahunAktif->id)
                            ->orWhereNull('tahun_pelajaran_id');
                    });
                })
                ->get();

            $ruanganWaliIds = $ruanganWaliList->pluck('id')->toArray();
            $ruanganWaliNama = $ruanganWaliList->pluck('nama_ruangan')->join(', ');

            // 3. Query Jadwal Hari Aktif:
            // - Mengambil jadwal mengajar pribadi ustadz (forUstadz: utama maupun multi-pengampu)
            // - ATAU jika dia adalah Wali Ruangan, mencakup juga seluruh jadwal di ruangan binaannya
            $query = JadwalPelajaran::with(['mataPelajaran', 'ruangan.level', 'ustadz', 'ustadzs'])
                ->where('hari', $hari);

            if (!empty($ruanganWaliIds)) {
                $query->where(function ($q) use ($ustadzId, $ruanganWaliIds) {
                    $q->forUstadz($ustadzId)
                        ->orWhereIn('ruangan_id', $ruanganWaliIds);
                });
            } else {
                $query->forUstadz($ustadzId);
            }
        }

        $jadwals = $query->get()->sortBy([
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

        // 4. Cek apakah tanggal bertepatan dengan Event / Kegiatan Khusus (Non-KBM / Haflah / Multi-Sesi)
        $eventPresensi = KalendarPendidikan::getActiveEventPresensi($tanggal);
        if ($eventPresensi) {
            $sesiList = $eventPresensi->sesi_kegiatan ?? ($eventPresensi->tipe_presensi === 'harian' ? ['Harian'] : ['Siang', 'Malam']);
            if (empty($sesiList)) {
                $sesiList = ['Harian'];
            }

            $eventInfoPayload = [
                'id'              => $eventPresensi->id,
                'nama_kegiatan'   => $eventPresensi->nama_kegiatan,
                'kategori'        => $eventPresensi->kategoriKegiatan?->nama_kategori ?? 'Kegiatan',
                'tipe_presensi'   => $eventPresensi->tipe_presensi,
                'sesi_list'       => $sesiList,
                'tanggal_mulai'   => $eventPresensi->tanggal_mulai->format('Y-m-d'),
                'tanggal_selesai' => $eventPresensi->tanggal_selesai->format('Y-m-d'),
            ];

            // Ustadz yang bukan Wali Ruangan tidak dapat menginput presensi murid pada hari efektif / kegiatan khusus
            if (!$isSekretaris && empty($ruanganWaliIds)) {
                return response()->json([
                    'success'            => true,
                    'is_libur'           => false,
                    'keterangan_libur'   => null,
                    'is_ujian'           => false,
                    'is_ujian_imni'      => false,
                    'nama_ujian'         => null,
                    'ujian_id'           => null,
                    'is_event'           => true,
                    'event_info'         => $eventInfoPayload,
                    'is_wali_ruangan'    => false,
                    'can_input_presensi' => false,
                    'restricted_message' => 'Akses input presensi murid pada hari efektif / kegiatan khusus hanya diperuntukkan bagi Wali Ruangan.',
                    'ruangan_wali'       => null,
                    'data'               => [],
                ], 200);
            }

            // Ambil ruangan binaan Wali Ruangan / Sekretaris Ruangan
            $ruangans = $ruanganWaliList;

            $eventData = [];
            foreach ($sesiList as $namaSesi) {
                foreach ($ruangans as $r) {
                    $muridAktifList = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($r->id, $tahunAktif?->id ?? 0);
                    $totalMurid = $muridAktifList->count();

                    $existingPresensi = PresensiKegiatanMurid::where('kalendar_pendidikan_id', $eventPresensi->id)
                        ->where('tanggal', $tanggal)
                        ->where('sesi', $namaSesi)
                        ->where('ruangan_id', $r->id)
                        ->get();

                    $sudahAbsen = $existingPresensi->isNotEmpty();
                    $hadirCount = $existingPresensi->where('status', 'Hadir')->count();
                    $sakitCount = $existingPresensi->where('status', 'Sakit')->count();
                    $izinCount = $existingPresensi->where('status', 'Izin')->count();
                    $alphaCount = $existingPresensi->where('status', 'Alpha')->count();

                    $isMilikWali = in_array($r->id, $ruanganWaliIds);

                    $jamText = match ($namaSesi) {
                        'Siang'  => '13:30 - 17:00 WIB',
                        'Malam'  => '19:30 - 23:00 WIB',
                        'Pagi'   => '08:00 - 11:30 WIB',
                        'Harian' => 'Hari Efektif Kegiatan',
                        default  => 'Sesi ' . $namaSesi,
                    };

                    $eventData[] = [
                        'id'                     => $r->id,
                        'kalendar_pendidikan_id' => $eventPresensi->id,
                        'sesi'                   => $namaSesi,
                        'jam'                    => $jamText,
                        'pelajaran'              => $eventPresensi->nama_kegiatan,
                        'nama_kegiatan'          => $eventPresensi->nama_kegiatan,
                        'kategori'               => $eventPresensi->kategoriKegiatan?->nama_kategori ?? 'Kegiatan',
                        'ruangan_id'             => $r->id,
                        'kelas'                  => $r->nama_ruangan,
                        'level'                  => $r->level?->nama_level ?? '-',
                        'total_murid'            => $totalMurid,
                        'sudah_absen'            => $sudahAbsen,
                        'hadir_count'            => $hadirCount,
                        'sakit_count'            => $sakitCount,
                        'izin_count'             => $izinCount,
                        'alpha_count'            => $alphaCount,
                        'is_milik_wali'          => $isMilikWali,
                        'is_event'               => true,
                    ];
                }
            }

            return response()->json([
                'success'            => true,
                'is_libur'           => false,
                'keterangan_libur'   => null,
                'is_ujian'           => false,
                'is_ujian_imni'      => false,
                'nama_ujian'         => null,
                'ujian_id'           => null,
                'is_event'           => true,
                'event_info'         => $eventInfoPayload,
                'is_wali_ruangan'    => true,
                'can_input_presensi' => true,
                'restricted_message' => null,
                'ruangan_wali'       => $ruanganWaliNama ?: null,
                'data'               => $eventData
            ], 200);
        }

        // 5. Cek apakah tanggal bertepatan dengan masa / jadwal Ujian (Madrasah / IMNI) per level kelas
        $activeUjians = \App\Models\Ujian\Ujian::whereDate('tanggal_mulai', '<=', $tanggal)
            ->whereDate('tanggal_selesai', '>=', $tanggal)
            ->get();
        $jadwalUjiansOnDate = \App\Models\Ujian\JadwalUjian::with('ujian')
            ->whereDate('tanggal_ujian', $tanggal)
            ->get();

        $ujianPerJadwal = [];
        foreach ($jadwals as $j) {
            $ujianPerJadwal[$j->id] = \App\Models\Ujian\Ujian::resolveForTanggalAndLevel(
                $tanggal,
                $j->ruangan?->level,
                $activeUjians,
                $jadwalUjiansOnDate
            );
        }

        $isUjian = false;
        $isUjianImni = false;
        $namaUjian = null;
        $ujianId = null;

        if ($jadwals->isNotEmpty()) {
            $blockingUjians = collect($ujianPerJadwal)->filter();
            // Jika SEMUA sesi hari ini merupakan kelas Ujian (IMDA atau semua IMNI), alihkan satu layar
            // Jika hanya SEBAGIAN kelas IMNI (mis. campuran 6 IBT + 2 IBT), tampilkan per-item agar kelas non-IMNI tetap berjalan seperti biasa
            if ($blockingUjians->count() === $jadwals->count()) {
                $firstUjian = $blockingUjians->first();
                $isUjian = true;
                $isUjianImni = $blockingUjians->every(fn($u) => $u->isImni());
                $namaUjian = $firstUjian->nama_ujian;
                $ujianId = $firstUjian->id;
            }
        } else {
            if ($ruanganWaliList->isNotEmpty()) {
                $waliExams = $ruanganWaliList->map(fn($rw) => \App\Models\Ujian\Ujian::resolveForTanggalAndLevel(
                    $tanggal,
                    $rw->level,
                    $activeUjians,
                    $jadwalUjiansOnDate
                ))->filter();
                if ($waliExams->count() === $ruanganWaliList->count()) {
                    $firstUjian = $waliExams->first();
                    $isUjian = true;
                    $isUjianImni = $waliExams->every(fn($u) => $u->isImni());
                    $namaUjian = $firstUjian->nama_ujian;
                    $ujianId = $firstUjian->id;
                }
            } else {
                $globalUjian = \App\Models\Ujian\Ujian::findGlobalNonImniForTanggal($tanggal, $activeUjians, $jadwalUjiansOnDate);
                if ($globalUjian) {
                    $isUjian = true;
                    $isUjianImni = false;
                    $namaUjian = $globalUjian->nama_ujian;
                    $ujianId = $globalUjian->id;
                }
            }
        }

        if ($isUjian) {
            return response()->json([
                'success' => true,
                'is_libur' => false,
                'keterangan_libur' => null,
                'is_ujian' => true,
                'is_ujian_imni' => $isUjianImni,
                'nama_ujian' => $namaUjian,
                'ujian_id' => $ujianId,
                'is_event' => false,
                'event_info' => null,
                'is_wali_ruangan' => $isSekretaris || !empty($ruanganWaliIds),
                'can_input_presensi' => true,
                'restricted_message' => null,
                'ruangan_wali' => $ruanganWaliNama ?: null,
                'data' => []
            ], 200);
        }

        // Bulk query status presensi jadwal pada tanggal terpilih untuk eliminasi N+1
        $jadwalIds = $jadwals->pluck('id')->toArray();
        $sudahAbsenMap = !empty($jadwalIds)
            ? PresensiMurid::whereIn('jadwal_pelajaran_id', $jadwalIds)
            ->where('tanggal', $tanggal)
            ->pluck('jadwal_pelajaran_id')
            ->flip()
            ->toArray()
            : [];

        $data = $jadwals->map(function ($j) use ($sudahAbsenMap, $ruanganWaliIds, $ustadzId, $tanggal, $ujianPerJadwal) {
            $checkSesi = HariLibur::checkBebasKbm($tanggal, $j->jam_ke, $j->ruangan_id, $j->ruangan?->level_id);
            $isBebasKbm = $checkSesi['is_libur'];
            $keteranganBebasKbm = $checkSesi['keterangan'];

            $ujianItem = $ujianPerJadwal[$j->id] ?? null;
            $isUjianItem = ($ujianItem !== null);
            $isUjianImniItem = $ujianItem ? $ujianItem->isImni() : false;

            $sudahAbsen = isset($sudahAbsenMap[$j->id]);
            $isPengampuJadwal = $ustadzId ? $j->daftar_ustadz->contains('id', $ustadzId) : false;
            $isMilikWali = in_array($j->ruangan_id, $ruanganWaliIds) && !$isPengampuJadwal;

            $jamText = match ($j->jam_ke) {
                'Nadzoman' => '13:45 - 14:00 WIB',
                '1' => '14:00 - 14:45 WIB',
                '2' => '15:30 - 16:15 WIB',
                'Ekstra' => '20:00 - 21:00 WIB',
                default => 'Jam Ke-' . $j->jam_ke,
            };

            return [
                'id'                   => $j->id,
                'jam_ke'               => $j->jam_ke,
                'jam'                  => $jamText,
                'pelajaran'            => $j->mataPelajaran->nama_mapel ?? 'Pelajaran',
                'kelas'                => $j->ruangan->nama_ruangan ?? '-',
                'guru'                 => $j->daftar_nama_pengampu,
                'is_milik_wali'        => $isMilikWali,
                'sudah_absen'          => $sudahAbsen,
                'is_bebas_kbm'         => $isBebasKbm,
                'keterangan_bebas_kbm' => $keteranganBebasKbm,
                'is_ujian'             => $isUjianItem,
                'is_ujian_imni'        => $isUjianImniItem,
                'nama_ujian'           => $ujianItem?->nama_ujian,
                'ujian_id'             => $ujianItem?->id,
            ];
        });

        return response()->json([
            'success' => true,
            'is_libur' => false,
            'keterangan_libur' => null,
            'is_ujian' => false,
            'is_ujian_imni' => false,
            'nama_ujian' => null,
            'ujian_id' => null,
            'is_event' => false,
            'event_info' => null,
            'is_wali_ruangan' => $isSekretaris || !empty($ruanganWaliIds),
            'can_input_presensi' => true,
            'restricted_message' => null,
            'ruangan_wali' => $ruanganWaliNama ?: null,
            'data' => $data
        ], 200);
    }

    /**
     * Ambil daftar murid pada sesi KBM untuk diisi presensinya
     */
    public function getMurid(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'jadwal_id' => 'required|exists:jadwal_pelajarans,id',
            'tanggal' => 'required|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access);
            if ($guard) {
                return $guard;
            }
        } elseif (!$access['ustadz_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak terhubung dengan profil Ustadz.'
            ], 403);
        }

        $ustadzId = $access['ustadz_id'];
        $tanggal = Carbon::parse($request->tanggal)->format('Y-m-d');

        $jadwal = JadwalPelajaran::with(['ruangan', 'ustadz', 'ustadzs'])->findOrFail($request->jadwal_id);

        if ($isSekretaris) {
            $guardRoom = $this->guardSekretarisRuangan($user, $access, (int) $jadwal->ruangan_id);
            if ($guardRoom) {
                return $guardRoom;
            }
        }

        // Cek Bebas KBM / Hari Libur untuk sesi ini
        $checkBebas = HariLibur::checkBebasKbm($tanggal, $jadwal->jam_ke, $jadwal->ruangan_id, $jadwal->ruangan?->level_id);
        if ($checkBebas['is_libur']) {
            return response()->json([
                'success' => false,
                'is_libur' => true,
                'message' => 'Sesi KBM ini bebas KBM / libur (' . $checkBebas['keterangan'] . '). Presensi murid ditiadakan.',
                'data' => []
            ], 422);
        }

        // Cek apakah sesi ini merupakan Guru Pengganti (Badal) pada hari KBM reguler
        if ($isSekretaris) {
            $isBadal = false;
        } else {
            $ruanganWaliIds = $access['ruangan_wali_ids'];
            $isGuruPengajar = $jadwal->daftar_ustadz->contains('id', $ustadzId);
            $isWaliRuangan = in_array($jadwal->ruangan_id, $ruanganWaliIds);
            $isBadal = !$isGuruPengajar && !$isWaliRuangan;
        }

        // Cari Tahun Pelajaran dari Tanggal / Bulan Hijriyah
        $bulan = BulanHijriyah::whereDate('tanggal_mulai_masehi', '<=', $tanggal)
            ->whereDate('tanggal_selesai_masehi', '>=', $tanggal)
            ->first();

        $tahunPelajaranId = $bulan ? $bulan->tahun_pelajaran_id : null;
        if (!$tahunPelajaranId) {
            $sem = Semester::where('is_active', true)->first();
            $tahunPelajaranId = $sem ? $sem->tahun_pelajaran_id : null;
        }
        if (!$tahunPelajaranId) {
            $tahunPelajaranId = $jadwal->ruangan->tahun_pelajaran_id ?? ($tahunAktif->id ?? null);
        }

        // Ambil data murid kelas
        $murids = $this->muridRuanganRepo->getMuridByRuanganAndTahun($jadwal->ruangan_id, $tahunPelajaranId, 'Aktif');

        // Ambil presensi tersimpan jika sudah pernah diinput
        $presensiTersimpan = PresensiMurid::where('tanggal', $tanggal)
            ->where('jadwal_pelajaran_id', $jadwal->id)
            ->get()
            ->keyBy('murid_id');

        $data = $murids->map(function ($m) use ($presensiTersimpan) {
            $existing = $presensiTersimpan->get($m->id);
            return [
                'murid_id' => $m->id,
                'nama' => $m->nama_lengkap ?? $m->nama,
                'nism' => $m->nism,
                'jenis_kelamin' => $m->jenis_kelamin,
                'status' => $existing ? $existing->status : null,
            ];
        });

        return response()->json([
            'success' => true,
            'is_badal' => $isBadal,
            'data' => $data
        ], 200);
    }

    /**
     * Simpan / Perbarui Presensi Murid KBM
     */
    public function simpan(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'jadwal_id' => 'required|exists:jadwal_pelajarans,id',
            'tanggal' => 'required|date',
            'is_badal' => 'nullable|boolean',
            'status_ustadz' => 'nullable|in:Hadir,Sakit,Izin,Alpha,Kosong',
            'alasan_badal' => 'nullable|string|max:255',
            'presensi' => 'required|array',
            'presensi.*.murid_id' => 'required|exists:murids,id',
            'presensi.*.status' => 'nullable|in:Hadir,Sakit,Izin,Alpha,Dispensasi',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Data presensi tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access);
            if ($guard) {
                return $guard;
            }
        } elseif (!$access['ustadz_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak terhubung dengan profil Ustadz.'
            ], 403);
        }

        $ustadz = $user->ustadz;
        $ustadzId = $access['ustadz_id'];
        $tanggal = Carbon::parse($request->tanggal)->format('Y-m-d');

        $jadwal = JadwalPelajaran::with(['ustadz', 'ustadzs', 'ruangan'])->findOrFail($request->jadwal_id);

        if ($isSekretaris) {
            $guardRoom = $this->guardSekretarisRuangan($user, $access, (int) $jadwal->ruangan_id);
            if ($guardRoom) {
                return $guardRoom;
            }
        }

        // Cek Bebas KBM / Hari Libur untuk sesi ini
        $checkBebas = HariLibur::checkBebasKbm($tanggal, $jadwal->jam_ke, $jadwal->ruangan_id, $jadwal->ruangan?->level_id);
        if ($checkBebas['is_libur']) {
            return response()->json([
                'success' => false,
                'message' => 'Pencatatan presensi ditolak karena sesi KBM ini bebas KBM / libur (' . $checkBebas['keterangan'] . ').'
            ], 422);
        }

        // Cek apakah sesi ini merupakan Guru Pengganti (Badal) pada hari KBM reguler
        if ($isSekretaris) {
            $isBadal = false;
        } else {
            $ruanganWaliIds = $access['ruangan_wali_ids'];
            $isGuruPengajar = $jadwal->daftar_ustadz->contains('id', $ustadzId);
            $isWaliRuangan = in_array($jadwal->ruangan_id, $ruanganWaliIds);
            $isBadal = !$isGuruPengajar && !$isWaliRuangan;
        }

        // Cari semester berdasarkan tanggal
        $bulan = BulanHijriyah::whereDate('tanggal_mulai_masehi', '<=', $tanggal)
            ->whereDate('tanggal_selesai_masehi', '>=', $tanggal)
            ->first();

        $semesterId = $bulan ? $bulan->semester_id : null;
        if (!$semesterId) {
            $sem = Semester::where('is_active', true)->first();
            $semesterId = $sem ? $sem->id : null;
        }

        DB::beginTransaction();
        try {
            // Jika disimpan oleh Guru Pengganti (Badal), catat otomatis pada presensi ustadz (tidak berlaku untuk Sekretaris)
            if (!$isSekretaris && ($isBadal || $request->boolean('is_badal'))) {
                $primaryUstadzId = $jadwal->ustadz_id ?? $jadwal->daftar_ustadz->first()?->id;
                if ($primaryUstadzId) {
                    $presUstadz = PresensiUstadz::where('tanggal', $tanggal)
                        ->where('jadwal_pelajaran_id', $jadwal->id)
                        ->where('ustadz_id', $primaryUstadzId)
                        ->first();

                    $statusUstadz = $request->input('status_ustadz', 'Izin');
                    if (!in_array($statusUstadz, ['Hadir', 'Sakit', 'Izin', 'Alpha', 'Kosong'])) {
                        $statusUstadz = 'Izin';
                    }

                    $alasanBadal = $request->input('alasan_badal') ?? $request->input('keterangan_badal') ?? $request->input('keterangan');

                    if ($presUstadz) {
                        $presUstadz->ustadz_pengganti_id = $ustadzId;
                        if ($statusUstadz) {
                            $presUstadz->status = $statusUstadz;
                        }
                        if ($alasanBadal) {
                            $presUstadz->keterangan = $alasanBadal;
                        }
                        $presUstadz->diinput_oleh_id = $user->id;
                        $presUstadz->save();
                    } else {
                        PresensiUstadz::create([
                            'tanggal' => $tanggal,
                            'jadwal_pelajaran_id' => $jadwal->id,
                            'ustadz_id' => $primaryUstadzId,
                            'status' => $statusUstadz,
                            'ustadz_pengganti_id' => $ustadzId,
                            'keterangan' => $alasanBadal ?: ('Digantikan oleh ' . ($ustadz->nama_lengkap ?? 'Guru Pengganti')),
                            'diinput_oleh_id' => $user->id,
                        ]);
                    }
                }
            }

            foreach ($request->presensi as $item) {
                if (!empty($item['status'])) {
                    PresensiMurid::updateOrCreate(
                        [
                            'jadwal_pelajaran_id' => $jadwal->id,
                            'murid_id' => $item['murid_id'],
                            'tanggal' => $tanggal,
                        ],
                        [
                            'status' => $item['status'],
                            'semester_id' => $semesterId,
                        ]
                    );
                } else {
                    // Jika status kosong/null, hapus data presensi jika sebelumnya ada
                    PresensiMurid::where('jadwal_pelajaran_id', $jadwal->id)
                        ->where('murid_id', $item['murid_id'])
                        ->where('tanggal', $tanggal)
                        ->delete();
                }
            }

            DB::commit();

            $pesan = $isBadal
                ? 'Presensi murid berhasil disimpan sebagai Guru Pengganti (Badal)!'
                : 'Presensi murid berhasil disimpan ke sistem!';

            return response()->json([
                'success' => true,
                'message' => $pesan,
                'is_badal' => $isBadal,
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan presensi: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Ambil daftar murid pada sesi kegiatan / event khusus untuk diisi presensinya
     */
    public function getMuridKegiatan(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'kalendar_pendidikan_id' => 'required|exists:kalendar_pendidikans,id',
            'ruangan_id'             => 'required|exists:ruangans,id',
            'tanggal'                => 'required|date',
            'sesi'                   => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter tidak valid.',
                'errors'  => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $access = $this->resolveMobileRuanganAccess($user, $tahunAktif?->id);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);
        $isBadal = $request->boolean('is_badal', false);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access, (int) $request->ruangan_id);
            if ($guard) {
                return $guard;
            }
        } elseif (!$access['ustadz_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak terhubung dengan profil Ustadz.'
            ], 403);
        } elseif (!$isBadal && empty($access['ruangan_wali_ids'])) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya Wali Ruangan yang dapat menginput presensi kegiatan murid pada hari efektif.'
            ], 403);
        }

        $tanggal = Carbon::parse($request->tanggal)->format('Y-m-d');
        $kalendarId = $request->kalendar_pendidikan_id;
        $ruanganId = $request->ruangan_id;
        $sesi = $request->sesi;

        $event = KalendarPendidikan::with(['kategoriKegiatan'])->findOrFail($kalendarId);
        $ruangan = Ruangan::with('level')->findOrFail($ruanganId);

        $muridList = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($ruanganId, $tahunAktif?->id ?? 0);

        // Ambil presensi kegiatan yang sudah tercatat
        $presensiExisting = PresensiKegiatanMurid::where('kalendar_pendidikan_id', $kalendarId)
            ->where('tanggal', $tanggal)
            ->where('sesi', $sesi)
            ->where('ruangan_id', $ruanganId)
            ->get()
            ->keyBy('murid_id');

        $dataMurid = $muridList->map(function ($m) use ($presensiExisting) {
            $p = $presensiExisting->get($m->id);
            return [
                'id'            => $m->id,
                'nism'          => $m->nism ?? '-',
                'nama_lengkap'  => $m->nama_lengkap,
                'jenis_kelamin' => $m->jenis_kelamin,
                'status'        => $p ? $p->status : null,
                'catatan'       => $p ? $p->catatan : null,
                'foto'          => $m->foto ? asset('storage/' . $m->foto) : null,
            ];
        });

        $rekap = [
            'total'      => $dataMurid->count(),
            'hadir'      => $dataMurid->where('status', 'Hadir')->count(),
            'sakit'      => $dataMurid->where('status', 'Sakit')->count(),
            'izin'       => $dataMurid->where('status', 'Izin')->count(),
            'alpha'      => $dataMurid->where('status', 'Alpha')->count(),
            'dispensasi' => $dataMurid->where('status', 'Dispensasi')->count(),
            'belum'      => $dataMurid->whereNull('status')->count(),
        ];

        return response()->json([
            'success' => true,
            'data'    => [
                'event' => [
                    'id'            => $event->id,
                    'nama_kegiatan' => $event->nama_kegiatan,
                    'kategori'      => $event->kategoriKegiatan?->nama_kategori ?? 'Kegiatan',
                    'sesi'          => $sesi,
                    'tanggal'       => $tanggal,
                ],
                'ruangan' => [
                    'id'           => $ruangan->id,
                    'nama_ruangan' => $ruangan->nama_ruangan,
                    'level'        => $ruangan->level?->nama_level ?? '-',
                ],
                'rekap' => $rekap,
                'murid' => $dataMurid,
            ]
        ], 200);
    }

    /**
     * Simpan presensi murid untuk sesi kegiatan / event khusus
     */
    public function simpanPresensiKegiatan(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'kalendar_pendidikan_id' => 'required|exists:kalendar_pendidikans,id',
            'ruangan_id'             => 'required|exists:ruangans,id',
            'tanggal'                => 'required|date',
            'sesi'                   => 'required|string',
            'is_badal'               => 'nullable|boolean',
            'status_ustadz'          => 'nullable|in:Hadir,Sakit,Izin,Alpha,Kosong',
            'alasan_badal'           => 'nullable|string|max:255',
            'presensi'               => 'required|array',
            'presensi.*.murid_id'    => 'required|exists:murids,id',
            'presensi.*.status'      => 'nullable|in:Hadir,Sakit,Izin,Alpha,Dispensasi',
            'presensi.*.catatan'     => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Data presensi tidak valid.',
                'errors'  => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $access = $this->resolveMobileRuanganAccess($user);
        $isSekretaris = $this->isActingAsSekretaris($user, $access);
        $isBadal = $request->boolean('is_badal', false);

        if ($isSekretaris) {
            $guard = $this->guardSekretarisRuangan($user, $access, (int) $request->ruangan_id);
            if ($guard) {
                return $guard;
            }
        } elseif (!$access['ustadz_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak terhubung dengan profil Ustadz.'
            ], 403);
        } elseif (!$isBadal && empty($access['ruangan_wali_ids'])) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya Wali Ruangan yang dapat menyimpan presensi kegiatan murid pada hari efektif.'
            ], 403);
        }

        $tanggal = Carbon::parse($request->tanggal)->format('Y-m-d');
        $kalendarId = $request->kalendar_pendidikan_id;
        $ruanganId = $request->ruangan_id;
        $sesi = $request->sesi;

        DB::beginTransaction();
        try {
            foreach ($request->presensi as $item) {
                if (!empty($item['status'])) {
                    PresensiKegiatanMurid::updateOrCreate(
                        [
                            'kalendar_pendidikan_id' => $kalendarId,
                            'tanggal'                => $tanggal,
                            'sesi'                   => $sesi,
                            'ruangan_id'             => $ruanganId,
                            'murid_id'               => $item['murid_id'],
                        ],
                        [
                            'status'       => $item['status'],
                            'catatan'      => $item['catatan'] ?? null,
                            'diinput_oleh' => $user->id,
                        ]
                    );
                } else {
                    PresensiKegiatanMurid::where('kalendar_pendidikan_id', $kalendarId)
                        ->where('tanggal', $tanggal)
                        ->where('sesi', $sesi)
                        ->where('ruangan_id', $ruanganId)
                        ->where('murid_id', $item['murid_id'])
                        ->delete();
                }
            }

            // Jika diinput melalui fitur Badal (Ustadz Pengganti) pada Hari Efektif / Kegiatan:
            // Catat status ketidakhadiran Wali Ruangan beserta keterangan pengganti (jika bukan kelas sendiri)
            if ($isBadal && !$isSekretaris && $access['ustadz_id']) {
                $ruanganObj = Ruangan::find($ruanganId);
                $namaPengganti = $user->ustadz?->nama_lengkap ?? $user->name;

                if ($ruanganObj && $ruanganObj->ustadz_id && $ruanganObj->ustadz_id != $access['ustadz_id']) {
                    $rawStatus = $request->input('status_ustadz', 'Izin');
                    $statusWali = in_array($rawStatus, ['Hadir', 'Izin', 'Sakit', 'Alpha'], true)
                        ? $rawStatus
                        : 'Alpha';
                    $alasanText = trim((string) $request->input('alasan_badal', ''));
                    $ketWali = $alasanText !== ''
                        ? "{$alasanText} (Digantikan oleh {$namaPengganti})"
                        : "Digantikan (Badal) oleh {$namaPengganti}";

                    PresensiKegiatanUstadz::updateOrCreate(
                        [
                            'kalendar_pendidikan_id' => $kalendarId,
                            'tanggal'                => $tanggal,
                            'sesi'                   => $sesi,
                            'ustadz_id'              => $ruanganObj->ustadz_id,
                        ],
                        [
                            'status'          => $statusWali,
                            'waktu_checkin'   => now(),
                            'keterangan'      => mb_substr($ketWali, 0, 255),
                            'diinput_oleh_id' => $user->id,
                        ]
                    );
                }

                // Pastikan Ustadz Pengganti juga tercatat Hadir pada sesi kegiatan ini jika belum check-in
                PresensiKegiatanUstadz::firstOrCreate(
                    [
                        'kalendar_pendidikan_id' => $kalendarId,
                        'tanggal'                => $tanggal,
                        'sesi'                   => $sesi,
                        'ustadz_id'              => $access['ustadz_id'],
                    ],
                    [
                        'status'          => 'Hadir',
                        'waktu_checkin'   => now(),
                        'keterangan'      => 'Check-in otomatis (Badal Presensi Kegiatan)',
                        'diinput_oleh_id' => $user->id,
                    ]
                );
            }

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Presensi kegiatan murid berhasil disimpan!',
            ], 200);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan presensi kegiatan: ' . $e->getMessage()
            ], 500);
        }
    }
}
