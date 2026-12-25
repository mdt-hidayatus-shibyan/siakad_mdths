import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/haptic_helper.dart';
import '../../core/utils/session_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../maintenance/maintenance_screen.dart';
import '../navigation/main_navigation_shell.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/glass_card.dart';

class RegisterWaliScreen extends StatefulWidget {
  const RegisterWaliScreen({super.key});

  @override
  State<RegisterWaliScreen> createState() => _RegisterWaliScreenState();
}

class _RegisterWaliScreenState extends State<RegisterWaliScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  final _identifierController = TextEditingController();
  final _verifValueController = TextEditingController();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _noHpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();

  int _currentStep = 1; // 1: Verifikasi Identitas, 2: Buat Akun, 3: OTP Email
  String _verificationType = 'no_hp_4'; // 'no_hp_4' | 'tanggal_lahir'
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  String? _registrationToken;
  Map<String, dynamic>? _verifiedWali;
  String? _otpMaskedEmail;
  int _resendCountdown = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _identifierController.dispose();
    _verifValueController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendCountdown([int seconds = 60]) {
    _resendTimer?.cancel();
    setState(() => _resendCountdown = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown > 1) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
        setState(() => _resendCountdown = 0);
      }
    });
  }

  Future<void> _pickBirthDate() async {
    HapticHelper.light();
    final now = DateTime.now();
    DateTime initialDate = DateTime(now.year - 10, 1, 1);
    final currentText = _verifValueController.text.trim();
    final match = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(currentText);
    if (match != null) {
      final parsed = DateTime.tryParse(
        '${match.group(3)}-${match.group(2)}-${match.group(1)}',
      );
      if (parsed != null &&
          !parsed.isBefore(DateTime(1995, 1, 1)) &&
          !parsed.isAfter(now)) {
        initialDate = parsed;
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1995, 1, 1),
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir Salah Satu Anak',
    );
    if (picked != null) {
      setState(() {
        _verifValueController.text = DateHelper.toDmy(picked);
      });
    }
  }

  Future<void> _handleStep1Verify() async {
    if (!_step1FormKey.currentState!.validate()) return;
    HapticHelper.medium();

    final auth = context.read<AuthProvider>();
    final data = await auth.registerVerify(
      identifier: _identifierController.text.trim(),
      verificationValue: _verifValueController.text.trim(),
      verificationType: _verificationType,
    );

    if (!mounted) return;
    if (data != null && data['registration_token'] != null) {
      HapticHelper.confirmSuccess();
      final waliMap = data['wali'] is Map
          ? Map<String, dynamic>.from(data['wali'])
          : <String, dynamic>{};

      setState(() {
        _registrationToken = data['registration_token'].toString();
        _verifiedWali = waliMap;
        _usernameController.text = data['suggested_username']?.toString() ?? '';
        _noHpController.text = waliMap['no_hp']?.toString() ?? '';
        _currentStep = 2;
      });
    } else {
      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Verifikasi identitas keluarga gagal.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _handleStep2SendOtp() async {
    if (!_step2FormKey.currentState!.validate()) return;
    if (_registrationToken == null || _registrationToken!.isEmpty) return;

    HapticHelper.medium();
    final auth = context.read<AuthProvider>();
    final result = await auth.registerSendOtp(
      registrationToken: _registrationToken!,
      email: _emailController.text.trim(),
      username: _usernameController.text.trim(),
    );

    if (!mounted) return;
    if (result != null) {
      HapticHelper.confirmSuccess();
      final cooldown = (result['resend_cooldown_seconds'] is num)
          ? (result['resend_cooldown_seconds'] as num).toInt()
          : 60;
      setState(() {
        _otpMaskedEmail =
            result['email_masked']?.toString() ?? _emailController.text.trim();
        _otpController.clear();
        _currentStep = 3;
      });
      _startResendCountdown(cooldown);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                'Kode OTP telah dikirim ke email Anda.',
          ),
          backgroundColor: AppColors.hadirTextLight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } else {
      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal mengirimkan kode OTP ke email.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _handleResendOtp() async {
    if (_resendCountdown > 0) return;
    if (_registrationToken == null || _registrationToken!.isEmpty) return;

    HapticHelper.light();
    final auth = context.read<AuthProvider>();
    final result = await auth.registerSendOtp(
      registrationToken: _registrationToken!,
      email: _emailController.text.trim(),
      username: _usernameController.text.trim(),
    );

    if (!mounted) return;
    if (result != null) {
      HapticHelper.confirmSuccess();
      final cooldown = (result['resend_cooldown_seconds'] is num)
          ? (result['resend_cooldown_seconds'] as num).toInt()
          : 60;
      setState(() {
        _otpMaskedEmail =
            result['email_masked']?.toString() ?? _emailController.text.trim();
      });
      _startResendCountdown(cooldown);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                'Kode OTP baru telah dikirim ke email Anda.',
          ),
          backgroundColor: AppColors.hadirTextLight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } else {
      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal mengirim ulang kode OTP.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  Future<void> _handleStep3Complete() async {
    if (!_step3FormKey.currentState!.validate()) return;
    if (_registrationToken == null || _registrationToken!.isEmpty) return;

    HapticHelper.medium();
    SessionHelper.resetSessionExpiredFlag();
    SessionHelper.resetMaintenanceFlag();
    SessionHelper.resetAllProviders(context);

    final auth = context.read<AuthProvider>();
    final success = await auth.registerComplete(
      registrationToken: _registrationToken!,
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      otpCode: _otpController.text.trim(),
      noHp: _noHpController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;
    if (success) {
      _resendTimer?.cancel();
      HapticHelper.confirmSuccess();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Email terverifikasi! Akun Wali Murid berhasil diaktifkan.',
          ),
          backgroundColor: AppColors.hadirTextLight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );

      if (auth.isMaintenance) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => MaintenanceScreen(message: auth.maintenanceMessage),
          ),
          (route) => false,
        );
      } else {
        context.read<DashboardProvider>().fetchDashboard();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigationShell()),
          (route) => false,
        );
      }
    } else {
      HapticHelper.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal memverifikasi kode OTP.',
          ),
          backgroundColor: AppColors.roseDanger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: const CustomAppBar(
        titleText: 'Aktivasi Akun Wali',
        subtitleText: 'Pendaftaran Mandiri Wali - MDTHS',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step Indicator Pill (3 Langkah)
              M3StaggeredFadeSlide(
                index: 0,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStepChip(
                        stepNumber: 1,
                        label: 'Verifikasi',
                        active: _currentStep == 1,
                        completed: _currentStep > 1,
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStepChip(
                        stepNumber: 2,
                        label: 'Buat Akun',
                        active: _currentStep == 2,
                        completed: _currentStep > 2,
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStepChip(
                        stepNumber: 3,
                        label: 'OTP Email',
                        active: _currentStep == 3,
                        completed: false,
                        colorScheme: colorScheme,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              AnimatedSwitcher(
                duration: AppMotion.durationMedium1,
                child: _currentStep == 1
                    ? _buildStep1Form(auth, colorScheme, isDark)
                    : _currentStep == 2
                    ? _buildStep2Form(auth, colorScheme, isDark)
                    : _buildStep3OtpForm(auth, colorScheme, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepChip({
    required int stepNumber,
    required String label,
    required bool active,
    required bool completed,
    required ColorScheme colorScheme,
  }) {
    final isHighlighted = active || completed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: isHighlighted
            ? colorScheme.primary.withValues(alpha: 0.14)
            : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlighted
              ? colorScheme.primary.withValues(alpha: 0.45)
              : colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: isHighlighted
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: completed
                  ? const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    )
                  : Text(
                      '$stepNumber',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isHighlighted
                            ? Colors.white
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isHighlighted
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1Form(
    AuthProvider auth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return GlassCard(
      key: const ValueKey('step_1'),
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      enablePressAnimation: false,
      child: Form(
        key: _step1FormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verifikasi Identitas Keluarga',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Masukkan identitas yang terdaftar di madrasah untuk memastikan keamanan data keluarga Anda.',
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),

            TextFormField(
              controller: _identifierController,
              decoration: const InputDecoration(
                labelText: 'No. Registrasi Wali / No. KK / NISM Anak',
                hintText: 'Contoh: 50001 atau NISM anak',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Identitas keluarga wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            Text(
              'Pilih Metode Verifikasi Keamanan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text(
                      '4 Digit Akhir HP',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    selected: _verificationType == 'no_hp_4',
                    onSelected: (_) {
                      HapticHelper.segmentTick();
                      setState(() {
                        _verificationType = 'no_hp_4';
                        _verifValueController.clear();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text(
                      'Tgl Lahir Anak',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    selected: _verificationType == 'tanggal_lahir',
                    onSelected: (_) {
                      HapticHelper.segmentTick();
                      setState(() {
                        _verificationType = 'tanggal_lahir';
                        _verifValueController.clear();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_verificationType == 'no_hp_4')
              TextFormField(
                controller: _verifValueController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: '4 Digit Terakhir No. HP Terdaftar',
                  hintText: 'Contoh: 6789',
                  counterText: '',
                  prefixIcon: Icon(Icons.phone_android_rounded),
                ),
                validator: (val) {
                  final digits = (val ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length != 4) {
                    return 'Masukkan tepat 4 digit terakhir No. HP';
                  }
                  return null;
                },
              )
            else
              TextFormField(
                controller: _verifValueController,
                readOnly: true,
                onTap: _pickBirthDate,
                decoration: InputDecoration(
                  labelText: 'Tanggal Lahir Salah Satu Anak',
                  hintText: 'DD-MM-YYYY',
                  prefixIcon: const Icon(Icons.cake_outlined),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_month_rounded),
                    onPressed: _pickBirthDate,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Pilih tanggal lahir salah satu anak';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: M3ScaleOnPress(
                onTap: auth.isLoading ? null : _handleStep1Verify,
                pressedScale: 0.96,
                borderRadius: BorderRadius.circular(12),
                child: FilledButton(
                  onPressed: auth.isLoading ? null : _handleStep1Verify,
                  child: auth.isLoading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: isDark
                                ? AppColors.onPrimaryDark
                                : Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Verifikasi Identitas',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2Form(
    AuthProvider auth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final anakNames =
        (_verifiedWali?['anak_names'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return Column(
      key: const ValueKey('step_2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ringkasan Identitas Keluarga Terverifikasi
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_rounded,
                color: colorScheme.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kel. ${_verifiedWali?['nama_kepala_keluarga'] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'No. Reg: ${_verifiedWali?['no_registrasi'] ?? '-'} • Kampung: ${_verifiedWali?['kampung'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (anakNames.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Murid aktif: ${anakNames.join(', ')}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          enablePressAnimation: false,
          child: Form(
            key: _step2FormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buat Akun',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pastikan email yang dimasukkan aktif. Kami akan mengirimkan kode OTP 6-digit ke email Anda untuk verifikasi sebelum akun diaktifkan.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),

                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username Login',
                    hintText: 'Contoh: wali_50001',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (val) {
                    final trimmed = (val ?? '').trim();
                    if (trimmed.length < 4) {
                      return 'Username minimal 4 karakter';
                    }
                    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(trimmed)) {
                      return 'Hanya huruf, angka, strip (-), atau underscore (_)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Aktif (Untuk Verifikasi OTP)',
                    hintText: 'contoh@gmail.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (val) {
                    final trimmed = (val ?? '').trim();
                    if (trimmed.isEmpty ||
                        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
                      return 'Masukkan alamat email yang valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _noHpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'No. HP / WhatsApp (Opsional)',
                    hintText: '081234567890',
                    prefixIcon: Icon(Icons.phone_android_rounded),
                  ),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Baru',
                    hintText: 'Minimal 6 karakter',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.length < 6) {
                      return 'Kata sandi minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Kata Sandi',
                    prefixIcon: const Icon(Icons.lock_reset_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() => _obscureConfirm = !_obscureConfirm);
                      },
                    ),
                  ),
                  validator: (val) {
                    if (val != _passwordController.text) {
                      return 'Konfirmasi kata sandi tidak cocok';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: M3ScaleOnPress(
                    onTap: auth.isLoading ? null : _handleStep2SendOtp,
                    pressedScale: 0.96,
                    borderRadius: BorderRadius.circular(12),
                    child: FilledButton(
                      onPressed: auth.isLoading ? null : _handleStep2SendOtp,
                      child: auth.isLoading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: isDark
                                    ? AppColors.onPrimaryDark
                                    : Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Lanjut & Kirim Kode OTP',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.send_rounded, size: 18),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () {
                            HapticHelper.light();
                            setState(() => _currentStep = 1);
                          },
                    child: const Text(
                      'Ulangi Verifikasi Identitas',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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

  Widget _buildStep3OtpForm(
    AuthProvider auth,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    final targetEmail = _otpMaskedEmail ?? _emailController.text.trim();

    return Column(
      key: const ValueKey('step_3'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          enablePressAnimation: false,
          child: Form(
            key: _step3FormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.mark_email_read_rounded,
                      size: 32,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Verifikasi Kode OTP Email',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Masukkan 6 digit kode verifikasi yang telah dikirimkan ke alamat email:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  targetEmail,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 20),

                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 10,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Kode OTP (6 Digit)',
                    hintText: '••••••',
                    counterText: '',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                  validator: (val) {
                    final digits = (val ?? '').trim();
                    if (digits.length != 6) {
                      return 'Masukkan 6 digit kode OTP dari email Anda';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum menerima kode?',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (_resendCountdown > 0)
                      Text(
                        'Kirim ulang (${_resendCountdown}d)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      )
                    else
                      TextButton(
                        onPressed: auth.isLoading ? null : _handleResendOtp,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Kirim Ulang OTP',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kode OTP berlaku selama 15 menit. Periksa juga folder Spam/Junk jika email belum masuk di kotak masuk.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: M3ScaleOnPress(
                    onTap: auth.isLoading ? null : _handleStep3Complete,
                    pressedScale: 0.96,
                    borderRadius: BorderRadius.circular(12),
                    child: FilledButton(
                      onPressed: auth.isLoading ? null : _handleStep3Complete,
                      child: auth.isLoading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: isDark
                                    ? AppColors.onPrimaryDark
                                    : Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 19,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Verifikasi & Aktifkan Akun',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () {
                            HapticHelper.light();
                            setState(() {
                              _otpController.clear();
                              _currentStep = 2;
                            });
                          },
                    child: const Text(
                      'Ubah Email atau Data Akun',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
}
