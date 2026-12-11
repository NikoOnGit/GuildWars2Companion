# Android modernization baseline

Initial assessment: 2026-12-03. The current Android baseline below supersedes the historical transitional inventory that follows.

## Current Android baseline (2026-12-11)

- The selected local and CI toolchain is Flutter 3.50.1 / Dart 3.14.0, Android Studio JDK 21.0.10, Gradle 9.5.0, AGP 9.3.1 and Kotlin 2.4.20. The app uses compile SDK 37, target SDK 36 and minimum SDK 24. Local debug and multi-architecture profile builds passed; the GitHub-hosted debug build passed on revision `3b9625e`.
- `flutter doctor -v` reports Android licenses accepted and Android platform 37.0 installed. The Puro SDK differs from the Flutter/Dart executables on PATH; use the explicit Puro commands below. Multiple ADB binaries are present; no device settings were changed.
- The [Play target requirements](https://support.google.com/googleplay/android-developer/answer/11926878), checked 2026-12-11, require API 36 or newer for new phone app submissions and updates. Recheck before release.
- Application ID remains `com.danielscholte.guildwars2_companion`. The original release-signing identity and availability of a protected test-data backup are not confirmed. No signing material or account data was collected or backed up in this review.
- Previous authenticated emulator navigation used an existing account; the user confirmed it is not suitable for all remaining acceptance tests. Identify a suitable account before those checks. Use sanitized fixtures where possible and never record account keys.

### Direct dependencies

The versions below are the committed lockfile's resolved versions, not a recommendation to upgrade. `dart pub deps --style=compact` reports the full resolved graph. Replacement choices include the app-owned bottom navigation and timer widget, the local SQLite migration helper, `mobile_scanner`, and `package_info_plus`.

| Direct packages | Resolved version(s) | Root package license observed |
| --- | --- | --- |
| `cached_network_image`, `cupertino_icons`, `dio`, `flutter_bloc`, `flutter_speed_dial` | 4.1.1, 2.0.0, 5.11.1, 9.1.2, 8.0.0 | MIT |
| `font_awesome_flutter` | 11.0.0 | MIT package; its license additionally identifies CC BY 4.0 icons and SIL OFL 1.1 fonts |
| `flutter_local_notifications`, `intl`, `material_ui`, `meta`, `package_info_plus`, `path`, `shared_preferences`, `url_launcher` | 23.0.4, 0.20.3, 1.12.0, 1.19.0, 10.2.2, 1.9.1, 2.5.6, 6.3.3 | BSD 3-clause text |
| `mobile_scanner` | 7.5.0 | BSD 3-clause |
| `sqflite`, `timezone` | 2.4.6, 0.11.2 | BSD 2-clause text |
| `flutter_timezone` | 5.1.1 | Apache 2.0 |

This is a root-license inventory, not a legal review or transitive dependency/asset license audit. Android plugin declarations inspected locally include minimum SDK 24 for notifications, shared preferences and URL launcher; 23 for scanner; 21 for timezone; and 19 for package info and SQLite. Pub resolution and local builds validate the selected set together, not every platform or runtime behavior. The maintained package metadata checked on 2026-12-11 for scanner, notifications, SQLite, package info, Bloc and Dio showed releases during 2026; newer patch releases exist for some, but were not installed or evaluated here.

Reproducible checks from the repository root, using the project-local Puro cache:

```powershell
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter pub get --enforce-lockfile
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter analyze --no-pub --no-fatal-infos
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter test --no-pub --concurrency=2
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter build apk --debug --no-pub
```

These are also the commands selected for CI. The previous full local run passed 298 tests. The [GitHub-hosted run for `3b9625e`](https://github.com/NikoOnGit/GuildWars2Companion/actions/runs/48854180997) passed locked dependency resolution, analysis, tests and the Android debug build. CI uses a 3 GB Gradle heap and two workers for the build after the prior run exhausted the Java heap during Jetifier. Physical-device acceptance and old signed upgrades remain separate.

## Historical installed environment and migration record

| Component | Observed state |
| --- | --- |
| Flutter / Dart | Default Flutter 3.41.6 stable / Dart 3.11.4. Flutter 3.50.1 / Dart 3.14.0 is also installed in the separate Puro environment `guildwars2-3-50-1`; the default was not changed. |
| Java | `java -version` resolves to JDK 11; Flutter 2.10.5 selected it for the transitional build. The default Flutter environment previously selected Android Studio's JDK 21.0.10. Always inspect the JDK Flutter actually selects. |
| Android SDK | Android SDK 36.1.0; platforms 33, 35, 36 and 36.1 are installed, along with older platforms and build tools. The default Flutter environment previously reported all Android licenses accepted. |
| Devices | No physical Android device was connected. A temporary read-only `pixel_7_-_api_36` emulator reached the account screen after the cache fix and was stopped after testing. The configured API 34 emulator could not boot because its system image is missing. |
| Existing app | Android application ID is `com.danielscholte.guildwars2_companion`; minimum SDK 21, compile SDK 33 and target SDK 30. Release signing references `android/key.properties`; access to the original signing key is not established. |

`dart pub get --dry-run --offline` fails with Dart 3.11.4 because the project opts out of null safety. An existing isolated Flutter 2.10.5 / Dart 2.16.2 environment was also inspected. Its initial offline dry-run lacked cached dependencies; an online resolution in a separate scratch directory failed because the Git-hosted migration package used a bare cache repository that this environment's Git policy rejects. The locked dependency manifest exists on GitHub, so the error was not evidence that the file was absent. After replacing that dependency, project dependencies resolved under Flutter 2.10.5. An earlier Android debug build failed first on the v1 embedding check and, with that check bypassed, on a missing release-signing store path during Gradle evaluation.

After the embedding and plugin migration, a debug build using a temporary local placeholder signing path reached Kotlin compilation but failed because the project's Kotlin 1.3.50 was incompatible with newer plugin dependencies. Flutter also reported that plugins need compile SDK 33; Android SDK Platform 33 was installed during the attempt. The placeholder was removed.

The transitional build now uses Flutter 2.10.5, JDK 11, Gradle 7.5, AGP 7.2.2, Kotlin 1.6.21 and compile SDK 33. After fixing a cache database-close race, the debug APK reaches the account screen on an API 36 emulator. It still uses unsound null safety and target SDK 30; it is not the selected modern toolchain or release-ready configuration. The emulator displayed the camera preview after permission was granted and settings showed the expected app version, but QR recognition, notifications, actual release signing and in-place upgrades remain unverified. Missing release signing properties now cause an explicit release-build error, while debug builds need no signing file.

The current in-progress modern Android configuration uses Flutter 3.50.1, JDK 21, Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, compile SDK 37, target SDK 36 and minimum SDK 24. A debug APK built and reached the empty account screen on a temporary API 36 emulator. This is not a signed upgrade or an authenticated or notification-delivery test. The notification plugin requires compile SDK 37 and Java API desugaring. Flutter's compatibility settings for the Kotlin plugin and old AGP DSL emit deprecation warnings.

On this Windows machine, the project is on D: and the shared Puro cache is on C:. Kotlin incremental compilation fails across these drives. The user approved a separate, ignored project-local cache; use it for both dependency resolution and builds from the project root:

```powershell
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter pub get
puro --pub-cache-dir "$((Get-Location).Path)\.pub-cache" -e guildwars2-3-50-1 flutter build apk --debug --no-pub
```

Changing the active cache may require restarting a Kotlin compiler daemon holding old incremental caches. The shared cache and global Puro configuration were not changed.

The updated GitHub Actions workflow uses Flutter 3.50.1, Temurin JDK 21, Android SDK packages `platforms;android-37.0` and `build-tools;36.0.0`, and the committed dependency lockfile. It runs analysis with warnings fatal and informational notices non-fatal, the full test suite, and an Android debug build. The GitHub-hosted Linux run passed for `3b9625e` after the CI-only Gradle heap adjustment described above. An earlier absence of visible runs remains unexplained.

## Candidate toolchain

For phase 2, evaluate the separately installed Flutter stable release rather than upgrading the shared default automatically:

| Component | Candidate | Basis and open work |
| --- | --- | --- |
| Flutter / Dart | Flutter 3.50.1 / Dart 3.14.0 | Current Windows stable metadata on the assessment date. Pin the verified version in development and CI after testing. |
| Android build | AGP 9.3.1, Gradle 9.5.0, Kotlin plugin 2.4.20 if used | Flutter 3.50 documents these as template defaults; built-in Kotlin is another option. Validate actual plugins and Gradle integration before committing to either approach. |
| Java | Android Studio JDK 21 | Already selected by Flutter; Gradle's compatibility table supports running Gradle on Java 21 starting with 8.5. Verify the complete build and CI combination. |
| SDK | Compile/target at least Android API 36; candidate minimum API 24 | Google Play requires target API 36 for new phone app submissions and updates as of 2026-08-31. Flutter 3.50 supports API 24 and newer, unlike the existing API 21 minimum. The user accepts raising the minimum, including up to Android 11/API 30 if needed. Prefer the lowest supported level compatible with the selected plugins and verify it during implementation. Recheck policy before release. |

These are candidates, not an assertion that the app or its plugins already build together. AGP 9 introduces built-in Kotlin and new DSL behavior; follow the Flutter migration guidance and test each plugin.

## Dependency migration inventory

Versions below are pub.dev latest releases observed on 2026-12-03, not selected project versions. The current project versions are in `pubspec.yaml`; modern dependency resolution, iOS compatibility, platform minimums and licenses still need review.

| Dependency | Observation | Migration focus |
| --- | --- | --- |
| `bubble_bottom_bar` | Latest 2.0.0 requires Dart `<3.0.0`. | Removed the package and replaced it with a small app-owned widget that preserves the selected colored pill, animated label and existing permission-driven tabs. The tab model and replacement widget are null-safe; tests cover tab selection and all-permissions layout. |
| `qr_code_scanner` | Latest 1.0.1 requires Dart `<3.0.0`. The former 0.0.12 Android plugin used only v1 registration. | Transitional 0.4.0 supports embedding v2 and supplies barcode objects; widget tests cover token handling, loading, deduplication and disposal. On an API 36 emulator, permission was granted and the camera preview displayed; scanning a QR code and iOS remain unverified. It still requires Dart `<3.0.0`; evaluate `mobile_scanner` or another maintained Dart 3-compatible replacement. |
| `package_info` | Latest 2.0.2 requires Dart `<3.0.0`. | Replaced with transitional `package_info_plus` 1.4.2 and migrated the Android manifest to embedding v2. Settings displayed version 1.6.1 and build 46 on an Android emulator; iOS remains unverified. |
| `timer_builder` | Latest 2.0.0 requires Dart `<3.0.0`. | Replaced the three one-second builders with a local widget aligned to wall-clock seconds and cancelling its timer on disposal. A widget test exercises updates and disposal; Android runtime verification remains. |
| `sqflite_migration` | Former Git dependency declares Dart `<3.0.0` and `sqflite ^1.0.0`; its repository was last pushed in 2021. The pub.dev release also declares Dart `<3.0.0`. | Replaced with a local `sqflite` migration helper. Unit tests cover script order and versions; SQLite integration tests cover existing token and notification rows, a cache upgrade and fresh creation. Verify notification delivery and real-device upgrade behavior later. |
| `sqflite` | Latest 2.4.6 requires Dart `^3.12.0` and Flutter `>=3.44.0`. | Upgrade together with the database migration strategy; retain database filenames, schemas and user data. |
| `flutter_local_notifications` | Latest 23.0.4 requires Dart `^3.12.0` and Flutter `>=3.44.0`. | Transitional 5.0.0+4 resolves under Flutter 2.10.5 but still requires Dart `<3.0.0`. Existing single/daily scheduling uses deprecated APIs with known time-zone limitations. Fake Android-channel tests verify calls and SQLite persistence, not native delivery or old pending alarms; migrate to current APIs and verify notification permissions, reboot, time zones and real-device upgrades. |
| `flutter_speed_dial` | Latest 8.0.0 requires Dart `>=3.13.0` and Flutter `>=3.47.0`. | Upgraded from 1.2.5 to transitional, null-safe 6.2.0 (MIT license). Widget tests cover the account menu labels, manual key entry and QR navigation. Version 6.2.0 requires Dart `<3.0.0`; version 7.0.0 declares Dart 3 support but fails to compile with Flutter 2.10.5, and 6.3.0 is retracted. Upgrade again with modern Flutter and verify appearance and native behavior on a device. |
| `cached_network_image` | Latest 4.1.1 requires Dart `^3.12.0` and Flutter `>=3.44.0`. | Upgraded from 2.5.1 to transitional 3.2.0; the shared widget is null-safe and its missing-image, default-fit, placeholder and error behavior is covered. Its cache manager changed from 2.1.2 to 3.3.0. Isolated tests download an image over local HTTP, reuse it after reopening the cache, and read a representative old SQLite cache. These do not verify widget rendering or an actual old installation on a device. Upgrade again for Dart 3. |
| `dio` | Latest observed 5.11.1. | Upgraded from 3 to 5; Flutter 2.10.5 resolves 5.4.3+1. Tests cover request headers, status handling and token retrieval errors. Verify with the selected modern SDK and actual Android networking. |
| `flutter_bloc` | Latest observed 9.1.2. | Migrate Bloc APIs; cover account permissions, error states and asynchronous loading. |
| `shared_preferences`, `url_launcher` | Latest observed 2.5.6 and 6.3.3 respectively. | Transitional versions 2.0.17 and 6.1.8 resolve under Flutter 2.10.5. Preference and URL tests preserve key usage and Android/iOS launch choices; validate real-device persistence and update both again for Dart 3. |
| `cupertino_icons`, `font_awesome_flutter`, `intl`, `meta`, `path` | Latest observed 2.0.0, 11.0.0, 0.20.3, 1.19.0 and 1.9.1 respectively. | Resolve versions compatible with Flutter's SDK-pinned packages and migrate renamed icons/APIs as needed. |
| `mockito` | Latest observed 5.8.1. | Migrate existing mocks and tests to null safety; avoid weakening permission and timer tests. |

No replacement or dependency version is approved solely because it appears above. Review licenses and maintenance, resolve package constraints as a set, and test Android first and iOS later.

## Upgrade and verification constraints

- The user intends to propose the work upstream and preserve the original application's update path. Keep the existing application ID and existing local data unless explicitly agreed otherwise.
- Android only installs an APK as an update when signing identity and version requirements are satisfied. A debug-signed build cannot replace the original release merely by using the same application ID. The original maintainer's release signing or Play signing process must be used for a real upgrade test; do not request or record private keys.
- The legacy migration helper, formerly locked at Git revision `3847ec5cfb5857252db99e3d5dc875f17e3da667`, opened each database at `migrationScripts.length + 1`; creation ran initialization followed by all migration scripts, while an upgrade ran scripts starting at index `oldVersion - 1`. The local replacement preserves these semantics. Existing token and notification databases have separate initialization scripts; SQLite caches also use migration configuration. Preserve shared preferences and favorite achievements as well.
- Validate with sanitized fixtures and, where available, a properly signed old installation. Never record real API keys, database contents, signing credentials or personal account data in the repository.
- Suggested sequence after selecting the toolchain: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --debug`, then launch on an Android emulator or device. These commands are future verification goals, not completed results.
- The user reviewed the Android SDK licenses; `flutter doctor -v` reports all Android licenses accepted.

## References

- [Flutter 3.50 Android build-tool minimums](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions)
- [Flutter supported platforms](https://docs.flutter.dev/reference/supported-platforms)
- [Flutter Gradle plugin migration](https://docs.flutter.dev/release/breaking-changes/flutter-gradle-plugin-apply)
- [Gradle and Java compatibility](https://docs.gradle.org/current/userguide/compatibility.html)
- [Google Play target API requirements](https://support.google.com/googleplay/android-developer/answer/11926878)
- [Flutter Android setup and licenses](https://docs.flutter.dev/platform-integration/android/setup)
- [Flutter releases for Windows](https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json)
- [Existing database migration helper](https://github.com/DanielScholte/sqflite_migration/tree/master/lib/src)
- Package metadata: `https://pub.dev/api/packages/<package-name>`
