import 'package:flutter/material.dart';
import '../data/models/spmb_model.dart';
import '../data/repositories/spmb_repository.dart';

class SpmbProvider extends ChangeNotifier {
  final SpmbRepository _repo = SpmbRepository();

  bool _isLoadingMeta = false;
  bool _isSubmitting = false;
  bool _isSearching = false;
  bool _isLoadingHistory = false;
  String? _errorMessage;

  SpmbMetaModel? _meta;
  SpmbWaliSummary? _activeWali;
  List<PendaftaranSpmbModel> _searchResults = [];
  List<PendaftaranSpmbModel> _waliHistory = [];
  PendaftaranSpmbModel? _lastSubmitted;

  bool get isLoadingMeta => _isLoadingMeta;
  bool get isSubmitting => _isSubmitting;
  bool get isSearching => _isSearching;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get errorMessage => _errorMessage;

  SpmbMetaModel? get meta => _meta;
  SpmbWaliSummary? get activeWali => _activeWali;
  List<PendaftaranSpmbModel> get searchResults => _searchResults;
  List<PendaftaranSpmbModel> get waliHistory => _waliHistory;
  PendaftaranSpmbModel? get lastSubmitted => _lastSubmitted;

  Future<void> fetchMeta({bool force = false}) async {
    if (!force && _meta != null) return;
    _isLoadingMeta = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _meta = await _repo.getMeta();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingMeta = false;
      notifyListeners();
    }
  }

  Future<void> fetchWaliHistory() async {
    _isLoadingHistory = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getWaliSpmbList();
      _activeWali = res['wali'] as SpmbWaliSummary?;
      _waliHistory = res['pendaftaran'] as List<PendaftaranSpmbModel>? ?? [];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<bool?> checkKk(String noKk) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final foundWali = await _repo.checkKk(noKk);
      _activeWali = foundWali;
      _isSubmitting = false;
      notifyListeners();
      return foundWali != null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> registerWali({
    required String noKk,
    required String kepalaKeluarga,
    required String namaKepalaKeluarga,
    required String noHp,
    required int kampungId,
    String? alamatDetail,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activeWali = await _repo.registerWali(
        noKk: noKk,
        kepalaKeluarga: kepalaKeluarga,
        namaKepalaKeluarga: namaKepalaKeluarga,
        noHp: noHp,
        kampungId: kampungId,
        alamatDetail: alamatDetail,
      );
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<PendaftaranSpmbModel?> registerMurid({
    required int waliMuridId,
    int? tahunPelajaranId,
    required int levelId,
    required String namaLengkap,
    String? namaPanggilan,
    required String jenisKelamin,
    String? nik,
    String? nisn,
    String? tempatLahir,
    String? tanggalLahir,
    int? anakKe,
    required String hubKel,
    String? nikAyah,
    String? namaAyah,
    required String statusAyah,
    String? nikIbu,
    String? namaIbu,
    required String statusIbu,
    String? fotoPath,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repo.registerMurid(
        waliMuridId: waliMuridId,
        tahunPelajaranId: tahunPelajaranId,
        levelId: levelId,
        namaLengkap: namaLengkap,
        namaPanggilan: namaPanggilan,
        jenisKelamin: jenisKelamin,
        nik: nik,
        nisn: nisn,
        tempatLahir: tempatLahir,
        tanggalLahir: tanggalLahir,
        anakKe: anakKe,
        hubKel: hubKel,
        nikAyah: nikAyah,
        namaAyah: namaAyah,
        statusAyah: statusAyah,
        nikIbu: nikIbu,
        namaIbu: namaIbu,
        statusIbu: statusIbu,
        fotoPath: fotoPath,
      );
      _lastSubmitted = result;
      _waliHistory = [result, ..._waliHistory];
      _isSubmitting = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> searchStatus(String keyword) async {
    _isSearching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _repo.checkStatus(keyword);
    } catch (e) {
      _searchResults = [];
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearActiveWali() {
    _activeWali = null;
    notifyListeners();
  }

  void reset() {
    _isLoadingMeta = false;
    _isSubmitting = false;
    _isSearching = false;
    _isLoadingHistory = false;
    _errorMessage = null;
    _activeWali = null;
    _searchResults = [];
    _waliHistory = [];
    _lastSubmitted = null;
    notifyListeners();
  }
}
