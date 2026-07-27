import SwiftUI
import SwiftData

struct StatsDetailView: View {
    let direction: Direction
    let onBack: () -> Void
    @Query private var allRecords: [PomodoroRecord]
    @Query private var allGoals: [CheckInGoal]
    @Query private var allBadges: [Badge]

    init(direction: Direction, onBack: @escaping () -> Void) {
        self.direction = direction
        self.onBack = onBack
        let id = direction.id
        _allRecords = Query(filter: #Predicate<PomodoroRecord> { $0.direction?.id == id }, sort: \.createdAt, order: .reverse)
        _allGoals = Query(sort: \.createdAt)
    }

    private var directionGoals: [CheckInGoal] {
        allGoals.filter { $0.direction?.id == direction.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Button("‹ 投入", action: onBack)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.muted)

                VStack(alignment: .leading, spacing: 4) {
                    Text(direction.name)
                        .font(.custom("Georgia", size: 24))
                        .fontWeight(.bold)
                        .foregroundStyle(Color.ink)
                    Text(direction.goal)
                        .font(.system(size: 16))
                        .foregroundStyle(Color.muted)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(Int(Double(direction.totalMinutes) / 60))")
                        .font(.custom("Georgia", size: 52))
                        .fontWeight(.bold)
                        .foregroundStyle(Color.ink)
                    Text("h")
                        .font(.custom("Georgia", size: 20))
                        .foregroundStyle(Color.muted)
                }
                .frame(maxWidth: .infinity)

                MilestonePath(totalMinutes: direction.totalMinutes)

                if !directionGoals.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("打卡目标")
                            .font(.system(size: 17))
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.ink)

                        ForEach(directionGoals) { goal in
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(goal.title)
                                        .font(.system(size: 16))
                                        .foregroundStyle(Color.ink)
                                    Text("连击 \(goal.streak) 天 · 累计 \(goal.totalCheckIns) 次 · \(goal.points)分/次")
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.muted)
                                }
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.card)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.line, lineWidth: 1))
                            .cornerRadius(10)
                        }
                    }
                }

                let dirBadges = allBadges.filter { $0.goal?.direction?.id == direction.id }
                if !dirBadges.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("徽章")
                            .font(.system(size: 17))
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.ink)

                        HStack(spacing: 16) {
                            ForEach(dirBadges) { badge in
                                VStack(spacing: 4) {
                                    Text(badge.type == "bronze" ? "🥉" : badge.type == "silver" ? "🥈" : "🥇")
                                        .font(.system(size: 36))
                                    Text("\(badge.threshold)天")
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.ink)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(16)
                        .background(Color.card)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.line, lineWidth: 1))
                        .cornerRadius(12)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("\(direction.name)记录")
                        .font(.system(size: 17))
                        .fontWeight(.semibold)
                    ForEach(allRecords.prefix(10)) { record in
                        HStack {
                            Text(record.completed)
                                .font(.system(size: 16))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text("\(record.minutes)m · \(formatDate(record.createdAt))")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.vertical, 4)
                    }
                    if allRecords.isEmpty {
                        Text("暂无记录")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.muted)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
        }
        .background(Color.paper)
    }

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "MM/dd HH:mm"
        return fmt.string(from: date)
    }
}
