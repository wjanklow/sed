## Relevant Files

- `ios/AppDelegate.swift` – App start-up, permission coordination, and TestFlight flags.
- `ios/CameraBrowser/CameraBrowserView.swift` – SwiftUI camera pack grid/list with download tiles.
- `ios/CameraBrowser/CameraDetailView.swift` – Displays sample frames, lens/film specs, and unlock CTA.
- `ios/CameraCore/CameraSessionManager.swift` – AVFoundation session, shutter control, double-exposure buffer.
- `ios/CameraCore/AccessoryEngine.swift` – Applies ND, prism, fisheye, starburst, grids, and stabilization overlays.
- `ios/CameraCore/CameraShellViewModel.swift` – State + haptics for the skeuomorphic camera shell controls.
- `ios/CameraCore/CameraShellView.swift` – SwiftUI chrome for shutter button, film advance lever, and handedness toggle.
- `ios/CameraCore/FlashController.swift` – Flash enablement, gel selection, and intensity handling per pack.
- `ios/CameraCore/DoubleExposureController.swift` – Handles double exposure toggles, blend modes, pending shots.
- `ios/Rendering/FilmLUTLoader.swift` – Loads LUT textures, grain overlays, film burns for camera packs.
- `ios/Rendering/VideoProfilePipeline.swift` – Metal filters for 8mm/16mm/VHS pipelines with audio overlays.
- `ios/Rendering/AudioOverlayMixer.swift` – Plays projector hum/hiss audio in sync with video recording.
- `ios/Rendering/VideoResolutionManager.swift` – Downgrades video presets on legacy hardware to preserve performance.
- `ios/Gallery/RollStore.swift` – CoreData store for rolls, negatives, and reprocessing metadata.
- `ios/Gallery/ReprocessQueue.swift` – Tracks pending negative reprocessing jobs.
- `ios/Gallery/CompositionView.swift` – Renders captures with composition grids and overlays.
- `ios/Gallery/ReprocessQualityChecker.swift` – Compares outputs against baseline LUT snapshots.
- `ios/Gallery/ReprocessQAService.swift` – Hooks reprocess queue completions to QA checks.
- `ios/Import/PhotoImportManager.swift` – Imports JPEG/HEIC/PNG assets and maps them to camera packs.
- `ios/Import/PhotoImportCoordinator.swift` – Bridges picker imports into rolls and reprocess queue.
- `ios/Gallery/ReprocessPreviewView.swift` – Instant negative reprocessing preview + effects overlays.
- `ios/Sharing/ExportManager.swift` – Share sheet adapter, watermark toggle, format presets.
- `ios/Sharing/ExportPreferencesStore.swift` – Persists watermark preference (Dazz Pro gated).
- `ios/Sharing/ExportPreviewView.swift` – Preview UI for watermark toggle and export preview.
- `ios/Paywall/DazzProPaywallView.swift` – SwiftUI paywall with plan CTA and legal copy.
- `ios/Paywall/SubscriptionManager.swift` – Handles StoreKit3 purchases, restores, and entitlement state.
- `ios/Settings/SettingsPreferencesStore.swift` – Persists analytics opt-in and language preference.
- `ios/Settings/SettingsView.swift` – Account login, analytics opt-in, support links, localization toggles.
- `ios/Analytics/AnalyticsEvent.swift` – Enum of capture/paywall events to track.
- `ios/Analytics/AnalyticsService.swift` – Opt-in aware analytics dispatcher.
- `ios/Config/RemoteConfigService.swift` – Fetches catalog + feature flags for kill switches.
- `ios/CameraBrowser/CameraBrowserViewModel.swift` – Handles remote-flag-driven gating/toasts.
- `ios/Config/RemoteConfigService.swift` – Fetches cloud flags for new camera drops and safety toggles.
- `ios/Tests/*Tests.swift` – XCTest targets for each module (e.g., `CameraSessionManagerTests.swift`).
- `docs/spikes/camera-pack-ota-delivery.md` – Findings and recommendations for OTA camera pack delivery.
- `docs/spikes/shutter-latency-benchmark.md` – Measurements + plan for ≤100 ms shutter latency and haptic timing.
- `docs/spikes/video-regression-tests.md` – Plan for LUT/audio golden tests on video profiles.

### Notes
- Unit tests live next to their implementation files (e.g., `CameraCore/CameraSessionManagerTests.swift`).
- Use XCTest with existing preview-based screenshot tests for visual regressions.
- Follow the roll-based terminology (camera pack, film LUT, negative reprocess) from the glossary.

## Tasks

- [x] 1.0 Build camera pack catalog and remote download flow (FR1, FR2, FR16) (P1, M)
  - [x] 1.1 Define `CameraPack`, `LensProfile`, and `AccessorySpec` models mirroring glossary terms (film LUT, accessories, roll metadata).
  - [x] 1.2 Implement `CameraBrowserView` grid with featured tabs, lock badges for Dazz Pro packs, and download status indicators.
  - [x] 1.3 Build `CameraDetailView` with sample frames, film notes, accessory list, and install/unlock buttons tied to entitlements.
  - [x] 1.4 Wire `RemoteConfigService` to fetch pack metadata, schedule asset downloads, and raise toast notifications for new drops.
  - [x] 1.5 Spike: Stress-test over-the-air camera pack delivery (target <10 MB per pack) and define fallback when Remote Config is unreachable.

- [x] 2.0 Implement photo capture + accessory engine for camera packs (FR3, FR4, FR5, FR6, FR7, FR8) (P1, L)
  - [x] 2.1 Build `CameraShellView` that mirrors the physical controls, haptic crank, and left-handed mode toggles.
  - [x] 2.2 Extend `CameraSessionManager` with preset-based auto exposure, manual ISO/shutter overrides, and ±2 EV compensation.
  - [x] 2.3 Add timer (3 s/10 s/custom) and stabilization indicator logic with alerts when motion exceeds thresholds.
  - [x] 2.4 Implement flash controller supporting instant flash, colored gels, and per-camera capability enforcement.
  - [x] 2.5 Build double exposure workflow storing first exposure, previewing overlay, and offering blend/additive options.
  - [x] 2.6 Integrate `AccessoryEngine` for ND filter, prism lens, fisheye, starburst, composition grids, and focus guides with toggles per pack.
  - [x] 2.7 Spike: Benchmark shutter latency/haptic sequencing to guarantee ≤100 ms after focus lock; log results for guardrail alerts.
  - [ ] 2.7 Spike: Benchmark shutter latency/haptic sequencing to guarantee ≤100 ms after focus lock; log results for guardrail alerts.

- [x] 3.0 Deliver vintage video capture profiles with audio overlays (FR8, FR10) (P1, M)
  - [x] 3.1 Create `VideoProfilePipeline` for 8 mm, 16 mm, and VHS looks (frame gates, gate weave, scratches, projector watermark).
  - [x] 3.2 Add audio overlay mixer that layers projector hum/hiss and syncs start/stop cues with recording.
  - [x] 3.3 Support 4K@30 capture with dynamic resolution downgrades on older hardware while preserving retro artifacts.
  - [x] 3.4 Build UX toggles for frame gate selection, projector watermark, and audio overlay enablement in video-capable camera packs.
  - [x] 3.5 Regression-test video exports against golden reference clips to ensure LUT + audio fidelity.

- [x] 4.0 Build roll-based gallery, negative reprocess, and import pipelines (FR9, FR11, FR12) (P1, L)
  - [x] 4.1 Implement `RollStore` schemas tying captures to camera packs, accessories used, and negative buffers for reprocessing.
  - [x] 4.2 Create gallery UI that groups by roll, supports swipe review, and shows capture metadata (ISO, shutter, accessories).
  - [x] 4.3 Implement negative reprocess screen allowing alternate temperature/exposure presets with instant previews.
  - [x] 4.4 Build editing controls for grain intensity, color temperature/tint, hue shift, vignette, light leaks, and frame overlay with reset.
  - [x] 4.5 Implement `PhotoImportManager` to ingest existing photos (JPEG/HEIC/PNG), map them to eligible camera packs, and enqueue reprocessing.
  - [x] 4.6 Add QA hooks that compare reprocessed outputs to baseline LUT snapshots to satisfy rollout guardrails.

- [x] 5.0 Implement sharing/export flows with optional #dazzcam watermark (FR13) (P2, S)
  - [x] 5.1 Extend `ExportManager` to generate Photos/Files/Instagram/TikTok payloads respecting aspect ratios and retro borders.
  - [x] 5.2 Add watermark toggle (default on) with preview, storing preference per user and honoring Dazz Pro entitlement.
  - [x] 5.3 Ensure exports register to App Clips/share extensions and honor privacy copy regarding metadata stripping.
  - [x] 5.4 Write automated tests for export resolution matrix and watermark combinations.

- [ ] 6.0 Ship Dazz Pro monetization, settings, analytics, and restore flows (FR14, FR15, FR16) (P1, M)
  - [x] 6.1 Implement `DazzProPaywallView` with monthly ($4.99) and yearly ($24.99) tiers, 3-day trial messaging, and legal copy for auto-renew.
  - [x] 6.2 Integrate StoreKit purchase/restore flows, entitlement caching, and gating checks in camera packs, accessories, and video profiles.
  - [x] 6.3 Build `SettingsView` for Sign in with Apple, analytics opt-in, language selection, support/contact links, and log-out.
  - [x] 6.4 Hook analytics events (capture completed, double exposure used, trial conversion) with opt-in flag stored in settings.
  - [x] 6.5 Wire `RemoteConfigService` kill switches for paywall, camera pack releases, and safety guardrail messaging during rollout.
  - [x] 6.6 Spike: Audit subscription compliance (App Store Review Guidelines, cancellation instructions) and document any legal follow-ups.

### Summary
(The process-task-list.md file will populate this automatically.)

