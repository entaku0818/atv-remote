# ポケットリモコン 現行UI監査 / 改善提案

本書は実装前監査の記録。後続の本人依頼による案1のiOS実装は [実装記録](implementation/notes.md) と repoルートの design-qa.md を参照。

2026-12-01、専用スペースw2Y。対象は iPhone 18 Pro / iOS 27.0 Simulator、日本語・ダーク表示。現行ビルドの実画面。旧ストア画像は監査根拠に使用していない。アプリUIの変更・公開なし。

## 現行フローと健全性

1. **接続前・検索：改善余地あり。** [現行画像](01-home-window.png)。同じWi-Fiや電源の前提説明、再検索、IP入力があるのはよい。大きな紹介欄が検索より上を占め、ヘルプ入口は初期表示の下。探索中/見つからない状態の区切りも読み取りづらい。検索結果と次の行動を上位に、前提説明は短い一文＋ガイドへ。課金説明は設定や初回説明へ移す案。
2. **設定：おおむね良好。** [現行画像](02-settings-window.png)。保存場所・プライバシー・ライセンスが整理されている。最初の操作が赤い履歴消去で、通常の情報確認より目立つ。アプリ情報を先、履歴管理を後ろへ。削除実行は行っていない。確認ダイアログの存在はソースで確認。
3. **手動IP接続→失敗：復帰導線に改善余地。** [現行画像](03-connection-failed-window.png)。192.0.2.1（文書用アドレス）を使用。接続情報を読み込めない旨と再接続、戻るが表示された。通常の接続中は瞬時に通過して未撮影。エラーは赤い文章で、主行動の再接続が小さく上方にある。原因に応じた短い見出し、読みやすい本文、大きな再試行、ガイドへの入口を提案。これはTV通信エラーの検証ではない。未署名SimulatorビルドのためKeychain関連の制約が疑われるが、原因の確定はしていない。
4. **接続ガイド：内容は充実、文章量に改善余地。** [現行画像](04-guide-window.png)。Wi-Fi・許可・コード入力の順序は明確。各段落が長く、3番目のコード説明は下方。最初に3つの短い確認項目を表示し、詳細を展開する構成を提案。
5. **主要リモコン配置：改善余地あり（Debugサンプル）。** [現行画像](05-remote-debug-sample-window.png)。既存の `--store-screenshots` を使用し、接続状態とTV名だけサンプル。方向キーと青いOKの主従は明確。電源が戻る・ホームと同じ列にあり誤操作のリスク。頻用の戻る/ホームを大きくし、電源を離す。方向キーを下寄りに配置し、URL入力は別表示へ移す。片手操作の改善仮説であり、親指の到達性は実機試験が必要。
6. **キー操作後：位置安定性に改善余地（Debugサンプル）。** [現行画像](06-key-feedback-debug-sample-window.png)。OKタップで切断エラーを表示。メッセージの挿入により方向キー群が下へ移動することを画像5と比較確認。連続操作のためメッセージ枠を予約するか、コントローラ外に固定表示する。上の接続済み表示との同居はサンプル状態由来なので製品不具合と断定しない。TVへのキー送信成功は未確認。

## アクセシビリティ

- 画像5の方向キーはソース上64ptの内容領域で、AXにも「上・左・決定・右・下」のラベルがある。状態もアイコンと文字で表現されており色だけに依存していない。
- 画像1・4・5の補助説明は小さな灰色文字。文字拡大時の再配置と実際のコントラスト測定が必要。見た目だけで不適合と断定しない。
- 画像5の音量・履歴はアイコン中心。AXでは音量を下げる/消音/音量を上げる/送った履歴を確認した。見える短いラベルも検討する。小さな履歴やシステムキーは実タップ領域を測定する（画像から44pt未満とは断定しない）。
- VoiceOver読み順、状態更新の読み上げ、最大Dynamic Type、スイッチ操作、ライトモード、横向き、iPad、実機での片手操作は未検証。準拠保証はしない。

## 対応実装・アーキテクチャ

iOS deployment target 17.0。SwiftUI DeviceListView → RemoteView、RemoteViewModelの接続フェーズ、SettingsView。ATVRemoteKitが発見・証明書・ペアリング・送信を担う。Debugのみサンプル接続状態とログ表示あり。AndroidはminSdk 26 / targetSdk 36、Kotlin/Compose、別RemoteViewModel/RemoteScreenを持つ。Android実UIをiOSから推定していない。

## 検証と制約

- `xcodebuild -project ios/ATVRemote/ATVRemote.xcodeproj -scheme ATVRemote -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/pocket-remote-ui-audit-build CODE_SIGNING_ALLOWED=NO build` → **BUILD SUCCEEDED**。
- アプリソースを編集せずSimulatorへinstall/launch。Xcode MCPはCoreSimulator版不一致で使えなかったが、simctlとDevice Hubのネイティブ操作で撮影できた。Chrome/Playwrightは使用していない。
- 各採用画像は保存後に実際に開いて確認した。00-simulator.pngは起動待ちの黒画面のため棄却。01-launch.pngも採用根拠にせず、採用版は*-window.png。
- TVを選ぶ実探索結果、ローカルネットワーク許可ダイアログ、通常の接続中、ペアリングコード、接続成功、実キー送信、電源/音量/URL起動、切断からの実復帰は未確認。
- 実装なしのためbuild以外のテスト/lintは実施対象外。既存テストを実行したとは主張しない。

## 比較画像（現行と未実装提案を区別）

- [提案1](proposal-1.png) / [提案2](proposal-2.png) / [提案3](proposal-3.png)。会話で表示された順序に対応する。すべてAI生成の静止画で、動作・寸法・アクセシビリティを検証した実装ではない。
- 3案とも現行画像をImage Genへ添付。現行の黒/青を維持し、電源の分離と主要キーの拡大、URL送信の別表示を探索。初回生成にはコンセプト名が大きく入っており、製品タイトル変更の決定ではない。
- 選択後に固定配置、最大文字サイズ、実際の片手到達性、URL入力までの追加1操作を評価する。静止画だけで「片手で確実に使える」とは判断しない。

| 現行実UI（接続状態のみDebugサンプル） | 未実装提案1 | 未実装提案2 | 未実装提案3 |
|---|---|---|---|
| ![現行](05-remote-debug-sample-window.png) | ![提案1](proposal-1.png) | ![提案2](proposal-2.png) | ![提案3](proposal-3.png) |

上記現行画像には証拠保存のためDevice Hubの枠も含む。提案はアプリ内容のみ。同比率のピクセル一致比較ではなく、操作優先順位の比較に使う。

## 現行画像一覧（今回撮影・保存後に閲覧済み）

![1 接続前](01-home-window.png)
![2 設定](02-settings-window.png)
![3 接続情報読込失敗](03-connection-failed-window.png)
![4 接続ガイド](04-guide-window.png)
![5 リモコン・Debugサンプル](05-remote-debug-sample-window.png)
![6 操作結果・Debugサンプル](06-key-feedback-debug-sample-window.png)
