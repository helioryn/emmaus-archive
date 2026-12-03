# Handoff — Emmaus

**Date:** 2 December 2026
**Repository:** https://github.com/helioryn/emmaus
**Main:** the 1.6.0 merge commit at the top of `main` · **CI:** runs on the 1.6.0 push
**Versions:** Android 1.6.9 (versionCode 23) · macOS 1.6.9 (build 20)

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
10. 1.6.0 hardening: storage and search errors surfaced on both platforms (P0.2,
    P0.7); Android search and study no longer crash on a database fault; macOS
    recovers from a corrupt `user.db` instead of calling `fatalError`.
11. Navigation: Android bottom bar and macOS sidebar reduced to Home, Read, Search,
    Library, Notes, with a Library hub for the study tools.
12. Onboarding asks the role (Reading / Studying / Teaching). It cannot be skipped,
    and it sets the Strong's underline default.
13. Parallel view: one extra translation, stacked under each verse on Android
    phones, side by side on macOS.
14. Android verse action bar (study, note, bookmark, highlight, read aloud, copy)
    and a full-height Study panel.
15. Home shows a "Start here" card until there are notes; chapter handouts export
    as Markdown and PDF on both platforms, with the translation's credit line.
16. Swift tests run under Xcode 27.2 (Sparkle rpath and a notification-centre
    guard were needed). Review builds are on a draft release.
17. 1.6.1: short notices (toasts) were drawn at the top of the screen, over the
    status bar; they now sit above the navigation bar and the action bar.
20. 1.6.4: selecting a verse shows a small action strip in the macOS reader
    (study, note, highlight, share, copy, read aloud, bookmark). Share offers the
    system sheet, Copy Image, Post to X, Save Image and Copy Text, because macOS
    no longer lists X or other social services in its share sheet.
21. 1.6.5: the strip is anchored to the selected verse, half outside its
    bottom-right corner, rather than pinned to the bottom of the pane.
25. 1.6.9: lexicon search ranks by relevance, not by ID. "Christ" returns G5547
    first instead of Gaius (which only mentioned Christ in its definition);
    gloss and KJV usage are searched, inflections are stemmed ("sanctified" →
    "sanctify"), and ties prefer the lower Strong's number (G37 before G20010).
    Android: back from Word Study returns to Library. macOS: Home's Continue
    card falls back to the reader's position instead of a hardcoded John 3.
24. 1.6.8: next/previous chapter starts at the top (the list had kept its offset
    because verse rows were keyed by number only; keys now include book and
    chapter, and next/previous suppress the resume). Clicking empty space clears
    the selected verse and its action strip on both platforms. Dictionary
    entries are tappable and open a scrollable sheet with the full text, instead
    of being cut off at three lines.
23. 1.6.7: sharing carries the verse, the Bible by name and the text (card, X
    post and plain-text share). Tapping a word now works in untagged
    translations: the Word tab shows dictionary matches and other occurrences,
    instead of a blank panel. Reading position is remembered per chapter and
    restored on reopen (both platforms), so 'continue reading' no longer starts
    at verse 1.
22. 1.6.6: BSB is the default translation for new installs (no Strong's, so the
    'tap a word' hint only appears when the translation has it). Both book
    sections start collapsed. The reading area gains its own book/chapter jump:
    the macOS heading opens a book list with a chapter grid, and the Android
    book name or 'Chapter N' line opens a Go to sheet. The test that hardcoded
    KJV now asserts against the active translation.
19. 1.6.3: share a verse as an image from the Android action bar and the macOS
    Reading menu or verse context menu. One 1200×1500 portrait card with four
    built-in backgrounds, verse, reference, translation, credit line and a small
    EMMAUS mark. Text-only sharing for API.Bible texts, whose licences do not
    allow republishing as images.
18. 1.6.2: reading voice can be chosen per language on both platforms. macOS
    groups voices by male/female, labels quality, and hides the joke voices
    (Bells, Zarvox, ...). Android lists only on-device voices, so reading aloud
    never sends the text to a server, and reads male/female from voice names
    when the engine exposes them.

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

At 1.6.1, observed on this machine:

- **85 Swift tests** (Xcode 27.2), **57 JVM**, **16 instrumented** on a Pixel 8
  API 36 emulator, **lint clean**.
- Checked by screenshot: the navigation on both platforms, the role step, the
  Start here card, the parallel view on a phone and at tablet size, the action
  bar, full-height Study, the Mac Library hub and settings picker, and the
  toast sitting above the action bar.
- Android handouts: the share sheet opens for the PDF (`John 1 Handout.pdf`) and
  for Markdown (full text with the credit line); the PDF renders correctly in
  Print preview. The macOS PDF was rendered through PDFKit and looks right.
- Highlight persists (Notebook → Highlights); Copy puts the reference and text on
  the clipboard (confirmed by the system preview).
- Voice pickers: the macOS list resolves 27 English voices after filtering the
  novelty set, with male/female labels; the Android dropdown lists the emulator's
  eight on-device voices and the choice persists as `voice.en`.
- Verse cards: rendered on both platforms and inspected (parchment and dark
  palettes); the Android share sheet receives the PNG with a text fallback.
- **Not** verified: the voices as heard (no audio capture here, and the emulator's
  voices are not representative of a phone's); macOS role-card click-through and
  the handout save panels; the macOS share picker itself (the card render was
  checked, the picker needs a click).
- CI was green on the 1.6.0 push; 1.6.1 has not been pushed yet.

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
| 1.6.1 review (prerelease) | https://github.com/helioryn/emmaus/releases/tag/review-1.6.1 |

Local artifacts in `dist/` (gitignored): `Emmaus-1.5.0.apk`, `-core.apk`,
`Emmaus-1.5.0.dmg`. `/Applications/Emmaus.app` is 1.5.0 (ad-hoc signed).

---

## 5. Release blockers (P0)

1. **macOS notarization.** No Developer ID; DMG is ad-hoc and arm64-only.
   Gatekeeper rejects new installs. Sparkle plumbing is ready, but this is not a
   public Mac channel until P0.3 is done.
2. **Play closed testing.** AAB/upload key/assets ready; 12 testers × 14 continuous
   days not started. Play In-App Updates follow after this.
3. **P0.2 Android storage errors** — surfaced in 1.6.0 (banner with Retry; an
   unreadable `user.json` is copied aside). Write-first ordering is still pending.
4. **Licensing/naming.** Confirm with API.Bible whether donations count as
   commercial; trademark search for “Emmaus”.
5. **P0.6 onboarding** macOS clean-install click-through not done.
6. **P0.7** DB/search errors — surfaced in 1.6.0 on both platforms (search, study
   and, on macOS, the lexicon).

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

**Versioning:** every build or release increments the patch number (1.6.0, 1.6.1,
…), never reusing a number. Bump `versionCode`/`versionName` in
`android/app/build.gradle.kts`, `APP_VERSION`/`APP_BUILD` in `build_app.sh`, and the
`EMMAUS_VERSION` default in `tools/release_macos.sh` together. See `AGENTS.md`.

**Xcode:** installed at `/Applications/Xcode.app` (27.2); `tools/test_swift.sh`
works. XCTest needs full Xcode, the Command Line Tools alone cannot run it.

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

1. Review the 1.6.0 builds and close the unverified items above on a real device.
2. P0.6 — macOS onboarding clean-install pass (the role step included).
3. Start Play closed testing (calendar gate) — it needs 12 testers for 14 days.
4. Apple Developer account → notarize, then test Sparkle end to end.
5. P0.5 — API.Bible donation question and name search (external).
6. Accessibility and UI tests.
7. Only then: default core+packs, iOS, opt-in encrypted sync. No AI features
   before the study core is trusted.
