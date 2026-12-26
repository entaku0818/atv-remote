# 日本語文字入力 1.0.5 (8)

本人「ありがとう。リリースして。」に基づくApp Storeリリース。2026-12-27 JST着手。対象App ID 6831694414 / com.entaku.pocketremote。着手時main 83dc364、origin/mainと一致。既存idle-lock文書は対象外に保全。

ASCで1.0.4 (7)公開済み、過去の提出はすべてCOMPLETE、新しい提出なしを確認。今回は1.0.5 (8)をAFTER_APPROVALで作成。タイトル「ポケットリモコン - Google TV用」・副題・説明/keywords/URLは引継ぎ、変更点と審査メモに日本語文字入力の使い方を記載。既存スクリーンショット9枚すべてCOMPLETE。

## 検証

- 機能コードは1bce38f / 83dc364。直前のSwift package16・iOS単体10・UI6、計32テスト成功とRelease未署名アーカイブ成功を引き継ぐ。今回は版番号と提出原稿のみ更新し、同じ機能テストは繰り返していない。
- `DEVELOPMENT_TEAM=4YZQY4C47E bash scripts/archive-ios.sh`: 署名付きARCHIVE SUCCEEDED / EXPORT SUCCEEDED。IPA内Bundle ID・1.0.5・8を確認。アップロードも UPLOAD SUCCEEDED with no errors。Delivery UUID `c371470d-4849-4c10-94b8-a87792d51067`。
- `git diff --check`: 成功。
- TV検索欄への実反映、個別TVアプリでの互換性は未確認。審査メモには対応機種・入力欄情報が必要なことを明記。実機検証済みとは扱わない。
- ログ: `/tmp/pocket-1.0.5-archive.log`、アップロード後は `/tmp/pocket-1.0.5-upload.log`。

## 現在の状態

2026-12-27 00:47 JST、ビルド8 VALIDを確認。1.0.5のビルドとして選択し、usesNonExemptEncryption=falseを確認して審査提出。submission/appStoreVersion双方のWAITING_FOR_REVIEWをAPIで読み戻した。releaseType=AFTER_APPROVAL（承認後自動公開）。現在は未承認・未公開。

提出ID `8191d280-c543-4ebb-af37-b1911c1eb499`。詳細はsubmission-receipt.json。準備コミット `4a0daff`。
