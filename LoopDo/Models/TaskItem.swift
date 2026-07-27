import Foundation
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var text: String
    var direction: Direction?
    var status: String
    var createdAt: Date
    var pomodoroRecord: PomodoroRecord?
    var completedAt: Date?
    var accumulatedMinutes: Int

    init(id: UUID = UUID(), text: String, direction: Direction? = nil, status: String = "pending", createdAt: Date = Date(), accumulatedMinutes: Int = 0) {
        self.id = id
        self.text = text
        self.direction = direction
        self.status = status
        self.createdAt = createdAt
        self.accumulatedMinutes = accumulatedMinutes
    }
}
