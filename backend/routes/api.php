<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\AkademikController;
use App\Http\Controllers\Api\PresensiMuridController;
use App\Http\Controllers\Api\PresensiUstadzController;
use App\Http\Controllers\Api\PelanggaranMuridController;
use App\Http\Controllers\Api\NilaiUjianController;
use App\Http\Controllers\Api\PresensiUjianController;
use App\Http\Controllers\Api\KasRuanganController;
use App\Http\Controllers\Api\TagihanController;
use App\Http\Controllers\Api\MuridController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\TabunganApiController;
use App\Http\Controllers\Api\CatatanUstadzController;
use App\Http\Controllers\Api\BadalController;
use App\Http\Controllers\Api\AppVersionApiController;
use App\Http\Controllers\Api\PanitiaImniApiController;
use App\Http\Controllers\Api\PanitiaIkhtibarApiController;
use App\Http\Controllers\Api\SpmbApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiDashboardApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiPosApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiTransaksiApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiInventarisApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiStokApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiPembelianApiController;
use App\Http\Controllers\Api\Koperasi\KoperasiLaporanApiController;

/*
|--------------------------------------------------------------------------
| API Routes - MDT Hidayatus Shibyan Mobile App (Role: Ustadz)
|--------------------------------------------------------------------------
*/

// =========================================================================
// 1. PUBLIC ROUTES (Dilindungi Rate Limiter Throttle)
// =========================================================================
Route::get('/ping', function () {
    return response()->json([
        'status' => 'ok',
        'timestamp' => round(microtime(true) * 1000),
    ]);
});
Route::get('/app-status', function () {
    return response()->json([
        'success' => true,
        'data' => getMobileMaintenanceStatus(),
    ]);
});
Route::get('/app-version', [AppVersionApiController::class, 'getAppVersion']);
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:5,1');
Route::post('/wali/register/verify', [AuthController::class, 'registerWaliVerify'])->middleware('throttle:5,1');
Route::post('/wali/register/send-otp', [AuthController::class, 'registerWaliSendOtp'])->middleware('throttle:5,1');
Route::post('/wali/register/complete', [AuthController::class, 'registerWaliComplete'])->middleware('throttle:5,1');
Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:3,1');
Route::post('/verify-otp', [AuthController::class, 'verifyOtp'])->middleware('throttle:5,1');
Route::post('/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:5,1');

// SPMB Online Publik (dapat diakses dari LoginScreen app_murid tanpa login)
Route::prefix('spmb')->middleware('throttle:30,1')->group(function () {
    Route::get('/meta', [SpmbApiController::class, 'getMeta']);
    Route::post('/check-kk', [SpmbApiController::class, 'checkKk']);
    Route::post('/register-wali', [SpmbApiController::class, 'registerWali']);
    Route::post('/register-murid', [SpmbApiController::class, 'registerMurid']);
    Route::get('/status', [SpmbApiController::class, 'checkStatus']);
});

// =========================================================================
// 2. PROTECTED ROUTES (auth:sanctum + throttle + mobile maintenance guard)
// =========================================================================
Route::middleware(['auth:sanctum', 'throttle:120,1', 'check_mobile_maintenance'])->group(function () {
    // 2.1 Autentikasi, Akun, Kalender Umum, & Pusat Bantuan (Semua Role Mobile)
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/profile', [AuthController::class, 'profile']);
    Route::post('/profile/update-password', [AuthController::class, 'updatePassword']);
    Route::post('/profile/update-account', [AuthController::class, 'updateAccount']);
    Route::get('/kalendar-pendidikan', [AkademikController::class, 'getKalendar']);
    Route::get('/bantuan/kontak', [\App\Http\Controllers\Api\BantuanController::class, 'getKontak']);
    Route::post('/bantuan/laporan', [\App\Http\Controllers\Api\BantuanController::class, 'simpanLaporan']);
    Route::get('/bantuan/riwayat', [\App\Http\Controllers\Api\BantuanController::class, 'getRiwayat']);

    // =========================================================================
    // 2A. RUTE OPERASIONAL USTADZ & SEKRETARIS (DITOLAK 403 UNTUK WALI MURID & PETUGAS KOPERASI)
    // =========================================================================
    Route::middleware(['reject_wali_murid', 'reject_petugas_koperasi'])->group(function () {
        // 2.2 Dashboard & Pengumuman
        Route::get('/dashboard', [DashboardController::class, 'index']);
        Route::get('/pengumuman', [DashboardController::class, 'pengumuman']);

        // 2.3 Akademik & Jadwal (Diizinkan untuk Ustadz & Sekretaris)
        Route::get('/jadwal-pelajaran', [AkademikController::class, 'getJadwalPelajaran']);
        Route::get('/jadwal-ujian', [AkademikController::class, 'getJadwalUjian']);

        // 2.4 Presensi Murid & Ustadz (Diizinkan untuk Ustadz & Sekretaris)
        Route::get('/presensi-murid/sesi', [PresensiMuridController::class, 'getSesi']);
        Route::get('/presensi-murid/murid', [PresensiMuridController::class, 'getMurid']);
        Route::post('/presensi-murid/simpan', [PresensiMuridController::class, 'simpan']);
        Route::get('/presensi-kegiatan/murid', [PresensiMuridController::class, 'getMuridKegiatan']);
        Route::post('/presensi-kegiatan/simpan-murid', [PresensiMuridController::class, 'simpanPresensiKegiatan']);
        Route::get('/presensi-ustadz/sesi', [PresensiUstadzController::class, 'getSesi']);
        Route::post('/presensi-ustadz/checkin', [PresensiUstadzController::class, 'checkin']);
        Route::post('/presensi-kegiatan/checkin-ustadz', [PresensiUstadzController::class, 'checkinKegiatan']);
        Route::get('/presensi-ustadz/daftar-ustadz', [PresensiUstadzController::class, 'getDaftarUstadz']);
        Route::get('/presensi-ustadz/riwayat', [PresensiUstadzController::class, 'getRiwayat']);

        // 2.5 Kas Ruangan (Diizinkan untuk Wali Ruangan & Sekretaris Ruangan)
        Route::get('/kas-ruangan/ringkasan', [KasRuanganController::class, 'getRingkasan']);
        Route::get('/kas-ruangan/murid-list', [KasRuanganController::class, 'getMuridList']);
        Route::post('/kas-ruangan/simpan-bayar', [KasRuanganController::class, 'simpanBayar']);
        Route::post('/kas-ruangan/update-bayar/{id}', [KasRuanganController::class, 'updateBayar']);
        Route::delete('/kas-ruangan/hapus-bayar/{id}', [KasRuanganController::class, 'hapusBayar']);
        Route::get('/kas-ruangan/riwayat-murid/{murid_id}', [KasRuanganController::class, 'getRiwayatMurid']);
        Route::get('/kas-ruangan/pengaturan', [KasRuanganController::class, 'getPengaturan']);
        Route::post('/kas-ruangan/pengaturan', [KasRuanganController::class, 'updatePengaturan']);
        Route::get('/kas-ruangan/setoran/riwayat', [KasRuanganController::class, 'getRiwayatSetoran']);
        Route::get('/kas-ruangan/setoran/penerima-list', [KasRuanganController::class, 'getPenerimaList']);
        Route::post('/kas-ruangan/setoran/simpan', [KasRuanganController::class, 'simpanSetoran']);
        Route::post('/kas-ruangan/setoran/update/{id}', [KasRuanganController::class, 'updateSetoran']);
        Route::delete('/kas-ruangan/setoran/hapus/{id}', [KasRuanganController::class, 'hapusSetoran']);
        Route::get('/kas-ruangan/pengeluaran/riwayat', [KasRuanganController::class, 'getRiwayatPengeluaran']);
        Route::post('/kas-ruangan/pengeluaran/simpan', [KasRuanganController::class, 'simpanPengeluaran']);
        Route::post('/kas-ruangan/pengeluaran/update/{id}', [KasRuanganController::class, 'updatePengeluaran']);
        Route::delete('/kas-ruangan/pengeluaran/hapus/{id}', [KasRuanganController::class, 'hapusPengeluaran']);

        // 2.6 Tagihan SPP (Read-Only) & Non-SPP (Diizinkan untuk Wali Ruangan & Sekretaris Ruangan)
        Route::get('/tagihan/spp/ringkasan', [TagihanController::class, 'getSppRingkasan']);
        Route::get('/tagihan/spp/murid-list', [TagihanController::class, 'getSppMuridList']);
        Route::get('/tagihan/spp/kartu/{murid_id}', [TagihanController::class, 'getKartuSppMurid']);
        Route::get('/tagihan/non-spp/master-list', [TagihanController::class, 'getNonSppMasterList']);
        Route::get('/tagihan/non-spp/ringkasan', [TagihanController::class, 'getNonSppRingkasan']);
        Route::get('/tagihan/non-spp/murid-list', [TagihanController::class, 'getNonSppMuridList']);
        Route::post('/tagihan/non-spp/bayar', [TagihanController::class, 'prosesBayarNonSpp']);
        Route::post('/tagihan/non-spp/batal-bayar/{tagihan_id}', [TagihanController::class, 'batalBayarNonSpp']);

        // 2.6b Direktori / Anggota Murid Ruangan & Laporan Pelanggaran (Read-Only) (Diizinkan untuk Ustadz & Sekretaris)
        Route::get('/murid/ruangan', [MuridController::class, 'getMuridRuangan']);
        Route::get('/laporan/pelanggaran-murid', [LaporanController::class, 'getLaporanPelanggaranMurid']);

        // =========================================================================
        // 2B. RUTE KHUSUS USTADZ / WALI / PANITIA (DITOLAK 403 UNTUK SEKRETARIS)
        // =========================================================================
        Route::middleware(['reject_sekretaris'])->group(function () {
            Route::get('/ustadz/biodata', [AuthController::class, 'getBiodata']);
            Route::post('/ustadz/update-biodata', [AuthController::class, 'updateBiodata']);
            Route::post('/ustadz/update-foto', [AuthController::class, 'updateFoto']);
            Route::post('/ustadz/update-tanda-tangan', [AuthController::class, 'updateTandaTangan']);
            Route::get('/referensi-pelanggaran', [AkademikController::class, 'getReferensiPelanggaran']);
            Route::get('/mata-pelajaran', [AkademikController::class, 'getMataPelajaran']);
            Route::get('/badal/ruangan-list', [BadalController::class, 'getRuanganList']);
            Route::get('/badal/jadwal-ruangan', [BadalController::class, 'getJadwalRuangan']);

            // Buku Kasus & Pelanggaran Murid
            Route::get('/pelanggaran/referensi', [PelanggaranMuridController::class, 'getReferensi']);
            Route::get('/pelanggaran/ruangan-list', [PelanggaranMuridController::class, 'getRuanganList']);
            Route::get('/pelanggaran/murid-by-ruangan/{ruangan_id}', [PelanggaranMuridController::class, 'getMuridByRuangan']);
            Route::get('/pelanggaran/harian', [PelanggaranMuridController::class, 'getHarian']);
            Route::get('/pelanggaran/riwayat', [PelanggaranMuridController::class, 'getRiwayat']);
            Route::post('/pelanggaran/simpan', [PelanggaranMuridController::class, 'simpan']);
            Route::post('/pelanggaran/simpan-massal', [PelanggaranMuridController::class, 'simpanMassal']);
            Route::delete('/pelanggaran/{id}', [PelanggaranMuridController::class, 'destroy']);

            // Penilaian, Syarat, Leger, & Presensi Ujian
            Route::get('/ujian/list', [NilaiUjianController::class, 'getUjianList']);
            Route::get('/ujian/mapel-jadwal', [NilaiUjianController::class, 'getMapelJadwal']);
            Route::get('/ujian/input-data', [NilaiUjianController::class, 'getInputData']);
            Route::post('/ujian/simpan-nilai', [NilaiUjianController::class, 'simpanNilai']);
            Route::post('/ujian/beri-dispensasi', [NilaiUjianController::class, 'beriDispensasi']);
            Route::post('/ujian/batal-dispensasi', [NilaiUjianController::class, 'batalkanDispensasi']);
            Route::get('/ujian/leger', [NilaiUjianController::class, 'getLeger']);
            Route::get('/ujian/syarat-ujian', [NilaiUjianController::class, 'getSyaratUjian']);
            Route::get('/presensi-ujian/data', [PresensiUjianController::class, 'getData']);
            Route::post('/presensi-ujian/simpan', [PresensiUjianController::class, 'simpan']);

            // Pusat Laporan (Khusus Ustadz)
            Route::get('/laporan/presensi-murid', [LaporanController::class, 'getLaporanPresensiMurid']);
            Route::get('/laporan/presensi-ustadz', [LaporanController::class, 'getLaporanPresensiUstadz']);
            Route::get('/laporan/ujian', [LaporanController::class, 'getLaporanUjian']);
            Route::get('/laporan/kenaikan-kelas', [LaporanController::class, 'getLaporanKenaikanKelas']);
            Route::post('/laporan/kenaikan-kelas/catatan', [LaporanController::class, 'simpanCatatanKenaikan']);

            // Tabungan Pribadi Murid & Ustadz
            Route::get('/tabungan/ustadz/rekening', [TabunganApiController::class, 'getRingkasanUstadz']);
            Route::get('/tabungan/ruangan', [TabunganApiController::class, 'getTabunganRuangan']);
            Route::get('/tabungan/detail/{id}', [TabunganApiController::class, 'getDetailTabungan']);
            Route::post('/tabungan/setor', [TabunganApiController::class, 'setorTunai']);
            Route::get('/tabungan/cari', [TabunganApiController::class, 'cariRekening']);

            // Catatan Ustadz
            Route::get('/catatan-ustadz/options', [CatatanUstadzController::class, 'getOptions']);
            Route::get('/catatan-ustadz', [CatatanUstadzController::class, 'index']);
            Route::get('/catatan-ustadz/{id}', [CatatanUstadzController::class, 'show']);
            Route::post('/catatan-ustadz', [CatatanUstadzController::class, 'store']);
            Route::post('/catatan-ustadz/{id}', [CatatanUstadzController::class, 'update']);
            Route::delete('/catatan-ustadz/{id}', [CatatanUstadzController::class, 'destroy']);

            // Kepanitiaan IMNI & Ikhtibar
            Route::prefix('panitia-imni')->group(function () {
                Route::get('/pembayaran/ringkasan', [PanitiaImniApiController::class, 'getPembayaranRingkasan']);
                Route::get('/pembayaran/peserta-list', [PanitiaImniApiController::class, 'getPembayaranPesertaList']);
                Route::post('/pembayaran/simpan-bayar', [PanitiaImniApiController::class, 'simpanPembayaran']);
                Route::post('/pembayaran/batal-bayar/{id}', [PanitiaImniApiController::class, 'batalPembayaran']);
                Route::get('/pengeluaran/ringkasan', [PanitiaImniApiController::class, 'getPengeluaranRingkasan']);
                Route::get('/pengeluaran/list', [PanitiaImniApiController::class, 'getPengeluaranList']);
                Route::post('/pengeluaran/simpan', [PanitiaImniApiController::class, 'simpanPengeluaran']);
                Route::post('/pengeluaran/update/{id}', [PanitiaImniApiController::class, 'updatePengeluaran']);
                Route::delete('/pengeluaran/{id}', [PanitiaImniApiController::class, 'hapusPengeluaran']);
                Route::get('/presensi/data', [PanitiaImniApiController::class, 'getPresensiData']);
                Route::post('/presensi/simpan', [PanitiaImniApiController::class, 'simpanPresensi']);
                Route::get('/nilai/data', [PanitiaImniApiController::class, 'getNilaiData']);
                Route::post('/nilai/simpan', [PanitiaImniApiController::class, 'simpanNilai']);
                Route::get('/nilai/leger', [PanitiaImniApiController::class, 'getLegerNilai']);
                Route::get('/nilai/progres', [PanitiaImniApiController::class, 'getProgresNilai']);
            });

            Route::prefix('panitia-ikhtibar')->group(function () {
                Route::get('/profile-status', [PanitiaIkhtibarApiController::class, 'getProfileStatus']);
                Route::get('/kasir/ringkasan', [PanitiaIkhtibarApiController::class, 'getKasirRingkasan']);
                Route::get('/kasir/list', [PanitiaIkhtibarApiController::class, 'getKasirList']);
                Route::post('/kasir/bayar', [PanitiaIkhtibarApiController::class, 'simpanPembayaran']);
                Route::post('/kasir/verifikasi-tabungan/{id}', [PanitiaIkhtibarApiController::class, 'toggleVerifikasiTabungan']);
                Route::get('/laporan/ringkasan', [PanitiaIkhtibarApiController::class, 'getLaporanRingkasan']);
                Route::get('/laporan/riwayat', [PanitiaIkhtibarApiController::class, 'getLaporanRiwayat']);
                Route::get('/pagu-spj/ringkasan', [PanitiaIkhtibarApiController::class, 'getPaguSpjRingkasan']);
                Route::get('/spj/list', [PanitiaIkhtibarApiController::class, 'getSpjList']);
                Route::post('/spj/simpan', [PanitiaIkhtibarApiController::class, 'simpanSpj']);
                Route::post('/spj/update/{id}', [PanitiaIkhtibarApiController::class, 'updateSpj']);
                Route::delete('/spj/{id}', [PanitiaIkhtibarApiController::class, 'hapusSpj']);

                // Catatan Evaluasi Jalannya Ikhtibar (Pra Acara, Saat Acara, Pasca Acara)
                Route::get('/evaluasi/notifikasi', [PanitiaIkhtibarApiController::class, 'getEvaluasiNotifikasi']);
                Route::get('/evaluasi/list', [PanitiaIkhtibarApiController::class, 'getEvaluasiList']);
                Route::post('/evaluasi/simpan', [PanitiaIkhtibarApiController::class, 'simpanEvaluasi']);
                Route::post('/evaluasi/update/{id}', [PanitiaIkhtibarApiController::class, 'updateEvaluasi']);
                Route::delete('/evaluasi/{id}', [PanitiaIkhtibarApiController::class, 'hapusEvaluasi']);
            });
        });
    });

    // =========================================================================
    // 3. APLIKASI MURID & WALI MURID (app_murid)
    // =========================================================================
    Route::prefix('wali')->group(function () {
        Route::get('/dashboard', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getDashboard']);
        Route::get('/anak/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getDetailAnak']);
        Route::get('/tagihan/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getTagihanAnak']);
        Route::get('/tagihan-wali', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getTagihanWali']);
        Route::get('/presensi/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getPresensiAnak']);
        Route::get('/pelanggaran/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getPelanggaranAnak']);
        Route::get('/nilai/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getNilaiAnak']);
        Route::get('/jadwal/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getJadwalAnak']);
        Route::get('/kenaikan/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getKenaikanAnak']);
        Route::get('/dokumen/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getDokumenAnak']);
        Route::get('/pengumuman', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getPengumuman']);
        Route::get('/tabungan/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getTabunganAnak']);
        Route::post('/tabungan/komplain', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'ajukanKomplain']);
        Route::get('/tabungan/komplain/{murid_id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getRiwayatKomplain']);
        Route::post('/tabungan/komplain/{id}/batal', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'batalkanKomplain']);
        Route::get('/koperasi/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getKoperasiAnak']);
        Route::get('/kas-ruangan/{id}', [\App\Http\Controllers\Api\WaliMuridApiController::class, 'getKasRuanganAnak']);
        Route::get('/spmb', [SpmbApiController::class, 'getWaliSpmbList']);
    });

    // =========================================================================
    // 4. APLIKASI KOPERASI MADRASAH — POS KASIR (app_koperasi, role: petugas-koperasi)
    // =========================================================================
    Route::prefix('koperasi')->middleware(['only_petugas_koperasi'])->group(function () {
        // Dashboard Koperasi
        Route::get('/dashboard', [KoperasiDashboardApiController::class, 'index']);

        // Kasir POS
        Route::get('/pos/katalog', [KoperasiPosApiController::class, 'getKatalog']);
        Route::get('/pos/cari-barcode', [KoperasiPosApiController::class, 'cariBarcode']);
        Route::get('/pos/cari-pelanggan', [KoperasiPosApiController::class, 'cariPelanggan']);
        Route::get('/pos/paket-rekomendasi', [KoperasiPosApiController::class, 'getPaketRekomendasi']);
        Route::post('/pos/checkout', [KoperasiPosApiController::class, 'checkout']);
        Route::get('/pos/struk/{id}', [KoperasiPosApiController::class, 'getStruk']);

        // Riwayat Transaksi, Piutang & Void
        Route::get('/transaksi', [KoperasiTransaksiApiController::class, 'index']);
        Route::get('/transaksi/{id}', [KoperasiTransaksiApiController::class, 'show']);
        Route::post('/transaksi/{id}/lunasi', [KoperasiTransaksiApiController::class, 'lunasiHutang']);
        Route::post('/transaksi/{id}/batal', [KoperasiTransaksiApiController::class, 'batal']);

        // Master Kategori, Produk & Paket Bundling
        Route::get('/kategori', [KoperasiInventarisApiController::class, 'getKategori']);
        Route::post('/kategori', [KoperasiInventarisApiController::class, 'storeKategori']);
        Route::post('/kategori/{id}', [KoperasiInventarisApiController::class, 'updateKategori']);
        Route::delete('/kategori/{id}', [KoperasiInventarisApiController::class, 'destroyKategori']);
        Route::post('/kategori/{id}/toggle-status', [KoperasiInventarisApiController::class, 'toggleKategori']);
        Route::get('/produk', [KoperasiInventarisApiController::class, 'getProduk']);
        Route::post('/produk', [KoperasiInventarisApiController::class, 'storeProduk']);
        Route::post('/produk/{id}', [KoperasiInventarisApiController::class, 'updateProduk']);
        Route::post('/produk/{id}/toggle-status', [KoperasiInventarisApiController::class, 'toggleProduk']);
        Route::get('/paket', [KoperasiInventarisApiController::class, 'getPaket']);

        // Stok, Kartu Mutasi, Restock & Opname
        Route::get('/stok/mutasi', [KoperasiStokApiController::class, 'getMutasi']);
        Route::post('/stok/restock', [KoperasiStokApiController::class, 'restock']);
        Route::post('/stok/opname', [KoperasiStokApiController::class, 'opname']);

        // Pembelian / Kulakan Supplier (Full CRUD + Pelunasan + Void)
        Route::get('/pembelian', [KoperasiPembelianApiController::class, 'index']);
        Route::get('/pembelian/{id}', [KoperasiPembelianApiController::class, 'show']);
        Route::post('/pembelian', [KoperasiPembelianApiController::class, 'store']);
        Route::post('/pembelian/{id}', [KoperasiPembelianApiController::class, 'update']);
        Route::delete('/pembelian/{id}', [KoperasiPembelianApiController::class, 'destroy']);
        Route::post('/pembelian/{id}/lunasi', [KoperasiPembelianApiController::class, 'lunasi']);
        Route::post('/pembelian/{id}/batal', [KoperasiPembelianApiController::class, 'batal']);

        // Laporan Omzet, HPP & Laba Kotor
        Route::get('/laporan', [KoperasiLaporanApiController::class, 'index']);
    });
});
