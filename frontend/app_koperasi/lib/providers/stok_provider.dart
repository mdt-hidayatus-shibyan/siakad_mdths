import 'package:flutter/material.dart';
import '../data/models/mutasi_stok_model.dart';
import '../data/repositories/stok_repository.dart';

class StokProvider extends ChangeNotifier {
  final StokRepository _repo = StokRepository();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  List<MutasiStokModel> _mutasis = [];
  String? _jenisFilter;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<MutasiStokModel> get mutasis => _mutasis;
  String? get jenisFilter => _jenisFilter;

  void reset() {
    _mutasis = [];
    _jenisFilter = null;
    _errorMessage = null;
    notifyListeners();
  }

  void setJenisFilter(String? jenis) {
    _jenisFilter = jenis;
    fetchMutasi();
  }

  Future<void> fetchMutasi({int? produkId, String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _mutasis = await _repo.getMutasi(
        produkId: produkId,
        jenisMutasi: _jenisFilter,
        search: search,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> submitRestock({
    required int produkId,
    required int jumlah,
    double? hargaBeli,
    String? referensi,
    required String keterangan,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.restock(
        produkId: produkId,
        jumlah: jumlah,
        hargaBeli: hargaBeli,
        referensi: referensi,
        keterangan: keterangan,
      );
      await fetchMutasi();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> submitOpname({
    required int produkId,
    required int stokFisik,
    required String keterangan,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.opname(
        produkId: produkId,
        stokFisik: stokFisik,
        keterangan: keterangan,
      );
      await fetchMutasi();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
