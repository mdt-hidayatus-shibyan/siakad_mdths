import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/currency_helper.dart';
import '../../../widgets/glass_card.dart';

class KatalogItemCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double price;
  final int stock;
  final String unit;
  final String? imageUrl;
  final bool isPaket;
  final int qtyInCart;
  final VoidCallback onTap;

  const KatalogItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.stock,
    required this.unit,
    this.imageUrl,
    this.isPaket = false,
    this.qtyInCart = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isHabis = stock <= 0;

    return InkWell(
      onTap: isHabis ? null : onTap,
      borderRadius: BorderRadius.circular(22),
      child: Opacity(
        opacity: isHabis ? 0.52 : 1.0,
        child: GlassCard(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: imageUrl != null
                          ? CachedNetworkImage(
                              imageUrl: imageUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => _placeholder(cs),
                            )
                          : _placeholder(cs),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isPaket
                              ? const Color(0xFF1D4ED8)
                              : (isHabis
                                    ? const Color(0xFFDC2626)
                                    : Colors.black.withValues(alpha: 0.65)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isHabis ? 'Habis' : 'Stok $stock',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (qtyInCart > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${qtyInCart}x',
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      CurrencyHelper.formatRupiah(price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: isHabis
                          ? cs.surfaceContainerHighest
                          : cs.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: isHabis ? cs.onSurfaceVariant : cs.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) {
    return Center(
      child: Icon(
        isPaket ? Icons.inventory_rounded : Icons.shopping_bag_outlined,
        size: 30,
        color: cs.onSurfaceVariant.withValues(alpha: 0.5),
      ),
    );
  }
}
