# Mihon Lab baseline

Unofficial personal build from [Mihon v0.21.3](https://github.com/mihonapp/mihon/releases/tag/v0.21.3), commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`, under the original Apache-2.0 license. The upstream main branch is left intact; development occurs on `personal`. The successful first smoke-test source is preserved in the [baseline-v0.21.3 branch](https://github.com/gopalg027/mihon/tree/baseline-v0.21.3).

## Scope of changes

- Android ID: `io.github.gopalg027.mihonlab` (release), distinct from official `app.mihon`.
- Launcher label: Mihon Lab; original, distinct open-book launcher icon.
- Official update checks and telemetry disabled. Other upstream reader, backup, tracker, library, download, and extension code is unchanged.
- CI builds the release variant with Java 21, verifies tests, database migrations, APK package identity, and signing.

## CI

Push to the `personal` branch to build under [GitHub Actions](https://github.com/gopalg027/mihon/actions). Dependency and build outputs are cached between runs. The ARM64 and universal APKs are uploaded separately. The build step does not receive the permanent signing credentials; the later APK signing step uses the temporary runner filesystem, removes the keystore on exit, and verifies the signing certificate. A run without signing secrets produces temporary runner-signed **smoke-test** artifacts only, not suitable for retaining data across builds.

Before using this as your regular app, configure a persistent signing key. With GitHub CLI authenticated and Java's keytool on PATH, switch to the personal branch and run `powershell -NoProfile -File tools/setup-signing.ps1` from the repository. The script stores the key and password locally outside the repo, sends them to GitHub Actions as encrypted repository secrets, and avoids replacing a remote key when the local copy is missing. Securely back up the local signing directory (prefer an encrypted vault). Never publish the private key or password.

After signing setup, push a new commit to `personal` to trigger a permanently signed build. When testing, APK verification and signing checks pass, the workflow publishes both APK variants, their SHA-256 checksums and the public signing certificate fingerprint to [GitHub Releases](https://github.com/gopalg027/mihon/releases). The ARM64 APK has a stable direct URL after the first release: [latest ARM64 APK](https://github.com/gopalg027/mihon/releases/latest/download/mihon-lab-arm64-v8a.apk). Choose ARM64 for the Vivo X200T. Later releases must use the same signing key: publishing fails if its certificate differs from the last published Lab release. An installed smoke-test version must be uninstalled once (after backing up any data you wish to preserve) before installing the permanently signed one. The official Mihon app is not affected.

## Safe phone test

1. In your official Mihon, make and export a backup of library/settings first. Do not uninstall it.
2. Install the **signed** Mihon Lab APK alongside Mihon, grant normal Android permissions, and select a **new, separate** storage folder (for example Documents/MihonLab). Do not point both apps at the same mutable downloads/storage directory.
3. Test launch, reader, adding a legal/local source, downloading, backup and restore, and restarting the app.
4. Restore a copy of your official Mihon backup only after these tests; review the restored storage path and reselect the separate folder if necessary.
5. Installed extensions are Android packages shared system-wide. Extension trust and reading progress are app-specific; be careful when updating or removing an extension.
6. OAuth tracker callbacks and extension-store links retain upstream schemes for compatibility. Android may ask which app should open a callback. Choose Mihon Lab while signing in there; clear defaults if the original app captures it. Test each tracker you use.

This branch retains upstream functionality and credits; bug reports for this custom build should not be filed with the upstream team. Device-level behavior must be confirmed on an actual phone.
