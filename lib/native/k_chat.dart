// Kahaniyon native: Chat screen (index.html ka chatView).
// DEMO: bhejne par fake jawab aata hai. Asli AI (DeepSeek) abhi Flutter se nahi juda.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'k_data.dart';
import 'k_sheets.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.s});
  final KStory s;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _in = TextEditingController();
  final ScrollController _sc = ScrollController();
  bool _showDown = false;
  String _sig = '';

  @override
  void initState() {
    super.initState();
    _sc.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      KState.i.markRead(widget.s.id);
      _toBottom(animate: false);
    });
  }

  @override
  void dispose() {
    _in.dispose();
    _sc.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_sc.hasClients) return;
    final bool far = _sc.position.maxScrollExtent - _sc.offset > 160;
    if (far != _showDown) setState(() => _showDown = far);
  }

  void _toBottom({bool animate = true}) {
    if (!mounted || !_sc.hasClients) return;
    final double t = _sc.position.maxScrollExtent;
    if (animate) {
      _sc.animateTo(t, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      _sc.jumpTo(t);
    }
  }

  // ---------------- actions ----------------
  void _send() {
    final String t = _in.text.trim();
    if (t.isEmpty) {
      kToast(context, 'Awaaz se likhna jald aa raha hai');
      return;
    }
    _in.clear();
    setState(() {});
    KState.i.send(widget.s.id, t);
  }

  void _demoToast() => kToast(context, 'Demo: AI abhi Flutter se juda nahi hai');

  Future<void> _menu(String v) async {
    final KStory s = widget.s;
    if (v == 'replay') {
      final bool ok = await kConfirm(context, 'Kahani shuru se start hogi. Purani chat hat jayegi. Aage badhein?');
      if (!ok || !mounted) return;
      KState.i.replay(s.id);
      kToast(context, 'Kahani restart ho gayi');
    } else if (v == 'guide') {
      showGuide(context, s);
    } else if (v == 'report') {
      showReport(context);
    } else if (v == 'share') {
      final String text = s.title + (s.sub.isNotEmpty ? ' - ${s.sub}' : '') + ' | Kahaniyon Chat Story';
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) kToast(context, 'Link copy ho gaya');
    } else if (v == 'coin') {
      kToast(context, 'Coins wallet abhi taiyar nahi hai');
    } else if (v == 'del') {
      final bool ok = await kConfirm(context, 'Ye chat hamesha ke liye delete ho jayegi. Aage badhein?');
      if (!ok || !mounted) return;
      final NavigatorState nav = Navigator.of(context);
      final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
      KState.i.deleteChat(s.id);
      nav.pop();
      m?.hideCurrentSnackBar();
      m?.showSnackBar(const SnackBar(content: Text('Chat delete ho gayi')));
    }
  }

  void _msgMenu(String text, KMsg? m) {
    final String id = widget.s.id;
    kSheet<void>(
      context,
      (BuildContext ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SheetHead('Message'),
          KBtn('Copy karo', ghost: true, onTap: () async {
            final ScaffoldMessengerState? mm = ScaffoldMessenger.maybeOf(ctx);
            await Clipboard.setData(ClipboardData(text: text.replaceAll('*', '')));
            if (ctx.mounted) Navigator.of(ctx).pop();
            mm?.hideCurrentSnackBar();
            mm?.showSnackBar(const SnackBar(content: Text('Copy ho gaya')));
          }),
          if (m != null)
            KBtn('Delete karo', danger: true, top: 10, onTap: () async {
              Navigator.of(ctx).pop();
              final bool ok = await kConfirm(context, 'Ye message delete karna hai?');
              if (ok) KState.i.deleteMessage(id, m);
            }),
          sheetClose(ctx, label: 'Cancel'),
        ],
      ),
    );
  }

  // ---------------- pieces ----------------
  Widget _menuRow(IconData icon, String label, {bool danger = false}) {
    final Color c = danger ? const Color(0xFFFF5A55) : KC.text;
    return Row(
      children: <Widget>[
        Icon(icon, size: 22, color: c),
        const SizedBox(width: 14),
        Text(label, style: kts(17, w: FontWeight.w600, c: c)),
      ],
    );
  }

  Widget _head(KStory s) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: KC.bar, border: Border(bottom: BorderSide(color: KC.line))),
      child: Row(
        children: <Widget>[
          IconBtn(Icons.arrow_back, onTap: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 6),
          SizedBox(
            width: 46,
            height: 46,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned.fill(child: StoryCover(s: s, circle: true, avatar: true)),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E),
                      shape: BoxShape.circle,
                      border: Border.all(color: KC.bar, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: kts(18, w: FontWeight.w700, h: 1.2)),
                Text(
                  'Roleplay \u00B7 ${s.hero.isNotEmpty ? s.hero : s.genre}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kts(14, c: KC.muted),
                ),
              ],
            ),
          ),
          IconBtn(
            KState.i.light ? Icons.dark_mode_outlined : Icons.wb_sunny_outlined,
            onTap: KState.i.toggleLight,
          ),
          PopupMenuButton<String>(
            color: KC.menuBg,
            elevation: 8,
            offset: const Offset(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: KC.line),
            ),
            icon: Icon(Icons.more_vert, size: 26, color: KC.text),
            onSelected: _menu,
            itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(value: 'replay', child: _menuRow(Icons.replay, 'Replay')),
              PopupMenuItem<String>(value: 'guide', child: _menuRow(Icons.menu_book_outlined, 'Play Guide')),
              PopupMenuItem<String>(value: 'report', child: _menuRow(Icons.flag_outlined, 'Report')),
              PopupMenuItem<String>(value: 'share', child: _menuRow(Icons.ios_share, 'Share')),
              const PopupMenuDivider(height: 1),
              PopupMenuItem<String>(
                value: 'coin',
                child: Row(
                  children: <Widget>[
                    const HexCoin(size: 26),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text('This Story:', style: kts(13, c: KC.muted)),
                        Text('0/Message', style: kts(16, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Icon(Icons.chevron_right, size: 22, color: KC.muted),
                  ],
                ),
              ),
              const PopupMenuDivider(height: 1),
              PopupMenuItem<String>(value: 'del', child: _menuRow(Icons.delete_outline, 'Delete Chat', danger: true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _about(KStory s) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints bc) {
        final double shotW = (bc.maxWidth - 30) * 0.46;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: KC.surface,
            border: Border.all(color: KC.line),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: shotW,
                height: shotW * 1.12,
                child: StoryCover(
                  s: s,
                  radius: 16,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: CoverTitle(s, titleSize: 26, subSize: 12.5, pushSub: true),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('About story', style: kts(22, w: FontWeight.w600)),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  s.about.isNotEmpty ? s.about : s.sub,
                  style: kts(18, c: KC.text, h: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 8, 22, 8),
                  decoration: BoxDecoration(color: KC.surface2, borderRadius: BorderRadius.circular(99)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const HexCoin(size: 34),
                      const SizedBox(width: 12),
                      Text('$kCoinCost/message', style: kts(18, c: KC.muted)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bubble(String text, {required bool user, KMsg? m}) {
    final TextStyle base = kts(17, h: 1.55, c: user ? Colors.white : KC.aiText);
    final List<InlineSpan> spans = narrSpans(text, base, user ? const Color(0xB3FFFFFF) : KC.em);
    final double maxW = (MediaQuery.of(context).size.width - 28) * (user ? 0.82 : 0.88);
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _msgMenu(text, m),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: user ? KC.red : KC.ai,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(user ? 20 : 8),
                bottomRight: Radius.circular(user ? 8 : 20),
              ),
            ),
            child: Text.rich(TextSpan(style: base, children: spans)),
          ),
        ),
      ),
    );
  }

  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: KC.ai,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(8),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: const _TypingDots(),
      ),
    );
  }

  Widget _actions() {
    Widget b(IconData icon) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _demoToast,
        child: SizedBox(width: 38, height: 34, child: Icon(icon, size: 21, color: KC.muted)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: <Widget>[
          b(Icons.fast_forward_outlined),
          b(Icons.refresh),
          b(Icons.volume_up_outlined),
        ],
      ),
    );
  }

  Widget _composer() {
    final bool has = _in.text.trim().isNotEmpty;
    return Container(
      color: KC.bg,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 20, right: 4),
              decoration: BoxDecoration(color: KC.surface2, borderRadius: BorderRadius.circular(27)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _in,
                      minLines: 1,
                      maxLines: 5,
                      inputFormatters: msgFormatters(),
                      onChanged: (String _) => setState(() {}),
                      style: kts(17, h: 1.3),
                      cursorColor: KC.gold,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'Apna message likho',
                        hintStyle: kts(17, c: KC.muted),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAiNotReady(context),
                    child: SizedBox(
                      width: 46,
                      height: 54,
                      child: Icon(Icons.lightbulb_outline, size: 27, color: KC.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(color: has ? KC.red : KC.surface2, shape: BoxShape.circle),
              child: Icon(has ? Icons.send : Icons.mic_none, size: 25, color: has ? Colors.white : KC.text),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final KStory s = widget.s;
        final KChat? chat = KState.i.chats[s.id];
        final List<KMsg> msgs = chat == null ? <KMsg>[] : chat.messages;

        final String sig = '${msgs.length}|${msgs.isEmpty ? 0 : msgs.last.text.length}|${msgs.isEmpty ? false : msgs.last.typing}';
        if (sig != _sig) {
          final bool first = _sig.isEmpty;
          _sig = sig;
          if (!first) WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
        }

        final String opening = s.opening.replaceAll('{user}', KState.i.name);
        final int lastAi = msgs.isNotEmpty && !msgs.last.fromUser && !msgs.last.typing ? msgs.length - 1 : -1;

        final List<Widget> items = <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: Center(child: Text('Powered by AI', style: kts(16, c: KC.muted))),
          ),
          _about(s),
          if (opening.isNotEmpty) _bubble(opening, user: false),
        ];
        for (int i = 0; i < msgs.length; i++) {
          final KMsg m = msgs[i];
          if (m.typing) {
            items.add(_typingBubble());
          } else {
            items.add(_bubble(m.text, user: m.fromUser, m: m));
            if (i == lastAi) items.add(_actions());
          }
        }

        return Scaffold(
          backgroundColor: KC.bg,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _head(s),
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      ListView.separated(
                        controller: _sc,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        itemCount: items.length,
                        separatorBuilder: (BuildContext c, int i) => const SizedBox(height: 12),
                        itemBuilder: (BuildContext c, int i) => items[i],
                      ),
                      if (_showDown)
                        Positioned(
                          right: 14,
                          bottom: 10,
                          child: GestureDetector(
                            onTap: _toBottom,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: KC.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: KC.line),
                              ),
                              child: Icon(Icons.keyboard_double_arrow_down, size: 24, color: KC.text),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _composer(),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "Likh raha hai..." ke teen dot.
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(3, (int i) {
            final double t = (_c.value + i * 0.2) % 1.0;
            final double o = 0.3 + 0.7 * math.sin(t * math.pi);
            return Container(
              width: 8,
              height: 8,
              margin: EdgeInsets.only(right: i == 2 ? 0 : 6),
              decoration: BoxDecoration(color: op(KC.muted, o), shape: BoxShape.circle),
            );
          }),
        );
      },
    );
  }
}
