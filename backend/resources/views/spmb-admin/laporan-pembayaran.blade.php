@section('title', 'Laporan Pembayaran SPMB')

<x-app-layout>
    <!-- Header Page -->
    <div class="mb-6 md:mb-8 flex flex-col md:flex-row md:items-center justify-between gap-4 relative z-20">
        <div class="flex items-center gap-3.5">
            <div
                class="w-10 h-10 rounded-2xl bg-emerald-500/15 text-emerald-600 dark:bg-emerald-500/20 dark:text-emerald-400 flex items-center justify-center border border-emerald-500/25 shrink-0">
                <i class="bi bi-cash-stack text-lg"></i>
            </div>
            <div>
                <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight">
                    Laporan Pembayaran SPMB
                </h2>
                <p class="text-xs font-bold text-zinc-500 dark:text-zinc-400 mt-0.5 uppercase tracking-wider">
                    Rekapitulasi & Verifikasi Biaya Pendaftaran Murid Baru Per Tahun Pelajaran
                </p>
            </div>
        </div>

        <!-- Tombol Aksi Header -->
        <div class="flex items-center gap-2.5 flex-wrap">
            <a href="{{ route('spmb-admin.index', ['tahun_pelajaran_id' => $tahunId]) }}"
                class="m3-btn-secondary h-10 px-4 text-xs font-black gap-2">
                <i class="bi bi-arrow-left text-xs"></i>
                <span>Data Pendaftar</span>
            </a>

            <a href="{{ route('spmb-admin.laporan-pembayaran.cetak', request()->query()) }}" target="_blank"
                class="m3-btn-primary h-10 px-4 text-xs font-black shadow-sm gap-2">
                <i class="bi bi-printer-fill text-xs"></i>
                <span>Cetak Laporan (A4)</span>
            </a>

            <a href="{{ route('spmb-admin.laporan-pembayaran.export-excel', request()->query()) }}"
                class="m3-btn-secondary h-10 px-3.5 text-xs font-black gap-1.5" title="Export ke Excel">
                <i class="bi bi-file-earmark-excel-fill text-emerald-600"></i>
                <span>Excel</span>
            </a>
        </div>
    </div>

    <!-- Banner Master Tarif SPMB Tahun Pelajaran Terpilih -->
    @if ($masterSpmbTagihans->isNotEmpty())
        <div
            class="m3-glass-card p-3.5 sm:p-4 mb-6 border-primary/20 bg-primary/5 dark:bg-primary-dark/10 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div class="flex items-start sm:items-center gap-3">
                <div
                    class="w-9 h-9 rounded-xl bg-primary/15 text-primary dark:text-primary-dark flex items-center justify-center shrink-0">
                    <i class="bi bi-receipt-cutoff text-base"></i>
                </div>
                <div class="text-xs">
                    <span class="font-black text-zinc-900 dark:text-white uppercase tracking-wide block">
                        Acuan Tarif SPMB • {{ $tahunTerpilih->nama_hijriyah ?? '-' }}
                        ({{ $tahunTerpilih->nama_masehi ?? '-' }})
                    </span>
                    <div class="flex flex-wrap items-center gap-2 mt-1">
                        @foreach ($masterSpmbTagihans as $m)
                            <span
                                class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-white/80 dark:bg-zinc-900/80 border border-zinc-200 dark:border-zinc-700 text-zinc-700 dark:text-zinc-200">
                                <span class="font-mono font-black text-primary dark:text-primary-dark">{{ $m->kode_tagihan }}</span>
                                <span>{{ $m->nama_tagihan }}</span>
                                @if ($m->level)
                                    <span class="text-zinc-400">({{ $m->level->nama_level }})</span>
                                @else
                                    <span class="text-zinc-400">(Semua Jenjang)</span>
                                @endif
                                <span class="font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    Rp {{ number_format($m->nominal, 0, ',', '.') }}
                                </span>
                            </span>
                        @endforeach
                    </div>
                </div>
            </div>
            <a href="{{ route('pengaturan-tagihan.index') }}"
                class="m3-btn-secondary h-8 px-3 text-[11px] font-bold gap-1.5 shrink-0 self-start sm:self-center">
                <i class="bi bi-sliders"></i>
                <span>Atur Tarif</span>
            </a>
        </div>
    @else
        <div
            class="m3-glass-card p-4 mb-6 border-amber-500/30 bg-amber-500/5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div class="flex items-center gap-3 text-xs">
                <div
                    class="w-9 h-9 rounded-xl bg-amber-500/20 text-amber-600 dark:text-amber-400 flex items-center justify-center shrink-0">
                    <i class="bi bi-exclamation-triangle-fill text-base"></i>
                </div>
                <div>
                    <span class="font-black text-amber-700 dark:text-amber-400 block">
                        Tarif SPMB Belum Diatur untuk Tahun Pelajaran Ini
                    </span>
                    <span class="text-zinc-600 dark:text-zinc-300">
                        Tambahkan master tagihan dengan <strong>Kode Tagihan diawali "SPMB"</strong> (mis. <code>SPMB26</code>)
                        di menu Pengaturan Tagihan agar nominal otomatis terhitung.
                    </span>
                </div>
            </div>
            <a href="{{ route('pengaturan-tagihan.index') }}"
                class="m3-btn-primary h-8 px-3.5 text-[11px] font-black gap-1.5 shrink-0 self-start sm:self-center">
                <i class="bi bi-plus-lg"></i>
                <span>Pengaturan Tagihan</span>
            </a>
        </div>
    @endif

    <!-- KPI Ringkasan Keuangan SPMB -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3.5 md:gap-4 mb-6">
        <!-- Total Target Tagihan -->
        <div class="m3-glass-card p-4 sm:p-5 flex flex-col justify-between">
            <div class="flex items-start justify-between gap-2">
                <div>
                    <span class="text-[10px] font-black uppercase tracking-wider text-zinc-400 block">
                        Total Target Biaya SPMB
                    </span>
                    <span class="text-xl sm:text-2xl font-black text-zinc-900 dark:text-white mt-1 block font-mono">
                        Rp {{ number_format($summary['total_target'], 0, ',', '.') }}
                    </span>
                </div>
                <div
                    class="w-10 h-10 rounded-2xl bg-blue-500/10 text-blue-600 dark:bg-blue-500/20 dark:text-blue-400 flex items-center justify-center text-base border border-blue-500/20 shrink-0">
                    <i class="bi bi-wallet2"></i>
                </div>
            </div>
            <div class="mt-3 pt-2.5 border-t border-zinc-200/70 dark:border-zinc-800 flex items-center justify-between text-[11px]">
                <span class="text-zinc-500 font-semibold">{{ $summary['total_aktif'] }} pendaftar aktif</span>
                <span class="font-mono font-black text-emerald-600 dark:text-emerald-400">
                    {{ number_format($summary['persentase_lunas'], 1) }}% tercapai
                </span>
            </div>
            <div class="w-full h-1.5 bg-zinc-200/80 dark:bg-zinc-800 rounded-full overflow-hidden mt-1.5">
                <div class="h-full bg-emerald-500 rounded-full transition-all"
                    style="width: {{ min(100, max(0, $summary['persentase_lunas'])) }}%"></div>
            </div>
        </div>

        <!-- Total Terkumpul / Lunas -->
        <div class="m3-glass-card p-4 sm:p-5 border-emerald-500/30 bg-emerald-500/5 flex flex-col justify-between">
            <div class="flex items-start justify-between gap-2">
                <div>
                    <span class="text-[10px] font-black uppercase tracking-wider text-emerald-600 dark:text-emerald-400 block">
                        Terkumpul (Lunas)
                    </span>
                    <span class="text-xl sm:text-2xl font-black text-emerald-600 dark:text-emerald-400 mt-1 block font-mono">
                        Rp {{ number_format($summary['nominal_lunas'], 0, ',', '.') }}
                    </span>
                </div>
                <div
                    class="w-10 h-10 rounded-2xl bg-emerald-500/20 text-emerald-600 dark:text-emerald-400 flex items-center justify-center text-base border border-emerald-500/30 shrink-0">
                    <i class="bi bi-check-circle-fill"></i>
                </div>
            </div>
            <div class="mt-3 pt-2.5 border-t border-emerald-500/20 flex items-center justify-between text-[11px]">
                <span class="text-emerald-700 dark:text-emerald-300 font-bold">
                    {{ $summary['jumlah_lunas'] }} pendaftar lunas
                </span>
                <span class="text-[10px] font-bold uppercase text-emerald-600/80 dark:text-emerald-400/80">
                    Terverifikasi
                </span>
            </div>
        </div>

        <!-- Belum Lunas / Piutang -->
        <div class="m3-glass-card p-4 sm:p-5 border-amber-500/30 bg-amber-500/5 flex flex-col justify-between">
            <div class="flex items-start justify-between gap-2">
                <div>
                    <span class="text-[10px] font-black uppercase tracking-wider text-amber-600 dark:text-amber-400 block">
                        Belum Lunas (Piutang)
                    </span>
                    <span class="text-xl sm:text-2xl font-black text-amber-600 dark:text-amber-400 mt-1 block font-mono">
                        Rp {{ number_format($summary['nominal_belum_lunas'], 0, ',', '.') }}
                    </span>
                </div>
                <div
                    class="w-10 h-10 rounded-2xl bg-amber-500/20 text-amber-600 dark:text-amber-400 flex items-center justify-center text-base border border-amber-500/30 shrink-0">
                    <i class="bi bi-hourglass-split"></i>
                </div>
            </div>
            <div class="mt-3 pt-2.5 border-t border-amber-500/20 flex items-center justify-between text-[11px]">
                <span class="text-amber-700 dark:text-amber-300 font-bold">
                    {{ $summary['jumlah_belum_lunas'] }} belum bayar
                </span>
                <span class="text-[10px] font-bold uppercase text-amber-600/80 dark:text-amber-400/80">
                    Menunggu Pelunasan
                </span>
            </div>
        </div>

        <!-- Bebas / Gratis & Ditolak -->
        <div class="m3-glass-card p-4 sm:p-5 flex flex-col justify-between">
            <div class="flex items-start justify-between gap-2">
                <div>
                    <span class="text-[10px] font-black uppercase tracking-wider text-zinc-400 block">
                        Bebas Biaya / Gratis
                    </span>
                    <span class="text-xl sm:text-2xl font-black text-zinc-900 dark:text-white mt-1 block font-mono">
                        {{ $summary['jumlah_gratis'] }} <span class="text-xs font-bold text-zinc-400">Murid</span>
                    </span>
                </div>
                <div
                    class="w-10 h-10 rounded-2xl bg-sky-500/10 text-sky-600 dark:bg-sky-500/20 dark:text-sky-400 flex items-center justify-center text-base border border-sky-500/20 shrink-0">
                    <i class="bi bi-gift-fill"></i>
                </div>
            </div>
            <div class="mt-3 pt-2.5 border-t border-zinc-200/70 dark:border-zinc-800 flex items-center justify-between text-[11px]">
                <span class="text-zinc-500 font-semibold">Total pendaftar: {{ $summary['total_pendaftar'] }}</span>
                @if ($summary['total_ditolak'] > 0)
                    <span class="font-bold text-rose-500">{{ $summary['total_ditolak'] }} ditolak</span>
                @else
                    <span class="font-bold text-zinc-400">0 ditolak</span>
                @endif
            </div>
        </div>
    </div>

    <!-- Rekapitulasi Per Jenjang / Level -->
    @if ($rekapLevel->isNotEmpty())
        <div class="m3-glass-card overflow-hidden mb-6">
            <div class="px-4 py-3.5 border-b border-zinc-200/80 dark:border-zinc-800 flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <i class="bi bi-bar-chart-steps text-primary dark:text-primary-dark"></i>
                    <h3 class="text-xs font-black uppercase tracking-wider text-zinc-800 dark:text-zinc-100">
                        Rekapitulasi Pembayaran Per Jenjang / Level
                    </h3>
                </div>
                <span class="text-[10px] font-bold text-zinc-400">Pendaftar aktif (Diterima & Menunggu Verifikasi)</span>
            </div>
            <div class="overflow-x-auto">
                <table class="w-full text-left text-xs">
                    <thead>
                        <tr
                            class="border-b border-zinc-200/80 dark:border-zinc-800 bg-zinc-50/50 dark:bg-zinc-900/50 text-[10px] font-black text-zinc-400 uppercase tracking-wider">
                            <th class="py-2.5 px-4">Jenjang / Level</th>
                            <th class="py-2.5 px-3 text-center">Pendaftar</th>
                            <th class="py-2.5 px-3 text-center">Lunas</th>
                            <th class="py-2.5 px-3 text-center">Belum Lunas</th>
                            <th class="py-2.5 px-3 text-center">Gratis</th>
                            <th class="py-2.5 px-4 text-right">Terkumpul</th>
                            <th class="py-2.5 px-4 text-right">Sisa Piutang</th>
                            <th class="py-2.5 px-4 text-right w-36">Capaian</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60">
                        @foreach ($rekapLevel as $rk)
                            <tr class="hover:bg-zinc-50/80 dark:hover:bg-zinc-800/40">
                                <td class="py-2.5 px-4">
                                    <span class="font-black text-zinc-900 dark:text-white">{{ $rk['nama_level'] }}</span>
                                    @if ($rk['nama_tingkat'])
                                        <span class="text-[10px] text-zinc-400 ml-1">({{ $rk['nama_tingkat'] }})</span>
                                    @endif
                                </td>
                                <td class="py-2.5 px-3 text-center font-mono font-bold text-zinc-700 dark:text-zinc-200">
                                    {{ $rk['total'] }}
                                </td>
                                <td class="py-2.5 px-3 text-center font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    {{ $rk['lunas'] }}
                                </td>
                                <td class="py-2.5 px-3 text-center font-mono font-black text-amber-600 dark:text-amber-400">
                                    {{ $rk['belum_lunas'] }}
                                </td>
                                <td class="py-2.5 px-3 text-center font-mono font-bold text-sky-600 dark:text-sky-400">
                                    {{ $rk['gratis'] }}
                                </td>
                                <td class="py-2.5 px-4 text-right font-mono font-black text-emerald-600 dark:text-emerald-400">
                                    Rp {{ number_format($rk['terkumpul'], 0, ',', '.') }}
                                </td>
                                <td class="py-2.5 px-4 text-right font-mono font-bold text-amber-600 dark:text-amber-400">
                                    Rp {{ number_format($rk['piutang'], 0, ',', '.') }}
                                </td>
                                <td class="py-2.5 px-4 text-right">
                                    <div class="flex items-center justify-end gap-2">
                                        <div class="w-16 h-1.5 bg-zinc-200 dark:bg-zinc-800 rounded-full overflow-hidden">
                                            <div class="h-full bg-emerald-500 rounded-full"
                                                style="width: {{ min(100, max(0, $rk['persen'])) }}%"></div>
                                        </div>
                                        <span class="font-mono text-[11px] font-black text-zinc-700 dark:text-zinc-200 w-10 text-right">
                                            {{ number_format($rk['persen'], 0) }}%
                                        </span>
                                    </div>
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    @endif

    <!-- Filter & Search Bar -->
    <div class="m3-glass-card p-4 mb-6">
        <form action="{{ route('spmb-admin.laporan-pembayaran') }}" method="GET"
            class="grid grid-cols-1 sm:grid-cols-12 gap-3">
            <!-- Tahun Pelajaran -->
            <div class="sm:col-span-3">
                <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1 ml-0.5">
                    Tahun Pelajaran
                </label>
                <select name="tahun_pelajaran_id" class="m3-input-glass w-full text-xs font-bold"
                    onchange="this.form.submit()">
                    @foreach ($daftarTahun as $tp)
                        <option value="{{ $tp->id }}" {{ $tahunId == $tp->id ? 'selected' : '' }}>
                            {{ $tp->nama_hijriyah }} ({{ $tp->nama_masehi }}) {{ $tp->is_active ? '• [Aktif]' : '' }}
                        </option>
                    @endforeach
                </select>
            </div>

            <!-- Status Pembayaran -->
            <div class="sm:col-span-2">
                <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1 ml-0.5">
                    Status Bayar
                </label>
                <select name="status_pembayaran" class="m3-input-glass w-full text-xs font-bold"
                    onchange="this.form.submit()">
                    <option value="Semua" {{ $statusPembayaran == 'Semua' ? 'selected' : '' }}>Semua Status</option>
                    <option value="Lunas" {{ $statusPembayaran == 'Lunas' ? 'selected' : '' }}>Lunas</option>
                    <option value="Belum Lunas" {{ $statusPembayaran == 'Belum Lunas' ? 'selected' : '' }}>Belum Lunas</option>
                    <option value="Gratis" {{ $statusPembayaran == 'Gratis' ? 'selected' : '' }}>Bebas / Gratis</option>
                </select>
            </div>

            <!-- Status Pendaftaran -->
            <div class="sm:col-span-2">
                <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1 ml-0.5">
                    Status Daftar
                </label>
                <select name="status_pendaftaran" class="m3-input-glass w-full text-xs font-bold"
                    onchange="this.form.submit()">
                    <option value="Semua" {{ $statusPendaftaran == 'Semua' ? 'selected' : '' }}>Semua</option>
                    <option value="Diterima" {{ $statusPendaftaran == 'Diterima' ? 'selected' : '' }}>Diterima</option>
                    <option value="Menunggu Verifikasi" {{ $statusPendaftaran == 'Menunggu Verifikasi' ? 'selected' : '' }}>Menunggu</option>
                    <option value="Ditolak" {{ $statusPendaftaran == 'Ditolak' ? 'selected' : '' }}>Ditolak</option>
                </select>
            </div>

            <!-- Jenjang / Level -->
            <div class="sm:col-span-2">
                <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1 ml-0.5">
                    Jenjang / Level
                </label>
                <select name="level_id" class="m3-input-glass w-full text-xs font-bold" onchange="this.form.submit()">
                    <option value="">Semua Level</option>
                    @foreach ($levels as $lvl)
                        <option value="{{ $lvl->id }}" {{ $levelId == $lvl->id ? 'selected' : '' }}>
                            {{ $lvl->nama_level }}
                        </option>
                    @endforeach
                </select>
            </div>

            <!-- Pencarian -->
            <div class="sm:col-span-3 flex items-end gap-2">
                <div class="w-full">
                    <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1 ml-0.5">
                        Cari Murid / Kwitansi
                    </label>
                    <input type="text" name="search" value="{{ $search }}"
                        placeholder="Nama / No Reg / NISM / TRX..." class="m3-input-glass w-full text-xs font-bold">
                </div>
                <button type="submit" class="m3-btn-primary h-10 px-3.5 text-xs font-black shrink-0">
                    <i class="bi bi-search"></i>
                </button>
            </div>
        </form>
    </div>

    <!-- Tabel Rincian Pembayaran SPMB -->
    <div class="m3-glass-card overflow-hidden">
        <div class="px-4 py-3 border-b border-zinc-200/80 dark:border-zinc-800 flex flex-wrap items-center justify-between gap-2 text-xs">
            <span class="font-black text-zinc-800 dark:text-zinc-100">
                Rincian Pembayaran Pendaftar ({{ $filteredSummary['count'] }} data)
            </span>
            <div class="flex flex-wrap items-center gap-3 font-mono text-[11px]">
                <span class="text-emerald-600 dark:text-emerald-400 font-black">
                    Terbayar: Rp {{ number_format($filteredSummary['terbayar'], 0, ',', '.') }}
                </span>
                <span class="text-zinc-300 dark:text-zinc-700">|</span>
                <span class="text-amber-600 dark:text-amber-400 font-black">
                    Belum Lunas: Rp {{ number_format($filteredSummary['piutang'], 0, ',', '.') }}
                </span>
            </div>
        </div>

        <div class="overflow-x-auto">
            <table class="w-full text-left text-xs">
                <thead>
                    <tr
                        class="border-b border-zinc-200/80 dark:border-zinc-800 bg-zinc-50/50 dark:bg-zinc-900/50 text-[10px] font-black text-zinc-400 uppercase tracking-wider">
                        <th class="py-3.5 px-4">No. Reg & Tanggal</th>
                        <th class="py-3.5 px-4">Calon Murid & NISM</th>
                        <th class="py-3.5 px-4">Wali & Zonasi</th>
                        <th class="py-3.5 px-4">Jenjang</th>
                        <th class="py-3.5 px-4 text-right">Biaya SPMB</th>
                        <th class="py-3.5 px-4 text-center">Status Bayar</th>
                        <th class="py-3.5 px-4">Kwitansi & Tgl Bayar</th>
                        <th class="py-3.5 px-4 text-right">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60">
                    @forelse ($rows as $item)
                        @php
                            $row = $item['pendaftaran'];
                            $statusBayar = $item['status_pembayaran'];
                            $isDitolak = $row->status_pendaftaran === 'Ditolak';
                            $bayarPayload = [
                                'id' => $row->id,
                                'nomor_pendaftaran' => $row->nomor_pendaftaran,
                                'nama_lengkap' => $row->nama_lengkap,
                                'nism' => $row->nism_diberikan,
                                'status_pembayaran' => $statusBayar,
                                'nominal' => $item['nominal_efektif'] > 0 ? $item['nominal_efektif'] : $item['tarif_master'],
                                'metode' => $item['metode_pembayaran'] ?: 'Tunai',
                                'catatan' => $row->catatan_admin ?? '',
                            ];
                        @endphp
                        <tr class="hover:bg-zinc-50/80 dark:hover:bg-zinc-800/40 transition-colors {{ $isDitolak ? 'opacity-65' : '' }}">
                            <!-- No Reg -->
                            <td class="py-3.5 px-4">
                                <span class="font-mono font-black text-primary dark:text-primary-dark block text-[11px]">
                                    {{ $row->nomor_pendaftaran }}
                                </span>
                                <span class="text-[10px] text-zinc-400 block">
                                    {{ $row->created_at->format('d/m/Y H:i') }}
                                </span>
                            </td>

                            <!-- Calon Murid & NISM -->
                            <td class="py-3.5 px-4">
                                <div class="font-black text-zinc-900 dark:text-white uppercase">
                                    {{ $row->nama_lengkap }}
                                </div>
                                <div class="flex items-center gap-1.5 mt-0.5 flex-wrap">
                                    @if ($row->nism_diberikan)
                                        <span class="font-mono text-[10px] font-black text-emerald-600 dark:text-emerald-400">
                                            NISM: {{ $row->nism_diberikan }}
                                        </span>
                                    @else
                                        <span class="text-[10px] italic text-zinc-400">Belum ada NISM</span>
                                    @endif
                                    <span class="text-zinc-300 dark:text-zinc-700">•</span>
                                    <span class="text-[10px] font-bold
                                        {{ $row->status_pendaftaran === 'Diterima' ? 'text-emerald-600 dark:text-emerald-400' : ($isDitolak ? 'text-rose-500' : 'text-amber-600 dark:text-amber-400') }}">
                                        {{ $row->status_pendaftaran }}
                                    </span>
                                </div>
                            </td>

                            <!-- Wali & Zonasi -->
                            <td class="py-3.5 px-4">
                                <div class="font-bold text-zinc-800 dark:text-zinc-200">
                                    {{ $row->waliMurid->nama_kepala_keluarga ?? '-' }}
                                </div>
                                <span class="text-[10px] text-zinc-400">
                                    {{ $row->waliMurid->kampung->nama_kampung ?? '-' }}
                                </span>
                            </td>

                            <!-- Jenjang -->
                            <td class="py-3.5 px-4">
                                <span class="font-bold text-zinc-900 dark:text-white block">
                                    {{ $row->level->nama_level ?? '-' }}
                                </span>
                                <span class="text-[10px] text-zinc-400">
                                    {{ $row->level->tingkat->nama_tingkat ?? '' }}
                                </span>
                            </td>

                            <!-- Biaya SPMB -->
                            <td class="py-3.5 px-4 text-right font-mono">
                                @if ($statusBayar === 'Gratis')
                                    <span class="font-bold text-sky-600 dark:text-sky-400">Rp 0</span>
                                    <span class="block text-[10px] text-zinc-400">Bebas biaya</span>
                                @else
                                    <span class="font-black text-zinc-900 dark:text-white">
                                        Rp {{ number_format($item['nominal_efektif'], 0, ',', '.') }}
                                    </span>
                                    @if ($isDitolak)
                                        <span class="block text-[10px] text-rose-500">Ditolak</span>
                                    @endif
                                @endif
                            </td>

                            <!-- Status Pembayaran -->
                            <td class="py-3.5 px-4 text-center">
                                <span
                                    class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-[10px] font-black uppercase tracking-wider
                                    {{ $statusBayar === 'Lunas' ? 'bg-emerald-500/15 text-emerald-700 dark:text-emerald-400 border border-emerald-500/30' : ($statusBayar === 'Gratis' ? 'bg-sky-500/15 text-sky-700 dark:text-sky-400 border border-sky-500/30' : 'bg-amber-500/15 text-amber-700 dark:text-amber-400 border border-amber-500/30') }}">
                                    <i class="bi {{ $statusBayar === 'Lunas' ? 'bi-check-circle-fill' : ($statusBayar === 'Gratis' ? 'bi-gift-fill' : 'bi-clock-fill') }}"></i>
                                    <span>{{ $statusBayar }}</span>
                                </span>
                            </td>

                            <!-- Kwitansi & Tanggal Bayar -->
                            <td class="py-3.5 px-4">
                                @if ($item['no_transaksi'])
                                    <span class="font-mono text-[10px] font-black text-zinc-800 dark:text-zinc-200 block">
                                        {{ $item['no_transaksi'] }}
                                    </span>
                                    <span class="text-[10px] text-zinc-400 block">
                                        {{ $item['tanggal_bayar'] ? \Carbon\Carbon::parse($item['tanggal_bayar'])->format('d/m/Y H:i') : '-' }}
                                        @if ($item['metode_pembayaran'])
                                            • {{ $item['metode_pembayaran'] }}
                                        @endif
                                    </span>
                                @elseif ($statusBayar === 'Lunas')
                                    <span class="text-[10px] font-bold text-emerald-600 dark:text-emerald-400 block">
                                        Lunas (Verifikasi SPMB)
                                    </span>
                                    <span class="text-[10px] text-zinc-400 block">
                                        {{ $item['tanggal_bayar'] ? \Carbon\Carbon::parse($item['tanggal_bayar'])->format('d/m/Y H:i') : '-' }}
                                    </span>
                                @elseif ($statusBayar === 'Gratis')
                                    <span class="text-[10px] italic text-sky-600 dark:text-sky-400">Bebas / Gratis</span>
                                @else
                                    <span class="text-[10px] italic text-zinc-400">Belum ada pembayaran</span>
                                @endif
                            </td>

                            <!-- Aksi -->
                            <td class="py-3.5 px-4 text-right">
                                <div class="flex items-center justify-end gap-1.5">
                                    @if (!$isDitolak)
                                        <button type="button"
                                            data-payload="{{ json_encode($bayarPayload) }}"
                                            onclick="bukaModalUpdateBayar(JSON.parse(this.dataset.payload))"
                                            class="{{ $statusBayar === 'Belum Lunas' ? 'm3-btn-primary' : 'm3-btn-secondary' }} h-8 px-2.5 text-[11px] font-black gap-1"
                                            title="Verifikasi / Ubah Status Pembayaran">
                                            <i class="bi {{ $statusBayar === 'Belum Lunas' ? 'bi-cash-coin' : 'bi-pencil-square' }} text-xs"></i>
                                            <span>{{ $statusBayar === 'Belum Lunas' ? 'Bayar' : 'Edit' }}</span>
                                        </button>
                                    @endif

                                    @if ($item['pembayaran_tagihan_id'])
                                        <a href="{{ route('pembayaran-tagihan.cetak', $item['pembayaran_tagihan_id']) }}"
                                            target="_blank"
                                            class="m3-btn-secondary h-8 w-8 !p-0 inline-flex items-center justify-center text-emerald-600 dark:text-emerald-400"
                                            title="Cetak Kwitansi Kasir Resmi">
                                            <i class="bi bi-receipt text-xs"></i>
                                        </a>
                                    @endif

                                    @if ($row->status_pendaftaran === 'Diterima')
                                        <a href="{{ route('spmb-admin.cetak-diterima', $row->id) }}" target="_blank"
                                            class="m3-btn-secondary h-8 w-8 !p-0 inline-flex items-center justify-center text-zinc-500"
                                            title="Cetak Surat Penerimaan & Kwitansi SPMB">
                                            <i class="bi bi-printer text-xs"></i>
                                        </a>
                                    @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="py-12 text-center text-zinc-400">
                                <div
                                    class="w-12 h-12 rounded-2xl bg-zinc-100 dark:bg-zinc-800/80 flex items-center justify-center mx-auto mb-2 text-zinc-400 text-xl">
                                    <i class="bi bi-inbox"></i>
                                </div>
                                <span class="font-bold text-xs">Belum ada data pembayaran SPMB untuk filter ini.</span>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        @if ($rows && $rows->hasPages())
            <div class="p-4 border-t border-zinc-200/80 dark:border-zinc-800">
                {{ $rows->links() }}
            </div>
        @endif
    </div>

    <!-- ================= MODAL UPDATE / VERIFIKASI PEMBAYARAN SPMB ================= -->
    <div id="modalUpdateBayar"
        class="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4 hidden">
        <div class="m3-glass-card w-full max-w-md p-6 relative">
            <div class="flex items-center justify-between mb-4 border-b border-zinc-200 dark:border-zinc-800 pb-3">
                <div class="flex items-center gap-2">
                    <div
                        class="w-8 h-8 rounded-xl bg-emerald-500/15 text-emerald-600 dark:text-emerald-400 flex items-center justify-center">
                        <i class="bi bi-cash-coin"></i>
                    </div>
                    <div>
                        <h3 class="text-sm font-black text-zinc-900 dark:text-white">Verifikasi Pembayaran SPMB</h3>
                        <span class="text-[10px] font-mono text-zinc-400" id="lblBayarNoReg">-</span>
                    </div>
                </div>
                <button type="button" onclick="tutupModalUpdateBayar()"
                    class="text-zinc-400 hover:text-zinc-700 dark:hover:text-zinc-200">
                    <i class="bi bi-x-lg text-sm"></i>
                </button>
            </div>

            <form id="formUpdateBayar" method="POST" class="space-y-4">
                @csrf

                <div
                    class="p-3 rounded-2xl bg-zinc-50 dark:bg-zinc-900 border border-zinc-200 dark:border-zinc-800 text-xs">
                    <span class="text-[10px] font-bold text-zinc-400 uppercase block">Calon Murid</span>
                    <span class="font-black text-zinc-900 dark:text-white uppercase" id="lblBayarNama">-</span>
                    <span class="text-[10px] font-mono text-emerald-600 dark:text-emerald-400 block mt-0.5"
                        id="lblBayarNism"></span>
                </div>

                <div>
                    <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1">
                        Status Pembayaran <span class="text-rose-500">*</span>
                    </label>
                    <select name="status_pembayaran" id="inpStatusBayar"
                        class="m3-input-glass w-full text-xs font-bold" onchange="toggleBayarFields()">
                        <option value="Lunas">Lunas (Sudah Membayar)</option>
                        <option value="Belum Lunas">Belum Lunas</option>
                        <option value="Gratis">Bebas Biaya / Gratis</option>
                    </select>
                </div>

                <div id="boxNominalBayar">
                    <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1">
                        Nominal Biaya SPMB (Rp)
                    </label>
                    <input type="number" name="nominal_biaya" id="inpNominalBayar" min="0" step="1000"
                        class="m3-input-glass w-full text-xs font-mono font-black">
                </div>

                <div id="boxDetailLunas" class="grid grid-cols-2 gap-3">
                    <div>
                        <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1">
                            Metode Pembayaran
                        </label>
                        <select name="metode_pembayaran" id="inpMetodeBayar"
                            class="m3-input-glass w-full text-xs font-bold">
                            <option value="Tunai">Tunai</option>
                            <option value="Transfer">Transfer</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1">
                            Tanggal Bayar
                        </label>
                        <input type="date" name="tanggal_bayar" id="inpTanggalBayar"
                            value="{{ now()->format('Y-m-d') }}"
                            class="m3-input-glass w-full text-xs font-bold">
                    </div>
                </div>

                <div>
                    <label class="block text-[10px] font-black text-zinc-400 uppercase tracking-wider mb-1">
                        Catatan Admin (Opsional)
                    </label>
                    <textarea name="catatan_admin" id="inpCatatanBayar" rows="2"
                        placeholder="Catatan pembayaran, bukti transfer, atau alasan gratis..."
                        class="m3-input-glass w-full text-xs font-semibold"></textarea>
                </div>

                <div class="flex justify-end gap-2 pt-3 border-t border-zinc-200 dark:border-zinc-800">
                    <button type="button" onclick="tutupModalUpdateBayar()"
                        class="m3-btn-secondary h-10 px-4 text-xs font-bold">
                        Batal
                    </button>
                    <button type="submit" class="m3-btn-primary h-10 px-5 text-xs font-black gap-1.5">
                        <i class="bi bi-check2-circle"></i>
                        <span>Simpan Status</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    @push('script')
        <script>
            window.toggleBayarFields = function() {
                const status = document.getElementById('inpStatusBayar').value;
                const boxNominal = document.getElementById('boxNominalBayar');
                const boxLunas = document.getElementById('boxDetailLunas');

                if (status === 'Gratis') {
                    boxNominal.classList.add('hidden');
                    boxLunas.classList.add('hidden');
                } else if (status === 'Belum Lunas') {
                    boxNominal.classList.remove('hidden');
                    boxLunas.classList.add('hidden');
                } else {
                    boxNominal.classList.remove('hidden');
                    boxLunas.classList.remove('hidden');
                }
            };

            window.bukaModalUpdateBayar = function(payload) {
                document.getElementById('lblBayarNoReg').innerText = `No. Reg: ${payload.nomor_pendaftaran}`;
                document.getElementById('lblBayarNama').innerText = payload.nama_lengkap;
                document.getElementById('lblBayarNism').innerText = payload.nism
                    ? `NISM: ${payload.nism} (Sinkron otomatis ke Kwitansi Keuangan)`
                    : 'Calon murid belum diterbitkan NISM';
                document.getElementById('inpStatusBayar').value = payload.status_pembayaran === 'Belum Lunas'
                    ? 'Lunas'
                    : payload.status_pembayaran;
                document.getElementById('inpNominalBayar').value = payload.nominal || 0;
                document.getElementById('inpMetodeBayar').value = payload.metode || 'Tunai';
                document.getElementById('inpCatatanBayar').value = payload.catatan || '';
                document.getElementById('formUpdateBayar').action =
                    `{{ url('spmb-admin') }}/${payload.id}/update-pembayaran`;

                toggleBayarFields();
                document.getElementById('modalUpdateBayar').classList.remove('hidden');
            };

            window.tutupModalUpdateBayar = function() {
                document.getElementById('modalUpdateBayar').classList.add('hidden');
            };
        </script>
    @endpush
</x-app-layout>
