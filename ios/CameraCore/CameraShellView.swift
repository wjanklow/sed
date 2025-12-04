import SwiftUI

struct CameraShellView: View {
    @StateObject private var viewModel: CameraShellViewModel
    @ObservedObject private var flashController: FlashController
    @ObservedObject private var accessoryEngine: AccessoryEngine
    @ObservedObject private var doubleExposureController: DoubleExposureController

    init(viewModel: CameraShellViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _flashController = ObservedObject(wrappedValue: viewModel.flashController)
        _accessoryEngine = ObservedObject(wrappedValue: viewModel.accessoryEngine)
        _doubleExposureController = ObservedObject(wrappedValue: viewModel.doubleExposureController)
    }

    var body: some View {
        VStack(spacing: 16) {
            viewfinder
            controlsSection
            statusBar
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color(UIColor.secondarySystemBackground))
                .shadow(radius: 12)
        )
        .padding()
    }

    private var viewfinder: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(
                    colors: [Color.black, Color.gray.opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(height: 280)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 2)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.pack.displayName)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(viewModel.pack.shortDescription)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
            }
            .padding()
            if let countdown = viewModel.countdownRemaining {
                VStack {
                    Text("\(countdown)")
                        .font(.system(size: 72, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .shadow(radius: 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            if doubleExposureController.awaitingSecondExposure {
                Color.white.opacity(0.15)
                    .blendMode(.screen)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        Text("Ghost overlay active")
                            .font(.footnote)
                            .foregroundColor(.white)
                            .padding(8),
                        alignment: .bottomTrailing
                    )
            }
        }
    }

    private var controlsSection: some View {
        HStack(spacing: 24) {
            if viewModel.isLeftHanded {
                filmAdvanceLever
                shutterButton
            } else {
                shutterButton
                filmAdvanceLever
            }
            VStack(spacing: 12) {
                leftHandedToggle
                timerControls
                stabilizationIndicator
                flashControls
                if !(viewModel.pack.videoProfiles.isEmpty) {
                    videoProfilePicker
                }
                doubleExposureControls
                accessoryControls
            }
        }
        .padding(.horizontal, 8)
    }

    private var shutterButton: some View {
        Button(action: { viewModel.triggerShutter() }) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.red, Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 96, height: 96)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 6)
                Circle()
                    .stroke(Color.white.opacity(0.8), lineWidth: 4)
                    .frame(width: 110, height: 110)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Shutter button")
        .disabled(!viewModel.isShutterEnabled)
        .opacity(viewModel.isShutterEnabled ? 1 : 0.5)
    }

    private var filmAdvanceLever: some View {
        VStack {
            Text("Advance")
                .font(.caption)
                .foregroundColor(.secondary)
            ZStack {
                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 130, height: 32)
                Capsule()
                    .fill(Color.gray.opacity(0.6))
                    .frame(width: 120, height: 24)
                    .overlay(
                        Rectangle()
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 10, height: 24)
                            .offset(x: viewModel.isAdvancingFilm ? 35 : -35)
                            .animation(.easeInOut(duration: 0.4), value: viewModel.isAdvancingFilm)
                    )
            }
            Button(action: { viewModel.advanceFilmLever() }) {
                Image(systemName: "gobackward")
                    .rotationEffect(.degrees(viewModel.isAdvancingFilm ? -120 : 0))
                    .animation(.spring(response: 0.4, dampingFraction: 0.5), value: viewModel.isAdvancingFilm)
                    .font(.title2)
                    .padding()
                    .background(Circle().fill(Color(UIColor.systemGray5)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Film advance lever")
        }
    }

    private var leftHandedToggle: some View {
        Toggle(isOn: Binding(
            get: { viewModel.isLeftHanded },
            set: { viewModel.setLeftHanded($0) }
        )) {
            Label("Left-handed mode", systemImage: "arrow.left.and.right")
        }
        .toggleStyle(SwitchToggleStyle(tint: .orange))
    }

    private var timerControls: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Timer", systemImage: "timer")
                .font(.caption)
                .foregroundColor(.secondary)
            Picker("Timer", selection: timerBinding) {
                ForEach([CaptureTimerMode.off, .three, .ten], id: \.id) { mode in
                    Text(mode.label).tag(mode)
                }
                Text("Custom").tag(CaptureTimerMode.custom(viewModel.customTimerSeconds))
            }
            .pickerStyle(.segmented)
            Stepper(
                value: Binding(
                    get: { viewModel.customTimerSeconds },
                    set: { viewModel.setCustomTimer(seconds: $0) }
                ),
                in: 1...30
            ) {
                Text("Custom: \(viewModel.customTimerSeconds)s")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var stabilizationIndicator: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color(for: viewModel.stabilizationStatus))
                .frame(width: 12, height: 12)
            Text("Stabilization: \(viewModel.stabilizationStatus.message)")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }

    private var flashControls: some View {
        Group {
            if flashController.isAvailable {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Flash", systemImage: "bolt.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Toggle(isOn: Binding(
                        get: { flashController.settings.isEnabled },
                        set: { newValue in
                            if flashController.settings.isEnabled != newValue {
                                viewModel.toggleFlashEnabled()
                            }
                        }
                    )) {
                        Text(flashController.settings.isEnabled ? "Enabled" : "Disabled")
                            .font(.subheadline)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .yellow))

                    if !flashController.availableGels.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(flashController.availableGels, id: \.self) { gel in
                                    Button {
                                        viewModel.selectFlashGel(gel)
                                    } label: {
                                        Text(gel.displayName)
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(
                                                Capsule()
                                                    .fill(flashController.settings.selectedGel == gel ? gelColor(for: gel) : Color(UIColor.systemGray5))
                                            )
                                            .foregroundColor(.primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    Slider(
                        value: Binding(
                            get: { flashController.settings.intensity },
                            set: { viewModel.setFlashIntensity($0) }
                        ),
                        in: flashController.intensityRange
                    ) {
                        Text("Intensity")
                    }
                    Text("Intensity: \(Int(flashController.settings.intensity * 100))%")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(UIColor.systemGray6))
                )
            }
        }
    }

    private var doubleExposureControls: some View {
        Group {
            if viewModel.pack.supportsDoubleExposure {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Double Exposure", systemImage: "square.on.square")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Toggle(isOn: Binding(
                        get: { doubleExposureController.isEnabled },
                        set: { _ in viewModel.toggleDoubleExposure() }
                    )) {
                        Text(doubleExposureController.isEnabled ? "Enabled" : "Disabled")
                            .font(.subheadline)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .purple))

                    if doubleExposureController.isEnabled {
                        Picker("Blend Mode", selection: Binding(
                            get: { doubleExposureController.blendMode },
                            set: { viewModel.setBlendMode($0) }
                        )) {
                            ForEach(DoubleExposureBlendMode.allCases) { mode in
                                Text(mode.label).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)

                        if doubleExposureController.awaitingSecondExposure {
                            Text("First exposure saved — take another shot")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(UIColor.systemGray6))
                )
            }
        }
    }

    private var videoProfilePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Video Profile", systemImage: "film")
                .font(.caption)
                .foregroundColor(.secondary)
            Picker("Video Profile", selection: Binding(
                get: { viewModel.selectedVideoProfile ?? .film8mm },
                set: { viewModel.setVideoProfile($0) }
            )) {
                ForEach(viewModel.pack.videoProfiles) { profile in
                    Text(profile.displayName).tag(profile)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }

    private var accessoryControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Accessories", systemImage: "switch.2")
                .font(.caption)
                .foregroundColor(.secondary)

            if accessoryEngine.states.isEmpty {
                Text("No accessories available for this pack.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            } else {
                ForEach(accessoryEngine.states) { state in
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(isOn: Binding(
                            get: { state.isEnabled },
                            set: { _ in viewModel.toggleAccessory(state.spec) }
                        )) {
                            HStack {
                                Text(state.spec.type.displayName)
                                if state.spec.requiresSubscription {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .teal))

                        if let range = state.spec.parameterRange {
                            Slider(
                                value: Binding(
                                    get: {
                                        viewModel.accessoryEngine.state(for: state.spec)?.parameterValue ?? range.defaultValue
                                    },
                                    set: { newValue in
                                        viewModel.setAccessoryParameter(state.spec, value: newValue)
                                    }
                                ),
                                in: range.minValue...range.maxValue
                            )
                            let currentValue = viewModel.accessoryEngine.state(for: state.spec)?.parameterValue ?? range.defaultValue
                            Text("\(Int(currentValue * 100))%")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    Divider()
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }

    private var statusBar: some View {
        HStack {
            Image(systemName: "waveform.path.ecg")
                .foregroundColor(.green)
            Text(viewModel.statusText)
                .font(.subheadline)
                .foregroundColor(.primary)
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.systemGray5))
        )
    }

    private var timerBinding: Binding<CaptureTimerMode> {
        Binding(
            get: { viewModel.timerMode },
            set: { viewModel.setTimerMode($0) }
        )
    }

    private func color(for status: StabilizationStatus) -> Color {
        switch status {
        case .stable: return Color.green
        case .caution: return Color.orange
        case .warning: return Color.red
        }
    }

    private func gelColor(for gel: FlashGel) -> Color {
        switch gel {
        case .warmAmber: return Color.orange.opacity(0.7)
        case .coolBlue: return Color.blue.opacity(0.6)
        case .magenta: return Color.pink.opacity(0.7)
        case .cyan: return Color.cyan.opacity(0.7)
        case .green: return Color.green.opacity(0.7)
        }
    }
}

#if DEBUG
#Preview {
    CameraShellView(
        viewModel: CameraShellViewModel(
            pack: CameraPack.previewData[0],
            session: MockCameraSessionController()
        )
    )
}
#endif

