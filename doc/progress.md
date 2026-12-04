# Modernization progress

Last updated: 2026-12-04

Use the step IDs in [modernization-plan.md](modernization-plan.md). Mark a step complete only after its exit criteria and relevant verification are met. Record decisions, blockers and dates here as work progresses; do not include API keys, signing secrets or personal account data.

## Status

- [x] Inspect the project and create the initial plan and progress document.
- [ ] **Phase 1:** establish an Android baseline (1.1-1.4).
- [ ] **Phase 2:** make Android build and launch (2.1-2.5).
- [ ] **Phase 3:** repair existing functionality (3.1-3.7).
- [ ] **Phase 4:** add newer game content (4.1-4.5).
- [ ] **Phase 5:** iOS and release readiness (5.1-5.3).

The individual step checkboxes and phase exit criteria are in the plan; update both documents when a phase changes status.

Plan steps 2.1 and 2.2 remain separate checkboxes, but are worked on together and related changes are committed together.

**In progress:** Phase 1 baseline verification and phase 2 Android build migration. The environment and package inventory is in [android-baseline.md](android-baseline.md). Modern toolchain compatibility, package choices, test account and real-device upgrade verification remain open.

## Decisions

| Date | Decision | Reason |
| --- | --- | --- |
| 2026-12-03 | Support Android and iOS, prioritizing Android; address iOS later. | User preference. |
| 2026-12-03 | Restore and repair existing functionality before adding new features. | User preference. |
| 2026-12-03 | Keep project documentation in the `doc` folder. | User preference. |
| 2026-12-03 | Use a separate named branch for each phase in the existing checkout, without worktrees. Push progress only when explicitly requested. | User preference. |
| 2026-12-03 | Ask the user before every push. | User preference. |
| 2026-12-03 | Preserve the original application's update path and user data; the intended eventual contribution is an upstream pull request. | User preference. |
| 2026-12-03 | Raising the Android minimum is acceptable, including Android 11/API 30 if needed; prefer broader support where feasible. | User preference. Flutter 3.50 supports Android 7/API 24 and newer. |
| 2026-12-04 | Work on and commit related changes for steps 2.1 and 2.2 together, while tracking them separately. | User preference; the work overlaps. |

## Assessment and verification

| Date | Observation | Result / next action |
| --- | --- | --- |
| 2026-12-03 | Installed Flutter 3.41.6, Dart 3.11.4 and Java 11. | Select and verify a mutually compatible toolchain in 1.2. |
| 2026-12-03 | `dart pub get --dry-run --offline` with the current project. | Failed: project Dart lower bound is 2.8, while Dart 3 requires null safety. No dependency upgrade was performed. |
| 2026-12-03 | Public `/v2/achievements/daily` and `/tomorrow` requests. | Both returned HTTP 503 at inspection time; Wiki marks legacy dailies historical. General achievements currently depend on both requests (3.1). |
| 2026-12-03 | Public `/v2/wizardsvault/objectives?ids=1`. | Returned HTTP 200; this public definition is not proof of account-specific assignments or progress. Authenticated endpoints were not tested. |
| 2026-12-03 | Inspected Android/iOS build files, dependency manifest, CI, existing tests, data assets and relevant feature code. | Findings and work items recorded in the plan. No app build, test suite, device run or authenticated smoke test was performed. |
| 2026-12-03 | Rechecked the clone at `NikoOnGit/GuildWars2Companion`, branch `master`. | Local HEAD matches the remote `master` at `c943217`; both documents are present but untracked. The recorded Dart, Android, iOS, CI and legacy daily findings still apply. |
| 2026-12-03 | Checked GitHub access. | The active GitHub CLI account can read the fork but reports no push permission. No push was attempted. |
| 2026-12-03 | Pushed the initial documents on `phase-1-android-baseline`. | Git Credential Manager authenticated the push as `NikoOnGit`; the repository-specific Git author uses the personal no-reply address. GitHub CLI account selection remains separate. |
| 2026-12-03 | `flutter doctor -v`, `flutter emulators`, `adb devices` and installed SDK inspection. | Android SDK and four AVD configurations found; no device connected, emulator launch not verified, and some SDK licenses require user review. Flutter selects Android Studio JDK 21 even though `java` on PATH is JDK 11. |
| 2026-12-03 | Queried Flutter release metadata, current Play policy and dependency metadata. | Candidate toolchain and incompatible dependencies recorded in the baseline; no upgrade or compatibility build has been performed. |
| 2026-12-03 | Checked the existing Flutter 2.10.5 environment and attempted dependency resolution in an isolated scratch project. | Offline resolution lacked cached packages. Online resolution failed when Git rejected the legacy dependency's bare cache repository; its locked manifest was verified on GitHub. No project files or shared SDK were changed. |
| 2026-12-03 | User reviewed Android SDK licenses; `flutter doctor -v` was rerun. | All Android licenses are accepted. |
| 2026-12-03 | Installed Flutter 3.50.1 / Dart 3.14.0 in a separate Puro environment. | Verified the version; the existing default Flutter environment was not changed. The app has not yet been migrated to it. |
| 2026-12-03 | Replaced `sqflite_migration` with a local helper, upgraded SQLite and test dependencies, and resolved packages under Flutter 2.10.5. | The Git dependency is no longer needed. SQLite integration tests preserve sample token rows, upgrade a sample old cache and check fresh creation. |
| 2026-12-03 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 13 tests passed using Flutter 2.10.5. This is not a modern Flutter build or a signed-device upgrade test. |
| 2026-12-03 | Replaced the three `timer_builder` uses with a shared second-aligned ticker. | Timer updates and disposal are covered by a widget test. The complete legacy Flutter suite passed with 14 tests; modern Flutter and Android runtime verification remain open. |
| 2026-12-03 | Tried resolving `package_info_plus` with existing dependencies on Flutter 2.10.5. | The compatible older plugin conflicts with Dio 3's `http_parser` constraint, and newer plugin versions require a newer SDK. Kept `package_info` unchanged; upgrade it together with Dio and Flutter. |
| 2026-12-03 | Upgraded Dio to 5 and migrated the request interceptors. | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`: all 18 tests passed. Request tests cover language and token headers, client/server status handling and token retrieval failures. Modern Flutter and Android networking remain unverified. |
| 2026-12-03 | Retried `package_info_plus` after the Dio upgrade. | Resolution still fails: the compatible plugin conflicts with the current notification plugin's `plugin_platform_interface`, while newer versions require a newer SDK. `package_info` remains unchanged. |
| 2026-12-03 | `puro --no-update-check -e f210 flutter analyze --no-pub`. | Reported 41 existing informational lint/deprecation findings and returned nonzero; targeted Dart analysis of the Dio changes reported no issues. |
| 2026-12-04 | Began step 2.1 by opting the database migration helper, ticker, HTTP client, URL utility, token service and configuration service into null safety individually. | The rest of the app still uses legacy Dart. Tests run in mixed/unsound mode with Flutter 2.10.5; this is not yet a Dart 3 or fully sound-null-safe build. Preserve existing token and preference keys. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 19 tests passed, including a new test for existing token and configuration preference keys. This uses mock preferences, not a real-device upgrade. |
| 2026-12-04 | Attempted to upgrade `shared_preferences` and `url_launcher` while retaining the legacy notification plugin. | Dependency resolution failed because the newer URL plugin and old notification plugin require incompatible `plugin_platform_interface` versions. Kept the original plugin versions; migrate these together with notifications. |
| 2026-12-04 | Migrated the shared database configuration class and all eight database configurations to null safety. | SQLite integration tests check that existing token and scheduled-notification rows remain intact and that the item cache upgrades. This does not verify operating-system notification delivery or a real-device upgrade. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 20 tests passed after the database configuration migration, using the legacy mixed-mode environment. |
| 2026-12-04 | Upgraded `flutter_local_notifications`, `shared_preferences` and `url_launcher` together to transitional Flutter 2.10-compatible versions. | Tests exercise existing preference keys, URL launch behavior, and single/daily notification channel calls and storage. The notification APIs remain deprecated and the plugin still requires Dart `<3.0.0`; no native delivery or old-install upgrade was verified. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 26 tests passed after the plugin migration; tests run in mixed/unsound mode. |
| 2026-12-04 | Retried `package_info_plus` with upgraded dependencies. | Resolution succeeded, but Flutter rejected its Android v2-only plugin while the manifest uses the v1 application. The existing QR plugin uses v1 registration; keep `package_info` until the scanner and Android embedding migrate. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter build apk --debug --no-pub`. | Failed because the project uses the deprecated Android v1 embedding. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter build apk --debug --no-pub --ignore-deprecation`. | Reached Gradle but failed evaluating `android/app/build.gradle`: release signing configuration calls `file()` with a missing store path even for a debug build. Android build configuration needs correction in 2.3; no signing credentials were requested. |
| 2026-12-04 | Upgraded `qr_code_scanner` to transitional 0.4.0, adapted its barcode stream, migrated Android to embedding v2 and replaced `package_info` with `package_info_plus` 1.4.2. | Widget tests use a fake scanner and cover empty/duplicate scans, loading, errors, success and disposal. Camera permission is declared; actual camera permissions, native plugin registration and iOS behavior are not yet verified. The scanner still requires Dart `<3.0.0` and needs a maintained Dart 3-compatible replacement. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 28 tests passed in the Flutter 2.10.5 mixed-mode environment after the scanner migration. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter build apk --debug --no-pub` after the embedding migration. | The v1 embedding check no longer blocks the build, but Gradle still fails on the missing release-signing store path. The scanner plugin uses newer Kotlin/AGP settings than the app; their compatibility has not been established. No APK or device test is available yet. |
| 2026-12-04 | Retried the debug build with a temporary, ignored `android/key.properties` pointing to a nonexistent placeholder keystore, then removed it. | Gradle passed the signing configuration but failed compiling `package_info_plus`: the project's Kotlin 1.3.50 is incompatible with newer Kotlin dependencies. Flutter also warned that plugins require compile SDK 33 instead of 30 and installed Android SDK Platform 33. No release signing settings were changed; toolchain modernization is still needed in 2.3. |
| 2026-12-04 | Upgraded the transitional Android toolchain to Gradle 7.5, AGP 7.2.2, Kotlin 1.6.21 and compile SDK 33; replaced JCenter in the project configuration. | `puro --no-update-check -e f210 flutter build apk --debug --no-pub` succeeded with JDK 11 and mixed/unsound null safety. AGP 7.3.1 rejected the transitional `package_info_plus` plugin's Kotlin 1.6.10 dependency. Modern Flutter, the target SDK and the remaining Gradle/plugin migration are still open. |
| 2026-12-04 | Inspected the debug APK with `aapt` and launched it on a temporary read-only API 36 emulator. | Application ID remains `com.danielscholte.guildwars2_companion`, version 1.6.1+46, minimum SDK 21, target SDK 30, and camera permission is declared. The activity was running, but a later inspection showed it was stuck on the splash screen; the cache-close fix below addresses this. The emulator was stopped afterward. |
| 2026-12-04 | Adjusted signing configuration to allow debug builds without release credentials. | `gradlew.bat :app:assembleRelease --console=plain` fails explicitly when signing properties are missing; `:app:preReleaseBuild` succeeds with complete dummy properties. The temporary file was removed. Actual release signing and the original signing identity remain unverified. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 28 tests passed after the Android toolchain changes. |
| 2026-12-04 | Investigated the splash screen on the API 36 emulator. | Cache initialization stalled while opening the next database before the previous close completed. Awaiting database closure in cache and notification services allowed startup to finish; a focused test fails with the original race and passes with the fix. |
| 2026-12-04 | Rebuilt and launched the debug APK on the API 36 emulator after removing temporary diagnostics. | The account screen appeared. In an earlier diagnostic build with the same fix, Android requested camera permission, the QR camera preview displayed, and settings showed version 1.6.1 / build 46. Actual QR recognition, notifications, release signing and an in-place upgrade remain unverified. The emulator was stopped. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`. | All 29 tests passed after the cache-close fix. |
| 2026-12-04 | Migrated the shared image widget to null safety and upgraded `cached_network_image` from 2.5.1 to transitional 3.2.0. | The transitive cache manager changed from 2.1.2 to 3.3.0; source inspection shows the same default cache key and database version, but real image downloads and old-cache reuse are not yet verified. Widget tests cover a missing URL, nullable fit, placeholder and error display. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`; `puro --no-update-check -e f210 flutter build apk --debug --no-pub`. | All 32 tests passed and the transitional Android debug APK built. It reached the account screen on a temporary API 36 emulator after emulator system-UI delays; no image download was exercised. The emulator was stopped. |
| 2026-12-04 | Added isolated cache-manager integration tests using a local HTTP server and a representative version-3 SQLite cache matching the previous manager's schema. | Image bytes downloaded and were reused after reopening; an old-format cache entry was read without a network request. These are desktop tests with an explicitly configured SQLite repository, not a rendered-widget test or an actual old Android installation. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`; `puro --no-update-check -e f210 dart analyze lib\core\widgets\cached_image.dart test\cached_image_test.dart test\cached_image_integration_test.dart`. | All 34 tests passed in mixed mode. Targeted analysis completed with two informational legacy-import findings in the widget. |
| 2026-12-04 | Upgraded `flutter_speed_dial` from 1.2.5 to transitional null-safe 6.2.0. | Account-menu widget tests pass before and after the upgrade, covering the four labels, manual key entry and QR navigation. Version 7.0.0 declares Dart 3 support but does not compile with Flutter 2.10.5 because its `Overlay.of` calls assume a non-null result; version 6.3.0 is retracted. Version 6.2.0 still requires Dart `<3.0.0`; appearance and native behavior have not been checked on a device. |
| 2026-12-04 | `puro --no-update-check -e f210 flutter test --no-pub --reporter expanded`; `puro --no-update-check -e f210 dart analyze test\token_menu_test.dart`; `puro --no-update-check -e f210 flutter build apk --debug --no-pub`. | All 36 tests passed in mixed mode; targeted analysis found no issues and the transitional Android debug APK built. |

## Open decisions and blockers

- Select exact supported toolchain versions and Android minimum/target SDKs after compatibility and current store-requirement checks.
- Determine availability of an Android device/emulator, representative test account, and an existing signed build/key for upgrade testing. Never record the key or API token here.
- Verify API coverage and intended UI for festival/fractal dailies, tomorrow's view and new encounter clears before promising those features.
- iOS verification requires access to a Mac with Xcode and CocoaPods.
- A real in-place update test requires an old installation and compatible signing identity. Access to the original release signing process is not established; do not share signing keys.
- An eventual upstream pull request is intended, but has not been requested or created. Ask before every push.

## Work log

| Date | Step | Outcome / follow-up |
| --- | --- | --- |
| 2026-12-03 | Assessment | Initial inventory and plan created; implementation has not started. |
| 2026-12-03 | Clone verification | Rechecked the clone and retained the plan; no phase branch created and no changes pushed. |
| 2026-12-03 | 1.1-1.3 | Started environment and dependency inventory; recorded proposed toolchain, package migration risks and outstanding verification in `android-baseline.md`. |
| 2026-12-03 | 2.2 | Created local `phase-2-android-build` branch and began dependency migration. Database migration replacement is implemented; the broader Dart/Flutter and Android migration remains open. |
| 2026-12-03 | 2.2 | Removed `timer_builder`; deferred `package_info` until the related Dio/Flutter upgrade. |
| 2026-12-03 | 2.2 | Upgraded Dio; `package_info` remains deferred until the Flutter and notification plugin migrations. |
| 2026-12-04 | 2.1 | Started incremental null-safety migration for six shared services/utilities. Added a preference compatibility test; remaining application files, tests and legacy plugins still need migration before raising the SDK constraint. |
| 2026-12-04 | 2.1 | Migrated database configurations; the wider null-safety and Android migrations remain open. |
| 2026-12-04 | 2.1-2.2 | Agreed to work on and commit related Dart and dependency changes together; the plan retains separate steps. |
| 2026-12-04 | 2.1-2.2 | Migrated the notification, preferences and URL plugin group to intermediate versions; modern Flutter compatibility and real-device behavior remain open. |
| 2026-12-04 | 2.1-2.2 | Migrated the scanner and package-info dependencies to intermediate versions and updated Android embedding registration. Native build, device validation and the Dart 3 scanner replacement remain open. |
| 2026-12-04 | 2.3 | Used a temporary local signing-path placeholder to investigate the debug build without changing release signing. Kotlin and compile-SDK compatibility remain to be addressed. |
| 2026-12-04 | 2.3 | Got a transitional Android debug build running on an API 36 emulator and guarded missing release signing properties. The modern Flutter/Gradle migration, target SDK, release signing and broader device validation remain open. |
| 2026-12-04 | 2.3-2.5 | Fixed a cache-close race that held startup on the splash screen; verified the account screen, camera preview and app version on a temporary API 36 emulator. The complete launch and upgrade checks remain open. |
| 2026-12-04 | 2.1-2.2 | Migrated the shared cached-image widget and its dependency to intermediate null-safe versions. Isolated download and representative old-cache reuse checks pass; modern Dart compatibility, rendered image loading and a real device upgrade remain open. |
| 2026-12-04 | 2.1-2.2 | Upgraded the account action-menu dependency to an intermediate null-safe release. A Dart 3-compatible version and device verification remain open. |
