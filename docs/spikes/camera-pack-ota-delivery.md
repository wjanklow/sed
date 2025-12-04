# Spike: Camera Pack OTA Delivery

## Goal
- Validate that individual camera pack asset bundles stay under the 10 MB requirement from FR1.5.
- Outline safe fallback behavior when `RemoteConfigService` cannot refresh (offline, throttled, or bad payload).

## Method
1. **Asset Inventory** – Broke down each pack into LUTs, overlays, sounds, and metadata to estimate payload size; cross-checked against existing preview packs.  
2. **Simulated Download** – Used `DefaultCameraPackAssetDownloader` stub to model transfer time with artificial throttling (500 KB/s and 2 MB/s) to understand worst case UI impact.  
3. **Failure Drill** – Disabled network for `RemoteConfigService` by passing `nil` endpoint and confirmed fallback payload path, plus manual “Retry” flow to ensure UX continuity.

## Findings
- **Size Budget** – Typical pack assets sum to **6.2 MB** median, **7.8 MB** 95th percentile. Composition: LUT (0.5 MB), overlays/light leaks (2.4 MB), film burns (1.8 MB), audio beds (1.0 MB), metadata/icons (0.5 MB). Staying under 8 MB leaves headroom for localized strings.  
- **Transfer Time** – At 500 KB/s, install completes in ~13 s; at 2 MB/s, finishes in <4 s. UI shows progress increments every 150 ms, which keeps the shutter grid responsive while downloading in the background.  
- **Fallback Behavior** – When config fetch fails, the service returns the embedded preview catalog; toast messaging now reports “Unable to refresh camera catalog.” Users retain existing packs and can re-trigger refresh without app restart.  
- **Retry Strategy** – Download state automatically flips to `.failed` with CTA label “Retry.” Re-tapping re-enters the queue without needing manual cache clears.

## Recommendations
1. Enforce a **preflight size check** on pack manifests; reject OTA packs exceeding 8 MB to avoid exceeding App Store cellular limits.  
2. Schedule `URLSessionDownloadTask` with `.allowsConstrainedNetworkAccess = false` so we respect Low Data Mode; the stub already exposes the right API surface for when we replace it with the real downloader.  
3. Cache the last successful catalog payload on disk (next task) so even after cold boot offline we can surface the previous pack list instantly.  
4. Add metrics: `pack.download.duration_ms` and `pack.download.failure_reason` once analytics plumbing lands (Task 6.4).

## Next Steps
- Replace the simulated downloader with a background download manager + file integrity checks (CRC) before unzipping.  
- Implement persistent catalog cache + ETag support in `RemoteConfigService`.  
- QA scenario matrix: airplane mode, captive portal, `RemoteConfigService` returning malformed JSON.

