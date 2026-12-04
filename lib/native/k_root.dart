// Kahaniyon native: app ka root. Welcome -> (Home | Search | Chats) + bottom nav,
// aur Chat / Profile / Coins / Account alag screens ki tarah khulti hain.
import 'package:flutter/material.dart';

import 'k_chat.dart';
import 'k_coins.dart';
import 'k_data.dart';
import 'k_home.dart';
import 'k_profile.dart';
import 'k_search_chats.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_welcome.dart';
import 'k_widgets.dart';

/// Poori native app. Abhi preview ke liye `lib/main_native.dart` se chalti hai.
class NativeApp extends StatelessWidget {
  const NativeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final bool light = KState.i.light;
        final Brightness br = light ? Brightness.light : Brightness.dark;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Kahaniyon',
          theme: ThemeData(
            useMaterial3: true,
            brightness: br,
            scaffoldBackgroundColor: KC.bg,
            colorScheme: ColorScheme.fromSeed(seedColor: KC.red, brightness: br),
            snackBarTheme: SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF2A2A2F),
              contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          home: const KGate(),
        );
      },
    );
  }
}

/// Welcome ho chuki hai to MainShell, warna WelcomeScreen.
class KGate extends StatelessWidget {
  const KGate({super.key});

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) => KState.i.onboarded ? const MainShell() : const WelcomeScreen(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0; // 0 home, 1 search, 2 chats

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext c) => page));
  }

  void _open(KStory s) => _push(ChatScreen(s: s));

  Widget _badge() {
    final int n = KState.i.totalUnread;
    if (n <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: const Color(0xFFE5232D), borderRadius: BorderRadius.circular(10)),
      child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  static const List<IconData> _icons = <IconData>[Icons.home_outlined, Icons.search, Icons.chat_bubble_outline];
  static const List<String> _labels = <String>['Home', 'Search', 'Chats'];

  Widget _stdNav(double safeB) {
    return Container(
      padding: EdgeInsets.only(bottom: safeB),
      decoration: BoxDecoration(color: KC.bar, border: Border(top: BorderSide(color: KC.line))),
      child: Row(
        children: List<Widget>.generate(3, (int i) {
          final bool on = i == _tab;
          final Color c = on ? KC.text : KC.muted;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _tab = i),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 9),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(_icons[i], size: 26, color: c),
                        const SizedBox(height: 3),
                        Text(_labels[i], style: kts(14, w: FontWeight.w600, c: c)),
                      ],
                    ),
                    if (i == 2) Positioned(top: -6, left: 0, right: 0, child: Center(child: Padding(padding: const EdgeInsets.only(left: 36), child: _badge()))),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _floatNav(double safeB) {
    return Container(
      margin: EdgeInsets.fromLTRB(14, 0, 14, 12 + safeB),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1522),
        border: Border.all(color: const Color(0xFF2E2540)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List<Widget>.generate(3, (int i) {
          final bool on = i == _tab;
          final Color c = on ? const Color(0xFF1A0B12) : const Color(0xFFCFC4DC);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _tab = i),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(color: on ? KC.pink : Colors.transparent, borderRadius: BorderRadius.circular(99)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(_icons[i], size: 24, color: c),
                      if (on) ...<Widget>[
                        const SizedBox(width: 7),
                        Text(_labels[i], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c)),
                      ],
                    ],
                  ),
                ),
                if (i == 2) Positioned(top: -2, right: -2, child: _badge()),
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && _tab != 0) setState(() => _tab = 0);
      },
      child: KListen(
        builder: (BuildContext context) {
          final double safeB = MediaQuery.of(context).padding.bottom;
          return Scaffold(
            backgroundColor: KC.bg,
            body: SafeArea(
              bottom: false,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: IndexedStack(
                            index: _tab,
                            children: <Widget>[
                              HomeView(
                                onOpen: _open,
                                onSearch: () => setState(() => _tab = 1),
                                onChats: () => setState(() => _tab = 2),
                                onCoins: () => _push(const CoinsScreen()),
                                onProfile: () => _push(const ProfileScreen()),
                              ),
                              SearchView(
                                onOpen: _open,
                                onCoins: () => _push(const CoinsScreen()),
                                onProfile: () => _push(const ProfileScreen()),
                              ),
                              ChatsView(
                                onOpen: _open,
                                onCoins: () => _push(const CoinsScreen()),
                                onProfile: () => _push(const ProfileScreen()),
                              ),
                            ],
                          ),
                        ),
                        if (_tab != 0) _stdNav(safeB),
                      ],
                    ),
                  ),
                  if (_tab == 0) Positioned(left: 0, right: 0, bottom: 0, child: _floatNav(safeB)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
