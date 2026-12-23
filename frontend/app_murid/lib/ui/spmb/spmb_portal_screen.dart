import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/haptic_helper.dart';
import '../../data/models/spmb_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/spmb_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/segmented_tab_bar.dart';
import 'spmb_bukti_screen.dart';

class SpmbPortalScreen extends StatefulWidget {
  final int initialTabIndex;

  const SpmbPortalScreen({super.key, this.initialTabIndex = 0});

  @override
  State<SpmbPortalScreen> createState() => _SpmbPortalScreenState();
}

class _SpmbPortalScreenState extends State<SpmbPortalScreen> {
  late int _activeTab; // 0: Daftar Baru, 1: Status & Riwayat
  int _wizardStep = 1; // 1: Cek KK, 2: Profil Wali Baru, 3: Formulir Murid

  // Step 1: Cek KK
  final _kkFormKey = GlobalKey<FormState>();
  final _kkController = TextEditingController();

  // Step 2: Profil Keluarga / Wali Baru
  final _waliFormKey = GlobalKey<FormState>();
  String _kepalaKeluarga = 'Ayah';
  final _namaKepalaCtrl = TextEditingController();
  final _noHpWaliCtrl = TextEditingController();
  final _alamatWaliCtrl = TextEditingController();
  int? _selectedKampungId;

  // Step 3: Formulir Calon Murid
  final _muridFormKey = GlobalKey<FormState>();
  int? _selectedTahunPelajaranId;
  int? _selectedLevelId;
  final _namaLengkapCtrl = TextEditingController();
  final _namaPanggilanCtrl = TextEditingController();
  String _jenisKelamin = 'L';
  final _nikMuridCtrl = TextEditingController();
  final _nisnCtrl = TextEditingController();
  final _tempatLahirCtrl = TextEditingController();
  final _tanggalLahirCtrl = TextEditingController();
  final _anakKeCtrl = TextEditingController();
  String _hubKel = 'Anak Kandung';

  final _namaAyahCtrl = TextEditingController();
  final _nikAyahCtrl = TextEditingController();
  String _statusAyah = 'Hidup';

  final _namaIbuCtrl = TextEditingController();
  final _nikIbuCtrl = TextEditingController();
  String _statusIbu = 'Hidup';

  XFile? _pickedFoto;

  // Tab 1: Cek Status
  final _searchController = TextEditingController();
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 1);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final spmb = context.read<SpmbProvider>();
      final isAuth = context.read<AuthProvider>().isAuthenticated;

      await spmb.fetchMeta();
      if (!mounted) return;

      if (spmb.meta != null) {
        setState(() {
          _selectedTahunPelajaranId ??= spmb.meta!.tahunPelajaran?.id;
          if (spmb.meta!.levels.isNotEmpty) {
            _selectedLevelId ??= spmb.meta!.levels.first.id;
          }
        });
      }

      if (isAuth) {
        await spmb.fetchWaliHistory();
        if (!mounted) return;
        if (spmb.activeWali != null) {
          setState(() => _wizardStep = 3);
        }
      }
    });
  }

  @override
  void dispose() {
    _kkController.dispose();
    _namaKepalaCtrl.dispose();
    _noHpWaliCtrl.dispose();
    _alamatWaliCtrl.dispose();
    _namaLengkapCtrl.dispose();
    _namaPanggilanCtrl.dispose();
    _nikMuridCtrl.dispose();
    _nisnCtrl.dispose();
    _tempatLahirCtrl.dispose();
    _tanggalLahirCtrl.dispose();
    _anakKeCtrl.dispose();
    _namaAyahCtrl.dispose();
    _nikAyahCtrl.dispose();
    _namaIbuCtrl.dispose();
    _nikIbuCtrl.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppColors.roseDanger
            : AppColors.hadirTextLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _handleCheckKk() async {
    if (!_kkFormKey.currentState!.validate()) return;
    HapticHelper.medium();

    final spmb = context.read<SpmbProvider>();
    final found = await spmb.checkKk(_kkController.text.trim());
    if (!mounted) return;

    if (found == null) {
      HapticHelper.warning();
      _showSnack(
        spmb.errorMessage ?? 'Gagal memeriksa Nomor KK.',
        isError: true,
      );
      return;
    }

    HapticHelper.confirmSuccess();
    if (found) {
      _showSnack(
        'Keluarga ${spmb.activeWali?.namaKepalaKeluarga ?? ''} ditemukan! Silakan isi formulir calon murid.',
      );
      setState(() => _wizardStep = 3);
    } else {
      _showSnack(
        'Nomor KK belum tercatat. Silakan lengkapi data profil keluarga terlebih dahulu.',
      );
      setState(() => _wizardStep = 2);
    }
  }

  Future<void> _handleRegisterWali() async {
    if (!_waliFormKey.currentState!.validate()) return;
    if (_selectedKampungId == null) {
      _showSnack('Pilih zonasi dusun/kampung terlebih dahulu.', isError: true);
      return;
    }

    HapticHelper.medium();
    final spmb = context.read<SpmbProvider>();
    final ok = await spmb.registerWali(
      noKk: _kkController.text.trim(),
      kepalaKeluarga: _kepalaKeluarga,
      namaKepalaKeluarga: _namaKepalaCtrl.text.trim(),
      noHp: _noHpWaliCtrl.text.trim(),
      kampungId: _selectedKampungId!,
      alamatDetail: _alamatWaliCtrl.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      HapticHelper.confirmSuccess();
      _showSnack(
        'Profil keluarga berhasil disimpan! Lanjutkan pengisian data calon murid.',
      );
      setState(() => _wizardStep = 3);
    } else {
      HapticHelper.warning();
      _showSnack(
        spmb.errorMessage ?? 'Gagal menyimpan data keluarga.',
        isError: true,
      );
    }
  }

  Future<void> _pickBirthDate() async {
    HapticHelper.light();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 7, 1, 1),
      firstDate: DateTime(2000, 1, 1),
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir Calon Murid',
    );
    if (picked != null) {
      setState(() {
        _tanggalLahirCtrl.text = DateHelper.toYmd(picked);
      });
    }
  }

  Future<void> _pickFoto(ImageSource source) async {
    HapticHelper.light();
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (file != null && mounted) {
      setState(() => _pickedFoto = file);
    }
  }

  Future<void> _handleSubmitMurid() async {
    if (!_muridFormKey.currentState!.validate()) return;
    final spmb = context.read<SpmbProvider>();
    final activeWali = spmb.activeWali;
    if (activeWali == null) {
      _showSnack('Data keluarga belum dipilih.', isError: true);
      return;
    }
    if (_selectedLevelId == null) {
      _showSnack('Pilih jenjang / level masuk terlebih dahulu.', isError: true);
      return;
    }

    HapticHelper.medium();
    final result = await spmb.registerMurid(
      waliMuridId: activeWali.id,
      tahunPelajaranId:
          _selectedTahunPelajaranId ?? spmb.meta?.tahunPelajaran?.id,
      levelId: _selectedLevelId!,
      namaLengkap: _namaLengkapCtrl.text.trim(),
      namaPanggilan: _namaPanggilanCtrl.text.trim(),
      jenisKelamin: _jenisKelamin,
      nik: _nikMuridCtrl.text.trim(),
      nisn: _nisnCtrl.text.trim(),
      tempatLahir: _tempatLahirCtrl.text.trim(),
      tanggalLahir: _tanggalLahirCtrl.text.trim(),
      anakKe: int.tryParse(_anakKeCtrl.text.trim()),
      hubKel: _hubKel,
      nikAyah: _nikAyahCtrl.text.trim(),
      namaAyah: _namaAyahCtrl.text.trim(),
      statusAyah: _statusAyah,
      nikIbu: _nikIbuCtrl.text.trim(),
      namaIbu: _namaIbuCtrl.text.trim(),
      statusIbu: _statusIbu,
      fotoPath: _pickedFoto?.path,
    );

    if (!mounted) return;
    if (result != null) {
      HapticHelper.confirmSuccess();
      _resetMuridForm();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SpmbBuktiScreen(pendaftaran: result),
        ),
      );
    } else {
      HapticHelper.warning();
      _showSnack(
        spmb.errorMessage ?? 'Gagal mengirim formulir pendaftaran.',
        isError: true,
      );
    }
  }

  void _resetMuridForm() {
    _namaLengkapCtrl.clear();
    _namaPanggilanCtrl.clear();
    _nikMuridCtrl.clear();
    _nisnCtrl.clear();
    _tempatLahirCtrl.clear();
    _tanggalLahirCtrl.clear();
    _anakKeCtrl.clear();
    _namaAyahCtrl.clear();
    _nikAyahCtrl.clear();
    _namaIbuCtrl.clear();
    _nikIbuCtrl.clear();
    setState(() {
      _jenisKelamin = 'L';
      _hubKel = 'Anak Kandung';
      _statusAyah = 'Hidup';
      _statusIbu = 'Hidup';
      _pickedFoto = null;
    });
  }

  Future<void> _handleSearchStatus() async {
    final kw = _searchController.text.trim();
    if (kw.isEmpty) {
      _showSnack(
        'Masukkan Nomor Pendaftaran, No. KK, NIK, atau Nama Calon Murid.',
        isError: true,
      );
      return;
    }
    HapticHelper.light();
    setState(() => _hasSearched = true);
    await context.read<SpmbProvider>().searchStatus(kw);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final spmb = context.watch<SpmbProvider>();
    final isAuth = context.watch<AuthProvider>().isAuthenticated;
    final tpLabel =
        spmb.meta?.tahunPelajaran?.label ?? 'Penerimaan Murid Baru Online';

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'SPMB Online',
        subtitleText: tpLabel,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            SegmentedTabBar(
              selectedIndex: _activeTab,
              onTabChanged: (idx) => setState(() => _activeTab = idx),
              items: const [
                SegmentedTabItem(
                  label: 'Daftar Murid',
                  activeIcon: Icons.person_add_rounded,
                  inactiveIcon: Icons.person_add_outlined,
                ),
                SegmentedTabItem(
                  label: 'Status & Riwayat',
                  activeIcon: Icons.fact_check_rounded,
                  inactiveIcon: Icons.fact_check_outlined,
                ),
              ],
            ),
            Expanded(
              child: spmb.isLoadingMeta && spmb.meta == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    )
                  : _activeTab == 0
                  ? _buildDaftarTab(spmb, isAuth, colorScheme, isDark)
                  : _buildStatusTab(spmb, isAuth, colorScheme, isDark),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 0: PENDAFTARAN MURID BARU (3-STEP WIZARD / LANGSUNG STEP 3 JIKA LOGIN)
  // ===========================================================================
  Widget _buildDaftarTab(
    SpmbProvider spmb,
    bool isAuth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isAuth) ...[
            _buildWizardProgress(colorScheme),
            const SizedBox(height: 14),
          ],
          if (_wizardStep == 1 && !isAuth)
            _buildStep1CekKk(spmb, colorScheme, isDark)
          else if (_wizardStep == 2 && !isAuth)
            _buildStep2ProfilWali(spmb, colorScheme, isDark)
          else
            _buildStep3FormMurid(spmb, isAuth, colorScheme, isDark),
        ],
      ),
    );
  }

  Widget _buildWizardProgress(ColorScheme colorScheme) {
    final labels = ['1. Cek KK', '2. Keluarga', '3. Calon Murid'];
    return Row(
      children: List.generate(3, (idx) {
        final step = idx + 1;
        final active = _wizardStep == step;
        final done = _wizardStep > step;
        final highlight = active || done;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: idx < 2 ? 6 : 0),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: highlight
                  ? colorScheme.primary.withValues(alpha: 0.14)
                  : colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: highlight
                    ? colorScheme.primary.withValues(alpha: 0.4)
                    : colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              labels[idx],
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStep1CekKk(
    SpmbProvider spmb,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return M3StaggeredFadeSlide(
      index: 0,
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: 24,
        enablePressAnimation: false,
        child: Form(
          key: _kkFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.credit_card_rounded,
                      color: colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Cek Nomor Kartu Keluarga',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Masukkan 16 digit Nomor KK. Jika kakak/keluarga sudah terdaftar di MDT Hidayatus Shibyan, data wali otomatis terhubung tanpa mengisi ulang.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _kkController,
                keyboardType: TextInputType.number,
                maxLength: 16,
                decoration: const InputDecoration(
                  labelText: 'Nomor Kartu Keluarga (16 Digit)',
                  hintText: '3526xxxxxxxxxxxx',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (val) {
                  final digits = (val ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length != 16) {
                    return 'Nomor KK harus tepat 16 digit angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: spmb.isSubmitting ? null : _handleCheckKk,
                  icon: spmb.isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: isDark
                                ? AppColors.onPrimaryDark
                                : Colors.white,
                          ),
                        )
                      : const Icon(Icons.search_rounded, size: 19),
                  label: Text(
                    spmb.isSubmitting ? 'Memeriksa...' : 'Periksa Nomor KK',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep2ProfilWali(
    SpmbProvider spmb,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final kampungs = spmb.meta?.kampungs ?? [];
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      enablePressAnimation: false,
      child: Form(
        key: _waliFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Keluarga / Wali Murid Baru',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'No. KK: ${_kkController.text.trim()}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _kepalaKeluarga,
              decoration: const InputDecoration(
                labelText: 'Status Kepala Keluarga',
                prefixIcon: Icon(Icons.family_restroom_rounded),
              ),
              items: const [
                DropdownMenuItem(value: 'Ayah', child: Text('Ayah')),
                DropdownMenuItem(value: 'Ibu', child: Text('Ibu')),
                DropdownMenuItem(value: 'Wali', child: Text('Wali')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _kepalaKeluarga = val);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _namaKepalaCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Nama Kepala Keluarga *',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama kepala keluarga wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noHpWaliCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. HP / WhatsApp Aktif *',
                hintText: '081234567890',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
              validator: (v) => (v == null || v.trim().length < 9)
                  ? 'Masukkan nomor HP aktif yang valid'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _selectedKampungId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Zonasi Dusun / Kampung *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: kampungs
                  .map(
                    (k) => DropdownMenuItem<int>(
                      value: k.id,
                      child: Text(
                        k.kode.isNotEmpty
                            ? '(${k.kode}) ${k.namaKampung}'
                            : k.namaKampung,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedKampungId = v),
              validator: (v) => v == null ? 'Pilih zonasi kampung' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alamatWaliCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alamat Detail (Opsional)',
                hintText: 'RT/RW, nama jalan, atau patokan rumah',
                prefixIcon: Icon(Icons.home_outlined),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: spmb.isSubmitting ? null : _handleRegisterWali,
                child: spmb.isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: isDark
                              ? AppColors.onPrimaryDark
                              : Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan & Lanjut ke Data Murid',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => setState(() => _wizardStep = 1),
                child: const Text('Kembali ke Cek Nomor KK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3FormMurid(
    SpmbProvider spmb,
    bool isAuth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final wali = spmb.activeWali;
    final tahunPelajarans = spmb.meta?.tahunPelajarans ?? [];
    final effectiveTpId =
        _selectedTahunPelajaranId ?? spmb.meta?.tahunPelajaran?.id;
    final levels = spmb.meta?.levels ?? [];
    final biayaItems =
        spmb.meta?.biayaForTahunAndLevel(effectiveTpId, _selectedLevelId) ?? [];
    final estimasiBiaya =
        spmb.meta?.estimasiTotalForTahunAndLevel(
          effectiveTpId,
          _selectedLevelId,
        ) ??
        0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Banner Keluarga Terhubung
        if (wali != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.30),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_rounded, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kel. ${wali.namaKepalaKeluarga}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'No. Reg #${wali.noRegistrasi} • ${wali.namaKampung}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isAuth)
                  TextButton(
                    onPressed: () {
                      spmb.clearActiveWali();
                      setState(() => _wizardStep = 1);
                    },
                    child: const Text(
                      'Ganti KK',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        GlassCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 24,
          enablePressAnimation: false,
          child: Form(
            key: _muridFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Formulir Calon Murid Baru',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),

                // Tahun Pelajaran Tujuan
                if (tahunPelajarans.isNotEmpty) ...[
                  DropdownButtonFormField<int>(
                    initialValue: effectiveTpId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Tahun Pelajaran Pendaftaran *',
                      prefixIcon: Icon(Icons.calendar_month_outlined),
                    ),
                    items: tahunPelajarans
                        .map(
                          (tp) => DropdownMenuItem<int>(
                            value: tp.id,
                            child: Text(
                              tp.isActive ? '${tp.label} (Aktif)' : tp.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _selectedTahunPelajaranId = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                // Jenjang / Level Masuk
                DropdownButtonFormField<int>(
                  initialValue: _selectedLevelId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Jenjang / Level Masuk *',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: levels
                      .map(
                        (l) => DropdownMenuItem<int>(
                          value: l.id,
                          child: Text(
                            '${l.namaLevel} (${l.namaTingkat})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedLevelId = v),
                  validator: (v) =>
                      v == null ? 'Pilih jenjang/level masuk' : null,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (biayaItems.isNotEmpty
                            ? AppColors.amberAccent
                            : colorScheme.outline)
                        .withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (biayaItems.isNotEmpty
                              ? AppColors.amberAccent
                              : colorScheme.outline)
                          .withValues(alpha: 0.30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            size: 16,
                            color: biayaItems.isNotEmpty
                                ? AppColors.amberAccent
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              biayaItems.isNotEmpty
                                  ? 'Biaya Pendaftaran SPMB: ${CurrencyHelper.format(estimasiBiaya)}'
                                  : 'Biaya Pendaftaran SPMB belum diatur untuk tahun pelajaran ini',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (biayaItems.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        ...biayaItems.map(
                          (b) => Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '• [${b.kodeTagihan}] ${b.namaTagihan}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  CurrencyHelper.format(b.nominal),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Data Pribadi Calon Murid
                TextFormField(
                  controller: _namaLengkapCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap Calon Murid *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama lengkap calon murid wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _namaPanggilanCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Panggilan',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _jenisKelamin,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Kelamin *',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                          DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _jenisKelamin = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _tempatLahirCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tempat Lahir',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _tanggalLahirCtrl,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Lahir',
                          suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nikMuridCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        decoration: const InputDecoration(
                          labelText: 'NIK (16 Digit)',
                          counterText: '',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                          if (digits.length != 16) return 'Harus 16 digit';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _nisnCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'NISN (Opsional)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _anakKeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Anak Ke-',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _hubKel,
                        decoration: const InputDecoration(
                          labelText: 'Hubungan Keluarga *',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Anak Kandung',
                            child: Text('Anak Kandung'),
                          ),
                          DropdownMenuItem(
                            value: 'Anak Tiri',
                            child: Text('Anak Tiri'),
                          ),
                          DropdownMenuItem(
                            value: 'Anak Angkat',
                            child: Text('Anak Angkat'),
                          ),
                          DropdownMenuItem(value: 'Cucu', child: Text('Cucu')),
                          DropdownMenuItem(
                            value: 'Lainnya',
                            child: Text('Lainnya'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _hubKel = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 14),

                // Data Orang Tua
                const Text(
                  'Data Orang Tua Biologis',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _namaAyahCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Nama Ayah',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _statusAyah,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: 'Hidup', child: Text('Hidup')),
                          DropdownMenuItem(
                            value: 'Meninggal',
                            child: Text('Wafat'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _statusAyah = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _namaIbuCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Nama Ibu',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _statusIbu,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: 'Hidup', child: Text('Hidup')),
                          DropdownMenuItem(
                            value: 'Meninggal',
                            child: Text('Wafat'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _statusIbu = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 14),

                // Upload Pas Foto (Opsional)
                const Text(
                  'Pas Foto Calon Murid (Opsional)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: _pickedFoto != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.file(
                                File(_pickedFoto!.path),
                                fit: BoxFit.cover,
                              ),
                            )
                          : Icon(
                              Icons.photo_camera_front_rounded,
                              color: colorScheme.onSurfaceVariant,
                              size: 28,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _pickFoto(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined, size: 16),
                            label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _pickFoto(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined, size: 16),
                            label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                          ),
                          if (_pickedFoto != null)
                            TextButton.icon(
                              onPressed: () => setState(() => _pickedFoto = null),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 16,
                                color: AppColors.roseDanger,
                              ),
                              label: const Text(
                                'Hapus',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.roseDanger,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: M3ScaleOnPress(
                    onTap: spmb.isSubmitting ? null : _handleSubmitMurid,
                    pressedScale: 0.96,
                    borderRadius: BorderRadius.circular(14),
                    child: FilledButton.icon(
                      onPressed: spmb.isSubmitting ? null : _handleSubmitMurid,
                      icon: spmb.isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: isDark
                                    ? AppColors.onPrimaryDark
                                    : Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        spmb.isSubmitting
                            ? 'Mengirim Pendaftaran...'
                            : 'Kirim Pendaftaran SPMB',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: CEK STATUS & RIWAYAT PENDAFTARAN SPMB
  // ===========================================================================
  Widget _buildStatusTab(
    SpmbProvider spmb,
    bool isAuth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final items = _hasSearched
        ? spmb.searchResults
        : (isAuth ? spmb.waliHistory : <PendaftaranSpmbModel>[]);

    return RefreshIndicator(
      onRefresh: () async {
        if (isAuth) {
          await spmb.fetchWaliHistory();
        } else if (_searchController.text.trim().isNotEmpty) {
          await spmb.searchStatus(_searchController.text.trim());
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 20,
            enablePressAnimation: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cek Status Pendaftaran',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _handleSearchStatus(),
                        decoration: InputDecoration(
                          hintText: 'No. Pendaftaran / No. KK / Nama...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: _hasSearched
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _hasSearched = false);
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: spmb.isSearching ? null : _handleSearchStatus,
                        child: spmb.isSearching
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: isDark
                                      ? AppColors.onPrimaryDark
                                      : Colors.white,
                                ),
                              )
                            : const Text('Cari'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (spmb.isLoadingHistory && !_hasSearched)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: CircularProgressIndicator(color: colorScheme.primary),
              ),
            )
          else if (items.isEmpty)
            EmptyStateView(
              icon: Icons.assignment_outlined,
              title: _hasSearched
                  ? 'Data Pendaftaran Tidak Ditemukan'
                  : (isAuth
                        ? 'Belum Ada Pendaftaran SPMB'
                        : 'Cari Status Pendaftaran'),
              description: _hasSearched
                  ? 'Pastikan Nomor Pendaftaran, No. KK, NIK, atau nama calon murid sudah sesuai.'
                  : (isAuth
                        ? 'Riwayat pendaftaran SPMB keluarga Anda akan tampil di sini.'
                        : 'Masukkan Nomor Pendaftaran, No. KK, NIK, atau nama calon murid pada kolom pencarian di atas.'),
            )
          else ...[
            Text(
              _hasSearched
                  ? 'HASIL PENCARIAN (${items.length})'
                  : 'RIWAYAT PENDAFTARAN KELUARGA (${items.length})',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...items.map((item) => _buildPendaftaranCard(item, colorScheme)),
          ],
        ],
      ),
    );
  }

  Widget _buildPendaftaranCard(
    PendaftaranSpmbModel item,
    ColorScheme colorScheme,
  ) {
    final badgeColor = item.isDiterima
        ? const Color(0xFF15803D)
        : (item.isDitolak ? AppColors.roseDanger : AppColors.amberAccent);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 20,
        onTap: () {
          HapticHelper.light();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SpmbBuktiScreen(pendaftaran: item),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.nomorPendaftaran,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.statusPendaftaran,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.namaLengkap,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${item.namaLevel} • ${item.tahunPelajaran}',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pembayaran: ${item.statusPembayaran}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: item.statusPembayaran == 'Lunas'
                        ? const Color(0xFF15803D)
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      'Lihat Bukti',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
