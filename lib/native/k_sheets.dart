// Kahaniyon native: neeche se khulne wali sheets (index.html ke openOv('sheet') wale hisse).
// Support, FAQ, Terms/Privacy/Refund, Purchase History, Report, Play Guide, AI-not-ready.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'k_data.dart';
import 'k_state.dart';
import 'k_theme.dart';
import 'k_widgets.dart';

/// Sheet ka title (h2) + chhota muted paragraph.
class SheetHead extends StatelessWidget {
  const SheetHead(this.title, {super.key, this.sub});
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: kts(22, w: FontWeight.w700)),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(sub!, style: kts(14.5, c: KC.muted)),
            ),
        ],
      ),
    );
  }
}

/// "Band karo" jaisa ghost button jo sheet band kare.
Widget sheetClose(BuildContext ctx, {String label = 'Band karo', double top = 10}) {
  return KBtn(label, ghost: true, top: top, onTap: () => Navigator.of(ctx).pop());
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1F10),
        border: Border.all(color: const Color(0xFF5A4218)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: const TextStyle(color: Color(0xFFF3E2BD), fontSize: 14.5, height: 1.4)),
    );
  }
}

// ---------------------------------------------------------------------------
// AI abhi taiyar nahi
// ---------------------------------------------------------------------------
void showAiNotReady(BuildContext context) {
  kSheet<void>(
    context,
    (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead(
          'AI abhi taiyar nahi hai',
          sub: 'Thodi der mein dobara try karo, ya app ko update ka wait karo.',
        ),
        sheetClose(ctx, label: 'Theek hai', top: 0),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Support
// ---------------------------------------------------------------------------
class _LinkItem extends StatelessWidget {
  const _LinkItem(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(color: KC.surface2, borderRadius: BorderRadius.circular(12)),
        child: Text(label, style: kts(16, w: FontWeight.w600)),
      ),
    );
  }
}

Future<void> openMail(BuildContext context, String mail) async {
  try {
    await launchUrl(Uri.parse('mailto:$mail'), mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) kToast(context, 'Mail app nahi khul paya');
  }
}

void showSupport(BuildContext context) {
  kSheet<void>(
    context,
    (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Support', sub: 'Koi dikkat ho ya sawaal ho, hume batao.'),
        _LinkItem('Email par likho \u2014 $kSupportEmail', () => openMail(ctx, kSupportEmail)),
        sheetClose(ctx, top: 0),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// FAQ
// ---------------------------------------------------------------------------
class _FaqItem extends StatefulWidget {
  const _FaqItem(this.q, this.a);
  final String q;
  final String a;

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _open = !_open),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: KC.line))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(widget.q, style: kts(16, w: FontWeight.w600)),
            if (_open)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(widget.a, style: kts(15, c: KC.muted, h: 1.45)),
              ),
          ],
        ),
      ),
    );
  }
}

void showFaq(BuildContext context) {
  kSheet<void>(
    context,
    (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('FAQ'),
        ...kFaq.map((List<String> f) => _FaqItem(f[0], f[1])),
        sheetClose(ctx, top: 14),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Terms / Privacy / Refund (Roman Hindi <-> English)
// ---------------------------------------------------------------------------
class _LegalSheet extends StatefulWidget {
  const _LegalSheet(this.title, this.hi, this.en);
  final String title;
  final String hi;
  final String en;

  @override
  State<_LegalSheet> createState() => _LegalSheetState();
}

class _LegalSheetState extends State<_LegalSheet> {
  bool _en = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SheetHead(widget.title),
        if (widget.en.isNotEmpty)
          KBtn(
            _en ? 'Roman Hindi mein padho' : 'Read in English',
            ghost: true,
            onTap: () => setState(() => _en = !_en),
          ),
        if (widget.en.isNotEmpty) const SizedBox(height: 12),
        Text(_en ? widget.en : widget.hi, style: kts(14.5, c: KC.muted, h: 1.45)),
        const SizedBox(height: 14),
        sheetClose(context, top: 0),
      ],
    );
  }
}

void showLegal(BuildContext context, String title, String hi, String en) {
  kSheet<void>(context, (BuildContext ctx) => _LegalSheet(title, hi, en));
}

void showTerms(BuildContext context) => showLegal(context, 'Terms of Service', kTerms, kTermsEn);
void showPrivacy(BuildContext context) => showLegal(context, 'Privacy Policy', kPrivacy, kPrivacyEn);
void showRefund(BuildContext context) => showLegal(context, 'Refund Policy', kRefund, kRefundEn);

// ---------------------------------------------------------------------------
// Play Guide
// ---------------------------------------------------------------------------
void showGuide(BuildContext context, KStory s) {
  final String body = s.about.isNotEmpty ? s.about : s.sub;
  kSheet<void>(
    context,
    (BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SheetHead('Play Guide', sub: body),
        const _Notice(
          'Neeche diye options par tap karo ya apna message likho. "Kahani aage badhao" naya mod layega.',
        ),
        sheetClose(ctx, label: 'Theek hai', top: 0),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Report
// ---------------------------------------------------------------------------
class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  static const List<String> _reasons = <String>[
    'Inappropriate content',
    'Spam',
    'Bug ya error',
    'Kuch aur',
  ];
  String _reason = _reasons[0];
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Widget _labeled(String label, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: kts(14, w: FontWeight.w600)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: KC.line),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Report', sub: 'Is chat mein koi dikkat hai? Hume batao.'),
        _labeled(
          'Reason',
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: KC.surface,
              border: Border.all(color: KC.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _reason,
                isExpanded: true,
                dropdownColor: KC.bar,
                iconEnabledColor: KC.muted,
                style: kts(16),
                items: _reasons
                    .map((String r) => DropdownMenuItem<String>(value: r, child: Text(r)))
                    .toList(),
                onChanged: (String? v) {
                  if (v != null) setState(() => _reason = v);
                },
              ),
            ),
          ),
        ),
        _labeled(
          'Details (optional)',
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 5,
            style: kts(16, h: 1.4),
            cursorColor: KC.gold,
            decoration: InputDecoration(
              hintText: 'Thodi detail likho',
              hintStyle: kts(16, c: KC.muted),
              filled: true,
              fillColor: KC.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: b,
              enabledBorder: b,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: KC.gold, width: 2),
              ),
            ),
          ),
        ),
        KBtn('Report bhejo', onTap: () {
          // DEMO: asli report Firebase ('reports' collection) me jaani chahiye.
          final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
          Navigator.of(context).pop();
          m?.hideCurrentSnackBar();
          m?.showSnackBar(const SnackBar(content: Text('Report bhej diya, dhanyawad')));
        }),
        sheetClose(context, label: 'Cancel'),
      ],
    );
  }
}

void showReport(BuildContext context) {
  kSheet<void>(context, (BuildContext ctx) => const _ReportSheet());
}

// ---------------------------------------------------------------------------
// Purchase History
// ---------------------------------------------------------------------------
class _PurchaseSheet extends StatefulWidget {
  const _PurchaseSheet();

  @override
  State<_PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends State<_PurchaseSheet> {
  String _filter = 'all';

  static String _src(KPurchase r) {
    if (r.from == 'story' && r.story.isNotEmpty) return r.story;
    if (r.from == 'home') return 'Home screen';
    return '';
  }

  Widget _sumBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: KC.surface,
          border: Border.all(color: KC.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: kts(12, c: KC.muted)),
            const SizedBox(height: 2),
            Text(value, style: kts(18, w: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _row(KPurchase r) {
    String label = 'Check ho raha hai';
    Color color = const Color(0xFFE9B02A);
    if (r.status == 'paid') {
      label = 'Coins mil gaye';
      color = const Color(0xFF35C46A);
    } else if (r.status == 'rejected') {
      label = 'Reject hua';
      color = const Color(0xFFE5534D);
    }
    final String sx = _src(r);
    final TextStyle small = kts(12.5, c: KC.muted);
    final TextStyle em = kts(12.5, c: KC.gold, w: FontWeight.w600);
    Widget third;
    if (sx.isNotEmpty) {
      third = Text.rich(
        TextSpan(
          style: small,
          children: r.from == 'home'
              ? <InlineSpan>[
                  const TextSpan(text: 'Kharida: '),
                  TextSpan(text: 'Home screen', style: em),
                  const TextSpan(text: ' se'),
                ]
              : <InlineSpan>[
                  const TextSpan(text: 'Story: '),
                  TextSpan(text: r.story, style: em),
                ],
        ),
      );
    } else {
      third = Text('UTR ${r.utr}', style: small);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          const HexCoin(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(fmtWhen(r.createdAt), style: small),
                const SizedBox(height: 2),
                Text('${fmtC(r.coins)} Coins', style: kts(16.5, w: FontWeight.w700)),
                const SizedBox(height: 2),
                third,
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text('\u20B9${r.price}', style: kts(16.5, w: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(label, style: kts(12.5, w: FontWeight.w700, c: color)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final KState st = KState.i;
    if (!st.loggedIn) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SheetHead('Purchase History'),
          const EmptyText('History dekhne ke liye pehle login karo.', pad: 0),
          sheetClose(context),
        ],
      );
    }

    final List<KPurchase> rows = List<KPurchase>.of(st.purchases)
      ..sort((KPurchase a, KPurchase b) => b.createdAt.compareTo(a.createdAt));
    final List<KPurchase> paid = rows.where((KPurchase r) => r.status == 'paid').toList();
    int coins = 0;
    int rs = 0;
    for (final KPurchase r in paid) {
      coins += r.coins;
      rs += r.price;
    }

    final List<String> srcs = <String>[];
    for (final KPurchase r in rows) {
      final String x = _src(r);
      if (x.isNotEmpty && !srcs.contains(x)) srcs.add(x);
    }
    final String filter = (_filter != 'all' && !srcs.contains(_filter)) ? 'all' : _filter;
    final List<KPurchase> view =
        filter == 'all' ? rows : rows.where((KPurchase r) => _src(r) == filter).toList();

    final Map<String, List<KPurchase>> groups = <String, List<KPurchase>>{};
    for (final KPurchase r in view) {
      groups.putIfAbsent('${r.createdAt.year}-${r.createdAt.month}', () => <KPurchase>[]).add(r);
    }
    final List<Widget> list = <Widget>[];
    groups.forEach((String k, List<KPurchase> g) {
      int mp = 0;
      for (final KPurchase q in g) {
        if (q.status == 'paid') mp += q.price;
      }
      list.add(Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(monthFull(g.first.createdAt), style: kts(19, font: kSerif, c: KC.gold)),
            if (mp > 0) Text('\u20B9${fmtC(mp)}', style: kts(13, w: FontWeight.w600, c: KC.muted)),
          ],
        ),
      ));
      for (int i = 0; i < g.length; i++) {
        list.add(Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: i == g.length - 1 ? Colors.transparent : KC.line)),
          ),
          child: _row(g[i]),
        ));
      }
    });

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SheetHead('Purchase History'),
        if (paid.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Row(
              children: <Widget>[
                _sumBox('Kul coins mile', fmtC(coins)),
                const SizedBox(width: 8),
                _sumBox('Kul kharch', '\u20B9${fmtC(rs)}'),
                const SizedBox(width: 8),
                _sumBox('Purchase', '${paid.length}'),
              ],
            ),
          ),
        if (srcs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <String>['all', ...srcs].map((String f) {
                  final bool on = f == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on ? KC.text : KC.surface,
                          border: Border.all(color: on ? KC.text : KC.line),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          f == 'all' ? 'All' : f,
                          style: kts(13.5, w: FontWeight.w600, c: on ? KC.bar : KC.text),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        if (rows.isEmpty)
          const EmptyText('Abhi koi purchase nahi hui hai.', pad: 0)
        else
          ...list,
        sheetClose(context),
      ],
    );
  }
}

void showPurchaseHistory(BuildContext context) {
  kSheet<void>(context, (BuildContext ctx) => const _PurchaseSheet());
}
