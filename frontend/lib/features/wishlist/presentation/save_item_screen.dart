import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/services/photo_picker.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_form_fields.dart';
import 'package:fitin_app/features/closet/presentation/widgets/photo_source_sheet.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_checker.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_verdict_pill.dart';

enum _SaveStep { form, result }

/// 08g & 08h — simpan dari tautan / foto lalu lihat hasil cek.
class SaveItemScreen extends ConsumerStatefulWidget {
  const SaveItemScreen({super.key});

  @override
  ConsumerState<SaveItemScreen> createState() => _SaveItemScreenState();
}

class _SaveItemScreenState extends ConsumerState<SaveItemScreen> {
  _SaveStep _step = _SaveStep.form;

  final _linkController = TextEditingController();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  String? _photo;
  String? _photoUrl;
  bool _previewing = false;
  String? _linkError;
  String? _nameError;

  WishlistCheckResult? _checkResult;

  @override
  void dispose() {
    _linkController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _fetchLink() async {
    final link = _linkController.text.trim();
    if (!ApiConfig.isRemote || link.isEmpty || _previewing) return;

    final l = AppLocalizations.of(context);
    setState(() => _previewing = true);
    try {
      final data = await ref.read(apiActionsProvider).linkPreview(link);
      final name = data['name'] as String?;
      final price = data['price'] as num?;
      final image = data['image_url'] as String?;
      if (!mounted) return;
      setState(() {
        if (name != null && name.isNotEmpty) _nameController.text = name;
        if (price != null && price > 0) {
          _priceController.text = formatThousands(price.toInt());
        }
        if (image != null && image.isNotEmpty) _photoUrl = image;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.wishlistLinkPreviewFailed)));
    } finally {
      if (mounted) setState(() => _previewing = false);
    }
  }

  void _back() {
    if (_step == _SaveStep.result) {
      setState(() => _step = _SaveStep.form);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/wishlist');
    }
  }

  Future<void> _pickPhoto() async {
    final chosen = await showPhotoSourceSheet(context);
    if (chosen == null || !mounted) return;

    final path = await ref.read(photoPickerProvider).pick(chosen);
    if (path == null || !mounted) return;

    setState(() {
      _photo = path;
      _linkError = null;
    });
  }

  bool _validate() {
    final l = AppLocalizations.of(context);
    final link = _linkController.text.trim();
    final name = _nameController.text.trim();
    var valid = true;

    // Nama wajib.
    if (name.isEmpty) {
      _nameError = l.wishlistNameError;
      valid = false;
    } else {
      _nameError = null;
    }

    // Link atau foto wajib salah satu.
    if (link.isEmpty && _photo == null) {
      _linkError = l.wishlistPhotoOrLinkError;
      valid = false;
    } else if (link.isNotEmpty) {
      // Validasi URL: harus host yang masuk akal.
      final normalized =
          link.startsWith('http://') || link.startsWith('https://')
          ? link
          : 'https://$link';
      final uri = Uri.tryParse(normalized);
      final hasDot = uri?.host.contains('.') ?? false;
      if (uri == null || !uri.hasScheme || uri.host.isEmpty || !hasDot) {
        _linkError = l.wishlistLinkError;
        valid = false;
      } else {
        _linkError = null;
      }
    } else {
      _linkError = null;
    }

    setState(() {});
    return valid;
  }

  Future<void> _checkSave() async {
    if (!_validate()) return;

    final name = _nameController.text.trim();
    final digits = _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final price = digits.isEmpty ? null : int.tryParse(digits);

    // Pastikan closet selesai dimuat sebelum dipakai sebagai pembanding.
    // 08g bisa dibuka langsung tanpa pernah membuka tab Closet.
    final loaded = ref.read(closetProvider);
    final List<ClosetItem> closet =
        loaded.value ?? await ref.read(closetProvider.future);
    if (!mounted) return;

    final checker = ref.read(wishlistCheckerProvider);
    final result = checker.check(
      name: name,
      closetItems: closet,
      price: price,
      sourceUrl: _linkController.text.trim().isEmpty
          ? null
          : _linkController.text.trim(),
      photoAsset: _photo,
    );

    setState(() {
      _checkResult = result;
      _step = _SaveStep.result;
    });
  }

  void _dontSave() {
    context.go('/wishlist');
  }

  Future<void> _saveAnyway() async {
    final result = _checkResult;
    if (result == null) return;

    final name = _nameController.text.trim();
    final digits = _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final price = digits.isEmpty ? null : int.tryParse(digits);
    final link = _linkController.text.trim();

    // Fallback aset bila tidak upload foto: gunakan aset kategori atau closet duplicate.
    final asset = _photoUrl ?? _photo ?? _fallbackAsset(result.category);

    final save = WishlistSave(
      id: 'wsh-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      category: result.category,
      colorName: result.colorName,
      colorHex: result.colorHex,
      asset: _photoUrl ?? asset,
      price: price,
      savedAt: DateTime.now(),
      verdict: result.verdict,
      keptAnyway: result.verdict == WishlistVerdict.skip,
      pairingCount: result.pairingCount,
      pairingAssets: result.pairingAssets,
      closestMatchName: result.duplicateName,
      closestMatchWornCount: result.duplicateWornCount,
      projectedCostPerWear: result.projectedCostPerWear,
      carriesPerWeek: result.carriesPerWeek,
      insteadPairingCount: result.insteadPairingCount,
      insteadAssets: result.insteadAssets,
      sourceUrl: link.isEmpty ? null : link,
    );

    if (ApiConfig.isRemote) {
      final actions = ref.read(apiActionsProvider);
      final createdId = await actions.addWishlist(save);
      if (_photoUrl != null && createdId.isNotEmpty) {
        await actions.wishlistPhotoFromUrl(createdId, _photoUrl!);
      }
      if (!mounted) return;
      ref.invalidate(wishlistProvider);
      context.go('/wishlist');
      final remoteL = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(remoteL.wishlistSaveSavedToast)));
      return;
    }

    ref.read(wishlistProvider.notifier).add(save);
    context.go('/wishlist');

    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.wishlistSaveSavedToast)));
  }

  String _fallbackAsset(ClosetCategory category) => switch (category) {
    ClosetCategory.tops => 'assets/images/item_ivory_blouse.png',
    ClosetCategory.bottoms => 'assets/images/item_rose_wideleg.png',
    ClosetCategory.shoes => 'assets/images/item_court_sneakers.png',
    ClosetCategory.bags => 'assets/images/save_leather_tote.png',
    ClosetCategory.outerwear => 'assets/images/save_linen_shirt.png',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: _step == _SaveStep.form,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == _SaveStep.result) {
          setState(() => _step = _SaveStep.form);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          bottom: false,
          child: switch (_step) {
            _SaveStep.form => _buildForm(l, bottomInset),
            _SaveStep.result => _buildResult(l, bottomInset),
          },
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations l, double bottomInset) {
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
          ItemBackBar(label: l.wishlistTitle, onBack: _back),
          const SizedBox(height: 20),
          Text(
            l.wishlistSaveTitle,
            style: AppType.title.copyWith(color: AppColors.ink2),
          ),
          const SizedBox(height: 6),
          Text(
            l.wishlistSaveSupport,
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 18),

          // LINK
          ItemFieldLabel(l.wishlistLabelLink),
          const SizedBox(height: 8),
          _LinkField(
            controller: _linkController,
            hint: l.wishlistLinkHint,
            hasError: _linkError != null,
            onChanged: () {
              if (_linkError != null) setState(() => _linkError = null);
            },
          ),
          if (_linkError != null) ...[
            const SizedBox(height: 6),
            Text(
              _linkError!,
              style: AppType.cardDetail.copyWith(
                fontSize: 10.5,
                color: AppColors.destructive,
              ),
            ),
          ],
          if (ApiConfig.isRemote) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                key: const ValueKey('save-fetch-link'),
                onTap: _fetchLink,
                child: Text(
                  _previewing ? '…' : l.wishlistFetchDetails,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent1,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // OR divider
          Row(
            children: [
              const Expanded(
                child: Divider(color: AppColors.border4, thickness: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  l.wishlistDividerOr,
                  style: AppType.badge.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: AppColors.label4,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(color: AppColors.border4, thickness: 1),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Photo drop zone
          _PhotoDropZone(
            photo: _photo,
            title: l.wishlistDropTitle,
            detail: l.wishlistDropDetail,
            changeLabel: l.wishlistDropChange,
            onTap: _pickPhoto,
          ),
          const SizedBox(height: 20),

          // ITEM NAME
          ItemFieldLabel(l.wishlistLabelItemName),
          const SizedBox(height: 8),
          _StyledField(
            key: const ValueKey('save-name-field'),
            controller: _nameController,
            hint: l.wishlistNameHint,
            hasError: _nameError != null,
            textCapitalization: TextCapitalization.words,
            onChanged: () {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          if (_nameError != null) ...[
            const SizedBox(height: 6),
            Text(
              _nameError!,
              style: AppType.cardDetail.copyWith(
                fontSize: 10.5,
                color: AppColors.destructive,
              ),
            ),
          ],
          const SizedBox(height: 18),

          // PRICE (OPTIONAL)
          ItemFieldLabel(l.wishlistLabelPriceOptional),
          const SizedBox(height: 8),
          _StyledField(
            key: const ValueKey('save-price-field'),
            controller: _priceController,
            hint: '0',
            prefix: 'Rp ',
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandsInputFormatter()],
          ),
          const SizedBox(height: 18),

          // Check note
          Text(
            l.wishlistCheckNote,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              height: 15 / 10.5,
              color: AppColors.label3,
            ),
          ),
          const SizedBox(height: 24),

          // CTA
          PrimaryButton(
            key: const ValueKey('save-check-cta'),
            label: l.wishlistCheckCta,
            height: 48,
            onPressed: _checkSave,
          ),
        ],
      ),
    );
  }

  Widget _buildResult(AppLocalizations l, double bottomInset) {
    final result = _checkResult;
    if (result == null) return const SizedBox();

    final name = _nameController.text.trim();
    final digits = _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final price = digits.isEmpty ? null : int.tryParse(digits);
    final categoryLabel = closetCategoryLabel(l, result.category);
    final totalPieces = ref.watch(closetItemsProvider).length;

    final dummySave = WishlistSave(
      id: 'preview',
      name: name,
      category: result.category,
      colorName: result.colorName,
      colorHex: result.colorHex,
      asset: _photoUrl ?? _photo ?? _fallbackAsset(result.category),
      price: price,
      savedAt: DateTime.now(),
      verdict: result.verdict,
      pairingCount: result.pairingCount,
      pairingAssets: result.pairingAssets,
      closestMatchName: result.duplicateName,
      closestMatchWornCount: result.duplicateWornCount,
      projectedCostPerWear: result.projectedCostPerWear,
      carriesPerWeek: result.carriesPerWeek,
    );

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
          ItemBackBar(label: l.wishlistTitle, onBack: _back),
          const SizedBox(height: 20),
          Text(name, style: AppType.title.copyWith(color: AppColors.ink2)),
          const SizedBox(height: 6),
          Text(
            l.wishlistCheckedJustNow(categoryLabel),
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 18),

          // Photo with price pill (08h: 150 height)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ItemPhoto(
                    source:
                        _photoUrl ?? _photo ?? _fallbackAsset(result.category),
                    cacheWidth: 800,
                  ),
                  if (price != null)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        height: 22,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.onAccent,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          formatRupiah(price),
                          style: AppType.badge.copyWith(
                            fontSize: 9.5,
                            height: 12 / 9.5,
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
          const SizedBox(height: 16),

          // Verdict summary card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WishlistVerdictPill(save: dummySave, large: true),
                const SizedBox(height: 10),
                Text(
                  _verdictHeadline(l, result.verdict),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _verdictBody(l, result, totalPieces),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    height: 15 / 10.5,
                    color: AppColors.support2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // THE EVIDENCE
          SectionLabel(l.wishlistTheEvidence, color: AppColors.support1),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.border1),
            ),
            child: Column(
              children: [
                _EvidenceRow(
                  icon: Icons.check_circle_outline,
                  iconColor: AppColors.accent6,
                  label: l.wishlistEvidencePairs(result.pairingCount),
                ),
                const SizedBox(height: 16),
                _EvidenceRow(
                  icon: Icons.filter_none_outlined,
                  iconColor: AppColors.accent7,
                  label: result.duplicateName != null
                      ? l.wishlistEvidenceDuplicate(
                          result.duplicateName!,
                          result.duplicateWornCount ?? 0,
                        )
                      : l.wishlistEvidenceNoDuplicate,
                ),
                const SizedBox(height: 16),
                _EvidenceRow(
                  icon: Icons.monetization_on_outlined,
                  iconColor: AppColors.accent6,
                  label: result.projectedCostPerWear != null
                      ? l.wishlistEvidenceCost(
                          formatThousands(result.projectedCostPerWear!),
                          result.projectedWearsPerYear ?? 12,
                        )
                      : '—',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Save note
          Text(
            l.wishlistResultSaveNote,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              height: 15 / 10.5,
              color: AppColors.label3,
            ),
          ),
          const SizedBox(height: 24),

          // Don't save & Save anyway
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  key: const ValueKey('save-dont-save'),
                  label: l.wishlistDontSave,
                  expanded: false,
                  height: 48,
                  background: AppColors.white,
                  foreground: AppColors.destructive,
                  onPressed: _dontSave,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  key: const ValueKey('save-save-anyway'),
                  label: l.wishlistSaveAnyway,
                  expanded: false,
                  height: 48,
                  onPressed: _saveAnyway,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _verdictHeadline(AppLocalizations l, WishlistVerdict verdict) =>
      switch (verdict) {
        WishlistVerdict.skip => l.wishlistCheckSkipHeadline,
        WishlistVerdict.worthIt => l.wishlistCheckWorthItHeadline,
        WishlistVerdict.unchecked => l.wishlistCheckUncheckedHeadline,
      };

  String _verdictBody(
    AppLocalizations l,
    WishlistCheckResult result,
    int totalPieces,
  ) => switch (result.verdict) {
    WishlistVerdict.skip => l.wishlistCheckSkipBody(
      result.duplicateName ?? _nameController.text.trim(),
      totalPieces,
    ),
    WishlistVerdict.worthIt => l.wishlistCheckWorthItBody,
    WishlistVerdict.unchecked => l.wishlistCheckUncheckedBody,
  };
}

class _LinkField extends StatelessWidget {
  const _LinkField({
    required this.controller,
    required this.hint,
    required this.hasError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final bool hasError;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: hasError ? AppColors.destructive : AppColors.border3,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.link, size: 16, color: AppColors.accent1),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('save-link-field'),
              controller: controller,
              keyboardType: TextInputType.url,
              onChanged: (_) => onChanged(),
              style: AppType.body.copyWith(fontSize: 12, color: AppColors.ink4),
              cursorColor: AppColors.accent1,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppType.body.copyWith(
                  fontSize: 12,
                  color: AppColors.label4,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox();
              return GestureDetector(
                onTap: () {
                  controller.clear();
                  onChanged();
                },
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.label3,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StyledField extends StatelessWidget {
  const _StyledField({
    super.key,
    required this.controller,
    required this.hint,
    this.prefix,
    this.hasError = false,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final String? prefix;
  final bool hasError;
  final TextInputType? keyboardType;
  final List<dynamic>? inputFormatters;
  final TextCapitalization textCapitalization;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: hasError ? AppColors.destructive : AppColors.border3,
        ),
      ),
      child: Row(
        children: [
          if (prefix != null) ...[
            Text(
              prefix!,
              style: AppType.body.copyWith(
                fontSize: 12,
                color: AppColors.support1,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters?.cast(),
              textCapitalization: textCapitalization,
              onChanged: (_) => onChanged?.call(),
              style: AppType.body.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.ink4,
              ),
              cursorColor: AppColors.accent1,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppType.body.copyWith(
                  fontSize: 12,
                  color: AppColors.label4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoDropZone extends StatelessWidget {
  const _PhotoDropZone({
    required this.photo,
    required this.title,
    required this.detail,
    required this.changeLabel,
    required this.onTap,
  });

  final String? photo;
  final String title;
  final String detail;
  final String changeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: photo == null ? title : changeLabel,
      child: GestureDetector(
        key: const ValueKey('save-photo-zone'),
        onTap: onTap,
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border3),
          ),
          child: photo == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_camera_outlined,
                        size: 32,
                        color: AppColors.accent6,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: AppType.chip.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        style: AppType.cardDetail.copyWith(
                          fontSize: 10,
                          color: AppColors.label3,
                        ),
                      ),
                    ],
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ItemPhoto(source: photo!, cacheWidth: 800),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(15),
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
                                  fontSize: 10.5,
                                  color: AppColors.ink4,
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
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              height: 15 / 10.5,
              color: const Color(0xFF5E4A3C),
            ),
          ),
        ),
      ],
    );
  }
}
