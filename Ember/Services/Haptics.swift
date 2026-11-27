import WatchKit

/// The watch only offers preset taps, so richer moments are built by spacing them out.
@MainActor
enum Haptics {
    /// A click as the ring starts to close, then a success tap as it lands.
    static func ringClosed() {
        play(.click)
        play(.success, after: .milliseconds(480))
    }

    static func ringOpened() {
        play(.click)
    }

    static func milestoneStart() {
        play(.start)
    }

    /// The tap as the count ticks over. Bigger milestones get a second, rising tap.
    static func milestoneLanded(big: Bool) {
        play(.success)
        if big {
            play(.directionUp, after: .milliseconds(700))
        }
    }

    private static func play(_ type: WKHapticType, after delay: Duration = .zero) {
        guard delay > .zero else {
            WKInterfaceDevice.current().play(type)
            return
        }
        Task { @MainActor in
            try? await Task.sleep(for: delay)
            WKInterfaceDevice.current().play(type)
        }
    }
}
