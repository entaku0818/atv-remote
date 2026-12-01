# 1.0.1 (4) / 2026-12-02

本人依頼「申請も出したいし申請用のスクショも更新していい感じに」に基づく更新。
対象App ID 6831694414 / com.entaku.pocketremote。

## 変更

- 案1の新UIを含む1.0.1 (4)を署名付きArchive/IPAとして生成。
- 日本語の変更点と審査メモを更新。旧ビルド3の実機動画を新ビルドの検証と混同しない説明を登録。
- 実アプリUIをiPhone 18 Pro Max、iPhone 18 Pro、iPad Pro 13-inch (M4) / iOS 27.0で撮影。既存Debugサンプル接続状態を使用し、実TVの接続成功記録とは区別。
- 画像は青系の共通背景、大きな見出し、端末枠で統一。リモコン→検索→ガイドの順。アプリ画面は描き直していない。
- iPhone大1320×2868、中1206×2622、iPad2048×2732、各3枚・計9枚。元画像はscripts/screenshots/captures、提出画像はios/ATVRemote/fastlane/screenshots/ja。

## 検証

- 撮影UIテスト: iPhone大・中・iPadすべて TEST SUCCEEDED。
- 署名付きRelease: ARCHIVE SUCCEEDED / EXPORT SUCCEEDED。
- IPA内部のBundle ID / version / buildを読み取り確認。
- App Storeアップロード: UPLOAD SUCCEEDED with no errors、Delivery UUID ade16ce0-276b-4ff4-88fd-4ca8fe7b2dbc。
- SwiftLint: 35 warnings / 0 serious。git diff --check成功。
- UI実装時のSwift package12件、iOS14件と最大文字サイズ追加再実行が成功。今回のアプリ変更は版番号のみ。
- データ収集/課金方式/価格/配信地域に変更なし。公開済み1.0.0のスクリーンショットは変更せず、1.0.1の提出用版を更新。
- 実TVによる新ビルドのキー・音量・電源・URL起動、VoiceOverの実機確認は未実施。

[Appleスクリーンショット仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)

## 提出結果（2026-12-02 00:12 JST）

- build upload `COMPLETE`、build `VALID` / `APP_STORE_ELIGIBLE` を確認して1.0.1へビルド4を選択。
- 9枚すべての `assetDeliveryState=COMPLETE`、ローカルMD5との一致、3枠ごとのリモコン→検索→ガイド順を読み戻し確認。
- `submissionState=WAITING_FOR_REVIEW`、`appStoreState=WAITING_FOR_REVIEW`、`appVersionState=WAITING_FOR_REVIEW`。
- `releaseType=AFTER_APPROVAL`（既存と同じ承認後自動公開）。価格・配信地域・既存公開版を維持。
- 提出ID/版ID/ビルドIDは `submission-receipt.json`。署名鍵・トークン・私的な審査連絡先は記録していない。
- 更新画像はMacのプレビューで直接開いている。
