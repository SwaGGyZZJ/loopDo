import Foundation
import SwiftData

@Model
final class PomodoroRecord {
    var id: UUID
    var direction: Direction?
    var minutes: Int
    var completed: String
    var blocked: Bool
    var blocker: String
    var nextAction: String
    var createdAt: Date
    var sessionId: UUID?

    init(id: UUID = UUID(), direction: Direction? = nil, minutes: Int = 25, completed: String = "有产出", blocked: Bool = false, blocker: String = "", nextAction: String = "", createdAt: Date = Date(), sessionId: UUID? = nil) {
        self.id = id
        self.direction = direction
        self.minutes = minutes
        self.completed = completed
        self.blocked = blocked
        self.blocker = blocker
        self.nextAction = nextAction
        self.createdAt = createdAt
        self.sessionId = sessionId
    }
}
