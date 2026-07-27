import Foundation
import SwiftData

@Model
final class Direction {
    var id: UUID
    var name: String
    var goal: String
    var totalMinutes: Int
    var todayPlanMinutes: Int
    var priority: Int

    init(id: UUID = UUID(), name: String, goal: String, totalMinutes: Int = 0, todayPlanMinutes: Int = 0, priority: Int = 0) {
        self.id = id
        self.name = name
        self.goal = goal
        self.totalMinutes = totalMinutes
        self.todayPlanMinutes = todayPlanMinutes
        self.priority = priority
    }
}
