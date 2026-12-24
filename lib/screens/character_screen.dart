import 'package:material_ui/material_ui.dart';

import '../character.dart';
import '../main.dart';
import '../state.dart';

class CharacterScreen extends StatelessWidget {
  final GameState state;
  const CharacterScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = state.character;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF124060), Color(0xFF0B2B45)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF1F5276)),
          ),
          child: Column(
            children: [
              const Text('PRATINJAU KARAKTER',
                  style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7FA9C6))),
              const SizedBox(height: 4),
              SizedBox(
                height: 208,
                child: CharacterAvatar(style: c, size: 128),
              ),
              const SizedBox(height: 6),
              Text('${kHairLabels[c.hair]} • ${kShirtLabels[c.shirt]}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9FC3DB))),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _section('😊 Ekspresi', kExpressionLabels, c.expression,
                  null, (i) => state.setCharacter(c.copyWith(expression: i))),
              _section('🙂 Muka', kFaceLabels, c.face, kFaceColors,
                  (i) => state.setCharacter(c.copyWith(face: i))),
              _section('💇 Rambut', kHairLabels, c.hair, kHairColors,
                  (i) => state.setCharacter(c.copyWith(hair: i))),
              _section('👕 Baju', kShirtLabels, c.shirt, kShirtColors,
                  (i) => state.setCharacter(c.copyWith(shirt: i))),
              _section('👖 Celana', kPantsLabels, c.pants, kPantsColors,
                  (i) => state.setCharacter(c.copyWith(pants: i))),
              _section('👟 Sepatu', kShoesLabels, c.shoes, kShoesColors,
                  (i) => state.setCharacter(c.copyWith(shoes: i))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(String title, List<String> labels, int selected,
          List<Color>? colors, void Function(int) onPick) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(),
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7FA9C6))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < labels.length; i++)
                  GestureDetector(
                    onTap: () => onPick(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected == i
                            ? kAccent.withValues(alpha: 0.22)
                            : const Color(0xFF0E2A44),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected == i
                              ? kAccent
                              : const Color(0xFF1D4566),
                          width: selected == i ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (colors != null) ...[
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: colors[i],
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white38),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(labels[i],
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected == i
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: selected == i
                                      ? kAccent
                                      : Colors.white)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
}
