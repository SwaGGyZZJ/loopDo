import Foundation
import SwiftData
import UserNotifications

struct CheckInService {
    static func todayKey() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date())
    }

    static func yesterdayKey() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date().addingTimeInterval(-86400))
    }

    static func checkAutoCheckIns(direction: Direction, context: ModelContext) {
        let today = todayKey()
        let dirId = direction.id
        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>(predicate: #Predicate { $0.isActive && $0.direction?.id == dirId }))) ?? []

        let todayRecords = ((try? context.fetch(FetchDescriptor<PomodoroRecord>(predicate: #Predicate { $0.direction?.id == dirId }, sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? [])
        let cal = Calendar.current
        let todayMinutes = todayRecords
            .filter { cal.isDateInToday($0.createdAt) }
            .reduce(0) { $0 + $1.minutes }

        for goal in goals {
            if goal.lastCheckInDate == today { continue }
            if todayMinutes >= goal.targetMinutes {
                goal.lastCheckInDate = today
                goal.streak += 1
                goal.totalCheckIns += 1

                let settings = AppSettings.current(in: context)
                settings.totalPoints += goal.points

                let record = PointRecord(points: goal.points, reason: "\(goal.title) 打卡", goal: goal)
                context.insert(record)

                checkBadge(goal: goal, context: context)
            }
        }
        try? context.save()
    }

    static func checkStreakBreaks(context: ModelContext) {
        let today = todayKey()
        let yesterday = yesterdayKey()
        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>(predicate: #Predicate { $0.isActive }))) ?? []
        for goal in goals {
            if let last = goal.lastCheckInDate, last != today, last != yesterday {
                goal.streak = 0
            }
        }
        try? context.save()
    }

    static func checkBadge(goal: CheckInGoal, context: ModelContext) {
        let thresholds: [(Int, String)] = [(7, "bronze"), (30, "silver"), (100, "gold")]
        let allBadges = (try? context.fetch(FetchDescriptor<Badge>())) ?? []
        for (threshold, type) in thresholds {
            if goal.streak == threshold {
                let existing = allBadges.filter { $0.goal?.id == goal.id && $0.type == type }
                if existing.isEmpty {
                    let badge = Badge(goal: goal, type: type, threshold: threshold)
                    context.insert(badge)
                }
            }
        }
    }

    static func maxStreak(context: ModelContext) -> Int {
        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>())) ?? []
        return goals.map(\.streak).max() ?? 0
    }

    static func todayMinutesForGoal(_ goal: CheckInGoal, context: ModelContext) -> Int {
        guard let dirId = goal.direction?.id else { return 0 }
        let records = ((try? context.fetch(FetchDescriptor<PomodoroRecord>(predicate: #Predicate { $0.direction?.id == dirId }, sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? [])
        let cal = Calendar.current
        return records
            .filter { cal.isDateInToday($0.createdAt) }
            .reduce(0) { $0 + $1.minutes }
    }

    static func todayCheckInCount(context: ModelContext) -> (done: Int, total: Int) {
        let today = todayKey()
        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>(predicate: #Predicate { $0.isActive }))) ?? []
        let done = goals.filter { $0.lastCheckInDate == today }.count
        return (done, goals.count)
    }

    static func redeemReward(_ reward: Reward, context: ModelContext) -> Bool {
        let settings = AppSettings.current(in: context)
        guard settings.totalPoints >= reward.cost else { return false }
        settings.totalPoints -= reward.cost
        reward.redeemed = true
        reward.redeemedAt = Date()
        let record = PointRecord(points: -reward.cost, reason: "兑换：\(reward.title)")
        context.insert(record)
        try? context.save()
        return true
    }

    static func pendingGoalsToday(context: ModelContext) -> [CheckInGoal] {
        let today = todayKey()
        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>(predicate: #Predicate { $0.isActive }))) ?? []
        return goals.filter { $0.lastCheckInDate != today }
    }

    static func scheduleEncouragementNotifications(context: ModelContext) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["checkin-noon", "checkin-evening"])

        let pending = pendingGoalsToday(context: context)
        let maxStreak = maxStreak(context: context)

        let noonContent = UNMutableNotificationContent()
        noonContent.sound = .default
        if pending.isEmpty {
            noonContent.title = "今日打卡完成"
            noonContent.body = "今天的打卡全部完成，太棒了！连击 \(maxStreak) 天 🔥"
        } else {
            let names = pending.map { $0.title }.joined(separator: "、")
            noonContent.title = "还差一点就完成打卡"
            noonContent.body = "\(names) 还没打卡，连击 \(maxStreak) 天别断了！"
        }

        let noonTrigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: 12, minute: 0), repeats: true)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "checkin-noon", content: noonContent, trigger: noonTrigger))

        let eveningContent = UNMutableNotificationContent()
        eveningContent.sound = .default
        if pending.isEmpty {
            eveningContent.title = "今日打卡完成"
            eveningContent.body = "今天的打卡全部完成，太棒了！连击 \(maxStreak) 天 🔥"
        } else {
            let names = pending.map { $0.title }.joined(separator: "、")
            eveningContent.title = "晚间提醒"
            eveningContent.body = "\(names) 还没打卡，趁现在完成吧！连击 \(maxStreak) 天 🔥"
        }

        let eveningTrigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: 20, minute: 0), repeats: true)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "checkin-evening", content: eveningContent, trigger: eveningTrigger))
    }
}
