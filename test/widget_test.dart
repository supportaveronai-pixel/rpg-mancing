import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rpg_mancing/data.dart';
import 'package:rpg_mancing/state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('guest dibuat otomatis dan ganti nama gratis hanya sekali', () async {
    SharedPreferences.setMockInitialValues({});
    final s = GameState();
    await s.load();
    expect(s.guestId.startsWith('G-'), isTrue);
    expect(s.name.startsWith('Pemancing'), isTrue);
    expect(s.canFreeRename, isTrue);

    expect(s.renameFree('PemancingHandal'), isTrue);
    expect(s.name, 'PemancingHandal');
    expect(s.canFreeRename, isFalse);
    expect(s.renameFree('NamaLain'), isFalse);

    s.requestName('NamaBaru');
    expect(s.requests.length, 1);
    s.applyRequest(0);
    expect(s.name, 'NamaBaru');
  });

  test('tangkapan menambah koin, xp, dan buku ikan', () async {
    SharedPreferences.setMockInitialValues({});
    final s = GameState();
    await s.load();
    final before = s.coins;
    final fish = fishById('lele');
    final (price, xp, _) = s.registerCatch(fish, 1.5);
    expect(price, greaterThan(0));
    expect(xp, greaterThan(0));
    expect(s.coins, before + price);
    expect(s.totalCaught, 1);
    expect(s.dex['lele']!.count, 1);
    expect(s.dex['lele']!.maxWeight, 1.5);
  });

  test('beli pancing mengurangi koin dan bisa dipakai', () async {
    SharedPreferences.setMockInitialValues({});
    final s = GameState();
    await s.load();
    s.coins = 1000;
    final rod = rodById('karbon');
    s.buyRod(rod);
    expect(s.ownsRod('karbon'), isTrue);
    expect(s.coins, 1000 - rod.price);
    s.equipRod(rod);
    expect(s.rodId, 'karbon');
  });
}
