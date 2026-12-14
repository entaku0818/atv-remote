# 1.0.3 (6) / 2026-12-15

本人「リリースしてや」により新版作成・ビルド更新・審査提出・承認後公開まで承認。直前の保存限定から範囲を更新。

App ID 6831694414 / com.entaku.pocketremote。日本語タイトルのみ「ポケットリモコン - Google TV用」（21文字）へ変更。副題/keywords/説明/価格/画像は従来どおり。機能・UI変更なし。提出に必要な版番号、変更点、審査メモを更新。

## 認証・ASC保存

通常Chromeの既存ASCセッションで同一チームのIssuer IDと有効なfastlane/App ManagerキーR2Q4FFAG8Dを確認。正式な共通保管先の鍵を使いAPI認証成功、対象Bundle IDを照合。無関係repoの.env利用なし。

1.0.3をAFTER_APPROVALで作成。App情報のja/nameだけをPATCHして読み戻し、他属性一致を確認。Chrome CUAの再表示でも新タイトル・副題維持を確認。既存画像9枚COMPLETE、説明/keywords等の維持をAPIで確認。レビュー連絡先は出力・保存せず。

## 検証

- `bash scripts/verify-ios.sh`: SwiftLint既存35 warnings/0 serious、Swift package12、iOS単体9・UI5テスト成功、TEST SUCCEEDED / ARCHIVE SUCCEEDED。
- 初回sandbox内実行はSwiftキャッシュ/Simulatorアクセス制限で停止。通常権限で同スクリプトを再実行して完了。
- `DEVELOPMENT_TEAM=4YZQY4C47E bash scripts/archive-ios.sh`: ARCHIVE SUCCEEDED / EXPORT SUCCEEDED。
- IPA内Bundle ID・1.0.3・6をplistから照合。
- `xcrun altool --upload-app`: UPLOAD SUCCEEDED with no errors。Delivery UUID `6b88b596-bf9f-46c8-9095-16951b5af3c8`。
- ログ: /tmp/pocket-1.0.3-{verify,archive,upload}.log。
- TV実機の追加検証なし（機能変更なし）。既存idle-lock草稿を保全。

## 提出状態

2026-12-15 00:31 JST、ビルド6 VALIDを確認し1.0.3へ選択。暗号化申告usesNonExemptEncryption=false。審査提出後、submissionとappStoreVersion双方のWAITING_FOR_REVIEWを読み戻し確認。releaseType=AFTER_APPROVAL（承認後自動公開）。

Chrome CUAでも「1.0.3 審査待ち」、選択ビルド6、自動リリース選択を確認。現時点では未承認・未公開。提出ID等はsubmission-receipt.json。準備・検証コミットb0ead9f。
