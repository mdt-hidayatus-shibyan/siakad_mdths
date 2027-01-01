import 'dart:async';
import 'package:flutter/material.dart';
import '../core/services/bell_service.dart';
import '../core/services/system_settings_service.dart';

class BellProvider extends ChangeNotifier {
  final BellService _service = BellService.instance;
  StreamSubscription<BellEvent>? _sub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<void>? _stateSub;

  BellEvent? _lastEvent;
  BellEvent? get lastEvent => _lastEvent;

  AppPermissionsStatus? _permissionStatus;
  AppPermissionsStatus? get permissionStatus => _permissionStatus;

  bool get isEnabled => _service.isEnabled;
  bool get onlyOnTeachingDays => _service.onlyOnTeachingDays;
  bool get skipCalendarEvents => _service.skipCalendarEvents;
  String? get todayExcludedReason => _service.todayExcludedReason;
  Map<String, String> get excludedDates => _service.excludedDates;
  TimeOfDay get jam1Time => _service.jam1Time;
  TimeOfDay get jam2Time => _service.jam2Time;
  double get volume => _service.volume;
  List<int> get activeDays => _service.activeDays;
  Map<int, List<int>> get teachingSchedule => _service.teachingSchedule;
  bool get isPlaying => _service.isPlaying;

  String get jam1Formatted => _formatTime(jam1Time);
  String get jam2Formatted => _formatTime(jam2Time);
  Map<String, dynamic> get nextBellInfo => _service.getNextBellInfo();

  BellProvider() {
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    await refreshPermissionStatus();
    _sub = _service.onBellEvent.listen((event) {
      _lastEvent = event;
      notifyListeners();
    });
    _playingSub = _service.onPlayingStateChanged.listen((_) {
      notifyListeners();
    });
    _stateSub = _service.onStateChanged.listen((_) {
      notifyListeners();
    });
    notifyListeners();
  }

  /// Cek status izin sistem secara berkala / saat dibutuhkan
  Future<void> refreshPermissionStatus() async {
    _permissionStatus = await _service.checkPermissionsStatus();
    notifyListeners();
  }

  /// Alur 1-Klik Otomatis Izin Aplikasi seperti aplikasi Islamic Prayer / Pengingat Sholat
  Future<AppPermissionsStatus> requestAllPermissionsSeamlessly() async {
    _permissionStatus = await _service.requestAllPermissionsSeamlessly();
    notifyListeners();
    return _permissionStatus!;
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  Future<void> setEnabled(bool val) async {
    await _service.setEnabled(val);
    if (val) {
      await refreshPermissionStatus();
    }
    notifyListeners();
  }

  Future<void> setOnlyOnTeachingDays(bool val) async {
    await _service.setOnlyOnTeachingDays(val);
    notifyListeners();
  }

  Future<void> setSkipCalendarEvents(bool val) async {
    await _service.setSkipCalendarEvents(val);
    notifyListeners();
  }

  Future<void> setJam1Time(TimeOfDay time) async {
    await _service.setJam1Time(time);
    notifyListeners();
  }

  Future<void> setJam2Time(TimeOfDay time) async {
    await _service.setJam2Time(time);
    notifyListeners();
  }

  Future<void> setVolume(double val) async {
    await _service.setVolume(val);
    notifyListeners();
  }

  Future<void> toggleActiveDay(int day) async {
    await _service.toggleActiveDay(day);
    notifyListeners();
  }

  Future<void> resetToDefault() async {
    await _service.resetToDefault();
    notifyListeners();
  }

  Future<void> testPlay() async {
    await _service.playBellSound(repeats: 3);
  }

  Future<void> scheduleTestNotification({int delaySeconds = 5}) async {
    await _service.scheduleTestNotification(delaySeconds: delaySeconds);
  }

  Future<void> requestBatteryExemption() async {
    await _service.requestBatteryExemption();
    await refreshPermissionStatus();
  }

  Future<void> openExactAlarmSettings() async {
    await _service.openExactAlarmSettings();
    await refreshPermissionStatus();
  }

  Future<void> openNotificationSettings() async {
    await _service.openNotificationSettings();
    await refreshPermissionStatus();
  }

  Future<void> openBatterySettings() async {
    await _service.openBatterySettings();
    await refreshPermissionStatus();
  }

  Future<void> openAppSettings() async {
    await _service.openAppSettings();
    await refreshPermissionStatus();
  }

  Future<void> stopSound() async {
    await _service.stopSound();
    notifyListeners();
  }

  void clearLastEvent() {
    _lastEvent = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _playingSub?.cancel();
    _stateSub?.cancel();
    super.dispose();
  }
}
