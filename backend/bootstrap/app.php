<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Routing\Exceptions\InvalidSignatureException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        channels: __DIR__ . '/../routes/channels.php',
        web: __DIR__ . '/../routes/web.php',
        api: __DIR__ . '/../routes/api.php',
        commands: __DIR__ . '/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->redirectUsersTo(function (Request $request) {
            $user = $request->user();
            if ($user && $user->hasRole('petugas-koperasi') && !$user->hasRole('administrator')) {
                return route('koperasi.dashboard');
            }
            if ($user && $user->hasRole('petugas-tabungan') && !$user->hasRole('administrator')) {
                return route('tabungan.dashboard');
            }
            return route('dashboard');
        });
        $middleware->alias([
            'role' => \Spatie\Permission\Middleware\RoleMiddleware::class,
            'permission' => \Spatie\Permission\Middleware\PermissionMiddleware::class,
            'role_or_permission' => \Spatie\Permission\Middleware\RoleOrPermissionMiddleware::class,
            'reject_sekretaris' => \App\Http\Middleware\RejectSekretarisRole::class,
            'reject_wali_murid' => \App\Http\Middleware\RejectWaliMuridRole::class,
            'only_petugas_koperasi' => \App\Http\Middleware\EnsurePetugasKoperasiRole::class,
            'reject_petugas_koperasi' => \App\Http\Middleware\RejectPetugasKoperasiRole::class,
            'check_mobile_maintenance' => \App\Http\Middleware\CheckMobileMaintenance::class,
        ]);
        $middleware->web(append: [
            \App\Http\Middleware\UserActivityMiddleware::class,
        ]);
        $middleware->api(append: [
            \App\Http\Middleware\UserActivityMiddleware::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn(Request $request) => $request->is('api/*'),
        );
        $exceptions->render(function (InvalidSignatureException $e, Request $request) {
            return response()->view('errors.invalid-signature', [], 403);
        });
    })->create();
