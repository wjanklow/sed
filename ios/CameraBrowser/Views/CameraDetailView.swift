import SwiftUI

struct CameraDetailView: View {
    let pack: CameraPack
    let downloadState: CameraPackDownloadState
    let onPrimaryAction: () -> Void
    let onAccessorySelected: (AccessorySpec) -> Void

    private var accessories: [AccessorySpec] { pack.accessorySpecs }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                sampleFrameCarousel
                specHighlights
                accessoryList
                unlockCallToAction
            }
            .padding()
        }
        .navigationTitle(pack.displayName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(pack.mediaTypeLabel, systemImage: pack.mediaTypeIcon)
                    .font(.subheadline).bold()
                    .padding(8)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(Capsule())
                Spacer()
                Text(pack.subscriptionTierLabel)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Text(pack.shortDescription)
                .font(.body)
                .foregroundColor(.primary)
        }
    }

    private var sampleFrameCarousel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sample Frames")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(0..<3) { index in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 220, height: 140)
                            .overlay(
                                Text("Frame \(index + 1)")
                                    .font(.title2).bold()
                                    .foregroundColor(.secondary)
                            )
                    }
                }
            }
        }
    }

    private var specHighlights: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Film & Lens Notes")
                .font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                Text("Film LUT: \(pack.filmLUT.name) v\(pack.filmLUT.version)")
                Text("Grain: \(pack.grainPreset.rawValue.capitalized)")
                Text("Lens: \(pack.lensProfile.kind.rawValue) • \(Int(pack.lensProfile.focalLength))mm f/\(pack.lensProfile.aperture)")
                Text("Recommended ISO \(pack.lensProfile.defaultISO) • 1/\(Int(max(pack.lensProfile.defaultShutterSpeed, 0.001) * 1000 / 1000))s")
                if pack.supportsDoubleExposure {
                    Text("Supports double exposure stacking").foregroundColor(.secondary)
                }
                if pack.supportsImport {
                    Text("Can import existing photos for reprocessing").foregroundColor(.secondary)
                }
            }
            .font(.subheadline)
        }
    }

    private var accessoryList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Included Accessories")
                .font(.headline)
            if accessories.isEmpty {
                Text("No accessories included with this pack.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                ForEach(accessories) { accessory in
                    Button {
                        onAccessorySelected(accessory)
                    } label: {
                        HStack {
                            Text(accessory.type.displayName)
                            Spacer()
                            if accessory.requiresSubscription {
                                Label("Pro", systemImage: "lock.fill")
                                    .font(.caption)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(UIColor.secondarySystemBackground))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var unlockCallToAction: some View {
        VStack(alignment: .leading, spacing: 12) {
            if pack.subscriptionTier == .dazzPro {
                Text("Requires Dazz Pro")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Button(action: onPrimaryAction) {
                HStack {
                    Spacer()
                    Text(downloadState.statusLabel)
                        .font(.headline)
                    Spacer()
                }
                .padding()
                .background(primaryButtonBackground)
                .foregroundColor(.white)
                .cornerRadius(16)
            }
            .disabled(!downloadState.isActionable && downloadState != .installed)
        }
    }

    private var primaryButtonBackground: Color {
        switch downloadState {
        case .installed:
            return Color.green
        case .downloading:
            return Color.blue
        case .queued:
            return Color.orange
        case .failed:
            return Color.red
        case .notInstalled:
            return Color.accentColor
        }
    }
}

private extension CameraPack {
    var mediaTypeLabel: String {
        switch mediaType {
        case .photo: return "Photo"
        case .video: return "Video"
        case .dual: return "Photo + Video"
        }
    }

    var mediaTypeIcon: String {
        switch mediaType {
        case .photo: return "camera"
        case .video: return "video"
        case .dual: return "camera.metering.partial"
        }
    }

    var subscriptionTierLabel: String {
        switch subscriptionTier {
        case .free: return "Included"
        case .dazzPro: return "Dazz Pro"
        }
    }
}

private extension AccessorySpec.AccessoryType {
    var displayName: String {
        switch self {
        case .ndFilter: return "ND Filter"
        case .prismLens: return "Prism Lens"
        case .fisheyeLens: return "Fisheye Lens"
        case .starburstLens: return "Starburst"
        case .compositionGrid: return "Composition Grid"
        case .focusGuide: return "Focus Guide"
        case .flashGel: return "Flash Gel"
        }
    }
}

#Preview {
    NavigationStack {
        CameraDetailView(
            pack: CameraPack.previewData[0],
            downloadState: .notInstalled,
            onPrimaryAction: {},
            onAccessorySelected: { _ in }
        )
    }
}

