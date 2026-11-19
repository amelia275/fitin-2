import 'package:flutter/widgets.dart';

import 'package:fitin_app/app/theme/app_spacing.dart';

/// Pembungkus isi layar: safe area + padding 22 + ruang untuk nav bar kaca.
/// Tidak membuat Scaffold — shell yang menyediakan latar dan tab bar.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpace.screenMargin,
      8,
      AppSpace.screenMargin,
      AppSpace.contentBottomInset,
    ),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: padding,
        child: child,
      ),
    );
  }
}
