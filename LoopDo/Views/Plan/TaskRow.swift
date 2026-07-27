import SwiftUI

struct TaskRow: View {
    let task: TaskItem
    let directionName: String
    let onTap: () -> Void
    let onDirectionTap: () -> Void
    let onToggleDone: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                Button(action: onToggleDone) {
                    Image(systemName: task.status == "done" ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundStyle(task.status == "done" ? Color.accent : Color.muted)
                }
                .buttonStyle(.plain)

                Button(action: onTap) {
                    Text(task.text)
                        .font(.system(size: 17))
                        .foregroundStyle(Color.ink)
                        .strikethrough(task.status == "done")
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: onDirectionTap) {
                    Text(directionName)
                        .font(.system(size: 13))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(task.status == "running" ? Color.accent : Color.lineSoft)
                        .foregroundStyle(task.status == "running" ? Color.paper : Color.muted)
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)
            }

            HStack {
                Spacer().frame(width: 32)
                if task.accumulatedMinutes > 0 {
                    Text("已投入 \(task.accumulatedMinutes)m")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.muted)
                }
                if task.status == "running" {
                    Text("● 专注中")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.accent)
                } else if task.status == "done" {
                    Text("✓ 完成")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.muted)
                } else {
                    Text("点击开始")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.muted)
                }
                Spacer()
            }
        }
        .padding(12)
        .background(task.status == "running" ? Color.accentBg : Color.lineSoft)
        .cornerRadius(10)
        .opacity(task.status == "done" ? 0.5 : 1)
    }
}
