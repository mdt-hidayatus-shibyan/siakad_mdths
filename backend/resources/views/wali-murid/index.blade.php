@section('title', 'Wali Murid')

<x-app-layout>

    <!-- Header & Actions Section -->
    <div class="mb-6 md:mb-8 flex flex-col lg:flex-row justify-between items-start lg:items-end gap-5 relative z-30">

        <!-- Judul & Subjudul -->
        <div>
            <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight">
                Kepala Keluarga (Wali)
            </h2>
            <p class="text-xs md:text-[13px] font-medium text-zinc-500 dark:text-zinc-400 mt-1">
                Daftar penanggung jawab dan wali murid berdasarkan Kartu Keluarga.
            </p>
        </div>

        <!-- Toolbar (Filter, Search, & Buttons) -->
        <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 w-full lg:w-auto">

            <!-- Form Filter & Search -->
            <form action="{{ route('wali-murid.index') }}" method="GET"
                class="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 w-full sm:w-auto">

                <!-- Filter Kampung -->
                <div class="relative w-full sm:w-auto min-w-[170px] group/filter">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/filter:text-primary dark:group-focus-within/filter:text-primary-dark transition-colors">
                        <i class="bi bi-geo-alt text-xs"></i>
                    </div>
                    <select name="kampung_id" onchange="this.form.submit()"
                        class="m3-input-glass w-full !pl-9 !pr-9 text-xs font-bold cursor-pointer appearance-none">
                        <option value="" class="bg-white dark:bg-zinc-900 text-zinc-500">Semua Kampung</option>
                        @foreach ($kampungs as $kp)
                            <option value="{{ $kp->id }}"
                                class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                                {{ $filterKampung == $kp->id ? 'selected' : '' }}>
                                ({{ $kp->kode }})
                                - {{ $kp->nama_kampung }}
                            </option>
                        @endforeach
                    </select>
                    <!-- Ikon Chevron M3 -->
                    <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>

                <!-- Filter Status Akun Aplikasi -->
                <div class="relative w-full sm:w-auto min-w-[165px] group/filter">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/filter:text-primary dark:group-focus-within/filter:text-primary-dark transition-colors">
                        <i class="bi bi-person-badge text-xs"></i>
                    </div>
                    <select name="account_status" onchange="this.form.submit()"
                        class="m3-input-glass w-full !pl-9 !pr-9 text-xs font-bold cursor-pointer appearance-none">
                        <option value="" class="bg-white dark:bg-zinc-900 text-zinc-500">Semua Status Akun</option>
                        <option value="has_account" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                            {{ ($filterAkun ?? '') === 'has_account' ? 'selected' : '' }}>
                            Sudah Punya Akun
                        </option>
                        <option value="no_account" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                            {{ ($filterAkun ?? '') === 'no_account' ? 'selected' : '' }}>
                            Belum Punya Akun
                        </option>
                        <option value="inactive_account" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                            {{ ($filterAkun ?? '') === 'inactive_account' ? 'selected' : '' }}>
                            Akun Nonaktif
                        </option>
                    </select>
                    <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>

                <!-- Search Input -->
                <div class="relative w-full sm:w-72 group/search">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none transition-colors duration-300 group-focus-within/search:text-primary dark:group-focus-within/search:text-primary-dark">
                        <i class="bi bi-search text-zinc-400 text-xs"></i>
                    </div>

                    <input type="text" name="search" value="{{ request('search') }}"
                        placeholder="Cari nama, KK/Reg, username..."
                        class="m3-input-glass w-full !pl-9 !pr-9 text-xs font-bold">

                    <!-- Tombol Reset Search (Muncul jika ada filter aktif) -->
                    @if (request('search') || request('kampung_id') || request('account_status'))
                        <a href="{{ route('wali-murid.index') }}"
                            class="absolute inset-y-0 right-0 w-9 h-9 my-auto mr-1 flex items-center justify-center text-zinc-400 hover:text-red-600 dark:hover:text-red-400 hover:bg-zinc-200/50 dark:hover:bg-zinc-800 rounded-full transition-colors outline-none"
                            title="Reset Pencarian">
                            <i class="bi bi-x-lg text-xs font-bold"></i>
                        </a>
                    @endif
                </div>
            </form>

            <!-- Action Buttons -->
            <div class="flex items-center gap-2 w-full sm:w-auto">



                @can('tambah wali-murid')
                    <!-- Tombol Tambah (Primary M3) -->
                    <a href="{{ route('wali-murid.create') }}"
                        class="m3-btn-primary flex-1 sm:flex-none h-10 px-5 text-xs font-black shadow-2xs group/btn">
                        <i class="bi bi-person-plus-fill mr-1.5 text-sm"></i>
                        <span>Tambah KK</span>
                    </a>
                @endcan

                <!-- Tombol Dropdown Opsi Data -->
                <div class="relative inline-block text-left dropdown-container z-30">

                    <button type="button" data-dropdown-toggle="dropdownOpsiData"
                        class="m3-btn-secondary h-10 w-10 !p-0 inline-flex items-center justify-center shadow-2xs"
                        title="Opsi Lainnya">
                        <i class="bi bi-three-dots text-sm"></i>
                    </button>

                    <div id="dropdownOpsiData" class="m3-dropdown-menu hidden right-0 left-auto min-w-[180px] !z-50">

                        <a href="{{ route('wali-murid.export-excel', ['kampung_id' => request('kampung_id')]) }}"
                            class="m3-dropdown-item hover:!text-emerald-600 dark:hover:!text-emerald-400">
                            <i class="bi bi-file-earmark-excel text-base text-emerald-600 dark:text-emerald-400"></i>
                            <span>Export Excel</span>
                        </a>

                        <a href="{{ route('wali-murid.cetak', ['kampung_id' => request('kampung_id')]) }}"
                            target="_blank" class="m3-dropdown-item hover:!text-blue-600 dark:hover:!text-blue-400">
                            <i class="bi bi-printer text-base text-blue-600 dark:text-blue-400"></i>
                            <span>Print Data</span>
                        </a>

                        <a href="{{ route('wali-murid.cetak-keabsahan', ['kampung_id' => request('kampung_id'), 'search' => request('search')]) }}"
                            target="_blank" class="m3-dropdown-item hover:!text-violet-600 dark:hover:!text-violet-400">
                            <i class="bi bi-file-earmark-check-fill text-base text-violet-600 dark:text-violet-400"></i>
                            <span>Formulir Keabsahan Data</span>
                        </a>

                        <a href="{{ route('tagihan-wali.surat-tagihan', ['kampung_id' => request('kampung_id')]) }}"
                            class="m3-dropdown-item hover:!text-emerald-600 dark:hover:!text-emerald-400">
                            <i class="bi bi-envelope-paper-fill text-base text-emerald-600 dark:text-emerald-400"></i>
                            <span>Surat Sisa Tagihan (A4)</span>
                        </a>

                        @can('update wali-murid')
                            <hr class="m3-dropdown-divider">

                            <a href="{{ route('wali-murid.bulk-generate-account.modal', ['kampung_id' => request('kampung_id')]) }}"
                                class="m3-dropdown-item !text-indigo-600 dark:!text-indigo-400 hover:!bg-indigo-50 dark:hover:!bg-indigo-900/20 action-modal">
                                <i class="bi bi-lightning-charge-fill text-base"></i>
                                <span>Generate Akun Massal ({{ $totalTanpaAkun ?? 0 }})</span>
                            </a>
                        @endcan

                        @can('tambah wali-murid')
                            <hr class="m3-dropdown-divider">

                            <a href="{{ route('wali-murid.import') }}"
                                class="m3-dropdown-item !text-amber-600 dark:!text-amber-400 hover:!bg-amber-50 dark:hover:!bg-amber-900/20 action-modal">
                                <i class="bi bi-file-earmark-arrow-up text-base"></i>
                                <span>Import Data</span>
                            </a>
                        @endcan

                    </div>
                </div>

            </div>

        </div>
    </div>

    <!-- Banner Unduh Kredensial Hasil Generate Massal -->
    @if (session()->has('last_generated_wali_accounts') && count(session('last_generated_wali_accounts')) > 0)
        <div
            class="mb-4 p-4 rounded-2xl bg-indigo-500/10 border border-indigo-500/20 flex flex-col sm:flex-row sm:items-center justify-between gap-3 relative z-10">
            <div class="flex items-start gap-3">
                <i class="bi bi-file-earmark-check-fill text-indigo-600 dark:text-indigo-400 text-lg shrink-0 mt-0.5"></i>
                <div>
                    <p class="text-xs font-black text-indigo-900 dark:text-indigo-200">
                        {{ count(session('last_generated_wali_accounts')) }} Akun Wali Murid Baru Siap Dibagikan
                    </p>
                    <p class="text-[11px] font-semibold text-indigo-700 dark:text-indigo-300/80">
                        Unduh berkas CSV berisi username, email, dan kata sandi awal hasil generate massal terakhir.
                    </p>
                </div>
            </div>
            <a href="{{ route('wali-murid.export-generated-accounts') }}"
                class="m3-btn-primary h-9 px-4 text-xs font-black shrink-0 inline-flex items-center justify-center gap-1.5">
                <i class="bi bi-download"></i>
                <span>Unduh CSV Kredensial</span>
            </a>
        </div>
    @endif

    <!-- Data Grid / List Card Container -->
    <div id="data-grid-container" class="flex flex-col gap-3 md:gap-4 relative z-10">
        @include('wali-murid.list', ['walis' => $walis])
    </div>

</x-app-layout>
