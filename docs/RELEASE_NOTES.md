# eSignX Release

## Included
- iPad IPA metadata inspection screen.
- a-Shell / a-Shell mini Python helper for IPA metadata inspection.
- Read-only WireGuard status query when `wg` is available.
- CI checks for Python syntax, installer shell syntax, iOS build, IPA ZIP structure, and Bundle ID.

## macOS companion\n- Local IPA re-sign helper using an existing Apple Development .p12 and matching Development Provisioning Profile.\n- Checks profile expiry, Team ID, Bundle ID, device UDID, and certificate membership.\n- Does not log in to Apple or create Personal Team signing assets. App Extensions are not supported.\n\n## Limitations
The IPA is unsigned. It cannot be installed as-is.

Apple Account signing, re-signing, provisioning profile creation, Wireless Pairing, VPN configuration, direct IPA installation, and install-result verification are not implemented. Normal iPadOS third-party apps cannot silently install arbitrary IPA files through the app sandbox.

eSignX does not collect Apple Account passwords, 2FA codes, session cookies, or private signing keys. Signature-file presence is not proof of signature validity.
