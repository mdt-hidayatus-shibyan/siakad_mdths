import 'package:flutter/material.dart';
import '../data/models/pembelian_koperasi_model.dart';
import '../data/repositories/pembelian_repository.dart';

class PembelianProvider extends ChangeNotifier {
  final PembelianRepository _repo = PembelianRepository();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<PembelianKoperasiModel> _items = [];
  double _totalBelanjaBulanIni = 0;
  double _totalHutangSupplier = 0;
  int _countHutangSupplier = 0;

  int _filterTab = 0; // 0: Semua, 1: Hutang Tempo, 2: Dibatalkan
  String _search = '';

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<PembelianKoperasiModel> get items => _items;
  double get totalBelanjaBulanIni => _totalBelanjaBulanIni;
  double get totalHutangSupplier => _totalHutangSupplier;
  int get countHutangSupplier => _countHutangSupplier;
  int get filterTab => _filterTab;
  String get search => _search;

  void reset() {
    _items = [];
    _totalBelanjaBulanIni = 0;
    _totalHutangSupplier = 0;
    _countHutangSupplier = 0;
    _filterTab = 0;
    _search = '';
    _errorMessage = null;
    notifyListeners();
  }

  void setFilterTab(int tab) {
    _filterTab = tab;
    fetchList();
  }

  void setSearch(String value) {
    _search = value;
    fetchList();
  }

  Future<void> fetchList({String? search, String? statusPembayaran}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      String? resolvedStatusPembayaran = statusPembayaran;
      String? resolvedStatus;
      if (resolvedStatusPembayaran == null) {
        if (_filterTab == 1) {
          resolvedStatus = 'Selesai';
          resolvedStatusPembayaran = 'Belum_Lunas';
        } else if (_filterTab == 2) {
          resolvedStatus = 'Dibatalkan';
        }
      }

      final res = await _repo.getList(
        search: search ?? _search,
        statusPembayaran: resolvedStatusPembayaran,
        status: resolvedStatus,
      );
      _items = res.items;
      _totalBelanjaBulanIni = res.totalBelanjaBulanIni;
      _totalHutangSupplier = res.totalHutangSupplier;
      _countHutangSupplier = res.countHutangSupplier;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PembelianKoperasiModel?> fetchDetail(int id) async {
    try {
      return await _repo.getDetail(id);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<PembelianKoperasiModel?> createPembelian({
    required String supplier,
    String? nomorFakturSupplier,
    required String tanggal,
    required String metodePembayaran,
    double ongkir = 0,
    double diskon = 0,
    double nominalBayar = 0,
    String? tanggalJatuhTempo,
    bool updateHargaProduk = true,
    String? catatan,
    required List<Map<String, dynamic>> items,
    String? fotoFakturPath,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final pb = await _repo.createPembelian(
        supplier: supplier,
        nomorFakturSupplier: nomorFakturSupplier,
        tanggal: tanggal,
        metodePembayaran: metodePembayaran,
        ongkir: ongkir,
        diskon: diskon,
        nominalBayar: nominalBayar,
        tanggalJatuhTempo: tanggalJatuhTempo,
        updateHargaProduk: updateHargaProduk,
        catatan: catatan,
        items: items,
        fotoFakturPath: fotoFakturPath,
      );
      await fetchList();
      return pb;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<PembelianKoperasiModel?> updatePembelian({
    required int id,
    required String supplier,
    String? nomorFakturSupplier,
    required String tanggal,
    required String metodePembayaran,
    double ongkir = 0,
    double diskon = 0,
    double nominalBayar = 0,
    String? tanggalJatuhTempo,
    bool updateHargaProduk = true,
    String? catatan,
    required List<Map<String, dynamic>> items,
    String? fotoFakturPath,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final pb = await _repo.updatePembelian(
        id: id,
        supplier: supplier,
        nomorFakturSupplier: nomorFakturSupplier,
        tanggal: tanggal,
        metodePembayaran: metodePembayaran,
        ongkir: ongkir,
        diskon: diskon,
        nominalBayar: nominalBayar,
        tanggalJatuhTempo: tanggalJatuhTempo,
        updateHargaProduk: updateHargaProduk,
        catatan: catatan,
        items: items,
        fotoFakturPath: fotoFakturPath,
      );
      await fetchList();
      return pb;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> deletePembelian(int id) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.deletePembelian(id);
      await fetchList();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> lunasi({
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
      final msg = await _repo.lunasi(
        id: id,
        metodePelunasan: metodePelunasan,
        nominalBayar: nominalBayar,
        catatanPelunasan: catatanPelunasan,
      );
      await fetchList();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> batal({required int id, required String alasan}) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.batal(id: id, alasan: alasan);
      await fetchList();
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
