import Foundation
import SwiftData

struct DirectionSeed {
    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<Direction>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        let directions = [
            Direction(name: "AI 学习", goal: "掌握 AI 工程能力，能独立构建 AI 应用", totalMinutes: 0, todayPlanMinutes: 120, priority: 1),
            Direction(name: "项目搭建", goal: "完成可展示的项目作品集", totalMinutes: 0, todayPlanMinutes: 90, priority: 2),
            Direction(name: "简历与求职", goal: "拿到心仪 offer", totalMinutes: 0, todayPlanMinutes: 60, priority: 3),
            Direction(name: "英语", goal: "能流畅阅读英文技术文档和面试沟通", totalMinutes: 0, todayPlanMinutes: 30, priority: 4),
            Direction(name: "阅读", goal: "每日阅读积累，拓宽认知边界", totalMinutes: 0, todayPlanMinutes: 20, priority: 5),
        ]
        for d in directions { context.insert(d) }
        _ = AppSettings.current(in: context)

        let rewardCount = (try? context.fetchCount(FetchDescriptor<Reward>())) ?? 0
        if rewardCount == 0 {
            let reward = Reward(title: "高端显示器（搭配 Mac）", cost: 3000)
            context.insert(reward)
        }

        let goalCount = (try? context.fetchCount(FetchDescriptor<CheckInGoal>())) ?? 0
        if goalCount == 0 {
            let goals = [
                CheckInGoal(direction: directions[0], title: "AI 学习 60分钟", targetMinutes: 60, points: 30),
                CheckInGoal(direction: directions[1], title: "项目搭建 60分钟", targetMinutes: 60, points: 30),
                CheckInGoal(direction: directions[2], title: "简历投递 30分钟", targetMinutes: 30, points: 20),
                CheckInGoal(direction: directions[3], title: "英语 20分钟", targetMinutes: 20, points: 10),
                CheckInGoal(direction: directions[4], title: "阅读 15分钟", targetMinutes: 15, points: 10),
            ]
            for g in goals { context.insert(g) }
        }

        try? context.save()
    }
}
