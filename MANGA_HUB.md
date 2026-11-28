# Manga Hub — implementation and validation

Updated 2026-10-25. The planned Manga Hub package is implemented and its Mac Catalyst checks are complete. Physical iPad/iPhone interaction and every third-party archive variant have not been tested.

## Three reader profiles

Removed the shared Mix/Comic Port destination from both the profile picker and logo cycling. Comics, Manga and Books remain available. Legacy Mix preferences normalize to Comics and are saved back; new installations default to Comics. The legacy enum value remains readable for compatibility, and profile changes are routed through the normalized store setter. No library records or content kinds are changed.

Swift parsing, the existing production model checks and Mac Catalyst compilation passed. Native verification confirmed the three-item picker, Books → Comics → Manga logo cycling, and unchanged Book/Comic library counts and progress.

## Direct Settings access

Settings now has a fixed sidebar row immediately above Storage in both menu appearances and every profile. It is removed from the collapsible tools list. Swift parsing, Mac Catalyst compilation, and native navigation to Settings with tools collapsed passed.

## 2026-10-27 — four original Manga Hub scenes

- Added Mürekkep Vadisi (ink blue mountain valley), Sakura İstasyonu (dusty rose countryside platform), Ayışığı Bambuları (jade moonlit grove), and Fener Sokağı (amber lantern lane).
- Each scene is an original generated environment illustration, prompted without named artists, studios, franchises, characters, logos, signage, copied manga panels or reference images. This records asset provenance and design constraints rather than a legal-clearance guarantee.
- Offline assets live in `Assets.xcassets/MangaHub{Ink,Sakura,Bamboo,Lantern}.imageset`. Original generated PNGs are bundled without image edits.
- The Manga-only Tema menu and Settings previews share `ComicPort.MangaHub.sceneTheme`, independently of Comic Hub preferences. Scene palettes apply to hero/library cards, navigation, controls, inherited settings/utility surfaces, and the Premium sidebar background. Reader settings and page rendering are untouched.
- All four scenes were visually inspected in the native Mac Catalyst app. Both selection routes, staying in Settings while changing scenes, Comic-to-Manga profile isolation, and full quit/relaunch persistence passed. The app is left on Manga Home with Ayışığı Bambuları, Premium navigation and tools collapsed.
- Swift parsing, asset catalog/PNG validation and Mac Catalyst compilation passed. Filled primary controls use dark labels with 10.60–12.15:1 unblended palette contrast. Physical iPad/iPhone visual verification is not included in this pass.

## 2026-10-27 — navigation designs 5 and 6

- Added persistent sidebar appearance selection: **5 · Modern Bölmeli** and **6 · Görsel (Premium)**, shared by Manga, Book, Comics and Mix profiles.
- Both styles group everyday destinations into Kitaplığım and Koleksiyon cards. Additional destinations remain under Diğer araçlar; restored or shortcut-selected tools expand the group automatically.
- Premium uses translucent cards, profile accent lighting, a subtle profile symbol and a bounded blurred library cover when available. Empty libraries retain the accent background.
- Manga now has a reusable three-step first-import card, a working import action and a lightbulb guide. Empty-library screens omit inactive series filtering/sorting controls.
- Mac Catalyst build and live checks passed: both appearance choices, Notes and recent-additions navigation, tools expansion/collapse, import picker opening/cancellation, Book Hub premium rendering, and Premium selection persistence after a full quit/relaunch. Final state is Manga Home with Premium selected and tools collapsed.
- `python3 Tests/run-mangahub-checks.py` passed. Physical iPad/iPhone interaction has not been retested for these navigation changes.

## Delivered

- Dedicated ink/mint home and series library with resume cards, combined covers, file/completion counts and partial reading progress.
- Series search by title, stored filename, corrected series metadata, volume and chapter. Turkish folding, fractional chapters and Cilt/Vol/Volume/Tome/Bölüm/Chapter aliases are supported. Qualified cilt 2 does not match cilt 20.
- Tümü, Okunuyor, Tamamlandı, Favoriler and Eksik cilt filters combine with search. Internal numbering gaps appear on cards, in a summary banner and in series details; published totals are not inferred.
- Persistent series sorting by title, last read, newest addition or reading progress. Sorting never changes volume order.
- Local single-file series/volume/chapter overrides, reset to filename detection, and batch selection/search/reordering/optional sequential numbering. Preview and Cancel leave records untouched. Complete validation precedes batch mutation; overrides survive backup restore.
- Manga and Webtoon presets apply to a series and are saved immediately. Existing per-book overrides take priority; newly imported volumes inherit saved sibling settings and direction.
- Manga RTL single/double spreads, next-volume navigation past unavailable files, and visible disabled rows for unavailable files.
- CBZ Webtoon uses metadata-based stable frames and bounded nearby image loading, restores the saved page, scrolls with controls hidden and recognizes short final pages. PDF Webtoon uses vertical continuous PDFKit display without page breaks.
- PDF double-page layouts disable the incompatible page controller. Narrow reader subtitles remain on one line, and Webtoon pages expose page-number accessibility labels.
- Series and source identity normalization preserves Japanese/non-Latin titles. Legacy source identities remain readable, with title-derived import comparison for duplicate recognition.

## Automated validation

Production Foundation types are used, covering grouping/order, resume and available-next selection, exact search, filtering/sorting, partial progress, gap detection, manual/batch overrides, invalid input, old settings/libraries, round-trip persistence and strip geometry. Non-Latin identities and fractional filename chapters have regressions.

All checks passed:
```
python3 Tests/run-mangahub-checks.py
python3 Tests/run-bookhub-checks.py
python3 Tests/run-bookhub-workspace.py
python3 Tests/run-bundled-classics.py
```
The broader checks cover Book Hub models, EPUB parsing and reader state, metadata/cover scheduling, schema-3/4 backup compatibility, and all ten bundled classic EPUBs and installation receipts.

## Native Mac Catalyst validation

An isolated DEBUG library contained six manga records, original geometric CBZ/PDF pages, an unavailable physical file and a volume numbering gap. It did not add fixtures to the personal library.

Verified:
- Populated cards, gap banner, unavailable-file row, numeric order and partial progress.
- Single-file volume correction updated ordering and removed its gap notice.
- Batch selected four filtered files, reordered the first two, renamed/renumbered the series and survived relaunch. Unselected series stayed unchanged.
- Search found the corrected series/volume and marked the matching original file in series detail.
- RTL CBZ keyboard navigation and double spread: page 2 left, page 1 right.
- Completion and next-volume action skipped unavailable volume 2 and opened volume 3.
- CBZ Webtoon reopened at page 2, scrolled with controls hidden, updated progress and reached its short final page at 100%, displaying the completion journal.
- Reader presets switched live between Manga/Webtoon and saved successfully.
- PDF RTL keyboard navigation, corrected RTL double spread, Webtoon preset, hidden-controls vertical scrolling and progress updates.
- Series sorting persisted through relaunch; search clearing preserved the active filter.

Final Mac Catalyst build passed with an executable newer than all changed Swift sources. The temporary launch override was removed, the shared scheme was restored, and the normal personal library reopened at its original Manga count (0 files) and approximately 525.8 MB total storage.

## Repeatable UI fixtures

Use a new directory:
```
python3 Tests/run-mangahub-checks.py --fixture-directory /tmp/comicport-manga-new
```
Launch a DEBUG app with `COMICPORT_TEST_LIBRARY` set to that directory. Remove the launch environment override afterwards to return to the personal library. The normal shared launch scheme has no fixture override. The generator refuses an existing destination via the runner and uses original numbered geometric pages rather than copyrighted manga.

## 2026-10-27 — Manga home, discovery and reading milestones

- Added four cover shelves: reading, next volumes, completed and favorites; recent additions have a horizontal cover showcase. Cover actions open the reader and unavailable files remain disabled.
- Added persistent Seriler / Cilt kapakları layouts. Volume-level search and status/favorite filters combine correctly, including completed volumes in partially read series; numeric volume order is retained.
- Added eight original reading tips and five genre-filtered discovery recommendations with official publisher links and short original descriptions. No publisher cover artwork or copied manga panels are bundled.
- Added an independent Manga daily page goal, month/day activity calendar and statistics screen. Sessions are scoped to known manga book IDs, including archived records, deduplicated and grouped by local calendar day; invalid/future sessions are excluded. Goal-day counts use the current goal.
- Added twelve Manga badges with persistent first-unlock dates. Existing analytics decode without the new state; production backups preserve goals and badges, and restore merges earned dates without revoking them.
- Automated Manga activity/library checks and Book Hub workspace/backup compatibility checks passed. Native Mac Catalyst checks covered shelves, volume filtering/search, genre/tip changes, calendar navigation, goal synchronization, all twelve badges and quit/relaunch persistence. A real reader session increased Manga pages from 15 to 16 while unrelated Comic/Book sessions were excluded.
- UI validation used an isolated library of original geometric CBZ/PDF fixtures. The temporary launch override was removed afterwards. Physical iPad/iPhone QA is not included in this pass.

## 2026-10-27 — iPad Simulator validation attempt

- Xcode compiled the iPad/iOS Simulator target successfully and produced `Debug-iphonesimulator/PanelReader.app`. One widget binary-stripping warning was reported; no compile error was shown.
- iPad (A16), iPadOS 26.5 remained on the operating-system boot logo/progress screen, preventing app interaction. A subsequent iPad Pro 13-inch (M5) launch attempt remained queued at Launching PanelReader.
- Portrait/landscape app layouts, theme switching, populated shelves, reader gestures and activity UI therefore remain **not verified on iPad**. Rotating the simulator boot screen is not an app rotation test.
- No personal-library records were changed. No test-library launch override was added; the shared scheme was restored after Xcode reformatted it.
