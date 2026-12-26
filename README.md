# eSignX

eSignX is an early-stage iPad IPA inspection app and a-Shell mini helper.

## Native iPad app

The native iOS project is in `ios/eSignX.xcodeproj`. It provides an IPA file picker and reads the IPA archive's `Info.plist` to show app name, Bundle ID, version, minimum iOS version, and the presence of signature/profile files. Presence checks do not validate a signature.

## Build and release

A GitHub Actions workflow is defined at `.github/workflows/build-ipa.yml`.

- A manual workflow run builds an unsigned IPA and a ZIP of the complete repository source.
- Pushing a version tag such as `v0.3.0` builds both files and creates a GitHub Release containing `eSignX.ipa` and `eSignX-source.zip`.
- The IPA is unsigned and must be signed through an authorized process before it can be installed on an iPad.

## Current limitations

- No Apple Account password, 2FA code, session cookie, or private signing key is collected.
- Signing, re-signing, provisioning profile creation, and direct installation are not implemented.
- The eSign, KSign, SideStore, and LiveContainer rows are management placeholders; they do not install those apps.
- Device installation status is not currently queried.
- IPA signature presence is not a signature validity check.

## a-Shell mini helper

Run this command in a-Shell or a-Shell mini:

```sh
curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/ashell/install.sh | sh
```

Then launch it with:

```sh
sh "$HOME/Documents/bin/esignx"
```

The installer verifies the downloaded source with SHA-256 before replacing the installed copy. This is a terminal IPA-inspection helper only; it does not sign, re-sign, pair, or install apps.

## License

MIT License
