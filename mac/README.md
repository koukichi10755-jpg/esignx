# eSignX macOS Sign Helper

This companion performs **local IPA re-signing** with an Apple Development
certificate exported as `.p12` and a matching Development Provisioning Profile.
The certificate private key and profile stay on this Mac.

## Important Apple Account boundary

The helper does not log in to Apple and does not accept Apple Account passwords,
2FA codes, browser cookies, or session tokens. Apple does not provide a public
general-purpose API that lets an arbitrary third-party app create a Personal
Team certificate/profile from an Apple Account login. Personal Team assets must
be created through Apple's supported developer workflow (normally Xcode's
Accounts / Signing & Capabilities flow), then exported/imported by the account
owner. This Mac helper consumes those existing assets; it does not create them.

This user's current Mac environment has Command Line Tools but not the full
Xcode.app. Therefore Personal Team certificate/profile creation cannot be
completed on that Mac until the supported Apple tooling is installed and
configured, or the owner creates the assets on another Mac.

## Requirements

- macOS with `security`, `codesign`, `openssl`, and `ditto`.
- Python 3.10+.
- An Apple Development `.p12` containing its private key.
- A matching iOS Development `.mobileprovision` with the target device UDID.
- A simple app IPA containing exactly one `Payload/*.app`.

## Run

```sh
python3 mac/esignx_sign.py \
  --ipa "/path/to/input.ipa" \
  --p12 "/path/to/AppleDevelopment.p12" \
  --profile "/path/to/profile.mobileprovision" \
  --udid "DEVICE_UDID"
```

macOS Keychain handles the .p12 password prompt during import; the password is not passed as a command-line argument.
The temporary keychain is created locally and deleted on exit. Output is written
beside the input as `*_signed.ipa`; existing output files are never overwritten.

## Current limitations

- Does not create Apple certificates or provisioning profiles.
- App Extensions (`.appex`) are rejected because each needs a matching profile.
- Complex apps with special entitlements may need a profile specifically
  containing those capabilities; the helper does not bypass Apple's checks.
- A successful local signature verification does not guarantee installation.
- No installation, pairing, VPN changes, or device modifications are performed.
