// =============================================================
// battle.dart
// 戦闘の「計算」だけを集めた純粋ロジック。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'dart:math';

import 'models.dart';

// 防御を考慮したダメージ。防御中は半分（端数は切り上げ）。
int applyDefense(int rawDamage, bool defending) {
  return defending ? (rawDamage / 2).ceil() : rawDamage;
}

// HPを 0〜maxHp に収める
int clampHp(int hp, int maxHp) => hp.clamp(0, maxHp);

// MPを 0〜maxMp に収める
int clampMp(int mp, int maxMp) => mp.clamp(0, maxMp);

// スキルが使えるか（MPが足りているか）
bool canUseSkill(Combatant c) => c.mp >= Rules.skillCost;

// CPUの行動を決める簡単なAI。
//   ・MPが足りてたまに必殺（スキル）
//   ・HPが少ないときはたまに防御
//   ・それ以外は攻撃
BattleAction chooseEnemyAction(Combatant enemy, Combatant player, Random rng) {
  if (canUseSkill(enemy) && rng.nextDouble() < 0.5) {
    return BattleAction.skill;
  }
  if (enemy.hp < enemy.maxHp * 0.3 && rng.nextDouble() < 0.4) {
    return BattleAction.defend;
  }
  return BattleAction.attack;
}
