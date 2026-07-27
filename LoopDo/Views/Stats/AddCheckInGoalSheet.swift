import SwiftUI
import SwiftData

struct AddCheckInGoalSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @State private var title = ""
    @State private var selectedDirectionId: UUID?
    @State private var targetMinutes = 30
    @State private var points = 10

    var body: some View {
        NavigationStack {
            Form {
                Section("打卡目标") {
                    TextField("目标名称", text: $title, prompt: Text("如：编程30分钟"))
                }

                Section("方向") {
                    Picker("方向", selection: Binding(
                        get: { selectedDirectionId ?? directions.first?.id ?? UUID() },
                        set: { selectedDirectionId = $0 }
                    )) {
                        ForEach(directions) { dir in
                            Text(dir.name).tag(dir.id)
                        }
                    }
                }

                Section("每日时长门槛") {
                    Stepper("\(targetMinutes) 分钟", value: $targetMinutes, in: 5...120, step: 5)
                }

                Section("每次积分") {
                    Stepper("\(points) 分", value: $points, in: 5...100, step: 5)
                }
            }
            .navigationTitle("添加打卡目标")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("添加") { save() }
                        .disabled(title.isEmpty)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let dir = directions.first { $0.id == selectedDirectionId } ?? directions.first
        let goal = CheckInGoal(direction: dir, title: title, targetMinutes: targetMinutes, points: points)
        context.insert(goal)
        try? context.save()
        dismiss()
    }
}

struct AddRewardSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var cost = 200

    var body: some View {
        NavigationStack {
            Form {
                Section("奖品") {
                    TextField("奖品名称", text: $title, prompt: Text("如：看一部电影"))
                }

                Section("所需积分") {
                    Stepper("\(cost) 积分", value: $cost, in: 50...5000, step: 50)
                }
            }
            .navigationTitle("添加奖品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("添加") { save() }
                        .disabled(title.isEmpty)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let reward = Reward(title: title, cost: cost)
        context.insert(reward)
        try? context.save()
        dismiss()
    }
}
