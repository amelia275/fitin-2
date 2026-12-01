import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/stylist/application/stylist_providers.dart';
import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';

class _BriefOption {
  const _BriefOption({
    required this.label,
    required this.detail,
    required this.place,
    required this.time,
  });

  final String label;
  final String detail;
  final String place;
  final String time;
}

/// 06 — Brief AI Stylist.
class StylistScreen extends ConsumerStatefulWidget {
  const StylistScreen({super.key});

  @override
  ConsumerState<StylistScreen> createState() => _StylistScreenState();
}

class _StylistScreenState extends ConsumerState<StylistScreen> {
  int _selectedBrief = 0;
  StylistMood _mood = StylistMood.minimal;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<_BriefOption> _briefs(AppLocalizations l) => [
    _BriefOption(
      label: l.stylistChipClass,
      detail: l.stylistBriefClassDetail,
      place: 'Campus',
      time: '8am–3pm',
    ),
    _BriefOption(
      label: l.stylistChipInternship,
      detail: l.stylistBriefInternshipDetail,
      place: 'Office',
      time: '9–5',
    ),
    _BriefOption(
      label: l.stylistChipDinner,
      detail: l.stylistBriefDinnerDetail,
      place: 'Evening',
      time: '24°C',
    ),
    _BriefOption(
      label: l.stylistChipFormal,
      detail: l.stylistBriefFormalDetail,
      place: 'Ceremony',
      time: '6pm',
    ),
  ];

  StylistBrief _currentBrief(AppLocalizations l) {
    final option = _briefs(l)[_selectedBrief];
    final typed = _note.text.trim();
    return StylistBrief(
      place: typed.isEmpty ? option.place : typed,
      time: option.time,
      mood: _mood,
    );
  }

  void _start(AppLocalizations l) {
    final brief = _currentBrief(l);
    final store = ref.read(stylistSessionStoreProvider);
    store.lastBrief = brief;
    store.lastLooks = const [];
    context.push('/stylist/session', extra: brief);
  }

  void _reuse(AppLocalizations l) {
    final store = ref.read(stylistSessionStoreProvider);
    final brief = store.lastBrief ?? _currentBrief(l);
    context.push('/stylist/session', extra: brief.copyWith(reuse: true));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(closetStatsProvider);
    final weather = ref.watch(stylistWeatherBadgeProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final briefs = _briefs(l);
    final store = ref.watch(stylistSessionStoreProvider);
    final lastLook = store.lastLooks.isEmpty ? null : store.lastLooks.first;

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
                  weather,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 9.5,
                    color: AppColors.label3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              l.stylistQuestion,
              style: AppType.title.copyWith(color: AppColors.ink2),
            ),
            if (stats.total > 0) ...[
              const SizedBox(height: 6),
              Text(
                l.stylistSupport(stats.ready),
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
            ],
            const SizedBox(height: 18),

            if (stats.total == 0) ...[
              const _EmptyCloset(),
            ] else if (stats.ready < 3) ...[
              _NotEnough(missing: 3 - stats.ready),
            ] else ...[
              // AI message
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface1,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.border1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.accent4,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        size: 12,
                        color: AppColors.accent1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.stylistGreeting,
                            style: AppType.body.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              color: AppColors.ink4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l.stylistStatus(
                              stats.ready,
                              stats.needsWash,
                              stats.inLaundry,
                            ),
                            style: AppType.cardDetail.copyWith(
                              fontSize: 9.5,
                              color: AppColors.label3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Quick briefs
              SectionTitle(l.stylistQuickBriefs.toUpperCase()),
              const SizedBox(height: 8),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _BriefCard(
                          key: const ValueKey('stylist-brief-0'),
                          option: briefs[0],
                          selected: _selectedBrief == 0,
                          onTap: () => setState(() => _selectedBrief = 0),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _BriefCard(
                          key: const ValueKey('stylist-brief-1'),
                          option: briefs[1],
                          selected: _selectedBrief == 1,
                          onTap: () => setState(() => _selectedBrief = 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _BriefCard(
                          key: const ValueKey('stylist-brief-2'),
                          option: briefs[2],
                          selected: _selectedBrief == 2,
                          onTap: () => setState(() => _selectedBrief = 2),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _BriefCard(
                          key: const ValueKey('stylist-brief-3'),
                          option: briefs[3],
                          selected: _selectedBrief == 3,
                          onTap: () => setState(() => _selectedBrief = 3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Mood
              SectionTitle(l.stylistMoodSection.toUpperCase()),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mood in StylistMood.values)
                    AppChip(
                      key: ValueKey('stylist-mood-${mood.name}'),
                      label: _moodLabel(l, mood),
                      selected: _mood == mood,
                      onTap: () => setState(() => _mood = mood),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Last look
              if (lastLook != null)
                AppCard(
                  gradient: warmCardGradient,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: ItemPhoto(
                            source: lastLook.items.isEmpty
                                ? ''
                                : lastLook.items.first.asset,
                            cacheWidth: 240,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.stylistLastLook,
                              style: AppType.cardDetail.copyWith(
                                fontSize: 12.5,
                                height: 17 / 12.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF49372F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l.stylistLastLookMeta(
                                lastLook.items.length,
                                store.lastLoggedAt == null
                                    ? 2
                                    : (DateTime.now()
                                              .difference(store.lastLoggedAt!)
                                              .inDays)
                                          .abs(),
                              ),
                              style: AppType.cardDetail.copyWith(
                                fontSize: 10.5,
                                color: const Color(0xFF76685D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        key: const ValueKey('stylist-reuse'),
                        onTap: () => _reuse(l),
                        child: Container(
                          height: 26,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: AppColors.border2),
                          ),
                          child: Text(
                            l.stylistReuse,
                            style: AppType.chip.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (lastLook != null) const SizedBox(height: 20),

              // Composer
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface1,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.border1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: AppColors.support1,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('stylist-note'),
                        controller: _note,
                        style: AppType.body.copyWith(
                          fontSize: 12,
                          color: AppColors.ink4,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: l.stylistComposerHint,
                          hintStyle: AppType.body.copyWith(
                            fontSize: 12,
                            color: AppColors.label4,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      key: const ValueKey('stylist-send'),
                      onTap: () => _start(l),
                      child: Container(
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
                    ),
                  ],
                ),
              ),

              // Tombol utama juga tersedia untuk akses cepat.
              const SizedBox(height: 14),
              PrimaryButton(
                key: const ValueKey('stylist-start'),
                label: l.stylistComposerHint.replaceFirst('…', ''),
                onPressed: () => _start(l),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _moodLabel(AppLocalizations l, StylistMood mood) => switch (mood) {
    StylistMood.minimal => l.stylistMoodMinimal,
    StylistMood.classic => l.stylistMoodClassic,
    StylistMood.street => l.stylistMoodStreet,
    StylistMood.romantic => l.stylistMoodRomantic,
  };
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppType.sectionLabel.copyWith(color: AppColors.support1),
    );
  }
}

class _BriefCard extends StatelessWidget {
  const _BriefCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _BriefOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              gradient: selected ? freshCardGradient : null,
              color: selected ? null : const Color(0xFFF5EEE7),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.accent7 : AppColors.accent5,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 12.5,
                    height: 17 / 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF49372F),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  option.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    color: const Color(0xFF76685D),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lemari benar-benar kosong: ini bukan "cuci dulu", tapi "belum punya item".
class _EmptyCloset extends StatelessWidget {
  const _EmptyCloset();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return AppCard(
      gradient: freshCardGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.accent4,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.checkroom_outlined,
              size: 26,
              color: AppColors.accent1,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l.closetEmptyTitle,
            style: AppType.sectionTitle.copyWith(
              fontSize: 16,
              height: 22 / 16,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.closetEmptyBody,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              height: 17 / 11.5,
              color: AppColors.support1,
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            key: const ValueKey('stylist-empty-closet'),
            label: l.closetEmptyCta,
            onPressed: () => context.push('/closet/add'),
          ),
        ],
      ),
    );
  }
}

class _NotEnough extends StatelessWidget {
  const _NotEnough({required this.missing});

  final int missing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return AppCard(
      gradient: freshCardGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.accent4,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.checkroom_outlined,
              size: 26,
              color: AppColors.accent1,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l.stylistNotEnoughTitle(missing),
            style: AppType.sectionTitle.copyWith(
              fontSize: 16,
              height: 22 / 16,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.stylistNotEnoughBody,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              height: 17 / 11.5,
              color: AppColors.support1,
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            key: const ValueKey('stylist-not-enough-closet'),
            label: l.insightsOpenCloset,
            onPressed: () => context.go('/closet'),
          ),
        ],
      ),
    );
  }
}
