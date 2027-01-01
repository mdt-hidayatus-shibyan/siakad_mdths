import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../data/models/produk_koperasi_model.dart';
import '../../../providers/produk_provider.dart';
import '../pos/barcode_scanner_screen.dart';

class FormProdukScreen extends StatefulWidget {
  final ProdukKoperasiModel? produk;
  const FormProdukScreen({super.key, this.produk});

  @override
  State<FormProdukScreen> createState() => _FormProdukScreenState();
}

class _FormProdukScreenState extends State<FormProdukScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _satuanCtrl = TextEditingController(text: 'pcs');
  final _hargaBeliCtrl = TextEditingController();
  final _hargaJualCtrl = TextEditingController();
  final _stokCtrl = TextEditingController(text: '0');
  final _stokMinCtrl = TextEditingController(text: '5');
  final _ketCtrl = TextEditingController();

  int? _kategoriId;
  String _status = 'Aktif';
  String? _fotoPath;

  bool get _isEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    if (p != null) {
      _kategoriId = p.kategoriId;
      _kodeCtrl.text = p.kodeProduk;
      _namaCtrl.text = p.namaProduk;
      _satuanCtrl.text = p.satuan;
      _hargaBeliCtrl.text = p.hargaBeli.round().toString();
      _hargaJualCtrl.text = p.hargaJual.round().toString();
      _stokCtrl.text = p.stok.toString();
      _stokMinCtrl.text = p.stokMinimum.toString();
      _ketCtrl.text = p.keterangan ?? '';
      _status = p.status;
    } else {
      final cats = context.read<ProdukProvider>().kategoris;
      if (cats.isNotEmpty) _kategoriId = cats.first.id;
    }
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    _satuanCtrl.dispose();
    _hargaBeliCtrl.dispose();
    _hargaJualCtrl.dispose();
    _stokCtrl.dispose();
    _stokMinCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (file != null) {
      setState(() => _fotoPath = file.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _kategoriId == null) return;
    final ok = await context.read<ProdukProvider>().saveProduk(
      id: widget.produk?.id,
      kategoriId: _kategoriId!,
      kodeProduk: _kodeCtrl.text,
      namaProduk: _namaCtrl.text,
      satuan: _satuanCtrl.text,
      hargaBeli: CurrencyHelper.parseInput(_hargaBeliCtrl.text),
      hargaJual: CurrencyHelper.parseInput(_hargaJualCtrl.text),
      stok: _isEdit ? null : (int.tryParse(_stokCtrl.text.trim()) ?? 0),
      stokMinimum: int.tryParse(_stokMinCtrl.text.trim()) ?? 5,
      status: _status,
      keterangan: _ketCtrl.text,
      fotoPath: _fotoPath,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ProdukProvider>().errorMessage ??
                'Gagal menyimpan produk.',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProdukProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Produk' : 'Tambah Produk Baru',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ResponsiveCenter(
        maxWidth: 760,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _kategoriId,
              decoration: const InputDecoration(labelText: 'Kategori Produk'),
              items: prov.kategoris
                  .map(
                    (k) => DropdownMenuItem(
                      value: k.id,
                      child: Text(k.namaKategori),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _kategoriId = v),
              validator: (v) => v == null ? 'Pilih kategori produk' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kodeCtrl,
              decoration: InputDecoration(
                labelText: 'Kode Barcode / SKU (Kosongkan = Auto)',
                suffixIcon: IconButton(
                  tooltip: 'Scan Barcode',
                  onPressed: () async {
                    final code = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BarcodeScannerScreen(
                          title: 'Scan Barcode Kemasan Produk',
                        ),
                      ),
                    );
                    if (code != null && code.isNotEmpty) {
                      _kodeCtrl.text = code;
                    }
                  },
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _satuanCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Satuan (pcs/jilid/stel)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                      DropdownMenuItem(
                        value: 'Nonaktif',
                        child: Text('Nonaktif'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _status = v ?? 'Aktif'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hargaBeliCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Beli / HPP (Rp)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _hargaJualCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Jual (Rp)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (!_isEdit) ...[
                  Expanded(
                    child: TextFormField(
                      controller: _stokCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stok Awal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: TextFormField(
                    controller: _stokMinCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stok Minimum Alert',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ketCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Keterangan (Opsional)',
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(
                _fotoPath == null
                    ? 'Pilih Foto Produk (Opsional)'
                    : 'Foto Dipilih: ${_fotoPath!.split(RegExp(r'[\\/]')).last}',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: prov.isSubmitting ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              child: Text(
                prov.isSubmitting
                    ? 'Menyimpan...'
                    : (_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
