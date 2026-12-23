import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../core/network/api_client.dart';

enum SignalQuality {
  checking,
  strong, // < 250 ms (Sangat Stabil)
  moderate, // 250 - 600 ms (Cukup Stabil)
  weak, // > 600 ms (Kurang Stabil / Lambat)
  offline, // Terputus / Tidak ada koneksi
}

class SignalProvider extends ChangeNotifier {
  SignalQuality _quality = SignalQuality.checking;
  int? _latencyMs;
  DateTime? _lastChecked;
  bool _isChecking = false;
  Timer? _periodicTimer;

  SignalQuality get quality => _quality;
  int? get latencyMs => _latencyMs;
  DateTime? get lastChecked => _lastChecked;
  bool get isChecking => _isChecking;

  SignalProvider() {
    checkSignal();
    _periodicTimer = Timer.periodic(const Duration(seconds: 90), (_) {
      checkSignal();
    });
  }

  @override
  void dispose() {
    _periodicTimer?.cancel();
    super.dispose();
  }

  bool get isSafeToInput =>
      _quality == SignalQuality.strong || _quality == SignalQuality.moderate;

  String get label {
    switch (_quality) {
      case SignalQuality.strong:
        return 'Sinyal Kuat';
      case SignalQuality.moderate:
        return 'Sinyal Sedang';
      case SignalQuality.weak:
        return 'Sinyal Lemah';
      case SignalQuality.offline:
        return 'Offline';
      case SignalQuality.checking:
        return 'Memeriksa...';
    }
  }

  String get advice {
    switch (_quality) {
      case SignalQuality.strong:
        return 'Koneksi sangat lancar & stabil (${_latencyMs ?? 0} ms). Data monitoring anak dapat dimuat dengan cepat.';
      case SignalQuality.moderate:
        return 'Koneksi cukup stabil (${_latencyMs ?? 0} ms). Seluruh layanan monitoring berjalan normal.';
      case SignalQuality.weak:
        return 'Koneksi internet lambat (${_latencyMs ?? 0} ms). Pemuatan data atau unduh dokumen mungkin memerlukan waktu lebih lama.';
      case SignalQuality.offline:
        return 'Koneksi terputus atau server tidak terjangkau. Periksa koneksi internet Anda lalu coba segarkan kembali.';
      case SignalQuality.checking:
        return 'Sedang menguji latensi dan kestabilan koneksi ke server...';
    }
  }

  Color get color {
    switch (_quality) {
      case SignalQuality.strong:
        return const Color(0xFF10B981);
      case SignalQuality.moderate:
        return const Color(0xFFF59E0B);
      case SignalQuality.weak:
        return const Color(0xFFF97316);
      case SignalQuality.offline:
        return const Color(0xFFEF4444);
      case SignalQuality.checking:
        return const Color(0xFF94A3B8);
    }
  }

  IconData get icon {
    switch (_quality) {
      case SignalQuality.strong:
        return Icons.signal_cellular_4_bar_rounded;
      case SignalQuality.moderate:
        return Icons.signal_cellular_alt_rounded;
      case SignalQuality.weak:
        return Icons.signal_cellular_alt_1_bar_rounded;
      case SignalQuality.offline:
        return Icons.signal_cellular_connected_no_internet_0_bar_rounded;
      case SignalQuality.checking:
        return Icons.signal_cellular_null_rounded;
    }
  }

  Future<void> checkSignal() async {
    if (_isChecking) return;
    _isChecking = true;
    notifyListeners();

    final stopwatch = Stopwatch()..start();
    try {
      final dio = ApiClient().dio;
      final response = await dio.get(
        '/ping',
        options: Options(
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
          responseType: ResponseType.json,
        ),
      );

      stopwatch.stop();
      final ms = stopwatch.elapsedMilliseconds;
      _latencyMs = ms;
      _lastChecked = DateTime.now();

      if (response.statusCode == 200) {
        if (ms < 250) {
          _quality = SignalQuality.strong;
        } else if (ms <= 600) {
          _quality = SignalQuality.moderate;
        } else {
          _quality = SignalQuality.weak;
        }
      } else {
        _quality = SignalQuality.weak;
      }
    } on DioException catch (e) {
      stopwatch.stop();
      _lastChecked = DateTime.now();
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        _latencyMs = 4000;
        _quality = SignalQuality.weak;
      } else {
        _latencyMs = null;
        _quality = SignalQuality.offline;
      }
    } catch (_) {
      stopwatch.stop();
      _lastChecked = DateTime.now();
      _latencyMs = null;
      _quality = SignalQuality.offline;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }
}
