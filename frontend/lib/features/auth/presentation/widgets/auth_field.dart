import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Field 48 px dengan label kapital, dipakai semua layar auth.
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.inputFormatters,
    this.error,
    this.onToggleObscure,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? error;
  final VoidCallback? onToggleObscure;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppType.sectionLabel.copyWith(
            fontSize: 10,
            color: AppColors.label2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: error == null ? AppColors.border3 : AppColors.destructive,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  style: AppType.body.copyWith(
                    fontSize: 12,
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
              if (onToggleObscure != null)
                GestureDetector(
                  onTap: onToggleObscure,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 16,
                      color: AppColors.label3,
                    ),
                  ),
                ),
              ?suffix,
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              color: AppColors.destructive,
            ),
          ),
        ],
      ],
    );
  }
}
