# ストアスクリーンショット

ClipKit・nemuの見出し＋端末フレーム構成を参考に、実際のアプリUIをXCTestで撮影して合成する。
画面を描き直すモックViewは使わない。接続先と接続状態のみDebug限定のサンプルデータを使い、
TV実機の接続成功を示す検証記録とは区別する。撮影用コードはReleaseではコンパイルされない。

- iPhone大: 1320 × 2868
- iPhone中（現行必須枠）: 1206 × 2622
- iPad: 2048 × 2732
- 各3枚: リモコン、検索、接続ガイド（iPhone大・中、iPadの計9枚）
- `captures/`: XCTestから書き出した未加工のアプリ画面
- `compose.swift`: 背景・見出し・端末枠を付加するAppKitスクリプト
- 出力: `ios/ATVRemote/fastlane/screenshots/ja/`

## 再撮影

`ATVRemoteUITests/ATVRemoteUITests/testStoreScreenshots` をiPhoneとiPadのSimulatorで実行する。
`xcrun xcresulttool export attachments --path <result.xcresult> --output-path <export-dir>`
で出力し、manifest.jsonの画面名に従ってcapturesへコピーする。

## 再生成

リポジトリルートから:

```sh
swiftc scripts/screenshots/compose.swift -o /tmp/pocketremote-compose
for device in iphone ipad; do
  /tmp/pocketremote-compose scripts/screenshots/captures/$device-remote.png ios/ATVRemote/fastlane/screenshots/ja/01-$device-remote.png remote $device
  /tmp/pocketremote-compose scripts/screenshots/captures/$device-home.png ios/ATVRemote/fastlane/screenshots/ja/02-$device-home.png home $device
  /tmp/pocketremote-compose scripts/screenshots/captures/$device-guide.png ios/ATVRemote/fastlane/screenshots/ja/03-$device-guide.png guide $device
done
```

## 2026-12-02 / 1.0.1 (4) の更新

新UIをiPhone 18 Pro Max、iPhone 18 Pro、iPad Pro 13-inch (M4) / iOS 27.0で撮り直した。
`testStoreScreenshots` は各端末で成功。提出用画像は実アプリの撮影をそのまま用い、アプリ画面を描き直していない。
`iphone-medium` モードで1206×2622の画像を生成できる。App Store Connectの枠は大=`APP_IPHONE_67`、中=`APP_IPHONE_61`、iPad=`APP_IPAD_PRO_3GEN_129`。
Appleの現在の必須枠（iPhone Dynamic Island中・iPad 13インチ）を確認し、中サイズも追加した。

```sh
/tmp/pocket-remote-compose scripts/screenshots/captures/iphone-medium-remote.png ios/ATVRemote/fastlane/screenshots/ja/01-iphone-medium-remote.png remote iphone-medium
```

[Appleのスクリーンショット仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)
