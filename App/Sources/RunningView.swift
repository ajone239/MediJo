import SwiftUI

enum RunResult { case success, abort }

struct RunningView: View {
    let endsAt: Date
    let onDone: (RunResult) -> Void

    var body: some View {
        VStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = max(0, self.endsAt.timeIntervalSince(context.date))
                Text(Duration.seconds(remaining), format: .time(pattern: .minuteSecond))
            }
            .task {
                try? await Task.sleep(
                    for: .seconds(max(0, self.endsAt.timeIntervalSinceNow)),
                    tolerance: .zero
                )
                if !Task.isCancelled {
                    self.onDone(.success)
                }
            }
            Button("Cancel") {
                onDone(.abort)
            }
            .buttonStyle(.glass)
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
