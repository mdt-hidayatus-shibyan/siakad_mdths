import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../core/services/thermal_printer_service.dart';
import '../core/storage/storage_service.dart';
import '../data/models/penjualan_koperasi_model.dart';

class PrinterProvider extends ChangeNotifier {
  final ThermalPrinterService _service = ThermalPrinterService.instance;

  bool _isConnected = false;
  bool _isScanning = false;
  bool _isPrinting = false;
  String? _connectedMac;
  String? _connectedName;
  int _paperSizeMm = 58;
  bool _autoPrint = false;
  List<BluetoothInfo> _pairedDevices = [];
  String? _statusMessage;

  bool get isSupported => _service.isSupported;
  bool get isConnected => _isConnected;
  bool get isScanning => _isScanning;
  bool get isPrinting => _isPrinting;
  String? get connectedMac => _connectedMac;
  String? get connectedName => _connectedName;
  int get paperSizeMm => _paperSizeMm;
  bool get autoPrint => _autoPrint;
  List<BluetoothInfo> get pairedDevices => _pairedDevices;
  String? get statusMessage => _statusMessage;

  PrinterProvider() {
    _loadSavedConfig();
  }

  Future<void> _loadSavedConfig() async {
    _connectedMac = await StorageService.getPrinterMac();
    _connectedName = await StorageService.getPrinterName();
    _paperSizeMm = await StorageService.getPrinterPaperSize();
    _autoPrint = await StorageService.getPrinterAutoPrint();
    if (_service.isSupported) {
      _isConnected = await _service.isConnected;
    }
    notifyListeners();
  }

  Future<void> scanPairedDevices() async {
    _isScanning = true;
    _statusMessage = null;
    notifyListeners();
    try {
      if (!_service.isSupported) {
        _statusMessage = 'Printer Bluetooth hanya didukung pada perangkat Android.';
        _pairedDevices = [];
      } else {
        final btOn = await _service.isBluetoothEnabled;
        if (!btOn) {
          _statusMessage = 'Aktifkan Bluetooth di perangkat Anda terlebih dahulu.';
          _pairedDevices = [];
        } else {
          _pairedDevices = await _service.getPairedDevices();
          if (_pairedDevices.isEmpty) {
            _statusMessage =
                'Belum ada printer yang dipasangkan (paired) di pengaturan Bluetooth HP.';
          }
        }
      }
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<bool> connectDevice(BluetoothInfo device) async {
    _isScanning = true;
    _statusMessage = null;
    notifyListeners();
    try {
      final ok = await _service.connect(device.macAdress);
      _isConnected = ok;
      if (ok) {
        _connectedMac = device.macAdress;
        _connectedName = device.name;
        await StorageService.savePrinterConfig(
          macAddress: device.macAdress,
          name: device.name,
        );
        _statusMessage = 'Terhubung ke ${device.name}';
      } else {
        _statusMessage = 'Gagal menghubungkan ke ${device.name}';
      }
      return ok;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    await _service.disconnect();
    _isConnected = false;
    _statusMessage = 'Koneksi printer diputus.';
    notifyListeners();
  }

  Future<void> setPaperSize(int mm) async {
    _paperSizeMm = mm;
    await StorageService.savePrinterPaperSize(mm);
    notifyListeners();
  }

  Future<void> setAutoPrint(bool enabled) async {
    _autoPrint = enabled;
    await StorageService.savePrinterAutoPrint(enabled);
    notifyListeners();
  }

  Future<bool> testPrint() async {
    _isPrinting = true;
    notifyListeners();
    try {
      return await _service.printTest(paperSizeMm: _paperSizeMm);
    } finally {
      _isPrinting = false;
      notifyListeners();
    }
  }

  Future<bool> printNota(PenjualanKoperasiModel nota) async {
    _isPrinting = true;
    notifyListeners();
    try {
      return await _service.printStruk(nota, paperSizeMm: _paperSizeMm);
    } finally {
      _isPrinting = false;
      notifyListeners();
    }
  }
}
