import SwiftUI
import SwiftData

struct ReviewSheet: View {
    let direction: Direction
    let durationMinutes: Int
    let actualMinutes: Int
    let sessionId: UUID?
    let taskId: UUID?
    let onSave: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var selectedStatus = "有产出"
    @State private var note = ""
    @State private var nextAction: String
    @State private var isEditingNext = false
    @State private var nextInput = ""
    @State private var saveError = false

    let statuses = ["有产出", "有点卡", "被打断"]

    init(direction: Direction, durationMinutes: Int, actualMinutes: Int, sessionId: UUID?, taskId: UUID?, onSave: @escaping () -> Void) {
        self.direction = direction
        self.durationMinutes = durationMinutes
        self.actualMinutes = actualMinutes
        self.sessionId = sessionId
        self.taskId = taskId
        self.onSave = onSave
        _nextAction = State(initialValue: "继续\(direction.name) \(durationMinutes) 分钟")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s) {
                Capsule()
                    .fill(Color.line)
                    .frame(width: 36, height: 4)
                    .padding(.top, AppSpacing.xs)
                    .frame(maxWidth: .infinity)

            HStack {
                Text("这轮怎么样？")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.ink)
                Spacer()
                Text("\(direction.name) · 实际 \(actualMinutes)m")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }

            Text("产出如何")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
                ViewThatFits {
                    HStack(spacing: AppSpacing.xs) {
                        statusButtons
                    }
                    VStack(spacing: AppSpacing.xs) {
                        statusButtons
                    }
                }

            Text("一句话备注（可选）")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            TextField("写完了一个功能", text: $note)
                .font(AppFont.body)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))

            Text("下一轮")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            HStack {
                if isEditingNext {
                    TextField("下一轮", text: $nextInput)
                        .font(AppFont.body)
                } else {
                    Text(nextAction)
                        .font(AppFont.body)
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                Button {
                    if isEditingNext {
                        nextAction = nextInput.isEmpty ? nextAction : nextInput
                        isEditingNext = false
                    } else {
                        nextInput = nextAction
                        isEditingNext = true
                    }
                } label: {
                    Text(isEditingNext ? "完成" : "编辑")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.accent)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.lineSoft)
            .cornerRadius(8)

            Button {
                saveReview()
            } label: {
                Text("保存")
                    .font(AppFont.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(8)
            }

            Button {
                dismiss()
            } label: {
                Text("取消")
                    .font(AppFont.body)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundStyle(Color.muted)
            }
            }
            .padding(.horizontal, AppSpacing.m)
            .padding(.bottom, AppSpacing.l)
        }
        .background(Color.paper)
        .presentationDetents([.medium, .large])
        .alert("暂时无法保存", isPresented: $saveError) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("本轮仍会保留为待复盘，请稍后再试。")
        }
    }

    @ViewBuilder
    private var statusButtons: some View {
        ForEach(statuses, id: \.self) { status in
            Button {
                selectedStatus = status
            } label: {
                Text(status)
                    .font(.system(size: 16))
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(selectedStatus == status ? Color.accent : Color.clear)
                    .foregroundStyle(selectedStatus == status ? Color.paper : Color.ink)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(selectedStatus == status ? Color.accent : Color.line, lineWidth: 1)
                    )
                    .cornerRadius(8)
            }
        }
    }

    private func saveReview() {
        let existingRecords: [PomodoroRecord]
        do {
            existingRecords = try context.fetch(FetchDescriptor<PomodoroRecord>())
        } catch {
            saveError = true
            return
        }
        if let sessionId, existingRecords.contains(where: { $0.sessionId == sessionId }) {
            onSave()
            dismiss()
            return
        }

        let record = PomodoroRecord(
            direction: direction,
            minutes: actualMinutes,
            completed: selectedStatus,
            blocked: selectedStatus != "有产出",
            blocker: note,
            nextAction: nextAction,
            sessionId: sessionId
        )
        context.insert(record)
        direction.totalMinutes += actualMinutes

        let allTasks = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
        if let taskId, let task = allTasks.first(where: { $0.id == taskId }) {
            task.accumulatedMinutes += actualMinutes
            task.pomodoroRecord = record
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            saveError = true
            return
        }
        CheckInService.checkAutoCheckIns(direction: direction, context: context)
        CheckInService.scheduleEncouragementNotifications(context: context)
        onSave()
        dismiss()
    }
}
