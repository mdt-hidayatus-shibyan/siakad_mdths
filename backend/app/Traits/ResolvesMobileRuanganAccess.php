<?php

namespace App\Traits;

use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\User;

trait ResolvesMobileRuanganAccess
{
    /**
     * Resolusi konteks ruangan & peran mobile (Ustadz/Wali Ruangan vs Sekretaris Ruangan).
     */
    protected function resolveMobileRuanganAccess(?User $user, ?int $tahunId = null): array
    {
        $tahunId = $tahunId ?? TahunPelajaran::where('is_active', true)->value('id');
        $ustadzId = $user?->ustadz?->id;

        $isSekretaris = $user ? $user->hasRole('sekretaris') : false;
        $sekretarisAssignment = $isSekretaris ? $user->sekretarisRuanganAktif($tahunId) : null;
        $ruanganSekretaris = $sekretarisAssignment?->ruangan;
        $ruanganSekretarisId = $ruanganSekretaris?->id;

        // Jika pure sekretaris (tidak punya profil ustadz) atau mengakses via app_sekretaris,
        // kunci ruangannya khusus ke ruangan sekretaris.
        $isPureSekretaris = $isSekretaris && !$ustadzId;

        $ruanganWaliList = collect();
        if ($ustadzId) {
            $ruanganWaliList = Ruangan::with('level')
                ->where('ustadz_id', $ustadzId)
                ->when($tahunId, function ($q) use ($tahunId) {
                    $q->where(function ($sub) use ($tahunId) {
                        $sub->where('tahun_pelajaran_id', $tahunId)
                            ->orWhereNull('tahun_pelajaran_id');
                    });
                })
                ->get();
        }

        return [
            'tahun_id'              => $tahunId,
            'ustadz_id'             => $ustadzId,
            'is_sekretaris'         => $isSekretaris,
            'is_pure_sekretaris'    => $isPureSekretaris,
            'sekretaris_assignment' => $sekretarisAssignment,
            'murid_sekretaris_id'   => $sekretarisAssignment?->murid_id,
            'ruangan_sekretaris_id' => $ruanganSekretarisId,
            'ruangan_sekretaris'    => $ruanganSekretaris,
            'ruangan_wali_list'     => $ruanganWaliList,
            'ruangan_wali_ids'      => $ruanganWaliList->pluck('id')->toArray(),
        ];
    }

    /**
     * Pastikan akun sekretaris memiliki penugasan ruangan aktif dan jika ada ruangan_id yang diminta,
     * harus cocok dengan ruangan binaannya.
     */
    protected function guardSekretarisRuangan(?User $user, array $access, ?int $requestedRuanganId = null)
    {
        $isSekretarisContext = $access['is_pure_sekretaris']
            || ($access['is_sekretaris'] && request()->header('X-App-Source') === 'app_sekretaris');

        if (!$isSekretarisContext) {
            return null;
        }

        if (!$access['ruangan_sekretaris_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Anda belum ditugaskan sebagai Sekretaris Ruangan aktif pada Tahun Pelajaran ini.',
            ], 403);
        }

        if ($requestedRuanganId !== null && (int) $requestedRuanganId !== (int) $access['ruangan_sekretaris_id']) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak! Sekretaris hanya dapat mengakses data ruangan binaannya sendiri.',
            ], 403);
        }

        return null;
    }

    protected function isActingAsSekretaris(?User $user, array $access): bool
    {
        if (!$user || !$access['is_sekretaris']) {
            return false;
        }

        return $access['is_pure_sekretaris']
            || request()->header('X-App-Source') === 'app_sekretaris';
    }
}
