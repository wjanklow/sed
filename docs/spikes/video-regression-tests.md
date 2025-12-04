# Spike: Video Regression Testing for LUT + Audio Fidelity

## Goal
- Establish a repeatable regression test approach that confirms video outputs from each profile (8 mm, 16 mm, VHS) match expected LUT/color grading and maintain audio overlay integrity.

## Proposed Approach
1. **Golden Sample Clips**  
   - Capture short 3 s clips per profile (static target with color chart + audio cue).  
   - Store as `.mov` files inside `Tests/Fixtures/VideoProfiles/`.

2. **Automated Test Flow**  
   - Use `AVAssetReader` to sample every 10th frame, convert to bitmap, and compare against golden frame hashes (tolerance ±3% per channel).  
   - Extract audio track via `AVAssetReaderAudioMixOutput`, compute RMS, and compare against golden RMS ±1 dB to ensure overlay hasn't regressed.

3. **CI Integration**  
   - XCTest target `VideoProfilePipelineTests` loads the fixtures, runs the above comparisons, and fails when deltas exceed tolerance.  
   - Tests run only on macOS-labeled CI agents with hardware acceleration; add skip guard for simulators lacking Metal support.

4. **Manual Review Hooks**  
   - Provide a `VideoRegressionReview.play(profile:)` helper that QA can call to replay generated vs. golden clips side by side for visual confirmation.

## Risks & Mitigations
- **Large Fixture Size**: Keep clips under 5 MB with 720p resolution; compress audio to AAC 128 kbps.  
- **Color Space Differences**: Force both golden and test clips into `kCVPixelFormatType_32BGRA` before hashing.  
- **Audio Device Variability**: Use normalized RMS rather than absolute amplitude.

## Next Steps
1. Capture the golden clips once real rendering pipeline exists (post Task 3 completion).  
2. Implement the described XCTest harness under `ios/Tests/VideoProfilePipelineTests.swift`.  
3. Wire CI job to run video tests nightly, not on every commit, to keep build times reasonable.  
4. Document how to update fixtures when LUTs change (new version suffix in filenames).

