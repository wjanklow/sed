import SwiftUI
import UIKit

struct GalleryView: View {
    @StateObject private var viewModel: GalleryViewModel
    @State private var hostController: UIViewController?
    @State private var showError = false

    init(viewModel: GalleryViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        List {
            ForEach(viewModel.rolls) { roll in
                NavigationLink {
                    RollDetailView(roll: roll)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Roll \(roll.id.uuidString.prefix(4))")
                            .font(.headline)
                        Text("Captured \(roll.createdAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        if let capture = roll.captures.first {
                            Text("Prev ISO \(capture.iso) • 1/\(Int(1.0 / capture.shutterSpeed))s")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.loadRolls()
        }
        .navigationTitle("Rolls")
        .toolbar {
            Button {
                guard let hostController else { return }
                viewModel.importPhotos(from: hostController)
            } label: {
                Label("Import", systemImage: "square.and.arrow.down")
            }
        }
        .background(ControllerResolver(onResolve: { controller in
            hostController = controller
        }))
        .onChange(of: viewModel.importErrorMessage) { _, value in
            showError = value != nil
        }
        .alert("Import Error", isPresented: $showError, actions: {
            Button("OK", role: .cancel) {
                showError = false
            }
        }, message: {
            Text(viewModel.importErrorMessage ?? "Unknown error")
        })
    }
}

private struct ControllerResolver: UIViewControllerRepresentable {
    let onResolve: (UIViewController) -> Void

    func makeUIViewController(context: Context) -> ResolverViewController {
        ResolverViewController(onResolve: onResolve)
    }

    func updateUIViewController(_ uiViewController: ResolverViewController, context: Context) {}
}

private final class ResolverViewController: UIViewController {
    private let onResolve: (UIViewController) -> Void

    init(onResolve: @escaping (UIViewController) -> Void) {
        self.onResolve = onResolve
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        if let parent {
            onResolve(parent)
        }
    }
}

