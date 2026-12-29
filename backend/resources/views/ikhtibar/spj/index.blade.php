@section('title', 'Laporan Pertanggungjawaban (SPJ) Belanja Ikhtibar')

<x-app-layout>
    <!-- Header Section -->
    <div class="mb-6 md:mb-8 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4 relative z-10">
        <div>

            <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight mt-1">
                Laporan Belanja & SPJ Divisi
            </h2>
            <p class="text-[13px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                Pencatatan nota fisik/digital belanja operasional divisi menuju penyusunan Laporan Pertanggungjawaban (LPJ).
            </p>
        </div>

        <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 w-full lg:w-auto">
            <!-- Filter Tahun Pelajaran -->
            <form action="{{ route('spj-ikhtibar.index') }}" method="GET"
                class="flex flex-col sm:flex-row gap-2 w-full sm:w-auto">
                <div class="relative group/select w-full sm:w-52">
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

            <!-- Action Buttons -->
            <div class="flex items-center gap-2">
                <!-- Tombol Cetak LPJ Terpadu -->
                <a href="{{ route('spj-ikhtibar.cetak-lpj', $kegiatan->id) }}" target="_blank"
                    class="m3-btn-secondary text-xs flex items-center gap-1.5 py-2 px-3 shrink-0"
                    title="Cetak Laporan Pertanggungjawaban Lengkap">
                    <i class="bi bi-printer-fill text-sm"></i>
                    <span class="hidden sm:inline">Cetak LPJ Terpadu</span>
                </a>

                <!-- Tombol Input SPJ Baru -->
                <a href="{{ route('spj-ikhtibar.create', $kegiatan->id) }}"
                    class="m3-btn-primary text-xs action-modal flex items-center gap-1.5 py-2 px-3 shrink-0 !bg-rose-600 hover:!bg-rose-700"
                    data-modal-size="lg">
                    <i class="bi bi-receipt text-sm"></i>
                    <span>Input Bukti SPJ</span>
                </a>
            </div>
        </div>
    </div>

    <!-- Ringkasan Statistik SPJ (4 Cards) -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6 relative z-10">
        <!-- 1. Total Belanja SPJ -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-rose-500/20 shadow-sm relative overflow-hidden">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-rose-500/10 text-rose-600 dark:text-rose-400 flex items-center justify-center text-xl font-bold border border-rose-500/20 shrink-0">
                    <i class="bi bi-cash-stack"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span
                        class="text-[10px] font-black text-rose-600 dark:text-rose-400 uppercase tracking-wider block">Total
                        Belanja SPJ</span>
                    <h4 class="text-base font-black text-zinc-900 dark:text-white mt-0.5">
                        Rp {{ number_format($totalNominalSpj, 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">
                        {{ $totalCountSpj }} Transaksi Belanja
                    </p>
                </div>
            </div>
        </div>

        <!-- 2. Total Berkas Nota Fisik/Foto -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-amber-500/20 shadow-sm relative overflow-hidden">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center text-xl font-bold border border-amber-500/20 shrink-0">
                    <i class="bi bi-receipt-cutoff"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span
                        class="text-[10px] font-black text-amber-600 dark:text-amber-400 uppercase tracking-wider block">Lampiran
                        Nota</span>
                    <h4 class="text-base font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $totalNotaCount }} <span class="text-xs font-semibold text-zinc-500">Berkas</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">
                        Dari {{ $totalCountSpj }} Total SPJ
                    </p>
                </div>
            </div>
        </div>

        <!-- 3. Persentase Serapan Pagu -->
        @php
            $totalPagu = $divisis->sum('nominal_pagu');
            $persenSerap = $totalPagu > 0 ? round(($totalNominalSpj / $totalPagu) * 100) : 0;
        @endphp
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-blue-500/20 shadow-sm relative overflow-hidden">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-blue-500/10 text-blue-600 dark:text-blue-400 flex items-center justify-center text-xl font-bold border border-blue-500/20 shrink-0">
                    <i class="bi bi-pie-chart-fill"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span
                        class="text-[10px] font-black text-blue-600 dark:text-blue-400 uppercase tracking-wider block">Serapan
                        Pagu</span>
                    <h4 class="text-base font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $persenSerap }}% <span class="text-xs font-semibold text-zinc-500">Terserap</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">
                        Dari Rp {{ number_format($totalPagu, 0, ',', '.') }} Pagu
                    </p>
                </div>
            </div>
        </div>

        <!-- 4. Sisa Kas di Tangan Divisi -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-purple-500/20 shadow-sm relative overflow-hidden">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-purple-500/10 text-purple-600 dark:text-purple-400 flex items-center justify-center text-xl font-bold border border-purple-500/20 shrink-0">
                    <i class="bi bi-wallet2"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span
                        class="text-[10px] font-black text-purple-600 dark:text-purple-400 uppercase tracking-wider block">Sisa
                        Kas di Divisi</span>
                    <h4 class="text-base font-black text-zinc-900 dark:text-white mt-0.5">
                        Rp {{ number_format($divisis->sum('sisa_kas_di_divisi'), 0, ',', '.') }}
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">
                        Kas operasional tersisa di divisi
                    </p>
                </div>
            </div>
        </div>
    </div>

    <!-- Informasi Uang Tagihan Ikhtibar Masuk lewat BPH & Sisa Uang di BPH/Admin -->
    @php
        $bphRows = $rekapBphInfo['rekap_bph_only'] ?? collect();
        $semuaKasirRows = $rekapBphInfo['rekap_semua'] ?? collect();
        $totalLewatBph = (float) ($rekapBphInfo['total_lewat_bph'] ?? 0);
        $trxLewatBph = (int) ($rekapBphInfo['transaksi_lewat_bph'] ?? 0);
        $totalDistribusiBph = (float) ($rekapBphInfo['total_distribusi_bph'] ?? 0);
        $totalTarikKasBph = (float) ($rekapBphInfo['total_tarik_kas_bph'] ?? 0);
        $totalSisaDiBph = (float) ($rekapBphInfo['total_sisa_di_bph'] ?? 0);

        $totalAdminSah = (float) ($rekapBphInfo['total_admin_sah'] ?? 0);
        $trxAdmin = (int) ($rekapBphInfo['transaksi_admin'] ?? 0);
        $totalSisaDiAdmin = (float) ($rekapBphInfo['total_sisa_di_admin'] ?? 0);

        $tabunganPending = (float) ($rekapBphInfo['tabungan_pending_nominal'] ?? 0);
        $tabunganPendingCount = (int) ($rekapBphInfo['tabungan_pending_count'] ?? 0);

        $totalPenerimaanSah = (float) ($rekapBphInfo['total_penerimaan_sah'] ?? 0);
        $totalDistribusiSemua = (float) ($rekapBphInfo['total_distribusi_semua'] ?? 0);
        $totalTarikKasSemua = (float) ($rekapBphInfo['total_tarik_kas_semua'] ?? 0);
        $totalSisaBphAdmin = (float) ($rekapBphInfo['total_sisa_bph_admin'] ?? 0);
    @endphp
    <div
        class="mb-6 p-5 md:p-6 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-emerald-500/20 shadow-sm relative z-10">
        <div
            class="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 border-b border-zinc-100 dark:border-zinc-800">
            <div>
                <div class="flex items-center gap-2 flex-wrap">
                    <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                        <i class="bi bi-people-fill text-emerald-600 dark:text-emerald-400"></i>
                        <span>Uang Tagihan Ikhtibar &amp; Sisa Kas di BPH / Admin</span>
                    </h3>
                    <span
                        class="px-2 py-0.5 rounded-full text-[10px] font-black uppercase bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border border-emerald-500/20">
                        {{ $trxLewatBph }} Transaksi BPH
                    </span>
                </div>
                <p class="text-xs text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Rekapitulasi penerimaan tagihan Ikhtibar per petugas BPH/Admin beserta sisa uang di tangan setelah dikurangi distribusi anggaran ke divisi.
                </p>
            </div>
            <div class="flex items-center gap-3 shrink-0">
                <a href="{{ route('pagu-divisi-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                    class="text-xs font-bold text-blue-600 dark:text-blue-400 hover:underline inline-flex items-center gap-1">
                    <span>Distribusi Pagu</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
                <a href="{{ route('tagihan-ikhtibar.laporan', ['tahun_id' => $selectedTahunId]) }}"
                    class="text-xs font-bold text-primary dark:text-primary-dark hover:underline inline-flex items-center gap-1">
                    <span>Laporan Tagihan</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>
        </div>

        <!-- Ringkasan 4 Metrik: Penerimaan BPH, Admin/Tabungan, Distribusi, Sisa di BPH/Admin -->
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 mt-4">
            <div class="p-3.5 rounded-xl bg-emerald-50/50 dark:bg-emerald-950/30 border border-emerald-200 dark:border-emerald-800/40">
                <span class="text-[10px] font-black uppercase tracking-wider text-emerald-600 dark:text-emerald-400 block">
                    Bayar lewat BPH
                </span>
                <div class="text-lg font-black text-emerald-700 dark:text-emerald-300 mt-0.5">
                    Rp {{ number_format($totalLewatBph, 0, ',', '.') }}
                </div>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                    {{ $bphRows->count() }} petugas BPH ({{ $trxLewatBph }} transaksi)
                </p>
            </div>

            <div class="p-3.5 rounded-xl bg-purple-50/60 dark:bg-purple-950/20 border border-purple-200/60 dark:border-purple-800/40">
                <span class="text-[10px] font-black uppercase tracking-wider text-purple-600 dark:text-purple-400 block">
                    Via Admin &amp; Tabungan (Sah)
                </span>
                <div class="text-lg font-black text-purple-700 dark:text-purple-300 mt-0.5">
                    Rp {{ number_format($totalAdminSah, 0, ',', '.') }}
                </div>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                    {{ $trxAdmin }} transaksi
                    @if ($tabunganPendingCount > 0)
                        &bull; <span class="text-amber-600 dark:text-amber-400 font-bold">{{ $tabunganPendingCount }} pending (Rp {{ number_format($tabunganPending, 0, ',', '.') }})</span>
                    @endif
                </p>
            </div>

            <div class="p-3.5 rounded-xl bg-blue-50/50 dark:bg-blue-950/30 border border-blue-200 dark:border-blue-800/40">
                <span class="text-[10px] font-black uppercase tracking-wider text-blue-600 dark:text-blue-400 block">
                    Distribusi Anggaran Keluar
                </span>
                <div class="text-lg font-black text-blue-700 dark:text-blue-300 mt-0.5">
                    Rp {{ number_format($totalDistribusiSemua, 0, ',', '.') }}
                </div>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">
                    @if ($totalTarikKasSemua > 0)
                        Refund kas masuk: Rp {{ number_format($totalTarikKasSemua, 0, ',', '.') }}
                    @else
                        Pencairan pagu ke divisi
                    @endif
                </p>
            </div>

            <div class="p-3.5 rounded-xl bg-teal-50/50 dark:bg-teal-950/20 border border-teal-500/20">
                <span class="text-[10px] font-black uppercase tracking-wider text-teal-600 dark:text-teal-400 block">
                    Sisa Uang di BPH / Admin
                </span>
                <div class="text-lg font-black {{ $totalSisaBphAdmin >= 0 ? 'text-teal-700 dark:text-teal-300' : 'text-rose-600 dark:text-rose-400' }} mt-0.5">
                    Rp {{ number_format($totalSisaBphAdmin, 0, ',', '.') }}
                </div>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5 truncate"
                    title="Sisa di BPH: Rp {{ number_format($totalSisaDiBph, 0, ',', '.') }} | Sisa di Admin: Rp {{ number_format($totalSisaDiAdmin, 0, ',', '.') }}">
                    BPH: <strong>Rp {{ number_format($totalSisaDiBph, 0, ',', '.') }}</strong> &bull; Admin: <strong>Rp {{ number_format($totalSisaDiAdmin, 0, ',', '.') }}</strong>
                </p>
            </div>
        </div>

        <!-- Tabel Rincian per Petugas BPH & Admin -->
        <div class="overflow-x-auto mt-4">
            <table class="w-full text-left border-collapse text-xs">
                <thead>
                    <tr
                        class="border-b border-zinc-200/80 dark:border-zinc-800/80 text-zinc-500 dark:text-zinc-400 uppercase tracking-wider font-extrabold text-[10px]">
                        <th class="py-2.5 px-3 text-center w-10">No</th>
                        <th class="py-2.5 px-3">Petugas BPH / Admin</th>
                        <th class="py-2.5 px-3">Jabatan</th>
                        <th class="py-2.5 px-3 text-center">Transaksi</th>
                        <th class="py-2.5 px-3 text-right">Tagihan Masuk (Sah)</th>
                        <th class="py-2.5 px-3 text-right text-blue-600 dark:text-blue-400">Distribusi Anggaran</th>
                        @if ($totalTarikKasSemua > 0)
                            <th class="py-2.5 px-3 text-right text-emerald-600 dark:text-emerald-400">Refund Kas</th>
                        @endif
                        <th class="py-2.5 px-3 text-right font-black text-teal-600 dark:text-teal-400">Sisa Uang di Tangan</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-zinc-100 dark:divide-zinc-800/60 font-medium text-zinc-800 dark:text-zinc-200">
                    @forelse ($semuaKasirRows as $idx => $kasir)
                        <tr class="hover:bg-zinc-50/50 dark:hover:bg-zinc-800/30 transition-colors">
                            <td class="py-2.5 px-3 text-center font-bold text-zinc-400">{{ $idx + 1 }}</td>
                            <td class="py-2.5 px-3 font-bold text-zinc-900 dark:text-white">{{ $kasir['nama'] }}</td>
                            <td class="py-2.5 px-3">
                                <span
                                    class="px-2 py-0.5 rounded-md text-[10px] font-bold uppercase border {{ $kasir['is_admin'] ? 'bg-purple-500/10 text-purple-600 dark:text-purple-400 border-purple-500/20' : 'bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 border-emerald-500/20' }}">
                                    {{ $kasir['jabatan'] }}
                                </span>
                            </td>
                            <td class="py-2.5 px-3 text-center font-semibold text-zinc-600 dark:text-zinc-300">
                                {{ $kasir['total_transaksi'] }} trx
                            </td>
                            <td class="py-2.5 px-3 text-right font-bold text-zinc-900 dark:text-white">
                                Rp {{ number_format($kasir['nominal_sah'], 0, ',', '.') }}
                            </td>
                            <td class="py-2.5 px-3 text-right font-bold text-blue-600 dark:text-blue-400">
                                @if ($kasir['distribusi_keluar'] > 0)
                                    &minus; Rp {{ number_format($kasir['distribusi_keluar'], 0, ',', '.') }}
                                @else
                                    <span class="text-zinc-400">Rp 0</span>
                                @endif
                            </td>
                            @if ($totalTarikKasSemua > 0)
                                <td class="py-2.5 px-3 text-right font-bold text-emerald-600 dark:text-emerald-400">
                                    @if ($kasir['tarik_kas_masuk'] > 0)
                                        + Rp {{ number_format($kasir['tarik_kas_masuk'], 0, ',', '.') }}
                                    @else
                                        <span class="text-zinc-400">Rp 0</span>
                                    @endif
                                </td>
                            @endif
                            <td class="py-2.5 px-3 text-right font-black {{ $kasir['sisa_uang'] >= 0 ? 'text-teal-600 dark:text-teal-400' : 'text-rose-600 dark:text-rose-400' }}">
                                Rp {{ number_format($kasir['sisa_uang'], 0, ',', '.') }}
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="{{ $totalTarikKasSemua > 0 ? 8 : 7 }}" class="py-5 text-center text-zinc-400 text-xs">
                                Belum ada transaksi pembayaran tagihan Ikhtibar pada tahun pelajaran ini.
                            </td>
                        </tr>
                    @endforelse
                </tbody>
                @if ($semuaKasirRows->isNotEmpty())
                    <tfoot>
                        <tr class="border-t border-zinc-200 dark:border-zinc-700 bg-emerald-50/50 dark:bg-emerald-950/20 font-bold">
                            <td colspan="3" class="py-2 px-3 text-right uppercase text-[10px] tracking-wider text-emerald-700 dark:text-emerald-400">
                                Subtotal Petugas BPH:
                            </td>
                            <td class="py-2 px-3 text-center text-zinc-800 dark:text-zinc-200">
                                {{ $trxLewatBph }} trx
                            </td>
                            <td class="py-2 px-3 text-right text-zinc-900 dark:text-white">
                                Rp {{ number_format($totalLewatBph, 0, ',', '.') }}
                            </td>
                            <td class="py-2 px-3 text-right text-blue-600 dark:text-blue-400">
                                &minus; Rp {{ number_format($totalDistribusiBph, 0, ',', '.') }}
                            </td>
                            @if ($totalTarikKasSemua > 0)
                                <td class="py-2 px-3 text-right text-emerald-600 dark:text-emerald-400">
                                    + Rp {{ number_format($totalTarikKasBph, 0, ',', '.') }}
                                </td>
                            @endif
                            <td class="py-2 px-3 text-right font-black text-emerald-700 dark:text-emerald-300">
                                Rp {{ number_format($totalSisaDiBph, 0, ',', '.') }}
                            </td>
                        </tr>
                        <tr class="border-t-2 border-zinc-200 dark:border-zinc-700 bg-zinc-50/80 dark:bg-zinc-800/40 font-black">
                            <td colspan="3" class="py-2.5 px-3 text-right uppercase text-[10px] tracking-wider text-zinc-700 dark:text-zinc-200">
                                Total Keseluruhan (BPH + Admin):
                            </td>
                            <td class="py-2.5 px-3 text-center text-zinc-900 dark:text-white">
                                {{ $trxLewatBph + $trxAdmin }} trx
                            </td>
                            <td class="py-2.5 px-3 text-right text-zinc-900 dark:text-white">
                                Rp {{ number_format($totalPenerimaanSah, 0, ',', '.') }}
                            </td>
                            <td class="py-2.5 px-3 text-right text-blue-600 dark:text-blue-400">
                                &minus; Rp {{ number_format($totalDistribusiSemua, 0, ',', '.') }}
                            </td>
                            @if ($totalTarikKasSemua > 0)
                                <td class="py-2.5 px-3 text-right text-emerald-600 dark:text-emerald-400">
                                    + Rp {{ number_format($totalTarikKasSemua, 0, ',', '.') }}
                                </td>
                            @endif
                            <td class="py-2.5 px-3 text-right {{ $totalSisaBphAdmin >= 0 ? 'text-teal-600 dark:text-teal-400' : 'text-rose-600 dark:text-rose-400' }}">
                                Rp {{ number_format($totalSisaBphAdmin, 0, ',', '.') }}
                            </td>
                        </tr>
                    </tfoot>
                @endif
            </table>
        </div>
    </div>

    <!-- Data Grid Container -->
    <div id="data-grid-container" class="relative z-10">
        @include('ikhtibar.spj.list', [
            'spjList' => $spjList,
            'kegiatan' => $kegiatan,
            'divisis' => $divisis,
            'selectedTahunId' => $selectedTahunId,
            'totalFilteredSpj' => $totalFilteredSpj,
            'perPage' => $perPage,
        ])
    </div>

    <script>
        (function () {
            let spjSearchTimer = null;

            function loadSpjCard(url, pushHistory = true) {
                const container = document.getElementById('data-grid-container');
                if (!container) return;

                container.style.opacity = '0.6';
                $.get(url)
                    .done(function (html) {
                        container.innerHTML = html;
                        container.style.opacity = '1';
                        if (pushHistory && window.history && window.history.replaceState) {
                            window.history.replaceState({}, '', url);
                        }
                    })
                    .fail(function () {
                        container.style.opacity = '1';
                        window.location.href = url;
                    });
            }

            window.submitSpjFilterForm = function (resetPage = true) {
                const form = document.getElementById('spjCardFilterForm');
                if (!form) return;

                const params = new URLSearchParams(new FormData(form));
                if (resetPage) {
                    params.delete('page');
                }
                // Bersihkan parameter kosong agar URL rapi
                for (const [k, v] of [...params.entries()]) {
                    if (v === '' || v === null) {
                        params.delete(k);
                    }
                }
                const query = params.toString();
                const targetUrl = form.getAttribute('action') + (query ? '?' + query : '');
                loadSpjCard(targetUrl, true);
            };

            window.debounceSpjSearch = function () {
                clearTimeout(spjSearchTimer);
                spjSearchTimer = setTimeout(function () {
                    window.submitSpjFilterForm(true);
                }, 380);
            };

            window.resetSpjFilter = function () {
                const form = document.getElementById('spjCardFilterForm');
                if (!form) return;
                const tahunId = form.querySelector('input[name="tahun_pelajaran_id"]')?.value || '';
                const baseUrl = form.getAttribute('action') + (tahunId ? '?tahun_pelajaran_id=' + encodeURIComponent(tahunId) : '');
                loadSpjCard(baseUrl, true);
            };

            // Tangkap klik pagination di dalam card SPJ secara AJAX tanpa reload seluruh halaman
            $(document).on('click', '#data-grid-container .spj-pagination a', function (e) {
                const href = $(this).attr('href');
                if (!href || href === '#') return;
                e.preventDefault();
                loadSpjCard(href, true);
                const target = document.getElementById('data-grid-container');
                if (target) {
                    target.scrollIntoView({ behavior: 'smooth', block: 'start' });
                }
            });

            // Tangkap submit form filter (misal tekan Enter di kolom pencarian)
            $(document).on('submit', '#spjCardFilterForm', function (e) {
                e.preventDefault();
                window.submitSpjFilterForm(true);
            });
        })();
    </script>
</x-app-layout>
