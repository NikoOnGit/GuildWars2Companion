# Modernization plan

Last updated: 2026-12-30

## Goal and order

Restore a working Android app and repair its existing features before adding new game content. Keep iOS in scope, but perform its platform migration later. This is a plan, not a claim that the listed changes have been implemented. Track execution and decisions in [progress.md](progress.md).

Phase 1 environment and dependency findings are in [android-baseline.md](android-baseline.md). The intended eventual contribution is an upstream pull request; preserve the original app's update and data compatibility.

## Current state

| Area | Evidence and consequence |
| --- | --- |
| Dart and Flutter | `pubspec.yaml` requires Dart `>=3.12.0 <4.0.0`. The app builds with Flutter 3.50.1 / Dart 3.14.0; the latest repository-wide analysis reported zero errors, with warnings and informational diagnostics remaining. |
| Dependencies | The package set has been upgraded for Dart 3, including Flutter Bloc 9 and `mobile_scanner` 7.5.0 in place of `qr_code_scanner`. The former Git-hosted SQLite migration dependency, `timer_builder` and Dart-3-incompatible `bubble_bottom_bar` have also been removed or replaced; broader runtime verification remains open. |
| Android | The modern debug build uses AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0, JDK 21, compile SDK 37, target SDK 36 and minimum SDK 24. It launches on an API 36 emulator; signing, release readiness and old-install upgrades remain unverified. |
| iOS | The Xcode project targets iOS 9.0; the Podfile has its iOS platform declaration commented out. iOS builds require a Mac with Xcode and CocoaPods and have not been tested here. |
| CI and tests | The workflow pins Flutter 3.50.1, Java 21 and Android SDK 37.0, enforces the lockfile, analyzes, tests and builds a debug APK. These checks passed in [GitHub Actions for `3b9625e`](https://github.com/NikoOnGit/GuildWars2Companion/actions/runs/48854180997). |
| Achievements and dailies | Both public legacy daily URLs returned HTTP 503; the [GW2 Wiki](https://wiki.guildwars2.com/wiki/API:2/achievements/daily) marks the old system historical. Step 3.1 separates daily request failures from general achievements. A Wizard's Vault page now displays account-specific daily, weekly and special data; broader game comparison remains open. |
| Game data | Bundled meta-event schedules now contain 35 sequences through SotO/Janthir/VoE and public Convergence entry; raid tracking contains eight wings/30 API IDs. Source-backed schedules and clear mappings have regressions and Android navigation checks. Fractal dailies use the modern category schema; unsupported strike/Fractal and unlisted raid clears are explained rather than fabricated. |
| Masteries and wallet | Public metadata checked on 2026-12-15 contains 40 mastery tracks across eight regions and 80 currencies. Region names/colors/order and unknown-region fallbacks are repaired. Currency 74 has a blank API name and is explicitly labelled; missing metadata preserves real balances without inventing a name. Game comparisons remain final acceptance checks. |
| Local data | Account tokens are stored in SQLite (`tokens.db`), the selected token and preferences in shared preferences, and scheduled notifications in SQLite. Preserve and test upgrade paths. |

HTTP 503 is a point-in-time observation, not proof that every response or remaining daily/festival/fractal feature is permanently unavailable. Authenticated Android checks have been limited; iOS has not been built.

## Next tasks

These are small follow-up work items, not a declaration that the port or release is complete. Detailed acceptance criteria and deferred checks remain below.

- [ ] Investigate untranslated text, separating app labels from API-provided translations; agree on the scope before implementing localization.
- [ ] Investigate targeted achievement-definition cache expiry for long-running sessions, including concurrent reads and failed refreshes, without clearing account data.
- [ ] Review remaining Android UI issues on a device, including navigation insets, card surfaces, gathering tools and the deferred birthday text-size adjustment.
- [ ] Complete the feasible in-game comparisons and account-switching checks; record unavailable test accounts and other blockers.
- [ ] Check Android upgrade and release readiness, including existing-install data, signing availability and the Kotlin Gradle plugin migration warning.
- [ ] Prepare an upstream contribution when its scope and remaining limitations are agreed. iOS remains postponed until a Mac is available.
- [ ] Revisit festival and bonus-event activity identification after the other planned work; do not hide content without a reliable activity signal.

Item search and farm tracking have preliminary, incremental plans in [future-feature-plans.md](future-feature-plans.md); first implementations exist on feature branches, and they are not part of this checklist.

## Phase 1: establish an Android baseline

- [ ] **1.1 Inventory and preserve:** record installed Flutter, Android SDK, JDK, devices and signing requirements; back up test data. Check whether an existing release signing key and app identity must be preserved; do not put credentials in the project.
- [x] **1.2 Choose a compatible toolchain:** selected and documented the locally built Flutter/Dart, JDK, Gradle, AGP, Kotlin and SDK set. The current Play target requirement was checked on 2026-12-11; recheck before release. GitHub-hosted CI also passed for `3b9625e`.
- [x] **1.3 Map dependencies:** documented resolved direct versions, replacements, migration notes, root licenses and Android plugin minima in the baseline. This is not a transitive license audit or a claim that iOS was verified.
- [ ] **1.4 Establish verification:** define reproducible commands and an Android emulator or device. Identify a safe test account with appropriate API permissions; never store its API key in documentation, logs or fixtures.

The user reports the original signing identity and backup status are unknown, and the account previously used is not suitable for all remaining checks. No backup or account data was collected.

**Exit:** toolchain and dependency decisions are documented, the initial blocker is reproducible, and a safe test environment is available.

## Phase 2: make Android build and launch

- [ ] **2.1 Migrate Dart:** convert application and tests to sound null safety, including nullable API fields and plugin interfaces. Resolve removed Flutter APIs and Bloc/Dio breaking changes without changing intended behavior.
- [ ] **2.2 Upgrade dependencies:** migrate packages in compatible groups; replace unmaintained packages only where required. Preserve existing database schemas, token selection, preferences and notification records or add explicit migrations.
- [ ] **2.3 Modernize Android:** migrate to Flutter's supported Gradle plugin layout and compatible wrapper/AGP/Kotlin/JDK; set namespace and supported SDK levels, remove obsolete repositories and update manifest/plugin configuration. Keep application ID unless an explicit decision changes it.
- [x] **2.4 Restore quality gates:** update CI to the selected toolchain; run dependency resolution, static analysis, existing tests and a debug Android build. Fix regressions introduced by the migration.
- [ ] **2.5 Launch and upgrade check:** run on an emulator/device, verify startup and navigation, then test upgrade from an existing install when an old signed build and suitable device are available. Confirm saved accounts, settings, favorites and notifications remain usable.

**Exit:** a reproducible Android debug build starts, automated checks pass, and local-data migration is verified or its remaining blocker recorded.

Work on steps 2.1 and 2.2 together and commit related changes together, while tracking their completion separately. Broader runtime and upgrade checks remain open.

Step 2.4: analysis fails on errors and warnings while reporting informational deprecations without failing; five existing unused-import warnings were removed. The local offline lockfile check, analysis, tests and debug build passed on Windows. The first hosted run exhausted the Java heap during Jetifier; a CI-only 3 GB Gradle heap and two-worker limit were added. The [hosted run for `3b9625e`](https://github.com/NikoOnGit/GuildWars2Companion/actions/runs/48854180997) passed dependency resolution, analysis, tests and the Android debug build.

## Phase 3: repair existing functionality

- [x] **3.1 Separate achievement loading:** legacy daily HTTP/network failures and malformed successful responses are isolated from general achievements/masteries. Invalid daily payloads show unavailable/retry rather than a fabricated empty success; explicitly returned empty lists remain distinct. Focused checks exercise partial availability, malformed payloads, recovery and general achievement errors. The modern Android profile build passes.
- [x] **3.2 Restore current dailies:** the account-specific Wizard's Vault view uses [daily](https://wiki.guildwars2.com/wiki/API:2/account/wizardsvault/daily), [weekly](https://wiki.guildwars2.com/wiki/API:2/account/wizardsvault/weekly), and [special](https://wiki.guildwars2.com/wiki/API:2/account/wizardsvault/special), requiring `account` and `progression` permissions. Focused checks cover the three account endpoint paths, permission gating, malformed/empty results, invalid keys, outages and independent tab retries. The current Android profile APK loaded all three authenticated tabs. This closes the API/UI repair, not a direct in-game value comparison; the user previously reported correct data and progress.
- [x] **3.3 Resolve legacy behavior:** the existing fractal view uses the modern-schema [achievement categories API](https://wiki.guildwars2.com/wiki/API:2/achievements/categories) for independent today/tomorrow lists, without showing unverified completion in lists or details. Refresh on opening, resume and UTC reset, unavailable/retry states and recovery have regression coverage. Both tabs loaded different objectives on the current Android profile APK. Legacy dailies explicitly explain unavailable data; Wizard's Vault remains separate from public objectives. Implementation review is complete; in-game comparison and festival behavior are explicitly deferred below, not verified or silently enabled.
- [x] **3.4 Verify account features:** representative API/model/widget regressions cover token management and permission-dependent navigation, account-session isolation, characters/builds/equipment, bank/materials, wallet, trading post, PvP, achievements and masteries, including failures, retries and missing/unknown fields. The complete suite passes (184 tests). Previously documented authenticated emulator checks cover startup and feature navigation. PvP supports missing rating changes and historical seasons without badges; the public season API's missing newer seasons remains an explicit limitation. Real second-account switching and game-value comparisons are deferred to final acceptance, not claimed as verified.
- [x] **3.5 Verify existing timers and notifications:** all 24 bundled meta-event sequences and both boss sequences match the wiki's represented UTC starts (798 over one day). Phase durations match except the documented Dragon's Stand start window and aggregated Dragon's End preparations; newer wiki events remain Phase 4. Automated checks cover UTC/local conversion, year/reset boundaries, offsets, single/daily reminders, failed persistence/scheduling, notification/exact-alarm permission denial and UTC recurrence across DST fixtures. One native single reminder delivered on the emulator. Native recurrence, reboot, time-zone/DST changes and old-install alarm behavior remain explicitly deferred to final acceptance. Existing saved alarms are not rescheduled automatically; exact delivery is not promised.
- [x] **3.6 Verify progression:** all 13 bundled world-boss IDs, 33 dungeon-path IDs and 26 raid-encounter IDs match the live public API, rechecked during close-out including path/encounter ownership within each dungeon/raid wing. Clear endpoints use `account` and `progression` permissions; bosses/dungeons reset daily, raids weekly. Lists now explain unavailable clears for keys without progression permission, and malformed clear lists fail rather than being coerced into IDs. Focused checks cover empty/reset results, fresh account state, permission scope and failed requests; these pass in the complete 184-test run. The updated debug APK opened authenticated world-boss, raid and dungeon views on Pixel 7 API 36; raid/dungeon details showed weekly/daily progress. This is not an in-game comparison or proof of a positive clear changing live. Additional API encounters are inventoried for phase 4.
- [x] **3.7 Make current API data robust:** checked and re-inventoried 40 public mastery tracks across eight regions and 79 currencies. Added Jade/Sky/Wild/Magic expansion labels and stable region/track ordering; unknown region names remain intact instead of being called End of Dragons. Regional badges use existing art where available and a labelled generic symbol elsewhere; API mastery-level/currency icons remain cached network images. Unstarted mastery entries may omit `level`; malformed level indices fail visibly. Per user choice, unmatched wallet IDs retain their real balances with an explicit metadata-unavailable label and icon fallback, rather than blocking the whole wallet. The API's unnamed currency 74 has a separate name-unavailable label. Parsing, sorting, permission, progress, both-theme contrast and narrow-layout regressions pass in the complete 184-test run; the updated Android build displayed translated mastery details, newer icons and current wallet currencies on the authenticated emulator. No in-game value comparison was performed.

**Exit:** existing supported features work on Android or explicitly explain why unavailable; tests cover repaired behaviors and an authenticated smoke test is documented without secrets.

All seven implementation/recovery reviews are complete. This is not a release-readiness declaration: the final acceptance checklist below, deferred festival repair, signed-upgrade checks and later phases remain open.

Reminder verification stops at the successful native one-time delivery check by user decision. Long-term daily recurrence, reboot recovery and on-device DST/time-zone behavior remain unverified; further reminder testing is deferred, not a prerequisite for continuing with 3.6.

### Deferred final acceptance checks

The user will perform a full test after the app is finished. In-game comparisons are not blockers to continuing implementation; completed implementation checkboxes do not imply these checks passed.

- [ ] **3.1-3.3 Achievements and dailies:** compare achievements and Vault daily/weekly/special objectives and progress with the game; compare Fractal Today/Tomorrow rotations across a UTC reset. Fractal completion stays hidden pending validation of repeatable/reset semantics.
- [ ] **3.3 Festival dailies:** test during an active festival and determine a reliable active-festival signal; populated public categories alone are insufficient. Festival repair remains deferred, not declared complete.
- [ ] **3.4 Account features:** compare characters/builds/equipment, bank/materials, wallet, trading post, PvP, achievements and masteries with the game. With a second account, test real account switching and keys with restricted permissions; verify no old-account data or routes remain.
- [ ] **3.5 Timers and reminders:** compare displayed events with the game; verify native daily recurrence, reboot recovery, time-zone/DST changes and existing-install alarm behavior. Existing saved alarms are not automatically rescheduled.
- [ ] **3.6 Clears:** compare world-boss/dungeon/raid clears with the game, including a positive clear changing and daily/weekly reset.
- [ ] **3.7 Metadata:** compare newer mastery tracks, region colors/icons and wallet names/balances with the game.
- [ ] **4.2 New schedules:** compare the eleven new sequences with the game across UTC/local/reset boundaries, including Convergence public-entry windows. Inner Nayos/Lowland Shore must not imply a verified fixed countdown or private-instance tracking.
- [ ] **4.3-4.4 New content:** verify positive Mount Balrior weekly clears/reset with a suitable account, newer mastery levels/currencies and regional presentation. Confirm unsupported encounters/difficulty-specific clears are explained rather than marked complete.

Mastery color follow-up: the user clarified that newer tracks appeared missing because they shared a gray color. Match the [Mastery wiki](https://wiki.guildwars2.com/wiki/Mastery) point-icon color families: Secrets of the Obscure gold, Janthir Wilds blue and Visions of Eternity coral/orange. Use darker card shades for readable white text and lighter generic symbols for dark-theme identification; unknown future regions retain a neutral fallback.

### 3.4 account/session and recovery checkpoints

- [x] Validate the key and account before selecting the key; serialize setup/login/logout and check selected-key persistence results.
- [x] Replace account-specific feature state and navigation on session changes, including restricted keys for the same account. Preserve global settings, saved keys, notifications and public caches.
- [x] Isolate cached achievement definitions from account hydration and reset navigation selection when permissions change.
- [x] Cover delayed old responses, restricted permissions, distinct accounts, failed account loads, retry and missing selected keys with synthetic regressions; build Android and check authenticated startup.
- [x] Verify character/equipment, inventory and build-selection failures and retries. Keep detail routes open on failure, resolve refreshed models, and handle missing characters/equipment tabs explicitly.
- [x] Verify bank/material failures, ordered retries, missing item metadata and permission-dependent storage actions without treating unrequested data as an empty successful load.
- [x] Verify trading-post transaction/listing failures and retries, reject stale cached transactions after a failed reload, and keep disappeared orders in an explicit recoverable state.
- [x] Verify ordered achievement loads, detail hydration, progress-refresh and favorite-save retries. Rehydrate open details after a full reload, preserve the requested progress scope on failure, and keep removed categories recoverable. Favorite saves must report failure and remain idempotent on retry.

These are synthetic-account/HTTP-fixture checks plus existing-account startup/navigation smoke checks, not live switching between real accounts or in-game value comparisons. Implementation/recovery review is complete. The user deferred live switching until a second real account is available and all in-game comparisons to final acceptance above.

Emulator responsiveness follow-up: Android recorded a touch-dispatch ANR under heavy guest CPU pressure. Restarting the same virtual device restored navigation without erasing data; the underlying ANR trigger is not established. A separate APK-install failure was diagnosed as insufficient device storage. A smaller x86-64 profile APK installed and opened achievement details successfully without clearing caches or changing accounts. This is not a permanent ANR fix, a release-signing check or completion of deferred reminder/reboot verification.

Release-highlights follow-up: replace the outdated startup message with at most four high-level highlights from the newest unseen feature release supported by the installed build. Keep all historical entries in Settings > Changelog. The upgrade uses preview version `1.7.0-dev.1+47`; dismissing the popup records that build, so ordinary subsequent launches do not repeat it. This preview does not declare modernization or Phase 3 complete.

## Phase 4: add newer game content

- [x] **4.1 Inventory current releases:** dated source/API inventory below covers Secrets of the Obscure, Janthir Wilds and the verified Visions of Eternity finale. The public raid API exposes one additional wing; public metadata already supplies newer mastery/currency definitions. Distinguish released game content from API coverage.
- [x] **4.2 Expand timers:** added eleven verified sequences for SotO/Janthir/VoE and public Convergence entry, with source/UTC/update instructions in the timer README. Categories now follow bundled regions instead of stopping at Cantha. All added phase starts/durations and year-boundary next occurrences have regression coverage; category navigation passes. Inner Nayos/Lowland Shore limitations and Convergence entry-window semantics are explicit in the UI; no unsupported timer was invented.
- [x] **4.3 Expand encounter tracking:** added Mount Balrior's four API-exposed weekly checkpoints/encounters, bringing the existing tracker to eight wings/30 IDs. Fixtures cover partial clears, reset state, unknown IDs, permissions and the visible new row. New/unknown raids use the existing generic raid banner rather than another wing's art. The raid UI explicitly distinguishes API-backed clears from unsupported strikes, Fractals, difficulty-specific clears and unlisted newer raids; Fractal dailies remain separate.
- [x] **4.4 Update mastery and currency presentation:** rechecked the current API including Rift Amplification (48, four levels) and the other Sky/Wild/Magic tracks. Chapter 3's dynamic metadata, regional labels/colors/order, API level icons and labelled unknown-art fallback already cover them. All nine mastery/wallet regressions pass; no redundant hardcoded tracks, balances or unlicensed regional images were added. Currency 74 remains explicitly unnamed, not guessed.
- [x] **4.5 Validate content:** all 189 tests and the Android x86-64 profile build pass. Added schedule/reset/category and Mount Balrior regressions cover the new content. The updated emulator opened VoE > Leyspring Hollows > Depths of Cruelty > spawn times and Mount Balrior > Weekly Progress. Validation also fixed wiki query encoding for the combined Wizard's Tower activity name containing `&`, with a widget regression. Existing wiki/GW2.Ninja attribution and the repository license are retained; only existing generic artwork is reused. Final APK installed/launched without clearing data or token re-entry. In-game/native recurrence/release-signing acceptance remains deferred, not claimed.

**Exit:** each shipped addition has verified source data, a maintainable update path and explicit API limitations.

All five implementation steps are complete on `phase-4-new-game-content`, with separate commits. This does not close earlier quality/release gates or the deferred final acceptance checklist.

### 4.1 source inventory (2026-12-08)

| Area | Verified gap and implementation boundary |
| --- | --- |
| Releases | ArenaNet's [2026-09-15 Visions of Eternity finale](https://www.guildwars2.com/news/play-the-finale-of-visions-of-eternity-today-with-code-of-creation) confirms Leyspring Hollows, Solitary Throne, Nexus of Eternity and Rift Amplification. This is the latest release verified for this inventory, not a promise that API coverage matches every released encounter. |
| SotO schedules | The [wiki timer data](https://wiki.guildwars2.com/index.php?title=Widget:Event_timer/data.json&action=raw) supplies Skywatch Archipelago, Amnytas and Wizard's Tower activity patterns. Add verified represented phases, retaining gaps. |
| Janthir schedules | The same source supplies Janthir Syntri and Bava Nisos patterns. [Lowland Shore](https://wiki.guildwars2.com/wiki/Lowland_Shore) has local event chains, but no supported fixed UTC schedule was established; do not invent a countdown. |
| VoE schedules | Verified source patterns cover Castoran day/night, Shipwreck Strand, Starlit Weald, Eternity's Garden and Leyspring Hollows. Two- and three-hour cycles fit the existing timer model. |
| Convergences | The source provides a three-hour public-entry pattern for Mount Balrior, Outer Nayos and Nexus of Eternity. These are ten-minute entry windows, not encounter-duration or private-instance timers. |
| Unscheduled metas | [The Road to Heitor](https://wiki.guildwars2.com/wiki/The_Road_to_Heitor) depends on Inner Nayos map readiness; [Into the Spider's Lair](https://wiki.guildwars2.com/wiki/Into_the_Spider%27s_Lair) depends on preceding metas. Explain this limitation rather than generating a wall-clock schedule. |
| Encounter clears | Live [raid definitions](https://api.guildwars2.com/v2/raids?ids=all) add Mount Balrior: `camp`, `greer`, `decima`, `ura`. Add those weekly clear IDs through the existing tracker. The [API route index](https://api.guildwars2.com/v2) exposes no dedicated strike/fractal account-clear endpoint; released VoE encounters are also absent from current raid definitions. Do not infer completion from unrelated achievements, Vault objectives or Convergence entry. |
| Masteries/currencies | Live public metadata remains 40 tracks/eight regions and 79 currencies. Chapter 3 already handles Sky/Wild/Magic names, colors, order, unknown regions, absent account levels and unnamed currency 74. Reuse those dynamic paths; do not add redundant hardcoded balances or pretend new region artwork exists. |

## API resilience follow-up

- [x] Isolate missing or malformed individual achievement definitions and missing category references: retain available achievements, identify incomplete sections with a retry, and do not display partial achievement totals or completion percentages as complete. Retry currently reloads the achievement data rather than only the failed IDs.
- [x] Load Achievements and Masteries independently, retaining the working section and showing section-specific errors and retries. Start independent requests in parallel; distinguish loading, unavailable and successfully empty data. Guard against obsolete results and keep missing mastery details recoverable.
- [x] Isolate malformed individual achievement groups and categories, including invalid nested IDs, and accept HTTP 206 partial catalogs as incomplete. Retain valid records, show a retryable catalog warning, mark missing referenced categories within their groups and suppress incomplete achievement-point totals. Whole-collection and request failures are handled separately below.
- [x] Isolate account-achievement progress request and parsing failures from public achievement definitions and dailies. Show a retryable progress warning and suppress account completion, mastery-reward availability badges and point totals until the complete progress response is available. The retry reloads achievements with the original permission scope, not only the progress endpoint.
- [x] Isolate whole achievement group/category endpoint failures and malformed collections from available daily and Fractal data. Show retryable catalog errors, suppress incomplete totals, retain available daily details, and warn when favorites may be incomplete. Retries reload the achievement section with the original permission scope; mastery and Wizard's Vault remain independent.
- [x] Isolate malformed cached achievement records and failed definition batches: retain valid cached and successfully downloaded definitions, log failures, identify missing details in affected views and retry with the same progress scope. Stop further batches on connection failures, authorization failures or rate limits; do not suppress cancellation or unexpected errors. Incomplete totals are withheld. Database load and write failures still fail the achievement section explicitly and remain retryable; no cache database is deleted or bypassed.
- [x] Isolate account-mastery progress failures and incompatible responses from public mastery tracks. Show a mastery-specific retry, omit completion and mastery totals when progress is unavailable, and refresh already-open level details without displaying stale completion. Retain the original permission scope and do not reload achievements on a mastery retry.
- [x] Isolate unavailable, partial or malformed public currency metadata from account wallet balances. Keep valid balances and compatible metadata visible, label unknown currency IDs and icons, and offer a retry even for an empty wallet. Account balance failures and partial or malformed account responses still show an error instead of incomplete or fabricated amounts.
- [x] Isolate failed, incomplete or malformed PvP map metadata batches from game history. Preserve match scores, results and available map names; label missing maps and offer a PvP reload. Map and season metadata requests run in parallel.
- [x] Isolate unavailable, partial or malformed public PvP season metadata from account standings. Keep known standings and ratings visible, label missing season IDs, and refresh already-open details on retry without showing stale rewards. Retry reloads PvP rather than only season metadata.
- [x] Preserve achievement details when referenced item metadata is unavailable or partial. Show an item fallback and a detail-specific retry; keep cache database errors explicit.
- [x] Isolate achievement title metadata failures from other details. Skip title requests when no title reward exists, show missing titles and a detail-specific retry, and refresh previously incomplete cached title catalogs on retry.
- [x] Isolate unavailable or partial achievement collection skin metadata, retaining known skins and showing a fallback and detail retry for missing skins.
- [x] Isolate unavailable or partial achievement collection mini metadata, retaining known minis and showing a fallback and detail retry for missing minis.
- [x] Isolate PvP rank metadata and the statistics, standings and match-history account requests. Keep successful sections accessible, show a retry for unavailable data, distinguish failures from empty histories, and refresh open season details without stale standings. Requests start in parallel, but the shared loading screen waits for them and their dependent metadata; retry reloads all PvP data.
- [x] Isolate bank, shared inventory and material account endpoint failures from each other. Keep permission-eligible navigation available, show an error and retry for unavailable sections, and do not treat malformed or partial account responses as empty storage. Retry reloads all permitted bank sections.
- [x] Isolate bank data and build-storage failures from each other, keeping both permission-eligible destinations accessible and showing an error instead of an empty list for the failed one. Requests start in parallel; the shared loading screen waits for both, and retry reloads both permitted scopes.
- [x] Retain bank and material quantities when public item, skin or material-category metadata is unavailable or partial. Show missing item and category IDs, suppress incomplete item details, and offer a retry. Preserve valid cached and fetched metadata; cache database failures still produce an explicit section error.
- [x] Recover malformed individual cached item, skin, mini, skill and trait records without resetting app data. Keep valid cached records, leave malformed rows on disk until a successful re-fetch replaces them, and preserve strict network error handling. Database open, query and write failures remain explicit; do not delete or bypass the database.
- [x] Review remaining shared API-dependent loads and their failure and retry scopes. These were code-inspection findings before the subsequent changes below, not proof of live API failures:
  - PvP starts account requests together, then waits for map/season metadata; bank loads permitted bank and build-storage scopes together, with bank account and metadata requests nested inside. Both show a shared loading screen until all work completes and retries reload all permitted data. Bank cache database failures remain explicit section errors.
  - Character lists require characters, titles and professions together; a missing profession also fails the list. Character details retain the list on failure, but item/skin hydration runs before build metadata and either failure prevents details from being marked loaded. Detail refresh reloads the list and details.
  - Build storage requires specialization, trait and skill metadata before returning any builds; missing required references fail the storage section. It remains separate from the bank scope.
  - Trading Post requires four transaction responses and delivery, followed by strict item metadata, before returning any section. A failure shows a whole-page error and retry reloads everything. Individual listing requests have separate failure handling after the page loads.
  - Raids, dungeons and world bosses load their definitions before account completion. When requested completion fails, their BLoCs show a section error rather than public definitions. World bosses also require local schedule data. Retries reload the respective section with its progress scope.
  - Achievements wait for cache loading and shared definition hydration around otherwise independent catalog, daily and progress requests. Cache database failures remain explicit; achievement and mastery sections are separate.
- [x] Isolate Trading Post transaction and delivery failures, retaining available sections and distinguishing failures from empty lists. Keep actual prices and quantities when item metadata is unavailable, identify missing item IDs and offer a retry. Retry reloads the full Trading Post; cache database errors remain explicit.
- [x] Isolate missing or unavailable character title and profession metadata from character lists. Retain the API profession identifier and an explicit title fallback, show a retry, and refresh previously incomplete title catalogs.
- [x] Separate character equipment/inventory detail failures from build-detail failures. Retain the working section and retry the failed scope without reloading successful details. Full account refresh reloads both; finer-grained metadata recovery is covered below.
- [x] Retain character equipment and inventory entries when individual item, skin, upgrade or infusion metadata is unavailable. Show item IDs and quantities where known, disable incomplete item details and offer a retry. The retry refreshes the character list and both detail scopes; database failures remain explicit.
- [x] Retain character builds when specialization, trait or skill metadata is unavailable. Display available skills and traits with unavailable placeholders and a retry; malformed or incomplete specialization definitions are labelled unavailable. Retrying refreshes character data and both detail scopes. Build storage keeps its existing separate behavior.
- [x] Keep build-storage names available when specialization, skill or trait metadata is unavailable or incomplete. Disable incomplete build details and offer a retry that reloads both permitted bank scopes. Clear the specialization catalog after incomplete hydration so a subsequent retry can fetch it again; character hydration remains strict.
- [x] Keep world-boss schedules visible when account clears fail or are malformed. Indicate unavailable daily clears and offer a retry without changing the original permission scope; valid empty clears and missing progression permission remain distinct.
- [x] Keep dungeon paths visible when account clears fail or are malformed. List and open detail views indicate unavailable daily progress and allow a retry; refreshed details do not retain earlier clears.
- [x] Keep raid encounters visible when account clears fail or are malformed. List and open detail views indicate unavailable weekly progress and allow a retry; refreshed details do not retain earlier clears.
- [ ] Prioritize and implement any further isolation from this review in bounded tasks. Keep account permission scope and database failures explicit, retain parallelism where possible, and distinguish unavailable completion or metadata from real empty data.
- [ ] Keep Hall of Monuments within the existing Achievements view, rather than adding a separate screen. Support additional categories and fields as the API evolves; isolate incompatible or missing data so other achievements and app features remain usable. Avoid inventing unavailable objective or reward status.
  - On 2026-12-11 a subsequent public response listed 119 distinct achievements across five categories, compared with 98 on December 9. All 119 parsed, round-tripped through the cache model and hydrated into category pages; the introduction detail was exercised in a widget check. One referenced item (110644) returned HTTP 404 and now has a retryable fallback. A synthetic Hall category verifies account-progress mapping and outage handling; real account progress and in-game coverage remain unverified.
  - On 2026-12-15 the five categories listed 123 distinct achievements, all returned by the public definitions endpoint. All categories and definitions parsed with the app models, and definitions survived a cache serialization round-trip. Counts alone do not identify which definitions changed; real-account progress and device display remain unverified. Item 110644 still returned HTTP 404.
  - Definitions are cached for 31 days using UTC dates; expired database entries are removed when the cache first loads, and uncached IDs are fetched. Already-loaded memory entries are not rechecked for expiry until a new service is created. Existing definitions can therefore remain stale during a long-running session; freshness against a real account/device remains unverified.
  - Investigation: group/category lists and eligible account progress are fetched again on achievement reload, but a successful cached definition is reused; retry does not force its refresh. Settings' clear-cache action also clears item and build caches, so it was not used. Consider a targeted expiry/refresh strategy that preserves account data and handles concurrent reads and failed refreshes explicitly before implementing it.
- [ ] Consider further bounded isolation: build storage still marks all builds incomplete if any strict metadata hydration fails; PvP, bank and Trading Post still wait for all relevant sections before showing their shared loaded state. These are code-inspection findings, not proof of a live outage.
- [x] Include delivered partial availability and recovery improvements in the release notes; describe only behavior actually delivered.

## Phase 5: iOS and release readiness

Postponed at the user's request on 2026-12-08 because a Mac is not currently available. Android physical-device testing can proceed separately; release signing remains an explicit prerequisite for release APKs.

- [ ] **5.1 Prepare iOS:** on a Mac, select a supported minimum deployment target from the chosen Flutter/plugins, update Xcode/Podfile/CocoaPods settings and resolve plugin migrations.
- [ ] **5.2 Verify iOS:** build and run, verify API permissions, storage upgrades and notification behavior on simulator/device; document any platform differences.
- [ ] **5.3 Prepare release:** test Android release build and signing separately from debug, verify current store policies and iOS signing if releasing there, and update development and release documentation. Do not assume access to existing store accounts or signing keys.

**Exit:** platforms chosen for release have passing builds and documented smoke checks; unresolved store/signing dependencies are visible.

## Deferred Android follow-up

- [ ] Verify the reported wiki-button issue on the affected Android device and screen. The shared header now keeps controls above its content, launches directly without an Android package-visibility precheck and reports launch failures; the original device-specific cause remains unconfirmed.
- [ ] Verify the bottom app menu on Android with three-button and gesture navigation. The menu now respects the full bottom safe inset; widget checks cover changing inset sizes and selectable controls, but device layouts remain unverified.
- [x] Restore gathering tools on character equipment pages: read Sickle, Axe and Pick from character-wide equipment rather than the equipment tab. Tests cover both tabs, missing metadata and retry, and empty slots; real-account device review remains open.
- [ ] Investigate the report that Wizard's Vault daily information does not update; verify refresh and progress against a suitable account and the game before deciding on a fix. On 2026-12-29, code inspection found each tab fetches when created and on manual refresh, with no automatic resume/reset refresh. The upstream API has confirmed open reports of [stale objectives until login](https://github.com/gw2-api/issues/issues/126) and [delayed updates](https://github.com/gw2-api/issues/issues/129); neither establishes the cause for this account.

## UI polish

- [ ] Investigate and fix untranslated app text: switching the API language still leaves many labels and messages in English. Distinguish application text from API-provided translations.
  - Initial inspection: the setting is labelled "Api and Wiki Language"; it changes the API `Accept-Language` header and wiki links, while application labels such as the language dialog are English literals. Decide which app languages and screens to support before implementing app localization.
- [x] Correct rounded button and expandable-card elevation surfaces to match their 12-pixel corners, avoiding the visible rectangular background. Both themes, disabled buttons and expandable interaction have widget coverage; device review remains open.
- [x] Restore shared card surfaces in both themes: default `CompanionCard` to the theme card color and match the elevation radius to the card. Preserve explicit background colors. Widget coverage checks both themes and custom backgrounds; device review of the reported pages remains open.
- [ ] Confirm the user-reported invisible selected-tab label on the affected device and screen. The daily achievement tabs had selected text matching their background in the light theme; their labels and indicator now use contrasting colors, and selected text has a distinct weight. Widget checks cover both themes, all daily categories, both selections and enlarged text. The originally reported screen and device are not yet confirmed.
- [x] Improve the appearance of the achievement error card during UI polish. The shared card now has a themed background, heading, icon and readable retry action. Widget checks cover both themes, narrow screens, enlarged text and retry; device review remains open.

## Future feature ideas

- [x] Consider an item search across the bank and all character inventories. First version on `feature/item-search`.
- [x] Consider farm tracking as a future feature. First version on `feature/farm-tracking`.

## Final deferred follow-up: event activity

- [ ] Revisit filtering inactive bonus-event achievements after the other planned work. No simple standalone activity signal has been identified. Investigate a reliable source; do not infer activity from populated categories or hide content when activity cannot be established.

## References

- [Flutter Android Gradle plugin migration](https://docs.flutter.dev/release/breaking-changes/flutter-gradle-plugin-apply)
- [Dart null safety](https://dart.dev/null-safety)
- [GW2 API: legacy dailies](https://wiki.guildwars2.com/wiki/API:2/achievements/daily)
- [GW2 API: Wizard's Vault daily](https://wiki.guildwars2.com/wiki/API:2/account/wizardsvault/daily) and [public objective definitions](https://wiki.guildwars2.com/wiki/API:2/wizardsvault/objectives)
- [GW2 Wiki event timer](https://wiki.guildwars2.com/wiki/Event_timers) and the existing attribution in `assets/data/event_timers/README.md`
