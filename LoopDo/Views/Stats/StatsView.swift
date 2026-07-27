import SwiftUI
import SwiftData

struct StatsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query(sort: \PomodoroRecord.createdAt, order: .reverse) private var records: [PomodoroRecord]
    @Query(sort: \CheckInGoal.createdAt) private var goals: [CheckInGoal]
    @Query(sort: \Reward.createdAt) private var rewards: [Reward]
    @Query(sort: \Badge.earnedAt, order: .reverse) private var badges: [Badge]
    @Query private var settings: [AppSettings]
    @State private var selectedDirection: Direction?
    @State private var showSettings = false
    @State private var showAddSheet = false
    @State private var showAddGoal = false
    @State private var showAddReward = false
    @State private var showDirectionProgress = false

    private var settingsRecord: AppSettings {
        settings.first ?? AppSettings.current(in: context)
    }

    private var maxStreak: Int {
        goals.map(\.streak).max() ?? 0
    }

    private var todayProgress: (done: Int, total: Int) {
        let today = CheckInService.todayKey()
        let active = goals.filter(\.isActive)
        let done = active.filter { $0.lastCheckInDate == today }.count
        return (done, active.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let dir = selectedDirection {
                    StatsDetailView(direction: dir) {
                        selectedDirection = nil
                    }
                } else {
                    overview
                }
            }
            .background(Color.paper)
            .navigationTitle("")
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showAddGoal) { AddCheckInGoalSheet() }
            .sheet(isPresented: $showAddReward) { AddRewardSheet() }
            .confirmationDialog("添加", isPresented: $showAddSheet) {
                Button("添加打卡目标") { showAddGoal = true }
                Button("添加奖品") { showAddReward = true }
                Button("取消", role: .cancel) {}
            }
            .onAppear { CheckInService.checkStreakBreaks(context: context) }
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Investment")
                        .font(AppFont.micro)
                        .foregroundStyle(Color.muted)
                        .textCase(.uppercase)
                    Text("时间投入")
                        .font(AppFont.h2)
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                Button { showAddSheet = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.accent)
                }
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.muted)
                }
            }
            .padding(.horizontal, 20)

            heroCard

            checkInBoard

            rewardCards

            badgeAndProgress
        }
        .padding(.vertical, 20)
    }

    private var heroCard: some View {
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(settingsRecord.totalPoints)")
                    .font(.custom("Georgia", size: 72))
                    .fontWeight(.bold)
                    .foregroundStyle(Color.ink)
                    .monospacedDigit()
                Text("积分")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.muted)
                Spacer()
            }

            HStack(spacing: 16) {
                if maxStreak > 0 {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("🔥 \(maxStreak)")
                            .font(.custom("Georgia", size: 36))
                            .fontWeight(.bold)
                            .foregroundStyle(Color.accent)
                        Text("连击天数")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.muted)
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.lineSoft, lineWidth: 8)
                        .frame(width: 72, height: 72)
                    Circle()
                        .trim(from: 0, to: todayProgress.total > 0 ? CGFloat(todayProgress.done) / CGFloat(todayProgress.total) : 0)
                        .stroke(Color.accent, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 72, height: 72)
                        .rotationEffect(.degrees(-90))
                    Text("\(todayProgress.done)/\(todayProgress.total)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.ink)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日打卡")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.muted)
                    Text(todayProgress.done >= todayProgress.total && todayProgress.total > 0 ? "全部完成" : "继续努力")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.ink)
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(colors: [Color.card, Color.accentBg.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 20)
    }

    private var checkInBoard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("打卡目标")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ink)

            ForEach(goals.filter(\.isActive)) { goal in
                checkInCard(goal)
            }

            if goals.filter(\.isActive).isEmpty {
                Text("点击右上角 + 添加打卡目标")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(Color.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(.horizontal, 20)
    }

    private func checkInCard(_ goal: CheckInGoal) -> some View {
        let today = CheckInService.todayKey()
        let isDoneToday = goal.lastCheckInDate == today
        let todayMinutes = CheckInService.todayMinutesForGoal(goal, context: context)
        let progress = goal.targetMinutes > 0 ? min(Double(todayMinutes) / Double(goal.targetMinutes), 1) : 0

        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.line, lineWidth: 4)
                    .frame(width: 52, height: 52)
                Circle()
                    .trim(from: 0, to: isDoneToday ? 1 : progress)
                    .stroke(Color.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 52, height: 52)
                    .rotationEffect(.degrees(-90))
                if isDoneToday {
                    Image(systemName: "checkmark")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.accent)
                } else {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.ink)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(goal.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.ink)
                HStack(spacing: 8) {
                    Text(goal.direction?.name ?? "")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.muted)
                    if goal.streak > 0 {
                        Text("🔥\(goal.streak)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.accent)
                    }
                    Text("\(goal.points)分")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.muted)
                }
                Text("\(todayMinutes)/\(goal.targetMinutes)分钟")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
            }
            Spacer()
        }
        .padding(16)
        .background(isDoneToday ? Color.accentBg : Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var rewardCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("奖品兑换")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ink)

            if rewards.filter({ !$0.redeemed }).isEmpty {
                Text("点击右上角 + 添加奖品")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(Color.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(rewards.filter { !$0.redeemed }) { reward in
                            rewardCard(reward)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.horizontal, -20)
            }
        }
        .padding(.horizontal, 20)
    }

    private func rewardCard(_ reward: Reward) -> some View {
        let canAfford = settingsRecord.totalPoints >= reward.cost

        return VStack(alignment: .leading, spacing: 12) {
            Text(reward.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.ink)
                .lineLimit(2)

            Text("\(reward.cost)")
                .font(.custom("Georgia", size: 32))
                .fontWeight(.bold)
                .foregroundStyle(canAfford ? Color.accent : Color.muted)
                .monospacedDigit()
            + Text(" 积分")
                .font(.system(size: 14))
                .foregroundStyle(Color.muted)

            Button {
                _ = CheckInService.redeemReward(reward, context: context)
            } label: {
                Text("兑换")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(canAfford ? Color.accent : Color.lineSoft)
                    .foregroundStyle(canAfford ? Color.paper : Color.muted)
                    .cornerRadius(10)
            }
            .disabled(!canAfford)
        }
        .padding(16)
        .frame(width: 160)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var badgeAndProgress: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("徽章与进度")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.ink)

            HStack(spacing: 20) {
                ForEach([("bronze", "🥉", "7天"), ("silver", "🥈", "30天"), ("gold", "🥇", "100天")], id: \.0) { item in
                    let earned = badges.contains { $0.type == item.0 }
                    VStack(spacing: 6) {
                        Text(item.1)
                            .font(.system(size: 48))
                            .opacity(earned ? 1 : 0.25)
                            .grayscale(earned ? 0 : 1)
                        Text(item.2)
                            .font(.system(size: 15, weight: earned ? .semibold : .regular))
                            .foregroundStyle(earned ? Color.ink : Color.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(20)
            .background(Color.card)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            DisclosureGroup(isExpanded: $showDirectionProgress) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(directions.filter { $0.totalMinutes > 0 || $0.todayPlanMinutes > 0 }) { dir in
                        directionRow(dir)
                    }
                }
                .padding(.top, 8)
            } label: {
                Text("一万小时进度")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.ink)
            }
        }
        .padding(.horizontal, 20)
    }

    private func directionRow(_ dir: Direction) -> some View {
        let hours = Double(dir.totalMinutes) / 60.0
        let pct = min(hours / 10000 * 100, 100)
        let isMain = dir.priority == 1

        return Button { selectedDirection = dir } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(dir.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.ink)
                    if isMain {
                        Text("主线")
                            .font(.system(size: 13))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accent)
                            .foregroundStyle(Color.paper)
                            .cornerRadius(4)
                    }
                    Spacer()
                    Text(formatHours(dir.totalMinutes))
                        .font(.system(size: 17, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(Color.ink)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4).fill(Color.lineSoft).frame(height: 8)
                        RoundedRectangle(cornerRadius: 4).fill(isMain ? Color.accent : Color.muted).frame(width: geo.size.width * pct / 100, height: 8)
                    }
                }
                .frame(height: 8)
                Text(String(format: "%.1f%%", pct))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
            }
        }
        .buttonStyle(.plain)
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}
