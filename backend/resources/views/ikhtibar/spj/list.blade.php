@php
    $hasActiveSpjFilter = request()->filled('divisi_id')
        || request()->filled('metode_pembayaran')
        || request()->filled('status_nota')
        || request()->filled('search');
    $currentPerPage = $perPage ?? (int) request('per_page', 10);
    $totalFilteredNominal = isset($totalFilteredSpj) ? (float) $totalFilteredSpj : (float) $spjList->sum('nominal');
    $totalItemSpj = method_exists($spjList, 'total') ? $spjList->total() : $spjList->count();
    $startNumber = method_exists($spjList, 'firstItem') && $spjList->firstItem() ? $spjList->firstItem() : 1;
@endphp

<div class="p-5 md:p-6 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-zinc-200/80 dark:border-zinc-800/80 shadow-sm">
    <!-- Card Header -->
    <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 pb-4 border-b border-zinc-100 dark:border-zinc-800">
        <div>
            <div class="flex items-center gap-2 flex-wrap">
                <h3 class="text-base font-black text-zinc-900 dark:text-white tracking-tight flex items-center gap-2">
                    <i class="bi bi-receipt-cutoff text-primary"></i>
                    Daftar Surat Pertanggungjawaban (SPJ) Belanja
                </h3>
                <span class="px-2 py-0.5 rounded-full text-[10px] font-black uppercase bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 border border-zinc-200/80 dark:border-zinc-700/60">
                    {{ $totalItemSpj }} Data
                </span>
            </div>
            <p class="text-xs text-zinc-500 dark:text-zinc-400 mt-0.5">
                Pengawasan bukti pengeluaran riil setiap divisi untuk penyusunan Laporan Pertanggungjawaban (LPJ).
            </p>
        </div>
        <div class="text-xs font-bold text-zinc-500 dark:text-zinc-400 shrink-0">
            {{ $hasActiveSpjFilter ? 'Total Terfilter:' : 'Total Belanja SPJ:' }}
            <span class="font-black text-rose-600 dark:text-rose-400">
                Rp {{ number_format($totalFilteredNominal, 0, ',', '.') }}
            </span>
        </div>
    </div>

    <!-- Filter Bar di dalam Card Daftar SPJ Belanja -->
    <form id="spjCardFilterForm" action="{{ route('spj-ikhtibar.index') }}" method="GET"
        class="mt-4 pb-4 border-b border-zinc-100 dark:border-zinc-800 flex flex-col lg:flex-row lg:items-center justify-between gap-2.5">
        <input type="hidden" name="tahun_pelajaran_id" value="{{ $selectedTahunId ?? request('tahun_pelajaran_id') }}">

        <div class="flex flex-col sm:flex-row flex-wrap items-stretch sm:items-center gap-2 flex-1">
            <!-- Pencarian -->
            <div class="relative w-full sm:w-56">
                <input type="text" name="search" value="{{ request('search') }}"
                    oninput="debounceSpjSearch()"
                    placeholder="Cari kode, judul, toko..."
                    class="m3-input-glass w-full text-xs !pl-8">
                <div class="absolute inset-y-0 left-0 pl-2.5 flex items-center pointer-events-none text-zinc-400">
                    <i class="bi bi-search text-xs"></i>
                </div>
            </div>

            <!-- Filter Divisi -->
            <div class="relative w-full sm:w-44">
                <select name="divisi_id" onchange="submitSpjFilterForm(true)"
                    class="m3-input-glass w-full appearance-none cursor-pointer !pr-9 text-xs font-bold">
                    <option value="" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100">Semua Divisi</option>
                    <option value="bph_umum" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ request('divisi_id') === 'bph_umum' ? 'selected' : '' }}>
                        BPH Inti / Umum
                    </option>
                    @foreach (($divisis ?? collect()) as $d)
                        <option value="{{ $d->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ (string) request('divisi_id') === (string) $d->id ? 'selected' : '' }}>
                            {{ $d->nama_divisi }}
                        </option>
                    @endforeach
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            <!-- Filter Metode Pembayaran -->
            <div class="relative w-full sm:w-36">
                <select name="metode_pembayaran" onchange="submitSpjFilterForm(true)"
                    class="m3-input-glass w-full appearance-none cursor-pointer !pr-9 text-xs font-bold">
                    <option value="" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100">Semua Metode</option>
                    <option value="Tunai" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ request('metode_pembayaran') === 'Tunai' ? 'selected' : '' }}>
                        Tunai
                    </option>
                    <option value="Transfer" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ request('metode_pembayaran') === 'Transfer' ? 'selected' : '' }}>
                        Transfer
                    </option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            <!-- Filter Status Nota -->
            <div class="relative w-full sm:w-36">
                <select name="status_nota" onchange="submitSpjFilterForm(true)"
                    class="m3-input-glass w-full appearance-none cursor-pointer !pr-9 text-xs font-bold">
                    <option value="" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100">Semua Nota</option>
                    <option value="ada" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ request('status_nota') === 'ada' ? 'selected' : '' }}>
                        Ada Lampiran
                    </option>
                    <option value="kosong" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ request('status_nota') === 'kosong' ? 'selected' : '' }}>
                        Tanpa Nota
                    </option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            @if ($hasActiveSpjFilter)
                <button type="button" onclick="resetSpjFilter()"
                    class="m3-btn-secondary text-xs !px-3 shrink-0 inline-flex items-center justify-center gap-1.5"
                    title="Reset semua filter SPJ">
                    <i class="bi bi-arrow-counterclockwise text-xs"></i>
                    <span>Reset</span>
                </button>
            @endif
        </div>

        <!-- Pilihan Jumlah Data Per Halaman -->
        <div class="flex items-center gap-2 shrink-0 justify-end">
            <span class="text-[11px] font-bold text-zinc-500 dark:text-zinc-400">Tampil:</span>
            <div class="relative w-24">
                <select name="per_page" onchange="submitSpjFilterForm(true)"
                    class="m3-input-glass w-full appearance-none cursor-pointer !pr-8 text-xs font-bold">
                    @foreach ([10, 15, 25, 50] as $opt)
                        <option value="{{ $opt }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $currentPerPage === $opt ? 'selected' : '' }}>
                            {{ $opt }} / hal
                        </option>
                    @endforeach
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-2.5 pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-[10px] font-bold"></i>
                </div>
            </div>
        </div>
    </form>

    <!-- Tabel SPJ -->
    <div class="overflow-x-auto mt-4">
        <table class="w-full text-left border-collapse text-xs">
            <thead>
                <tr class="border-b border-zinc-200/80 dark:border-zinc-800/80 text-zinc-500 dark:text-zinc-400 uppercase tracking-wider font-extrabold text-[10px]">
                    <th class="py-3 px-3 text-center w-12">No</th>
                    <th class="py-3 px-3">Kode &amp; Nota</th>
                    <th class="py-3 px-3">Divisi &amp; Vendor</th>
                    <th class="py-3 px-3">Judul Pengeluaran / Uraian</th>
                    <th class="py-3 px-3 text-right">Nominal (Rp)</th>
                    <th class="py-3 px-3 text-center">Tgl Nota</th>
                    <th class="py-3 px-3 text-center">Diinput Oleh</th>
                    <th class="py-3 px-3 text-center w-24">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-zinc-100 dark:divide-zinc-800/60 font-medium text-zinc-800 dark:text-zinc-200">
                @forelse ($spjList as $index => $spj)
                    <tr class="hover:bg-zinc-50/50 dark:hover:bg-zinc-800/30 transition-colors">
                        <td class="py-3 px-3 text-center font-bold text-zinc-400">
                            {{ $startNumber + $index }}
                        </td>
                        <td class="py-3 px-3">
                            <div class="flex items-center gap-2">
                                @if ($spj->bukti_nota)
                                    @php $isPdfNota = str_ends_with(strtolower($spj->bukti_nota), '.pdf'); @endphp
                                    <a href="{{ $spj->bukti_nota_url }}" target="_blank"
                                        class="w-8 h-8 rounded-lg bg-zinc-100 dark:bg-zinc-800 border border-zinc-200 dark:border-zinc-700 overflow-hidden shrink-0 flex items-center justify-center hover:opacity-80 transition-opacity"
                                        title="Klik untuk melihat berkas nota asli">
                                        @if ($isPdfNota)
                                            <i class="bi bi-file-earmark-pdf-fill text-rose-500 text-sm"></i>
                                        @else
                                            <img src="{{ $spj->bukti_nota_url }}" alt="Nota" class="w-full h-full object-cover">
                                        @endif
                                    </a>
                                @else
                                    <div class="w-8 h-8 rounded-lg bg-zinc-100 dark:bg-zinc-800 border border-zinc-200 dark:border-zinc-700 flex items-center justify-center shrink-0 text-zinc-400"
                                        title="Tanpa foto nota">
                                        <i class="bi bi-file-earmark-x text-xs"></i>
                                    </div>
                                @endif
                                <div>
                                    <span class="font-mono font-bold text-zinc-900 dark:text-white block">
                                        {{ $spj->kode_spj }}
                                    </span>
                                    <span class="text-[10px] text-zinc-400">
                                        {{ $spj->metode_pembayaran }} &bull; {{ $spj->nama_toko_penerima ?: 'Vendor Umum' }}
                                    </span>
                                </div>
                            </div>
                        </td>
                        <td class="py-3 px-3">
                            <div class="font-bold text-zinc-900 dark:text-white">
                                {{ $spj->divisi?->nama_divisi ?? 'BPH Inti / Umum' }}
                            </div>
                            <div class="text-[10px] text-zinc-400">
                                {{ $spj->nama_toko_penerima ?: '-' }}
                            </div>
                        </td>
                        <td class="py-3 px-3 max-w-xs">
                            <div class="font-bold text-zinc-800 dark:text-zinc-200 truncate" title="{{ $spj->judul_pengeluaran }}">
                                {{ $spj->judul_pengeluaran }}
                            </div>
                            @if ($spj->rincian_item)
                                <div class="text-[10px] text-zinc-400 truncate" title="{{ $spj->rincian_item }}">
                                    {{ $spj->rincian_item }}
                                </div>
                            @endif
                        </td>
                        <td class="py-3 px-3 text-right font-black text-rose-600 dark:text-rose-400">
                            Rp {{ number_format($spj->nominal, 0, ',', '.') }}
                        </td>
                        <td class="py-3 px-3 text-center text-zinc-500 font-mono text-[11px]">
                            {{ $spj->tanggal_nota?->format('d/m/Y') }}
                        </td>
                        <td class="py-3 px-3 text-center">
                            <div class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 font-bold text-[11px] border border-zinc-200/60 dark:border-zinc-700/60">
                                <i class="bi bi-person-fill text-zinc-400"></i>
                                <span>{{ $spj->diinputOleh?->nama_tampil ?? 'Panitia' }}</span>
                            </div>
                            @if ($spj->diinputOleh?->jabatan)
                                <div class="text-[9px] text-zinc-400 mt-0.5">
                                    {{ $spj->diinputOleh->jabatan }}
                                </div>
                            @endif
                        </td>
                        <td class="py-3 px-3 text-center">
                            <div class="flex items-center justify-center gap-1.5">
                                <!-- Edit SPJ -->
                                <a href="{{ route('spj-ikhtibar.edit', $spj->id) }}"
                                    class="action-modal p-1.5 rounded-lg text-zinc-500 hover:text-primary hover:bg-zinc-100 dark:hover:bg-zinc-800 transition-colors"
                                    title="Edit SPJ" data-modal-size="lg">
                                    <i class="bi bi-pencil text-xs"></i>
                                </a>

                                <!-- Hapus SPJ -->
                                <form action="{{ route('spj-ikhtibar.destroy', $spj->id) }}" method="POST"
                                    class="delete-ajax inline">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit"
                                        class="p-1.5 rounded-lg text-zinc-500 hover:text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/40 transition-colors"
                                        title="Hapus SPJ">
                                        <i class="bi bi-trash text-xs"></i>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8" class="py-8 text-center text-zinc-400 text-xs">
                            @if ($hasActiveSpjFilter)
                                Tidak ada data SPJ yang cocok dengan filter yang dipilih.
                            @else
                                Belum ada laporan pengeluaran (SPJ) yang dicatat. Klik <strong>"Input Bukti SPJ"</strong> untuk menambahkan belanja.
                            @endif
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <!-- Pagination Footer -->
    @if (method_exists($spjList, 'hasPages') && $spjList->hasPages())
        <div class="pt-4 mt-4 border-t border-zinc-100 dark:border-zinc-800 spj-pagination">
            {{ $spjList->links('vendor.pagination.custom') }}
        </div>
    @endif
</div>
