@php
    $isEdit = isset($user) && $user->exists;
    $actionUrl = $isEdit ? route('pengguna.update', $user->id) : route('pengguna.store');
    $userRoles = old('roles', $isEdit ? $user->roles->pluck('name')->toArray() : ['staff']);
    if (!is_array($userRoles)) {
        $userRoles = [$userRoles];
    }
    $globalOnlyRoles = ['administrator', 'petugas-tabungan', 'petugas-koperasi', 'bendahara'];
    $hideTingkat = in_array('administrator', $userRoles, true) || empty(array_diff($userRoles, $globalOnlyRoles));
@endphp

<div class="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-md transition-opacity duration-300 animate-in fade-in"
    id="userFormModal">
    <div
        class="m3-glass-card !bg-white/95 dark:!bg-zinc-900/95 backdrop-blur-2xl border border-zinc-200/80 dark:border-zinc-800/80 rounded-3xl w-full max-w-xl max-h-[90vh] flex flex-col shadow-2xl overflow-hidden transform transition-all animate-in zoom-in-95 duration-200">

        <!-- Modal Header -->
        <div
            class="px-6 py-5 border-b border-zinc-200/80 dark:border-zinc-800 flex items-center justify-between bg-zinc-50/50 dark:bg-zinc-800/30">
            <div class="flex items-center gap-3">
                <div
                    class="w-10 h-10 rounded-2xl bg-primary/10 dark:bg-primary-dark/10 text-primary dark:text-primary-dark flex items-center justify-center font-black text-lg border border-primary/20 shadow-2xs">
                    <i class="bi {{ $isEdit ? 'bi-person-gear' : 'bi-person-plus-fill' }}"></i>
                </div>
                <div>
                    <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight">
                        {{ $isEdit ? 'Edit Akun Pengguna' : 'Tambah Pengguna Baru' }}
                    </h3>
                    <p class="text-xs text-zinc-500 dark:text-zinc-400 font-medium">
                        {{ $isEdit ? 'Perbarui informasi profil dan wewenang pengguna sistem' : 'Daftarkan kredensial akun pengguna baru ke dalam sistem' }}
                    </p>
                </div>
            </div>
            <button type="button" onclick="closeUserModal()"
                class="w-8 h-8 rounded-xl flex items-center justify-center text-zinc-400 hover:text-zinc-700 dark:hover:text-zinc-200 hover:bg-zinc-100 dark:hover:bg-zinc-800 transition-colors">
                <i class="bi bi-x-lg text-xs font-bold"></i>
            </button>
        </div>

        <!-- Modal Body (Scrollable) -->
        <form id="userForm" action="{{ $actionUrl }}" method="POST"
            class="overflow-y-auto p-6 space-y-4 flex-1 custom-scrollbar">
            @csrf
            @if ($isEdit)
                @method('PUT')
            @endif

            <!-- Alert Error Container -->
            <div id="formErrorAlert"
                class="hidden p-3.5 rounded-2xl bg-rose-500/10 border border-rose-500/20 text-rose-600 dark:text-rose-400 text-xs font-bold space-y-1">
            </div>

            <!-- 1. Nama Lengkap -->
            <div>
                <label
                    class="block text-xs font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5">
                    Nama Lengkap <span class="text-rose-500">*</span>
                </label>
                <div class="relative">
                    <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-person-badge text-sm"></i>
                    </div>
                    <input type="text" name="name" value="{{ old('name', $user->name ?? '') }}" required
                        placeholder="Contoh: UST. AHMAD FAUZI"
                        class="m3-input-glass w-full !pl-10 text-xs font-bold uppercase tracking-wider">
                </div>
            </div>

            <!-- 2. Username & Email (Grid 2 Kolom) -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                <div>
                    <label
                        class="block text-xs font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5">
                        Username <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative">
                        <div
                            class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 font-mono text-xs">
                            @
                        </div>
                        <input type="text" name="username" value="{{ old('username', $user->username ?? '') }}"
                            required placeholder="ahmad_fauzi"
                            class="m3-input-glass w-full !pl-9 text-xs font-bold font-mono lowercase">
                    </div>
                </div>

                <div>
                    <label
                        class="block text-xs font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5">
                        Alamat Email <span class="text-zinc-400 text-[10px] font-normal">(Opsional)</span>
                    </label>
                    <div class="relative">
                        <div
                            class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400">
                            <i class="bi bi-envelope text-xs"></i>
                        </div>
                        <input type="email" name="email" value="{{ old('email', $user->email ?? '') }}"
                            placeholder="ahmad@hidas.sch.id"
                            class="m3-input-glass w-full !pl-10 text-xs font-bold font-mono">
                    </div>
                </div>
            </div>

            <!-- 3. Peran / Role (RBAC Multi-Role) -->
            <div>
                <label
                    class="block text-xs font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5">
                    Peran Pengguna (Multi-Role RBAC) <span class="text-rose-500">*</span>
                </label>
                <div class="grid grid-cols-1 sm:grid-cols-2 gap-2">
                    @foreach ($roles as $r)
                        @php $isChecked = in_array($r->name, $userRoles, true); @endphp
                        <label
                            class="flex items-center gap-2.5 p-2.5 rounded-2xl border cursor-pointer transition-all
                            {{ $isChecked ? 'bg-primary/10 border-primary/40 dark:bg-primary-dark/15 dark:border-primary-dark/40' : 'bg-zinc-50/70 dark:bg-zinc-800/40 border-zinc-200/80 dark:border-zinc-700/80 hover:border-primary/30' }}">
                            <input type="checkbox" name="roles[]" value="{{ $r->name }}"
                                onchange="handleRoleChange()"
                                {{ $isChecked ? 'checked' : '' }}
                                class="w-4 h-4 rounded-md text-primary focus:ring-primary border-zinc-300 dark:border-zinc-600">
                            <span class="text-[11px] font-black uppercase tracking-wider text-zinc-800 dark:text-zinc-200">
                                {{ strtoupper(str_replace('-', ' ', $r->name)) }}
                            </span>
                        </label>
                    @endforeach
                </div>
                <p class="text-[11px] text-zinc-400 dark:text-zinc-500 mt-1.5 font-medium">
                    Bisa memilih lebih dari 1 role (misal: <strong>USTADZ + PETUGAS KOPERASI</strong>) agar 1 akun bisa login ke Aplikasi Ustadz sekaligus POS Koperasi.
                </p>
            </div>

            <!-- 4. Penugasan Tingkat (Kondisional) -->
            <div id="tingkatContainer" class="{{ $hideTingkat ? 'hidden' : '' }}">
                <label
                    class="block text-xs font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5">
                    Penugasan Tingkat Madrasah
                </label>
                <div class="relative">
                    <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-layers text-sm"></i>
                    </div>
                    <select name="tingkat_id" id="tingkatSelect"
                        class="m3-input-glass w-full !pl-10 text-xs font-bold cursor-pointer">
                        <option value="">-- Semua Tingkat (Global) --</option>
                        @foreach ($tingkats as $t)
                            <option value="{{ $t->id }}"
                                {{ old('tingkat_id', $user->tingkat_id ?? '') == $t->id ? 'selected' : '' }}>
                                {{ $t->nama_tingkat }} ({{ $t->kode_tingkat }})
                            </option>
                        @endforeach
                    </select>
                </div>
                <p class="text-[11px] text-zinc-400 dark:text-zinc-500 mt-1 font-medium">
                    Khusus Staff/Admin Tingkat untuk memfilter data murid, rombel, dan nilai sesuai tingkatnya.
                </p>
            </div>

            <!-- 5. Password Section -->
            <div
                class="p-4 rounded-2xl md:rounded-3xl bg-zinc-50/80 dark:bg-zinc-800/40 border border-zinc-200/60 dark:border-zinc-800/80 space-y-3">
                <div class="flex items-center justify-between">
                    <span
                        class="text-xs font-black text-zinc-800 dark:text-zinc-200 uppercase tracking-wider flex items-center gap-1.5">
                        <i class="bi bi-key-fill text-amber-500"></i>
                        {{ $isEdit ? 'Ubah Password (Opsional)' : 'Password Akun' }}
                    </span>
                    <button type="button" onclick="generateRandomPassword()"
                        class="text-[11px] font-black text-primary dark:text-primary-dark hover:underline flex items-center gap-1 transition-colors">
                        <i class="bi bi-shuffle"></i> Acak Password
                    </button>
                </div>

                @if ($isEdit)
                    <p class="text-[11px] text-zinc-400 dark:text-zinc-500 font-medium -mt-1">
                        Kosongkan jika tidak ingin mengubah password akun ini.
                    </p>
                @endif

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div class="relative">
                        <input type="password" name="password" id="inputPassword" {{ $isEdit ? '' : 'required' }}
                            placeholder="{{ $isEdit ? 'Password baru...' : 'Password minimal 6 digit' }}"
                            class="m3-input-glass w-full !pr-10 text-xs font-mono">
                        <button type="button" onclick="togglePasswordVisibility('inputPassword', this)"
                            class="absolute inset-y-0 right-0 w-9 flex items-center justify-center text-zinc-400 hover:text-zinc-600 dark:hover:text-zinc-300 transition-colors">
                            <i class="bi bi-eye text-xs"></i>
                        </button>
                    </div>
                    <div class="relative">
                        <input type="password" name="password_confirmation" id="inputPasswordConfirm"
                            {{ $isEdit ? '' : 'required' }} placeholder="Ulangi password"
                            class="m3-input-glass w-full !pr-10 text-xs font-mono">
                        <button type="button" onclick="togglePasswordVisibility('inputPasswordConfirm', this)"
                            class="absolute inset-y-0 right-0 w-9 flex items-center justify-center text-zinc-400 hover:text-zinc-600 dark:hover:text-zinc-300 transition-colors">
                            <i class="bi bi-eye text-xs"></i>
                        </button>
                    </div>
                </div>
            </div>

            {{-- 6. Status Aktif Toggle Menggunakan Komponen Toggle --}}
            <div
                class="flex items-center justify-between p-3.5 rounded-2xl md:rounded-3xl bg-zinc-50/80 dark:bg-zinc-800/40 border border-zinc-200/60 dark:border-zinc-800/80">
                <div>
                    <h4 class="text-xs font-black text-zinc-900 dark:text-white">Status Akun Aktif</h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400">Pengguna nonaktif tidak akan dapat login ke
                        dalam sistem</p>
                </div>
                <x-toggle name="is_active" value="1" :checked="old('is_active', $user->is_active ?? true)" />
            </div>

            <!-- Modal Footer -->
            <div class="pt-4 border-t border-zinc-200/80 dark:border-zinc-800 flex items-center justify-end gap-2.5">
                <button type="button" onclick="closeUserModal()"
                    class="h-10 px-5 rounded-xl md:rounded-2xl bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-xs font-black transition-all">
                    Batal
                </button>
                <button type="submit" id="btnSubmitUser"
                    class="m3-btn-primary h-10 px-6 text-xs font-black shadow-md flex items-center gap-1.5">
                    <i class="bi {{ $isEdit ? 'bi-check2-circle' : 'bi-save-fill' }}"></i>
                    <span>{{ $isEdit ? 'Simpan Perubahan' : 'Simpan Pengguna' }}</span>
                </button>
            </div>
        </form>
    </div>
</div>
