<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Ruangan;
use App\Models\SekretarisRuangan;
use App\Models\TahunPelajaran;
use App\Repositories\MuridRuanganRepository;
use Illuminate\Http\Request;

class MuridController extends Controller
{
    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function getMuridRuangan(Request $request)
    {
        $user = $request->user();
        $ustadz = $user->ustadz;
        $ustadzId = $ustadz->id ?? null;

        $tahunAktif = TahunPelajaran::where('is_active', true)->first();

        $isSekretarisOnly = $user->hasRole('sekretaris') && !$ustadz;
        $sekretarisAktif = $user->hasRole('sekretaris')
            ? $user->sekretarisRuanganAktif($tahunAktif?->id)
            : null;

        $ruanganId = $request->ruangan_id;
        if ($isSekretarisOnly) {
            $ruanganId = $sekretarisAktif?->ruangan_id;
        } elseif (!$ruanganId && $ustadzId) {
            $rw = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id ?? 0)
                ->where('ustadz_id', $ustadzId)
                ->first();
            $ruanganId = $rw->id ?? null;
        } elseif (!$ruanganId && $sekretarisAktif) {
            $ruanganId = $sekretarisAktif->ruangan_id;
        }

        if (!$ruanganId) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter ruangan_id tidak ditemukan.'
            ], 404);
        }

        $ruangan = Ruangan::with(['level', 'waliRuangan'])->findOrFail($ruanganId);
        $tahunId = $tahunAktif->id ?? $ruangan->tahun_pelajaran_id;

        $sekretarisRuangan = SekretarisRuangan::aktif($tahunId)
            ->where('ruangan_id', $ruangan->id)
            ->first();
        $sekretarisMuridId = $sekretarisRuangan?->murid_id;
        $sekretarisNoHp = $sekretarisRuangan?->no_hp;

        $murids = $this->muridRuanganRepo->getMuridByRuanganAndTahun(
            $ruangan->id,
            $tahunId,
            null,
            ['waliMurid.kampung']
        );

        $data = $murids->map(function ($m) use ($sekretarisMuridId, $sekretarisNoHp) {
            $isYatim = ($m->status_ayah === 'Meninggal' || $m->status_ayah === 'Almarhum');
            $isSek = $sekretarisMuridId !== null && (int) $m->id === (int) $sekretarisMuridId;
            $status = $m->status ?? 'Aktif';
            $isAktif = strcasecmp($status, 'Aktif') === 0;

            return [
                'id' => $m->id,
                'nism' => $m->nism,
                'nisn' => $m->nisn,
                'nik' => $m->nik,
                'nama_lengkap' => $m->nama_lengkap ?? $m->nama,
                'nama_panggilan' => $m->nama_panggilan,
                'jenis_kelamin' => $m->jenis_kelamin,
                'tempat_lahir' => $m->tempat_lahir,
                'tanggal_lahir' => $m->tanggal_lahir ? (is_string($m->tanggal_lahir) ? $m->tanggal_lahir : $m->tanggal_lahir->format('Y-m-d')) : null,
                'foto' => $m->foto ? asset('storage/' . $m->foto) : null,
                'nama_ayah' => $m->nama_ayah,
                'status_ayah' => $m->status_ayah,
                'nama_ibu' => $m->nama_ibu,
                'status_ibu' => $m->status_ibu,
                'alamat' => $m->waliMurid?->alamat_detail,
                'kampung' => $m->waliMurid?->kampung?->nama_kampung,
                'no_hp_wali' => $m->waliMurid?->no_hp,
                'status' => $status,
                'is_aktif' => $isAktif,
                'status_keterangan' => $isAktif ? 'Aktif' : 'Tidak Aktif (' . $status . ')',
                'is_yatim' => $isYatim,
                'is_sekretaris_ruangan' => $isSek,
                'no_hp_sekretaris' => $isSek ? $sekretarisNoHp : null,
            ];
        });

        $totalAktif = $murids->filter(fn ($m) => strcasecmp($m->status ?? 'Aktif', 'Aktif') === 0)->count();

        return response()->json([
            'success' => true,
            'data' => [
                'ruangan' => $ruangan->nama_ruangan,
                'level' => $ruangan->level?->nama_level,
                'wali_ruangan' => $ruangan->waliRuangan?->nama_lengkap,
                'total_aktif' => $totalAktif,
                'total_tidak_aktif' => $murids->count() - $totalAktif,
                'total_putra' => $murids->where('jenis_kelamin', 'L')->count(),
                'total_putri' => $murids->where('jenis_kelamin', 'P')->count(),
                'murids' => $data,
            ]
        ], 200);
    }
}
