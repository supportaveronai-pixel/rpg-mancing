import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../main.dart';
import '../models.dart';
import '../state.dart';

class ShopScreen extends StatefulWidget {
  final GameState state;
  const ShopScreen({super.key, required this.state});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  bool _rods = true;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0E2A44),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1D4566)),
            ),
            child: Row(
              children: [
                const Text('💰 Koin:', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 6),
                Text('${state.coins}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: kGold)),
                const Spacer(),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                      visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: true, label: Text('🎣 Pancingan')),
                    ButtonSegment(value: false, label: Text('🪱 Umpan')),
                  ],
                  selected: {_rods},
                  onSelectionChanged: (s) => setState(() => _rods = s.first),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _rods
              ? ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: kRods.length,
                  itemBuilder: (_, i) =>
                      _RodCard(state: state, rod: kRods[i]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: kBaits.length,
                  itemBuilder: (_, i) =>
                      _BaitCard(state: state, bait: kBaits[i]),
                ),
        ),
      ],
    );
  }
}

class _RodCard extends StatelessWidget {
  final GameState state;
  final Rod rod;
  const _RodCard({required this.state, required this.rod});

  @override
  Widget build(BuildContext context) {
    final owned = state.ownsRod(rod.id);
    final equipped = state.rodId == rod.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0E2A44),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: equipped ? kAccent : const Color(0xFF1D4566)),
      ),
      child: Row(
        children: [
          Text(rod.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rod.name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
                Text(rod.desc,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9FC3DB))),
                const SizedBox(height: 4),
                Text(
                    'Kekuatan ${rod.strength} • Kecepatan ${rod.speed} • Keberuntungan ${rod.luck}',
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF7FA9C6))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (equipped)
            const Chip(
              label: Text('DIPAKAI', style: TextStyle(fontSize: 10)),
              backgroundColor: Color(0x3335D0BA),
              visualDensity: VisualDensity.compact,
            )
          else if (owned)
            OutlinedButton(
              onPressed: () => state.equipRod(rod),
              child: const Text('Pakai', style: TextStyle(fontSize: 12)),
            )
          else
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: state.coins >= rod.price
                      ? kAccent
                      : const Color(0xFF2A3F52),
                  foregroundColor: state.coins >= rod.price
                      ? const Color(0xFF062018)
                      : Colors.white54),
              onPressed: state.coins >= rod.price
                  ? () {
                      state.buyRod(rod);
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${rod.name} dibeli!')));
                    }
                  : null,
              child: Text('🪙 ${rod.price}',
                  style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _BaitCard extends StatelessWidget {
  final GameState state;
  final Bait bait;
  const _BaitCard({required this.state, required this.bait});

  @override
  Widget build(BuildContext context) {
    final count = state.baitCount(bait.id);
    final canBuy = state.coins >= bait.price;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0E2A44),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1D4566)),
      ),
      child: Row(
        children: [
          Text(bait.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${bait.name}  (punya $count)',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
                Text('${bait.desc} • Luck ×${bait.luck}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9FC3DB))),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor:
                    canBuy ? kAccent : const Color(0xFF2A3F52),
                foregroundColor:
                    canBuy ? const Color(0xFF062018) : Colors.white54,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
            onPressed: canBuy ? () => state.buyBait(bait, 1) : null,
            child: Text('🪙 ${bait.price}',
                style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
            onPressed: state.coins >= bait.price * 5
                ? () => state.buyBait(bait, 5)
                : null,
            child: const Text('×5', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
