import 'package:flutter/material.dart';
import '../data/models/kategori_produk_model.dart';
import '../data/models/paket_koperasi_model.dart';
import '../data/models/produk_koperasi_model.dart';
import '../data/repositories/produk_repository.dart';

class ProdukProvider extends ChangeNotifier {
  final ProdukRepository _repo = ProdukRepository();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<KategoriProdukModel> _kategoris = [];
  List<ProdukKoperasiModel> _produks = [];
  List<PaketKoperasiModel> _pakets = [];

  String _search = '';
  int? _kategoriId;
  bool _onlyStokMenipis = false;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<KategoriProdukModel> get kategoris => _kategoris;
  List<ProdukKoperasiModel> get produks => _produks;
  List<PaketKoperasiModel> get pakets => _pakets;
  String get search => _search;
  int? get kategoriId => _kategoriId;
  bool get onlyStokMenipis => _onlyStokMenipis;

  void reset() {
    _kategoris = [];
    _produks = [];
    _pakets = [];
    _search = '';
    _kategoriId = null;
    _onlyStokMenipis = false;
    _errorMessage = null;
    notifyListeners();
  }

  void setFilter({String? search, int? kategoriId, bool? onlyStokMenipis}) {
    if (search != null) _search = search;
    if (kategoriId != null) {
      _kategoriId = kategoriId == -1 ? null : kategoriId;
    }
    if (onlyStokMenipis != null) _onlyStokMenipis = onlyStokMenipis;
    fetchProduks();
  }

  Future<void> fetchAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repo.getKategoris(),
        _repo.getProduks(
          kategoriId: _kategoriId,
          stokFilter: _onlyStokMenipis ? 'menipis' : null,
          search: _search,
        ),
        _repo.getPakets(),
      ]);
      _kategoris = results[0] as List<KategoriProdukModel>;
      _produks = results[1] as List<ProdukKoperasiModel>;
      _pakets = results[2] as List<PaketKoperasiModel>;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProduks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _produks = await _repo.getProduks(
        kategoriId: _kategoriId,
        stokFilter: _onlyStokMenipis ? 'menipis' : null,
        search: _search,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPakets() async {
    try {
      _pakets = await _repo.getPakets();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchKategoris() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _kategoris = await _repo.getKategoris();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> saveKategori({
    int? id,
    required String nama,
    String? keterangan,
    bool isActive = true,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = id == null
          ? await _repo.createKategori(
              nama,
              keterangan: keterangan,
              isActive: isActive,
            )
          : await _repo.updateKategori(
              id: id,
              nama: nama,
              keterangan: keterangan,
              isActive: isActive,
            );
      _kategoris = await _repo.getKategoris();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> toggleKategoriStatus(int id) async {
    try {
      final msg = await _repo.toggleKategoriStatus(id);
      _kategoris = await _repo.getKategoris();
      notifyListeners();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> deleteKategori(int id) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final msg = await _repo.deleteKategori(id);
      _kategoris = await _repo.getKategoris();
      return msg;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> saveProduk({
    int? id,
    required int kategoriId,
    String? kodeProduk,
    required String namaProduk,
    required String satuan,
    required double hargaBeli,
    required double hargaJual,
    int? stok,
    int stokMinimum = 5,
    String status = 'Aktif',
    String? keterangan,
    String? fotoPath,
  }) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.saveProduk(
        id: id,
        kategoriId: kategoriId,
        kodeProduk: kodeProduk,
        namaProduk: namaProduk,
        satuan: satuan,
        hargaBeli: hargaBeli,
        hargaJual: hargaJual,
        stok: stok,
        stokMinimum: stokMinimum,
        status: status,
        keterangan: keterangan,
        fotoPath: fotoPath,
      );
      await fetchProduks();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> toggleStatus(int id) async {
    try {
      await _repo.toggleProdukStatus(id);
      await fetchProduks();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
