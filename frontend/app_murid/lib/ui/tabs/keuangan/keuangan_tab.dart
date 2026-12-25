import 'package:flutter/material.dart';
import '../tagihan/tagihan_tab.dart';

export '../tagihan/tagihan_tab.dart';
export '../tabungan/tabungan_screen.dart';
export '../koperasi/koperasi_screen.dart';
export 'kas_ruangan_screen.dart';

/// Legacy alias for [TagihanTab] for backward compatibility
class KeuanganTab extends StatelessWidget {
  final int initialTabIndex;
  final bool isActive;

  const KeuanganTab({
    super.key,
    this.initialTabIndex = 0,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return TagihanTab(initialTabIndex: initialTabIndex, isActive: isActive);
  }
}
