@section('title', 'Wali Murid')

<x-app-layout>

    <!-- Header Page -->
    <div class="mb-6 md:mb-8 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 relative z-10">
        <div class="flex items-center gap-3">
            <a href="{{ route('wali-murid.index') }}"
                class="w-10 h-10 bg-zinc-100 hover:bg-zinc-200 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-zinc-600 dark:text-zinc-300 rounded-xl flex items-center justify-center transition-all shadow-2xs active:scale-95 shrink-0 outline-none border border-zinc-200 dark:border-zinc-700"
                title="Kembali">
                <i class="bi bi-arrow-left text-base"></i>
            </a>
            <div>
                <h2
                    class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight">
                    {{ isset($wali) ? 'Edit Profil Keluarga' : 'Tambah Kepala Keluarga (KK)' }}
                </h2>
                <p
                    class="text-xs md:text-[13px] font-medium text-zinc-500 dark:text-zinc-400 mt-0.5">
                    Lengkapi formulir di bawah ini untuk mengelola data penanggung jawab murid.
                </p>
            </div>
        </div>
    </div>

    <!-- Main Form Card -->
    <div class="m3-glass-card p-5 sm:p-8 relative z-10">

        <form action="{{ isset($wali) ? route('wali-murid.update', $wali->id) : route('wali-murid.store') }}"
            method="POST" class="space-y-6">
            @csrf
            @if (isset($wali))
                @method('PUT')
            @endif

            <!-- Grid Input -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-5 md:gap-6">

                <!-- No KK -->
                <div>
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        No. KK (16 Digit)
                    </label>
                    <input type="text" name="no_kk" maxlength="16" value="{{ old('no_kk', $wali->no_kk ?? '') }}"
                        placeholder="Opsional (Kosongkan jika belum ada)"
                        class="m3-input-glass w-full text-xs font-bold font-mono {{ $errors->has('no_kk') ? '!border-red-500 !ring-red-500/20' : '' }}">
                    @error('no_kk')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>

                <!-- Status Penanggung Jawab -->
                <div>
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        Status Penanggung Jawab <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative group/select">
                        <select name="kepala_keluarga"
                            class="m3-input-glass w-full !pr-9 text-xs font-bold cursor-pointer appearance-none {{ $errors->has('kepala_keluarga') ? '!border-red-500 !ring-red-500/20' : '' }}">
                            <option value="Ayah" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                                {{ old('kepala_keluarga', $wali->kepala_keluarga ?? '') == 'Ayah' ? 'selected' : '' }}>
                                Ayah</option>
                            <option value="Ibu" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                                {{ old('kepala_keluarga', $wali->kepala_keluarga ?? '') == 'Ibu' ? 'selected' : '' }}>
                                Ibu</option>
                            <option value="Wali" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                                {{ old('kepala_keluarga', $wali->kepala_keluarga ?? '') == 'Wali' ? 'selected' : '' }}>
                                Wali / Keluarga Lainnya</option>
                        </select>
                        <div
                            class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                    @error('kepala_keluarga')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>

                <!-- Nama Lengkap -->
                <div>
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        Nama Lengkap Penanggung Jawab <span class="text-rose-500">*</span>
                    </label>
                    <input type="text" name="nama_kepala_keluarga"
                        value="{{ old('nama_kepala_keluarga', $wali->nama_kepala_keluarga ?? '') }}"
                        placeholder="Nama sesuai KK / KTP..." required
                        class="m3-input-glass w-full text-xs font-bold uppercase {{ $errors->has('nama_kepala_keluarga') ? '!border-red-500 !ring-red-500/20' : '' }}"
                        oninput="this.value = this.value.toUpperCase()">
                    @error('nama_kepala_keluarga')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>

                <!-- No HP / WA -->
                <div>
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        No. HP / WhatsApp
                    </label>
                    <input type="text" name="no_hp" value="{{ old('no_hp', $wali->no_hp ?? '') }}"
                        placeholder="Cth: 08123456789"
                        class="m3-input-glass w-full text-xs font-bold font-mono {{ $errors->has('no_hp') ? '!border-red-500 !ring-red-500/20' : '' }}">
                    @error('no_hp')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>

                <!-- Zonasi Kampung -->
                <div class="md:col-span-2">
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        Zonasi Kampung <span class="text-rose-500">*</span>
                    </label>
                    <div class="relative group/select">
                        <select name="kampung_id" required
                            class="m3-input-glass w-full !pr-9 text-xs font-bold cursor-pointer appearance-none {{ $errors->has('kampung_id') ? '!border-red-500 !ring-red-500/20' : '' }}">
                            <option value="" disabled class="bg-white dark:bg-zinc-900 text-zinc-500"
                                {{ !old('kampung_id', $wali->kampung_id ?? '') ? 'selected' : '' }}>-- Pilih Kampung --
                            </option>
                            @foreach ($kampungs as $kp)
                                <option value="{{ $kp->id }}" class="bg-white dark:bg-zinc-900 text-zinc-800 dark:text-white"
                                    {{ old('kampung_id', $wali->kampung_id ?? '') == $kp->id ? 'selected' : '' }}>
                                    {{ $kp->nama_kampung }}
                                </option>
                            @endforeach
                        </select>
                        <div
                            class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400">
                            <i class="bi bi-chevron-down text-xs font-bold"></i>
                        </div>
                    </div>
                    @error('kampung_id')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>

                <!-- Alamat Detail -->
                <div class="md:col-span-2">
                    <label
                        class="block text-[11px] font-black text-zinc-700 dark:text-zinc-300 uppercase tracking-wider mb-1.5 ml-1">
                        Alamat Detail
                    </label>
                    <textarea name="alamat_detail" rows="2" placeholder="Nama jalan, RT/RW, gang, atau patokan rumah..."
                        class="m3-input-glass w-full !p-3 text-xs font-bold custom-scrollbar {{ $errors->has('alamat_detail') ? '!border-red-500 !ring-red-500/20' : '' }}">{{ old('alamat_detail', $wali->alamat_detail ?? '') }}</textarea>
                    @error('alamat_detail')
                        <p class="text-[11px] font-bold text-red-500 dark:text-red-400 mt-1.5 ml-1 flex items-center">
                            <i class="bi bi-exclamation-circle-fill mr-1.5"></i> {{ $message }}
                        </p>
                    @enderror
                </div>
            </div>

            <!-- Area Toggles (Pengaturan Ekstra) -->
            <div
                class="mt-6 flex flex-col sm:flex-row justify-between items-stretch sm:items-center gap-4 p-4 md:p-5 rounded-2xl bg-zinc-50/70 dark:bg-zinc-950/50 border border-zinc-200/80 dark:border-zinc-800 shadow-2xs">

                <!-- Toggle Asatidz -->
                <div class="flex items-center gap-3.5 w-full">
                    <label class="relative inline-flex items-center cursor-pointer shrink-0">
                        <input type="checkbox" name="is_asatidz" value="1" id="is_asatidz" class="sr-only peer"
                            {{ old('is_asatidz', $wali->is_asatidz ?? false) ? 'checked' : '' }}>
                        <div
                            class="w-11 h-6 bg-zinc-200 dark:bg-zinc-700 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-zinc-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all dark:border-zinc-600 peer-checked:bg-amber-500 transition-colors shadow-2xs">
                        </div>
                    </label>
                    <div>
                        <label for="is_asatidz"
                            class="text-xs font-black text-amber-600 dark:text-amber-400 cursor-pointer block uppercase tracking-wider">
                            Keluarga Asatidz
                        </label>
                        <p class="text-[10px] font-bold text-zinc-500 dark:text-zinc-400">
                            Tandai jika penanggung jawab ini juga guru/pengajar di madrasah.
                        </p>
                    </div>
                </div>

                <!-- Pembatas -->
                <div class="hidden sm:block w-px h-10 bg-zinc-200 dark:border-zinc-800 mx-2 shrink-0"></div>

                <!-- Toggle Aktif -->
                <div class="flex items-center gap-3.5 w-full">
                    <label class="relative inline-flex items-center cursor-pointer shrink-0">
                        <input type="checkbox" name="is_active" value="1" id="is_active" class="sr-only peer"
                            {{ old('is_active', $wali->is_active ?? true) ? 'checked' : '' }}>
                        <div
                            class="w-11 h-6 bg-zinc-200 dark:bg-zinc-700 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-zinc-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all dark:border-zinc-600 peer-checked:bg-emerald-500 transition-colors shadow-2xs">
                        </div>
                    </label>
                    <div>
                        <label for="is_active"
                            class="text-xs font-black text-emerald-600 dark:text-emerald-400 cursor-pointer block uppercase tracking-wider">
                            Status KK Aktif
                        </label>
                        <p class="text-[10px] font-bold text-zinc-500 dark:text-zinc-400">
                            Hapus centang jika keluarga ini sudah tidak memiliki murid aktif.
                        </p>
                    </div>
                </div>

            </div>

            <!-- Tombol Submit -->
            <div class="flex justify-end pt-2">
                <button type="submit" class="m3-btn-primary w-full sm:w-auto h-11 px-8 text-xs font-black shadow-2xs group/btn">
                    <i class="bi bi-save2-fill mr-1.5 text-sm"></i>
                    <span>{{ isset($wali) ? 'Simpan Perubahan' : 'Simpan Data Keluarga' }}</span>
                </button>
            </div>

        </form>
    </div>

    <!-- KOTAK HAPUS DATA (HANYA MUNCUL SAAT EDIT) -->
    @if (isset($wali))
        @can('delete wali-murid')
            <!-- Danger Zone -->
            <div class="mt-5 md:mt-6 bg-rose-500/5 dark:bg-rose-950/20 rounded-2xl md:rounded-3xl p-5 sm:p-6 border border-rose-300/40 dark:border-rose-800/40 relative z-10">
                <div class="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">

                    <div class="flex items-start gap-3.5 flex-1">
                        <div
                            class="w-10 h-10 rounded-xl bg-rose-500/20 text-rose-600 dark:text-rose-400 flex items-center justify-center shrink-0 border border-rose-500/30">
                            <i class="bi bi-exclamation-triangle-fill text-lg"></i>
                        </div>
                        <div class="flex-1">
                            <h3 class="text-sm md:text-base font-black text-rose-700 dark:text-rose-400 tracking-tight">
                                Hapus Data Wali Murid
                            </h3>
                            <p class="text-xs font-semibold text-rose-900/80 dark:text-rose-300/80 mt-0.5 max-w-md mb-3">
                                Tindakan ini permanen dan tidak dapat dibatalkan. Seluruh data kepala keluarga dan tagihan terkait akan dihapus.
                                @if (($wali->murids_count ?? 0) > 0)
                                    <span class="block mt-1 text-rose-600 dark:text-rose-400 font-bold">
                                        Catatan: Masih terdapat {{ $wali->murids_count }} murid tertaut pada KK ini (lepaskan tautan murid di halaman Detail terlebih dahulu sebelum menghapus).
                                    </span>
                                @endif
                            </p>

                            <!-- Checkbox Konfirmasi -->
                            <label class="inline-flex items-center gap-2.5 cursor-pointer select-none group">
                                <div class="relative flex items-center justify-center">
                                    <input type="checkbox" id="verify_delete_wali" class="peer sr-only">
                                    <div
                                        class="w-4 h-4 rounded border-2 border-rose-400/60 peer-checked:bg-rose-500 peer-checked:border-rose-500 transition-all bg-white dark:bg-zinc-900">
                                    </div>
                                    <i
                                        class="bi bi-check absolute text-white opacity-0 peer-checked:opacity-100 text-xs font-black transition-opacity pointer-events-none"></i>
                                </div>
                                <span
                                    class="text-[11px] font-black text-rose-700 dark:text-rose-400 uppercase tracking-wider group-hover:text-rose-800 dark:group-hover:text-rose-300 transition-colors">
                                    Saya mengerti dan ingin menghapus data ini
                                </span>
                            </label>
                        </div>
                    </div>

                    <!-- Tombol Hapus -->
                    <div class="w-full sm:w-auto shrink-0 mt-2 sm:mt-0">
                        <form action="{{ route('wali-murid.destroy', $wali->id) }}" method="POST"
                            class="delete-ajax inline m-0 p-0">
                            @csrf @method('DELETE')
                            <button type="submit" id="btn_delete_wali_permanen" disabled
                                class="h-10 w-full sm:w-auto px-5 bg-rose-600 hover:bg-rose-700 dark:bg-rose-700 dark:hover:bg-rose-600 text-white rounded-xl text-xs font-black shadow-2xs transition-all active:scale-95 flex items-center justify-center gap-1.5 outline-none disabled:opacity-40 disabled:cursor-not-allowed disabled:active:scale-100 border border-rose-500/40">
                                <i class="bi bi-trash-fill text-xs"></i>
                                <span>Hapus Permanen</span>
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        @endcan

        @push('script')
            <script>
                const verifyDeleteWaliCheckbox = document.getElementById('verify_delete_wali');
                const btnDeleteWaliPermanen = document.getElementById('btn_delete_wali_permanen');

                if (verifyDeleteWaliCheckbox && btnDeleteWaliPermanen) {
                    verifyDeleteWaliCheckbox.addEventListener('change', function() {
                        btnDeleteWaliPermanen.disabled = !this.checked;
                    });
                }
            </script>
        @endpush
    @endif
</x-app-layout>

