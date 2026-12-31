class CartItemModel {
  final String tipe; // 'Produk' atau 'Paket_Bundling'
  final int itemId;
  final String kode;
  final String nama;
  final String satuan;
  final double hargaJual;
  final int maxStok;
  final String? fotoUrl;
  int jumlah;
  double diskonItem;

  CartItemModel({
    required this.tipe,
    required this.itemId,
    required this.kode,
    required this.nama,
    required this.satuan,
    required this.hargaJual,
    required this.maxStok,
    this.fotoUrl,
    this.jumlah = 1,
    this.diskonItem = 0,
  });

  String get uniqueKey => '${tipe}_$itemId';
  double get subtotalKotor => hargaJual * jumlah;
  double get subtotalBersih => (subtotalKotor - diskonItem).clamp(0, double.infinity);

  Map<String, dynamic> toCheckoutJson() {
    return {
      'tipe': tipe,
      if (tipe == 'Produk') 'produk_id': itemId,
      if (tipe == 'Paket_Bundling') 'paket_id': itemId,
      'jumlah': jumlah,
      'harga_jual': hargaJual,
      'diskon_item': diskonItem,
    };
  }
}
