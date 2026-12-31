<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RejectPetugasKoperasiRole
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user && $user->hasRole('petugas-koperasi')) {
            $isAppKoperasi = $request->header('X-App-Source') === 'app_koperasi';
            $hasOperationalRole = $user->hasAnyRole(['administrator', 'staff', 'ustadz', 'sekretaris']);

            if ($isAppKoperasi || !$hasOperationalRole) {
                return response()->json([
                    'success' => false,
                    'message' => 'Akses ditolak. Fitur ini tidak tersedia untuk akun Petugas Koperasi.',
                ], 403);
            }
        }

        return $next($request);
    }
}
