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
use App\Models\Ustadz;
use App\Repositories\MuridRuanganRepository;
use App\Traits\ResolvesMobileRuanganAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class BadalController extends Controller
{
    use ResolvesMobileRuanganAccess;

    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    /**
     * Ambil daftar semua ruangan/kelas aktif untuk pilihan Guru Pengganti (Badal)
     */
    public function getRuanganList(Request $request)
    {
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $tahunAktif->id ?? 0;

        $query = Ruangan::with(['level', 'waliRuangan'])
            ->where(function ($q) use ($tahunId) {
                if ($tahunId) {
                    $q->where('tahun_pelajaran_id', $tahunId)
                        ->orWhereNull('tahun_pelajaran_id');
                }
            });

        if ($request->filled('query')) {
            $search = $request->input('query');
            $query->where(function ($q) use ($search) {
                $q->where('nama_ruangan', 'like', "%{$search}%")
                    ->orWhereHas('level', function ($lq) use ($search) {
                        $lq->where('nama_level', 'like', "%{$search}%");
                    })
                    ->orWhereHas('waliRuangan', function ($wq) use ($search) {
                        $wq->where('nama_lengkap', 'like', "%{$search}%");
                    });
            });
        }

        $ruangans = $query->get()->sortBy([
            fn($a, $b) => ($a->level?->urutan_level ?? 999) <=> ($b->level?->urutan_level ?? 999),
            fn($a, $b) => strnatcasecmp($a->nama_ruangan ?? '', $b->nama_ruangan ?? ''),
        ])->values();

        $data = $ruangans->map(function ($r) use ($tahunId) {
            $totalMurid = $this->muridRuanganRepo->getMuridByRuanganAndTahun($r->id, $tahunId, 'Aktif')->count();
            return [
                'id' => $r->id,
                'nama_ruangan' => $r->nama_ruangan,
                'level' => $r->level->nama_level ?? '-',
                'urutan_level' => $r->level->urutan_level ?? 999,
                'wali_kelas' => $r->waliRuangan->nama_lengkap ?? 'Belum Diatur',
                'wali_kelas_id' => $r->ustadz_id,
                'total_murid' => $totalMurid,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $data
        ], 200);
    }

    /**
     * Ambil jadwal pelajaran dan status presensi suatu ruangan pada tanggal tertentu
     */
    public function getJadwalRuangan(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'ruangan_id' => 'required|exists:ruangans,id',
            'tanggal' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter tidak valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        $currentUstadz = $user->ustadz;
        $currentUstadzId = $currentUstadz->id ?? null;

        $ruangan = Ruangan::with(['level', 'waliRuangan'])->findOrFail($request->ruangan_id);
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

        // 1. Cek Hari Libur / Bebas KBM Seharian
        $checkLibur = HariLibur::checkBebasKbm($tanggal, null, $ruangan->id, $ruangan->level_id);
        $isLibur = $checkLibur['is_libur'] && $checkLibur['is_seharian'];
        $keteranganLibur = $isLibur ? $checkLibur['keterangan'] : null;

        // Tahun Pelajaran Aktif
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $tahunAktif->id ?? 0;
        $totalMuridRuangan = $this->muridRuanganRepo->getMuridByRuanganAndTahun($ruangan->id, $tahunId, 'Aktif')->count();

        // 1.5 Cek Event / Kegiatan Khusus (Hari Efektif Non-KBM / Haflah / Ikhtibar Multi-Sesi)
        $eventPresensi = !$isLibur ? KalendarPendidikan::getActiveEventPresensi($tanggal) : null;
        if ($eventPresensi) {
            $sesiList = $eventPresensi->tipe_presensi === 'multi_sesi'
                ? ($eventPresensi->sesi_kegiatan ?: ['Siang', 'Malam'])
                : ['Harian'];
            if (empty($sesiList)) {
                $sesiList = ['Harian'];
            }

            $eventInfoPayload = [
                'id'              => $eventPresensi->id,
                'nama_kegiatan'   => $eventPresensi->nama_kegiatan,
                'kategori'        => $eventPresensi->kategoriKegiatan?->nama_kategori ?? 'Kegiatan',
                'tipe_presensi'   => $eventPresensi->tipe_presensi,
                'sesi_list'       => array_values($sesiList),
                'tanggal_mulai'   => $eventPresensi->tanggal_mulai?->format('Y-m-d'),
                'tanggal_selesai' => $eventPresensi->tanggal_selesai?->format('Y-m-d'),
                'keterangan'      => $eventPresensi->keterangan,
            ];

            $presensiKegiatanMuridList = PresensiKegiatanMurid::with(['diinputOleh.ustadz'])
                ->where('kalendar_pendidikan_id', $eventPresensi->id)
                ->where('tanggal', $tanggal)
                ->where('ruangan_id', $ruangan->id)
                ->get()
                ->groupBy('sesi');

            $presensiWaliBySesi = $ruangan->ustadz_id
                ? PresensiKegiatanUstadz::where('kalendar_pendidikan_id', $eventPresensi->id)
                    ->where('tanggal', $tanggal)
                    ->where('ustadz_id', $ruangan->ustadz_id)
                    ->get()
                    ->keyBy('sesi')
                : collect();

            $waliUserId = $ruangan->waliRuangan?->user_id;

            $eventData = [];
            foreach (array_values($sesiList) as $namaSesi) {
                $presMuridSesi = $presensiKegiatanMuridList->get($namaSesi, collect());
                $presWali = $presensiWaliBySesi->get($namaSesi);

                $jamText = match ($namaSesi) {
                    'Siang'  => '13:30 - 17:00 WIB',
                    'Malam'  => '19:30 - 23:00 WIB',
                    'Pagi'   => '08:00 - 11:30 WIB',
                    'Harian' => 'Hari Efektif Kegiatan',
                    default  => 'Sesi ' . $namaSesi,
                };

                $sudahAbsenMurid = $presMuridSesi->isNotEmpty();
                $totalHadir = $presMuridSesi->where('status', 'Hadir')->count();
                $totalIzin = $presMuridSesi->where('status', 'Izin')->count();
                $totalSakit = $presMuridSesi->where('status', 'Sakit')->count();
                $totalAlpha = $presMuridSesi->where('status', 'Alpha')->count();
                $totalDispensasi = $presMuridSesi->where('status', 'Dispensasi')->count();
                $totalTerisi = $presMuridSesi->count();

                // Deteksi penginput badal jika diinput oleh user lain (bukan Wali Ruangan kelas ini)
                $firstRecord = $presMuridSesi->first();
                $diinputUser = $firstRecord?->diinputOleh;
                $ustadzPenggantiId = null;
                $ustadzPenggantiNama = null;
                $isSayaPengganti = false;

                if ($diinputUser && (!$waliUserId || $diinputUser->id != $waliUserId)) {
                    $ustadzPenggantiId = $diinputUser->ustadz?->id;
                    $ustadzPenggantiNama = $diinputUser->ustadz?->nama_lengkap ?? $diinputUser->name;
                    $isSayaPengganti = ($diinputUser->id == $user->id);
                }

                $eventData[] = [
                    'jadwal_id'              => $ruangan->id,
                    'is_event'               => true,
                    'kalendar_pendidikan_id' => $eventPresensi->id,
                    'ruangan_id'             => $ruangan->id,
                    'sesi'                   => $namaSesi,
                    'jam_ke'                 => $namaSesi,
                    'jam'                    => $jamText,
                    'mapel'                  => $eventPresensi->nama_kegiatan,
                    'guru_pengampu'          => $ruangan->waliRuangan->nama_lengkap ?? 'Belum Diatur',
                    'guru_utama_id'          => $ruangan->ustadz_id,
                    'is_pengampu_asli'       => ($currentUstadzId && $ruangan->ustadz_id == $currentUstadzId),
                    'is_bebas_kbm'           => false,
                    'keterangan_bebas_kbm'   => null,

                    // Status Presensi Wali Ruangan
                    'ustadz_status'          => $presWali ? $presWali->status : 'Belum Absen',
                    'ustadz_keterangan'      => $presWali?->keterangan,
                    'ustadz_pengganti_id'    => $ustadzPenggantiId,
                    'ustadz_pengganti_nama'  => $ustadzPenggantiNama,
                    'is_saya_pengganti'      => $isSayaPengganti,

                    // Status Presensi Murid Kegiatan
                    'sudah_absen_murid'      => $sudahAbsenMurid,
                    'total_murid'            => $totalMuridRuangan,
                    'total_terisi'           => $totalTerisi,
                    'total_hadir'            => $totalHadir,
                    'total_izin'             => $totalIzin,
                    'total_sakit'            => $totalSakit,
                    'total_alpha'            => $totalAlpha,
                    'total_dispensasi'       => $totalDispensasi,
                ];
            }

            return response()->json([
                'success' => true,
                'ruangan' => [
                    'id' => $ruangan->id,
                    'nama_ruangan' => $ruangan->nama_ruangan,
                    'level' => $ruangan->level->nama_level ?? '-',
                    'wali_kelas' => $ruangan->waliRuangan->nama_lengkap ?? 'Belum Diatur',
                    'total_murid' => $totalMuridRuangan,
                ],
                'tanggal' => $tanggal,
                'hari' => $hari,
                'is_libur' => false,
                'keterangan_libur' => null,
                'is_ujian' => false,
                'is_ujian_imni' => false,
                'nama_ujian' => null,
                'ujian_id' => null,
                'is_event' => true,
                'event_info' => $eventInfoPayload,
                'data' => $eventData,
            ], 200);
        }

        // 2. Cek Masa Ujian Madrasah / Ujian IMNI berdasarkan level ruangan terpilih
        $ujian = \App\Models\Ujian\Ujian::resolveForTanggalAndLevel($tanggal, $ruangan->level);

        $isUjian = ($ujian != null);
        $isUjianImni = $ujian ? $ujian->isImni() : false;
        $namaUjian = $ujian ? $ujian->nama_ujian : null;
        $ujianId = $ujian ? $ujian->id : null;

        // 3. Query Jadwal Pelajaran di Ruangan tersebut pada hari terpilih
        $jadwals = JadwalPelajaran::with(['mataPelajaran', 'ruangan', 'ustadz', 'ustadzs'])
            ->where('ruangan_id', $ruangan->id)
            ->where('hari', $hari)
            ->get()
            ->sortBy(function ($j) {
                return match ((string) $j->jam_ke) {
                    'Nadzoman' => 1,
                    '1' => 2,
                    '2' => 3,
                    'Ekstra' => 4,
                    default => is_numeric($j->jam_ke) ? (int)$j->jam_ke + 10 : 99
                };
            })
            ->values();

        $jadwalIds = $jadwals->pluck('id')->toArray();

        // 4. Presensi Ustadz tersimpan pada jadwal-jadwal tersebut
        $presensiUstadzList = !empty($jadwalIds)
            ? PresensiUstadz::with(['guruPengganti'])
            ->where('tanggal', $tanggal)
            ->whereIn('jadwal_pelajaran_id', $jadwalIds)
            ->get()
            : collect();

        // 5. Presensi Murid tersimpan pada jadwal-jadwal tersebut
        $presensiMuridList = !empty($jadwalIds)
            ? PresensiMurid::where('tanggal', $tanggal)
            ->whereIn('jadwal_pelajaran_id', $jadwalIds)
            ->get()
            : collect();

        $data = $jadwals->map(function ($j) use ($presensiUstadzList, $presensiMuridList, $currentUstadzId, $totalMuridRuangan, $tanggal) {
            $checkSesi = HariLibur::checkBebasKbm($tanggal, $j->jam_ke, $j->ruangan_id, $j->ruangan?->level_id);
            $isBebasKbm = $checkSesi['is_libur'];
            $keteranganBebasKbm = $checkSesi['keterangan'];

            $presUstadz = $presensiUstadzList->firstWhere('jadwal_pelajaran_id', $j->id);
            $presMuridJadwal = $presensiMuridList->where('jadwal_pelajaran_id', $j->id);

            $isPengampuAsli = $j->daftar_ustadz->contains('id', $currentUstadzId);

            $jamText = match ($j->jam_ke) {
                'Nadzoman' => '13:45 - 14:00 WIB',
                '1' => '14:00 - 14:45 WIB',
                '2' => '15:30 - 16:15 WIB',
                'Ekstra' => '20:00 - 21:00 WIB',
                default => 'Jam Ke-' . $j->jam_ke,
            };

            // Summary presensi murid
            $sudahAbsenMurid = $presMuridJadwal->isNotEmpty();
            $totalHadir = $presMuridJadwal->where('status', 'Hadir')->count();
            $totalIzin = $presMuridJadwal->where('status', 'Izin')->count();
            $totalSakit = $presMuridJadwal->where('status', 'Sakit')->count();
            $totalAlpha = $presMuridJadwal->where('status', 'Alpha')->count();
            $totalDispensasi = $presMuridJadwal->where('status', 'Dispensasi')->count();
            $totalTerisi = $presMuridJadwal->count();

            // Ustadz pengganti info
            $ustadzPenggantiId = $presUstadz?->ustadz_pengganti_id;
            $ustadzPenggantiNama = $presUstadz?->guruPengganti?->nama_lengkap;
            $isSayaPengganti = ($ustadzPenggantiId && $ustadzPenggantiId == $currentUstadzId);

            return [
                'jadwal_id' => $j->id,
                'jam_ke' => $j->jam_ke,
                'jam' => $jamText,
                'mapel' => $j->mataPelajaran->nama_mapel ?? 'Pelajaran',
                'guru_pengampu' => $j->daftar_nama_pengampu,
                'guru_utama_id' => $j->ustadz_id,
                'is_pengampu_asli' => $isPengampuAsli,
                'is_bebas_kbm' => $isBebasKbm,
                'keterangan_bebas_kbm' => $keteranganBebasKbm,

                // Status Presensi Ustadz
                'ustadz_status' => $presUstadz ? $presUstadz->status : ($isBebasKbm ? 'Bebas KBM' : 'Belum Absen'),
                'ustadz_keterangan' => $presUstadz?->keterangan ?? ($isBebasKbm ? $keteranganBebasKbm : null),
                'ustadz_pengganti_id' => $ustadzPenggantiId,
                'ustadz_pengganti_nama' => $ustadzPenggantiNama,
                'is_saya_pengganti' => $isSayaPengganti,

                // Status Presensi Murid
                'sudah_absen_murid' => $sudahAbsenMurid,
                'total_murid' => $totalMuridRuangan,
                'total_terisi' => $totalTerisi,
                'total_hadir' => $totalHadir,
                'total_izin' => $totalIzin,
                'total_sakit' => $totalSakit,
                'total_alpha' => $totalAlpha,
                'total_dispensasi' => $totalDispensasi,
            ];
        });

        return response()->json([
            'success' => true,
            'ruangan' => [
                'id' => $ruangan->id,
                'nama_ruangan' => $ruangan->nama_ruangan,
                'level' => $ruangan->level->nama_level ?? '-',
                'wali_kelas' => $ruangan->waliRuangan->nama_lengkap ?? 'Belum Diatur',
                'total_murid' => $totalMuridRuangan,
            ],
            'tanggal' => $tanggal,
            'hari' => $hari,
            'is_libur' => $isLibur,
            'keterangan_libur' => $keteranganLibur,
            'is_ujian' => $isUjian,
            'is_ujian_imni' => $isUjianImni,
            'nama_ujian' => $namaUjian,
            'ujian_id' => $ujianId,
            'is_event' => false,
            'event_info' => null,
            'data' => $data
        ], 200);
    }
}
