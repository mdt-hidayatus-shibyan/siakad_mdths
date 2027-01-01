import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../providers/printer_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_badge_chip.dart';

class PengaturanPrinterScreen extends StatefulWidget {
  const PengaturanPrinterScreen({super.key});

  @override
  State<PengaturanPrinterScreen> createState() =>
      _PengaturanPrinterScreenState();
}

class _PengaturanPrinterScreenState extends State<PengaturanPrinterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PrinterProvider>().scanPairedDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final printer = context.watch<PrinterProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Printer Thermal Bluetooth',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: printer.isScanning ? null : printer.scanPairedDevices,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = ResponsiveLayout.horizontalPadding(constraints.maxWidth);
          final isTwoCol = constraints.maxWidth >= 760;

          final statusCard = GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Status Printer',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    StatusBadgeChip(
                      label: printer.isConnected
                          ? 'Terhubung'
                          : 'Belum Terhubung',
                      tone: printer.isConnected
                          ? BadgeTone.success
                          : BadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  printer.connectedName != null
                      ? '${printer.connectedName} (${printer.connectedMac})'
                      : 'Pilih printer thermal Bluetooth yang sudah paired di perangkat.',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Kertas 58mm'),
                        selected: printer.paperSizeMm == 58,
                        onSelected: (_) => printer.setPaperSize(58),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Kertas 80mm'),
                        selected: printer.paperSizeMm == 80,
                        onSelected: (_) => printer.setPaperSize(80),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Auto-Print Setelah Checkout',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  value: printer.autoPrint,
                  onChanged: printer.setAutoPrint,
                ),
                if (printer.isConnected)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: printer.isPrinting
                              ? null
                              : () async {
                                  final ok = await printer.testPrint();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ok
                                            ? 'Test print berhasil!'
                                            : 'Gagal melakukan test print.',
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.print_rounded, size: 18),
                          label: const Text('Test Print'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: printer.disconnect,
                        child: const Text('Putuskan'),
                      ),
                    ],
                  ),
              ],
            ),
          );

          final pairedSection = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Perangkat Bluetooth Terpasang (Paired)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (printer.statusMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    printer.statusMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              if (printer.isScanning)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                ...printer.pairedDevices.map(
                  (dev) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.print_outlined),
                        title: Text(
                          dev.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(dev.macAdress),
                        trailing: FilledButton.tonal(
                          onPressed: () => printer.connectDevice(dev),
                          child: Text(
                            printer.connectedMac == dev.macAdress &&
                                    printer.isConnected
                                ? 'Aktif'
                                : 'Hubungkan',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );

          if (isTwoCol) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 32),
              child: ResponsiveCenter(
                maxWidth: 1040,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: statusCard),
                    const SizedBox(width: 18),
                    Expanded(flex: 6, child: pairedSection),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
            children: [
              ResponsiveCenter(
                maxWidth: 640,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    statusCard,
                    const SizedBox(height: 16),
                    pairedSection,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
