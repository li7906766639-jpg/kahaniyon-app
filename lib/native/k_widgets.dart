// Kahaniyon native screens: sab screens me kaam aane wale chhote widgets.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'k_data.dart';
import 'k_state.dart';
import 'k_theme.dart';

/// KState badalte hi screen dobara bane (theme, coins, chats ke liye).
class KListen extends StatelessWidget {
  const KListen({super.key, required this.builder});
  final Widget Function(BuildContext context) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: KState.i,
      builder: (BuildContext c, Widget? child) => builder(c),
    );
  }
}

void kToast(BuildContext context, String msg, {int seconds = 2}) {
  final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(msg), duration: Duration(seconds: seconds)));
}

/// OK / Cancel wala chhota dialog (index.html ka confirm).
Future<bool> kConfirm(BuildContext context, String msg) async {
  final bool? r = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      backgroundColor: KC.menuBg,
      content: Text(msg, style: kts(16, h: 1.4)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Cancel', style: kts(16, c: KC.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text('OK', style: kts(16, w: FontWeight.w700, c: KC.red)),
        ),
      ],
    ),
  );
  return r == true;
}

/// Neeche se khulne wali sheet (index.html ka #sheet).
Future<T?> kSheet<T>(BuildContext context, Widget Function(BuildContext) builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99000000),
    builder: (BuildContext ctx) {
      final double maxH = MediaQuery.of(ctx).size.height * 0.92;
      final double kb = MediaQuery.of(ctx).viewInsets.bottom;
      return KListen(
        builder: (BuildContext c) => Container(
          constraints: BoxConstraints(maxHeight: maxH),
          decoration: BoxDecoration(
            color: KC.bar,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: KC.line)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + kb + MediaQuery.of(ctx).padding.bottom),
            child: builder(ctx),
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------
class IconBtn extends StatelessWidget {
  const IconBtn(
    this.icon, {
    super.key,
    required this.onTap,
    this.size = 26,
    this.box = 42,
    this.color,
    this.bg,
  });
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double box;
  final Color? color;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg ?? Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: box,
          height: box,
          child: Icon(icon, size: size, color: color ?? KC.text),
        ),
      ),
    );
  }
}

class KBtn extends StatelessWidget {
  const KBtn(
    this.label, {
    super.key,
    required this.onTap,
    this.ghost = false,
    this.danger = false,
    this.height = 48,
    this.top = 0,
    this.enabled = true,
  });
  final String label;
  final VoidCallback onTap;
  final bool ghost;
  final bool danger;
  final double height;
  final double top;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    Color bg = KC.red;
    Color fg = Colors.white;
    Border? border;
    if (ghost) {
      bg = KC.surface2;
      fg = KC.text;
    }
    if (danger) {
      bg = Colors.transparent;
      fg = const Color(0xFFFF7A75);
      border = Border.all(color: KC.redDim);
    }
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              width: double.infinity,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: border,
              ),
              child: Text(label, style: kts(17, w: FontWeight.w700, c: fg)),
            ),
          ),
        ),
      ),
    );
  }
}

class PillBtn extends StatelessWidget {
  const PillBtn(this.label, {super.key, this.onTap, this.bg, this.fg});
  final String label;
  final VoidCallback? onTap;
  final Color? bg;
  final Color? fg;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg ?? KC.surface2,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(label, style: kts(14, w: FontWeight.w600, c: fg)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Inputs
// ---------------------------------------------------------------------------
class KField extends StatelessWidget {
  const KField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.keyboard,
    this.obscure = false,
    this.readOnly = false,
    this.onChanged,
  });
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  final bool obscure;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: KC.line),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: kts(14, w: FontWeight.w600)),
          const SizedBox(height: 6),
          SizedBox(
            height: 46,
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              obscureText: obscure,
              readOnly: readOnly,
              onChanged: onChanged,
              style: kts(16),
              cursorColor: KC.gold,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: kts(16, c: KC.muted),
                filled: true,
                fillColor: KC.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                border: b,
                enabledBorder: b,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: KC.gold, width: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class KSearchField extends StatelessWidget {
  const KSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: KC.surface,
        border: Border.all(color: KC.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search, size: 22, color: KC.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              onChanged: onChanged,
              style: kts(17),
              cursorColor: KC.gold,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: kts(17, c: KC.muted),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header (logo + search + coins + profile)
// ---------------------------------------------------------------------------
class IconCirc extends StatelessWidget {
  const IconCirc({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: KC.surface, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: const Color(0xFFCFC4DC)),
      ),
    );
  }
}

class CoinChip extends StatelessWidget {
  const CoinChip({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.fromLTRB(6, 0, 13, 0),
        decoration: BoxDecoration(
          color: KC.surface,
          border: Border.all(color: KC.line),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const HexCoin(size: 28),
            const SizedBox(width: 7),
            Text('${KState.i.coins}', style: kts(16, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class KHeader extends StatelessWidget {
  const KHeader({
    super.key,
    this.home = false,
    this.onSearch,
    required this.onCoins,
    required this.onProfile,
  });
  final bool home;
  final VoidCallback? onSearch;
  final VoidCallback onCoins;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: <Widget>[
          Text.rich(
            TextSpan(
              style: kts(34, font: kSerif, ls: 0.5, h: 1),
              children: <InlineSpan>[
                const TextSpan(text: 'kahaniyon'),
                if (home) const TextSpan(text: '.', style: TextStyle(color: KC.pink)),
              ],
            ),
          ),
          const Spacer(),
          if (home && onSearch != null) ...<Widget>[
            IconCirc(icon: Icons.search, onTap: onSearch!),
            const SizedBox(width: 10),
          ],
          CoinChip(onTap: onCoins),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onProfile,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: KC.gold, width: 2),
              ),
              child: Icon(Icons.person, size: 22, color: KC.gold),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section head
// ---------------------------------------------------------------------------
class SecHead extends StatelessWidget {
  const SecHead(this.title, {super.key, this.link, this.onLink});
  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(title, style: kts(22, w: FontWeight.w700)),
          if (link != null)
            GestureDetector(
              onTap: onLink,
              child: Text(link!, style: kts(13, w: FontWeight.w600, c: KC.pink)),
            ),
        ],
      ),
    );
  }
}

class EmptyText extends StatelessWidget {
  const EmptyText(this.text, {super.key, this.pad = 20});
  final String text;
  final double pad;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 6, pad, 6),
      child: Text(text, style: kts(15, c: KC.muted)),
    );
  }
}

// ---------------------------------------------------------------------------
// Story cards / rows
// ---------------------------------------------------------------------------
class CountBadge extends StatelessWidget {
  const CountBadge(this.n, {super.key});
  final int n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xCC141416),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.chat_bubble_outline, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(fmtN(n), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.s,
    required this.width,
    required this.onTap,
    this.aspect = 3 / 4,
    this.titleSize = 22,
  });
  final KStory s;
  final double width;
  final double aspect;
  final double titleSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int n = KState.i.popOf(s.id);
    return SizedBox(
      width: width,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: aspect,
              child: StoryCover(
                s: s,
                radius: 16,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: CoverTitle(s, titleSize: titleSize, subSize: 12, pushSub: true),
                    ),
                    if (n > 0) Positioned(right: 8, bottom: 8, child: CountBadge(n)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              s.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kts(16, w: FontWeight.w700, h: 1.25),
            ),
            Text(
              s.genre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kts(13.5, c: KC.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class StoryRow extends StatelessWidget {
  const StoryRow({super.key, required this.s, this.rank = 0, required this.onTap});
  final KStory s;
  final int rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: KC.line))),
        child: Row(
          children: <Widget>[
            if (rank > 0) ...<Widget>[
              SizedBox(
                width: 26,
                child: Text(
                  '$rank',
                  textAlign: TextAlign.center,
                  style: kts(26, font: kSerif, c: rank <= 3 ? KC.gold : KC.muted),
                ),
              ),
              const SizedBox(width: 14),
            ],
            SizedBox(width: 70, height: 92, child: StoryCover(s: s, radius: 12)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(s.title, style: kts(18, w: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      if (s.isNew && rank == 0)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: KC.red, borderRadius: BorderRadius.circular(99)),
                          child: const Text('Naya', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                  Text(s.genre, style: kts(13, c: KC.gold)),
                  const SizedBox(height: 2),
                  Text(s.sub, style: kts(14, c: KC.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 14),
            const PillBtn('Chat'),
          ],
        ),
      ),
    );
  }
}

class T10Row extends StatelessWidget {
  const T10Row({super.key, required this.s, required this.n, required this.onTap});
  final KStory s;
  final int n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int pop = KState.i.popOf(s.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 34,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Text(
                    '$n',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 1.5
                        ..color = KC.pink,
                    ),
                  ),
                  Text(
                    '$n',
                    style: const TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: Color(0xFF0D0B12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(width: 50, height: 64, child: StoryCover(s: s, radius: 12, avatar: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: kts(16, w: FontWeight.w600)),
                  Text(
                    pop > 0 ? '${s.genre}, ${fmtN(pop)} chats' : s.genre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kts(13, c: KC.muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: KC.muted),
          ],
        ),
      ),
    );
  }
}

class RailItem extends StatelessWidget {
  const RailItem({super.key, required this.s, required this.onTap});
  final KStory s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: <Widget>[
            SizedBox(
              width: 78,
              height: 78,
              child: StoryCover(s: s, circle: true, avatar: true, borderColor: KC.redDim, borderWidth: 2),
            ),
            const SizedBox(height: 8),
            Text(
              s.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: kts(14, w: FontWeight.w600, h: 1.25),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Genre icons
// ---------------------------------------------------------------------------
class _GhostPainter extends CustomPainter {
  _GhostPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;
    final Path path = Path()
      ..moveTo(5, 20)
      ..lineTo(5, 10)
      ..arcToPoint(const Offset(19, 10), radius: const Radius.circular(7), clockwise: true)
      ..lineTo(19, 20)
      ..lineTo(16, 18)
      ..lineTo(14, 20)
      ..lineTo(12, 18)
      ..lineTo(10, 20)
      ..lineTo(8, 18)
      ..close();
    canvas.drawPath(path, p);
    final Paint f = Paint()..color = color;
    canvas.drawCircle(const Offset(10, 11), 0.9, f);
    canvas.drawCircle(const Offset(14, 11), 0.9, f);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GhostPainter old) => old.color != color;
}

class GenreIcon extends StatelessWidget {
  const GenreIcon(this.id, this.color, {super.key});
  final String id;
  final Color color;

  @override
  Widget build(BuildContext context) {
    switch (id) {
      case 'romance':
        return Icon(Icons.favorite_border, size: 26, color: color);
      case 'horror':
        return SizedBox(width: 26, height: 26, child: CustomPaint(painter: _GhostPainter(color)));
      case 'crime':
        return Icon(Icons.search, size: 26, color: color);
      default:
        return Icon(Icons.auto_fix_high, size: 26, color: color);
    }
  }
}

/// Text input ke liye: sirf kMsgMax akshar.
List<TextInputFormatter> msgFormatters() => <TextInputFormatter>[LengthLimitingTextInputFormatter(kMsgMax)];
