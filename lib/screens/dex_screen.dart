import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../models.dart';
import '../state.dart';

class DexScreen extends StatelessWidget {
  final GameState state;
  const DexScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final total = kFish.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF124060), Color(0xFF0B2B45)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Text('📖', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Buku Ikan',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('${state.dexCount} / $total spesies tertangkap',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9FC3DB))),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 80,
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : state.dexCount / total,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF0A2238),
                    color: const Color(0xFFFFC857),
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final loc in kLocations) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            child: Text('${loc.emoji} ${loc.name.toUpperCase()}',
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7FA9C6))),
          ),
          for (final f in kFish.where((f) => f.locationIds.contains(loc.id)))
            _FishCard(fish: f, entry: state.dex[f.id]),
        ],
      ],
    );
  }
}

class _FishCard extends StatelessWidget {
  final FishSpecies fish;
  final DexEntry? entry;
  const _FishCard({required this.fish, required this.entry});

  @override
  Widget build(BuildContext context) {
    final found = (entry?.count ?? 0) > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0E2A44),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fish.rarity.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fish.rarity.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(found ? fish.emoji : '❔',
                style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(found ? fish.name : '???',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: found ? Colors.white : Colors.white54)),
                const SizedBox(height: 2),
                Text(
                    '${fish.rarity.label} • Lv ${fish.minLevel}+ • ${fish.minWeight}–${fish.maxWeight} kg',
                    style: TextStyle(
                        fontSize: 11, color: fish.rarity.color)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('×${entry?.count ?? 0}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold)),
              if (found)
                Text('${entry!.maxWeight.toStringAsFixed(2)} kg',
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF7FA9C6))),
            ],
          ),
        ],
      ),
    );
  }
}
