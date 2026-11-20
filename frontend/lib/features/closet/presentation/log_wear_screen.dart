import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/dates.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_picker_sheet.dart';

/// 05b — log satu pemakaian. Menyimpan wears +1 (lewat `ClosetNotifier`) dan
/// satu `WearLog` dengan id per perangkat (R-4.6).
class LogWearScreen extends ConsumerStatefulWidget {
  const LogWearScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<LogWearScreen> createState() => _LogWearScreenState();
}

class _LogWearScreenState extends ConsumerState<LogWearScreen> {
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  WearOccasion _occasion = WearOccasion.campus;
  WearFeel _feel = WearFeel.justRight;
  List<String> _companions = const [];
  bool _submitting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  ClosetItem? _find(List<ClosetItem> items) {
    for (final item in items) {
      if (item.id == widget.itemId) return item;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      locale: Localizations.localeOf(context),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _pickCompanions(ClosetItem item) async {
    final picked = await showItemPickerSheet(
      context,
      items: ref.read(closetItemsProvider),
      excludeId: item.id,
      selected: _companions,
    );
    if (picked == null || !mounted) return;
    setState(() => _companions = picked);
  }

  void _submit(ClosetItem item) {
    if (_submitting) return;
    setState(() => _submitting = true);

    final note = _note.text.trim();
    ref.read(closetProvider.notifier).markWorn(item.id, on: _date);
    ref
        .read(wearLogProvider.notifier)
        .log(
          WearLog(
            id: WearLog.newId(),
            itemId: item.id,
            wornAt: _date,
            occasion: _occasion,
            feel: _feel,
            companionItemIds: List<String>.of(_companions),
            note: note.isEmpty ? null : note,
          ),
        );

    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(closetItemsProvider);
    final item = _find(items);

    if (item == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ItemBackBar(
                  label: l.itemBackToCloset,
                  onBack: () => context.go('/closet'),
                ),
                const Spacer(),
                Text(
                  l.itemNotFoundTitle,
                  textAlign: TextAlign.center,
                  style: AppType.title.copyWith(color: AppColors.ink2),
                ),
                const SizedBox(height: 8),
                Text(
                  l.itemNotFoundBody,
                  textAlign: TextAlign.center,
                  style: AppType.support.copyWith(color: AppColors.support1),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l.itemBackToClosetCta,
                  onPressed: () => context.go('/closet'),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      );
    }

    final locale = Localizations.localeOf(context).languageCode;
    final isToday = isSameDay(_date, DateTime.now());
    final dateLabel = isToday
        ? l.wearToday(formatWeekdayDayMonth(_date, locale: locale))
        : formatWeekdayDayMonth(_date, locale: locale);
    final companions = [
      for (final id in _companions)
        for (final candidate in items)
          if (candidate.id == id) candidate,
    ];
    final cpw = item.costPerWear;
    final nextCpw = item.price == null
        ? null
        : ((item.price! / (item.wearsCount + 1)) / 1000).round() * 1000;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 8, 22, 24 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ItemBackBar(label: l.itemBackToItem, onBack: () => context.pop()),
              const SizedBox(height: 20),
              Text(
                l.wearTitle,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                l.wearSupport,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 18),
              _ItemStrip(
                item: item,
                meta: l.wearWearsMeta(
                  item.wearsCount,
                  cpw == null ? '—' : formatRupiah(cpw),
                ),
                wearsAfter: item.wearsCount + 1,
                afterLabel: l.wearAfterToday,
              ),
              const SizedBox(height: 20),
              _SectionLabel(l.wearWhen),
              const SizedBox(height: 6),
              _DateRow(label: dateLabel, onTap: _pickDate),
              const SizedBox(height: 16),
              _SectionLabel(l.wearOccasion),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final occasion in WearOccasion.values)
                    AppChip(
                      key: ValueKey('wear-occasion-${occasion.name}'),
                      label: _occasionLabel(l, occasion),
                      selected: _occasion == occasion,
                      onTap: () => setState(() => _occasion = occasion),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionLabel(l.wearWornWith(companions.length)),
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final companion in companions) ...[
                      _CompanionThumb(
                        key: ValueKey('wear-companion-${companion.id}'),
                        item: companion,
                        onRemove: () => setState(
                          () => _companions = [
                            for (final id in _companions)
                              if (id != companion.id) id,
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    _AddPieceTile(
                      key: const ValueKey('wear-add-piece'),
                      label: l.wearAddPiece,
                      onTap: () => _pickCompanions(item),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.wearWornWithCaption,
                style: AppType.cardDetail.copyWith(
                  fontSize: 10,
                  height: 14 / 10,
                  color: AppColors.label3,
                ),
              ),
              const SizedBox(height: 20),
              _SectionLabel(l.wearFeel),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final feel in WearFeel.values)
                    AppChip(
                      key: ValueKey('wear-feel-${feel.name}'),
                      label: _feelLabel(l, feel),
                      selected: _feel == feel,
                      onTap: () => setState(() => _feel = feel),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.border3),
                ),
                child: Center(
                  child: TextField(
                    key: const ValueKey('wear-note'),
                    controller: _note,
                    style: AppType.body.copyWith(
                      fontSize: 12,
                      color: AppColors.ink4,
                    ),
                    cursorColor: AppColors.accent1,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: l.wearNote,
                      hintStyle: AppType.body.copyWith(
                        fontSize: 12,
                        color: AppColors.label4,
                      ),
                    ),
                  ),
                ),
              ),
              if (nextCpw != null) ...[
                const SizedBox(height: 10),
                Text(
                  l.wearCpwAfter(formatRupiah(nextCpw)),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10,
                    height: 14 / 10,
                    color: AppColors.label3,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                key: const ValueKey('wear-submit'),
                label: l.wearSubmit,
                onPressed: _submitting ? null : () => _submit(item),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _occasionLabel(AppLocalizations l, WearOccasion occasion) {
    return switch (occasion) {
      WearOccasion.campus => l.wearOccasionCampus,
      WearOccasion.work => l.wearOccasionWork,
      WearOccasion.dinner => l.wearOccasionDinner,
      WearOccasion.weekend => l.wearOccasionWeekend,
    };
  }

  String _feelLabel(AppLocalizations l, WearFeel feel) {
    return switch (feel) {
      WearFeel.justRight => l.wearFeelJustRight,
      WearFeel.aBitWarm => l.wearFeelABitWarm,
      WearFeel.tooMuch => l.wearFeelTooMuch,
    };
  }
}

class _ItemStrip extends StatelessWidget {
  const _ItemStrip({
    required this.item,
    required this.meta,
    required this.wearsAfter,
    required this.afterLabel,
  });

  final ClosetItem item;
  final String meta;
  final int wearsAfter;
  final String afterLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border1),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 56,
              height: 56,
              child: _TintedPhoto(item: item, cacheWidth: 200),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardTitle.copyWith(
                    fontSize: 12.5,
                    height: 17 / 12.5,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    height: 15 / 10.5,
                    color: AppColors.support1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$wearsAfter',
                style: AppType.title.copyWith(
                  fontSize: 22,
                  height: 28 / 22,
                  color: AppColors.ink4,
                ),
              ),
              Text(
                afterLabel,
                style: AppType.cardDetail.copyWith(
                  fontSize: 9,
                  height: 12 / 9,
                  color: AppColors.label3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TintedPhoto extends StatelessWidget {
  const _TintedPhoto({required this.item, required this.cacheWidth});

  final ClosetItem item;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    Widget photo = ItemPhoto(source: item.asset, cacheWidth: cacheWidth);
    final tint = item.tint;
    if (tint != null) {
      photo = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Color(tint).withValues(alpha: 0.65),
          BlendMode.color,
        ),
        child: photo,
      );
    }
    return photo;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppType.sectionLabel.copyWith(
        fontSize: 10,
        letterSpacing: 0.4,
        color: AppColors.label2,
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border3),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.accent1,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.ink4,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.support2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanionThumb extends StatelessWidget {
  const _CompanionThumb({
    super.key,
    required this.item,
    required this.onRemove,
  });

  final ClosetItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.name,
      child: GestureDetector(
        onTap: onRemove,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _TintedPhoto(item: item, cacheWidth: 240),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.scrim,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 11,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPieceTile extends StatelessWidget {
  const _AddPieceTile({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.accent6),
          ),
          child: const Icon(Icons.add, size: 18, color: AppColors.accent1),
        ),
      ),
    );
  }
}
