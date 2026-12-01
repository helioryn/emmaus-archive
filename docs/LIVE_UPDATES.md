# Live updates

## Android (sideload channel)

`UpdateChecker` reads the latest GitHub release
(`api.github.com/repos/helioryn/emmaus/releases/latest`), selects the full APK
(excluding the `-core` build), and compares its semantic version with the
installed `versionName`. A check runs at most once a day after the library is
ready, and on demand from Settings → Check for updates.

When an update exists:

1. A dialog shows the version and release notes.
2. **Download & install** streams the APK to `cache/updates/`, reports progress
   and verifies the SHA-256 when the release asset publishes one.
3. Before the installer opens, `UpdateInstaller.isTrustedUpdate` checks that the
   file is the same package, has a higher `versionCode`, and is signed by the same
   certificate as the installed app.
4. Android shows its own install confirmation. The user must allow installs from
   Emmaus the first time.

There is no update server and no telemetry. GitHub is the source of truth, the
same place the APK is published.

### Play installs

The GitHub updater is skipped when the installer package is `com.android.vending`
(Play). Play builds should use Play In-App Updates and Play's own signing; the
GitHub APK has a different certificate, so it would be rejected by design.

### Known limitations

- The full APK is ~141 MB; the download is not resumable.
- GitHub's unauthenticated API allows 60 requests/hour. Daily checks stay far
  below that; manual checks use the same quota.
- The release tag must end in `-android` and include a full APK asset named with
  the version.
- `versionCode` must increase; the updater refuses equal or lower versions.
- The `REQUEST_INSTALL_PACKAGES` permission is required for the system installer.
  Play may ask for a declaration; Play builds do not use this path.
- Android may block background downloads on metered connections depending on the
  system; the check itself is tiny.

## macOS

Not implemented. A reliable in-place updater (Sparkle 2) needs a notarized app,
a signed appcast feed and an EdDSA key. Until the Developer ID pipeline is active
(`docs/RELEASE-macOS.md`), macOS users update by downloading a new build. This is
tracked as P1.5 and depends on P0.3.

## Testing

- Unit: `UpdateCheckerTest` covers version ordering, release parsing, full-vs-core
  asset selection and non-Android releases.
- Manual: install an older build, open Settings → Check for updates, confirm the
  dialog, download, and complete the Android installer. Verify that an APK with
  the wrong signature is rejected before installation.
