import SwiftUI

struct VerseCard: View {
    let text: String
    let reference: String
    let onRefresh: () -> Void
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if isLoading {
                Text("加载中...")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.muted)
            } else {
                Text("\u{201C}\(text)\u{201D}")
                    .font(.custom("Georgia", size: 14))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(4)
            }
            HStack {
                Text(reference)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
                Spacer()
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.muted)
                }
            }
        }
        .padding(.horizontal, AppSpacing.s)
        .padding(.vertical, 6)
    }
}
