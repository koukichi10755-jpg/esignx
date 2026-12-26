# Apple Account と署名ワークフロー

## 目的

eSignX は署名作業を補助しますが、Apple Account の認証情報をAIやeSignXのサーバーに預けません。

## 認証の境界

- パスワード、2ファクタ認証コード、セッションCookieをeSignXの入力欄に入れない。
- 認証が必要な場合はAppleが提供する公式画面で本人が操作する。
- eSignXはAppleのログイン画面を偽装したり、認証情報を中継・保存したりしない。
- 秘密鍵を含むPKCS#12（.p12）ファイルはユーザーの管理下に置く。クラウドへアップロードしない。

## Personal Team

無料アカウントのPersonal Teamは、Appleの案内ではXcodeがApp ID、端末、証明書、Provisioning Profileを管理します。AppleはPersonal TeamのApp IDや端末、Profileに期限と上限を設けています。通常のWebログインだけで、任意のクラウド環境がPersonal Teamの証明書一式を自動発行できるとは扱いません。

## eSignXで実装する補助機能

1. IPAのBundle IDなどを読み取る。
2. ユーザーがローカルに用意した証明書・Profileの情報を確認する。
3. Bundle ID、Team ID、有効期限などの整合性を確認する。
4. 不一致や不足を日本語で説明する。
5. 署名やインストール自体は、AppleおよびiPadOSが許可する正規の手段に委ねる。

## 参考

- Apple Developer: [About your developer account](https://developer.apple.com/help/account/basics/about-your-developer-account/)
- Apple Developer: [Sign in to your developer account](https://developer.apple.com/help/account/access/sign-in-to-your-developer-account/)
- Apple Developer: [Certificates overview](https://developer.apple.com/help/account/certificates/certificates-overview/)
- Apple Developer: [Create a development provisioning profile](https://developer.apple.com/help/account/provisioning-profiles/create-a-development-provisioning-profile/)
