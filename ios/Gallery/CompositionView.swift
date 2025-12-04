import SwiftUI

struct CompositionView: View {
    let metadata: CaptureMetadata

    var body: some View {
        ZStack {
            AsyncImage(url: metadata.imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                case .failure:
                    placeholder
                case .empty:
                    ProgressView()
                @unknown default:
                    placeholder
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))

            CompositionGridOverlay(style: metadata.gridStyle, isVisible: metadata.gridEnabled)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .animation(.easeInOut, value: metadata.gridEnabled)
        }
    }

    @ViewBuilder
    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.gray.opacity(0.2))
            .overlay(
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
                    .padding()
                    .foregroundColor(.secondary)
            )
    }
}

struct CompositionGridOverlay: View {
    let style: GridStyle
    let isVisible: Bool
    let lineWidth: CGFloat = 1

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard isVisible else { return }
                switch style {
                case .ruleOfThirds:
                    let hThird = geometry.size.height / 3
                    let wThird = geometry.size.width / 3
                    for i in 1..<3 {
                        path.move(to: CGPoint(x: CGFloat(i) * wThird, y: 0))
                        path.addLine(to: CGPoint(x: CGFloat(i) * wThird, y: geometry.size.height))
                        path.move(to: CGPoint(x: 0, y: CGFloat(i) * hThird))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: CGFloat(i) * hThird))
                    }
                case .goldenRatio:
                    let golden: CGFloat = 0.618
                    let width = geometry.size.width
                    let height = geometry.size.height
                    path.addRect(CGRect(x: width * golden, y: 0, width: width * (1 - golden), height: height * golden))
                }
            }
            .stroke(Color.white.opacity(0.8), lineWidth: lineWidth)
        }
    }
}

