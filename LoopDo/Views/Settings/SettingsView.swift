import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query private var allRecords: [PomodoroRecord]
    @Query private var allTasks: [TaskItem]
    @Query private var allJournals: [JournalEntry]
    @Query private var allInterruptions: [Interruption]
    @Query private var allContracts: [StudyContract]
    @State private var showResetAlert = false
    @State private var showAddDirection = false
    @State private var editingDirection: Direction?
    @State private var directionToDelete: Direction?
    @State private var confirmDelete1 = false
    @State private var confirmDelete2 = false

    var body: some View {
        NavigationStack {
            Form {
                Section("方向管理") {
                    ForEach(directions) { dir in
                        Button {
                            editingDirection = dir
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(dir.name)
                                        .font(.system(size: 17))
                                        .foregroundStyle(Color.ink)
                                    Text(dir.goal)
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.muted)
                                }
                                Spacer()
                                Text(formatHours(dir.totalMinutes))
                                    .font(.system(size: 15))
                                    .foregroundStyle(Color.muted)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        if let index = indexSet.first {
                            directionToDelete = directions[index]
                            confirmDelete1 = true
                        }
                    }

                    Button {
                        showAddDirection = true
                    } label: {
                        Label("添加方向", systemImage: "plus")
                    }
                }

                Section("数据") {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Text("重置为示例数据")
                    }
                }

                Section("关于") {
                    LabeledContent("版本", value: "1.0.0")
                    LabeledContent("设计理念", value: "时间投资可视化 + 精神支持")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .alert("确认重置？", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("重置", role: .destructive) { resetData() }
            } message: {
                Text("将清空所有记录并恢复初始方向数据")
            }
            .alert("删除方向？", isPresented: $confirmDelete1) {
                Button("取消", role: .cancel) { directionToDelete = nil }
                Button("继续", role: .destructive) {
                    if directionToDelete != nil {
                        confirmDelete2 = true
                    }
                }
            } message: {
                if let dir = directionToDelete {
                    Text("删除「\(dir.name)」将同时删除该方向下的所有番茄记录和打卡数据。此操作不可撤销。\n\n再次确认要删除吗？")
                }
            }
            .alert("再次确认删除", isPresented: $confirmDelete2) {
                Button("取消", role: .cancel) { directionToDelete = nil }
                Button("确认删除", role: .destructive) {
                    if let dir = directionToDelete {
                        let dirRecords = allRecords.filter { $0.direction?.id == dir.id }
                        for r in dirRecords { context.delete(r) }
                        context.delete(dir)
                        try? context.save()
                    }
                    directionToDelete = nil
                }
            } message: {
                if let dir = directionToDelete {
                    Text("「\(dir.name)」及其所有数据将被永久删除，无法恢复。")
                }
            }
            .sheet(isPresented: $showAddDirection) {
                DirectionEditSheet()
            }
            .sheet(item: $editingDirection) { dir in
                DirectionEditSheet(direction: dir)
            }
        }
    }

    private func resetData() {
        for r in allRecords { context.delete(r) }
        for t in allTasks { context.delete(t) }
        for j in allJournals { context.delete(j) }
        for i in allInterruptions { context.delete(i) }
        for contract in allContracts { context.delete(contract) }
        for d in directions { context.delete(d) }
        try? context.save()
        TimerViewModel.clearPersistedSession()
        DirectionSeed.seedIfNeeded(in: context)
        dismiss()
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}

struct DirectionEditSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Direction.priority) private var directions: [Direction]
    var direction: Direction?

    @State private var name = ""
    @State private var goal = ""
    @State private var todayPlanMinutes = 30
    @State private var priority = 5

    init(direction: Direction? = nil) {
        self.direction = direction
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("方向信息") {
                    TextField("名称", text: $name, prompt: Text("如：英语"))
                    TextField("目标", text: $goal, prompt: Text("如：能在真实工作里自然开口"))
                }

                Section("今日计划") {
                    Stepper("\(todayPlanMinutes) 分钟", value: $todayPlanMinutes, in: 0...480, step: 5)
                }

                Section("优先级") {
                    Stepper("优先级 \(priority)", value: $priority, in: 1...10)
                }
            }
            .navigationTitle(direction == nil ? "添加方向" : "编辑方向")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save() }
                        .disabled(name.isEmpty)
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                if let dir = direction {
                    name = dir.name
                    goal = dir.goal
                    todayPlanMinutes = dir.todayPlanMinutes
                    priority = dir.priority
                }
            }
        }
    }

    private func save() {
        if let dir = direction {
            dir.name = name
            dir.goal = goal
            dir.todayPlanMinutes = todayPlanMinutes
            dir.priority = priority
        } else {
            let dir = Direction(name: name, goal: goal, todayPlanMinutes: todayPlanMinutes, priority: priority)
            context.insert(dir)
        }
        try? context.save()
        dismiss()
    }
}
