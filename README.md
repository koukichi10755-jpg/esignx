# eSignX

iPad / a-Shell mini 向けの IPA 管理・診断ツールの初期版です。

## a-Shell mini へのインストール

a-Shell mini を開き、次の1行を実行します。

```sh
curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/install.sh | sh
```

インストール後は `esignx` で起動します。スクリプトは取得した `esignx.py` のSHA-256を照合してから保存します。

## できること
- Files アプリから受け取った IPA の基本情報を解析
- ZIP 構造、Payload/*.app、Info.plist、Bundle ID、バージョン、対応アーキテクチャを確認
- 署名関連ファイルの有無を表示（署名の真正性・有効性を保証するものではありません）
- WireGuard コマンドが利用可能な環境では状態確認を試行
- Wireless Pairing と IPA インストールの公式・対応手段への案内

## 重要な制限
**a-Shell mini 単体では、iPadOS のアプリインストール権限や Apple の Wireless Pairing 権限は得られません。** このプロジェクトは署名済み IPA の直接インストール、署名の回避、ペアリング保護の回避を行いません。対応する正規のサイドロードアプリ等でインストールしてください。

WireGuard の接続・設定変更は行いません。状態確認コマンドが環境に存在するときだけ読み取りを試みます。

## IPA の指定
メニューの「IPAファイルを解析」を選び、a-Shell mini からアクセスできる IPA のパスを入力してください。Files アプリから a-Shell mini に共有して保存したファイルを指定します。

## 構成
- `esignx.py` — IPA 情報解析と状態診断
- `install.sh` — SHA-256検証付きインストーラー
- `docs/FEATURES.md` — 機能と制限
- `docs/ROADMAP.md` — 開発予定

## ライセンス
MIT License
