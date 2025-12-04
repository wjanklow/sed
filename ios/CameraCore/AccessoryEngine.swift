import Foundation

struct AccessoryState: Identifiable {
    let spec: AccessorySpec
    var isEnabled: Bool
    var parameterValue: Double?

    var id: UUID { spec.id }
}

@MainActor
final class AccessoryEngine: ObservableObject {
    @Published private(set) var states: [AccessoryState] = []

    init(specs: [AccessorySpec]) {
        self.states = specs.map { spec in
            AccessoryState(
                spec: spec,
                isEnabled: spec.isDefaultEnabled,
                parameterValue: spec.parameterRange?.defaultValue
            )
        }
    }

    func toggle(_ spec: AccessorySpec) {
        guard let index = states.firstIndex(where: { $0.spec.id == spec.id }) else { return }
        states[index].isEnabled.toggle()
    }

    func setParameter(for spec: AccessorySpec, value: Double) {
        guard let index = states.firstIndex(where: { $0.spec.id == spec.id }) else { return }
        guard let range = states[index].spec.parameterRange else { return }
        let clamped = min(max(value, range.minValue), range.maxValue)
        states[index].parameterValue = clamped
    }

    func state(for spec: AccessorySpec) -> AccessoryState? {
        states.first { $0.spec.id == spec.id }
    }
}

