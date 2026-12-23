<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CheckMobileMaintenance
{
    /**
     * Blokir akses API untuk app_ustadz dan app_sekretaris saat mode perbaikan aktif.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $maintenance = getMobileMaintenanceStatus();

        if (!$maintenance['is_maintenance']) {
            return $next($request);
        }

        // Izinkan endpoint logout, pengecekan status/ping/versi, dan rute khusus app_murid (/api/wali/*)
        if (
            $request->is('api/logout') ||
            $request->is('api/app-status') ||
            $request->is('api/ping') ||
            $request->is('api/app-version') ||
            $request->is('api/wali/*')
        ) {
            return $next($request);
        }

        $user = $request->user();
        $appSource = $request->header('X-App-Source');

        // Jangan blokir pengguna aplikasi Wali Murid (app_murid)
        if (
            $user &&
            !in_array($appSource, ['app_ustadz', 'app_sekretaris'], true) &&
            ($user->hasRole('wali-murid') || str_starts_with((string) $user->username, 'wali_'))
        ) {
            return $next($request);
        }

        return response()->json([
            'success' => false,
            'maintenance' => true,
            'message' => $maintenance['message'],
        ], 503);
    }
}
