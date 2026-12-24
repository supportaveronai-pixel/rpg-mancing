import 'package:material_ui/material_ui.dart';

import '../character.dart';
import '../main.dart';
import '../state.dart';

class ProfileScreen extends StatefulWidget {
  final GameState state;
  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submitRename(GameState state) {
    final v = _nameCtrl.text.trim();
    if (v.length < 3 || v.length > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama harus 3–20 karakter')));
      return;
    }
    if (state.canFreeRename) {
      state.renameFree(v);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 Nama berhasil diganti (gratis 1x)')));
    } else {
      state.requestName(v);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('📨 Request nama dikirim — menunggu persetujuan admin')));
    }
    _nameCtrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF124060), Color(0xFF0B2B45)]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF173F5C),
                  shape: BoxShape.circle,
                ),
                child: CharacterAvatar(style: state.character, size: 38),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text('Guest ID: ${state.guestId}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9FC3DB))),
                    Text('Mode tamu — progres tersimpan di perangkat ini',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF7FA9C6))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _stat('Level', '${state.level}', '⭐')),
            const SizedBox(width: 8),
            Expanded(child: _stat('Total Tangkapan', '${state.totalCaught}', '🐟')),
            const SizedBox(width: 8),
            Expanded(
                child: _stat('Terbesar',
                    '${state.biggestCatch.toStringAsFixed(2)} kg', '🏆')),
          ],
        ),
        const SizedBox(height: 18),
        _sectionTitle('PENGATURAN GRAFIS'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E2A44),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1D4566)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kualitas Grafis',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final q in const [
                    (0, 'Rendah', '⚡'),
                    (1, 'Sedang', '⚖️'),
                    (2, 'Tinggi', '✨')
                  ])
                    ChoiceChip(
                      selected: state.quality == q.$1,
                      onSelected: (_) => state.setQuality(q.$1),
                      label: Text('${q.$3} ${q.$2}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Target FPS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in const [60, 90, 120])
                    ChoiceChip(
                      selected: state.fpsTarget == f,
                      onSelected: (_) async {
                        await state.setFps(f);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  'Target $f FPS diterapkan (jika didukung layar)')));
                        }
                      },
                      label: Text('$f FPS',
                          style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                  'Kualitas grafis memengaruhi detail animasi air & efek. Target FPS menyesuaikan refresh-rate layar pada perangkat yang mendukung (60/90/120 Hz).',
                  style: TextStyle(fontSize: 10, color: Color(0xFF7FA9C6))),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _sectionTitle(state.canFreeRename
            ? 'GANTI NAMA (GRATIS 1×)'
            : 'REQUEST GANTI NAMA'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E2A44),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1D4566)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.canFreeRename
                    ? 'Kamu punya 1× ganti nama gratis. Setelah itu ganti nama lewat request ke admin.'
                    : 'Ganti nama gratis sudah terpakai. Ajukan nama baru — admin akan meninjau permintaanmu.',
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF9FC3DB)),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameCtrl,
                      maxLength: 20,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Nama baru (3–20 karakter)',
                        filled: true,
                        fillColor: const Color(0xFF0A2238),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: kAccent,
                        foregroundColor: const Color(0xFF062018)),
                    onPressed: () => _submitRename(state),
                    child: Text(state.canFreeRename ? 'Ganti' : 'Request'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (state.requests.isNotEmpty) ...[
          const SizedBox(height: 18),
          _sectionTitle('RIWAYAT REQUEST NAMA'),
          const SizedBox(height: 8),
          for (var i = 0; i < state.requests.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0E2A44),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1D4566)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.requests[i].requestedName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(
                            '${_fmtDate(state.requests[i].at)} • ${state.requests[i].status == 'pending' ? '⏳ Menunggu persetujuan' : '✅ Disetujui'}',
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF9FC3DB))),
                      ],
                    ),
                  ),
                  if (state.requests[i].status == 'pending')
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact),
                      onPressed: () => state.applyRequest(i),
                      child: const Text('Setujui (demo admin)',
                          style: TextStyle(fontSize: 11)),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
          color: Color(0xFF7FA9C6)));

  Widget _stat(String label, String value, String emoji) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0E2A44),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1D4566)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.bold)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 10, color: Color(0xFF7FA9C6))),
          ],
        ),
      );
}
