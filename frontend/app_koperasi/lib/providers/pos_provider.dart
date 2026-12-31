import 'package:flutter/material.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/kategori_produk_model.dart';
import '../data/models/paket_koperasi_model.dart';
import '../data/models/pelanggan_koperasi_model.dart';
import '../data/models/penjualan_koperasi_model.dart';
import '../data/models/produk_koperasi_model.dart';
import '../data/repositories/pos_repository.dart';

class PosProvider extends ChangeNotifier {
  final PosRepository _repo = PosRepository();

  bool _isLoadingKatalog = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<KategoriProdukModel> _kategoris = [];
  List<ProdukKoperasiModel> _produks = [];
  List<PaketKoperasiModel> _pakets = [];
  List<PaketKoperasiModel> _paketRekomendasi = [];

  // Filter Katalog
  String _searchQuery = '';
  int? _selectedKategoriId;
  int _itemTypeTab = 0; // 0: Semua, 1: Produk, 2: Paket Bundling

  // Pelanggan Aktif
  String _jenisPelanggan = 'Umum'; // Umum | Murid | Ustadz
  PelangganKoperasiModel? _selectedPelanggan;
  String _namaPelangganUmum = '';

  // Keranjang Belanja
  final List<CartItemModel> _cart = [];
  double _diskonGlobal = 0;
  String _metodePembayaran = 'Tunai';
  String _catatan = '';

  bool get isLoadingKatalog => _isLoadingKatalog;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<KategoriProdukModel> get kategoris => _kategoris;
  List<ProdukKoperasiModel> get produks => _produks;
  List<PaketKoperasiModel> get pakets => _pakets;
  List<PaketKoperasiModel> get paketRekomendasi => _paketRekomendasi;

  String get searchQuery => _searchQuery;
  int? get selectedKategoriId => _selectedKategoriId;
  int get itemTypeTab => _itemTypeTab;

  String get jenisPelanggan => _jenisPelanggan;
  PelangganKoperasiModel? get selectedPelanggan => _selectedPelanggan;
  String get namaPelangganUmum => _namaPelangganUmum;

  List<CartItemModel> get cart => List.unmodifiable(_cart);
  double get diskonGlobal => _diskonGlobal;
  String get metodePembayaran => _metodePembayaran;
  String get catatan => _catatan;

  int get totalQty => _cart.fold(0, (sum, item) => sum + item.jumlah);
  double get subtotal =>
      _cart.fold(0.0, (sum, item) => sum + item.subtotalBersih);
  double get totalAkhir =>
      (subtotal - _diskonGlobal).clamp(0, double.infinity);

  bool get canUsePotongTabungan =>
      (_jenisPelanggan == 'Murid' || _jenisPelanggan == 'Ustadz') &&
      _selectedPelanggan != null &&
      _selectedPelanggan!.adaTabungan;

  bool get isSaldoTabunganCukup =>
      canUsePotongTabungan && _selectedPelanggan!.saldoTabungan >= totalAkhir;

  List<ProdukKoperasiModel> get filteredProduks {
    if (_itemTypeTab == 2) return [];
    final q = _searchQuery.trim().toLowerCase();
    return _produks.where((p) {
      if (_selectedKategoriId != null && p.kategoriId != _selectedKategoriId) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.namaProduk.toLowerCase().contains(q) ||
          p.kodeProduk.toLowerCase().contains(q) ||
          p.kategori.toLowerCase().contains(q);
    }).toList();
  }

  List<PaketKoperasiModel> get filteredPakets {
    if (_itemTypeTab == 1) return [];
    final q = _searchQuery.trim().toLowerCase();
    return _pakets.where((pkt) {
      if (q.isEmpty) return true;
      return pkt.namaPaket.toLowerCase().contains(q) ||
          pkt.kodePaket.toLowerCase().contains(q) ||
          pkt.levelNama.toLowerCase().contains(q);
    }).toList();
  }

  void reset() {
    _kategoris = [];
    _produks = [];
    _pakets = [];
    _paketRekomendasi = [];
    _searchQuery = '';
    _selectedKategoriId = null;
    _itemTypeTab = 0;
    clearTransaction();
  }

  void clearTransaction() {
    _cart.clear();
    _jenisPelanggan = 'Umum';
    _selectedPelanggan = null;
    _namaPelangganUmum = '';
    _paketRekomendasi = [];
    _diskonGlobal = 0;
    _metodePembayaran = 'Tunai';
    _catatan = '';
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchKatalog() async {
    _isLoadingKatalog = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.getKatalog();
      _kategoris = res.kategoris;
      _produks = res.produks;
      _pakets = res.pakets;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingKatalog = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedKategori(int? kategoriId) {
    _selectedKategoriId = kategoriId;
    notifyListeners();
  }

  void setItemTypeTab(int index) {
    _itemTypeTab = index;
    notifyListeners();
  }

  void setPelangganUmum([String nama = '']) {
    _jenisPelanggan = 'Umum';
    _selectedPelanggan = null;
    _namaPelangganUmum = nama;
    _paketRekomendasi = [];
    if (_metodePembayaran == 'Potong_Tabungan') {
      _metodePembayaran = 'Tunai';
    }
    notifyListeners();
  }

  Future<void> selectPelanggan(PelangganKoperasiModel pelanggan) async {
    _jenisPelanggan = pelanggan.tipe;
    _selectedPelanggan = pelanggan;
    _namaPelangganUmum = '';
    _paketRekomendasi = [];
    if (_metodePembayaran == 'Potong_Tabungan' && !pelanggan.adaTabungan) {
      _metodePembayaran = 'Tunai';
    }
    notifyListeners();

    if (pelanggan.tipe == 'Murid' && pelanggan.levelId != null) {
      _paketRekomendasi = await _repo.getPaketRekomendasi(pelanggan.levelId!);
      notifyListeners();
    }
  }

  Future<List<PelangganKoperasiModel>> cariPelanggan(
    String tipe,
    String query,
  ) {
    return _repo.cariPelanggan(tipe: tipe, query: query);
  }

  int qtyInCart(String tipe, int itemId) {
    final idx = _cart.indexWhere(
      (c) => c.tipe == tipe && c.itemId == itemId,
    );
    return idx == -1 ? 0 : _cart[idx].jumlah;
  }

  String? addProdukToCart(ProdukKoperasiModel p) {
    if (p.stok <= 0) return 'Stok "${p.namaProduk}" habis.';
    final idx = _cart.indexWhere(
      (c) => c.tipe == 'Produk' && c.itemId == p.id,
    );
    if (idx != -1) {
      if (_cart[idx].jumlah >= p.stok) {
        return 'Jumlah melebihi stok tersedia (${p.stok} ${p.satuan}).';
      }
      _cart[idx].jumlah += 1;
    } else {
      _cart.add(
        CartItemModel(
          tipe: 'Produk',
          itemId: p.id,
          kode: p.kodeProduk,
          nama: p.namaProduk,
          satuan: p.satuan,
          hargaJual: p.hargaJual,
          maxStok: p.stok,
          fotoUrl: p.fotoUrl,
        ),
      );
    }
    notifyListeners();
    return null;
  }

  String? addPaketToCart(PaketKoperasiModel pkt) {
    if (pkt.stokTersedia <= 0) {
      return 'Stok komponen paket "${pkt.namaPaket}" tidak tersedia.';
    }
    final idx = _cart.indexWhere(
      (c) => c.tipe == 'Paket_Bundling' && c.itemId == pkt.id,
    );
    if (idx != -1) {
      if (_cart[idx].jumlah >= pkt.stokTersedia) {
        return 'Stok paket maksimal tersedia ${pkt.stokTersedia} paket.';
      }
      _cart[idx].jumlah += 1;
    } else {
      _cart.add(
        CartItemModel(
          tipe: 'Paket_Bundling',
          itemId: pkt.id,
          kode: pkt.kodePaket,
          nama: pkt.namaPaket,
          satuan: 'paket',
          hargaJual: pkt.hargaPaket,
          maxStok: pkt.stokTersedia,
          fotoUrl: pkt.fotoUrl,
        ),
      );
    }
    notifyListeners();
    return null;
  }

  Future<String?> scanAndAddBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return 'Kode barcode kosong.';

    // 1. Cek cepat di cache lokal katalog
    final localProdIdx = _produks.indexWhere(
      (p) => p.kodeProduk.toLowerCase() == code.toLowerCase(),
    );
    if (localProdIdx != -1) {
      final err = addProdukToCart(_produks[localProdIdx]);
      return err ?? 'OK:${_produks[localProdIdx].namaProduk}';
    }

    final localPktIdx = _pakets.indexWhere(
      (p) => p.kodePaket.toLowerCase() == code.toLowerCase(),
    );
    if (localPktIdx != -1) {
      final err = addPaketToCart(_pakets[localPktIdx]);
      return err ?? 'OK:${_pakets[localPktIdx].namaPaket}';
    }

    // 2. Fallback lookup ke server API
    try {
      final found = await _repo.cariBarcode(code);
      if (found.stok <= 0) {
        return 'Stok "${found.nama}" habis.';
      }
      final idx = _cart.indexWhere(
        (c) => c.tipe == found.tipe && c.itemId == found.id,
      );
      if (idx != -1) {
        if (_cart[idx].jumlah >= found.stok) {
          return 'Jumlah melebihi stok tersedia (${found.stok}).';
        }
        _cart[idx].jumlah += 1;
      } else {
        _cart.add(
          CartItemModel(
            tipe: found.tipe,
            itemId: found.id,
            kode: found.kode,
            nama: found.nama,
            satuan: found.satuan,
            hargaJual: found.hargaJual,
            maxStok: found.stok,
            fotoUrl: found.fotoUrl,
          ),
        );
      }
      notifyListeners();
      return 'OK:${found.nama}';
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  void incrementCartItem(String uniqueKey) {
    final idx = _cart.indexWhere((c) => c.uniqueKey == uniqueKey);
    if (idx != -1 && _cart[idx].jumlah < _cart[idx].maxStok) {
      _cart[idx].jumlah += 1;
      notifyListeners();
    }
  }

  void decrementCartItem(String uniqueKey) {
    final idx = _cart.indexWhere((c) => c.uniqueKey == uniqueKey);
    if (idx != -1) {
      if (_cart[idx].jumlah > 1) {
        _cart[idx].jumlah -= 1;
      } else {
        _cart.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void removeCartItem(String uniqueKey) {
    _cart.removeWhere((c) => c.uniqueKey == uniqueKey);
    notifyListeners();
  }

  void setDiskonGlobal(double value) {
    _diskonGlobal = value.clamp(0, subtotal);
    notifyListeners();
  }

  void setMetodePembayaran(String metode) {
    _metodePembayaran = metode;
    notifyListeners();
  }

  void setCatatan(String note) {
    _catatan = note;
  }

  Future<PenjualanKoperasiModel?> submitCheckout({
    required double nominalBayar,
    String? catatanOverride,
  }) async {
    if (_isSubmitting) return null;
    if (_cart.isEmpty) {
      _errorMessage = 'Keranjang belanja masih kosong.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = <String, dynamic>{
        'jenis_pelanggan': _jenisPelanggan,
        if (_jenisPelanggan == 'Murid') 'murid_id': _selectedPelanggan?.id,
        if (_jenisPelanggan == 'Ustadz') 'ustadz_id': _selectedPelanggan?.id,
        if (_jenisPelanggan == 'Umum' && _namaPelangganUmum.trim().isNotEmpty)
          'nama_pelanggan_umum': _namaPelangganUmum.trim(),
        'metode_pembayaran': _metodePembayaran,
        'nominal_bayar': nominalBayar,
        'diskon': _diskonGlobal,
        'catatan': (catatanOverride ?? _catatan).trim().isEmpty
            ? null
            : (catatanOverride ?? _catatan).trim(),
        'items': _cart.map((c) => c.toCheckoutJson()).toList(),
      };

      final nota = await _repo.checkout(payload);
      clearTransaction();
      // Refresh stok katalog di background agar selalu akurat
      fetchKatalog();
      return nota;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
