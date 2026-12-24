import SwiftUI

struct MenuIslandView: View {

    // TODO(ajone239) make a pretty toString for this
    enum MenuState: String, Codable, CaseIterable, Identifiable {
        var id: Self { self }
        case settings, pastSits
    }

    @State private var state: MenuState = .pastSits

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .pastSits:
                    PastSitsView()
                case .settings:
                    Text("settings")
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Menu Option", selection: $state) {
                        ForEach(MenuState.allCases) { s in
                            Text(s.rawValue.capitalized).tag(MenuState?.some(s))
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
        }
    }
}
