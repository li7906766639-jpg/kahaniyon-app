// Kahaniyon native: Home screen (index.html ka homeView).
import 'dart:async';

import 'package:flutter/material.dart';

import 'k_data.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

class KGenre {
  const KGenre(this.id, this.label, this.aliases, this.bg, this.fg);
  final String id;
  final String label;
  final List<String> aliases;
  final Color bg;
  final Color fg;
}

const List<KGenre> kGenres = <KGenre>[
  KGenre('fantasy', 'Fantasy', <String>['fantasy', 'fentasy', 'fantsy', 'magic', 'jadu', 'jaadu'], Color(0xFF0F6E56), Color(0xFF9FE1CB)),
  KGenre('romance', 'Romance', <String>['romance', 'romantic', 'romans', 'pyaar', 'pyar', 'piyar', 'mohabbat', 'mohabat', 'ishq', 'love', 'prem'], Color(0xFF8A2650), Color(0xFFFFC2D9)),
  KGenre('horror', 'Horror', <String>['horror', 'horrar', 'horor', 'bhoot', 'bhoothiya', 'bhootiya', 'darawna', 'scary', 'haunted', 'ghost', 'pishach', 'haweli', 'haveli'], Color(0xFF6A1F1F), Color(0xFFF6B4B4)),
  KGenre('crime', 'Crime', <String>['crime', 'suspense', 'thriller', 'detective', 'mystery', 'police', 'murder', 'khoon', 'jasoos', 'mafia'], Color(0xFF1F4A7A), Color(0xFFB5D4F4)),
];

bool inGenre(KStory s, KGenre g) {
  final String hay = '${s.genre} ${s.title} ${s.sub}'.toLowerCase();
  return g.aliases.any((String a) => hay.contains(a));
}

/// Naye pehle (isNew wale upar), baaki ka kram wahi jo list me hai.
List<KStory> storiesByNew() {
  final List<KStory> fresh = kStories.where((KStory s) => s.isNew).toList();
  final List<KStory> old = kStories.where((KStory s) => !s.isNew).toList();
  return <KStory>[...fresh, ...old];
}

/// Zyada chats wale pehle, barabar ho to rank chhota pehle.
List<KStory> storiesByPop() {
  final List<MapEntry<int, KStory>> idx = <MapEntry<int, KStory>>[];
  for (int i = 0; i < kStories.length; i++) {
    idx.add(MapEntry<int, KStory>(i, kStories[i]));
  }
  idx.sort((MapEntry<int, KStory> a, MapEntry<int, KStory> b) {
    final int pa = KState.i.popOf(a.value.id);
    final int pb = KState.i.popOf(b.value.id);
    if (pb != pa) return pb.compareTo(pa);
    if (a.value.rank != b.value.rank) return a.value.rank.compareTo(b.value.rank);
    return a.key.compareTo(b.key);
  });
  return idx.map((MapEntry<int, KStory> e) => e.value).toList();
}

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.onOpen,
    required this.onSearch,
    required this.onChats,
    required this.onCoins,
    required this.onProfile,
  });
  final void Function(KStory s) onOpen;
  final VoidCallback onSearch;
  final VoidCallback onChats;
  final VoidCallback onCoins;
  final VoidCallback onProfile;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const List<List<String>> _tabs = <List<String>>[
    <String>['foryou', 'For you'],
    <String>['new', 'New'],
    <String>['top', 'Top 10'],
    <String>['story', 'Story'],
    <String>['g_fantasy', 'Fantasy'],
    <String>['g_romance', 'Romance'],
    <String>['g_horror', 'Horror'],
    <String>['g_crime', 'Crime'],
  ];

  String _tab = 'foryou';
  int _page = 0;
  final ScrollController _scroll = ScrollController();
  final PageController _pc = PageController(keepPage: false);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (Timer t) => _autoHero());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _autoHero() {
    if (!mounted || _tab != 'foryou' || !_pc.hasClients) return;
    final int n = storiesByNew().length > 8 ? 8 : storiesByNew().length;
    if (n < 2) return;
    final int next = (_page + 1) >= n ? 0 : _page + 1;
    _pc.animateToPage(next, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }

  void _setTab(String t) {
    setState(() {
      _tab = t;
      _page = 0;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  double _cardW(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    return (w - 40 - 14) / 2;
  }

  List<Widget> _gapped(List<Widget> kids, double gap) {
    final List<Widget> out = <Widget>[];
    for (int i = 0; i < kids.length; i++) {
      if (i > 0) out.add(SizedBox(width: gap));
      out.add(kids[i]);
    }
    return out;
  }

  Widget _hRail(List<Widget> kids, double gap) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: _gapped(kids, gap)),
    );
  }

  Widget _wrapGrid(BuildContext context, List<KStory> list, Widget Function(KStory s, double w) cell) {
    final double w = _cardW(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(
        spacing: 14,
        runSpacing: 18,
        children: list.map((KStory s) => cell(s, w)).toList(),
      ),
    );
  }

  Widget _poster(KStory s, double w) {
    return PosterCard(s: s, width: w, onTap: () => widget.onOpen(s));
  }

  // ----------------------------- hero -----------------------------------
  Widget _hero(KStory s) {
    final bool has = (KState.i.chats[s.id]?.messages.isNotEmpty) ?? false;
    final int n = KState.i.popOf(s.id);
    final double sw = MediaQuery.of(context).size.width;
    final double titleSize = (sw * 0.125).clamp(38.0, 58.0).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => widget.onOpen(s),
        child: SizedBox(
          height: 356,
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 0,
                left: 28,
                right: 28,
                height: 300,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFF24102A), borderRadius: BorderRadius.circular(26)),
                ),
              ),
              Positioned(
                top: 12,
                left: 14,
                right: 14,
                height: 300,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFF3B1634), borderRadius: BorderRadius.circular(26)),
                ),
              ),
              Positioned(
                top: 26,
                left: 0,
                right: 0,
                height: 330,
                child: StoryCover(
                  s: s,
                  radius: 26,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CoverTitle(s, titleSize: titleSize, subSize: 17, maxSubWidth: 17 * 16.0),
                        const Spacer(),
                        Text(
                          s.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            shadows: <Shadow>[Shadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 2))],
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (s.sub.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              s.sub,
                              style: const TextStyle(
                                color: Color(0xFFFFD9E6),
                                fontSize: 14,
                                shadows: <Shadow>[Shadow(color: Color(0x80000000), blurRadius: 8, offset: Offset(0, 1))],
                              ),
                            ),
                          ),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: KC.amber, borderRadius: BorderRadius.circular(99)),
                                child: Text(
                                  has ? 'CONTINUE CHAT \u2192' : 'START CHAT \u2192',
                                  style: const TextStyle(color: Color(0xFF3A2400), fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            if (n > 0) ...<Widget>[
                              const SizedBox(width: 12),
                              Text('${fmtN(n)} chats', style: const TextStyle(color: Color(0xFFFFD9E6), fontSize: 13)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dots(int n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(n, (int i) {
          final bool on = i == _page;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            width: on ? 18 : 5,
            height: 5,
            decoration: BoxDecoration(
              color: on ? KC.pink : const Color(0xFF3A2F48),
              borderRadius: BorderRadius.circular(on ? 3 : 5),
            ),
          );
        }),
      ),
    );
  }

  // ----------------------------- bodies ---------------------------------
  Widget _forYou(BuildContext context) {
    final List<KStory> byNew = storiesByNew();
    final List<KStory> byPop = storiesByPop();
    final List<KStory> cont = KState.i.continueList();
    final List<KStory> heroes = byNew.take(8).toList();
    final Set<String> shown = <String>{
      ...byNew.take(8).map((KStory s) => s.id),
      ...byPop.take(4).map((KStory s) => s.id),
    };
    final List<KStory> rest = kStories.where((KStory s) => !shown.contains(s.id)).toList();

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.only(top: 16, bottom: 100), // neeche floating nav ke liye jagah
      children: <Widget>[
        SizedBox(
          height: 356,
          child: PageView(
            controller: _pc,
            onPageChanged: (int i) => setState(() => _page = i),
            children: heroes.map(_hero).toList(),
          ),
        ),
        _dots(heroes.length),
        SecHead('Chat jaari rakho', link: 'Sab dekho', onLink: widget.onChats),
        if (cont.isNotEmpty)
          _hRail(cont.map((KStory s) => RailItem(s: s, onTap: () => widget.onOpen(s))).toList(), 16)
        else
          const EmptyText('Abhi koi chat shuru nahi hui. Upar se kahani chuno aur AI ke saath kahani aage badhao.'),
        SecHead('New release', link: 'Sab dekho', onLink: () => _setTab('new')),
        _hRail(
          byNew.take(8).map((KStory s) => PosterCard(s: s, width: 124, aspect: 124 / 170, onTap: () => widget.onOpen(s))).toList(),
          12,
        ),
        const SecHead('Popular genres'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: _gapped(
              kGenres
                  .map((KGenre g) => Expanded(
                        child: GestureDetector(
                          onTap: () => _setTab('g_${g.id}'),
                          child: Column(
                            children: <Widget>[
                              Container(
                                height: 62,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: g.bg, borderRadius: BorderRadius.circular(16)),
                                child: GenreIcon(g.id, g.fg),
                              ),
                              const SizedBox(height: 6),
                              Text(g.label, style: kts(13, w: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
              10,
            ),
          ),
        ),
        SecHead('Top 10 is hafte', link: 'Sab dekho', onLink: () => _setTab('top')),
        ...List<Widget>.generate(
          byPop.take(4).length,
          (int i) => T10Row(s: byPop[i], n: i + 1, onTap: () => widget.onOpen(byPop[i])),
        ),
        const SecHead('Explore more'),
        _wrapGrid(context, rest.isNotEmpty ? rest : kStories, _poster),
      ],
    );
  }

  Widget _newTab() {
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: storiesByNew().map((KStory s) => StoryRow(s: s, onTap: () => widget.onOpen(s))).toList(),
    );
  }

  Widget _topTab() {
    final List<KStory> list = storiesByPop();
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: List<Widget>.generate(list.length, (int i) => StoryRow(s: list[i], rank: i + 1, onTap: () => widget.onOpen(list[i]))),
    );
  }

  Widget _storyTab(BuildContext context) {
    final double w = _cardW(context);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 100),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: kStories.map((KStory s) {
              return SizedBox(
                width: w,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onOpen(s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AspectRatio(
                        aspectRatio: 3 / 4,
                        child: StoryCover(
                          s: s,
                          radius: 16,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                            child: CoverTitle(s, titleSize: 24, subSize: 12.5, pushSub: true),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(s.title, style: kts(15, w: FontWeight.w700)),
                      Text(s.genre, style: kts(13, c: KC.muted)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _genreTab(BuildContext context) {
    KGenre? g;
    for (final KGenre x in kGenres) {
      if ('g_${x.id}' == _tab) g = x;
    }
    final KGenre? gg = g;
    final List<KStory> list = gg == null ? <KStory>[] : kStories.where((KStory s) => inGenre(s, gg)).toList();
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.only(top: 16, bottom: 100), // neeche floating nav ke liye jagah
      children: <Widget>[
        if (list.isNotEmpty)
          _wrapGrid(context, list, _poster)
        else
          EmptyText('Is genre me abhi koi kahani nahi hai. Character banate waqt genre me "${gg == null ? '' : gg.label}" likho to wo yahan dikhegi.'),
      ],
    );
  }

  Widget _tabsBar() {
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: KC.line))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Row(
          children: _gapped(
            _tabs.map((List<String> t) {
              final bool sel = _tab == t[0];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _setTab(t[0]),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 9),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: sel ? KC.red : Colors.transparent, width: 3)),
                  ),
                  child: Text(t[1], style: kts(18, w: FontWeight.w600, c: sel ? KC.text : KC.muted)),
                ),
              );
            }).toList(),
            26,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        Widget body;
        if (_tab == 'foryou') {
          body = _forYou(context);
        } else if (_tab == 'new') {
          body = _newTab();
        } else if (_tab == 'top') {
          body = _topTab();
        } else if (_tab.startsWith('g_')) {
          body = _genreTab(context);
        } else {
          body = _storyTab(context);
        }
        return Column(
          children: <Widget>[
            KHeader(home: true, onSearch: widget.onSearch, onCoins: widget.onCoins, onProfile: widget.onProfile),
            _tabsBar(),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}
