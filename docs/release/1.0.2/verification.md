# 1.0.2 (5) / 2026-12-05

本人依頼「ASOkaete」「申請して」に基づく更新。App ID 6831694414 / com.entaku.pocketremote。

- 日本語サブタイトルを「リモコンを無くしてしまったあなたに」に変更。説明文の冒頭も同じ訴求に変更し、接続条件の説明を維持。
- 公開済み1.0.1 (4)から機能・UI変更なし。申請用に版番号のみ1.0.2 (5)へ更新。
- App Store Connectでサブタイトル・説明文・変更点・審査メモを更新し、読み戻し確認済み。
- 既存スクリーンショット9枚の引き継ぎと全件COMPLETEを確認。
- 承認後自動公開を維持。

## 検証

- `bash scripts/verify-ios.sh`: SwiftLint 35 warnings / 0 serious、Swift package 12件、iOS単体9件・UI 5件すべて成功。`TEST SUCCEEDED` / `ARCHIVE SUCCEEDED`。
- `DEVELOPMENT_TEAM=4YZQY4C47E bash scripts/archive-ios.sh`: 署名付き`ARCHIVE SUCCEEDED` / `EXPORT SUCCEEDED`。
- IPA内部のBundle ID、バージョン1.0.2、ビルド5を確認。
- `xcrun altool --upload-app`: `UPLOAD SUCCEEDED with no errors`。Delivery UUID `160594ba-e755-49d6-a2d1-622fa0c31e01`。
- `git diff --check`: 成功。
- ローカルログ: `/tmp/pocket-1.0.2-verify.log`、`/tmp/pocket-1.0.2-archive.log`、`/tmp/pocket-1.0.2-upload.log`。
- TVの新たな実機操作検証は実施していない。

## 提出結果（2026-12-05 00:45 JST）

- build 5 `VALID`を確認し、1.0.2へ選択。輸出コンプライアンスは既存と同じ`usesNonExemptEncryption=false`。
- 提出とバージョン双方で`WAITING_FOR_REVIEW`を読み戻し確認。
- `releaseType=AFTER_APPROVAL`（承認後自動公開）。
- 詳細な提出レシートは`submission-receipt.json`。
