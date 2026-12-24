import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'character.dart';
import 'data.dart';
import 'display.dart';
import 'models.dart';

class GameState extends ChangeNotifier {
  GameState();

  static const _prefsKey = 'rpg_mancing_save_v1';
  final Random _rng = Random();

  String guestId = '';
  String name = '';
  int level = 1;
  int xp = 0;
  int coins = 150;
  String rodId = 'bambu';
  List<String> ownedRodIds = ['bambu'];
  Map<String, int> baits = {'cacing': 15};
  Map<String, DexEntry> dex = {};
  int totalCaught = 0;
  double biggestCatch = 0;
  bool renameUsed = false;
  List<RenameRequest> requests = [];

  // Kustomisasi karakter & grafis
  CharacterStyle character = CharacterStyle();
  int quality = 2; // 0 low, 1 medium, 2 high
  int fpsTarget = 60; // 60 / 90 / 120

  Rod get rod => rodById(rodId);
  int get xpNeeded => 100 + (level - 1) * 60;
  double get xpProgress => (xp / xpNeeded).clamp(0.0, 1.0);
  int get dexCount => dex.values.where((e) => e.count > 0).length;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        guestId = j['guestId'] ?? '';
        name = j['name'] ?? '';
        level = (j['level'] ?? 1) as int;
        xp = (j['xp'] ?? 0) as int;
        coins = (j['coins'] ?? 150) as int;
        rodId = j['rodId'] ?? 'bambu';
        ownedRodIds = ((j['ownedRodIds'] ?? ['bambu']) as List).cast<String>();
        baits = {
          for (final e in ((j['baits'] ?? {}) as Map).entries)
            e.key as String: (e.value as num).toInt()
        };
        dex = {};
        for (final f in ((j['dex'] ?? []) as List)) {
          final e = DexEntry.fromJson(Map<String, dynamic>.from(f as Map));
          dex[e.fishId] = e;
        }
        totalCaught = (j['totalCaught'] ?? 0) as int;
        biggestCatch = ((j['biggestCatch'] ?? 0) as num).toDouble();
        renameUsed = (j['renameUsed'] ?? false) as bool;
        requests = [
          for (final r in ((j['requests'] ?? []) as List))
            RenameRequest.fromJson(Map<String, dynamic>.from(r as Map))
        ];
        character = CharacterStyle.fromJson(
            Map<String, dynamic>.from((j['character'] ?? {}) as Map));
        quality = ((j['quality'] ?? 2) as int).clamp(0, 2);
        fpsTarget = ((j['fpsTarget'] ?? 60) as int).clamp(60, 120);
      } catch (_) {
        // data rusak -> buat baru
      }
    }
    if (guestId.isEmpty) {
      guestId = 'G-${_rng.nextInt(900000) + 100000}';
    }
    if (name.isEmpty) {
      name = 'Pemancing${_rng.nextInt(9000) + 1000}';
    }
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final j = {
      'guestId': guestId,
      'name': name,
      'level': level,
      'xp': xp,
      'coins': coins,
      'rodId': rodId,
      'ownedRodIds': ownedRodIds,
      'baits': baits,
      'dex': dex.values.map((e) => e.toJson()).toList(),
      'totalCaught': totalCaught,
      'biggestCatch': biggestCatch,
      'renameUsed': renameUsed,
      'requests': requests.map((r) => r.toJson()).toList(),
      'character': character.toJson(),
      'quality': quality,
      'fpsTarget': fpsTarget,
    };
    await prefs.setString(_prefsKey, jsonEncode(j));
  }

  Future<void> save() => _save();

  // ---------------- Level & XP ----------------
  int addXp(int amount) {
    xp += amount;
    int leveled = 0;
    while (xp >= xpNeeded) {
      xp -= xpNeeded;
      level++;
      leveled++;
      coins += 50 * level;
    }
    return leveled;
  }

  // ---------------- Rods ----------------
  bool ownsRod(String id) => ownedRodIds.contains(id);

  void buyRod(Rod r) {
    if (ownsRod(r.id) || coins < r.price) return;
    coins -= r.price;
    ownedRodIds.add(r.id);
    _save();
    notifyListeners();
  }

  void equipRod(Rod r) {
    if (!ownsRod(r.id)) return;
    rodId = r.id;
    _save();
    notifyListeners();
  }

  // ---------------- Baits ----------------
  int baitCount(String id) => baits[id] ?? 0;

  void buyBait(Bait b, int qty) {
    final cost = b.price * qty;
    if (coins < cost) return;
    coins -= cost;
    baits[b.id] = baitCount(b.id) + qty;
    _save();
    notifyListeners();
  }

  bool consumeBait(String id) {
    if (baitCount(id) <= 0) return false;
    baits[id] = baitCount(id) - 1;
    _save();
    notifyListeners();
    return true;
  }

  // ---------------- Fishing ----------------
  FishSpecies pickFish(String locationId, Bait bait) {
    final pool = kFish
        .where((f) => f.locationIds.contains(locationId) && f.minLevel <= level)
        .toList();
    if (pool.isEmpty) {
      return kFish.firstWhere((f) => f.locationIds.contains(locationId));
    }
    final luck = rod.luck * bait.luck;
    final weights = pool.map((f) {
      final tierBoost = pow(luck, f.rarity.index + 1).toDouble();
      return f.rarityWeight * tierBoost;
    }).toList();
    final total = weights.fold<double>(0, (a, b) => a + b);
    var roll = _rng.nextDouble() * total;
    for (var i = 0; i < pool.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return pool[i];
    }
    return pool.last;
  }

  double rollWeight(FishSpecies sp) {
    final t = _rng.nextDouble();
    // cenderung ke bawah (ikan berat lebih langka)
    final w = sp.minWeight + (sp.maxWeight - sp.minWeight) * pow(t, 1.6);
    return double.parse(w.toStringAsFixed(2));
  }

  /// Simpan hasil tangkapan, kembalikan (koin, xp, levelUp).
  (int, int, int) registerCatch(FishSpecies sp, double weight) {
    final weightFactor = 0.6 +
        (sp.maxWeight > sp.minWeight
            ? ((weight - sp.minWeight) / (sp.maxWeight - sp.minWeight)) * 0.8
            : 0.4);
    final price = (sp.basePrice * weightFactor).round().clamp(1, 999999999);
    coins += price;
    final gainedXp = sp.xp + (weightFactor * sp.xp * 0.3).round();
    final leveled = addXp(gainedXp);
    totalCaught++;
    if (weight > biggestCatch) biggestCatch = weight;
    final e = dex.putIfAbsent(sp.id, () => DexEntry(fishId: sp.id));
    e.count++;
    if (weight > e.maxWeight) e.maxWeight = weight;
    _save();
    notifyListeners();
    return (price, gainedXp, leveled);
  }

  // ---------------- Nama ----------------
  bool get canFreeRename => !renameUsed;

  bool renameFree(String newName) {
    final n = newName.trim();
    if (renameUsed || n.length < 3 || n.length > 20) return false;
    name = n;
    renameUsed = true;
    _save();
    notifyListeners();
    return true;
  }

  void requestName(String newName) {
    final n = newName.trim();
    if (n.length < 3 || n.length > 20) return;
    requests.add(RenameRequest(requestedName: n, at: DateTime.now()));
    _save();
    notifyListeners();
  }

  void applyRequest(int index) {
    if (index < 0 || index >= requests.length) return;
    name = requests[index].requestedName;
    requests[index].status = 'approved';
    _save();
    notifyListeners();
  }

  // ---------------- Karakter & Grafis ----------------
  void setCharacter(CharacterStyle c) {
    character = c;
    _save();
    notifyListeners();
  }

  Future<void> setQuality(int q) async {
    quality = q.clamp(0, 2);
    _save();
    notifyListeners();
  }

  Future<void> setFps(int fps) async {
    fpsTarget = fps;
    _save();
    notifyListeners();
    await Display.setFps(fps);
  }
}
