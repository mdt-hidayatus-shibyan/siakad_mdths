<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RejectWaliMuridRole
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user && $user->hasRole('wali-murid')) {
            $isAppMurid = $request->header('X-App-Source') === 'app_murid';
            $hasOperationalRole = $user->hasAnyRole(['administrator', 'staff', 'ustadz', 'sekretaris']);

            if ($isAppMurid || !$hasOperationalRole) {
                return response()->json([
                    'success' => false,
                    'message' => 'Akses ditolak. Fitur ini tidak tersedia untuk akun Wali Murid.',
                ], 403);
            }
        }

        return $next($request);
    }
}
