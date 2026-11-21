import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Bukti pembelian sementara antara 08d (ringkasan) dan 08i (detail).
///
/// Disimpan di memori saja: setelah item masuk closet, save yang bersangkutan
/// sudah dihapus sehingga tidak bisa dipakai lagi sebagai sumber angka.
class PurchaseReceipt {
  const PurchaseReceipt({
    required this.itemId,
    required this.saveId,
    required this.name,
    required this.category,
    required this.colorName,
    required this.colorHex,
    required this.asset,
    this.price,
    this.brand,
    required this.closetBefore,
    required this.closetAfter,
    required this.savesBefore,
    required this.savesAfter,
    this.costPerWear,
  });

  final String itemId;
  final String saveId;
  final String name;
  final ClosetCategory category;
  final String colorName;
  final int colorHex;
  final String asset;
  final int? price;
  final String? brand;
  final int closetBefore;
  final int closetAfter;
  final int savesBefore;
  final int savesAfter;
  final int? costPerWear;
}
