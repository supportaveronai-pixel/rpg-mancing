import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Data kustomisasi karakter pemancing.
class CharacterStyle {
  int face; // warna/ bentuk muka 0..3
  int expression; // ekspresi 0..4
  int hair; // rambut 0..4
  int shirt; // baju 0..4
  int pants; // celana 0..3
  int shoes; // sepatu 0..4

  CharacterStyle({
    this.face = 0,
    this.expression = 0,
    this.hair = 0,
    this.shirt = 0,
    this.pants = 0,
    this.shoes = 0,
  });

  CharacterStyle copyWith({
    int? face,
    int? expression,
    int? hair,
    int? shirt,
    int? pants,
    int? shoes,
  }) =>
      CharacterStyle(
        face: face ?? this.face,
        expression: expression ?? this.expression,
        hair: hair ?? this.hair,
        shirt: shirt ?? this.shirt,
        pants: pants ?? this.pants,
        shoes: shoes ?? this.shoes,
      );

  Map<String, dynamic> toJson() => {
        'face': face,
        'expression': expression,
        'hair': hair,
        'shirt': shirt,
        'pants': pants,
        'shoes': shoes,
      };

  factory CharacterStyle.fromJson(Map<String, dynamic> j) => CharacterStyle(
        face: (j['face'] ?? 0) as int,
        expression: (j['expression'] ?? 0) as int,
        hair: (j['hair'] ?? 0) as int,
        shirt: (j['shirt'] ?? 0) as int,
        pants: (j['pants'] ?? 0) as int,
        shoes: (j['shoes'] ?? 0) as int,
      );
}

const List<String> kFaceLabels = ['Cerah', 'Sawo', 'Coklat', 'Gelap'];
const List<Color> kFaceColors = [
  Color(0xFFFFD9B8),
  Color(0xFFF0B98C),
  Color(0xFFC88A5A),
  Color(0xFF8D5A3B),
];

const List<String> kExpressionLabels = ['Senyum', 'Ceria', 'Serius', 'Kaget', 'Marah'];

const List<String> kHairLabels = [
  'Pendek Hitam',
  'Cepak Pirang',
  'Jambul Merah',
  'Panjang Coklat',
  'Ala Punk',
];
const List<Color> kHairColors = [
  Color(0xFF1F1A17),
  Color(0xFFE8C25B),
  Color(0xFFD9534F),
  Color(0xFF6B4226),
  Color(0xFF3D8BFF),
];

const List<String> kShirtLabels = [
  'Kaos Biru',
  'Kaos Hijau',
  'Jaket Oranye',
  'Kaos Loreng',
  'Tank Merah',
];
const List<Color> kShirtColors = [
  Color(0xFF2E86DE),
  Color(0xFF27AE60),
  Color(0xFFE67E22),
  Color(0xFF34495E),
  Color(0xFFE74C3C),
];

const List<String> kPantsLabels = [
  'Celana Pendek',
  'Jeans Panjang',
  'Cargo Hijau',
  'Krem Santai',
];
const List<Color> kPantsColors = [
  Color(0xFF34495E),
  Color(0xFF2C5F8A),
  Color(0xFF4E6E3A),
  Color(0xFFC9B48A),
];
const List<bool> kPantsShort = [true, false, false, false];

const List<String> kShoesLabels = [
  'Sandal',
  'Sneakers Putih',
  'Boot Coklat',
  'Lari Merah',
  'Kuning',
];
const List<Color> kShoesColors = [
  Color(0xFF8E5A32),
  Color(0xFFF2F3F4),
  Color(0xFF6E4425),
  Color(0xFFD63031),
  Color(0xFFF1C40F),
];

/// Avatar karakter yang digambar dengan CustomPainter (tanpa aset gambar).
class CharacterAvatar extends StatelessWidget {
  final CharacterStyle style;
  final double size;

  const CharacterAvatar({super.key, required this.style, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.55,
      child: CustomPaint(painter: _CharacterPainter(style)),
    );
  }
}

class _CharacterPainter extends CustomPainter {
  final CharacterStyle s;
  _CharacterPainter(this.s);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    canvas.save();
    canvas.scale(scale, scale);

    final skin = kFaceColors[s.face.clamp(0, kFaceColors.length - 1)];
    final skinShadow = Color.lerp(skin, Colors.black, 0.18)!;
    final hairColor = kHairColors[s.hair.clamp(0, kHairColors.length - 1)];
    final shirtColor = kShirtColors[s.shirt.clamp(0, kShirtColors.length - 1)];
    final pantsColor = kPantsColors[s.pants.clamp(0, kPantsColors.length - 1)];
    final shoesColor = kShoesColors[s.shoes.clamp(0, kShoesColors.length - 1)];
    final p = Paint()..style = PaintingStyle.fill;

    // ---- rambut belakang (panjang / punk) ----
    if (s.hair == 3) {
      p.color = hairColor;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(46, 34, 108, 150), const Radius.circular(46)),
          p);
    }

    // ---- kaki ----
    // celana pendek -> paha terlihat
    final short = kPantsShort[s.pants.clamp(0, kPantsShort.length - 1)];
    p.color = skinShadow;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(72, 250, 20, short ? 66 : 20.0),
            const Radius.circular(8)),
        p);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(108, 250, 20, short ? 66 : 20.0),
            const Radius.circular(8)),
        p);

    // celana / rok bawah
    p.color = pantsColor;
    if (short) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(62, 224, 76, 46), const Radius.circular(12)),
          p);
    } else {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(66, 226, 30, 96), const Radius.circular(10)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(104, 226, 30, 96), const Radius.circular(10)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(62, 222, 76, 30), const Radius.circular(10)),
          p);
    }

    // ---- sepatu ----
    _drawShoe(canvas, 74, 318, shoesColor, skin);
    _drawShoe(canvas, 108, 318, shoesColor, skin);

    // ---- tangan ----
    p.color = skin;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(34, 132, 18, 74), const Radius.circular(10)),
        p);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(148, 132, 18, 74), const Radius.circular(10)),
        p);
    // lengan baju (sleeve) sesuai baju
    p.color = shirtColor;
    if (s.shirt != 4) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(32, 124, 24, 34), const Radius.circular(10)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(144, 124, 24, 34), const Radius.circular(10)),
          p);
    }
    // telapak tangan
    p.color = skin;
    canvas.drawCircle(const Offset(43, 208), 11, p);
    canvas.drawCircle(const Offset(157, 208), 11, p);

    // ---- leher ----
    p.color = skinShadow;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(88, 104, 24, 24), const Radius.circular(8)),
        p);

    // ---- badan / baju ----
    final torso = RRect.fromRectAndRadius(
        const Rect.fromLTWH(56, 118, 88, 112), const Radius.circular(20));
    p.color = shirtColor;
    canvas.drawRRect(torso, p);

    if (s.shirt == 3) {
      // kaos loreng
      final c2 = Paint()..color = const Color(0xFF1F2933);
      canvas.save();
      canvas.clipRRect(torso);
      for (var i = 0; i < 5; i++) {
        c2.color = i.isEven ? const Color(0xFF1F2933) : shirtColor;
        canvas.drawRect(Rect.fromLTWH(46, 120 + i * 24, 110, 10), c2);
      }
      canvas.restore();
    }
    if (s.shirt == 2) {
      // jaket oranye: garis depan & kerah
      final line = Paint()
        ..color = const Color(0xFF8C4A0E)
        ..strokeWidth = 4;
      canvas.drawLine(const Offset(100, 124), const Offset(100, 226), line);
      p.color = const Color(0xFFB85C10);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(80, 118, 16, 26), const Radius.circular(6)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(104, 118, 16, 26), const Radius.circular(6)),
          p);
    }
    if (s.shirt == 4) {
      // tank top: bahu terbuka
      p.color = skin;
      canvas.drawCircle(const Offset(60, 132), 12, p);
      canvas.drawCircle(const Offset(140, 132), 12, p);
      p.color = shirtColor;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(72, 118, 56, 112), const Radius.circular(14)),
          p);
    }
    // logo kecil di kaos
    if (s.shirt == 0 || s.shirt == 1) {
      p.color = Colors.white.withValues(alpha: 0.85);
      canvas.drawCircle(const Offset(100, 164), 12, p);
      p.color = shirtColor;
      canvas.drawCircle(const Offset(100, 164), 7, p);
    }

    // ---- kepala ----
    final headCenter = const Offset(100, 72);
    final headRect = Rect.fromCenter(center: headCenter, width: 84, height: 88);
    p.color = skin;
    canvas.drawOval(headRect, p);
    // telinga
    canvas.drawCircle(const Offset(57, 76), 8, p);
    canvas.drawCircle(const Offset(143, 76), 8, p);

    // ---- rambut depan ----
    _drawHair(canvas, hairColor, skin);

    // ---- ekspresi ----
    _drawFace(canvas, skin);

    canvas.restore();
  }

  void _drawShoe(Canvas canvas, double x, double y, Color color, Color skin) {
    final p = Paint()..color = color;
    if (s.shoes == 0) {
      // sandal jepit: telapak + tali
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, y + 14, 26, 8),
              const Radius.circular(4)),
          p);
      final strap = Paint()
        ..color = color
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
          Rect.fromLTWH(x - 2, y, 22, 20), 3.3, 2.6, false, strap);
      // kaki terlihat
      canvas.drawCircle(Offset(x + 9, y + 6), 8, Paint()..color = skin);
    } else if (s.shoes == 2) {
      // boot
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 4, y - 8, 26, 22), const Radius.circular(5)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 6, y + 8, 30, 12), const Radius.circular(6)),
          p);
      canvas.drawRect(
          Rect.fromLTWH(x - 6, y + 19, 30, 4), Paint()..color = Colors.black54);
    } else {
      // sneakers/lari
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 5, y + 4, 28, 16), const Radius.circular(8)),
          p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 5, y + 17, 28, 5), const Radius.circular(3)),
          Paint()..color = Colors.white70);
      if (s.shoes == 1) {
        canvas.drawLine(Offset(x, y + 10), Offset(x + 16, y + 6),
            Paint()..color = Colors.black26..strokeWidth = 2);
      }
    }
  }

  void _drawHair(Canvas canvas, Color hairColor, Color skin) {
    final p = Paint()..color = hairColor;
    switch (s.hair) {
      case 0: // pendek hitam
        canvas.drawArc(
            const Rect.fromLTWH(54, 26, 92, 78), pi, pi, true, p);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(56, 56, 14, 24), const Radius.circular(6)),
            p);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(130, 56, 14, 24), const Radius.circular(6)),
            p);
        break;
      case 1: // cepak pirang
        canvas.drawArc(
            const Rect.fromLTWH(58, 32, 84, 62), pi, pi, true, p);
        for (var i = 0; i < 5; i++) {
          final x = 72.0 + i * 14;
          canvas.drawPath(
              Path()
                ..moveTo(x, 44)
                ..lineTo(x + 6, 26)
                ..lineTo(x + 12, 44)
                ..close(),
              p);
        }
        break;
      case 2: // jambul merah
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(88, 8, 24, 44), const Radius.circular(12)),
            p);
        canvas.drawArc(
            const Rect.fromLTWH(58, 34, 84, 56), pi, pi, true, p);
        break;
      case 3: // panjang coklat
        canvas.drawArc(
            const Rect.fromLTWH(50, 22, 100, 80), pi, pi, true, p);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(44, 48, 20, 118), const Radius.circular(10)),
            p);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(136, 48, 20, 118), const Radius.circular(10)),
            p);
        break;
      case 4: // punk biru
        canvas.drawArc(
            const Rect.fromLTWH(56, 30, 88, 68), pi, pi, true, p);
        for (var i = 0; i < 4; i++) {
          final x = 62.0 + i * 22;
          canvas.drawPath(
              Path()
                ..moveTo(x, 46)
                ..lineTo(x + 4, 14)
                ..lineTo(x + 14, 42)
                ..close(),
              p);
        }
        break;
    }
  }

  void _drawFace(Canvas canvas, Color skin) {
    final dark = Paint()..color = const Color(0xFF20140C);
    final white = Paint()..color = Colors.white;
    final blue = Paint()..color = const Color(0xFF1B3C59);

    // alis default
    final brow = Paint()
      ..color = const Color(0xFF2B1B10)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    switch (s.expression) {
      case 0: // senyum
        canvas.drawArc(const Rect.fromLTWH(79, 62, 14, 10), pi, pi, true, dark);
        canvas.drawArc(const Rect.fromLTWH(107, 62, 14, 10), pi, pi, true, dark);
        canvas.drawArc(
            const Rect.fromLTWH(84, 86, 32, 18), 0.15, pi - 0.3, false,
            Paint()
              ..color = const Color(0xFF7A3B25)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..strokeCap = StrokeCap.round);
        break;
      case 1: // ceria (mata bintang + mulut terbuka)
        canvas.drawCircle(const Offset(86, 68), 8, white);
        canvas.drawCircle(const Offset(86, 68), 4, blue);
        canvas.drawCircle(const Offset(114, 68), 8, white);
        canvas.drawCircle(const Offset(114, 68), 4, blue);
        canvas.drawArc(Rect.fromLTWH(80, 84, 40, 34), 0, pi, true, dark);
        canvas.drawArc(
            const Rect.fromLTWH(88, 96, 24, 14), 0, pi, true,
            Paint()..color = const Color(0xFFE57373));
        break;
      case 2: // serius
        canvas.drawLine(const Offset(78, 58), const Offset(94, 60), brow);
        canvas.drawLine(const Offset(122, 58), const Offset(106, 60), brow);
        canvas.drawCircle(const Offset(87, 70), 4, dark);
        canvas.drawCircle(const Offset(113, 70), 4, dark);
        canvas.drawLine(
            const Offset(86, 94),
            const Offset(114, 94),
            Paint()
              ..color = const Color(0xFF7A3B25)
              ..strokeWidth = 4
              ..strokeCap = StrokeCap.round);
        break;
      case 3: // kaget
        canvas.drawLine(const Offset(78, 54), const Offset(94, 50), brow);
        canvas.drawLine(const Offset(122, 54), const Offset(106, 50), brow);
        canvas.drawCircle(const Offset(86, 70), 9, white);
        canvas.drawCircle(const Offset(86, 70), 3.5, dark);
        canvas.drawCircle(const Offset(114, 70), 9, white);
        canvas.drawCircle(const Offset(114, 70), 3.5, dark);
        canvas.drawOval(
            const Rect.fromLTWH(90, 88, 20, 22), Paint()..color = const Color(0xFF5A2A1A));
        break;
      case 4: // marah
        canvas.drawLine(const Offset(78, 54), const Offset(95, 62), brow);
        canvas.drawLine(const Offset(122, 54), const Offset(105, 62), brow);
        canvas.drawCircle(const Offset(87, 70), 4, dark);
        canvas.drawCircle(const Offset(113, 70), 4, dark);
        canvas.drawArc(
            const Rect.fromLTWH(84, 90, 32, 16), pi + 0.2, pi - 0.4, false,
            Paint()
              ..color = const Color(0xFF7A3B25)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CharacterPainter oldDelegate) =>
      oldDelegate.s.face != s.face ||
      oldDelegate.s.expression != s.expression ||
      oldDelegate.s.hair != s.hair ||
      oldDelegate.s.shirt != s.shirt ||
      oldDelegate.s.pants != s.pants ||
      oldDelegate.s.shoes != s.shoes;
}
