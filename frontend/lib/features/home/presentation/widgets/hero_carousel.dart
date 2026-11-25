import 'dart:async';

import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Hero carousel 3 slide dengan kartu berikutnya mengintip 36 px di kanan
/// (geometri Figma: kartu 322, gap 10, layar 390, margin kiri 22).
///
/// Bisa digeser manual, punya dot yang bisa ditekan, dan auto-advance tiap
/// 6 detik (dimatikan lewat provider saat widget test).
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.slides,
    required this.pieceCount,
    this.autoAdvance = true,
    this.onSlideTap,
  });

  final List<HeroSlide> slides;
  final int pieceCount;
  final bool autoAdvance;
  final ValueChanged<HeroSlide>? onSlideTap;

  static const height = 146.0;
  static const _gap = 10.0;
  static const _leftMargin = 22.0;

  /// Gap + lebar peek yang terlihat.
  static const _rightInset = 46.0;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  static const _autoAdvanceEvery = Duration(seconds: 6);

  PageController? _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final viewport = (screenWidth - HeroCarousel._leftMargin).clamp(
      200.0,
      1200.0,
    );
    final fraction =
        ((viewport - HeroCarousel._rightInset + HeroCarousel._gap) / viewport)
            .clamp(0.6, 1.0);
    _controller = PageController(viewportFraction: fraction);
    _startTimer();
  }

  @override
  void didUpdateWidget(HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoAdvance != widget.autoAdvance) {
      widget.autoAdvance ? _startTimer() : _timer?.cancel();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (!widget.autoAdvance || widget.slides.length < 2) return;
    _timer = Timer.periodic(_autoAdvanceEvery, (_) {
      final controller = _controller;
      if (!mounted || controller == null || !controller.hasClients) return;
      controller.animateToPage(
        (_index + 1) % widget.slides.length,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _goTo(int index) {
    _controller?.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox(height: HeroCarousel.height);

    return SizedBox(
      height: HeroCarousel.height,
      child: PageView.builder(
        controller: controller,
        padEnds: false,
        onPageChanged: (index) => setState(() => _index = index),
        itemCount: widget.slides.length,
        itemBuilder: (context, index) {
          final slide = widget.slides[index];
          return Padding(
            padding: const EdgeInsets.only(right: HeroCarousel._gap),
            child: _HeroCard(
              slide: slide,
              index: index,
              total: widget.slides.length,
              pieceCount: widget.pieceCount,
              onTap: widget.onSlideTap == null
                  ? null
                  : () => widget.onSlideTap!(slide),
              onDotTap: _goTo,
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.slide,
    required this.index,
    required this.total,
    required this.pieceCount,
    required this.onDotTap,
    this.onTap,
  });

  final HeroSlide slide;
  final int index;
  final int total;
  final int pieceCount;
  final ValueChanged<int> onDotTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fallback = switch (slide.kind) {
      HeroKind.dailyEdit => (
        eyebrow: l.heroDailyEyebrow,
        title: l.heroDailyTitle,
        cta: l.heroDailyCta,
      ),
      HeroKind.wishlist => (
        eyebrow: l.heroWishlistEyebrow,
        title: l.heroWishlistTitle,
        cta: l.heroWishlistCta,
      ),
      HeroKind.stylist => (
        eyebrow: l.heroStylistEyebrow,
        title: l.heroStylistTitle(pieceCount),
        cta: l.heroStylistCta,
      ),
    };
    final eyebrow = slide.eyebrow ?? fallback.eyebrow;
    final title = slide.title ?? fallback.title;
    final cta = slide.cta ?? fallback.cta;

    return Semantics(
      button: onTap != null,
      label: '$title. $cta',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ItemPhoto(
                source: slide.asset,
                fit: BoxFit.cover,
                cacheWidth: 700,
              ),
              ColoredBox(
                color: AppColors.scrim.withValues(alpha: slide.scrimOpacity),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      style: AppType.badge.copyWith(
                        color: AppColors.white.withValues(alpha: 0.82),
                        letterSpacing: 0.9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppType.heroTitle.copyWith(
                              color: AppColors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CtaPill(label: cta),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _PageDots(count: total, pageIndex: index, onTap: onDotTap),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CtaPill extends StatelessWidget {
  const _CtaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label  ›',
        style: AppType.chip.copyWith(
          fontSize: 10,
          height: 16 / 10,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        maxLines: 1,
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.pageIndex,
    required this.onTap,
  });

  final int count;
  final int pageIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == pageIndex,
            label: 'Slide ${i + 1}',
            child: GestureDetector(
              key: ValueKey('hero-dot-$pageIndex-$i'),
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == pageIndex ? 14 : 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i == pageIndex
                        ? AppColors.white
                        : AppColors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
