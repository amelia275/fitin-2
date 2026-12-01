import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/section_label.dart';

/// 08b — wishlist kosong: halo, CTA, dan 3 poin cara kerja pengecekan.
class WishlistEmptyState extends StatelessWidget {
  const WishlistEmptyState({
    super.key,
    required this.pieceCount,
    required this.onSave,
  });

  final int pieceCount;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 96),
        const Center(child: _EmptyHalo()),
        const SizedBox(height: 20),
        Text(
          l.wishlistEmptyTitle,
          textAlign: TextAlign.center,
          style: AppType.sectionTitle.copyWith(
            fontSize: 16,
            height: 22 / 16,
            color: AppColors.ink2,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: SizedBox(
            width: 280,
            child: Text(
              pieceCount == 0
                  ? l.wishlistEmptyBodyFresh
                  : l.wishlistEmptyBody(pieceCount),
              textAlign: TextAlign.center,
              style: AppType.cardDetail.copyWith(
                fontSize: 11.5,
                height: 17 / 11.5,
                color: AppColors.support1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Center(
          child: SizedBox(
            width: 220,
            child: PrimaryButton(
              key: const ValueKey('wishlist-empty-save'),
              label: l.wishlistEmptyCta,
              expanded: false,
              height: 44,
              onPressed: onSave,
            ),
          ),
        ),
        const SizedBox(height: 28),
        SectionLabel(l.wishlistHowChecks, color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            children: [
              _CheckRow(label: l.wishlistCheckPairs),
              const SizedBox(height: 18),
              _CheckRow(label: l.wishlistCheckDuplicates),
              const SizedBox(height: 18),
              _CheckRow(label: l.wishlistCheckCost),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          pieceCount == 0 ? l.wishlistNoteFresh : l.wishlistNote(pieceCount),
          style: AppType.cardDetail.copyWith(
            fontSize: 10,
            height: 14 / 10,
            color: AppColors.label3,
          ),
        ),
      ],
    );
  }
}

class _EmptyHalo extends StatelessWidget {
  const _EmptyHalo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.surface1,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accent5),
        ),
        child: const Icon(
          Icons.favorite_border,
          size: 30,
          color: AppColors.accent6,
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 16,
          color: AppColors.accent6,
        ),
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

/// Skeleton ringan saat wishlist masih dibaca dari penyimpanan.
class WishlistLoadingState extends StatelessWidget {
  const WishlistLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _bar(width: 150, height: 28),
        const SizedBox(height: 9),
        _bar(width: 232, height: 14),
        const SizedBox(height: 18),
        Row(
          children: [
            _bar(width: 58, height: 32, radius: 16),
            const SizedBox(width: 8),
            _bar(width: 70, height: 32, radius: 16),
            const SizedBox(width: 8),
            _bar(width: 86, height: 32, radius: 16),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _bar(height: 228, radius: 14)),
            const SizedBox(width: 14),
            Expanded(child: _bar(height: 228, radius: 14)),
          ],
        ),
      ],
    );
  }

  Widget _bar({double? width, required double height, double radius = 6}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
