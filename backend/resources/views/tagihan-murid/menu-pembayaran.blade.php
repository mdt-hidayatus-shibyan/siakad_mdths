<div
    class="flex items-center gap-1.5 p-1.5 h-11 m3-glass-card !rounded-2xl w-full md:w-max overflow-x-auto custom-scrollbar shadow-2xs">

    {{-- TAB 1: REGULER --}}
    @php $isReguler = request()->routeIs('pembayaran-tagihan.index'); @endphp
    <a href="{{ route('pembayaran-tagihan.index', array_filter(['tahun_id' => request('tahun_id')])) }}"
        class="{{ $isReguler ? 'bg-primary/10 dark:bg-primary-dark/20 text-primary dark:text-primary-dark border border-primary/20 shadow-2xs font-black' : 'text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200 hover:bg-zinc-100/50 dark:hover:bg-zinc-800/50 font-bold border border-transparent' }} h-full px-4 md:px-5 rounded-xl text-xs transition-all whitespace-nowrap flex items-center justify-center gap-1.5 flex-1 xl:flex-none shrink-0 outline-none">
        <i class="bi bi-person-bounding-box text-xs"></i>
        Reguler
    </a>

    {{-- TAB 2: LEGER --}}
    @php $isLeger = request()->is('*leger*'); @endphp
    <a href="{{ route('pembayaran-tagihan.leger', array_filter(['tahun_id' => request('tahun_id')])) }}"
        class="{{ $isLeger ? 'bg-amber-500/10 text-amber-600 dark:text-amber-400 border border-amber-500/20 shadow-2xs font-black' : 'text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200 hover:bg-zinc-100/50 dark:hover:bg-zinc-800/50 font-bold border border-transparent' }} h-full px-4 md:px-5 rounded-xl text-xs transition-all whitespace-nowrap flex items-center justify-center gap-1.5 flex-1 xl:flex-none shrink-0 outline-none">
        <i class="bi bi-grid-1x2-fill text-xs"></i>
        Leger
    </a>

    {{-- TAB 3: DONATUR --}}
    @php $isDonatur = request()->is('*donatur*'); @endphp
    <a href="{{ route('pembayaran-tagihan.donatur', array_filter(['tahun_id' => request('tahun_id')])) }}"
        class="{{ $isDonatur ? 'bg-purple-500/10 text-purple-600 dark:text-purple-400 border border-purple-500/20 shadow-2xs font-black' : 'text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200 hover:bg-zinc-100/50 dark:hover:bg-zinc-800/50 font-bold border border-transparent' }} h-full px-4 md:px-5 rounded-xl text-xs transition-all whitespace-nowrap flex items-center justify-center gap-1.5 flex-1 xl:flex-none shrink-0 outline-none">
        <i class="bi bi-heart-fill text-xs"></i>
        Donatur
    </a>

    {{-- TAB 4: DASHBOARD SPP --}}
    @php $isDashboard = request()->routeIs('pembayaran-tagihan.dashboard*'); @endphp
    <a href="{{ route('pembayaran-tagihan.dashboard', array_filter(['tahun_id' => request('tahun_id')])) }}"
        class="{{ $isDashboard ? 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20 shadow-2xs font-black' : 'text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200 hover:bg-zinc-100/50 dark:hover:bg-zinc-800/50 font-bold border border-transparent' }} h-full px-4 md:px-5 rounded-xl text-xs transition-all whitespace-nowrap flex items-center justify-center gap-1.5 flex-1 xl:flex-none shrink-0 outline-none">
        <i class="bi bi-bar-chart-line-fill text-xs"></i>
        Dashboard SPP
    </a>

    {{-- TAB 5: LAPORAN --}}
    @php $isLaporan = request()->is('*laporan*'); @endphp
    <a href="{{ route('pembayaran-tagihan.laporan', array_filter(['tahun_id' => request('tahun_id')])) }}"
        class="{{ $isLaporan ? 'bg-blue-500/10 text-blue-600 dark:text-blue-400 border border-blue-500/20 shadow-2xs font-black' : 'text-zinc-500 dark:text-zinc-400 hover:text-zinc-800 dark:hover:text-zinc-200 hover:bg-zinc-100/50 dark:hover:bg-zinc-800/50 font-bold border border-transparent' }} h-full px-4 md:px-5 rounded-xl text-xs transition-all whitespace-nowrap flex items-center justify-center gap-1.5 flex-1 xl:flex-none shrink-0 outline-none">
        <i class="bi bi-journal-check text-xs"></i>
        Laporan
    </a>
</div>

