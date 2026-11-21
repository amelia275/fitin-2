import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/services/colour_detector.dart';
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
import 'package:fitin_app/features/wishlist/application/purchase_receipt.dart';

/// 08i — melengkapi atribut item setelah pembelian.
class BoughtDetailsScreen extends ConsumerStatefulWidget {
  const BoughtDetailsScreen({super.key, required this.receipt});

  final PurchaseReceipt? receipt;

  @override
  ConsumerState<BoughtDetailsScreen> createState() =>
      _BoughtDetailsScreenState();
}

class _BoughtDetailsScreenState extends ConsumerState<BoughtDetailsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _price;

  late String _photo;
  late ClosetCategory _category;
  late String _colourName;
  late Color _colour;
  late ItemStatus _status;
  bool _showCategories = false;
  bool _nameValid = false;

  @override
  void initState() {
    super.initState();
    final receipt = widget.receipt;
    _name = TextEditingController(text: receipt?.name ?? '');
    _brand = TextEditingController(text: receipt?.brand ?? '');
    _price = TextEditingController(
      text: receipt?.price == null ? '' : formatThousands(receipt!.price!),
    );
    _photo = receipt?.asset ?? '';
    _category = receipt?.category ?? ClosetCategory.tops;
    _colourName = receipt?.colorName ?? 'Sand';
    _colour = Color(receipt?.colorHex ?? 0xFFEFE6DA);
    _status = ItemStatus.ready;
    _nameValid = _name.text.trim().isNotEmpty;
    _name.addListener(() {
      final valid = _name.text.trim().isNotEmpty;
      if (valid != _nameValid && mounted) setState(() => _nameValid = valid);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) return;

    final path = await ref.read(photoPickerProvider).pick(source);
    if (path == null || !mounted) return;

    final detected = await ref.read(colourDetectorProvider).detect(path);
    if (!mounted) return;

    setState(() {
      _photo = path;
      if (detected != null) {
        _colour = detected.colour;
        _colourName = detected.name;
      }
    });
  }

  Future<void> _adjustColour() async {
    final choice = await showAdjustColourSheet(
      context,
      initial: _colour,
      detected: _colour,
      detectedName: _colourName,
    );
    if (choice == null || !mounted) return;

    setState(() {
      _colour = choice.colour;
      _colourName = choice.name;
    });
  }

  void _save() {
    final receipt = widget.receipt;
    if (receipt == null || !_nameValid) return;

    final digits = _price.text.replaceAll(RegExp(r'[^0-9]'), '');
    final price = digits.isEmpty ? null : int.tryParse(digits);
    final brand = _brand.text.trim();

    ref
        .read(closetProvider.notifier)
        .replace(
          ClosetItem(
            id: receipt.itemId,
            name: _name.text.trim(),
            category: _category,
            colorName: _colourName,
            colorHex: _colour.toARGB32(),
            asset: _photo,
            status: _status,
            price: price,
            addedAt: DateTime.now(),
            wearsSinceWash: _status == ItemStatus.needsWash
                ? (_category.washThreshold ?? 1)
                : 0,
            brand: brand.isEmpty ? null : brand,
          ),
        );

    final l = AppLocalizations.of(context);
    context.go('/closet');
    ScaffoldMessenger.of(context)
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
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            8,
            AppSpace.screenMargin,
            24 + bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ItemBackBar(
                label: l.wishlistTitle,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/wishlist/bought', extra: widget.receipt);
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                l.wishlistDetailsTitle,
                style: AppType.title.copyWith(color: AppColors.ink3),
              ),
              const SizedBox(height: 6),
              Text(
                l.wishlistDetailsSupport,
                style: AppType.support.copyWith(color: AppColors.label2),
              ),
              const SizedBox(height: 18),

              // Foto + ganti foto
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 88,
                      height: 88,
                      child: ItemPhoto(source: _photo, cacheWidth: 300),
                    ),
                  ),
                  const SizedBox(width: 22),
                  ItemChangePhotoButton(
                    label: l.wishlistDetailsChangePhoto,
                    onTap: _changePhoto,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nama
              ItemFieldLabel(l.wishlistLabelItemName),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('bought-details-name'),
                controller: _name,
                hint: l.wishlistNameHint,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),

              // Kategori + CHANGE
              Row(
                children: [
                  Expanded(child: ItemFieldLabel(l.wishlistDetailsCategory)),
                  GestureDetector(
                    key: const ValueKey('bought-details-change-category'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        setState(() => _showCategories = !_showCategories),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        l.wishlistDetailsChange.toUpperCase(),
                        style: AppType.badge.copyWith(color: AppColors.accent1),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_showCategories)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in ClosetCategory.values)
                      AppChip(
                        key: ValueKey('bought-category-${category.name}'),
                        label: closetCategoryLabel(l, category),
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                  ],
                )
              else
                AppChip(
                  key: const ValueKey('bought-category-current'),
                  label: closetCategoryLabel(l, _category),
                  selected: true,
                  onTap: () => setState(() => _showCategories = true),
                ),
              const SizedBox(height: 18),

              // Warna
              Row(
                children: [
                  Expanded(child: ItemFieldLabel(l.colourLabel)),
                  Text(
                    l.colourAutoDetected.toUpperCase(),
                    style: AppType.badge.copyWith(
                      fontSize: 8.5,
                      color: AppColors.label4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                          style: AppType.body.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.ink2,
                          ),
                        ),
                        Text(
                          l.colourReadFromPhoto(tone),
                          style: AppType.cardDetail.copyWith(
                            fontSize: 10,
                            color: AppColors.label3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    key: const ValueKey('bought-details-colour-fix'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _adjustColour,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.wishlistDetailsColourFix,
                            style: AppType.chip.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent1,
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
              const SizedBox(height: 18),

              // Merek
              ItemFieldLabel(l.addDetailsBrand),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('bought-details-brand'),
                controller: _brand,
                hint: l.addDetailsBrandHint,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),

              // Harga beli
              ItemFieldLabel(l.wishlistDetailsPrice),
              const SizedBox(height: 8),
              ItemFormField(
                fieldKey: const ValueKey('bought-details-price'),
                controller: _price,
                hint: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsInputFormatter()],
                prefix: 'Rp ',
              ),
              const SizedBox(height: 18),

              // Ketersediaan awal
              Text(
                l.addDetailsAvailability,
                style: AppType.cardTitle.copyWith(
                  fontSize: 12,
                  height: 18 / 12,
                  color: AppColors.ink3,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in ItemStatus.values)
                    AvailabilityChip(
                      key: ValueKey('bought-status-${status.name}'),
                      status: status,
                      selected: _status == status,
                      onTap: () => setState(() => _status = status),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                key: const ValueKey('bought-details-save'),
                label: l.addDetailsSave,
                height: 48,
                onPressed: _nameValid ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
