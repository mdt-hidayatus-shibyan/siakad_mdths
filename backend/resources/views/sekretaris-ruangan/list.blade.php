@forelse($ruangans as $ruangan)
    @php
        $sekretaris = $ruangan->sekretarisRuangans->first();
    @endphp
    <div
        class="m3-glass-card p-4 md:p-4.5 flex flex-col lg:flex-row lg:items-center justify-between gap-4 group relative overflow-hidden hover:border-primary/40 dark:hover:border-primary-dark/40 transition-all duration-300">

        <!-- 1. INFO RUANGAN & WALI RUANGAN -->
        <div class="flex items-center gap-3 md:gap-3.5 w-full lg:w-auto flex-1 relative z-10">
            <span
                class="w-9 h-9 flex items-center justify-center bg-zinc-100/80 dark:bg-zinc-900 text-primary dark:text-primary-dark rounded-xl text-xs font-black border border-zinc-200/80 dark:border-zinc-800 shrink-0">
                {{ $loop->iteration }}
            </span>

            <div class="flex-1 overflow-hidden">
                <div class="flex items-center gap-2 flex-wrap">
                    <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight truncate">
                        {{ $ruangan->nama_ruangan }}
                    </h3>
                    <span
                        class="inline-flex items-center px-2 py-0.5 rounded-md text-[9px] font-black tracking-wider uppercase shadow-xs text-white"
                        style="background-color: {{ $ruangan->level->tingkat->kode_warna ?? '#146C2E' }};">
                        {{ $ruangan->level->nama_level ?? '-' }}
                    </span>
                </div>
                <p class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5 truncate">
                    Wali Ruangan:
                    <span class="text-zinc-800 dark:text-zinc-200 font-bold">
                        {{ $ruangan->waliRuangan?->nama_lengkap ?? 'Belum Ditunjuk' }}
                    </span>
                </p>
            </div>
        </div>

        <!-- 2. INFO MURID SEKRETARIS & AKUN LOGIN -->
        <div
            class="flex items-center gap-3 w-full lg:w-auto lg:min-w-[290px] border-t lg:border-none border-zinc-100 dark:border-zinc-800/60 pt-3 lg:pt-0 relative z-10">
            @if ($sekretaris && $sekretaris->murid)
                <div
                    class="w-9 h-9 rounded-xl bg-teal-500/10 dark:bg-teal-400/15 text-teal-600 dark:text-teal-400 flex items-center justify-center text-xs font-black shrink-0 border border-teal-500/20">
                    {{ substr($sekretaris->murid->nama_lengkap, 0, 1) }}
                </div>
                <div class="flex flex-col overflow-hidden">
                    <div class="flex items-center gap-1.5">
                        <span class="text-xs font-black text-zinc-900 dark:text-zinc-100 truncate">
                            {{ $sekretaris->murid->nama_lengkap }}
                        </span>
                        <span
                            class="px-1.5 py-0.5 rounded bg-zinc-100 dark:bg-zinc-800 text-[10px] font-bold text-zinc-600 dark:text-zinc-300">
                            NISM: {{ $sekretaris->murid->nism ?? '-' }}
                        </span>
                    </div>
                    <span class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 truncate">
                        Akun: <span class="font-bold text-teal-600 dark:text-teal-400">{{ $sekretaris->user?->username ?? '-' }}</span>
                        ({{ $sekretaris->user?->email ?? '-' }})
                    </span>
                    @if ($sekretaris->no_hp)
                        <span class="text-[11px] font-semibold text-emerald-600 dark:text-emerald-400 truncate flex items-center gap-1 mt-0.5">
                            <i class="bi bi-whatsapp text-[10px]"></i>
                            {{ $sekretaris->no_hp }}
                        </span>
                    @endif
                </div>
            @else
                <div
                    class="w-9 h-9 rounded-xl bg-amber-50 dark:bg-amber-950/30 text-amber-500 dark:text-amber-400 flex items-center justify-center text-xs shrink-0 border border-amber-200/60 dark:border-amber-800/40">
                    <i class="bi bi-person-exclamation text-sm"></i>
                </div>
                <div class="flex flex-col">
                    <span class="text-[10px] font-bold text-zinc-400 dark:text-zinc-500 uppercase tracking-wider">
                        Sekretaris Ruangan
                    </span>
                    <span class="text-xs font-bold text-amber-600 dark:text-amber-400">
                        Belum Ditentukan
                    </span>
                </div>
            @endif
        </div>

        <!-- 3. AKSI & STATUS -->
        <div
            class="flex items-center justify-between sm:justify-end gap-3 w-full lg:w-auto border-t sm:border-none border-zinc-100 dark:border-zinc-800/60 pt-3 sm:pt-0 relative z-10">
            @if ($sekretaris)
                @can('update sekretaris-ruangan.index')
                    <x-toggle-status :is-active="$sekretaris->is_active" :url="route('sekretaris-ruangan.toggle-status', $sekretaris->id)" />
                @endcan

                <div class="hidden sm:block w-px h-6 bg-zinc-200 dark:bg-zinc-800"></div>

                <div class="flex items-center gap-1.5">
                    @can('update sekretaris-ruangan.index')
                        <a href="{{ route('sekretaris-ruangan.edit', $sekretaris->id) }}"
                            class="min-w-[36px] min-h-[36px] w-9 h-9 rounded-xl bg-blue-50 dark:bg-blue-900/30 text-blue-600 dark:text-blue-400 flex items-center justify-center hover:bg-blue-100 dark:hover:bg-blue-900/50 border border-blue-200/60 dark:border-blue-800/40 transition-all hover:scale-105 active:scale-95 outline-none action-modal"
                            title="Edit Sekretaris">
                            <i class="bi bi-pencil-fill text-xs"></i>
                        </a>
                    @endcan

                    @can('delete sekretaris-ruangan.index')
                        <form action="{{ route('sekretaris-ruangan.destroy', $sekretaris->id) }}" method="POST"
                            class="delete-ajax inline m-0 p-0">
                            @csrf @method('DELETE')
                            <button type="submit"
                                class="min-w-[36px] min-h-[36px] w-9 h-9 rounded-xl bg-red-50 dark:bg-red-900/30 text-red-600 dark:text-red-400 flex items-center justify-center hover:bg-red-100 dark:hover:bg-red-900/50 border border-red-200/60 dark:border-red-800/40 transition-all hover:scale-105 active:scale-95 outline-none"
                                title="Hapus Penugasan">
                                <i class="bi bi-trash-fill text-xs"></i>
                            </button>
                        </form>
                    @endcan
                </div>
            @else
                @can('create sekretaris-ruangan.index')
                    <a href="{{ route('sekretaris-ruangan.create', ['tahun_pelajaran_id' => $filterTp, 'ruangan_id' => $ruangan->id]) }}"
                        class="px-3.5 py-2 rounded-xl bg-primary/10 dark:bg-primary-dark/15 text-primary dark:text-primary-dark text-xs font-extrabold hover:bg-primary/20 transition-colors inline-flex items-center gap-1.5 action-modal">
                        <i class="bi bi-person-plus-fill"></i>
                        <span>Pilih Murid</span>
                    </a>
                @endcan
            @endif
        </div>
    </div>
@empty
    <x-empty-state icon="bi-person-check" title="Data Ruangan Kosong"
        message="Belum ada ruangan ditemukan untuk tahun pelajaran yang dipilih." />
@endforelse
