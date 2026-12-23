@php
    $hasAccount = $wali->user !== null;
    $formAction = $hasAccount
        ? route('wali-murid.update-account', $wali->id)
        : route('wali-murid.create-account', $wali->id);
@endphp

<form action="{{ $formAction }}" method="POST"
    class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf
    @if ($hasAccount)
        @method('PUT')
    @endif
    <input type="hidden" name="redirect_to" value="{{ $redirectTo }}">

    <!-- Modal Header -->
    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-b border-zinc-200/80 dark:border-zinc-800 px-5 py-4 flex items-center justify-between transition-colors">
        <div class="flex items-center gap-3">
            <div
                class="w-9 h-9 rounded-xl {{ $hasAccount ? 'bg-cyan-500/10 text-cyan-600 dark:text-cyan-400 border-cyan-500/20' : 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border-emerald-500/20' }} flex items-center justify-center shrink-0 border">
                <i class="bi {{ $hasAccount ? 'bi-person-gear' : 'bi-person-plus-fill' }} text-base"></i>
            </div>
            <div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight leading-tight">
                    {{ $hasAccount ? 'Kelola Akun Aplikasi Wali' : 'Buat Akun Aplikasi Wali' }}
                </h3>
                <p class="text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Kel. {{ $wali->nama_kepala_keluarga }} &bull; #{{ $wali->no_registrasi }} ({{ $wali->murids_count }} Murid)
                </p>
            </div>
        </div>
        <button type="button" data-dismiss="modal" command="close" commandfor="dialog"
            class="w-8 h-8 flex items-center justify-center rounded-xl bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-500 dark:text-zinc-400 transition-colors outline-none shadow-2xs">
            <i class="bi bi-x-lg text-xs font-bold"></i>
        </button>
    </div>

    <!-- Modal Body -->
    <div class="p-5 md:p-6 overflow-y-auto custom-scrollbar flex-1 space-y-4">

        <!-- Info Banner -->
        <div
            class="p-3.5 rounded-2xl {{ $hasAccount ? 'bg-cyan-500/10 border-cyan-500/20' : 'bg-emerald-500/10 border-emerald-500/20' }} border flex items-start gap-3">
            <i
                class="bi bi-shield-lock-fill {{ $hasAccount ? 'text-cyan-600 dark:text-cyan-400' : 'text-emerald-600 dark:text-emerald-400' }} text-base shrink-0 mt-0.5"></i>
            <div class="text-xs font-semibold {{ $hasAccount ? 'text-cyan-900 dark:text-cyan-200' : 'text-emerald-900 dark:text-emerald-200' }} leading-relaxed">
                @if ($hasAccount)
                    Akun ini digunakan untuk login ke aplikasi <strong>Wali - MDTHS</strong> dengan metode
                    <strong>Username/Email + Kata Sandi</strong>. Jika kata sandi direset atau akun dinonaktifkan,
                    sesi perangkat sebelumnya otomatis dikeluarkan.
                @else
                    Buat akun resmi ber-role <strong>wali-murid</strong> agar keluarga ini dapat masuk ke aplikasi
                    <strong>Wali - MDTHS</strong>. Pastikan email valid bila ingin menggunakan fitur Lupa Kata Sandi (OTP Email).
                @endif
            </div>
        </div>

        <!-- Username & Email -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5">
            <div class="space-y-1.5">
                <label
                    class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                    Username Login <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="username"
                    value="{{ old('username', $hasAccount ? $wali->user->username : $suggestedUsername) }}"
                    placeholder="Contoh: wali_{{ $wali->no_registrasi }}"
                    class="m3-input-glass w-full text-xs font-bold font-mono" required>
                <p class="text-[10px] font-semibold text-zinc-400 ml-1">Huruf, angka, strip (-), atau underscore (_).</p>
            </div>

            <div class="space-y-1.5">
                <label
                    class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                    Email Login <span class="text-rose-500">*</span>
                </label>
                <input type="email" name="email"
                    value="{{ old('email', $hasAccount ? $wali->user->email : $suggestedEmail) }}"
                    placeholder="Contoh: wali@email.com"
                    class="m3-input-glass w-full text-xs font-bold" required>
                <p class="text-[10px] font-semibold text-zinc-400 ml-1">Digunakan untuk login &amp; kode OTP lupa sandi.</p>
            </div>
        </div>

        <!-- Password & Konfirmasi -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5 pt-2 border-t border-zinc-200/70 dark:border-zinc-800">
            <div class="space-y-1.5">
                <label
                    class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                    {{ $hasAccount ? 'Reset Kata Sandi Baru (Opsional)' : 'Kata Sandi Awal' }}
                    @if (!$hasAccount)
                        <span class="text-rose-500">*</span>
                    @endif
                </label>
                <input type="password" name="password"
                    placeholder="{{ $hasAccount ? 'Kosongkan jika tidak diubah' : 'Minimal 6 karakter' }}"
                    class="m3-input-glass w-full text-xs font-bold" {{ $hasAccount ? '' : 'required' }} minlength="6">
            </div>

            <div class="space-y-1.5">
                <label
                    class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                    Konfirmasi Kata Sandi
                    @if (!$hasAccount)
                        <span class="text-rose-500">*</span>
                    @endif
                </label>
                <input type="password" name="password_confirmation"
                    placeholder="Ulangi kata sandi"
                    class="m3-input-glass w-full text-xs font-bold" {{ $hasAccount ? '' : 'required' }} minlength="6">
            </div>
        </div>

        @if ($hasAccount)
            <!-- Status Aktif Akun -->
            <div
                class="p-3.5 rounded-2xl bg-zinc-50/70 dark:bg-zinc-950/50 border border-zinc-200/80 dark:border-zinc-800 flex items-center justify-between gap-3">
                <div>
                    <p class="text-xs font-black text-zinc-900 dark:text-white">Status Aktif Akun Mobile</p>
                    <p class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400">
                        Nonaktifkan untuk sementara memblokir akses login Wali Murid di aplikasi.
                    </p>
                </div>
                <label class="inline-flex items-center cursor-pointer shrink-0">
                    <input type="checkbox" name="is_active" value="1"
                        class="w-5 h-5 rounded border-zinc-300 dark:border-zinc-700 text-primary focus:ring-primary"
                        {{ $wali->user->is_active ? 'checked' : '' }}>
                    <span class="ml-2 text-xs font-black text-zinc-700 dark:text-zinc-300">Aktif</span>
                </label>
            </div>
        @endif
    </div>

    <!-- Modal Footer -->
    <div
        class="bg-zinc-50/70 dark:bg-zinc-950/50 border-t border-zinc-200/80 dark:border-zinc-800 px-5 py-3.5 sm:flex sm:flex-row-reverse gap-2.5 transition-colors">
        <button type="submit" class="m3-btn-primary w-full sm:w-auto h-10 px-5 text-xs font-black shadow-2xs">
            <i class="bi {{ $hasAccount ? 'bi-check2-circle' : 'bi-person-check-fill' }} mr-1.5"></i>
            {{ $hasAccount ? 'Simpan Perubahan Akun' : 'Buat Akun Sekarang' }}
        </button>
    </div>
</form>
