import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';
import 'package:fitin_app/features/home/presentation/widgets/hero_carousel.dart';
import 'package:fitin_app/features/home/presentation/widgets/home_header.dart';
import 'package:fitin_app/features/home/presentation/widgets/recent_strip.dart';
import 'package:fitin_app/features/home/presentation/widgets/section_header.dart';
import 'package:fitin_app/features/home/presentation/widgets/stylist_prompt_card.dart';
import 'package:fitin_app/features/home/presentation/widgets/wardrobe_summary.dart';
import 'package:fitin_app/features/home/presentation/widgets/wishlist_summary_card.dart';

/// Home: hero carousel, stat bar, ringkasan wishlist, ajakan stylist,
/// dan tiga item terakhir dipakai.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(homeFeedProvider);

    return SafeArea(
      bottom: false,
      child: feed.when(
        loading: () => const _HomeLoading(),
        error: (error, stackTrace) =>
            _HomeError(onRetry: () => ref.invalidate(homeContentProvider)),
        data: (data) {
          if (data.stats.isEmpty) return _HomeEmpty(feed: data);
          return _HomeContent(
            feed: data,
            autoAdvance: ref.watch(heroAutoAdvanceProvider),
          );
        },
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.feed, required this.autoAdvance});

  final HomeFeed feed;
  final bool autoAdvance;

  static const _side = EdgeInsets.symmetric(horizontal: AppSpace.screenMargin);
  static const _leftOnly = EdgeInsets.only(left: AppSpace.screenMargin);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();

    final greeting = now.hour < 12
        ? l.homeGreetingMorning(feed.userName)
        : now.hour < 18
        ? l.homeGreetingAfternoon(feed.userName)
        : l.homeGreetingEvening(feed.userName);
    final weekday = DateFormat('EEEE', l.localeName).format(now);

    return ListView(
      padding: const EdgeInsets.only(
        top: 8,
        bottom: AppSpace.contentBottomInset,
      ),
      children: [
        Padding(
          padding: _side,
          child: HomeHeader(
            initial: _initial(feed.userName),
            onAvatarTap: () => context.go('/profile'),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: _side,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppType.heroTitle.copyWith(color: AppColors.ink1),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                l.homeSupportLine(weekday, feed.weatherLabel, feed.stats.ready),
                style: AppType.support.copyWith(color: AppColors.support1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: _leftOnly,
          child: HeroCarousel(
            slides: feed.heroSlides,
            pieceCount: feed.stats.total,
            autoAdvance: autoAdvance,
            onSlideTap: (slide) => context.go(slide.route),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: _side,
          child: WardrobeSummary(stats: feed.stats),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: _side,
          child: SectionHeader(
            title: l.sectionYourWishlist,
            actionLabel: l.actionSeeAll,
            onAction: () => context.go('/wishlist'),
          ),
        ),
        Padding(
          padding: _side,
          child: WishlistSummaryCard(
            wishlist: feed.wishlist,
            onTap: () => context.go('/wishlist'),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: _side,
          child: SectionHeader(
            title: l.sectionAiStylist,
            actionLabel: l.actionAsk,
            onAction: () => context.go('/stylist'),
          ),
        ),
        Padding(
          padding: _side,
          child: StylistPromptCard(
            prompt: feed.stylist,
            onSuggestionTap: (_) => context.go('/stylist'),
          ),
        ),
        if (feed.recentItems.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: _side,
            child: SectionHeader(title: l.sectionRecentlyWorn),
          ),
          Padding(
            padding: _side,
            child: RecentStrip(
              items: feed.recentItems,
              onItemTap: (_) => context.go('/closet'),
            ),
          ),
        ],
      ],
    );
  }

  String _initial(String name) => homeInitial(name);
}

String homeInitial(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? 'A' : trimmed.substring(0, 1).toUpperCase();
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accent1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.homeLoading,
            style: AppType.cardDetail.copyWith(color: AppColors.support1),
          ),
        ],
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 32,
              color: AppColors.label3,
            ),
            const SizedBox(height: 12),
            Text(
              l.homeErrorTitle,
              style: AppType.sectionTitle.copyWith(color: AppColors.ink1),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l.homeErrorBody,
              style: AppType.support.copyWith(color: AppColors.support1),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l.homeRetry,
              expanded: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Home untuk closet kosong: tetap ada carousel perkenalan dan panduan
/// tiga langkah, supaya layar tidak terasa kosong tapi tidak memakai angka
/// atau item palsu.
class _HomeEmpty extends ConsumerWidget {
  const _HomeEmpty({required this.feed});

  final HomeFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? l.homeGreetingMorning(feed.userName)
        : now.hour < 18
        ? l.homeGreetingAfternoon(feed.userName)
        : l.homeGreetingEvening(feed.userName);

    final slides = [
      HeroSlide(
        kind: HeroKind.dailyEdit,
        asset: 'assets/images/hero_edit.png',
        route: '/closet/add',
        scrimOpacity: 0.34,
        eyebrow: l.homeEmptySlide1Eyebrow,
        title: l.homeEmptySlide1Title,
        cta: l.homeEmptySlide1Cta,
      ),
      HeroSlide(
        kind: HeroKind.wishlist,
        asset: 'assets/images/hero_wishlist.png',
        route: '/wishlist',
        scrimOpacity: 0.42,
        eyebrow: l.homeEmptySlide2Eyebrow,
        title: l.homeEmptySlide2Title,
        cta: l.homeEmptySlide2Cta,
      ),
      HeroSlide(
        kind: HeroKind.stylist,
        asset: 'assets/images/hero_stylist.png',
        route: '/stylist',
        scrimOpacity: 0.5,
        eyebrow: l.homeEmptySlide3Eyebrow,
        title: l.homeEmptySlide3Title,
        cta: l.homeEmptySlide3Cta,
      ),
    ];

    final wearCount = ref.watch(wearLogProvider).value?.length ?? 0;
    final steps = [
      (
        label: l.homeStep1,
        detail: l.homeStep1Detail,
        done: feed.stats.total > 0,
      ),
      (label: l.homeStep2, detail: l.homeStep2Detail, done: wearCount > 0),
      (
        label: l.homeStep3,
        detail: l.homeStep3Detail,
        done: feed.wishlist.count > 0,
      ),
    ];
    final done = steps.where((step) => step.done).length;

    return ListView(
      padding: const EdgeInsets.only(
        top: 8,
        bottom: AppSpace.contentBottomInset,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: HomeHeader(
            initial: homeInitial(feed.userName),
            onAvatarTap: () => context.go('/profile'),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: Text(
            greeting,
            style: AppType.heroTitle.copyWith(color: AppColors.ink1),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: AppSpace.screenMargin),
          child: HeroCarousel(
            key: const ValueKey('home-empty-carousel'),
            slides: slides,
            pieceCount: feed.stats.total,
            autoAdvance: ref.watch(heroAutoAdvanceProvider),
            onSlideTap: (slide) => context.go(slide.route),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface1,
              borderRadius: BorderRadius.circular(AppSpace.radiusCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.homeEmptyTitle,
                  style: AppType.sectionTitle.copyWith(color: AppColors.ink1),
                ),
                const SizedBox(height: 6),
                Text(
                  l.homeEmptyBody,
                  style: AppType.support.copyWith(color: AppColors.support1),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: l.homeEmptyCta,
                  onPressed: () => context.push('/closet/add'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.homeGettingStarted,
                  style: AppType.sectionLabel.copyWith(color: AppColors.label1),
                ),
              ),
              Text(
                l.homeProgress(done),
                style: AppType.cardDetail.copyWith(color: AppColors.support1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: Container(
            key: const ValueKey('home-empty-checklist'),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSpace.radiusCard),
              border: Border.all(color: AppColors.border1),
            ),
            child: Column(
              children: [
                for (var index = 0; index < steps.length; index++) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      color: AppColors.border1,
                      indent: 16,
                      endIndent: 16,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          steps[index].done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: steps[index].done
                              ? AppColors.readyDeep
                              : AppColors.label3,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                steps[index].label,
                                style: AppType.cardTitle.copyWith(
                                  color: AppColors.ink2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                steps[index].detail,
                                style: AppType.support.copyWith(
                                  color: AppColors.support1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
