@section('title', 'Dashboard Kepanitiaan Ikhtibar')

<x-app-layout>
    @php
        $persenMasukKk = $targetPenerimaanKk > 0 ? min(100, round(($totalPenerimaanKk / $targetPenerimaanKk) * 100, 1)) : 0;
        $persenCairPagu = $totalPaguAnggaran > 0 ? min(100, round(($totalDanaTersalurkan / $totalPaguAnggaran) * 100, 1)) : 0;
        $persenSerapSpj = $totalDanaTersalurkan > 0 ? min(100, round(($totalRealisasiSpj / $totalDanaTersalurkan) * 100, 1)) : 0;

        $totalLewatBph = (float) ($rekapBphInfo['total_lewat_bph'] ?? 0);
        $trxLewatBph = (int) ($rekapBphInfo['transaksi_lewat_bph'] ?? 0);
        $totalSisaDiBph = (float) ($rekapBphInfo['total_sisa_di_bph'] ?? 0);
        $totalSisaDiAdmin = (float) ($rekapBphInfo['total_sisa_di_admin'] ?? 0);
        $totalDistribusiSemua = (float) ($rekapBphInfo['total_distribusi_semua'] ?? $totalDanaTersalurkan);
        $totalTarikKasSemua = (float) ($rekapBphInfo['total_tarik_kas_semua'] ?? $totalDanaDitarik);

        // Dataset Pie 2: Penerimaan per Petugas BPH & Admin
        $bphChartItems = $rekapPenerimaanBph
            ->filter(fn($item) => (float) ($item['nominal_sah'] ?? $item['total_nominal'] ?? 0) > 0)
            ->values();

        // Dataset Pie 3b: Proporsi SPJ per Divisi (dan Pagu jika SPJ masih 0)
        $divisiSpjItems = $divisis
            ->map(fn($d) => [
                'nama' => $d->nama_divisi,
                'spj'  => (float) $d->total_realisasi_spj,
                'pagu' => (float) $d->nominal_pagu,
            ])
            ->filter(fn($item) => $item['spj'] > 0)
            ->sortByDesc('spj')
            ->values();

        $divisiPaguItems = $divisis
            ->map(fn($d) => [
                'nama' => $d->nama_divisi,
                'pagu' => (float) $d->nominal_pagu,
            ])
            ->filter(fn($item) => $item['pagu'] > 0)
            ->sortByDesc('pagu')
            ->values();

        $chartPalette = ['#146c2e', '#0ea5e9', '#f59e0b', '#8b5cf6', '#f43f5e', '#14b8a6', '#6366f1', '#ec4899'];
    @endphp

    <!-- 1. HEADER & AKSI CEPAT -->
    <div class="mb-6 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4 relative z-10">
        <div>
            <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight">
                {{ $kegiatan->judul_lengkap }}
            </h2>
            <p class="text-[13px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                {{ $kegiatan->tema_kegiatan ?: 'Pusat Kendali Keuangan, Distribusi Pagu & Realisasi SPJ Kepanitiaan' }}
            </p>
        </div>

        <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 w-full lg:w-auto">
            <!-- Filter Tahun Pelajaran -->
            <form action="{{ route('dashboard-ikhtibar.index') }}" method="GET" class="w-full sm:w-auto">
                <div class="relative w-full sm:w-56">
                    <select name="tahun_pelajaran_id" onchange="this.form.submit()"
                        class="m3-input-glass w-full appearance-none cursor-pointer !pr-9 text-xs font-bold">
                        @foreach ($tahunPelajarans as $tp)
                            <option value="{{ $tp->id }}"
                                class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                {{ $selectedTahunId == $tp->id ? 'selected' : '' }}>
                                {{ $tp->nama_hijriyah }} H | {{ $tp->nama_masehi }} M
                                {{ $tp->is_active ? '(Aktif)' : '' }}
                            </option>
                        @endforeach
                    </select>
                    <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>
            </form>

            <!-- Pintasan Utama -->
            <div class="flex items-center gap-2">
                <a href="{{ route('tagihan-ikhtibar.kasir', ['tahun_id' => $selectedTahunId]) }}"
                    class="m3-btn-secondary text-xs !px-3 shrink-0">
                    <i class="bi bi-cash-register text-sm"></i>
                    <span>Kasir</span>
                </a>
                <a href="{{ route('pagu-divisi-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                    class="m3-btn-secondary text-xs !px-3 shrink-0">
                    <i class="bi bi-sliders text-sm"></i>
                    <span>Pagu</span>
                </a>
                <a href="{{ route('spj-ikhtibar.cetak-lpj', $kegiatan->id) }}" target="_blank"
                    class="m3-btn-primary text-xs !px-3 shrink-0">
                    <i class="bi bi-printer-fill text-sm"></i>
                    <span>Cetak LPJ</span>
                </a>
            </div>
        </div>
    </div>

    <!-- BANNER PERINGATAN: POTONG TABUNGAN PENDING -->
    @if (!empty($totalPendingTabunganNominal) && $totalPendingTabunganNominal > 0)
        <div
            class="mb-5 p-4 rounded-2xl bg-amber-500/10 dark:bg-amber-500/15 border border-amber-500/30 flex flex-col md:flex-row items-start md:items-center justify-between gap-3 text-xs relative z-10">
            <div class="flex items-center gap-3 min-w-0">
                <div
                    class="w-9 h-9 rounded-xl bg-amber-500/20 text-amber-600 dark:text-amber-400 flex items-center justify-center text-lg shrink-0">
                    <i class="bi bi-clock-history"></i>
                </div>
                <div>
                    <h5 class="font-black text-amber-900 dark:text-amber-200">
                        {{ $totalPendingTabunganCount }} Transaksi Potong Tabungan (Rp
                        {{ number_format($totalPendingTabunganNominal, 0, ',', '.') }}) Belum Dikonfirmasi Admin
                    </h5>
                    <p class="text-[11px] text-zinc-600 dark:text-zinc-400 mt-0.5">
                        Transaksi tabungan yang belum terverifikasi belum dihitung ke Kas Masuk Sah sampai dikonfirmasi
                        oleh Admin Tabungan.
                    </p>
                </div>
            </div>
            <a href="{{ route('tagihan-ikhtibar.kasir', ['tahun_id' => $selectedTahunId]) }}"
                class="px-3.5 py-2 rounded-xl bg-amber-600 hover:bg-amber-500 text-white font-bold shrink-0 inline-flex items-center gap-1.5 transition-colors text-xs">
                <i class="bi bi-patch-check"></i>
                <span>Tinjau di Kasir</span>
            </a>
        </div>
    @endif

    <!-- 2. HERO FINANSIAL ASIMETRIS (SALDO UTAMA + 4 KPI OPERASIONAL) -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-4 mb-6 relative z-10">
        <!-- Kartu Utama: Posisi Kas di BPH/Admin & Progres Penerimaan KK -->
        <div
            class="lg:col-span-5 p-5 md:p-6 rounded-2xl bg-white dark:bg-zinc-900 border border-primary/25 dark:border-primary-dark/25 shadow-sm flex flex-col justify-between gap-4">
            <div>
                <div class="flex items-start justify-between gap-3">
                    <div>
                        <span
                            class="text-[10px] font-black uppercase tracking-wider text-primary dark:text-primary-dark block">
                            Sisa Uang di Tangan BPH / Admin
                        </span>
                        <h3 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight mt-1">
                            Rp {{ number_format($saldoKasBersihBph, 0, ',', '.') }}
                        </h3>
                        <p class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-1">
                            BPH: <strong class="text-zinc-800 dark:text-zinc-200">Rp
                                {{ number_format($totalSisaDiBph, 0, ',', '.') }}</strong>
                            &bull; Admin: <strong class="text-zinc-800 dark:text-zinc-200">Rp
                                {{ number_format($totalSisaDiAdmin, 0, ',', '.') }}</strong>
                        </p>
                    </div>
                    <div
                        class="w-11 h-11 rounded-2xl bg-primary/10 dark:bg-primary-dark/15 text-primary dark:text-primary-dark border border-primary/20 flex items-center justify-center text-xl shrink-0">
                        <i class="bi bi-safe2-fill"></i>
                    </div>
                </div>

                <!-- Progres Penerimaan Tagihan KK -->
                <div
                    class="mt-4 p-3.5 rounded-xl bg-zinc-50 dark:bg-zinc-950/60 border border-zinc-200/80 dark:border-zinc-800">
                    <div class="flex items-center justify-between text-xs mb-1.5">
                        <span class="font-bold text-zinc-600 dark:text-zinc-400">Realisasi Tagihan KK</span>
                        <span class="font-black text-emerald-600 dark:text-emerald-400">{{ $persenMasukKk }}%</span>
                    </div>
                    <div class="w-full bg-zinc-200/80 dark:bg-zinc-800 h-2 rounded-full overflow-hidden">
                        <div class="bg-emerald-500 h-full rounded-full transition-all duration-500"
                            style="width: {{ $persenMasukKk }}%"></div>
                    </div>
                    <div class="flex items-center justify-between text-[11px] mt-2 text-zinc-500 dark:text-zinc-400">
                        <span>Masuk: <strong class="text-zinc-900 dark:text-white">Rp
                                {{ number_format($totalPenerimaanKk, 0, ',', '.') }}</strong></span>
                        <span>Target: Rp {{ number_format($targetPenerimaanKk, 0, ',', '.') }}</span>
                    </div>
                </div>
            </div>

            <div class="flex items-center justify-between pt-3 border-t border-zinc-100 dark:border-zinc-800 text-xs font-bold">
                <a href="{{ route('tagihan-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                    class="text-primary dark:text-primary-dark hover:underline inline-flex items-center gap-1">
                    <span>Loket Tagihan KK</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
                <a href="{{ route('spj-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                    class="text-zinc-600 dark:text-zinc-300 hover:text-primary dark:hover:text-primary-dark hover:underline inline-flex items-center gap-1">
                    <span>Kelola SPJ</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>
        </div>

        <!-- 4 Kartu KPI Operasional (2x2) -->
        <div class="lg:col-span-7 grid grid-cols-1 sm:grid-cols-2 gap-3.5">
            <!-- KPI 1: Piutang KK -->
            <div
                class="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
                <div class="flex items-center justify-between">
                    <span class="text-[10px] font-black uppercase tracking-wider text-amber-600 dark:text-amber-400">
                        Piutang Tagihan KK
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center text-sm">
                        <i class="bi bi-hourglass-split"></i>
                    </div>
                </div>
                <div class="mt-2">
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white tracking-tight">
                        Rp {{ number_format($sisaPiutangKk, 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-1">
                        <strong class="text-zinc-800 dark:text-zinc-200">{{ max(0, $totalTagihanKkBelumLunas) }}</strong>
                        KK belum lunas dari {{ $totalTagihanKkTerbit }} terbit
                    </p>
                </div>
            </div>

            <!-- KPI 2: Total Pagu Divisi -->
            <div
                class="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
                <div class="flex items-center justify-between">
                    <span class="text-[10px] font-black uppercase tracking-wider text-indigo-600 dark:text-indigo-400">
                        Plafon Pagu Anggaran
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-indigo-500/10 text-indigo-600 dark:text-indigo-400 flex items-center justify-center text-sm">
                        <i class="bi bi-layers-fill"></i>
                    </div>
                </div>
                <div class="mt-2">
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white tracking-tight">
                        Rp {{ number_format($totalPaguAnggaran, 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-1">
                        {{ $divisis->count() }} pos divisi &bull; Belum cair: Rp
                        {{ number_format($totalSisaPaguBelumCair, 0, ',', '.') }}
                    </p>
                </div>
            </div>

            <!-- KPI 3: Dana Cair ke Divisi -->
            <div
                class="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
                <div class="flex items-center justify-between">
                    <span class="text-[10px] font-black uppercase tracking-wider text-blue-600 dark:text-blue-400">
                        Distribusi Dana ke Divisi
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-blue-500/10 text-blue-600 dark:text-blue-400 flex items-center justify-center text-sm">
                        <i class="bi bi-box-arrow-up-right"></i>
                    </div>
                </div>
                <div class="mt-2">
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white tracking-tight">
                        Rp {{ number_format($totalDanaTersalurkan, 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-1">
                        <strong class="text-blue-600 dark:text-blue-400">{{ $persenCairPagu }}%</strong> dari pagu &bull;
                        Sisa di divisi: Rp {{ number_format($totalSisaKasFisik, 0, ',', '.') }}
                    </p>
                </div>
            </div>

            <!-- KPI 4: Realisasi SPJ Belanja -->
            <div
                class="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
                <div class="flex items-center justify-between">
                    <span class="text-[10px] font-black uppercase tracking-wider text-rose-600 dark:text-rose-400">
                        Realisasi SPJ Belanja
                    </span>
                    <div
                        class="w-8 h-8 rounded-xl bg-rose-500/10 text-rose-600 dark:text-rose-400 flex items-center justify-center text-sm">
                        <i class="bi bi-receipt-cutoff"></i>
                    </div>
                </div>
                <div class="mt-2">
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white tracking-tight">
                        Rp {{ number_format($totalRealisasiSpj, 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-1">
                        <strong class="text-rose-600 dark:text-rose-400">{{ $persenSerapSpj }}%</strong> dari dana cair
                        @if ($totalDanaDitarik > 0)
                            &bull; Refund: Rp {{ number_format($totalDanaDitarik, 0, ',', '.') }}
                        @endif
                    </p>
                </div>
            </div>
        </div>
    </div>

    <!-- 3. VISUALISASI DIAGRAM PIE INTERAKTIF (3 PANEL ANALITIK) -->
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-5 mb-6 relative z-10">

        <!-- PIE 1: Status Pelunasan Tagihan KK -->
        <div
            class="p-5 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
            <div class="pb-3 border-b border-zinc-100 dark:border-zinc-800">
                <h3 class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                    <i class="bi bi-pie-chart-fill text-emerald-600 dark:text-emerald-400"></i>
                    <span>Progres Pelunasan Tagihan KK</span>
                </h3>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Perbandingan dana masuk sah terhadap target &amp; sisa piutang KK.
                </p>
            </div>

            <div class="relative my-4 flex items-center justify-center" style="height: 210px;">
                <canvas id="pieTagihanKkChart"></canvas>
                <div class="absolute inset-0 flex flex-col items-center justify-center pointer-events-none">
                    <span class="text-2xl font-black text-zinc-900 dark:text-white leading-none">
                        {{ $persenMasukKk }}%
                    </span>
                    <span class="text-[10px] font-bold uppercase tracking-wider text-zinc-400 mt-1">
                        Terkumpul
                    </span>
                </div>
            </div>

            <div class="space-y-2 pt-3 border-t border-zinc-100 dark:border-zinc-800 text-xs">
                <div class="flex items-center justify-between">
                    <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                        <span class="w-2.5 h-2.5 rounded-full bg-emerald-500 shrink-0"></span>
                        Masuk Sah ({{ $totalTagihanKkLunas }} KK)
                    </span>
                    <span class="font-black text-zinc-900 dark:text-white">
                        Rp {{ number_format($totalPenerimaanKk, 0, ',', '.') }}
                    </span>
                </div>
                @if (!empty($totalPendingTabunganNominal) && $totalPendingTabunganNominal > 0)
                    <div class="flex items-center justify-between">
                        <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                            <span class="w-2.5 h-2.5 rounded-full bg-amber-500 shrink-0"></span>
                            Pending Tabungan ({{ $totalPendingTabunganCount }} trx)
                        </span>
                        <span class="font-black text-amber-600 dark:text-amber-400">
                            Rp {{ number_format($totalPendingTabunganNominal, 0, ',', '.') }}
                        </span>
                    </div>
                @endif
                <div class="flex items-center justify-between">
                    <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                        <span class="w-2.5 h-2.5 rounded-full bg-zinc-300 dark:bg-zinc-700 shrink-0"></span>
                        Sisa Piutang ({{ max(0, $totalTagihanKkBelumLunas) }} KK)
                    </span>
                    <span class="font-black text-zinc-700 dark:text-zinc-300">
                        Rp {{ number_format($sisaPiutangKk, 0, ',', '.') }}
                    </span>
                </div>
            </div>
        </div>

        <!-- PIE 2: Proporsi Penerimaan per Petugas BPH & Admin -->
        <div
            class="p-5 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
            <div class="pb-3 border-b border-zinc-100 dark:border-zinc-800">
                <h3 class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                    <i class="bi bi-people-fill text-blue-600 dark:text-blue-400"></i>
                    <span>Porsi Penerimaan per BPH / Admin</span>
                </h3>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Distribusi dana tagihan yang diterima masing-masing kasir BPH &amp; Admin.
                </p>
            </div>

            @if ($bphChartItems->isNotEmpty())
                <div class="relative my-4 flex items-center justify-center" style="height: 210px;">
                    <canvas id="piePenerimaanBphChart"></canvas>
                </div>

                <div class="space-y-2 pt-3 border-t border-zinc-100 dark:border-zinc-800 text-xs overflow-y-auto custom-scrollbar" style="max-height: 148px;">
                    @php $sumChartBph = max(1, (float) $bphChartItems->sum('nominal_sah')); @endphp
                    @foreach ($bphChartItems as $idx => $item)
                        @php
                            $colorHex = $chartPalette[$idx % count($chartPalette)];
                            $pctItem = round(((float) $item['nominal_sah'] / $sumChartBph) * 100, 1);
                        @endphp
                        <div class="flex items-center justify-between gap-2">
                            <span class="flex items-center gap-2 min-w-0 font-semibold text-zinc-600 dark:text-zinc-300">
                                <span class="w-2.5 h-2.5 rounded-full shrink-0" style="background-color: {{ $colorHex }};"></span>
                                <span class="truncate">{{ $item['jabatan'] }} &middot; {{ $item['nama'] }}</span>
                            </span>
                            <span class="font-black text-zinc-900 dark:text-white shrink-0">
                                {{ $pctItem }}%
                            </span>
                        </div>
                    @endforeach
                </div>
            @else
                <div class="flex-1 flex flex-col items-center justify-center py-10 text-center">
                    <i class="bi bi-pie-chart text-3xl text-zinc-300 dark:text-zinc-700 mb-2"></i>
                    <p class="text-xs font-bold text-zinc-500 dark:text-zinc-400">Belum ada pembayaran masuk</p>
                    <p class="text-[11px] text-zinc-400 mt-0.5">Catat pembayaran di Kasir Tagihan untuk melihat grafik.</p>
                </div>
            @endif
        </div>

        <!-- PIE 3: Komposisi Arus Kas / Proporsi SPJ per Divisi (Switchable) -->
        <div
            class="p-5 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
            <div class="pb-3 border-b border-zinc-100 dark:border-zinc-800 flex items-start justify-between gap-2">
                <div class="min-w-0">
                    <h3 class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-diagram-3-fill text-rose-600 dark:text-rose-400"></i>
                        <span id="titlePieAlokasi">Komposisi Arus Kas</span>
                    </h3>
                    <p id="subtitlePieAlokasi" class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                        Perbandingan belanja SPJ, kas di divisi, dan sisa di BPH/Admin.
                    </p>
                </div>

                <!-- Switch Mode Pie 3 -->
                <div
                    class="inline-flex items-center p-0.5 rounded-lg bg-zinc-100 dark:bg-zinc-800 border border-zinc-200/80 dark:border-zinc-700 shrink-0 text-[10px] font-bold">
                    <button type="button" id="btnPieModeKas" onclick="switchPieAlokasiMode('kas')"
                        class="px-2 py-1 rounded-md bg-white dark:bg-zinc-900 text-zinc-900 dark:text-white shadow-sm cursor-pointer">
                        Kas
                    </button>
                    <button type="button" id="btnPieModeDivisi" onclick="switchPieAlokasiMode('divisi')"
                        class="px-2 py-1 rounded-md text-zinc-500 dark:text-zinc-400 cursor-pointer">
                        Divisi
                    </button>
                </div>
            </div>

            <div class="relative my-4 flex items-center justify-center" style="height: 210px;">
                <canvas id="pieAlokasiDanaChart"></canvas>
            </div>

            <!-- Legend Mode Kas -->
            <div id="legendPieKas" class="space-y-2 pt-3 border-t border-zinc-100 dark:border-zinc-800 text-xs">
                <div class="flex items-center justify-between">
                    <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                        <span class="w-2.5 h-2.5 rounded-full bg-rose-500 shrink-0"></span>
                        Realisasi Belanja SPJ
                    </span>
                    <span class="font-black text-rose-600 dark:text-rose-400">
                        Rp {{ number_format($totalRealisasiSpj, 0, ',', '.') }}
                    </span>
                </div>
                <div class="flex items-center justify-between">
                    <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                        <span class="w-2.5 h-2.5 rounded-full bg-amber-500 shrink-0"></span>
                        Sisa Kas Fisik di Divisi
                    </span>
                    <span class="font-black text-amber-600 dark:text-amber-400">
                        Rp {{ number_format($totalSisaKasFisik, 0, ',', '.') }}
                    </span>
                </div>
                <div class="flex items-center justify-between">
                    <span class="flex items-center gap-2 font-semibold text-zinc-600 dark:text-zinc-300">
                        <span class="w-2.5 h-2.5 rounded-full bg-emerald-500 shrink-0"></span>
                        Sisa Uang di BPH / Admin
                    </span>
                    <span class="font-black text-emerald-600 dark:text-emerald-400">
                        Rp {{ number_format(max(0, $saldoKasBersihBph), 0, ',', '.') }}
                    </span>
                </div>
            </div>

            <!-- Legend Mode Divisi -->
            <div id="legendPieDivisi"
                class="hidden space-y-2 pt-3 border-t border-zinc-100 dark:border-zinc-800 text-xs overflow-y-auto custom-scrollbar" style="max-height: 148px;">
                @php
                    $divModeList = $divisiSpjItems->isNotEmpty() ? $divisiSpjItems : $divisiPaguItems;
                    $divModeField = $divisiSpjItems->isNotEmpty() ? 'spj' : 'pagu';
                @endphp
                @forelse ($divModeList as $idx => $dv)
                    @php $dvColor = $chartPalette[$idx % count($chartPalette)]; @endphp
                    <div class="flex items-center justify-between gap-2">
                        <span class="flex items-center gap-2 min-w-0 font-semibold text-zinc-600 dark:text-zinc-300">
                            <span class="w-2.5 h-2.5 rounded-full shrink-0" style="background-color: {{ $dvColor }};"></span>
                            <span class="truncate">{{ $dv['nama'] }}</span>
                        </span>
                        <span class="font-black text-zinc-900 dark:text-white shrink-0">
                            Rp {{ number_format($dv[$divModeField], 0, ',', '.') }}
                        </span>
                    </div>
                @empty
                    <div class="text-center text-zinc-400 text-[11px] py-2">
                        Belum ada data belanja SPJ maupun pagu divisi.
                    </div>
                @endforelse
            </div>
        </div>
    </div>

    <!-- 4. REKAP PENERIMAAN & SISA KAS PER BPH/ADMIN + POTONGAN TABUNGAN -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 mb-6 relative z-10">
        <!-- Tabel Penerimaan & Sisa Kas per Petugas BPH/Admin (8 Col) -->
        <div
            class="lg:col-span-8 p-5 md:p-6 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm">
            <div
                class="flex flex-col sm:flex-row sm:items-center justify-between pb-4 border-b border-zinc-100 dark:border-zinc-800 gap-2">
                <div>
                    <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-wallet2 text-primary dark:text-primary-dark"></i>
                        <span>Penerimaan &amp; Sisa Uang per Petugas BPH / Admin</span>
                    </h3>
                    <p class="text-xs text-zinc-500 dark:text-zinc-400 mt-0.5">
                        Uang tagihan yang diterima dikurangi distribusi anggaran ke divisi.
                    </p>
                </div>
                <a href="{{ route('tagihan-ikhtibar.laporan', ['tahun_id' => $selectedTahunId]) }}"
                    class="text-xs font-bold text-primary dark:text-primary-dark hover:underline inline-flex items-center gap-1 self-start sm:self-auto">
                    <span>Laporan Lengkap</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>

            <div class="overflow-x-auto mt-4">
                <table class="w-full text-left border-collapse text-xs">
                    <thead>
                        <tr
                            class="border-b border-zinc-200/80 dark:border-zinc-800/80 text-zinc-500 dark:text-zinc-400 uppercase tracking-wider font-extrabold text-[10px]">
                            <th class="py-2.5 px-3">Petugas BPH / Admin</th>
                            <th class="py-2.5 px-3 text-center">Trx</th>
                            <th class="py-2.5 px-3 text-right">Masuk Sah</th>
                            <th class="py-2.5 px-3 text-right text-blue-600 dark:text-blue-400">Distribusi</th>
                            <th class="py-2.5 px-3 text-right font-black text-teal-600 dark:text-teal-400">Sisa di Tangan</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-zinc-100 dark:divide-zinc-800/60 font-medium text-zinc-800 dark:text-zinc-200">
                        @forelse ($rekapPenerimaanBph as $bph)
                            <tr class="hover:bg-zinc-50/50 dark:hover:bg-zinc-800/30 transition-colors">
                                <td class="py-3 px-3">
                                    <div class="flex items-center gap-2.5">
                                        <div
                                            class="w-8 h-8 rounded-xl {{ !empty($bph['is_admin']) ? 'bg-purple-500/10 text-purple-600 dark:text-purple-400' : 'bg-primary/10 text-primary dark:bg-primary-dark/15 dark:text-primary-dark' }} flex items-center justify-center font-black text-xs shrink-0">
                                            {{ strtoupper(substr($bph['nama'], 0, 2)) }}
                                        </div>
                                        <div class="min-w-0">
                                            <div class="font-bold text-zinc-900 dark:text-white truncate">
                                                {{ $bph['nama'] }}
                                            </div>
                                            <span
                                                class="inline-block px-1.5 py-0.5 rounded text-[9px] font-bold uppercase {{ !empty($bph['is_admin']) ? 'bg-purple-500/10 text-purple-600 dark:text-purple-400' : 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400' }}">
                                                {{ $bph['jabatan'] }}
                                            </span>
                                        </div>
                                    </div>
                                </td>
                                <td class="py-3 px-3 text-center font-bold">
                                    <span
                                        class="px-2 py-0.5 rounded-full bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 text-[11px]">
                                        {{ $bph['total_transaksi'] }}
                                    </span>
                                </td>
                                <td class="py-3 px-3 text-right font-semibold text-zinc-900 dark:text-zinc-100">
                                    Rp {{ number_format($bph['nominal_sah'] ?? $bph['total_nominal'], 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-3 text-right font-semibold text-blue-600 dark:text-blue-400">
                                    @if (($bph['distribusi_keluar'] ?? 0) > 0)
                                        &minus; Rp {{ number_format($bph['distribusi_keluar'], 0, ',', '.') }}
                                    @else
                                        <span class="text-zinc-400">Rp 0</span>
                                    @endif
                                </td>
                                <td
                                    class="py-3 px-3 text-right font-black {{ ($bph['sisa_uang'] ?? 0) >= 0 ? 'text-teal-600 dark:text-teal-400' : 'text-rose-600 dark:text-rose-400' }}">
                                    Rp {{ number_format($bph['sisa_uang'] ?? 0, 0, ',', '.') }}
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="5" class="py-8 text-center text-zinc-400 text-xs">
                                    Belum ada transaksi pembayaran yang tercatat pada tahun pelajaran ini.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                    @if ($rekapPenerimaanBph->isNotEmpty())
                        <tfoot>
                            <tr
                                class="border-t-2 border-zinc-200 dark:border-zinc-700 font-black text-zinc-900 dark:text-white bg-zinc-50/60 dark:bg-zinc-800/40">
                                <td class="py-3 px-3 uppercase text-[10px] tracking-wider">Total BPH &amp; Admin</td>
                                <td class="py-3 px-3 text-center">{{ $rekapPenerimaanBph->sum('total_transaksi') }}</td>
                                <td class="py-3 px-3 text-right">
                                    Rp {{ number_format($rekapBphInfo['total_penerimaan_sah'] ?? 0, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-3 text-right text-blue-600 dark:text-blue-400">
                                    &minus; Rp {{ number_format($totalDistribusiSemua, 0, ',', '.') }}
                                </td>
                                <td class="py-3 px-3 text-right text-teal-600 dark:text-teal-400">
                                    Rp {{ number_format($saldoKasBersihBph, 0, ',', '.') }}
                                </td>
                            </tr>
                        </tfoot>
                    @endif
                </table>
            </div>
        </div>

        <!-- Ringkasan Potongan Tabungan (4 Col) -->
        <div
            class="lg:col-span-4 p-5 md:p-6 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm flex flex-col justify-between">
            <div>
                <div class="flex items-center justify-between pb-3 border-b border-zinc-100 dark:border-zinc-800">
                    <h3 class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-piggy-bank-fill text-purple-600 dark:text-purple-400"></i>
                        <span>Potongan Tabungan</span>
                    </h3>
                    <span
                        class="px-2 py-0.5 rounded-md text-[10px] font-bold bg-purple-500/10 text-purple-600 dark:text-purple-400 uppercase">
                        {{ $rekapPotongTabungan['total_transaksi'] }} Trx
                    </span>
                </div>

                <div
                    class="mt-4 p-4 rounded-xl bg-purple-50/60 dark:bg-purple-950/20 border border-purple-200/60 dark:border-purple-800/40">
                    <span
                        class="text-[10px] font-bold uppercase tracking-wider text-purple-600 dark:text-purple-400 block">
                        Total Dana Potong Tabungan
                    </span>
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white mt-0.5">
                        Rp {{ number_format($rekapPotongTabungan['total_nominal'], 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-1">
                        Diatribusikan ke kas Administrator setelah dikonfirmasi.
                    </p>
                </div>

                <div class="grid grid-cols-2 gap-3 mt-4">
                    <div class="p-3 rounded-xl bg-emerald-50/50 dark:bg-emerald-950/30 border border-emerald-200 dark:border-emerald-800/40">
                        <span class="text-[10px] font-bold text-emerald-600 dark:text-emerald-400 block uppercase">
                            Terverifikasi
                        </span>
                        <div class="text-sm font-black text-emerald-700 dark:text-emerald-300 mt-0.5">
                            Rp {{ number_format($rekapPotongTabungan['verified_nominal'], 0, ',', '.') }}
                        </div>
                        <span class="text-[10px] text-zinc-500 dark:text-zinc-400">
                            {{ $rekapPotongTabungan['verified_count'] }} transaksi sah
                        </span>
                    </div>

                    <div class="p-3 rounded-xl bg-amber-500/10 border border-amber-500/20">
                        <span class="text-[10px] font-bold text-amber-600 dark:text-amber-400 block uppercase">
                            Pending
                        </span>
                        <div class="text-sm font-black text-amber-700 dark:text-amber-300 mt-0.5">
                            Rp {{ number_format($rekapPotongTabungan['pending_nominal'], 0, ',', '.') }}
                        </div>
                        <span class="text-[10px] text-zinc-500 dark:text-zinc-400">
                            {{ $rekapPotongTabungan['pending_count'] }} menunggu
                        </span>
                    </div>
                </div>
            </div>

            <div class="mt-4 pt-3 border-t border-zinc-100 dark:border-zinc-800 flex items-center justify-between text-xs font-bold">
                <span class="text-zinc-400 font-medium">Konfirmasi tabungan</span>
                <a href="{{ route('tagihan-ikhtibar.kasir', ['tahun_id' => $selectedTahunId]) }}"
                    class="text-purple-600 dark:text-purple-400 hover:underline inline-flex items-center gap-1">
                    <span>Buka Kasir</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>
        </div>
    </div>

    <!-- 5. MONITORING DIVISI, SPJ TERBARU & REALISASI PER DUSUN -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 relative z-10">
        <!-- Kolom Kiri (8 Col) -->
        <div class="lg:col-span-8 space-y-5">
            <!-- Tabel Monitoring Pagu & Serapan Divisi -->
            <div
                class="p-5 md:p-6 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm">
                <div class="flex items-center justify-between pb-4 border-b border-zinc-100 dark:border-zinc-800">
                    <div>
                        <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight">
                            Monitoring Pagu &amp; Sisa Kas Divisi
                        </h3>
                        <p class="text-xs text-zinc-500 dark:text-zinc-400 mt-0.5">
                            Pencairan anggaran, realisasi belanja SPJ, dan sisa kas di tangan masing-masing divisi.
                        </p>
                    </div>
                    <a href="{{ route('pagu-divisi-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                        class="text-xs font-bold text-primary dark:text-primary-dark hover:underline inline-flex items-center gap-1 shrink-0">
                        <span>Kelola Pagu</span>
                        <i class="bi bi-arrow-right"></i>
                    </a>
                </div>

                <div class="overflow-x-auto mt-4">
                    <table class="w-full text-left border-collapse text-xs">
                        <thead>
                            <tr
                                class="border-b border-zinc-200/80 dark:border-zinc-800/80 text-zinc-500 dark:text-zinc-400 uppercase tracking-wider font-extrabold text-[10px]">
                                <th class="py-2.5 px-3">Divisi</th>
                                <th class="py-2.5 px-3 text-right">Pagu</th>
                                <th class="py-2.5 px-3 text-right">Cair</th>
                                <th class="py-2.5 px-3 text-right">SPJ Belanja</th>
                                <th class="py-2.5 px-3 text-right text-emerald-600 dark:text-emerald-400">Sisa Kas</th>
                                <th class="py-2.5 px-3 text-center">Status</th>
                            </tr>
                        </thead>
                        <tbody
                            class="divide-y divide-zinc-100 dark:divide-zinc-800/60 font-medium text-zinc-800 dark:text-zinc-200">
                            @forelse ($divisis as $div)
                                @php
                                    $serapDiv = $div->nominal_pagu > 0 ? min(100, round(($div->total_realisasi_spj / $div->nominal_pagu) * 100)) : 0;
                                @endphp
                                <tr class="hover:bg-zinc-50/50 dark:hover:bg-zinc-800/30 transition-colors">
                                    <td class="py-3 px-3">
                                        <div class="font-bold text-zinc-900 dark:text-white">{{ $div->nama_divisi }}</div>
                                        <div class="text-[10px] text-zinc-400 font-normal">
                                            PJ: {{ $div->koordinator_tampil?->nama_tampil ?? 'Belum Ditentukan' }}
                                        </div>
                                    </td>
                                    <td class="py-3 px-3 text-right font-semibold">
                                        Rp {{ number_format($div->nominal_pagu, 0, ',', '.') }}
                                    </td>
                                    <td class="py-3 px-3 text-right text-blue-600 dark:text-blue-400 font-semibold">
                                        Rp {{ number_format($div->total_tersalurkan, 0, ',', '.') }}
                                    </td>
                                    <td class="py-3 px-3 text-right">
                                        <div class="text-rose-600 dark:text-rose-400 font-semibold">
                                            Rp {{ number_format($div->total_realisasi_spj, 0, ',', '.') }}
                                        </div>
                                        <div class="w-16 ml-auto bg-zinc-100 dark:bg-zinc-800 h-1 rounded-full overflow-hidden mt-1">
                                            <div class="bg-rose-500 h-full rounded-full" style="width: {{ $serapDiv }}%"></div>
                                        </div>
                                    </td>
                                    <td class="py-3 px-3 text-right font-bold text-emerald-600 dark:text-emerald-400">
                                        Rp {{ number_format($div->sisa_kas_di_divisi, 0, ',', '.') }}
                                    </td>
                                    <td class="py-3 px-3 text-center">
                                        <span
                                            class="px-2 py-0.5 rounded text-[10px] font-bold uppercase {{ $div->status_pagu_badge_color }}">
                                            {{ $div->status_pagu }}
                                        </span>
                                    </td>
                                </tr>
                            @empty
                                <tr>
                                    <td colspan="6" class="py-8 text-center text-zinc-400 text-xs">
                                        Belum ada divisi terdaftar pada tahun ajaran ini.
                                    </td>
                                </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Riwayat Pengeluaran SPJ Terbaru -->
            <div
                class="p-5 md:p-6 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm">
                <div class="flex items-center justify-between pb-3 border-b border-zinc-100 dark:border-zinc-800">
                    <h3 class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-clock-history text-primary dark:text-primary-dark"></i>
                        <span>SPJ Belanja Terbaru</span>
                    </h3>
                    <a href="{{ route('spj-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                        class="text-xs font-bold text-primary dark:text-primary-dark hover:underline">
                        Lihat Semua SPJ
                    </a>
                </div>

                <div class="divide-y divide-zinc-100 dark:divide-zinc-800 mt-2">
                    @forelse ($pengeluaranTerbaru as $spj)
                        <div class="py-2.5 flex items-center justify-between gap-3 text-xs">
                            <div class="min-w-0 flex-1">
                                <div class="font-bold text-zinc-900 dark:text-white truncate">
                                    {{ $spj->judul_pengeluaran }}
                                </div>
                                <div class="text-[11px] text-zinc-400 flex items-center gap-2 mt-0.5 flex-wrap">
                                    <span>{{ $spj->divisi?->nama_divisi ?? 'BPH Inti' }}</span>
                                    <span>&bull;</span>
                                    <span>{{ $spj->tanggal_nota?->format('d/m/Y') }}</span>
                                    <span>&bull;</span>
                                    <span class="text-[10px] text-zinc-500 font-semibold">
                                        {{ $spj->diinputOleh?->nama_tampil ?? 'Panitia' }}
                                    </span>
                                </div>
                            </div>
                            <div class="text-right font-black text-rose-600 dark:text-rose-400 shrink-0">
                                Rp {{ number_format($spj->nominal, 0, ',', '.') }}
                            </div>
                        </div>
                    @empty
                        <div class="py-6 text-center text-zinc-400 text-xs">
                            Belum ada transaksi SPJ yang dicatat.
                        </div>
                    @endforelse
                </div>
            </div>
        </div>

        <!-- Kolom Kanan (4 Col): Realisasi per Dusun & Mutasi Terakhir -->
        <div class="lg:col-span-4 space-y-5">
            <!-- Rekap Realisasi Tagihan Per Dusun/Kampung -->
            <div
                class="p-5 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm">
                <h3
                    class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center justify-between pb-3 border-b border-zinc-100 dark:border-zinc-800">
                    <span>Realisasi KK per Dusun</span>
                    <i class="bi bi-geo-alt-fill text-primary dark:text-primary-dark"></i>
                </h3>

                <div class="divide-y divide-zinc-100 dark:divide-zinc-800 mt-2 space-y-2">
                    @forelse ($kampungStatistik as $kStat)
                        <div class="pt-2 text-xs">
                            <div class="flex items-center justify-between font-bold text-zinc-900 dark:text-white">
                                <span>({{ $kStat['kode'] }}) {{ $kStat['nama'] }}</span>
                                <span class="text-primary dark:text-primary-dark font-black">{{ $kStat['persen'] }}%</span>
                            </div>
                            <div class="flex items-center justify-between text-[11px] text-zinc-400 mt-0.5">
                                <span>{{ $kStat['lunas'] }} / {{ $kStat['total'] }} KK Lunas</span>
                                <span>Rp {{ number_format($kStat['nominal_lunas'], 0, ',', '.') }}</span>
                            </div>
                            <div class="w-full bg-zinc-100 dark:bg-zinc-800 h-1.5 rounded-full overflow-hidden mt-1.5">
                                <div class="bg-primary dark:bg-primary-dark h-full rounded-full transition-all duration-300"
                                    style="width: {{ $kStat['persen'] }}%"></div>
                            </div>
                        </div>
                    @empty
                        <div class="py-4 text-center text-zinc-400 text-xs">
                            Belum ada data kampung terdaftar.
                        </div>
                    @endforelse
                </div>
            </div>

            <!-- Riwayat Mutasi Penyaluran & Penarikan Terakhir -->
            <div
                class="p-5 rounded-2xl bg-white dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 shadow-sm">
                <h3
                    class="text-sm font-black text-zinc-900 dark:text-white tracking-tight flex items-center justify-between pb-3 border-b border-zinc-100 dark:border-zinc-800">
                    <span>Mutasi Kas Divisi Terakhir</span>
                    <i class="bi bi-arrow-left-right text-primary dark:text-primary-dark"></i>
                </h3>

                <div class="divide-y divide-zinc-100 dark:divide-zinc-800 mt-2">
                    @forelse ($transaksiPenyaluranTerbaru as $trx)
                        <div class="py-2.5 text-xs flex items-center justify-between gap-2">
                            <div class="min-w-0 flex-1">
                                <div class="flex items-center gap-1.5">
                                    <span
                                        class="w-2 h-2 rounded-full shrink-0 {{ $trx->jenis_transaksi === 'Penyaluran Pagu' ? 'bg-blue-500' : 'bg-emerald-500' }}"></span>
                                    <span class="font-bold text-zinc-900 dark:text-white truncate">
                                        {{ $trx->divisi?->nama_divisi }}
                                    </span>
                                </div>
                                <div class="text-[10px] text-zinc-400 mt-0.5">
                                    {{ $trx->jenis_transaksi }} &bull; {{ $trx->tanggal_penyaluran?->format('d/m/Y') }}
                                </div>
                            </div>
                            <div class="text-right shrink-0">
                                <div
                                    class="font-bold {{ $trx->jenis_transaksi === 'Penyaluran Pagu' ? 'text-blue-600 dark:text-blue-400' : 'text-emerald-600 dark:text-emerald-400' }}">
                                    {{ $trx->jenis_transaksi === 'Penyaluran Pagu' ? '-' : '+' }} Rp
                                    {{ number_format($trx->nominal, 0, ',', '.') }}
                                </div>
                            </div>
                        </div>
                    @empty
                        <div class="py-4 text-center text-zinc-400 text-xs">
                            Belum ada mutasi kas divisi.
                        </div>
                    @endforelse
                </div>
            </div>
        </div>
    </div>

    @push('script')
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <script>
            (function () {
                const isDark = document.documentElement.classList.contains('dark');
                const borderColor = isDark ? '#18181b' : '#ffffff';
                const tooltipBg = isDark ? '#18181b' : '#0f172a';
                const neutralSlice = isDark ? '#3f3f46' : '#e4e4e7';
                const palette = @json($chartPalette);

                function formatRp(val) {
                    const num = Math.round(Number(val) || 0);
                    return 'Rp ' + num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.');
                }

                const basePieOptions = {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            backgroundColor: tooltipBg,
                            titleColor: '#ffffff',
                            bodyColor: '#e4e4e7',
                            padding: 10,
                            cornerRadius: 10,
                            displayColors: true,
                            callbacks: {
                                label: function (ctx) {
                                    const dataArr = ctx.dataset.data || [];
                                    const total = dataArr.reduce((acc, v) => acc + (Number(v) || 0), 0);
                                    const val = Number(ctx.raw) || 0;
                                    const pct = total > 0 ? ((val / total) * 100).toFixed(1) : '0.0';
                                    return ' ' + ctx.label + ': ' + formatRp(val) + ' (' + pct + '%)';
                                }
                            }
                        }
                    }
                };

                // 1. PIE / DOUGHNUT: Status Pelunasan Tagihan KK
                const ctxTagihan = document.getElementById('pieTagihanKkChart');
                if (ctxTagihan) {
                    const masukSah = {{ (float) $totalPenerimaanKk }};
                    const pendingTabungan = {{ (float) ($totalPendingTabunganNominal ?? 0) }};
                    const sisaPiutang = {{ (float) $sisaPiutangKk }};
                    const hasData = (masukSah + pendingTabungan + sisaPiutang) > 0;

                    const labels = pendingTabungan > 0
                        ? ['Masuk Sah', 'Pending Tabungan', 'Sisa Piutang']
                        : ['Masuk Sah', 'Sisa Piutang'];
                    const values = pendingTabungan > 0
                        ? [masukSah, pendingTabungan, Math.max(0, sisaPiutang - pendingTabungan)]
                        : [masukSah, sisaPiutang];
                    const colors = pendingTabungan > 0
                        ? ['#10b981', '#f59e0b', neutralSlice]
                        : ['#10b981', neutralSlice];

                    new Chart(ctxTagihan, {
                        type: 'doughnut',
                        data: {
                            labels: hasData ? labels : ['Belum Ada Data'],
                            datasets: [{
                                data: hasData ? values : [1],
                                backgroundColor: hasData ? colors : [neutralSlice],
                                borderColor: borderColor,
                                borderWidth: 3,
                                hoverOffset: 6
                            }]
                        },
                        options: {
                            ...basePieOptions,
                            cutout: '68%'
                        }
                    });
                }

                // 2. PIE: Porsi Penerimaan per BPH / Admin
                const ctxBph = document.getElementById('piePenerimaanBphChart');
                const bphItems = @json($bphChartItems->map(fn($x) => [
                    'label' => $x['jabatan'] . ' (' . $x['nama'] . ')',
                    'value' => (float) ($x['nominal_sah'] ?? $x['total_nominal'] ?? 0),
                ])->values());

                if (ctxBph && bphItems.length > 0) {
                    new Chart(ctxBph, {
                        type: 'pie',
                        data: {
                            labels: bphItems.map(i => i.label),
                            datasets: [{
                                data: bphItems.map(i => i.value),
                                backgroundColor: bphItems.map((_, idx) => palette[idx % palette.length]),
                                borderColor: borderColor,
                                borderWidth: 3,
                                hoverOffset: 8
                            }]
                        },
                        options: basePieOptions
                    });
                }

                // 3. PIE: Komposisi Arus Kas vs Proporsi Divisi (Switchable)
                const ctxAlokasi = document.getElementById('pieAlokasiDanaChart');
                const kasDataset = {
                    labels: ['Realisasi SPJ', 'Sisa Kas di Divisi', 'Sisa di BPH / Admin'],
                    values: [
                        {{ (float) $totalRealisasiSpj }},
                        {{ (float) $totalSisaKasFisik }},
                        {{ (float) max(0, $saldoKasBersihBph) }}
                    ],
                    colors: ['#f43f5e', '#f59e0b', '#10b981']
                };

                const divisiRaw = @json($divModeList->map(fn($dv) => [
                    'label' => $dv['nama'],
                    'value' => (float) $dv[$divModeField],
                ])->values());
                const divisiModeSubtitle = @json($divisiSpjItems->isNotEmpty()
                    ? 'Proporsi realisasi belanja SPJ pada masing-masing divisi.'
                    : 'Proporsi plafon pagu anggaran pada masing-masing divisi.');

                let chartAlokasi = null;
                if (ctxAlokasi) {
                    const kasSum = kasDataset.values.reduce((a, b) => a + b, 0);
                    chartAlokasi = new Chart(ctxAlokasi, {
                        type: 'doughnut',
                        data: {
                            labels: kasSum > 0 ? kasDataset.labels : ['Belum Ada Data'],
                            datasets: [{
                                data: kasSum > 0 ? kasDataset.values : [1],
                                backgroundColor: kasSum > 0 ? kasDataset.colors : [neutralSlice],
                                borderColor: borderColor,
                                borderWidth: 3,
                                hoverOffset: 8
                            }]
                        },
                        options: {
                            ...basePieOptions,
                            cutout: '52%'
                        }
                    });
                }

                window.switchPieAlokasiMode = function (mode) {
                    if (!chartAlokasi) return;
                    const isDivisi = mode === 'divisi';

                    const btnKas = document.getElementById('btnPieModeKas');
                    const btnDiv = document.getElementById('btnPieModeDivisi');
                    const legKas = document.getElementById('legendPieKas');
                    const legDiv = document.getElementById('legendPieDivisi');
                    const titleEl = document.getElementById('titlePieAlokasi');
                    const subEl = document.getElementById('subtitlePieAlokasi');

                    const activeCls = ['bg-white', 'dark:bg-zinc-900', 'text-zinc-900', 'dark:text-white', 'shadow-sm'];
                    const inactiveCls = ['text-zinc-500', 'dark:text-zinc-400'];

                    if (isDivisi) {
                        btnDiv.classList.add(...activeCls);
                        btnDiv.classList.remove(...inactiveCls);
                        btnKas.classList.remove(...activeCls);
                        btnKas.classList.add(...inactiveCls);
                        legKas.classList.add('hidden');
                        legDiv.classList.remove('hidden');
                        titleEl.textContent = @json($divisiSpjItems->isNotEmpty() ? 'Proporsi SPJ per Divisi' : 'Proporsi Pagu per Divisi');
                        subEl.textContent = divisiModeSubtitle;

                        const hasDiv = divisiRaw.length > 0;
                        chartAlokasi.data.labels = hasDiv ? divisiRaw.map(d => d.label) : ['Belum Ada Data'];
                        chartAlokasi.data.datasets[0].data = hasDiv ? divisiRaw.map(d => d.value) : [1];
                        chartAlokasi.data.datasets[0].backgroundColor = hasDiv
                            ? divisiRaw.map((_, idx) => palette[idx % palette.length])
                            : [neutralSlice];
                    } else {
                        btnKas.classList.add(...activeCls);
                        btnKas.classList.remove(...inactiveCls);
                        btnDiv.classList.remove(...activeCls);
                        btnDiv.classList.add(...inactiveCls);
                        legDiv.classList.add('hidden');
                        legKas.classList.remove('hidden');
                        titleEl.textContent = 'Komposisi Arus Kas';
                        subEl.textContent = 'Perbandingan belanja SPJ, kas di divisi, dan sisa di BPH/Admin.';

                        const kasSum = kasDataset.values.reduce((a, b) => a + b, 0);
                        chartAlokasi.data.labels = kasSum > 0 ? kasDataset.labels : ['Belum Ada Data'];
                        chartAlokasi.data.datasets[0].data = kasSum > 0 ? kasDataset.values : [1];
                        chartAlokasi.data.datasets[0].backgroundColor = kasSum > 0 ? kasDataset.colors : [neutralSlice];
                    }
                    chartAlokasi.update();
                };
            })();
        </script>
    @endpush
</x-app-layout>
