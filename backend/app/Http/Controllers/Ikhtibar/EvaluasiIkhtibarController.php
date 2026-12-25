<?php

namespace App\Http\Controllers\Ikhtibar;

use App\Http\Controllers\Controller;
use App\Models\Ikhtibar\DivisiIkhtibar;
use App\Models\Ikhtibar\EvaluasiIkhtibar;
use App\Models\Ikhtibar\KegiatanIkhtibar;
use App\Models\Ikhtibar\PanitiaIkhtibar;
use App\Models\TahunPelajaran;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class EvaluasiIkhtibarController extends Controller
{
    public function index(Request $request)
    {
        $tahunPelajarans = TahunPelajaran::orderBy('id', 'desc')->get();
        $tahunAktif = $tahunPelajarans->firstWhere('is_active', true) ?? $tahunPelajarans->first();
        $selectedTahunId = (int) ($request->get('tahun_pelajaran_id') ?? $tahunAktif?->id);

        $kegiatan = KegiatanIkhtibar::firstOrCreate(
            ['tahun_pelajaran_id' => $selectedTahunId],
            [
                'nama_kegiatan'   => 'Ikhtibar & Haflah Akhirussanah',
                'ikhtibar_ke'     => '52 Th',
                'status_kegiatan' => 'Persiapan',
            ]
        );

        $divisis = DivisiIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->where('is_active', true)
            ->orderBy('urutan', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        $baseQuery = EvaluasiIkhtibar::where('tahun_pelajaran_id', $selectedTahunId)
            ->where('kegiatan_ikhtibar_id', $kegiatan->id);

        $stats = [
            'total'       => (clone $baseQuery)->count(),
            'pra_acara'   => (clone $baseQuery)->where('tahap', 'pra_acara')->count(),
            'saat_acara'  => (clone $baseQuery)->where('tahap', 'saat_acara')->count(),
            'pasca_acara' => (clone $baseQuery)->where('tahap', 'pasca_acara')->count(),
        ];

        $selectedTahap = $request->get('tahap', '');
        $selectedKelompok = $request->get('kelompok', '');
        $selectedDivisiId = $request->get('divisi_id', '');
        $search = trim((string) $request->get('search', ''));

        $query = (clone $baseQuery)
            ->with(['divisi', 'ustadz', 'penginput.ustadz'])
            ->orderByDesc('tanggal_evaluasi')
            ->orderByDesc('id');

        if (in_array($selectedTahap, ['pra_acara', 'saat_acara', 'pasca_acara'], true)) {
            $query->where('tahap', $selectedTahap);
        }

        if (in_array($selectedKelompok, ['BPH', 'Divisi', 'Ustadz'], true)) {
            $query->where('kelompok_pengisi', $selectedKelompok);
        }

        if ($selectedDivisiId !== '' && (int) $selectedDivisiId > 0) {
            $query->where('divisi_ikhtibar_id', (int) $selectedDivisiId);
        }

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('judul', 'like', "%{$search}%")
                    ->orWhere('catatan_evaluasi', 'like', "%{$search}%")
                    ->orWhere('saran_perbaikan', 'like', "%{$search}%")
                    ->orWhere('jabatan_pengisi', 'like', "%{$search}%")
                    ->orWhereHas('divisi', fn ($dq) => $dq->where('nama_divisi', 'like', "%{$search}%"))
                    ->orWhereHas('ustadz', fn ($uq) => $uq->where('nama_lengkap', 'like', "%{$search}%"))
                    ->orWhereHas('penginput', fn ($pq) => $pq->where('name', 'like', "%{$search}%"));
            });
        }

        $evaluasis = $query->get();

        return view('ikhtibar.evaluasi.index', compact(
            'tahunPelajarans',
            'selectedTahunId',
            'kegiatan',
            'divisis',
            'stats',
            'evaluasis',
            'selectedTahap',
            'selectedKelompok',
            'selectedDivisiId',
            'search'
        ));
    }

    public function show($id)
    {
        $evaluasi = EvaluasiIkhtibar::with(['divisi', 'ustadz', 'penginput.ustadz', 'kegiatanIkhtibar', 'tahunPelajaran'])
            ->findOrFail($id);

        $divisis = DivisiIkhtibar::where('kegiatan_ikhtibar_id', $evaluasi->kegiatan_ikhtibar_id)
            ->where('is_active', true)
            ->orderBy('urutan', 'asc')
            ->orderBy('id', 'asc')
            ->get();

        return view('ikhtibar.evaluasi.show', compact('evaluasi', 'divisis'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'kegiatan_ikhtibar_id' => 'required|exists:kegiatan_ikhtibars,id',
            'tahun_pelajaran_id'   => 'required|exists:tahun_pelajarans,id',
            'tahap'                => 'required|in:pra_acara,saat_acara,pasca_acara',
            'kelompok_pengisi'     => 'required|in:BPH,Divisi,Ustadz',
            'jabatan_pengisi'      => 'nullable|string|max:120',
            'divisi_ikhtibar_id'   => 'nullable|exists:divisi_ikhtibars,id',
            'judul'                => 'required|string|max:200',
            'catatan_evaluasi'     => 'required|string|max:3000',
            'saran_perbaikan'      => 'nullable|string|max:2000',
            'tanggal_evaluasi'     => 'nullable|date',
        ]);

        $user = Auth::user();
        $jabatan = trim((string) ($validated['jabatan_pengisi'] ?? ''));
        if ($jabatan === '') {
            $jabatan = match ($validated['kelompok_pengisi']) {
                'BPH'    => 'BPH / Administrator',
                'Divisi' => 'Koordinator Divisi',
                default  => 'Dewan Ustadz',
            };
        }

        EvaluasiIkhtibar::create([
            'kegiatan_ikhtibar_id' => $validated['kegiatan_ikhtibar_id'],
            'tahun_pelajaran_id'   => $validated['tahun_pelajaran_id'],
            'tahap'                => $validated['tahap'],
            'kelompok_pengisi'     => $validated['kelompok_pengisi'],
            'jabatan_pengisi'      => $jabatan,
            'divisi_ikhtibar_id'   => $validated['divisi_ikhtibar_id'] ?: null,
            'ustadz_id'            => $user?->ustadz?->id,
            'diinput_oleh'         => $user->id,
            'judul'                => trim($validated['judul']),
            'catatan_evaluasi'     => trim($validated['catatan_evaluasi']),
            'saran_perbaikan'      => filled($validated['saran_perbaikan'] ?? null) ? trim($validated['saran_perbaikan']) : null,
            'tanggal_evaluasi'     => $validated['tanggal_evaluasi'] ?: now()->format('Y-m-d'),
        ]);

        return back()->with('success', 'Catatan evaluasi ikhtibar berhasil ditambahkan.');
    }

    public function update(Request $request, $id)
    {
        $evaluasi = EvaluasiIkhtibar::findOrFail($id);

        $validated = $request->validate([
            'tahap'              => 'required|in:pra_acara,saat_acara,pasca_acara',
            'kelompok_pengisi'   => 'required|in:BPH,Divisi,Ustadz',
            'jabatan_pengisi'    => 'nullable|string|max:120',
            'divisi_ikhtibar_id' => 'nullable|exists:divisi_ikhtibars,id',
            'judul'              => 'required|string|max:200',
            'catatan_evaluasi'   => 'required|string|max:3000',
            'saran_perbaikan'    => 'nullable|string|max:2000',
            'tanggal_evaluasi'   => 'nullable|date',
        ]);

        $evaluasi->update([
            'tahap'              => $validated['tahap'],
            'kelompok_pengisi'   => $validated['kelompok_pengisi'],
            'jabatan_pengisi'    => trim((string) ($validated['jabatan_pengisi'] ?? '')) ?: $evaluasi->jabatan_pengisi,
            'divisi_ikhtibar_id' => $validated['divisi_ikhtibar_id'] ?: null,
            'judul'              => trim($validated['judul']),
            'catatan_evaluasi'   => trim($validated['catatan_evaluasi']),
            'saran_perbaikan'    => filled($validated['saran_perbaikan'] ?? null) ? trim($validated['saran_perbaikan']) : null,
            'tanggal_evaluasi'   => $validated['tanggal_evaluasi'] ?: $evaluasi->tanggal_evaluasi,
        ]);

        return back()->with('success', 'Catatan evaluasi ikhtibar berhasil diperbarui.');
    }

    public function destroy(Request $request, $id)
    {
        $evaluasi = EvaluasiIkhtibar::findOrFail($id);
        $tahunId = $evaluasi->tahun_pelajaran_id;
        $evaluasi->delete();

        if ($request->boolean('redirect_index')) {
            return redirect()
                ->route('evaluasi-ikhtibar.index', ['tahun_pelajaran_id' => $tahunId])
                ->with('success', 'Catatan evaluasi ikhtibar berhasil dihapus.');
        }

        return back()->with('success', 'Catatan evaluasi ikhtibar berhasil dihapus.');
    }

    public function cetak(Request $request)
    {
        $tahunAktif = TahunPelajaran::where('is_active', true)->first() ?? TahunPelajaran::orderBy('id', 'desc')->first();
        $selectedTahunId = (int) ($request->get('tahun_pelajaran_id') ?? $tahunAktif?->id);
        $tahunPelajaran = TahunPelajaran::find($selectedTahunId) ?? $tahunAktif;

        $kegiatan = KegiatanIkhtibar::where('tahun_pelajaran_id', $selectedTahunId)->first();
        if (!$kegiatan) {
            abort(404, 'Data kegiatan Ikhtibar belum tersedia.');
        }

        $selectedTahap = $request->get('tahap', '');
        $selectedKelompok = $request->get('kelompok', '');
        $selectedDivisiId = $request->get('divisi_id', '');

        $query = EvaluasiIkhtibar::with(['divisi', 'ustadz', 'penginput.ustadz'])
            ->where('tahun_pelajaran_id', $selectedTahunId)
            ->where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->orderBy('tanggal_evaluasi', 'asc')
            ->orderBy('id', 'asc');

        if (in_array($selectedTahap, ['pra_acara', 'saat_acara', 'pasca_acara'], true)) {
            $query->where('tahap', $selectedTahap);
        }
        if (in_array($selectedKelompok, ['BPH', 'Divisi', 'Ustadz'], true)) {
            $query->where('kelompok_pengisi', $selectedKelompok);
        }
        if ($selectedDivisiId !== '' && (int) $selectedDivisiId > 0) {
            $query->where('divisi_ikhtibar_id', (int) $selectedDivisiId);
        }

        $evaluasis = $query->get();
        $grouped = [
            'pra_acara'   => $evaluasis->where('tahap', 'pra_acara')->values(),
            'saat_acara'  => $evaluasis->where('tahap', 'saat_acara')->values(),
            'pasca_acara' => $evaluasis->where('tahap', 'pasca_acara')->values(),
        ];

        $ketua = PanitiaIkhtibar::with('ustadz')
            ->where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->where('jabatan', 'Ketua')
            ->where('is_active', true)
            ->first();

        $sekretaris = PanitiaIkhtibar::with('ustadz')
            ->where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->where('jabatan', 'Sekretaris')
            ->where('is_active', true)
            ->first();

        return view('ikhtibar.evaluasi.cetak', compact(
            'tahunPelajaran',
            'kegiatan',
            'evaluasis',
            'grouped',
            'selectedTahap',
            'ketua',
            'sekretaris'
        ));
    }
}
