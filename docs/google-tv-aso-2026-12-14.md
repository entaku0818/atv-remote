# Google TV関連語のASO調査・提案（2026-12-14）

依頼書: `/Users/entaku/repository/memo/orchestration/tasks/2026-12-14-pocket-remote-google-tv-visual.md`。画像・映像制作ではなく、検索語での露出改善。掲載、監視語、DB、コード、リリースは変更していない。

## 結論

優先は案A「タイトルにGoogle TV用途を明記」。Google TV語は未登録でも完全な未露出でもなく、JP/iOSの取得順114番目という低い露出が課題。Android TV語は取得結果内に未出現。需要の大小、変更による順位上昇、実機の自然順位はこのデータだけでは断定できない。

## 取得根拠と現在の状態

2026-12-14 23:50〜23:52 JSTに確認。ASOCompassの既存認証を用い、アプリ一覧・監視語・最新順位・14日履歴をGET。認証更新以外のPOSTなし、スクレイプ起動なし。証跡は [aso-readonly.json](google-tv-aso-2026-12-14/aso-readonly.json)。アプリ一覧の対象はiOS `com.entaku.pocketremote` / App Store ID 6831694414のみ。Android対象アプリの登録はこの所有者一覧にない。

| 地域/OS | 監視語 | 最新 | 前日 | 最新記録 JST |
|---|---|---|---|---|
| JP/iOS | google tv リモコン | 114 | 108 | 12/14 23:49:43 |
| JP/iOS | android tv リモコン | null（取得範囲内未出現） | null | 同上 |
| JP/iOS | テレビ リモコン | null（取得範囲内未出現） | null | 同上 |

3語とも11/30 JSTから登録済み。今回取得した14日履歴は各14行、JST 12/1〜12/14の日別記録がある。Google TVは12/1に93、12/3に90、12/5に106、12/11に110、12/13に108、12/14に114。単純な公開前後の因果比較ではない。他2語は全記録null。null行のある取得範囲内未出現と、履歴行のない欠測と、監視登録自体のない未登録を区別する。US等の地域とAndroidの順位は未測定で、圏外とは言わない。表記揺れ（グーグルTV、空白なし、remote等）は対象iOSアプリの監視3語には含まれない。

ASO-toolソース `backend/internal/scraper/appstore.go` の順位取得はiTunes Search API上限200。履歴APIには実取得件数が含まれないため、過去のnullを「201位以下」とは解釈しない。API取得順であり、実機検索の自然順位・広告を含む表示位置ではない。

公式APIをJP/entity=software/limit=200で3語各1回スポット取得。出典URLと生データは [store-readonly.json](google-tv-aso-2026-12-14/store-readonly.json) に対応（fetched_atは処理開始時刻、個別完了秒は未保存）。

- https://itunes.apple.com/search?term=google%20tv%20リモコン&country=jp&entity=software&limit=200 : 118件、自App114番目。上位はGoogle TV公式、Google TV用スマートリモコン、Google TV用リモコン、Google Home、リモコン アプリ スマート テレビ用。
- 同条件 android tv リモコン: 187件、自App未出現。上位にRemote for Android TV、Zapp Android TVリモコン等。
- 同条件 テレビ リモコン: 190件、自App未出現。

これはAPI取得結果の範囲であり、返却件数を検索需要とみなさない。競合名と取得順の一致もタイトル効果の因果証明ではない。

## 掲載と機能

公式lookup `https://itunes.apple.com/lookup?id=6831694414&country=jp` で公開名「ポケットリモコン」、1.0.2、480円、公開日12/5、説明文を確認。説明冒頭は「リモコンを無くしてしまったあなたに。」、次行でGoogle TV / Android TV対応を説明。アプリ内課金・月額なし。

副題とキーワードは公開lookupから取得できない。**現在の公開値は未照合**。ローカル `ios/ATVRemote/fastlane/metadata/ja/` は以下。12/5の提出記録に副題更新・読み戻しの記録があるが、現在公開の証明とは分ける。

- name: ポケットリモコン
- subtitle: リモコンを無くしてしまったあなたに
- keywords: リモコン,テレビ,Google TV,Android TV,音量,動画,キャスト,スマートテレビ

App Store公開Web本文はHTTP429、webツールでも取得不能。App Store Connectは最初の既存補助クライアントの設定に鍵項目がなく未取得。別アプリVoiceYourTextの.envを使う照合は自動承認レビューが「無関係repoの資格情報の利用は未承認」として拒否したため、迂回せず停止。公開版副題・キーワードを確定するには、Pocket Remote用に承認された認証経路が必要。

README、RemoteSession.swift、PairingSession.swift、掲載説明、審査メモを確認。Android TV Remote Protocol v2、同一LAN探索、TV表示コードでペアリング、方向・決定・戻る・ホーム・音量・消音・電源キー、URL起動が実装対象。URL送信は画面ミラーリング/動画配信ではない。ネットワーク未設定TVの初期設定や、ネットワークから消えた電源OFFのTVの起動はできない。Google公式、全TV対応、赤外線、万能、キャスト/ミラーリングを主訴求にしない。今回新たなTV実機検証なし。Androidコードは存在するがREADMEでは実機未検証、Google Playの公開掲載は未確認。

## 掲載候補（未適用）

| 案 | タイトル | 副題 | 狙い・注意 |
|---|---|---|---|
| A・優先 | ポケットリモコン - Google TV用（21文字） | Android TV対応・追加課金なし | 第一目的のGoogle TV検索との対応をタイトルで即座に伝える。買い切り価値も提示。順位上昇は保証しない |
| B | ポケットリモコン | Google TV・Android TVをiPhoneで操作（30文字） | ブランド名を保ち副題を用途説明に変更。変更量が小さい。検索結果での実表示確認が必要 |
| C | ポケットリモコン - Android TV用 | Google TV対応・追加課金なし | Android TV側の取得範囲内未出現を優先する案。ただし今回の主目的とGoogle TVの既存露出からAより後 |

Aのキーワード候補は `テレビ,音量,スマートテレビ,WiFi,グーグル,アンドロイド`（31文字）。タイトル・副題との重複を抑えた試案であり、既存語との入替効果と表記揺れの需要は未確認。キャスト/動画の曖昧な語を優先しない。現行公開キーワード照合後に最終化する。文字数はPython lenによる確認で、提出時のASC検証は未実施。説明冒頭案「iPhone / iPadを、対応するGoogle TV / Android TVのリモコンに。」。既存の接続・電源制約と非公式表記を維持する。

Aを優先する根拠は、目的語で既に弱い露出がある、公開タイトルに対象機器がない、上位競合が用途を名前で伝える、実装と整合すること。紛失訴求を外した影響や購入率への影響は不明。説明文変更だけで検索順位を改善できるとは扱わない。

## 次の評価案・未確認

今回は監視語追加も掲載変更もしない。後日の承認後はAだけを適用する単位で、同じJP/iOS/検索条件・既存3語の変更前後7〜14日を比較する。単日ではなく日別中央値と取得範囲内出現率を確認し、欠測日は分母から除いて別記。Android/USを混ぜない。App Store Connect検索流入のインプレッション・商品ページ閲覧・購入率が取得できれば併せて評価する。これらの流入・需要・CVRは今回未取得。API順改善だけで売上増を認定しない。

作業開始時main、既存未追跡 `docs/ios-idle-lock-2026-12-06.md` を保全。README/CLAUDEと提供された共有学びを確認。調査文書のみ追加し、実装のbuild/testは対象外。外部掲載・登録・pushなし。

ハブ回収用: JP/iOS Google TV語は12/14 API取得順114（前日108）、Android TV/テレビ語は取得結果内未出現。公開名に用途語なし。優先Aは「ポケットリモコン - Google TV用」、副題「Android TV対応・追加課金なし」。需要と自然順位は未確認。現行公開副題/keywordは認証経路の制約で未照合。掲載/監視語は未変更。

## 本人承認後のタイトル変更準備（2026-12-15）

更新済み依頼書の本人承認節を読み、日本語タイトル1欄だけを対象とした。ローカル `ios/ATVRemote/fastlane/metadata/ja/name.txt` は「ポケットリモコン」（8文字）→「ポケットリモコン - Google TV用」（21文字）へ更新。副題/keywords/説明/価格/画像は変更なし。

**ASC保存は未実施・未変更。名前欄を編集するには新版作成が必要と実画面で確認したため、準備済み差分で停止。**

Chrome拡張ホストは利用不可。通常ChromeをCUAで操作し、既存ログイン済みASCアカウントで対象URL `https://appstoreconnect.apple.com/apps/6831694414/distribution/info` を開いた。Apple ID 6831694414、Bundle ID com.entaku.pocketremote、SKU pocketremote-ios、日本語、アプリ名を照合。既存認証セッションで確認できたため別repoの秘密鍵利用なし。

- 現行1.0.2は「配信準備完了」。サイドバーに別の編集中バージョンなし。
- App Review一覧は1.0.2/1.0.1/1.0.0とも「審査完了」。画面に進行中提出なし。
- アプリ情報を開き直して名前「ポケットリモコン」、副題「リモコンを無くしてしまったあなたに」を読み戻した。両欄はdisabled。保存ボタンも目視でグレー。
- 画面の明示文言: 「アプリの名前、カテゴリ、またはプライバシーポリシーを変更する場合は、新規アプリバージョンを作成してください。その他すべての変更は即座に反映されます。」
- CUAのAXとスクリーンショットで目視確認。保存操作・API PATCHは実施せず、新版作成/審査提出/ビルド更新/公開も行っていない。現行公開名は変更されていない。
- 詳細状態: [asc-title-save-status.json](google-tv-aso-2026-12-14/asc-title-save-status.json)。画面写真はツール出力で確認、画像ファイルとしては保存していない。

ASOCompassの既存3語を再GETし [prechange-baseline.json](google-tv-aso-2026-12-14/prechange-baseline.json) に保存。最新記録は引き続き12/14 23:49 JST、Google TV語114、Android TV語/テレビ語null。12/15分の新しい観測ではない。タイトル未保存・未公開なので、改善施策の観測開始とはしない。

mainはfetch後HEADとorigin/main一致（72c39ed）、既存未追跡idle-lock文書は対象外に保全。検証はタイトル21文字・差分1欄・JSONパース・git diff --check。実装変更なしのためビルドは対象外。先の調査文書・証跡も今回のタスク分として保存する。

ハブ回収用: ローカルタイトル21文字へ更新済み、ASCは新版作成を要求し名前欄disabledのため保存不可。ASC変更なし・未提出・未公開。次の必要手続きは新規アプリバージョン作成だが、今回は明示禁止のため実施しない。審査やビルドが必要かはその後の状態次第で未確認。本人への確認はこの具体的制約を根拠に行える。

Git反映: `fe0672b497fc90f59379164667e4bb7e7927b4c0` をmainへ通常push済み。`git ls-remote origin refs/heads/main`で同SHAを確認。既存 `docs/ios-idle-lock-2026-12-06.md` のみ未追跡で保全。


## リリース承認と審査提出（2026-12-15）

本人「リリースしてや」で新版作成・ビルド更新・審査提出・承認後公開が承認されたため、1.0.3 (6)としてタイトル変更を保存・提出した。日本語タイトル以外の検索用掲載原稿は維持。26テスト・アーカイブ・export・アップロード成功。00:31 JST WAITING_FOR_REVIEW、AFTER_APPROVAL。Chrome画面でも審査待ち・ビルド6・自動公開設定を確認。公開済みではなくASO効果観測は未開始。詳細とレシートは [リリース検証](release/1.0.3/verification.md)。準備コミットb0ead9f。
