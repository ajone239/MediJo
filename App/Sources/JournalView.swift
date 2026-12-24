import SwiftUI

struct JournalView: View {
    let onComplete: (_ percentFocused: Int32, _ notes: String) -> Void

    @State private var notes: String = ""
    @State private var percent: Double = 10
    @FocusState private var isFocused

    var body: some View {
        Form {
            Section("Focus Quality:\(Int(percent)) %") {
                Slider(value: $percent, in: 0...100, step: 1)
            }

            Section("Notes") {
                TextField("Reflect on the sit", text: $notes, axis: .vertical)
                    .lineLimit(8...)
                    .focused($isFocused)

                Button("Save") {
                    onComplete(Int32(percent), notes)
                }
                .buttonStyle(.glassProminent)
                .disabled(notes.isEmpty)
            }

        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            isFocused = true
        }
    }
}
