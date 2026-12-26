# Roadmap

## 完了
- [x] IPA の基本構造と Info.plist 解析
- [x] WireGuard コマンドの読み取り専用状態確認
- [x] a-Shell mini 用インストーラー
- [x] Apple Account の認証情報を収集しない方針を明記
- [x] macOSローカル署名ヘルパー（既存の署名素材を利用）
- [x] Profileの期限 / Team ID / Bundle ID / UDID / 証明書照合

## 未対応・今後の候補
- [ ] Apple公式ツールを使ったPersonal Team素材の作成案内を改善
- [ ] App ExtensionsごとのProfileを使った再署名
- [ ] IPA内の複数アプリ / Watchアプリ対応
- [ ] 実機でのインストール・起動テスト
- [ ] IPA解析レポートの書き出し

## Apple Account / 署名に関する制約
- Apple Accountのパスワード、確認コード、セッションCookieをeSignXやAI環境に送信・保存しない。
- Appleの公式認証画面を利用する場合も、認証操作は本人が行う。
- Personal Teamの証明書とProfileはAppleのサポートする開発者ワークフローで本人が作成する。eSignXは自動発行を行わない。
- 署名用秘密鍵はユーザー管理下に置き、クラウドへアップロードしない。
- macOS署名ヘルパーは既存のApple Development .p12とDevelopment Profileを使用する。

## 実装しない機能
- Apple Accountのパスワード・2FAコードの収集
- Appleの認証・署名・端末登録制限の回避
- iPadOSのインストール制限や署名検証の回避
- ユーザーの許可なしのVPN設定変更
