import Foundation

/// Describes the look-and-feel of a camera pack, including the underlying film LUT.
public struct CameraPack: Identifiable, Codable, Hashable {
    public enum MediaType: String, Codable {
        case photo
        case video
        case dual
    }

    public enum SubscriptionTier: String, Codable {
        case free
        case dazzPro
    }

    public struct AssetBundleDescriptor: Codable, Hashable {
        /// Bundle identifier used for LUT textures, overlays, and audio beds.
        public var bundleId: String
        /// Size in bytes for telemetry and remote download limits.
        public var approximateSize: Int
        /// Remote URL used when a pack is streamed from the config service.
        public var remoteURL: URL?

        public init(bundleId: String, approximateSize: Int, remoteURL: URL? = nil) {
            self.bundleId = bundleId
            self.approximateSize = approximateSize
            self.remoteURL = remoteURL
        }
    }

    public struct RollMetadata: Codable, Hashable {
        /// Number of frames saved to a roll before auto-archive.
        public var framesPerRoll: Int
        /// Whether the pack simulates manual film advance between shots.
        public var requiresManualAdvance: Bool
        /// Label template used when displaying rolls in the gallery (e.g., "Classic 135 – Roll 03").
        public var labelTemplate: String

        public init(framesPerRoll: Int, requiresManualAdvance: Bool, labelTemplate: String) {
            self.framesPerRoll = framesPerRoll
            self.requiresManualAdvance = requiresManualAdvance
            self.labelTemplate = labelTemplate
        }
    }

    public struct FilmLUTDescriptor: Codable, Hashable {
        /// Human-readable LUT name surfaced in settings/debug screens.
        public var name: String
        /// Semantic version for cache invalidation.
        public var version: String
        /// Relative asset path or URL to the LUT cube file.
        public var resource: String

        public init(name: String, version: String, resource: String) {
            self.name = name
            self.version = version
            self.resource = resource
        }
    }

    public var id: UUID
    public var slug: String
    public var displayName: String
    public var shortDescription: String
    public var mediaType: MediaType
    public var filmLUT: FilmLUTDescriptor
    public var grainPreset: GrainPreset
    public var lensProfile: LensProfile
    public var accessorySpecs: [AccessorySpec]
    public var flashCapabilities: FlashCapabilities?
    public var videoProfiles: [VideoProfile]
    public var supportsDoubleExposure: Bool
    public var supportsImport: Bool
    public var rollMetadata: RollMetadata
    public var subscriptionTier: SubscriptionTier
    public var assetBundle: AssetBundleDescriptor
    public var iconAssetName: String

    public init(
        id: UUID = UUID(),
        slug: String,
        displayName: String,
        shortDescription: String,
        mediaType: MediaType,
        filmLUT: FilmLUTDescriptor,
        grainPreset: GrainPreset,
        lensProfile: LensProfile,
        accessorySpecs: [AccessorySpec],
        flashCapabilities: FlashCapabilities? = nil,
        videoProfiles: [VideoProfile] = [],
        supportsDoubleExposure: Bool,
        supportsImport: Bool,
        rollMetadata: RollMetadata,
        subscriptionTier: SubscriptionTier,
        assetBundle: AssetBundleDescriptor,
        iconAssetName: String
    ) {
        self.id = id
        self.slug = slug
        self.displayName = displayName
        self.shortDescription = shortDescription
        self.mediaType = mediaType
        self.filmLUT = filmLUT
        self.grainPreset = grainPreset
        self.lensProfile = lensProfile
        self.accessorySpecs = accessorySpecs
        self.flashCapabilities = flashCapabilities
        self.videoProfiles = videoProfiles
        self.supportsDoubleExposure = supportsDoubleExposure
        self.supportsImport = supportsImport
        self.rollMetadata = rollMetadata
        self.subscriptionTier = subscriptionTier
        self.assetBundle = assetBundle
        self.iconAssetName = iconAssetName
    }
}

public enum FlashGel: String, Codable, CaseIterable {
    case warmAmber
    case coolBlue
    case magenta
    case cyan
    case green

    public var displayName: String {
        switch self {
        case .warmAmber: return "Amber"
        case .coolBlue: return "Blue"
        case .magenta: return "Magenta"
        case .cyan: return "Cyan"
        case .green: return "Green"
        }
    }
}

public struct FlashCapabilities: Codable, Hashable {
    public var supportsFlash: Bool
    public var availableGels: [FlashGel]
    public var minIntensity: Double
    public var maxIntensity: Double
    public var defaultIntensity: Double

    public init(
        supportsFlash: Bool,
        availableGels: [FlashGel],
        minIntensity: Double,
        maxIntensity: Double,
        defaultIntensity: Double
    ) {
        self.supportsFlash = supportsFlash
        self.availableGels = availableGels
        self.minIntensity = minIntensity
        self.maxIntensity = maxIntensity
        self.defaultIntensity = defaultIntensity
    }
}

/// Canonical lens description shared between photo and video capture.
public struct LensProfile: Codable, Hashable {
    public enum LensKind: String, Codable {
        case classic135
        case twinLens120
        case instant600
        case halfFrame72
        case compactCCD90
        case vhsCamcorder
        case custom
    }

    public enum FocusBehavior: String, Codable {
        case fixed
        case zone
        case auto
        case manual
    }

    public struct DistortionSettings: Codable, Hashable {
        public var vignetteIntensity: Double
        public var chromaticAberration: Double
        public var barrelDistortion: Double

        public init(
            vignetteIntensity: Double,
            chromaticAberration: Double,
            barrelDistortion: Double
        ) {
            self.vignetteIntensity = vignetteIntensity
            self.chromaticAberration = chromaticAberration
            self.barrelDistortion = barrelDistortion
        }
    }

    public var kind: LensKind
    /// Effective focal length in millimeters (full-frame equivalent).
    public var focalLength: Double
    /// Wide-open aperture simulated for depth-of-field effects.
    public var aperture: Double
    public var focusBehavior: FocusBehavior
    public var defaultISO: Int
    public var defaultShutterSpeed: Double
    public var distortion: DistortionSettings

    public init(
        kind: LensKind,
        focalLength: Double,
        aperture: Double,
        focusBehavior: FocusBehavior,
        defaultISO: Int,
        defaultShutterSpeed: Double,
        distortion: DistortionSettings
    ) {
        self.kind = kind
        self.focalLength = focalLength
        self.aperture = aperture
        self.focusBehavior = focusBehavior
        self.defaultISO = defaultISO
        self.defaultShutterSpeed = defaultShutterSpeed
        self.distortion = distortion
    }
}

/// Accessory definitions referenced by the capture UI (ND filter, prism lens, etc.).
public struct AccessorySpec: Identifiable, Codable, Hashable {
    public enum AccessoryType: String, Codable, CaseIterable {
        case ndFilter
        case prismLens
        case fisheyeLens
        case starburstLens
        case compositionGrid
        case focusGuide
        case flashGel
    }

    public struct ParameterRange: Codable, Hashable {
        public var minValue: Double
        public var maxValue: Double
        public var defaultValue: Double

        public init(minValue: Double, maxValue: Double, defaultValue: Double) {
            self.minValue = minValue
            self.maxValue = maxValue
            self.defaultValue = defaultValue
        }
    }

    public var id: UUID
    public var type: AccessoryType
    /// Indicates whether the accessory requires Dazz Pro entitlement.
    public var requiresSubscription: Bool
    /// Parameter values (e.g., ND stops, prism intensity, grid opacity).
    public var parameterRange: ParameterRange?
    /// Whether the accessory is enabled by default when a user opens the camera pack.
    public var isDefaultEnabled: Bool

    public init(
        id: UUID = UUID(),
        type: AccessoryType,
        requiresSubscription: Bool,
        parameterRange: ParameterRange? = nil,
        isDefaultEnabled: Bool = false
    ) {
        self.id = id
        self.type = type
        self.requiresSubscription = requiresSubscription
        self.parameterRange = parameterRange
        self.isDefaultEnabled = isDefaultEnabled
    }
}

/// Represents reusable grain presets shared between camera packs.
public enum GrainPreset: String, Codable {
    case subtle
    case classic
    case aggressive
}

