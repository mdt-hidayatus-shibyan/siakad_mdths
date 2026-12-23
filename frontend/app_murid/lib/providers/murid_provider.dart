import 'package:flutter/material.dart';
import '../data/models/anak_model.dart';
import '../data/models/pelanggaran_model.dart';
import '../data/repositories/murid_repository.dart';

class MuridProvider extends ChangeNotifier {
  final MuridRepository _repo = MuridRepository();

  bool _isLoadingDetail = false;
  bool _isLoadingPelanggaran = false;
  String? _errorMessage;

  final Map<int, AnakModel> _detailAnakMap = {};
  final Map<int, RekapPelanggaranAnakModel> _pelanggaranMap = {};
  int? _loadedAnakId;

  bool get isLoadingDetail => _isLoadingDetail;
  bool get isLoadingPelanggaran => _isLoadingPelanggaran;
  String? get errorMessage => _errorMessage;

  AnakModel? get detailAnak =>
      _loadedAnakId != null ? _detailAnakMap[_loadedAnakId] : null;
  RekapPelanggaranAnakModel? get rekapPelanggaran =>
      _loadedAnakId != null ? _pelanggaranMap[_loadedAnakId] : null;

  AnakModel? getDetailFor(int anakId) => _detailAnakMap[anakId];
  RekapPelanggaranAnakModel? getPelanggaranFor(int anakId) =>
      _pelanggaranMap[anakId];

  Future<void> fetchDetailAnak(int anakId, {bool force = false}) async {
    if (!force && _detailAnakMap.containsKey(anakId)) {
      _loadedAnakId = anakId;
      notifyListeners();
      return;
    }

    _isLoadingDetail = true;
    _loadedAnakId = anakId;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getDetailAnak(anakId);
      if (res != null) {
        _detailAnakMap[anakId] = res;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat biodata murid: $e';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> fetchPelanggaranAnak(int anakId, {bool force = false}) async {
    if (!force && _pelanggaranMap.containsKey(anakId)) {
      _loadedAnakId = anakId;
      notifyListeners();
      return;
    }

    _isLoadingPelanggaran = true;
    _loadedAnakId = anakId;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getPelanggaranAnak(anakId);
      if (res != null) {
        _pelanggaranMap[anakId] = res;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat buku kasus: $e';
    } finally {
      _isLoadingPelanggaran = false;
      notifyListeners();
    }
  }

  void reset() {
    _isLoadingDetail = false;
    _isLoadingPelanggaran = false;
    _errorMessage = null;
    _detailAnakMap.clear();
    _pelanggaranMap.clear();
    _loadedAnakId = null;
    notifyListeners();
  }
}
