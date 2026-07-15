// =============================================================
// models.dart
// ターン制バトルで使うデータの形と固定値です。
// ダメージ計算は battle.dart、画面は battle_screen.dart に分けています。
// =============================================================

// 戦況
enum BattleState { playing, win, lose }

// 行動の種類
enum BattleAction { attack, defend, skill }

String actionLabel(BattleAction a) {
  switch (a) {
    case BattleAction.attack:
      return '攻撃';
    case BattleAction.defend:
      return '防御';
    case BattleAction.skill:
      return 'スキル';
  }
}

// 戦う人（プレイヤー／CPU）
class Combatant {
  final String name;
  int hp;
  final int maxHp;
  int mp;
  final int maxMp;
  bool defending; // 防御中（次に受けるダメージが半減）

  Combatant({
    required this.name,
    required this.maxHp,
    required this.maxMp,
    int? hp,
    int? mp,
  })  : hp = hp ?? maxHp,
        mp = mp ?? 0,
        defending = false;

  bool get isDead => hp <= 0;
}

// バトルの設定値
class Rules {
  static const int maxHp = 100;
  static const int maxMp = 5;
  static const int startMp = 2;

  static const int attackMin = 12;
  static const int attackMax = 20;

  static const int skillCost = 3;
  static const int skillMin = 26;
  static const int skillMax = 36;

  static const int mpGainPerTurn = 1; // 攻撃・防御でMP回復
}
