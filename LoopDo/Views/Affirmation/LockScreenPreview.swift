import SwiftUI

struct LockScreenPreview: View {
    let affirmation: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack {
                Spacer()
                Text(timeString)
                    .font(.system(size: 72, weight: .light))
                    .foregroundStyle(Color.white)
                Text(dateString)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.white.opacity(0.7))
                Spacer()
                VStack(spacing: 8) {
                    Text(affirmation)
                        .font(.custom("Georgia", size: 18))
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    Text("LoopDo")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.5))
                }
                .padding(.bottom, 100)
                Spacer()
                Button("关闭") { dismiss() }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.white.opacity(0.6))
                    .padding(.bottom, 40)
            }
        }
    }

    private var timeString: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm"
        return fmt.string(from: Date())
    }

    private var dateString: String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "M月d日 EEEE"
        return fmt.string(from: Date())
    }
}
