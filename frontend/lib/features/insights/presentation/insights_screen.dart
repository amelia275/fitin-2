import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/features/shell/presentation/feature_placeholder.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FeaturePlaceholder(title: l.insightsTitle, next: l.insightsNext);
  }
}
