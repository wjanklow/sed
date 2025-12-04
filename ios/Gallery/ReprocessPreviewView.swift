import SwiftUI

struct ReprocessSettings {
    var grain: Double = 0.3
    var temperature: Double = 0.0
    var tint: Double = 0.0
    var hue: Double = 0.0
    var vignette: Double = 0.2
    var lightLeaks: Double = 0.1
    var frameOverlay: FrameOverlayStyle = .clean

    mutating func reset() {
        self = ReprocessSettings()
    }
}

struct ReprocessPreviewView: View {
    let capture: CaptureMetadata
    @Binding var settings: ReprocessSettings

    var body: some View {
        CompositionView(metadata: capture)
            .hueRotation(.degrees(settings.hue * 180))
            .colorMultiply(temperatureColor)
            .saturation(1 + settings.tint)
            .overlay(VignetteOverlay(intensity: settings.vignette))
            .overlay(LightLeakOverlay(intensity: settings.lightLeaks))
            .overlay(FrameOverlayView(style: settings.frameOverlay))
            .overlay(GrainOverlay(intensity: settings.grain))
            .animation(.easeInOut(duration: 0.2), value: settings)
    }

    private var temperatureColor: Color {
        let adjustment = settings.temperature * 0.3
        let red = clamp(1 + adjustment, min: 0.7, max: 1.2)
        let blue = clamp(1 - adjustment, min: 0.7, max: 1.2)
        return Color(red: red, green: 1, blue: blue)
    }

    private func clamp(_ value: Double, min: Double, max: Double) -> Double {
        Swift.min(Swift.max(value, min), max)
    }
}

private struct VignetteOverlay: View {
    let intensity: Double

    var body: some View {
        RadialGradient(
            gradient: Gradient(colors: [
                Color.black.opacity(intensity * 0.6),
                Color.black.opacity(intensity * 0.1)
            ]),
            center: .center,
            startRadius: 0,
            endRadius: 400
        )
        .blendMode(.multiply)
    }
}

private struct LightLeakOverlay: View {
    let intensity: Double

    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.orange.opacity(intensity * 0.6),
                Color.clear,
                Color.pink.opacity(intensity * 0.4)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .blendMode(.screen)
    }
}

private struct GrainOverlay: View {
    let intensity: Double

    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(intensity * 0.05))
            .blendMode(.softLight)
    }
}

private struct FrameOverlayView: View {
    let style: FrameOverlayStyle

    var body: some View {
        switch style {
        case .clean:
            Color.clear
        case .film:
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(style: StrokeStyle(lineWidth: 8, lineCap: .round, dash: [12, 6]))
                .foregroundColor(.white.opacity(0.8))
        case .instant:
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.white, lineWidth: 16)
                .padding(.bottom, 12)
        }
    }
}

