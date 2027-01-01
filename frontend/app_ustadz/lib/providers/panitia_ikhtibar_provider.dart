import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/storage/storage_service.dart';
import '../data/models/panitia_ikhtibar_model.dart';
import '../data/repositories/panitia_ikhtibar_repository.dart';

class PanitiaIkhtibarProvider extends ChangeNotifier {
  final PanitiaIkhtibarRepository _repo = PanitiaIkhtibarRepository();

  // =========================================================================
  // 1. STATE: KASIR PEMBAYARAN TAGIHAN KK
  // =========================================================================
  KasirIkhtibarRingkasanModel? _kasirRingkasan;
  List<TagihanKkIkhtibarItem> _tagihanList = [];
  bool _isLoadingKasir = false;
  String? _kasirError;
  int? _filterKampungId;
  String _filterStatusBayar = 'Semua';
  String _searchQuery = '';

  KasirIkhtibarRingkasanModel? get kasirRingkasan => _kasirRingkasan;
  List<TagihanKkIkhtibarItem> get tagihanList => _tagihanList;
  bool get isLoadingKasir => _isLoadingKasir;
  String? get kasirError => _kasirError;
  int? get filterKampungId => _filterKampungId;
  String get filterStatusBayar => _filterStatusBayar;
  String get searchQuery => _searchQuery;

  void setFilterKampung(int? kampungId) {
    _filterKampungId = kampungId;
    notifyListeners();
    fetchKasirList();
  }

  void setFilterStatusBayar(String status) {
    _filterStatusBayar = status;
    notifyListeners();
    fetchKasirList();
  }

  void setSearchQuery(String q) {
    final trimmed = q.trim();
    if (_searchQuery == trimmed) return;
    _searchQuery = trimmed;
    notifyListeners();
    fetchKasirList();
  }

  Future<void> fetchKasirRingkasan({int? tahunId}) async {
    try {
      _isLoadingKasir = true;
      _kasirError = null;
      notifyListeners();

      _kasirRingkasan = await _repo.getKasirRingkasan(tahunId: tahunId);
      if ((_filterKampungId == null ||
              !_kasirRingkasan!.daftarKampung.any((k) => k.id == _filterKampungId)) &&
          _kasirRingkasan!.daftarKampung.isNotEmpty) {
        _filterKampungId = _kasirRingkasan!.daftarKampung.first.id;
      }
    } catch (e) {
      _kasirError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingKasir = false;
      notifyListeners();
    }
  }

  Future<void> fetchKasirList({int? tahunId}) async {
    try {
      _isLoadingKasir = true;
      _kasirError = null;
      notifyListeners();

      _tagihanList = await _repo.getKasirList(
        tahunId: tahunId,
        kampungId: _filterKampungId,
        statusBayar: _filterStatusBayar,
        search: _searchQuery,
        limit: 500,
      );
    } catch (e) {
      _kasirError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingKasir = false;
      notifyListeners();
    }
  }

  Future<List<TagihanKkIkhtibarItem>> searchKasirDirect(
    String query, {
    int? tahunId,
  }) async {
    try {
      return await _repo.getKasirList(
        tahunId: tahunId,
        search: query.trim(),
        limit: 10,
      );
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> simpanPembayaran({
    required int tagihanId,
    required double nominalBayar,
    required String metodePembayaran,
    String? tanggalBayar,
    String? namaPenyetor,
    String? catatan,
    String? nomorTabungan,
    String? namaNasabah,
    String? ruanganNasabah,
    bool? isVerified,
    int? tahunId,
  }) async {
    try {
      final res = await _repo.simpanPembayaran(
        tagihanId: tagihanId,
        nominalBayar: nominalBayar,
        metodePembayaran: metodePembayaran,
        tanggalBayar: tanggalBayar,
        namaPenyetor: namaPenyetor,
        catatan: catatan,
        nomorTabungan: nomorTabungan,
        namaNasabah: namaNasabah,
        ruanganNasabah: ruanganNasabah,
        isVerified: isVerified,
      );

      // Refresh list & ringkasan
      await Future.wait([
        fetchKasirRingkasan(tahunId: tahunId),
        fetchKasirList(tahunId: tahunId),
      ]);
      return res['data'] as Map<String, dynamic>? ?? res;
    } catch (e) {
      _kasirError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> toggleVerifikasiTabungan(int pembayaranId, {int? tahunId}) async {
    try {
      await _repo.toggleVerifikasiTabungan(pembayaranId);
      await Future.wait([
        fetchKasirRingkasan(tahunId: tahunId),
        fetchKasirList(tahunId: tahunId),
        fetchLaporanRiwayat(tahunId: tahunId),
        fetchLaporanRingkasan(tahunId: tahunId),
      ]);
      return true;
    } catch (e) {
      _kasirError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // =========================================================================
  // 2. STATE: LAPORAN PEMBAYARAN TAGIHAN IKHTIBAR
  // =========================================================================
  LaporanIkhtibarRingkasanModel? _laporanRingkasan;
  List<RiwayatPembayaranIkhtibarItem> _riwayatList = [];
  bool _isLoadingLaporan = false;
  String? _laporanError;
  String _filterLaporanMetode = 'Semua';
  int? _filterLaporanKampungId;
  DateTime _filterLaporanTanggal = DateTime.now();

  LaporanIkhtibarRingkasanModel? get laporanRingkasan => _laporanRingkasan;
  List<RiwayatPembayaranIkhtibarItem> get riwayatList => _riwayatList;
  bool get isLoadingLaporan => _isLoadingLaporan;
  String? get laporanError => _laporanError;
  String get filterLaporanMetode => _filterLaporanMetode;
  int? get filterLaporanKampungId => _filterLaporanKampungId;
  DateTime get filterLaporanTanggal => _filterLaporanTanggal;

  void setFilterLaporanMetode(String metode) {
    _filterLaporanMetode = metode;
    notifyListeners();
    fetchLaporanRiwayat();
  }

  void setFilterLaporanKampung(int? kampungId) {
    _filterLaporanKampungId = kampungId;
    notifyListeners();
    fetchLaporanRiwayat();
  }

  void setFilterLaporanTanggal(DateTime? tanggal) {
    _filterLaporanTanggal = tanggal ?? DateTime.now();
    notifyListeners();
    fetchLaporanRiwayat();
  }

  Future<void> fetchLaporanRingkasan({int? tahunId}) async {
    try {
      _isLoadingLaporan = true;
      _laporanError = null;
      notifyListeners();

      _laporanRingkasan = await _repo.getLaporanRingkasan(tahunId: tahunId);
    } catch (e) {
      _laporanError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingLaporan = false;
      notifyListeners();
    }
  }

  Future<void> fetchLaporanRiwayat({int? tahunId}) async {
    try {
      _isLoadingLaporan = true;
      _laporanError = null;
      notifyListeners();

      final tglStr =
          "${_filterLaporanTanggal.year}-${_filterLaporanTanggal.month.toString().padLeft(2, '0')}-${_filterLaporanTanggal.day.toString().padLeft(2, '0')}";

      _riwayatList = await _repo.getLaporanRiwayat(
        tahunId: tahunId,
        metodePembayaran: _filterLaporanMetode,
        tanggal: tglStr,
        kampungId: _filterLaporanKampungId,
      );
    } catch (e) {
      _laporanError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingLaporan = false;
      notifyListeners();
    }
  }

  // =========================================================================
  // 3. STATE: PAGU & REALISASI SPJ (BPH & DIVISI)
  // =========================================================================
  PaguSpjRingkasanModel? _paguSpjRingkasan;
  List<SpjIkhtibarItem> _spjList = [];
  bool _isLoadingPaguSpj = false;
  String? _paguSpjError;
  int? _filterSpjDivisiId;
  String _filterSpjStatus = 'Semua';

  PaguSpjRingkasanModel? get paguSpjRingkasan => _paguSpjRingkasan;
  List<SpjIkhtibarItem> get spjList => _spjList;
  bool get isLoadingPaguSpj => _isLoadingPaguSpj;
  String? get paguSpjError => _paguSpjError;
  int? get filterSpjDivisiId => _filterSpjDivisiId;
  String get filterSpjStatus => _filterSpjStatus;

  void setFilterSpjDivisi(int? divisiId) {
    _filterSpjDivisiId = divisiId;
    notifyListeners();
    fetchSpjList();
  }

  void setFilterSpjStatus(String status) {
    _filterSpjStatus = status;
    notifyListeners();
    fetchSpjList();
  }

  Future<void> fetchPaguSpjRingkasan({int? tahunId}) async {
    try {
      _isLoadingPaguSpj = true;
      _paguSpjError = null;
      notifyListeners();

      _paguSpjRingkasan = await _repo.getPaguSpjRingkasan(tahunId: tahunId);
    } catch (e) {
      _paguSpjError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingPaguSpj = false;
      notifyListeners();
    }
  }

  Future<void> fetchSpjList({int? tahunId}) async {
    try {
      _isLoadingPaguSpj = true;
      _paguSpjError = null;
      notifyListeners();

      _spjList = await _repo.getSpjList(
        tahunId: tahunId,
        divisiId: _filterSpjDivisiId,
        statusVerifikasi: _filterSpjStatus,
      );
    } catch (e) {
      _paguSpjError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingPaguSpj = false;
      notifyListeners();
    }
  }

  Future<bool> simpanSpj({
    int? divisiId,
    required String judulPengeluaran,
    required double nominal,
    required String tanggalNota,
    String? namaTokoPenerima,
    String metodePembayaran = 'Tunai',
    String? rincianItem,
    File? buktiNotaFile,
    int? tahunId,
  }) async {
    try {
      await _repo.simpanSpj(
        divisiId: divisiId,
        judulPengeluaran: judulPengeluaran,
        nominal: nominal,
        tanggalNota: tanggalNota,
        namaTokoPenerima: namaTokoPenerima,
        metodePembayaran: metodePembayaran,
        rincianItem: rincianItem,
        buktiNotaFile: buktiNotaFile,
      );

      // Refresh data
      await Future.wait([
        fetchPaguSpjRingkasan(tahunId: tahunId),
        fetchSpjList(tahunId: tahunId),
      ]);
      return true;
    } catch (e) {
      _paguSpjError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSpj({
    required int id,
    int? divisiId,
    required String judulPengeluaran,
    required double nominal,
    required String tanggalNota,
    String? namaTokoPenerima,
    String metodePembayaran = 'Tunai',
    String? rincianItem,
    File? buktiNotaFile,
    int? tahunId,
  }) async {
    try {
      await _repo.updateSpj(
        id: id,
        divisiId: divisiId,
        judulPengeluaran: judulPengeluaran,
        nominal: nominal,
        tanggalNota: tanggalNota,
        namaTokoPenerima: namaTokoPenerima,
        metodePembayaran: metodePembayaran,
        rincianItem: rincianItem,
        buktiNotaFile: buktiNotaFile,
      );

      await Future.wait([
        fetchPaguSpjRingkasan(tahunId: tahunId),
        fetchSpjList(tahunId: tahunId),
      ]);
      return true;
    } catch (e) {
      _paguSpjError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusSpj(int id, {int? tahunId}) async {
    try {
      await _repo.hapusSpj(id);

      await Future.wait([
        fetchPaguSpjRingkasan(tahunId: tahunId),
        fetchSpjList(tahunId: tahunId),
      ]);
      return true;
    } catch (e) {
      _paguSpjError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // =========================================================================
  // 4. STATE: CATATAN EVALUASI JALANNYA IKHTIBAR
  // =========================================================================
  EvaluasiIkhtibarResponse? _evaluasiData;
  bool _isLoadingEvaluasi = false;
  bool _isSavingEvaluasi = false;
  String? _evaluasiError;
  String _filterEvaluasiTahap = 'pra_acara'; // pra_acara | saat_acara | pasca_acara
  int? _filterEvaluasiDivisiId; // null = semua, -1 = BPH, >0 = divisiId

  // Notifikasi Evaluasi Ikhtibar dari pengguna lain
  int _unreadEvaluasiCount = 0;
  int? _lastSeenEvaluasiId;
  int? _lastNotifiedEvaluasiId;
  int? _activeNotifUserId;
  List<EvaluasiNotifikasiItem> _latestNotifItems = [];
  bool _isCheckingEvaluasiNotif = false;

  EvaluasiIkhtibarResponse? get evaluasiData => _evaluasiData;
  List<EvaluasiIkhtibarItem> get evaluasiItems => _evaluasiData?.items ?? [];
  EvaluasiIkhtibarSummary? get evaluasiSummary => _evaluasiData?.summary;
  List<EvaluasiDivisiOption> get evaluasiDivisiList =>
      _evaluasiData?.daftarDivisi ?? [];
  bool get isLoadingEvaluasi => _isLoadingEvaluasi;
  bool get isSavingEvaluasi => _isSavingEvaluasi;
  String? get evaluasiError => _evaluasiError;
  String get filterEvaluasiTahap => _filterEvaluasiTahap;
  int? get filterEvaluasiDivisiId => _filterEvaluasiDivisiId;
  int get unreadEvaluasiCount => _unreadEvaluasiCount;
  int? get lastSeenEvaluasiId => _lastSeenEvaluasiId;
  List<EvaluasiNotifikasiItem> get latestNotifItems =>
      List.unmodifiable(_latestNotifItems);

  void setFilterEvaluasiTahapQuiet(String tahap) {
    if (tahap == 'pra_acara' ||
        tahap == 'saat_acara' ||
        tahap == 'pasca_acara') {
      _filterEvaluasiTahap = tahap;
    }
  }

  Future<void> setFilterEvaluasiTahap(String tahap) async {
    if (_filterEvaluasiTahap == tahap) return;
    _filterEvaluasiTahap = tahap;
    notifyListeners();
    await fetchEvaluasiList();
  }

  Future<void> setFilterEvaluasiDivisi(int? divisiFilter) async {
    if (_filterEvaluasiDivisiId == divisiFilter) return;
    _filterEvaluasiDivisiId = divisiFilter;
    notifyListeners();
    await fetchEvaluasiList();
  }

  Future<void> fetchEvaluasiList({int? tahunId}) async {
    try {
      _isLoadingEvaluasi = true;
      _evaluasiError = null;
      notifyListeners();

      final isBphFilter = _filterEvaluasiDivisiId == -1;
      final isUstadzFilter = _filterEvaluasiDivisiId == -2;
      final divisiId =
          (_filterEvaluasiDivisiId != null && _filterEvaluasiDivisiId! > 0)
              ? _filterEvaluasiDivisiId
              : null;

      _evaluasiData = await _repo.getEvaluasiList(
        tahunId: tahunId,
        tahap: _filterEvaluasiTahap,
        kelompok: isBphFilter ? 'BPH' : (isUstadzFilter ? 'Ustadz' : null),
        divisiId: divisiId,
      );
    } catch (e) {
      _evaluasiError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingEvaluasi = false;
      notifyListeners();
    }
  }

  Future<bool> simpanEvaluasi({
    required String tahap,
    required String judul,
    required String catatanEvaluasi,
    String? saranPerbaikan,
    int? divisiId,
    String? tanggalEvaluasi,
    int? tahunId,
  }) async {
    try {
      _isSavingEvaluasi = true;
      _evaluasiError = null;
      notifyListeners();

      await _repo.simpanEvaluasi(
        tahap: tahap,
        judul: judul,
        catatanEvaluasi: catatanEvaluasi,
        saranPerbaikan: saranPerbaikan,
        divisiId: divisiId,
        tanggalEvaluasi: tanggalEvaluasi,
      );

      _filterEvaluasiTahap = tahap;
      await fetchEvaluasiList(tahunId: tahunId);
      return true;
    } catch (e) {
      _evaluasiError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _isSavingEvaluasi = false;
      notifyListeners();
    }
  }

  Future<bool> updateEvaluasi({
    required int id,
    required String tahap,
    required String judul,
    required String catatanEvaluasi,
    String? saranPerbaikan,
    int? divisiId,
    String? tanggalEvaluasi,
    int? tahunId,
  }) async {
    try {
      _isSavingEvaluasi = true;
      _evaluasiError = null;
      notifyListeners();

      await _repo.updateEvaluasi(
        id: id,
        tahap: tahap,
        judul: judul,
        catatanEvaluasi: catatanEvaluasi,
        saranPerbaikan: saranPerbaikan,
        divisiId: divisiId,
        tanggalEvaluasi: tanggalEvaluasi,
      );

      _filterEvaluasiTahap = tahap;
      await fetchEvaluasiList(tahunId: tahunId);
      return true;
    } catch (e) {
      _evaluasiError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _isSavingEvaluasi = false;
      notifyListeners();
    }
  }

  Future<bool> hapusEvaluasi(int id, {int? tahunId}) async {
    try {
      _isSavingEvaluasi = true;
      _evaluasiError = null;
      notifyListeners();

      await _repo.hapusEvaluasi(id);
      await fetchEvaluasiList(tahunId: tahunId);
      return true;
    } catch (e) {
      _evaluasiError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _isSavingEvaluasi = false;
      notifyListeners();
    }
  }

  /// Mengecek apakah ada Evaluasi Ikhtibar baru dari pengguna lain
  /// untuk memperbarui tanda notifikasi pada AppBar.
  Future<List<EvaluasiNotifikasiItem>> checkEvaluasiNotifications({
    required int userId,
  }) async {
    if (_isCheckingEvaluasiNotif || userId <= 0) return const [];
    _isCheckingEvaluasiNotif = true;

    try {
      if (_activeNotifUserId != userId) {
        _activeNotifUserId = userId;
        _unreadEvaluasiCount = 0;
        _latestNotifItems = [];
        _lastSeenEvaluasiId = await StorageService.getLastSeenEvaluasiId(
          userId,
        );
        _lastNotifiedEvaluasiId =
            await StorageService.getLastNotifiedEvaluasiId(userId);
      }

      // Pertama kali pengguna menjalankan fitur ini: catat baseline latest_id
      // agar evaluasi lama yang sudah ada sebelumnya tidak dianggap baru.
      if (_lastSeenEvaluasiId == null) {
        final res = await _repo.getEvaluasiNotifikasi(sinceId: 0);
        _lastSeenEvaluasiId = res.latestId;
        _lastNotifiedEvaluasiId = res.latestId;
        _unreadEvaluasiCount = 0;
        _latestNotifItems = [];
        await Future.wait([
          StorageService.saveLastSeenEvaluasiId(userId, res.latestId),
          StorageService.saveLastNotifiedEvaluasiId(userId, res.latestId),
        ]);
        notifyListeners();
        return const [];
      }

      final res = await _repo.getEvaluasiNotifikasi(
        sinceId: _lastSeenEvaluasiId!,
      );
      _unreadEvaluasiCount = res.unreadCount;
      _latestNotifItems = res.latestItems;

      final effectiveLastNotified =
          _lastNotifiedEvaluasiId ?? _lastSeenEvaluasiId!;
      final newItems = res.latestItems
          .where((item) => item.id > effectiveLastNotified)
          .toList();

      if (newItems.isNotEmpty) {
        int maxNotifiedId = res.latestId;
        for (final item in newItems) {
          if (item.id > maxNotifiedId) maxNotifiedId = item.id;
        }
        _lastNotifiedEvaluasiId = maxNotifiedId;
        await StorageService.saveLastNotifiedEvaluasiId(userId, maxNotifiedId);
      }

      notifyListeners();
      return newItems;
    } catch (e) {
      debugPrint('Gagal mengecek notifikasi evaluasi ikhtibar: $e');
      return const [];
    } finally {
      _isCheckingEvaluasiNotif = false;
    }
  }

  /// Tandai seluruh Evaluasi Ikhtibar dari pengguna lain sebagai sudah dibaca.
  Future<void> markEvaluasiAsRead({
    required int userId,
    int? latestId,
  }) async {
    if (userId <= 0) return;
    _activeNotifUserId = userId;

    int candidateId = latestId ?? _evaluasiData?.latestOtherId ?? 0;
    for (final item in _latestNotifItems) {
      if (item.id > candidateId) candidateId = item.id;
    }

    final currentSeen =
        _lastSeenEvaluasiId ??
        await StorageService.getLastSeenEvaluasiId(userId) ??
        0;
    final currentNotified =
        _lastNotifiedEvaluasiId ??
        await StorageService.getLastNotifiedEvaluasiId(userId) ??
        0;

    final nextSeen = candidateId > currentSeen ? candidateId : currentSeen;
    final nextNotified =
        nextSeen > currentNotified ? nextSeen : currentNotified;

    _lastSeenEvaluasiId = nextSeen;
    _lastNotifiedEvaluasiId = nextNotified;
    _unreadEvaluasiCount = 0;
    _latestNotifItems = [];

    await Future.wait([
      StorageService.saveLastSeenEvaluasiId(userId, nextSeen),
      StorageService.saveLastNotifiedEvaluasiId(userId, nextNotified),
    ]);
    notifyListeners();
  }

  void reset() {
    _kasirRingkasan = null;
    _tagihanList = [];
    _isLoadingKasir = false;
    _kasirError = null;
    _filterKampungId = null;
    _filterStatusBayar = 'Semua';
    _searchQuery = '';

    _laporanRingkasan = null;
    _riwayatList = [];
    _isLoadingLaporan = false;
    _laporanError = null;
    _filterLaporanMetode = 'Semua';
    _filterLaporanKampungId = null;

    _paguSpjRingkasan = null;
    _spjList = [];
    _isLoadingPaguSpj = false;
    _paguSpjError = null;
    _filterSpjDivisiId = null;
    _filterSpjStatus = 'Semua';

    _evaluasiData = null;
    _isLoadingEvaluasi = false;
    _isSavingEvaluasi = false;
    _evaluasiError = null;
    _filterEvaluasiTahap = 'pra_acara';
    _filterEvaluasiDivisiId = null;

    _unreadEvaluasiCount = 0;
    _lastSeenEvaluasiId = null;
    _lastNotifiedEvaluasiId = null;
    _activeNotifUserId = null;
    _latestNotifItems = [];
    _isCheckingEvaluasiNotif = false;

    notifyListeners();
  }
}

