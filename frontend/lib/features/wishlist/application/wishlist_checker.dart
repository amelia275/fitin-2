import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Hasil pemeriksaan calon save wishlist (PRD §8.3).
class WishlistCheckResult {
  const WishlistCheckResult({
    required this.verdict,
    required this.category,
    required this.colorName,
    required this.colorHex,
    required this.pairingCount,
    required this.pairingAssets,
    this.duplicateName,
    this.duplicateWornCount,
    this.projectedCostPerWear,
    this.projectedWearsPerYear,
    this.carriesPerWeek,
    this.insteadPairingCount = 0,
    this.insteadAssets = const [],
  });

  final WishlistVerdict verdict;
  final ClosetCategory category;
  final String colorName;
  final int colorHex;
  final int pairingCount;
  final List<String> pairingAssets;
  final String? duplicateName;
  final int? duplicateWornCount;
  final int? projectedCostPerWear;
  final int? projectedWearsPerYear;
  final int? carriesPerWeek;
  final int insteadPairingCount;
  final List<String> insteadAssets;
}

/// Checker wishlist lokal (placeholder untuk PRD D6 & §8.3 di server).
class WishlistChecker {
  WishlistCheckResult check({
    required String name,
    required List<ClosetItem> closetItems,
    int? price,
    String? sourceUrl,
    String? photoAsset,
  }) {
    final category = _inferCategory(name);
    final color = _inferColor(name);

    // 1. Cek near-duplicate (kemiripan nama + kategori sama + warna dekat).
    ClosetItem? closestMatch;
    var maxScore = 0.0;

    for (final item in closetItems) {
      if (item.category != category) continue;
      final score = _similarityScore(name, color.$1, item);
      if (score > maxScore) {
        maxScore = score;
        closestMatch = item;
      }
    }

    final isDuplicate =
        maxScore >= 0.55 ||
        (closestMatch != null && _tokenOverlap(name, closestMatch.name));

    // 2. Hitung pairing (item kategori berbeda).
    final complementary = [
      for (final item in closetItems)
        if (item.category != category) item,
    ];
    final pairingCount = complementary.length > 3 ? 3 : complementary.length;
    final pairingAssets = [
      for (final item in complementary.take(3)) item.asset,
    ];

    // 3. Hitung proyeksi CPW.
    final wearsPerYear = category.projectedWearsPerYear;
    int? projectedCpw;
    if (price != null && wearsPerYear > 0) {
      final raw = price / wearsPerYear;
      projectedCpw = (raw / 1000).round() * 1000;
    }

    // 4. Keputusan verdict.
    final WishlistVerdict verdict;
    if (isDuplicate) {
      verdict = WishlistVerdict.skip;
    } else if (pairingCount >= 3 && price != null) {
      verdict = WishlistVerdict.worthIt;
    } else {
      verdict = WishlistVerdict.unchecked;
    }

    return WishlistCheckResult(
      verdict: verdict,
      category: category,
      colorName: color.$1,
      colorHex: color.$2,
      pairingCount: pairingCount,
      pairingAssets: pairingAssets,
      duplicateName: isDuplicate ? closestMatch?.name : null,
      duplicateWornCount: isDuplicate ? closestMatch?.wearsCount : null,
      projectedCostPerWear: projectedCpw,
      projectedWearsPerYear: wearsPerYear,
      carriesPerWeek: category == ClosetCategory.bags ? 4 : 3,
      insteadPairingCount: isDuplicate ? pairingCount : 0,
      insteadAssets: isDuplicate ? pairingAssets : const [],
    );
  }

  ClosetCategory _inferCategory(String name) {
    final lower = name.toLowerCase();
    if (RegExp(r'\b(trousers|pants|jeans|skirt|shorts|wide-leg|bottoms)\b')
        .hasMatch(lower)) {
      return ClosetCategory.bottoms;
    }
    if (RegExp(r'\b(shoe|shoes|sneakers|loafers|boots|sandals|flats|heels)\b')
        .hasMatch(lower)) {
      return ClosetCategory.shoes;
    }
    if (RegExp(r'\b(bag|tote|crossbody|clutch|shoulder bag)\b')
        .hasMatch(lower)) {
      return ClosetCategory.bags;
    }
    if (RegExp(r'\b(blazer|coat|jacket|trench|cardigan|vest|outerwear)\b')
        .hasMatch(lower)) {
      return ClosetCategory.outerwear;
    }
    return ClosetCategory.tops;
  }

  (String, int) _inferColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('rose')) return ('Rose', 0xFFC98F86);
    if (lower.contains('tan')) return ('Tan', 0xFFB98C63);
    if (lower.contains('cream')) return ('Cream', 0xFFE8DCC8);
    if (lower.contains('black')) return ('Black', 0xFF2E2A28);
    if (lower.contains('white')) return ('White', 0xFFF4F1EC);
    if (lower.contains('ivory')) return ('Ivory', 0xFFEFE6DA);
    return ('Sand', 0xFFEFE6DA);
  }

  double _similarityScore(
    String targetName,
    String targetColor,
    ClosetItem item,
  ) {
    var score = 0.0;
    if (item.colorName.toLowerCase() == targetColor.toLowerCase()) score += 0.4;
    final t1 = targetName.toLowerCase().split(RegExp(r'\s+'));
    final t2 = item.name.toLowerCase().split(RegExp(r'\s+'));
    for (final word in t1) {
      if (word.length > 3 && t2.contains(word)) score += 0.3;
    }
    return score;
  }

  bool _tokenOverlap(String a, String b) {
    final wordsA = a.toLowerCase().split(RegExp(r'\s+'));
    final wordsB = b.toLowerCase().split(RegExp(r'\s+'));
    for (final w in wordsA) {
      if (w.length > 3 && wordsB.contains(w)) return true;
    }
    return false;
  }
}

final wishlistCheckerProvider = Provider<WishlistChecker>(
  (ref) => WishlistChecker(),
);
