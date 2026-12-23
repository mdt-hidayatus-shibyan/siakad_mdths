<form action="{{ route('wali-murid.bulk-generate-account') }}" method="POST"
    class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf

    <!-- Modal Header -->
    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-b border-zinc-200/80 dark:border-zinc-800 px-5 py-4 flex items-center justify-between transition-colors">
        <div class="flex items-center gap-3">
            <div
                class="w-9 h-9 rounded-xl bg-indigo-500/10 text-indigo-600 dark:text-indigo-400 border border-indigo-500/20 flex items-center justify-center shrink-0">
                <i class="bi bi-people-fill text-base"></i>
            </div>
            <div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight leading-tight">
                    Generate Akun Massal Wali Murid
                </h3>
                <p class="text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Buat akun login aplikasi secara serentak bagi wali aktif yang belum memiliki akun.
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

        <!-- Info Ringkas -->
        <div
            class="p-4 rounded-2xl bg-indigo-500/10 border border-indigo-500/20 flex items-start gap-3">
            <i class="bi bi-info-circle-fill text-indigo-600 dark:text-indigo-400 text-base shrink-0 mt-0.5"></i>
            <div class="text-xs font-semibold text-indigo-900 dark:text-indigo-200 space-y-1">
                <p>
                    Terdapat <strong class="font-black">{{ $totalTanpaAkun }} keluarga Wali Murid aktif</strong>
                    yang belum memiliki akun login (sesuai filter kampung terpilih).
                </p>
                <p class="text-[11px] opacity-90">
                    Username otomatis menggunakan pola <code class="font-mono font-bold">wali_&lt;no_registrasi&gt;</code>.
                    Setelah proses selesai, Anda dapat langsung mengunduh berkas <strong>CSV daftar kredensial</strong> untuk dibagikan.
                </p>
            </div>
        </div>

        <!-- Filter Kampung -->
        <div class="space-y-1.5">
            <label
                class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                Target Zonasi Kampung (Opsional)
            </label>
            <select name="kampung_id" class="m3-input-glass w-full text-xs font-bold cursor-pointer">
                <option value="" class="bg-white dark:bg-zinc-900">Semua Kampung (Seluruh Wali Aktif Tanpa Akun)</option>
                @foreach ($kampungs as $kp)
                    <option value="{{ $kp->id }}" class="bg-white dark:bg-zinc-900"
                        {{ (string) $selectedKampungId === (string) $kp->id ? 'selected' : '' }}>
                        ({{ $kp->kode }}) - {{ $kp->nama_kampung }}
                    </option>
                @endforeach
            </select>
        </div>

        <!-- Metode Password Awal -->
        <div class="space-y-1.5">
            <label
                class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                Pola Kata Sandi Awal <span class="text-rose-500">*</span>
            </label>
            <select name="password_mode" id="bulkPasswordMode"
                onchange="document.getElementById('bulkCustomPassWrap').classList.toggle('hidden', this.value !== 'custom')"
                class="m3-input-glass w-full text-xs font-bold cursor-pointer" required>
                <option value="no_registrasi" class="bg-white dark:bg-zinc-900">
                    Gunakan No. Registrasi Wali (otomatis diawali 'wali' jika &lt; 6 digit)
                </option>
                <option value="random" class="bg-white dark:bg-zinc-900">
                    Acak Unik 8 Karakter per Keluarga (Lebih Aman)
                </option>
                <option value="custom" class="bg-white dark:bg-zinc-900">
                    Kata Sandi Bawaan Kustom (Sama untuk Semua)
                </option>
            </select>
        </div>

        <!-- Input Custom Password (Muncul bila pilih custom) -->
        <div id="bulkCustomPassWrap" class="space-y-1.5 hidden">
            <label
                class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider ml-1">
                Kata Sandi Bawaan Kustom <span class="text-rose-500">*</span>
            </label>
            <input type="text" name="default_password" placeholder="Minimal 6 karakter, misal: mdths1447"
                class="m3-input-glass w-full text-xs font-bold font-mono" minlength="6">
        </div>
    </div>

    <!-- Modal Footer -->
    <div
        class="bg-zinc-50/70 dark:bg-zinc-950/50 border-t border-zinc-200/80 dark:border-zinc-800 px-5 py-3.5 sm:flex sm:flex-row-reverse gap-2.5 transition-colors">
        <button type="submit" class="m3-btn-primary w-full sm:w-auto h-10 px-5 text-xs font-black shadow-2xs">
            <i class="bi bi-lightning-charge-fill mr-1.5"></i> Generate Akun Sekarang
        </button>
    </div>
</form>
