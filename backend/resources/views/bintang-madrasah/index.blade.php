@section('title', 'Bintang Madrasah')

<x-app-layout>
    <!-- 1. HEADER & TOOLBAR SECTION -->
    <div class="mb-6 md:mb-8 flex flex-col xl:flex-row xl:items-center justify-between gap-4 relative z-10 print:hidden">
        <div>
            <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight">
                Bintang Madrasah
            </h2>
            <p class="text-xs md:text-[13px] font-medium text-zinc-500 dark:text-zinc-400 mt-0.5">
                Penghargaan prestasi tertinggi murid teladan madrasah berdasarkan akumulasi komprehensif IMDA 1 &amp;
                IMDA 2 / IMNI sepanjang tahun pelajaran.
            </p>
        </div>

        <!-- Toolbar Filter, Mode Tampilan & Cetak -->
        <div class="w-full xl:w-auto flex flex-col sm:flex-row items-center gap-2.5">
            <form action="{{ route('bintang-madrasah.index') }}" method="GET" id="formFilter"
                class="flex flex-col sm:flex-row items-center gap-2.5 w-full xl:w-auto">

                <!-- Filter Tahun Pelajaran -->
                <div class="relative w-full sm:w-56 group/select">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/select:text-amber-500 transition-colors">
                        <i class="bi bi-calendar-range text-sm"></i>
                    </div>
                    <select name="tahun_id" onchange="document.getElementById('formFilter').submit()"
                        class="m3-input-glass w-full !pl-9 !pr-9 appearance-none cursor-pointer">
                        @foreach ($daftarTahun as $t)
                            <option value="{{ $t->id }}"
                                class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                {{ $tahunPelajaranId == $t->id ? 'selected' : '' }}>
                                {{ $t->nama_hijriyah }} | {{ $t->nama_masehi }}
                            </option>
                        @endforeach
                    </select>
                    <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>

                @if ($bintangMadrasah->count() > 0)
                    <!-- Toggle Tampilan Kartu / Tabel -->
                    <div
                        class="inline-flex items-center p-1 rounded-xl bg-zinc-100 dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 w-full sm:w-auto shrink-0">
                        <button type="button" id="btnViewCard" onclick="setBintangViewMode('card')"
                            class="flex-1 sm:flex-none px-3 py-1.5 rounded-lg text-xs font-bold inline-flex items-center justify-center gap-1.5 transition-all cursor-pointer bg-white dark:bg-zinc-800 text-amber-600 dark:text-amber-400 shadow-sm">
                            <i class="bi bi-grid-3x3-gap-fill text-xs"></i>
                            <span>Kartu</span>
                        </button>
                        <button type="button" id="btnViewTable" onclick="setBintangViewMode('table')"
                            class="flex-1 sm:flex-none px-3 py-1.5 rounded-lg text-xs font-bold inline-flex items-center justify-center gap-1.5 transition-all cursor-pointer text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200">
                            <i class="bi bi-table text-xs"></i>
                            <span>Tabel</span>
                        </button>
                    </div>

                    <!-- Tombol Cetak -->
                    <div
                        class="w-full sm:w-auto shrink-0 border-t sm:border-t-0 sm:border-l border-zinc-200/80 dark:border-zinc-800 pt-2.5 sm:pt-0 sm:pl-2.5">
                        <button type="button" onclick="window.print()"
                            class="m3-btn-secondary w-full sm:w-auto h-10 px-4 group/btn inline-flex items-center justify-center gap-2 cursor-pointer">
                            <i class="bi bi-printer text-sm"></i>
                            <span>Cetak Dokumen</span>
                        </button>
                    </div>
                @endif
            </form>
        </div>
    </div>

    <!-- 2. AREA KONTEN -->
    @if ($bintangMadrasah->count() > 0)
        @php
            $topThree = $bintangMadrasah->take(3);
            $lainnya = $bintangMadrasah->slice(3);
        @endphp

        <!-- Banner Kriteria Seleksi -->
        <div class="mb-6 animate-[modalFadeIn_0.2s_ease-out]">
            <div
                class="m3-glass-card p-5 border-amber-300/40 dark:border-amber-700/40 bg-linear-to-r from-amber-500/5 to-amber-500/10 flex flex-col lg:flex-row gap-4 items-center justify-between shadow-2xs">
                <div>
                    <div class="flex items-center gap-2 flex-wrap">
                        <h3
                            class="text-base md:text-lg font-black text-amber-700 dark:text-amber-400 tracking-tight uppercase flex items-center gap-2">
                            <i class="bi bi-stars text-lg"></i>
                            <span>Kriteria Seleksi Bintang Madrasah</span>
                        </h3>
                        <span
                            class="px-2.5 py-0.5 rounded-full text-[10px] font-black uppercase bg-amber-500/15 text-amber-700 dark:text-amber-300 border border-amber-500/25">
                            Total {{ $bintangMadrasah->count() }} Kandidat
                        </span>
                    </div>
                    <p class="text-xs font-medium text-zinc-600 dark:text-zinc-400 mt-1">
                        Seluruh kandidat juara 1 diurutkan mulai dari 3 teratas berdasarkan 4 parameter keunggulan
                        akademik dan akhlak.
                    </p>
                </div>
                <div
                    class="flex flex-wrap items-center gap-2 text-[10px] font-black uppercase tracking-wider text-amber-700 dark:text-amber-300">
                    <span
                        class="bg-white/90 dark:bg-zinc-900/90 px-2.5 py-1.5 rounded-xl border border-amber-300/60 dark:border-amber-700/60 shadow-2xs flex items-center gap-1.5">
                        <i class="bi bi-check2-circle text-amber-600 dark:text-amber-400 text-xs"></i> 1. Juara 1
                        (IMDA 1 &amp; IMDA 2 / IMNI)
                    </span>
                    <span
                        class="bg-white/90 dark:bg-zinc-900/90 px-2.5 py-1.5 rounded-xl border border-amber-300/60 dark:border-amber-700/60 shadow-2xs flex items-center gap-1.5">
                        <i class="bi bi-check2-circle text-amber-600 dark:text-amber-400 text-xs"></i> 2. Nilai Rata²
                        Tertinggi
                    </span>
                    <span
                        class="bg-white/90 dark:bg-zinc-900/90 px-2.5 py-1.5 rounded-xl border border-amber-300/60 dark:border-amber-700/60 shadow-2xs flex items-center gap-1.5">
                        <i class="bi bi-check2-circle text-amber-600 dark:text-amber-400 text-xs"></i> 3. Alpa Terendah
                    </span>
                    <span
                        class="bg-white/90 dark:bg-zinc-900/90 px-2.5 py-1.5 rounded-xl border border-amber-300/60 dark:border-amber-700/60 shadow-2xs flex items-center gap-1.5">
                        <i class="bi bi-check2-circle text-amber-600 dark:text-amber-400 text-xs"></i> 4. Poin Terendah
                    </span>
                </div>
            </div>
        </div>

        <!-- ========================================================== -->
        <!-- MODE 1: TAMPILAN KARTU (PODIUM 3 TERATAS + PERINGKAT LAIN) -->
        <!-- ========================================================== -->
        <div id="bintangViewCard" class="space-y-6 animate-[modalFadeIn_0.3s_ease-out]">
            <!-- PODIUM TOP 3 -->
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-5">
                @foreach ($topThree as $index => $bintang)
                    @php
                        $colors = [
                            0 => [
                                'bg' => 'bg-amber-50 dark:bg-amber-950/40',
                                'border' => 'border-amber-400 dark:border-amber-600/60',
                                'icon' => 'text-amber-600 dark:text-amber-400',
                                'badge' => 'bg-amber-500 text-white',
                                'label' => 'BINTANG 1 MADRASAH',
                            ],
                            1 => [
                                'bg' => 'bg-slate-50 dark:bg-slate-900/40',
                                'border' => 'border-slate-300 dark:border-slate-600/50',
                                'icon' => 'text-slate-500 dark:text-slate-400',
                                'badge' => 'bg-slate-500 text-white',
                                'label' => 'BINTANG 2 MADRASAH',
                            ],
                            2 => [
                                'bg' => 'bg-orange-50 dark:bg-orange-950/40',
                                'border' => 'border-orange-300 dark:border-orange-600/50',
                                'icon' => 'text-orange-600 dark:text-orange-400',
                                'badge' => 'bg-orange-600 text-white',
                                'label' => 'BINTANG 3 MADRASAH',
                            ],
                        ];
                        $c = $colors[$index] ?? $colors[0];
                    @endphp

                    <div
                        class="m3-glass-card border-2 {{ $c['border'] }} relative overflow-hidden flex flex-col group transition-all duration-300 {{ $index == 0 ? 'lg:-translate-y-2.5 shadow-xl ring-2 ring-amber-400/20' : '' }}">

                        <!-- Header Kartu -->
                        <div class="p-6 text-center relative z-10 flex flex-col items-center">
                            <div
                                class="w-16 h-16 rounded-3xl {{ $c['bg'] }} border {{ $c['border'] }} {{ $c['icon'] }} flex items-center justify-center text-3xl shadow-2xs mb-3.5 rotate-3 group-hover:rotate-0 transition-transform">
                                <i class="bi bi-trophy-fill"></i>
                            </div>
                            <span
                                class="{{ $c['badge'] }} px-3.5 py-1 rounded-full text-[10px] font-black uppercase tracking-wider shadow-2xs mb-2.5">
                                {{ $c['label'] }}
                            </span>
                            <h4 class="font-black text-lg text-zinc-900 dark:text-white leading-tight mb-1 truncate w-full"
                                title="{{ $bintang->murid->nama_lengkap }}">
                                {{ $bintang->murid->nama_lengkap }}
                            </h4>
                            <p class="text-xs font-bold text-zinc-400 dark:text-zinc-500 uppercase tracking-wider">
                                {{ $bintang->level_nama }} &bull; {{ $bintang->ruangan_nama }}
                            </p>
                        </div>

                        <!-- Statistik Rincian -->
                        <div class="px-6 pb-6 flex-1 flex flex-col justify-end relative z-10">
                            <div
                                class="bg-zinc-50/90 dark:bg-zinc-950/80 rounded-2xl p-4 border border-zinc-200/80 dark:border-zinc-800 flex flex-col gap-3">

                                <!-- Rata-rata -->
                                <div
                                    class="flex justify-between items-center border-b border-zinc-200/80 dark:border-zinc-800 pb-2.5">
                                    <div class="text-[10px] font-black text-zinc-400 uppercase tracking-wider">
                                        <i class="bi bi-calculator mr-1"></i> Rata² Gabungan
                                    </div>
                                    <div class="font-black text-base {{ $c['icon'] }}">
                                        {{ number_format($bintang->rata_rata, 2) }}
                                    </div>
                                </div>

                                <!-- Alpa -->
                                <div
                                    class="flex justify-between items-center border-b border-zinc-200/80 dark:border-zinc-800 pb-2.5">
                                    <div class="text-[10px] font-black text-zinc-400 uppercase tracking-wider">
                                        <i class="bi bi-calendar-x mr-1"></i> Total Alpa
                                    </div>
                                    <div class="font-black text-xs text-zinc-800 dark:text-zinc-200">
                                        {{ $bintang->jumlah_alpa }} <span
                                            class="text-[9px] font-bold text-zinc-400">Hari</span>
                                    </div>
                                </div>

                                <!-- Poin Pelanggaran -->
                                <div class="flex justify-between items-center">
                                    <div class="text-[10px] font-black text-zinc-400 uppercase tracking-wider">
                                        <i class="bi bi-exclamation-triangle mr-1"></i> Poin Pelanggaran
                                    </div>
                                    <div class="font-black text-xs text-zinc-800 dark:text-zinc-200">
                                        {{ $bintang->poin_pelanggaran }} <span
                                            class="text-[9px] font-bold text-zinc-400">Poin</span>
                                    </div>
                                </div>

                            </div>
                        </div>
                    </div>
                @endforeach
            </div>

            <!-- PERINGKAT BERIKUTNYA (#4 s/d #N) -->
            @if ($lainnya->isNotEmpty())
                <div class="space-y-4">
                    <div class="flex items-center justify-between gap-3">
                        <div class="flex items-center gap-2">
                            <span
                                class="w-8 h-8 rounded-xl bg-zinc-100 dark:bg-zinc-800 border border-zinc-200 dark:border-zinc-700 text-zinc-600 dark:text-zinc-300 flex items-center justify-center text-sm">
                                <i class="bi bi-award-fill"></i>
                            </span>
                            <div>
                                <h3 class="text-sm md:text-base font-black text-zinc-900 dark:text-white tracking-tight">
                                    Peringkat Selanjutnya (#4 &ndash; #{{ $bintangMadrasah->count() }})
                                </h3>
                                <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400">
                                    Kandidat juara 1 lainnya yang memenuhi kriteria Bintang Madrasah tahun pelajaran ini.
                                </p>
                            </div>
                        </div>
                        <span
                            class="px-2.5 py-1 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-[11px] font-bold shrink-0">
                            {{ $lainnya->count() }} Murid
                        </span>
                    </div>

                    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                        @foreach ($lainnya as $bintang)
                            <div
                                class="m3-glass-card border border-zinc-200/80 dark:border-zinc-800 relative overflow-hidden flex flex-col group transition-all duration-200 hover:border-primary/40 dark:hover:border-primary-dark/40">
                                <div class="p-5 flex items-center gap-3.5 border-b border-zinc-100 dark:border-zinc-800/80">
                                    <div
                                        class="w-12 h-12 rounded-2xl bg-zinc-100 dark:bg-zinc-800 border border-zinc-200 dark:border-zinc-700 text-zinc-700 dark:text-zinc-200 flex items-center justify-center font-black text-base shrink-0">
                                        #{{ $bintang->peringkat }}
                                    </div>
                                    <div class="min-w-0 flex-1">
                                        <span
                                            class="inline-block px-2 py-0.5 rounded-md bg-zinc-200/80 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-[9px] font-black uppercase tracking-wider mb-1">
                                            Peringkat {{ $bintang->peringkat }}
                                        </span>
                                        <h4 class="font-black text-sm text-zinc-900 dark:text-white leading-snug truncate"
                                            title="{{ $bintang->murid->nama_lengkap }}">
                                            {{ $bintang->murid->nama_lengkap }}
                                        </h4>
                                        <p class="text-[11px] font-bold text-zinc-400 dark:text-zinc-500 uppercase truncate">
                                            {{ $bintang->level_nama }} &bull; {{ $bintang->ruangan_nama }}
                                        </p>
                                    </div>
                                </div>

                                <div class="p-4 bg-zinc-50/70 dark:bg-zinc-950/50 grid grid-cols-3 gap-2 text-center">
                                    <div class="p-2 rounded-xl bg-white dark:bg-zinc-900 border border-zinc-200/60 dark:border-zinc-800">
                                        <div class="text-[9px] font-black text-zinc-400 uppercase">Rata²</div>
                                        <div class="font-black text-sm text-primary dark:text-primary-dark mt-0.5">
                                            {{ number_format($bintang->rata_rata, 2) }}
                                        </div>
                                    </div>
                                    <div class="p-2 rounded-xl bg-white dark:bg-zinc-900 border border-zinc-200/60 dark:border-zinc-800">
                                        <div class="text-[9px] font-black text-zinc-400 uppercase">Alpa</div>
                                        <div class="font-black text-sm text-zinc-800 dark:text-zinc-200 mt-0.5">
                                            {{ $bintang->jumlah_alpa }}
                                        </div>
                                    </div>
                                    <div class="p-2 rounded-xl bg-white dark:bg-zinc-900 border border-zinc-200/60 dark:border-zinc-800">
                                        <div class="text-[9px] font-black text-zinc-400 uppercase">Poin</div>
                                        <div class="font-black text-sm text-zinc-800 dark:text-zinc-200 mt-0.5">
                                            {{ $bintang->poin_pelanggaran }}
                                        </div>
                                    </div>
                                </div>
                            </div>
                        @endforeach
                    </div>
                </div>
            @endif
        </div>

        <!-- ========================================================== -->
        <!-- MODE 2: TAMPILAN TABEL LENGKAP (URUT DARI 3 TERATAS)       -->
        <!-- ========================================================== -->
        <div id="bintangViewTable" class="hidden animate-[modalFadeIn_0.2s_ease-out]">
            <div class="m3-glass-card overflow-hidden">
                <!-- Header Tabel & Pencarian -->
                <div
                    class="p-5 border-b border-zinc-200/80 dark:border-zinc-800 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div>
                        <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                            <i class="bi bi-trophy-fill text-amber-500"></i>
                            <span>Daftar Lengkap Peringkat Bintang Madrasah</span>
                        </h3>
                        <p class="text-xs font-medium text-zinc-500 dark:text-zinc-400 mt-0.5">
                            Diurutkan mulai dari 3 teratas berdasarkan rata-rata gabungan, alpa terendah, dan poin
                            pelanggaran terendah.
                        </p>
                    </div>

                    <div class="flex items-center gap-2.5 w-full sm:w-auto print:hidden">
                        <div class="relative flex-1 sm:w-56">
                            <input type="text" id="searchBintangTable" oninput="filterBintangTable()"
                                placeholder="Cari nama, NISM, ruangan..."
                                class="m3-input-glass w-full text-xs !pl-9">
                            <div
                                class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-zinc-400">
                                <i class="bi bi-search text-xs"></i>
                            </div>
                        </div>
                        <span id="countBintangTable"
                            class="px-3 py-2 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 text-xs font-bold shrink-0">
                            {{ $bintangMadrasah->count() }} Data
                        </span>
                    </div>
                </div>

                <!-- Tabel Data -->
                <div class="overflow-x-auto">
                    <table class="w-full text-left border-collapse text-xs">
                        <thead>
                            <tr
                                class="bg-zinc-50/90 dark:bg-zinc-900/90 border-b border-zinc-200/80 dark:border-zinc-800 text-zinc-500 dark:text-zinc-400 uppercase tracking-wider font-extrabold text-[10px]">
                                <th class="py-3.5 px-4 text-center w-28">Peringkat</th>
                                <th class="py-3.5 px-4">Nama Murid</th>
                                <th class="py-3.5 px-4">Level &amp; Ruangan</th>
                                <th class="py-3.5 px-4 text-center">Rata² IMDA 1</th>
                                <th class="py-3.5 px-4 text-center">Rata² Akhir</th>
                                <th class="py-3.5 px-4 text-center">Rata² Gabungan</th>
                                <th class="py-3.5 px-4 text-center">Total Alpa</th>
                                <th class="py-3.5 px-4 text-center">Poin Pelanggaran</th>
                            </tr>
                        </thead>
                        <tbody id="tbodyBintangMadrasah"
                            class="divide-y divide-zinc-100 dark:divide-zinc-800/70 font-medium text-zinc-800 dark:text-zinc-200">
                            @foreach ($bintangMadrasah as $index => $bintang)
                                @php
                                    $rowBg = match ($index) {
                                        0 => 'bg-amber-50/50 dark:bg-amber-950/20',
                                        1 => 'bg-slate-50 dark:bg-slate-900/40',
                                        2 => 'bg-orange-50 dark:bg-orange-950/40',
                                        default => 'hover:bg-zinc-50/60 dark:hover:bg-zinc-800/30',
                                    };
                                    $searchKey = strtolower(
                                        ($bintang->murid->nama_lengkap ?? '') .
                                            ' ' .
                                            ($bintang->murid->nism ?? '') .
                                            ' ' .
                                            ($bintang->ruangan_nama ?? '') .
                                            ' ' .
                                            ($bintang->level_nama ?? ''),
                                    );
                                @endphp
                                <tr class="bintang-table-row transition-colors {{ $rowBg }}"
                                    data-search="{{ $searchKey }}">
                                    <td class="py-3.5 px-4 text-center">
                                        @if ($index === 0)
                                            <span
                                                class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-amber-500 text-white text-[10px] font-black uppercase tracking-wider shadow-2xs">
                                                <i class="bi bi-trophy-fill text-[10px]"></i>
                                                <span>Bintang 1</span>
                                            </span>
                                        @elseif ($index === 1)
                                            <span
                                                class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-slate-500 text-white text-[10px] font-black uppercase tracking-wider shadow-2xs">
                                                <i class="bi bi-trophy-fill text-[10px]"></i>
                                                <span>Bintang 2</span>
                                            </span>
                                        @elseif ($index === 2)
                                            <span
                                                class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-orange-600 text-white text-[10px] font-black uppercase tracking-wider shadow-2xs">
                                                <i class="bi bi-trophy-fill text-[10px]"></i>
                                                <span>Bintang 3</span>
                                            </span>
                                        @else
                                            <span
                                                class="inline-flex items-center justify-center w-8 h-8 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 font-black text-xs">
                                                #{{ $bintang->peringkat }}
                                            </span>
                                        @endif
                                    </td>
                                    <td class="py-3.5 px-4">
                                        <div class="font-black text-zinc-900 dark:text-white text-xs md:text-sm">
                                            {{ $bintang->murid->nama_lengkap }}
                                        </div>
                                        @if ($bintang->murid->nism)
                                            <div class="text-[10px] font-mono text-zinc-500 dark:text-zinc-400 mt-0.5">
                                                NISM: {{ $bintang->murid->nism }}
                                            </div>
                                        @endif
                                    </td>
                                    <td class="py-3.5 px-4">
                                        <div class="font-bold text-zinc-800 dark:text-zinc-200">
                                            {{ $bintang->ruangan_nama }}
                                        </div>
                                        <div class="text-[10px] font-semibold text-zinc-500 dark:text-zinc-400 uppercase">
                                            {{ $bintang->level_nama }}
                                        </div>
                                    </td>
                                    <td class="py-3.5 px-4 text-center font-bold text-zinc-700 dark:text-zinc-300">
                                        {{ number_format($bintang->rata_imda1 ?? 0, 2) }}
                                    </td>
                                    <td class="py-3.5 px-4 text-center">
                                        <div class="font-bold text-zinc-700 dark:text-zinc-300">
                                            {{ number_format($bintang->rata_akhir ?? 0, 2) }}
                                        </div>
                                        <div class="text-[9px] font-bold uppercase text-zinc-400">
                                            {{ $bintang->ujian_akhir_label ?? 'IMDA 2' }}
                                        </div>
                                    </td>
                                    <td class="py-3.5 px-4 text-center">
                                        <span
                                            class="inline-flex items-center px-2.5 py-1 rounded-lg font-black text-sm {{ $index === 0 ? 'bg-amber-500/15 text-amber-700 dark:text-amber-300' : ($index === 1 ? 'bg-zinc-500/10 text-slate-700 dark:text-slate-300' : ($index === 2 ? 'bg-orange-500/15 text-orange-700 dark:text-orange-300' : 'bg-primary/10 text-primary dark:text-primary-dark')) }}">
                                            {{ number_format($bintang->rata_rata, 2) }}
                                        </span>
                                    </td>
                                    <td class="py-3.5 px-4 text-center">
                                        <span
                                            class="font-black {{ $bintang->jumlah_alpa === 0 ? 'text-emerald-600 dark:text-emerald-400' : 'text-zinc-800 dark:text-zinc-200' }}">
                                            {{ $bintang->jumlah_alpa }}
                                        </span>
                                        <span class="text-[10px] text-zinc-400 font-semibold">Hari</span>
                                    </td>
                                    <td class="py-3.5 px-4 text-center">
                                        <span
                                            class="font-black {{ $bintang->poin_pelanggaran === 0 ? 'text-emerald-600 dark:text-emerald-400' : 'text-rose-600 dark:text-rose-400' }}">
                                            {{ $bintang->poin_pelanggaran }}
                                        </span>
                                        <span class="text-[10px] text-zinc-400 font-semibold">Poin</span>
                                    </td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <script>
            (function () {
                const STORAGE_KEY = 'bintang_madrasah_view_mode';

                window.setBintangViewMode = function (mode) {
                    const cardView = document.getElementById('bintangViewCard');
                    const tableView = document.getElementById('bintangViewTable');
                    const btnCard = document.getElementById('btnViewCard');
                    const btnTable = document.getElementById('btnViewTable');
                    if (!cardView || !tableView || !btnCard || !btnTable) return;

                    const isTable = mode === 'table';
                    cardView.classList.toggle('hidden', isTable);
                    tableView.classList.toggle('hidden', !isTable);

                    const activeClasses = ['bg-white', 'dark:bg-zinc-800', 'text-amber-600', 'dark:text-amber-400', 'shadow-sm'];
                    const inactiveClasses = ['text-zinc-500', 'dark:text-zinc-400'];

                    if (isTable) {
                        btnTable.classList.add(...activeClasses);
                        btnTable.classList.remove(...inactiveClasses);
                        btnCard.classList.remove(...activeClasses);
                        btnCard.classList.add(...inactiveClasses);
                    } else {
                        btnCard.classList.add(...activeClasses);
                        btnCard.classList.remove(...inactiveClasses);
                        btnTable.classList.remove(...activeClasses);
                        btnTable.classList.add(...inactiveClasses);
                    }

                    try {
                        localStorage.setItem(STORAGE_KEY, isTable ? 'table' : 'card');
                    } catch (e) {}
                };

                window.filterBintangTable = function () {
                    const input = document.getElementById('searchBintangTable');
                    const badge = document.getElementById('countBintangTable');
                    const rows = document.querySelectorAll('#tbodyBintangMadrasah tr.bintang-table-row');
                    const q = (input ? input.value : '').trim().toLowerCase();
                    let visible = 0;

                    rows.forEach(function (row) {
                        const haystack = row.getAttribute('data-search') || '';
                        const match = !q || haystack.indexOf(q) !== -1;
                        row.classList.toggle('hidden', !match);
                        if (match) visible++;
                    });

                    if (badge) {
                        badge.textContent = visible + ' Data';
                    }
                };

                // Inisialisasi mode tampilan dari URL (?view=table) atau localStorage
                const params = new URLSearchParams(window.location.search);
                const urlView = params.get('view');
                let savedView = 'card';
                try {
                    savedView = localStorage.getItem(STORAGE_KEY) || 'card';
                } catch (e) {}

                window.setBintangViewMode(urlView === 'table' || urlView === 'card' ? urlView : savedView);
            })();
        </script>
    @else
        <!-- STATE KOSONG -->
        <x-empty-state icon="bi-shield-lock" title="Bintang Madrasah Belum Tersedia"
            message="Kandidat Bintang Madrasah belum dapat diakumulasikan. Pastikan agenda ujian IMDA 1 serta ujian akhir semester (IMDA 2 / IMNI) pada tahun pelajaran ini telah selesai dilaksanakan beserta seluruh nilai murid yang telah diinput." />
    @endif

</x-app-layout>
