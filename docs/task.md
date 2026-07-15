## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `turnbattle`）
* 戦闘ロジック（防御による軽減・HP/MP範囲・スキル可否・CPU判断：純粋ロジック）
* バトル本体（交互ターン・攻撃/防御/スキル・MP管理・バトルログ・勝敗）
* CPU AI（攻撃中心＋たまにスキル/防御）
* HP/MPパネル・行動ボタン・結果表示・はじめから
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## 作業中

* 動作確認・調整（ダメージ量・MPバランス）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] 攻撃/被弾アニメ・効果音
* [ ] 状態異常（毒・麻痺）や回復スキルの追加
* [ ] 複数の敵・難易度選択
* [ ] CPUの賢さ強化
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/battle/models.dart` … 状態・行動・Combatant・Rules
  * `lib/battle/battle.dart` … ダメージ計算・CPU判断（純粋ロジック）
  * `lib/battle/battle_screen.dart` … バトル本体（進行・画面）
* テスト:
  * `test/widget_test.dart` … 画面表示
  * `test/battle_test.dart` … 軽減・範囲・スキル可否・CPU
