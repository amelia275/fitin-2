import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Tile grid Closet (Figma: 166×166 — foto 166×120 radius 12,
/// badge status di kiri-atas, nama 14, meta "Tops · Ivory").
class ClosetItemTile extends StatelessWidget {
  const ClosetItemTile({super.key, required this.item, this.onTap});

  final ClosetItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final category = closetCategoryLabel(l, item.category);
    final status = closetStatusLabel(l, item.status);

    return Semantics(
      button: onTap != null,
      label: '${item.name}, $category, ${item.colorName}, $status',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Photo(item: item),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: _StatusBadge(
                        label: closetStatusShortLabel(l, item.status),
                        background: closetStatusBackground(item.status),
                        foreground: closetStatusForeground(item.status),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.cardTitle.copyWith(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.ink4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$category · ${item.colorName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.cardDetail.copyWith(
                fontSize: 12,
                height: 17 / 12,
                color: AppColors.support1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.item});

  final ClosetItem item;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      item.asset,
      fit: BoxFit.cover,
      cacheWidth: 400,
      excludeFromSemantics: true,
    );
    final tint = item.tint;
    if (tint == null) return image;

    // Variasi warna untuk foto mock (foto asli baru ada setelah alur kamera).
    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        Color(tint).withValues(alpha: 0.65),
        BlendMode.color,
      ),
      child: image,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppType.badge.copyWith(
          fontSize: 9,
          height: 12 / 9,
          letterSpacing: 0.5,
          color: foreground,
        ),
        maxLines: 1,
      ),
    );
  }
}
