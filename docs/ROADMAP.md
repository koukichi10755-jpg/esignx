# Roadmap

## 0.1.1
- [x] IPA の基本構造と Info.plist 解析
- [x] WireGuard コマンドの読み取り専用状態確認
- [x] a-Shell mini 用インストーラー
- [x] Apple Account の認証情報を収集しない方針を明記
- [x] Personal Team と Developer Program の違いを文書化

## 次の実装候補
- [ ] IPA 解析レポートの書き出し
- [ ] IPA 内ファイル一覧の表示
- [ ] 証明書ファイル（.cer / .p12）のローカル情報確認
- [ ] Provisioning Profile のローカル情報確認
- [ ] 署名素材の有効期限・Bundle ID・Team ID の整合性チェック
- [ ] 正規の署名済み IPA を対応アプリへ渡す手順の文書化

## Apple Account / 署名に関する制約
- Apple Account のパスワード、確認コード、セッションCookieを eSignX やAI環境に送信・保存しない。
- Appleの公式認証画面を利用する場合も、認証操作は本人が行う。
- 無料アカウントの Personal Team は Xcode が管理する方式であり、クラウド上の汎用ログインだけで証明書やProfileを自動発行できるとは扱わない。
- 署名用秘密鍵はユーザー管理下に置き、クラウドへアップロードしない。

## 実装しない機能
- Apple Account のパスワード・2FAコードの収集
- Appleの認証・署名・端末登録制限の回避
- iPadOS のインストール制限や署名検証の回避
- ユーザーの許可なしの VPN 設定変更
