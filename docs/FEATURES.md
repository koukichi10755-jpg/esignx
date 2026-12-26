# 機能と対応範囲

| 機能 | eSignX 0.1.x |
|---|---|
| IPA の ZIP 構造確認 | 対応 |
| Info.plist の基本情報表示 | 対応 |
| 署名ファイルの存在確認 | 対応（有効性検証ではない） |
| WireGuard 状態 | `wg` コマンドが使える場合のみ読み取り |
| Apple Account 認証 | 本人がApple公式画面で行う設計。eSignXは資格情報を受け取らない |
| 証明書 / Profile のローカル確認 | 今後実装 |
| Personal Team の自動発行 | 非対応 |
| Wireless Pairing | 対応手段の案内のみ |
| IPA の直接インストール | 非対応 |
| IPA の署名・再署名 | 非対応 |

## Apple Account と Personal Team

無料アカウントの Personal Team は、Appleの案内では Xcode を使って App ID、端末、証明書、Provisioning Profile を管理する方式です。通常のWebログインやAIのクラウド環境だけで、Personal Teamの署名素材を自由に発行できるとは限りません。

eSignX は Apple Account のパスワード、2ファクタ認証コード、セッションCookieを入力・収集・保存しません。Apple公式の認証画面を使う場合も、本人が操作します。

## なぜ直接インストールできないのか

iPadOS はアプリのインストールをOS側で管理しています。a-Shell mini の通常のシェル権限だけでは、任意の IPA をインストールする権限や Apple のペアリング権限は得られません。署名・端末登録などの正規要件を満たす必要があります。

## データと安全性

このツールは IPA を読み取り、設定を変更しません。WireGuard の設定変更、端末の初期化、署名保護の回避は行いません。秘密鍵を含む .p12 はクラウドに送信しない設計とします。
