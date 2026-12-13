@section('title', 'Surat Sisa Tagihan Wali Murid')

<x-app-layout>
    <!-- HEADER & TAB MENU -->
    <div class="mb-5 md:mb-6 flex flex-col xl:flex-row xl:items-start justify-between gap-4 relative z-20 print:hidden">
        <div class="w-full xl:w-auto shrink-0 mt-1 md:mt-2">
            @include('tagihan-wali.menu-kasir')
        </div>

        <div class="w-full xl:w-auto shrink-0 mt-1 md:mt-2 flex items-center gap-2 flex-wrap justify-end">
            <button type="button" id="btnCetakTerpilih" disabled
                onclick="cetakSuratTerpilih()"
                class="px-4 py-2.5 rounded-2xl bg-indigo-600 hover:bg-indigo-700 disabled:opacity-40 disabled:cursor-not-allowed text-white text-xs font-black flex items-center justify-center gap-2 shadow-2xs transition-all active:scale-95 cursor-pointer">
                <i class="bi bi-check2-square"></i>
                <span>Cetak Terpilih (<span id="countTerpilih">0</span>)</span>
            </button>

            @if ($items->isNotEmpty())
                <button type="button" onclick="cetakSemuaTerfilter()"
                    class="px-4 py-2.5 rounded-2xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-black flex items-center justify-center gap-2 shadow-2xs transition-all active:scale-95 cursor-pointer">
                    <i class="bi bi-printer-fill"></i>
                    <span>Cetak Semua ({{ $items->count() }} Surat A4)</span>
                </button>
            @endif
        </div>
    </div>

    @if (session('warning'))
        <div class="mb-5 p-4 rounded-2xl bg-amber-500/10 border border-amber-500/20 text-amber-700 dark:text-amber-300 text-xs font-bold flex items-center gap-2.5">
            <i class="bi bi-exclamation-triangle-fill text-base shrink-0"></i>
            <span>{{ session('warning') }}</span>
        </div>
    @endif

    <!-- KPI RINGKASAN SISA TAGIHAN -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-5">
        <div class="m3-glass-card rounded-3xl p-4 sm:p-5 flex items-center gap-4">
            <div class="w-12 h-12 rounded-2xl bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 flex items-center justify-center text-xl shrink-0">
                <i class="bi bi-envelope-paper-fill"></i>
            </div>
            <div>
                <p class="text-[11px] font-bold uppercase tracking-wider text-zinc-500 dark:text-zinc-400">Wali Murid Memiliki Sisa Tagihan</p>
                <p class="text-xl sm:text-2xl font-black text-zinc-900 dark:text-white mt-0.5">{{ number_format($summary['jumlah_wali'], 0, ',', '.') }} KK</p>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">{{ number_format($summary['jumlah_item'], 0, ',', '.') }} pos tagihan belum lunas</p>
            </div>
        </div>

        <div class="m3-glass-card rounded-3xl p-4 sm:p-5 flex items-center gap-4">
            <div class="w-12 h-12 rounded-2xl bg-rose-500/10 text-rose-600 dark:text-rose-400 flex items-center justify-center text-xl shrink-0">
                <i class="bi bi-cash-stack"></i>
            </div>
            <div>
                <p class="text-[11px] font-bold uppercase tracking-wider text-zinc-500 dark:text-zinc-400">Total Akumulasi Sisa Tagihan</p>
                <p class="text-xl sm:text-2xl font-black text-rose-600 dark:text-rose-400 mt-0.5">Rp {{ number_format($summary['total_sisa_global'], 0, ',', '.') }}</p>
                <p class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-0.5">TP {{ $tahunPelajaran?->nama_hijriyah }} ({{ $tahunPelajaran?->nama_masehi }})</p>
            </div>
        </div>

        <div class="m3-glass-card rounded-3xl p-4 sm:p-5">
            <p class="text-[11px] font-bold uppercase tracking-wider text-zinc-500 dark:text-zinc-400 mb-2">Komposisi per Kategori</p>
            <div class="grid grid-cols-2 gap-x-3 gap-y-1.5 text-[11px]">
                <div class="flex items-center justify-between gap-1">
                    <span class="text-zinc-500 dark:text-zinc-400">Ikhtibar</span>
                    <span class="font-bold text-zinc-800 dark:text-zinc-200">Rp {{ number_format($kategoriTotals['ikhtibar'] ?? 0, 0, ',', '.') }}</span>
                </div>
                <div class="flex items-center justify-between gap-1">
                    <span class="text-zinc-500 dark:text-zinc-400">IMNI</span>
                    <span class="font-bold text-zinc-800 dark:text-zinc-200">Rp {{ number_format($kategoriTotals['imni'] ?? 0, 0, ',', '.') }}</span>
                </div>
                <div class="flex items-center justify-between gap-1">
                    <span class="text-zinc-500 dark:text-zinc-400">SPP / Syahriyah</span>
                    <span class="font-bold text-zinc-800 dark:text-zinc-200">Rp {{ number_format($kategoriTotals['spp'] ?? 0, 0, ',', '.') }}</span>
                </div>
                <div class="flex items-center justify-between gap-1">
                    <span class="text-zinc-500 dark:text-zinc-400">Ujian</span>
                    <span class="font-bold text-zinc-800 dark:text-zinc-200">Rp {{ number_format($kategoriTotals['ujian'] ?? 0, 0, ',', '.') }}</span>
                </div>
                <div class="flex items-center justify-between gap-1 col-span-2 pt-1 border-t border-zinc-200/70 dark:border-zinc-800/80">
                    <span class="text-zinc-500 dark:text-zinc-400">KK &amp; Murid Lainnya</span>
                    <span class="font-bold text-zinc-800 dark:text-zinc-200">Rp {{ number_format(($kategoriTotals['wali_lain'] ?? 0) + ($kategoriTotals['murid_lain'] ?? 0), 0, ',', '.') }}</span>
                </div>
            </div>
        </div>
    </div>

    <!-- FILTER DATA & PENGATURAN FORMAT SURAT -->
    <div class="m3-glass-card rounded-3xl p-4 sm:p-5 mb-5 space-y-4">
        <form method="GET" action="{{ route('tagihan-wali.surat-tagihan') }}" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-6 gap-3 items-end">
            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Tahun Pelajaran</label>
                <select name="tahun_id" onchange="this.form.submit()"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2.5 focus:ring-2 focus:ring-emerald-500">
                    @foreach ($daftarTahun as $th)
                        <option value="{{ $th->id }}" {{ (int) $tahunPelajaranId === (int) $th->id ? 'selected' : '' }}>
                            {{ $th->nama_hijriyah }} ({{ $th->nama_masehi }})
                        </option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Kampung / Zonasi</label>
                <select name="kampung_id" onchange="this.form.submit()"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2.5 focus:ring-2 focus:ring-emerald-500">
                    <option value="">Semua Kampung</option>
                    @foreach ($daftarKampung as $kp)
                        <option value="{{ $kp->id }}" {{ (string) $selectedKampungId === (string) $kp->id ? 'selected' : '' }}>
                            {{ $kp->nama_kampung }}
                        </option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Kategori Tagihan</label>
                <select name="kategori" onchange="this.form.submit()"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2.5 focus:ring-2 focus:ring-emerald-500">
                    <option value="">Semua Tagihan (Gabungan)</option>
                    @foreach ($kategoriLabels as $kKey => $kLabel)
                        <option value="{{ $kKey }}" {{ (string) $selectedKategori === (string) $kKey ? 'selected' : '' }}>
                            {{ $kLabel }}
                        </option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Tampilan Bulan SPP</label>
                <select name="rincian_mode" onchange="this.form.submit()"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2.5 focus:ring-2 focus:ring-emerald-500">
                    <option value="ringkas" {{ $rincianMode === 'ringkas' ? 'selected' : '' }}>Ringkas per Anak (Muat 1 A4)</option>
                    <option value="detail" {{ $rincianMode === 'detail' ? 'selected' : '' }}>Detail per Bulan</option>
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Cari Wali / No. Reg / Anak</label>
                <input type="text" name="search" value="{{ $search }}" placeholder="Nama / No Reg / NISM..."
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2.5 focus:ring-2 focus:ring-emerald-500">
            </div>

            <div class="flex items-center gap-2">
                <button type="submit"
                    class="flex-1 px-4 py-2.5 rounded-xl bg-zinc-900 dark:bg-white text-white dark:text-zinc-900 text-xs font-black hover:opacity-90 transition cursor-pointer">
                    <i class="bi bi-funnel-fill me-1"></i> Filter
                </button>
                <a href="{{ route('tagihan-wali.surat-tagihan', ['tahun_id' => $tahunPelajaranId]) }}"
                    class="px-3 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-xs font-bold hover:bg-zinc-200 dark:hover:bg-zinc-700 transition"
                    title="Reset Filter">
                    <i class="bi bi-arrow-counterclockwise"></i>
                </a>
            </div>
        </form>

        <!-- Opsi Header Surat Resmi A4 -->
        <div class="pt-3 border-t border-zinc-200/70 dark:border-zinc-800/80 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Prefix Nomor Surat</label>
                <input type="text" id="optNomorSurat" value="MDT-HS/KEU/{{ date('Y') }}"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-900/70 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2">
            </div>
            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Tanggal Surat</label>
                <input type="date" id="optTanggalSurat" value="{{ date('Y-m-d') }}"
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-900/70 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2">
            </div>
            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Batas Pembayaran (Opsional)</label>
                <input type="date" id="optBatasPembayaran" value=""
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-900/70 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2">
            </div>
            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Catatan Tambahan Surat (Opsional)</label>
                <input type="text" id="optCatatanTambahan" placeholder="Contoh: Pembayaran di Kantor Bendahara / transfer..."
                    class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-900/70 text-xs font-semibold text-zinc-800 dark:text-zinc-200 px-3 py-2">
            </div>
        </div>
    </div>

    <!-- TABEL DAFTAR WALI MURID -->
    <div class="m3-glass-card rounded-3xl overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse">
                <thead>
                    <tr class="border-b border-zinc-200/80 dark:border-zinc-800/80 bg-zinc-50/70 dark:bg-zinc-900/50 text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                        <th class="py-3.5 px-4 w-10 text-center">
                            <input type="checkbox" id="checkAllWali"
                                class="rounded border-zinc-300 dark:border-zinc-600 text-emerald-600 focus:ring-emerald-500 cursor-pointer">
                        </th>
                        <th class="py-3.5 px-3">Wali Murid / KK</th>
                        <th class="py-3.5 px-3">Putra / Putri</th>
                        <th class="py-3.5 px-3">Rincian Sisa Tagihan</th>
                        <th class="py-3.5 px-3 text-right">Total Sisa</th>
                        <th class="py-3.5 px-4 text-center">Aksi Cetak</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-zinc-200/60 dark:divide-zinc-800/60 text-xs">
                    @forelse ($items as $item)
                        @php
                            $wali = $item['wali'];
                            $bd = $item['breakdown'];
                        @endphp
                        <tr class="hover:bg-zinc-50/70 dark:hover:bg-zinc-900/40 transition-colors">
                            <td class="py-3.5 px-4 text-center align-top">
                                <input type="checkbox" value="{{ $wali->id }}"
                                    class="wali-checkbox rounded border-zinc-300 dark:border-zinc-600 text-emerald-600 focus:ring-emerald-500 cursor-pointer mt-1">
                            </td>
                            <td class="py-3.5 px-3 align-top">
                                <div class="font-black text-zinc-900 dark:text-white text-sm">
                                    {{ $wali->nama_kepala_keluarga }}
                                </div>
                                <div class="flex flex-wrap items-center gap-2 mt-1 text-[11px] text-zinc-500 dark:text-zinc-400">
                                    @if ($wali->no_registrasi)
                                        <span class="px-2 py-0.5 rounded-md bg-zinc-100 dark:bg-zinc-800 font-mono font-bold text-zinc-700 dark:text-zinc-300">
                                            {{ $wali->no_registrasi }}
                                        </span>
                                    @endif
                                    <span><i class="bi bi-geo-alt-fill text-emerald-500"></i> {{ $wali->kampung?->nama_kampung ?? '-' }}</span>
                                    @if ($wali->no_hp)
                                        <span><i class="bi bi-whatsapp text-emerald-500"></i> {{ $wali->no_hp }}</span>
                                    @endif
                                </div>
                            </td>
                            <td class="py-3.5 px-3 align-top">
                                <div class="space-y-1">
                                    @foreach ($item['daftar_anak'] as $anak)
                                        <div class="flex items-center gap-1.5 text-[11px]">
                                            <span class="font-bold text-zinc-800 dark:text-zinc-200">{{ $anak['nama_lengkap'] }}</span>
                                            <span class="px-1.5 py-0.5 rounded bg-sky-500/10 text-sky-700 dark:text-sky-300 font-semibold text-[10px]">
                                                {{ $anak['ruangan'] }}
                                            </span>
                                        </div>
                                    @endforeach
                                </div>
                            </td>
                            <td class="py-3.5 px-3 align-top">
                                <div class="flex flex-wrap gap-1.5">
                                    @if ($bd['ikhtibar'] > 0)
                                        <span class="px-2 py-1 rounded-lg bg-amber-500/10 text-amber-700 dark:text-amber-300 font-bold text-[11px]">
                                            Ikhtibar: Rp {{ number_format($bd['ikhtibar'], 0, ',', '.') }}
                                        </span>
                                    @endif
                                    @if ($bd['imni'] > 0)
                                        <span class="px-2 py-1 rounded-lg bg-purple-500/10 text-purple-700 dark:text-purple-300 font-bold text-[11px]">
                                            IMNI: Rp {{ number_format($bd['imni'], 0, ',', '.') }}
                                        </span>
                                    @endif
                                    @if ($bd['spp'] > 0)
                                        <span class="px-2 py-1 rounded-lg bg-sky-500/10 text-sky-700 dark:text-sky-300 font-bold text-[11px]">
                                            SPP: Rp {{ number_format($bd['spp'], 0, ',', '.') }}
                                        </span>
                                    @endif
                                    @if ($bd['ujian'] > 0)
                                        <span class="px-2 py-1 rounded-lg bg-indigo-500/10 text-indigo-700 dark:text-indigo-300 font-bold text-[11px]">
                                            Ujian: Rp {{ number_format($bd['ujian'], 0, ',', '.') }}
                                        </span>
                                    @endif
                                    @if (($bd['wali_lain'] + $bd['murid_lain']) > 0)
                                        <span class="px-2 py-1 rounded-lg bg-zinc-500/10 text-zinc-700 dark:text-zinc-300 font-bold text-[11px]">
                                            Lainnya: Rp {{ number_format($bd['wali_lain'] + $bd['murid_lain'], 0, ',', '.') }}
                                        </span>
                                    @endif
                                </div>
                                <div class="text-[11px] text-zinc-500 dark:text-zinc-400 mt-1">
                                    {{ $item['rows']->count() }} pos rincian tagihan
                                </div>
                            </td>
                            <td class="py-3.5 px-3 text-right align-top whitespace-nowrap">
                                <span class="font-black text-sm text-rose-600 dark:text-rose-400">
                                    Rp {{ number_format($item['total_sisa'], 0, ',', '.') }}
                                </span>
                            </td>
                            <td class="py-3.5 px-4 text-center align-top whitespace-nowrap">
                                <button type="button" onclick="cetakSuratSingle({{ $wali->id }})"
                                    class="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-[11px] font-black shadow-2xs transition cursor-pointer">
                                    <i class="bi bi-printer-fill"></i>
                                    <span>Cetak A4</span>
                                </button>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="6" class="py-12 px-4 text-center text-zinc-500 dark:text-zinc-400">
                                <i class="bi bi-check-circle-fill text-3xl text-emerald-500 block mb-2"></i>
                                <p class="font-bold text-sm text-zinc-700 dark:text-zinc-300">Tidak ada sisa tagihan wali murid</p>
                                <p class="text-xs mt-1">Semua tagihan yang sesuai filter telah lunas atau belum diterbitkan.</p>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    <script>
        const baseCetakUrl = @json(route('tagihan-wali.surat-tagihan.cetak'));
        const activeFilterParams = {
            tahun_id: @json($tahunPelajaranId),
            kampung_id: @json($selectedKampungId),
            kategori: @json($selectedKategori),
            search: @json($search),
            rincian_mode: @json($rincianMode),
        };

        const checkAllEl = document.getElementById('checkAllWali');
        const btnTerpilih = document.getElementById('btnCetakTerpilih');
        const countEl = document.getElementById('countTerpilih');

        function getSelectedWaliIds() {
            return Array.from(document.querySelectorAll('.wali-checkbox:checked')).map(cb => cb.value);
        }

        function refreshSelectionState() {
            const selected = getSelectedWaliIds();
            if (countEl) countEl.textContent = selected.length;
            if (btnTerpilih) btnTerpilih.disabled = selected.length === 0;
        }

        if (checkAllEl) {
            checkAllEl.addEventListener('change', function () {
                document.querySelectorAll('.wali-checkbox').forEach(cb => {
                    cb.checked = checkAllEl.checked;
                });
                refreshSelectionState();
            });
        }

        document.querySelectorAll('.wali-checkbox').forEach(cb => {
            cb.addEventListener('change', function () {
                const all = document.querySelectorAll('.wali-checkbox').length;
                const checked = getSelectedWaliIds().length;
                if (checkAllEl) checkAllEl.checked = all > 0 && checked === all;
                refreshSelectionState();
            });
        });

        function buildPrintUrl(extraParams) {
            const params = new URLSearchParams();
            Object.entries(activeFilterParams).forEach(([k, v]) => {
                if (v !== null && v !== undefined && String(v).trim() !== '') {
                    params.set(k, v);
                }
            });

            const nomorSurat = document.getElementById('optNomorSurat')?.value?.trim();
            const tanggalSurat = document.getElementById('optTanggalSurat')?.value?.trim();
            const batasPembayaran = document.getElementById('optBatasPembayaran')?.value?.trim();
            const catatanTambahan = document.getElementById('optCatatanTambahan')?.value?.trim();

            if (nomorSurat) params.set('nomor_surat', nomorSurat);
            if (tanggalSurat) params.set('tanggal_surat', tanggalSurat);
            if (batasPembayaran) params.set('batas_pembayaran', batasPembayaran);
            if (catatanTambahan) params.set('catatan_tambahan', catatanTambahan);

            Object.entries(extraParams || {}).forEach(([k, v]) => {
                if (v !== null && v !== undefined && String(v).trim() !== '') {
                    params.set(k, v);
                }
            });

            return `${baseCetakUrl}?${params.toString()}`;
        }

        function cetakSuratSingle(waliId) {
            window.open(buildPrintUrl({ wali_id: waliId }), '_blank');
        }

        function cetakSuratTerpilih() {
            const ids = getSelectedWaliIds();
            if (ids.length === 0) return;
            window.open(buildPrintUrl({ wali_ids: ids.join(',') }), '_blank');
        }

        function cetakSemuaTerfilter() {
            window.open(buildPrintUrl({}), '_blank');
        }
    </script>
</x-app-layout>
