import 'package:flutter/material.dart';
import '../data/models/penjualan_koperasi_model.dart';
import '../data/repositories/transaksi_repository.dart';

class TransaksiProvider extends ChangeNotifier {
  final TransaksiRepository _repo = TransaksiRepository();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<PenjualanKoperasiModel> _items = [];
  double _totalOmzet = 0;
  int _totalTrx = 0;
  double _totalHutangAktif = 0;
  int _countHutangAktif = 0;

  int _filterTab = 0; // 0: Semua, 1: Piutang (Belum_Lunas), 2: Dibatalkan
  String _search = '';

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<PenjualanKoperasiModel> get items => _items;
  double get totalOmzet => _totalOmzet;
  int get totalTrx => _totalTrx;
  double get totalHutangAktif => _totalHutangAktif;
  int get countHutangAktif => _countHutangAktif;
  int get filterTab => _filterTab;
  String get search => _search;

  void reset() {
    _items = [];
    _totalOmzet = 0;
    _totalTrx = 0;
    _totalHutangAktif = 0;
    _countHutangAktif = 0;
    _filterTab = 0;
    _search = '';
    _errorMessage = null;
    notifyListeners();
  }

  void setFilterTab(int tab) {
    _filterTab = tab;
    fetchTransaksi();
  }

  void setSearch(String value) {
    _search = value;
    fetchTransaksi();
  }

  Future<void> fetchTransaksi() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      String? statusPembayaran;
      String? status;
      if (_filterTab == 1) {
        status = 'Selesai';
        statusPembayaran = 'Belum_Lunas';
      } else if (_filterTab == 2) {
        status = 'Dibatalkan';
      }

      final res = await _repo.getTransaksiList(
        search: _search,
        statusPembayaran: statusPembayaran,
        status: status,
      );
      _items = res.items;
      _totalOmzet = res.totalOmzet;
      _totalTrx = res.totalTrx;
      _totalHutangAktif = res.totalHutangAktif;
      _countHutangAktif = res.countHutangAktif;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PenjualanKoperasiModel?> fetchDetail(int id) async {
    try {
      return await _repo.getDetail(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> lunasiHutang({
    required int id,
    required String metodePelunasan,
    double? nominalBayar,
    String? catatanPelunasan,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.lunasiHutang(
        id: id,
        metodePelunasan: metodePelunasan,
        nominalBayar: nominalBayar,
        catatanPelunasan: catatanPelunasan,
      );
      await fetchTransaksi();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> batalTransaksi({
    required int id,
    required String alasan,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.batalTransaksi(id: id, alasan: alasan);
      await fetchTransaksi();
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
