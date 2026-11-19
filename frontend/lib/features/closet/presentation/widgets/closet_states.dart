import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/core/widgets/section_label.dart';

/// Skeleton saat isi closet masih dibaca dari penyimpanan (PRD R-2.5).
/// Sengaja memakai bentuk yang sama dengan grid asli supaya tidak melompat.
class ClosetLoadingState extends StatelessWidget {
  const ClosetLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const _Bar(width: 190, height: 28),
        const SizedBox(height: 9),
        const _Bar(width: 232, height: 14),
        const SizedBox(height: 16),
        const _Bar(width: double.infinity, height: 44, radius: 12),
        const SizedBox(height: 18),
        Row(
          children: [
            for (final width in [58.0, 44.0, 58.0, 44.0, 40.0]) ...[
              _Bar(width: width, height: 14),
              const SizedBox(width: 18),
            ],
          ],
        ),
        const SizedBox(height: 18),
        const _Bar(width: double.infinity, height: 80, radius: 13),
        const SizedBox(height: 18),
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: 22),
          const Row(
            children: [
              Expanded(child: _Bar(height: 148, radius: 12)),
              SizedBox(width: 14),
              Expanded(child: _Bar(height: 148, radius: 12)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, this.width, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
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

/// 02b — closet benar-benar kosong (0 item).
/// Berbeda dari 02a (hasil pencarian/filter kosong); jangan tertukar (R-2.6).
class ClosetEmptyState extends StatelessWidget {
  const ClosetEmptyState({
    super.key,
    required this.onAdd,
    required this.onSave,
    required this.onTakePhoto,
    required this.onSaveLink,
  });

  final VoidCallback onAdd;
  final VoidCallback onSave;
  final VoidCallback onTakePhoto;
  final VoidCallback onSaveLink;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 34),
        const Center(child: _Halo(icon: Icons.checkroom_outlined)),
        const SizedBox(height: 20),
        Text(
          l.closetEmptyTitle,
          textAlign: TextAlign.center,
          style: AppType.sectionTitle.copyWith(
            fontSize: 16,
            color: AppColors.ink2,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: SizedBox(
            width: 300,
            child: Text(
              l.closetEmptyBody,
              textAlign: TextAlign.center,
              style: AppType.support.copyWith(color: AppColors.support1),
            ),
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: l.closetEmptyCta, onPressed: onAdd),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: onSave,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              '${l.closetEmptySave}  →',
              style: AppType.cardDetail.copyWith(
                fontSize: 12,
                color: AppColors.accent1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionLabel(l.closetNextTitle, color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            children: [
              _NextStep(
                icon: Icons.photo_camera_outlined,
                title: l.closetNextPhoto,
                detail: l.closetNextPhotoDetail,
              ),
              const SizedBox(height: 10),
              _NextStep(
                icon: Icons.edit_outlined,
                title: l.closetNextDetails,
                detail: l.closetNextDetailsDetail,
              ),
              const SizedBox(height: 10),
              _NextStep(
                icon: Icons.trending_down,
                title: l.closetNextCpw,
                detail: l.closetNextCpwDetail,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 02a — ada item, tapi filter/pencarian tidak menemukan apa pun.
class ClosetNoMatchState extends StatelessWidget {
  const ClosetNoMatchState({
    super.key,
    required this.query,
    required this.pieceCount,
    required this.onClearSearch,
    required this.onAdd,
    required this.onTakePhoto,
    required this.onSaveLink,
  });

  final String query;
  final int pieceCount;
  final VoidCallback onClearSearch;
  final VoidCallback onAdd;
  final VoidCallback onTakePhoto;
  final VoidCallback onSaveLink;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        const Center(child: _Halo(icon: Icons.search)),
        const SizedBox(height: 16),
        Text(
          l.closetNoMatchTitle(query),
          textAlign: TextAlign.center,
          style: AppType.sectionTitle.copyWith(
            fontSize: 16,
            color: AppColors.ink2,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: SizedBox(
            width: 300,
            child: Text(
              l.closetNoMatchBody,
              textAlign: TextAlign.center,
              style: AppType.support.copyWith(color: AppColors.support1),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: l.closetClearSearch,
                background: AppColors.white,
                foreground: AppColors.ink4,
                onPressed: onClearSearch,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: PrimaryButton(label: l.closetAddPiece, onPressed: onAdd),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionLabel(l.closetNotInCloset, color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            children: [
              _AddPathRow(
                icon: Icons.photo_camera_outlined,
                title: l.closetTakePhoto,
                detail: l.closetTakePhotoDetail,
                onTap: onTakePhoto,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: AppColors.border5),
              ),
              _AddPathRow(
                icon: Icons.link,
                title: l.closetSaveLink,
                detail: l.closetSaveLinkDetail(pieceCount),
                onTap: onSaveLink,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.surface1,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accent5),
        ),
        child: Icon(icon, size: 22, color: AppColors.accent6),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accent1),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppType.chip.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  color: AppColors.ink2,
                ),
                maxLines: 1,
              ),
              Text(
                detail,
                style: AppType.cardDetail.copyWith(
                  fontSize: 11,
                  height: 15 / 11,
                  color: AppColors.label3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddPathRow extends StatelessWidget {
  const _AddPathRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $detail',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.accent1),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppType.chip.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        color: AppColors.ink2,
                      ),
                    ),
                    Text(
                      detail,
                      style: AppType.cardDetail.copyWith(
                        fontSize: 11,
                        height: 15 / 11,
                        color: AppColors.label3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.accent6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
