import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Kolom pencarian 44 px (Figma: 346×44, fill #F8F4EF, radius 12).
/// Debounce 300 ms diatur oleh layar, bukan oleh field.
class ClosetSearchField extends StatelessWidget {
  const ClosetSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: hint,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border4),
        ),
        child: Row(
          children: [
            const SizedBox(width: 13),
            const Icon(Icons.search, size: 20, color: AppColors.support1),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: AppType.support.copyWith(
                  fontSize: 12,
                  color: AppColors.ink4,
                ),
                cursorColor: AppColors.accent1,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: AppType.support.copyWith(
                    fontSize: 12,
                    color: AppColors.support1,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox(width: 13);
                return SizedBox(
                  width: 40,
                  height: 44,
                  child: IconButton(
                    onPressed: onClear,
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    tooltip: hint,
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.label3,
                      size: 16,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
