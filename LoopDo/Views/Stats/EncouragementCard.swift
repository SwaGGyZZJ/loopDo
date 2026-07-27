import SwiftUI
import SwiftData

struct EncouragementCard: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var goals: [CheckInGoal]
    @Query private var settings: [AppSettings]

    private var settingsRecord: AppSettings {
        settings.first ?? AppSettings.current(in: context)
    }

    private var pendingGoals: [CheckInGoal] {
        let today = CheckInService.todayKey()
        return goals.filter { $0.isActive && $0.lastCheckInDate != today }
    }

    private var allDone: Bool {
        !goals.filter(\.isActive).isEmpty && pendingGoals.isEmpty
    }

    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color.line)
                .frame(width: 36, height: 4)
                .padding(.top, 8)

            if allDone {
                Text("🎉")
                    .font(.system(size: 48))
                Text("今日打卡全部完成！")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.ink)
                Text("获得 \(settingsRecord.totalPoints) 积分")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            } else if pendingGoals.isEmpty {
                Text("还没有打卡目标")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.ink)
                Text("去投入页添加一个打卡目标吧")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            } else {
                Text("🔥")
                    .font(.system(size: 40))
                Text("还差一点就完成打卡")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.ink)

                VStack(spacing: 6) {
                    ForEach(pendingGoals) { goal in
                        HStack {
                            Circle()
                                .stroke(Color.line, lineWidth: 2)
                                .frame(width: 24, height: 24)
                            Text(goal.title)
                                .font(.system(size: 16))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text("\(goal.points)分")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.muted)
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            Button {
                settingsRecord.lastEncouragementDate = CheckInService.todayKey()
                try? context.save()
                dismiss()
            } label: {
                Text(allDone ? "收下" : "去专注")
                    .font(.system(size: 18))
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
        .background(Color.paper)
        .presentationDetents([.medium])
    }
}
