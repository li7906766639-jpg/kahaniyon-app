// Preview entry: sirf nayi native screens dekhne ke liye.
//   flutter run -t lib/main_native.dart
// Purani lib/main.dart ko bilkul nahi chhua gaya hai.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:kahaniyon_app/native/k_root.dart';
import 'package:kahaniyon_app/native/k_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[DeviceOrientation.portraitUp]);
  KState.i.seedDemo(); // DEMO data: 2 chats + purchase history, sirf preview ke liye
  runApp(const NativeApp());
}
