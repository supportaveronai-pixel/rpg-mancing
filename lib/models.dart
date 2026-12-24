import 'package:material_ui/material_ui.dart';

enum Rarity { common, rare, epic, legendary, mythic }

extension RarityX on Rarity {
  String get label {
    switch (this) {
      case Rarity.common:
        return 'Common';
      case Rarity.rare:
        return 'Rare';
      case Rarity.epic:
        return 'Epic';
      case Rarity.legendary:
        return 'Legendary';
      case Rarity.mythic:
        return 'Mythic';
    }
  }

  Color get color {
    switch (this) {
      case Rarity.common:
        return const Color(0xFF9FB3C8);
      case Rarity.rare:
        return const Color(0xFF4FC3F7);
      case Rarity.epic:
        return const Color(0xFFB388FF);
      case Rarity.legendary:
        return const Color(0xFFFFB74D);
      case Rarity.mythic:
        return const Color(0xFFFF5252);
    }
  }

  int get stars => index + 1;
}

class FishSpecies {
  final String id;
  final String name;
  final String emoji;
  final Rarity rarity;
  final double minWeight;
  final double maxWeight;
  final int basePrice;
  final int xp;
  final List<String> locationIds;
  final int minLevel;
  final double rarityWeight;

  const FishSpecies({
    required this.id,
    required this.name,
    required this.emoji,
    required this.rarity,
    required this.minWeight,
    required this.maxWeight,
    required this.basePrice,
    required this.xp,
    required this.locationIds,
    this.minLevel = 1,
    this.rarityWeight = 1.0,
  });
}

class FishingLocation {
  final String id;
  final String name;
  final String emoji;
  final String desc;
  final int requiredLevel;
  final List<Color> gradient;

  const FishingLocation({
    required this.id,
    required this.name,
    required this.emoji,
    required this.desc,
    required this.requiredLevel,
    required this.gradient,
  });
}

class Rod {
  final String id;
  final String name;
  final String emoji;
  final String desc;
  final int price;
  final double strength;
  final double speed;
  final double luck;

  const Rod({
    required this.id,
    required this.name,
    required this.emoji,
    required this.desc,
    required this.price,
    required this.strength,
    required this.speed,
    required this.luck,
  });
}

class Bait {
  final String id;
  final String name;
  final String emoji;
  final String desc;
  final int price;
  final double luck;

  const Bait({
    required this.id,
    required this.name,
    required this.emoji,
    required this.desc,
    required this.price,
    required this.luck,
  });
}

class DexEntry {
  final String fishId;
  int count;
  double maxWeight;

  DexEntry({required this.fishId, this.count = 0, this.maxWeight = 0});

  Map<String, dynamic> toJson() =>
      {'fishId': fishId, 'count': count, 'maxWeight': maxWeight};

  factory DexEntry.fromJson(Map<String, dynamic> j) => DexEntry(
        fishId: j['fishId'] as String,
        count: (j['count'] ?? 0) as int,
        maxWeight: ((j['maxWeight'] ?? 0) as num).toDouble(),
      );
}

class RenameRequest {
  final String requestedName;
  final DateTime at;
  String status; // pending / approved / rejected

  RenameRequest({
    required this.requestedName,
    required this.at,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() => {
        'requestedName': requestedName,
        'at': at.toIso8601String(),
        'status': status,
      };

  factory RenameRequest.fromJson(Map<String, dynamic> j) => RenameRequest(
        requestedName: j['requestedName'] as String,
        at: DateTime.tryParse(j['at'] ?? '') ?? DateTime.now(),
        status: j['status'] as String? ?? 'pending',
      );
}
