import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/services/colour_detector.dart';
import 'package:fitin_app/core/services/photo_cropper.dart';
import 'package:fitin_app/core/services/photo_picker.dart';
import 'package:fitin_app/core/utils/colour_palette.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/colour_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/colour_sheet.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_form_fields.dart';
import 'package:fitin_app/features/closet/presentation/widgets/photo_source_sheet.dart';

enum _AddStep { photo, review, details }

enum _CropRatio {
  original,
  square,
  fourFive;

  /// Lebar/tinggi. `null` = bebas (potongan mengikuti kotak yang digeser).
  double? get value => switch (this) {
    _CropRatio.original => null,
    _CropRatio.square => 1,
    _CropRatio.fourFive => 4 / 5,
  };
}

/// Alur 03 → 11 → 04: pilih foto, periksa/potong, lalu isi detail.
/// Satu route (`/closet/add`) dengan tiga langkah supaya foto & isian tidak
/// hilang saat user menekan kembali.
class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({super.key});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  static const _cropAreaAspect = 346 / 380;
  static const _defaultCrop = Rect.fromLTRB(0.06, 0.06, 0.94, 0.94);

  _AddStep _step = _AddStep.photo;
  String? _photo;
  Rect _crop = _defaultCrop;
  _CropRatio _ratio = _CropRatio.original;
  DetectedColour _colour = const DetectedColour(
    name: 'Ivory',
    colour: Color(0xFFEFE6DA),
  );
  bool _busy = false;

  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _price = TextEditingController();
  ClosetCategory _category = ClosetCategory.tops;
  ItemStatus _status = ItemStatus.ready;
  bool _nameValid = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_onNameChanged);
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
    if (valid != _nameValid) setState(() => _nameValid = valid);
  }

  void _back() {
    switch (_step) {
      case _AddStep.photo:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/closet');
        }
      case _AddStep.review:
        setState(() => _step = _AddStep.photo);
      case _AddStep.details:
        setState(() => _step = _AddStep.review);
    }
  }

  /// `true` bila ada foto baru yang dipilih (bukan batal).
  Future<bool> _pickPhoto({PhotoSource? source}) async {
    final chosen = source ?? await showPhotoSourceSheet(context);
    if (chosen == null || !mounted) return false;

    final path = await ref.read(photoPickerProvider).pick(chosen);
    if (path == null || !mounted) return false;

    setState(() {
      _photo = path;
      _crop = _defaultCrop;
      _ratio = _CropRatio.original;
    });
    return true;
  }

  void _continueFromPhoto() {
    if (_photo == null) return;
    setState(() {
      _crop = _defaultCrop;
      _ratio = _CropRatio.original;
      _step = _AddStep.review;
    });
  }

  Future<void> _usePhoto() async {
    final photo = _photo;
    if (photo == null || _busy) return;

    setState(() => _busy = true);
    final cropped = await ref
        .read(photoCropperProvider)
        .crop(source: photo, crop: _crop, areaAspect: _cropAreaAspect);
    final detected = await ref.read(colourDetectorProvider).detect(cropped);
    if (!mounted) return;

    setState(() {
      _photo = cropped;
      if (detected != null) _colour = detected;
      _busy = false;
      _step = _AddStep.details;
    });
  }

  void _selectRatio(_CropRatio ratio) {
    setState(() {
      _ratio = ratio;
      _crop = _cropFor(ratio);
    });
  }

  Rect _cropFor(_CropRatio ratio) {
    final target = ratio.value;
    if (target == null) return _defaultCrop;

    const areaWidth = _cropAreaAspect;
    const areaHeight = 1.0;
    double width;
    double height;
    if (target > areaWidth / areaHeight) {
      width = 1;
      height = areaWidth / target;
    } else {
      width = target;
      height = 1;
    }
    return Rect.fromLTWH((1 - width) / 2, (1 - height) / 2, width, height);
  }

  Future<void> _adjustColour() async {
    final choice = await showAdjustColourSheet(
      context,
      initial: _colour.colour,
      detected: _colour.colour,
      detectedName: _colour.name,
    );
    if (choice == null || !mounted) return;

    setState(() {
      _colour = DetectedColour(name: choice.name, colour: choice.colour);
    });
  }

  void _save() {
    final photo = _photo;
    final name = _name.text.trim();
    if (photo == null || name.isEmpty) return;

    final brand = _brand.text.trim();
    final digits = _price.text.replaceAll(RegExp(r'[^0-9]'), '');
    final threshold = _category.washThreshold;
    final now = DateTime.now();

    final item = ClosetItem(
      id: 'itm-${now.microsecondsSinceEpoch}',
      name: name,
      category: _category,
      colorName: _colour.name,
      colorHex: _colour.colour.toARGB32(),
      asset: photo,
      status: _status,
      price: digits.isEmpty ? null : int.tryParse(digits),
      addedAt: now,
      wearsSinceWash: _status == ItemStatus.needsWash ? (threshold ?? 1) : 0,
      brand: brand.isEmpty ? null : brand,
    );

    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    ref.read(closetProvider.notifier).add(item);
    context.go('/closet');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.itemAdded)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: _step == _AddStep.photo,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() {
          _step = _step == _AddStep.details ? _AddStep.review : _AddStep.photo;
        });
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: switch (_step) {
            _AddStep.photo => _buildPhotoStep(l, bottomInset),
            _AddStep.review => _buildReviewStep(l, bottomInset),
            _AddStep.details => _buildDetailsStep(l, bottomInset),
          },
        ),
      ),
    );
  }

  /// Halaman yang bisa di-scroll. `pinFooter` menaruh privacy + CTA di dasar
  /// layar saat isi masih muat (Figma 03/11), tapi tetap bisa digulir di
  /// perangkat pendek.
  Widget _page(Widget child, double bottomInset, {bool pinFooter = false}) {
    const top = 8.0;
    final bottom = 24 + bottomInset;

    if (!pinFooter) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, top, 22, bottom),
        child: child,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, top, 22, bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - top - bottom,
            ),
            child: IntrinsicHeight(child: child),
          ),
        );
      },
    );
  }

  Widget _buildPhotoStep(AppLocalizations l, double bottomInset) {
    return _page(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItemBackBar(label: l.addPhotoBack, onBack: _back),
          const SizedBox(height: 20),
          Text(
            l.addPhotoTitle,
            style: AppType.title.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 6),
          Text(
            l.addPhotoSupport,
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 18),
          _UploadSurface(
            photo: _photo,
            changeLabel: l.addPhotoChange,
            onTap: _pickPhoto,
            title: l.addPhotoCta,
            hint: l.addPhotoHint,
          ),
          const SizedBox(height: 30),
          _PhotoTips(
            title: l.addPhotoTips,
            tips: [l.addPhotoTip1, l.addPhotoTip2, l.addPhotoTip3],
          ),
          const Spacer(),
          _PrivacyNote(label: l.addPhotoPrivacy),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const ValueKey('add-continue'),
            label: l.addPhotoContinue,
            height: 48,
            onPressed: _photo == null ? null : _continueFromPhoto,
          ),
        ],
      ),
      bottomInset,
      pinFooter: true,
    );
  }

  Widget _buildReviewStep(AppLocalizations l, double bottomInset) {
    return _page(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItemBackBar(label: l.reviewBack, onBack: _back),
          const SizedBox(height: 20),
          Text(
            l.reviewTitle,
            style: AppType.title.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 6),
          Text(
            l.reviewSupport,
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 22),
          _CropArea(
            source: _photo ?? '',
            crop: _crop,
            draggable: _ratio == _CropRatio.original,
            onChanged: (rect) => setState(() => _crop = rect),
          ),
          const SizedBox(height: 12),
          Text(
            l.reviewCropHint,
            style: AppType.cardDetail.copyWith(
              fontSize: 10,
              height: 14 / 10,
              color: AppColors.support2,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                l.reviewCropTo,
                style: AppType.cardDetail.copyWith(
                  fontSize: 10,
                  height: 14 / 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.label1,
                ),
              ),
              const SizedBox(width: 8),
              _RatioChip(
                key: const ValueKey('crop-original'),
                label: l.reviewRatioOriginal,
                selected: _ratio == _CropRatio.original,
                onTap: () => _selectRatio(_CropRatio.original),
              ),
              const SizedBox(width: 8),
              _RatioChip(
                key: const ValueKey('crop-square'),
                label: '1:1',
                selected: _ratio == _CropRatio.square,
                onTap: () => _selectRatio(_CropRatio.square),
              ),
              const SizedBox(width: 8),
              _RatioChip(
                key: const ValueKey('crop-four-five'),
                label: '4:5',
                selected: _ratio == _CropRatio.fourFive,
                onTap: () => _selectRatio(_CropRatio.fourFive),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  key: const ValueKey('crop-retake'),
                  label: l.reviewRetake,
                  expanded: false,
                  height: 44,
                  background: AppColors.white,
                  foreground: AppColors.ink3,
                  onPressed: () => _pickPhoto(source: PhotoSource.camera),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SecondaryButton(
                  key: const ValueKey('crop-choose-another'),
                  label: l.reviewChooseAnother,
                  expanded: false,
                  height: 44,
                  background: AppColors.white,
                  foreground: AppColors.ink3,
                  onPressed: () => _pickPhoto(source: PhotoSource.gallery),
                ),
              ),
            ],
          ),
          const Spacer(),
          _PrivacyNote(label: l.addPhotoPrivacy),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const ValueKey('crop-use-photo'),
            label: l.reviewUsePhoto,
            height: 48,
            onPressed: _busy ? null : _usePhoto,
          ),
        ],
      ),
      bottomInset,
      pinFooter: true,
    );
  }

  Widget _buildDetailsStep(AppLocalizations l, double bottomInset) {
    final tone = colourToneLabel(l, colourTone(_colour.colour));

    return _page(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItemBackBar(label: l.addDetailsBack, onBack: _back),
          const SizedBox(height: 20),
          Text(
            l.addDetailsTitle,
            style: AppType.title.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 6),
          Text(
            l.addDetailsSupport,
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
                  child: ItemPhoto(source: _photo ?? '', cacheWidth: 300),
                ),
              ),
              const SizedBox(width: 22),
              ItemChangePhotoButton(
                label: l.editItemPhoto,
                onTap: () async {
                  final changed = await _pickPhoto();
                  if (!changed || !mounted) return;
                  // Foto baru selalu diperiksa & dipotong dulu di 11.
                  setState(() => _step = _AddStep.review);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          ItemFieldLabel(l.addDetailsName),
          const SizedBox(height: 8),
          ItemFormField(
            fieldKey: const ValueKey('add-name'),
            controller: _name,
            hint: l.addDetailsNameHint,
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
                  key: ValueKey('add-category-${category.name}'),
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
                key: const ValueKey('add-colour-adjust'),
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
                  color: _colour.colour,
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
                      _colour.name,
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
          ItemFieldLabel(l.addDetailsBrand),
          const SizedBox(height: 8),
          ItemFormField(
            fieldKey: const ValueKey('add-brand'),
            controller: _brand,
            hint: l.addDetailsBrandHint,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 18),
          ItemFieldLabel(l.addDetailsPrice),
          const SizedBox(height: 8),
          ItemFormField(
            fieldKey: const ValueKey('add-price'),
            controller: _price,
            hint: '0',
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsInputFormatter()],
            prefix: 'Rp ',
          ),
          const SizedBox(height: 18),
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
                  key: ValueKey('add-status-${status.name}'),
                  status: status,
                  selected: _status == status,
                  onTap: () => setState(() => _status = status),
                ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('add-save'),
            label: l.addDetailsSave,
            height: 48,
            onPressed: _nameValid ? _save : null,
          ),
        ],
      ),
      bottomInset,
    );
  }
}

class _UploadSurface extends StatelessWidget {
  const _UploadSurface({
    required this.photo,
    required this.changeLabel,
    required this.onTap,
    required this.title,
    required this.hint,
  });

  final String? photo;
  final String changeLabel;
  final VoidCallback onTap;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: photo == null ? title : changeLabel,
      child: GestureDetector(
        key: const ValueKey('add-photo-surface'),
        onTap: onTap,
        child: Container(
          height: 248,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFEFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border6),
          ),
          child: photo == null
              ? _empty(context)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ItemPhoto(source: photo!, cacheWidth: 900),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border3),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.photo_camera_outlined,
                                size: 14,
                                color: AppColors.ink4,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                changeLabel,
                                style: AppType.chip.copyWith(
                                  fontSize: 11,
                                  color: AppColors.ink4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.accent1,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.photo_outlined,
                  size: 32,
                  color: Color(0xFFFFF9F0),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8AF7C),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 14,
                    color: Color(0xFF4A2F1E),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 21),
        Text(
          title,
          style: AppType.sectionTitle.copyWith(
            fontSize: 16,
            height: 22 / 16,
            color: AppColors.ink3,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          hint,
          style: AppType.body.copyWith(
            fontSize: 11.5,
            height: 18 / 11.5,
            color: AppColors.label2,
          ),
        ),
      ],
    );
  }
}

class _PhotoTips extends StatelessWidget {
  const _PhotoTips({required this.title, required this.tips});

  final String title;
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppType.badge.copyWith(
            fontSize: 10,
            height: 14 / 10,
            letterSpacing: 0.6,
            color: AppColors.ink3,
          ),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < tips.length; index++) ...[
          if (index > 0) const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.surface3,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '0${index + 1}',
                  style: AppType.badge.copyWith(
                    fontSize: 9,
                    height: 14 / 9,
                    letterSpacing: 0,
                    color: const Color(0xFF70523E),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tips[index],
                  style: AppType.body.copyWith(
                    fontSize: 12,
                    height: 18 / 12,
                    color: AppColors.label2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.lock_outline, size: 16, color: AppColors.support2),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 10,
              height: 14 / 10,
              color: AppColors.support2,
            ),
          ),
        ),
      ],
    );
  }
}

class _RatioChip extends StatelessWidget {
  const _RatioChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink4 : AppColors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? AppColors.ink4 : AppColors.border2,
            ),
          ),
          child: Text(
            label,
            style: AppType.chip.copyWith(
              fontSize: 10.5,
              height: 14 / 10.5,
              color: selected ? AppColors.white : AppColors.label2,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _CropArea extends StatelessWidget {
  const _CropArea({
    required this.source,
    required this.crop,
    required this.draggable,
    required this.onChanged,
  });

  final String source;
  final Rect crop;
  final bool draggable;
  final ValueChanged<Rect> onChanged;

  static const _height = 380.0;
  static const _minSize = 0.15;

  void _drag(int corner, Offset delta, Size size) {
    var left = crop.left;
    var top = crop.top;
    var right = crop.right;
    var bottom = crop.bottom;
    final dx = delta.dx / size.width;
    final dy = delta.dy / size.height;

    switch (corner) {
      case 0:
        left = (left + dx).clamp(0.0, right - _minSize);
        top = (top + dy).clamp(0.0, bottom - _minSize);
      case 1:
        right = (right + dx).clamp(left + _minSize, 1.0);
        top = (top + dy).clamp(0.0, bottom - _minSize);
      case 2:
        left = (left + dx).clamp(0.0, right - _minSize);
        bottom = (bottom + dy).clamp(top + _minSize, 1.0);
      case 3:
        right = (right + dx).clamp(left + _minSize, 1.0);
        bottom = (bottom + dy).clamp(top + _minSize, 1.0);
    }
    onChanged(Rect.fromLTRB(left, top, right, bottom));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: _height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, _height);
            final frame = Rect.fromLTRB(
              crop.left * size.width,
              crop.top * size.height,
              crop.right * size.width,
              crop.bottom * size.height,
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xFF241C17),
                    child: ItemPhoto(source: source, cacheWidth: 1200),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _CropMaskPainter(frame: frame)),
                ),
                Positioned.fromRect(
                  rect: frame,
                  child: IgnorePointer(
                    child: CustomPaint(painter: _CropGridPainter()),
                  ),
                ),
                for (var corner = 0; corner < 4; corner++)
                  Positioned(
                    left: _cornerLeft(frame, corner) - 17,
                    top: _cornerTop(frame, corner) - 17,
                    width: 34,
                    height: 34,
                    child: draggable
                        ? GestureDetector(
                            key: ValueKey('crop-handle-$corner'),
                            behavior: HitTestBehavior.opaque,
                            onPanUpdate: (details) =>
                                _drag(corner, details.delta, size),
                            child: const _CropHandle(),
                          )
                        : const IgnorePointer(child: _CropHandle()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _cornerLeft(Rect frame, int corner) =>
      corner == 0 || corner == 2 ? frame.left : frame.right;

  double _cornerTop(Rect frame, int corner) =>
      corner < 2 ? frame.top : frame.bottom;
}

class _CropHandle extends StatelessWidget {
  const _CropHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFFFF9F2), width: 2),
        ),
      ),
    );
  }
}

class _CropMaskPainter extends CustomPainter {
  const _CropMaskPainter({required this.frame});

  final Rect frame;

  @override
  void paint(Canvas canvas, Size size) {
    final overlay = Paint()..color = const Color(0x731E1611);
    canvas.drawRect(Rect.fromLTRB(0, 0, size.width, frame.top), overlay);
    canvas.drawRect(
      Rect.fromLTRB(0, frame.bottom, size.width, size.height),
      overlay,
    );
    canvas.drawRect(
      Rect.fromLTRB(0, frame.top, frame.left, frame.bottom),
      overlay,
    );
    canvas.drawRect(
      Rect.fromLTRB(frame.right, frame.top, size.width, frame.bottom),
      overlay,
    );

    canvas.drawRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFFFF9F2),
    );
  }

  @override
  bool shouldRepaint(_CropMaskPainter oldDelegate) =>
      oldDelegate.frame != frame;
}

class _CropGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0x66FFF9F2);
    for (var i = 1; i <= 2; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(_CropGridPainter oldDelegate) => false;
}
