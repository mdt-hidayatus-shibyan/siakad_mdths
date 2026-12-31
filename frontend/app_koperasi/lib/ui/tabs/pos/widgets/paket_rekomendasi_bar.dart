import 'package:flutter/material.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../../data/models/paket_koperasi_model.dart';

class PaketRekomendasiBar extends StatelessWidget {
  final String levelNama;
  final List<PaketKoperasiModel> pakets;
  final void Function(PaketKoperasiModel paket) onAddPaket;

  const PaketRekomendasiBar({
    super.key,
    required this.levelNama,
    required this.pakets,
    required this.onAddPaket,
  });

  @override
  Widget build(BuildContext context) {
    if (pakets.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 15, color: cs.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Rekomendasi Paket Kelas ($levelNama)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pakets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final pkt = pakets[i];
                final enabled = pkt.stokTersedia > 0;
                return ActionChip(
                  onPressed: enabled ? () => onAddPaket(pkt) : null,
                  avatar: Icon(
                    Icons.add_shopping_cart_rounded,
                    size: 16,
                    color: enabled ? cs.primary : cs.onSurfaceVariant,
                  ),
                  label: Text(
                    '${pkt.namaPaket} • ${CurrencyHelper.formatRupiah(pkt.hargaPaket)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
