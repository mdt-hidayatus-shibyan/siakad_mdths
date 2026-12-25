import 'package:flutter/material.dart';
import '../data/models/dokumen_model.dart';
import '../data/models/jadwal_model.dart';
import '../data/models/kenaikan_model.dart';
import '../data/models/nilai_model.dart';
import '../data/models/pelanggaran_model.dart';
import '../data/repositories/akademik_repository.dart';
import '../data/repositories/murid_repository.dart';

class AkademikProvider extends ChangeNotifier {
  final AkademikRepository _akademikRepo = AkademikRepository();
  final MuridRepository _muridRepo = MuridRepository();

  bool _isLoading = false;
  String? _errorMessage;
  RekapNilaiAnakModel? _rekapNilai;
  JadwalDetailAnakModel? _jadwalDetail;
  KenaikanAnakModel? _kenaikan;
  RekapPelanggaranAnakModel? _rekapPelanggaran;
  DokumenGroupModel? _dokumen;
  int? _loadedAnakId;
  int? _loadingAnakId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RekapNilaiAnakModel? get rekapNilai => _rekapNilai;
  int? get loadedAnakId => _loadedAnakId;
  List<UjianRaporItem> get daftarUjian => _rekapNilai?.daftarUjian ?? [];
  JadwalDetailAnakModel? get jadwalDetail => _jadwalDetail;
  List<JadwalItemModel> get jadwalList => _jadwalDetail?.jadwalMingguan ?? [];
  KenaikanAnakModel? get kenaikan => _kenaikan;
  RekapPelanggaranAnakModel? get rekapPelanggaran => _rekapPelanggaran;
  DokumenGroupModel? get dokumen => _dokumen;
  List<DokumenItemModel> get raporArsipList => _dokumen?.raporList ?? [];
  List<DokumenItemModel> get skList => _dokumen?.skList ?? [];
  List<DokumenItemModel> get ijazahList => _dokumen?.ijazahList ?? [];
  bool get isKelasAkhir => _dokumen?.isKelasAkhir ?? false;

  Future<void> fetchAkademik(int anakId, {bool force = false}) async {
    if (!force &&
        _loadedAnakId == anakId &&
        _rekapNilai != null &&
        _dokumen != null) {
      return;
    }
    if (!force && _isLoading && _loadingAnakId == anakId) {
      return;
    }

    _isLoading = true;
    _loadingAnakId = anakId;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _akademikRepo.getNilaiAnak(anakId),
        _akademikRepo.getJadwalAnak(anakId),
        _muridRepo.getPelanggaranAnak(anakId),
        _akademikRepo.getDokumenAnak(anakId),
        _akademikRepo.getKenaikanAnak(anakId),
      ]);

      _rekapNilai = results[0] as RekapNilaiAnakModel?;
      _jadwalDetail = results[1] as JadwalDetailAnakModel?;
      _rekapPelanggaran = results[2] as RekapPelanggaranAnakModel?;
      _dokumen = results[3] as DokumenGroupModel?;
      _kenaikan = results[4] as KenaikanAnakModel?;
      _loadedAnakId = anakId;
    } catch (e) {
      _errorMessage = 'Gagal memuat data akademik: $e';
    } finally {
      _isLoading = false;
      _loadingAnakId = null;
      notifyListeners();
    }
  }

  void reset() {
    _isLoading = false;
    _errorMessage = null;
    _rekapNilai = null;
    _jadwalDetail = null;
    _kenaikan = null;
    _rekapPelanggaran = null;
    _dokumen = null;
    _loadedAnakId = null;
    _loadingAnakId = null;
    notifyListeners();
  }
}
