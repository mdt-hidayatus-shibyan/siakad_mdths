<?php

namespace App\Http\Controllers\Keuangan;

use App\Http\Controllers\Controller;

use App\Models\Administrator;
use App\Models\BulanHijriyah;
use App\Models\Kepengurusan\Pengurus;
use App\Models\Murid;
use App\Models\PembayaranTagihan;
use App\Models\PendaftaranSpmb;
use App\Models\PengaturanTagihan;
use App\Models\Ruangan;
use App\Models\TagihanMurid;
use App\Models\TahunPelajaran;
use App\Repositories\MuridRuanganRepository;
use App\Services\PembayaranTagihanService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PembayaranTagihanController extends Controller
{
    protected $pembayaranService;
    protected $muridRuanganRepo;

    public function __construct(PembayaranTagihanService $pembayaranService, MuridRuanganRepository $muridRuanganRepo)
    {
        $this->pembayaranService = $pembayaranService;
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function index(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()->id;

        $daftarRuangan = Ruangan::where('tahun_pelajaran_id', $tahunPelajaranId)->orderBy('id', 'asc')->get();

        $ruanganTerpilih = null;
        $muridTerpilih = null;
        $semuaTagihan = collect();

        if ($request->search_nism) {
            $muridTerpilih = Murid::where('nism', $request->search_nism)->with(['waliMurid'])->first();

            if ($muridTerpilih) {
                $ruanganTerpilih = $muridTerpilih->ruangans()->where('ruangans.tahun_pelajaran_id', $tahunPelajaranId)->first();

                if ($ruanganTerpilih) {
                    // Tarik SEMUA tagihan (Lunas maupun Belum Lunas) menjadi satu kesatuan
                    $semuaTagihan = TagihanMurid::with('pengaturanTagihan')
                        ->where('murid_id', $muridTerpilih->id)
                        ->where('ruangan_id', $ruanganTerpilih->id)
                        ->where(function ($query) {
                            // Hanya ambil yang mengandung kata SPP atau Syahriyah
                            $query->where('nama_tagihan_spesifik', 'LIKE', '%SPP%')
                                ->orWhere('nama_tagihan_spesifik', 'LIKE', '%Syahriyah%');
                        })
                        ->orderBy('id', 'asc') // Urutkan berdasarkan ID / Waktu dibuat
                        ->get();
                }
            } else {
                session()->now('error', 'NISM "' . $request->search_nism . '" tidak ditemukan di sistem.');
            }
        }

        return view('tagihan-murid.pembayaran-tagihan', compact(
            'daftarTahun',
            'tahunPelajaranId',
            'daftarRuangan',
            'ruanganTerpilih',
            'muridTerpilih',
            'semuaTagihan'
        ));
    }



    public function proses(Request $request)
    {
        $request->validate([
            'tagihan_ids' => 'required|array',
            'tagihan_ids.*' => 'exists:tagihan_murids,id',
            'murid_id' => 'required|exists:murids,id',
        ]);

        try {
            $pembayaran = $this->pembayaranService->prosesPembayaranWali(
                $request->murid_id,
                $request->tagihan_ids
            );

            return redirect()->back()->with('success', 'Transaksi berhasil! Pembayaran sebesar Rp ' . number_format($pembayaran->total_nominal, 0, ',', '.') . ' dari Wali Murid telah dicatat dengan No Kwitansi: ' . $pembayaran->no_transaksi);
        } catch (\Exception $e) {
            return redirect()->back()->with('error', 'Transaksi gagal: ' . $e->getMessage());
        }
    }
    public function batalTransaksi($id)
    {
        DB::beginTransaction();
        try {
            $tagihan = TagihanMurid::findOrFail($id);
            $pembayaranId = $tagihan->pembayaran_tagihan_id;

            $statusBaru = 'Belum Lunas';

            // 2. Periksa Kwitansi Induknya
            if ($pembayaranId) {
                $pembayaran = \App\Models\PembayaranTagihan::find($pembayaranId);

                if ($pembayaran) {
                    // Jika dulu yang bayar adalah Donatur, kembalikan statusnya ke antrean Donatur
                    if ($pembayaran->tipe_pembayar === 'Donatur') {
                        $statusBaru = 'Ditanggung Donatur';
                    }

                    // Cek apakah masih ada tagihan lain yang terikat dengan kwitansi ini
                    $sisaTagihan = TagihanMurid::where('pembayaran_tagihan_id', $pembayaranId)
                        ->where('id', '!=', $tagihan->id)
                        ->count();

                    if ($sisaTagihan == 0) {
                        // Jika ini adalah satu-satunya tagihan di kwitansi itu, Hapus sekalian kwitansinya
                        $pembayaran->delete();
                    } else {
                        // Jika wali murid bayar 3 bulan sekaligus, lalu dibatalkan 1 bulan saja:
                        // Cukup kurangi total nominal di kwitansinya
                        $pembayaran->decrement('total_nominal', $tagihan->nominal_tagihan);
                    }
                }
            }

            // 3. Eksekusi pengembalian status & putus relasi kwitansi
            $tagihan->update([
                'status_bayar' => $statusBaru,
                'pembayaran_tagihan_id' => null
            ]);

            if ($tagihan->murid_id) {
                PendaftaranSpmb::syncStatusPembayaranForMurid((int) $tagihan->murid_id);
            }

            DB::commit();
            return redirect()->back()->with('success', 'Refund berhasil! Transaksi ' . $tagihan->nama_tagihan_spesifik . ' telah dibatalkan dan pencatatan kas telah disesuaikan otomatis.');
        } catch (\Exception $e) {
            DB::rollBack();
            return redirect()->back()->with('error', 'Gagal membatalkan transaksi: ' . $e->getMessage());
        }
    }

    // =========================================================================
    // 2. KASIR MATRIKS / LEGER MASSAL
    // =========================================================================
    public function indexLeger(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()->id;

        $daftarRuangan = Ruangan::where('tahun_pelajaran_id', $tahunPelajaranId)->orderBy('id', 'asc')->get();

        $ruanganTerpilih = null;
        $jenisTagihanTerpilih = null;
        $masterBiayas = collect();
        $murids = collect();
        $tagihanExisting = collect();

        // 1. PERUBAHAN: Tarik bulan hijriyah dinamis dari database
        $bulanHijriyah = BulanHijriyah::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->orderBy('urutan', 'asc')
            ->get();

        if ($request->ruangan_id) {
            $ruanganTerpilih = Ruangan::with(['level', 'murids'])->find($request->ruangan_id);

            if ($ruanganTerpilih) {
                $masterBiayas = PengaturanTagihan::where('tahun_pelajaran_id', $tahunPelajaranId)
                    ->where(function ($q) {
                        $q->whereNull('sasaran')->orWhere('sasaran', 'murid');
                    })
                    ->where(function ($q) use ($ruanganTerpilih) {
                        $q->whereNull('level_id');
                    })->get();

                if ($request->pengaturan_tagihan_id) {
                    $jenisTagihanTerpilih = PengaturanTagihan::find($request->pengaturan_tagihan_id);
                    $murids = $ruanganTerpilih->murids;

                    // 2. PERUBAHAN EAGER LOADING: Tarik juga relasi bulanHijriyah dan semester 
                    // agar di Blade nanti bisa dibaca lebih cepat.
                    $tagihanExisting = TagihanMurid::with(['bulanHijriyah', 'semester'])
                        ->whereIn('murid_id', $murids->pluck('id'))
                        ->where('pengaturan_tagihan_id', $jenisTagihanTerpilih->id)
                        ->get()
                        ->groupBy('murid_id');
                }
            }
        }

        return view('tagihan-murid.pembayaran-tagihan-leger', compact(
            'daftarTahun',
            'tahunPelajaranId',
            'daftarRuangan',
            'masterBiayas',
            'ruanganTerpilih',
            'jenisTagihanTerpilih',
            'murids',
            'tagihanExisting',
            'bulanHijriyah'
        ));
    }

    // 5. Eksekusi Pembayaran Leger Massal
    public function prosesLeger(Request $request)
    {
        $request->validate([
            'tagihan_ids'   => 'required|array',
            'tagihan_ids.*' => 'exists:tagihan_murids,id',
        ]);

        try {
            $totalCount = $this->pembayaranService->prosesLegerPembayaran($request->tagihan_ids);

            return redirect()->back()->with('success', 'Pelunasan massal metode leger berhasil diproses! Sebanyak ' . $totalCount . ' tagihan telah dilunasi dan kwitansi telah otomatis diterbitkan.');
        } catch (\Exception $e) {
            return redirect()->back()->with('error', 'Gagal memproses pelunasan: ' . $e->getMessage());
        }
    }

    // =========================================================================
    // 3. KASIR KHUSUS DONATUR (YATIM) 🔥
    // =========================================================================
    public function indexDonatur(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()->id;

        // Ini sekarang menangkap ID dari tabel BulanHijriyah, bukan lagi teks namanya
        $bulanTerpilih = $request->bulan;
        $tagihanPending = collect();

        // 1. Ambil daftar bulan (disamakan dengan metode indexLeger agar lebih sederhana & cepat)
        $daftarBulan = \App\Models\BulanHijriyah::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->orderBy('urutan', 'asc')
            ->get();

        if ($bulanTerpilih) {
            $tagihanPending = TagihanMurid::with(['murid', 'ruangan', 'pembayaranTagihan'])
                // Memfilter berdasarkan tahun ajaran di kelas/ruangannya
                ->whereHas('ruangan', function ($query) use ($tahunPelajaranId) {
                    $query->where('tahun_pelajaran_id', $tahunPelajaranId);
                })
                // PERUBAHAN UTAMA: Memfilter langsung menggunakan ID bulan, pencarian 100% akurat!
                ->where('bulan_hijriyah_id', $bulanTerpilih)
                ->where(function ($query) {
                    // Ambil yang statusnya 'Ditanggung Donatur'
                    $query->where('status_bayar', 'Ditanggung Donatur')
                        // ATAU ambil yang statusnya sudah 'Lunas', tapi yang bayar adalah 'Donatur'
                        ->orWhere(function ($q2) {
                            $q2->where('status_bayar', 'Lunas')
                                ->whereHas('pembayaranTagihan', function ($q3) {
                                    $q3->where('tipe_pembayar', 'Donatur');
                                });
                        });
                })
                ->orderByRaw("FIELD(status_bayar, 'Ditanggung Donatur', 'Lunas')")
                ->get();
        }

        return view('tagihan-murid.pembayaran-tagihan-donatur', compact(
            'daftarTahun',
            'tahunPelajaranId',
            'daftarBulan',
            'tagihanPending',
            'bulanTerpilih'
        ));
    }

    public function prosesDonatur(Request $request)
    {
        $request->validate([
            'tagihan_ids'       => 'required|array|min:1',
            'tagihan_ids.*'     => 'exists:tagihan_murids,id',
            'nama_pembayar'     => 'required|string|max:255',
            'metode_pembayaran' => 'required|string',
            'tanggal_bayar'     => 'required|date'
        ]);

        DB::beginTransaction();
        try {
            // 1. Kunci Baris Tagihan (Lock For Update) untuk mencegah dobel proses
            $tagihans = TagihanMurid::whereIn('id', $request->tagihan_ids)->lockForUpdate()->get();

            $adaYangLunas = $tagihans->where('status_bayar', 'Lunas')->count();
            if ($adaYangLunas > 0) {
                return redirect()->back()->with('error', 'Gagal memproses! Beberapa tagihan yang Anda centang ternyata sudah berstatus Lunas.');
            }

            $totalNominal = $tagihans->sum('nominal_tagihan');

            // 2. Generate Nomor Kwitansi Otomatis
            $bulan = \Carbon\Carbon::parse($request->tanggal_bayar)->format('m');
            $tahun = \Carbon\Carbon::parse($request->tanggal_bayar)->format('Y');

            $kodeTagihan = $tagihans->first()->pengaturanTagihan->kode_tagihan ?? 'TGH';

            // Donatur menggunakan kode khusus karena tidak memiliki NISM
            $randomCode = mt_rand(10000, 99999); // Angka acak 5 digit
            $noKwitansi = 'TRX/' . $kodeTagihan . '/DON/' . $tahun . '/' . $bulan . '/' . $randomCode;

            // 3. Catat ke Tabel Pembayarans
            $pembayaran = PembayaranTagihan::create([
                'no_transaksi'      => $noKwitansi,
                'tanggal_bayar'     => $request->tanggal_bayar,
                'tipe_pembayar'     => 'Donatur',
                'nama_pembayar'     => $request->nama_pembayar,
                'alamat_pembayar'   => $request->alamat_pembayar ?? null,
                'metode_pembayaran' => $request->metode_pembayaran,
                'rekening_penerima' => $request->rekening_penerima ?? null,
                'total_nominal'     => $totalNominal,
                'catatan'           => $request->catatan ?? null,
            ]);

            // 4. Update Status Tagihan
            TagihanMurid::whereIn('id', $request->tagihan_ids)->update([
                'status_bayar'          => 'Lunas',
                'pembayaran_tagihan_id' => $pembayaran->id,
                'updated_at'            => now(),
            ]);

            DB::commit();
            return redirect()->back()->with('success', "Alhamdulillah! Donasi dari {$request->nama_pembayar} senilai Rp " . number_format($totalNominal, 0, ',', '.') . " berhasil diproses.");
        } catch (\Exception $e) {
            DB::rollBack();
            return redirect()->back()->with('error', 'Terjadi kesalahan saat memproses donasi: ' . $e->getMessage());
        }
    }


    // 4. Cetak Rekap SPP 1 Tahun Full
    public function cetakRekapSpp($murid_id, $tahun_id)
    {
        $murid = Murid::with('waliMurid')->findOrFail($murid_id);
        $tahun = TahunPelajaran::findOrFail($tahun_id);

        // Tarik semua tagihan SPP milik anak ini di tahun terpilih yang sudah LUNAS
        $tagihanLunas = TagihanMurid::with('pembayaranTagihan')
            ->where('murid_id', $murid_id)
            ->where('status_bayar', 'Lunas')
            ->where(function ($query) {
                $query->where('nama_tagihan_spesifik', 'LIKE', '%SPP%')
                    ->orWhere('nama_tagihan_spesifik', 'LIKE', '%Syahriyah%');
            })
            // Tambahkan filter jika ada relasi ke tahun_pelajaran_id di tabel tagihan/ruangan
            ->orderBy('id', 'asc')
            ->get();

        // Hitung total uang yang sudah masuk
        $totalDibayar = $tagihanLunas->sum('nominal_tagihan');

        $pengasuh = Pengurus::getAktifByJabatan('Pengasuh');
        $sekretaris = Pengurus::getAktifByJabatan('Sekretaris Jenderal');

        return view('cetak-baru.cetak_rekap_spp', compact('murid', 'tahun', 'tagihanLunas', 'totalDibayar', 'sekretaris', 'pengasuh'));
    }


    // 6. Laporan Penerimaan Pembayaran (Versi Filter Harian & Jenis Biaya)
    public function laporan(Request $request)
    {
        // 1. Default tanggal hari ini (Format: YYYY-MM-DD) untuk mempermudah laporan harian
        $startDate = $request->start_date ?? now()->format('Y-m-d');
        $endDate = $request->end_date ?? now()->format('Y-m-d');

        // Kunci parameter ke SPP (berguna jika variabel ini dipakai untuk judul/label di view)
        $jenisBiaya = 'SPP';

        // 2. Query dasar Buku Kas berdasarkan rentang tanggal
        $query = PembayaranTagihan::whereDate('tanggal_bayar', '>=', $startDate)
            ->whereDate('tanggal_bayar', '<=', $endDate);

        // 3. KUNCI FILTER: Wajib mengandung kata SPP atau Syahriyah di detail tagihannya
        $query->whereHas('tagihanMurids', function ($q) {
            $q->where('nama_tagihan_spesifik', 'LIKE', '%SPP%')
                ->orWhere('nama_tagihan_spesifik', 'LIKE', '%Syahriyah%');
        });

        // 4. Kalkulasi Ringkasan Kas (Otomatis hanya menghitung yang lolos filter di atas)
        $totalPendapatan = $query->sum('total_nominal');
        $totalTransaksi = $query->count();

        // 5. Eksekusi Query
        $laporans = $query->orderBy('tanggal_bayar', 'desc')->orderBy('id', 'desc')->get();

        return view('tagihan-murid.laporan-pembayaran', compact(
            'laporans',
            'totalPendapatan',
            'totalTransaksi',
            'startDate',
            'endDate',
            'jenisBiaya'
        ));
    }


    public function cetakDonatur($id)
    {
        $pembayaran = PembayaranTagihan::with(['tagihanMurids.murid', 'tagihanMurids.ruangan'])->findOrFail($id);

        // Ambil nama bulan dari salah satu tagihan (Contoh: "SPP Muharram" -> "Muharram")
        $sampleTagihan = $pembayaran->tagihanMurids->first();
        $bulanTagihan = $sampleTagihan ? str_replace(['SPP ', 'Syahriyah '], '', $sampleTagihan->nama_tagihan_spesifik) : 'Berbagai Bulan';
        $pengasuh = Pengurus::getAktifByJabatan('Pengasuh');
        $sekretaris = Pengurus::getAktifByJabatan('Sekretaris Jenderal');

        return view('cetak-baru.cetak_donatur', compact('pembayaran', 'bulanTagihan', 'sekretaris', 'pengasuh'));
    }

    /**
     * Dashboard Laporan Pembayaran Khusus Tagihan SPP / Syahriyah
     */
    public function dashboard(Request $request)
    {
        $payload = $this->buildSppDashboardData($request);
        return view('tagihan-murid.dashboard-spp', $payload);
    }

    /**
     * Cetak Rekap Dashboard Pembayaran Tagihan SPP (A4)
     */
    public function cetakDashboard(Request $request)
    {
        $payload = $this->buildSppDashboardData($request);
        $payload['pengasuh'] = Pengurus::getAktifByJabatan('Pengasuh');
        $payload['bendahara'] = Pengurus::getAktifByJabatan('Bendahara')
            ?? Pengurus::getAktifByJabatan('Sekretaris Jenderal');

        return view('cetak-baru.cetak_laporan_pembayaran_spp', $payload);
    }

    /**
     * Cetak Leger Pembayaran SPP Per Murid (A4 Landscape)
     */
    public function cetakLegerDashboard(Request $request)
    {
        $base = $this->resolveSppDashboardFilters($request);

        $daftarRuangan = $base['daftarRuangan'];
        $selectedRuanganId = $base['selectedRuanganId'];
        $daftarBulan = $base['daftarBulan'];
        $masterSppIds = $base['masterSppIds'];
        $tahunPelajaranId = $base['tahunPelajaranId'];

        $targetRuangans = $selectedRuanganId
            ? $daftarRuangan->where('id', $selectedRuanganId)->values()
            : $daftarRuangan->values();

        $allSppTagihans = collect();
        if ($targetRuangans->isNotEmpty()) {
            $allSppTagihans = $this->querySppTagihans($targetRuangans->pluck('id')->toArray(), $masterSppIds)
                ->groupBy('ruangan_id');
        }

        $legerPerRuangan = $targetRuangans->map(function ($ruangan) use ($tahunPelajaranId, $daftarBulan, $allSppTagihans) {
            $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($ruangan->id, $tahunPelajaranId);
            $roomTagihans = $allSppTagihans->get($ruangan->id, collect());

            if ($murids->isEmpty() && $roomTagihans->isEmpty()) {
                return null;
            }

            $tagihansByMurid = $roomTagihans->groupBy('murid_id');

            $bulanStats = [];
            foreach ($daftarBulan as $bln) {
                $bulanStats[$bln->id] = [
                    'total' => 0,
                    'lunas' => 0,
                    'donatur' => 0,
                    'belum' => 0,
                    'lunas_dan_donatur' => 0,
                ];
            }

            $muridLunasSemuaCount = 0;
            $totalTerbayarNominal = 0.0;
            $totalTunggakanNominal = 0.0;
            $totalDonaturNominal = 0.0;
            $totalTagihanCount = 0;
            $totalTagihanTerpenuhi = 0;

            $rows = $murids->map(function ($murid) use (
                $daftarBulan,
                $tagihansByMurid,
                &$bulanStats,
                &$muridLunasSemuaCount,
                &$totalTerbayarNominal,
                &$totalTunggakanNominal,
                &$totalDonaturNominal,
                &$totalTagihanCount,
                &$totalTagihanTerpenuhi
            ) {
                $muridTagsByBulan = $tagihansByMurid->get($murid->id, collect())->keyBy('bulan_hijriyah_id');

                $selBulan = [];
                $issuedCount = 0;
                $terpenuhiCount = 0;
                $lunasCount = 0;
                $donaturCount = 0;
                $belumCount = 0;
                $terbayarNom = 0.0;
                $tunggakanNom = 0.0;
                $donaturNom = 0.0;

                foreach ($daftarBulan as $bln) {
                    $t = $muridTagsByBulan->get($bln->id);
                    if (!$t) {
                        $selBulan[$bln->id] = (object) ['status' => 'belum_terbit', 'nominal' => 0];
                        continue;
                    }

                    $issuedCount++;
                    $totalTagihanCount++;
                    $bulanStats[$bln->id]['total']++;
                    $nom = (float) $t->nominal_tagihan;

                    if ($t->status_bayar === 'Lunas') {
                        $lunasCount++;
                        $terpenuhiCount++;
                        $totalTagihanTerpenuhi++;
                        $terbayarNom += $nom;
                        $totalTerbayarNominal += $nom;
                        $bulanStats[$bln->id]['lunas']++;
                        $bulanStats[$bln->id]['lunas_dan_donatur']++;
                        $selBulan[$bln->id] = (object) ['status' => 'lunas', 'nominal' => $nom];
                    } elseif (in_array($t->status_bayar, ['Ditanggung Donatur', 'Bebas/Gratis', 'Bebas SPP', 'Gratis'])) {
                        $donaturCount++;
                        $terpenuhiCount++;
                        $totalTagihanTerpenuhi++;
                        $donaturNom += $nom;
                        $totalDonaturNominal += $nom;
                        $bulanStats[$bln->id]['donatur']++;
                        $bulanStats[$bln->id]['lunas_dan_donatur']++;
                        $selBulan[$bln->id] = (object) ['status' => 'donatur', 'nominal' => $nom];
                    } else {
                        $belumCount++;
                        $tunggakanNom += $nom;
                        $totalTunggakanNominal += $nom;
                        $bulanStats[$bln->id]['belum']++;
                        $selBulan[$bln->id] = (object) ['status' => 'belum', 'nominal' => $nom];
                    }
                }

                if ($issuedCount > 0 && $terpenuhiCount >= $issuedCount) {
                    $muridLunasSemuaCount++;
                }

                return (object) [
                    'murid' => $murid,
                    'sel_bulan' => $selBulan,
                    'issued_count' => $issuedCount,
                    'terpenuhi_count' => $terpenuhiCount,
                    'lunas_count' => $lunasCount,
                    'donatur_count' => $donaturCount,
                    'belum_count' => $belumCount,
                    'terbayar_nominal' => $terbayarNom,
                    'tunggakan_nominal' => $tunggakanNom,
                    'donatur_nominal' => $donaturNom,
                ];
            })->values();

            if ($rows->isEmpty()) {
                return null;
            }

            return (object) [
                'ruangan' => $ruangan,
                'rows' => $rows,
                'bulan_stats' => $bulanStats,
                'murid_lunas_semua_count' => $muridLunasSemuaCount,
                'total_terbayar_nominal' => $totalTerbayarNominal,
                'total_tunggakan_nominal' => $totalTunggakanNominal,
                'total_donatur_nominal' => $totalDonaturNominal,
                'total_tagihan_count' => $totalTagihanCount,
                'total_tagihan_terpenuhi' => $totalTagihanTerpenuhi,
            ];
        })->filter()->values();

        return view('cetak-baru.cetak_leger_pembayaran_spp', [
            'tahunPelajaran' => $base['tahunPelajaran'],
            'ruanganTerpilih' => $base['ruanganTerpilih'],
            'daftarBulan' => $daftarBulan,
            'selectedBulanId' => $base['selectedBulanId'],
            'bulanTerpilih' => $base['bulanTerpilih'],
            'legerPerRuangan' => $legerPerRuangan,
            'pengasuh' => Pengurus::getAktifByJabatan('Pengasuh'),
            'bendahara' => Pengurus::getAktifByJabatan('Bendahara')
                ?? Pengurus::getAktifByJabatan('Sekretaris Jenderal'),
        ]);
    }

    /**
     * Query standar TagihanMurid khusus SPP / Syahriyah pada ruangan terpilih
     */
    private function querySppTagihans(array $ruanganIds, array $masterSppIds)
    {
        if (empty($ruanganIds)) {
            return collect();
        }

        return TagihanMurid::with(['pengaturanTagihan', 'ruangan.level.tingkat', 'bulanHijriyah'])
            ->whereIn('ruangan_id', $ruanganIds)
            ->where(function ($q) use ($masterSppIds) {
                $q->where('nama_tagihan_spesifik', 'LIKE', '%SPP%')
                    ->orWhere('nama_tagihan_spesifik', 'LIKE', '%Syahriyah%');
                if (!empty($masterSppIds)) {
                    $q->orWhereIn('pengaturan_tagihan_id', $masterSppIds);
                }
            })
            ->where(function ($q) {
                $q->where('status_bayar', 'Lunas')
                    ->orWhereHas('murid', function ($mq) {
                        $mq->where('status', 'Aktif');
                    });
            })
            ->get();
    }

    /**
     * Helper resolver filter & master SPP untuk dashboard dan cetaknya
     */
    private function resolveSppDashboardFilters(Request $request): array
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id ?? TahunPelajaran::where('is_active', true)->value('id') ?? $daftarTahun->first()?->id;
        $tahunPelajaran = $daftarTahun->firstWhere('id', $tahunPelajaranId);

        $daftarRuangan = Ruangan::with(['level.tingkat', 'waliRuangan'])
            ->where('tahun_pelajaran_id', $tahunPelajaranId)
            ->berdasarkanHakAkses()
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get();

        $allowedRuanganIds = $daftarRuangan->pluck('id')->toArray();
        $selectedRuanganId = $request->filled('ruangan_id') ? (int) $request->ruangan_id : null;
        if ($selectedRuanganId && !in_array($selectedRuanganId, $allowedRuanganIds, true)) {
            $selectedRuanganId = null;
        }
        $ruanganTerpilih = $selectedRuanganId ? $daftarRuangan->firstWhere('id', $selectedRuanganId) : null;

        $daftarBulan = BulanHijriyah::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->orderBy('urutan', 'asc')
            ->get();

        $selectedBulanId = $request->filled('bulan_id') ? (int) $request->bulan_id : null;
        if ($selectedBulanId && !$daftarBulan->contains('id', $selectedBulanId)) {
            $selectedBulanId = null;
        }
        $bulanTerpilih = $selectedBulanId ? $daftarBulan->firstWhere('id', $selectedBulanId) : null;

        $masterSpp = PengaturanTagihan::with('level.tingkat')
            ->where('tahun_pelajaran_id', $tahunPelajaranId)
            ->where(function ($q) {
                $q->whereNull('sasaran')->orWhere('sasaran', 'murid');
            })
            ->where(function ($q) {
                $q->where('kode_tagihan', 'SPP')
                    ->orWhere('kode_tagihan', 'LIKE', '%SPP%')
                    ->orWhere('nama_tagihan', 'LIKE', '%SPP%')
                    ->orWhere('nama_tagihan', 'LIKE', '%Syahriyah%');
            })
            ->orderBy('id', 'asc')
            ->get();

        return [
            'daftarTahun' => $daftarTahun,
            'tahunPelajaranId' => $tahunPelajaranId,
            'tahunPelajaran' => $tahunPelajaran,
            'daftarRuangan' => $daftarRuangan,
            'allowedRuanganIds' => $allowedRuanganIds,
            'selectedRuanganId' => $selectedRuanganId,
            'ruanganTerpilih' => $ruanganTerpilih,
            'daftarBulan' => $daftarBulan,
            'selectedBulanId' => $selectedBulanId,
            'bulanTerpilih' => $bulanTerpilih,
            'masterSpp' => $masterSpp,
            'masterSppIds' => $masterSpp->pluck('id')->toArray(),
            'defaultSppPengaturanId' => $masterSpp->first()?->id,
        ];
    }

    /**
     * Helper penyusun data agregasi dashboard khusus tagihan SPP / Syahriyah
     */
    private function buildSppDashboardData(Request $request): array
    {
        $base = $this->resolveSppDashboardFilters($request);

        $daftarTahun = $base['daftarTahun'];
        $tahunPelajaranId = $base['tahunPelajaranId'];
        $tahunPelajaran = $base['tahunPelajaran'];
        $daftarRuangan = $base['daftarRuangan'];
        $allowedRuanganIds = $base['allowedRuanganIds'];
        $selectedRuanganId = $base['selectedRuanganId'];
        $ruanganTerpilih = $base['ruanganTerpilih'];
        $daftarBulan = $base['daftarBulan'];
        $selectedBulanId = $base['selectedBulanId'];
        $bulanTerpilih = $base['bulanTerpilih'];
        $masterSpp = $base['masterSpp'];
        $masterSppIds = $base['masterSppIds'];
        $defaultSppPengaturanId = $base['defaultSppPengaturanId'];

        $targetRuanganIds = $selectedRuanganId
            ? [$selectedRuanganId]
            : $allowedRuanganIds;

        $allSppTagihans = $this->querySppTagihans($targetRuanganIds, $masterSppIds);

        // 1. Rekapitulasi Per Bulan Hijriyah (selalu tampilkan seluruh bulan agar bisa dibanding/dipilih)
        $rekapPerBulan = $daftarBulan->map(function ($bulan) use ($allSppTagihans) {
            $items = $allSppTagihans->where('bulan_hijriyah_id', $bulan->id);

            $totalCount = $items->count();
            $lunasItems = $items->where('status_bayar', 'Lunas');
            $belumItems = $items->where('status_bayar', 'Belum Lunas');
            $donaturItems = $items->where('status_bayar', 'Ditanggung Donatur');

            $lunasCount = $lunasItems->count();
            $belumCount = $belumItems->count();
            $donaturCount = $donaturItems->count();

            $targetNominal = (float) $items->sum('nominal_tagihan');
            $terbayarNominal = (float) $lunasItems->sum('nominal_tagihan');
            $tunggakanNominal = (float) $belumItems->sum('nominal_tagihan');
            $donaturNominal = (float) $donaturItems->sum('nominal_tagihan');

            $persenLunas = $totalCount > 0 ? round(($lunasCount / $totalCount) * 100, 1) : 0;
            $persenNominal = $targetNominal > 0 ? round(($terbayarNominal / $targetNominal) * 100, 1) : 0;

            return (object) [
                'bulan_id'          => $bulan->id,
                'urutan'            => $bulan->urutan,
                'nama_bulan'        => $bulan->nama_bulan,
                'total_count'       => $totalCount,
                'lunas_count'       => $lunasCount,
                'belum_lunas_count' => $belumCount,
                'donatur_count'     => $donaturCount,
                'target_nominal'    => $targetNominal,
                'terbayar_nominal'  => $terbayarNominal,
                'tunggakan_nominal' => $tunggakanNominal,
                'donatur_nominal'   => $donaturNominal,
                'persen_lunas'      => $persenLunas,
                'persen_nominal'    => $persenNominal,
            ];
        });

        // 2. Filter Tagihan Terpilih (semua bulan vs bulan spesifik)
        $filteredTagihans = $selectedBulanId
            ? $allSppTagihans->where('bulan_hijriyah_id', $selectedBulanId)
            : $allSppTagihans;

        $totalCount = $filteredTagihans->count();
        $lunasItems = $filteredTagihans->where('status_bayar', 'Lunas');
        $belumItems = $filteredTagihans->where('status_bayar', 'Belum Lunas');
        $donaturItems = $filteredTagihans->where('status_bayar', 'Ditanggung Donatur');

        $targetNominal = (float) $filteredTagihans->sum('nominal_tagihan');
        $terbayarNominal = (float) $lunasItems->sum('nominal_tagihan');
        $tunggakanNominal = (float) $belumItems->sum('nominal_tagihan');
        $donaturNominal = (float) $donaturItems->sum('nominal_tagihan');

        $summary = (object) [
            'jumlah_bulan'      => $selectedBulanId ? 1 : $daftarBulan->count(),
            'total_count'       => $totalCount,
            'lunas_count'       => $lunasItems->count(),
            'belum_lunas_count' => $belumItems->count(),
            'donatur_count'     => $donaturItems->count(),
            'target_nominal'    => $targetNominal,
            'terbayar_nominal'  => $terbayarNominal,
            'tunggakan_nominal' => $tunggakanNominal,
            'donatur_nominal'   => $donaturNominal,
            'persen_lunas'      => $totalCount > 0 ? round(($lunasItems->count() / $totalCount) * 100, 1) : 0,
            'persen_nominal'    => $targetNominal > 0 ? round(($terbayarNominal / $targetNominal) * 100, 1) : 0,
        ];

        // 3. Rincian Per Ruangan
        $ruangansForBreakdown = $selectedRuanganId
            ? $daftarRuangan->where('id', $selectedRuanganId)
            : $daftarRuangan;

        $rekapPerRuangan = $ruangansForBreakdown->map(function ($ruangan) use ($filteredTagihans, $defaultSppPengaturanId) {
            $items = $filteredTagihans->where('ruangan_id', $ruangan->id);
            if ($items->isEmpty()) {
                return null;
            }

            $total = $items->count();
            $lunas = $items->where('status_bayar', 'Lunas');
            $belum = $items->where('status_bayar', 'Belum Lunas');
            $donatur = $items->where('status_bayar', 'Ditanggung Donatur');

            $targetNom = (float) $items->sum('nominal_tagihan');
            $terbayarNom = (float) $lunas->sum('nominal_tagihan');
            $tunggakanNom = (float) $belum->sum('nominal_tagihan');
            $donaturNom = (float) $donatur->sum('nominal_tagihan');

            return (object) [
                'ruangan_id'            => $ruangan->id,
                'nama_ruangan'          => $ruangan->nama_ruangan,
                'level_id'              => $ruangan->level_id,
                'nama_level'            => $ruangan->level->nama_level ?? '-',
                'tingkat_id'            => $ruangan->level->tingkat_id ?? null,
                'nama_tingkat'          => $ruangan->level->tingkat->nama_tingkat ?? '-',
                'wali_ruangan'          => $ruangan->waliRuangan->nama_lengkap ?? '-',
                'pengaturan_tagihan_id' => $items->first()?->pengaturan_tagihan_id ?? $defaultSppPengaturanId,
                'total_count'           => $total,
                'lunas_count'           => $lunas->count(),
                'belum_lunas_count'     => $belum->count(),
                'donatur_count'         => $donatur->count(),
                'target_nominal'        => $targetNom,
                'terbayar_nominal'      => $terbayarNom,
                'tunggakan_nominal'     => $tunggakanNom,
                'donatur_nominal'       => $donaturNom,
                'persen_lunas'          => $total > 0 ? round(($lunas->count() / $total) * 100, 1) : 0,
                'persen_nominal'        => $targetNom > 0 ? round(($terbayarNom / $targetNom) * 100, 1) : 0,
            ];
        })->filter()->values();

        // 4. Rincian Per Level
        $rekapPerLevel = $rekapPerRuangan->groupBy('level_id')->map(function ($rows) {
            $first = $rows->first();
            $total = $rows->sum('total_count');
            $lunas = $rows->sum('lunas_count');
            $belum = $rows->sum('belum_lunas_count');
            $donatur = $rows->sum('donatur_count');
            $targetNom = (float) $rows->sum('target_nominal');
            $terbayarNom = (float) $rows->sum('terbayar_nominal');
            $tunggakanNom = (float) $rows->sum('tunggakan_nominal');
            $donaturNom = (float) $rows->sum('donatur_nominal');

            return (object) [
                'level_id'          => $first->level_id,
                'nama_level'        => $first->nama_level,
                'nama_tingkat'      => $first->nama_tingkat,
                'jumlah_ruangan'    => $rows->count(),
                'total_count'       => $total,
                'lunas_count'       => $lunas,
                'belum_lunas_count' => $belum,
                'donatur_count'     => $donatur,
                'target_nominal'    => $targetNom,
                'terbayar_nominal'  => $terbayarNom,
                'tunggakan_nominal' => $tunggakanNom,
                'donatur_nominal'   => $donaturNom,
                'persen_lunas'      => $total > 0 ? round(($lunas / $total) * 100, 1) : 0,
                'persen_nominal'    => $targetNom > 0 ? round(($terbayarNom / $targetNom) * 100, 1) : 0,
            ];
        })->values();

        return compact(
            'daftarTahun',
            'tahunPelajaranId',
            'tahunPelajaran',
            'daftarRuangan',
            'selectedRuanganId',
            'ruanganTerpilih',
            'daftarBulan',
            'selectedBulanId',
            'bulanTerpilih',
            'masterSpp',
            'defaultSppPengaturanId',
            'rekapPerBulan',
            'summary',
            'rekapPerRuangan',
            'rekapPerLevel'
        );
    }

    // 7. Cetak Kwitansi Pembayaran Per Transaksi (SPP / Syahriyah / Tagihan Lainnya)
    public function cetakKwitansi($id)
    {
        $pembayaran = PembayaranTagihan::with([
            'tagihanMurids.murid.waliMurid.kampung',
            'tagihanMurids.ruangan.tahunPelajaran',
            'tagihanMurids.bulanHijriyah',
            'tagihanMurids.semester',
        ])->findOrFail($id);

        $pengasuh = Pengurus::getAktifByJabatan('Pengasuh');
        $bendahara = Pengurus::getAktifByJabatan('Bendahara') ?? Pengurus::getAktifByJabatan('Sekretaris Jenderal');
        $administrator = Administrator::where('user_id', auth()->id())->first()
            ?? Administrator::where('is_active', true)->whereNull('tingkat_id')->first()
            ?? Administrator::where('is_active', true)->first();

        return view('cetak-baru.cetak_kwitansi', compact('pembayaran', 'pengasuh', 'bendahara', 'administrator'));
    }
}
