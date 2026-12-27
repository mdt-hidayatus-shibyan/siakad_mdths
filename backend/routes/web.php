<?php

use Illuminate\Support\Facades\Route;

// 1. Dashboard & Core Controllers
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\PublicProfileController;

// 2. Master Data & Pengguna Controllers
use App\Http\Controllers\MasterData\AdministratorController;
use App\Http\Controllers\MasterData\UstadzController;
use App\Http\Controllers\MasterData\WaliMuridController;
use App\Http\Controllers\MasterData\MuridController;
use App\Http\Controllers\MasterData\KartuPelajarController;
use App\Http\Controllers\MasterData\KampungController;
use App\Http\Controllers\MasterData\TingkatController;
use App\Http\Controllers\MasterData\LevelController;
use App\Http\Controllers\MasterData\GedungController;
use App\Http\Controllers\MasterData\RuanganController;
use App\Http\Controllers\MasterData\SekretarisRuanganController;
use App\Http\Controllers\MasterData\SarprasController;
use App\Http\Controllers\MasterData\MataPelajaranController;
use App\Http\Controllers\MasterData\ReferensiPelanggaranController;

// 3. Akademik & Kesiswaan Controllers
use App\Http\Controllers\Akademik\RombonganBelajarController;
use App\Http\Controllers\Akademik\JadwalPelajaranController;
use App\Http\Controllers\Akademik\KalendarPendidikanController;
use App\Http\Controllers\Akademik\PengaturanAkademikController;
use App\Http\Controllers\Akademik\PresensiMuridController;
use App\Http\Controllers\Akademik\PresensiUstadzController;
use App\Http\Controllers\Akademik\PelanggaranMuridController;
use App\Http\Controllers\Akademik\KategoriKegiatanController;
use App\Http\Controllers\Akademik\CatatanUstadzController;

// 4. SPMB Controllers
use App\Http\Controllers\Spmb\SpmbController;
use App\Http\Controllers\Spmb\SpmbAdminController;

// 5. Ujian, Evaluasi & Rapor Controllers
use App\Http\Controllers\Ujian\UjianController;
use App\Http\Controllers\Ujian\JadwalUjianController;
use App\Http\Controllers\Ujian\PersyaratanUjianController;
use App\Http\Controllers\Ujian\PresensiUjianController;
use App\Http\Controllers\Ujian\NilaiUjianController;
use App\Http\Controllers\Ujian\BintangPelajarController;
use App\Http\Controllers\Ujian\BintangMadrasahController;
use App\Http\Controllers\Ujian\RiwayatKenaikanController;
use App\Http\Controllers\Ujian\RaporController;
use App\Http\Controllers\Ujian\PembayaranUjianController;
use App\Http\Controllers\Ujian\PanitiaImniController;
use App\Http\Controllers\Ujian\ImniDashboardController;
use App\Http\Controllers\Ujian\PesertaImniController;
use App\Http\Controllers\Ujian\RuanganImniController;
use App\Http\Controllers\Ujian\PlottingImniController;
use App\Http\Controllers\Ujian\PembayaranImniController;
use App\Http\Controllers\Ujian\PengeluaranImniController;
use App\Http\Controllers\Ujian\PresensiImniController;
use App\Http\Controllers\Ujian\NilaiImniController;
use App\Http\Controllers\Ujian\JadwalImniController;
use App\Http\Controllers\Ujian\MasterImniController;
use App\Http\Controllers\Ujian\KelulusanImniController;
use App\Http\Controllers\UjianAlquran\PengaturanUjianAlquranController;
use App\Http\Controllers\UjianAlquran\PesertaUjianController;
use App\Http\Controllers\UjianAlquran\JuriAlquranController;
use App\Http\Controllers\UjianAlquran\PenilaianAlquranController;
use App\Http\Controllers\UjianAlquran\RekapUjianAlquranController;
use App\Http\Controllers\PetugasCetakController;

// 5.1 Kepanitiaan Ikhtibar Controllers
use App\Http\Controllers\Ikhtibar\DashboardIkhtibarController;
use App\Http\Controllers\Ikhtibar\MasterIkhtibarController;
use App\Http\Controllers\Ikhtibar\PanitiaIkhtibarController;
use App\Http\Controllers\Ikhtibar\TagihanIkhtibarController;
use App\Http\Controllers\Ikhtibar\PaguDivisiIkhtibarController;
use App\Http\Controllers\Ikhtibar\SpjIkhtibarController;
use App\Http\Controllers\Ikhtibar\EvaluasiIkhtibarController;

// 6. Kesekretariatan & Arsip Controllers
use App\Http\Controllers\Kepengurusan\JabatanPengurusController;
use App\Http\Controllers\Kepengurusan\PeriodeKepengurusanController;
use App\Http\Controllers\Kepengurusan\AnggotaController;
use App\Http\Controllers\Kepengurusan\PengurusController;
use App\Http\Controllers\Arsip\ArsipDokumenController;
use App\Http\Controllers\Arsip\ArsipRaporController;
use App\Http\Controllers\Arsip\ArsipSKController;
use App\Http\Controllers\Arsip\ArsipIjazahController;
use App\Http\Controllers\Persuratan\SuratKeluarController;
use App\Http\Controllers\Persuratan\VerifikasiSuratController;

// 7. Keuangan Madrasah Controllers
use App\Http\Controllers\Keuangan\TagihanMuridController;
use App\Http\Controllers\Keuangan\TagihanWaliMuridController;
use App\Http\Controllers\Keuangan\PembayaranTagihanController;
use App\Http\Controllers\Keuangan\PengaturanTagihanController;
use App\Http\Controllers\Keuangan\AkunKeuanganController;
use App\Http\Controllers\Keuangan\BankController;
use App\Http\Controllers\Keuangan\KategoriKeuanganController;
use App\Http\Controllers\Keuangan\TransaksiKeuanganController;
use App\Http\Controllers\Keuangan\NasabahPinjamanController;
use App\Http\Controllers\Keuangan\PinjamanController;
use App\Http\Controllers\Keuangan\LaporanKeuanganMadrasahController;
use App\Http\Controllers\KasRuangan\KasRuanganController;
use App\Http\Controllers\KasRuangan\PengaturanKasRuanganController;
use App\Http\Controllers\KasRuangan\SetoranKasRuanganController;

// 8. Tabungan Madrasah Controllers
use App\Http\Controllers\Tabungan\TabunganMadrasahController;
use App\Http\Controllers\Tabungan\PengaturanPotonganController;
use App\Http\Controllers\Tabungan\PembagianTabunganController;
use App\Http\Controllers\Tabungan\RincianTabunganController;
use App\Http\Controllers\Tabungan\CekMutasiTabunganController;
use App\Http\Controllers\Tabungan\PecahanUangTabunganController;
use App\Http\Controllers\Tabungan\KomplainTabunganController;

// 9. Koperasi Madrasah (POS Kasir & Toko) Controllers
use App\Http\Controllers\Koperasi\KoperasiDashboardController;
use App\Http\Controllers\Koperasi\KategoriProdukController;
use App\Http\Controllers\Koperasi\ProdukKoperasiController;
use App\Http\Controllers\Koperasi\PaketKoperasiController;
use App\Http\Controllers\Koperasi\KasirKoperasiController;
use App\Http\Controllers\Koperasi\TransaksiKoperasiController;
use App\Http\Controllers\Koperasi\StokKoperasiController;
use App\Http\Controllers\Koperasi\PembelianKoperasiController;
use App\Http\Controllers\Koperasi\LaporanKoperasiController;

// 10. Pengaturan Sistem & RBAC Controllers
use App\Http\Controllers\PengaturanMenu\MenuController;
use App\Http\Controllers\PengaturanMenu\RoleController;
use App\Http\Controllers\PengaturanMenu\PermissionController;
use App\Http\Controllers\PengaturanMenu\UserPermissionController;
use App\Http\Controllers\Pengaturan\UserController;
use App\Http\Controllers\Pengaturan\PengumumanController;
use App\Http\Controllers\Pengaturan\TahunPelajaranController;
use App\Http\Controllers\Pengaturan\SettingController;
use App\Http\Controllers\Pengaturan\AppVersionController;
use App\Http\Controllers\Pengaturan\BackupController;
use App\Http\Controllers\Pengaturan\LogAktivitasController;

// 10. Layanan & Bantuan Controllers
use App\Http\Controllers\Bantuan\LaporanKendalaAdminController;


/*
|--------------------------------------------------------------------------
| 1. PUBLIC / GUEST ROUTES (Tanpa Autentikasi)
|--------------------------------------------------------------------------
*/

// Root URL -> Login Page
Route::get('/', function () {
    return view('auth.login');
});

// Portal SPMB Online Publik (Protected with Rate Limiter)
Route::prefix('spmb')->name('spmb.')->middleware('throttle:30,1')->group(function () {
    Route::get('/', [SpmbController::class, 'index'])->name('index');
    Route::get('/form', [SpmbController::class, 'form'])->name('form');
    Route::post('/check-kk', [SpmbController::class, 'checkKk'])->name('check-kk');
    Route::get('/daftar-wali', [SpmbController::class, 'formDaftarWali'])->name('daftar-wali');
    Route::post('/daftar-wali', [SpmbController::class, 'storeWali'])->name('store-wali');
    Route::get('/daftar-murid/{wali_murid_id}', [SpmbController::class, 'formDaftarMurid'])->name('daftar-murid');
    Route::post('/daftar-murid', [SpmbController::class, 'storeMurid'])->name('store-murid');
    Route::post('/', [SpmbController::class, 'store'])->name('store');
    Route::get('/search-kk', [SpmbController::class, 'searchKk'])->name('search-kk');
    Route::get('/bukti/{nomor_pendaftaran}', [SpmbController::class, 'bukti'])->name('bukti');
    Route::get('/bukti/{nomor_pendaftaran}/cetak', [SpmbController::class, 'cetakBukti'])->name('cetak-bukti');
    Route::get('/status', [SpmbController::class, 'cekStatus'])->name('cek-status');
});

// Verifikasi Profil Publik (Signed URL)
Route::get('/verifikasi-profil/{tipe}/{id}', PublicProfileController::class)
    ->name('profil.publik')
    ->middleware('signed');

// Verifikasi & Pengesahan Surat Keluar Resmi (Publik)
Route::prefix('verifikasi-surat')->name('surat.verifikasi.')->group(function () {
    Route::get('/', [VerifikasiSuratController::class, 'index'])->name('index');
    Route::post('/cari', [VerifikasiSuratController::class, 'cari'])->name('cari');
    Route::get('/{token}', [VerifikasiSuratController::class, 'show'])->name('show');
});

// Storage File Delivery Route (Secured against Directory Traversal)
Route::get('/storage/{path}', function ($path) {
    $basePath = realpath(storage_path('app/public'));
    $targetPath = storage_path('app/public/' . $path);
    $realPath = realpath($targetPath);

    // Pastikan path valid, berada di dalam direktori storage/app/public, dan file benar-benar ada
    if (!$realPath || !$basePath || !str_starts_with($realPath, $basePath) || !file_exists($realPath) || is_dir($realPath)) {
        abort(404);
    }

    $mimeType = mime_content_type($realPath) ?: 'application/octet-stream';
    return response()->file($realPath, [
        'Content-Type' => $mimeType,
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Methods' => 'GET, HEAD, OPTIONS',
        'Access-Control-Allow-Headers' => '*',
        'Cache-Control' => 'public, max-age=86400',
    ]);
})->where('path', '.*')->name('storage.local');

// Arsip Dokumen Publik (Cetak & Unduh PDF via ID UUID Dokumen)
Route::get('/arsip-dokumen/{id}/cetak', [ArsipDokumenController::class, 'cetak'])->name('arsip.cetak');
Route::get('/arsip-dokumen/{id}/download', [ArsipDokumenController::class, 'download'])->name('arsip.download');

// Kwitansi Ikhtibar Publik (Signed URL untuk Aplikasi Mobile Ustadz & Wali)
Route::get('/kwitansi-ikhtibar/{id}', [TagihanIkhtibarController::class, 'cetakKwitansiPublik'])
    ->name('ikhtibar.tagihan.cetak-kwitansi-publik')
    ->middleware('signed:relative');
Route::get('/kwitansi-ikhtibar-cicilan/{id}', [TagihanIkhtibarController::class, 'cetakKwitansiCicilanPublik'])
    ->name('ikhtibar.tagihan.cetak-kwitansi-cicilan-publik')
    ->middleware('signed:relative');

// Kwitansi IMNI Publik (Signed URL untuk Aplikasi Mobile Ustadz & Wali)
Route::get('/kwitansi-imni/{id}', [PembayaranImniController::class, 'cetakKwitansiPublik'])
    ->name('ujian.imni.cetak-kwitansi-publik')
    ->middleware('signed:relative');


/*
|--------------------------------------------------------------------------
| 2. AUTHENTICATED SYSTEM ROUTES
|--------------------------------------------------------------------------
*/
Route::middleware(['auth', 'verified'])->group(function () {

    // --- 2.1 Dashboard & Notifikasi ---
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::get('/petugas-cetak', [PetugasCetakController::class, 'index'])->name('petugas-cetak.index');
    Route::get('/petugas-cetak/{id}/biodata-rapor', [PetugasCetakController::class, 'cetakBiodataRapor'])->name('petugas-cetak.biodata-rapor');

    Route::post('/notifikasi/mark-all-read', function () {
        auth()->user()->unreadNotifications->markAsRead();
        return back();
    })->name('notifikasi.markAllRead');
    Route::get('/notifikasi/{notification}', NotificationController::class)->name('notifikasi.show');

    // --- 2.2 Profil Pengguna ---
    Route::controller(ProfileController::class)->prefix('profile')->name('profile.')->group(function () {
        Route::get('/', 'edit')->name('edit');
        Route::patch('/', 'update')->name('update');
        Route::delete('/', 'destroy')->name('destroy');
        Route::patch('/administrator', 'updateAdministrator')->name('administrator.update');
    });

    // ==========================================
    // 3. MASTER DATA & PENGGUNA
    // ==========================================

    // -- Administrator & Staff --
    Route::prefix('administrator')->name('administrator.')->group(function () {
        Route::post('/{id}/toggle-status', [AdministratorController::class, 'toggleStatus'])->name('toggle-status');
        Route::post('/{administrator}/resend-verification', [AdministratorController::class, 'resendVerification'])->name('resend-verification');
        Route::get('/{id}/signature', [AdministratorController::class, 'signature'])->name('signature');
        Route::post('/{id}/signature', [AdministratorController::class, 'updateSignature'])->name('signature.update');
    });
    Route::resource('administrator', AdministratorController::class);

    // -- Ustadz / Dewan Guru --
    Route::prefix('ustadz')->name('ustadz.')->group(function () {
        Route::post('/{id}/toggle-status', [UstadzController::class, 'toggleStatus'])->name('toggle-status');
        Route::get('/import', [UstadzController::class, 'modalImport'])->name('import');
        Route::post('/import', [UstadzController::class, 'import'])->name('import.store');
        Route::get('/template-import', [UstadzController::class, 'template'])->name('template');
        Route::post('/{ustadz}/resend-verification', [UstadzController::class, 'resendVerification'])->name('resend-verification');
        Route::get('/{id}/signature', [UstadzController::class, 'signature'])->name('signature');
        Route::post('/{id}/signature', [UstadzController::class, 'updateSignature'])->name('signature.update');
        Route::get('/{id}/upload-foto', [UstadzController::class, 'modalUploadFoto'])->name('upload-foto');
        Route::post('/{id}/update-foto', [UstadzController::class, 'updateFoto'])->name('update-foto');
        Route::patch('/{id}/update-foto', [UstadzController::class, 'updateFoto'])->name('update-foto.patch');
        Route::delete('/{id}/delete-foto', [UstadzController::class, 'deleteFoto'])->name('delete-foto');
    });
    Route::resource('ustadz', UstadzController::class);

    // -- Wali Murid --
    Route::prefix('wali-murid')->name('wali-murid.')->group(function () {
        Route::get('/cetak', [WaliMuridController::class, 'cetak'])->name('cetak');
        Route::get('/cetak-keabsahan', [WaliMuridController::class, 'cetakKeabsahan'])->name('cetak-keabsahan');
        Route::get('/{id}/cetak-keabsahan', [WaliMuridController::class, 'cetakKeabsahan'])->name('cetak-keabsahan.single');
        Route::get('/export-excel', [WaliMuridController::class, 'exportExcel'])->name('export-excel');
        Route::get('/import', [WaliMuridController::class, 'modalImport'])->name('import');
        Route::post('/import', [WaliMuridController::class, 'import'])->name('import.store');
        Route::get('/template-import', [WaliMuridController::class, 'template'])->name('template');
        Route::get('/search-kk', [WaliMuridController::class, 'searchKk'])->name('searchKk');
        Route::get('/generate-akun-massal', [WaliMuridController::class, 'modalBulkGenerateAkun'])->name('bulk-generate-account.modal');
        Route::post('/generate-akun-massal', [WaliMuridController::class, 'bulkGenerateAccount'])->name('bulk-generate-account');
        Route::get('/export-akun-baru', [WaliMuridController::class, 'exportGeneratedAccounts'])->name('export-generated-accounts');
        Route::get('/{id}/akun', [WaliMuridController::class, 'modalAkun'])->name('akun.modal');
        Route::post('/{id}/buat-akun', [WaliMuridController::class, 'createAccount'])->name('create-account');
        Route::put('/{id}/kelola-akun', [WaliMuridController::class, 'updateAccount'])->name('update-account');
        Route::post('/{id}/link-anak', [WaliMuridController::class, 'linkAnak'])->name('link-anak');
        Route::post('/{id}/unlink-anak/{murid_id}', [WaliMuridController::class, 'unlinkAnak'])->name('unlink-anak');
    });
    Route::resource('wali-murid', WaliMuridController::class);

    // -- Murid --
    Route::prefix('murid')->name('murid.')->group(function () {
        Route::get('/export-excel', [MuridController::class, 'exportExcel'])->name('export-excel');
        Route::get('/yatim', [MuridController::class, 'filterYatim'])->name('yatim');
        Route::get('/yatim/download', [MuridController::class, 'downloadYatim'])->name('downloadYatim');
        Route::get('/import', [MuridController::class, 'modalImport'])->name('import');
        Route::post('/import', [MuridController::class, 'import'])->name('import.store');
        Route::get('/template-import', [MuridController::class, 'template'])->name('template');
        Route::get('/{id}/modal-status', [MuridController::class, 'modalStatus'])->name('modalStatus');
        Route::patch('/{id}/status', [MuridController::class, 'updateStatus'])->name('updateStatus');
        Route::patch('/{id}/update-foto', [MuridController::class, 'updateFoto'])->name('updateFoto');
    });
    Route::resource('murid', MuridController::class);

    // -- Kartu Pelajar --
    Route::prefix('kartu-pelajar')->name('kartu-pelajar.')->group(function () {
        Route::get('/', [KartuPelajarController::class, 'index'])->name('index');
        Route::post('/cetak', [KartuPelajarController::class, 'cetak'])->name('cetak');
        Route::get('/{id}/cetak-single', [KartuPelajarController::class, 'cetakSingle'])->name('cetak-single');
        Route::get('/{ruangan_id}/upload-foto/{murid_id}', [KartuPelajarController::class, 'modalUpload'])->name('uploadFoto');
    });

    // -- Manajemen Akun Pengguna --
    Route::prefix('pengguna')->name('pengguna.')->group(function () {
        Route::post('/{id}/force-logout', [UserController::class, 'forceLogout'])->name('force-logout');
        Route::get('/{id}/whatsapp', [UserController::class, 'hubungiWhatsApp'])->name('whatsapp');
        Route::post('/{id}/toggle-status', [UserController::class, 'toggleStatus'])->name('toggle-status');
        Route::post('/{id}/reset-password', [UserController::class, 'resetPassword'])->name('reset-password');
    });
    Route::resource('pengguna', UserController::class);
    Route::get('/user', fn() => redirect()->route('pengguna.index'))->name('user.index');


    // ==========================================
    // 4. REFERENSI & DATA INDUK
    // ==========================================

    // -- Tingkat Madrasah --
    Route::post('/tingkat/{id}/toggle-status', [TingkatController::class, 'toggleStatus'])->name('tingkat.toggle-status');
    Route::resource('tingkat', TingkatController::class);

    // -- Level / Kelas --
    Route::post('/level/{id}/toggle-status', [LevelController::class, 'toggleStatus'])->name('level.toggle-status');
    Route::resource('level', LevelController::class)->except(['show']);

    // -- Gedung --
    Route::prefix('gedung')->name('gedung.')->group(function () {
        Route::post('/{id}/toggle-status', [GedungController::class, 'toggleStatus'])->name('toggle-status');
    });
    Route::resource('gedung', GedungController::class);

    // -- Ruangan Kelas --
    Route::prefix('ruangan')->name('ruangan.')->group(function () {
        Route::post('/{id}/toggle-status', [RuanganController::class, 'toggleStatus'])->name('toggle-status');
    });
    Route::resource('ruangan', RuanganController::class)->except(['show']);

    // -- Sekretaris Ruangan (Murid Pembantu Wali Ruangan) --
    Route::prefix('sekretaris-ruangan')->name('sekretaris-ruangan.')->group(function () {
        Route::get('/murid-by-ruangan', [SekretarisRuanganController::class, 'muridByRuangan'])->name('murid-by-ruangan');
        Route::get('/ruangan-by-tahun', [SekretarisRuanganController::class, 'ruanganByTahun'])->name('ruangan-by-tahun');
        Route::post('/{id}/toggle-status', [SekretarisRuanganController::class, 'toggleStatus'])->name('toggle-status');
    });
    Route::resource('sekretaris-ruangan', SekretarisRuanganController::class)->except(['show']);

    // -- Sarana & Prasarana --
    Route::prefix('sarpras')->name('sarpras.')->group(function () {
        Route::post('/{id}/toggle-status', [SarprasController::class, 'toggleStatus'])->name('toggle-status');
        Route::get('/get-ruangan/{gedung_id?}', [SarprasController::class, 'getRuanganByGedung'])->name('get-ruangan');
    });
    Route::resource('sarpras', SarprasController::class);

    // -- Mata Pelajaran --
    Route::prefix('mata-pelajaran')->name('mata-pelajaran.')->group(function () {
        Route::get('/level/{level_id}', [MataPelajaranController::class, 'levelShow'])->name('level');
        Route::get('/level/{level_id}/create', [MataPelajaranController::class, 'create'])->name('level.create');
        Route::get('/level/{level_id}/edit/{mapel_id}', [MataPelajaranController::class, 'edit'])->name('level.edit');
        Route::post('level/{id}/toggle-status', [MataPelajaranController::class, 'toggleStatus'])->name('toggle-status');
        Route::get('/import', [MataPelajaranController::class, 'modalImport'])->name('import');
        Route::get('/template/download', [MataPelajaranController::class, 'template'])->name('template');
        Route::post('/import', [MataPelajaranController::class, 'import'])->name('import.store');
    });
    Route::resource('mata-pelajaran', MataPelajaranController::class)->except(['create', 'show', 'edit']);

    // -- Referensi Pelanggaran --
    Route::prefix('referensi-pelanggaran')->name('referensi-pelanggaran.')->group(function () {
        Route::get('/template/download', [ReferensiPelanggaranController::class, 'template'])->name('template');
        Route::get('/import', [ReferensiPelanggaranController::class, 'modalImport'])->name('import');
        Route::post('/import', [ReferensiPelanggaranController::class, 'import'])->name('import.store');
    });
    Route::resource('referensi-pelanggaran', ReferensiPelanggaranController::class);

    // -- Kampung / Dusun --
    Route::resource('kampung', KampungController::class);

    // -- Pengumuman & Kategori Kegiatan --
    Route::resource('pengumuman', PengumumanController::class);
    Route::resource('kategori-kegiatan', KategoriKegiatanController::class)->except(['index', 'show']);


    // ==========================================
    // 5. AKADEMIK & KESISWAAN
    // ==========================================

    // -- Rombongan Belajar (Rombel) --
    Route::prefix('rombongan-belajar')->name('rombongan-belajar.')->group(function () {
        Route::get('/{id}/anggota', [RombonganBelajarController::class, 'anggota'])->name('anggota');
        Route::post('/{id}/anggota/attach', [RombonganBelajarController::class, 'attachAnggota'])->name('attach-anggota');
        Route::post('/{id}/anggota/detach/{murid_id}', [RombonganBelajarController::class, 'detachAnggota'])->name('detach-anggota');
        Route::get('/{id}/plotting-kenaikan', [RombonganBelajarController::class, 'plottingKenaikan'])->name('plotting-kenaikan');
        Route::post('/{id}/plotting-kenaikan', [RombonganBelajarController::class, 'storePlotting'])->name('store-plotting');
        Route::post('/{id}/pindah-anggota', [RombonganBelajarController::class, 'pindahAnggota'])->name('pindah-anggota');
        Route::get('/{id}/modal-pindah/{murid_id}', [RombonganBelajarController::class, 'modalPindah'])->name('modalPindah');
        Route::get('/{id}/uploadFoto/{murid_id}', [RombonganBelajarController::class, 'modalUpload'])->name('uploadFoto');

        // Print & Export Rombel
        Route::get('/cetak-rincian', [RombonganBelajarController::class, 'cetakRincian'])->name('cetak-rincian');
        Route::get('/{id}/print-anggota', [RombonganBelajarController::class, 'printAnggota'])->name('print-anggota');
        Route::get('/{id}/print-penilaian', [RombonganBelajarController::class, 'printPenilaianUjian'])->name('print-penilaian');
        Route::get('/{id}/export-anggota', [RombonganBelajarController::class, 'exportAnggota'])->name('export-anggota');
    });
    Route::resource('rombongan-belajar', RombonganBelajarController::class)->except(['show', 'create', 'edit', 'update', 'destroy']);

    // -- Jadwal Pelajaran --
    Route::prefix('jadwal-pelajaran')->name('jadwal-pelajaran.')->group(function () {
        Route::get('/ruangan/{ruangan_id}', [JadwalPelajaranController::class, 'ruanganShow'])->name('ruangan');
        Route::post('/ruangan/{id}/mass-store', [JadwalPelajaranController::class, 'massStore'])->name('mass-store');
        Route::get('/induk', [JadwalPelajaranController::class, 'jadwalInduk'])->name('induk');
        Route::patch('/ruangan/{ruangan_id}/toggle-publikasi', [JadwalPelajaranController::class, 'togglePublikasi'])->name('toggle-publikasi');
        Route::get('/cetak-leger', [JadwalPelajaranController::class, 'cetakLeger'])->name('cetak-leger');
    });
    Route::resource('jadwal-pelajaran', JadwalPelajaranController::class)->except(['create', 'edit', 'show']);

    // -- Kalendar Pendidikan --
    Route::prefix('kalendar-pendidikan')->name('kalendar-pendidikan.')->controller(KalendarPendidikanController::class)->group(function () {
        Route::get('/matriks', 'matriksKalender')->name('matriks');
        Route::get('/matriks/set-bulan', 'setBulanMatriks')->name('matriks.set-bulan');
        Route::get('/matriks/create-agenda', 'createAgendaMatriks')->name('matriks.create-agenda');
        Route::post('/storebymatriks', 'storeBulanByMatriks')->name('matriks.store-bulanbymatriks');

        Route::get('/', 'index')->name('index');
        Route::get('/create', 'create')->name('create');
        Route::post('/', 'store')->name('store');
        Route::get('/{id}', 'edit')->name('edit');
        Route::put('/{id}', 'update')->name('update');
        Route::delete('/{id}', 'destroy')->name('destroy');
    });

    // -- Pengaturan Akademik (Semester & Bulan) --
    Route::prefix('pengaturan-akademik')->name('pengaturan-akademik.')->controller(PengaturanAkademikController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::put('/konfig', 'updateKonfig')->name('update-konfig');

        Route::get('/semester/{tahun_id?}', 'createSemester')->name('create-semester');
        Route::post('/semester', 'storeSemester')->name('store-semester');
        Route::get('/semester/{id}/edit', 'editSemester')->name('edit-semester');
        Route::put('/semester/{id}/update', 'updateSemester')->name('update-semester');
        Route::post('/semester/{id}/aktif', 'activateSemester')->name('activate-semester');
        Route::delete('/semester/{id}/destroy', 'destroySemester')->name('destroy-semester');

        Route::get('/bulan/{tahun_id}', 'createBulan')->name('create-bulan');
        Route::post('/bulan', 'storeBulan')->name('store-bulan');
        Route::get('/bulan/{id}/edit', 'editBulan')->name('edit-bulan');
        Route::put('/bulan/{id}/update', 'updateBulan')->name('update-bulan');
        Route::post('/bulan/{id}/aktif', 'activateBulan')->name('activate-bulan');
        Route::delete('/bulan/{id}/destroy', 'destroyBulan')->name('destroy-bulan');
    });

    // -- Presensi Murid --
    Route::prefix('presensi-murid')->name('presensi-murid.')->group(function () {
        Route::get('/', [PresensiMuridController::class, 'index'])->name('index');
        Route::get('/progres', [PresensiMuridController::class, 'progresHarian'])->name('progres');
        Route::get('/modal-input', [PresensiMuridController::class, 'modalInput'])->name('modalInput');
        Route::post('/store', [PresensiMuridController::class, 'storeHarian'])->name('storeHarian');
        Route::get('/bulanan', [PresensiMuridController::class, 'bulanan'])->name('bulanan');
        Route::post('/bulanan/store', [PresensiMuridController::class, 'storeBulanan'])->name('store');
        Route::get('/rekap', [PresensiMuridController::class, 'rekap'])->name('rekap');
        Route::get('/cetak-rekap', [PresensiMuridController::class, 'cetakRekap'])->name('cetak-rekap');
    });

    // -- Presensi Ustadz --
    Route::prefix('presensi-ustadz')->name('presensi-ustadz.')->group(function () {
        Route::get('/', [PresensiUstadzController::class, 'index'])->name('index');
        Route::get('/progres', [PresensiUstadzController::class, 'progresHarian'])->name('progres');
        Route::get('/modal-input', [PresensiUstadzController::class, 'modalInput'])->name('modalInput');
        Route::post('/harian/store', [PresensiUstadzController::class, 'storeHarian'])->name('storeHarian');
        Route::delete('/harian/{id}/destroy', [PresensiUstadzController::class, 'destroyHarian'])->name('destroyHarian');
        Route::get('/bulanan', [PresensiUstadzController::class, 'bulanan'])->name('bulanan');
        Route::post('/bulanan/store', [PresensiUstadzController::class, 'storeBulanan'])->name('storeBulanan');
        Route::get('/rekap-semua', [PresensiUstadzController::class, 'rekapSemua'])->name('rekapSemua');
        Route::get('/cetak-rekap', [PresensiUstadzController::class, 'cetakRekap'])->name('cetak-rekap');
        Route::get('/rekap-semua/export', [PresensiUstadzController::class, 'exportExcel'])->name('exportExcel');
    });

    // -- Catatan Pelanggaran Murid --
    Route::prefix('pelanggaran-murid')->name('pelanggaran-murid.')->group(function () {
        Route::get('/', [PelanggaranMuridController::class, 'index'])->name('index');
        Route::get('/riwayat-harian', [PelanggaranMuridController::class, 'riwayatHarian'])->name('riwayatHarian');
        Route::get('/riwayat-harian/export', [PelanggaranMuridController::class, 'exportRiwayatHarian'])->name('exportRiwayatHarian');
        Route::post('/harian/store', [PelanggaranMuridController::class, 'storeHarian'])->name('storeHarian');
        Route::delete('/harian/{id}/destroy', [PelanggaranMuridController::class, 'destroyHarian'])->name('destroyHarian');
        Route::get('/massal', [PelanggaranMuridController::class, 'massal'])->name('massal');
        Route::post('/massal/store', [PelanggaranMuridController::class, 'storeMassal'])->name('storeMassal');
        Route::get('/admin-mode', [PelanggaranMuridController::class, 'adminMode'])->name('adminMode');
        Route::post('/admin-mode/sync', [PelanggaranMuridController::class, 'syncAdminMode'])->name('syncAdminMode');
        Route::get('/rekap', [PelanggaranMuridController::class, 'rekap'])->name('rekap');
        Route::get('/rekap/export', [PelanggaranMuridController::class, 'exportExcel'])->name('exportExcel');
    });

    // -- Catatan & Keluhan Ustadz (Read-Only Admin) --
    Route::prefix('catatan-ustadz')->name('catatan-ustadz.')->group(function () {
        Route::get('/', [CatatanUstadzController::class, 'index'])->name('index');
        Route::get('/{id}', [CatatanUstadzController::class, 'show'])->name('show');
    });

    // -- SPMB Admin Panel --
    Route::prefix('spmb-admin')->name('spmb-admin.')->controller(SpmbAdminController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('/laporan-pembayaran', 'laporanPembayaran')->name('laporan-pembayaran');
        Route::get('/laporan-pembayaran/cetak', 'cetakLaporanPembayaran')->name('laporan-pembayaran.cetak');
        Route::get('/laporan-pembayaran/export-excel', 'exportLaporanPembayaranExcel')->name('laporan-pembayaran.export-excel');
        Route::get('/export-excel', 'exportExcel')->name('export-excel');
        Route::get('/scan/{nomor}', 'scan')->name('scan');
        Route::get('/{id}/detail-json', 'getDetailJson')->name('detail-json');
        Route::post('/{id}/verifikasi', 'verifikasi')->name('verifikasi');
        Route::post('/{id}/update-pembayaran', 'updatePembayaran')->name('update-pembayaran');
        Route::post('/{id}/tolak', 'tolak')->name('tolak');
        Route::get('/{id}/cetak-diterima', 'cetakBuktiPenerimaan')->name('cetak-diterima');
    });


    // ==========================================
    // 6. UJIAN, EVALUASI & RAPOR
    // ==========================================

    // -- Master Ujian --
    Route::post('/ujian/{id}/toggle-status', [UjianController::class, 'toggleStatus'])->name('ujian.toggle-status');
    Route::resource('ujian', UjianController::class)->names('ujian');

    // -- Jadwal Ujian --
    Route::prefix('jadwal-ujian')->name('jadwal-ujian.')->group(function () {
        Route::get('/cetak-leger', [JadwalUjianController::class, 'cetakLeger'])->name('cetak-leger');
        Route::get('/create', [JadwalUjianController::class, 'create'])->name('create');
        Route::post('/store', [JadwalUjianController::class, 'store'])->name('store');
    });
    Route::resource('jadwal-ujian', JadwalUjianController::class)->names('jadwal-ujian')->except(['create', 'store']);

    // -- Persyaratan Ujian --
    Route::prefix('persyaratan-ujian')->name('persyaratan-ujian.')->group(function () {
        Route::get('/', [PersyaratanUjianController::class, 'index'])->name('index');
        Route::get('/belum-terpenuhi', [PersyaratanUjianController::class, 'belumTerpenuhi'])->name('belum-terpenuhi');
        Route::post('/dispensasi', [PersyaratanUjianController::class, 'beriDispensasi'])->name('dispensasi');
        Route::post('/dispensasi-masal', [PersyaratanUjianController::class, 'beriDispensasiMasal'])->name('dispensasi-masal');
        Route::post('/tandai-tidak-ikut', [PersyaratanUjianController::class, 'tandaiTidakIkut'])->name('tandai-tidak-ikut');
        Route::post('/batalkan-tidak-ikut', [PersyaratanUjianController::class, 'batalkanTidakIkut'])->name('batalkan-tidak-ikut');
    });

    // -- Presensi Ujian --
    Route::prefix('presensi-ujian')->name('presensi-ujian.')->group(function () {
        Route::get('/', [PresensiUjianController::class, 'index'])->name('index');
        Route::get('/input', [PresensiUjianController::class, 'inputPresensi'])->name('input');
        Route::post('/store', [PresensiUjianController::class, 'store'])->name('store');
        Route::get('/rekap', [PresensiUjianController::class, 'rekap'])->name('rekap');
        Route::get('/cetak-menu', [PresensiUjianController::class, 'cetakMenu'])->name('cetak-menu');
        Route::get('/cetak-dhpu', [PresensiUjianController::class, 'cetakDhpu'])->name('cetak-dhpu');
        Route::get('/cetak-berita-acara', [PresensiUjianController::class, 'cetakBeritaAcara'])->name('cetak-berita-acara');
        Route::get('/cetak-rekap', [PresensiUjianController::class, 'cetakRekap'])->name('cetak-rekap');
    });

    // -- Nilai Ujian & Leger --
    Route::prefix('nilai-ujian')->name('nilai-ujian.')->group(function () {
        Route::get('/', [NilaiUjianController::class, 'index'])->name('index');
        Route::get('/cetak-progres', [NilaiUjianController::class, 'cetakProgres'])->name('cetak-progres');
        Route::get('/input-nilai', [NilaiUjianController::class, 'inputNilai'])->name('input-nilai');
        Route::post('/store', [NilaiUjianController::class, 'simpanNilai'])->name('store');
        Route::get('/input-leger', [NilaiUjianController::class, 'inputLeger'])->name('input-leger');
        Route::post('/input-leger/store', [NilaiUjianController::class, 'storeLeger'])->name('input-leger.store');
        Route::get('/laporan-leger', [NilaiUjianController::class, 'laporanLeger'])->name('laporan-leger');
        Route::get('/rekap-mapel', [NilaiUjianController::class, 'rekapMapel'])->name('rekap-mapel');
        Route::get('/rekap-mapel/cetak', [NilaiUjianController::class, 'cetakRekapMapel'])->name('rekap-mapel.cetak');
    });

    // -- Bintang Pelajar (Per Agenda Ujian) --
    Route::prefix('bintang-pelajar')->name('bintang-pelajar.')->group(function () {
        Route::get('/', [BintangPelajarController::class, 'bintangPelajar'])->name('index');
        Route::get('/cetak', [BintangPelajarController::class, 'cetak'])->name('cetak');
    });

    // -- Bintang Madrasah (Best of The Best Tahunan) --
    Route::prefix('bintang-madrasah')->name('bintang-madrasah.')->group(function () {
        Route::get('/', [BintangMadrasahController::class, 'index'])->name('index');
    });

    // -- Kenaikan Kelas --
    Route::prefix('kenaikan-kelas')->name('kenaikan-kelas.')->group(function () {
        Route::get('/', [RiwayatKenaikanController::class, 'index'])->name('index');
        Route::post('/simpan', [RiwayatKenaikanController::class, 'simpan'])->name('simpan');
        Route::get('/cetak-sk/{tahun_id}/{ruangan_id}/{murid_id}', [RiwayatKenaikanController::class, 'cetak_sk'])->name('cetak_sk');
        Route::get('/cetak-sk/{tahun_id}/{ruangan_id}/{murid_id}/pdf', [RiwayatKenaikanController::class, 'downloadSKPdf'])->name('cetak_sk_pdf');
        Route::get('/cetak-ijazah/{tahun_id}/{ruangan_id}/{murid_id}', [RiwayatKenaikanController::class, 'cetak_ijazah'])->name('cetak_ijazah');
    });

    // -- Cetak Rapor --
    Route::prefix('rapor')->name('rapor.')->group(function () {
        Route::get('/', [RaporController::class, 'index'])->name('index');
        Route::get('/cetak/{ujian_id}/{murid_id}', [RaporController::class, 'cetakRapor'])->name('cetak');
        Route::post('/{murid_id}/ujian/{ujian_id}/arsipkan', [RaporController::class, 'arsipkanRapor'])->name('arsipkan');
        Route::post('/arsipkan-bulk', [RaporController::class, 'arsipkanBulk'])->name('arsipkan_bulk');
    });

    // -- Pembayaran Ujian --
    Route::prefix('pembayaran-ujian')->name('pembayaran-ujian.')->controller(PembayaranUjianController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('/dashboard', 'dashboard')->name('dashboard');
        Route::get('/dashboard/cetak', 'cetakDashboard')->name('dashboard.cetak');
        Route::post('/proses', 'proses')->name('proses');
        Route::post('/batal/{id}', 'batalTransaksi')->name('batal');
        Route::get('/cetak-rekap-spp/{murid_id}/{tahun_id}', 'cetakRekapSpp')->name('cetak-rekap-spp');
        Route::get('/cetak/{id}', 'cetakKwitansi')->name('cetak');
        Route::get('/laporan', 'laporan')->name('laporan');
    });

    // -- Kepanitiaan IMNI (Modular Routes) --
    
    // 1. Dashboard Terpadu Kepanitiaan IMNI
    Route::prefix('dashboard-imni')->name('dashboard-imni.')->group(function () {
        Route::get('/', [ImniDashboardController::class, 'index'])->name('index');
        Route::get('/dashboard', [ImniDashboardController::class, 'index'])->name('dashboard');
    });

    // 1.1 Master Agenda Ujian IMNI
    Route::resource('master-imni', MasterImniController::class)->names('master-imni');

    // 2. Susunan SK Kepanitiaan IMNI
    Route::prefix('panitia-imni')->name('panitia-imni.')->group(function () {
        Route::get('/', [PanitiaImniController::class, 'index'])->name('index');
        Route::get('/create', [PanitiaImniController::class, 'create'])->name('create');
        Route::post('/store', [PanitiaImniController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [PanitiaImniController::class, 'edit'])->name('edit');
        Route::put('/{id}', [PanitiaImniController::class, 'update'])->name('update');
        Route::delete('/{id}', [PanitiaImniController::class, 'destroy'])->name('destroy');
        Route::post('/{id}/toggle-status', [PanitiaImniController::class, 'toggleStatus'])->name('toggle-status');
    });

    // 3. Peserta IMNI
    Route::prefix('peserta-imni')->name('peserta-imni.')->group(function () {
        Route::get('/', [PesertaImniController::class, 'index'])->name('index');
        Route::get('/modal-tarik', [PesertaImniController::class, 'modalTarik'])->name('modal-tarik');
        Route::get('/modal-auto-plotting', [PesertaImniController::class, 'modalAutoPlotting'])->name('modal-auto-plotting');
        Route::get('/kandidat', [PesertaImniController::class, 'getKandidat'])->name('kandidat');
        Route::post('/tarik', [PesertaImniController::class, 'tarikPeserta'])->name('tarik');
        Route::get('/{id}/edit', [PesertaImniController::class, 'edit'])->name('edit');
        Route::put('/{id}', [PesertaImniController::class, 'update'])->name('update');
        Route::post('/auto-plotting', [PesertaImniController::class, 'autoPlottingRuangan'])->name('auto-plotting');
        Route::post('/bulk-plotting', [PesertaImniController::class, 'bulkUpdatePlotting'])->name('bulk-plotting');
        Route::post('/regenerate-nomor', [PesertaImniController::class, 'regenerateNomorPeserta'])->name('regenerate-nomor');
        Route::post('/{id}/toggle-kelayakan', [PesertaImniController::class, 'toggleKelayakan'])->name('toggle-kelayakan');
        Route::get('/{id}/modal-dispensasi', [PesertaImniController::class, 'modalDispensasi'])->name('modal-dispensasi');
        Route::post('/{id}/dispensasi', [PesertaImniController::class, 'beriDispensasi'])->name('beri-dispensasi');
        Route::post('/{id}/cabut-dispensasi', [PesertaImniController::class, 'cabutDispensasi'])->name('cabut-dispensasi');
        Route::delete('/{id}', [PesertaImniController::class, 'destroy'])->name('destroy');
        Route::post('/destroy-bulk', [PesertaImniController::class, 'destroyBulk'])->name('destroy-bulk');
        
        // Format Cetak Peserta
        Route::get('/cetak-kartu', [PesertaImniController::class, 'cetakKartu'])->name('cetak-kartu');
        Route::get('/cetak-daftar', [PesertaImniController::class, 'cetakDaftar'])->name('cetak-daftar');
        Route::get('/cetak-denah', [PesertaImniController::class, 'cetakDenah'])->name('cetak-denah');
        Route::get('/cetak-label-meja', [PesertaImniController::class, 'cetakLabelMeja'])->name('cetak-label-meja');
        Route::get('/cetak-label-alas', [PesertaImniController::class, 'cetakLabelAlas'])->name('cetak-label-alas');
    });

    // 3.1 Jadwal Ujian IMNI
    Route::prefix('jadwal-imni')->name('jadwal-imni.')->group(function () {
        Route::get('/', [JadwalImniController::class, 'index'])->name('index');
        Route::get('/modal-agenda', [JadwalImniController::class, 'modalAgenda'])->name('modal-agenda');
        Route::post('/update-agenda', [JadwalImniController::class, 'updateAgenda'])->name('update-agenda');
        Route::get('/create', [JadwalImniController::class, 'create'])->name('create');
        Route::post('/store', [JadwalImniController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [JadwalImniController::class, 'edit'])->name('edit');
        Route::put('/{id}', [JadwalImniController::class, 'update'])->name('update');
        Route::delete('/{id}', [JadwalImniController::class, 'destroy'])->name('destroy');
        Route::get('/cetak', [JadwalImniController::class, 'cetak'])->name('cetak');
    });

    // 4. Pengaturan & Plotting Ruangan IMNI (Per Hari / Default)
    Route::prefix('ruangan-imni')->name('ruangan-imni.')->group(function () {
        Route::get('/', [RuanganImniController::class, 'index'])->name('index');
        
        // Master Ruangan IMNI Management (R1, R2, dst)
        Route::get('/modal-kelola-ruangan', [RuanganImniController::class, 'modalKelolaRuangan'])->name('modal-kelola-ruangan');
        Route::get('/modal-tambah-ruangan', [RuanganImniController::class, 'modalTambahRuangan'])->name('modal-tambah-ruangan');
        Route::get('/{id}/modal-edit-ruangan', [RuanganImniController::class, 'modalEditRuangan'])->name('modal-edit-ruangan');
        Route::post('/store-ruangan', [RuanganImniController::class, 'storeRuangan'])->name('store-ruangan');
        Route::post('/generate-ruangan', [RuanganImniController::class, 'generateRuangan'])->name('generate-ruangan');
        Route::put('/{id}/update-ruangan', [RuanganImniController::class, 'updateRuangan'])->name('update-ruangan');
        Route::delete('/{id}/destroy-ruangan', [RuanganImniController::class, 'destroyRuangan'])->name('destroy-ruangan');
        Route::post('/reset-ruangan', [RuanganImniController::class, 'resetRuangan'])->name('reset-ruangan');

        // Auto-Plotting & Pindah Ruangan
        Route::get('/modal-auto-plotting', [RuanganImniController::class, 'modalAutoPlotting'])->name('modal-auto-plotting');
        Route::post('/auto-plotting', [RuanganImniController::class, 'autoPlotting'])->name('auto-plotting');
        Route::get('/{id}/modal-pindah', [RuanganImniController::class, 'modalPindah'])->name('modal-pindah');
        Route::put('/{id}/pindah-ruangan', [RuanganImniController::class, 'updatePindahRuangan'])->name('pindah-ruangan');
        Route::post('/bulk-pindah', [RuanganImniController::class, 'bulkPindah'])->name('bulk-pindah');
        
        // Format Cetak Ruangan
        Route::get('/cetak-denah', [RuanganImniController::class, 'cetakDenah'])->name('cetak-denah');
        Route::get('/cetak-label-meja', [RuanganImniController::class, 'cetakLabelMeja'])->name('cetak-label-meja');
    });

    // 5. Plotting Peserta & Pengawas IMNI
    Route::prefix('plotting-imni')->name('plotting-imni.')->group(function () {
        Route::get('/', [PlottingImniController::class, 'index'])->name('index');
        Route::get('/harian/{tanggal}', [PlottingImniController::class, 'harian'])->name('harian');
        Route::post('/random', [PlottingImniController::class, 'random'])->name('random');
        Route::post('/simpan-pengawas', [PlottingImniController::class, 'simpanPengawas'])->name('simpan-pengawas');
        Route::post('/pindah-ruangan', [PlottingImniController::class, 'pindahRuangan'])->name('pindah-ruangan');
        Route::get('/cetak-mading/{tanggal}', [PlottingImniController::class, 'cetakMading'])->name('cetak-mading');
    });

    // 5. Pembayaran IMNI
    Route::prefix('pembayaran-imni')->name('pembayaran-imni.')->group(function () {
        Route::get('/', [PembayaranImniController::class, 'index'])->name('index');
        Route::get('/modal-tarif-massal', [PembayaranImniController::class, 'modalTarifMassal'])->name('modal-tarif-massal');
        Route::get('/modal-bayar/{pesertaId}', [PembayaranImniController::class, 'modalBayar'])->name('modal-bayar');
        Route::get('/modal-edit-tagihan/{pesertaId}', [PembayaranImniController::class, 'modalEditTagihan'])->name('modal-edit-tagihan');
        Route::post('/terapkan-pengaturan', [PembayaranImniController::class, 'terapkanDariPengaturanTagihan'])->name('terapkan-pengaturan');
        Route::post('/tarif-massal', [PembayaranImniController::class, 'setTarifMassal'])->name('tarif-massal');
        Route::post('/tarif-individual/{pesertaId}', [PembayaranImniController::class, 'setTarifIndividual'])->name('tarif-individual');
        Route::post('/bayar', [PembayaranImniController::class, 'bayar'])->name('bayar');
        Route::post('/batal/{id}', [PembayaranImniController::class, 'batal'])->name('batal');
        Route::get('/cetak-kwitansi/{id}', [PembayaranImniController::class, 'cetakKwitansi'])->name('cetak-kwitansi');
        Route::get('/cetak-rekap', [PembayaranImniController::class, 'cetakRekap'])->name('cetak-rekap');
    });

    // 5. Pengeluaran IMNI
    Route::prefix('pengeluaran-imni')->name('pengeluaran-imni.')->group(function () {
        Route::get('/', [PengeluaranImniController::class, 'index'])->name('index');
        Route::get('/create', [PengeluaranImniController::class, 'create'])->name('create');
        Route::post('/store', [PengeluaranImniController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [PengeluaranImniController::class, 'edit'])->name('edit');
        Route::put('/{id}', [PengeluaranImniController::class, 'update'])->name('update');
        Route::delete('/{id}', [PengeluaranImniController::class, 'destroy'])->name('destroy');
        Route::get('/cetak-lpj', [PengeluaranImniController::class, 'cetakLpj'])->name('cetak-lpj');
    });

    // 6. Presensi IMNI
    Route::prefix('presensi-imni')->name('presensi-imni.')->group(function () {
        Route::get('/', [PresensiImniController::class, 'index'])->name('index');
        Route::post('/store', [PresensiImniController::class, 'store'])->name('store');
    });

    // 7. Input Nilai Mapel IMNI
    Route::prefix('nilai-imni')->name('nilai-imni.')->group(function () {
        Route::get('/', [NilaiImniController::class, 'index'])->name('index');
        Route::post('/store', [NilaiImniController::class, 'store'])->name('store');
        Route::get('/cetak-leger', [NilaiImniController::class, 'cetakLeger'])->name('cetak-leger');
    });

    // 8. Putusan Kelulusan IMNI
    Route::prefix('putusan-imni')->name('putusan-imni.')->group(function () {
        Route::get('/', [KelulusanImniController::class, 'index'])->name('index');
        Route::post('/simpan', [KelulusanImniController::class, 'simpan'])->name('simpan');
        Route::get('/cetak-sk/{tahun_id}/{ruangan_id}/{murid_id}', [KelulusanImniController::class, 'cetak_sk'])->name('cetak-sk');
        Route::get('/cetak-ijazah/{tahun_id}/{ruangan_id}/{murid_id}', [KelulusanImniController::class, 'cetak_ijazah'])->name('cetak-ijazah');
        Route::get('/cetak-sk-panitia', [KelulusanImniController::class, 'cetakSkPanitia'])->name('cetak-sk-panitia');
        Route::get('/cetak-sk-yudisium', [KelulusanImniController::class, 'cetakSkYudisium'])->name('cetak-sk-yudisium');
        Route::get('/cetak-transkrip/{pesertaId?}', [KelulusanImniController::class, 'cetakTranskrip'])->name('cetak-transkrip');
        Route::get('/cetak-leger', [KelulusanImniController::class, 'cetakLeger'])->name('cetak-leger');
    });

    // -- Ujian Al-Qur'an (Syarat Kelulusan Ibtidaiyah) --
    // 1. Master Agenda Ujian
    Route::prefix('ujian-alquran')->name('ujian-alquran.')->group(function () {
        Route::get('/', [PengaturanUjianAlquranController::class, 'index'])->name('index');
        Route::get('/create', [PengaturanUjianAlquranController::class, 'create'])->name('create');
        Route::post('/store', [PengaturanUjianAlquranController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [PengaturanUjianAlquranController::class, 'edit'])->name('edit');
        Route::put('/{id}', [PengaturanUjianAlquranController::class, 'update'])->name('update');
        Route::delete('/{id}', [PengaturanUjianAlquranController::class, 'destroy'])->name('destroy');
    });

    // 2. Peserta Ujian Murid
    Route::prefix('peserta-ujian-alquran')->name('peserta-ujian-alquran.')->group(function () {
        Route::get('/', [PesertaUjianController::class, 'index'])->name('index');
        Route::get('/kandidat', [PesertaUjianController::class, 'getKandidatPeserta'])->name('kandidat');
        Route::post('/simpan', [PesertaUjianController::class, 'storePeserta'])->name('store');
        Route::post('/tarik', [PesertaUjianController::class, 'tarikPeserta'])->name('tarik');
        Route::delete('/{pesertaId}', [PesertaUjianController::class, 'destroy'])->name('destroy');
    });

    // 3. Input Nilai Ujian (Admin Entry)
    Route::prefix('penilaian-ujian-alquran')->name('penilaian-ujian-alquran.')->group(function () {
        Route::get('/', [PenilaianAlquranController::class, 'index'])->name('index');
        Route::post('/simpan', [PenilaianAlquranController::class, 'simpanNilai'])->name('store');
        Route::get('/cetak-format', [PenilaianAlquranController::class, 'cetakFormatPenilaian'])->name('cetak-format');
    });

    // 4. Dewan Juri
    Route::prefix('juri-ujian-alquran')->name('juri-ujian-alquran.')->group(function () {
        Route::get('/', [JuriAlquranController::class, 'index'])->name('index');
        Route::get('/create', [JuriAlquranController::class, 'create'])->name('create');
        Route::post('/simpan', [JuriAlquranController::class, 'simpanJuri'])->name('store');
        Route::get('/{juriId}/edit', [JuriAlquranController::class, 'edit'])->name('edit');
        Route::put('/{juriId}', [JuriAlquranController::class, 'updateJuri'])->name('update');
        Route::post('/{juriId}/set-penanggung-jawab', [JuriAlquranController::class, 'setPenanggungJawab'])->name('set-pj');
        Route::delete('/{juriId}', [JuriAlquranController::class, 'hapusJuri'])->name('destroy');
    });

    // 5. Rekapitulasi & Dokumen Output
    Route::prefix('rekap-ujian-alquran')->name('rekap-ujian-alquran.')->group(function () {
        Route::get('/', [RekapUjianAlquranController::class, 'index'])->name('index');
        Route::post('/{pesertaId}/sahkan', [RekapUjianAlquranController::class, 'sahkan'])->name('sahkan');
        Route::post('/sahkan-bulk', [RekapUjianAlquranController::class, 'sahkanBulk'])->name('sahkan-bulk');
        Route::get('/cetak-ijazah/{pesertaId}', [RekapUjianAlquranController::class, 'cetakIjazah'])->name('cetak-ijazah');
        Route::get('/cetak-sk/{pesertaId}', [RekapUjianAlquranController::class, 'cetakSk'])->name('cetak-sk');
        Route::get('/cetak-rekap', [RekapUjianAlquranController::class, 'cetakRekap'])->name('cetak-rekap');
    });

    // ==========================================
    // 5.2 KEPANITIAAN IKHTIBAR (MODULAR ROUTES)
    // ==========================================

    // 1. Dashboard Terpadu Kepanitiaan Ikhtibar
    Route::prefix('dashboard-ikhtibar')->name('dashboard-ikhtibar.')->group(function () {
        Route::get('/', [DashboardIkhtibarController::class, 'index'])->name('index');
    });

    // 2. Master Kegiatan & Divisi Ikhtibar
    Route::prefix('master-ikhtibar')->name('master-ikhtibar.')->group(function () {
        Route::get('/', [MasterIkhtibarController::class, 'index'])->name('index');
        Route::put('/identitas/{id}', [MasterIkhtibarController::class, 'updateIdentitas'])->name('update-identitas');
        Route::get('/divisi/create/{kegiatanId}', [MasterIkhtibarController::class, 'createDivisi'])->name('create-divisi');
        Route::post('/divisi/store/{kegiatanId}', [MasterIkhtibarController::class, 'storeDivisi'])->name('store-divisi');
        Route::get('/divisi/{id}/edit', [MasterIkhtibarController::class, 'editDivisi'])->name('edit-divisi');
        Route::put('/divisi/{id}', [MasterIkhtibarController::class, 'updateDivisi'])->name('update-divisi');
        Route::delete('/divisi/{id}', [MasterIkhtibarController::class, 'destroyDivisi'])->name('destroy-divisi');
        Route::post('/divisi/generate-standar/{kegiatanId}', [MasterIkhtibarController::class, 'generateDivisiStandar'])->name('generate-divisi-standar');
        Route::post('/divisi/{id}/toggle-status', [MasterIkhtibarController::class, 'toggleStatusDivisi'])->name('toggle-status-divisi');
    });

    // 3. Susunan SK Kepanitiaan Ikhtibar (Ustadz & Eksternal)
    Route::prefix('panitia-ikhtibar')->name('panitia-ikhtibar.')->group(function () {
        Route::get('/', [PanitiaIkhtibarController::class, 'index'])->name('index');
        Route::get('/create/{kegiatanId}', [PanitiaIkhtibarController::class, 'create'])->name('create');
        Route::post('/store/{kegiatanId}', [PanitiaIkhtibarController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [PanitiaIkhtibarController::class, 'edit'])->name('edit');
        Route::put('/{id}', [PanitiaIkhtibarController::class, 'update'])->name('update');
        Route::delete('/{id}', [PanitiaIkhtibarController::class, 'destroy'])->name('destroy');
        Route::post('/{id}/toggle-status', [PanitiaIkhtibarController::class, 'toggleStatus'])->name('toggle-status');
        Route::get('/cetak-sk/{kegiatanId}', [PanitiaIkhtibarController::class, 'cetakSk'])->name('cetak-sk');
        Route::get('/cetak-id-card/{kegiatanId}', [PanitiaIkhtibarController::class, 'cetakIdCard'])->name('cetak-id-card');
    });

    // 4. Tagihan Ikhtibar Wali Murid / Per KK (Selaras Modul Tagihan-Wali)
    Route::prefix('tagihan-ikhtibar')->name('tagihan-ikhtibar.')->controller(TagihanIkhtibarController::class)->group(function () {
        Route::get('/', 'index')->name('index');

        // 1. Submenu: Terbitkan Tagihan Ikhtibar
        Route::get('/terbitkan', 'terbitkanIndex')->name('terbitkan-index');
        Route::post('/terbitkan', 'terbitkan')->name('terbitkan');
        Route::post('/hapus-massal', 'hapusMassal')->name('hapus-massal');
        Route::post('/hapus-semua', 'hapusSemua')->name('hapus-semua');
        Route::delete('/destroy/{id}', 'destroy')->name('destroy');

        // 2. Submenu: Kasir Pembayaran Ikhtibar
        Route::get('/kasir', 'kasir')->name('kasir');
        Route::get('/kasir/leger', 'kasirLeger')->name('kasir-leger');
        Route::post('/kasir/leger-proses', 'prosesLeger')->name('kasir-leger.proses');
        Route::post('/bayar', 'bayar')->name('bayar');
        Route::post('/batal/{id}', 'batalBayar')->name('batal');
        Route::get('/cetak-kwitansi/{id}', 'cetakKwitansi')->name('cetak-kwitansi');
        Route::get('/cetak-kwitansi-cicilan/{pembayaran_ikhtibar_id}', 'cetakKwitansiCicilan')->name('cetak-kwitansi-cicilan');
        Route::post('/pembayaran/{id}/toggle-verifikasi', 'toggleVerifikasiTabungan')->name('toggle-verifikasi-tabungan');

        // 3. Submenu: Laporan & Rekapitulasi Tagihan Ikhtibar
        Route::get('/laporan', 'laporan')->name('laporan');
        Route::get('/cetak-rekap', 'cetakRekap')->name('cetak-rekap');
        Route::get('/cetak-leger', 'cetakLeger')->name('cetak-leger');

        // 4. Cetak Kartu Tagihan Ikhtibar KK
        Route::get('/cetak-kartu/{wali_id}/{tahun_id?}', 'cetakKartu')->name('cetak-kartu');
        Route::get('/cetak-kartu-massal', 'cetakKartuMassal')->name('cetak-kartu-massal');

        // 5. Detail Tagihan AJAX Modal
        Route::get('/detail/{id}', 'detail')->name('detail');

        // Legacy compatibility routes
        Route::post('/terbitkan-massal/{kegiatanId}', 'terbitkanMassalLegacy')->name('terbitkan-massal');
        Route::get('/modal-bayar/{tagihanId}', 'modalBayar')->name('modal-bayar');
        Route::post('/proses-bayar/{tagihanId}', 'prosesBayar')->name('proses-bayar');
        Route::post('/batal-bayar/{tagihanId}', 'batalBayar')->name('batal-bayar');
    });

    // 5. Pagu Anggaran, Distribusi & Penarikan Sisa Pagu Divisi
    Route::prefix('pagu-divisi-ikhtibar')->name('pagu-divisi-ikhtibar.')->group(function () {
        Route::get('/', [PaguDivisiIkhtibarController::class, 'index'])->name('index');
        Route::get('/modal-update-pagu/{divisiId}', [PaguDivisiIkhtibarController::class, 'modalUpdatePagu'])->name('modal-update-pagu');
        Route::put('/simpan-update-pagu/{divisiId}', [PaguDivisiIkhtibarController::class, 'simpanUpdatePagu'])->name('simpan-update-pagu');
        Route::get('/modal-salur-dana/{divisiId}', [PaguDivisiIkhtibarController::class, 'modalSalurDana'])->name('modal-salur-dana');
        Route::post('/simpan-salur-dana/{divisiId}', [PaguDivisiIkhtibarController::class, 'simpanSalurDana'])->name('simpan-salur-dana');
        Route::get('/modal-tarik-sisa/{divisiId}', [PaguDivisiIkhtibarController::class, 'modalTarikSisa'])->name('modal-tarik-sisa');
        Route::post('/simpan-tarik-sisa/{divisiId}', [PaguDivisiIkhtibarController::class, 'simpanTarikSisa'])->name('simpan-tarik-sisa');
        Route::get('/modal-edit-transaksi/{id}', [PaguDivisiIkhtibarController::class, 'modalEditTransaksi'])->name('modal-edit-transaksi');
        Route::put('/transaksi/{id}', [PaguDivisiIkhtibarController::class, 'updateTransaksi'])->name('update-transaksi');
        Route::delete('/transaksi/{id}', [PaguDivisiIkhtibarController::class, 'destroyTransaksi'])->name('destroy-transaksi');
        Route::get('/cetak-bukti-salur/{id}', [PaguDivisiIkhtibarController::class, 'cetakBuktiPenyaluran'])->name('cetak-bukti-salur');
        Route::get('/cetak-bukti-tarik/{id}', [PaguDivisiIkhtibarController::class, 'cetakBuktiPenarikan'])->name('cetak-bukti-tarik');
    });

    // 6. SPJ, Pengeluaran & LPJ Terpadu Ikhtibar
    Route::prefix('spj-ikhtibar')->name('spj-ikhtibar.')->group(function () {
        Route::get('/', [SpjIkhtibarController::class, 'index'])->name('index');
        Route::get('/create/{kegiatanId}', [SpjIkhtibarController::class, 'create'])->name('create');
        Route::post('/store/{kegiatanId}', [SpjIkhtibarController::class, 'store'])->name('store');
        Route::get('/{id}/edit', [SpjIkhtibarController::class, 'edit'])->name('edit');
        Route::put('/{id}', [SpjIkhtibarController::class, 'update'])->name('update');
        Route::put('/{id}/verifikasi', [SpjIkhtibarController::class, 'verifikasi'])->name('verifikasi');
        Route::delete('/{id}', [SpjIkhtibarController::class, 'destroy'])->name('destroy');
        Route::get('/cetak-lpj/{kegiatanId}', [SpjIkhtibarController::class, 'cetakLpj'])->name('cetak-lpj');
    });

    // 7. Catatan Evaluasi Jalannya Ikhtibar (Pra, Saat & Pasca Acara)
    Route::prefix('evaluasi-ikhtibar')->name('evaluasi-ikhtibar.')->group(function () {
        Route::get('/', [EvaluasiIkhtibarController::class, 'index'])->name('index');
        Route::post('/store', [EvaluasiIkhtibarController::class, 'store'])->name('store');
        Route::get('/cetak', [EvaluasiIkhtibarController::class, 'cetak'])->name('cetak');
        Route::get('/{id}', [EvaluasiIkhtibarController::class, 'show'])->name('show');
        Route::put('/{id}', [EvaluasiIkhtibarController::class, 'update'])->name('update');
        Route::delete('/{id}', [EvaluasiIkhtibarController::class, 'destroy'])->name('destroy');
    });



    // ==========================================
    // 7. KESEKRETARIATAN & ARSIP
    // ==========================================

    // -- Kepengurusan Madrasah --
    Route::resource('jabatan-pengurus', JabatanPengurusController::class)->names('jabatan-pengurus');
    Route::resource('periode-pengurus', PeriodeKepengurusanController::class)->names('periode-pengurus');
    Route::controller(AnggotaController::class)->prefix('anggota')->name('anggota.')->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('/create', 'create')->name('create');
        Route::post('/', 'store')->name('store');
        Route::get('/{anggota}/edit', 'edit')->name('edit');
        Route::put('/{anggota}', 'update')->name('update');
        Route::delete('/{anggota}', 'destroy')->name('destroy');
    });
    Route::resource('pengurus', PengurusController::class)->names('pengurus');

    // -- Arsip Dokumen --
    Route::get('/arsip-rapor', [ArsipRaporController::class, 'index'])->name('arsip-rapor.index');
    Route::get('/arsip-sk', [ArsipSKController::class, 'index'])->name('arsip-sk.index');
    Route::get('/arsip-ijazah', [ArsipIjazahController::class, 'index'])->name('arsip-ijazah.index');

    // -- Persuratan & Pembuatan Surat Keluar --
    Route::prefix('persuratan/surat-keluar')->name('surat-keluar.')->controller(SuratKeluarController::class)->group(function () {
        // Read Actions
        Route::middleware(['permission:read surat-keluar.index'])->group(function () {
            Route::match(['get', 'post'], '/cetak-massal', 'cetakMassal')->name('cetak-massal');
            Route::get('/cetak/{id}', 'cetak')->name('cetak');
            Route::get('/api/murid/{id}', 'apiGetMuridDetail')->name('api-murid');
            Route::get('/api/murid-by-ruangan/{ruangan_id?}', 'apiGetMuridByRuangan')->name('api-murid-by-ruangan');
            Route::get('/api/ustadz/{id}', 'apiGetUstadzDetail')->name('api-ustadz');
            Route::get('/api/generate-nomor', 'apiGenerateNomor')->name('api-generate-nomor');
        });

        // Create Actions
        Route::middleware(['permission:create surat-keluar.index'])->group(function () {
            Route::get('/duplicate/{id}', 'duplicate')->name('duplicate');
        });

        // Delete Actions
        Route::middleware(['permission:delete surat-keluar.index'])->group(function () {
            Route::post('/destroy-massal', 'destroyMassal')->name('destroy-massal');
        });
    });
    Route::resource('persuratan/surat-keluar', SuratKeluarController::class)
        ->names('surat-keluar')
        ->middleware([
            'index'   => 'permission:read surat-keluar.index',
            'show'    => 'permission:read surat-keluar.index',
            'create'  => 'permission:create surat-keluar.index',
            'store'   => 'permission:create surat-keluar.index',
            'edit'    => 'permission:update surat-keluar.index',
            'update'  => 'permission:update surat-keluar.index',
            'destroy' => 'permission:delete surat-keluar.index',
        ]);


    // ==========================================
    // 8. KEUANGAN MADRASAH
    // ==========================================

    // -- Tagihan Syahriyah / Murid --
    Route::prefix('tagihan-murid')->name('tagihan-murid.')->group(function () {
        Route::get('/cetak-kartu-spp/{murid_id}/{tahun_id}', [TagihanMuridController::class, 'cetakKartuSpp'])->name('cetak-kartu-spp');
        Route::get('/cetak-kartu-spp-massal/{ruangan_id}/{tahun_id}', [TagihanMuridController::class, 'cetakKartuSppMassal'])->name('cetak-kartu-spp-massal');
        Route::post('/proses', [TagihanMuridController::class, 'prosesTagihanPilihan'])->name('proses');
    });
    Route::resource('tagihan-murid', TagihanMuridController::class);

    // -- Tagihan Per Wali Murid (KK Aktif) --
    Route::prefix('tagihan-wali')->name('tagihan-wali.')->controller(TagihanWaliMuridController::class)->group(function () {
        Route::get('/', 'index')->name('index');

        // 1. Submenu: Terbitkan Tagihan
        Route::get('/terbitkan', 'terbitkanIndex')->name('terbitkan-index');
        Route::post('/terbitkan', 'terbitkan')->name('terbitkan');
        Route::post('/hapus-massal', 'hapusMassal')->name('hapus-massal');
        Route::post('/hapus-semua', 'hapusSemua')->name('hapus-semua');
        Route::delete('/destroy/{id}', 'destroy')->name('destroy');

        // 2. Submenu: Kasir Pembayaran
        Route::get('/kasir', 'kasir')->name('kasir');
        Route::get('/kasir/leger', 'kasirLeger')->name('kasir-leger');
        Route::post('/kasir/leger-proses', 'prosesLeger')->name('kasir-leger.proses');
        Route::post('/bayar', 'bayar')->name('bayar');
        Route::post('/batal/{id}', 'batalBayar')->name('batal');
        Route::get('/cetak-kwitansi/{id}', 'cetakKwitansi')->name('cetak-kwitansi');

        // 3. Submenu: Laporan & Rekap
        Route::get('/laporan', 'laporan')->name('laporan');
        Route::get('/cetak-rekap', 'cetakRekap')->name('cetak-rekap');

        // 4. Cetak Kartu Tagihan / Penarapan KK & Surat Sisa Tagihan
        Route::get('/cetak-kartu/{wali_id}/{tahun_id}', 'cetakKartu')->name('cetak-kartu');
        Route::get('/cetak-kartu-massal', 'cetakKartuMassal')->name('cetak-kartu-massal');
        Route::get('/surat-tagihan', 'suratTagihan')->name('surat-tagihan');
        Route::get('/surat-tagihan/cetak', 'cetakSuratTagihan')->name('surat-tagihan.cetak');

        // Detail AJAX Modal
        Route::get('/detail/{id}', 'detail')->name('detail');
    });

    // -- Pembayaran Tagihan / Syahriyah --
    Route::prefix('pembayaran-tagihan')->name('pembayaran-tagihan.')->controller(PembayaranTagihanController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('/dashboard', 'dashboard')->name('dashboard');
        Route::get('/dashboard/cetak', 'cetakDashboard')->name('dashboard.cetak');
        Route::get('/dashboard/cetak-leger', 'cetakLegerDashboard')->name('dashboard.cetak-leger');
        Route::post('/proses', 'proses')->name('proses');
        Route::post('/batal/{id}', 'batalTransaksi')->name('batal');
        Route::get('/cetak-rekap-spp/{murid_id}/{tahun_id}', 'cetakRekapSpp')->name('cetak-rekap-spp');
        Route::get('/cetak/{id}', 'cetakKwitansi')->name('cetak');

        Route::get('/leger', 'indexLeger')->name('leger');
        Route::post('/leger/proses', 'prosesLeger')->name('leger.proses');

        Route::get('/donatur', 'indexDonatur')->name('donatur');
        Route::post('/donatur/proses', 'prosesDonatur')->name('donatur.proses');
        Route::get('/cetak-donatur/{id}', 'cetakDonatur')->name('cetak-donatur');

        Route::get('/laporan', 'laporan')->name('laporan');
    });

    // -- Pengaturan Tagihan --
    Route::resource('pengaturan-tagihan', PengaturanTagihanController::class);

    // -- Kas Ruangan --
    Route::prefix('pengaturan-kas-ruangan')->name('pengaturan-kas-ruangan.')->group(function () {
        Route::get('/', [PengaturanKasRuanganController::class, 'indexPengaturan'])->name('index');
        Route::post('/auto-save', [PengaturanKasRuanganController::class, 'autoSavePengaturan'])->name('auto-save');
    });

    Route::prefix('kas-ruangan')->name('kas-ruangan.')->group(function () {
        Route::get('/', [KasRuanganController::class, 'indexKasRuangan'])->name('index');
        Route::get('/{ruangan_id}', [KasRuanganController::class, 'showKasRuangan'])->name('show');
        Route::post('/bayar', [KasRuanganController::class, 'simpanPembayaran'])->name('bayar');
        Route::get('/{ruangan}/murid/{murid}/riwayat', [KasRuanganController::class, 'riwayat'])->name('riwayat');
        Route::put('/bayar/{id}', [KasRuanganController::class, 'updatePembayaran'])->name('bayar.update');
        Route::delete('/bayar/{id}', [KasRuanganController::class, 'destroyPembayaran'])->name('bayar.destroy');
    });

    Route::prefix('setoran-kas-ruangan')->name('setoran-kas-ruangan.')->group(function () {
        Route::get('/', [SetoranKasRuanganController::class, 'indexSetoran'])->name('index');
        Route::get('/{ruangan}/riwayat', [SetoranKasRuanganController::class, 'riwayatSetoran'])->name('riwayat');
        Route::post('/', [SetoranKasRuanganController::class, 'simpanSetoran'])->name('simpan');
        Route::post('/{id}/verifikasi', [SetoranKasRuanganController::class, 'verifikasiSetoran'])->name('verifikasi');
        Route::put('/{id}', [SetoranKasRuanganController::class, 'updateSetoran'])->name('update');
        Route::delete('/{id}', [SetoranKasRuanganController::class, 'destroySetoran'])->name('destroy');
    });

    // -- Perbendaharaan & Keuangan Madrasah --
    Route::prefix('keuangan')->name('keuangan.')->group(function () {
        // Master Akun Keuangan (Pos Kas)
        Route::post('/akun/{id}/toggle-status', [AkunKeuanganController::class, 'toggleStatus'])->name('akun.toggle-status');
        Route::resource('akun', AkunKeuanganController::class)->except(['show']);

        // Master Rekening Bank
        Route::post('/bank/{id}/toggle-status', [BankController::class, 'toggleStatus'])->name('bank.toggle-status');
        Route::resource('bank', BankController::class)->except(['show']);

        // Master Kategori & Subkategori
        Route::post('/kategori/{id}/toggle-status', [KategoriKeuanganController::class, 'toggleStatus'])->name('kategori.toggle-status');
        Route::resource('kategori', KategoriKeuanganController::class)->except(['show']);

        // Transaksi Keuangan (Pemasukan, Pengeluaran, Mutasi)
        Route::prefix('transaksi')->name('transaksi.')->group(function () {
            Route::get('/cetak-kwitansi/{id}', [TransaksiKeuanganController::class, 'cetakKwitansi'])->name('cetak-kwitansi');
            Route::post('/{id}/batal', [TransaksiKeuanganController::class, 'batalTransaksi'])->name('batal');
        });
        Route::resource('transaksi', TransaksiKeuanganController::class);

        // Data Nasabah Peminjam
        Route::get('/nasabah/ajax-lookup', [NasabahPinjamanController::class, 'ajaxLookup'])->name('nasabah.ajax-lookup');
        Route::resource('nasabah', NasabahPinjamanController::class);

        // Sistem Pinjaman & Agunan
        Route::prefix('pinjaman')->name('pinjaman.')->group(function () {
            Route::post('/{id}/approve', [PinjamanController::class, 'approve'])->name('approve');
            Route::post('/{id}/tolak', [PinjamanController::class, 'tolak'])->name('tolak');
            Route::post('/{id}/cairkan', [PinjamanController::class, 'cairkan'])->name('cairkan');
            Route::post('/{id}/bayar-angsuran', [PinjamanController::class, 'bayarAngsuran'])->name('bayar-angsuran');
            Route::post('/{id}/kembalikan-jaminan', [PinjamanController::class, 'kembalikanJaminan'])->name('kembalikan-jaminan');

            // Cetak Dokumen Pinjaman
            Route::get('/{id}/cetak-perjanjian', [PinjamanController::class, 'cetakSuratPerjanjian'])->name('cetak-perjanjian');
            Route::get('/{id}/cetak-tanda-terima-jaminan', [PinjamanController::class, 'cetakTandaTerimaJaminan'])->name('cetak-tanda-terima-jaminan');
            Route::get('/{id}/cetak-kartu-angsuran', [PinjamanController::class, 'cetakKartuAngsuran'])->name('cetak-kartu-angsuran');
        });
        Route::resource('pinjaman', PinjamanController::class);

        // Laporan Keuangan Madrasah
        Route::prefix('laporan')->name('laporan.')->group(function () {
            Route::get('/', [LaporanKeuanganMadrasahController::class, 'index'])->name('index');
            Route::get('/cetak-buku-kas', [LaporanKeuanganMadrasahController::class, 'cetakBukuKas'])->name('cetak-buku-kas');
            Route::get('/cetak-pinjaman', [LaporanKeuanganMadrasahController::class, 'cetakLaporanPinjaman'])->name('cetak-pinjaman');
        });
    });


    // ==========================================
    // 9. TABUNGAN MADRASAH
    // ==========================================
    Route::prefix('tabungan')->name('tabungan.')->group(function () {
        // Dashboard Tabungan
        Route::get('/', [TabunganMadrasahController::class, 'index'])->name('index');
        Route::get('/dashboard', [TabunganMadrasahController::class, 'index'])->name('dashboard');

        // Master Rekening & AJAX Lookup
        Route::get('/ajax/cari-murid', [TabunganMadrasahController::class, 'cariMuridByNism'])->name('ajax.cari-murid');
        Route::get('/ajax/cari-ustadz', [TabunganMadrasahController::class, 'cariUstadzByNigm'])->name('ajax.cari-ustadz');
        Route::get('/ajax/cari-rekening', [TabunganMadrasahController::class, 'cariRekeningByBarcode'])->name('ajax.cari-rekening');
        Route::get('/barcode/generator', [TabunganMadrasahController::class, 'generatorBarcode'])->name('barcode.generator');
        Route::get('/barcode/export', [TabunganMadrasahController::class, 'exportBarcode'])->name('barcode.export');

        Route::get('/rekening', [TabunganMadrasahController::class, 'rekening'])->name('rekening.index');
        Route::get('/rekening/create', [TabunganMadrasahController::class, 'createRekening'])->name('rekening.create');
        Route::post('/rekening', [TabunganMadrasahController::class, 'storeRekening'])->name('rekening.store');
        Route::get('/rekening/{id}', [TabunganMadrasahController::class, 'detailRekening'])->name('rekening.detail');
        Route::get('/rekening/{id}/ganti-buku', [TabunganMadrasahController::class, 'modalGantiBuku'])->name('rekening.ganti-buku');
        Route::post('/rekening/{id}/ganti-buku', [TabunganMadrasahController::class, 'prosesGantiBuku'])->name('rekening.ganti-buku.store');
        Route::get('/rekening/{id}/cetak', [TabunganMadrasahController::class, 'cetakBukuTabungan'])->name('rekening.cetak');

        // Transaksi Setor & Tarik Tunai
        Route::get('/setor', [TabunganMadrasahController::class, 'formSetorTunai'])->name('setor.index');
        Route::post('/setor', [TabunganMadrasahController::class, 'setorTunai'])->name('setor');
        Route::get('/setor/{id}/edit', [TabunganMadrasahController::class, 'editTransaksiSetor'])->name('setor.edit');
        Route::put('/setor/{id}', [TabunganMadrasahController::class, 'updateTransaksiSetor'])->name('setor.update');
        Route::delete('/setor/{id}', [TabunganMadrasahController::class, 'destroyTransaksiSetor'])->name('setor.destroy');

        Route::get('/tarik', [TabunganMadrasahController::class, 'formTarikTunai'])->name('tarik.index');
        Route::post('/tarik', [TabunganMadrasahController::class, 'tarikTunai'])->name('tarik');
        Route::get('/tarik/{id}/edit', [TabunganMadrasahController::class, 'editTransaksiTarik'])->name('tarik.edit');
        Route::put('/tarik/{id}', [TabunganMadrasahController::class, 'updateTransaksiTarik'])->name('tarik.update');
        Route::delete('/tarik/{id}', [TabunganMadrasahController::class, 'destroyTransaksiTarik'])->name('tarik.destroy');

        // Pengaturan Potongan, Periode, & Kategori
        Route::get('/pengaturan', [PengaturanPotonganController::class, 'index'])->name('pengaturan.index');
        Route::post('/pengaturan/potongan', [PengaturanPotonganController::class, 'updatePotongan'])->name('pengaturan.update');
        Route::get('/pengaturan/periode/create', [PengaturanPotonganController::class, 'createPeriode'])->name('pengaturan.periode.create');
        Route::post('/pengaturan/periode', [PengaturanPotonganController::class, 'storePeriode'])->name('pengaturan.periode.store');
        Route::get('/pengaturan/periode/{id}/edit', [PengaturanPotonganController::class, 'editPeriode'])->name('pengaturan.periode.edit');
        Route::put('/pengaturan/periode/{id}', [PengaturanPotonganController::class, 'updatePeriode'])->name('pengaturan.periode.update');
        Route::delete('/pengaturan/periode/{id}', [PengaturanPotonganController::class, 'destroyPeriode'])->name('pengaturan.periode.destroy');
        Route::get('/pengaturan/periode/{id}/potongan', [PengaturanPotonganController::class, 'editPotonganModal'])->name('pengaturan.periode.potongan.edit');
        Route::put('/pengaturan/periode/{id}/potongan', [PengaturanPotonganController::class, 'updatePotonganModal'])->name('pengaturan.periode.potongan.update');
        Route::post('/pengaturan/periode/{id}/toggle-status', [PengaturanPotonganController::class, 'toggleStatusPeriode'])->name('pengaturan.periode.toggle-status');
        Route::post('/pengaturan/periode/{id}/aktif', [PengaturanPotonganController::class, 'setPeriodeAktif'])->name('pengaturan.periode.aktif');

        Route::get('/pengaturan/kategori/create', [PengaturanPotonganController::class, 'createKategori'])->name('pengaturan.kategori.create');
        Route::post('/pengaturan/kategori', [PengaturanPotonganController::class, 'storeKategori'])->name('pengaturan.kategori.store');
        Route::get('/pengaturan/kategori/{id}/edit', [PengaturanPotonganController::class, 'editKategori'])->name('pengaturan.kategori.edit');
        Route::put('/pengaturan/kategori/{id}', [PengaturanPotonganController::class, 'updateKategori'])->name('pengaturan.kategori.update');
        Route::delete('/pengaturan/kategori/{id}', [PengaturanPotonganController::class, 'destroyKategori'])->name('pengaturan.kategori.destroy');
        Route::post('/pengaturan/kategori/{id}/toggle-status', [PengaturanPotonganController::class, 'toggleStatusKategori'])->name('pengaturan.kategori.toggle-status');

        // Pembagian Akhir Periode & Verifikasi
        Route::get('/pembagian', [PembagianTabunganController::class, 'index'])->name('pembagian.index');
        Route::post('/pembagian/verifikasi/{id}', [PembagianTabunganController::class, 'verifikasi'])->name('pembagian.verifikasi');
        Route::post('/pembagian/verifikasi-semua', [PembagianTabunganController::class, 'verifikasiSemua'])->name('pembagian.verifikasi-semua');
        Route::post('/pembagian/eksekusi', [PembagianTabunganController::class, 'eksekusi'])->name('pembagian.eksekusi');
        Route::get('/pembagian/cetak-laporan', [PembagianTabunganController::class, 'cetakLaporan'])->name('pembagian.cetak');

        // Rincian & Rekap Kas Tabungan
        Route::get('/rincian', [RincianTabunganController::class, 'index'])->name('rincian.index');
        Route::get('/rincian/cetak', [RincianTabunganController::class, 'cetak'])->name('rincian.cetak');

        // Cek Mutasi & Verifikasi Buku Tabungan Fisik
        Route::get('/cek-mutasi', [CekMutasiTabunganController::class, 'index'])->name('cek-mutasi.index');
        Route::post('/cek-mutasi/verifikasi/{id}', [CekMutasiTabunganController::class, 'verifikasi'])->name('cek-mutasi.verifikasi');
        Route::get('/cek-mutasi/cetak/{id}', [CekMutasiTabunganController::class, 'cetak'])->name('cek-mutasi.cetak');
        Route::get('/cek-mutasi/cetak-a6/{id}', [CekMutasiTabunganController::class, 'cetakA6'])->name('cek-mutasi.cetak-a6');

        // Kalkulator & Rekap Uang Pecahan Kas Fisik
        Route::get('/pecahan', [PecahanUangTabunganController::class, 'index'])->name('pecahan.index');
        Route::get('/pecahan/cetak', [PecahanUangTabunganController::class, 'cetak'])->name('pecahan.cetak');
        Route::get('/pecahan/slip/{id}', [PecahanUangTabunganController::class, 'cetakSlip'])->name('pecahan.cetak-slip');
        Route::get('/pecahan/slip-massal', [PecahanUangTabunganController::class, 'cetakSlipMassal'])->name('pecahan.cetak-slip-massal');

        // Verifikasi Komplain Setor Tunai Tabungan Santri
        Route::get('/komplain', [KomplainTabunganController::class, 'index'])->name('komplain.index');
        Route::get('/komplain/{id}', [KomplainTabunganController::class, 'show'])->name('komplain.show');
        Route::post('/komplain/{id}/verifikasi', [KomplainTabunganController::class, 'verifikasi'])->name('komplain.verifikasi');
    });


    // ==========================================
    // 9. KOPERASI MADRASAH (POS KASIR & TOKO)
    // ==========================================
    Route::prefix('koperasi')->name('koperasi.')->group(function () {
        // Dashboard Koperasi
        Route::get('/dashboard', [KoperasiDashboardController::class, 'index'])->name('dashboard');

        // Kasir POS
        Route::get('/pos', [KasirKoperasiController::class, 'index'])->name('pos.index');
        Route::get('/pos/cari-barcode', [KasirKoperasiController::class, 'cariBarcode'])->name('pos.cari-barcode');
        Route::get('/pos/cari-pelanggan', [KasirKoperasiController::class, 'cariPelanggan'])->name('pos.cari-pelanggan');
        Route::get('/pos/paket-rekomendasi', [KasirKoperasiController::class, 'getPaketRekomendasi'])->name('pos.paket-rekomendasi');
        Route::post('/pos/checkout', [KasirKoperasiController::class, 'checkout'])->name('pos.checkout');
        Route::get('/pos/struk/{id}', [KasirKoperasiController::class, 'struk'])->name('kasir.struk');

        // Master Produk & Kategori
        Route::get('/produk/barcode/cetak-massal', [ProdukKoperasiController::class, 'cetakBarcodeMassal'])->name('produk.barcode-massal');
        Route::get('/produk/barcode/print-sheet', [ProdukKoperasiController::class, 'printSheet'])->name('produk.barcode-sheet');
        Route::get('/produk/{produk}/barcode/cetak', [ProdukKoperasiController::class, 'cetakBarcodeSingle'])->name('produk.barcode-single');
        Route::post('/produk/{produk}/toggle-status', [ProdukKoperasiController::class, 'toggleStatus'])->name('produk.toggle-status');
        Route::post('/kategori/{kategori}/toggle-status', [KategoriProdukController::class, 'toggleStatus'])->name('kategori.toggle-status');
        Route::resource('kategori', KategoriProdukController::class);
        Route::resource('produk', ProdukKoperasiController::class);

        // Paket Bundling (Kitab/Seragam per Level)
        Route::post('/paket/{paket}/toggle-status', [PaketKoperasiController::class, 'toggleStatus'])->name('paket.toggle-status');
        Route::resource('paket', PaketKoperasiController::class);

        // Stok & Kartu Mutasi
        Route::get('/stok/restock', [StokKoperasiController::class, 'restockModal'])->name('stok.restock');
        Route::get('/stok/opname', [StokKoperasiController::class, 'opnameModal'])->name('stok.opname');
        Route::get('/stok', [StokKoperasiController::class, 'index'])->name('stok.index');
        Route::post('/stok', [StokKoperasiController::class, 'store'])->name('stok.store');

        // Pembelian / Kulakan / Restock Grosir
        Route::get('/pembelian', [PembelianKoperasiController::class, 'index'])->name('pembelian.index');
        Route::get('/pembelian/create', [PembelianKoperasiController::class, 'create'])->name('pembelian.create');
        Route::post('/pembelian', [PembelianKoperasiController::class, 'store'])->name('pembelian.store');
        Route::get('/pembelian/{id}', [PembelianKoperasiController::class, 'show'])->name('pembelian.show');
        Route::get('/pembelian/{id}/cetak', [PembelianKoperasiController::class, 'cetak'])->name('pembelian.cetak');
        Route::post('/pembelian/{id}/lunasi', [PembelianKoperasiController::class, 'lunasi'])->name('pembelian.lunasi');
        Route::post('/pembelian/{id}/batal', [PembelianKoperasiController::class, 'batal'])->name('pembelian.batal');

        // Riwayat Transaksi & Detail
        Route::get('/transaksi', [TransaksiKoperasiController::class, 'index'])->name('transaksi.index');
        Route::get('/transaksi/{id}', [TransaksiKoperasiController::class, 'show'])->name('transaksi.show');
        Route::post('/transaksi/{id}/lunasi', [TransaksiKoperasiController::class, 'lunasiHutang'])->name('transaksi.lunasi');
        Route::post('/transaksi/{id}/batal', [TransaksiKoperasiController::class, 'batal'])->name('transaksi.batal');

        // Laporan Keuangan & Penjualan
        Route::get('/laporan', [LaporanKoperasiController::class, 'index'])->name('laporan.index');
        Route::get('/laporan/cetak', [LaporanKoperasiController::class, 'cetak'])->name('laporan.cetak');
    });


    // ==========================================
    // 10. PENGATURAN SISTEM & RBAC
    // ==========================================
    // -- Manajemen Menu Navigasi --
    Route::post('/menu/update-order', [MenuController::class, 'updateOrder'])->name('menu.update-order');
    Route::post('/menu/{id}/toggle-active', [MenuController::class, 'toggleActive'])->name('menu.toggle-active');
    Route::resource('menu', MenuController::class);

    // -- Role & Permissions (RBAC) --
    Route::post('roles/{id}/give-permissions', [RoleController::class, 'givePermissions'])->name('roles.give-permissions');
    Route::resource('roles', RoleController::class);
    Route::resource('permissions', PermissionController::class)->except(['show']);

    // -- Hak Akses & Role Pengguna (Per-User RBAC & Direct Permissions) --
    Route::prefix('user-permissions')->name('user-permissions.')->controller(UserPermissionController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::post('/{id}/give-permissions', 'givePermissions')->name('give-permissions');
        Route::post('/{id}/sync-roles', 'syncRoles')->name('sync-roles');
        Route::post('/{id}/reset-direct', 'resetDirectPermissions')->name('reset-direct');
        Route::post('/{id}/copy-role-permissions', 'copyRolePermissions')->name('copy-role-permissions');
    });

    // -- Tahun Pelajaran --
    Route::post('/tahun-pelajaran/{id}/toggle-status', [TahunPelajaranController::class, 'toggleStatus'])->name('tahun-pelajaran.toggle-status');
    Route::resource('tahun-pelajaran', TahunPelajaranController::class);

    // -- Pengaturan Aplikasi --
    Route::get('/pengaturan-aplikasi', [SettingController::class, 'index'])->name('pengaturan-aplikasi.index');
    Route::post('/pengaturan-aplikasi', [SettingController::class, 'update'])->name('pengaturan-aplikasi.update');

    // -- Versi & Rilis Aplikasi Web --
    Route::prefix('pengaturan-versi')->name('pengaturan-versi.')->group(function () {
        Route::get('/', [AppVersionController::class, 'index'])->name('index');
        Route::get('/riwayat', [AppVersionController::class, 'index'])->name('riwayat');
        Route::get('/tambah', [AppVersionController::class, 'create'])->name('create');
        Route::get('/edit/{id?}', [AppVersionController::class, 'editor'])->name('edit');
        Route::get('/editor', [AppVersionController::class, 'editor'])->name('editor');
        Route::post('/', [AppVersionController::class, 'update'])->name('update');
        Route::post('/set-active/{id}', [AppVersionController::class, 'setActive'])->name('set-active');
        Route::delete('/{id}', [AppVersionController::class, 'destroy'])->name('destroy');
    });
    Route::get('/riwayat-versi', [AppVersionController::class, 'index'])->name('riwayat-versi');

    // -- Backup & Restore Database --
    Route::prefix('backup')->name('backup.')->controller(BackupController::class)->group(function () {
        Route::get('/', 'index')->name('database');
        Route::post('/process', 'process')->name('process');
        Route::post('/restore', 'restore')->name('restore');
    });

    // -- Log Aktivitas & Monitoring Sesi Pengguna --
    Route::prefix('log-aktivitas')->name('log-aktivitas.')->controller(LogAktivitasController::class)->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('/{id}', 'show')->name('show');
        Route::delete('/{id}', 'destroy')->name('destroy');
        Route::post('/clear-old', 'clearOld')->name('clear-old');
    });


    // ==========================================
    // 11. LAYANAN & BANTUAN
    // ==========================================
    Route::prefix('laporan-kendala-admin')->name('laporan-kendala-admin.')->group(function () {
        Route::get('/', [LaporanKendalaAdminController::class, 'index'])->name('index');
        Route::put('/{id}/status', [LaporanKendalaAdminController::class, 'updateStatus'])->name('update-status');
        Route::delete('/{id}', [LaporanKendalaAdminController::class, 'destroy'])->name('destroy');
    });
});

require __DIR__ . '/auth.php';
