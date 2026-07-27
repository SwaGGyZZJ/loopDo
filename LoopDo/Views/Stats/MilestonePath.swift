import SwiftUI

enum MilestoneCalculator {
    static func next(totalMinutes: Int) -> (targetHours: Int, gapMinutes: Int, label: String) {
        let currentHours = Double(totalMinutes) / 60
        let milestone: (Int, String)
        if currentHours < 10 {
            milestone = (10, "入门")
        } else if currentHours < 50 {
            milestone = (50, "上手")
        } else if currentHours < 100 {
            milestone = (100, "熟练")
        } else if currentHours < 1000 {
            milestone = (1000, "精通")
        } else if currentHours >= 10000 {
            milestone = (10000, "大师")
        } else {
            milestone = (Int(ceil(currentHours / 1000)) * 1000, "")
        }
        return (milestone.0, max(milestone.0 * 60 - totalMinutes, 0), milestone.1)
    }
}

struct MilestonePath: View {
    let totalMinutes: Int

    private var milestones: [(hours: Int, label: String)] {
        var ms: [(Int, String)] = [
            (10, "入门"), (50, "上手"), (100, "熟练"), (1000, "精通")
        ]
        for h in stride(from: 2000, through: 9000, by: 1000) {
            ms.append((h, ""))
        }
        ms.append((10000, "大师"))
        return ms
    }

    private var currentHours: Double { Double(totalMinutes) / 60.0 }

    private func nextMilestone() -> (target: Int, label: String, hours: Int) {
        let next = MilestoneCalculator.next(totalMinutes: totalMinutes)
        return (next.targetHours * 60, next.label, next.targetHours)
    }

    var body: some View {
        let m = nextMilestone()
        let gap = max(m.target - totalMinutes, 0)

        VStack(alignment: .leading, spacing: 10) {
            Text("里程碑路径")
                .font(.system(size: 17))
                .fontWeight(.semibold)
                .foregroundStyle(Color.ink)

            ForEach(milestones, id: \.hours) { ms in
                HStack(spacing: 10) {
                    let done = currentHours >= Double(ms.hours)
                    let current = m.hours == ms.hours && !done
                    ZStack {
                        Circle()
                            .fill(done ? Color.accent : Color.clear)
                            .frame(width: 20, height: 20)
                        Circle()
                            .stroke(current ? Color.accent : Color.line, lineWidth: 2)
                            .frame(width: 20, height: 20)
                        if done {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.paper)
                        }
                    }
                    Text("\(ms.hours)h\(ms.label.isEmpty ? "" : " · \(ms.label)")")
                        .font(.system(size: 16))
                        .strikethrough(done)
                        .foregroundStyle(done ? Color.muted : (current ? Color.ink : Color.muted))
                        .fontWeight(current ? .semibold : .regular)
                    if current {
                        Text("还差 \(formatHours(gap))")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.accent)
                    }
                }
            }
        }
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}
