import SwiftData
import SwiftUI

struct PastSitsView: View {
    @Environment(\.modelContext) private var context
    @Query()
    private var sits: [Sit]

    @State private var confirmingClear = false

    var body: some View {
        VStack {
            List {
                ForEach(sits) { sit in
                    LabeledContent {
                        Text(sit.state.rawValue)
                    } label: {
                        Text(sit.startDate.formatted())
                        Text(sit.sitTime.rawValue)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .bottomBar) {
                Button("Clear", role: .destructive) { confirmingClear = true }
                    .confirmationDialog(
                        "Delete all sits?",
                        isPresented: $confirmingClear,
                        titleVisibility: .visible
                    ) {
                        Button("Delete All", role: .destructive) {
                            for sit in sits { context.delete(sit) }
                        }
                    } message: {
                        Text("This can't be undone.")
                    }
            }
        }
    }
}
