# eSignX

iPad / a-Shell mini 向けの IPA 管理・診断ツールです。Appleの署名素材を安全に扱うための補助機能を段階的に追加します。

## a-Shell mini へのインストール

a-Shell mini を開き、次の1行を実行します。

```sh
curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/install.sh | sh
```

インストール後は `esignx` で起動します。スクリプトは取得した `esignx.py` のSHA-256を照合してから保存します。

## Apple Account と署名について

eSignX は Apple Account のパスワード、2ファクタ認証コード、セッションCookieを受け取りません。AIのクラウド環境にログイン情報や署名用秘密鍵を預ける方式にはしません。

無料アカウントの Personal Team は Apple の案内上、Xcode が App ID、端末、証明書、Provisioning Profile を管理する仕組みです。クラウド上の一般的なAppleログインだけでPersonal Teamの証明書・Profileを自動発行できるものではありません。

そのため、eSignX は本人がApple公式の認証・管理手順を行う前提で、ローカルにある署名素材やIPAの確認を補助する設計です。現時点で証明書発行・再署名・直接インストール機能は実装されていません。

## 現在できること
- IPA の ZIP 構造と Info.plist の基本情報を解析
- Bundle ID、バージョン、Minimum OS などを表示
- 署名関連ファイルの有無を表示（署名の真正性・有効性を保証するものではありません）
- WireGuard コマンドが利用可能な環境では状態確認を試行

## 制限
a-Shell mini 単体では iPadOS のアプリインストール権限や Apple の Wireless Pairing 権限は得られません。署名済みIPAの直接インストール、署名回避、ペアリング保護回避は行いません。

## IPA の指定
メニューの「IPAファイルを解析」を選び、a-Shell mini からアクセスできる IPA のパスを入力してください。Files アプリから a-Shell mini に共有して保存したファイルを指定します。

## ライセンス
MIT License
