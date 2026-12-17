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
                    ZStack {
                        PickingView(duration: $duration) {
                            let sit = Sit(time: duration)
                            sit.state = .active
                            context.insert(sit)
                            buzz.prepare()
                        }
                        .sheet(isPresented: $showingMenu) {
                            MenuIslandView()
                                .presentationDetents([.large])
                                .presentationDragIndicator(.visible)
                                .presentationContentInteraction(.scrolls)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .topTrailing) {
                        Button {
                            showingMenu = true
                        } label: {
                            Image(systemName: "line.3.horizontal")
                        }
                        .padding()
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

struct MenuIslandView: View {

    enum MenuState: String, Codable, CaseIterable, Identifiable {
        var id: Self { self }
        case settings, pastSits
    }

    @State private var state: MenuState = .pastSits

    var body: some View {
        VStack {
            Picker("Menu Option", selection: $state) {
                ForEach(MenuState.allCases) { s in
                    Text(s.rawValue.capitalized).tag(MenuState?.some(s))
                }
            }
            .pickerStyle(.segmented)
            switch state {
            case .pastSits:
                PastSitsView()
            case .settings:
                Text("settings")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct PastSitsView: View {
    @Environment(\.modelContext) private var context

    @Query()
    private var sits: [Sit]

    var body: some View {
        VStack {
            List {
                ForEach(sits) { sit in
                    HStack {
                        Text(sit.startDate.formatted())
                        Text("::")
                        Text(sit.sitTime.rawValue)
                        Text("::")
                        Text(sit.state.rawValue)
                    }
                }
            }
            Button("Clear") {
                for sit in sits {
                    context.delete(sit)
                }
            }
        }
    }
}
