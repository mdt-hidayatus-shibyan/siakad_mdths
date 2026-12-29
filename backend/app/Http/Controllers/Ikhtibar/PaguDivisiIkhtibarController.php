<?php

namespace App\Http\Controllers\Ikhtibar;

use App\Http\Controllers\Controller;
use App\Models\Ikhtibar\DivisiIkhtibar;
use App\Models\Ikhtibar\KegiatanIkhtibar;
use App\Models\Ikhtibar\PanitiaIkhtibar;
use App\Models\Ikhtibar\PenyaluranDanaIkhtibar;
use App\Models\TahunPelajaran;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;

class PaguDivisiIkhtibarController extends Controller
{
    public function index(Request $request)
    {
        $tahunPelajarans = TahunPelajaran::orderBy('id', 'desc')->get();
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $selectedTahunId = $request->input('tahun_pelajaran_id', $tahunAktif ? $tahunAktif->id : null);

        $kegiatan = KegiatanIkhtibar::firstOrCreate(
            ['tahun_pelajaran_id' => $selectedTahunId],
            [
                'nama_kegiatan'   => 'Ikhtibar & Haflah Akhirussanah',
                'ikhtibar_ke'     => '52 Th',
                'status_kegiatan' => 'Persiapan',
            ]
        );

        $divisis = DivisiIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->with(['koordinator.ustadz', 'penyaluranDanas', 'pengeluarans'])
            ->orderBy('urutan')
            ->get();

        $totalPagu = $divisis->sum('nominal_pagu');
        $totalSalur = $divisis->sum(fn($d) => $d->total_tersalurkan);
        $totalTarik = $divisis->sum(fn($d) => $d->total_ditarik_kembali);
        $totalSpj = $divisis->sum(fn($d) => $d->total_realisasi_spj);
        $totalSisaPagu = $divisis->sum(fn($d) => $d->sisa_pagu_belum_cair);
        $totalSisaKas = $divisis->sum(fn($d) => $d->sisa_kas_di_divisi);

        // Riwayat Transaksi Distribusi & Penarikan
        $riwayatTransaksi = PenyaluranDanaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->with(['divisi', 'penerima.ustadz', 'penerimaUser', 'disalurkanOleh.ustadz', 'disalurkanOlehUser', 'divisiTujuanRealokasi'])
            ->orderBy('tanggal_penyaluran', 'desc')
            ->orderBy('id', 'desc')
            ->get();

        if ($request->ajax()) {
            return view('ikhtibar.pagu.list', compact('divisis', 'riwayatTransaksi', 'kegiatan'));
        }

        return view('ikhtibar.pagu.index', compact(
            'kegiatan',
            'divisis',
            'riwayatTransaksi',
            'totalPagu',
            'totalSalur',
            'totalTarik',
            'totalSpj',
            'totalSisaPagu',
            'totalSisaKas',
            'tahunPelajarans',
            'tahunAktif',
            'selectedTahunId'
        ));
    }

    /**
     * Modal Form Update Pagu Anggaran (AJAX)
     */
    public function modalUpdatePagu($divisiId, Request $request)
    {
        if ($request->ajax()) {
            $divisi = DivisiIkhtibar::with(['koordinator.ustadz', 'penyaluranDanas', 'pengeluarans'])
                ->findOrFail($divisiId);
            return view('ikhtibar.pagu.modal-edit-pagu', compact('divisi'));
        }
        return redirect()->route('pagu-divisi-ikhtibar.index');
    }

    /**
     * Simpan Update Pagu Anggaran
     */
    public function simpanUpdatePagu(Request $request, $divisiId)
    {
        $divisi = DivisiIkhtibar::findOrFail($divisiId);

        $request->validate([
            'nominal_pagu' => 'required|numeric|min:0',
            'status_pagu'  => 'required|in:Draft,Disetujui,Dikunci',
        ]);

        $divisi->update([
            'nominal_pagu'   => $request->nominal_pagu,
            'status_pagu'    => $request->status_pagu,
            'disetujui_oleh' => auth()->id(),
        ]);

        return response()->json([
            'status'  => 'success',
            'message' => 'Pagu Anggaran ' . $divisi->nama_divisi . ' berhasil diperbarui!'
        ], 200);
    }

    /**
     * Modal Form Penyaluran Dana Pagu ke Divisi (AJAX)
     */
    public function modalSalurDana($divisiId, Request $request)
    {
        if ($request->ajax()) {
            $divisi = DivisiIkhtibar::with(['koordinator.ustadz'])->findOrFail($divisiId);
            $kegiatan = $divisi->kegiatanIkhtibar;
            
            // Panitia BPH (Bendahara, Ketua, Sekretaris beserta Wakilnya)
            $bendaharas = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->whereIn('jabatan', ['Bendahara', 'Wakil Bendahara', 'Ketua', 'Wakil Ketua', 'Sekretaris', 'Wakil Sekretaris'])
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            // Penerima Dana:
            // 1. Personel yang tercatat di divisi ini
            $penerimaDivisi = PanitiaIkhtibar::where('divisi_ikhtibar_id', $divisi->id)
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            // 2. Jajaran BPH (Ketua, Wakil Ketua, Sekretaris, Wakil Sekretaris, Bendahara, Wakil Bendahara)
            // agar Ketua, Sekretaris, dan Bendahara selalu dapat menerima alokasi pagu anggaran
            $penerimaBph = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            $penerimas = $penerimaDivisi->merge($penerimaBph)->unique('id');
            $defaultPenerimaId = $divisi->koordinator_tampil?->id ?? $penerimas->first()?->id;

            $kodeOtomatis = PenyaluranDanaIkhtibar::generateKodePenyaluran();
            $terminKe = PenyaluranDanaIkhtibar::where('divisi_ikhtibar_id', $divisi->id)
                ->where('jenis_transaksi', 'Penyaluran Pagu')
                ->count() + 1;
            $adminUser = $this->getAdminUser();

            return view('ikhtibar.pagu.modal-salur-dana', compact(
                'divisi',
                'kegiatan',
                'bendaharas',
                'penerimas',
                'defaultPenerimaId',
                'kodeOtomatis',
                'terminKe',
                'adminUser'
            ));
        }
        return redirect()->route('pagu-divisi-ikhtibar.index');
    }

    /**
     * Simpan Transaksi Penyaluran Dana Pagu
     */
    public function simpanSalurDana(Request $request, $divisiId)
    {
        $divisi = DivisiIkhtibar::findOrFail($divisiId);

        $validated = $request->validate([
            'kode_penyaluran'     => 'required|string|unique:penyaluran_dana_ikhtibars,kode_penyaluran',
            'nominal'             => 'required|numeric|min:1',
            'tanggal_penyaluran'  => 'required|date',
            'metode_penyaluran'   => 'required|in:Tunai,Transfer',
            'penerima_panitia_id' => 'required|exists:panitia_ikhtibars,id',
            'disalurkan_oleh_id'  => ['required', $this->panitiaOrAdminRule()],
            'disetujui_oleh_id'   => 'nullable|exists:panitia_ikhtibars,id',
            'catatan'             => 'nullable|string',
            'bukti_serah_terima'  => 'nullable|image|mimes:jpeg,png,jpg,webp|max:2048',
        ]);

        $isAdminPenyalur = $validated['disalurkan_oleh_id'] === 'admin';
        $validated['disalurkan_oleh_id'] = $isAdminPenyalur ? null : (int) $validated['disalurkan_oleh_id'];
        if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'disalurkan_oleh_user_id')) {
            $validated['disalurkan_oleh_user_id'] = $isAdminPenyalur ? $this->getAdminUser()?->id : null;
        }

        $validated['kegiatan_ikhtibar_id'] = $divisi->kegiatan_ikhtibar_id;
        $validated['divisi_ikhtibar_id']   = $divisi->id;
        $validated['jenis_transaksi']      = 'Penyaluran Pagu';
        $validated['termin_ke']            = PenyaluranDanaIkhtibar::where('divisi_ikhtibar_id', $divisi->id)->where('jenis_transaksi', 'Penyaluran Pagu')->count() + 1;

        if ($request->hasFile('bukti_serah_terima')) {
            $validated['bukti_serah_terima'] = $request->file('bukti_serah_terima')->store('ikhtibar/serah_terima', 'public');
        }

        PenyaluranDanaIkhtibar::create($validated);

        return response()->json([
            'status'  => 'success',
            'message' => 'Dana Pagu sebesar Rp ' . number_format($request->nominal, 0, ',', '.') . ' berhasil disalurkan ke ' . $divisi->nama_divisi . '!'
        ], 200);
    }

    /**
     * Modal Form Penarikan Sisa Pagu / Sisa Kas Divisi (AJAX)
     */
    public function modalTarikSisa($divisiId, Request $request)
    {
        if ($request->ajax()) {
            $divisi = DivisiIkhtibar::with(['koordinator.ustadz'])->findOrFail($divisiId);
            $kegiatan = $divisi->kegiatanIkhtibar;

            $sisaKasFisik = $divisi->sisa_kas_di_divisi;
            $sisaPaguBelumCair = $divisi->sisa_pagu_belum_cair;

            // Panitia BPH Penerima Pengembalian Kas (Bendahara, Ketua, Sekretaris beserta Wakilnya)
            $bendaharas = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->whereIn('jabatan', ['Bendahara', 'Wakil Bendahara', 'Ketua', 'Wakil Ketua', 'Sekretaris', 'Wakil Sekretaris'])
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            // Personel yang Menyerahkan Pengembalian Kas:
            // 1. Personel divisi
            $penyerahDivisi = PanitiaIkhtibar::where('divisi_ikhtibar_id', $divisi->id)
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            // 2. Jajaran BPH (Ketua, Sekretaris, Bendahara)
            $penyerahBph = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            $penyerahs = $penyerahDivisi->merge($penyerahBph)->unique('id');
            $defaultPenyerahId = $divisi->koordinator_tampil?->id ?? $penyerahs->first()?->id;

            // Divisi lain untuk opsi realokasi
            $divisiLain = DivisiIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('id', '!=', $divisi->id)
                ->where('is_active', true)
                ->orderBy('urutan')
                ->get();

            $kodeOtomatis = PenyaluranDanaIkhtibar::generateKodePenarikan();
            $adminUser = $this->getAdminUser();

            return view('ikhtibar.pagu.modal-tarik-sisa', compact(
                'divisi',
                'kegiatan',
                'sisaKasFisik',
                'sisaPaguBelumCair',
                'bendaharas',
                'penyerahs',
                'defaultPenyerahId',
                'divisiLain',
                'kodeOtomatis',
                'adminUser'
            ));
        }
        return redirect()->route('pagu-divisi-ikhtibar.index');
    }

    /**
     * Simpan Transaksi Penarikan Sisa Pagu / Sisa Kas Divisi
     */
    public function simpanTarikSisa(Request $request, $divisiId)
    {
        $divisi = DivisiIkhtibar::findOrFail($divisiId);
        $kegiatan = $divisi->kegiatanIkhtibar;

        $request->validate([
            'kategori_penarikan'         => 'required|in:Sisa Kas Fisik,Tarik Sisa Alokasi,Realokasi Antar Divisi',
            'nominal'                    => 'required|numeric|min:1',
            'tanggal_penyaluran'         => 'required|date',
            'metode_penyaluran'          => 'required|in:Tunai,Transfer',
            'penerima_panitia_id'        => ['required', $this->panitiaOrAdminRule()], // Bendahara/BPH/Admin penerima
            'disalurkan_oleh_id'         => 'required|exists:panitia_ikhtibars,id', // Penyerah di divisi
            'divisi_tujuan_realokasi_id' => 'nullable|required_if:kategori_penarikan,Realokasi Antar Divisi|exists:divisi_ikhtibars,id',
            'catatan'                    => 'nullable|string',
            'bukti_serah_terima'         => 'nullable|image|mimes:jpeg,png,jpg,webp|max:2048',
        ]);

        $nominal = (float) $request->nominal;
        $isAdminPenerima = $request->penerima_panitia_id === 'admin';
        $penerimaPanitiaId = $isAdminPenerima ? null : (int) $request->penerima_panitia_id;
        $penerimaUserId = $isAdminPenerima ? $this->getAdminUser()?->id : null;

        DB::transaction(function () use ($request, $divisi, $kegiatan, $nominal, $penerimaPanitiaId, $penerimaUserId) {
            $buktiPath = null;
            if ($request->hasFile('bukti_serah_terima')) {
                $buktiPath = $request->file('bukti_serah_terima')->store('ikhtibar/pengembalian_sisa', 'public');
            }

            // Catat mutasi penarikan
            $payload = [
                'kegiatan_ikhtibar_id'       => $kegiatan->id,
                'divisi_ikhtibar_id'         => $divisi->id,
                'kode_penyaluran'            => PenyaluranDanaIkhtibar::generateKodePenarikan(),
                'jenis_transaksi'            => $request->kategori_penarikan === 'Sisa Kas Fisik' ? 'Penarikan Sisa Kas' : 'Penyesuaian Pagu',
                'kategori_penarikan'         => $request->kategori_penarikan,
                'divisi_tujuan_realokasi_id' => $request->divisi_tujuan_realokasi_id,
                'nominal'                    => $nominal,
                'tanggal_penyaluran'         => $request->tanggal_penyaluran,
                'metode_penyaluran'          => $request->metode_penyaluran,
                'penerima_panitia_id'        => $penerimaPanitiaId,
                'disalurkan_oleh_id'         => $request->disalurkan_oleh_id,
                'bukti_serah_terima'         => $buktiPath,
                'catatan'                    => $request->catatan,
            ];
            if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'penerima_user_id')) {
                $payload['penerima_user_id'] = $penerimaUserId;
            }
            PenyaluranDanaIkhtibar::create($payload);

            // Jika Kategori Tarik Sisa Alokasi: kurangi nominal pagu divisi
            if ($request->kategori_penarikan === 'Tarik Sisa Alokasi') {
                $divisi->nominal_pagu = max(0, (float) $divisi->nominal_pagu - $nominal);
                $divisi->status_pagu = 'Dikunci';
                $divisi->save();
            }

            // Jika Kategori Realokasi Antar Divisi: kurangi dari divisi asal dan tambahkan ke divisi tujuan
            if ($request->kategori_penarikan === 'Realokasi Antar Divisi' && $request->divisi_tujuan_realokasi_id) {
                $divisiTujuan = DivisiIkhtibar::findOrFail($request->divisi_tujuan_realokasi_id);
                $divisi->nominal_pagu = max(0, (float) $divisi->nominal_pagu - $nominal);
                $divisi->save();

                $divisiTujuan->nominal_pagu = (float) $divisiTujuan->nominal_pagu + $nominal;
                $divisiTujuan->save();
            }
        });

        return response()->json([
            'status'  => 'success',
            'message' => 'Penarikan sisa pagu / sisa kas dari ' . $divisi->nama_divisi . ' sebesar Rp ' . number_format($nominal, 0, ',', '.') . ' berhasil dibukukan!'
        ], 200);
    }

    /**
     * Modal Form Edit Transaksi Mutasi Penyaluran / Penarikan Dana (AJAX)
     */
    public function modalEditTransaksi($id, Request $request)
    {
        if ($request->ajax()) {
            $transaksi = PenyaluranDanaIkhtibar::with([
                'divisi.koordinator.ustadz',
                'divisi.penyaluranDanas',
                'divisi.pengeluarans',
                'divisiTujuanRealokasi',
                'penerima.ustadz',
                'disalurkanOleh.ustadz',
                'kegiatanIkhtibar',
            ])->findOrFail($id);

            $divisi = $transaksi->divisi;
            $kegiatan = $transaksi->kegiatanIkhtibar;
            $isPenyaluran = $transaksi->jenis_transaksi === 'Penyaluran Pagu';

            // Jajaran BPH (Bendahara, Ketua, Sekretaris beserta Wakilnya)
            $bphPengelola = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->whereIn('jabatan', ['Bendahara', 'Wakil Bendahara', 'Ketua', 'Wakil Ketua', 'Sekretaris', 'Wakil Sekretaris'])
                ->where('is_active', true)
                ->with('ustadz')
                ->get();

            // Personel Divisi + Seluruh BPH
            $personelDivisi = PanitiaIkhtibar::where('divisi_ikhtibar_id', $divisi->id)
                ->where('is_active', true)
                ->with(['ustadz', 'divisi'])
                ->get();

            $personelBph = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('kelompok_jabatan', 'BPH')
                ->where('is_active', true)
                ->with(['ustadz', 'divisi'])
                ->get();

            $personelUmum = $personelDivisi->merge($personelBph)->unique('id');

            // Pastikan personel yang sudah terpilih pada transaksi tetap muncul meski nonaktif
            if ($isPenyaluran) {
                if ($transaksi->disalurkanOleh && !$bphPengelola->contains('id', $transaksi->disalurkan_oleh_id)) {
                    $bphPengelola->push($transaksi->disalurkanOleh);
                }
                if ($transaksi->penerima && !$personelUmum->contains('id', $transaksi->penerima_panitia_id)) {
                    $personelUmum->push($transaksi->penerima);
                }
            } else {
                if ($transaksi->disalurkanOleh && !$personelUmum->contains('id', $transaksi->disalurkan_oleh_id)) {
                    $personelUmum->push($transaksi->disalurkanOleh);
                }
                if ($transaksi->penerima && !$bphPengelola->contains('id', $transaksi->penerima_panitia_id)) {
                    $bphPengelola->push($transaksi->penerima);
                }
            }

            $divisiLain = DivisiIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
                ->where('id', '!=', $divisi->id)
                ->where('is_active', true)
                ->orderBy('urutan')
                ->get();

            if ($transaksi->divisiTujuanRealokasi && !$divisiLain->contains('id', $transaksi->divisi_tujuan_realokasi_id)) {
                $divisiLain->push($transaksi->divisiTujuanRealokasi);
            }

            $adminUser = $this->getAdminUser();

            return view('ikhtibar.pagu.modal-edit-transaksi', compact(
                'transaksi',
                'divisi',
                'kegiatan',
                'isPenyaluran',
                'bphPengelola',
                'personelUmum',
                'divisiLain',
                'adminUser'
            ));
        }

        return redirect()->route('pagu-divisi-ikhtibar.index');
    }

    /**
     * Simpan Perubahan Transaksi Mutasi Penyaluran / Penarikan Dana
     */
    public function updateTransaksi(Request $request, $id)
    {
        $transaksi = PenyaluranDanaIkhtibar::with('divisi')->findOrFail($id);
        $divisi = $transaksi->divisi;
        $isPenyaluran = $transaksi->jenis_transaksi === 'Penyaluran Pagu';

        $rules = [
            'nominal'             => 'required|numeric|min:1',
            'tanggal_penyaluran'  => 'required|date',
            'metode_penyaluran'   => 'required|in:Tunai,Transfer',
            'penerima_panitia_id' => $isPenyaluran
                ? 'required|exists:panitia_ikhtibars,id'
                : ['required', $this->panitiaOrAdminRule()],
            'disalurkan_oleh_id'  => $isPenyaluran
                ? ['required', $this->panitiaOrAdminRule()]
                : 'required|exists:panitia_ikhtibars,id',
            'catatan'             => 'nullable|string',
            'bukti_serah_terima'  => 'nullable|image|mimes:jpeg,png,jpg,webp|max:2048',
        ];

        if (!$isPenyaluran) {
            $rules['kategori_penarikan'] = 'required|in:Sisa Kas Fisik,Tarik Sisa Alokasi,Realokasi Antar Divisi';
            $rules['divisi_tujuan_realokasi_id'] = 'nullable|required_if:kategori_penarikan,Realokasi Antar Divisi|exists:divisi_ikhtibars,id';
        }

        $validated = $request->validate($rules);

        $nominalBaru = (float) $validated['nominal'];
        $nominalLama = (float) $transaksi->nominal;

        DB::transaction(function () use ($request, $transaksi, $divisi, $isPenyaluran, $validated, $nominalBaru, $nominalLama) {
            $buktiPath = $transaksi->bukti_serah_terima;

            if ($request->boolean('hapus_bukti') && $buktiPath) {
                Storage::disk('public')->delete($buktiPath);
                $buktiPath = null;
            }

            if ($request->hasFile('bukti_serah_terima')) {
                if ($buktiPath) {
                    Storage::disk('public')->delete($buktiPath);
                }
                $folder = $isPenyaluran ? 'ikhtibar/serah_terima' : 'ikhtibar/pengembalian_sisa';
                $buktiPath = $request->file('bukti_serah_terima')->store($folder, 'public');
            }

            if ($isPenyaluran) {
                $isAdminPenyalur = $validated['disalurkan_oleh_id'] === 'admin';
                $updateData = [
                    'nominal'             => $nominalBaru,
                    'tanggal_penyaluran'  => $validated['tanggal_penyaluran'],
                    'metode_penyaluran'   => $validated['metode_penyaluran'],
                    'penerima_panitia_id' => $validated['penerima_panitia_id'],
                    'disalurkan_oleh_id'  => $isAdminPenyalur ? null : (int) $validated['disalurkan_oleh_id'],
                    'bukti_serah_terima'  => $buktiPath,
                    'catatan'             => $validated['catatan'] ?? null,
                ];
                if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'disalurkan_oleh_user_id')) {
                    $updateData['disalurkan_oleh_user_id'] = $isAdminPenyalur ? $this->getAdminUser()?->id : null;
                }
                $transaksi->update($updateData);
                return;
            }

            // 1. Kembalikan efek pagu dari transaksi penarikan/realokasi sebelumnya
            $kategoriLama = $transaksi->kategori_penarikan;
            $tujuanLamaId = $transaksi->divisi_tujuan_realokasi_id;

            if ($kategoriLama === 'Tarik Sisa Alokasi') {
                $divisi->nominal_pagu = (float) $divisi->nominal_pagu + $nominalLama;
                $divisi->save();
            } elseif ($kategoriLama === 'Realokasi Antar Divisi' && $tujuanLamaId) {
                $divisi->nominal_pagu = (float) $divisi->nominal_pagu + $nominalLama;
                $divisi->save();

                $divisiTujuanLama = DivisiIkhtibar::find($tujuanLamaId);
                if ($divisiTujuanLama) {
                    $divisiTujuanLama->nominal_pagu = max(0, (float) $divisiTujuanLama->nominal_pagu - $nominalLama);
                    $divisiTujuanLama->save();
                }
            }

            // 2. Terapkan efek pagu dari konfigurasi transaksi yang baru
            $kategoriBaru = $validated['kategori_penarikan'];
            $tujuanBaruId = $kategoriBaru === 'Realokasi Antar Divisi'
                ? ($validated['divisi_tujuan_realokasi_id'] ?? null)
                : null;

            if ($kategoriBaru === 'Tarik Sisa Alokasi') {
                $divisi->nominal_pagu = max(0, (float) $divisi->nominal_pagu - $nominalBaru);
                $divisi->status_pagu = 'Dikunci';
                $divisi->save();
            } elseif ($kategoriBaru === 'Realokasi Antar Divisi' && $tujuanBaruId) {
                $divisi->nominal_pagu = max(0, (float) $divisi->nominal_pagu - $nominalBaru);
                $divisi->save();

                $divisiTujuanBaru = DivisiIkhtibar::findOrFail($tujuanBaruId);
                $divisiTujuanBaru->nominal_pagu = (float) $divisiTujuanBaru->nominal_pagu + $nominalBaru;
                $divisiTujuanBaru->save();
            }

            // 3. Simpan perubahan record mutasi
            $isAdminPenerima = $validated['penerima_panitia_id'] === 'admin';
            $updateData = [
                'jenis_transaksi'            => $kategoriBaru === 'Sisa Kas Fisik' ? 'Penarikan Sisa Kas' : 'Penyesuaian Pagu',
                'kategori_penarikan'         => $kategoriBaru,
                'divisi_tujuan_realokasi_id' => $tujuanBaruId,
                'nominal'                    => $nominalBaru,
                'tanggal_penyaluran'         => $validated['tanggal_penyaluran'],
                'metode_penyaluran'          => $validated['metode_penyaluran'],
                'penerima_panitia_id'        => $isAdminPenerima ? null : (int) $validated['penerima_panitia_id'],
                'disalurkan_oleh_id'         => $validated['disalurkan_oleh_id'],
                'bukti_serah_terima'         => $buktiPath,
                'catatan'                    => $validated['catatan'] ?? null,
            ];
            if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'penerima_user_id')) {
                $updateData['penerima_user_id'] = $isAdminPenerima ? $this->getAdminUser()?->id : null;
            }
            $transaksi->update($updateData);
        });

        return response()->json([
            'status'  => 'success',
            'message' => 'Transaksi mutasi ' . $transaksi->kode_penyaluran . ' berhasil diperbarui!'
        ], 200);
    }

    /**
     * Hapus Transaksi Penyaluran / Penarikan (AJAX)
     */
    public function destroyTransaksi($id)
    {
        if (request()->ajax()) {
            $transaksi = PenyaluranDanaIkhtibar::findOrFail($id);
            $transaksi->delete();

            return response()->json([
                'status'  => 'success',
                'message' => 'Data transaksi penyaluran/penarikan dana berhasil dihapus!'
            ], 200);
        }
        return redirect()->route('pagu-divisi-ikhtibar.index');
    }

    /**
     * Cetak Bukti Penyaluran Dana Pagu
     */
    public function cetakBuktiPenyaluran($id)
    {
        $transaksi = PenyaluranDanaIkhtibar::with(['divisi', 'penerima.ustadz', 'penerimaUser', 'disalurkanOleh.ustadz', 'disalurkanOlehUser', 'kegiatanIkhtibar.tahunPelajaran'])->findOrFail($id);
        $kegiatan = $transaksi->kegiatanIkhtibar;
        $ketua = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->where('kelompok_jabatan', 'BPH')
            ->where('jabatan', 'Ketua')
            ->where('is_active', true)
            ->with('ustadz')
            ->first();

        return view('ikhtibar.pagu.cetak-bukti-salur', compact('transaksi', 'kegiatan', 'ketua'));
    }

    /**
     * Cetak Berita Acara & Kwitansi Penarikan Sisa Pagu
     */
    public function cetakBuktiPenarikan($id)
    {
        $transaksi = PenyaluranDanaIkhtibar::with(['divisi', 'penerima.ustadz', 'penerimaUser', 'disalurkanOleh.ustadz', 'disalurkanOlehUser', 'divisiTujuanRealokasi', 'kegiatanIkhtibar.tahunPelajaran'])->findOrFail($id);
        $kegiatan = $transaksi->kegiatanIkhtibar;
        $ketua = PanitiaIkhtibar::where('kegiatan_ikhtibar_id', $kegiatan->id)
            ->where('kelompok_jabatan', 'BPH')
            ->where('jabatan', 'Ketua')
            ->where('is_active', true)
            ->with('ustadz')
            ->first();

        return view('ikhtibar.pagu.cetak-bukti-tarik', compact('transaksi', 'kegiatan', 'ketua'));
    }

    /**
     * Helper: Ambil akun Administrator utama
     */
    private function getAdminUser(): ?User
    {
        return User::whereHas('roles', function ($q) {
            $q->where('name', 'administrator');
        })->first() ?? User::first();
    }

    /**
     * Helper: Validasi nilai berupa 'admin' atau ID panitia_ikhtibars yang valid
     */
    private function panitiaOrAdminRule(): \Closure
    {
        return function (string $attribute, mixed $value, \Closure $fail) {
            if ($value === 'admin') {
                return;
            }
            if (!is_numeric($value) || !PanitiaIkhtibar::where('id', (int) $value)->exists()) {
                $fail('Pilihan petugas penyalur/penerima tidak valid.');
            }
        };
    }
}

