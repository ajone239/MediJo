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

    private let buzz = UIImpactFeedbackGenerator(style: .heavy)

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
                            buzz.impactOccurred()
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
                            buzz.prepare()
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
