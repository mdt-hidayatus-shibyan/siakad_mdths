import 'package:flutter/material.dart';
import '../data/models/murid_model.dart';
import '../data/repositories/murid_repository.dart';

class MuridProvider extends ChangeNotifier {
  final MuridRepository _repo = MuridRepository();

  List<MuridModel> _muridList = [];
  String _namaRuangan = 'Ruangan Binaan';
  String? _level;
  String? _waliRuangan;
  bool _isLoading = false;
  String? _errorMessage;

  List<MuridModel> get muridList => _muridList;
  String get namaRuangan => _namaRuangan;
  String? get level => _level;
  String? get waliRuangan => _waliRuangan;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalAktif => _muridList.where((m) => m.isAktif).length;
  int get totalTidakAktif => _muridList.where((m) => !m.isAktif).length;
  int get totalPutra =>
      _muridList.where((m) => m.jenisKelamin.toUpperCase() == 'L').length;
  int get totalPutri =>
      _muridList.where((m) => m.jenisKelamin.toUpperCase() == 'P').length;
  int get totalYatim => _muridList.where((m) => m.isYatim).length;

  Future<void> fetchMuridRuangan({int? ruanganId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getMuridRuangan(ruanganId: ruanganId);
      _namaRuangan = res.namaRuangan;
      _level = res.level;
      _waliRuangan = res.waliRuangan;
      _muridList = res.murids;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _muridList = [];
    _namaRuangan = 'Ruangan Binaan';
    _level = null;
    _waliRuangan = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
