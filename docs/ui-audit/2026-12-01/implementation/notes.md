# 案1のiOS実装

ユーザーが案1を選択し、2026-12-01に実装を明示依頼。監査のみの当初範囲から、iOSリモコン画面の実装へ移行した。Android版・接続プロトコルは変更対象外。

- 独立した最大96ptの方向キー（小幅画面では幅に合わせて縮小）、青いOK、大きな戻る/ホーム。
- TV電源はナビゲーション右上へ分離。既存のキー送信処理を使用。
- 音量は56ptの独立キー、URL入力は専用シート。URL検証、履歴、送信結果表示を保持。
- URL入力値はRemoteViewが所有し、シートを閉じても保持。接続状態は既存RemoteViewModelが正本。
- 操作結果は高さを確保したスクロール領域へ表示し、表示前後で方向キーが動かない。Dynamic Typeでは領域も拡大する。
- 通常画面は端末の高さに合わせ下方へ操作群を配置し、狭い画面/大きな文字では画面全体をスクロールできる。
- モック内の「改善提案・未実装」「親指リモコン」はコンセプトの見出しのため、アプリ本体には追加しない。ネイティブの戻る/TV名/電源とシステム外観を使用する。

実TVでの送信、電源/音量の機種依存挙動、VoiceOverの実機読上げ、iPad/横向きでの実UIは未検証。スクリーンショットは既存Debugサンプル状態で、実接続成功の証拠ではない。

## 検証

- Swift package: `swift build && swift test` → 12 tests, 0 failures。
- iOS: `xcodebuild test -project ios/ATVRemote/ATVRemote.xcodeproj -scheme ATVRemote -configuration Debug -destination 'platform=iOS Simulator,id=A95C0C01-4328-44C6-B4DD-0BE379EB5B49' -derivedDataPath /tmp/pocket-remote-ui-audit-build -resultBundlePath /tmp/pocket-remote-ui-verified.xcresult -parallel-testing-enabled NO -enableCodeCoverage NO CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES`。
- SwiftLint: `swiftlint lint --no-cache` → 35 warnings, 0 serious（変更したRemoteViewとUITestsに警告なし）。
- Android: `./gradlew :atvremotekit:test :cli:compileKotlin :app:lintDebug :app:assembleDebug` → BUILD SUCCESSFUL、62 actionable tasks。
- `git diff --check` → 成功。

最初の最大文字サイズUIテストは、ホームのTV一覧が画面下にあるのにスクロールせずタップしたため失敗。テストで一覧へスクロールするよう修正し、対象再実行でTEST SUCCEEDED。その後、ラベル色・方向キー寸法の調整を含む最終ソースを全テストで再検証した。

- iOS全体: 9 unit/integration + 5 UI tests、0 failures、TEST SUCCEEDED。最大文字サイズの最終撮影でアイコンのはみ出しを見つけ、アイコンだけ拡大上限を設定。対象テストを追加再実行。

- アイコン上限の修正後: 最大文字サイズの対象テスト1件を再実行し、0 failures / TEST SUCCEEDED。撮影画像を保存・再閲覧し、アイコンのはみ出し解消を確認。通常文字サイズの外観はこの上限制御で変化しない。

## 保存状態

アプリ実装とUIテストはローカルmainの `201bced` にコミット済み。資料のコミットとpushをまとめた操作は、自動承認審査が「コード/監査資料のリモート公開に明示承認なし」として実行前に拒否した。リモート反映は未実施。資料はローカルに保存済み、承認待ち。

ユーザーがpush確認へ「おk」と明示承認。実装と検証資料を通常の履歴でmainへ反映する。
