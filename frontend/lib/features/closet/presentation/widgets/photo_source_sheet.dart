import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/services/photo_picker.dart';

/// Sheet sumber foto. Figma memakai sheet OS; versi ini memakai pola sheet
/// yang sama dengan 05c supaya tetap konsisten di Android/iOS.
Future<PhotoSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<PhotoSource>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim38,
    builder: (sheetContext) {
      final l = AppLocalizations.of(sheetContext);
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;

      return Container(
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
              l.photoSheetTitle,
              style: AppType.sectionTitle.copyWith(
                fontSize: 16,
                height: 22 / 16,
                color: AppColors.ink2,
              ),
            ),
            const SizedBox(height: 10),
            _SourceAction(
              key: const ValueKey('photo-camera'),
              icon: Icons.photo_camera_outlined,
              label: l.photoTake,
              onTap: () => Navigator.of(sheetContext).pop(PhotoSource.camera),
            ),
            _SourceAction(
              key: const ValueKey('photo-gallery'),
              icon: Icons.photo_library_outlined,
              label: l.photoLibrary,
              onTap: () => Navigator.of(sheetContext).pop(PhotoSource.gallery),
            ),
          ],
        ),
      );
    },
  );
}

class _SourceAction extends StatelessWidget {
  const _SourceAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.accent1),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppType.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
