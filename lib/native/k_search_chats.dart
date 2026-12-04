// Kahaniyon native: Search screen aur Chats screen (index.html ke searchView / chatsView).
import 'package:flutter/material.dart';

import 'k_data.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

// ===========================================================================
// SEARCH
// ===========================================================================
class SearchView extends StatefulWidget {
  const SearchView({super.key, required this.onOpen, required this.onCoins, required this.onProfile});
  final void Function(KStory s) onOpen;
  final VoidCallback onCoins;
  final VoidCallback onProfile;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _c = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final String q = _q.trim().toLowerCase();
        final List<KStory> list = kStories.where((KStory s) {
          if (q.isEmpty) return true;
          return '${s.title} ${s.genre} ${s.sub} ${s.hero}'.toLowerCase().contains(q);
        }).toList();
        return Column(
          children: <Widget>[
            KHeader(onCoins: widget.onCoins, onProfile: widget.onProfile),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: <Widget>[
                  KSearchField(
                    controller: _c,
                    hint: 'Kahani ya genre dhundo',
                    onChanged: (String v) => setState(() => _q = v),
                  ),
                  if (list.isEmpty)
                    const EmptyText('Kuch nahi mila. Koi aur naam ya genre try karo, jaise "romance" ya "suspense".', pad: 0)
                  else
                    ...list.map((KStory s) => StoryRow(s: s, onTap: () => widget.onOpen(s))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ===========================================================================
// CHATS
// ===========================================================================
String fmtChatDate(DateTime d) {
  final DateTime now = DateTime.now();
  bool same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  if (same(d, now)) return 'Today';
  if (same(d, now.subtract(const Duration(days: 1)))) return 'Yesterday';
  return '${d.month}/${d.day}/${d.year}';
}

KMsg? lastMsgOf(KChat c) {
  for (int i = c.messages.length - 1; i >= 0; i--) {
    final KMsg m = c.messages[i];
    if (!m.typing && m.text.isNotEmpty) return m;
  }
  return null;
}

class ChatsView extends StatefulWidget {
  const ChatsView({super.key, required this.onOpen, required this.onCoins, required this.onProfile});
  final void Function(KStory s) onOpen;
  final VoidCallback onCoins;
  final VoidCallback onProfile;

  @override
  State<ChatsView> createState() => _ChatsViewState();
}

class _ChatsViewState extends State<ChatsView> {
  final TextEditingController _c = TextEditingController();
  String _q = '';
  bool _open = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _card(KStory s, bool isLast) {
    final KChat chat = KState.i.chats[s.id]!;
    final KMsg? last = lastMsgOf(chat);
    final int un = KState.i.unread[s.id] ?? 0;
    String pv = '';
    if (last != null) {
      String t = last.text.replaceAll('*', '').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.length > 120) t = t.substring(0, 120);
      pv = (last.fromUser ? 'Tum: ' : '') + t;
    }
    return GestureDetector(
      onTap: () => widget.onOpen(s),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: const Alignment(-0.34, -1),
            end: const Alignment(0.34, 1),
            colors: <Color>[s.c1, s.c2],
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(color: Color(0x61000000), blurRadius: 20, offset: Offset(0, -8)),
          ],
        ),
        child: Stack(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: StoryCover(s: s, circle: true, avatar: true, borderColor: Colors.white, borderWidth: 3),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            pv,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xE0FFFFFF), fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      fmtChatDate(chat.updated),
                      style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            if (un > 0)
              Positioned(
                right: 18,
                top: 44,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 24),
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: const Color(0xFFE5232D), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    un > 99 ? '99+' : '$un',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            if (isLast)
              Positioned(
                left: 16,
                right: 16,
                bottom: 22,
                height: 46,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                  child: const Text(
                    'Reply karo',
                    style: TextStyle(color: Color(0xFF2A0F2A), fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final String q = _q.trim().toLowerCase();
        final List<KStory> all = KState.i.continueList().where((KStory s) {
          if (q.isEmpty) return true;
          final KMsg? last = lastMsgOf(KState.i.chats[s.id]!);
          return '${s.title} ${last == null ? '' : last.text}'.toLowerCase().contains(q);
        }).toList();
        all.sort((KStory a, KStory b) => KState.i.chats[a.id]!.updated.compareTo(KState.i.chats[b.id]!.updated));

        const double cardH = 168.0;
        const double step = 82.0;
        final double total = all.isEmpty ? 0 : cardH + step * (all.length - 1);

        return Column(
          children: <Widget>[
            KHeader(onCoins: widget.onCoins, onProfile: widget.onProfile),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('Aapki chats', style: kts(30, w: FontWeight.w700)),
                        IconCirc(icon: Icons.search, onTap: () => setState(() => _open = !_open)),
                      ],
                    ),
                  ),
                  if (_open || _q.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: KSearchField(
                        controller: _c,
                        hint: 'Search conversations',
                        autofocus: true,
                        onChanged: (String v) => setState(() => _q = v),
                      ),
                    ),
                  if (all.isEmpty)
                    EmptyText(
                      q.isNotEmpty ? 'Is naam ki koi chat nahi mili.' : 'Abhi koi chat nahi. Home se koi kahani chuno aur Chat shuru karo.',
                      pad: 0,
                    )
                  else
                    SizedBox(
                      height: total,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: List<Widget>.generate(all.length, (int i) {
                          return Positioned(
                            top: i * step,
                            left: 0,
                            right: 0,
                            height: cardH,
                            child: _card(all[i], i == all.length - 1),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
