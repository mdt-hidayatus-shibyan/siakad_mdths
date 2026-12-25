import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/haptic_helper.dart';
import '../../data/models/anak_model.dart';
import '../../providers/akademik_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/keuangan_provider.dart';
import '../../providers/murid_provider.dart';
import '../../providers/presensi_provider.dart';

/// Carousel Kartu Pelajar (Sisi Depan) sesuai desain cetak Kartu Pelajar backend
/// dengan animasi geser 3D, kilau cahaya, dan indikator halaman.
class ChildSwitcherBar extends StatefulWidget {
  final EdgeInsetsGeometry? margin;
  final bool compact;

  const ChildSwitcherBar({super.key, this.margin, this.compact = false});

  @override
  State<ChildSwitcherBar> createState() => _ChildSwitcherBarState();
}

class _ChildSwitcherBarState extends State<ChildSwitcherBar>
    with SingleTickerProviderStateMixin {
  PageController? _pageController;
  late final AnimationController _sheenController;

  int _currentIndex = 0;
  int _lastAnakCount = 0;
  bool _isProgrammaticAnimating = false;

  @override
  void initState() {
    super.initState();
    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sheenController.forward(from: 0.0);
    });
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _sheenController.dispose();
    super.dispose();
  }

  void _ensureController(
    int count,
    int initialIndex,
    double viewportFraction,
  ) {
    final safeIndex = count > 0 ? initialIndex.clamp(0, count - 1) : 0;

    if (_pageController == null ||
        _lastAnakCount != count ||
        (_pageController!.viewportFraction - viewportFraction).abs() > 0.02) {
      _pageController?.dispose();
      _currentIndex = safeIndex;
      _lastAnakCount = count;
      _pageController = PageController(
        initialPage: safeIndex,
        viewportFraction: viewportFraction,
      );
      return;
    }

    if (safeIndex != _currentIndex && !_isProgrammaticAnimating) {
      _currentIndex = safeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            _pageController == null ||
            !_pageController!.hasClients) {
          return;
        }
        final currentPage = _pageController!.page?.round() ?? _currentIndex;
        if (currentPage != safeIndex) {
          _isProgrammaticAnimating = true;
          _pageController!
              .animateToPage(
                safeIndex,
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
              )
              .whenComplete(() {
                if (mounted) {
                  _isProgrammaticAnimating = false;
                }
              });
        }
      });
    }
  }

  void _switchToAnak(BuildContext context, AnakModel anak) {
    final dashboard = context.read<DashboardProvider>();
    if (dashboard.selectedAnak?.id == anak.id) return;

    HapticHelper.medium();
    dashboard.switchAnak(anak);
    context.read<KeuanganProvider>().fetchAllKeuangan(anak.id, force: true);
    context.read<PresensiProvider>().fetchPresensi(anak.id, force: true);
    context.read<AkademikProvider>().fetchAkademik(anak.id, force: true);
    context.read<MuridProvider>().fetchDetailAnak(anak.id);
  }

  void _animateToIndex(int index) {
    if (_pageController == null || !_pageController!.hasClients) return;
    HapticHelper.light();
    _pageController!.animateToPage(
      index,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final anakList = dashboard.anakList;
    final selected = dashboard.selectedAnak;

    if (anakList.isEmpty) return const SizedBox.shrink();

    final selectedIndex = selected != null
        ? anakList.indexWhere((a) => a.id == selected.id)
        : 0;
    final safeSelectedIdx = selectedIndex >= 0 ? selectedIndex : 0;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isMulti = anakList.length > 1;
    // Rasio resmi Kartu Pelajar standar CR80: 85.6mm x 54mm (1.5852 : 1)
    const double cr80AspectRatio = 85.6 / 54.0;

    final verticalMargin = widget.margin != null
        ? EdgeInsets.only(
            top: (widget.margin as EdgeInsets?)?.top ?? 0,
            bottom: (widget.margin as EdgeInsets?)?.bottom ?? 0,
          )
        : EdgeInsets.only(
            top: widget.compact ? 4 : 6,
            bottom: widget.compact ? 4 : 6,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;

        final double horizontalCardPad = isMulti
            ? 7.0
            : (widget.margin == EdgeInsets.zero ? 0.0 : 16.0);

        // Batasi lebar maksimum kartu agar skala CR80 selalu proporsional & tidak lonjong
        final double rawCardWidth = widget.compact
            ? math.min(
                availableWidth * (isMulti ? 0.88 : 1.0) -
                    (horizontalCardPad * 2),
                360.0,
              )
            : math.min(
                availableWidth * (isMulti ? 0.86 : 1.0) -
                    (horizontalCardPad * 2),
                336.0,
              );

        final double cardWidth = rawCardWidth.clamp(240.0, 360.0);
        final double cardHeight = widget.compact
            ? 112.0
            : (cardWidth / cr80AspectRatio);

        final double desiredFraction = isMulti
            ? ((cardWidth + (horizontalCardPad * 2)) / availableWidth).clamp(
                0.45,
                0.90,
              )
            : 1.0;

        _ensureController(anakList.length, safeSelectedIdx, desiredFraction);

        return Padding(
          padding: verticalMargin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isMulti && !widget.compact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.badge_rounded,
                            size: 14,
                            color: Color(0xFF047857),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'KARTU PELAJAR (${anakList.length})',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Carousel Kartu Pelajar 3D (Skala Proporsional CR80)
              SizedBox(
                height: cardHeight + (widget.compact ? 10 : 16),
                child: PageView.builder(
                  controller: _pageController,
                  physics: isMulti
                      ? const BouncingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  itemCount: anakList.length,
                  onPageChanged: (index) {
                    if (_currentIndex != index) {
                      setState(() => _currentIndex = index);
                    }
                    _sheenController.forward(from: 0.0);
                    if (!_isProgrammaticAnimating &&
                        index >= 0 &&
                        index < anakList.length) {
                      _switchToAnak(context, anakList[index]);
                    }
                  },
                  itemBuilder: (context, index) {
                    final anak = anakList[index];

                    return AnimatedBuilder(
                      animation: _pageController!,
                      builder: (context, child) {
                        double pageOffset = _currentIndex.toDouble();
                        if (_pageController!.position.haveDimensions) {
                          pageOffset =
                              _pageController!.page ?? _currentIndex.toDouble();
                        }
                        final diff = (pageOffset - index).clamp(-1.0, 1.0);
                        final absDiff = diff.abs();
                        final scale = (1.0 - (absDiff * 0.065)).clamp(
                          0.92,
                          1.0,
                        );
                        final translateY = absDiff * 6.0;

                        return Transform.translate(
                          offset: Offset(0, translateY),
                          child: Transform.scale(
                            scale: scale,
                            alignment: Alignment.center,
                            child: child,
                          ),
                        );
                      },
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalCardPad,
                            2,
                            horizontalCardPad,
                            widget.compact ? 8 : 12,
                          ),
                          child: SizedBox(
                            width: cardWidth,
                            height: cardHeight,
                            child: _KartuPelajarFrontCard(
                              anak: anak,
                              index: index,
                              totalCards: anakList.length,
                              isSelected: index == _currentIndex,
                              compact: widget.compact,
                              sheenAnimation: _sheenController,
                              onTap: () {
                                if (index != _currentIndex) {
                                  _animateToIndex(index);
                                } else {
                                  HapticHelper.light();
                                  _sheenController.forward(from: 0.0);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Indikator Halaman Animasi (jika anak > 1)
              if (isMulti)
                Padding(
                  padding: EdgeInsets.only(top: widget.compact ? 0 : 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(anakList.length, (index) {
                      final active = index == _currentIndex;
                      return GestureDetector(
                        onTap: () => _animateToIndex(index),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3.5,
                            vertical: 4,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            width: active ? 22 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF047857)
                                  : const Color(
                                      0xFF047857,
                                    ).withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Sisi Depan Kartu Tanda Murid sesuai desain cetak backend (`kartu-pelajar/cetak.blade.php`)
class _KartuPelajarFrontCard extends StatelessWidget {
  final AnakModel anak;
  final int index;
  final int totalCards;
  final bool isSelected;
  final bool compact;
  final Animation<double> sheenAnimation;
  final VoidCallback onTap;

  const _KartuPelajarFrontCard({
    required this.anak,
    required this.index,
    required this.totalCards,
    required this.isSelected,
    required this.compact,
    required this.sheenAnimation,
    required this.onTap,
  });

  static const Color _emeraldDark = Color(0xFF065F46);
  static const Color _emeraldMain = Color(0xFF047857);
  static const Color _emeraldBorder = Color(0xFF059669);
  static const Color _goldDark = Color(0xFFD97706);
  static const Color _goldBright = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(compact ? 14 : 16);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(
            color: isSelected
                ? _emeraldBorder.withValues(alpha: 0.55)
                : const Color(0xFFCBD5E1),
            width: isSelected ? 1.2 : 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.14 : 0.07),
              blurRadius: isSelected ? 16 : 8,
              offset: Offset(0, isSelected ? 6 : 3),
              spreadRadius: -2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              // Watermark shield lembut di kanan bawah (sesuai bi-shield-check watermark)
              Positioned(
                right: compact ? -14 : -22,
                bottom: compact ? -18 : -28,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -15 * math.pi / 180,
                    child: Icon(
                      Icons.verified_user_outlined,
                      size: compact ? 88 : 138,
                      color: _emeraldMain.withValues(alpha: 0.045),
                    ),
                  ),
                ),
              ),

              // Konten utama Kartu Pelajar
              compact ? _buildCompactCard() : _buildFullFrontCard(),

              // Scrim ringan untuk kartu non-aktif (tanpa Opacity saveLayer)
              if (!isSelected)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                ),

              // Efek kilau cahaya halus saat kartu digeser / diketuk
              if (isSelected)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: sheenAnimation,
                      builder: (context, _) {
                        final t = Curves.easeInOut.transform(
                          sheenAnimation.value,
                        );
                        if (t <= 0.0 || t >= 1.0) {
                          return const SizedBox.shrink();
                        }
                        final beginX = -1.8 + (t * 3.6);
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(beginX, -1.0),
                              end: Alignment(beginX + 0.8, 1.0),
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(alpha: 0.24),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullFrontCard() {
    final ttl = '${anak.tempatLahir ?? "-"}, ${anak.tanggalLahir ?? "-"}';
    final alamat = anak.kampung ?? anak.alamat ?? '-';
    final barcodeValue = (anak.nism.isNotEmpty && anak.nism != '-')
        ? anak.nism
        : '${anak.id}';

    // Kanvas referensi proporsional 4x dari standar CR80 (85.6mm x 54mm = 342.4 x 216.0)
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: 342.4,
        height: 216.0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. HEADER KOP MADRASAH (19mm -> 74px)
            Container(
              height: 74,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_emeraldDark, _emeraldMain],
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: Image.asset(
                      'assets/logo_mdt.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'KARTU TANDA MURID',
                                style: TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.3,
                                  color: Color(0xFFD1FAE5),
                                ),
                              ),
                            ),
                            if (totalCards > 1)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${index + 1}/$totalCards',
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'MADRASAH DINIYAH TAKMILIYAH',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.35,
                            height: 1.15,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'HIDAYATUS SHIBYAN',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.45,
                            height: 1.15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Jl. Jokotole No. 32B Desa Somor Koneng Kec. Kwanyar Kab. Bangkalan, 69163',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 5.8,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFECFDF5),
                          ),
                        ),
                        const Text(
                          '6285104044033, madrasah.hidas@gmail.com',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 5.8,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFECFDF5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. GARIS AKSEN EMAS (1.5mm -> 5.5px)
            Container(
              height: 5.5,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_goldDark, _goldBright, _goldDark],
                ),
              ),
            ),

            // 3. KONTEN IDENTITAS (Foto 3x4 + Tabel Data + Barcode)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kolom Kiri: Box Foto 3x4 (20mm x 26mm -> 74 x 94) + Masa Berlaku
                    SizedBox(
                      width: 78,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildPhoto3x4(width: 74, height: 94),
                          const SizedBox(height: 3.5),
                          const Text(
                            'MASA BERLAKU',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 5.2,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: Color(0xFF71717A),
                            ),
                          ),
                          const Text(
                            'SELAMA MENJADI\nMURID AKTIF',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 6.0,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              letterSpacing: 0.3,
                              color: _emeraldMain,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Kolom Kanan: Data Identitas + Barcode Code 128
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDataRow(
                            label: 'NISM',
                            value: anak.nism,
                            valueColor: _emeraldMain,
                            valueWeight: FontWeight.w900,
                            valueSize: 10.0,
                          ),
                          const SizedBox(height: 2.5),
                          _buildDataRow(
                            label: 'NAMA',
                            value: anak.namaLengkap.toUpperCase(),
                            valueColor: const Color(0xFF18181B),
                            valueWeight: FontWeight.w900,
                            valueSize: 10.8,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 2.5),
                          _buildDataRow(
                            label: 'TTL',
                            value: ttl,
                            valueColor: const Color(0xFF27272A),
                            valueWeight: FontWeight.w700,
                            valueSize: 9.0,
                          ),
                          const SizedBox(height: 2.5),
                          _buildDataRow(
                            label: 'ALAMAT',
                            value: alamat,
                            valueColor: const Color(0xFF27272A),
                            valueWeight: FontWeight.w700,
                            valueSize: 9.0,
                            maxLines: 2,
                          ),

                          const Spacer(),

                          // Garis pemisah + Barcode NISM (Code 128)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 5),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: Color(0xFFE4E4E7),
                                  width: 0.9,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 96,
                                      height: 24,
                                      child: CustomPaint(
                                        painter: _Code128BarcodePainter(
                                          data: barcodeValue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'NISM : $barcodeValue',
                                      style: const TextStyle(
                                        fontSize: 6.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.9,
                                        color: Color(0xFF71717A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 6),
                                if (anak.ruangan != null &&
                                    anak.ruangan!.isNotEmpty &&
                                    anak.ruangan != '-')
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomRight,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _emeraldMain.withValues(
                                            alpha: 0.10,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: _emeraldBorder.withValues(
                                              alpha: 0.25,
                                            ),
                                            width: 0.7,
                                          ),
                                        ),
                                        child: Text(
                                          'Ruangan Tahun ini : ${anak.ruangan}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 7.2,
                                            fontWeight: FontWeight.w900,
                                            color: _emeraldMain,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactCard() {
    final barcodeValue = (anak.nism.isNotEmpty && anak.nism != '-')
        ? anak.nism
        : '${anak.id}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header emerald ringkas
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_emeraldDark, _emeraldMain],
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: Image.asset(
                  'assets/logo_mdt.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'KARTU TANDA MURID • MDT HIDAYATUS SHIBYAN',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: Colors.white,
                  ),
                ),
              ),
              if (totalCards > 1)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    '${index + 1}/$totalCards',
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Garis emas tipis
        Container(
          height: 3,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_goldDark, _goldBright, _goldDark],
            ),
          ),
        ),

        // Body ringkas: Foto 3x4 mini + Nama + NISM + Ruangan + Mini Barcode
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              children: [
                _buildPhoto3x4(width: 40, height: 52, borderWidth: 1.2),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        anak.namaLengkap.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                          color: Color(0xFF18181B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'NISM: ${anak.nism}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _emeraldMain,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: const BoxDecoration(
                              color: Color(0xFFA1A1AA),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              anak.ruangan ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF52525B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 96,
                        height: 13,
                        child: CustomPaint(
                          painter: _Code128BarcodePainter(data: barcodeValue),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoto3x4({
    required double width,
    required double height,
    double borderWidth = 1.5,
  }) {
    final resolvedUrl = ApiClient.resolveImageUrl(anak.foto);

    Widget fallback = Container(
      color: const Color(0xFFE4E4E7),
      alignment: Alignment.bottomCenter,
      child: Icon(
        Icons.person_rounded,
        size: width * 0.82,
        color: const Color(0xFFA1A1AA),
      ),
    );

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _emeraldBorder, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5.5),
        child: (resolvedUrl != null && resolvedUrl.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: resolvedUrl,
                fit: BoxFit.cover,
                alignment: const Alignment(0.0, -0.55),
                memCacheWidth: (width * 2.5).toInt().clamp(90, 220),
                placeholder: (_, __) => fallback,
                errorWidget: (_, __, ___) => fallback,
              )
            : fallback,
      ),
    );
  }

  Widget _buildDataRow({
    required String label,
    required String value,
    required Color valueColor,
    required FontWeight valueWeight,
    required double valueSize,
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 8.2,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: Color(0xFF71717A),
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFFA1A1AA),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: valueSize,
              fontWeight: valueWeight,
              height: 1.15,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Code 128B Barcode Painter (asli, bisa di-scan offline tanpa koneksi pihak ketiga)
class _Code128BarcodePainter extends CustomPainter {
  final String data;

  const _Code128BarcodePainter({required this.data});

  // Tabel pola bar-space Code 128 (kode 0..106)
  static const List<String> _patterns = [
    '212222',
    '222122',
    '222221',
    '121223',
    '121322',
    '131222',
    '122213',
    '122312',
    '132212',
    '221213',
    '221312',
    '231212',
    '112232',
    '122132',
    '122231',
    '113222',
    '123122',
    '123221',
    '223211',
    '221132',
    '221231',
    '213212',
    '223112',
    '312131',
    '311222',
    '321122',
    '321221',
    '312212',
    '322112',
    '322211',
    '212123',
    '212321',
    '232121',
    '111323',
    '131123',
    '131321',
    '112313',
    '132113',
    '132311',
    '211313',
    '231113',
    '231311',
    '112133',
    '112331',
    '132131',
    '113123',
    '113321',
    '133121',
    '313121',
    '211331',
    '231131',
    '213113',
    '213311',
    '213131',
    '311123',
    '311321',
    '331121',
    '312113',
    '312311',
    '332111',
    '314111',
    '221411',
    '431111',
    '111224',
    '111422',
    '121124',
    '121421',
    '141122',
    '141221',
    '112214',
    '112412',
    '122114',
    '122411',
    '142112',
    '142211',
    '241211',
    '221114',
    '413111',
    '241112',
    '134111',
    '111242',
    '121142',
    '121241',
    '114212',
    '124112',
    '124211',
    '411212',
    '421112',
    '421211',
    '212141',
    '214121',
    '412121',
    '111143',
    '111341',
    '131141',
    '114113',
    '114311',
    '411113',
    '411311',
    '113141',
    '114131',
    '311141',
    '411131',
    '211412',
    '211214',
    '211232',
    '2331112',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final text = data.trim().isEmpty ? '0000' : data.trim();
    final codes = <int>[104]; // Start Code B
    int checksum = 104;

    for (int i = 0; i < text.length; i++) {
      final charCode = text.codeUnitAt(i);
      final code = (charCode >= 32 && charCode <= 126) ? (charCode - 32) : 0;
      codes.add(code);
      checksum += code * (i + 1);
    }

    codes.add(checksum % 103); // Check digit
    codes.add(106); // Stop

    final buffer = StringBuffer();
    for (final c in codes) {
      buffer.write(_patterns[c]);
    }
    final patternStr = buffer.toString();

    int totalModules = 0;
    for (int i = 0; i < patternStr.length; i++) {
      totalModules += patternStr.codeUnitAt(i) - 48;
    }
    if (totalModules <= 0) return;

    final moduleWidth = size.width / totalModules;
    final paint = Paint()
      ..color = const Color(0xFF18181B)
      ..style = PaintingStyle.fill;

    double x = 0;
    for (int i = 0; i < patternStr.length; i++) {
      final w = (patternStr.codeUnitAt(i) - 48) * moduleWidth;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w;
    }
  }

  @override
  bool shouldRepaint(covariant _Code128BarcodePainter oldDelegate) =>
      oldDelegate.data != data;
}
