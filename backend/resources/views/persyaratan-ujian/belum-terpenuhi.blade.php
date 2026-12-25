@section('title', 'Murid Belum Terpenuhi Syarat Ujian')
<x-app-layout>
    <div class="mb-6 md:mb-8 flex flex-col gap-4 relative z-20">
        <!-- Area Header & Tab Navigasi -->
        <div class="flex flex-col lg:flex-row lg:items-center justify-between gap-3">
            <div>
                <h2
                    class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight transition-colors duration-300">
                    Murid Belum Terpenuhi Syarat Ujian
                </h2>
                <p
                    class="text-[13px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5 transition-colors duration-300">
                    Rekap murid lintas ruangan yang belum memenuhi syarat administrasi ujian
                    @if ($isAdmin)
                        beserta aksi dispensasi masal oleh Administrator.
                    @else
                        untuk monitoring Staff / Pengurus Madrasah.
                    @endif
                </p>
            </div>

            <!-- Tab Navigasi Persyaratan Ujian -->
            <div
                class="inline-flex gap-1.5 p-1 h-10 bg-zinc-100/80 dark:bg-zinc-900/80 rounded-xl border border-zinc-200/80 dark:border-zinc-800 shadow-2xs shrink-0 self-start lg:self-auto">
                <a href="{{ route('persyaratan-ujian.index', ['tahun_id' => $tahunPelajaranId, 'ujian_id' => $selectedUjianId]) }}"
                    class="text-zinc-600 dark:text-zinc-400 hover:text-zinc-900 dark:hover:text-zinc-200 hover:bg-zinc-200/50 dark:hover:bg-zinc-800/50 h-full px-3.5 rounded-lg text-xs font-black transition-all duration-200 whitespace-nowrap flex items-center gap-1.5">
                    <i class="bi bi-door-open text-sm"></i>
                    <span>Per Ruangan</span>
                </a>
                <a href="{{ route('persyaratan-ujian.belum-terpenuhi', ['tahun_id' => $tahunPelajaranId, 'ujian_id' => $selectedUjianId]) }}"
                    class="bg-primary dark:bg-primary-dark text-white dark:text-zinc-900 shadow-2xs h-full px-3.5 rounded-lg text-xs font-black transition-all duration-200 whitespace-nowrap flex items-center gap-1.5">
                    <i class="bi bi-lock-fill text-xs"></i>
                    <span>Belum Terpenuhi &amp; Dispensasi Masal</span>
                </a>
            </div>
        </div>

        <!-- Area Filter Sejajar -->
        <form action="{{ route('persyaratan-ujian.belum-terpenuhi') }}" method="GET" id="formFilterBelumTerpenuhi"
            class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2.5 w-full">

            <!-- Filter Tahun Pelajaran -->
            <div class="relative w-full sm:w-40 group/select">
                <div
                    class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark">
                    <i class="bi bi-calendar3 text-sm"></i>
                </div>
                <select name="tahun_id" onchange="document.getElementById('formFilterBelumTerpenuhi').submit()"
                    class="m3-input-glass w-full !pl-9 !pr-9 appearance-none cursor-pointer">
                    @foreach ($daftarTahun as $tp)
                        <option value="{{ $tp->id }}" {{ (int) $tahunPelajaranId === (int) $tp->id ? 'selected' : '' }}>
                            {{ $tp->nama_hijriyah }}
                        </option>
                    @endforeach
                </select>
                <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            <!-- Filter Ujian -->
            <div class="relative w-full sm:w-48 group/select">
                <div
                    class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark">
                    <i class="bi bi-file-earmark-check text-sm"></i>
                </div>
                <select name="ujian_id" {{ $daftarUjian->isEmpty() ? 'disabled' : '' }}
                    onchange="document.getElementById('formFilterBelumTerpenuhi').submit()"
                    class="m3-input-glass w-full !pl-9 !pr-9 appearance-none cursor-pointer disabled:opacity-50">
                    <option value="">-- Pilih Ujian --</option>
                    @foreach ($daftarUjian as $uj)
                        <option value="{{ $uj->id }}" {{ (int) $selectedUjianId === (int) $uj->id ? 'selected' : '' }}>
                            {{ $uj->nama_ujian }}{{ $uj->is_active ? ' (Aktif)' : '' }}
                        </option>
                    @endforeach
                </select>
                <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            <!-- Filter Ruangan -->
            <div class="relative w-full sm:w-48 group/select">
                <div
                    class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark">
                    <i class="bi bi-door-open text-sm"></i>
                </div>
                <select name="ruangan_id" onchange="document.getElementById('formFilterBelumTerpenuhi').submit()"
                    class="m3-input-glass w-full !pl-9 !pr-9 appearance-none cursor-pointer">
                    <option value="">Semua Ruangan ({{ $daftarRuangan->count() }})</option>
                    @foreach ($daftarRuangan as $r)
                        <option value="{{ $r->id }}" {{ (int) $selectedRuanganId === (int) $r->id ? 'selected' : '' }}>
                            {{ $r->nama_ruangan }}
                        </option>
                    @endforeach
                </select>
                <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>

            <div class="w-full sm:w-auto shrink-0">
                <button type="submit" class="m3-btn-primary w-full sm:w-auto h-10 px-4">
                    <i class="bi bi-funnel-fill text-xs"></i>
                    <span>Tampilkan</span>
                </button>
            </div>
        </form>
    </div>

    @if (!$ujianTerpilih)
        <div class="m3-glass-card p-10 text-center">
            <div
                class="w-14 h-14 rounded-2xl bg-zinc-100 dark:bg-zinc-900 text-zinc-400 flex items-center justify-center mx-auto mb-3">
                <i class="bi bi-calendar-x text-2xl"></i>
            </div>
            <h3 class="font-black text-zinc-900 dark:text-white text-base">Belum Ada Agenda Ujian</h3>
            <p class="text-xs font-semibold text-zinc-500 dark:text-zinc-400 mt-1">
                Silakan pilih Tahun Pelajaran dan Agenda Ujian yang tersedia untuk memeriksa syarat ujian murid.
            </p>
        </div>
    @else
        <!-- 1. RINGKASAN STATISTIK -->
        <div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3 mb-5 relative z-10">
            <div class="m3-glass-card p-4 border-rose-200/70 dark:border-rose-900/40">
                <div class="flex items-center justify-between">
                    <span class="text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                        Belum Terpenuhi
                    </span>
                    <span
                        class="w-8 h-8 rounded-lg bg-rose-500/10 text-rose-600 dark:text-rose-400 flex items-center justify-center">
                        <i class="bi bi-lock-fill text-sm"></i>
                    </span>
                </div>
                <div class="mt-2 text-2xl font-black text-rose-600 dark:text-rose-400">
                    {{ number_format($totalBelumTerpenuhi, 0, ',', '.') }}
                    <span class="text-xs font-bold text-zinc-500 dark:text-zinc-400">Murid</span>
                </div>
                <div class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Agenda: {{ $ujianTerpilih->nama_ujian }}
                </div>
            </div>

            <div class="m3-glass-card p-4">
                <div class="flex items-center justify-between">
                    <span class="text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                        Ruangan Terdampak
                    </span>
                    <span
                        class="w-8 h-8 rounded-lg bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center">
                        <i class="bi bi-door-open-fill text-sm"></i>
                    </span>
                </div>
                <div class="mt-2 text-2xl font-black text-zinc-900 dark:text-white">
                    {{ $totalRuanganTerdampak }}
                    <span class="text-xs font-bold text-zinc-500 dark:text-zinc-400">Ruangan</span>
                </div>
                <div class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Dari {{ $daftarRuangan->count() }} ruangan sasaran
                </div>
            </div>

            <div class="m3-glass-card p-4">
                <div class="flex items-center justify-between">
                    <span class="text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                        Total Tunggakan SPP
                    </span>
                    <span
                        class="w-8 h-8 rounded-lg bg-sky-500/10 text-sky-600 dark:text-sky-400 flex items-center justify-center">
                        <i class="bi bi-cash-stack text-sm"></i>
                    </span>
                </div>
                <div class="mt-2 text-xl font-black text-zinc-900 dark:text-white">
                    Rp {{ number_format($totalTunggakanSpp, 0, ',', '.') }}
                </div>
                <div class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Akumulasi SPP belum lunas
                </div>
            </div>

            <div class="m3-glass-card p-4">
                <div class="flex items-center justify-between">
                    <span class="text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                        Total Tunggakan {{ $ujianTerpilih->tipe_ujian ?? 'Ujian' }}
                    </span>
                    <span
                        class="w-8 h-8 rounded-lg bg-violet-500/10 text-violet-600 dark:text-violet-400 flex items-center justify-center">
                        <i class="bi bi-receipt text-sm"></i>
                    </span>
                </div>
                <div class="mt-2 text-xl font-black text-zinc-900 dark:text-white">
                    Rp {{ number_format($totalTunggakanImda, 0, ',', '.') }}
                </div>
                <div class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Total gabungan: Rp {{ number_format($totalTunggakanGabungan, 0, ',', '.') }}
                </div>
            </div>
        </div>

        @if ($muridBelumTerpenuhi->isEmpty())
            <div class="m3-glass-card p-10 text-center">
                <div
                    class="w-14 h-14 rounded-2xl bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 flex items-center justify-center mx-auto mb-3">
                    <i class="bi bi-patch-check-fill text-3xl"></i>
                </div>
                <h3 class="font-black text-zinc-900 dark:text-white text-base">
                    Seluruh Murid Sudah Memenuhi Syarat Ujian
                </h3>
                <p class="text-xs font-semibold text-zinc-500 dark:text-zinc-400 mt-1">
                    Tidak ada murid yang terkunci syarat administrasinya untuk {{ $ujianTerpilih->nama_ujian }} pada cakupan ruangan terpilih.
                </p>
            </div>
        @else
            <form id="formDispensasiMasal" action="{{ route('persyaratan-ujian.dispensasi-masal') }}" method="POST">
                @csrf
                <input type="hidden" name="ujian_id" value="{{ $ujianTerpilih->id }}">

                <!-- 2. TOOLBAR PENCARIAN LOKAL + AKSI DISPENSASI MASAL (KHUSUS ADMIN) -->
                <div class="m3-glass-card p-4 mb-4 flex flex-col gap-3.5 relative z-10">
                    <!-- Baris Pencarian & Filter Jenis Tunggakan -->
                    <div class="flex flex-col md:flex-row items-stretch md:items-center justify-between gap-2.5">
                        <div class="relative flex-1 max-w-md">
                            <div
                                class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-zinc-400">
                                <i class="bi bi-search text-xs"></i>
                            </div>
                            <input type="text" id="searchMuridBelum"
                                placeholder="Cari nama murid, NISM, ruangan, atau nama wali..."
                                class="m3-input-glass w-full !pl-9 text-xs" oninput="filterRows()">
                        </div>

                        <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 shrink-0">
                            <div class="relative w-full sm:w-52 shrink-0">
                                <select id="filterJenisTunggakan" onchange="filterRows()"
                                    class="m3-input-glass w-full text-xs !pr-9 appearance-none cursor-pointer">
                                    <option value="semua">Semua Kendala</option>
                                    <option value="spp">Ada Tunggakan SPP</option>
                                    <option value="imda">Ada Tunggakan {{ $ujianTerpilih->tipe_ujian ?? 'Ujian' }}</option>
                                    <option value="keduanya">Tunggakan SPP &amp; {{ $ujianTerpilih->tipe_ujian ?? 'Ujian' }}</option>
                                </select>
                                <div
                                    class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                                </div>
                            </div>

                            <span id="badgeVisibleCount"
                                class="inline-flex items-center justify-center gap-1.5 h-10 px-3.5 rounded-xl bg-zinc-100 dark:bg-zinc-900 border border-zinc-200/80 dark:border-zinc-800 text-xs font-black text-zinc-700 dark:text-zinc-300 whitespace-nowrap shrink-0">
                                <i class="bi bi-people-fill text-primary dark:text-primary-dark"></i>
                                <span id="visibleCountText">{{ $totalBelumTerpenuhi }}</span> tampil
                            </span>
                        </div>
                    </div>

                    @if ($isAdmin)
                        <div
                            class="pt-3 border-t border-zinc-200/80 dark:border-zinc-800 flex flex-col lg:flex-row lg:items-center justify-between gap-3">
                            <!-- Select All & Counter -->
                            <div class="flex flex-wrap items-center gap-3">
                                <label
                                    class="inline-flex items-center gap-2 cursor-pointer select-none px-3 py-1.5 rounded-xl bg-amber-500/10 border border-amber-500/25 text-amber-700 dark:text-amber-300 text-xs font-black">
                                    <input type="checkbox" id="checkAllVisible"
                                        class="w-4 h-4 rounded border-amber-400 text-amber-600 focus:ring-amber-500 cursor-pointer"
                                        onchange="toggleSelectAllVisible(this.checked)">
                                    <span>Pilih Semua Tampil</span>
                                </label>

                                <span id="selectedCounterBadge"
                                    class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-zinc-100 dark:bg-zinc-900 border border-zinc-200 dark:border-zinc-800 text-xs font-extrabold text-zinc-700 dark:text-zinc-300">
                                    <span id="selectedCountNum">0</span> murid dipilih
                                </span>

                                <button type="button" id="btnResetSelection" onclick="resetSelection()"
                                    class="hidden text-xs font-bold text-zinc-500 hover:text-rose-600 dark:hover:text-rose-400 underline">
                                    Batal Pilih
                                </button>
                            </div>

                            <!-- Input Alasan + Tombol Submit Dispensasi Masal -->
                            <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 flex-1 lg:max-w-xl lg:justify-end">
                                <div class="flex-1">
                                    <input type="text" name="alasan_izin" id="inputAlasanMasal" maxlength="200"
                                        placeholder="Alasan dispensasi masal (wajib diisi)..."
                                        value="{{ old('alasan_izin') }}"
                                        class="m3-input-glass w-full text-xs">
                                </div>
                                <button type="button" id="btnSubmitDispensasiMasal" disabled
                                    onclick="konfirmasiDispensasiMasal()"
                                    class="px-4 h-10 bg-amber-500 hover:bg-amber-600 disabled:bg-zinc-300 dark:disabled:bg-zinc-800 disabled:text-zinc-500 text-white font-black text-xs uppercase tracking-wider rounded-xl transition-all active:scale-95 flex items-center justify-center gap-2 shrink-0 shadow-xs cursor-pointer disabled:cursor-not-allowed">
                                    <i class="bi bi-shield-check text-sm"></i>
                                    <span>Dispensasi Masal (<span id="btnCountNum">0</span>)</span>
                                </button>
                            </div>
                        </div>

                        <!-- Preset Cepat Alasan Dispensasi -->
                        <div class="flex flex-wrap items-center gap-1.5 text-[11px]">
                            <span class="font-bold text-zinc-400 mr-1">Template alasan:</span>
                            <button type="button"
                                onclick="setPresetAlasan('Kebijakan dispensasi masal Administrator')"
                                class="px-2.5 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 font-bold transition-colors">
                                Kebijakan Administrator
                            </button>
                            <button type="button"
                                onclick="setPresetAlasan('Wali murid mengajukan tempo pelunasan')"
                                class="px-2.5 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 font-bold transition-colors">
                                Tempo Pelunasan Wali
                            </button>
                            <button type="button"
                                onclick="setPresetAlasan('Keringanan administrasi keluarga tidak mampu')"
                                class="px-2.5 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 font-bold transition-colors">
                                Keringanan Tidak Mampu
                            </button>
                        </div>
                    @else
                        <div
                            class="pt-2.5 border-t border-zinc-200/80 dark:border-zinc-800 flex items-center gap-2 text-xs font-semibold text-zinc-500 dark:text-zinc-400">
                            <i class="bi bi-info-circle-fill text-sky-500"></i>
                            <span>Fitur pemberian dispensasi masal hanya tersedia untuk akun <strong>Administrator</strong>.</span>
                        </div>
                    @endif
                </div>

                <!-- 3. DAFTAR MURID BELUM TERPENUHI -->
                <div class="m3-glass-card overflow-hidden relative z-10">
                    <div class="overflow-x-auto">
                        <table class="w-full text-left border-collapse">
                            <thead>
                                <tr
                                    class="border-b border-zinc-200/80 dark:border-zinc-800 bg-zinc-50/80 dark:bg-zinc-900/60 text-[10.5px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                                    @if ($isAdmin)
                                        <th class="py-3 pl-4 pr-2 w-10 text-center">Pilih</th>
                                    @endif
                                    <th class="py-3 px-3 w-12 text-center">No</th>
                                    <th class="py-3 px-3">Murid &amp; Wali</th>
                                    <th class="py-3 px-3 w-32">Ruangan</th>
                                    <th class="py-3 px-3">Kendala &amp; Rincian Tunggakan</th>
                                    <th class="py-3 px-3 text-right w-32">Total Tunggakan</th>
                                    <th class="py-3 pl-2 pr-4 text-right w-28">Detail</th>
                                </tr>
                            </thead>
                            <tbody id="tbodyBelumTerpenuhi" class="divide-y divide-zinc-200/70 dark:divide-zinc-800/80">
                                @foreach ($muridBelumTerpenuhi as $murid)
                                    @php
                                        $sppTerbit = $murid->spp_terbit ?? false;
                                        $sppMenunggak = $murid->spp_menunggak ?? false;
                                        $tunggakanSppNominal = (int) ($murid->tunggakan_spp_nominal ?? 0);
                                        $tunggakanSppBulanCount = (int) ($murid->tunggakan_spp_bulan_count ?? 0);
                                        $tunggakanSppBulan = $murid->tunggakan_spp_bulan ?? [];
                                        $imdaTerbit = $murid->imda_terbit ?? false;
                                        $imdaLunas = $murid->imda_lunas ?? false;
                                        $imdaLabel = $murid->imda_label ?? ($ujianTerpilih->tipe_ujian ?? 'IMDA');
                                        $imdaStatus = $murid->imda_status ?? 'Belum Lunas';
                                        $tunggakanImdaNominal = (int) ($murid->tunggakan_imda_nominal ?? 0);
                                        $totalTunggakan = $tunggakanSppNominal + $tunggakanImdaNominal;
                                        $namaWali = $murid->waliMurid?->nama_kepala_keluarga ?? '-';
                                        $namaKampung = $murid->waliMurid?->kampung?->nama_kampung ?? null;
                                        $searchHaystack = strtolower(
                                            trim(
                                                ($murid->nama_lengkap ?? '') . ' ' .
                                                ($murid->nism ?? '') . ' ' .
                                                ($murid->nama_ruangan_aktif ?? '') . ' ' .
                                                $namaWali . ' ' .
                                                ($namaKampung ?? '')
                                            )
                                        );
                                    @endphp
                                    <tr class="row-belum-terpenuhi hover:bg-rose-50/40 dark:hover:bg-rose-950/20 transition-colors"
                                        data-search="{{ $searchHaystack }}"
                                        data-has-spp="{{ $sppMenunggak ? '1' : '0' }}"
                                        data-has-imda="{{ !$imdaLunas ? '1' : '0' }}">
                                        @if ($isAdmin)
                                            <td class="py-3 pl-4 pr-2 text-center align-top">
                                                <input type="checkbox" name="murid_ids[]" value="{{ $murid->id }}"
                                                    class="chk-murid-dispensasi w-4 h-4 mt-0.5 rounded border-zinc-300 dark:border-zinc-700 text-amber-600 focus:ring-amber-500 cursor-pointer"
                                                    onchange="updateSelectionState()">
                                            </td>
                                        @endif
                                        <td
                                            class="py-3 px-3 text-center align-top text-xs font-black text-zinc-500 dark:text-zinc-400">
                                            {{ $loop->iteration }}
                                        </td>
                                        <td class="py-3 px-3 align-top">
                                            <div class="font-black text-xs sm:text-sm text-zinc-900 dark:text-white leading-snug">
                                                {{ $murid->nama_lengkap }}
                                            </div>
                                            <div class="mt-0.5 flex flex-wrap items-center gap-x-2 gap-y-0.5 text-[10.5px] font-bold text-zinc-500 dark:text-zinc-400">
                                                <span>NISM: {{ $murid->nism ?? '-' }}</span>
                                                <span class="text-zinc-300 dark:text-zinc-700">•</span>
                                                <span>Wali: {{ $namaWali }}{{ $namaKampung ? " ({$namaKampung})" : '' }}</span>
                                            </div>
                                        </td>
                                        <td class="py-3 px-3 align-top">
                                            <span
                                                class="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-primary/10 dark:bg-primary-dark/15 text-primary dark:text-primary-dark text-[11px] font-black whitespace-nowrap">
                                                <i class="bi bi-door-open text-[10px]"></i>
                                                {{ $murid->nama_ruangan_aktif }}
                                            </span>
                                        </td>
                                        <td class="py-3 px-3 align-top">
                                            <div class="text-xs font-bold text-rose-600 dark:text-rose-400 leading-snug">
                                                {{ $murid->lock_reason ?? 'Belum melunasi administrasi' }}
                                            </div>
                                            <div class="mt-1.5 flex flex-wrap items-center gap-1.5 text-[10.5px]">
                                                @if ($sppTerbit && $sppMenunggak)
                                                    <span
                                                        class="inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/20 font-bold">
                                                        <i class="bi bi-cash-stack text-[10px]"></i>
                                                        SPP ({{ $tunggakanSppBulanCount }} bln): Rp {{ number_format($tunggakanSppNominal, 0, ',', '.') }}
                                                    </span>
                                                @endif

                                                @if (!$imdaLunas)
                                                    <span
                                                        class="inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-rose-500/10 text-rose-600 dark:text-rose-400 border border-rose-500/20 font-bold">
                                                        <i class="bi bi-receipt text-[10px]"></i>
                                                        {{ $imdaLabel }}: {{ $imdaStatus }}@if ($imdaTerbit && $tunggakanImdaNominal > 0) (Rp {{ number_format($tunggakanImdaNominal, 0, ',', '.') }})@endif
                                                    </span>
                                                @endif
                                            </div>
                                            @if ($sppTerbit && $sppMenunggak && !empty($tunggakanSppBulan))
                                                <div class="mt-1 text-[10px] font-medium text-zinc-500 dark:text-zinc-400">
                                                    Bulan belum lunas: {{ implode(', ', $tunggakanSppBulan) }}
                                                </div>
                                            @endif
                                        </td>
                                        <td class="py-3 px-3 align-top text-right whitespace-nowrap">
                                            @if ($totalTunggakan > 0)
                                                <span class="font-black text-xs text-rose-600 dark:text-rose-400">
                                                    Rp {{ number_format($totalTunggakan, 0, ',', '.') }}
                                                </span>
                                            @else
                                                <span class="font-bold text-xs text-zinc-400">-</span>
                                            @endif
                                        </td>
                                        <td class="py-3 pl-2 pr-4 align-top text-right whitespace-nowrap">
                                            <a href="{{ route('persyaratan-ujian.index', ['tahun_id' => $tahunPelajaranId, 'ruangan_id' => $murid->ruangan_id_aktif, 'ujian_id' => $ujianTerpilih->id]) }}"
                                                class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-[11px] font-black transition-colors"
                                                title="Buka halaman persyaratan ruangan ini">
                                                <i class="bi bi-box-arrow-up-right text-[10px]"></i>
                                                <span>Ruangan</span>
                                            </a>
                                        </td>
                                    </tr>
                                @endforeach
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyFilterState" class="hidden p-8 text-center">
                        <p class="text-xs font-bold text-zinc-500 dark:text-zinc-400">
                            Tidak ada murid yang cocok dengan kata kunci atau filter kendala yang dipilih.
                        </p>
                    </div>
                </div>
            </form>
        @endif
    @endif

    <script>
        function filterRows() {
            const keyword = (document.getElementById('searchMuridBelum')?.value || '').trim().toLowerCase();
            const jenis = document.getElementById('filterJenisTunggakan')?.value || 'semua';
            const rows = document.querySelectorAll('.row-belum-terpenuhi');
            let visibleCount = 0;

            rows.forEach((row) => {
                const hay = row.dataset.search || '';
                const hasSpp = row.dataset.hasSpp === '1';
                const hasImda = row.dataset.hasImda === '1';

                let matchJenis = true;
                if (jenis === 'spp') matchJenis = hasSpp;
                else if (jenis === 'imda') matchJenis = hasImda;
                else if (jenis === 'keduanya') matchJenis = hasSpp && hasImda;

                const matchKeyword = !keyword || hay.includes(keyword);
                const show = matchKeyword && matchJenis;

                row.classList.toggle('hidden', !show);
                if (show) visibleCount++;
            });

            const countEl = document.getElementById('visibleCountText');
            if (countEl) countEl.textContent = visibleCount;

            const emptyEl = document.getElementById('emptyFilterState');
            if (emptyEl) emptyEl.classList.toggle('hidden', visibleCount > 0);

            updateSelectionState();
        }

        function setPresetAlasan(text) {
            const input = document.getElementById('inputAlasanMasal');
            if (input) {
                input.value = text;
                input.focus();
            }
        }

        function toggleSelectAllVisible(checked) {
            const rows = document.querySelectorAll('.row-belum-terpenuhi:not(.hidden)');
            rows.forEach((row) => {
                const chk = row.querySelector('.chk-murid-dispensasi');
                if (chk) chk.checked = checked;
            });
            updateSelectionState();
        }

        function resetSelection() {
            document.querySelectorAll('.chk-murid-dispensasi').forEach((chk) => {
                chk.checked = false;
            });
            const master = document.getElementById('checkAllVisible');
            if (master) master.checked = false;
            updateSelectionState();
        }

        function updateSelectionState() {
            const allChecked = document.querySelectorAll('.chk-murid-dispensasi:checked').length;
            const visibleCheckboxes = Array.from(
                document.querySelectorAll('.row-belum-terpenuhi:not(.hidden) .chk-murid-dispensasi')
            );
            const allVisibleChecked = visibleCheckboxes.length > 0 && visibleCheckboxes.every((c) => c.checked);

            const master = document.getElementById('checkAllVisible');
            if (master) {
                master.checked = allVisibleChecked;
                master.indeterminate = !allVisibleChecked && visibleCheckboxes.some((c) => c.checked);
            }

            const countEl = document.getElementById('selectedCountNum');
            const btnCountEl = document.getElementById('btnCountNum');
            const btnSubmit = document.getElementById('btnSubmitDispensasiMasal');
            const btnReset = document.getElementById('btnResetSelection');

            if (countEl) countEl.textContent = allChecked;
            if (btnCountEl) btnCountEl.textContent = allChecked;
            if (btnSubmit) btnSubmit.disabled = allChecked === 0;
            if (btnReset) btnReset.classList.toggle('hidden', allChecked === 0);
        }

        function konfirmasiDispensasiMasal() {
            const checkedCount = document.querySelectorAll('.chk-murid-dispensasi:checked').length;
            const alasanInput = document.getElementById('inputAlasanMasal');
            const alasan = (alasanInput?.value || '').trim();
            const isDark = document.documentElement.classList.contains('dark');

            if (checkedCount === 0) {
                Swal.fire({
                    icon: 'warning',
                    title: 'Belum Ada Murid Dipilih',
                    text: 'Centang minimal satu murid terlebih dahulu.',
                    background: isDark ? '#18181b' : '#ffffff',
                    color: isDark ? '#f4f4f5' : '#18181b',
                });
                return;
            }

            if (!alasan) {
                Swal.fire({
                    icon: 'warning',
                    title: 'Alasan Wajib Diisi',
                    text: 'Silakan isi alasan pemberian dispensasi masal terlebih dahulu.',
                    background: isDark ? '#18181b' : '#ffffff',
                    color: isDark ? '#f4f4f5' : '#18181b',
                }).then(() => alasanInput?.focus());
                return;
            }

            Swal.fire({
                title: '<span class="text-base font-black text-zinc-900 dark:text-white">Berikan Dispensasi Masal?</span>',
                html: `<p class="text-xs font-semibold text-zinc-500 dark:text-zinc-400">Anda akan membuka izin akses ujian untuk <b class="text-amber-500">${checkedCount} murid</b> terpilih dengan alasan:</p><div class="mt-2.5 px-3 py-2 rounded-xl bg-amber-500/10 border border-amber-500/25 text-amber-700 dark:text-amber-300 text-xs font-bold">${alasan.replace(/</g, '&lt;')}</div>`,
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: 'Ya, Beri Dispensasi',
                cancelButtonText: 'Batal',
                confirmButtonColor: '#f59e0b',
                cancelButtonColor: isDark ? '#3f3f46' : '#a1a1aa',
                background: isDark ? '#18181b' : '#ffffff',
                color: isDark ? '#f4f4f5' : '#18181b',
            }).then((res) => {
                if (res.isConfirmed) {
                    document.getElementById('formDispensasiMasal').submit();
                }
            });
        }
    </script>
</x-app-layout>
