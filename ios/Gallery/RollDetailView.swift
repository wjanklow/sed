import SwiftUI

struct RollDetailView: View {
    let roll: RollMetadata
    @State private var settings = ReprocessSettings()

    var body: some View {
        TabView {
            ForEach(roll.captures) { capture in
                VStack(spacing: 16) {
                    ReprocessPreviewView(capture: capture, settings: $settings)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(radius: 10)
                    metadataSection(for: capture)
                    editingControls
                }
                .padding()
            }
        }
        .tabViewStyle(.page)
        .navigationTitle("Roll \(roll.id.uuidString.prefix(4))")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func metadataSection(for capture: CaptureMetadata) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ISO \(capture.iso) • 1/\(Int(1.0 / capture.shutterSpeed))s")
                .font(.headline)
            Text("Accessories: \(capture.accessoryIDs.count)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Toggle("Composition Grid", isOn: .constant(capture.gridEnabled))
                .disabled(true)
            Text("Grid Style: \(capture.gridStyle.rawValue.capitalized)")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var editingControls: some View {
        VStack(alignment: .leading, spacing: 16) {
            Group {
                slider(title: "Grain", value: $settings.grain)
                slider(title: "Temperature", value: $settings.temperature, range: -1...1)
                slider(title: "Tint", value: $settings.tint, range: -1...1)
                slider(title: "Hue Shift", value: $settings.hue, range: -1...1)
                slider(title: "Vignette", value: $settings.vignette)
                slider(title: "Light Leaks", value: $settings.lightLeaks)
            }

            Picker("Frame Overlay", selection: $settings.frameOverlay) {
                ForEach(FrameOverlayStyle.allCases) { style in
                    Text(style.displayName).tag(style)
                }
            }
            .pickerStyle(.segmented)

            Button("Reset Adjustments") {
                settings.reset()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.secondarySystemBackground))
        )
    }

    private func slider(title: String, value: Binding<Double>, range: ClosedRange<Double> = 0...1) -> some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Slider(value: value, in: range)
        }
    }
}

