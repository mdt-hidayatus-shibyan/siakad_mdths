<style>
    .dark select.sek-select,
    .dark select.sek-select option {
        background-color: #09090b;
        color: #f4f4f5;
    }
    select.sek-select option:disabled {
        color: #71717a;
    }
</style>

<!-- Modal Form Tambah Sekretaris Ruangan -->
<form action="{{ route('sekretaris-ruangan.store') }}" method="POST"
    class="ajax-form relative z-10 flex flex-col max-h-[90vh]">
    @csrf

    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-b border-zinc-100 dark:border-zinc-800/80 px-5 py-3.5 flex items-center justify-between">
        <div class="flex items-center gap-3">
            <div
                class="w-9 h-9 rounded-xl bg-primary/10 dark:bg-primary-dark/15 text-primary dark:text-primary-dark flex items-center justify-center shrink-0 border border-primary/20 dark:border-primary-dark/25">
                <i class="bi bi-person-plus-fill text-base"></i>
            </div>
            <div>
                <h3 class="text-base md:text-lg font-black text-zinc-900 dark:text-white tracking-tight">
                    Tetapkan Sekretaris Ruangan
                </h3>
                <p class="text-[11px] font-semibold text-zinc-500 dark:text-zinc-400">
                    1 Murid per Ruangan &amp; Tahun Pelajaran sebagai Pembantu Wali Ruangan
                </p>
            </div>
        </div>
        <button type="button" data-dismiss="modal" command="close" commandfor="dialog"
            class="min-w-[36px] min-h-[36px] flex items-center justify-center rounded-xl hover:bg-zinc-200/60 dark:hover:bg-zinc-800 text-zinc-500 dark:text-zinc-400 outline-none">
            <i class="bi bi-x-lg text-xs font-bold"></i>
        </button>
    </div>

    <div class="p-5 md:p-6 overflow-y-auto custom-scrollbar flex-1 space-y-4">
        <!-- Tahun Pelajaran -->
        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Tahun Pelajaran <span class="text-rose-500">*</span>
            </label>
            <div class="relative group/select">
                <select id="sek_tp_id" name="tahun_pelajaran_id"
                    class="m3-input-glass sek-select w-full appearance-none cursor-pointer !pr-9" required>
                    @foreach ($tahunPelajarans as $tp)
                        <option value="{{ $tp->id }}" {{ (int) $selectedTpId === (int) $tp->id ? 'selected' : '' }}>
                            {{ $tp->nama_hijriyah }} H | {{ $tp->nama_masehi }} M {{ $tp->is_active ? '[Aktif]' : '' }}
                        </option>
                    @endforeach
                </select>
                <div
                    class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark transition-colors">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>
        </div>

        <!-- Ruangan -->
        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Ruangan <span class="text-rose-500">*</span>
            </label>
            <div class="relative group/select">
                <select id="sek_ruangan_id" name="ruangan_id"
                    class="m3-input-glass sek-select w-full appearance-none cursor-pointer !pr-9" required>
                    @forelse ($ruangans as $r)
                        <option value="{{ $r->id }}" {{ (int) $selectedRuanganId === (int) $r->id ? 'selected' : '' }}>
                            {{ $r->nama_ruangan }} ({{ $r->level?->nama_level ?? '-' }}) — Wali: {{ $r->waliRuangan?->nama_lengkap ?? '-' }}
                        </option>
                    @empty
                        <option value="" disabled selected>Seluruh ruangan pada tahun ini sudah memiliki sekretaris</option>
                    @endforelse
                </select>
                <div
                    class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark transition-colors">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>
        </div>

        <!-- Murid (Wajib Anggota Ruangan Terpilih) -->
        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Pilih Murid Anggota Ruangan <span class="text-rose-500">*</span>
            </label>
            <div class="relative group/select">
                <select id="sek_murid_id" name="murid_id"
                    class="m3-input-glass sek-select w-full appearance-none cursor-pointer !pr-9" required>
                    <option value="" disabled selected>-- Pilih Murid Aktif --</option>
                    @foreach ($murids as $m)
                        @php
                            $nismClean = strtolower(preg_replace('/[^a-zA-Z0-9._-]/', '', (string) ($m->nism ?: $m->id)));
                        @endphp
                        <option value="{{ $m->id }}"
                            data-username="sek_{{ $nismClean }}"
                            data-email="sek_{{ $nismClean }}@mdths.sch.id">
                            {{ $m->nama_lengkap }} (NISM: {{ $m->nism ?? '-' }})
                        </option>
                    @endforeach
                </select>
                <div
                    class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none text-zinc-400 group-focus-within/select:text-primary dark:group-focus-within/select:text-primary-dark transition-colors">
                    <i class="bi bi-chevron-down text-xs font-bold"></i>
                </div>
            </div>
        </div>

        <!-- Akun Login Mobile -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5 pt-2 border-t border-zinc-100 dark:border-zinc-800/70">
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Username Login <span class="text-rose-500">*</span>
                </label>
                <input id="sek_username" type="text" name="username" placeholder="Contoh: sek_1485"
                    class="m3-input-glass w-full" required>
            </div>
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Email Login <span class="text-rose-500">*</span>
                </label>
                <input id="sek_email" type="email" name="email" placeholder="sek_1485@mdths.sch.id"
                    class="m3-input-glass w-full" required>
            </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-3.5">
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    No. HP / WhatsApp (Opsional)
                </label>
                <input id="sek_no_hp" type="text" name="no_hp" placeholder="Contoh: 081234567890"
                    class="m3-input-glass w-full">
            </div>
            <div class="space-y-1.5">
                <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                    Kata Sandi Login
                    <span class="text-[10px] font-medium normal-case tracking-normal text-zinc-400">(wajib untuk akun baru, kosongkan jika reuse akun lama)</span>
                </label>
                <input type="password" name="password" placeholder="Minimal 6 karakter"
                    class="m3-input-glass w-full">
            </div>
        </div>

        <div class="space-y-1.5">
            <label class="block text-[11px] font-extrabold text-zinc-500 dark:text-zinc-400 uppercase tracking-wider ml-1">
                Keterangan (Opsional)
            </label>
            <input type="text" name="keterangan" placeholder="Catatan penugasan..." class="m3-input-glass w-full">
        </div>
    </div>

    <div
        class="bg-zinc-50/80 dark:bg-black/40 border-t border-zinc-100 dark:border-zinc-800/80 px-5 py-3.5 flex items-center justify-end gap-2.5">
        <button type="button" data-dismiss="modal" command="close" commandfor="dialog"
            class="px-4 py-2.5 rounded-xl bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 text-xs font-bold">
            Batal
        </button>
        <button type="submit" class="m3-btn-primary text-xs px-5 py-2.5">
            <i class="bi bi-check2-circle mr-1"></i> Simpan Sekretaris
        </button>
    </div>
</form>

<script>
(function () {
    const tpEl = document.getElementById('sek_tp_id');
    const ruangEl = document.getElementById('sek_ruangan_id');
    const muridEl = document.getElementById('sek_murid_id');
    const userEl = document.getElementById('sek_username');
    const emailEl = document.getElementById('sek_email');
    const noHpEl = document.getElementById('sek_no_hp');

    function loadMurids() {
        const tpId = tpEl.value;
        const rId = ruangEl.value;
        if (!tpId || !rId) return;
        fetch(`{{ route('sekretaris-ruangan.murid-by-ruangan') }}?tahun_pelajaran_id=${tpId}&ruangan_id=${rId}`)
            .then(r => r.json())
            .then(res => {
                muridEl.innerHTML = '<option value="" disabled selected>-- Pilih Murid Aktif --</option>';
                (res.murids || []).forEach(m => {
                    const opt = document.createElement('option');
                    opt.value = m.id;
                    opt.textContent = `${m.nama_lengkap} (NISM: ${m.nism})${m.sudah_ditugaskan ? ' [Sudah Sekretaris]' : ''}`;
                    if (m.sudah_ditugaskan) opt.disabled = true;
                    opt.dataset.username = m.suggested_username || '';
                    opt.dataset.email = m.suggested_email || '';
                    opt.dataset.noHp = m.suggested_no_hp || '';
                    muridEl.appendChild(opt);
                });
            });
    }

    if (tpEl) {
        tpEl.addEventListener('change', function () {
            fetch(`{{ route('sekretaris-ruangan.ruangan-by-tahun') }}?tahun_pelajaran_id=${tpEl.value}`)
                .then(r => r.json())
                .then(res => {
                    ruangEl.innerHTML = '';
                    const list = res.ruangans || [];
                    if (!list.length) {
                        ruangEl.innerHTML = '<option value="" disabled selected>Semua ruangan sudah memiliki sekretaris</option>';
                        muridEl.innerHTML = '<option value="" disabled selected>-- Pilih Murid Aktif --</option>';
                        return;
                    }
                    list.forEach(r => {
                        const opt = document.createElement('option');
                        opt.value = r.id;
                        opt.textContent = `${r.nama_ruangan} (${r.nama_level}) — Wali: ${r.wali_nama}`;
                        ruangEl.appendChild(opt);
                    });
                    loadMurids();
                });
        });
    }

    if (ruangEl) {
        ruangEl.addEventListener('change', loadMurids);
    }

    if (muridEl) {
        muridEl.addEventListener('change', function () {
            const opt = muridEl.options[muridEl.selectedIndex];
            if (opt) {
                userEl.value = opt.dataset.username || '';
                emailEl.value = opt.dataset.email || '';
                if (noHpEl) {
                    noHpEl.value = opt.dataset.noHp || '';
                }
            }
        });
    }
})();
</script>
