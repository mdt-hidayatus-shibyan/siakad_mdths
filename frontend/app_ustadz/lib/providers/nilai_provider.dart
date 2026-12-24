import 'package:flutter/material.dart';
import '../core/utils/haptic_helper.dart';
import '../data/models/nilai_ujian_model.dart';
import '../data/repositories/nilai_repository.dart';

class NilaiProvider extends ChangeNotifier {
  final NilaiRepository _repo = NilaiRepository();

  MapelJadwalNilaiResponse? _mapelJadwalData;
  List<MuridNilaiItem> _muridNilaiList = [];
  LegerResponse? _legerData;

  int? _selectedRuanganId;
  int? _selectedUjianId;
  bool _hasExplicitUjianSelection = false;
  JadwalMapelNilaiItem? _selectedJadwal;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _canEdit = true;
  bool _isReadOnly = false;
  String? _readOnlyReason;
  String? _errorMessage;

  // Getters
  MapelJadwalNilaiResponse? get mapelJadwalData => _mapelJadwalData;
  LegerResponse? get legerData => _legerData;
  List<RuanganNilaiItem> get daftarRuangan =>
      _mapelJadwalData?.daftarRuangan ?? [];
  List<UjianItem> get daftarUjian => _mapelJadwalData?.daftarUjian ?? [];
  List<JadwalMapelNilaiItem> get jadwalList =>
      _mapelJadwalData?.jadwalList ?? [];
  List<MuridNilaiItem> get muridNilaiList => _muridNilaiList;
  List<LegerRowItem> get legerList => _legerData?.leger ?? [];

  int? get selectedRuanganId => _selectedRuanganId;
  int? get selectedUjianId => _selectedUjianId;
  JadwalMapelNilaiItem? get selectedJadwal => _selectedJadwal;

  UjianItem? get currentUjian {
    if (daftarUjian.isEmpty) return null;
    if (_selectedUjianId != null) {
      final matched = daftarUjian.where((u) => u.id == _selectedUjianId);
      if (matched.isNotEmpty) return matched.first;
    }
    return daftarUjian.firstWhere(
      (u) => u.isActive,
      orElse: () => daftarUjian.first,
    );
  }

  RuanganNilaiItem? get currentRuangan {
    if (_selectedRuanganId == null || daftarRuangan.isEmpty) return null;
    try {
      return daftarRuangan.firstWhere((r) => r.id == _selectedRuanganId);
    } catch (_) {
      return daftarRuangan.firstOrNull;
    }
  }

  bool get isWaliRuangan => _mapelJadwalData?.isWaliRuangan ?? false;
  String get selectedRuanganNama => _mapelJadwalData?.selectedRuanganNama ?? '';
  String get namaLevel => _mapelJadwalData?.namaLevel ?? '';

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get canEdit => _canEdit;
  bool get isReadOnly => _isReadOnly;
  String? get readOnlyReason => _readOnlyReason;
  String? get errorMessage => _errorMessage;

  // Compatibility getter for older references
  List<UjianItem> get ujianList => daftarUjian;
  UjianItem? get selectedUjian => currentUjian;

  Future<void> fetchMapelJadwal({int? ruanganId, int? ujianId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rId = ruanganId ?? _selectedRuanganId;
      final uId =
          ujianId ?? (_hasExplicitUjianSelection ? _selectedUjianId : null);
      final res = await _repo.getMapelJadwal(ruanganId: rId, ujianId: uId);
      _mapelJadwalData = res;

      _selectedRuanganId = res.selectedRuanganId;
      final activeUjian = res.daftarUjian.where((u) => u.isActive).firstOrNull;
      _selectedUjianId = _hasExplicitUjianSelection
          ? res.selectedUjianId
          : (activeUjian?.id ?? res.selectedUjianId);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectRuangan(int ruanganId) async {
    if (_selectedRuanganId == ruanganId) return;
    _selectedRuanganId = ruanganId;
    _selectedUjianId = null;
    _hasExplicitUjianSelection = false;
    notifyListeners();
    await fetchMapelJadwal(ruanganId: ruanganId);
  }

  Future<void> selectUjian(int ujianId) async {
    if (_selectedUjianId == ujianId && _hasExplicitUjianSelection) return;
    _selectedUjianId = ujianId;
    _hasExplicitUjianSelection = true;
    notifyListeners();
    await fetchMapelJadwal(ruanganId: _selectedRuanganId, ujianId: ujianId);
  }

  void setSelectedJadwal(JadwalMapelNilaiItem? jadwal) {
    _selectedJadwal = jadwal;
    notifyListeners();
  }

  Future<void> fetchInputData({
    required int ruanganId,
    required int ujianId,
    int? jadwalUjianId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getInputData(
        ujianId: ujianId,
        ruanganId: ruanganId,
        jadwalUjianId: jadwalUjianId,
      );
      _muridNilaiList = res.murids;
      _canEdit = res.canEdit;
      _isReadOnly = res.isReadOnly;
      _readOnlyReason = res.readOnlyReason;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateScore(int muridId, double? value, {bool notify = false}) {
    final index = _muridNilaiList.indexWhere((m) => m.muridId == muridId);
    if (index != -1) {
      _muridNilaiList[index].nilai = value;
      if (notify) {
        notifyListeners();
      }
    }
  }

  void updateCatatan(int muridId, String? catatan, {bool notify = true}) {
    final index = _muridNilaiList.indexWhere((m) => m.muridId == muridId);
    if (index != -1) {
      final trimmed = catatan?.trim();
      _muridNilaiList[index].catatan =
          (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
      if (notify) {
        notifyListeners();
      }
    }
  }

  Future<bool> simpanNilai({
    required int ruanganId,
    required int ujianId,
    int? jadwalUjianId,
    required String action,
  }) async {
    if (_isReadOnly || !_canEdit) {
      _errorMessage = _readOnlyReason ?? 'Pada ujian IMNI, Wali Ruangan hanya memiliki akses membaca nilai.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();

    final Map<String, double> scores = {};
    final Map<String, String?> catatanMap = {};
    for (var m in _muridNilaiList) {
      if (m.nilai != null && !m.isLocked) {
        scores[m.muridId.toString()] = m.nilai!;
        catatanMap[m.muridId.toString()] = m.catatan;
      }
    }

    try {
      final success = await _repo.simpanNilai(
        ujianId: ujianId,
        ruanganId: ruanganId,
        jadwalUjianId: jadwalUjianId,
        action: action,
        nilaiMap: scores,
        catatanMap: catatanMap,
      );
      if (success) {
        HapticHelper.confirmSuccess();
        await fetchInputData(
          ruanganId: ruanganId,
          ujianId: ujianId,
          jadwalUjianId: jadwalUjianId,
        );
        // Refresh overview jadwal progress
        await fetchMapelJadwal(ruanganId: ruanganId, ujianId: ujianId);
      }
      return success;
    } catch (e) {
      HapticHelper.warning();
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> fetchLeger({
    required int ruanganId,
    required int ujianId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _legerData = await _repo.getLeger(ujianId: ujianId, ruanganId: ruanganId);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> beriDispensasi({
    required int ujianId,
    required int muridId,
    required int ruanganId,
    int? jadwalUjianId,
    String? alasanIzin,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _repo.beriDispensasi(
        ujianId: ujianId,
        muridId: muridId,
        alasanIzin: alasanIzin,
      );
      if (success) {
        HapticHelper.confirmSuccess();
        await fetchInputData(
          ujianId: ujianId,
          ruanganId: ruanganId,
          jadwalUjianId: jadwalUjianId,
        );
      }
      return success;
    } catch (e) {
      HapticHelper.warning();
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> batalkanDispensasi({
    required int ujianId,
    required int muridId,
    required int ruanganId,
    int? jadwalUjianId,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _repo.batalkanDispensasi(
        ujianId: ujianId,
        muridId: muridId,
      );
      if (success) {
        HapticHelper.confirmSuccess();
        await fetchInputData(
          ujianId: ujianId,
          ruanganId: ruanganId,
          jadwalUjianId: jadwalUjianId,
        );
      }
      return success;
    } catch (e) {
      HapticHelper.warning();
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Compatibility method
  Future<void> fetchUjianList({int? ruanganId}) async {
    await fetchMapelJadwal(ruanganId: ruanganId);
  }

  void reset() {
    _mapelJadwalData = null;
    _muridNilaiList = [];
    _legerData = null;
    _selectedRuanganId = null;
    _selectedUjianId = null;
    _hasExplicitUjianSelection = false;
    _selectedJadwal = null;
    _isLoading = false;
    _isSaving = false;
    _canEdit = true;
    _isReadOnly = false;
    _readOnlyReason = null;
    _errorMessage = null;
    notifyListeners();
  }
}
