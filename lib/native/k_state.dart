// Kahaniyon native screens: chhota sa state (abhi demo, backend se juda nahi).
// Baad me yahin Firebase / DeepSeek jodna hai.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'k_data.dart';

class KMsg {
  KMsg({required this.fromUser, required this.text, this.typing = false});
  final bool fromUser;
  String text;
  bool typing;
}

class KChat {
  final List<KMsg> messages = <KMsg>[];
  DateTime updated = DateTime.now();
}

class KPurchase {
  const KPurchase({
    required this.utr,
    required this.coins,
    required this.price,
    required this.status,
    required this.createdAt,
    this.from = '',
    this.story = '',
  });
  final String utr;
  final int coins;
  final int price;
  final String status; // pending | paid | rejected
  final DateTime createdAt;
  final String from; // 'home' | 'story' | ''
  final String story;
}

class KPack {
  const KPack(this.id, this.coins, this.price);
  final String id;
  final int coins;
  final int price;
}

const List<KPack> kPacks = <KPack>[
  KPack('p29', 800, 29),
  KPack('p79', 1452, 79),
  KPack('p119', 2192, 119),
  KPack('p199', 3630, 199),
  KPack('p249', 4750, 249),
];

const int kCoinCost = 10;
const int kMsgMax = 400;

class KState extends ChangeNotifier {
  KState._();
  static final KState i = KState._();

  // ---- user ----
  String name = 'Tum';
  String phone = '';
  String email = '';
  String gender = '';
  bool loggedIn = false;
  bool onboarded = false; // welcome screen ho chuki?
  String uid = 'guest';
  DateTime? joined;
  int coins = 100;

  // ---- theme ----
  bool light = false;
  bool coinDark = false;

  // ---- data ----
  final Map<String, KChat> chats = <String, KChat>{};
  final Map<String, int> unread = <String, int>{};
  final Map<String, int> pop = <String, int>{};
  final List<KPurchase> purchases = <KPurchase>[];
  String selPack = 'p79';

  KStory? story(String id) {
    for (final KStory s in kStories) {
      if (s.id == id) return s;
    }
    return null;
  }

  int popOf(String id) {
    final KChat? c = chats[id];
    final int local = c == null ? 0 : c.messages.where((KMsg m) => !m.typing).length;
    final int cloud = pop[id] ?? 0;
    return local > cloud ? local : cloud;
  }

  int get totalUnread {
    int t = 0;
    unread.forEach((String k, int v) {
      if (chats[k] != null) t += v;
    });
    return t;
  }

  /// Jin kahaniyon me chat shuru hui hai (naya pehle).
  List<KStory> continueList() {
    final List<KStory> out = <KStory>[];
    for (final KStory s in kStories) {
      final KChat? c = chats[s.id];
      if (c != null && c.messages.isNotEmpty) out.add(s);
    }
    out.sort((KStory a, KStory b) => chats[b.id]!.updated.compareTo(chats[a.id]!.updated));
    return out;
  }

  void toggleLight() {
    light = !light;
    notifyListeners();
  }

  void toggleCoinDark() {
    coinDark = !coinDark;
    notifyListeners();
  }

  void selectPack(String id) {
    selPack = id;
    notifyListeners();
  }

  void saveProfile({required String newName, required String newPhone}) {
    name = newName.trim().isEmpty ? 'Tum' : newName.trim();
    phone = newPhone.trim();
    notifyListeners();
  }

  void markRead(String id) {
    if ((unread[id] ?? 0) != 0) {
      unread[id] = 0;
      notifyListeners();
    }
  }

  void send(String storyId, String text) {
    final String t = text.trim();
    if (t.isEmpty) return;
    final KChat c = chats.putIfAbsent(storyId, () => KChat());
    c.messages.add(KMsg(fromUser: true, text: t));
    final KMsg typing = KMsg(fromUser: false, text: '', typing: true);
    c.messages.add(typing);
    c.updated = DateTime.now();
    notifyListeners();
    // DEMO jawab: asli AI (DeepSeek) abhi Flutter se nahi juda.
    Timer(const Duration(milliseconds: 900), () {
      typing.typing = false;
      typing.text = '*Demo jawab:* AI abhi Flutter se connect nahi hai. DeepSeek jodne ke baad yahan asli jawab aayega.';
      c.updated = DateTime.now();
      notifyListeners();
    });
  }

  void deleteMessage(String storyId, KMsg m) {
    chats[storyId]?.messages.remove(m);
    notifyListeners();
  }

  void replay(String storyId) {
    chats.remove(storyId);
    unread.remove(storyId);
    notifyListeners();
  }

  void deleteChat(String storyId) {
    chats.remove(storyId);
    unread.remove(storyId);
    notifyListeners();
  }

  void eraseAll() {
    chats.clear();
    unread.clear();
    name = 'Tum';
    phone = '';
    email = '';
    gender = '';
    loggedIn = false;
    onboarded = false;
    uid = 'guest';
    notifyListeners();
  }

  void login(String mail) {
    loggedIn = true;
    email = mail;
    uid = 'a1b2c3d4'; // DEMO id; asli Firebase uid baad me
    joined ??= DateTime.now();
    notifyListeners();
  }

  void logout() {
    loggedIn = false;
    onboarded = false;
    email = '';
    uid = 'guest';
    notifyListeners();
  }

  void finishWelcome({required String newName, required String newPhone, required String newGender}) {
    name = newName.trim().isEmpty ? 'Tum' : newName.trim();
    phone = newPhone.trim();
    gender = newGender;
    onboarded = true;
    notifyListeners();
  }

  void addPurchase(KPurchase p) {
    purchases.insert(0, p);
    notifyListeners();
  }

  /// Sirf dekhne (preview) ke liye namune ka data bharta hai.
  void seedDemo() {
    if (chats.isNotEmpty) return;
    final DateTime now = DateTime.now();

    final KChat a = KChat();
    a.messages.add(KMsg(fromUser: true, text: 'Main yahan galti se aa gaya, mujhe jaane do.'));
    a.messages.add(KMsg(
        fromUser: false,
        text: '*Ayra ek pal tumhe dekhti hai, phir halka sa muskurati hai.*\n\nGalti se? Is shehar me kuch bhi galti se nahi hota.'));
    a.updated = now.subtract(const Duration(days: 1));
    chats['rani'] = a;
    unread['rani'] = 2;

    final KChat b = KChat();
    b.messages.add(KMsg(fromUser: true, text: 'Contract me saat shartein kaun si hain?'));
    b.messages.add(KMsg(
        fromUser: false,
        text: '*Aarav file tumhari taraf sarkata hai.*\n\nPehle padh lo. Phir sawaal poochna.'));
    b.updated = now.subtract(const Duration(minutes: 20));
    chats['contract'] = b;

    pop['rani'] = 12400;
    pop['contract'] = 8600;
    pop['haveli'] = 5300;
    pop['campus'] = 2100;
    pop['address'] = 940;

    purchases.addAll(<KPurchase>[
      KPurchase(
          utr: '412345678901',
          coins: 1452,
          price: 79,
          status: 'paid',
          createdAt: now.subtract(const Duration(days: 3)),
          from: 'home'),
      KPurchase(
          utr: '412345678777',
          coins: 800,
          price: 29,
          status: 'pending',
          createdAt: now.subtract(const Duration(hours: 5)),
          from: 'story',
          story: 'Raat ki rani'),
    ]);
  }
}
