# Handoff — Emmaus

**Date:** 1 December 2026
**Repository:** https://github.com/helioryn/emmaus
**Main:** `8db048d` (clean, pushed) · **CI:** green
**Versions:** Android 1.5.0 (versionCode 13) · macOS 1.5.0 (build 10)

This is the state to read before changing anything. It replaces guessing from the
README.

---

## 1. What this is

A free, offline study Bible for macOS (SwiftUI) and Android (Kotlin/Compose),
sharing one generated SQLite library. No account, ads, telemetry or paywall.
GPL-3.0 code; data keeps its own licenses.

Product direction (approved): free flagship for Helioryn. Donations/sponsorships/
institutional services later; **no ads, subscriptions or feature paywalls**.
See `docs/PRODUCT_STRATEGY.md`.

---

## 2. Recent work, in order

1. Search: FTS fallback for 33 translations, safe query parser, original-language
   folding (Hebrew/Greek/Arabic).
2. Security: API key out of Android exports/backups; Keystore; no redirects.
3. Tests: JVM, instrumented, Swift/XCTest via CI, framework-free smoke harness.
4. Accessibility: labels and one screen-reader stop per verse.
5. Android 1.4.0: reading plans, Markdown export, tablet two-pane, onboarding.
6. P0.1 (1.4.1): versioned library database + migrations.
7. Android 1.5.0: in-app updates for the sideload channel.
8. macOS 1.5.0: Sparkle 2 updates, Translations catalog, reminders, onboarding.
9. Docs: product strategy, technical audit, release roadmap/checklist, packs,
   migrations, live updates, promotion kit.

---

## 3. What is verified — and what is not

Run/test results at handoff:

- **42 JVM unit tests**, **14 instrumented Android tests**, **Android lint 0 errors**.
- **macOS**: builds; release DMG produced; UI verified via the app's own snapshot
  hook (`SELAH_SNAPSHOT_PATH`).
- **P0.1** migration tests cover fresh install, ordered upgrade, missing migration,
  rollback, reopen after failure, future-version rejection, and `user.json`
  preservation. A synthetic schema-2 DB was rejected on-device without deletion.
- **Android updater** dialog verified against the real 1.5.0 release; the 141 MB
  download/install was *not* completed end to end.
- **macOS updater**: Sparkle recorded a check (`SULastCheckTime`); the update dialog
  and app replacement were **not observed**.
- **Onboarding**: Android verified end to end; macOS compiled and launched, not
  clicked through.

CI green on the Sparkle commit and the docs commit.

---

## 4. Releases and links

| Artifact | Where |
|---|---|
| Android full / core 1.5.0 | https://github.com/helioryn/emmaus/releases/tag/v1.5.0-android |
| macOS 1.5.0 **prerelease** | https://github.com/helioryn/emmaus/releases/tag/v1.5.0-macos |
| Translation packs `packs-v1` | https://github.com/helioryn/emmaus/releases/tag/packs-v1 |
| Sparkle appcast | https://helioryn.github.io/emmaus/appcast.xml |
| Landing page | https://helioryn.github.io/emmaus/ |
| Privacy policy | https://helioryn.github.io/emmaus/privacy/ |

Local artifacts in `dist/` (gitignored): `Emmaus-1.5.0.apk`, `-core.apk`,
`Emmaus-1.5.0.dmg`. `/Applications/Emmaus.app` is 1.5.0 (ad-hoc signed).

---

## 5. Release blockers (P0)

1. **macOS notarization.** No Developer ID; DMG is ad-hoc and arm64-only.
   Gatekeeper rejects new installs. Sparkle plumbing is ready, but this is not a
   public Mac channel until P0.3 is done.
2. **Play closed testing.** AAB/upload key/assets ready; 12 testers × 14 continuous
   days not started. Play In-App Updates follow after this.
3. **P0.2 Android storage errors** still swallowed in `UserStore.save/load/import`.
4. **Licensing/naming.** Confirm with API.Bible whether donations count as
   commercial; trademark search for “Emmaus”.
5. **P0.6 onboarding** macOS clean-install click-through not done.
6. **P0.7** DB/search errors not surfaced in the search UI.

P1: accessibility passes, UI/instrumentation coverage, pack lifecycle hardening,
default to core+packs, macOS update testing after notarization, diagnostics export.

---

## 6. Secrets and accounts (do not commit)

- **`.env`** at repo root: API.Bible endpoint/key. Gitignored; not in history.
  `build_app.sh` copies it to `~/Library/Application Support/Emmaus/config.json`
  (0600). It is not bundled in the app.
- **Android test key:** `android/emmaus-testing.jks` (sideload APK).
- **Android upload key:** `android/emmaus-upload.jks` + `keystore.properties`
  (both gitignored; password in the properties file). Back these up.
- **Sparkle private key:** login keychain, account `ed25519`. Public key is in
  `Info.plist` (`FlvZfJ0qNItraJW1s7iAqOjSx9f2BXtSl0gmzDsnt7s=`). Back it up offline.
  Losing it breaks macOS updates; regenerating it breaks existing clients.
- **Not configured:** Apple Developer Program, Google Play Console.

---

## 7. Build and test

```bash
# macOS app (SDK probe handles a CLT-only Mac)
bash build_app.sh            # with library -> dist/Emmaus.app
bash tools/release_macos.sh  # DMG; add EMMAUS_SIGN_IDENTITY and
                             # EMMAUS_NOTARY_PROFILE to sign/notarize
bash tools/smoke.sh          # search + library + pack routing (no XCTest needed)

# Swift tests need full Xcode; CI uses:
bash tools/test_swift.sh

# Android
cd android
./gradlew :app:testDebugUnitTest
./gradlew :app:connectedDebugAndroidTest   # needs emulator/device
./gradlew :app:lintDebug
./gradlew :app:assembleRelease             # sideload APK, testing key
./gradlew :app:bundleRelease -PplayUpload  # Play AAB, upload key
```

**Sparkle gotcha:** `Package.swift` intentionally has **no** Sparkle dependency.
`swift package resolve` hangs downloading Sparkle's binary artifact on this
network. `tools/ensure_sparkle.sh` downloads the official zip, checks its SHA-256
and caches it under `~/Library/Caches/Emmaus/sparkle/2.10.1`; `build_app.sh` and
`tools/test_swift.sh` embed/link it. Do not reintroduce the SwiftPM dependency.

**Database migrations (Android):** read `docs/ANDROID_DATABASE_MIGRATIONS.md`.
`DatabaseSchema.CURRENT` must equal the bundled DB's `meta.schema`. Bump both and
add a migration when the schema changes. Never edit a shipped migration.

**Build trap:** `build_app.sh --no-db` writes `dist/Emmaus-nodb.app`; do not overwrite
a runnable app with it.

---

## 8. Architecture map

- `Sources/Emmaus/` — SwiftUI app. `BibleStore` (library reads/search), `PackStore`
  (translation packs), `UserStore` (personal SQLite), `AppState`, views,
  `Updater` (Sparkle), `PackCatalog`.
- `android/app/src/main/java/com/btaylor/emmaus/` — `AppViewModel`, `ui/` Compose,
  `data/BibleDb` (library + routing), `data/PackStore`, `data/DatabaseSchema`,
  `data/UpdateChecker`/`UpdateInstaller`, `notifications/Reminders`.
- `tools/` — importers, pack splitter, smoke harness, Sparkle fetch, tests.
- Database: 1,195,483 verses, 41 offline translations, 344,799 cross-references,
  53,883 commentary entries, 406,235 interlinear words. Core 190 MB; 38 packs
  3.7–21.9 MB; full DB 460 MB.

---

## 9. Working conventions

- Commit small and often; push when a logical unit is done. `main` is the only
  protected baseline; use feature branches for larger work and merge with `--ff-only`
  when clean.
- Never rewrite or amend pushed commits; do not force-push `main`.
- Keep the promise: no ads, telemetry, account requirement, AI rewriting of
  scripture, or paid feature gates. Data attributions stay intact.
- Verify before claiming: run the relevant tests; distinguish compiled from
  observed. The audit gives the current truth.
- The macOS desktop may be occupied by a full-screen Helio app on another Space;
  use `SELAH_SNAPSHOT_PATH=...` to capture Emmaus itself instead of `screencapture`.

---

## 10. Suggested next sequence

1. P0.2 — Android storage errors surfaced like macOS.
2. P0.6 — macOS onboarding clean-install pass.
3. P0.5 — API.Bible donation question and name search (external).
4. Start Play closed testing (calendar gate).
5. Apple Developer account → notarize, then test Sparkle end to end.
6. Accessibility and UI tests.
7. Only then: default core+packs, iOS, opt-in encrypted sync. No AI features
   before the study core is trusted.
