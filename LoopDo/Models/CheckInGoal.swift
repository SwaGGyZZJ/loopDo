import Foundation
import SwiftData

@Model
final class CheckInGoal {
    var id: UUID
    var direction: Direction?
    var title: String
    var targetMinutes: Int
    var points: Int
    var streak: Int
    var lastCheckInDate: String?
    var totalCheckIns: Int
    var createdAt: Date
    var isActive: Bool

    init(id: UUID = UUID(), direction: Direction? = nil, title: String = "", targetMinutes: Int = 30, points: Int = 10, streak: Int = 0, lastCheckInDate: String? = nil, totalCheckIns: Int = 0, createdAt: Date = Date(), isActive: Bool = true) {
        self.id = id
        self.direction = direction
        self.title = title
        self.targetMinutes = targetMinutes
        self.points = points
        self.streak = streak
        self.lastCheckInDate = lastCheckInDate
        self.totalCheckIns = totalCheckIns
        self.createdAt = createdAt
        self.isActive = isActive
    }
}

@Model
final class Reward {
    var id: UUID
    var title: String
    var cost: Int
    var redeemed: Bool
    var redeemedAt: Date?
    var createdAt: Date

    init(id: UUID = UUID(), title: String = "", cost: Int = 100, redeemed: Bool = false, redeemedAt: Date? = nil, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.cost = cost
        self.redeemed = redeemed
        self.redeemedAt = redeemedAt
        self.createdAt = createdAt
    }
}

@Model
final class Badge {
    var id: UUID
    var goal: CheckInGoal?
    var type: String
    var threshold: Int
    var earnedAt: Date

    init(id: UUID = UUID(), goal: CheckInGoal? = nil, type: String = "bronze", threshold: Int = 7, earnedAt: Date = Date()) {
        self.id = id
        self.goal = goal
        self.type = type
        self.threshold = threshold
        self.earnedAt = earnedAt
    }
}

@Model
final class PointRecord {
    var id: UUID
    var points: Int
    var reason: String
    var goal: CheckInGoal?
    var createdAt: Date

    init(id: UUID = UUID(), points: Int = 0, reason: String = "", goal: CheckInGoal? = nil, createdAt: Date = Date()) {
        self.id = id
        self.points = points
        self.reason = reason
        self.goal = goal
        self.createdAt = createdAt
    }
}
