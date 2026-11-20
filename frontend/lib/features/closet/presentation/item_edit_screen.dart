import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/services/photo_picker.dart';
import 'package:fitin_app/core/utils/colour_palette.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/colour_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/colour_sheet.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_form_fields.dart';
import 'package:fitin_app/features/closet/presentation/widgets/photo_source_sheet.dart';

/// 05a — edit detail item. Nilai awal selalu diambil dari item tersimpan.
class ItemEditScreen extends ConsumerWidget {
  const ItemEditScreen({super.key, required this.itemId});

  final String itemId;

  ClosetItem? _find(List<ClosetItem> items) {
    for (final item in items) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loading = ref.watch(closetLoadingProvider);
    final item = _find(ref.watch(closetItemsProvider));

    if (loading) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.accent1),
          ),
        ),
      );
    }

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

    return _EditForm(item: item);
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.item});

  final ClosetItem item;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _price;
  late ClosetCategory _category;
  late ItemStatus _status;
  late Color _colour;
  late String _colourName;
  late String _asset;
  int? _tint;
  bool _valid = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item.name)..addListener(_onNameChanged);
    _brand = TextEditingController(text: item.brand ?? '');
    _price = TextEditingController(
      text: item.price == null ? '' : formatThousands(item.price!),
    );
    _category = item.category;
    _status = item.status;
    _colour = Color(item.colorHex);
    _colourName = item.colorName;
    _asset = item.asset;
    _tint = item.tint;
    _valid = item.name.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _price.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    final valid = _name.text.trim().isNotEmpty;
    if (valid != _valid) setState(() => _valid = valid);
  }

  Future<void> _changePhoto() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) return;

    final path = await ref.read(photoPickerProvider).pick(source);
    if (path == null || !mounted) return;

    setState(() {
      _asset = path;
      // Foto asli tidak perlu tint mock lagi.
      _tint = null;
    });
  }

  Future<void> _adjustColour() async {
    final choice = await showAdjustColourSheet(
      context,
      initial: _colour,
      detected: Color(widget.item.colorHex),
      detectedName: widget.item.colorName,
    );
    if (choice == null || !mounted) return;

    setState(() {
      _colour = choice.colour;
      _colourName = choice.name;
      if (_tint != null) _tint = choice.colour.toARGB32();
    });
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;

    final brand = _brand.text.trim();
    final threshold = _category.washThreshold;
    final nextWash = switch (_status) {
      ItemStatus.ready => 0,
      ItemStatus.needsWash => math.max(
        widget.item.wearsSinceWash,
        threshold ?? 1,
      ),
      ItemStatus.inLaundry => widget.item.wearsSinceWash,
    };

    final updated = widget.item.copyWith(
      name: name,
      category: _category,
      colorName: _colourName,
      colorHex: _colour.toARGB32(),
      asset: _asset,
      tint: _tint,
      brand: brand.isEmpty ? null : brand,
      price: _price.text.trim().isEmpty
          ? null
          : int.tryParse(_price.text.replaceAll(RegExp(r'[^0-9]'), '')),
      status: _status,
      wearsSinceWash: nextWash,
    );

    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    ref.read(closetProvider.notifier).replace(updated);
    context.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.editItemSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final tone = colourToneLabel(l, colourTone(_colour));

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 8, 22, 32 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ItemBackBar(label: l.itemBackToItem, onBack: () => context.pop()),
              const SizedBox(height: 20),
              Text(
                l.editItemTitle,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                l.editItemSupport,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 88,
                      height: 88,
                      child: _PhotoPreview(asset: _asset, tint: _tint),
                    ),
                  ),
                  const SizedBox(width: 22),
                  ItemChangePhotoButton(
                    label: l.editItemPhoto,
                    onTap: _changePhoto,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ItemFieldLabel(l.editItemName),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('edit-item-name'),
                controller: _name,
                hint: l.editItemNameHint,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              ItemFieldLabel(l.itemCategoryLabel),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ClosetCategory.values)
                    AppChip(
                      key: ValueKey('edit-category-${category.name}'),
                      label: closetCategoryLabel(l, category),
                      selected: _category == category,
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.colourLabel.toUpperCase(),
                      style: AppType.sectionLabel.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.4,
                        color: AppColors.label2,
                      ),
                    ),
                  ),
                  Text(
                    l.colourAutoDetected.toUpperCase(),
                    style: AppType.badge.copyWith(
                      fontSize: 8.5,
                      height: 12 / 8.5,
                      letterSpacing: 0.4,
                      color: AppColors.label4,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    key: const ValueKey('edit-colour-adjust'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _adjustColour,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.colourNotRight,
                            maxLines: 1,
                            softWrap: false,
                            style: AppType.chip.copyWith(
                              fontSize: 11,
                              color: AppColors.accent1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 14,
                            color: AppColors.accent1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _colour,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _colourName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.body.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.ink2,
                          ),
                        ),
                        Text(
                          l.colourReadFromPhoto(tone),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.cardDetail.copyWith(
                            fontSize: 10,
                            height: 14 / 10,
                            color: AppColors.label3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ItemFieldLabel(l.editItemBrand),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('edit-item-brand'),
                controller: _brand,
                hint: l.editItemBrandHint,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              ItemFieldLabel(l.editItemPrice),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('edit-item-price'),
                controller: _price,
                hint: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsInputFormatter()],
                prefix: 'Rp ',
              ),
              const SizedBox(height: 18),
              Text(
                l.itemAvailabilityLabel,
                style: AppType.cardTitle.copyWith(
                  fontSize: 12,
                  height: 18 / 12,
                  color: AppColors.ink2,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in ItemStatus.values)
                    AppChip(
                      key: ValueKey('edit-status-${status.name}'),
                      label: closetStatusDetailLabel(l, status),
                      selected: _status == status,
                      selectedBackground: closetStatusBackground(status),
                      selectedForeground: closetStatusForeground(status),
                      onTap: () => setState(() => _status = status),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                key: const ValueKey('edit-item-save'),
                label: l.editItemSave,
                onPressed: _valid ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.asset, required this.tint});

  final String asset;
  final int? tint;

  @override
  Widget build(BuildContext context) {
    Widget photo = ItemPhoto(source: asset, cacheWidth: 300);
    if (tint != null) {
      photo = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Color(tint!).withValues(alpha: 0.65),
          BlendMode.color,
        ),
        child: photo,
      );
    }
    return photo;
  }
}
