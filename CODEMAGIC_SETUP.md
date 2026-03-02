# Codemagic Setup (Android + iOS)

This project includes `codemagic.yaml` with one workflow:

- `build_android_ios` -> generates:
  - Android App Bundle (`.aab`)
  - iOS archive (`.ipa`)

## 1) Connect repository

- In Codemagic, add this repository.
- Ensure branch `main` or `master` is used (workflow trigger is configured for both).

## 2) Configure app identifiers

Current IDs in this project are template defaults:

- Android: `com.example.nomel`
- iOS: `com.example.nomel`

Before store submission, replace these with your real identifiers.

## 3) Configure environment in Codemagic

- Open workflow `build_android_ios`.
- Set variable (optional override):
  - `BASE_URL=https://nomel.wiredevelop.pt/api`
- Set variable (must match iOS bundle id):
  - `BUNDLE_ID=com.example.nomel`

## 4) Android signing

In Codemagic UI:

- Code signing -> Android code signing
- Add keystore and create reference named:
  - `keystore_reference`

The Gradle config is prepared to read Codemagic signing env vars:

- `CM_KEYSTORE_PATH`
- `CM_KEYSTORE_PASSWORD`
- `CM_KEY_ALIAS`
- `CM_KEY_PASSWORD`

## 5) iOS signing

In Codemagic UI:

- Integrations -> connect App Store Connect
- Code signing -> iOS code signing
- Distribution type: `App Store`
- Bundle ID: same as `BUNDLE_ID`

## 6) Build

- Start a build with workflow `build_android_ios`.
- Download artifacts from the build page:
  - `.aab` from `build/app/outputs/...`
  - `.ipa` from `build/ios/ipa/...`
