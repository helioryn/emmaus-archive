# Handoff — Emmaus (new agent session)

**Date:** 4 December 2026
**Repository:** https://github.com/helioryn/emmaus
**Working branch:** `feature/study-depth` (pushed) — **contains the sermon work
too** (`feature/sermons`, `0e077fc`, is its ancestor)
**Main:** `25dea0a` (1.6.9, green) · **Installed on this Mac:** `/Applications/Emmaus.app`
1.7.6 (build 27), ad-hoc signed, from `feature/study-depth`
**DMGs:** `dist/Emmaus-1.7.6.dmg` (latest), earlier 1.7.4/1.7.5 beside it

This replaces the older handoff. It describes two unreleased branches on top of
main: the sermon desk and the study-depth work, plus the Android parity slices
(parsing, plans, trails, gloss reader, one search box).
**Nothing from these branches is in `main` yet.**

---

## 1. What this is

A free, offline study Bible for macOS (SwiftUI) and Android (Kotlin/Compose),
sharing one generated SQLite library. No account, ads, telemetry or paywall.
GPL-3.0 code; data keeps its own licences. Product direction is in
`docs/PRODUCT_STRATEGY.md`; release blockers are unchanged from the previous
handoff.

Dataset: 41 translations, 1.19M verses, 344,799 cross-references, 53,883
commentary entries, 24,204 Strong's entries, 406k occurrence/morphology rows,
interlinear Hebrew/Greek.

---

## 2. What these branches add

### Sermons (`feature/sermons`, included in this branch)

A local sermon desk, reachable from **Library → Sermons** and Home.

- Five... **seven** templates: Expository, Textual, Topical, Narrative, Advent,
  Easter, Funeral. Each scaffolds its own outline and prompts (prompts are
  placeholders, never inserted text).
- Editor shaped around pastoral practice (research: Robinson's big idea;
  Chapell's Fallen Condition Focus and Christ connection; inductive
  observe/interpret/apply; Simeon Trust's them/then → us/now):
  - **Study:** context, observe, interpret.
  - **Shape:** big idea, fallen condition, Christ connection, outline points with
    heading/reference/notes/**transition**.
  - **Proclamation:** introduction, illustration, application, for-this-hearer,
    response, conclusion, prayer, study notes.
- Passage card: type `John 15:1-11`, load the text, then add cross-references or a
  commentary excerpt to the notes in one click.
- Word count and speaking time (130 wpm), preview sheet, Markdown export.
- Stored in a new `sermons` table in the **personal** `user.db` (not the library).
  Seven study columns are added to pre-existing tables on open (`ALTER TABLE`),
  with a migration test.
- Files: `Sources/Emmaus/Sermons.swift`, `SermonsView.swift`,
  `GrowingTextEditor.swift`, `DictionaryDetailView.swift`; storage in
  `UserStore.swift`; entry in `AppState`/`LibraryView`/`HomeView`.

### Study depth (macOS)

- **One-panel answer:** the Study tab now opens with the verse's words, the
  selected word's parsing, a commentary excerpt and two other translations,
  before cross-references and the trail (`StudyPanel.glanceSection`).
- **Language depth:** `Morphology.swift` decodes Greek codes from the library's
  `morph` expansions and Hebrew STEPBible codes (`Vqp3ms`, `Ncfsa`, prefixes) into
  plain English. The Word tab shows the selected word's parsing **in this verse**.
- **Parsing search:** Word Study → **Parsing…**; pick tense, voice, mood, whole
  Bible or current book; queries the `occurrences` table (`MorphSearchView.swift`,
  `BibleStore.morphologicalOccurrences`).
- **Cross-reference trails:** following a cross-ref records the path; numbered
  chips in the Study tab, **Save to note**, Clear (`AppState.trail`).
- **Gloss reader:** Settings → Reading → *Interlinear glosses in the reader*;
  shows glosses under every verse (`BibleStore.chapterGlosses`, `ReaderView`).
- **Notes:** tags (new `note_tags` table; editing in the Notes tab; Notebook tag
  bar) and **backlinks** — "Mentioned in your notes" finds notes that cite the
  current passage (`UserStore.notesMentioning`).
- **One search box:** verses (8 shown, Show all), your notes, commentary and
  dictionary in one result view (`BibleStore.searchCommentary`, `SearchView`).

### Android (parity slices, verified on the emulator)

- `data/Morphology.kt` — pure Kotlin Greek/Hebrew parsing, 16 JVM tests.
- Word tab shows the selected word's parsing in this verse.
- Notebook search filters notes by text/reference, highlights/bookmarks by
  reference.
- **Build a plan**: scope + days, persisted as `customPlan.*`, appears as
  "Your plan", custom progress; reminders resolve it.
- **Trails**: following a cross reference records the path; numbered chips in
  the Study tab, **Save to note**, Clear (`data/Trail.kt` + tests,
  `StudySheet.TrailSection`). Session-only, matching the Mac.
- **Gloss reader**: Settings → Reading → *Interlinear glosses* shows a
  word-by-word gloss under each verse (`BibleDb.chapterGlosses`,
  `ReaderScreen.VerseRow`).
- **One search box**: verses, your own notes, commentary and dictionary in one
  result view (`UserStore.notesMatching`, `BibleDb.searchCommentary`,
  `SearchScreen.InlineHit`). Tapping a note opens its Notes tab; a dictionary
  hit opens the full entry.
- **Parsing search**: Word study → **Parsing…** picks tense, voice, mood, whole
  Bible or the current book, and queries the `occurrences` table
  (`Morphology.GreekFilter`, `BibleDb.morphologicalOccurrences`,
  `MorphSearchScreen`). Results show the reference, plain-English parsing and
  the form; tapping one opens the verse.

**Not yet ported to Android:** sermons (large), note tags/backlinks.

---

## 3. Verified vs not

Run on this machine after the last change:

- **114 Swift tests** (Xcode 27.2), 0 failures.
- **98 Android JVM tests** (includes 16 morphology, 6 parsing filter, 11 plan,
  6 trail, 5 note search), 0 failures; `:app:assembleDebug` succeeds and
  `:app:lintDebug` is clean.
- Snapshots checked: sermon editor (Study/Shape/Proclamation groups, growing
  fields), the composed Study panel with word chips/commentary/translations,
  the unified search result sections.
- Android on the emulator (screenshots checked): created a plan through
  **Build a plan** — "Your plan" appears first, active, Day 1 Genes 1–14; the
  Notebook search field is present; trails start from a verse, append when a
  cross reference is followed, navigate from the chips, save into the note
  (`Trail` + bullets) and clear; **Interlinear glosses** puts the John 1
  word-by-word gloss under each verse; one search for "Trail" returns
  Verses / Your notes / Commentary / Dictionary sections, and "beginning"
  fills all four; parsing search with Aorist + Passive + Participle + "Only
  John" returns the 3 occurrences in John and opens John 5:13 on the verse.
- **Not verified:** Android parsing in the Word tab on a tagged translation;
  note tags/backlinks are not built on Android; macOS tags/backlinks/gloss-reader
  and the parsing-search sheet by hand; instrumented Android tests were last
  green (16) before these changes and were not rerun; share menus/PDF typography
  as before.

---

## 4. Build, test, install

```bash
# macOS app (full library)
bash build_app.sh
bash tools/test_swift.sh        # needs full Xcode
bash tools/smoke.sh             # framework-free, includes search + personal data

# macOS DMG (ad-hoc; not notarized)
EMMAUS_VERSION=1.7.6 EMMAUS_BUILD=27 bash tools/release_macos.sh

# Android
cd android
./gradlew :app:testDebugUnitTest
./gradlew :app:assembleDebug
./gradlew :app:connectedDebugAndroidTest   # needs a running emulator
./gradlew :app:lintDebug
```

Installed app currently points at the branch build; main's 1.6.9 build is in the
Trash. Builds on branches use the `EMMAUS_VERSION`/`EMMAUS_BUILD` env vars because
the defaults in `build_app.sh` / `tools/release_macos.sh` still say 1.6.9.

Snapshot hooks (dev only): `SELAH_SNAPSHOT_SECTION`, `_BOOK`, `_CHAPTER`,
`_VERSE`, `_TRANSLATION`, `_QUERY`, `_THEME`, `_CARD`, `_CARD_BG`, `_JUMP`,
`_PARALLEL`, `_ONBOARDING`, `_ONBOARDING_STEP`, `_DELAY`, `_PATH`.

---

## 5. Gotchas learned the hard way

- **Never edit `user.db` with the `sqlite3` CLI while the app is running** — the
  app's connection can overwrite your rows. Quit, `PRAGMA wal_checkpoint(TRUNCATE)`,
  write, checkpoint again. Or write through `UserStore` in a small harness.
- **`Release`/version:** `AGENTS.md` requires a patch bump per build and never
  reusing a `versionCode`. Branches have not bumped the defaults; do it on merge.
- **Sermon migration:** `ensureSermonColumns()` runs after `CREATE TABLE`; it adds
  the seven study columns to an existing table. There is a test for it.
- **Sparkle** is not a SwiftPM dependency (`tools/ensure_sparkle.sh`); the test
  runner needs Sparkle on the rpath; `UNUserNotificationCenter` must not be
  created outside an `.app` bundle (already guarded).
- **macOS DMGs are ad-hoc**: Gatekeeper blocks them elsewhere; not a public
  channel until notarization.
- **Android test runs uninstall the app** afterwards on the emulator; reinstall
  for manual checks.
- **Lexicon ranking** is relevance-based now (gloss/usage before definitions,
  inflections stemmed, lower Strong's number breaks ties). Don't reintroduce
  `ORDER BY id`.

---

## 6. Next work, in order

1. **Android parity (largest).** Port, using the macOS branch as the reference:
   sermons (model, templates, editor, storage in a JSON file or new table,
   Markdown export) and note tags/backlinks. Trails, the gloss reader, the
   unified search box and the parsing-search screen are already ported and
   checked on the emulator. Verify everything with screenshots, not just a
   build.
2. **Passage-range notes** (macOS then Android): notes attached to a range, not a
   single verse; a `range_notes` table and a Notebook entry.
3. **Merge and release.** `feature/sermons` is an ancestor of
   `feature/study-depth`; merging `feature/study-depth` brings both. Review the
   branch build on the Mac first, bump versions (Android `versionCode`/name,
   `build_app.sh`, `release_macos.sh`), then merge to `main` and let CI run.
4. **Release blockers** (unchanged): macOS notarization (P0.3), Play closed
   testing, Android storage write-first ordering, API.Bible donation question,
   onboarding click-through, diagnostics export.

---

## 7. Secrets (do not commit)

- `.env` at repo root: API.Bible endpoint/key; gitignored. Copied to
  `~/Library/Application Support/Emmaus/config.json` (0600), not bundled.
- `android/emmaus-testing.jks` (sideload APK) and `android/emmaus-upload.jks` +
  `keystore.properties` (Play AAB). Back these up.
- Sparkle private key: login keychain, account `ed25519`; public key in
  `Info.plist`. Back it up offline — losing it breaks macOS updates.
- Not configured: Apple Developer Program, Google Play Console.

---

## 8. Working conventions

- Do not rewrite pushed commits or force-push `main`; use branches.
- Keep the promise: no ads, telemetry, accounts, or paid gates; no generated
  scripture/commentary presented as source. Automation = assembling the shipped
  library and the pastor's own words.
- Report observed results, not assumptions; distinguish compiled from verified.
- Keep data attributions and the versioning rule intact.
