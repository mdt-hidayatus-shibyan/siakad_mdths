@php
    $nominalPaguInt = (int) round((float) $divisi->nominal_pagu);
    $totalTersalurkanInt = (int) round((float) $divisi->total_tersalurkan);
    $totalSpjInt = (int) round((float) $divisi->total_realisasi_spj);
    $sisaKasInt = (int) round((float) $divisi->sisa_kas_di_divisi);
    $sisaBelumCairInt = max(0, $nominalPaguInt - $totalTersalurkanInt);
@endphp

<form action="{{ route('pagu-divisi-ikhtibar.simpan-update-pagu', $divisi->id) }}" method="POST"
    data-modal-size="lg" class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf
    @method('PUT')

    <!-- Modal Header -->
    <div
        class="bg-zinc-50/90 dark:bg-zinc-900/95 border-b border-zinc-200/80 dark:border-zinc-800 px-5 py-4 flex items-start justify-between gap-3">
        <div class="flex items-start gap-3 min-w-0">
            <div
                class="w-10 h-10 rounded-xl bg-primary/10 dark:bg-primary-dark/15 text-primary dark:text-primary-dark border border-primary/20 dark:border-primary-dark/25 flex items-center justify-center shrink-0 mt-0.5">
                <i class="bi bi-sliders text-base"></i>
            </div>
            <div class="min-w-0">
                <div class="flex items-center gap-1.5 flex-wrap">
                    <span
                        class="text-[10px] font-black uppercase tracking-wider text-primary dark:text-primary-dark bg-primary/10 dark:bg-primary-dark/15 px-2 py-0.5 rounded-md border border-primary/20">
                        Pagu Anggaran Ikhtibar
                    </span>
                    @if ($divisi->kode_divisi)
                        <span
                            class="text-[10px] font-mono font-bold uppercase text-zinc-500 dark:text-zinc-400 bg-zinc-200/70 dark:bg-zinc-800 px-2 py-0.5 rounded-md">
                            {{ $divisi->kode_divisi }}
                        </span>
                    @endif
                </div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight mt-1 truncate">
                    Sesuaikan Pagu: {{ $divisi->nama_divisi }}
                </h3>
                <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-0.5 truncate">
                    {{ $divisi->is_bph ? 'Penanggung Jawab' : 'Koordinator' }}:
                    <span class="font-bold text-zinc-700 dark:text-zinc-300">
                        {{ $divisi->koordinator_tampil?->nama_tampil ?? 'Belum Ditentukan' }}
                    </span>
                </p>
            </div>
        </div>
        <button type="button" data-dismiss="modal" command="close" commandfor="modal-action"
            class="w-8 h-8 flex items-center justify-center rounded-xl bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-500 hover:text-zinc-800 dark:text-zinc-400 dark:hover:text-white transition-colors shrink-0">
            <i class="bi bi-x-lg text-xs font-bold"></i>
        </button>
    </div>

    <!-- Modal Body -->
    <div class="p-5 md:p-6 overflow-y-auto custom-scrollbar flex-1 space-y-5 text-xs">
        <!-- Ringkasan Posisi Anggaran 2x2 -->
        <div class="grid grid-cols-2 gap-2.5">
            <div
                class="p-3 rounded-xl bg-zinc-50 dark:bg-zinc-800/50 border border-zinc-200/80 dark:border-zinc-700/60">
                <span class="text-[10px] font-bold uppercase tracking-wider text-zinc-500 dark:text-zinc-400 block">
                    Pagu Saat Ini
                </span>
                <span class="text-sm font-black text-zinc-900 dark:text-white mt-0.5 block">
                    Rp {{ number_format($nominalPaguInt, 0, ',', '.') }}
                </span>
            </div>

            <div
                class="p-3 rounded-xl bg-blue-50/50 dark:bg-blue-950/30 border border-blue-200 dark:border-blue-800/40">
                <span class="text-[10px] font-bold uppercase tracking-wider text-blue-600 dark:text-blue-400 block">
                    Sudah Tersalurkan
                </span>
                <span class="text-sm font-black text-blue-700 dark:text-blue-300 mt-0.5 block">
                    Rp {{ number_format($totalTersalurkanInt, 0, ',', '.') }}
                </span>
            </div>

            <div
                class="p-3 rounded-xl bg-rose-50/50 dark:bg-rose-950/30 border border-rose-200 dark:border-rose-800/40">
                <span class="text-[10px] font-bold uppercase tracking-wider text-rose-600 dark:text-rose-400 block">
                    Realisasi SPJ
                </span>
                <span class="text-sm font-black text-rose-700 dark:text-rose-300 mt-0.5 block">
                    Rp {{ number_format($totalSpjInt, 0, ',', '.') }}
                </span>
            </div>

            <div
                class="p-3 rounded-xl bg-emerald-50/50 dark:bg-emerald-950/30 border border-emerald-200 dark:border-emerald-800/40">
                <span
                    class="text-[10px] font-bold uppercase tracking-wider text-emerald-600 dark:text-emerald-400 block">
                    Sisa Kas di Divisi
                </span>
                <span class="text-sm font-black text-emerald-700 dark:text-emerald-300 mt-0.5 block">
                    Rp {{ number_format($sisaKasInt, 0, ',', '.') }}
                </span>
            </div>
        </div>

        <!-- Input Nominal Pagu Anggaran -->
        <div class="space-y-2">
            <div class="flex items-center justify-between gap-2">
                <label for="inputNominalPaguEdit"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    Nominal Pagu Anggaran Baru <span class="text-rose-500">*</span>
                </label>
                <span id="previewNominalPaguFormatted"
                    class="text-[11px] font-black text-primary dark:text-primary-dark">
                    Rp {{ number_format($nominalPaguInt, 0, ',', '.') }}
                </span>
            </div>

            <div class="relative">
                <div
                    class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none font-black text-xs text-zinc-500 dark:text-zinc-400">
                    Rp
                </div>
                <input type="number" name="nominal_pagu" id="inputNominalPaguEdit" value="{{ $nominalPaguInt }}"
                    min="0" step="1" required oninput="updatePaguModalPreview()"
                    class="m3-input-glass w-full !pl-10 font-black text-sm text-zinc-900 dark:text-white">
            </div>

            <!-- Tombol Cepat Penyesuaian Nominal -->
            <div class="flex flex-wrap items-center gap-1.5 pt-0.5">
                <span class="text-[10px] font-bold text-zinc-400 mr-0.5">Tambah cepat:</span>
                <button type="button" onclick="tambahNominalPaguEdit(100000)"
                    class="px-2 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-[10px] font-bold transition-colors">
                    +100 rb
                </button>
                <button type="button" onclick="tambahNominalPaguEdit(250000)"
                    class="px-2 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-[10px] font-bold transition-colors">
                    +250 rb
                </button>
                <button type="button" onclick="tambahNominalPaguEdit(500000)"
                    class="px-2 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-[10px] font-bold transition-colors">
                    +500 rb
                </button>
                <button type="button" onclick="tambahNominalPaguEdit(1000000)"
                    class="px-2 py-1 rounded-lg bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-700 dark:text-zinc-300 text-[10px] font-bold transition-colors">
                    +1 jt
                </button>
                @if ($totalTersalurkanInt > 0)
                    <button type="button" onclick="setNominalPaguEdit({{ $totalTersalurkanInt }})"
                        class="px-2 py-1 rounded-lg bg-blue-500/10 hover:bg-blue-500/20 text-blue-600 dark:text-blue-400 text-[10px] font-bold transition-colors">
                        Samakan Tersalurkan
                    </button>
                @endif
            </div>

            <!-- Estimasi Sisa Belum Cair -->
            <div
                class="flex items-center justify-between px-3 py-2 rounded-xl bg-zinc-100/70 dark:bg-zinc-800/50 border border-zinc-200/70 dark:border-zinc-700/60 text-[11px]">
                <span class="font-semibold text-zinc-500 dark:text-zinc-400">Estimasi Sisa Pagu Belum Cair:</span>
                <span id="previewSisaBelumCair" class="font-black text-zinc-900 dark:text-white">
                    Rp {{ number_format($sisaBelumCairInt, 0, ',', '.') }}
                </span>
            </div>

            <!-- Peringatan Jika Pagu Baru < Tersalurkan -->
            <div id="warningPaguKurangDariSalur"
                class="{{ $nominalPaguInt < $totalTersalurkanInt ? '' : 'hidden' }} px-3 py-2 rounded-xl bg-amber-500/10 border border-amber-500/25 text-amber-700 dark:text-amber-300 text-[11px] font-semibold flex items-start gap-2">
                <i class="bi bi-exclamation-triangle-fill text-xs mt-0.5 shrink-0"></i>
                <span>
                    Nominal pagu lebih kecil dari total dana yang sudah tersalurkan
                    (<strong>Rp {{ number_format($totalTersalurkanInt, 0, ',', '.') }}</strong>).
                </span>
            </div>
        </div>

        <!-- Status Pagu -->
        <div class="space-y-1.5">
            <div class="flex items-center justify-between gap-2">
                <label for="selectStatusPaguEdit"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    Status Pagu <span class="text-rose-500">*</span>
                </label>
                <span class="px-2 py-0.5 rounded-md text-[10px] font-bold uppercase {{ $divisi->status_pagu_badge_color }}">
                    Saat ini: {{ $divisi->status_pagu }}
                </span>
            </div>
            <div class="relative">
                <select name="status_pagu" id="selectStatusPaguEdit"
                    class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9">
                    <option value="Draft" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ $divisi->status_pagu === 'Draft' ? 'selected' : '' }}>
                        Draft &mdash; Pengajuan Awal
                    </option>
                    <option value="Disetujui" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ $divisi->status_pagu === 'Disetujui' ? 'selected' : '' }}>
                        Disetujui &mdash; Dapat Dicairkan
                    </option>
                    <option value="Dikunci" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                        {{ $divisi->status_pagu === 'Dikunci' ? 'selected' : '' }}>
                        Dikunci &mdash; Final / Selesai
                    </option>
                </select>
                <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>
            <p class="text-[10px] text-zinc-500 dark:text-zinc-400">
                Pagu disesuaikan berdasarkan musyawarah BPH atau revisi anggaran kegiatan Ikhtibar.
            </p>
        </div>
    </div>

    <!-- Modal Footer -->
    <div
        class="bg-zinc-50/90 dark:bg-zinc-900/95 border-t border-zinc-200/80 dark:border-zinc-800 px-5 py-3.5 flex items-center justify-end gap-2.5">
        <button type="button" data-dismiss="modal" command="close" commandfor="modal-action"
            class="m3-btn-secondary text-xs">
            Batal
        </button>
        <button type="submit" class="m3-btn-primary text-xs">
            <i class="bi bi-check2-circle text-sm"></i>
            <span>Simpan Perubahan Pagu</span>
        </button>
    </div>
</form>

<script>
    (function () {
        const totalTersalurkan = {{ $totalTersalurkanInt }};

        function formatRupiahModal(num) {
            const safe = Math.max(0, Math.round(Number(num) || 0));
            return 'Rp ' + safe.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.');
        }

        window.updatePaguModalPreview = function () {
            const input = document.getElementById('inputNominalPaguEdit');
            if (!input) return;
            const val = Math.max(0, parseInt(input.value || '0', 10) || 0);
            const sisa = Math.max(0, val - totalTersalurkan);

            const elFormatted = document.getElementById('previewNominalPaguFormatted');
            const elSisa = document.getElementById('previewSisaBelumCair');
            const elWarn = document.getElementById('warningPaguKurangDariSalur');

            if (elFormatted) elFormatted.textContent = formatRupiahModal(val);
            if (elSisa) elSisa.textContent = formatRupiahModal(sisa);
            if (elWarn) elWarn.classList.toggle('hidden', val >= totalTersalurkan);
        };

        window.tambahNominalPaguEdit = function (delta) {
            const input = document.getElementById('inputNominalPaguEdit');
            if (!input) return;
            const current = Math.max(0, parseInt(input.value || '0', 10) || 0);
            input.value = current + delta;
            window.updatePaguModalPreview();
        };

        window.setNominalPaguEdit = function (value) {
            const input = document.getElementById('inputNominalPaguEdit');
            if (!input) return;
            input.value = Math.max(0, parseInt(value || '0', 10) || 0);
            window.updatePaguModalPreview();
        };
    })();
</script>
