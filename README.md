# eSignX

eSignX is an early-stage iPad IPA inspection app with an a-Shell / a-Shell mini command-line helper.

## Available now

### iPad app
- Select one IPA from the Files picker.
- Read the app's Info.plist from the ZIP archive.
- Display app name, Bundle ID, version/build, minimum iOS version, file size, and whether signature/profile files are present.
- The presence of signature files is only a structural check; it does not establish that the signature is valid.

### a-Shell / a-Shell mini
Install:

```sh
curl -fsSL https://raw.githubusercontent.com/koukichi10755-jpg/esignx/main/ashell/install.sh | sh
```

Launch:

```sh
sh "$HOME/Documents/bin/esignx"
```

The installer downloads the Python helper, checks Python syntax, and moves it into place only after that check succeeds. The helper can inspect IPA metadata and attempt a read-only WireGuard status query if the `wg` command is available.

## Not implemented / platform restrictions

- **Apple Account signing and provisioning:** not implemented. eSignX does not collect Apple Account passwords, 2FA codes, session cookies, or private signing keys.
- **IPA re-signing:** not implemented.
- **Installing IPA files from inside eSignX on iPadOS:** not supported by the normal third-party app sandbox. Use an authorized sideloading workflow outside this app.
- **Wireless Pairing:** eSignX does not create pairing records or perform device pairing. Use Apple's supported pairing flow.
- **VPN control:** eSignX does not create, import, enable, or modify VPN tunnels. The helper only attempts to read `wg show` output where that command is available.
- **Install-result verification:** not implemented. The app does not query another installer or the iPad's installed-app database.
- **eSign / KSign / SideStore / LiveContainer management:** not implemented; these apps are not downloaded or installed by eSignX.

## macOS signing companion (new, limited)

The `mac/` helper can re-sign a **simple, single-app IPA locally** when you
already have an Apple Development `.p12` (including its private key) and a
matching Development Provisioning Profile containing the target iPad's UDID.
It validates the profile's expiry, Team ID, Bundle ID, device registration,
and certificate membership before signing. The temporary keychain is removed
when the process exits.

See [macOS companion instructions](mac/README.md).

**Important:** this does not log in to Apple or create certificates/profiles.
Apple Account passwords, 2FA codes, session cookies, and private keys are not
sent to eSignX or any server. Personal Team asset creation must be done through
Apple's supported workflow (normally Xcode). This Mac currently has Command
Line Tools but not the full Xcode.app, so it cannot yet create Personal Team
assets locally. App Extensions are currently rejected. A successful local
codesign check does not guarantee that an IPA can be installed.

## Build

GitHub Actions validates the a-Shell helper syntax, builds an unsigned iOS app, checks the IPA ZIP structure and Bundle ID, and packages the source tree.

The generated IPA is **unsigned** and cannot be installed as-is. A successful CI build confirms compilation and archive structure only; it does not confirm installation or runtime behavior on a physical iPad.

## Release files

See [GitHub Releases](https://github.com/koukichi10755-jpg/esignx/releases).

## License

MIT License
