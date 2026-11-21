import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Label kapital kecil di atas field (04 & 05a).
class ItemFieldLabel extends StatelessWidget {
  const ItemFieldLabel(this.text, {super.key});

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

/// Field teks 44 px dengan border tipis, dipakai form 04 dan 05a.
class ItemFormField extends StatelessWidget {
  const ItemFormField({
    super.key,
    required this.controller,
    required this.hint,
    this.fieldKey,
    this.keyboardType,
    this.inputFormatters,
    this.prefix,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final Key? fieldKey;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefix;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border3),
      ),
      child: Row(
        children: [
          if (prefix != null) ...[
            Text(
              prefix!,
              style: AppType.body.copyWith(color: AppColors.support1),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              textCapitalization: textCapitalization,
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

/// Tombol `Change photo` 154×36 di 04 dan 05a.
class ItemChangePhotoButton extends StatelessWidget {
  const ItemChangePhotoButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border3),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.photo_camera_outlined,
                    size: 18,
                    color: AppColors.ink4,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: AppType.chip.copyWith(
                      fontSize: 12,
                      color: AppColors.ink4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pilihan availability 04: warna status selalu terlihat, tanda centang
/// menandai pilihan aktif (sesuai frame `Initial availability · Ready selected`).
class AvailabilityChip extends StatelessWidget {
  const AvailabilityChip({
    super.key,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final ItemStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final background = switch (status) {
      ItemStatus.ready => selected ? AppColors.accent1 : AppColors.surface3,
      ItemStatus.needsWash => AppColors.accent3,
      ItemStatus.inLaundry => AppColors.accent4,
    };
    final foreground = switch (status) {
      ItemStatus.ready => selected ? AppColors.onAccent : AppColors.support2,
      ItemStatus.needsWash => AppColors.washInk,
      ItemStatus.inLaundry => AppColors.laundryInk,
    };
    // 04 memakai copy pendek (`Ready`), beda dari badge detail (`Ready to wear`).
    final label = switch (status) {
      ItemStatus.ready => l.statusReady,
      ItemStatus.needsWash => l.statusNeedsWashing,
      ItemStatus.inLaundry => l.statusInLaundry,
    };

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check, size: 12, color: foreground),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                maxLines: 1,
                style: AppType.chip.copyWith(
                  fontSize: 11,
                  height: 16 / 11,
                  color: foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
