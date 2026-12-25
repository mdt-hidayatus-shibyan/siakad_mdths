import 'package:flutter/material.dart';
import '../core/utils/date_helper.dart';
import '../data/models/presensi_model.dart';
import '../data/repositories/presensi_repository.dart';

class PresensiProvider extends ChangeNotifier {
  final PresensiRepository _repo = PresensiRepository();

  bool _isLoading = false;
  String? _errorMessage;
  RekapPresensiAnakModel? _rekapPresensi;
  int? _loadedAnakId;
  int? _loadingAnakId;
  DateTime _selectedDate = DateTime.now();
  bool _isFilterSemua = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RekapPresensiAnakModel? get rekapPresensi => _rekapPresensi;
  int? get loadedAnakId => _loadedAnakId;
  List<RiwayatPresensiItem> get riwayat => _rekapPresensi?.riwayat ?? [];
  DateTime get selectedDate => _selectedDate;
  bool get isFilterSemua => _isFilterSemua;

  void setSelectedDate(DateTime date, int anakId) {
    _selectedDate = date;
    _isFilterSemua = false;
    fetchPresensi(anakId, force: true);
  }

  void setFilterSemua(int anakId) {
    _isFilterSemua = true;
    fetchPresensi(anakId, force: true);
  }

  Future<void> fetchPresensi(int anakId, {bool force = false}) async {
    if (!force && _loadedAnakId == anakId && _rekapPresensi != null) {
      return;
    }
    if (!force && _isLoading && _loadingAnakId == anakId) {
      return;
    }

    _isLoading = true;
    _loadingAnakId = anakId;
    _errorMessage = null;
    notifyListeners();

    try {
      final dateStr = !_isFilterSemua ? DateHelper.toYmd(_selectedDate) : null;
      final res = await _repo.getPresensiAnak(anakId, tanggal: dateStr);
      _rekapPresensi = res;
      _loadedAnakId = anakId;
    } catch (e) {
      _errorMessage = 'Gagal memuat presensi: $e';
    } finally {
      _isLoading = false;
      _loadingAnakId = null;
      notifyListeners();
    }
  }

  void reset() {
    _isLoading = false;
    _errorMessage = null;
    _rekapPresensi = null;
    _loadedAnakId = null;
    _loadingAnakId = null;
    _selectedDate = DateTime.now();
    _isFilterSemua = false;
    notifyListeners();
  }
}
