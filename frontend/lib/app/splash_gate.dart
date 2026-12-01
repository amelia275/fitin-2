import 'dart:async';

import 'package:flutter/material.dart';

import 'package:fitin_app/app/splash_screen.dart';

/// Menahan [child] di balik splash, lalu menggesernya masuk dari kanan
/// sementara splash keluar ke kiri — transisi "screen sliding" khas mobile.
///
/// Aplikasi asli tetap dibangun di belakang splash supaya provider dan
/// router sudah siap saat transisi selesai. Ketuk tidak diteruskan ke
/// layar di belakang sampai splash selesai.
class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.hold = const Duration(milliseconds: 3000),
    this.slideDuration = const Duration(milliseconds: 620),
  });

  final Widget child;

  /// Lama splash tampil sebelum mulai bergeser.
  final Duration hold;

  /// Lama animasi geser splash keluar + layar masuk.
  final Duration slideDuration;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(vsync: this, duration: widget.slideDuration);
    _timer = Timer(widget.hold, _exit);
  }

  void _exit() {
    if (!mounted) return;
    _slide.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _finished = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _slide, curve: Curves.easeInOutCubic);

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: !_finished,
          child: ExcludeSemantics(
            excluding: !_finished,
            child: SlideTransition(
              // Layar tujuan masuk dari kanan, menyambung tepat di tepi
              // splash yang keluar ke kiri (tanpa celah).
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(curve),
              child: widget.child,
            ),
          ),
        ),
        if (!_finished)
          IgnorePointer(
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset.zero,
                end: const Offset(-1, 0),
              ).animate(curve),
              child: SplashScreen(progressDuration: widget.hold),
            ),
          ),
      ],
    );
  }
}
