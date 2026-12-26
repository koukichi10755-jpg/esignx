# eSignX

iPad / a-Shell mini 向けの IPA 管理・診断ツールの初期版です。

## できること
- Files アプリから受け取った IPA の基本情報を解析
- ZIP 構造、Payload/*.app、Info.plist、Bundle ID、バージョン、対応アーキテクチャを確認
- 署名関連ファイルの有無を表示（署名の真正性・有効性を保証するものではありません）
- WireGuard コマンドが利用可能な環境では状態確認を試行
- Wireless Pairing と IPA インストールの公式・対応手段への案内

## 重要な制限
**a-Shell mini 単体では、iPadOS のアプリインストール権限や Apple の Wireless Pairing 権限は得られません。** このプロジェクトは署名済み IPA の直接インストール、署名の回避、ペアリング保護の回避を行いません。対応する正規のサイドロードアプリ等でインストールしてください。

WireGuard の接続・設定変更は行いません。状態確認コマンドが環境に存在するときだけ読み取りを試みます。

## セットアップ
1. iPad の App Store から a-Shell mini を用意します。
2. このリポジトリを iPad の Files アプリで取得します。
3. a-Shell mini でリポジトリのファイルを参照できる場所に置きます。
4. `python3 esignx.py` を実行します。

a-Shell mini のバージョンや Files の共有方法によって、ファイルへのアクセス方法は異なります。

## IPA の指定
メニューの「IPAを解析」を選び、a-Shell mini からアクセスできる IPA のパスを入力してください。Files アプリから a-Shell mini に共有して保存したファイルを指定します。

## 構成
- `esignx.py` — IPA 情報解析と状態診断
- `install.sh` — セットアップ確認
- `docs/FEATURES.md` — 機能と制限
- `docs/ROADMAP.md` — 開発予定

## ライセンス
MIT License
