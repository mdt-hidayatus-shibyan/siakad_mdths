<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\SendOtpRegisterWaliMail;
use App\Mail\SendOtpResetPasswordMail;
use App\Models\Murid;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\Ujian\PanitiaImni;
use App\Models\Ikhtibar\PanitiaIkhtibar;
use App\Models\User;
use App\Models\WaliMurid;
use App\Services\ActivityLogService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Spatie\Permission\Models\Role;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        // 1. Validasi Input Dasar
        $validator = Validator::make($request->all(), [
            'login_id' => 'required|string',
            'password' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input tidak lengkap.',
                'errors' => $validator->errors()
            ], 422);
        }

        // 2. Deteksi Cerdas: Apakah ini Email atau Username?
        $login_type = filter_var($request->login_id, FILTER_VALIDATE_EMAIL) ? 'email' : 'username';
        $rawAppSource = trim((string) ($request->input('app_source') ?? $request->header('X-App-Source', 'app_ustadz')));
        $appSource = in_array(strtolower($rawAppSource), ['app_koperasi', 'koperasi - mdths', 'koperasi-mdths'], true)
            ? 'app_koperasi'
            : $rawAppSource;
        $logPlatform = in_array($appSource, ['app_ustadz', 'app_sekretaris', 'app_murid', 'app_koperasi'], true)
            ? $appSource
            : 'app_ustadz';

        $credentials = [
            $login_type => $request->login_id,
            'password' => $request->password
        ];

        // 3. Coba Autentikasi
        if (Auth::attempt($credentials)) {
            $user = Auth::user();
            $user->load(['administrator', 'ustadz', 'waliMurid.kampung', 'waliMurid.murids']);

            // ====================================================
            // GERBANG SERVER: Cek Status Aktif Akun
            // ====================================================
            if (!$user->is_active) {
                if ($user->currentAccessToken()) {
                    $user->currentAccessToken()->delete();
                }

                ActivityLogService::recordFailedLogin(
                    $request,
                    $logPlatform,
                    $request->login_id,
                    'Akun dinonaktifkan oleh administrator.',
                    $user->id
                );

                return response()->json([
                    'success' => false,
                    'message' => 'Akun Anda sedang dinonaktifkan. Silakan hubungi Admin Madrasah.'
                ], 403);
            }

            // ====================================================
            // GERBANG SERVER: Tolak Administrator dan Staff
            // (Kecuali role administrator di aplikasi POS Koperasi)
            // ====================================================
            $isBlockedAdminStaff = $appSource === 'app_koperasi'
                ? ($user->hasRole('staff') && !$user->hasAnyRole(['administrator', 'petugas-koperasi']))
                : $user->hasAnyRole(['administrator', 'staff']);

            if ($isBlockedAdminStaff) {
                if ($user->currentAccessToken()) {
                    $user->currentAccessToken()->delete();
                }

                ActivityLogService::recordFailedLogin(
                    $request,
                    $logPlatform,
                    $request->login_id,
                    'Akses Ditolak! Role Administrator/Staff dilarang login di aplikasi mobile.',
                    $user->id
                );

                return response()->json([
                    'success' => false,
                    'message' => 'Akses Ditolak! Role Administrator/Staff tidak dapat masuk melalui aplikasi mobile.'
                ], 403);
            }

            $tahunAktif = TahunPelajaran::where('is_active', true)->first();

            // Gerbang Khusus Aplikasi Wali Murid (app_murid)
            if ($appSource === 'app_murid') {
                if (!$user->hasRole('wali-murid')) {
                    ActivityLogService::recordFailedLogin(
                        $request,
                        'app_murid',
                        $request->login_id,
                        'Akun tidak memiliki role wali-murid.',
                        $user->id
                    );

                    return response()->json([
                        'success' => false,
                        'message' => 'Akses Ditolak! Akun ini tidak terdaftar sebagai akun Wali Murid.',
                    ], 403);
                }

                $wali = $user->waliMurid;
                if (!$wali && str_starts_with((string) $user->username, 'wali_')) {
                    $noReg = substr((string) $user->username, 5);
                    $wali = WaliMurid::with(['kampung', 'murids'])->where('no_registrasi', $noReg)->first();
                    if ($wali && $wali->user_id === null) {
                        $wali->update(['user_id' => $user->id]);
                        $user->setRelation('waliMurid', $wali);
                    }
                }

                if (!$wali || !$wali->is_active) {
                    ActivityLogService::recordFailedLogin(
                        $request,
                        'app_murid',
                        $request->login_id,
                        'Data keluarga Wali Murid tidak ditemukan atau berstatus nonaktif.',
                        $user->id
                    );

                    return response()->json([
                        'success' => false,
                        'message' => 'Data keluarga Wali Murid tidak ditemukan atau berstatus nonaktif. Silakan hubungi Admin Madrasah.',
                    ], 403);
                }
            }
            // Gerbang Khusus Aplikasi Sekretaris Ruangan
            elseif ($appSource === 'app_sekretaris') {
                if (!$user->hasRole('sekretaris')) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Akses Ditolak! Akun ini tidak terdaftar dengan role Sekretaris Ruangan.',
                    ], 403);
                }

                $sekretarisAssignment = $user->sekretarisRuanganAktif($tahunAktif?->id);
                if (!$sekretarisAssignment || !$sekretarisAssignment->ruangan) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Penugasan Sekretaris Ruangan Anda belum aktif pada Tahun Pelajaran ini.',
                    ], 403);
                }
            }
            // Gerbang Khusus Aplikasi Koperasi Madrasah (POS Kasir)
            elseif ($appSource === 'app_koperasi') {
                if (!$user->hasAnyRole(['petugas-koperasi', 'administrator'])) {
                    ActivityLogService::recordFailedLogin(
                        $request,
                        'app_koperasi',
                        $request->login_id,
                        'Akun tidak memiliki role petugas-koperasi atau administrator.',
                        $user->id
                    );

                    return response()->json([
                        'success' => false,
                        'message' => 'Akses Ditolak! Akun ini tidak terdaftar dengan role Petugas Koperasi atau Administrator.',
                    ], 403);
                }
            } else {
                // Gerbang Aplikasi Ustadz: tolak akun yang hanya sekretaris, wali-murid, atau petugas-koperasi
                if ($user->hasRole('sekretaris') && !$user->ustadz) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Akun Sekretaris Ruangan silakan login melalui aplikasi Sekretaris MDTHS.',
                    ], 403);
                }

                if ($user->hasRole('wali-murid') && !$user->ustadz) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Akun Wali Murid silakan login melalui aplikasi Wali MDTHS.',
                    ], 403);
                }

                if ($user->hasRole('petugas-koperasi') && !$user->ustadz) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Akun Petugas Koperasi silakan login melalui aplikasi Koperasi MDTHS.',
                    ], 403);
                }
            }

            $userPayload = $this->buildMobileUserPayload($user, $tahunAktif);
            $tokenName = match ($appSource) {
                'app_murid' => 'WaliAppToken',
                'app_koperasi' => 'KoperasiAppToken',
                default => 'MobileAppToken',
            };
            $token = $user->createToken($tokenName)->plainTextToken;

            // Update status online & last_seen_at
            $user->update([
                'last_seen_at' => Carbon::now(),
                'is_login'     => true,
                'is_logout'    => false,
            ]);

            if ($appSource === 'app_murid') {
                ActivityLogService::recordLogin($request, $user, 'app_murid', "Login berhasil ke Aplikasi Wali Murid ({$userPayload['name']})", [
                    'wali_id'       => $userPayload['wali_murid_id'],
                    'no_registrasi' => $userPayload['no_registrasi'],
                    'total_anak'    => $userPayload['total_anak'],
                ]);
            } elseif ($appSource === 'app_sekretaris') {
                ActivityLogService::recordLogin($request, $user, 'app_sekretaris', "Login berhasil ke Aplikasi Sekretaris ({$userPayload['name']})", [
                    'ruangan_sekretaris'    => $userPayload['ruangan_sekretaris'],
                    'ruangan_sekretaris_id' => $userPayload['ruangan_sekretaris_id'],
                    'nism'                  => $userPayload['nism'],
                ]);
            } elseif ($appSource === 'app_koperasi') {
                ActivityLogService::recordLogin($request, $user, 'app_koperasi', "Login berhasil ke Aplikasi POS Koperasi ({$userPayload['name']})", [
                    'role' => $userPayload['role'],
                ]);
            } else {
                ActivityLogService::recordLogin($request, $user, 'app_ustadz', "Login berhasil ke Aplikasi Mobile Ustadz ({$user->name})", [
                    'ruangan_wali'    => $userPayload['ruangan_wali'],
                    'ruangan_wali_id' => $userPayload['ruangan_wali_id'],
                    'kode_ustadz'     => $userPayload['kode_ustadz'],
                    'nigm'            => $userPayload['nigm'],
                ]);
            }

            return response()->json([
                'success' => true,
                'message' => 'Login Berhasil',
                'token' => $token,
                'user' => $userPayload,
                'maintenance' => getMobileMaintenanceStatus(),
            ], 200);
        }

        // Catat percobaan login gagal
        ActivityLogService::recordFailedLogin(
            $request,
            $logPlatform,
            $request->login_id,
            'Username/Email atau Kata Sandi salah.'
        );

        return response()->json([
            'success' => false,
            'message' => 'Username/Email atau Kata Sandi salah.'
        ], 401);
    }

    /**
     * Aktivasi / Daftar Mandiri Akun Wali Murid — Langkah 1: Verifikasi Identitas Keluarga
     */
    public function registerWaliVerify(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'identifier'         => 'required|string|max:100',
            'verification_value' => 'required|string|max:50',
            'verification_type'  => 'nullable|in:tanggal_lahir,no_hp_4',
        ], [
            'identifier.required'         => 'Masukkan No. Registrasi Wali, No. KK, atau NISM salah satu anak.',
            'verification_value.required' => 'Masukkan Tanggal Lahir anak atau 4 digit terakhir No. HP terdaftar.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $idInput = trim((string) $request->input('identifier'));
        $idHash = hash_sensitive($idInput);

        // 1. Cari Wali Murid aktif berdasarkan No. Registrasi atau No. KK
        $wali = WaliMurid::with(['kampung', 'murids', 'user'])
            ->where('is_active', true)
            ->where(function ($q) use ($idInput, $idHash) {
                $q->where('no_registrasi', $idInput)
                    ->orWhere('no_kk_hash', $idHash);
            })
            ->first();

        // 2. Jika belum ditemukan, cari lewat NISM / NISN / NIK salah satu anak
        if (!$wali) {
            $murid = Murid::where('nism', $idInput)
                ->orWhere('nisn', $idInput)
                ->orWhere('nik_hash', $idHash)
                ->first();

            if ($murid && $murid->wali_murid_id) {
                $wali = WaliMurid::with(['kampung', 'murids', 'user'])
                    ->where('id', $murid->wali_murid_id)
                    ->where('is_active', true)
                    ->first();
            }
        }

        if (!$wali) {
            ActivityLogService::recordFailedLogin(
                $request,
                'app_murid',
                $idInput,
                'Verifikasi aktivasi mandiri gagal: data Wali Murid tidak ditemukan atau nonaktif.'
            );

            return response()->json([
                'success' => false,
                'message' => 'Data keluarga Wali Murid tidak ditemukan atau sedang nonaktif. Pastikan No. Registrasi, No. KK, atau NISM anak sudah benar.',
            ], 404);
        }

        // 3. Cek apakah sudah memiliki akun login
        if ($wali->user_id !== null && $wali->user) {
            return response()->json([
                'success' => false,
                'message' => 'Akun untuk keluarga ini sudah terdaftar. Silakan masuk menggunakan Username/Email Anda atau gunakan menu Lupa Kata Sandi.',
            ], 409);
        }

        // 4. Verifikasi Faktor Kedua (Tanggal Lahir salah satu anak ATAU 4 digit terakhir No. HP Wali)
        $verifRaw = trim((string) $request->input('verification_value'));
        $verifType = $request->input('verification_type');
        $isVerified = false;

        // Cek 4 digit terakhir No. HP Wali
        if ($verifType === null || $verifType === 'no_hp_4') {
            $waliHpDigits = preg_replace('/[^0-9]/', '', (string) ($wali->no_hp ?? ''));
            $inputDigits = preg_replace('/[^0-9]/', '', $verifRaw);
            if (strlen($waliHpDigits) >= 4 && strlen($inputDigits) === 4) {
                if (substr($waliHpDigits, -4) === $inputDigits) {
                    $isVerified = true;
                }
            }
        }

        // Cek Tanggal Lahir salah satu anak (YYYY-MM-DD / DD-MM-YYYY / DD/MM/YYYY)
        if (!$isVerified && ($verifType === null || $verifType === 'tanggal_lahir')) {
            $parsedDate = null;
            foreach (['Y-m-d', 'd-m-Y', 'd/m/Y', 'Y/m/d'] as $fmt) {
                try {
                    $dt = Carbon::createFromFormat($fmt, $verifRaw);
                    if ($dt && $dt->format($fmt) === $verifRaw) {
                        $parsedDate = $dt->format('Y-m-d');
                        break;
                    }
                } catch (\Throwable $e) {
                    // lanjut format berikutnya
                }
            }

            if ($parsedDate) {
                foreach ($wali->murids as $anak) {
                    if (!empty($anak->tanggal_lahir)) {
                        try {
                            if (Carbon::parse($anak->tanggal_lahir)->format('Y-m-d') === $parsedDate) {
                                $isVerified = true;
                                break;
                            }
                        } catch (\Throwable $e) {
                            // abaikan format tanggal tidak valid
                        }
                    }
                }
            }
        }

        if (!$isVerified) {
            ActivityLogService::recordFailedLogin(
                $request,
                'app_murid',
                $idInput,
                'Verifikasi faktor kedua aktivasi akun Wali Murid tidak cocok.'
            );

            return response()->json([
                'success' => false,
                'message' => 'Data verifikasi keamanan tidak cocok. Pastikan Tanggal Lahir salah satu anak (DD-MM-YYYY) atau 4 digit terakhir No. HP terdaftar sudah benar.',
            ], 422);
        }

        // 5. Terbitkan registration_token sementara (berlaku 15 menit)
        $registrationToken = Str::random(64);
        Cache::put("wali_register:{$registrationToken}", [
            'wali_murid_id' => $wali->id,
        ], now()->addMinutes(15));

        $activeChildren = $wali->murids->where('status', 'Aktif');
        $cleanReg = preg_replace('/[^a-zA-Z0-9._-]/', '', (string) ($wali->no_registrasi ?: $wali->id));

        return response()->json([
            'success' => true,
            'message' => 'Identitas keluarga terverifikasi! Silakan buat Username, Email, dan Kata Sandi akun Anda.',
            'data'    => [
                'registration_token' => $registrationToken,
                'expired_in_minutes' => 15,
                'suggested_username' => 'wali_' . strtolower($cleanReg),
                'wali'               => [
                    'no_registrasi'        => $wali->no_registrasi,
                    'nama_kepala_keluarga' => $wali->nama_kepala_keluarga,
                    'kampung'              => $wali->kampung->nama_kampung ?? '-',
                    'no_hp'                => $wali->no_hp,
                    'total_anak'           => $activeChildren->count(),
                    'anak_names'           => $activeChildren->pluck('nama_lengkap')->values()->toArray(),
                ],
            ],
        ], 200);
    }

    /**
     * Aktivasi / Daftar Mandiri Akun Wali Murid — Langkah 2: Kirim Kode OTP ke Email
     */
    public function registerWaliSendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'registration_token' => 'required|string',
            'email'              => 'required|email|max:150|unique:users,email',
            'username'           => 'nullable|string|min:4|max:50|alpha_dash|unique:users,username',
        ], [
            'registration_token.required' => 'Token verifikasi tidak ditemukan. Silakan ulangi proses verifikasi.',
            'email.required'              => 'Alamat email wajib diisi.',
            'email.email'                 => 'Format alamat email tidak valid.',
            'email.unique'                => 'Alamat email ini sudah digunakan oleh akun lain.',
            'username.min'                => 'Username minimal 4 karakter.',
            'username.alpha_dash'         => 'Username hanya boleh berisi huruf, angka, tanda strip (-), atau garis bawah (_).',
            'username.unique'             => 'Username ini sudah digunakan oleh akun lain.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $token = trim((string) $request->input('registration_token'));
        $cacheKey = 'wali_register:' . $token;
        $cached = Cache::get($cacheKey);

        if (!$cached || empty($cached['wali_murid_id'])) {
            return response()->json([
                'success' => false,
                'message' => 'Sesi verifikasi aktivasi akun telah kadaluarsa. Silakan ulangi langkah verifikasi identitas.',
            ], 400);
        }

        $wali = WaliMurid::find((int) $cached['wali_murid_id']);
        if (!$wali || !$wali->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Data keluarga Wali Murid tidak ditemukan atau sedang nonaktif.',
            ], 404);
        }

        if ($wali->user_id !== null) {
            return response()->json([
                'success' => false,
                'message' => 'Akun untuk keluarga ini sudah terdaftar. Silakan langsung masuk.',
            ], 409);
        }

        $normalizedEmail = strtolower(trim((string) $request->input('email')));
        $otpCacheKey = 'wali_register_otp:' . $token;
        $existingOtp = Cache::get($otpCacheKey);

        // Cegah spam kirim ulang terlalu cepat untuk alamat email yang sama
        if (
            is_array($existingOtp)
            && ($existingOtp['email'] ?? '') === $normalizedEmail
            && !empty($existingOtp['sent_at'])
        ) {
            $elapsed = Carbon::now()->timestamp - (int) $existingOtp['sent_at'];
            $cooldownSeconds = 45;
            if ($elapsed < $cooldownSeconds) {
                $remaining = $cooldownSeconds - $elapsed;
                return response()->json([
                    'success' => false,
                    'message' => "Mohon tunggu {$remaining} detik sebelum mengirim ulang kode OTP.",
                ], 429);
            }
        }

        $otp = (string) random_int(100000, 999999);
        $expiredMinutes = 15;

        try {
            Mail::to($normalizedEmail)->send(
                new SendOtpRegisterWaliMail($wali->nama_kepala_keluarga, $otp, $expiredMinutes)
            );
        } catch (\Throwable $e) {
            Log::error('Gagal mengirim email OTP aktivasi akun wali ke ' . $normalizedEmail . ': ' . $e->getMessage());
            return response()->json([
                'success'      => false,
                'message'      => 'Gagal mengirimkan email kode OTP. Pastikan alamat email aktif dan koneksi internet stabil, atau hubungi admin madrasah.',
                'error_detail' => config('app.debug') ? $e->getMessage() : null,
            ], 500);
        }

        // Perpanjang sesi registrasi & simpan hash OTP untuk verifikasi di langkah akhir
        Cache::put($cacheKey, $cached, now()->addMinutes($expiredMinutes));
        Cache::put($otpCacheKey, [
            'email'      => $normalizedEmail,
            'otp_hash'   => Hash::make($otp),
            'sent_at'    => Carbon::now()->timestamp,
            'expires_at' => Carbon::now()->addMinutes($expiredMinutes)->timestamp,
            'attempts'   => 0,
        ], now()->addMinutes($expiredMinutes));

        $parts = explode('@', $normalizedEmail);
        $namePart = $parts[0] ?? '';
        $maskedName = strlen($namePart) > 2
            ? substr($namePart, 0, 2) . str_repeat('*', max(2, strlen($namePart) - 2))
            : substr($namePart, 0, 1) . '***';
        $maskedEmail = $maskedName . '@' . ($parts[1] ?? '');

        return response()->json([
            'success' => true,
            'message' => 'Kode verifikasi OTP 6-digit telah dikirim ke email ' . $maskedEmail . '. Silakan periksa kotak masuk atau folder spam Anda.',
            'data'    => [
                'email'                   => $normalizedEmail,
                'email_masked'            => $maskedEmail,
                'expired_in_minutes'      => $expiredMinutes,
                'resend_cooldown_seconds' => 60,
            ],
        ], 200);
    }

    /**
     * Aktivasi / Daftar Mandiri Akun Wali Murid — Langkah 3: Verifikasi OTP Email, Simpan Kredensial & Auto-Login
     */
    public function registerWaliComplete(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'registration_token' => 'required|string',
            'username'           => 'required|string|min:4|max:50|alpha_dash|unique:users,username',
            'email'              => 'required|email|max:150|unique:users,email',
            'otp_code'           => 'required|digits:6',
            'no_hp'              => 'nullable|string|max:20',
            'password'           => 'required|string|min:6|confirmed',
        ], [
            'registration_token.required' => 'Token verifikasi tidak ditemukan. Silakan ulangi proses verifikasi.',
            'username.required'           => 'Username wajib diisi.',
            'username.min'                => 'Username minimal 4 karakter.',
            'username.alpha_dash'         => 'Username hanya boleh berisi huruf, angka, tanda strip (-), atau garis bawah (_).',
            'username.unique'             => 'Username ini sudah digunakan oleh akun lain.',
            'email.required'              => 'Alamat email wajib diisi (digunakan untuk verifikasi & Lupa Kata Sandi).',
            'email.email'                 => 'Format alamat email tidak valid.',
            'email.unique'                => 'Alamat email ini sudah digunakan oleh akun lain.',
            'otp_code.required'           => 'Kode OTP verifikasi email wajib diisi.',
            'otp_code.digits'             => 'Kode OTP harus terdiri dari 6 digit angka.',
            'password.required'           => 'Kata sandi wajib diisi.',
            'password.min'                => 'Kata sandi minimal 6 karakter.',
            'password.confirmed'          => 'Konfirmasi kata sandi tidak cocok.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => $validator->errors()->first(),
                'errors'  => $validator->errors(),
            ], 422);
        }

        $token = trim((string) $request->input('registration_token'));
        $cacheKey = 'wali_register:' . $token;
        $cached = Cache::get($cacheKey);

        if (!$cached || empty($cached['wali_murid_id'])) {
            return response()->json([
                'success' => false,
                'message' => 'Sesi verifikasi aktivasi akun telah kadaluarsa. Silakan ulangi langkah verifikasi identitas.',
            ], 400);
        }

        // Validasi Kode OTP Email
        $normalizedEmail = strtolower(trim((string) $request->input('email')));
        $otpCacheKey = 'wali_register_otp:' . $token;
        $otpData = Cache::get($otpCacheKey);

        if (!is_array($otpData) || empty($otpData['otp_hash']) || Carbon::now()->timestamp > (int) ($otpData['expires_at'] ?? 0)) {
            Cache::forget($otpCacheKey);
            return response()->json([
                'success' => false,
                'message' => 'Kode OTP belum dikirim atau sudah kadaluarsa. Silakan kirim ulang kode OTP ke email Anda.',
            ], 422);
        }

        if (($otpData['email'] ?? '') !== $normalizedEmail) {
            return response()->json([
                'success' => false,
                'message' => 'Alamat email berubah dan tidak sesuai dengan tujuan pengiriman OTP. Silakan kirim ulang kode OTP.',
            ], 422);
        }

        $attempts = (int) ($otpData['attempts'] ?? 0);
        if ($attempts >= 5) {
            Cache::forget($otpCacheKey);
            return response()->json([
                'success' => false,
                'message' => 'Terlalu banyak percobaan kode OTP yang salah. Silakan kirim ulang kode OTP baru.',
            ], 422);
        }

        if (!Hash::check(trim((string) $request->input('otp_code')), (string) $otpData['otp_hash'])) {
            $otpData['attempts'] = $attempts + 1;
            $remainingTtlSeconds = max(60, (int) $otpData['expires_at'] - Carbon::now()->timestamp);
            Cache::put($otpCacheKey, $otpData, now()->addSeconds($remainingTtlSeconds));

            $sisaPercobaan = max(0, 5 - $otpData['attempts']);
            $pesanSisa = $sisaPercobaan > 0
                ? " Sisa percobaan: {$sisaPercobaan} kali."
                : ' Silakan kirim ulang kode OTP baru.';

            return response()->json([
                'success' => false,
                'message' => 'Kode OTP tidak cocok. Pastikan 6 digit angka dari email sudah benar.' . $pesanSisa,
            ], 422);
        }

        $waliId = (int) $cached['wali_murid_id'];

        try {
            $user = DB::transaction(function () use ($request, $waliId, $normalizedEmail) {
                $wali = WaliMurid::where('id', $waliId)->lockForUpdate()->first();

                if (!$wali || !$wali->is_active) {
                    abort(response()->json([
                        'success' => false,
                        'message' => 'Data keluarga Wali Murid tidak ditemukan atau sedang nonaktif.',
                    ], 404));
                }

                if ($wali->user_id !== null) {
                    abort(response()->json([
                        'success' => false,
                        'message' => 'Akun untuk keluarga ini sudah terdaftar. Silakan langsung masuk.',
                    ], 409));
                }

                $newUser = User::create([
                    'name'         => $wali->nama_kepala_keluarga,
                    'username'     => trim((string) $request->username),
                    'email'        => $normalizedEmail,
                    'password'     => Hash::make($request->password),
                    'is_active'    => true,
                    'last_seen_at' => Carbon::now(),
                    'is_login'     => true,
                    'is_logout'    => false,
                ]);
                $newUser->forceFill(['email_verified_at' => Carbon::now()])->save();

                $role = Role::firstOrCreate(['name' => 'wali-murid', 'guard_name' => 'web']);
                $newUser->assignRole($role);

                $waliUpdates = ['user_id' => $newUser->id];
                if ($request->filled('no_hp')) {
                    $waliUpdates['no_hp'] = trim((string) $request->no_hp);
                }
                $wali->update($waliUpdates);

                return $newUser;
            });
        } catch (\Illuminate\Http\Exceptions\HttpResponseException $e) {
            return $e->getResponse();
        }

        Cache::forget($cacheKey);
        Cache::forget($otpCacheKey);

        $user->load(['ustadz', 'waliMurid.kampung', 'waliMurid.murids']);
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $userPayload = $this->buildMobileUserPayload($user, $tahunAktif);
        $token = $user->createToken('WaliAppToken')->plainTextToken;

        ActivityLogService::recordLogin($request, $user, 'app_murid', "Aktivasi akun mandiri & login berhasil ({$userPayload['name']})", [
            'wali_id'       => $userPayload['wali_murid_id'],
            'no_registrasi' => $userPayload['no_registrasi'],
            'total_anak'    => $userPayload['total_anak'],
            'via'           => 'SELF_REGISTER',
        ]);

        return response()->json([
            'success'     => true,
            'message'     => 'Akun Wali Murid berhasil diaktifkan! Selamat datang di Wali - MDTHS.',
            'token'       => $token,
            'user'        => $userPayload,
            'maintenance' => getMobileMaintenanceStatus(),
        ], 201);
    }

    /**
     * 1.2 Lupa Password - Request Kode OTP Pemulihan
     */
    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'login_id' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Silakan masukkan username atau email terdaftar.',
                'errors' => $validator->errors()
            ], 422);
        }

        $loginId = $request->login_id;
        $user = User::with(['ustadz', 'waliMurid'])
            ->where('email', $loginId)
            ->orWhere('username', $loginId)
            ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Akun dengan email/username tersebut tidak ditemukan.'
            ], 404);
        }

        // Generate 6-Digit OTP Code
        $otp = (string) mt_rand(100000, 999999);

        // Simpan ke tabel password_reset_tokens (hashed)
        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $user->email],
            [
                'token' => Hash::make($otp),
                'created_at' => Carbon::now(),
            ]
        );

        $namaPenerima = $user->ustadz->nama_lengkap
            ?? $user->waliMurid->nama_kepala_keluarga
            ?? $user->name;

        // Kirim Email OTP via SMTP
        try {
            Mail::to($user->email)->send(new SendOtpResetPasswordMail($namaPenerima, $otp, 15));
        } catch (\Throwable $e) {
            Log::error('Gagal mengirim email OTP reset password ke ' . $user->email . ': ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengirimkan email verifikasi OTP. Pastikan koneksi internet aktif atau hubungi admin.',
                'error_detail' => config('app.debug') ? $e->getMessage() : null,
            ], 500);
        }

        // Obfuscate email for privacy (e.g. us***@madrasah.com)
        $parts = explode('@', $user->email);
        $namePart = $parts[0];
        $maskedName = strlen($namePart) > 2 ? substr($namePart, 0, 2) . str_repeat('*', strlen($namePart) - 2) : substr($namePart, 0, 1) . '***';
        $maskedEmail = $maskedName . '@' . ($parts[1] ?? 'madrasah.com');

        return response()->json([
            'success' => true,
            'message' => 'Kode verifikasi OTP 6-digit telah dikirimkan ke alamat email ' . $maskedEmail . '. Silakan periksa kotak masuk atau spam email Anda.',
            'data' => [
                'login_id' => $loginId,
                'email_masked' => $maskedEmail,
                'expired_in_minutes' => 15,
            ]
        ], 200);
    }

    /**
     * 1.2b Verifikasi Kode OTP Saja (Langkah 2)
     */
    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'login_id' => 'required|string',
            'otp_code' => 'required|string|size:6',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Masukkan 6 digit kode OTP yang valid.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->login_id)
            ->orWhere('username', $request->login_id)
            ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Akun tidak ditemukan.'
            ], 404);
        }

        $record = DB::table('password_reset_tokens')
            ->where('email', $user->email)
            ->first();

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Permintaan reset kata sandi tidak ditemukan atau sudah kadaluarsa.'
            ], 400);
        }

        // Cek masa berlaku OTP (15 menit)
        $createdAt = Carbon::parse($record->created_at);
        if ($createdAt->addMinutes(15)->isPast()) {
            DB::table('password_reset_tokens')->where('email', $user->email)->delete();
            return response()->json([
                'success' => false,
                'message' => 'Kode OTP telah kadaluarsa. Silakan minta kode baru.'
            ], 400);
        }

        // Verifikasi Kode OTP
        if (!Hash::check($request->otp_code, $record->token)) {
            return response()->json([
                'success' => false,
                'message' => 'Kode OTP yang dimasukkan salah. Silakan periksa kembali email Anda.'
            ], 422);
        }

        // Buat reset_token sementara yang aman untuk mengotorisasi halaman Buat Password Baru
        $resetToken = Str::random(64);
        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $user->email],
            [
                'token' => Hash::make($resetToken),
                'created_at' => Carbon::now(),
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Kode OTP terverifikasi! Silakan buat kata sandi baru Anda.',
            'data' => [
                'login_id' => $request->login_id,
                'reset_token' => $resetToken,
            ]
        ], 200);
    }

    /**
     * 1.3 Buat & Simpan Password Baru (Langkah 3 - Setelah Verifikasi OTP)
     */
    public function resetPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'login_id' => 'required|string',
            'reset_token' => 'required|string',
            'password' => 'required|string|min:6|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Input tidak lengkap atau konfirmasi kata sandi tidak cocok.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->login_id)
            ->orWhere('username', $request->login_id)
            ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Akun tidak ditemukan.'
            ], 404);
        }

        $record = DB::table('password_reset_tokens')
            ->where('email', $user->email)
            ->first();

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Sesi perubahan kata sandi tidak ditemukan atau sudah kadaluarsa.'
            ], 400);
        }

        // Cek masa berlaku sesi (15 menit)
        $createdAt = Carbon::parse($record->created_at);
        if ($createdAt->addMinutes(15)->isPast()) {
            DB::table('password_reset_tokens')->where('email', $user->email)->delete();
            return response()->json([
                'success' => false,
                'message' => 'Sesi perubahan kata sandi telah kadaluarsa. Silakan ulangi proses lupa kata sandi.'
            ], 400);
        }

        // Verifikasi reset_token
        if (!Hash::check($request->reset_token, $record->token)) {
            return response()->json([
                'success' => false,
                'message' => 'Otorisasi perubahan kata sandi tidak valid. Silakan verifikasi OTP ulang.'
            ], 422);
        }

        // Update kata sandi baru
        $user->update([
            'password' => Hash::make($request->password)
        ]);

        // Keamanan: Revoke SEMUA token sesi aktif karena reset password dari lupa sandi
        $user->tokens()->delete();

        // Hapus token reset yang sudah dipakai
        DB::table('password_reset_tokens')->where('email', $user->email)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi baru berhasil disimpan! Silakan masuk dengan kata sandi baru Anda.'
        ], 200);
    }

    public function profile(Request $request)
    {
        $user = $request->user()->load(['ustadz', 'waliMurid.kampung', 'waliMurid.murids']);
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();

        return response()->json([
            'success' => true,
            'user' => $this->buildMobileUserPayload($user, $tahunAktif),
            'maintenance' => getMobileMaintenanceStatus(),
        ], 200);
    }

    /**
     * Payload user terpadu untuk aplikasi mobile (Ustadz, Sekretaris Ruangan, & Wali Murid).
     */
    private function buildMobileUserPayload(User $user, ?TahunPelajaran $tahunAktif): array
    {
        $isWaliRuangan = false;
        $namaRuangan = null;
        $ruanganId = null;

        $panitiaImni = null;
        $panitiaIkhtibar = null;
        if ($tahunAktif && $user->ustadz) {
            $ruangan = Ruangan::where('tahun_pelajaran_id', $tahunAktif->id)
                ->where('ustadz_id', $user->ustadz->id)
                ->first();

            if ($ruangan) {
                $isWaliRuangan = true;
                $namaRuangan = $ruangan->nama_ruangan;
                $ruanganId = $ruangan->id;
            }

            $panitiaImni = PanitiaImni::where('ustadz_id', $user->ustadz->id)
                ->where('tahun_pelajaran_id', $tahunAktif->id)
                ->where('is_active', true)
                ->first();

            $panitiaIkhtibar = PanitiaIkhtibar::with(['kegiatanIkhtibar', 'divisi'])
                ->where('ustadz_id', $user->ustadz->id)
                ->where('tahun_pelajaran_id', $tahunAktif->id)
                ->where('is_active', true)
                ->first();
        }

        $isSekretaris = $user->hasRole('sekretaris');
        $sekretarisAssignment = $isSekretaris ? $user->sekretarisRuanganAktif($tahunAktif?->id) : null;
        $ruanganSekretaris = $sekretarisAssignment?->ruangan;
        $muridSekretaris = $sekretarisAssignment?->murid;

        $isWaliMurid = $user->hasRole('wali-murid');
        $waliMurid = $isWaliMurid ? $user->waliMurid : null;
        if ($waliMurid && !$waliMurid->relationLoaded('kampung')) {
            $waliMurid->load(['kampung', 'murids']);
        }

        $photoUrl = null;
        if ($user->administrator && $user->administrator->foto) {
            $photoUrl = asset('storage/' . $user->administrator->foto);
        } elseif ($user->ustadz && $user->ustadz->foto) {
            $photoUrl = asset('storage/' . $user->ustadz->foto);
        } elseif ($muridSekretaris && $muridSekretaris->foto) {
            $photoUrl = asset('storage/' . $muridSekretaris->foto);
        }

        $displayName = $user->administrator->nama_lengkap
            ?? $user->ustadz->nama_lengkap
            ?? $muridSekretaris?->nama_lengkap
            ?? $waliMurid?->nama_kepala_keluarga
            ?? $user->name;

        $isPetugasKoperasi = $user->hasAnyRole(['petugas-koperasi', 'administrator']);
        $rolesList = $user->getRoleNames()->values()->toArray();
        $permissionsList = $user->getAllPermissions()->pluck('name')->values()->toArray();
        $primaryRole = $user->roles->first()->name
            ?? ($isPetugasKoperasi ? 'petugas-koperasi' : ($isWaliMurid ? 'wali-murid' : ($isSekretaris ? 'sekretaris' : 'ustadz')));

        return [
            'id' => $user->id,
            'ustadz_id' => $user->ustadz->id ?? null,
            'name' => $displayName,
            'email' => $user->email,
            'username' => $user->username,
            'role' => $primaryRole,
            'roles' => $rolesList,
            'permissions' => $permissionsList,
            'is_petugas_koperasi' => $isPetugasKoperasi,
            'photo' => $photoUrl,
            'foto_url' => $photoUrl,
            'kode_ustadz' => $user->ustadz->kode_ustadz ?? null,
            'nigm' => $user->ustadz->nigm ?? null,
            'nik' => $user->ustadz->nik ?? null,
            'jenis_kelamin' => $user->ustadz->jenis_kelamin ?? $muridSekretaris?->jenis_kelamin ?? 'L',
            'tempat_lahir' => $user->ustadz->tempat_lahir ?? $muridSekretaris?->tempat_lahir ?? null,
            'tanggal_lahir' => $user->ustadz && $user->ustadz->tanggal_lahir ? Carbon::parse($user->ustadz->tanggal_lahir)->format('Y-m-d') : null,
            'alamat' => $user->ustadz->alamat ?? $muridSekretaris?->alamat ?? $waliMurid?->alamat_detail ?? null,
            'no_hp' => $user->ustadz->no_hp ?? $sekretarisAssignment?->no_hp ?? $waliMurid?->no_hp ?? null,
            'no_hp_sekretaris' => $sekretarisAssignment?->no_hp,
            'tahun_mulai_mengajar' => $user->ustadz->tahun_mulai_mengajar ?? null,
            'tanda_tangan' => $user->ustadz && $user->ustadz->tanda_tangan ? asset('storage/' . $user->ustadz->tanda_tangan) : null,

            // --- DATA TAHUN & RUANGAN WALI ---
            'tahun_pelajaran_id' => $tahunAktif?->id,
            'tahun_pelajaran' => $tahunAktif ? $tahunAktif->nama_hijriyah . ' H | ' . $tahunAktif->nama_masehi . ' M' : 'Belum Diatur',
            'is_wali_ruangan' => $isWaliRuangan,
            'ruangan_wali' => $namaRuangan,
            'ruangan_wali_id' => $ruanganId,

            // --- DATA WALI MURID / KELUARGA (APP MURID) ---
            'is_wali_murid' => ($isWaliMurid && $waliMurid !== null),
            'wali_murid_id' => $waliMurid?->id,
            'no_registrasi' => $waliMurid?->no_registrasi,
            'no_kk' => $waliMurid?->no_kk,
            'nama_kepala_keluarga' => $waliMurid?->nama_kepala_keluarga,
            'kepala_keluarga' => $waliMurid?->kepala_keluarga,
            'kampung' => $waliMurid?->kampung?->nama_kampung,
            'total_anak' => $waliMurid ? $waliMurid->murids->where('status', 'Aktif')->count() : 0,

            // --- DATA SEKRETARIS RUANGAN (BASIS MURID) ---
            'is_sekretaris' => ($isSekretaris && $sekretarisAssignment !== null),
            'murid_id' => $muridSekretaris?->id,
            'nism' => $muridSekretaris?->nism,
            'sekretaris_ruangan_id' => $sekretarisAssignment?->id,
            'ruangan_sekretaris_id' => $ruanganSekretaris?->id,
            'ruangan_sekretaris' => $ruanganSekretaris?->nama_ruangan,
            'level_sekretaris' => $ruanganSekretaris?->level?->nama_level,
            'kode_warna_tingkat' => $ruanganSekretaris?->level?->tingkat?->kode_warna,
            'wali_ruangan_nama' => $ruanganSekretaris?->waliRuangan?->nama_lengkap,

            // --- DATA KEPANITIAAN IMNI ---
            'is_panitia_imni' => ($panitiaImni !== null),
            'jabatan_panitia_imni' => $panitiaImni?->jabatan,
            'no_sk_panitia_imni' => $panitiaImni?->no_sk,
            'panitia_imni' => $panitiaImni ? [
                'is_panitia' => true,
                'jabatan' => $panitiaImni->jabatan,
                'no_sk' => $panitiaImni->no_sk,
                'keterangan' => $panitiaImni->keterangan,
            ] : null,

            // --- DATA KEPANITIAAN IKHTIBAR ---
            'is_panitia_ikhtibar' => ($panitiaIkhtibar !== null),
            'ikhtibar_ke' => $panitiaIkhtibar?->kegiatanIkhtibar?->ikhtibar_ke ?? '52 Th',
            'nama_kegiatan_ikhtibar' => $panitiaIkhtibar?->kegiatanIkhtibar?->nama_kegiatan ?? 'Ikhtibar & Haflah Akhirussanah',
            'kelompok_jabatan_ikhtibar' => $panitiaIkhtibar?->kelompok_jabatan,
            'jabatan_ikhtibar' => $panitiaIkhtibar?->jabatan,
            'nama_divisi_ikhtibar' => $panitiaIkhtibar?->divisi?->nama_divisi,
            'divisi_ikhtibar_id' => $panitiaIkhtibar?->divisi_ikhtibar_id,
            'panitia_ikhtibar' => $panitiaIkhtibar ? [
                'id' => $panitiaIkhtibar->id,
                'kegiatan_ikhtibar_id' => $panitiaIkhtibar->kegiatan_ikhtibar_id,
                'kelompok_jabatan' => $panitiaIkhtibar->kelompok_jabatan,
                'jabatan' => $panitiaIkhtibar->jabatan,
                'divisi_id' => $panitiaIkhtibar->divisi_ikhtibar_id,
                'nama_divisi' => $panitiaIkhtibar->divisi?->nama_divisi,
                'ikhtibar_ke' => $panitiaIkhtibar->kegiatanIkhtibar?->ikhtibar_ke,
                'nama_kegiatan' => $panitiaIkhtibar->kegiatanIkhtibar?->nama_kegiatan,
            ] : null,
        ];
    }

    public function updatePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = $request->user();
        if (!Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Kata sandi saat ini tidak cocok.'
            ], 422);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        // Keamanan: Revoke semua sesi token di perangkat lain demi keamanan, sisakan sesi perangkat ini
        if ($user->currentAccessToken()) {
            $user->tokens()->where('id', '!=', $user->currentAccessToken()->id)->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi berhasil diperbarui.'
        ], 200);
    }

    /**
     * Ambil rincian lengkap biodata Ustadz yang sedang login
     */
    public function getBiodata(Request $request)
    {
        $user = $request->user()->load('ustadz');
        $ustadz = $user->ustadz;

        return response()->json([
            'success' => true,
            'data' => [
                'user_id' => $user->id,
                'username' => $user->username,
                'email' => $user->email,
                'ustadz_id' => $ustadz->id ?? null,
                'kode_ustadz' => $ustadz->kode_ustadz ?? null,
                'nama_lengkap' => $ustadz->nama_lengkap ?? $user->name,
                'nigm' => $ustadz->nigm ?? null,
                'nik' => $ustadz->nik ?? null,
                'jenis_kelamin' => $ustadz->jenis_kelamin ?? 'L',
                'tempat_lahir' => $ustadz->tempat_lahir ?? null,
                'tanggal_lahir' => $ustadz && $ustadz->tanggal_lahir ? Carbon::parse($ustadz->tanggal_lahir)->format('Y-m-d') : null,
                'alamat' => $ustadz->alamat ?? null,
                'no_hp' => $ustadz->no_hp ?? null,
                'tahun_mulai_mengajar' => $ustadz->tahun_mulai_mengajar ?? null,
                'foto' => $ustadz && $ustadz->foto ? asset('storage/' . $ustadz->foto) : null,
                'tanda_tangan' => $ustadz && $ustadz->tanda_tangan ? asset('storage/' . $ustadz->tanda_tangan) : null,
            ]
        ], 200);
    }

    /**
     * Update Akun Login (Username & Email)
     */
    public function updateAccount(Request $request)
    {
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'username' => 'required|string|max:50|alpha_dash|unique:users,username,' . $user->id,
            'email' => 'required|email|max:100|unique:users,email,' . $user->id,
            'no_hp' => 'nullable|string|max:25',
        ], [
            'username.unique' => 'Username ini sudah digunakan oleh akun lain.',
            'username.alpha_dash' => 'Username hanya boleh berisi huruf, angka, tanda strip, atau garis bawah.',
            'email.unique' => 'Email ini sudah digunakan oleh akun lain.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors()
            ], 422);
        }

        $user->update([
            'username' => $request->username,
            'email' => $request->email,
        ]);

        $noHpValue = null;
        if ($user->hasRole('sekretaris')) {
            $sekAssignment = $user->sekretarisRuanganAktif();
            if ($sekAssignment && $request->has('no_hp')) {
                $noHpTrimmed = trim((string) $request->input('no_hp', ''));
                $sekAssignment->update([
                    'no_hp' => $noHpTrimmed !== '' ? $noHpTrimmed : null,
                ]);
            }
            $noHpValue = $sekAssignment?->no_hp;
        } elseif ($user->hasRole('wali-murid') && $user->waliMurid) {
            if ($request->has('no_hp')) {
                $noHpTrimmed = trim((string) $request->input('no_hp', ''));
                $user->waliMurid->update([
                    'no_hp' => $noHpTrimmed !== '' ? $noHpTrimmed : null,
                ]);
            }
            $noHpValue = $user->waliMurid->no_hp;
        }

        return response()->json([
            'success' => true,
            'message' => 'Data akun login berhasil diperbarui.',
            'data' => [
                'username' => $user->username,
                'email' => $user->email,
                'no_hp' => $noHpValue,
            ]
        ], 200);
    }

    /**
     * Update Biodata Ustadz
     */
    public function updateBiodata(Request $request)
    {
        $user = $request->user();
        $ustadz = $user->ustadz;

        if (!$ustadz) {
            return response()->json([
                'success' => false,
                'message' => 'Data profil ustadz tidak ditemukan.'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'nama_lengkap' => 'required|string|max:100',
            'nik' => ['nullable', 'string', 'size:16', new \App\Rules\UniqueEncrypted('ustadzs', 'nik_hash', $ustadz->id)],
            'nigm' => 'nullable|string|max:30|unique:ustadzs,nigm,' . $ustadz->id,
            'jenis_kelamin' => 'required|in:L,P',
            'tempat_lahir' => 'nullable|string|max:50',
            'tanggal_lahir' => 'nullable|date',
            'no_hp' => 'nullable|string|max:20',
            'alamat' => 'nullable|string|max:500',
            'tahun_mulai_mengajar' => 'nullable|integer|digits:4',
        ], [
            'nama_lengkap.required' => 'Nama lengkap wajib diisi.',
            'nik.size' => 'NIK harus tepat 16 digit.',
            'nik.unique' => 'NIK ini sudah terdaftar pada ustadz lain.',
            'nigm.unique' => 'NIGM ini sudah terdaftar pada ustadz lain.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors()
            ], 422);
        }

        $ustadz->update([
            'nama_lengkap' => $request->nama_lengkap,
            'nik' => $request->nik,
            'nigm' => $request->nigm,
            'jenis_kelamin' => $request->jenis_kelamin,
            'tempat_lahir' => $request->tempat_lahir,
            'tanggal_lahir' => $request->tanggal_lahir,
            'no_hp' => $request->no_hp,
            'alamat' => $request->alamat,
            'tahun_mulai_mengajar' => $request->tahun_mulai_mengajar,
        ]);

        // Sinkronkan nama tampilan user
        $user->update(['name' => $request->nama_lengkap]);

        return response()->json([
            'success' => true,
            'message' => 'Biodata ustadz berhasil diperbarui.',
            'data' => [
                'nama_lengkap' => $ustadz->nama_lengkap,
                'nik' => $ustadz->nik,
                'nigm' => $ustadz->nigm,
                'jenis_kelamin' => $ustadz->jenis_kelamin,
                'tempat_lahir' => $ustadz->tempat_lahir,
                'tanggal_lahir' => $ustadz->tanggal_lahir,
                'no_hp' => $ustadz->no_hp,
                'alamat' => $ustadz->alamat,
                'tahun_mulai_mengajar' => $ustadz->tahun_mulai_mengajar,
            ]
        ], 200);
    }

    /**
     * Update Foto Profil Ustadz (Dibatasi hanya untuk Administrator)
     */
    public function updateFoto(Request $request)
    {
        return response()->json([
            'success' => false,
            'message' => 'Akses ditolak: Pengubahan foto profil ustadz hanya dapat dilakukan oleh Administrator Madrasah.',
        ], 403);
    }

    /**
     * Update Tanda Tangan Ustadz (Dibatasi hanya untuk Administrator)
     */
    public function updateTandaTangan(Request $request)
    {
        return response()->json([
            'success' => false,
            'message' => 'Akses ditolak: Pengubahan tanda tangan digital ustadz hanya dapat dilakukan oleh Administrator Madrasah.',
        ], 403);
    }

    public function logout(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $rawAppSource = trim((string) $request->header('X-App-Source', ''));
            $appSource = in_array(strtolower($rawAppSource), ['app_koperasi', 'koperasi - mdths', 'koperasi-mdths'], true)
                ? 'app_koperasi'
                : $rawAppSource;
            if (in_array($appSource, ['app_murid', 'app_sekretaris', 'app_ustadz', 'app_koperasi'], true)) {
                $platform = $appSource;
            } elseif ($user->hasRole('wali-murid') && !$user->ustadz) {
                $platform = 'app_murid';
            } elseif ($user->hasRole('sekretaris') && !$user->ustadz) {
                $platform = 'app_sekretaris';
            } elseif ($user->hasRole('petugas-koperasi') && !$user->ustadz) {
                $platform = 'app_koperasi';
            } else {
                $platform = 'app_ustadz';
            }

            ActivityLogService::recordLogout($request, $user, $platform);

            if ($user->currentAccessToken()) {
                $user->currentAccessToken()->delete();
            }

            // Set status offline pada database
            $user->update([
                'last_seen_at' => Carbon::now()->subMinutes(5),
                'is_login'     => false,
                'is_logout'    => true,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Berhasil logout.'
        ], 200);
    }
}
