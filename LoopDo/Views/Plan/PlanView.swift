import SwiftUI
import SwiftData

struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @Query(sort: \Interruption.createdAt, order: .reverse) private var interruptions: [Interruption]
    @Query(sort: \StudyContract.createdAt, order: .reverse) private var contracts: [StudyContract]
    @State private var showAddTask = false
    @State private var interruptionText = ""
    @State private var showInterruptions = false
    @State private var showSettings = false
    @State private var showStudyContracts = false
    @Binding var selectedTab: Int
    @Binding var timerDirectionId: UUID?

    var body: some View {
        NavigationStack {
            List {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Plan")
                            .font(AppFont.micro)
                            .foregroundStyle(Color.muted)
                            .textCase(.uppercase)
                        Text("今天做什么")
                            .font(AppFont.h2)
                            .foregroundStyle(Color.ink)
                        Text(dateString)
                            .font(AppFont.caption)
                            .foregroundStyle(Color.muted)
                    }
                    Spacer()
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 18))
                            .foregroundStyle(Color.muted)
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                NavigationLink {
                    StudyContractListView()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "person.2.badge.checkmark")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.accent)
                            .frame(width: 44, height: 44)
                            .background(Color.accentBg)
                            .clipShape(Circle())
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("共学契约")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Color.ink)
                            Text(contractSummary)
                                .font(AppFont.caption)
                                .foregroundStyle(Color.muted)
                                .lineLimit(2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.muted)
                            .accessibilityHidden(true)
                    }
                    .padding(14)
                    .background(Color.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .accessibilityHint("查看或创建与朋友共同确认的学习契约")

                ForEach(tasks) { task in
                    TaskRow(
                        task: task,
                        directionName: task.direction?.name ?? "",
                        onTap: { handleTaskTap(task) },
                        onDirectionTap: { handleDirectionTap(task) },
                        onToggleDone: { toggleDone(task) }
                    )
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            context.delete(task)
                            try? context.save()
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                DisclosureGroup(isExpanded: $showInterruptions) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            TextField("先记下来，不打断当前番茄钟", text: $interruptionText)
                                .font(AppFont.body)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color.lineSoft)
                                .cornerRadius(8)
                            Button("添加") {
                                addInterruption()
                            }
                            .font(.system(size: 17))
                            .foregroundStyle(Color.accent)
                        }
                        ForEach(interruptions) { item in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.text)
                                    .font(.system(size: 17))
                                    .foregroundStyle(Color.ink)
                                Text(item.direction?.name ?? "LoopDo")
                                    .font(.system(size: 15))
                                    .foregroundStyle(Color.muted)
                            }
                            .padding(.vertical, 4)
                        }
                        if !interruptions.isEmpty {
                            Button("清空干扰收集箱") {
                                for item in interruptions { context.delete(item) }
                                try? context.save()
                            }
                            .font(.system(size: 16))
                            .foregroundStyle(Color.accent)
                        }
                    }
                    .padding(.top, 8)
                } label: {
                    Text("干扰收集")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.muted)
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("")
            .navigationDestination(isPresented: $showStudyContracts) {
                StudyContractListView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskSheet(directions: directions) { text, direction in
                    let task = TaskItem(text: text, direction: direction)
                    context.insert(task)
                    try? context.save()
                }
            }
            .overlay(alignment: .bottomTrailing) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        showAddTask = true
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .medium))
                        .frame(width: 56, height: 56)
                        .background(Color.accent)
                        .foregroundStyle(Color.paper)
                        .clipShape(Circle())
                        .shadow(color: Color.accent.opacity(0.3), radius: 8, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .onAppear {
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("-openStudyContracts") ||
                    ProcessInfo.processInfo.environment["LOOPDO_OPEN_STUDY_CONTRACTS"] == "1" {
                    showStudyContracts = true
                }
                #endif
            }
        }
    }

    private var dateString: String {
        let now = Date()
        let cal = Calendar.current
        return "\(cal.component(.month, from: now))月\(cal.component(.day, from: now))日 · \(tasks.count) 项计划"
    }

    private var contractSummary: String {
        let open = contracts.filter { ![.fulfilled, .cancelled].contains($0.status) }
        if open.isEmpty {
            return "和朋友约定目标、验收、奖励与未完成补偿"
        }
        return "\(open.count) 份进行中 · \(open.first?.status.title ?? "")"
    }

    private func handleTaskTap(_ task: TaskItem) {
        guard task.status != "running" else { return }
        for t in tasks where t.status == "running" { t.status = "pending" }
        task.status = "running"
        task.completedAt = nil
        timerDirectionId = task.direction?.id
        try? context.save()
        selectedTab = 0
    }

    private func toggleDone(_ task: TaskItem) {
        if task.status == "done" {
            task.status = "pending"
            task.completedAt = nil
        } else {
            if task.status == "running" {
                for t in tasks where t.id == task.id { t.status = "done" }
            } else {
                task.status = "done"
            }
            task.completedAt = Date()
        }
        try? context.save()
    }

    private func handleDirectionTap(_ task: TaskItem) {
        guard !directions.isEmpty else { return }
        if let currentDir = task.direction,
            let idx = directions.firstIndex(where: { $0.id == currentDir.id }) {
            task.direction = directions[(idx + 1) % directions.count]
        } else {
            task.direction = directions.first
        }
        try? context.save()
    }

    private func addInterruption() {
        let text = interruptionText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        let item = Interruption(text: String(text.prefix(120)))
        context.insert(item)
        interruptionText = ""
        try? context.save()
    }
}

struct AddTaskSheet: View {
    let directions: [Direction]
    let onSave: (String, Direction?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var taskText = ""
    @State private var selectedDirectionId: UUID?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                TextField("要做什么？", text: $taskText)
                    .font(.system(size: 20))
                    .padding(16)
                    .background(Color.lineSoft)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("选择方向")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.ink)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(directions) { dir in
                                let isSelected = dir.id == selectedDirectionId
                                Button {
                                    selectedDirectionId = dir.id
                                } label: {
                                    Text(dir.name)
                                        .font(.system(size: 16, weight: isSelected ? .bold : .medium))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(isSelected ? Color.accent : Color.lineSoft)
                                        .foregroundStyle(isSelected ? Color.paper : Color.ink)
                                        .cornerRadius(20)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)

                Spacer()

                Button {
                    let dir = directions.first { $0.id == selectedDirectionId } ?? directions.first
                    onSave(String(taskText.prefix(200)), dir)
                    dismiss()
                } label: {
                    Text("添加")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(taskText.isEmpty ? Color.lineSoft : Color.ink)
                        .foregroundStyle(taskText.isEmpty ? Color.muted : Color.paper)
                        .cornerRadius(12)
                }
                .disabled(taskText.isEmpty)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(Color.paper)
            .navigationTitle("添加任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear {
                selectedDirectionId = directions.first?.id
            }
        }
    }
}
