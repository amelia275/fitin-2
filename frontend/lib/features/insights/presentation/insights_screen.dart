import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/dates.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/features/insights/application/insights_providers.dart';
import 'package:fitin_app/features/insights/domain/insights_summary.dart';

/// 09 / 09a — Wear Insights.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(insightsProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final locale = Localizations.localeOf(context).languageCode;
    final offset = ref.watch(insightsPeriodOffsetProvider);
    final today = ref.read(insightsNowProvider);
    final day = today.day > 28 ? 28 : today.day;
    final effectiveNow = DateTime(today.year, today.month - offset, day);
    final periodLabel = offset == 0 ? l.insightsThisMonth : l.insightsLastMonth;
    final periodSection = offset == 0
        ? l.insightsPeriodThisMonth
        : l.insightsPeriodLastMonth;
    final previousMonth = previousMonthName(effectiveNow, locale: locale);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.screenMargin,
          8,
          AppSpace.screenMargin,
          AppSpace.contentBottomInset + bottomInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.insightsHeading,
                    style: AppType.title.copyWith(color: AppColors.ink2),
                  ),
                ),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    key: const ValueKey('insights-period'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      final chosen = await showModalBottomSheet<int>(
                        context: context,
                        useRootNavigator: true,
                        backgroundColor: Colors.transparent,
                        barrierColor: AppColors.scrim38,
                        builder: (sheetContext) => Container(
                          padding: EdgeInsets.fromLTRB(
                            24,
                            12,
                            24,
                            22 + MediaQuery.paddingOf(sheetContext).bottom,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final option in [0, 1]) ...[
                                Semantics(
                                  button: true,
                                  child: GestureDetector(
                                    key: ValueKey('insights-period-$option'),
                                    onTap: () =>
                                        Navigator.of(sheetContext).pop(option),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Text(
                                        option == 0
                                            ? AppLocalizations.of(sheetContext)
                                                  .insightsThisMonth
                                            : AppLocalizations.of(sheetContext)
                                                  .insightsLastMonth,
                                        style: AppType.body.copyWith(
                                          fontSize: 14,
                                          color: AppColors.ink2,
                                          fontWeight: option == offset
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (option == 0)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border5,
                                  ),
                              ],
                            ],
                          ),
                        ),
                      );
                      if (chosen != null) {
                        ref
                            .read(insightsPeriodOffsetProvider.notifier)
                            .set(chosen);
                      }
                    },
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppColors.border2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            periodLabel,
                            style: AppType.cardDetail.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink4,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 12,
                            color: AppColors.label2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              l.insightsSupport,
              style: AppType.support.copyWith(color: AppColors.support1),
            ),
            const SizedBox(height: 18),
            if (summary == null)
              const _InsightsLoading()
            else if (summary.isEmpty)
              _InsightsEmpty(
                previousMonth: previousMonth,
                periodLabel: periodSection,
              )
            else ...[
              _OverviewCard(
                summary: summary,
                previousMonth: previousMonth,
                periodLabel: periodSection,
              ),
              const SizedBox(height: 20),
              SectionLabel(
                l.insightsMostWorn,
                color: AppColors.support1,
                trailing: Text(
                  l.insightsLast30Days,
                  style: AppType.badge.copyWith(
                    fontSize: 9,
                    letterSpacing: 0.3,
                    color: AppColors.label4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _MostWornCard(summary: summary),
              const SizedBox(height: 20),
              SectionLabel(
                l.insightsTakeAnotherLook,
                color: AppColors.support1,
              ),
              const SizedBox(height: 8),
              _IdleCard(summary: summary),
            ],
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.summary,
    required this.previousMonth,
    required this.periodLabel,
  });

  final InsightsSummary summary;
  final String previousMonth;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final delta = summary.lookDelta;
    final trend = summary.costTrendPercent;
    final deltaLabel = delta < 0
        ? l.insightsDeltaNegative(delta, previousMonth)
        : l.insightsDelta(delta, previousMonth);

    return AppCard(
      gradient: warmCardGradient,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  periodLabel,
                  style: AppType.sectionLabel.copyWith(
                    fontSize: 9.5,
                    color: AppColors.label1,
                  ),
                ),
              ),
              Container(
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent4,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  deltaLabel,
                  style: AppType.badge.copyWith(
                    fontSize: 9.5,
                    color: AppColors.accent1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.looksWorn}',
                      style: AppType.statValue.copyWith(
                        fontSize: 40,
                        height: 46 / 40,
                        letterSpacing: -1,
                        color: AppColors.ink2,
                      ),
                    ),
                    Text(
                      l.insightsLooksWorn,
                      style: AppType.cardDetail.copyWith(
                        fontSize: 10.5,
                        color: AppColors.support1,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: _WeeklyTrend(values: summary.weeklyLooks),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border5),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.insightsUtilisation(
                    summary.distinctItemsWorn,
                    summary.totalItems,
                  ),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    height: 15 / 10.5,
                    color: const Color(0xFF5E4A3C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${summary.utilizationPercent}%',
                style: AppType.chip.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: summary.utilizationPercent / 100,
                backgroundColor: AppColors.border5,
                color: AppColors.accent1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            summary.wearsPrevious == 0
                ? l.insightsFooterNoPrevious(
                    summary.wearsLogged,
                    formatRupiahCompact(summary.avgCostPerWear),
                  )
                : l.insightsFooter(
                    summary.wearsLogged,
                    formatRupiahCompact(summary.avgCostPerWear),
                    trend > 0 ? '+$trend' : '$trend',
                  ),
            style: AppType.cardDetail.copyWith(
              fontSize: 9.5,
              height: 14 / 9.5,
              color: AppColors.label3,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyTrend extends StatelessWidget {
  const _WeeklyTrend({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final max = values.fold<int>(0, (a, b) => a > b ? a : b);
    final labels = ['W1', 'W2', 'W3', 'W4'];

    return SizedBox(
      height: 64,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: max == 0 ? 4 : 8 + (values[i] / max) * 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.accent2, AppColors.accent1],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: AppType.badge.copyWith(
                      fontSize: 8.5,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                      color: AppColors.label4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MostWornCard extends StatelessWidget {
  const _MostWornCard({required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final max = summary.mostWorn.isEmpty ? 1 : summary.mostWorn.first.wears;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        children: [
          for (var i = 0; i < summary.mostWorn.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _MostWornRow(
              entry: summary.mostWorn[i],
              share: (summary.mostWorn[i].wears * 100 / max).round(),
              label: l.insightsWears(summary.mostWorn[i].wears),
            ),
          ],
        ],
      ),
    );
  }
}

class _MostWornRow extends StatelessWidget {
  const _MostWornRow({
    required this.entry,
    required this.share,
    required this.label,
  });

  final InsightItem entry;
  final int share;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 42,
                height: 42,
                child: ItemPhoto(source: entry.item.asset, cacheWidth: 150),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 12.5,
                      height: 17 / 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF49372F),
                    ),
                  ),
                  Text(
                    label,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 10,
                      color: AppColors.support1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$share%',
              style: AppType.chip.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.label3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: LinearProgressIndicator(
              value: share / 100,
              backgroundColor: AppColors.border5,
              color: AppColors.accent1,
            ),
          ),
        ),
      ],
    );
  }
}

class _IdleCard extends StatelessWidget {
  const _IdleCard({required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = summary.idleItems.take(3).map((item) => item.name).join(', ');

    return AppCard(
      gradient: freshCardGradient,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.insightsIdleTitle(summary.idleItems.length),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 12.5,
                    height: 17 / 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.insightsIdleDetail(names),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    height: 15 / 10.5,
                    color: const Color(0xFF76685D),
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  key: const ValueKey('insights-restyle'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.go('/stylist?from=idle'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.insightsRestyle,
                        style: AppType.chip.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent1,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_outward,
                        size: 13,
                        color: AppColors.accent1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent5),
            ),
            child: const Icon(
              Icons.north_east,
              size: 18,
              color: AppColors.ink4,
            ),
          ),
        ],
      ),
    );
  }
}

/// 09a — belum ada pemakaian tercatat bulan ini.
class _InsightsEmpty extends StatelessWidget {
  const _InsightsEmpty({
    required this.previousMonth,
    required this.periodLabel,
  });

  final String previousMonth;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      periodLabel,
                      style: AppType.sectionLabel.copyWith(
                        fontSize: 9.5,
                        color: AppColors.support1,
                      ),
                    ),
                  ),
                  Text(
                    l.insightsNoDataYet,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 9,
                      color: AppColors.accent6,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '0',
                style: AppType.statValue.copyWith(
                  fontSize: 40,
                  height: 48 / 40,
                  letterSpacing: -1,
                  color: AppColors.ink1,
                ),
              ),
              Text(
                l.insightsLooksWorn,
                style: AppType.cardDetail.copyWith(
                  fontSize: 10.5,
                  color: AppColors.support1,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border4),
                ),
                child: Text(
                  l.insightsWeeklyTrend,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 9.5,
                    color: AppColors.accent6,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l.insightsNothingLogged,
                style: AppType.cardDetail.copyWith(
                  fontSize: 9.5,
                  height: 14 / 9.5,
                  color: AppColors.label3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionLabel(l.insightsStartHere, color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.insightsStartTitle,
                style: AppType.cardDetail.copyWith(
                  fontSize: 12.5,
                  height: 17 / 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.insightsStartBody,
                style: AppType.cardDetail.copyWith(
                  fontSize: 10.5,
                  height: 15 / 10.5,
                  color: AppColors.support2,
                ),
              ),
              const SizedBox(height: 22),
              GestureDetector(
                key: const ValueKey('insights-open-closet'),
                behavior: HitTestBehavior.opaque,
                onTap: () => context.go('/closet'),
                child: Text(
                  '${l.insightsOpenCloset}  →',
                  style: AppType.chip.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionLabel(l.insightsWillSee, color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            children: [
              _WillSeeRow(
                icon: Icons.monetization_on_outlined,
                title: l.insightsWillSeeCpw,
                detail: l.insightsWillSeeCpwDetail,
              ),
              const SizedBox(height: 18),
              _WillSeeRow(
                icon: Icons.bar_chart_outlined,
                title: l.insightsWillSeeMostWorn,
                detail: l.insightsWillSeeMostWornDetail,
              ),
              const SizedBox(height: 18),
              _WillSeeRow(
                icon: Icons.schedule_outlined,
                title: l.insightsWillSeeIdle,
                detail: l.insightsWillSeeIdleDetail,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WillSeeRow extends StatelessWidget {
  const _WillSeeRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.accent6),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppType.cardDetail.copyWith(
                  fontSize: 11.5,
                  height: 16 / 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink2,
                ),
              ),
              Text(
                detail,
                style: AppType.cardDetail.copyWith(
                  fontSize: 9.5,
                  height: 13 / 9.5,
                  color: AppColors.label3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightsLoading extends StatelessWidget {
  const _InsightsLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 120),
      child: Center(child: CircularProgressIndicator(color: AppColors.accent1)),
    );
  }
}
