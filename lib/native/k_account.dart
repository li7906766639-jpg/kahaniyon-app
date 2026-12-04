// Kahaniyon native: Account Settings screen (index.html ka accountView).
// DEMO: login abhi Firebase se nahi juda; "Login / Account banao" demo login karta hai.
import 'package:flutter/material.dart';

import 'k_data.dart';
import 'k_sheets.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Widget _card(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KC.surface,
        border: Border.all(color: KC.line),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: kts(19, w: FontWeight.w700)),
          const SizedBox(height: 6),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(String k, String v, {bool last = false, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: last ? Colors.transparent : KC.line)),
        ),
        child: Row(
          children: <Widget>[
            Text(k, style: kts(15, c: KC.muted)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                v.isEmpty ? '-' : v,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: kts(15, w: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _act({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final Color c = danger ? KC.red : KC.text;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 68),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: danger ? Colors.transparent : KC.surface,
          border: Border.all(color: danger ? KC.red : KC.line, width: danger ? 1.5 : 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 26, color: c),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: kts(17, w: FontWeight.w600, c: c)),
                  const SizedBox(height: 2),
                  Text(sub, style: kts(14, c: KC.muted)),
                ],
              ),
            ),
            if (!danger) Icon(Icons.chevron_right, size: 24, color: KC.muted),
          ],
        ),
      ),
    );
  }

  Future<void> _erase(BuildContext context) async {
    final bool ok = await kConfirm(
      context,
      'Sab chats is phone se aur cloud se mit jayengi aur logout ho jaoge. Coins aur coin history safe rahegi. Pakka mitana hai?',
    );
    if (!ok || !context.mounted) return;
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
    KState.i.eraseAll();
    nav.popUntil((Route<dynamic> r) => r.isFirst);
    m?.hideCurrentSnackBar();
    m?.showSnackBar(const SnackBar(content: Text('Sab chats mit gaye')));
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final KState st = KState.i;
        final List<Widget> info = <Widget>[
          _row('Phone', st.phone),
          if (st.loggedIn) _row('Email', st.email),
          _row('User ID', st.uid),
          _row('Joined', st.joined == null ? '' : fmtJoined(st.joined!), last: true),
        ];
        return Scaffold(
          backgroundColor: KC.bg,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 20, 0),
                  child: Row(
                    children: <Widget>[
                      IconBtn(Icons.arrow_back, onTap: () => Navigator.of(context).maybePop()),
                      const SizedBox(width: 6),
                      Text('Account Settings', style: kts(22, w: FontWeight.w600)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _card('Your Info', info),
                      _card('Support', <Widget>[
                        _row('Email', kSupportEmail, onTap: () => openMail(context, kSupportEmail)),
                        _row('WhatsApp', '', last: true),
                      ]),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 6, 0, 10),
                        child: Text('ACTIONS', style: kts(13, w: FontWeight.w600, c: KC.muted, ls: 1.5)),
                      ),
                      if (!st.loggedIn)
                        _act(
                          icon: Icons.login,
                          title: 'Login / Account banao',
                          sub: 'Google ya Email se login karo',
                          onTap: () => showLoginSheet(context),
                        ),
                      _act(
                        icon: Icons.delete_outline,
                        title: 'Erase All Data',
                        sub: 'Sab chats mita do',
                        danger: true,
                        onTap: () => _erase(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Demo login sheet
// ---------------------------------------------------------------------------
class _LoginSheet extends StatefulWidget {
  const _LoginSheet();

  @override
  State<_LoginSheet> createState() => _LoginSheetState();
}

class _LoginSheetState extends State<_LoginSheet> {
  final TextEditingController _mail = TextEditingController();
  final TextEditingController _pass = TextEditingController();

  @override
  void dispose() {
    _mail.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _done(String mail) {
    final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
    KState.i.login(mail);
    Navigator.of(context).pop();
    m?.hideCurrentSnackBar();
    m?.showSnackBar(const SnackBar(content: Text('Demo login ho gaya (Firebase abhi nahi juda)')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Login', sub: 'Google ya Email-Password se login karo.'),
        GestureDetector(
          onTap: () => _done('demo@kahaniyon.app'),
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'G   Google se login karo',
              style: TextStyle(color: Color(0xFF1F1F1F), fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Center(child: Text('ya Email se login karo', style: kts(14, c: KC.muted))),
        ),
        KField(label: 'Email', controller: _mail, hint: 'tum@example.com', keyboard: TextInputType.emailAddress),
        const SizedBox(height: 12),
        KField(label: 'Password', controller: _pass, hint: 'Password', obscure: true),
        KBtn('Login karo', top: 14, onTap: () {
          final String e = _mail.text.trim();
          if (!e.contains('@') || _pass.text.length < 6) {
            kToast(context, 'Sahi email aur kam se kam 6 akshar ka password daalo');
            return;
          }
          _done(e);
        }),
        sheetClose(context),
      ],
    );
  }
}

void showLoginSheet(BuildContext context) {
  kSheet<void>(context, (BuildContext ctx) => const _LoginSheet());
}
