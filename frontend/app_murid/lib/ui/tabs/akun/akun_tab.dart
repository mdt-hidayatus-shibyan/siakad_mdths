import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_version_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../../core/utils/session_helper.dart';
import '../../../providers/app_version_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../auth/login_screen.dart';
import '../../spmb/spmb_portal_screen.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/glass_card.dart';
import 'biodata_anak_screen.dart';
import 'buku_kasus_screen.dart';
import 'hubungi_admin_screen.dart';
import 'tentang_aplikasi_screen.dart';

class AkunTab extends StatefulWidget {
  const AkunTab({super.key});

  @override
  State<AkunTab> createState() => _AkunTabState();
}

class _AkunTabState extends State<AkunTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().fetchProfile();
      context.read<AppVersionProvider>().fetchAppVersion();
    });
  }

  void _showThemeDialog() {
    HapticHelper.medium();
    final themeProvider = context.read<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark
            ? AppColors.surfaceContainerDark
            : AppColors.surfaceContainerLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Pilih Tema Tampilan',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(
              ctx,
              title: 'Mode Terang',
              subtitle: 'Tampilan bersih & cerah (Default)',
              icon: Icons.light_mode_rounded,
              selected: themeProvider.themeMode == ThemeMode.light,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.light);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              ctx,
              title: 'Mode Gelap (AMOLED)',
              subtitle: 'Latar hitam pekat hemat baterai',
              icon: Icons.dark_mode_rounded,
              selected: themeProvider.themeMode == ThemeMode.dark,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.dark);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              ctx,
              title: 'Ikuti Sistem',
              subtitle: 'Menyesuaikan pengaturan perangkat',
              icon: Icons.brightness_auto_rounded,
              selected: themeProvider.themeMode == ThemeMode.system,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.system);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary.withValues(alpha: 0.14)
              : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }

  void _showColorPresetSheet() {
    HapticHelper.medium();
    final themeProvider = context.read<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark
          ? AppColors.surfaceContainerDark
          : AppColors.surfaceContainerLowestLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih Warna Aksen',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sesuaikan palet warna Material 3 Expressive aplikasi Anda.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: AppColors.presets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final preset = AppColors.presets[index];
                      final isSelected =
                          themeProvider.colorPresetKey == preset.key;
                      return InkWell(
                        onTap: () {
                          HapticHelper.segmentTick();
                          themeProvider.setColorPreset(preset.key);
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? preset.previewColor.withValues(alpha: 0.14)
                                : Theme.of(
                                    ctx,
                                  ).colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? preset.previewColor
                                  : Theme.of(ctx).colorScheme.outlineVariant
                                        .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: preset.previewColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    width: 2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      preset.name,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      preset.subtitle,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Theme.of(
                                          ctx,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: preset.previewColor,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openEditAkunDialog() {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    final usernameCtrl = TextEditingController(text: user.username ?? '');
    final emailCtrl = TextEditingController(text: user.email ?? '');
    final noHpCtrl = TextEditingController(text: user.noHp ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Edit Akun & WhatsApp',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameCtrl,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noHpCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. HP / WhatsApp',
                hintText: '081234567890',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await auth.updateAccount(
                username: usernameCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                noHp: noHpCtrl.text.trim(),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Data akun login berhasil diperbarui.'
                        : (auth.errorMessage ?? 'Gagal memperbarui akun.'),
                  ),
                  backgroundColor: ok
                      ? AppColors.hadirTextLight
                      : AppColors.roseDanger,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openChangePasswordDialog() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final auth = context.read<AuthProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Ubah Kata Sandi',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Saat Ini',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Kata Sandi Baru',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await auth.updatePassword(
                currentPassword: currentCtrl.text,
                newPassword: newCtrl.text,
                newPasswordConfirmation: confirmCtrl.text,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Kata sandi berhasil diperbarui.'
                        : (auth.errorMessage ?? 'Gagal mengubah kata sandi.'),
                  ),
                  backgroundColor: ok
                      ? AppColors.hadirTextLight
                      : AppColors.roseDanger,
                ),
              );
            },
            child: const Text('Perbarui'),
          ),
        ],
      ),
    );
  }

  void _openServerUrlDialog() {
    final urlCtrl = TextEditingController(text: ApiClient().baseUrl);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Pengaturan Server API',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: urlCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL Base API',
                hintText: 'https://mdt-hidayatus-shibyan.sch.id/api',
                prefixIcon: Icon(Icons.dns_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Default: ${ApiConstants.defaultBaseUrl}',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await ApiClient().updateBaseUrl(ApiConstants.defaultBaseUrl);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('URL Server dikembalikan ke default.'),
                ),
              );
            },
            child: const Text('Reset Default'),
          ),
          FilledButton(
            onPressed: () async {
              final nextUrl = urlCtrl.text.trim();
              if (nextUrl.isEmpty) return;
              final messenger = ScaffoldMessenger.of(context);
              await ApiClient().updateBaseUrl(nextUrl);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              messenger.showSnackBar(
                SnackBar(
                  content: Text('URL Server diperbarui ke $nextUrl'),
                  backgroundColor: AppColors.hadirTextLight,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    HapticHelper.warning();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Keluar Aplikasi?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Anda akan keluar dari akun Wali Murid pada perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.roseDanger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    SessionHelper.resetAllProviders(context);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = context.watch<AuthProvider>().user;
    final themeProvider = context.watch<ThemeProvider>();
    final selectedAnak = context.watch<DashboardProvider>().selectedAnak;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 100;

    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Akun Wali Murid'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
        children: [
          // 1. Kartu Profil Wali Murid
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                AppAvatar(
                  imageUrl: user?.photo,
                  name: user?.name ?? 'Wali Murid',
                  radius: 36,
                  borderRadius: BorderRadius.circular(20),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'Wali Murid',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'No. Reg: ${user?.noRegistrasi ?? '-'} • ${user?.totalAnak ?? 0} Murid Aktif',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Kepala Keluarga',
                  user?.kepalaKeluarga ?? 'Orang Tua / Wali',
                ),
                _buildInfoRow('Zonasi Kampung', user?.kampung ?? '-'),
                _buildInfoRow('Tahun Pelajaran', user?.tahunPelajaran ?? '-'),
                _buildInfoRow('Username', user?.username ?? '-'),
                _buildInfoRow('Email', user?.email ?? '-'),
                _buildInfoRow(
                  'No. WhatsApp',
                  (user?.noHp != null && user!.noHp!.isNotEmpty)
                      ? user.noHp!
                      : '-',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Data Murid & Kedisiplinan
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _buildMenuTile(
                  icon: Icons.badge_rounded,
                  title: 'Biodata Murid',
                  subtitle: selectedAnak != null
                      ? '${selectedAnak.namaLengkap} (${selectedAnak.nism})'
                      : 'Detail identitas murid & orang tua',
                  onTap: () {
                    if (selectedAnak == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Data murid belum dimuat. Buka Beranda terlebih dahulu.',
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BiodataAnakScreen(anak: selectedAnak),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.gavel_rounded,
                  title: 'Buku Kasus & Kedisiplinan',
                  subtitle: 'Rekap poin pelanggaran & catatan kedisiplinan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BukuKasusScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.school_rounded,
                  title: 'SPMB Online (Murid Baru)',
                  subtitle: 'Daftar anak baru & pantau status pendaftaran SPMB',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SpmbPortalScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Keamanan & Pengaturan Tampilan
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _buildMenuTile(
                  icon: Icons.manage_accounts_rounded,
                  title: 'Edit Akun & WhatsApp',
                  subtitle: user?.email ?? '-',
                  onTap: _openEditAkunDialog,
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.lock_reset_rounded,
                  title: 'Ubah Kata Sandi',
                  subtitle: 'Perbarui kata sandi keamanan akun Anda',
                  onTap: _openChangePasswordDialog,
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.brightness_6_rounded,
                  title: 'Tema Tampilan',
                  subtitle: 'Terang, Gelap AMOLED, atau Ikuti Sistem',
                  onTap: _showThemeDialog,
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.palette_outlined,
                  title: 'Warna Aksen Aplikasi',
                  subtitle: themeProvider.activePreset.name,
                  onTap: _showColorPresetSheet,
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.dns_outlined,
                  title: 'Pengaturan Server API',
                  subtitle: ApiClient().baseUrl,
                  onTap: _openServerUrlDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Bantuan & Tentang
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _buildMenuTile(
                  icon: Icons.support_agent_rounded,
                  title: 'Hubungi Admin / Bantuan',
                  subtitle: 'WhatsApp resmi, FAQ & kirim laporan kendala',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HubungiAdminScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang Aplikasi',
                  subtitle:
                      '${AppVersionConfig.appTitle} v${AppVersionConfig.version}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TentangAplikasiScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Keluar dari Akun'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.roseDanger,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: () {
        HapticHelper.light();
        onTap();
      },
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: colorScheme.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11.5, color: colorScheme.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
