@section('title', 'Catatan Evaluasi Ikhtibar')

<x-app-layout>
    <!-- Header Section -->
    <div class="mb-6 md:mb-8 flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4 relative z-10">
        <div>
            <h2 class="text-2xl md:text-3xl font-black text-zinc-900 dark:text-white tracking-tight mt-1">
                Evaluasi Jalannya Ikhtibar
            </h2>
            <p class="text-[13px] font-semibold text-zinc-500 dark:text-zinc-400 mt-0.5">
                Rekap catatan evaluasi dari BPH, Koordinator Divisi &amp; Dewan Ustadz pada tahap Pra Acara, Saat Acara, dan Pasca Acara
                ({{ $kegiatan->nama_kegiatan }} {{ $kegiatan->ikhtibar_ke }}).
            </p>
        </div>

        <div class="flex flex-wrap items-center gap-2 w-full lg:w-auto justify-end">
            <a href="{{ route('evaluasi-ikhtibar.cetak', request()->only(['tahun_pelajaran_id', 'tahap', 'kelompok', 'divisi_id'])) }}"
                target="_blank"
                class="m3-btn-secondary text-xs flex items-center gap-1.5 py-2.5 px-3.5 shrink-0">
                <i class="bi bi-printer-fill text-sm"></i>
                <span>Cetak Rekap A4</span>
            </a>

            <button type="button" onclick="openModalTambahEvaluasi()"
                class="m3-btn-primary text-xs flex items-center gap-1.5 py-2.5 px-4 shrink-0 cursor-pointer">
                <i class="bi bi-plus-circle-fill text-sm"></i>
                <span>Tambah Evaluasi</span>
            </button>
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

    <!-- KPI Ringkasan 4 Kartu -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6 relative z-10">
        <!-- Total -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-zinc-200/70 dark:border-zinc-800 shadow-sm">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-indigo-500/10 text-indigo-600 dark:text-indigo-400 flex items-center justify-center text-xl border border-indigo-500/20 shrink-0">
                    <i class="bi bi-clipboard2-data-fill"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span class="text-[10px] font-black text-indigo-600 dark:text-indigo-400 uppercase tracking-wider block">
                        Total Evaluasi
                    </span>
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $stats['total'] }} <span class="text-xs font-semibold text-zinc-500">Catatan</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">Semua tahap pelaksanaan</p>
                </div>
            </div>
        </div>

        <!-- Pra Acara -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-sky-500/20 shadow-sm">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-sky-500/10 text-sky-600 dark:text-sky-400 flex items-center justify-center text-xl border border-sky-500/20 shrink-0">
                    <i class="bi bi-calendar2-week-fill"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span class="text-[10px] font-black text-sky-600 dark:text-sky-400 uppercase tracking-wider block">
                        Pra Acara
                    </span>
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $stats['pra_acara'] }} <span class="text-xs font-semibold text-zinc-500">Catatan</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">Tahap persiapan</p>
                </div>
            </div>
        </div>

        <!-- Saat Acara -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-amber-500/20 shadow-sm">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-amber-500/10 text-amber-600 dark:text-amber-400 flex items-center justify-center text-xl border border-amber-500/20 shrink-0">
                    <i class="bi bi-stars"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span class="text-[10px] font-black text-amber-600 dark:text-amber-400 uppercase tracking-wider block">
                        Saat Acara
                    </span>
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $stats['saat_acara'] }} <span class="text-xs font-semibold text-zinc-500">Catatan</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">Pelaksanaan di lapangan</p>
                </div>
            </div>
        </div>

        <!-- Pasca Acara -->
        <div
            class="p-4 rounded-2xl bg-white/80 dark:bg-zinc-900/80 backdrop-blur-xl border border-emerald-500/20 shadow-sm">
            <div class="flex items-center gap-3">
                <div
                    class="w-12 h-12 rounded-xl bg-emerald-500/10 text-emerald-600 dark:text-emerald-400 flex items-center justify-center text-xl border border-emerald-500/20 shrink-0">
                    <i class="bi bi-clipboard2-check-fill"></i>
                </div>
                <div class="min-w-0 flex-1">
                    <span class="text-[10px] font-black text-emerald-600 dark:text-emerald-400 uppercase tracking-wider block">
                        Pasca Acara
                    </span>
                    <h4 class="text-xl font-black text-zinc-900 dark:text-white mt-0.5">
                        {{ $stats['pasca_acara'] }} <span class="text-xs font-semibold text-zinc-500">Catatan</span>
                    </h4>
                    <p class="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">Penutupan &amp; tindak lanjut</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Filter Bar & Tab Tahap -->
    <div class="m3-glass-card rounded-3xl p-4 sm:p-5 mb-6 space-y-4">
        <!-- Tab Cepat Tahap -->
        <div class="flex flex-wrap items-center gap-2">
            @php
                $tahapTabs = [
                    ''            => ['label' => 'Semua Tahap', 'count' => $stats['total']],
                    'pra_acara'   => ['label' => 'Pra Acara', 'count' => $stats['pra_acara']],
                    'saat_acara'  => ['label' => 'Saat Acara', 'count' => $stats['saat_acara']],
                    'pasca_acara' => ['label' => 'Pasca Acara', 'count' => $stats['pasca_acara']],
                ];
            @endphp
            @foreach ($tahapTabs as $tKey => $tInfo)
                @php $isTabActive = ($selectedTahap === $tKey); @endphp
                <a href="{{ route('evaluasi-ikhtibar.index', array_filter([
                        'tahun_pelajaran_id' => $selectedTahunId,
                        'tahap'              => $tKey !== '' ? $tKey : null,
                        'kelompok'           => $selectedKelompok ?: null,
                        'divisi_id'          => $selectedDivisiId ?: null,
                        'search'             => $search ?: null,
                    ])) }}"
                    class="px-3.5 py-2 rounded-xl text-xs font-black transition flex items-center gap-1.5 {{ $isTabActive ? 'bg-emerald-600 text-white shadow-sm' : 'bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 hover:bg-zinc-200 dark:hover:bg-zinc-700' }}">
                    <span>{{ $tInfo['label'] }}</span>
                    <span
                        class="px-1.5 py-0.5 rounded-md text-[10px] {{ $isTabActive ? 'bg-white/20 text-white' : 'bg-zinc-200 dark:bg-zinc-700 text-zinc-700 dark:text-zinc-200' }}">
                        {{ $tInfo['count'] }}
                    </span>
                </a>
            @endforeach
        </div>

        <!-- Form Filter Detail -->
        <form action="{{ route('evaluasi-ikhtibar.index') }}" method="GET"
            class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-3 items-end">
            <input type="hidden" name="tahap" value="{{ $selectedTahap }}">

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Tahun Pelajaran</label>
                <select name="tahun_pelajaran_id" onchange="this.form.submit()"
                    class="m3-input-glass w-full text-xs font-bold cursor-pointer">
                    @foreach ($tahunPelajarans as $tp)
                        <option value="{{ $tp->id }}" {{ $selectedTahunId == $tp->id ? 'selected' : '' }}>
                            {{ $tp->nama_hijriyah }} H | {{ $tp->nama_masehi }} M {{ $tp->is_active ? '(Aktif)' : '' }}
                        </option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Kelompok Pengisi</label>
                <select name="kelompok" onchange="this.form.submit()"
                    class="m3-input-glass w-full text-xs font-bold cursor-pointer">
                    <option value="">Semua (BPH, Divisi &amp; Ustadz)</option>
                    <option value="BPH" {{ $selectedKelompok === 'BPH' ? 'selected' : '' }}>BPH</option>
                    <option value="Divisi" {{ $selectedKelompok === 'Divisi' ? 'selected' : '' }}>Panitia Divisi</option>
                    <option value="Ustadz" {{ $selectedKelompok === 'Ustadz' ? 'selected' : '' }}>Dewan Ustadz</option>
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Divisi Terkait</label>
                <select name="divisi_id" onchange="this.form.submit()"
                    class="m3-input-glass w-full text-xs font-bold cursor-pointer">
                    <option value="">Semua Divisi</option>
                    @foreach ($divisis as $d)
                        <option value="{{ $d->id }}" {{ (string) $selectedDivisiId === (string) $d->id ? 'selected' : '' }}>
                            {{ $d->nama_divisi }}
                        </option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-[11px] font-bold text-zinc-500 dark:text-zinc-400 mb-1">Pencarian</label>
                <input type="text" name="search" value="{{ $search }}" placeholder="Judul, isi evaluasi, pengisi..."
                    class="m3-input-glass w-full text-xs">
            </div>

            <div class="flex items-center gap-2">
                <button type="submit"
                    class="flex-1 px-4 py-2.5 rounded-xl bg-zinc-900 dark:bg-white text-white dark:text-zinc-900 text-xs font-black hover:opacity-90 transition cursor-pointer">
                    <i class="bi bi-funnel-fill me-1"></i> Filter
                </button>
                <a href="{{ route('evaluasi-ikhtibar.index', ['tahun_pelajaran_id' => $selectedTahunId]) }}"
                    class="px-3 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-xs font-bold hover:bg-zinc-200 dark:hover:bg-zinc-700 transition"
                    title="Reset Filter">
                    <i class="bi bi-arrow-counterclockwise"></i>
                </a>
            </div>
        </form>
    </div>

    <!-- Daftar Catatan Evaluasi -->
    <div class="space-y-4">
        @forelse ($evaluasis as $item)
            @php
                $tahapBadgeClass = match ($item->tahap) {
                    'pra_acara'   => 'bg-sky-500/10 text-sky-700 dark:text-sky-300 border-sky-500/20',
                    'saat_acara'  => 'bg-amber-500/10 text-amber-700 dark:text-amber-300 border-amber-500/20',
                    'pasca_acara' => 'bg-emerald-500/10 text-emerald-700 dark:text-emerald-300 border-emerald-500/20',
                    default       => 'bg-zinc-500/10 text-zinc-700 dark:text-zinc-300 border-zinc-500/20',
                };
                $kelompokBadgeClass = match ($item->kelompok_pengisi) {
                    'BPH'    => 'bg-indigo-500/10 text-indigo-700 dark:text-indigo-300 border-indigo-500/20',
                    'Divisi' => 'bg-teal-500/10 text-teal-700 dark:text-teal-300 border-teal-500/20',
                    default  => 'bg-purple-500/10 text-purple-700 dark:text-purple-300 border-purple-500/20',
                };
            @endphp

            <div class="m3-glass-card rounded-3xl p-5 border border-zinc-200/70 dark:border-zinc-800/80">
                <div class="flex flex-col sm:flex-row sm:items-start justify-between gap-3">
                    <div class="flex flex-wrap items-center gap-2">
                        <span class="px-2.5 py-1 rounded-lg text-[11px] font-black border {{ $tahapBadgeClass }}">
                            {{ $item->tahap_label }}
                        </span>
                        <span class="px-2.5 py-1 rounded-lg text-[11px] font-bold border {{ $kelompokBadgeClass }}">
                            @if ($item->divisi)
                                {{ $item->divisi->nama_divisi }} &bull; {{ $item->jabatan_pengisi ?? 'Koordinator Divisi' }}
                            @else
                                {{ $item->kelompok_pengisi }} &bull; {{ $item->jabatan_pengisi ?? '-' }}
                            @endif
                        </span>
                        <span class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400">
                            <i class="bi bi-calendar3 me-1"></i>
                            {{ $item->tanggal_evaluasi ? $item->tanggal_evaluasi->translatedFormat('d F Y') : $item->created_at?->translatedFormat('d F Y') }}
                        </span>
                    </div>

                    @php
                        $editPayload = [
                            'id'                 => $item->id,
                            'tahap'              => $item->tahap,
                            'kelompok_pengisi'   => $item->kelompok_pengisi,
                            'jabatan_pengisi'    => $item->jabatan_pengisi,
                            'divisi_ikhtibar_id' => $item->divisi_ikhtibar_id,
                            'judul'              => $item->judul,
                            'catatan_evaluasi'   => $item->catatan_evaluasi,
                            'saran_perbaikan'    => $item->saran_perbaikan,
                            'tanggal_evaluasi'   => $item->tanggal_evaluasi?->format('Y-m-d'),
                        ];
                    @endphp
                    <div class="flex items-center gap-1.5 shrink-0">
                        <a href="{{ route('evaluasi-ikhtibar.show', $item->id) }}"
                            class="px-2.5 py-1.5 rounded-xl bg-emerald-500/10 hover:bg-emerald-500/20 text-emerald-700 dark:text-emerald-300 text-xs font-bold transition inline-flex items-center gap-1"
                            title="Lihat Detail Lengkap">
                            <i class="bi bi-eye-fill"></i>
                            <span>Detail</span>
                        </a>

                        <button type="button"
                            data-item="{{ json_encode($editPayload) }}"
                            onclick="openModalEditEvaluasi(JSON.parse(this.dataset.item))"
                            class="px-2.5 py-1.5 rounded-xl bg-amber-500/10 hover:bg-amber-500/20 text-amber-700 dark:text-amber-300 text-xs font-bold transition cursor-pointer"
                            title="Edit Catatan">
                            <i class="bi bi-pencil-square me-1"></i> Edit
                        </button>

                        <form action="{{ route('evaluasi-ikhtibar.destroy', $item->id) }}" method="POST"
                            onsubmit="return confirm('Yakin ingin menghapus catatan evaluasi ini?')">
                            @csrf
                            @method('DELETE')
                            <button type="submit"
                                class="px-2.5 py-1.5 rounded-xl bg-rose-500/10 hover:bg-rose-500/20 text-rose-700 dark:text-rose-300 text-xs font-bold transition cursor-pointer"
                                title="Hapus Catatan">
                                <i class="bi bi-trash3-fill"></i>
                            </button>
                        </form>
                    </div>
                </div>

                <a href="{{ route('evaluasi-ikhtibar.show', $item->id) }}" class="block group mt-2.5">
                    <h3 class="text-base font-black text-zinc-900 dark:text-white group-hover:text-emerald-600 dark:group-hover:text-emerald-400 transition line-clamp-1">
                        {{ $item->judul }}
                    </h3>

                    <p class="text-xs sm:text-[13px] text-zinc-600 dark:text-zinc-300 mt-1.5 line-clamp-2 leading-relaxed">
                        {{ $item->catatan_evaluasi }}
                    </p>

                    @if ($item->saran_perbaikan)
                        <div class="mt-2 flex items-center gap-1.5 text-[11px] font-semibold text-emerald-700 dark:text-emerald-300">
                            <i class="bi bi-lightbulb-fill shrink-0"></i>
                            <span class="line-clamp-1">Saran: {{ $item->saran_perbaikan }}</span>
                        </div>
                    @endif
                </a>

                <div
                    class="mt-3 pt-2.5 border-t border-zinc-200/70 dark:border-zinc-800/80 flex flex-wrap items-center justify-between gap-2 text-[11px] text-zinc-500 dark:text-zinc-400">
                    <span class="font-bold text-zinc-700 dark:text-zinc-300">
                        <i class="bi bi-person-badge me-1 text-emerald-500"></i>
                        Diinput oleh: {{ $item->nama_penginput }}
                    </span>
                    <div class="flex items-center gap-3">
                        <span>Diperbarui: {{ $item->updated_at?->translatedFormat('d M Y, H:i') ?? '-' }}</span>
                        <a href="{{ route('evaluasi-ikhtibar.show', $item->id) }}"
                            class="font-black text-emerald-600 dark:text-emerald-400 hover:underline inline-flex items-center gap-0.5">
                            <span>Baca Selengkapnya</span>
                            <i class="bi bi-chevron-right text-[10px]"></i>
                        </a>
                    </div>
                </div>
            </div>
        @empty
            <div class="m3-glass-card rounded-3xl py-14 px-6 text-center">
                <i class="bi bi-clipboard2-x text-4xl text-zinc-400 block mb-3"></i>
                <p class="font-black text-sm text-zinc-700 dark:text-zinc-200">
                    Belum ada catatan evaluasi ikhtibar
                </p>
                <p class="text-xs text-zinc-500 dark:text-zinc-400 mt-1 max-w-md mx-auto">
                    Catatan evaluasi yang diinput oleh BPH dan Koordinator Divisi melalui aplikasi Ustadz maupun panel web akan tampil di sini.
                </p>
            </div>
        @endforelse
    </div>

    <!-- Modal Tambah / Edit Evaluasi -->
    <div id="modalEvaluasi"
        class="fixed inset-0 z-50 hidden items-center justify-center bg-black/50 backdrop-blur-xs p-4">
        <div
            class="bg-white dark:bg-zinc-900 rounded-3xl shadow-2xl border border-zinc-200 dark:border-zinc-800 w-full max-w-xl max-h-[90vh] overflow-y-auto p-6">
            <div class="flex items-center justify-between mb-4">
                <h3 id="modalEvaluasiTitle" class="text-lg font-black text-zinc-900 dark:text-white">
                    Tambah Catatan Evaluasi
                </h3>
                <button type="button" onclick="closeModalEvaluasi()"
                    class="w-8 h-8 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-500 hover:text-zinc-800 dark:hover:text-white flex items-center justify-center cursor-pointer">
                    <i class="bi bi-x-lg text-xs"></i>
                </button>
            </div>

            <form id="formEvaluasi" method="POST" action="{{ route('evaluasi-ikhtibar.store') }}" class="space-y-4">
                @csrf
                <input type="hidden" name="_method" id="evalMethod" value="POST">
                <input type="hidden" name="kegiatan_ikhtibar_id" value="{{ $kegiatan->id }}">
                <input type="hidden" name="tahun_pelajaran_id" value="{{ $selectedTahunId }}">

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Tahap Pelaksanaan *</label>
                        <select name="tahap" id="evalTahap" required
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="pra_acara">Pra Acara</option>
                            <option value="saat_acara">Saat Acara</option>
                            <option value="pasca_acara">Pasca Acara</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Tanggal Evaluasi</label>
                        <input type="date" name="tanggal_evaluasi" id="evalTanggal" value="{{ date('Y-m-d') }}"
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Kelompok Pengisi *</label>
                        <select name="kelompok_pengisi" id="evalKelompok" required
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="BPH">BPH</option>
                            <option value="Divisi">Panitia Divisi</option>
                            <option value="Ustadz">Dewan Ustadz</option>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Divisi Terkait (Opsional)</label>
                        <select name="divisi_ikhtibar_id" id="evalDivisi"
                            class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-bold px-3 py-2.5">
                            <option value="">Umum / BPH</option>
                            @foreach ($divisis as $d)
                                <option value="{{ $d->id }}">{{ $d->nama_divisi }}</option>
                            @endforeach
                        </select>
                    </div>
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Jabatan Pengisi</label>
                    <input type="text" name="jabatan_pengisi" id="evalJabatan" placeholder="Contoh: Ketua / Sekretaris / Koordinator Divisi"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-semibold px-3 py-2.5">
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Judul / Topik Evaluasi *</label>
                    <input type="text" name="judul" id="evalJudul" required maxlength="200"
                        placeholder="Contoh: Kesiapan Panggung & Sound System"
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-semibold px-3 py-2.5">
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Catatan Evaluasi Jalannya Ikhtibar *</label>
                    <textarea name="catatan_evaluasi" id="evalCatatan" rows="4" required maxlength="3000"
                        placeholder="Tuliskan kondisi lapangan, kendala, atau catatan penting..."
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-medium px-3 py-2.5"></textarea>
                </div>

                <div>
                    <label class="block text-xs font-bold text-zinc-600 dark:text-zinc-300 mb-1">Saran / Rekomendasi Perbaikan (Opsional)</label>
                    <textarea name="saran_perbaikan" id="evalSaran" rows="3" maxlength="2000"
                        placeholder="Usulan perbaikan untuk Ikhtibar berikutnya..."
                        class="w-full rounded-xl border border-zinc-200 dark:border-zinc-700 bg-zinc-50 dark:bg-zinc-800 text-xs font-medium px-3 py-2.5"></textarea>
                </div>

                <div class="flex items-center justify-end gap-2 pt-2">
                    <button type="button" onclick="closeModalEvaluasi()"
                        class="px-4 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-300 text-xs font-bold cursor-pointer">
                        Batal
                    </button>
                    <button type="submit"
                        class="px-5 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-black shadow-sm cursor-pointer">
                        Simpan Evaluasi
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        const storeEvaluasiUrl = @json(route('evaluasi-ikhtibar.store'));
        const updateEvaluasiBaseUrl = @json(url('evaluasi-ikhtibar'));

        function openModalTambahEvaluasi() {
            const modal = document.getElementById('modalEvaluasi');
            document.getElementById('modalEvaluasiTitle').textContent = 'Tambah Catatan Evaluasi';
            document.getElementById('formEvaluasi').action = storeEvaluasiUrl;
            document.getElementById('evalMethod').value = 'POST';
            document.getElementById('evalTahap').value = @json($selectedTahap ?: 'pra_acara');
            document.getElementById('evalTanggal').value = @json(date('Y-m-d'));
            document.getElementById('evalKelompok').value = 'BPH';
            document.getElementById('evalDivisi').value = '';
            document.getElementById('evalJabatan').value = '';
            document.getElementById('evalJudul').value = '';
            document.getElementById('evalCatatan').value = '';
            document.getElementById('evalSaran').value = '';
            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function openModalEditEvaluasi(item) {
            const modal = document.getElementById('modalEvaluasi');
            document.getElementById('modalEvaluasiTitle').textContent = 'Edit Catatan Evaluasi';
            document.getElementById('formEvaluasi').action = `${updateEvaluasiBaseUrl}/${item.id}`;
            document.getElementById('evalMethod').value = 'PUT';
            document.getElementById('evalTahap').value = item.tahap || 'pra_acara';
            document.getElementById('evalTanggal').value = item.tanggal_evaluasi || @json(date('Y-m-d'));
            document.getElementById('evalKelompok').value = item.kelompok_pengisi || 'BPH';
            document.getElementById('evalDivisi').value = item.divisi_ikhtibar_id || '';
            document.getElementById('evalJabatan').value = item.jabatan_pengisi || '';
            document.getElementById('evalJudul').value = item.judul || '';
            document.getElementById('evalCatatan').value = item.catatan_evaluasi || '';
            document.getElementById('evalSaran').value = item.saran_perbaikan || '';
            modal.classList.remove('hidden');
            modal.classList.add('flex');
        }

        function closeModalEvaluasi() {
            const modal = document.getElementById('modalEvaluasi');
            modal.classList.add('hidden');
            modal.classList.remove('flex');
        }
    </script>
</x-app-layout>
