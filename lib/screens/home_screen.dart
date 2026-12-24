import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/player_header.dart';
import 'character_screen.dart';
import 'dex_screen.dart';
import 'fishing_screen.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatefulWidget {
  final GameState state;
  const HomeScreen({super.key, required this.state});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pages = [
      _LocationsTab(state: state),
      CharacterScreen(state: state),
      DexScreen(state: state),
      ShopScreen(state: state),
      ProfileScreen(state: state),
    ];
    const titles = ['Mancing', 'Karakter', 'Buku Ikan', 'Toko', 'Profil'];
    const icons = [
      Icons.phishing,
      Icons.face_retouching_natural,
      Icons.menu_book,
      Icons.storefront,
      Icons.person,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('🎣 ', style: TextStyle(fontSize: 20)),
            Text('RPG Mancing • ${titles[_tab]}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: const Color(0xFF0B2238),
        indicatorColor: const Color(0xFF1C4A6B),
        destinations: [
          for (var i = 0; i < pages.length; i++)
            NavigationDestination(icon: Icon(icons[i]), label: titles[i]),
        ],
      ),
    );
  }
}

class _LocationsTab extends StatelessWidget {
  final GameState state;
  const _LocationsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PlayerHeader(state: state),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 6, 20, 6),
          child: Row(
            children: [
              Text('PILIH LOKASI',
                  style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7FA9C6))),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: kLocations.length,
            itemBuilder: (context, i) {
              final loc = kLocations[i];
              final unlocked = state.level >= loc.requiredLevel;
              return _LocationCard(loc: loc, unlocked: unlocked, state: state);
            },
          ),
        ),
      ],
    );
  }
}

class _LocationCard extends StatelessWidget {
  final FishingLocation loc;
  final bool unlocked;
  final GameState state;
  const _LocationCard(
      {required this.loc, required this.unlocked, required this.state});

  @override
  Widget build(BuildContext context) {
    final pool = kFish
        .where((f) => f.locationIds.contains(loc.id) && f.minLevel <= state.level)
        .length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: unlocked
              ? () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => FishingScreen(state: state, location: loc),
                  ));
                }
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          'Butuh Level ${loc.requiredLevel} untuk membuka ${loc.name}')));
                },
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: unlocked
                    ? loc.gradient
                    : [const Color(0xFF2A3F52), const Color(0xFF1B2E40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: unlocked ? Colors.white24 : Colors.white10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(unlocked ? loc.emoji : '🔒',
                        style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(loc.name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(loc.desc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _chip(
                                unlocked
                                    ? 'Level ${loc.requiredLevel}+'
                                    : 'Butuh Level ${loc.requiredLevel}',
                                unlocked
                                    ? const Color(0x3335D0BA)
                                    : const Color(0x33FF5252)),
                            _chip('$pool spesies terbuka',
                                const Color(0x33FFFFFF)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(unlocked ? Icons.chevron_right : Icons.lock_outline,
                      color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      );
}
