// Kahaniyon native: Coins store (index.html ka coinsView) + Pay sheet.
// DEMO: payment abhi Flutter se juda nahi. kUpiId khaali hai, isliye "Payment abhi chalu nahi hai" dikhta hai.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'k_sheets.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

/// Jab UPI id yahan daaloge tab Pay sheet pura khulega (index.html me ye creator se aata hai).
const String kUpiId = '';
const String kUpiName = 'Kahaniyon';

class CoinsScreen extends StatelessWidget {
  const CoinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KListen(
      builder: (BuildContext context) {
        final KState st = KState.i;
        final bool dk = st.coinDark;
        final Color bg = dk ? const Color(0xFF0E0F14) : const Color(0xFFF4F5FB);
        final Color txt = dk ? const Color(0xFFF3F4FA) : const Color(0xFF14151F);
        final Color note = dk ? const Color(0xFFA4A7BA) : const Color(0xFF5B5E70);
        final Color info = dk ? const Color(0xFFA4A7BA) : const Color(0xFF6A6D7F);
        final Color iconBg = dk ? const Color(0xFF23242F) : const Color(0xFFE7E8F3);
        final Color packBg = dk ? const Color(0xFF1A1B24) : Colors.white;
        final Color accent = dk ? const Color(0xFF7F7BFF) : const Color(0xFF4A45E0);
        final Color radBorder = dk ? const Color(0xFF4A4C5E) : const Color(0xFFC9CCD9);
        final Color buyBg = dk ? const Color(0xFF161720) : Colors.white;
        final Color btnBg = dk ? const Color(0xFF5B57F0) : const Color(0xFF11143A);
        final double w = MediaQuery.of(context).size.width;

        KPack sel = kPacks.first;
        for (final KPack p in kPacks) {
          if (p.id == st.selPack) sel = p;
        }

        Widget circBtn(IconData icon, VoidCallback onTap) {
          return GestureDetector(
            onTap: onTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 24, color: txt),
            ),
          );
        }

        Widget pack(KPack p) {
          final bool on = p.id == sel.id;
          return GestureDetector(
            onTap: () => st.selectPack(p.id),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: packBg,
                border: Border.all(color: on ? accent : Colors.transparent, width: 2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? accent : (dk ? Colors.transparent : Colors.white),
                      border: Border.all(color: on ? accent : radBorder, width: 2),
                    ),
                    child: on ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                  ),
                  const SizedBox(width: 12),
                  const HexCoin(size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text.rich(
                            TextSpan(
                              style: kts((w * 0.064).clamp(20.0, 27.0).toDouble(), w: FontWeight.w700, c: txt, h: 1.15),
                              children: <InlineSpan>[
                                TextSpan(text: fmtC(p.coins)),
                                TextSpan(
                                  text: ' Coins',
                                  style: kts((w * 0.043).clamp(14.0, 18.0).toDouble(), w: FontWeight.w500, c: info),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text('${fmtC(p.coins ~/ kCoinCost)} messages', style: kts(15, c: info)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '\u20B9${p.price}',
                    style: kts((w * 0.056).clamp(19.0, 24.0).toDouble(), w: FontWeight.w700, c: txt),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: <Widget>[
                      circBtn(Icons.arrow_back, () => Navigator.of(context).maybePop()),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Coins', style: kts(18, w: FontWeight.w700, c: txt))),
                      circBtn(dk ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined, st.toggleCoinDark),
                      const SizedBox(width: 8),
                      circBtn(Icons.history, () => showPurchaseHistory(context)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A45E0),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('Total Coins Balance', style: kts(15, c: const Color(0xD9FFFFFF))),
                                  const SizedBox(height: 6),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '${st.coins}',
                                      style: kts((w * 0.12).clamp(38.0, 54.0).toDouble(), w: FontWeight.w800, c: Colors.white, ls: -1, h: 1.05),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const HexCoin(size: 66),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(2, 18, 2, 0),
                        child: Text(
                          'Har baar AI ka jawab aane par $kCoinCost coins lagte hain. Tumhara message aur AI ka jawab milkar ek message ginta hai (dobara banao aur aage badhao par bhi $kCoinCost coins).',
                          style: kts(14.5, c: note, h: 1.55),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 22, bottom: 14),
                        child: Text('Coin Packs', style: kts(22, w: FontWeight.w700, c: txt)),
                      ),
                      ...kPacks.map(pack),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  decoration: BoxDecoration(
                    color: buyBg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                    boxShadow: dk
                        ? null
                        : const <BoxShadow>[
                            BoxShadow(color: Color(0x0F141432), blurRadius: 20, offset: Offset(0, -6)),
                          ],
                  ),
                  child: GestureDetector(
                    onTap: () => openPay(context, sel),
                    child: Container(
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: btnBg, borderRadius: BorderRadius.circular(16)),
                      child: Text(
                        'Buy ${fmtC(sel.coins)} Coins \u00B7 \u20B9${sel.price}',
                        style: kts(19, w: FontWeight.w700, c: Colors.white),
                      ),
                    ),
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

/// "Buy" dabane par: login check, phir Pay sheet.
void openPay(BuildContext context, KPack p, {String from = 'home', String story = ''}) {
  if (!KState.i.loggedIn) {
    kToast(context, 'Coins kharidne ke liye pehle login karo');
    return;
  }
  kSheet<void>(context, (BuildContext ctx) => _PaySheet(pack: p, from: from, story: story));
}

class _PaySheet extends StatefulWidget {
  const _PaySheet({required this.pack, required this.from, required this.story});
  final KPack pack;
  final String from;
  final String story;

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  final TextEditingController _utr = TextEditingController();

  @override
  void dispose() {
    _utr.dispose();
    super.dispose();
  }

  Future<void> _openUpi() async {
    final KPack p = widget.pack;
    final Uri u = Uri.parse(
      'upi://pay?pa=$kUpiId&pn=${Uri.encodeComponent(kUpiName)}&am=${p.price}&cu=INR',
    );
    try {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) kToast(context, 'UPI app nahi mili');
    }
  }

  void _submit() {
    final String utr = _utr.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (utr.length < 8 || utr.length > 30) {
      kToast(context, 'UTR / Transaction ID sahi likho (kam se kam 8 akshar ya ank)');
      return;
    }
    final KPack p = widget.pack;
    final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
    KState.i.addPurchase(KPurchase(
      utr: utr,
      coins: p.coins,
      price: p.price,
      status: 'pending',
      createdAt: DateTime.now(),
      from: widget.from,
      story: widget.story,
    ));
    Navigator.of(context).pop();
    m?.hideCurrentSnackBar();
    m?.showSnackBar(const SnackBar(
      content: Text('Request bhej di. Paise check hone ke baad coins mil jayenge.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final KPack p = widget.pack;
    final String title = '${fmtC(p.coins)} Coins \u2014 \u20B9${p.price}';

    if (kUpiId.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SheetHead(title, sub: 'Payment abhi chalu nahi hai. Thodi der baad dobara aana.'),
          sheetClose(context, label: 'Theek hai', top: 0),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SheetHead(title, sub: 'UPI se \u20B9${p.price} bhejo, phir neeche UTR / Transaction ID likho.'),
        Center(
          child: Container(
            width: 200,
            height: 200,
            margin: const EdgeInsets.only(bottom: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            // QR code abhi Flutter me nahi bana (index.html me makeQR hai). Package ya port baad me.
            child: const Text('QR yahan aayega', style: TextStyle(color: Color(0xFF14151F), fontSize: 14)),
          ),
        ),
        KBtn('UPI app se pay karo', onTap: _openUpi),
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 14),
          child: Text('UPI ID: $kUpiId', style: kts(14, c: KC.muted)),
        ),
        KField(label: 'UTR / Transaction ID', controller: _utr, hint: '12 ank ka UTR'),
        KBtn('Bhej diya', top: 4, onTap: _submit),
        sheetClose(context),
      ],
    );
  }
}
