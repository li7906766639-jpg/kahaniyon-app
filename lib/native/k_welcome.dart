// Kahaniyon native: Welcome screen (index.html ka welcome / login view).
// DEMO: Google/Email login abhi Firebase se nahi juda; dabane par demo login ho jata hai.
import 'package:flutter/material.dart';

import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _mail = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  String _gender = '';
  DateTime? _dob;

  @override
  void dispose() {
    _mail.dispose();
    _pass.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  int? get _age {
    final DateTime? d = _dob;
    if (d == null) return null;
    final DateTime n = DateTime.now();
    int a = n.year - d.year;
    if (n.month < d.month || (n.month == d.month && n.day < d.day)) a--;
    return a;
  }

  bool get _ready => KState.i.loggedIn && (_age ?? 0) >= 18;

  void _googleLogin() {
    KState.i.login('demo@kahaniyon.app');
    kToast(context, 'Demo login ho gaya (Firebase abhi nahi juda)');
  }

  void _emailLogin() {
    final String e = _mail.text.trim();
    if (!e.contains('@') || _pass.text.length < 6) {
      kToast(context, 'Sahi email aur kam se kam 6 akshar ka password daalo');
      return;
    }
    KState.i.login(e);
    kToast(context, 'Demo login ho gaya (Firebase abhi nahi juda)');
  }

  void _forgot() {
    if (!_mail.text.contains('@')) {
      kToast(context, 'Pehle apna email upar daalo');
      return;
    }
    kToast(context, 'Demo: password reset mail abhi nahi jata');
  }

  Future<void> _pickDob() async {
    final DateTime now = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d != null && mounted) setState(() => _dob = d);
  }

  void _finish() {
    if (!KState.i.loggedIn) {
      kToast(context, 'Pehle "Google se login karo" dabao. Login ke bina aage nahi badh sakte.', seconds: 5);
      return;
    }
    if (_name.text.trim().isEmpty) {
      kToast(context, 'Naam likho');
      return;
    }
    if (_phone.text.replaceAll(RegExp(r'\D'), '').length < 10) {
      kToast(context, 'Sahi phone number daalo (10 ank)');
      return;
    }
    if (_dob == null) {
      kToast(context, 'Apni janam tarikh (date of birth) daalo.');
      return;
    }
    if ((_age ?? 0) < 18) {
      kToast(context, 'Ye app sirf 18 saal ya usse zyada umar walon ke liye hai.');
      return;
    }
    KState.i.finishWelcome(newName: _name.text, newPhone: _phone.text, newGender: _gender);
  }

  Widget _gpill(String label, String value) {
    final bool on = _gender == value;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => setState(() => _gender = on ? '' : value),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? KC.red : KC.surface,
            border: Border.all(color: on ? KC.red : KC.line),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(label, style: kts(15, w: FontWeight.w600, c: on ? Colors.white : KC.text)),
        ),
      ),
    );
  }

  String _dobText() {
    final DateTime? d = _dob;
    if (d == null) return 'dd-mm-yyyy';
    return '${two(d.day)}-${two(d.month)}-${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final KState st = KState.i;
        final double h = MediaQuery.of(context).size.height;
        final TextStyle b = kts(14.5, w: FontWeight.w700, h: 1.5);
        final TextStyle n = kts(14.5, h: 1.5);

        return Scaffold(
          backgroundColor: KC.bg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, h * 0.06, 24, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Text('kahaniyon', style: TextStyle(fontFamily: kSerif, fontSize: 44, color: KC.text, height: 1)),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          'Shuru karne se pehle apni thodi si jaankari bata do',
                          textAlign: TextAlign.center,
                          style: kts(16, c: KC.muted),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: KC.surface,
                          border: Border.all(color: KC.line),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text.rich(
                          TextSpan(
                            style: n,
                            children: <InlineSpan>[
                              TextSpan(text: 'Zaroori: ', style: b),
                              const TextSpan(text: 'Google ya Email-Password se, apne '),
                              TextSpan(text: 'sahi account', style: b),
                              const TextSpan(text: ' se login karo aur apna '),
                              TextSpan(text: 'sahi phone number', style: b),
                              const TextSpan(text: ' daalo. Bina login ke aage nahi badh sakte.'),
                            ],
                          ),
                        ),
                      ),
                      if (st.loggedIn)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0x2422C55E),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '\u2713 Google se login ho gaya: ${st.email}',
                            style: kts(14.5, w: FontWeight.w600, c: const Color(0xFF22C55E)),
                          ),
                        ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: _googleLogin,
                        child: Container(
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text('G', style: TextStyle(color: Color(0xFF4285F4), fontSize: 22, fontWeight: FontWeight.w800)),
                              const SizedBox(width: 12),
                              Text(
                                st.loggedIn ? 'Dusre Google account se login karo' : 'Google se login karo',
                                style: const TextStyle(color: Color(0xFF1F1F1F), fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: <Widget>[
                            Expanded(child: Divider(color: KC.line, height: 1)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('ya Email se login karo', style: kts(14, c: KC.muted)),
                            ),
                            Expanded(child: Divider(color: KC.line, height: 1)),
                          ],
                        ),
                      ),
                      KField(
                        label: 'Email',
                        controller: _mail,
                        hint: 'tum@example.com',
                        keyboard: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      KField(label: 'Password', controller: _pass, hint: 'Password', obscure: true),
                      KBtn('Login karo', top: 14, onTap: _emailLogin),
                      GestureDetector(
                        onTap: _forgot,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Center(
                            child: Text(
                              'Password bhool gaye?',
                              style: TextStyle(
                                fontSize: 14.5,
                                color: KC.muted,
                                decoration: TextDecoration.underline,
                                decorationColor: KC.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      KField(label: 'Tumhara naam', controller: _name, hint: 'Naam'),
                      const SizedBox(height: 14),
                      KField(
                        label: 'Phone number',
                        controller: _phone,
                        hint: '+91XXXXXXXXXX',
                        keyboard: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      Text('Tum (optional)', style: kts(14, w: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(children: <Widget>[_gpill('Male', 'male'), _gpill('Female', 'female')]),
                      const SizedBox(height: 8),
                      Text(
                        'Ye sirf support aur tumhare experience ke liye hai \u2014 kisi ko dikhta nahi.',
                        style: kts(13, c: KC.muted, h: 1.35),
                      ),
                      const SizedBox(height: 14),
                      Text('Date of birth', style: kts(14, w: FontWeight.w600)),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: _pickDob,
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: KC.surface,
                            border: Border.all(color: KC.line),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_dobText(), style: kts(16, c: _dob == null ? KC.muted : KC.text)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ye app sirf 18 saal ya usse zyada umar walon ke liye hai.',
                        style: kts(13, c: KC.muted, h: 1.35),
                      ),
                      KBtn('Shuru karo', top: 26, enabled: _ready, onTap: _finish),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
