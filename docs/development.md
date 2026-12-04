# Development

Kyo is a SwiftUI app for iPhone, iPad, and Apple Watch. It requires Xcode 27 or later with the iOS and watchOS SDKs; deployment targets are iOS 27 and watchOS 27. It uses Swift 6. Its one package dependency is [Bedrock](https://github.com/xchrisbailey/bedrock), the design tokens the Bedrock theme is built from, pinned to a revision in `project.yml` (the resolved pin is in `Kyo.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`).

## Run

Open `Kyo.xcodeproj` in Xcode. Select the **Kyo** scheme and an iPhone or iPad simulator, or the **KyoWatch** scheme and an Apple Watch simulator. Install missing simulator runtimes through Xcode Settings → Components.

For physical devices, Kyo signs automatically with the development team set in `project.yml`. If you build with a different team, change `DEVELOPMENT_TEAM` and the `computer.srcery.kyo` bundle identifiers there, including `INFOPLIST_KEY_WKCompanionAppBundleIdentifier`, then regenerate the project.

## Structure

- `Kyo/`: iPhone and iPad app.
- `KyoWatch/`: companion Watch app. It can launch independently of the iPhone app.
- `KyoWidgets/` and `KyoWatchWidgets/`: quick-capture controls and Watch complications.
- `Shared/`: models, stores, and sync code compiled into both apps.
- `KyoTests/` and `KyoUITests/`: unit and UI tests.
- `project.yml`: XcodeGen project definition. The generated Xcode project is checked in so XcodeGen is only needed when changing project configuration.

`KyoTests` has no host app. It compiles all of `Shared/` (a new file there is picked up with no `project.yml` change; one that must stay out of the bundle needs an `excludes` entry) and the `Kyo/` files it tests, which are listed one at a time.

Run `xcodegen generate` after changing `project.yml`. Make lasting build-setting and target changes in that file, since regeneration replaces the Xcode project configuration.

## Build checks

`scripts/check` runs these as part of the pre-merge checks (see Tests below). To run one alone:

```sh
xcodebuild -project Kyo.xcodeproj -scheme Kyo -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Kyo.xcodeproj -scheme KyoWatch -destination 'generic/platform=watchOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

Don't add `-sdk`: it overrides the SDK of every target, so a package linked by both the iOS app and its embedded Watch app is built for only one of them.

## Tests

Run the pre-merge checks through `scripts/check`. It runs everything the change needs, one check at a time, and records the result against the commit; see the CI section for the rules and the record. The rest of this section is about running one suite.

Run tests through `scripts/test <scheme> [extra xcodebuild arguments]`, for example `scripts/test KyoTests`, `scripts/test KyoUITests -only-testing:KyoUITests/SectionCollapseUITests`, or `scripts/test KyoWatchUITests`. Each run gets its own simulator and derived data, so runs from separate worktrees can't interfere, and both are removed afterwards. The script picks an iPhone or Apple Watch simulator from the scheme's test targets, so `--platform` is only an override. Don't call `xcodebuild test` directly.

Normal runs retain their result bundles under `${TMPDIR:-/tmp}/kyo-test-logs/`, export attachments when available and print their paths before disposable simulator cleanup. An explicit `-resultBundlePath <path>` is honored as caller-owned evidence.

UI suites queue. `scripts/test KyoUITests` and `scripts/test KyoWatchUITests` (a narrow `-only-testing` run included) take a lock shared by every worktree on the machine before they create their simulator, so only one UI suite runs at a time; several at once each run far slower and can time out under the load. A run that has to wait prints one line naming the holder (worktree and scheme) and starts when the lock is free. The lock is released when the run ends, however it ends. A lock whose holder process is gone is stale, and the next run takes it over. `KyoTests` and the build checks don't take the lock. The lock is the symlink `kyo-ui-lock` in `${TMPDIR:-/tmp}`; its target names the holder.

After a UI run, xcodebuild can wait up to ten minutes on a `simctl diagnose` helper that collects simulator diagnostics before it prints its result line, and the run holds the lock the whole time (#210). `scripts/test` cuts that wait short once the top-level suite has reported its result:

- Failed: after 20 seconds it stops only its simulator diagnostics helper to allow result finalization. If xcodebuild still has not finalized after 120 seconds, it stops the builder, reports that the retained result bundle may be incomplete, and exits 65.
- Passed: 20 seconds after the `passed` line it stops only the `simctl diagnose` helper (a child of this run's xcodebuild, never another run's) and says so on stderr. xcodebuild then finishes by itself, so its `** TEST SUCCEEDED **` line and exit status are the real ones. There is no further limit and the script never reports a pass of its own: a top-level `passed` line doesn't prove the run is over (a second test bundle, Swift Testing tests, or retry arguments can still have tests to run), so a pass only ever comes from xcodebuild.

Never pass `CODE_SIGNING_ALLOWED=NO` to a test run. An unsigned build gives the `KyoWatchWidgets` extension a linker signature whose identifier is `KyoWatchWidgets` instead of its bundle identifier. The Shortcuts daemon then rejects the extension, WidgetKit asserts in `WatchRecordMemoControl`, and the extension is killed when the Watch app first launches on a fresh simulator (#150). `scripts/test` builds signed for the simulator, which needs no account. The build checks above can stay unsigned because they never launch the app.

## Screenshots

`scripts/screenshot` captures named screens as PNGs in one command, for a PR or a design review:

```sh
scripts/screenshot --screen today --theme bedrock --palette dark --text-size accessibility-xxxl --out shots
scripts/screenshot --screen all --theme all --palette all --out shots          # the full matrix
scripts/screenshot --screen memo-detail,recorder-paused --text-size l,accessibility-xxxl --out shots
scripts/screenshot --device watch --screen all --theme techo --out shots
```

- Screens (phone): `today`, `month`, `settings` (theme picker), `memos`, `memo-detail` (the seeded voice memo, player visible), `memo-task`, `recorder`, `recorder-paused`, `habit-form`, `memo-compose` (the Written memo compose sheet), `memo-compose-photos` and `recorder-photos` (each with a library photo attached through the system picker). Watch: `watch-today`, `watch-recorder`, `watch-recorder-paused`.
- Themes are `bedrock`, `kyo`, `neko`, `techo`; palettes `light`, `dark`; text sizes `xs` … `xxxl` and `accessibility-m` … `accessibility-xxxl` (default `l`). Lists are comma-separated, `all` means every value, and each combination is captured. Files are named `<screen>-<theme>-<palette>-<textsize>.png`.
- It runs `ScreenshotUITests` (or `WatchScreenshotUITests`) through `scripts/test`, so it gets its own simulator and waits for the UI suite lock, then copies the attachments out of the result bundle, which is kept in `${TMPDIR:-/tmp}/kyo-test-logs/`. A screen it couldn't reach fails the run and is listed; the bundle holds a screenshot of where it stopped. `--dry-run` prints the plan without running anything.
- Each shot is a fresh in-memory launch seeded with the `today` fixture (`KYO_SEED_FIXTURE`, Debug builds only): tasks with one done, two habits, the fake calendar's events, a written memo, a voice memo with playable audio, a photo memo, and a few past days for the Month and memo history. The theme and palette preference are picked in Settings once per pair, the way a person picks them, so the palette follows the preference rather than the simulator's appearance. Text size is the standard content-size launch argument.
- The recorder runs on a stand-in (`KYO_FAKE_RECORDER`, Debug builds only): a test simulator can't be granted the microphone without a system prompt, and a recording pauses only when a call or Siri takes the audio, which a UI test can't cause.
- The memo screens are sheets over Today, and their launches start with Schedule, Tasks and Habits collapsed (a `kyo.collapsedSections` launch argument): at the largest text sizes Today's task rows fill the screen and swipes don't reach Memos.
- The Watch has no theme picker, so its theme id is passed as a launch argument over a throwaway theme suite, and it always shows the dark palette.
- Without a plan in the runner environment both classes skip, so the normal UI suites launch nothing for them. To add a screen, add its name to the test class's `screens` and to `scripts/screenshot`, and drive it from the UI.
- Not covered: iPad layouts, the status bar's clock (it shows the simulator's real time), and fixtures other than `today`.
## CI

**The test workflows are paused.** `CI`, `UI Tests` and `Watch UI Tests` are disabled in GitHub Actions (`gh workflow disable`), so they do not run expensive Xcode checks on pull requests or pushes. The active **Tooling guards** workflow runs the UI test query, accessibility identifier and design lints and executable tooling fixtures on Linux and macOS on every push and pull request, including drafts. TestFlight starts only from a version tag (see TestFlight below). Their files stay in `.github/workflows/` as described below; turn them back on with `gh workflow enable "CI"`, `gh workflow enable "UI Tests"` and `gh workflow enable "Watch UI Tests"`. While they're paused, every PR is checked locally before it merges, with `scripts/check`:

```sh
scripts/check                  # the checks the changed paths call for
scripts/check --base <ref>     # changed paths measured from <ref> instead of the merge-base with origin/main
scripts/check --all            # every check, whatever changed
scripts/check --quick          # builds and KyoTests only; the UI suites are recorded as skipped
scripts/check --show [<commit>]
scripts/check --status [<commit>] # read-only JSON progress
scripts/check --watch [<commit>]  # meaningful changes for up to 60 seconds
```

It refuses to run with uncommitted changes, because it records the result for `HEAD`. It works out the changed paths between the base and `HEAD`, runs the checks below that those paths call for one at a time (the UI suites queue behind the lock described under Tests), and keeps going after a failure so the record is complete. It exits non-zero if any check failed or was skipped.

The record is a plain-text file named by the full commit SHA in `${TMPDIR:-/tmp}/kyo-check/`, so any worktree or agent can read it. It holds the commit, base and branch, when it ran, each check that ran with the reason, its final `** BUILD SUCCEEDED **` or `** TEST SUCCEEDED **` (or FAILED) line, its test count and the path of its log, each check that did not run with the reason, and a last line that is exactly one of `RESULT: PASS`, `RESULT: FAIL` or `RESULT: PARTIAL`. PARTIAL means a run was `--quick`, or a check the paths called for was skipped. A rerun on the same commit replaces the record. `scripts/check --show [<commit>]` prints the record for a commit (default `HEAD`) without running anything and exits 0 for PASS, 1 for FAIL or PARTIAL, and 2 when there is no record. The pre-merge checks have passed when `scripts/check --show` on the PR's head commit prints `RESULT: PASS`.

Live progress names the pinned commit, owner process, phase, log, elapsed seconds and last useful test line; a waiting UI lock is `queued`. Atomic updates and a per-commit ownership lock prevent concurrent runs from overwriting each other. A dead or reused owner PID is `interrupted`, never completed PASS. `--watch` is a read-only foreground observer and exits after 60 seconds or completion; it does not detach a process. Use a tracked command session for the check itself.

The checks:

- production accessibility identifier lint, design lint and executable tooling fixtures, always;
- both build checks above;
- `scripts/test KyoTests`;
- `scripts/test KyoUITests` when the PR touches `Kyo/`, `KyoUITests/` or `Shared/` or `UITestSupport/`, and `scripts/test KyoWatchUITests` when it touches `KyoWatch/`, `KyoWatchWidgets/`, `KyoWatchUITests/`, `Shared/` or `UITestSupport/`;
- `xcodegen generate` with no resulting diff when the PR touches `project.yml`.
- `scripts/lint-ui-tests` when the PR touches `KyoUITests/` or `KyoWatchUITests/`. It needs no simulator, so `scripts/check` runs it first. See UI test query lint below.

`.github/workflows/ci.yml` runs on every pull request and every push to `main`, on the `xcode-27` GitHub-hosted runner. It:

- builds the **Kyo** and **KyoWatch** schemes with the commands above;
- runs the **KyoTests** scheme on the iPhone 17 simulator (`KyoUITests` runs separately, see below);
- regenerates `Kyo.xcodeproj` with XcodeGen and fails if it differs from the checked-in project.

`.github/workflows/ui-tests.yml` runs the **KyoUITests** scheme on the same simulator, only on pull requests that change files under `Kyo/` or `KyoUITests/`, or the workflow file, and only once the PR is ready: a draft skips the jobs, and marking the PR ready (`ready_for_review`) starts them. Run `scripts/test KyoUITests` locally while a PR is a draft. The suite is split across two runners, each with its own simulator, as the jobs **Test KyoUITests (1/2)** and **(2/2)**. Shard 1 names its classes with `-only-testing` (`SectionCollapseUITests`, `HabitsSheetUITests`, `ScheduleUITests`, `ScheduleEventDetailUITests`), balanced by measured time. Shard 2 runs everything else by skipping shard 1's classes with `-skip-testing`, so a new UI test class runs in shard 2 without any workflow change; to rebalance, move a class by editing shard 1's `-only-testing` line and shard 2's `-skip-testing` list together. `WatchSyncSmokeUITests` skips itself there. A failed or timed-out shard uploads its result bundle as an artifact named `KyoUITests-xcresult-<shard>`.

Each UI test shard builds first (`build-for-testing`) and tests second (`test-without-building`), and nothing boots the simulator in between: xcodebuild boots it for the test. Do not add a step that boots the simulator before the build or before xcodebuild starts. A freshly booted iOS simulator holds the runner's three cores at a load average of several hundred for the rest of the job, which made xcodebuild take two to four minutes to print its invocation and made the build more than twice as slow (#166). The Watch job does not need this: the watchOS simulator is light enough that its job takes under two minutes in all.

`.github/workflows/watch-ui-tests.yml` runs the **KyoWatchUITests** scheme as the **Test KyoWatchUITests** job, on a freshly booted watchOS 27 simulator (a new one is created if the runner has none). It runs only on ready pull requests (a draft skips it, like the UI tests above) that change `KyoWatch/`, `KyoWatchWidgets/`, `KyoWatchUITests/`, `Shared/`, `project.yml`, or the workflow file. It builds signed for the simulator, without `CODE_SIGNING_ALLOWED=NO`, and the first-launch smoke test is the regression test for #150: the job fails if the Watch app is built unsigned. A failed or timed-out run uploads its result bundle as an artifact.

UI test query lint: `scripts/lint-ui-tests` flags UI test element queries on a string literal that isn't kebab-case, the rule in `CODING_STANDARDS.md` under "Accessibility identifiers". It covers string-literal subscripts on the element query types (`buttons`, `staticTexts`, `textFields`, `navigationBars`, `otherElements`, `switches`, and the other XCUIElement query properties), on `descendants(matching:)` and `children(matching:)`, and `matching(identifier:)`; the script's header lists them all. It does not cover predicate queries. `"month-day-\(id)"` passes because its fixed part is kebab-case. A line whose subject is the text ends with `// label-query: <reason>`. The queries that existed when the lint was added are in `scripts/ui-test-queries.baseline`, keyed on file and query text with a count, so edits elsewhere in a file don't disturb it. The lint fails on a query the baseline doesn't allow and names each as `file:line`; when baselined queries are gone it says the baseline can shrink. `scripts/lint-ui-tests --update-baseline` rewrites it and prints what it added or removed; growing the baseline is a deliberate step that belongs in its own reviewed change.

Production identifier lint: `scripts/lint-accessibility-identifiers` walks standard Swift string literals and balanced `.accessibilityIdentifier(...)` calls under the five production directories. It checks literal kebab-case prefixes and rejects interpolation referring to `text`, `name`, `label`, `title`, `displayName`, `description` or `localizedDescription`. Dynamic/compound arguments and leading interpolation require explicit source review; arbitrary expression semantics, raw/multiline strings and indirect value provenance are not inferred. Stable IDs and enum raw values still need human review even when syntax passes. Comments and string contents are not modifier calls. Tests run the public tools against temporary fixture trees and fake external tools with `scripts/test-tooling`.

The reviewed baseline `scripts/accessibility-identifiers.baseline.json` retains nine existing occurrences by file, exact argument, reason and count. Month/Schedule forwarding and the Projects editor prefix require tracing callers; the task checkbox prefix is a literal ternary. The existing summary identifier uses display label text and is retained as legacy debt, not an example to copy. No new occurrence is permitted by those entries. Shrink the baseline after fixing a legacy use; growing it with `--update-baseline` requires review of each new entry.

Design lint: `scripts/lint-design` flags Bedrock's mechanical design bans in Swift under the five production directories, naming each as `file:line: <rule>: <what it breaks and the Bedrock rule>: <code>`. Comments and string contents are ignored. The rules:

- `font-size` (B6, Dynamic Type): `.font(.system(size: <number>…))`, `Font.system(size: <number>…)` and `UIFont.systemFont(ofSize: <number>)`. Text styles such as `.system(.title3, design: .rounded)` pass.
- `material` (B6, "Never fake it"): `.ultraThinMaterial`, `.thinMaterial`, `.regularMaterial`, `.thickMaterial`, `.ultraThickMaterial`, `Material.bar`, `.bar` as a background or fill style, and `.blur(`. The themes spec allows system materials, but B6 is stricter for anything standing in for glass, so a deliberate material needs a suppression.
- `raw-color` (B1 and the `## Project` themes exception): `Color(red:`/`(hue:`/`(white:`, `Color(.sRGB…)` and any `Color(.<name>)` or `Color(uiColor: .<name>)`, `UIColor(red:…)`, `Color(hex…)`, `#colorLiteral`, `Color.<system color>` (red through white, plus `accentColor`), any `UIColor.<member>`, and a leading-dot system color (`.red`, `.black.opacity(…)`) inside a style modifier's arguments (`foregroundStyle`, `foregroundColor`, `tint`, `fill`, `stroke`, `strokeBorder`, `background`, `backgroundStyle`, `border`, `shadow`, `listRowBackground`, `listRowSeparatorTint`, `accentColor`, `overlay`, `colorMultiply`, `containerBackground`). A bare `.gray` outside those modifiers isn't inferred, because other types (`ScheduleColor.gray`) have members with the same names. Allowed: `Color.clear`/`.clear`, and `.primary`/`.secondary` as the system's hierarchical styles, which `docs/specs/themes.md` permits; `Kyo/Theme*.swift`, `Shared/WatchPalette.swift` and `Shared/BedrockColor.swift`, where the theme palettes are defined, may name any color. Event colors come from the user's calendars, so `ScheduleColor.swiftUIColor` carries a suppression.
- `system-background` (B6, "System first"): `.toolbarBackground(` and `.presentationBackground(`.

A deliberate exception ends its line with `// design-lint: <rule> <reason>`, or puts that comment alone on the line above. The reason is required; a suppression with no reason, an unknown rule, or no matching violation fails the lint. The violations that existed when the lint was added are in `scripts/design-lint.baseline.json`, keyed on file, rule and source line with a count, so edits elsewhere in a file don't disturb it: the 25 literal font sizes (tracked in #293) and two system colors (`Shared/ContentView.swift`, the Watch record complication). The lint fails on anything the baseline doesn't allow and says when the baseline can shrink; `scripts/lint-design --update-baseline` rewrites it. Growing the baseline is a deliberate step that belongs in its own reviewed change.

A successful `scripts/test` also requires non-skipped execution evidence. The guard uses structured xcresult test nodes when available and supports XCTest case/aggregate output and Swift Testing aggregate output as a fallback. Focused Swift Testing selectors require structured target/suite/function provenance; ambiguous log-only evidence fails conservatively. a missing selection, zero tests or all-skipped tests fail even with `TEST SUCCEEDED`. Failure status from xcodebuild is retained. Bundle, suite and function selectors are matched against the same structured identity; unrelated passing tests cannot satisfy a skipped selection. Keep the log when a runner changes its output format so unsupported evidence can be diagnosed rather than accepted silently.

`UITestSupport/UIFailureDiagnostics.swift` is compiled into both UI bundles. At relevant paired failure points it retains candidate identifiers, element types, labels/values, frames and hittability plus the complete accessibility hierarchy and screenshot as keep-always XCTest attachments before the assertion aborts. Normal diagnostic smoke tests exercise the helper on live phone and Watch controls. Result bundles and exported attachments from the paired controller remain outside disposable derived data.

The XcodeGen version is pinned in the workflow (`XCODEGEN_VERSION`). If the project check fails, install that version, run `xcodegen generate`, and commit the result. A newer push to the same ref cancels the run in progress.

## Storage and sync

On iPhone and iPad, tasks, habits, and memos live in one SwiftData store. Its models follow CloudKit's rules, with sync switched off (`docs/adr/0004-swiftdata-cloudkit-ready-storage.md`). The Watch keeps its own caches in UserDefaults.

The paired iPhone and Watch stay in sync over WatchConnectivity. The phone is the single writer: it publishes task, habit, and memo snapshots after changes, and the Watch mirrors them. Task snapshots include Today's tasks and future incomplete tasks with their planned days. The Watch caches both and filters availability using its local Today, so previously synchronized tasks become available on their planned day without a live phone connection. Changes made on the Watch become commands sent back to the phone, and Watch voice recordings travel to the phone as files. The ADRs record the rules:

- `docs/adr/0001-phone-authoritative-task-snapshots.md`: snapshot reconciliation.
- `docs/adr/0002-watch-commands-and-phone-reconciliation.md`: how Watch-originated commands are applied and acknowledged.
- `docs/adr/0003-habit-sync.md`: the habit snapshot and its trimmed log.
- `docs/adr/0005-watch-memo-sync.md`: the memo snapshot and the recording outbox.
- `docs/adr/0008-task-planned-days-and-date-interpretation.md`: fixed calendar-day scheduling and on-device date intent.

Run `scripts/test --paired-projects-simulator` to observe Projects on an owned disposable iPhone/Watch simulator pair. The controller keeps the existing UI-suite lock for signed builds, installation, and eight serial public UI phases: phone opt-in and capture, Watch observation and collapse persistence, phone disable and Watch task fallback, phone re-enable and Watch project restoration, phone rename, Watch rename observation with complete/reopen/edit/delete command projection. Both apps use fresh real stores and the production WatchConnectivity transport. The controller reopens the normal phone app after each phone mutation phase and keeps it active during the Watch phase; delivery assertions have a 90-second wall-clock limit. Each phase must execute its named test with no skips. Logs, screenshots, and result bundles survive cleanup; only this run's pair, simulators, and derived data are removed.

The simulator can deliver the phone's application context, so the eight phases provide actual incoming catalog, preference and rename delivery plus public Watch control evidence. It cannot validate the queued Watch-to-phone command path: [Apple's `transferUserInfo(_:)` documentation](https://developer.apple.com/documentation/watchconnectivity/wcsession/transferuserinfo(_:)) states that Simulator does not support that method. Kyo uses it for task commands. `scripts/test --paired-projects` requests full round-trip coverage and refuses Simulator before any build or device creation, pointing to the physical checklist. The phone receipt assertion remains in the test source for physical validation; eight passing Simulator phases are not a successful round trip. Validate reverse delivery on a dedicated physical pair before claiming that acceptance check.

The controller forwards opt-in, shared token, and phase variables to XCTest using `TEST_RUNNER_KYO_PAIRED_PROJECTS`, `TEST_RUNNER_KYO_PAIRED_PROJECTS_TOKEN`, and `TEST_RUNNER_KYO_PAIRED_PROJECTS_PHASE`; Xcode strips the `TEST_RUNNER_` prefix in the runner. Setting an unprefixed shell variable alone does not enable runner state. Normal `scripts/test` invocations still use a single disposable simulator and skip the staged paired tests.

The Projects toggle alone also uses iCloud key-value storage between iPhone and iPad (ADR 0009).
To verify that platform integration, use two signed supported devices on one iCloud account:
change the toggle in either direction, foreground the other device, and record convergence,
offline persistence, and later reconnection. Controllable-cloud tests prove conflict behavior;
a paired simulator run proves Watch application-context delivery. Neither proves iCloud delivery.
Do not install on personal devices without authorization. SwiftData content sync stays disabled.

For manual physical validation, use a dedicated paired iPhone and Watch with the same signed committed build and fresh test data. Record the commit, device OS versions, task identities, screenshots, and observed delivery results. Provisioning or installing on a person's existing devices requires their authorization; this procedure does not authorize changing their data.

1. In phone Settings, enable Projects and open All projects. Create a project named Original plus a unique run token. Capture two tasks, Task and Delete with that token, into the project for Today. Confirm the project has 0 of 2 done and the everyday Tasks section has neither task.
2. On the Watch, wait for that exact project name and 0 of 2 count. Confirm both task texts and unfinished states. Collapse the group, relaunch the Watch app, confirm it remains collapsed, and expand it.
3. Rename the project to Renamed with the same token on the phone. Confirm the Watch receives the new name with the same task identities and 0 of 2 count.
4. On the Watch, complete Task (1 of 2), reopen it (0 of 2), edit it to Edited with the token using the native keyboard's Done submission, delete Delete (0 of 1), and complete Edited (1 of 1). Confirm editing retains its identity and reopening retains its project and planned day.
5. On the phone, confirm the same Edited task is completed under Renamed, Delete is absent, and both project and overall counts are 1 of 1. After the authoritative snapshot reaches the Watch, relaunch both apps and confirm this agreed state persists without resurrecting the deleted task.

Also repeat Watch editing/completion/deletion while the dedicated phone is disconnected. Relaunch the Watch before reconnecting to confirm the queued changes survive. Reconnect and open both apps; confirm the phone applies the queued changes and the Watch retains the acknowledged state on another relaunch. Capture the normal transport logs alongside the UI results to distinguish queued commands, actual phone receipt, and authoritative snapshot reconciliation. Repeated delivery must not duplicate tasks or resurrect a deletion. A local Watch projection or a logged queued transfer alone does not prove phone receipt or acknowledgment.

The older `WatchSyncSmokeUITests` remain opt-in through runner variable `TEST_RUNNER_KYO_WATCH_SYNC_SMOKE=1`. Their phone-side task assertions alone do not verify delivery to Watch; the habit check requires an external Watch interaction. The paired Projects controller provides observed incoming delivery and Watch UI coverage on Simulator; physical validation is still required for the queued command round trip.

## TestFlight

`.github/workflows/testflight.yml` archives the `Kyo` scheme (with the Watch app and widgets), signed for distribution with a stored certificate, and uploads it to TestFlight. Signing the archive carries the Projects preference sync entitlement into export. Before exporting, the workflow checks the archived app signature against the configured iCloud key-value store identifier and fails if it is missing or incorrect. It starts when a tag matching `v*` is pushed, and when started by hand from the Actions tab (`workflow_dispatch`). A push to `main` starts nothing. The build number is the workflow run number.

To cut a build, change `MARKETING_VERSION` in `project.yml`, run `xcodegen generate`, and merge both files to `main`. Then tag the merged commit `v<version>` and push the tag:

```sh
git tag v1.1 <merged commit>
git push origin v1.1
```

Each build for testers gets its own version (1.1, 1.0.1, and so on). The workflow never creates a tag.

Before archiving, a version check can fail the run, each with a message saying why:

- The tag is not `v` followed by exactly the version the archive is built with. The workflow doesn't run XcodeGen, so that version is the one in the committed `Kyo.xcodeproj/project.pbxproj` at the tagged commit. To fix it, delete the tag (`git push origin :refs/tags/v1.1`), then tag the right commit.
- The tagged commit is not an ancestor of `origin/main`.
- `project.yml` disagrees with the project file, or the project file's configurations disagree with each other. Run `xcodegen generate` and commit the project.

To ship another build under the current version, start the workflow by hand. A manual run always archives and uploads, with no tag involved, and runs only the last check above.

The workflow signs with one stored Apple Distribution certificate and four App Store provisioning profiles, so a run never asks Apple for a certificate. Automatic signing on a fresh runner created an Apple Development certificate every run and filled the team's limit (#296). Nothing signing-related is stored in the repository. The workflow imports the certificate into a temporary keychain, downloads the profiles with `scripts/asc-profiles`, archives with manual signing from `Config/TestFlightSigning.xcconfig`, and exports with the manual settings in `Config/ExportOptions.plist`. It deletes the keychain and the profiles at the end. Local builds keep automatic signing.

Add these repository secrets to turn it on:

- `ASC_KEY_ID`: the API key's ID.
- `ASC_ISSUER_ID`: the issuer ID shown above the keys list in App Store Connect.
- `ASC_KEY_P8`: the full contents of the downloaded `.p8` file.
- `DIST_CERT_P12`: the Apple Distribution certificate and its private key, exported from Keychain Access as a `.p12` and base64-encoded: `base64 -i kyo-dist.p12 | gh secret set DIST_CERT_P12`.
- `DIST_CERT_PASSWORD`: the password chosen when exporting the `.p12`.

Until all five exist, the upload job skips itself with a notice and the run stays green. The app record for `computer.srcery.kyo` must already exist in App Store Connect. If a run fails, the `xcodebuild-logs` artifact holds the archive and export logs.

The profiles live in the Developer portal, one App Store Connect distribution profile per bundle ID, each using the stored certificate. The names must match `Config/ExportOptions.plist` and `Config/TestFlightSigning.xcconfig`:

| Bundle ID | Profile |
| --- | --- |
| `computer.srcery.kyo` | `Kyo CI App` |
| `computer.srcery.kyo.widgets` | `Kyo CI Widgets` |
| `computer.srcery.kyo.watchkitapp` | `Kyo CI Watch` |
| `computer.srcery.kyo.watchkitapp.widgets` | `Kyo CI Watch Widgets` |

The `computer.srcery.kyo` App ID must have iCloud enabled before its profile is made, or the archived entitlement check fails. If a capability changes later, edit and save the profile in the portal to regenerate it. `scripts/asc-profiles` lists the team's profiles with their state, and `scripts/asc-certificates` lists the certificates. Both are read-only. They read `ASC_KEY_ID` and `ASC_ISSUER_ID` from the environment or `~/.config/kyo/asc.env`, and the key from `~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8` (or `ASC_KEY_PATH`). Certificates named "Created via API" are development certificates from runs before #296 and are safe to revoke.

### Renewing the certificate

The distribution certificate expires after a year (`scripts/asc-certificates` shows the date), and revoking it invalidates the four profiles. A run fails at **Install provisioning profiles** when a profile is not active, and at **Import the distribution certificate** when the `.p12` holds no valid identity. Before it expires:

1. In Xcode, open Settings, then Accounts, then Manage Certificates. Add an **Apple Distribution** certificate. Its private key stays in this Mac's login keychain.
2. In Keychain Access, under login and My Certificates, export the new certificate (the row with the key under it) as a `.p12` with a new password.
3. In the Developer portal, edit each of the four profiles, select the new certificate, and save.
4. Run `base64 -i kyo-dist.p12 | gh secret set DIST_CERT_P12` and `gh secret set DIST_CERT_PASSWORD`, then delete the `.p12`.
5. Start the workflow by hand to check it, then revoke the old certificate.
