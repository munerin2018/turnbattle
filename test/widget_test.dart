// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:turnbattle/main.dart';

void main() {
  testWidgets('タイトルと行動ボタンが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const TurnBattleApp());
    await tester.pump();

    expect(find.text('ターン制ゲーム'), findsOneWidget);
    expect(find.text('攻撃'), findsOneWidget);
    expect(find.text('防御'), findsOneWidget);
  });
}
