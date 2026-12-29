@php
    $nominalInt = (int) round((float) $transaksi->nominal);
    $tanggalValue = $transaksi->tanggal_penyaluran ? $transaksi->tanggal_penyaluran->format('Y-m-d') : date('Y-m-d');
    $kategoriAktif = $transaksi->kategori_penarikan ?: 'Sisa Kas Fisik';
@endphp

<form action="{{ route('pagu-divisi-ikhtibar.update-transaksi', $transaksi->id) }}" method="POST"
    enctype="multipart/form-data" data-modal-size="lg" class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf
    @method('PUT')

    <!-- Modal Header -->
    <div
        class="bg-zinc-50/90 dark:bg-zinc-900/95 border-b border-zinc-200/80 dark:border-zinc-800 px-5 py-4 flex items-start justify-between gap-3">
        <div class="flex items-start gap-3 min-w-0">
            <div
                class="w-10 h-10 rounded-xl {{ $isPenyaluran ? 'bg-blue-500/10 text-blue-600 dark:text-blue-400 border-blue-500/20' : 'bg-teal-500/10 text-teal-600 dark:text-teal-400 border-teal-500/20' }} border flex items-center justify-center shrink-0 mt-0.5">
                <i class="bi bi-pencil-square text-base"></i>
            </div>
            <div class="min-w-0">
                <div class="flex items-center gap-1.5 flex-wrap">
                    <span
                        class="text-[10px] font-black uppercase tracking-wider px-2 py-0.5 rounded-md border {{ $isPenyaluran ? 'text-blue-600 dark:text-blue-400 bg-blue-500/10 border-blue-500/20' : 'text-teal-600 dark:text-teal-400 bg-teal-500/10 border-teal-500/20' }}">
                        {{ $isPenyaluran ? 'Edit Penyaluran Dana' : 'Edit Penarikan / Realokasi' }}
                    </span>
                    <span
                        class="text-[10px] font-mono font-bold uppercase text-zinc-500 dark:text-zinc-400 bg-zinc-200/70 dark:bg-zinc-800 px-2 py-0.5 rounded-md">
                        {{ $transaksi->kode_penyaluran }}
                    </span>
                </div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight mt-1 truncate">
                    {{ $divisi->nama_divisi }}
                </h3>
                <p class="text-[11px] font-medium text-zinc-500 dark:text-zinc-400 mt-0.5">
                    @if ($isPenyaluran && $transaksi->termin_ke)
                        Pencairan Termin ke-{{ $transaksi->termin_ke }} &bull;
                    @endif
                    Tercatat {{ $transaksi->tanggal_penyaluran?->format('d/m/Y') ?? '-' }}
                </p>
            </div>
        </div>
        <button type="button" data-dismiss="modal" command="close" commandfor="modal-action"
            class="w-8 h-8 flex items-center justify-center rounded-xl bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-500 hover:text-zinc-800 dark:text-zinc-400 dark:hover:text-white transition-colors shrink-0">
            <i class="bi bi-x-lg text-xs font-bold"></i>
        </button>
    </div>

    <!-- Modal Body -->
    <div class="p-5 md:p-6 overflow-y-auto custom-scrollbar flex-1 space-y-4 text-xs">
        <!-- Ringkasan Posisi Anggaran Divisi -->
        <div class="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
            <div class="p-3 rounded-xl bg-zinc-50 dark:bg-zinc-800/50 border border-zinc-200/80 dark:border-zinc-700/60">
                <span class="text-[10px] font-bold uppercase tracking-wider text-zinc-500 dark:text-zinc-400 block">
                    Pagu Divisi
                </span>
                <span class="text-sm font-black text-zinc-900 dark:text-white mt-0.5 block">
                    Rp {{ number_format((float) $divisi->nominal_pagu, 0, ',', '.') }}
                </span>
            </div>
            <div class="p-3 rounded-xl bg-blue-50/50 dark:bg-blue-950/30 border border-blue-200 dark:border-blue-800/40">
                <span class="text-[10px] font-bold uppercase tracking-wider text-blue-600 dark:text-blue-400 block">
                    Sudah Tersalurkan
                </span>
                <span class="text-sm font-black text-blue-700 dark:text-blue-300 mt-0.5 block">
                    Rp {{ number_format($divisi->total_tersalurkan, 0, ',', '.') }}
                </span>
            </div>
            <div
                class="col-span-2 sm:col-span-1 p-3 rounded-xl bg-emerald-50/50 dark:bg-emerald-950/30 border border-emerald-200 dark:border-emerald-800/40">
                <span
                    class="text-[10px] font-bold uppercase tracking-wider text-emerald-600 dark:text-emerald-400 block">
                    {{ $isPenyaluran ? 'Belum Cair' : 'Sisa Kas Fisik' }}
                </span>
                <span class="text-sm font-black text-emerald-700 dark:text-emerald-300 mt-0.5 block">
                    Rp {{ number_format($isPenyaluran ? $divisi->sisa_pagu_belum_cair : $divisi->sisa_kas_di_divisi, 0, ',', '.') }}
                </span>
            </div>
        </div>

        @if (!$isPenyaluran)
            <!-- Kategori Penarikan (Hanya untuk Mutasi Penarikan / Realokasi) -->
            <div class="space-y-1.5">
                <label for="editKategoriPenarikan"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    Skema / Kategori Penarikan <span class="text-rose-500">*</span>
                </label>
                <div class="relative">
                    <select name="kategori_penarikan" id="editKategoriPenarikan" onchange="toggleEditRealokasiDivisi()"
                        class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                        <option value="Sisa Kas Fisik" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $kategoriAktif === 'Sisa Kas Fisik' ? 'selected' : '' }}>
                            Sisa Kas Fisik &mdash; Pengembalian uang sisa belanja ke BPH
                        </option>
                        <option value="Tarik Sisa Alokasi" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $kategoriAktif === 'Tarik Sisa Alokasi' ? 'selected' : '' }}>
                            Tarik Sisa Alokasi &mdash; Kurangi plafon pagu belum cair
                        </option>
                        <option value="Realokasi Antar Divisi" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $kategoriAktif === 'Realokasi Antar Divisi' ? 'selected' : '' }}>
                            Realokasi Antar Divisi &mdash; Alihkan sisa pagu ke divisi lain
                        </option>
                    </select>
                    <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>
            </div>

            <!-- Divisi Tujuan Realokasi -->
            <div id="boxEditDivisiTujuan"
                class="{{ $kategoriAktif === 'Realokasi Antar Divisi' ? '' : 'hidden' }} space-y-1.5 p-3 rounded-xl bg-zinc-50 dark:bg-zinc-800/50 border border-zinc-200/80 dark:border-zinc-700/60">
                <label for="editDivisiTujuanSelect"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    Divisi Tujuan Penerima Realokasi <span class="text-rose-500">*</span>
                </label>
                <div class="relative">
                    <select name="divisi_tujuan_realokasi_id" id="editDivisiTujuanSelect"
                        class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9">
                        <option value="" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100">
                            -- Pilih Divisi Penerima Alihan Dana --
                        </option>
                        @foreach ($divisiLain as $dl)
                            <option value="{{ $dl->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                {{ (int) $transaksi->divisi_tujuan_realokasi_id === (int) $dl->id ? 'selected' : '' }}>
                                {{ $dl->nama_divisi }} (Pagu: Rp {{ number_format((float) $dl->nominal_pagu, 0, ',', '.') }})
                            </option>
                        @endforeach
                    </select>
                    <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>
            </div>
        @endif

        <!-- Nominal & Tanggal -->
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div class="space-y-1.5">
                <div class="flex items-center justify-between gap-2">
                    <label for="editNominalMutasi"
                        class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                        {{ $isPenyaluran ? 'Nominal Pencairan' : 'Nominal Penarikan' }} <span class="text-rose-500">*</span>
                    </label>
                    <span id="previewNominalMutasiEdit"
                        class="text-[11px] font-black {{ $isPenyaluran ? 'text-blue-600 dark:text-blue-400' : 'text-teal-600 dark:text-teal-400' }}">
                        Rp {{ number_format($nominalInt, 0, ',', '.') }}
                    </span>
                </div>
                <div class="relative">
                    <div
                        class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none font-black text-xs text-zinc-500 dark:text-zinc-400">
                        Rp
                    </div>
                    <input type="number" name="nominal" id="editNominalMutasi" value="{{ $nominalInt }}" min="1"
                        step="1" required oninput="updateEditMutasiNominalPreview()"
                        class="m3-input-glass w-full !pl-10 font-black text-sm {{ $isPenyaluran ? 'text-blue-600 dark:text-blue-400' : 'text-teal-600 dark:text-teal-400' }}">
                </div>
            </div>

            <div class="space-y-1.5">
                <label for="editTanggalMutasi"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    {{ $isPenyaluran ? 'Tanggal Penyaluran' : 'Tanggal Penarikan' }} <span class="text-rose-500">*</span>
                </label>
                <input type="date" name="tanggal_penyaluran" id="editTanggalMutasi" value="{{ $tanggalValue }}"
                    class="m3-input-glass w-full font-bold" required>
            </div>
        </div>

        <!-- Penyalur/Penyerah & Penerima -->
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            @if ($isPenyaluran)
                <!-- Disalurkan Oleh (BPH / Admin) -->
                <div class="space-y-1.5">
                    <label for="editDisalurkanOleh"
                        class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                        Disalurkan Oleh (BPH / Admin) <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative">
                        <select name="disalurkan_oleh_id" id="editDisalurkanOleh"
                            class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                            @foreach ($bphPengelola as $bph)
                                <option value="{{ $bph->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                    {{ (int) $transaksi->disalurkan_oleh_id === (int) $bph->id ? 'selected' : '' }}>
                                    {{ $bph->nama_tampil }} ({{ $bph->jabatan }})
                                </option>
                            @endforeach
                            <option value="admin" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                {{ $transaksi->is_disalurkan_admin ? 'selected' : '' }}>
                                {{ $adminUser?->name ?? 'Administrator' }} (Administrator / Kas Tabungan)
                            </option>
                        </select>
                        <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                </div>

                <!-- Penerima Dana -->
                <div class="space-y-1.5">
                    <label for="editPenerimaDana"
                        class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                        Penerima Dana <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative">
                        <select name="penerima_panitia_id" id="editPenerimaDana"
                            class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                            @foreach ($personelUmum as $p)
                                <option value="{{ $p->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                    {{ (int) $transaksi->penerima_panitia_id === (int) $p->id ? 'selected' : '' }}>
                                    {{ $p->nama_tampil }} &mdash; {{ $p->jabatan }} ({{ $p->kelompok_jabatan === 'BPH' ? 'BPH Inti' : ($p->divisi?->nama_divisi ?? 'Divisi') }})
                                </option>
                            @endforeach
                        </select>
                        <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                </div>
            @else
                <!-- Diserahkan Oleh (Divisi / BPH) -->
                <div class="space-y-1.5">
                    <label for="editDiserahkanOleh"
                        class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                        Diserahkan Oleh <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative">
                        <select name="disalurkan_oleh_id" id="editDiserahkanOleh"
                            class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                            @foreach ($personelUmum as $p)
                                <option value="{{ $p->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                    {{ (int) $transaksi->disalurkan_oleh_id === (int) $p->id ? 'selected' : '' }}>
                                    {{ $p->nama_tampil }} &mdash; {{ $p->jabatan }} ({{ $p->kelompok_jabatan === 'BPH' ? 'BPH Inti' : ($p->divisi?->nama_divisi ?? 'Divisi') }})
                                </option>
                            @endforeach
                        </select>
                        <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                </div>

                <!-- Diterima Kembali Oleh (BPH / Admin) -->
                <div class="space-y-1.5">
                    <label for="editDiterimaOleh"
                        class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                        Diterima Kembali Oleh (BPH / Admin) <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative">
                        <select name="penerima_panitia_id" id="editDiterimaOleh"
                            class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                            @foreach ($bphPengelola as $bph)
                                <option value="{{ $bph->id }}" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                    {{ (int) $transaksi->penerima_panitia_id === (int) $bph->id ? 'selected' : '' }}>
                                    {{ $bph->nama_tampil }} ({{ $bph->jabatan }})
                                </option>
                            @endforeach
                            <option value="admin" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                                {{ $transaksi->is_diterima_admin ? 'selected' : '' }}>
                                {{ $adminUser?->name ?? 'Administrator' }} (Administrator)
                            </option>
                        </select>
                        <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                </div>
            @endif
        </div>

        <!-- Metode & Bukti Serah Terima -->
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div class="space-y-1.5">
                <label for="editMetodeMutasi"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    {{ $isPenyaluran ? 'Metode Penyerahan' : 'Metode Pengembalian' }} <span class="text-rose-500">*</span>
                </label>
                <div class="relative">
                    <select name="metode_penyaluran" id="editMetodeMutasi"
                        class="m3-input-glass w-full font-bold appearance-none cursor-pointer !pr-9" required>
                        <option value="Tunai" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $transaksi->metode_penyaluran === 'Tunai' ? 'selected' : '' }}>
                            Tunai / Uang Fisik
                        </option>
                        <option value="Transfer" class="bg-white dark:bg-zinc-900 text-zinc-900 dark:text-zinc-100"
                            {{ $transaksi->metode_penyaluran === 'Transfer' ? 'selected' : '' }}>
                            Transfer Bank / E-Wallet
                        </option>
                    </select>
                    <div class="absolute inset-y-0 right-0 pr-3 flex items-center pointer-events-none text-zinc-400">
                        <i class="bi bi-chevron-down text-xs font-bold"></i>
                    </div>
                </div>
            </div>

            <div class="space-y-1.5">
                <label for="editBuktiSerahTerima"
                    class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                    Bukti Serah Terima (Opsional)
                </label>
                <input type="file" name="bukti_serah_terima" id="editBuktiSerahTerima" accept="image/*"
                    class="text-[11px] text-zinc-500 file:mr-2 file:py-1 file:px-2 file:rounded file:border-0 file:text-[10px] file:font-bold {{ $isPenyaluran ? 'file:bg-blue-500/10 file:text-blue-600' : 'file:bg-teal-500/10 file:text-teal-600' }}">
                @if ($transaksi->bukti_serah_terima)
                    <div class="flex items-center justify-between gap-2 pt-1">
                        <a href="{{ asset('storage/' . $transaksi->bukti_serah_terima) }}" target="_blank"
                            class="text-[10px] font-bold text-primary dark:text-primary-dark hover:underline inline-flex items-center gap-1">
                            <i class="bi bi-image"></i>
                            <span>Lihat bukti saat ini</span>
                        </a>
                        <label class="inline-flex items-center gap-1 text-[10px] font-semibold text-rose-500 cursor-pointer">
                            <input type="checkbox" name="hapus_bukti" value="1" class="rounded">
                            <span>Hapus bukti</span>
                        </label>
                    </div>
                @endif
            </div>
        </div>

        <!-- Catatan -->
        <div class="space-y-1.5">
            <label for="editCatatanMutasi"
                class="block font-bold text-zinc-700 dark:text-zinc-300 uppercase tracking-wider text-[11px]">
                Catatan Transaksi
            </label>
            <textarea name="catatan" id="editCatatanMutasi" rows="2"
                placeholder="Tambahkan keterangan transaksi mutasi..."
                class="m3-input-glass w-full text-xs">{{ $transaksi->catatan }}</textarea>
        </div>
    </div>

    <!-- Modal Footer -->
    <div
        class="bg-zinc-50/90 dark:bg-zinc-900/95 border-t border-zinc-200/80 dark:border-zinc-800 px-5 py-3.5 flex items-center justify-end gap-2.5">
        <button type="button" data-dismiss="modal" command="close" commandfor="modal-action"
            class="m3-btn-secondary text-xs">
            Batal
        </button>
        <button type="submit"
            class="m3-btn-primary text-xs {{ $isPenyaluran ? '!bg-blue-600 hover:!bg-blue-700' : '!bg-teal-600 hover:!bg-teal-700' }}">
            <i class="bi bi-check2-circle text-sm"></i>
            <span>Simpan Perubahan</span>
        </button>
    </div>
</form>

<script>
    (function () {
        function formatRupiahEditMutasi(num) {
            const safe = Math.max(0, Math.round(Number(num) || 0));
            return 'Rp ' + safe.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.');
        }

        window.updateEditMutasiNominalPreview = function () {
            const input = document.getElementById('editNominalMutasi');
            const preview = document.getElementById('previewNominalMutasiEdit');
            if (!input || !preview) return;
            preview.textContent = formatRupiahEditMutasi(parseInt(input.value || '0', 10) || 0);
        };

        window.toggleEditRealokasiDivisi = function () {
            const sel = document.getElementById('editKategoriPenarikan');
            const box = document.getElementById('boxEditDivisiTujuan');
            const targetSel = document.getElementById('editDivisiTujuanSelect');
            if (!sel || !box) return;
            const isRealokasi = sel.value === 'Realokasi Antar Divisi';
            box.classList.toggle('hidden', !isRealokasi);
            if (targetSel) {
                targetSel.required = isRealokasi;
            }
        };

        window.toggleEditRealokasiDivisi();
    })();
</script>
