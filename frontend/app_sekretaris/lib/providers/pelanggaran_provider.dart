import 'package:flutter/material.dart';
import '../data/models/pelanggaran_model.dart';
import '../data/repositories/pelanggaran_repository.dart';

class PelanggaranProvider extends ChangeNotifier {
  final PelanggaranRepository _repo = PelanggaranRepository();

  LaporanPelanggaranModel? _laporan;
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedKategori = 'Semua';
  int? _selectedBulanHijriyahId;

  LaporanPelanggaranModel? get laporan => _laporan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedKategori => _selectedKategori;
  int? get selectedBulanHijriyahId => _selectedBulanHijriyahId;

  Future<void> fetchLaporan({bool force = false}) async {
    if (!force && _isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _laporan = await _repo.getLaporanPelanggaran(
        kategori: _selectedKategori,
        bulanHijriyahId: _selectedBulanHijriyahId,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setKategori(String kategori) {
    if (_selectedKategori == kategori) return;
    _selectedKategori = kategori;
    notifyListeners();
    fetchLaporan(force: true);
  }

  void setBulanHijriyah(int? bulanId) {
    if (_selectedBulanHijriyahId == bulanId) return;
    _selectedBulanHijriyahId = bulanId;
    notifyListeners();
    fetchLaporan(force: true);
  }

  void reset() {
    _laporan = null;
    _isLoading = false;
    _errorMessage = null;
    _selectedKategori = 'Semua';
    _selectedBulanHijriyahId = null;
    notifyListeners();
  }
}
