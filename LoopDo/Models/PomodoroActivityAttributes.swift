import Foundation
import ActivityKit

struct PomodoroActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var totalSeconds: Int
        var isRunning: Bool
        var taskName: String
        var directionName: String
    }

    var durationMinutes: Int
}
