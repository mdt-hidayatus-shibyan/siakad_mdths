import 'package:flutter/material.dart';
import '../data/models/akademik_model.dart';
import '../data/repositories/akademik_repository.dart';

class AkademikProvider extends ChangeNotifier {
  final AkademikRepository _repository = AkademikRepository();

  // ==========================================
  // 1. KALENDER PENDIDIKAN STATE
  // ==========================================
  bool _isLoadingKalendar = false;
  bool get isLoadingKalendar => _isLoadingKalendar;

  String? _kalendarError;
  String? get kalendarError => _kalendarError;

  KalendarPendidikanResponse? _kalendarData;
  KalendarPendidikanResponse? get kalendarData => _kalendarData;

  int? _selectedTahunId;
  int? get selectedTahunId => _selectedTahunId;

  DateTime _focusedMonth = DateTime.now();
  DateTime get focusedMonth => _focusedMonth;

  void setFocusedMonth(DateTime month) {
    _focusedMonth = month;
    notifyListeners();
  }

  Future<void> fetchKalendar({int? tahunId}) async {
    _isLoadingKalendar = true;
    _kalendarError = null;
    notifyListeners();

    try {
      _selectedTahunId = tahunId ?? _selectedTahunId;
      _kalendarData = await _repository.getKalendar(tahunId: _selectedTahunId);
    } catch (e) {
      _kalendarError = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingKalendar = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 2. JADWAL PELAJARAN STATE (Ruangan Binaan vs Semua Ruangan)
  // ==========================================
  bool _isLoadingJadwal = false;
  bool get isLoadingJadwal => _isLoadingJadwal;

  String? _jadwalError;
  String? get jadwalError => _jadwalError;

  JadwalPelajaranResponse? _jadwalData;
  JadwalPelajaranResponse? get jadwalData => _jadwalData;

  String _selectedHari = 'Ahad';
  String get selectedHari => _selectedHari;

  // Index 0 = Ruangan Binaan (Sekretaris), Index 1 = Semua Ruangan
  int _jadwalModeIndex = 0;
  int get jadwalModeIndex => _jadwalModeIndex;

  int? _selectedSemuaRuanganId;
  int? get selectedSemuaRuanganId => _selectedSemuaRuanganId;

  bool get isWaliMode => _jadwalModeIndex == 0;
  bool get isSemuaRuanganMode => _jadwalModeIndex == 1;

  void setJadwalModeIndex(int index) {
    _jadwalModeIndex = index;
    notifyListeners();
  }

  List<HariJadwalItem> get activeJadwalPerHari {
    if (_jadwalData == null) return [];
    if (isSemuaRuanganMode) {
      return _jadwalData!.jadwalSemuaRuanganPerHari;
    }
    return _jadwalData!.jadwalRuanganPerHari;
  }

  void setSelectedHari(String hari) {
    _selectedHari = hari;
    notifyListeners();
  }

  void selectSemuaRuangan(int ruanganId) {
    if (_selectedSemuaRuanganId == ruanganId) return;
    _selectedSemuaRuanganId = ruanganId;
    fetchJadwalPelajaran(semuaRuanganId: ruanganId);
  }

  Future<void> fetchJadwalPelajaran({int? semuaRuanganId}) async {
    _isLoadingJadwal = true;
    _jadwalError = null;
    notifyListeners();

    try {
      final targetSemuaId = semuaRuanganId ?? _selectedSemuaRuanganId;
      _jadwalData = await _repository.getJadwalPelajaran(
        semuaRuanganId: targetSemuaId,
      );
      if (_jadwalData != null) {
        _selectedSemuaRuanganId = _jadwalData!.selectedSemuaRuanganId;
      }
    } catch (e) {
      _jadwalError = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingJadwal = false;
      notifyListeners();
    }
  }

  // ==========================================
  // 3. JADWAL UJIAN STATE (Read-Only untuk Sekretaris)
  // ==========================================
  bool _isLoadingJadwalUjian = false;
  bool get isLoadingJadwalUjian => _isLoadingJadwalUjian;

  String? _jadwalUjianError;
  String? get jadwalUjianError => _jadwalUjianError;

  JadwalUjianResponse? _jadwalUjianData;
  JadwalUjianResponse? get jadwalUjianData => _jadwalUjianData;

  int? _selectedRuanganUjianId;
  int? get selectedRuanganUjianId => _selectedRuanganUjianId;

  int? _selectedAgendaUjianId;
  int? get selectedAgendaUjianId => _selectedAgendaUjianId;
  bool _hasExplicitAgendaUjian = false;

  void selectAgendaUjian(int ujianId) {
    if (_selectedAgendaUjianId == ujianId && _hasExplicitAgendaUjian) return;
    _selectedAgendaUjianId = ujianId;
    _hasExplicitAgendaUjian = true;
    fetchJadwalUjian(ruanganId: _selectedRuanganUjianId, ujianId: ujianId);
  }

  Future<void> fetchJadwalUjian({int? ruanganId, int? ujianId}) async {
    _isLoadingJadwalUjian = true;
    _jadwalUjianError = null;
    notifyListeners();

    try {
      final requestedUjianId =
          ujianId ?? (_hasExplicitAgendaUjian ? _selectedAgendaUjianId : null);
      _jadwalUjianData = await _repository.getJadwalUjian(
        ruanganId: ruanganId ?? _selectedRuanganUjianId,
        ujianId: requestedUjianId,
      );

      if (_jadwalUjianData != null) {
        _selectedRuanganUjianId = _jadwalUjianData!.selectedRuanganId;
        final activeUjian = _jadwalUjianData!.daftarUjian
            .where((u) => u.isActive)
            .firstOrNull;
        _selectedAgendaUjianId = _hasExplicitAgendaUjian
            ? _jadwalUjianData!.selectedUjianId
            : (activeUjian?.id ?? _jadwalUjianData!.selectedUjianId);
      }
    } catch (e) {
      _jadwalUjianError = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingJadwalUjian = false;
      notifyListeners();
    }
  }

  void reset() {
    _isLoadingKalendar = false;
    _kalendarError = null;
    _kalendarData = null;
    _selectedTahunId = null;
    _focusedMonth = DateTime.now();

    _isLoadingJadwal = false;
    _jadwalError = null;
    _jadwalData = null;
    _selectedHari = 'Ahad';
    _jadwalModeIndex = 0;
    _selectedSemuaRuanganId = null;

    _isLoadingJadwalUjian = false;
    _jadwalUjianError = null;
    _jadwalUjianData = null;
    _selectedRuanganUjianId = null;
    _selectedAgendaUjianId = null;
    _hasExplicitAgendaUjian = false;
    notifyListeners();
  }
}
