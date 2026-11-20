import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Picker "Worn with" (05b). Mengembalikan daftar id item yang dipilih.
Future<List<String>?> showItemPickerSheet(
  BuildContext context, {
  required List<ClosetItem> items,
  required String excludeId,
  List<String> selected = const [],
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim38,
    builder: (sheetContext) {
      final l = AppLocalizations.of(sheetContext);
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      final choices = [
        for (final item in items)
          if (item.id != excludeId) item,
      ];
      final chosen = <String>{...selected};

      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.82,
            ),
            padding: EdgeInsets.fromLTRB(22, 10, 22, 18 + bottomInset),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border3,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l.wearPickPieces,
                  style: AppType.sectionTitle.copyWith(
                    fontSize: 16,
                    height: 22 / 16,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.wearWornWithCaption,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 11.5,
                    height: 17 / 11.5,
                    color: AppColors.support1,
                  ),
                ),
                const SizedBox(height: 12),
                if (choices.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      l.wearPickerEmpty,
                      textAlign: TextAlign.center,
                      style: AppType.body.copyWith(color: AppColors.support1),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: choices.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.border5),
                      itemBuilder: (context, index) {
                        final item = choices[index];
                        final isChosen = chosen.contains(item.id);
                        return _PickerRow(
                          key: ValueKey('picker-${item.id}'),
                          item: item,
                          selected: isChosen,
                          onTap: () {
                            setSheetState(() {
                              if (isChosen) {
                                chosen.remove(item.id);
                              } else {
                                chosen.add(item.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                PrimaryButton(
                  key: const ValueKey('picker-done'),
                  label: l.commonDone,
                  onPressed: () =>
                      Navigator.of(sheetContext).pop(chosen.toList()),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ClosetItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              _PickerThumb(item: item),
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
                      style: AppType.cardTitle.copyWith(color: AppColors.ink4),
                    ),
                    Text(
                      '${closetCategoryLabel(l, item.category)} · '
                      '${item.colorName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.cardDetail.copyWith(
                        color: AppColors.support1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                size: 22,
                color: selected ? AppColors.accent1 : AppColors.border3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerThumb extends StatelessWidget {
  const _PickerThumb({required this.item});

  final ClosetItem item;

  @override
  Widget build(BuildContext context) {
    Widget photo = ItemPhoto(source: item.asset, cacheWidth: 200);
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(width: 44, height: 44, child: photo),
    );
  }
}
