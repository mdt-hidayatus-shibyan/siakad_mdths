@section('title', 'Detail Catatan Evaluasi Ikhtibar')

<x-app-layout>
    @php
        $tahapBadgeClass = match ($evaluasi->tahap) {
            'pra_acara'   => 'bg-sky-500/10 text-sky-700 dark:text-sky-300 border-sky-500/20',
            'saat_acara'  => 'bg-amber-500/10 text-amber-700 dark:text-amber-300 border-amber-500/20',
            'pasca_acara' => 'bg-emerald-500/10 text-emerald-700 dark:text-emerald-300 border-emerald-500/20',
            default       => 'bg-zinc-500/10 text-zinc-700 dark:text-zinc-300 border-zinc-500/20',
        };
        $kelompokBadgeClass = match ($evaluasi->kelompok_pengisi) {
            'BPH'    => 'bg-indigo-500/10 text-indigo-700 dark:text-indigo-300 border-indigo-500/20',
            'Divisi' => 'bg-teal-500/10 text-teal-700 dark:text-teal-300 border-teal-500/20',
            default  => 'bg-purple-500/10 text-purple-700 dark:text-purple-300 border-purple-500/20',
        };
    @endphp

    <!-- Header & Navigasi Kembali -->
    <div class="mb-6 flex flex-col sm:flex-row sm:items-center justify-between gap-3 relative z-10">
        <div>
            <a href="{{ route('evaluasi-ikhtibar.index', ['tahun_pelajaran_id' => $evaluasi->tahun_pelajaran_id]) }}"
                class="inline-flex items-center gap-1.5 text-xs font-bold text-zinc-500 hover:text-emerald-600 dark:text-zinc-400 dark:hover:text-emerald-400 transition mb-2">
                <i class="bi bi-arrow-left"></i>
                <span>Kembali ke Daftar Evaluasi</span>
            </a>
            <h2 class="text-2xl font-black text-zinc-900 dark:text-white tracking-tight">
                Detail Catatan Evaluasi
            </h2>
            <p class="text-xs font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                {{ $evaluasi->kegiatanIkhtibar?->nama_kegiatan ?? 'Ikhtibar' }}
                {{ $evaluasi->kegiatanIkhtibar?->ikhtibar_ke }}
                &bull; TP {{ $evaluasi->tahunPelajaran?->nama_hijriyah }} H / {{ $evaluasi->tahunPelajaran?->nama_masehi }} M
            </p>
        </div>

        <div class="flex items-center gap-2 shrink-0">
            <button type="button" onclick="openModalEditDetail()"
                class="px-4 py-2.5 rounded-2xl bg-amber-500/10 hover:bg-amber-500/20 text-amber-700 dark:text-amber-300 text-xs font-black transition cursor-pointer inline-flex items-center gap-1.5">
                <i class="bi bi-pencil-square"></i>
                <span>Edit Evaluasi</span>
            </button>

            <form action="{{ route('evaluasi-ikhtibar.destroy', $evaluasi->id) }}" method="POST"
                onsubmit="return confirm('Yakin ingin menghapus catatan evaluasi ini secara permanen?')">
                @csrf
                @method('DELETE')
                <input type="hidden" name="redirect_index" value="1">
                <button type="submit"
                    class="px-4 py-2.5 rounded-2xl bg-rose-500/10 hover:bg-rose-500/20 text-rose-700 dark:text-rose-300 text-xs font-black transition cursor-pointer inline-flex items-center gap-1.5">
                    <i class="bi bi-trash3-fill"></i>
                    <span>Hapus</span>
                </button>
            </form>
        </div>
    </div>

    @if (session('success'))
        <div
            class="mb-5 p-4 rounded-2xl bg-emerald-500/10 border border-emerald-500/20 text-emerald-700 dark:text-emerald-300 text-xs font-bold flex items-center gap-2.5">
            <i class="bi bi-check-circle-fill text-base shrink-0"></i>
            <span>{{ session('success') }}</span>
        </div>
    @endif

    @if ($errors->any())
        <div
            class="mb-5 p-4 rounded-2xl bg-rose-500/10 border border-rose-500/20 text-rose-700 dark:text-rose-300 text-xs font-bold">
            <ul class="list-disc pl-4 space-y-1">
                @foreach ($errors->all() as $err)
                    <li>{{ $err }}</li>
                @endforeach
            </ul>
        </div>
    @endif

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <!-- Kolom Utama: Isi Lengkap Evaluasi & Saran -->
        <div class="lg:col-span-2 space-y-5">
            <div class="m3-glass-card rounded-3xl p-6 border border-zinc-200/70 dark:border-zinc-800/80">
                <div class="flex flex-wrap items-center gap-2 mb-3">
                    <span class="px-3 py-1 rounded-lg text-xs font-black border {{ $tahapBadgeClass }}">
                        {{ $evaluasi->tahap_label }}
                    </span>
                    <span class="px-3 py-1 rounded-lg text-xs font-bold border {{ $kelompokBadgeClass }}">
                        @if ($evaluasi->divisi)
                            {{ $evaluasi->divisi->nama_divisi }} &bull; {{ $evaluasi->jabatan_pengisi ?? 'Panitia' }}
                        @else
                            {{ $evaluasi->kelompok_pengisi }} &bull; {{ $evaluasi->jabatan_pengisi ?? '-' }}
                        @endif
                    </span>
                </div>

                <h1 class="text-xl font-black text-zinc-900 dark:text-white leading-snug">
                    {{ $evaluasi->judul }}
                </h1>

                <div class="mt-5 pt-5 border-t border-zinc-200/70 dark:border-zinc-800/80">
                    <div class="text-[11px] font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400 mb-2">
                        <i class="bi bi-card-text me-1"></i> Catatan Evaluasi Jalannya Ikhtibar
                    </div>
                    <div class="text-sm text-zinc-800 dark:text-zinc-200 whitespace-pre-line leading-relaxed">
                        {{ $evaluasi->catatan_evaluasi }}
                    </div>
                </div>
            </div>

            @if ($evaluasi->saran_perbaikan)
                <div
                    class="rounded-3xl p-6 bg-emerald-500/5 dark:bg-emerald-500/10 border border-emerald-500/25 shadow-xs">
                    <div
                        class="text-xs font-black uppercase tracking-wider text-emerald-700 dark:text-emerald-300 mb-2 flex items-center gap-1.5">
                        <i class="bi bi-lightbulb-fill"></i>
                        <span>Saran / Rekomendasi Perbaikan</span>
                    </div>
                    <div class="text-sm text-zinc-800 dark:text-zinc-100 whitespace-pre-line leading-relaxed">
                        {{ $evaluasi->saran_perbaikan }}
                    </div>
                </div>
            @endif
        </div>

        <!-- Kolom Samping: Informasi Pengisi & Metadata -->
        <div class="space-y-4">
            <div class="m3-glass-card rounded-3xl p-5 border border-zinc-200/70 dark:border-zinc-800/80 space-y-3.5">
                <h3 class="text-xs font-black uppercase tracking-wider text-zinc-500 dark:text-zinc-400">
                    Informasi Catatan
                </h3>

                <div class="space-y-3 text-xs">
                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Penginput</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">{{ $evaluasi->nama_penginput }}</span>
                    </div>

                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Kelompok</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">{{ $evaluasi->kelompok_pengisi }}</span>
                    </div>

                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Jabatan</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">{{ $evaluasi->jabatan_pengisi ?? '-' }}</span>
                    </div>

                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Bidang / Divisi</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">
                            {{ $evaluasi->divisi?->nama_divisi ?? 'Umum / Panitia Ikhtibar (BPH)' }}
                        </span>
                    </div>

                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Tahap</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">{{ $evaluasi->tahap_label }}</span>
                    </div>

                    <div class="flex items-start justify-between gap-3 pb-2.5 border-b border-zinc-200/60 dark:border-zinc-800/60">
                        <span class="text-zinc-500 dark:text-zinc-400">Tanggal Evaluasi</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">
                            {{ $evaluasi->tanggal_evaluasi ? $evaluasi->tanggal_evaluasi->translatedFormat('d F Y') : '-' }}
                        </span>
                    </div>

                    <div class="flex items-start justify-between gap-3">
                        <span class="text-zinc-500 dark:text-zinc-400">Diperbarui</span>
                        <span class="font-bold text-zinc-900 dark:text-white text-right">
                            {{ $evaluasi->updated_at?->translatedFormat('d M Y, H:i') ?? '-' }}
                        </span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal Edit Evaluasi -->
    <div id="modalEditDetail"
        class="fixed inset-0 z-50 hidden items-center justify-center bg-black/50 backdrop-blur-xs p-4">
        <div
            class="bg-white dark:bg-zinc-900 rounded-3xl shadow-2xl border border-zinc-200 dark:border-zinc-800 w-full max-w-xl max-h-[90vh] overflow-y-auto p-6">
            <div class="flex items-center justify-between mb-4">
                <h3 class="text-lg font-black text-zinc-900 dark:text-white">Edit Catatan Evaluasi</h3>
                <button type="button" onclick="closeModalEditDetail()"
                    class="w-8 h-8 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-500 hover:text-zinc-800 dark:hover:text-white flex items-center justify-center cursor-pointer">
                    <i class="bi bi-x-lg text-xs"></i>
                </button>
            </div>

            <form method="POST" action="{{ route('evaluasi-ikhtibar.update', $evaluasi->id) }}" class="space-y-4">
                @csrf
                @method('PUT')

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Tahap Pelaksanaan *</label>
                        <select name="tahap" required
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="pra_acara" {{ $evaluasi->tahap === 'pra_acara' ? 'selected' : '' }}>Pra Acara</option>
                            <option value="saat_acara" {{ $evaluasi->tahap === 'saat_acara' ? 'selected' : '' }}>Saat Acara</option>
                            <option value="pasca_acara" {{ $evaluasi->tahap === 'pasca_acara' ? 'selected' : '' }}>Pasca Acara</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Tanggal Evaluasi</label>
                        <input type="date" name="tanggal_evaluasi"
                            value="{{ $evaluasi->tanggal_evaluasi?->format('Y-m-d') ?? date('Y-m-d') }}"
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Kelompok Pengisi *</label>
                        <select name="kelompok_pengisi" required
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="BPH" {{ $evaluasi->kelompok_pengisi === 'BPH' ? 'selected' : '' }}>BPH</option>
                            <option value="Divisi" {{ $evaluasi->kelompok_pengisi === 'Divisi' ? 'selected' : '' }}>Panitia Divisi</option>
                            <option value="Ustadz" {{ $evaluasi->kelompok_pengisi === 'Ustadz' ? 'selected' : '' }}>Dewan Ustadz</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Divisi Terkait (Opsional)</label>
                        <select name="divisi_ikhtibar_id"
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="">Umum / BPH</option>
                            @foreach ($divisis as $d)
                                <option value="{{ $d->id }}" {{ (int) $evaluasi->divisi_ikhtibar_id === (int) $d->id ? 'selected' : '' }}>
                                    {{ $d->nama_divisi }}
                                </option>
                            @endforeach
                        </select>
                    </div>
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Jabatan Pengisi</label>
                    <input type="text" name="jabatan_pengisi" value="{{ $evaluasi->jabatan_pengisi }}"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-semibold px-3 py-2.5">
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Judul / Topik Evaluasi *</label>
                    <input type="text" name="judul" value="{{ $evaluasi->judul }}" required maxlength="200"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-semibold px-3 py-2.5">
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Catatan Evaluasi Jalannya Ikhtibar *</label>
                    <textarea name="catatan_evaluasi" rows="5" required maxlength="3000"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-medium px-3 py-2.5">{{ $evaluasi->catatan_evaluasi }}</textarea>
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Saran / Rekomendasi Perbaikan (Opsional)</label>
                    <textarea name="saran_perbaikan" rows="3" maxlength="2000"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-medium px-3 py-2.5">{{ $evaluasi->saran_perbaikan }}</textarea>
                </div>

                <div class="flex items-center justify-end gap-2 pt-2">
                    <button type="button" onclick="closeModalEditDetail()"
                        class="px-4 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-xs font-bold cursor-pointer">
                        Batal
                    </button>
                    <button type="submit"
                        class="px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-black shadow-sm cursor-pointer">
                        Simpan Perubahan
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openModalEditDetail() {
            const modal = document.getElementById('modalEditDetail');
            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function closeModalEditDetail() {
            const modal = document.getElementById('modalEditDetail');
            modal.classList.add('hidden');
            modal.classList.remove('flex');
        }
    </script>
</x-app-layout>
