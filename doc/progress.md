# Modernization progress

Last updated: 2026-12-03

Use the step IDs in [modernization-plan.md](modernization-plan.md). Mark a step complete only after its exit criteria and relevant verification are met. Record decisions, blockers and dates here as work progresses; do not include API keys, signing secrets or personal account data.

## Status

- [x] Inspect the project and create the initial plan and progress document.
- [ ] **Phase 1:** establish an Android baseline (1.1-1.4).
- [ ] **Phase 2:** make Android build and launch (2.1-2.5).
- [ ] **Phase 3:** repair existing functionality (3.1-3.7).
- [ ] **Phase 4:** add newer game content (4.1-4.5).
- [ ] **Phase 5:** iOS and release readiness (5.1-5.3).

The individual step checkboxes and phase exit criteria are in the plan; update both documents when a phase changes status.

## Decisions

| Date | Decision | Reason |
| --- | --- | --- |
| 2026-12-03 | Support Android and iOS, prioritizing Android; address iOS later. | User preference. |
| 2026-12-03 | Restore and repair existing functionality before adding new features. | User preference. |
| 2026-12-03 | Keep project documentation in the `doc` folder. | User preference. |
| 2026-12-03 | Use a separate named branch for each phase in the existing checkout, without worktrees. Push progress only when explicitly requested. | User preference. |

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

## Open decisions and blockers

- Select exact supported toolchain versions and Android minimum/target SDKs after compatibility and current store-requirement checks.
- Determine availability of an Android device/emulator, representative test account, and an existing signed build/key for upgrade testing. Never record the key or API token here.
- Verify API coverage and intended UI for festival/fractal dailies, tomorrow's view and new encounter clears before promising those features.
- iOS verification requires access to a Mac with Xcode and CocoaPods.
- GitHub pushes require an authenticated account with write access to the fork, plus explicit user instruction to upload.

## Work log

| Date | Step | Outcome / follow-up |
| --- | --- | --- |
| 2026-12-03 | Assessment | Initial inventory and plan created; implementation has not started. |
| 2026-12-03 | Clone verification | Rechecked the clone and retained the plan; no phase branch created and no changes pushed. |
