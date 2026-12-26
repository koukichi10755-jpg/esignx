# 機能と対応範囲

| 機能 | eSignX |
|---|---|
| IPA の ZIP 構造確認 | 対応 |
| Info.plist の基本情報表示 | 対応 |
| 署名ファイルの存在確認 | 対応（有効性検証ではない） |
| WireGuard 状態 | `wg` コマンドが使える場合のみ読み取り |
| macOSでのローカル再署名 | 条件付き対応（既存の .p12 / Development Profile が必要） |
| Apple Account ログイン | 非対応。Apple公式画面で本人が操作 |
| Personal Team 証明書 / Profile 自動発行 | 非対応 |
| App Extensions を含むIPAの再署名 | 非対応 |
| Wireless Pairing | 対応手段の案内のみ |
| iPadへの直接インストール | 非対応 |
| インストール結果の検証 | 非対応 |

## macOS署名ヘルパー

`mac/esignx_sign.py` は、ローカルにあるApple Development .p12と対応するDevelopment Provisioning Profileを使い、単一アプリのIPAを再署名します。Profileの期限、Team ID、Bundle ID、端末UDID、Profile内の証明書を確認し、一時キーチェーンを終了時に削除します。

App Extensionを含むIPAは拒否します。特殊なEntitlementsやアプリ固有の制約があるIPAは署名できない場合があります。codesignの検証成功はインストール成功を意味しません。

## Apple Account と Personal Team

eSignXはApple Accountのパスワード、2ファクタ認証コード、セッションCookieを収集しません。Personal Teamの証明書とProfileの作成はAppleのサポートする開発者ワークフロー（通常はXcode）で本人が行う必要があります。eSignXはAppleの認証を偽装したり、非公開APIや制限回避で署名素材を取得したりしません。

## インストール制限

iPadOSはアプリのインストールをOS側で管理します。a-Shell miniや通常のiPadアプリから任意のIPAを直接インストールする権限はありません。署名・端末登録などの正規要件を満たした後、対応する外部ツール等を使用してください。

## データと安全性

署名処理はMac上で行い、.p12や秘密鍵をクラウドにアップロードしません。署名ヘルパーはVPN設定や端末データを変更しません。
