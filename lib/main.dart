// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、バトル画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'battle/battle_screen.dart';

void main() {
  runApp(const TurnBattleApp());
}

class TurnBattleApp extends StatelessWidget {
  const TurnBattleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ターン制ゲーム',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const BattleScreen(),
    );
  }
}
