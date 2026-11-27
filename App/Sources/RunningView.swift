import SwiftUI

struct RunningView: View {
    let endsAt: Date
    let onDone: () -> Void

    private let haptics = UINotificationFeedbackGenerator()

    var body: some View {
        VStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = max(0, self.endsAt.timeIntervalSince(context.date))
                Text(Duration.seconds(remaining), format: .time(pattern: .minuteSecond))
            }
            .task {
                try? await Task.sleep(for: .seconds(max(0, self.endsAt.timeIntervalSinceNow)))
                if !Task.isCancelled {
                    haptics.prepare()
                    haptics.notificationOccurred(.success)
                    self.onDone()
                }
            }
            Button("Cancel") {
                onDone()
            }

            Button("warn") {
                haptics.prepare()
                haptics.notificationOccurred(.warning)
            }
            Button("error") {
                haptics.prepare()
                haptics.notificationOccurred(.error)
            }
            Button("Success") {
                haptics.prepare()
                haptics.notificationOccurred(.success)
            }
        }
    }
}
