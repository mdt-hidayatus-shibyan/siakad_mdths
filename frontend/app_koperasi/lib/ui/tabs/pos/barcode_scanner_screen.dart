import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/utils/haptic_helper.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final String title;
  const BarcodeScannerScreen({
    super.key,
    this.title = 'Scan Barcode Produk / Paket',
  });

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  StreamSubscription<BarcodeCapture>? _barcodeSub;
  final TextEditingController _manualCtrl = TextEditingController();

  bool _hasScanned = false;
  bool _triedFrontFallback = false;
  bool _isAnalyzingImage = false;
  double _zoomScale = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      autoStart: false,
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 250,
      cameraResolution: const Size(1280, 720),
    );

    _barcodeSub = _controller.barcodes.listen(_onDetect);
    unawaited(_startScanner());
  }

  Future<void> _startScanner({CameraFacing? direction}) async {
    try {
      await _controller.start(cameraDirection: direction);
      // Jika kamera belakang gagal dibuka di tablet (misal hanya ada kamera depan / HAL error),
      // coba otomatis sekali ke kamera depan.
      if (mounted &&
          _controller.value.error != null &&
          !_triedFrontFallback &&
          (direction ?? _controller.facing) == CameraFacing.back) {
        final code = _controller.value.error!.errorCode;
        if (code == MobileScannerErrorCode.genericError ||
            code == MobileScannerErrorCode.controllerUninitialized) {
          _triedFrontFallback = true;
          await _controller.stop();
          await _controller.start(cameraDirection: CameraFacing.front);
        }
      }
    } catch (_) {
      // Error state ditangani lewat ValueListenableBuilder / errorBuilder
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.hasCameraPermission) return;

    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        _barcodeSub ??= _controller.barcodes.listen(_onDetect);
        unawaited(_startScanner(direction: _controller.value.cameraDirection));
      case AppLifecycleState.inactive:
        unawaited(_barcodeSub?.cancel());
        _barcodeSub = null;
        unawaited(_controller.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_barcodeSub?.cancel());
    _barcodeSub = null;
    _manualCtrl.dispose();
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned || !mounted) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _returnBarcode(raw);
        break;
      }
    }
  }

  void _returnBarcode(String code) {
    if (_hasScanned || !mounted) return;
    final clean = code.trim();
    if (clean.isEmpty) return;
    _hasScanned = true;
    HapticHelper.confirmSuccess();
    Navigator.pop(context, clean);
  }

  Future<void> _switchCamera() async {
    HapticHelper.light();
    try {
      final next = _controller.value.cameraDirection == CameraFacing.back
          ? CameraFacing.front
          : CameraFacing.back;
      await _controller.stop();
      setState(() => _zoomScale = 0.0);
      await _controller.start(cameraDirection: next);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengganti kamera: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _toggleTorch() async {
    HapticHelper.light();
    try {
      await _controller.toggleTorch();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perangkat ini tidak memiliki lampu flash / senter.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _setZoom(double value) async {
    setState(() => _zoomScale = value);
    try {
      await _controller.setZoomScale(value);
    } catch (_) {
      // Abaikan jika kamera tablet tidak mendukung zoom digital
    }
  }

  Future<void> _scanFromImage(ImageSource source) async {
    if (_isAnalyzingImage) return;
    setState(() => _isAnalyzingImage = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, maxWidth: 1920);
      if (picked == null || !mounted) return;

      final capture = await _controller.analyzeImage(picked.path);
      if (!mounted) return;

      if (capture != null && capture.barcodes.isNotEmpty) {
        final raw = capture.barcodes.first.rawValue?.trim();
        if (raw != null && raw.isNotEmpty) {
          _returnBarcode(raw);
          return;
        }
      }

      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barcode tidak terbaca pada foto tersebut. Pastikan gambar tajam dan terang.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memindai dari foto: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzingImage = false);
    }
  }

  String _friendlyErrorMessage(MobileScannerException error) {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Izin kamera ditolak. Aktifkan izin Kamera di Pengaturan Aplikasi perangkat Anda.';
      case MobileScannerErrorCode.unsupported:
        return 'Kamera live scanner tidak didukung pada perangkat/platform ini. Gunakan input manual atau scanner USB/Bluetooth di bawah.';
      case MobileScannerErrorCode.controllerUninitialized:
      case MobileScannerErrorCode.controllerDisposed:
        return 'Kamera belum siap. Tekan "Coba Lagi" atau ganti ke kamera depan/belakang.';
      default:
        return error.errorDetails?.message ??
            'Kamera tidak dapat dibuka pada perangkat ini. Coba ganti kamera atau gunakan foto/input manual.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              final hasTorch =
                  state.isRunning && state.torchState != TorchState.unavailable;
              final torchOn = state.torchState == TorchState.on;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasTorch)
                    IconButton(
                      tooltip: torchOn ? 'Matikan Senter' : 'Nyalakan Senter',
                      onPressed: _toggleTorch,
                      icon: Icon(
                        torchOn
                            ? Icons.flash_on_rounded
                            : Icons.flash_off_rounded,
                        color: torchOn ? Colors.amber : Colors.white,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Ganti Kamera (Depan / Belakang)',
                    onPressed: _switchCamera,
                    icon: Icon(
                      state.cameraDirection == CameraFacing.front
                          ? Icons.camera_front_rounded
                          : Icons.cameraswitch_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Scan dari Galeri',
                    onPressed: _isAnalyzingImage
                        ? null
                        : () => _scanFromImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 600;
          final frameWidth = (constraints.maxWidth * (isTablet ? 0.48 : 0.72))
              .clamp(240.0, 420.0);
          final frameHeight = (frameWidth * 0.56).clamp(140.0, 230.0);

          return Stack(
            children: [
              Positioned.fill(
                child: MobileScanner(
                  controller: _controller,
                  fit: BoxFit.cover,
                  placeholderBuilder: (context, child) => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 12),
                        Text(
                          'Membuka kamera...',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  errorBuilder: (context, error, child) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Container(
                          margin: const EdgeInsets.all(24),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.videocam_off_rounded,
                                color: Colors.amber,
                                size: 42,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Kamera Scanner Bermasalah',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _friendlyErrorMessage(error),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () async {
                                      await _controller.stop();
                                      await _startScanner();
                                    },
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: const Text('Coba Lagi'),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: _switchCamera,
                                    icon: const Icon(
                                      Icons.cameraswitch_rounded,
                                    ),
                                    label: const Text('Ganti Kamera'),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white38,
                                      ),
                                    ),
                                    onPressed: () =>
                                        _scanFromImage(ImageSource.camera),
                                    icon: const Icon(Icons.camera_alt_outlined),
                                    label: const Text('Ambil Foto'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bingkai target scan (tidak membatasi area deteksi agar tetap responsif di landscape tablet)
              IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 90),
                    child: Container(
                      width: frameWidth,
                      height: frameHeight,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF3BC05B),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),

              if (_isAnalyzingImage)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),

              // Panel Kontrol Bawah: Zoom (penting untuk kamera fixed-focus tablet) + Input Manual / Scanner USB
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Arahkan kamera ke barcode produk (PRD...), paket (PKT-...), atau gunakan zoom jika kamera tablet kurang fokus.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.zoom_out_rounded,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 3,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 7,
                                      ),
                                    ),
                                    child: Slider(
                                      value: _zoomScale,
                                      min: 0.0,
                                      max: 1.0,
                                      activeColor: const Color(0xFF3BC05B),
                                      inactiveColor: Colors.white24,
                                      onChanged: _setZoom,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.zoom_in_rounded,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _manualCtrl,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: _returnBarcode,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Ketik kode SKU / scan USB-Bluetooth...',
                                      hintStyle: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12.5,
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white12,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () =>
                                      _returnBarcode(_manualCtrl.text),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: cs.primary,
                                    foregroundColor: cs.onPrimary,
                                    minimumSize: const Size(64, 40),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Pakai'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
