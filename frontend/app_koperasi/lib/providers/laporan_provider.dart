import 'package:flutter/material.dart';
import '../data/models/laporan_koperasi_model.dart';
import '../data/repositories/laporan_repository.dart';

class LaporanProvider extends ChangeNotifier {
  final LaporanRepository _repo = LaporanRepository();

  bool _isLoading = false;
  String? _errorMessage;
  LaporanKoperasiModel? _laporan;
  String _periodeType = 'bulan'; // hari | bulan | custom

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  LaporanKoperasiModel? get laporan => _laporan;
  String get periodeType => _periodeType;

  void reset() {
    _laporan = null;
    _periodeType = 'bulan';
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchLaporan({
    String? periodeType,
    String? tanggal,
    String? bulan,
    String? tanggalMulai,
    String? tanggalAkhir,
  }) async {
    if (periodeType != null) _periodeType = periodeType;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _laporan = await _repo.getLaporan(
        periodeType: _periodeType,
        tanggal: tanggal,
        bulan: bulan,
        tanggalMulai: tanggalMulai,
        tanggalAkhir: tanggalAkhir,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
