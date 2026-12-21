<style>
    .dark select.sek-select,
    .dark select.sek-select option {
        background-color: #09090b;
        color: #f4f4f5;
    }
    select.sek-select option:disabled {
        color: #71717a;
    }
</style>

<!-- Modal Form Edit Sekretaris Ruangan -->
<form action="{{ route('sekretaris-ruangan.update', $sekretaris->id) }}" method="POST"
    class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf @method('PUT')

    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-b border-zinc-100 dark:border-zinc-800/80 px-5 py-3.5 flex items-center justify-between">
        <div class="flex items-center gap-3">
            <div
                class="w-9 h-9 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center shrink-0 border border-amber-500/20">
                <i class="bi bi-pencil-square text-base"></i>
            </div>
            <div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight">
                    Edit Sekretaris — {{ $sekretaris->ruangan?->nama_ruangan }}
                </h3>
                <p class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400">
                    {{ $sekretaris->tahunPelajaran?->nama_hijriyah }} H | Wali: {{ $sekretaris->ruangan?->waliRuangan?->nama_lengkap ?? '-' }}
                </p>
            </div>
        </div>
        <button type="button" data-dismiss="modal" command="close" commandfor="dialog"
            class="min-w-[36px] min-h-[36px] flex items-center justify-center rounded-xl hover:bg-zinc-200/60 dark:hover:bg-zinc-800 text-zinc-500 dark:text-zinc-400 outline-none">
            <i class="bi bi-x-lg text-xs font-bold"></i>
        </button>
    </div>

    <div class="p-5 md:p-6 overflow-y-auto custom-scrollbar flex-1 space-y-4">
        <!-- Murid -->
        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Murid Sekretaris Ruangan <span class="text-rose-500">*</span>
            </label>
            <div class="relative group/select">
                <select name="murid_id"
                    class="m3-input-glass sek-select w-full appearance-none cursor-pointer !pr-9" required>
                    @foreach ($murids as $m)
                        <option value="{{ $m->id }}" {{ (int) $sekretaris->murid_id === (int) $m->id ? 'selected' : '' }}>
                            {{ $m->nama_lengkap }} (NISM: {{ $m->nism ?? '-' }})
                        </option>
                    @endforeach
                </select>
                <div
                    class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark transition-colors">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5 pt-2 border-t border-zinc-100 dark:border-zinc-800/70">
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Username Login <span class="text-rose-500">*</span>
                </label>
                <input type="text" name="username" value="{{ $sekretaris->user?->username }}"
                    class="m3-input-glass w-full" required>
            </div>
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Email Login <span class="text-rose-500">*</span>
                </label>
                <input type="email" name="email" value="{{ $sekretaris->user?->email }}"
                    class="m3-input-glass w-full" required>
            </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5">
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    No. HP / WhatsApp (Opsional)
                </label>
                <input type="text" name="no_hp" value="{{ $sekretaris->no_hp }}" placeholder="Contoh: 081234567890"
                    class="m3-input-glass w-full">
            </div>
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Reset Kata Sandi (Opsional)
                </label>
                <input type="password" name="password" placeholder="Kosongkan jika tidak ingin mengubah kata sandi"
                    class="m3-input-glass w-full">
            </div>
        </div>

        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Keterangan
            </label>
            <input type="text" name="keterangan" value="{{ $sekretaris->keterangan }}"
                class="m3-input-glass w-full">
        </div>
    </div>

    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-t border-zinc-100 dark:border-zinc-800/80 px-5 py-3.5 flex items-center justify-end gap-2.5">
        <button type="button" data-dismiss="modal" command="close" commandfor="dialog"
            class="px-4 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 text-xs font-bold">
            Batal
        </button>
        <button type="submit" class="m3-btn-primary text-xs px-5 py-2.5">
            <i class="bi bi-check2-circle mr-1"></i> Simpan Perubahan
        </button>
    </div>
</form>
