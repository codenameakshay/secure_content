## 3.1.2

- Fix a release-mode crash (`Null check operator used on a null value` in `Element.widget`) when focus moved to a node whose widget was already removed, for example after the app returned from the background under low memory. `SecureContentScope` now skips a focused node that is no longer mounted.
- Track a text field that already has focus when `SecureContentScope` mounts, so typing in it resets the idle lock timer.

## 3.1.1

- Stop forcing AndroidX Core 1.17.0 on host apps. The strict pin made Gradle fail when another plugin needed a newer Core, for example `Could not resolve androidx.core:core:1.19.1`. Core is now a plain minimum (1.17.0).
- Update AndroidX Biometric from 1.1.0 to 1.4.0-alpha07. Biometric 1.1 used Core's `FingerprintManagerCompat`, which Core 1.18 and later turned into a no-op, breaking API 23–27 fingerprint authentication and API 28 fingerprint availability checks with a newer Core. 1.4.0-alpha07 has its own fingerprint code and keeps minSdk 23. Host apps already need compile SDK 37 and AGP 9.2 or newer, which cover its compile SDK 36.1 and AGP 8.9.1 requirements.
- Cancel the fingerprint prompt when the app goes to the background on API 23–28. Biometric 1.4 no longer does this itself, so the sensor kept listening and a finger on it from another screen could complete the prompt. A configuration change does not cancel it. With `persistAcrossBackgrounding`, the prompt opens again when the app is resumed.
- On Android 15 and later, a locked-out biometric now opens the prompt, which reports the lockout, instead of returning unavailable before the prompt (Biometric 1.4 behavior). `authenticate` reports `temporaryLockout` or `permanentLockout` as before. `requestBiometricAuth` and `SecureContentScope` now get `biometricAuthFailed` instead of `biometricUnavailable` in that case.

## 3.1.0

- Add `SecureContent.authenticate({required String reason, bool biometricOnly = false})`. It returns a `SecureContentAuthResult` with a `SecureContentAuthStatus`: `success`, `failed`, `canceled`, `timeout`, `temporaryLockout`, `permanentLockout`, `notEnrolled`, `notAvailable`, or `error`. See [Authentication](README.md#authentication).
- Add biometric-only authentication. With `biometricOnly: true`, iOS uses `.deviceOwnerAuthenticationWithBiometrics` and hides the passcode fallback button. Android allows `BIOMETRIC_WEAK` without `DEVICE_CREDENTIAL` and shows a Cancel button. The default stays `false`, so existing calls do not change.
- Add `persistAcrossBackgrounding` to `authenticate`. When the system closes the prompt because the app lost the foreground, the prompt opens again when the app is resumed, as in `local_auth`.
- Add `SecureContent.getBiometricCapability()`. It reports whether a biometric is enrolled and which sensors the device has (`face`, `fingerprint`, `iris`, or `unknown`).
- `authenticate` and `requestBiometricAuth` share one prompt at a time. A call never joins a prompt with different options; it waits, then opens its own.
- Emit `idleLockActivated` and `idleLockReleased` once for each lock change. Resuming after the idle deadline, or reaching it while already locked, no longer repeats `idleLockActivated`. A scope that starts locked now emits `idleLockActivated`, and disabling a locked scope emits `idleLockReleased`.
- Keep the normal lock screen when an Android activity is recreated during a biometric prompt, instead of reporting that biometrics are unavailable. A draining cancellation returns `biometricAuthFailed` only if the current host and authenticators are usable. Unavailable hosts or authenticators still return `biometricUnavailable`.
- Ignore stale custom unlock callbacks after scope disposal, preventing phantom idle-lock releases and new biometric prompts.
- Cover the Android window with an opaque `appSwitcherColor` fill while it lacks focus outside multi-window mode, including in the Recents live preview. Emit `appSwitcherProtected` and `appSwitcherUnprotected` on Android. See [Android app switcher cover](README.md#android-app-switcher-cover).

## 3.0.0

- Rewrite native coordination around dedicated authentication, clipboard, capture, and window owners with typed internal events and main-actor isolation on iOS. See the [native audit](doc/native-rewrite-audit.md).
- Isolate biometric outcomes across engines, cancellation, and activity recreation. Reject Android prompts after fragment state is saved or when a legacy host theme is incompatible. Release detached clipboard observers without retaining the plugin.
- Use scene capture traits on iOS 17+, report app-switcher configuration transitions, and restore privacy covers removed from their windows.
- Correct the Swift language mode and enable complete concurrency checking. Preserve UIKit integration without adding SwiftUI.
- Update the native toolchains and Pigeon bindings. Require Flutter 3.44+ and Android compile SDK 37, with Android API 23 and iOS 13 deployment minimums unchanged. See [version compatibility](doc/native-toolchain.md).
- Keep scoped content covered until native protection is ready. Ignore stale capture queries and biometric results across background transitions.
- Require a fresh biometric result after resume or re-enable when a shared prompt was already in flight.
- Block protected keyboard input and accessibility content while locked, hard-blocked, or captured. Count additional input when tracking inactivity.
- Preserve biometric request ownership, deterministic source priority, unsupported-platform fallbacks, and safe parsing of malformed timestamps.
- Fix Android biometric prompt construction on API 23–29. Use `FlutterFragmentActivity` in the example for older Android authentication.
- Preserve host window flags and navigation colors, including multiple Flutter engines. Cancel obsolete native authentication during teardown.
- Preserve newer clipboard copies, retry Android cleanup after access returns, and use local-only system pasteboard expiration on iOS.
- Reconcile iOS covers across scenes, screens, configuration changes, and engine teardown. Keep privacy backgrounds opaque and add the example Face ID usage description.
- Keep a cancelled or failed biometric prompt from opening again when the app regains focus. A new prompt opens only after the app returns from the background.
- Clip the risk watermark to its `SecureContentScope` instead of painting over the rest of the screen.
- Add adversarial Dart tests, Android Robolectric tests, and native iOS policy and simulator tests. See the [audit record](doc/reliability-audit.md) for individual fixes and verification limits.

## 2.1.0

- Added an explicit biometric-unavailable state: the default lock screen now explains that biometrics can't be used and offers a "Try again" action. The screen stays locked until authentication succeeds.
- Removed the unused `SecureContentPolicy.clipboardClearAfter` field. It never had an effect. Pass `clearAfter` to `setSensitiveClipboard` instead.
- Fixed biometric handling: results now match the request that started them, the initial lock applies synchronously, the lifecycle state stays consistent, and `requireBiometricOnResume` and the integrity policy are honored.
- Fixed Android: modern emulator fingerprints are detected, AndroidX biometrics are tried on API 23–27, the navigation bar color is restored when protection turns off, activity state is tracked correctly, and event timestamps given as epoch values now parse correctly.
- Fixed iOS: the privacy overlay covers the windows of every scene, and `appSwitcherProtected` is emitted only after the overlay is installed.
- Fixed the sensitive clipboard: it is cleared only if its value hasn't changed since it was set.
- Fixed the default lock screen so it is fully opaque.
- Fixed state handling: a disabled scope skips integrity checks and hard block, `platformReady` is emitted after Dart subscribes, an `onEvent` exception no longer interrupts internal event handling, a disposed controller does nothing, service syncs run one at a time, and app-switcher color and image come only from sources that opted in.
- Updated the documentation for protection boundaries, recording audio, the Android app switcher, iOS screenshot detection limits, and Swift Package Manager.

## 2.0.0

- Breaking: redesigned the package around `SecureContentScope`, typed events, and controller-driven global protection, replacing the legacy `SecureWidget`/`RouteAwareState` API.
- Added biometric re-authentication, inactivity locking, integrity risk checks, sensitive clipboard controls, risk-state watermarks, and customizable lock and hard-block screens.
- Added native Android and iOS implementations, including Android 14+ screenshot callbacks and iOS app-switcher privacy overlays with optional branded imagery.
- Added Swift Package Manager support alongside CocoaPods and updated the supported toolchain baselines to Dart 3.9+, Flutter 3.41+, Android minSdk 23, and iOS 13.

## 2.0.0-beta.4

- Added `appSwitcherImageName` to `SecureContentScope` (and `ProtectionConfig`): center a host-app asset-catalog image, rendered as a white-tinted template, on the iOS app-switcher / privacy overlay so the multitasking snapshot and biometric-prompt moment show branding instead of a flat fill.

## 2.0.0-beta.3

- Added `lockScreenBuilder` and `hardBlockBuilder` to `SecureContentScope` for custom lock screen and hard-block UI.
- Migrated example Android project to built-in Kotlin (AGP 8.12 / Gradle 8.14 / Java 21).
- Bumped Pigeon from v26 to v27.
- Bumped compile/target compatibility to Java 17 for the plugin and Java 21 for the example.

## 2.0.0-beta.2

- Added Swift Package Manager (SPM) support for iOS alongside CocoaPods by converting the iOS plugin to pure Swift.
- Moved the generated Pigeon Swift API into the SwiftPM package layout (`ios/secure_content/Sources/secure_content`).
- Fixed iOS build issues and made `HostApi` methods internal to match the Pigeon-generated Swift types.
- Pinned the toolchain to Flutter 3.44.3 via FVM and added a `Makefile` for common dev tasks.
- Bumped the example Android toolchain to AGP 8.12 / Gradle 8.13 / Java 21.
- Reformatted generated Pigeon code with the Dart 3.12 formatter.

## 2.0.0-beta.1

- Breaking: redesigned API around `SecureContentScope`, typed events, and controller-driven global protection.
- Breaking: removed legacy `SecureWidget`/`RouteAwareState` API surface.
- Breaking: raised minimums to Flutter 3.41+, Dart 3.9+, Android minSdk 23, iOS 13.
- Replaced wrapper-style implementation with package-owned Android/iOS method/event channels.
- Updated Android/iOS build tooling and example app baselines for latest stable Flutter.
- Added Android and iOS biometric re-auth APIs and events.
- Added inactivity auto-lock support through `SecureContentPolicy` and scope-level lock overlays.
- Added integrity risk checks (root/jailbreak/debugger/emulator heuristics) with soft mode events and hard-block mode behavior.
- Added sensitive clipboard APIs with TTL-based auto-clear and clipboard lifecycle events.
- Added risk-state watermark support (shown during capture/lock/background/integrity risk states).
- Added Android 14+ screenshot callback support and explicit platform documentation.
- Updated Android plugin/tooling setup (AGP, Kotlin, build tools) and improved run/build compatibility.
- Refreshed README and example docs to match v2 API and current feature matrix.

## 1.0.1

- Updated to Flutter v3.29.2

## 1.0.0

- First stable release
- Updated to Flutter v3.22.1

## 0.1.0

- Working for both Android & iOS
- Removed callback methods for Android (no need)

## 0.0.11

- Initial release
- Supports Android & iOS
