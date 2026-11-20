import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/core/utils/colour_palette.dart';

/// Copy "warm neutral", "cool neutral", dst. untuk baris warna.
String colourToneLabel(AppLocalizations l, ColourTone tone) {
  return switch (tone) {
    ColourTone.warmNeutral => l.colourToneWarmNeutral,
    ColourTone.coolNeutral => l.colourToneCoolNeutral,
    ColourTone.neutral => l.colourToneNeutral,
    ColourTone.warm => l.colourToneWarm,
    ColourTone.cool => l.colourToneCool,
  };
}
