import ActivityKit
import WidgetKit
import SwiftUI

@main
struct LoopDoLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroActivityAttributes.self) { context in
            LockScreenLiveActivityView(context: context)
                .padding(16)
                .activityBackgroundTint(Color(red: 0xFA/255, green: 0xF8/255, blue: 0xF4/255))
                .activitySystemActionForegroundColor(Color(red: 0xC4/255, green: 0x48/255, blue: 0x38/255))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.taskName.isEmpty ? "专注中" : context.state.taskName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 0x2C/255, green: 0x28/255, blue: 0x25/255))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(formatTime(context.state.remainingSeconds))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color(red: 0x2C/255, green: 0x28/255, blue: 0x25/255))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: progressValue(context))
                        .tint(Color(red: 0xC4/255, green: 0x48/255, blue: 0x38/255))
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(Color(red: 0xC4/255, green: 0x48/255, blue: 0x38/255))
            } compactTrailing: {
                Text(formatTime(context.state.remainingSeconds))
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            } minimal: {
                Text(formatTime(context.state.remainingSeconds))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = max(seconds, 0) / 60
        let s = max(seconds, 0) % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func progressValue(_ context: ActivityViewContext<PomodoroActivityAttributes>) -> Double {
        let total = context.attributes.durationMinutes * 60
        guard total > 0 else { return 0 }
        let elapsed = total - context.state.remainingSeconds
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }
}

struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<PomodoroActivityAttributes>

    private let ink = Color(red: 0x2C/255, green: 0x28/255, blue: 0x25/255)
    private let accent = Color(red: 0xC4/255, green: 0x48/255, blue: 0x38/255)
    private let muted = Color(red: 0xA8/255, green: 0xA3/255, blue: 0x9D/255)

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(context.state.taskName.isEmpty ? "专注中" : context.state.taskName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ink)
                    .lineLimit(1)
                if !context.state.directionName.isEmpty {
                    Text(context.state.directionName)
                        .font(.system(size: 13))
                        .foregroundStyle(muted)
                }
                Spacer()
                ProgressView(value: progressValue)
                    .tint(accent)
                    .frame(width: 120)
            }

            Spacer()

            VStack(spacing: 4) {
                Text(formatTime(context.state.remainingSeconds))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(ink)
                if context.state.isRunning {
                    Text("专注中")
                        .font(.system(size: 12))
                        .foregroundStyle(accent)
                }
            }
        }
    }

    private var progressValue: Double {
        let total = context.attributes.durationMinutes * 60
        guard total > 0 else { return 0 }
        let elapsed = total - context.state.remainingSeconds
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = max(seconds, 0) / 60
        let s = max(seconds, 0) % 60
        return String(format: "%02d:%02d", m, s)
    }
}
