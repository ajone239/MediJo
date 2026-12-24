import CoreHaptics
import SwiftData
import SwiftUI

@main
struct MediJoApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
            .modelContainer(for: [Sit.self, SitList.self])
    }
}

struct ContentView: View {
    @AppStorage("defaultSitDuration") var duration: SitTime = .twentyfive
    @Environment(\.modelContext) private var context

    @Query(Self.current)
    private var inProgress: [Sit]
    private var activeSit: Sit? { inProgress.first }

    @State
    private var haptics = HapticPlayer()
    @State
    private var showingMenu = false

    var body: some View {
        VStack {
            VStack {
                switch activeSit {
                case let s? where s.state == .active:
                    RunningView(endsAt: s.endDate) { result in
                        switch result {
                        case .success:
                            haptics.playEnd()
                            s.state = .journaling
                        case .abort:
                            s.state = .cancelling
                        }
                    }
                case let s? where (s.state == .journaling || s.state == .cancelling):
                    JournalView { percentFocused, notes in
                        s.state = s.state == .journaling ? .completed : .canceled
                        s.percentFocused = percentFocused
                        s.notes = notes
                    }
                default:
                    NavigationStack {
                        PickingView(duration: $duration) {
                            let sit = Sit(time: duration)
                            sit.state = .active
                            context.insert(sit)
                        }
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Menu", systemImage: "line.3.horizontal") {
                                    showingMenu = true
                                }
                            }
                        }
                        .sheet(isPresented: $showingMenu) {
                            MenuIslandView()
                                .presentationDetents([.medium, .large])
                                .presentationDragIndicator(.visible)
                                .presentationContentInteraction(.scrolls)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        }
    }

    private static var current: FetchDescriptor<Sit> {
        let open: [String] = [
            SitState.active.rawValue, SitState.cancelling.rawValue, SitState.journaling.rawValue,
        ]

        let predicate: Predicate<Sit> = #Predicate<Sit> { sit in
            open.contains(sit.rawState)
        }

        var d = FetchDescriptor<Sit>(
            predicate: predicate,
            sortBy: [SortDescriptor(\Sit.startDate, order: .reverse)]
        )
        d.fetchLimit = 1
        return d
    }
}

@MainActor
final class HapticPlayer {
    private var engine: CHHapticEngine?

    init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        self.engine = try? CHHapticEngine()
        self.engine?.isAutoShutdownEnabled = true
        self.engine?.playsHapticsOnly = true
    }

    func play(_ pattern: CHHapticPattern) {
        guard let engine else { return }
        do {
            print("haptic start", Date.now)
            try engine.start()
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            print("haptic playing", Date.now)
        } catch {
            print("Failed to play pattern: \(error)")
        }
    }

    // TODO(ajone239) separate these
    func playEnd() {
        let events = [0.0, 0.6, 1.2].map { start in
            CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8),
                ],
                relativeTime: start,
                duration: 0.3
            )
        }
        let pattern = try! CHHapticPattern(events: events, parameters: [])

        self.play(pattern)
    }

}
