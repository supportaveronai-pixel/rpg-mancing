import 'package:material_ui/material_ui.dart';

import '../character.dart';
import '../main.dart';
import '../state.dart';

class PlayerHeader extends StatelessWidget {
  final GameState state;
  const PlayerHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF124060), Color(0xFF0B2B45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1F5276)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF173F5C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: CharacterAvatar(style: state.character, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('Level ${state.level} • ${state.rod.name}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9FC3DB))),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('🪙 ${state.coins}',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: kGold)),
                  const SizedBox(height: 2),
                  Text('🐟 ${state.totalCaught}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF9FC3DB))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.xpProgress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF0A2238),
                    color: kAccent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${state.xp}/${state.xpNeeded} XP',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9FC3DB))),
            ],
          ),
        ],
      ),
    );
  }
}
