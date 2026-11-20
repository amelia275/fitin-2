import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/colour_palette.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/features/closet/presentation/colour_labels.dart';

/// Hasil sheet `Adjust colour` (04a).
class ColourChoice {
  const ColourChoice({required this.name, required this.colour});

  final String name;
  final Color colour;
}

/// 04a — sheet 390×288: swatch, nama, hex, slider Hue/Saturation/Lightness,
/// lalu `Use detected` / `Save colour`.
Future<ColourChoice?> showAdjustColourSheet(
  BuildContext context, {
  required Color initial,
  required Color detected,
  required String detectedName,
}) {
  return showModalBottomSheet<ColourChoice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim38,
    builder: (_) => _AdjustColourSheet(
      initial: initial,
      detected: detected,
      detectedName: detectedName,
    ),
  );
}

class _AdjustColourSheet extends StatefulWidget {
  const _AdjustColourSheet({
    required this.initial,
    required this.detected,
    required this.detectedName,
  });

  final Color initial;
  final Color detected;
  final String detectedName;

  @override
  State<_AdjustColourSheet> createState() => _AdjustColourSheetState();
}

class _AdjustColourSheetState extends State<_AdjustColourSheet> {
  late double _hue;
  late double _saturation;
  late double _lightness;

  @override
  void initState() {
    super.initState();
    _read(widget.initial);
  }

  void _read(Color colour) {
    final hsl = HSLColor.fromColor(colour);
    _hue = hsl.hue;
    _saturation = hsl.saturation;
    _lightness = hsl.lightness;
  }

  Color get _colour =>
      HSLColor.fromAHSL(1, _hue, _saturation, _lightness).toColor();

  void _useDetected() {
    setState(() => _read(widget.detected));
  }

  void _save() {
    final name = nearestColour(_colour).name;
    Navigator.of(context).pop(ColourChoice(name: name, colour: _colour));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final colour = _colour;
    final name = nearestColour(colour).name;
    final tone = colourToneLabel(l, colourTone(colour));

    return Container(
      padding: EdgeInsets.fromLTRB(22, 10, 22, 22 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
              l.colourAdjustTitle,
              style: AppType.sectionTitle.copyWith(
                fontSize: 16,
                height: 22 / 16,
                color: AppColors.ink1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.colourAdjustBody(widget.detectedName),
              style: AppType.cardDetail.copyWith(
                fontSize: 10.5,
                height: 15 / 10.5,
                color: AppColors.support1,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colour,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppType.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink2,
                        ),
                      ),
                      Text(
                        '${colourHex(colour)} · $tone',
                        style: AppType.cardDetail.copyWith(
                          fontSize: 10,
                          height: 14 / 10,
                          color: AppColors.label3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ColourSlider(
              label: l.colourHue,
              value: _hue / 360,
              gradient: LinearGradient(
                colors: [
                  for (var i = 0; i <= 6; i++)
                    HSLColor.fromAHSL(1, (i * 60).toDouble(), 1, 0.5).toColor(),
                ],
              ),
              onChanged: (value) => setState(() => _hue = value * 360),
            ),
            _ColourSlider(
              label: l.colourSaturation,
              value: _saturation,
              gradient: LinearGradient(
                colors: [
                  HSLColor.fromAHSL(1, _hue, 0, _lightness).toColor(),
                  HSLColor.fromAHSL(1, _hue, 1, _lightness).toColor(),
                ],
              ),
              onChanged: (value) => setState(() => _saturation = value),
            ),
            _ColourSlider(
              label: l.colourLightness,
              value: _lightness,
              gradient: LinearGradient(
                colors: [
                  Colors.black,
                  HSLColor.fromAHSL(1, _hue, _saturation, 0.5).toColor(),
                  Colors.white,
                ],
              ),
              onChanged: (value) => setState(() => _lightness = value),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    key: const ValueKey('colour-use-detected'),
                    label: l.colourUseDetected,
                    expanded: false,
                    height: 44,
                    background: AppColors.surface3,
                    foreground: AppColors.support1,
                    onPressed: _useDetected,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: PrimaryButton(
                    key: const ValueKey('colour-save'),
                    label: l.colourSave,
                    expanded: false,
                    height: 44,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ColourSlider extends StatelessWidget {
  const _ColourSlider({
    required this.label,
    required this.value,
    required this.gradient,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Gradient gradient;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              label,
              style: AppType.cardDetail.copyWith(
                fontSize: 9.5,
                height: 14 / 9.5,
                color: AppColors.support1,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final thumbLeft = (width - 16) * value.clamp(0.0, 1.0);

                void update(Offset local) {
                  onChanged((local.dx / width).clamp(0.0, 1.0).toDouble());
                }

                return Semantics(
                  slider: true,
                  label: label,
                  value: '${(value * 100).round()}%',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) => update(details.localPosition),
                    onHorizontalDragStart: (details) =>
                        update(details.localPosition),
                    onHorizontalDragUpdate: (details) =>
                        update(details.localPosition),
                    child: SizedBox(
                      height: 16,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 2,
                            child: Container(
                              height: 12,
                              decoration: BoxDecoration(
                                gradient: gradient,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          Positioned(
                            left: thumbLeft,
                            top: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.label3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
