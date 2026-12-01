# w2Y → ハブ 結果

今回範囲は実装前監査と画像提案。アプリソース変更・公開なし、ASOCompass操作なし。main f571f0cから開始、既存差分なし。リモートmain一致を読取確認。

保存先: `/Users/entaku/repository/pocket-remote/docs/ui-audit/2026-12-01/`
詳細: `report.md`、台帳: `ledger.md`、依頼: `task/pocket-remote-ui-audit.md`。

実画面: `01-home-window.png`, `02-settings-window.png`, `03-connection-failed-window.png`, `04-guide-window.png`, `05-remote-debug-sample-window.png`, `06-key-feedback-debug-sample-window.png`。
提案: `proposal-1.png`, `proposal-2.png`, `proposal-3.png`（会話の表示順、未実装）。全採用画像を保存後閲覧。

主な提案: 検索を説明より上位へ、接続失敗から大きな再試行とガイド、電源を戻る/ホームから分離、メッセージ表示時も方向キーの位置を固定、URL送信を別表示へ。設定はおおむね良好。小さい補助文字と実タップ領域・VoiceOver/文字拡大を追加検証。

確認不能: 接続情報読込失敗のため通常の接続中/ペアリング/実接続成功とTV操作。リモコン配置は既存Debugサンプルを起動して撮影し、実機接続証拠と区別した。Android/iPad/実機アクセシビリティも未検証。
検証: 現行Simulator Debug build `BUILD SUCCEEDED`。実装なしのためテスト/lint未実施。

memoは書込許可範囲外のため、依頼で許可されたrepo内代替記録を使用。memo/orchestration/board.md と tasks/resultsへこの内容の転記をハブへ依頼。ハブへの直接送信ツールはこの環境にないため本ファイルと最終報告で引継ぐ。次は提案1/2/3から改善方向の選択。選択しても今回範囲外の実装には着手しない。

## Herdrでの画像表示（追加対応）

チャット画像・ローカルMarkdown埋込が本人環境で表示されなかったため、w2Y:t2（既存の空きシェル）へ画像ビューア `view-in-herdr.py` を起動してフォーカスした。タブ名「UI画像比較｜1・2・3」。Herdr設定のexperimental.kitty_graphicsをtrueにしてreload-config成功。設定元はconfig.toml.before-pocket-remote-imagesへバックアップ。1/2/3で個別表示、aで比較、qで終了。PNGをそのままKitty graphicsで描画する読み取り専用ビューアで、アプリUI変更なし。

pane readで3案の見出しとビューア起動を確認。GhosttyのComputer Use操作は安全制約で拒否されたため、端末の画像描画そのもののスクリーンショット検証は未実施。

## 案1の実装（本人から追加承認）

案1選択後に本人が実装を明示依頼したため、iOSのRemoteViewとUIテストを変更。独立した方向キー、大きな戻る/ホーム、右上に分離した電源、URL入力シート、操作結果で位置が動かない配置を実装した。

- 実装コミット: `201bced`。
- Swift package build/test: 12 tests / 0 failures。
- iOS全体: 9 unit/integration + 5 UI tests / 0 failures、TEST SUCCEEDED。
- 最大文字サイズのアイコン修正後: 対象UIテスト1件も再成功。
- SwiftLint: 35 warnings / 0 serious。変更ファイルの警告なし。
- Android 4ゲート: BUILD SUCCESSFUL。Androidソース変更なし。
- 実装画像・比較: `implementation/`、最終QA: repoルート`design-qa.md`（passed）。
- 未確認: 実TVのキー/電源/音量/URL動作、VoiceOver、iPad/横向き/ライトの実画面。

Herdr端末内画像は本人環境で表示されなかった。Macのプレビューで元の3案を直接開いた後に本人が案1を選択した。実装画像もプレビューで直接開いて引継ぐ。監査時の「未コミット・実装なし」はその時点の記録で、追加依頼後の実装については本節を正とする。

## 申請完了（2026-12-02）

本人がApp Store申請と申請スクショ更新を追加依頼。1.0.1 (4)を署名付きArchive/IPAとして生成・アップロードし、新UIの実画面9枚へ入稿更新した。各撮影テストと画像処理完了、順序・チェックサムを確認。提出後APIで版・提出ともWAITING_FOR_REVIEWを読み戻した。承認後自動公開を維持。記録は `docs/release/1.0.1/verification.md` と `submission-receipt.json`。更新画像はMacのプレビューで直接表示済み。
