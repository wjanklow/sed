# Dazz Cam iOS Clone PRD

## 1. Introduction / Overview
Build a feature-for-feature iOS clone of the Dazz Cam retro camera app. The product emulates 80s/90s film cameras with instant processing, curated camera packs, and optional Dazz Pro subscription that unlocks the entire catalog of cameras, films, accessories, and video capture profiles.

## 2. Goals
- Recreate the full Dazz Cam capture, editing, and sharing flow with indistinguishable UX/visuals.
- Offer at least six iconic camera models at launch (Classic 135, 120 Twin Lens, Instant 600, Half-Frame 72, CCD90 compact, VHS/8mm video pack) plus matching lens/film presets.
- Ship a stable v1 that meets App Store performance expectations (≤2s cold boot, ≤100ms shutter latency after focus lock).
- Provide a Dazz Pro subscription gate that mirrors the original app’s monetization behavior.

## 3. User Stories
- As a casual photographer, I can choose a camera preset and capture vintage-styled photos without manual editing.
- As a power user, I can fine-tune ISO, shutter speed, exposure compensation, and apply double exposures in-app.
- As a filmmaker, I can record short clips with 8mm, 16mm, and VHS looks, including frame gates, LUTs, and projector sound overlays.
- As a subscriber, I can unlock all camera packs, premium lenses, and advanced accessories (ND, prism, color flashes).
- As a social user, I can export media to Photos and share directly to Instagram/TikTok with preserved retro borders.

## 4. Functional Requirements
- **FR1**: Camera browser lists featured and owned camera packs with thumbnails, tags (photo, video, dual), and lock badges for Pro-only packs.
- **FR2**: Camera detail screen previews sample frames, describes lens/film characteristics, and allows download/unlock actions.
- **FR3**: Capture UI replicates physical controls (shutter, film advance animation, flash toggle, timer, ISO, shutter) with haptic feedback.
- **FR4**: Provide preset-based auto exposure with manual override (ISO 100–3200, shutter 1/30–1s) and exposure compensation ±2 EV.
- **FR5**: Support double exposure mode that layers two shots with additive/blend options.
- **FR6**: Offer instant flash, colored flash gels, and adjustable flash intensity per camera capability.
- **FR7**: Timer (3s/10s/custom) and stabilization indicator before capture.
- **FR8**: Accessory tray enabling ND filter, prism lens, fisheye lens, starburst, composition grids, and focus guides.
- **FR9**: Import existing photos (JPEG/HEIC/PNG) for retro processing on cameras that allow it.
- **FR10**: Video capture profiles (8mm, 16mm, VHS) up to 4K@30 with film burns, gate weave, audio hiss, and optional projector watermark.
- **FR11**: In-app gallery stores rolls (per camera) with the ability to reprocess negatives for alternate tones/temperatures.
- **FR12**: Editing tools apply film grain intensity, color temperature/tint, hue shift, vignette, light leaks, frame overlay, and reset.
- **FR13**: Share sheet exports to Photos, Files, Instagram, TikTok with optional #dazzcam watermark toggle.
- **FR14**: Subscription paywall with monthly ($4.99) and yearly ($24.99) options, 3-day trial, restore purchases, and feature gating enforcement.
- **FR15**: Settings page for account login with Apple, backup/restore purchases, analytics opt-in, support links, and language selection.
- **FR16**: Cloud config service flags new camera drops without app update; users get toast + download queue.

## 5. Non-Goals / Out of Scope
- Android or desktop builds.
- Cloud photo backup or cross-device sync beyond purchase restoration.
- Third-party camera hardware integration.
- Generative AI editing or modern filter packs outside vintage scope.

## 6. Design Considerations
- Mirror Dazz Cam color palette (charcoal background, neon accent) and skeuomorphic camera shells.
- Maintain haptic + sound design: film advance crank, shutter click, lens pop.
- Respect left-handed mode and accessibility (Dynamic Type for lists, VoiceOver labels on knobs).
- Provide tutorial overlays when a user opens a camera for the first time.

## 7. Technical Considerations
- **Stack**: SwiftUI for shell/navigation, AVFoundation + Metal filters for capture/post-processing, CoreImage/LUT pipelines for film looks.
- **Asset Pipeline**: LUTs and overlay textures stored in app bundle; incremental download for new packs using background URLSession.
- **Performance**: Prewarm camera session, reuse Metal buffers, clamp capture pipeline to <30ms per frame for live preview.
- **Storage**: Sandbox roll storage using CoreData + file-backed assets; automatic cleanup after export.
- **Analytics**: On-device logging for crashes, optional telemetry via App Center or Firebase (tied to user opt-in).
- **Localization**: Base English, structure strings for rapid expansion.
- **Safety**: Request camera/mic/photos permissions just-in-time with fallback screens.

## 8. Success Metrics
- ≥4.6 App Store rating within 3 months.
- ≥70% of DAU completing at least one capture per session.
- Trial-to-paid conversion ≥25%, monthly churn ≤5%.
- Crash-free sessions ≥99.5%.

## 9. Open Questions
1. Should we replicate Dazz Cam community features (featured hashtag feed) or stay local-only?
2. Do we need parental controls or content filters for younger audiences?
3. Are there licensed film stocks that require legal clearance?

## 10. Domain Concepts & Glossary
- **Camera Pack**: Bundle of UI shell, lens behavior, LUT, grain, and accessories.
- **Film LUT**: Lookup table mapping sensor colors to emulated film response.
- **Double Exposure**: Technique layering two exposures on a single frame.
- **Negative Reprocess**: Re-rendering capture from raw buffer to alternate temperature/exposure.
- **Accessories**: Optional overlays or shaders (ND, prism, starburst) that modify light path.
- **Roll**: Collection of captures associated with one camera session, stored with metadata.

## 11. Risks & Assumptions
- **Assumptions**: Users accept local-only storage; Apple subscriptions suffice; licensing of camera names not required if renamed subtly.
- **Risks**:
  - Metal/AVFoundation performance might lag on older devices (iPhone 8). Mitigation: degrade preview resolution.
  - App Store rejection if branding too similar. Mitigation: unique naming/skinning while keeping functionality identical.
  - LUT asset size inflation. Mitigation: stream packs and compress textures.
  - Subscription compliance (auto-renew disclosures) must match Apple policy; legal review required.

## 12. Rollout & Guardrails
- **Beta**: Internal TestFlight with capture stress tests, verify permissions, run golden-sample comparisons to reference app.
- **Review Workflow**: Every new camera pack passes QA visual regression; manual approval toggle before publishing via cloud config.
- **Human-in-the-loop**: Customer support reviews flagged crashes, subscription disputes, and user-reported bugs before hotfix.
- **Confidence/Verification**: Automated snapshots comparing processed frames against LUT baselines; capture session watchdog restarts camera if latency >150ms.
- **Safety Nets**: Crash recovery reopens last camera, warns if sensor overheated, includes privacy copy for camera/mic use.


