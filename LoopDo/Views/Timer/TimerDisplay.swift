import SwiftUI

struct TimerDisplay: View {
    let status: TimerViewModel.TimerStatus
    let timeString: String
    let progress: Double

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.accent)
                    .frame(width: 10, height: 10)
                    .opacity(status == .running ? 1 : 0.5)
                    .modifier(PulseModifier(isActive: status == .running))
                Text(statusLabel)
                    .font(.system(size: 18))
                    .foregroundStyle(status == .running ? Color.accent : Color.muted)
            }
            Text(timeString)
                .font(.custom("Georgia", size: 96))
                .fontWeight(.bold)
                .monospacedDigit()
                .foregroundStyle(Color.ink)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.line)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.accent)
                        .frame(width: geo.size.width * progress, height: 4)
                        .animation(.easeOut(duration: 0.4), value: progress)
                }
            }
            .frame(width: 280, height: 4)
        }
    }

    private var statusLabel: String {
        switch status {
        case .running: "专注中"
        case .elapsed: "已到点"
        case .paused: "已暂停"
        case .rest: "休息中"
        case .idle: "投入"
        }
    }
}

struct PulseModifier: ViewModifier {
    let isActive: Bool
    @State private var opacity: Double = 1

    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .onAppear {
                guard isActive else { return }
                withAnimation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true)) {
                    opacity = 0.4
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true)) {
                        opacity = 0.4
                    }
                } else {
                    opacity = 1
                }
            }
    }
}
