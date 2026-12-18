@section('title', 'Dashboard Pembayaran Tagihan SPP')

<x-app-layout>
    <!-- HEADER & TAB MENU -->
    <div
        class="flex flex-col xl:flex-row xl:items-center justify-between gap-3 md:gap-4 mb-5 md:mb-6 relative z-20 print:hidden">

        <!-- Area Tab Menu -->
        <div class="w-full xl:w-auto shrink-0">
            @include('tagihan-murid.menu-pembayaran')
        </div>

        <!-- Filter Tahun Pelajaran, Ruangan & Tombol Cetak -->
        <div class="w-full xl:w-auto flex-1 flex flex-col sm:flex-row items-stretch sm:items-center gap-2 xl:justify-end">
            <form action="{{ route('pembayaran-tagihan.dashboard') }}" method="GET" id="formFilterDashboardSpp"
                class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 m3-glass-card p-1.5 shadow-2xs w-full sm:w-auto">

                @if ($selectedBulanId)
                    <input type="hidden" name="bulan_id" value="{{ $selectedBulanId }}">
                @endif

                <!-- Filter Tahun Pelajaran -->
                <div class="relative w-full sm:w-[195px] h-10">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 z-10">
                        <i class="bi bi-calendar-range text-xs"></i>
                    </div>
                    <select name="tahun_id" onchange="document.getElementById('formFilterDashboardSpp').submit()"
                        class="m3-input-glass w-full !pl-9 !pr-8 text-xs font-bold cursor-pointer appearance-none">
                        @foreach ($daftarTahun as $tahun)
                            <option value="{{ $tahun->id }}"
                                {{ (string) $tahunPelajaranId === (string) $tahun->id ? 'selected' : '' }}>
                                {{ $tahun->nama_hijriyah }} | {{ $tahun->nama_masehi }}
                            </option>
                        @endforeach
                    </select>
                    <div
                        class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400 z-10">
                        <i class="bi bi-chevron-down text-[10px] font-black"></i>
                    </div>
                </div>

                <div class="hidden sm:block w-px h-5 bg-zinc-200 dark:bg-zinc-800 shrink-0"></div>

                <!-- Filter Ruangan -->
                <div class="relative w-full sm:w-[180px] h-10">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 z-10">
                        <i class="bi bi-door-open-fill text-xs"></i>
                    </div>
                    <select name="ruangan_id" onchange="document.getElementById('formFilterDashboardSpp').submit()"
                        class="m3-input-glass w-full !pl-9 !pr-8 text-xs font-bold cursor-pointer appearance-none">
                        <option value="">Semua Ruangan</option>
                        @foreach ($daftarRuangan as $r)
                            <option value="{{ $r->id }}"
                                {{ (string) $selectedRuanganId === (string) $r->id ? 'selected' : '' }}>
                                {{ $r->nama_ruangan }}
                            </option>
                        @endforeach
                    </select>
                    <div
                        class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400 z-10">
                        <i class="bi bi-chevron-down text-[10px] font-black"></i>
                    </div>
                </div>
            </form>

            <!-- Tombol Cetak Rekap A4 -->
            <a href="{{ route('pembayaran-tagihan.dashboard.cetak', array_filter(['tahun_id' => $tahunPelajaranId, 'bulan_id' => $selectedBulanId, 'ruangan_id' => $selectedRuanganId])) }}"
                target="_blank"
                class="h-11 sm:h-[52px] px-4 rounded-2xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-black flex items-center justify-center gap-2 shadow-2xs transition-all active:scale-95 shrink-0">
                <i class="bi bi-printer-fill text-sm"></i>
                <span>Cetak Rekap</span>
            </a>

            <!-- Tombol Cetak Leger Data Murid SPP (A4 Landscape) -->
            <a href="{{ route('pembayaran-tagihan.dashboard.cetak-leger', array_filter(['tahun_id' => $tahunPelajaranId, 'bulan_id' => $selectedBulanId, 'ruangan_id' => $selectedRuanganId])) }}"
                target="_blank"
                class="h-11 sm:h-[52px] px-4 rounded-2xl bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-black flex items-center justify-center gap-2 shadow-2xs transition-all active:scale-95 shrink-0">
                <i class="bi bi-table text-sm"></i>
                <span>Cetak Leger Murid</span>
            </a>
        </div>
    </div>

    <!-- QUICK SELECTOR PIL BULAN HIJRIYAH -->
    @if ($daftarBulan->isNotEmpty())
        <div class="m3-glass-card p-3.5 md:p-4 mb-5 relative z-10 shadow-2xs">
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-2 mb-2.5">
                <span class="text-[10px] font-black uppercase tracking-wider text-zinc-400 flex items-center gap-1.5">
                    <i class="bi bi-calendar2-month-fill text-emerald-500"></i>
                    Filter Tagihan SPP Berdasarkan Bulan Hijriyah
                </span>
                @if ($selectedBulanId || $selectedRuanganId)
                    <a href="{{ route('pembayaran-tagihan.dashboard', ['tahun_id' => $tahunPelajaranId]) }}"
                        class="text-[11px] font-bold text-rose-500 hover:text-rose-600 inline-flex items-center gap-1">
                        <i class="bi bi-x-circle-fill"></i> Reset Filter
                    </a>
                @endif
            </div>

            <div class="flex flex-wrap gap-2">
                <!-- Pill Semua Bulan -->
                <a href="{{ route('pembayaran-tagihan.dashboard', array_filter(['tahun_id' => $tahunPelajaranId, 'ruangan_id' => $selectedRuanganId])) }}"
                    class="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl text-xs font-black transition-all border {{ !$selectedBulanId ? 'bg-zinc-900 dark:bg-white text-white dark:text-zinc-900 border-zinc-900 dark:border-white shadow-2xs' : 'bg-white/60 dark:bg-zinc-900/60 text-zinc-600 dark:text-zinc-300 border-zinc-200/80 dark:border-zinc-800 hover:border-emerald-500/40' }}">
                    <i class="bi bi-grid-fill text-[11px]"></i>
                    <span>Semua Bulan ({{ $daftarBulan->count() }})</span>
                </a>

                @foreach ($rekapPerBulan as $rb)
                    @php $isActiveBulan = (string) $selectedBulanId === (string) $rb->bulan_id; @endphp
                    <a href="{{ route('pembayaran-tagihan.dashboard', array_filter(['tahun_id' => $tahunPelajaranId, 'bulan_id' => $rb->bulan_id, 'ruangan_id' => $selectedRuanganId])) }}"
                        class="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl text-xs font-black transition-all border {{ $isActiveBulan ? 'bg-emerald-600 text-white border-emerald-600 shadow-2xs' : 'bg-white/60 dark:bg-zinc-900/60 text-zinc-700 dark:text-zinc-200 border-zinc-200/80 dark:border-zinc-800 hover:border-emerald-500/40' }}">
                        <span>{{ $rb->nama_bulan }}</span>
                        <span
                            class="px-1.5 py-0.5 rounded-md text-[10px] font-black {{ $isActiveBulan ? 'bg-white/20 text-white' : 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400' }}">
                            {{ $rb->persen_lunas }}%
                        </span>
                    </a>
                @endforeach
            </div>
        </div>
    @endif

    @if ($summary->total_count === 0 && $rekapPerBulan->sum('total_count') === 0)
        <x-empty-state icon="bi-cash-coin" title="Belum Ada Tagihan SPP Terbit"
            message="Belum ada tagihan SPP / Syahriyah yang diterbitkan untuk tahun pelajaran ini. Silakan terbitkan tagihan SPP terlebih dahulu di menu Tagihan Murid." />
    @else
        <!-- 4 KARTU KPI RINGKASAN SPP -->
        <div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3.5 md:gap-4 mb-6 relative z-10">
            <!-- KPI 1: Total Target SPP -->
            <div
                class="m3-glass-card p-5 rounded-3xl border border-zinc-200/80 dark:border-zinc-800 shadow-2xs flex flex-col justify-between">
                <div class="flex items-center justify-between mb-2">
                    <span class="text-[10px] font-black uppercase tracking-wider text-zinc-400">
                        Total Target SPP
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-sky-500/10 text-sky-600 dark:text-sky-400 flex items-center justify-center">
                        <i class="bi bi-receipt-cutoff text-sm"></i>
                    </div>
                </div>
                <div>
                    <h3 class="text-xl md:text-2xl font-black text-zinc-900 dark:text-white tracking-tight">
                        Rp {{ number_format($summary->target_nominal, 0, ',', '.') }}
                    </h3>
                    <p class="text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mt-1">
                        {{ number_format($summary->total_count) }} Tagihan SPP
                        @if ($bulanTerpilih)
                            &bull; Bulan <span class="text-emerald-600 dark:text-emerald-400 font-black">{{ $bulanTerpilih->nama_bulan }}</span>
                        @endif
                    </p>
                </div>
            </div>

            <!-- KPI 2: Total Terbayar (Lunas) -->
            <div
                class="bg-gradient-to-br from-emerald-600 to-teal-700 dark:from-emerald-700 dark:to-teal-900 p-5 rounded-3xl shadow-2xs text-white relative overflow-hidden flex flex-col justify-between">
                <div class="flex items-center justify-between mb-2 relative z-10">
                    <span class="text-[10px] font-black uppercase tracking-wider text-emerald-100">
                        SPP Terbayar (Lunas)
                    </span>
                    <div class="w-8 h-8 rounded-xl bg-white/15 flex items-center justify-center">
                        <i class="bi bi-check-circle-fill text-sm"></i>
                    </div>
                </div>
                <div class="relative z-10">
                    <h3 class="text-xl md:text-2xl font-black tracking-tight">
                        Rp {{ number_format($summary->terbayar_nominal, 0, ',', '.') }}
                    </h3>
                    <div class="flex items-center justify-between text-[11px] font-bold text-emerald-100 mt-1.5">
                        <span>{{ number_format($summary->lunas_count) }} Lunas</span>
                        <span>{{ $summary->persen_nominal }}% Nominal</span>
                    </div>
                    <div class="w-full h-1.5 rounded-full bg-white/20 mt-1.5 overflow-hidden">
                        <div class="h-full rounded-full bg-white transition-all duration-500"
                            style="width: {{ min(100, $summary->persen_nominal) }}%"></div>
                    </div>
                </div>
            </div>

            <!-- KPI 3: Sisa Tunggakan SPP -->
            <div
                class="m3-glass-card p-5 rounded-3xl border border-rose-500/20 bg-rose-500/5 dark:bg-rose-500/10 shadow-2xs flex flex-col justify-between">
                <div class="flex items-center justify-between mb-2">
                    <span class="text-[10px] font-black uppercase tracking-wider text-rose-600 dark:text-rose-400">
                        Sisa Tunggakan SPP
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-rose-500/15 text-rose-600 dark:text-rose-400 flex items-center justify-center">
                        <i class="bi bi-exclamation-triangle-fill text-sm"></i>
                    </div>
                </div>
                <div>
                    <h3 class="text-xl md:text-2xl font-black text-rose-600 dark:text-rose-400 tracking-tight">
                        Rp {{ number_format($summary->tunggakan_nominal, 0, ',', '.') }}
                    </h3>
                    <p class="text-[11px] font-bold text-rose-600/80 dark:text-rose-300/80 mt-1">
                        {{ number_format($summary->belum_lunas_count) }} Tagihan Belum Lunas
                    </p>
                </div>
            </div>

            <!-- KPI 4: Capaian Pelunasan & Donatur -->
            <div
                class="m3-glass-card p-5 rounded-3xl border border-zinc-200/80 dark:border-zinc-800 shadow-2xs flex flex-col justify-between">
                <div class="flex items-center justify-between mb-2">
                    <span class="text-[10px] font-black uppercase tracking-wider text-zinc-400">
                        Capaian Pelunasan SPP
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center">
                        <i class="bi bi-pie-chart-fill text-sm"></i>
                    </div>
                </div>
                <div>
                    <h3 class="text-xl md:text-2xl font-black text-zinc-900 dark:text-white tracking-tight">
                        {{ $summary->persen_lunas }}%
                        <span class="text-xs font-bold text-zinc-400">({{ $summary->lunas_count }}/{{ $summary->total_count }})</span>
                    </h3>
                    @if ($summary->donatur_count > 0)
                        <p class="text-[11px] font-bold text-purple-600 dark:text-purple-400 mt-1">
                            Donatur: {{ $summary->donatur_count }} (Rp {{ number_format($summary->donatur_nominal, 0, ',', '.') }})
                        </p>
                    @else
                        <p class="text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mt-1">
                            {{ $ruanganTerpilih ? 'Ruangan: ' . $ruanganTerpilih->nama_ruangan : 'Seluruh Ruangan Akses' }}
                        </p>
                    @endif
                </div>
            </div>
        </div>

        <!-- TABEL 1: REKAPITULASI PEMBAYARAN SPP PER BULAN HIJRIYAH -->
        <div
            class="m3-glass-card rounded-3xl border border-zinc-200/80 dark:border-zinc-800 overflow-hidden mb-6 relative z-10 shadow-2xs">
            <div
                class="px-5 py-4 border-b border-zinc-200/80 dark:border-zinc-800 flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                <div>
                    <h3
                        class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-calendar2-month-fill text-emerald-500"></i>
                        <span>Rekapitulasi Pembayaran SPP Per Bulan Hijriyah</span>
                    </h3>
                    <p class="text-xs text-zinc-400 mt-0.5">
                        Realisasi pemasukan dan sisa tunggakan khusus tagihan SPP / Syahriyah pada tahun pelajaran
                        {{ $tahunPelajaran->nama_hijriyah ?? '' }} H / {{ $tahunPelajaran->nama_masehi ?? '' }} M.
                    </p>
                </div>
                <span
                    class="px-3 py-1 rounded-xl text-xs font-black bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 self-start sm:self-auto">
                    {{ $rekapPerBulan->count() }} Bulan Hijriyah
                </span>
            </div>

            <div class="overflow-x-auto custom-scrollbar">
                <table class="w-full text-left border-collapse text-xs min-w-[980px]">
                    <thead class="bg-zinc-50/90 dark:bg-zinc-900/80 border-b border-zinc-200/80 dark:border-zinc-800">
                        <tr class="text-[10px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                            <th class="py-3 px-4 w-12 text-center">No</th>
                            <th class="py-3 px-4 min-w-[160px]">Bulan Hijriyah</th>
                            <th class="py-3 px-3 text-center w-20">Tagihan</th>
                            <th class="py-3 px-3 text-center w-20">Lunas</th>
                            <th class="py-3 px-3 text-center w-24">Donatur</th>
                            <th class="py-3 px-3 text-center w-24">Belum</th>
                            <th class="py-3 px-4 text-right w-36">Target (Rp)</th>
                            <th class="py-3 px-4 text-right w-36">Terbayar (Rp)</th>
                            <th class="py-3 px-4 text-right w-36">Sisa (Rp)</th>
                            <th class="py-3 px-4 w-36">Progres</th>
                            <th class="py-3 px-4 text-right w-36">Aksi</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60">
                        @foreach ($rekapPerBulan as $rb)
                            @php $isSelectedRow = (string) $selectedBulanId === (string) $rb->bulan_id; @endphp
                            <tr
                                class="transition-colors {{ $isSelectedRow ? 'bg-emerald-50/60 dark:bg-emerald-950/25' : 'hover:bg-zinc-50/60 dark:hover:bg-zinc-800/30' }}">
                                <td class="py-3.5 px-4 text-center font-mono text-zinc-400">
                                    {{ $rb->urutan ?? $loop->iteration }}
                                </td>
                                <td class="py-3.5 px-4">
                                    <span
                                        class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-xl font-black text-xs border {{ $isSelectedRow ? 'bg-emerald-600 text-white border-emerald-600' : 'bg-emerald-500/10 text-emerald-700 dark:text-emerald-400 border-emerald-500/20' }}">
                                        <i class="bi bi-moon-stars-fill text-[10px]"></i>
                                        {{ $rb->nama_bulan }}
                                    </span>
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono font-bold text-zinc-700 dark:text-zinc-300">
                                    {{ number_format($rb->total_count) }}
                                </td>
                                <td class="py-3.5 px-3 text-center">
                                    <span
                                        class="px-2 py-0.5 rounded-lg bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 font-mono font-black">
                                        {{ number_format($rb->lunas_count) }}
                                    </span>
                                </td>
                                <td class="py-3.5 px-3 text-center">
                                    <span
                                        class="px-2 py-0.5 rounded-lg {{ $rb->donatur_count > 0 ? 'bg-purple-500/10 text-purple-600 dark:text-purple-400' : 'bg-zinc-100 dark:bg-zinc-800 text-zinc-400' }} font-mono font-black">
                                        {{ number_format($rb->donatur_count) }}
                                    </span>
                                </td>
                                <td class="py-3.5 px-3 text-center">
                                    <span
                                        class="px-2 py-0.5 rounded-lg {{ $rb->belum_lunas_count > 0 ? 'bg-rose-500/10 text-rose-600 dark:text-rose-400' : 'bg-zinc-100 dark:bg-zinc-800 text-zinc-400' }} font-mono font-black">
                                        {{ number_format($rb->belum_lunas_count) }}
                                    </span>
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono font-bold text-zinc-700 dark:text-zinc-300">
                                    {{ number_format($rb->target_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($rb->terbayar_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono font-bold {{ $rb->tunggakan_nominal > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-zinc-400' }}">
                                    {{ number_format($rb->tunggakan_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4">
                                    <div class="flex items-center justify-between text-[10px] font-black mb-1">
                                        <span class="text-zinc-500">{{ $rb->persen_lunas }}%</span>
                                    </div>
                                    <div class="w-full h-2 rounded-full bg-zinc-200/80 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full transition-all duration-500 {{ $rb->persen_lunas >= 80 ? 'bg-emerald-500' : ($rb->persen_lunas >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $rb->persen_lunas) }}%"></div>
                                    </div>
                                </td>
                                <td class="py-3.5 px-4 text-right">
                                    <div class="inline-flex items-center gap-1.5">
                                        <a href="{{ route('pembayaran-tagihan.dashboard', array_filter(['tahun_id' => $tahunPelajaranId, 'bulan_id' => $rb->bulan_id, 'ruangan_id' => $selectedRuanganId])) }}"
                                            class="px-2.5 py-1.5 rounded-xl text-[10px] font-black uppercase tracking-wider transition-all {{ $isSelectedRow ? 'bg-emerald-600 text-white' : 'bg-zinc-100 dark:bg-zinc-800 hover:bg-emerald-600 hover:text-white text-zinc-700 dark:text-zinc-300' }}"
                                            title="Fokuskan Bulan {{ $rb->nama_bulan }}">
                                            Rincian
                                        </a>
                                        @if ($rb->donatur_count > 0)
                                            <a href="{{ route('pembayaran-tagihan.donatur', ['tahun_id' => $tahunPelajaranId, 'bulan' => $rb->bulan_id]) }}"
                                                class="px-2.5 py-1.5 rounded-xl bg-purple-500/10 hover:bg-purple-600 text-purple-600 hover:text-white border border-purple-500/20 text-[10px] font-black uppercase tracking-wider transition-all"
                                                title="Kelola Donatur Bulan {{ $rb->nama_bulan }}">
                                                Donatur
                                            </a>
                                        @endif
                                    </div>
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                    @if ($rekapPerBulan->isNotEmpty())
                        @php
                            $totBulanCount = $rekapPerBulan->sum('total_count');
                            $totBulanLunas = $rekapPerBulan->sum('lunas_count');
                            $totBulanDonatur = $rekapPerBulan->sum('donatur_count');
                            $totBulanBelum = $rekapPerBulan->sum('belum_lunas_count');
                            $totBulanTarget = $rekapPerBulan->sum('target_nominal');
                            $totBulanTerbayar = $rekapPerBulan->sum('terbayar_nominal');
                            $totBulanTunggakan = $rekapPerBulan->sum('tunggakan_nominal');
                            $totBulanPersen = $totBulanCount > 0 ? round(($totBulanLunas / $totBulanCount) * 100, 1) : 0;
                        @endphp
                        <tfoot class="bg-zinc-100/90 dark:bg-zinc-900/90 border-t-2 border-zinc-200 dark:border-zinc-700 font-black">
                            <tr>
                                <td colspan="2" class="py-3.5 px-4 text-right uppercase tracking-wider text-[11px] text-zinc-700 dark:text-zinc-200">
                                    Total Keseluruhan ({{ $rekapPerBulan->count() }} Bulan)
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-zinc-900 dark:text-white">
                                    {{ number_format($totBulanCount) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totBulanLunas) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-purple-600 dark:text-purple-400">
                                    {{ number_format($totBulanDonatur) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totBulanBelum) }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-zinc-900 dark:text-white">
                                    {{ number_format($totBulanTarget, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totBulanTerbayar, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totBulanTunggakan, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4">
                                    <div class="text-[10px] font-black text-zinc-700 dark:text-zinc-200 mb-1">{{ $totBulanPersen }}%</div>
                                    <div class="w-full h-2 rounded-full bg-zinc-200 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full {{ $totBulanPersen >= 80 ? 'bg-emerald-500' : ($totBulanPersen >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $totBulanPersen) }}%"></div>
                                    </div>
                                </td>
                                <td class="py-3.5 px-4"></td>
                            </tr>
                        </tfoot>
                    @endif
                </table>
            </div>
        </div>

        <!-- TABEL 2: BREAKDOWN PER RUANGAN & PER LEVEL (ALPINE TAB) -->
        <div x-data="{ tab: 'ruangan' }"
            class="m3-glass-card rounded-3xl border border-zinc-200/80 dark:border-zinc-800 overflow-hidden relative z-10 shadow-2xs">
            <div
                class="px-5 py-4 border-b border-zinc-200/80 dark:border-zinc-800 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div>
                    <h3
                        class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-diagram-3-fill text-sky-500"></i>
                        <span>
                            Detail Sebaran Pembayaran SPP
                            @if ($bulanTerpilih)
                                — Bulan <span class="text-emerald-600 dark:text-emerald-400">{{ $bulanTerpilih->nama_bulan }}</span>
                            @else
                                — Semua Bulan
                            @endif
                        </span>
                    </h3>
                    <p class="text-xs text-zinc-400 mt-0.5">
                        Pantau progres pelunasan SPP per ruangan maupun agregasi per level kelas.
                    </p>
                </div>

                <!-- Switcher Tab Per Ruangan / Per Level -->
                <div
                    class="inline-flex p-1 rounded-xl bg-zinc-100/80 dark:bg-zinc-800/80 border border-zinc-200/60 dark:border-zinc-700/60 self-start sm:self-auto">
                    <button type="button" @click="tab = 'ruangan'"
                        :class="tab === 'ruangan' ? 'bg-white dark:bg-zinc-900 text-zinc-900 dark:text-white shadow-2xs' : 'text-zinc-500 hover:text-zinc-800 dark:hover:text-zinc-200'"
                        class="px-3.5 py-1.5 rounded-lg text-xs font-black transition-all cursor-pointer flex items-center gap-1.5">
                        <i class="bi bi-door-open-fill"></i>
                        <span>Per Ruangan ({{ $rekapPerRuangan->count() }})</span>
                    </button>
                    <button type="button" @click="tab = 'level'"
                        :class="tab === 'level' ? 'bg-white dark:bg-zinc-900 text-zinc-900 dark:text-white shadow-2xs' : 'text-zinc-500 hover:text-zinc-800 dark:hover:text-zinc-200'"
                        class="px-3.5 py-1.5 rounded-lg text-xs font-black transition-all cursor-pointer flex items-center gap-1.5">
                        <i class="bi bi-layers-fill"></i>
                        <span>Per Level ({{ $rekapPerLevel->count() }})</span>
                    </button>
                </div>
            </div>

            <!-- TAB CONTENT 1: PER RUANGAN -->
            <div x-show="tab === 'ruangan'" class="overflow-x-auto custom-scrollbar">
                <table class="w-full text-left border-collapse text-xs min-w-[960px]">
                    <thead class="bg-zinc-50/90 dark:bg-zinc-900/80 border-b border-zinc-200/80 dark:border-zinc-800">
                        <tr class="text-[10px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                            <th class="py-3 px-4 w-12 text-center">No</th>
                            <th class="py-3 px-4">Ruangan &amp; Wali</th>
                            <th class="py-3 px-3 w-28">Level</th>
                            <th class="py-3 px-3 text-center w-20">Tagihan</th>
                            <th class="py-3 px-3 text-center w-20">Lunas</th>
                            <th class="py-3 px-3 text-center w-20">Donatur</th>
                            <th class="py-3 px-3 text-center w-20">Belum</th>
                            <th class="py-3 px-4 text-right w-36">Terbayar (Rp)</th>
                            <th class="py-3 px-4 text-right w-36">Tunggakan (Rp)</th>
                            <th class="py-3 px-4 w-32">Progres</th>
                            <th class="py-3 px-4 text-right w-40">Aksi</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60">
                        @forelse ($rekapPerRuangan as $row)
                            <tr class="hover:bg-zinc-50/60 dark:hover:bg-zinc-800/30 transition-colors">
                                <td class="py-3 px-4 text-center font-mono text-zinc-400">{{ $loop->iteration }}</td>
                                <td class="py-3 px-4">
                                    <div class="font-black text-zinc-900 dark:text-white">{{ $row->nama_ruangan }}</div>
                                    <div class="text-[10px] font-semibold text-zinc-400">{{ $row->wali_ruangan }}</div>
                                </td>
                                <td class="py-3 px-3">
                                    <span
                                        class="px-2 py-0.5 rounded-lg bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 text-[10px] font-bold">
                                        {{ $row->nama_level }}
                                    </span>
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-bold text-zinc-700 dark:text-zinc-300">
                                    {{ $row->total_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ $row->lunas_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black {{ $row->donatur_count > 0 ? 'text-purple-600 dark:text-purple-400' : 'text-zinc-400' }}">
                                    {{ $row->donatur_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black {{ $row->belum_lunas_count > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-zinc-400' }}">
                                    {{ $row->belum_lunas_count }}
                                </td>
                                <td class="py-3 px-4 text-right font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($row->terbayar_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-4 text-right font-mono font-bold {{ $row->tunggakan_nominal > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-zinc-400' }}">
                                    {{ number_format($row->tunggakan_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-4">
                                    <div class="text-[10px] font-black text-zinc-500 mb-1">{{ $row->persen_lunas }}%</div>
                                    <div class="w-full h-1.5 rounded-full bg-zinc-200/80 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full {{ $row->persen_lunas >= 80 ? 'bg-emerald-500' : ($row->persen_lunas >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $row->persen_lunas) }}%"></div>
                                    </div>
                                </td>
                                <td class="py-3 px-4 text-right">
                                    <div class="inline-flex items-center justify-end gap-1.5">
                                        <a href="{{ route('pembayaran-tagihan.dashboard.cetak-leger', array_filter(['tahun_id' => $tahunPelajaranId, 'bulan_id' => $selectedBulanId, 'ruangan_id' => $row->ruangan_id])) }}"
                                            target="_blank"
                                            class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-xl bg-indigo-500/10 hover:bg-indigo-600 text-indigo-600 hover:text-white border border-indigo-500/20 text-[10px] font-black uppercase tracking-wider transition-all"
                                            title="Cetak Data Murid Leger Pembayaran SPP Ruangan Ini">
                                            <i class="bi bi-printer-fill"></i> Cetak
                                        </a>
                                        <a href="{{ route('pembayaran-tagihan.leger', array_filter(['tahun_id' => $tahunPelajaranId, 'ruangan_id' => $row->ruangan_id, 'pengaturan_tagihan_id' => $row->pengaturan_tagihan_id])) }}"
                                            class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-xl bg-amber-500/10 hover:bg-amber-600 text-amber-600 hover:text-white border border-amber-500/20 text-[10px] font-black uppercase tracking-wider transition-all"
                                            title="Buka Kasir Leger SPP Ruangan Ini">
                                            <i class="bi bi-wallet2"></i> Leger
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="11" class="py-10 text-center text-zinc-400 italic">
                                    Belum ada tagihan SPP terbit untuk filter yang dipilih.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                    @if ($rekapPerRuangan->isNotEmpty())
                        @php
                            $totRuanganCount = $rekapPerRuangan->sum('total_count');
                            $totRuanganLunas = $rekapPerRuangan->sum('lunas_count');
                            $totRuanganDonatur = $rekapPerRuangan->sum('donatur_count');
                            $totRuanganBelum = $rekapPerRuangan->sum('belum_lunas_count');
                            $totRuanganTerbayar = $rekapPerRuangan->sum('terbayar_nominal');
                            $totRuanganTunggakan = $rekapPerRuangan->sum('tunggakan_nominal');
                            $totRuanganPersen = $totRuanganCount > 0 ? round(($totRuanganLunas / $totRuanganCount) * 100, 1) : 0;
                        @endphp
                        <tfoot class="bg-zinc-100/90 dark:bg-zinc-900/90 border-t-2 border-zinc-200 dark:border-zinc-700 font-black">
                            <tr>
                                <td colspan="3" class="py-3.5 px-4 text-right uppercase tracking-wider text-[11px] text-zinc-700 dark:text-zinc-200">
                                    Total ({{ $rekapPerRuangan->count() }} Ruangan)
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-zinc-900 dark:text-white">
                                    {{ number_format($totRuanganCount) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totRuanganLunas) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-purple-600 dark:text-purple-400">
                                    {{ number_format($totRuanganDonatur) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totRuanganBelum) }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totRuanganTerbayar, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totRuanganTunggakan, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4">
                                    <div class="text-[10px] font-black text-zinc-700 dark:text-zinc-200 mb-1">{{ $totRuanganPersen }}%</div>
                                    <div class="w-full h-1.5 rounded-full bg-zinc-200 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full {{ $totRuanganPersen >= 80 ? 'bg-emerald-500' : ($totRuanganPersen >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $totRuanganPersen) }}%"></div>
                                    </div>
                                </td>
                                <td class="py-3.5 px-4"></td>
                            </tr>
                        </tfoot>
                    @endif
                </table>
            </div>

            <!-- TAB CONTENT 2: PER LEVEL -->
            <div x-show="tab === 'level'" x-cloak class="overflow-x-auto custom-scrollbar">
                <table class="w-full text-left border-collapse text-xs min-w-[900px]">
                    <thead class="bg-zinc-50/90 dark:bg-zinc-900/80 border-b border-zinc-200/80 dark:border-zinc-800">
                        <tr class="text-[10px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                            <th class="py-3 px-4 w-12 text-center">No</th>
                            <th class="py-3 px-4">Level / Kelas</th>
                            <th class="py-3 px-3">Tingkat</th>
                            <th class="py-3 px-3 text-center w-24">Jml Ruang</th>
                            <th class="py-3 px-3 text-center w-20">Tagihan</th>
                            <th class="py-3 px-3 text-center w-20">Lunas</th>
                            <th class="py-3 px-3 text-center w-20">Donatur</th>
                            <th class="py-3 px-3 text-center w-20">Belum</th>
                            <th class="py-3 px-4 text-right w-36">Terbayar (Rp)</th>
                            <th class="py-3 px-4 text-right w-36">Tunggakan (Rp)</th>
                            <th class="py-3 px-4 w-32">Progres</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60">
                        @forelse ($rekapPerLevel as $lv)
                            <tr class="hover:bg-zinc-50/60 dark:hover:bg-zinc-800/30 transition-colors">
                                <td class="py-3 px-4 text-center font-mono text-zinc-400">{{ $loop->iteration }}</td>
                                <td class="py-3 px-4 font-black text-zinc-900 dark:text-white">{{ $lv->nama_level }}</td>
                                <td class="py-3 px-3 text-zinc-500 font-semibold">{{ $lv->nama_tingkat }}</td>
                                <td class="py-3 px-3 text-center font-mono font-bold text-zinc-600 dark:text-zinc-300">
                                    {{ $lv->jumlah_ruangan }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-bold text-zinc-700 dark:text-zinc-300">
                                    {{ $lv->total_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ $lv->lunas_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black {{ $lv->donatur_count > 0 ? 'text-purple-600 dark:text-purple-400' : 'text-zinc-400' }}">
                                    {{ $lv->donatur_count }}
                                </td>
                                <td class="py-3 px-3 text-center font-mono font-black {{ $lv->belum_lunas_count > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-zinc-400' }}">
                                    {{ $lv->belum_lunas_count }}
                                </td>
                                <td class="py-3 px-4 text-right font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($lv->terbayar_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-4 text-right font-mono font-bold {{ $lv->tunggakan_nominal > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-zinc-400' }}">
                                    {{ number_format($lv->tunggakan_nominal, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-4">
                                    <div class="text-[10px] font-black text-zinc-500 mb-1">{{ $lv->persen_lunas }}%</div>
                                    <div class="w-full h-1.5 rounded-full bg-zinc-200/80 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full {{ $lv->persen_lunas >= 80 ? 'bg-emerald-500' : ($lv->persen_lunas >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $lv->persen_lunas) }}%"></div>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="11" class="py-10 text-center text-zinc-400 italic">
                                    Belum ada tagihan SPP terbit untuk filter yang dipilih.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                    @if ($rekapPerLevel->isNotEmpty())
                        @php
                            $totLevelRuang = $rekapPerLevel->sum('jumlah_ruangan');
                            $totLevelCount = $rekapPerLevel->sum('total_count');
                            $totLevelLunas = $rekapPerLevel->sum('lunas_count');
                            $totLevelDonatur = $rekapPerLevel->sum('donatur_count');
                            $totLevelBelum = $rekapPerLevel->sum('belum_lunas_count');
                            $totLevelTerbayar = $rekapPerLevel->sum('terbayar_nominal');
                            $totLevelTunggakan = $rekapPerLevel->sum('tunggakan_nominal');
                            $totLevelPersen = $totLevelCount > 0 ? round(($totLevelLunas / $totLevelCount) * 100, 1) : 0;
                        @endphp
                        <tfoot class="bg-zinc-100/90 dark:bg-zinc-900/90 border-t-2 border-zinc-200 dark:border-zinc-700 font-black">
                            <tr>
                                <td colspan="3" class="py-3.5 px-4 text-right uppercase tracking-wider text-[11px] text-zinc-700 dark:text-zinc-200">
                                    Total ({{ $rekapPerLevel->count() }} Level)
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-zinc-900 dark:text-white">
                                    {{ number_format($totLevelRuang) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-zinc-900 dark:text-white">
                                    {{ number_format($totLevelCount) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totLevelLunas) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-purple-600 dark:text-purple-400">
                                    {{ number_format($totLevelDonatur) }}
                                </td>
                                <td class="py-3.5 px-3 text-center font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totLevelBelum) }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-emerald-600 dark:text-emerald-400">
                                    {{ number_format($totLevelTerbayar, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4 text-right font-mono text-rose-600 dark:text-rose-400">
                                    {{ number_format($totLevelTunggakan, 0, ',', '.') }}
                                </td>
                                <td class="py-3.5 px-4">
                                    <div class="text-[10px] font-black text-zinc-700 dark:text-zinc-200 mb-1">{{ $totLevelPersen }}%</div>
                                    <div class="w-full h-1.5 rounded-full bg-zinc-200 dark:bg-zinc-800 overflow-hidden">
                                        <div class="h-full rounded-full {{ $totLevelPersen >= 80 ? 'bg-emerald-500' : ($totLevelPersen >= 40 ? 'bg-amber-500' : 'bg-rose-500') }}"
                                            style="width: {{ min(100, $totLevelPersen) }}%"></div>
                                    </div>
                                </td>
                            </tr>
                        </tfoot>
                    @endif
                </table>
            </div>
        </div>
    @endif
</x-app-layout>
