# 日本語文字入力 1.0.5 (8)

本人「ありがとう。リリースして。」に基づくApp Storeリリース。2026-12-27 JST着手。対象App ID 6831694414 / com.entaku.pocketremote。着手時main 83dc364、origin/mainと一致。既存idle-lock文書は対象外に保全。

ASCで1.0.4 (7)公開済み、過去の提出はすべてCOMPLETE、新しい提出なしを確認。今回は1.0.5 (8)をAFTER_APPROVALで作成。タイトル「ポケットリモコン - Google TV用」・副題・説明/keywords/URLは引継ぎ、変更点と審査メモに日本語文字入力の使い方を記載。既存スクリーンショット9枚すべてCOMPLETE。

## 検証

- 機能コードは1bce38f / 83dc364。直前のSwift package16・iOS単体10・UI6、計32テスト成功とRelease未署名アーカイブ成功を引き継ぐ。今回は版番号と提出原稿のみ更新し、同じ機能テストは繰り返していない。
- `DEVELOPMENT_TEAM=4YZQY4C47E bash scripts/archive-ios.sh`: 署名付きARCHIVE SUCCEEDED / EXPORT SUCCEEDED。IPA内Bundle ID・1.0.5・8を確認。アップロード処理中。
- `git diff --check`: 成功。
- TV検索欄への実反映、個別TVアプリでの互換性は未確認。審査メモには対応機種・入力欄情報が必要なことを明記。実機検証済みとは扱わない。
- ログ: `/tmp/pocket-1.0.5-archive.log`、アップロード後は `/tmp/pocket-1.0.5-upload.log`。

## 現在の状態

新版作成・メタデータ保存・署名付きIPA書き出し完了。審査提出後に実状態を追記する。公開済みとは扱わない。
