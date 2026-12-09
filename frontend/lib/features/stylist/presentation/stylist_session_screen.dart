import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/stylist/application/stylist_providers.dart';
import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';
import 'package:fitin_app/features/stylist/domain/stylist_look.dart';

enum _Step { generating, look }

/// 06a → 07 → 07a dalam satu route supaya look & status tidak hilang.
class StylistSessionScreen extends ConsumerStatefulWidget {
  const StylistSessionScreen({super.key, required this.brief});

  final StylistBrief brief;

  @override
  ConsumerState<StylistSessionScreen> createState() =>
      _StylistSessionScreenState();
}

class _StylistSessionScreenState extends ConsumerState<StylistSessionScreen> {
  _Step _step = _Step.generating;
  int _progress = 0;
  List<StylistLook> _looks = const [];
  int _index = 0;
  bool _logged = false;
  bool _exhausted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.brief.reuse &&
        ref.read(stylistSessionStoreProvider).lastLooks.isNotEmpty) {
      _looks = ref.read(stylistSessionStoreProvider).lastLooks;
      _index = 0;
      _step = _Step.look;
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 450), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _progress = (_progress + 1).clamp(0, 4));
    });
    unawaited(_compose());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _compose() async {
    final loaded = ref.read(closetProvider);
    final List<ClosetItem> items =
        loaded.value ?? await ref.read(closetProvider.future);
    if (!mounted) return;

    final List<StylistLook> looks;
    if (ApiConfig.isRemote) {
      looks = await ref
          .read(apiActionsProvider)
          .composeLooks(
            brief: '${widget.brief.place} · ${widget.brief.time}',
            mood: widget.brief.mood.name,
          );
    } else {
      looks = ref
          .read(stylistEngineProvider)
          .compose(
            items: items,
            brief: widget.brief,
            weather: ref.read(stylistWeatherProvider),
            now: DateTime.now(),
          );
    }

    // R-5.4: minimal 1.8 s supaya 4 langkah terbaca.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    _timer?.cancel();
    final store = ref.read(stylistSessionStoreProvider);
    store.lastBrief = widget.brief;
    store.lastLooks = looks;
    store.lastLoggedAt = null;

    setState(() {
      _looks = looks;
      _progress = 4;
      _step = _Step.look;
    });
  }

  void _next() {
    if (_index + 1 >= _looks.length) {
      setState(() => _exhausted = true);
      return;
    }
    setState(() => _index++);
  }

  void _wear() {
    if (_looks.isEmpty || _logged) return;
    final look = _looks[_index];

    if (ApiConfig.isRemote && look.remoteId != null) {
      unawaited(
        ref
            .read(apiActionsProvider)
            .wearLook(look.remoteId!)
            .then((_) {
              if (!mounted) return;
              ref.invalidate(closetProvider);
              ref.invalidate(wearLogProvider);
              setState(() => _logged = true);
            })
            .catchError(
              (Object error) => debugPrint('Gagal mencatat look: $error'),
            ),
      );
      return;
    }

    final ids = [for (final item in look.items) item.id];
    final now = DateTime.now();

    for (final id in ids) {
      ref.read(closetProvider.notifier).markWorn(id, on: now);
      ref
          .read(wearLogProvider.notifier)
          .log(
            WearLog(
              id: WearLog.newId(),
              itemId: id,
              wornAt: now,
              companionItemIds: [
                for (final other in ids)
                  if (other != id) other,
              ],
            ),
          );
    }

    ref.read(stylistSessionStoreProvider).lastLoggedAt = now;
    setState(() => _logged = true);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/stylist');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: switch (_step) {
          _Step.generating => _buildGenerating(bottomInset),
          _Step.look => _buildLook(bottomInset),
        },
      ),
    );
  }

  Widget _buildGenerating(double bottomInset) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(closetStatsProvider);
    final weather = ref.watch(stylistWeatherProvider);
    final chips = [
      widget.brief.detail,
      _moodLabel(l, widget.brief.mood),
      widget.brief.time,
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screenMargin,
        8,
        AppSpace.screenMargin,
        24 + bottomInset,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Eyebrow(weatherBadge: ref.watch(stylistWeatherBadgeProvider)),
          const SizedBox(height: 22),
          Text(
            l.stylistGeneratingTitle,
            style: AppType.title.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 6),
          Text(
            l.stylistGeneratingSupport(stats.total, stats.ready),
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 18),
          AppCard(
            gradient: warmCardGradient,
            padding: const EdgeInsets.all(16),
            radius: 16,
            child: Column(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(height: 16),
                  _ProgressStep(
                    label: [
                      l.stylistStepCloset,
                      l.stylistStepWeather,
                      l.stylistStepBrief,
                      l.stylistStepCompose,
                    ][i],
                    meta: [
                      l.stylistPieces(stats.total),
                      weather,
                      widget.brief.detail,
                      '—',
                    ][i],
                    state: _progress > i
                        ? _StepState.done
                        : _progress == i
                        ? _StepState.active
                        : _StepState.idle,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel(l.stylistYourBrief.toUpperCase()),
          const SizedBox(height: 8),
          Container(
            height: 64,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.border1),
            ),
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 28,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface1,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        chips[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.cardDetail.copyWith(
                          fontSize: 10,
                          color: AppColors.support2,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionLabel(l.stylistComposing.toUpperCase()),
          const SizedBox(height: 8),
          Container(
            height: 160,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.surface3,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 200,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.surface4,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 140,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.surface3,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _ComposerHint(label: l.stylistComposingHint),
        ],
      ),
    );
  }

  Widget _buildLook(double bottomInset) {
    final l = AppLocalizations.of(context);
    final look = _looks.isEmpty ? null : _looks[_index];

    if (look == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.stylistAskAgain,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 220,
                child: _BackButton(label: l.stylistBackToBrief, onTap: _back),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screenMargin,
        8,
        AppSpace.screenMargin,
        24 + bottomInset,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BackBar(label: l.stylistEyebrow.toUpperCase(), onBack: _back),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l
                      .stylistLookCounter(
                        look.index.toString().padLeft(2, '0'),
                        _looks.length,
                      )
                      .toUpperCase(),
                  style: AppType.badge.copyWith(color: AppColors.label1),
                ),
              ),
              Container(
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: freshCardGradient,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: AppColors.worthItInk.withValues(alpha: 0.22),
                  ),
                ),
                child: Text(
                  l.stylistMatch(look.score).toUpperCase(),
                  style: AppType.badge.copyWith(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.worthItInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            look.title,
            style: AppType.heroTitle.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 4),
          Text(
            look.context,
            style: AppType.support.copyWith(
              fontSize: 11.5,
              color: AppColors.support1,
            ),
          ),
          const SizedBox(height: 16),

          // Flat lay 2×2
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 220,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 169 / 106,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final item in look.items)
                    ItemPhoto(key: ValueKey(item.id), source: item.asset),
                ],
              ),
            ),
          ),
          if (_logged)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.scrim,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 12, color: AppColors.white),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l.stylistLookLogged(look.items.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.cardDetail.copyWith(
                            fontSize: 10.5,
                            height: 15 / 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // Why this works
          AppCard(
            gradient: freshCardGradient,
            padding: const EdgeInsets.all(14),
            radius: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.stylistWhyWorks.toUpperCase(),
                  style: AppType.sectionLabel.copyWith(
                    fontSize: 9.5,
                    color: AppColors.label1,
                  ),
                ),
                const SizedBox(height: 8),
                for (final reason in look.reasons) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 12,
                        color: AppColors.worthItInk,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _reasonText(l, reason),
                          style: AppType.cardDetail.copyWith(
                            fontSize: 10.5,
                            height: 15 / 10.5,
                            color: const Color(0xFF5E4A3C),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Alternatives
          SectionLabel(l.stylistOtherOptions.toUpperCase()),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final alternative in _looks) ...[
                if (alternative != look) ...[
                  Expanded(
                    child: GestureDetector(
                      key: ValueKey('stylist-alternative-${alternative.index}'),
                      onTap: () =>
                          setState(() => _index = _looks.indexOf(alternative)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          height: 80,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ItemPhoto(
                                source: alternative.items.isEmpty
                                    ? ''
                                    : alternative.items.first.asset,
                              ),
                              Positioned(
                                left: 6,
                                top: 6,
                                child: Container(
                                  height: 16,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    alternative.index.toString().padLeft(
                                      2,
                                      '0',
                                    ),
                                    style: AppType.badge.copyWith(
                                      fontSize: 8.5,
                                      letterSpacing: 0,
                                      color: AppColors.ink4,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _BackButton(
                  key: const ValueKey('stylist-not-this-one'),
                  label: _exhausted ? l.stylistAskAgain : l.stylistNotThisOne,
                  onTap: _exhausted ? _back : _next,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _PrimaryButton(
                  key: const ValueKey('stylist-wear-today'),
                  label: _logged ? l.stylistWornToday : l.stylistWearToday,
                  enabled: !_logged,
                  onTap: _wear,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _reasonText(AppLocalizations l, StylistReason reason) {
    final ready = reason.readyText;
    if (ready != null && ready.isNotEmpty) return ready;

    final parts = reason.value.split('|');
    return switch (reason.kind) {
      StylistReasonKind.breathable => l.stylistReasonBreathable(reason.value),
      StylistReasonKind.palette => l.stylistReasonPalette(reason.value),
      StylistReasonKind.occasion => l.stylistReasonOccasion(
        parts.isNotEmpty ? parts.first : reason.value,
        parts.length > 1 ? parts.last : 'campus',
      ),
    };
  }

  String _moodLabel(AppLocalizations l, StylistMood mood) => switch (mood) {
    StylistMood.minimal => l.stylistMoodMinimal,
    StylistMood.classic => l.stylistMoodClassic,
    StylistMood.street => l.stylistMoodStreet,
    StylistMood.romantic => l.stylistMoodRomantic,
  };
}

enum _StepState { idle, active, done }

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.label,
    required this.meta,
    required this.state,
  });

  final String label;
  final String meta;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final done = state == _StepState.done;
    final active = state == _StepState.active;

    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done
                ? AppColors.accent1
                : active
                ? AppColors.accent5
                : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: done || active ? AppColors.accent1 : AppColors.border2,
            ),
          ),
          child: done
              ? const Icon(Icons.check, size: 10, color: AppColors.white)
              : active
              ? const Icon(
                  Icons.auto_awesome,
                  size: 8,
                  color: AppColors.accent1,
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              color: done || active ? AppColors.ink2 : AppColors.label4,
            ),
          ),
        ),
        Text(
          meta,
          style: AppType.cardDetail.copyWith(
            fontSize: 9.5,
            color: AppColors.label3,
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.weatherBadge});

  final String weatherBadge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accent4,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.auto_awesome,
            size: 15,
            color: AppColors.accent1,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            l.stylistEyebrow.toUpperCase(),
            style: AppType.sectionLabel.copyWith(
              fontSize: 10,
              color: AppColors.label1,
            ),
          ),
        ),
        Text(
          weatherBadge,
          style: AppType.cardDetail.copyWith(
            fontSize: 9.5,
            color: AppColors.label3,
          ),
        ),
      ],
    );
  }
}

class _ComposerHint extends StatelessWidget {
  const _ComposerHint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border1),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 14, color: AppColors.support1),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppType.body.copyWith(
                fontSize: 12,
                color: AppColors.label4,
              ),
            ),
          ),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.ink4,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_upward,
              size: 16,
              color: AppColors.onAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackBar extends StatelessWidget {
  const _BackBar({required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface3,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border5),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 20,
                color: AppColors.ink3,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(label, style: AppType.badge.copyWith(color: AppColors.ink3)),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border2),
          ),
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink4,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? AppColors.ink4 : AppColors.surface3,
            borderRadius: BorderRadius.circular(22),
            border: enabled ? null : Border.all(color: AppColors.border5),
          ),
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: FontWeight.w600,
              color: enabled ? AppColors.white : AppColors.label3,
            ),
          ),
        ),
      ),
    );
  }
}
