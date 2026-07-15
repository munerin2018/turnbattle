// 戦闘ロジック（battle.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:turnbattle/battle/battle.dart';
import 'package:turnbattle/battle/models.dart';

void main() {
  group('防御によるダメージ軽減', () {
    test('防御中は半分（切り上げ）', () {
      expect(applyDefense(20, true), 10);
      expect(applyDefense(15, true), 8); // 7.5→8
    });
    test('防御していなければそのまま', () {
      expect(applyDefense(20, false), 20);
    });
  });

  group('HP/MPの範囲', () {
    test('HPは0未満にならない', () {
      expect(clampHp(-5, 100), 0);
    });
    test('MPは最大を超えない', () {
      expect(clampMp(10, 5), 5);
    });
  });

  group('スキル使用可否', () {
    test('MPが足りれば使える', () {
      final c = Combatant(name: 'x', maxHp: 100, maxMp: 5, mp: 3);
      expect(canUseSkill(c), isTrue);
    });
    test('MPが足りなければ使えない', () {
      final c = Combatant(name: 'x', maxHp: 100, maxMp: 5, mp: 2);
      expect(canUseSkill(c), isFalse);
    });
  });

  group('CPUの行動', () {
    test('MPが無く・HP十分なら攻撃を選ぶ', () {
      final enemy = Combatant(name: 'CPU', maxHp: 100, maxMp: 5, mp: 0);
      final player = Combatant(name: 'P', maxHp: 100, maxMp: 5);
      // mp不足＆HP満タンなので、どんな乱数でも攻撃になるはず
      expect(chooseEnemyAction(enemy, player, Random(1)), BattleAction.attack);
    });
  });
}
