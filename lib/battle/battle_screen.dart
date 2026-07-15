// =============================================================
// battle_screen.dart
// ターン制バトルの本体（画面と進行）。
//   ・あなたのターンに「攻撃／防御／スキル」を選ぶ
//   ・CPUが自動で行動して、交互に進む
//   ・相手のHPを0にすれば勝ち、自分が0で負け
// ダメージ計算・CPUの判断は battle.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'battle.dart';
import 'models.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  final Random _random = Random();

  late Combatant _player;
  late Combatant _enemy;
  BattleState _state = BattleState.playing;
  bool _busy = false; // CPU行動中など
  final List<String> _log = [];

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    setState(() {
      _player = Combatant(
          name: 'あなた', maxHp: Rules.maxHp, maxMp: Rules.maxMp, mp: Rules.startMp);
      _enemy = Combatant(
          name: 'CPU', maxHp: Rules.maxHp, maxMp: Rules.maxMp, mp: Rules.startMp);
      _state = BattleState.playing;
      _busy = false;
      _log
        ..clear()
        ..add('バトル開始！ あなたのターンです');
    });
  }

  void _addLog(String text) {
    _log.insert(0, text);
    if (_log.length > 6) _log.removeLast();
  }

  // -----------------------------------------------------------
  // 1回の行動を処理する（攻撃する人 actor、される人 target）
  // -----------------------------------------------------------
  void _performAction(Combatant actor, Combatant target, BattleAction action) {
    actor.defending = false; // 自分の番が来たら前の防御は解除

    switch (action) {
      case BattleAction.attack:
        final raw =
            Rules.attackMin + _random.nextInt(Rules.attackMax - Rules.attackMin + 1);
        final dmg = applyDefense(raw, target.defending);
        target.hp = clampHp(target.hp - dmg, target.maxHp);
        actor.mp = clampMp(actor.mp + Rules.mpGainPerTurn, actor.maxMp);
        _addLog('${actor.name} の攻撃！ ${target.name} に $dmg ダメージ');
        break;
      case BattleAction.defend:
        actor.defending = true;
        actor.mp = clampMp(actor.mp + Rules.mpGainPerTurn, actor.maxMp);
        _addLog('${actor.name} は身を守っている（次の被ダメ半減）');
        break;
      case BattleAction.skill:
        actor.mp = clampMp(actor.mp - Rules.skillCost, actor.maxMp);
        final raw =
            Rules.skillMin + _random.nextInt(Rules.skillMax - Rules.skillMin + 1);
        final dmg = applyDefense(raw, target.defending);
        target.hp = clampHp(target.hp - dmg, target.maxHp);
        _addLog('${actor.name} の必殺スキル！ ${target.name} に $dmg ダメージ');
        break;
    }
  }

  // -----------------------------------------------------------
  // あなたの行動
  // -----------------------------------------------------------
  Future<void> _playerAction(BattleAction action) async {
    if (_state != BattleState.playing || _busy) return;
    if (action == BattleAction.skill && !canUseSkill(_player)) return;

    setState(() => _performAction(_player, _enemy, action));

    if (_enemy.isDead) {
      setState(() => _state = BattleState.win);
      return;
    }

    // CPUのターン
    _busy = true;
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final enemyAction = chooseEnemyAction(_enemy, _player, _random);
    setState(() => _performAction(_enemy, _player, enemyAction));

    if (_player.isDead) {
      setState(() => _state = BattleState.lose);
      return;
    }

    setState(() {
      _busy = false;
      _addLog('あなたのターンです');
    });
  }

  // ===========================================================
  // 画面
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1030),
      appBar: AppBar(
        title: const Text('ターン制ゲーム'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'はじめから',
            onPressed: _newGame,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCombatant(_enemy, Colors.redAccent, isEnemy: true),
            const SizedBox(height: 8),
            Expanded(child: _buildLog()),
            _buildCombatant(_player, Colors.lightBlueAccent, isEnemy: false),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  // HP/MPパネル
  Widget _buildCombatant(Combatant c, Color color, {required bool isEnemy}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (_state == BattleState.playing && !_busy && !isEnemy)
              ? color
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isEnemy ? Icons.smart_toy : Icons.person, color: color),
              const SizedBox(width: 6),
              Text(c.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const Spacer(),
              if (c.defending)
                const Icon(Icons.shield, color: Colors.amber, size: 18),
            ],
          ),
          const SizedBox(height: 6),
          // HPバー
          Row(
            children: [
              const SizedBox(width: 28, child: Text('HP', style: TextStyle(color: Colors.white70))),
              Expanded(
                child: LinearProgressIndicator(
                  value: c.hp / c.maxHp,
                  minHeight: 12,
                  backgroundColor: Colors.white12,
                  color: c.hp > c.maxHp * 0.3 ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Text('${c.hp}/${c.maxHp}',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          // MP
          Row(
            children: [
              const SizedBox(width: 28, child: Text('MP', style: TextStyle(color: Colors.white70))),
              for (int i = 0; i < c.maxMp; i++)
                Icon(Icons.star,
                    size: 14,
                    color: i < c.mp ? Colors.amber : Colors.white24),
            ],
          ),
        ],
      ),
    );
  }

  // バトルログ
  Widget _buildLog() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in _log)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(line,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ),
          ],
        ),
      ),
    );
  }

  // 行動ボタン（または結果表示）
  Widget _buildActions() {
    if (_state != BattleState.playing) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(_state == BattleState.win ? '🎉 あなたの勝ち！' : '😢 あなたの負け…',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _newGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              child: const Text('もう一度'),
            ),
          ],
        ),
      );
    }

    final canAct = !_busy;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _actionButton('攻撃', Icons.bolt, Colors.redAccent,
                canAct ? () => _playerAction(BattleAction.attack) : null),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionButton('防御', Icons.shield, Colors.blueAccent,
                canAct ? () => _playerAction(BattleAction.defend) : null),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _actionButton(
              'スキル (${Rules.skillCost})',
              Icons.auto_awesome,
              Colors.purpleAccent,
              (canAct && canUseSkill(_player))
                  ? () => _playerAction(BattleAction.skill)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
      String label, IconData icon, Color color, VoidCallback? onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.white12,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
