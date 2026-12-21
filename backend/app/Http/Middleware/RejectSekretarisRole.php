<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RejectSekretarisRole
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user && $user->hasRole('sekretaris')) {
            $isAppSekretaris = $request->header('X-App-Source') === 'app_sekretaris';
            $hasPrivilegedRole = $user->hasAnyRole(['administrator', 'staff', 'ustadz']);

            if ($isAppSekretaris || !$hasPrivilegedRole) {
                return response()->json([
                    'success' => false,
                    'message' => 'Akses ditolak. Fitur ini tidak tersedia untuk akun Sekretaris Ruangan.',
                ], 403);
            }
        }

        return $next($request);
    }
}
