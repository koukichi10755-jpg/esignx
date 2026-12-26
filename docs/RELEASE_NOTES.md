# eSignX Release

## Included files
- `eSignX.ipa`: unsigned iPad application build.
- `eSignX-source.zip`: complete source tree for this release.

## Included functionality
- Select an IPA from the Files picker.
- Read the IPA ZIP archive and its app Info.plist.
- Display app name, Bundle ID, version/build, minimum iOS version, file size, and whether signature/profile files exist.

## Important limitations
This IPA is unsigned. It cannot be installed as-is; use an authorized signing and installation method. This release does not sign or re-sign apps, create certificates or provisioning profiles, or install eSign, KSign, SideStore, or LiveContainer. Those app-management rows are placeholders. Signature-file presence does not prove signature validity.

eSignX does not collect Apple Account passwords, 2FA codes, session cookies, or private signing keys.
