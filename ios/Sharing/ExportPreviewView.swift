import SwiftUI

struct ExportPreviewView: View {
    let image: UIImage
    @ObservedObject var preferences: ExportPreferencesStore
    let isProSubscriber: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(radius: 10)

            Toggle(isOn: Binding(
                get: { preferences.includeWatermark },
                set: { preferences.setIncludeWatermark($0) }
            )) {
                Text("Include #dazzcam watermark")
            }
            .toggleStyle(SwitchToggleStyle(tint: .orange))
            .disabled(!isProSubscriber)
            .help(isProSubscriber ? "Pro users can toggle watermark" : "Enable Dazz Pro to remove watermark")

            if !isProSubscriber {
                Text("Dazz Pro required to remove watermark.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

