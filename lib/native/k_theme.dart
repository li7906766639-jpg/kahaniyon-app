// Kahaniyon native screens: rang, text styles, coin, cover art.
// Rang index.html ke CSS se liye gaye hain (dark aur light dono).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'k_data.dart';
import 'k_state.dart';

const String kSerif = 'serif'; // index.html me "Yatra One" hai; Flutter me abhi serif.

/// DHYAN: KC ke getters const nahi hote, isliye KC.* ko kisi `const` ke andar mat likhna.
class KC {
  static bool get _l => KState.i.light;

  static Color get bg => _l ? const Color(0xFFF6F3EE) : const Color(0xFF0D0D0F);
  static Color get surface => _l ? const Color(0xFFFFFFFF) : const Color(0xFF19191C);
  static Color get surface2 => _l ? const Color(0xFFEBE8E2) : const Color(0xFF23262D);
  static Color get line => _l ? const Color(0xFFDCD7CF) : const Color(0xFF2A2A2F);
  static Color get text => _l ? const Color(0xFF1B1A19) : const Color(0xFFF5F2EE);
  static Color get muted => _l ? const Color(0xFF6C6862) : const Color(0xFF8D8B89);
  static Color get bar => _l ? const Color(0xFFFFFFFF) : const Color(0xFF111114);
  static Color get ai => _l ? const Color(0xFFE6E9EF) : const Color(0xFF242830);
  static Color get aiText => _l ? const Color(0xFF1B1A19) : const Color(0xFFF1EEEA);
  static Color get em => _l ? const Color(0xFF5D6270) : const Color(0xFFA9AEBB);
  static Color get gold => _l ? const Color(0xFF8A5D00) : const Color(0xFFE7C26B);
  static Color get menuBg => _l ? const Color(0xFFFFFFFF) : const Color(0xFF1C1C20);

  static const Color red = Color(0xFFE5322D);
  static const Color redDim = Color(0xFF7A1F1D);
  static const Color pink = Color(0xFFFF4D8D);
  static const Color amber = Color(0xFFF5B300);
}

Color op(Color c, double o) => c.withOpacity(o);

TextStyle kts(
  double size, {
  FontWeight w = FontWeight.w400,
  Color? c,
  double? h,
  double? ls,
  String? font,
  FontStyle? style,
}) {
  return TextStyle(
    fontSize: size,
    fontWeight: w,
    color: c ?? KC.text,
    height: h,
    letterSpacing: ls,
    fontFamily: font,
    fontStyle: style,
  );
}

String fmtN(int n) {
  if (n >= 1000000) {
    final String s = (n / 1000000).toStringAsFixed(1);
    return '${s.endsWith('.0') ? s.substring(0, s.length - 2) : s}M';
  }
  if (n >= 1000) {
    final String s = (n / 1000).toStringAsFixed(1);
    return '${s.endsWith('.0') ? s.substring(0, s.length - 2) : s}K';
  }
  return '$n';
}

/// Indian style ginti: 1452 -> 1,452 ; 123456 -> 1,23,456
String fmtC(int n) {
  final String s = n.abs().toString();
  String out;
  if (s.length <= 3) {
    out = s;
  } else {
    final String last3 = s.substring(s.length - 3);
    String rest = s.substring(0, s.length - 3);
    final List<String> parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  return n < 0 ? '-$out' : out;
}

/// Naam se rang (index.html ke avColor jaisa: hsl(h 62% 48%)).
Color avColor(String name) {
  int h = 0;
  final String n = name.isEmpty ? 'U' : name;
  for (final int c in n.runes) {
    h = (h * 31 + c) % 360;
  }
  return HSLColor.fromAHSL(1, h.toDouble(), 0.62, 0.48).toColor();
}

// ---------------------------------------------------------------------------
// Narration: *aise likha* hissa italic + dhundhla (em) rang me.
// index.html ke fmt() jaisa hi niyam.
// ---------------------------------------------------------------------------
List<String> _splitKeep(String t) {
  final List<String> out = <String>[];
  int last = 0;
  for (final RegExpMatch m in RegExp(r'\n\s*\n').allMatches(t)) {
    out.add(t.substring(last, m.start));
    out.add(t.substring(m.start, m.end));
    last = m.end;
  }
  out.add(t.substring(last));
  return out;
}

List<InlineSpan> narrSpans(String raw, TextStyle base, Color emColor) {
  final String t = raw.trim().replaceAll(RegExp(r'\*{2,}'), '*');
  final List<String> parts = _splitKeep(t);
  final List<InlineSpan> spans = <InlineSpan>[];
  for (int i = 0; i < parts.length; i++) {
    String p = parts[i];
    if (i.isOdd || !p.contains('*')) {
      spans.add(TextSpan(text: p));
      continue;
    }
    final int stars = p.split('*').length - 1;
    if (stars.isOdd) {
      if (p.endsWith('*')) {
        if (p.startsWith('*')) {
          p = p.substring(0, p.length - 1).replaceAll(RegExp(r'\s+$'), '');
        } else {
          p = '*$p';
        }
      } else {
        p = '$p*';
      }
    }
    int last = 0;
    for (final RegExpMatch m in RegExp(r'\*([^*]+)\*').allMatches(p)) {
      if (m.start > last) spans.add(TextSpan(text: p.substring(last, m.start)));
      spans.add(TextSpan(
        text: m.group(1),
        style: base.copyWith(fontStyle: FontStyle.italic, color: emColor),
      ));
      last = m.end;
    }
    if (last < p.length) spans.add(TextSpan(text: p.substring(last)));
  }
  return spans;
}

// ---------------------------------------------------------------------------
// Gold coin (index.html ka round "k" coin)
// ---------------------------------------------------------------------------
class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFF0A0), Color(0xFFF7B500), Color(0xFFC27400)],
          stops: <double>[0.0, 0.55, 1.0],
        ).createShader(rect),
    );
    // dotted ring
    final Paint dot = Paint()..color = const Color(0xE6FFF3B0);
    final double dr = math.max(0.6, size.width * 0.02);
    for (int k = 0; k < 28; k++) {
      final double a = (math.pi * 2) * k / 28;
      canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r * 0.9, c.dy + math.sin(a) * r * 0.9),
        dr,
        dot,
      );
    }
    // inner face
    final double ri = r * 0.82;
    canvas.drawCircle(
      c,
      ri,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFD04A), Color(0xFFF2A400)],
        ).createShader(Rect.fromCircle(center: c, radius: ri)),
    );
    canvas.drawCircle(
      c,
      ri,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, size.width * 0.035)
        ..color = const Color(0x73B86A00),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HexCoin extends StatelessWidget {
  const HexCoin({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CoinPainter(),
        child: Center(
          child: Text(
            'k',
            style: TextStyle(
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF5A3300),
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cover art: gradient + halka symbol (index.html ke SYM jaisa)
// ---------------------------------------------------------------------------
class _SymPainter extends CustomPainter {
  _SymPainter(this.sym, this.color);
  final String sym;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;
    switch (sym) {
      case 'crown':
        final Path crownPath = Path()
          ..moveTo(14, 72)
          ..lineTo(20, 34)
          ..lineTo(38, 54)
          ..lineTo(50, 24)
          ..lineTo(62, 54)
          ..lineTo(80, 34)
          ..lineTo(86, 72)
          ..close();
        canvas.drawPath(crownPath, p);
        canvas.drawLine(const Offset(14, 82), const Offset(86, 82), p);
        break;
      case 'arch':
        final Path archA = Path()
          ..moveTo(24, 90)
          ..lineTo(24, 46)
          ..arcToPoint(const Offset(76, 46), radius: const Radius.circular(26), clockwise: true)
          ..lineTo(76, 90)
          ..close();
        canvas.drawPath(archA, p);
        final Path archB = Path()
          ..moveTo(38, 90)
          ..lineTo(38, 52)
          ..arcToPoint(const Offset(62, 52), radius: const Radius.circular(12), clockwise: true)
          ..lineTo(62, 90);
        canvas.drawPath(archB, p);
        canvas.drawLine(const Offset(50, 10), const Offset(50, 20), p);
        break;
      case 'paper':
        canvas.drawRect(Rect.fromLTWH(27, 12, 46, 76), p);
        canvas.drawLine(const Offset(37, 32), const Offset(63, 32), p);
        canvas.drawLine(const Offset(37, 45), const Offset(63, 45), p);
        canvas.drawLine(const Offset(37, 58), const Offset(63, 58), p);
        canvas.drawLine(const Offset(37, 71), const Offset(51, 71), p);
        break;
      case 'eye':
        final Path eyePath = Path()
          ..moveTo(8, 50)
          ..quadraticBezierTo(50, 12, 92, 50)
          ..quadraticBezierTo(50, 88, 8, 50)
          ..close();
        canvas.drawPath(eyePath, p);
        canvas.drawCircle(const Offset(50, 50), 12, p);
        break;
      default: // 'pin' (dil)
        final Path heartPath = Path()
          ..moveTo(50, 90)
          ..cubicTo(18, 62, 14, 40, 30, 28)
          ..cubicTo(40, 21, 50, 28, 50, 36)
          ..cubicTo(50, 28, 60, 21, 70, 28)
          ..cubicTo(86, 40, 82, 62, 50, 90)
          ..close();
        canvas.drawPath(heartPath, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SymPainter old) => old.sym != sym || old.color != color;
}

class StoryCover extends StatelessWidget {
  const StoryCover({
    super.key,
    required this.s,
    this.radius = 16,
    this.circle = false,
    this.avatar = false,
    this.borderColor,
    this.borderWidth = 0,
    this.child,
  });

  final KStory s;
  final double radius;
  final bool circle;
  final bool avatar; // chhota gol/avatar: symbol thoda gehra
  final Color? borderColor;
  final double borderWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Widget art = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-0.26, -1),
              end: const Alignment(0.26, 1),
              colors: <Color>[s.c1, s.c2],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.5, -1),
              radius: 1.0,
              colors: <Color>[op(s.glow, 0.38), op(s.glow, 0.0)],
            ),
          ),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints bc) {
              final double w = bc.maxWidth;
              final double h = bc.maxHeight;
              final double side = w * (avatar ? 0.70 : 0.78);
              return Stack(
                children: <Widget>[
                  Positioned(
                    left: w * (avatar ? 0.15 : 0.11),
                    top: h * (avatar ? 0.15 : 0.22),
                    width: side,
                    height: side,
                    child: CustomPaint(
                      painter: _SymPainter(s.sym, op(s.glow, avatar ? 0.5 : 0.22)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (child != null) Positioned.fill(child: child!),
      ],
    );

    if (circle) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: borderWidth > 0
              ? Border.all(color: borderColor ?? Colors.transparent, width: borderWidth)
              : null,
        ),
        child: ClipOval(child: art),
      );
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: art);
  }
}

class CoverTitle extends StatelessWidget {
  const CoverTitle(
    this.s, {
    super.key,
    this.titleSize = 22,
    this.subSize = 12,
    this.pushSub = false,
    this.maxSubWidth,
  });

  final KStory s;
  final double titleSize;
  final double subSize;
  final bool pushSub; // sub neeche chipka do
  final double? maxSubWidth;

  @override
  Widget build(BuildContext context) {
    final Widget sub = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxSubWidth ?? double.infinity),
      child: Text(
        s.sub,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: kts(subSize, c: const Color(0xCCFFFFFF)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          s.title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: kts(titleSize, c: const Color(0xFFE7C26B), h: 1.02, font: kSerif),
        ),
        if (pushSub) const Spacer() else SizedBox(height: subSize >= 16 ? 10 : 6),
        sub,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tarikh / samay ke chhote helpers (sheets aur account me kaam aate hain)
// ---------------------------------------------------------------------------
const List<String> _kWd = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _kMon = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const List<String> _kMonFull = <String>[
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String two(int n) => n < 10 ? '0$n' : '$n';

String _hm(DateTime d) {
  final int h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h12:${two(d.minute)} ${d.hour >= 12 ? 'PM' : 'AM'}';
}

/// Jaise: Mon, 09 Nov 2026 · 7:45 PM
String fmtWhen(DateTime d) => '${_kWd[d.weekday - 1]}, ${two(d.day)} ${_kMon[d.month - 1]} ${d.year} \u00B7 ${_hm(d)}';

/// Jaise: 9 Nov 2026, 7:45 PM
String fmtJoined(DateTime d) => '${d.day} ${_kMon[d.month - 1]} ${d.year}, ${_hm(d)}';

/// Jaise: November 2026
String monthFull(DateTime d) => '${_kMonFull[d.month - 1]} ${d.year}';

/// Jaise: 9 Nov
String fmtDayMon(DateTime d) => '${d.day} ${_kMon[d.month - 1]}';
