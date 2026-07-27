import SwiftUI
import SwiftData

struct TimerView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @State private var viewModel = TimerViewModel()
    @State private var showReview = false
    @State private var showCompletion = false
    @State private var showSettings = false
    @State private var showAddTask = false
    @State private var completedDirection: Direction?
    @State private var completedMinutes = 0
    @Environment(\.scenePhase) private var scenePhase
    @Binding var selectedTab: Int
    @Binding var timerDirectionId: UUID?

    private var currentDirection: Direction? {
        let directionId = viewModel.status == .idle
            ? (timerDirectionId ?? viewModel.selectedDirectionId)
            : viewModel.selectedDirectionId
        if let id = directionId {
            return directions.first { $0.id == id }
        }
        return directions.first
    }

    private var runningTask: TaskItem? {
        if viewModel.status != .idle, let activeTaskId = viewModel.activeTaskId {
            return tasks.first { $0.id == activeTaskId }
        }
        return tasks.first { $0.status == "running" }
    }

    private var pendingTasks: [TaskItem] {
        tasks.filter { $0.status == "pending" }
    }

    private var doneTasks: [TaskItem] {
        tasks.filter { $0.status == "done" }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Focus timer")
                                .font(AppFont.micro)
                                .foregroundStyle(Color.muted)
                                .textCase(.uppercase)
                            Text("LoopDo")
                                .font(AppFont.h1)
                                .foregroundStyle(Color.ink)
                        }
                        Spacer()
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape")
                                .font(.system(size: 18))
                                .foregroundStyle(Color.muted)
                        }
                    }
                    .padding(.horizontal, 18)

                    TimerDisplay(
                        status: viewModel.status,
                        timeString: viewModel.formattedTime(),
                        progress: viewModel.progress()
                    )
                    .padding(.vertical, 20)

                    if viewModel.status == .rest {
                        Text("休息中 · \(viewModel.restRemainingSeconds / 60):\(String(format: "%02d", viewModel.restRemainingSeconds % 60))")
                            .font(AppFont.body)
                            .foregroundStyle(Color.accent)
                            .padding(.vertical, 8)
                    }

                    if let task = runningTask {
                        runningTaskCard(task)
                    } else if viewModel.status == .running || viewModel.status == .paused {
                        VStack(spacing: 4) {
                            Text("专注中")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.ink)
                            if let dir = currentDirection {
                                Text(dir.name)
                                    .font(AppFont.caption)
                                    .foregroundStyle(Color.muted)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(Color.accentBg)
                        .cornerRadius(12)
                        .padding(.horizontal, 18)
                    }

                    if viewModel.status == .idle {
                        taskListSection
                    }

                    if viewModel.status == .idle && runningTask != nil {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach([5, 10, 15, 25, 45], id: \.self) { minutes in
                                    Button {
                                        viewModel.reset(minutes: minutes)
                                    } label: {
                                        Text("\(minutes)m")
                                            .font(AppFont.body)
                                            .fontWeight(.semibold)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 12)
                                            .background(viewModel.durationMinutes == minutes ? Color.accent : Color.lineSoft)
                                            .foregroundStyle(viewModel.durationMinutes == minutes ? Color.paper : Color.ink)
                                            .cornerRadius(8)
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }

                    if viewModel.status != .idle || runningTask != nil {
                        Button {
                            handleStartPause()
                        } label: {
                            Text(viewModel.startButtonTitle())
                                .font(.system(size: 18))
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.ink)
                                .foregroundStyle(Color.paper)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal, 18)

                        if viewModel.status == .running || viewModel.status == .paused {
                            Button {
                                if viewModel.status == .running {
                                    viewModel.pause()
                                }
                                showReview = true
                            } label: {
                                Text("结束复盘")
                                    .font(AppFont.caption)
                                    .foregroundStyle(Color.accent)
                            }
                            .padding(.top, 4)
                        }
                    }

                    if viewModel.status == .elapsed {
                        pendingReviewCard
                    }

                }
                .padding(.vertical, 18)
            }
            .background(Color.paper)
            .navigationTitle("")
            .sheet(isPresented: $showReview) {
                if let dir = currentDirection {
                    let elapsed = viewModel.actualElapsedMinutes
                    ReviewSheet(
                        direction: dir,
                        durationMinutes: viewModel.durationMinutes,
                        actualMinutes: elapsed,
                        sessionId: viewModel.activeSessionId,
                        taskId: viewModel.activeTaskId
                    ) {
                        completedDirection = dir
                        completedMinutes = elapsed
                        viewModel.reset(minutes: viewModel.durationMinutes)
                    }
                }
            }
            .sheet(isPresented: $showCompletion, onDismiss: {
                completedDirection = nil
            }) {
                if let direction = completedDirection {
                    FocusCompletionSheet(direction: direction, minutes: completedMinutes) {
                        viewModel.startRest()
                    }
                }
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
            .onAppear {
                #if DEBUG
                if ProcessInfo.processInfo.environment["LOOPDO_SHOW_FOCUS_COMPLETION"] == "1",
                   let direction = directions.first {
                    viewModel.reset(minutes: 25)
                    direction.totalMinutes = max(direction.totalMinutes, 25)
                    completedDirection = direction
                    completedMinutes = 25
                    showCompletion = true
                } else {
                    if ProcessInfo.processInfo.environment["LOOPDO_SEED_ELAPSED_TIMER"] == "1",
                       let directionId = directions.first?.id {
                        viewModel.seedElapsedSession(directionId: directionId)
                    }
                    recoverTimer()
                }
                #else
                recoverTimer()
                #endif
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    recoverTimer()
                } else {
                    viewModel.syncWithClock(playFeedback: false)
                }
            }
            .onChange(of: viewModel.status) { _, newStatus in
                if newStatus == .elapsed {
                    showReview = true
                }
            }
            .onChange(of: showReview) { _, isShowing in
                if !isShowing, completedDirection != nil {
                    showCompletion = true
                }
            }
        }
    }

    private func runningTaskCard(_ task: TaskItem) -> some View {
        VStack(spacing: 4) {
            Text(task.text)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.ink)
            if let dir = task.direction {
                Text("\(dir.name) · 本任务累计 \(formatHours(task.accumulatedMinutes)) · 方向累计 \(formatHours(dir.totalMinutes))")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.accentBg)
        .cornerRadius(12)
        .padding(.horizontal, 18)
    }

    private var taskListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("今日任务")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.ink)
                Spacer()
                Button { showAddTask = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(Color.accent)
                }
            }
            .padding(.horizontal, 18)

            if pendingTasks.isEmpty && doneTasks.isEmpty {
                Text("点右上角 + 添加任务")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
            }

            ForEach(pendingTasks) { task in
                taskRow(task)
            }

            if !doneTasks.isEmpty {
                ForEach(doneTasks) { task in
                    taskRow(task)
                }
            }
        }
    }

    private func taskRow(_ task: TaskItem) -> some View {
        HStack(spacing: 12) {
            Button {
                toggleTaskDone(task)
            } label: {
                Image(systemName: task.status == "done" ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(task.status == "done" ? Color.accent : Color.muted)
            }
            .buttonStyle(.plain)

            Button {
                selectTask(task)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.text)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(task.status == "done" ? Color.muted : Color.ink)
                        .strikethrough(task.status == "done")
                    HStack(spacing: 6) {
                        if let dir = task.direction {
                            Text(dir.name)
                                .font(.system(size: 14))
                                .foregroundStyle(Color.accent)
                        }
                        if task.accumulatedMinutes > 0 {
                            Text("· 已投入 \(formatHours(task.accumulatedMinutes))")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.muted)
                        }
                    }
                }
                Spacer()
                if task.status == "pending" {
                    Image(systemName: "play.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.accent)
                } else if task.status == "running" {
                    Image(systemName: "timer")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.accent)
                }
            }
            .buttonStyle(.plain)
            .disabled(task.status == "done")
        }
        .padding(14)
        .background(task.status == "running" ? Color.accentBg : Color.card)
        .cornerRadius(12)
        .opacity(task.status == "done" ? 0.5 : 1)
        .padding(.horizontal, 18)
    }

    private func toggleTaskDone(_ task: TaskItem) {
        if task.status == "done" {
            task.status = "pending"
            task.completedAt = nil
        } else {
            if task.status == "running" {
                task.status = "done"
            } else {
                task.status = "done"
            }
            task.completedAt = Date()
        }
        try? context.save()
    }

    private var pendingReviewCard: some View {
        VStack(spacing: 10) {
            Label("这轮已经完成", systemImage: "checkmark.circle.fill")
                .font(AppFont.h3)
                .foregroundStyle(Color.accent)
            Text(viewModel.restoredPendingReview ? "已为你恢复待复盘记录" : "完成复盘后才会计入方向投入和里程碑")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
            Button {
                showReview = true
            } label: {
                Text("完成复盘并计入里程碑")
                    .font(AppFont.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(8)
            }
        }
        .padding(18)
        .background(Color.accentBg)
        .cornerRadius(12)
        .padding(.horizontal, 18)
    }

    private func selectTask(_ task: TaskItem) {
        guard viewModel.status == .idle else { return }
        for t in tasks where t.status == "running" { t.status = "pending" }
        task.status = "running"
        task.completedAt = nil
        timerDirectionId = task.direction?.id
        viewModel.selectedDirectionId = task.direction?.id
        try? context.save()
    }

    private func handleStartPause() {
        if viewModel.status == .running {
            viewModel.pause()
        } else if viewModel.status == .elapsed {
            showReview = true
        } else if viewModel.status == .rest {
            viewModel.skipRest()
        } else {
            NotificationService.requestPermission()
            viewModel.selectedDirectionId = currentDirection?.id
            viewModel.activeTaskId = runningTask?.id
            viewModel.start(direction: currentDirection)
        }
    }

    private func recoverTimer() {
        viewModel.syncWithClock(playFeedback: false)
        if timerDirectionId == nil {
            timerDirectionId = viewModel.selectedDirectionId
        }
        if viewModel.status == .elapsed {
            showReview = true
        }
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}

private struct FocusCompletionSheet: View {
    @Environment(\.dismiss) private var dismiss
    let direction: Direction
    let minutes: Int
    let onStartRest: () -> Void

    private var milestone: (targetHours: Int, gapMinutes: Int, label: String) {
        MilestoneCalculator.next(totalMinutes: direction.totalMinutes)
    }

    var body: some View {
        VStack(spacing: AppSpacing.l) {
            Image(systemName: "flag.checkered.circle.fill")
                .font(.system(size: 54))
                .foregroundStyle(Color.accent)
                .accessibilityHidden(true)

            VStack(spacing: AppSpacing.xs) {
                Text("已计入里程碑")
                    .font(AppFont.h2)
                    .foregroundStyle(Color.ink)
                Text("\(direction.name) +\(minutes) 分钟")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.accent)
                Text("方向累计 \(formatDuration(direction.totalMinutes))")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }

            VStack(alignment: .leading, spacing: AppSpacing.s) {
                HStack {
                    Text("下一里程碑")
                        .font(.system(size: 17, weight: .semibold))
                    Spacer()
                    Text("\(milestone.targetHours)h\(milestone.label.isEmpty ? "" : " · \(milestone.label)")")
                        .foregroundStyle(Color.accent)
                }
                ProgressView(
                    value: min(
                        Double(direction.totalMinutes) / Double(max(milestone.targetHours * 60, 1)),
                        1
                    )
                )
                .tint(Color.accent)
                Text(milestone.gapMinutes == 0 ? "里程碑已达成" : "还差 \(formatDuration(milestone.gapMinutes))")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }
            .padding(AppSpacing.m)
            .background(Color.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            Button {
                onStartRest()
                dismiss()
            } label: {
                Text("开始 5 分钟休息")
                    .font(AppFont.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(10)
            }

            Button("稍后") { dismiss() }
                .font(AppFont.body)
                .foregroundStyle(Color.muted)
                .frame(minHeight: 44)
        }
        .padding(AppSpacing.l)
        .background(Color.paper)
        .presentationDetents([.medium, .large])
    }

    private func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) 分钟" }
        let hours = minutes / 60
        let remainder = minutes % 60
        return remainder == 0 ? "\(hours) 小时" : "\(hours) 小时 \(remainder) 分钟"
    }
}

#Preview {
    @State var previewDirectionId: UUID? = nil
    @State var previewTab = 0
    return TimerView(selectedTab: $previewTab, timerDirectionId: $previewDirectionId)
        .modelContainer(for: [Direction.self, PomodoroRecord.self, TaskItem.self, JournalEntry.self, Note.self, Interruption.self, AppSettings.self])
}
