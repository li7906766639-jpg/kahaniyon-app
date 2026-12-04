// Kahaniyon native: Profile screen (index.html ka profileView) + Profile Details aur Message History sheets.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'k_account.dart';
import 'k_chat.dart';
import 'k_coins.dart';
import 'k_data.dart';
import 'k_sheets.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

class _PItem {
  const _PItem(this.icon, this.label, this.onTap, {this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext c) => page));
  }

  Future<void> _logout(BuildContext context) async {
    final KState st = KState.i;
    if (!st.loggedIn) {
      kToast(context, 'Abhi login nahi hai. "Account setting" mein backend jodkar login karo.');
      return;
    }
    final bool ok = await kConfirm(context, 'Logout karna hai?');
    if (!ok || !context.mounted) return;
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
    st.logout();
    nav.popUntil((Route<dynamic> r) => r.isFirst);
    m?.hideCurrentSnackBar();
    m?.showSnackBar(const SnackBar(content: Text('Logout ho gaya')));
  }

  Future<void> _share(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: 'Kahaniyon Chat Story - AI ke saath apni kahani khelo!'));
    if (context.mounted) kToast(context, 'Link copy ho gaya');
  }

  Widget _pitem(_PItem it) {
    final Color fg = it.danger ? const Color(0xFFFF5850) : const Color(0xFFF5F2EE);
    return GestureDetector(
      onTap: it.onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: it.danger ? const Color(0xFF1C0D0D) : const Color(0xFF121214),
          border: Border.all(color: it.danger ? const Color(0xFF5A1F1F) : const Color(0xFF242428)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: <Widget>[
            Icon(it.icon, size: 22, color: it.danger ? fg : KC.amber),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                it.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kts(16, w: FontWeight.w600, c: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, double w) {
    final KState st = KState.i;
    final String name = st.name.isEmpty ? 'Tum' : st.name;
    final String sub = st.loggedIn ? (st.email.isNotEmpty ? st.email : 'Login hai') : 'Guest account';
    final String initial = String.fromCharCode(name.runes.first).toUpperCase();
    final double pad = (w * 0.05).clamp(16.0, 22.0).toDouble();
    final double brand = (w * 0.08).clamp(26.0, 34.0).toDouble();
    final double balance = (w * 0.14).clamp(38.0, 56.0).toDouble();
    final double chipW = (w * 0.2).clamp(64.0, 84.0).toDouble();

    return GestureDetector(
      onTap: () => _push(context, const CoinsScreen()),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment(-1, -0.58),
            end: Alignment(1, 0.58),
            colors: <Color>[Color(0xFF2B2B30), Color(0xFF1B1812), Color(0xFF2B1F0A)],
            stops: <double>[0, 0.55, 1],
          ),
          border: Border.all(color: const Color(0xFF4A3A12)),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('kahaniyon', style: TextStyle(fontFamily: kSerif, fontSize: brand, color: KC.amber, height: 1)),
                const HexCoin(size: 34),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Container(
                  width: chipW,
                  height: chipW * 0.74,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFF3D27A), Color(0xFFB9811A)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                SizedBox(width: (w * 0.04).clamp(12.0, 16.0).toDouble()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('COINS BALANCE', style: kts(13, c: const Color(0xFFBDB8B0), ls: 3)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${st.coins}',
                          style: kts(balance, w: FontWeight.w700, c: Colors.white, ls: 6, h: 1.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kts(22, c: Colors.white, ls: 5),
                      ),
                      const SizedBox(height: 4),
                      Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: kts(15, c: const Color(0xFFBDB8B0))),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: avColor(name),
                    shape: BoxShape.circle,
                    border: Border.all(color: KC.amber, width: 4),
                  ),
                  child: Text(initial, style: kts(26, w: FontWeight.w700, c: const Color(0xFF0B2A0B))),
                ),
              ],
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
        final KState st = KState.i;
        final double w = MediaQuery.of(context).size.width;
        final List<_PItem> items = <_PItem>[
          _PItem(Icons.person_outline, 'Profile Details', () => showProfileDetails(context)),
          _PItem(Icons.chat_bubble_outline, 'Message History', () => showMsgHistory(context)),
          _PItem(Icons.receipt_long_outlined, 'Purchase History', () => showPurchaseHistory(context)),
          _PItem(Icons.settings_outlined, 'Account setting', () => _push(context, const AccountScreen())),
          _PItem(Icons.headset_mic_outlined, 'Support', () => showSupport(context)),
          _PItem(Icons.help_outline, 'FAQ', () => showFaq(context)),
          _PItem(Icons.star_border, 'Rate us', () => kToast(context, 'App abhi Playstore par live nahi hai')),
          _PItem(Icons.ios_share, 'Share App', () => _share(context)),
          _PItem(Icons.description_outlined, 'Terms of Service', () => showTerms(context)),
          _PItem(Icons.verified_user_outlined, 'Privacy Policy', () => showPrivacy(context)),
          _PItem(Icons.payments_outlined, 'Refund Policy', () => showRefund(context)),
          _PItem(Icons.logout, 'Log out', () => _logout(context), danger: true),
        ];
        final List<Widget> grid = <Widget>[];
        for (int i = 0; i < items.length; i += 2) {
          grid.add(Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: <Widget>[
                Expanded(child: _pitem(items[i])),
                const SizedBox(width: 12),
                Expanded(child: i + 1 < items.length ? _pitem(items[i + 1]) : const SizedBox()),
              ],
            ),
          ));
        }

        return Scaffold(
          backgroundColor: KC.bg,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Row(
                    children: <Widget>[IconBtn(Icons.arrow_back, onTap: () => Navigator.of(context).maybePop())],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _card(context, w),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _push(context, const CoinsScreen()),
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5B942),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'Coins add karo',
                                  style: kts(16, w: FontWeight.w700, c: const Color(0xFF2A1C00)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => showPurchaseHistory(context),
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border.all(color: const Color(0xFFF5B942), width: 2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'Purchase History',
                                  style: kts(16, w: FontWeight.w700, c: const Color(0xFFF5B942)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...grid,
                      const SizedBox(height: 14),
                      Center(child: Text('Made with \u2764\uFE0F in India', style: kts(15, c: KC.muted))),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          '$kVersion\nUser ID: ${st.uid}',
                          textAlign: TextAlign.center,
                          style: kts(12.5, c: const Color(0xFF5F5C58), h: 1.6),
                        ),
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
// Message History
// ---------------------------------------------------------------------------
void showMsgHistory(BuildContext context) {
  kSheet<void>(context, (BuildContext ctx) {
    final List<KStory> list = KState.i.continueList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Message History'),
        if (list.isEmpty)
          const EmptyText('Abhi koi chat nahi hai.', pad: 0)
        else
          ...list.map((KStory s) {
            final KChat c = KState.i.chats[s.id]!;
            final int n = c.messages.where((KMsg m) => !m.typing).length;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext x) => ChatScreen(s: s)));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: KC.line))),
                child: Row(
                  children: <Widget>[
                    SizedBox(width: 70, height: 92, child: StoryCover(s: s, radius: 12, avatar: true)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: kts(18, w: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            '$n message${n == 1 ? '' : 's'} \u00B7 ${fmtDayMon(c.updated)}',
                            style: kts(14, c: KC.muted),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 24, color: KC.muted),
                  ],
                ),
              ),
            );
          }),
        sheetClose(ctx, top: 14),
      ],
    );
  });
}

// ---------------------------------------------------------------------------
// Profile Details
// ---------------------------------------------------------------------------
class _PfField extends StatefulWidget {
  const _PfField({
    required this.label,
    required this.icon,
    required this.controller,
    this.hint = '',
    this.keyboard,
    this.readOnly = false,
    this.helper,
    this.helperIcon,
  });
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboard;
  final bool readOnly;
  final String? helper;
  final IconData? helperIcon;

  @override
  State<_PfField> createState() => _PfFieldState();
}

class _PfFieldState extends State<_PfField> {
  final FocusNode _f = FocusNode();

  @override
  void initState() {
    super.initState();
    _f.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.label, style: kts(14, w: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: widget.readOnly ? KC.surface2 : KC.surface,
              border: Border.all(color: _f.hasFocus ? KC.red : KC.line, width: 1.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Icon(widget.icon, size: 22, color: KC.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _f,
                    readOnly: widget.readOnly,
                    keyboardType: widget.keyboard,
                    style: kts(16),
                    cursorColor: KC.gold,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: widget.hint,
                      hintStyle: kts(16, c: KC.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (widget.helperIcon != null) ...<Widget>[
                    Icon(widget.helperIcon, size: 15, color: KC.muted),
                    const SizedBox(width: 6),
                  ],
                  Expanded(child: Text(widget.helper!, style: kts(13, c: KC.muted, h: 1.35))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfDetails extends StatefulWidget {
  const _ProfDetails();

  @override
  State<_ProfDetails> createState() => _ProfDetailsState();
}

class _ProfDetailsState extends State<_ProfDetails> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _login;

  @override
  void initState() {
    super.initState();
    final KState st = KState.i;
    _name = TextEditingController(text: st.name == 'Tum' ? '' : st.name);
    _phone = TextEditingController(text: st.phone);
    _login = TextEditingController(text: st.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _login.dispose();
    super.dispose();
  }

  void _save() {
    final String n = _name.text.trim();
    if (n.isEmpty) {
      kToast(context, 'Naam khaali nahi ho sakta');
      return;
    }
    if (_phone.text.replaceAll(RegExp(r'\D'), '').length < 10) {
      kToast(context, 'Sahi phone number daalo (10 ank)');
      return;
    }
    final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
    KState.i.saveProfile(newName: n, newPhone: _phone.text);
    Navigator.of(context).pop();
    m?.hideCurrentSnackBar();
    m?.showSnackBar(const SnackBar(content: Text('Save ho gaya')));
  }

  @override
  Widget build(BuildContext context) {
    final KState st = KState.i;
    final String shown = _name.text.trim().isEmpty ? 'Tum' : _name.text.trim();
    final String initial = String.fromCharCode(shown.runes.first).toUpperCase();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Profile Details', sub: 'Kahani mein tumhara naam isi se dikhta hai.'),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 18),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[Color(0xFF5B57F0), Color(0xFFE5302C)],
                        ),
                      ),
                      child: Text(initial, style: kts(34, w: FontWeight.w700, c: Colors.white)),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: KC.surface2,
                          shape: BoxShape.circle,
                          border: Border.all(color: KC.bar, width: 2),
                        ),
                        child: Icon(Icons.photo_camera_outlined, size: 15, color: KC.text),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () => kToast(context, 'Photo chunna abhi Flutter me nahi juda'),
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: KC.line, width: 1.5),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text('Gallery se chuno', style: kts(15, w: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'JPG ya PNG, chhoti photo behtar. Photo sirf tumhare phone me save hoti hai.',
                      style: kts(12.5, c: KC.muted, h: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _PfField(label: 'Naam', icon: Icons.person_outline, controller: _name, hint: 'Tumhara naam'),
        _PfField(
          label: 'Phone number',
          icon: Icons.smartphone_outlined,
          controller: _phone,
          hint: '+91XXXXXXXXXX',
          keyboard: TextInputType.phone,
          helper: 'Support aur chat backup ke liye. Kisi ko bhi dikhta nahi.',
          helperIcon: Icons.lock_outline,
        ),
        if (st.loggedIn)
          _PfField(label: 'Login', icon: Icons.mail_outline, controller: _login, readOnly: true)
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Abhi guest ho. Account banane ke liye "Account setting" mein backend se login karo.',
              style: kts(14, c: KC.muted, h: 1.4),
            ),
          ),
        KBtn('Save karo', height: 54, top: 6, onTap: _save),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            height: 46,
            margin: const EdgeInsets.only(top: 10),
            alignment: Alignment.center,
            child: Text('Band karo', style: kts(16, w: FontWeight.w600, c: KC.muted)),
          ),
        ),
      ],
    );
  }
}

void showProfileDetails(BuildContext context) {
  kSheet<void>(context, (BuildContext ctx) => const _ProfDetails());
}
