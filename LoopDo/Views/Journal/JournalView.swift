import SwiftUI
import SwiftData
import PencilKit

struct JournalView: View {
    @Environment(\.modelContext) private var context
    @Query private var allJournals: [JournalEntry]
    @State private var currentDate = Date()
    @State private var verseLoading = false
    @State private var showSettings = false
    @State private var showShareImage = false

    private var dateKey: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: currentDate)
    }

    private var journal: JournalEntry {
        if let existing = allJournals.first(where: { $0.dateKey == dateKey }) {
            return existing
        }
        let j = JournalEntry(dateKey: dateKey)
        context.insert(j)
        try? context.save()
        return j
    }

    private let moods: [(key: String, emoji: String, label: String)] = [
        ("grateful", "🙏", "感恩"), ("calm", "😐", "平静"), ("low", "😔", "低落"), ("anxious", "😤", "焦躁")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Button("‹") { currentDate = currentDate.addingTimeInterval(-86400) }
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.muted)
                    Text(formattedDate)
                        .font(.custom("Georgia", size: 24))
                        .foregroundStyle(Color.ink)
                    Button("›") { currentDate = currentDate.addingTimeInterval(86400) }
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.muted)
                    Spacer()
                    Button { showShareImage = true } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18))
                            .foregroundStyle(Color.accent)
                    }
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 18))
                            .foregroundStyle(Color.muted)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 8)

                ScrollView {
                    VStack(spacing: 16) {
                        moodSelector

                        verseBlock

                        canvasBlock
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .background(Color.paper)
            .navigationTitle("")
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showShareImage) {
                ShareImageView(journal: journal, dateText: formattedDate, moodEmoji: moods.first(where: { $0.key == journal.mood })?.emoji ?? "")
            }
            .task {
                if journal.verseText.isEmpty {
                    await fetchVerse()
                }
            }
        }
    }

    private var moodSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(moods, id: \.key) { mood in
                    Button {
                        journal.mood = mood.key
                        try? context.save()
                    } label: {
                        Text(mood.emoji)
                            .font(.system(size: 24))
                            .frame(width: 44, height: 44)
                            .background(journal.mood == mood.key ? Color.accentBg : Color.clear)
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var verseBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            if verseLoading {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("获取今日语录...")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.muted)
                }
            } else if !journal.verseText.isEmpty {
                Text("\u{201C}\(journal.verseText)\u{201D}")
                    .font(.custom("Georgia", size: 18))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !journal.verseText.isEmpty && !verseLoading {
                HStack {
                    Spacer()
                    Button { Task { await fetchVerse() } } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.muted)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var canvasBlock: some View {
        CanvasView(drawing: Binding(
            get: { journal.strokeData },
            set: { journal.strokeData = $0; journal.updatedAt = Date(); try? context.save() }
        ))
        .frame(height: 320)
    }

    private var formattedDate: String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "M月d日"
        return fmt.string(from: currentDate)
    }

    @MainActor
    private func fetchVerse() async {
        if journal.verseText.isEmpty { verseLoading = true }
        let result = await QuoteService.shared.getQuote(mood: journal.mood)
        journal.verseText = result.text
        journal.verseBook = 0
        journal.verseChapter = 0
        journal.verseNumber = 0
        try? context.save()
        verseLoading = false
        if let defaults = UserDefaults(suiteName: "group.com.loopdo") {
            defaults.set(result.text, forKey: "dailyQuote")
        }
    }
}

struct ShareImageView: View {
    let journal: JournalEntry
    let dateText: String
    let moodEmoji: String
    @Environment(\.dismiss) private var dismiss
    @State private var savedImage: UIImage?
    @State private var showSaved = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    shareCard

                    if let image = savedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 240)
                            .cornerRadius(12)
                    }

                    Button {
                        renderImage()
                    } label: {
                        Label("生成图片", systemImage: "photo.on.rectangle")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.ink)
                            .foregroundStyle(Color.paper)
                            .cornerRadius(12)
                    }

                    if let image = savedImage {
                        ShareLink(item: Image(uiImage: image), preview: SharePreview("LoopDo 日记")) {
                            Label("分享到朋友圈", systemImage: "square.and.arrow.up")
                                .font(.system(size: 18, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.accent)
                                .foregroundStyle(Color.paper)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            .background(Color.paper)
            .navigationTitle("分享卡片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .alert("已生成", isPresented: $showSaved) {
                Button("好的") {}
            } message: {
                Text("图片已生成，点击分享按钮发送")
            }
        }
    }

    private var shareCard: some View {
        VStack(spacing: 0) {
            if !journal.verseText.isEmpty {
                Text("\u{201C}\(journal.verseText)\u{201D}")
                    .font(.custom("Georgia", size: 22))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                    .lineSpacing(8)
                    .padding(.horizontal, 30)
                    .padding(.top, 40)
                    .padding(.bottom, 20)
            }

            if !journal.strokeData.isEmpty {
                PKDrawingView(drawingData: journal.strokeData)
                    .frame(height: 200)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }

            if !moodEmoji.isEmpty {
                Text(moodEmoji)
                    .font(.system(size: 36))
                    .padding(.bottom, 8)
            }

            HStack(spacing: 6) {
                Text(dateText)
                    .font(.custom("Georgia", size: 16))
                    .foregroundStyle(Color.muted)
                Text("· LoopDo")
                    .font(.custom("Georgia", size: 16))
                    .foregroundStyle(Color.accent)
            }
            .padding(.bottom, 36)
        }
        .frame(width: 320)
        .background(
            LinearGradient(colors: [Color.paper, Color.accentBg.opacity(0.3)], startPoint: .top, endPoint: .bottom)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color.ink.opacity(0.1), radius: 10, y: 4)
    }

    private func renderImage() {
        let renderer = ImageRenderer(content: shareCard.frame(width: 320))
        renderer.scale = 3
        if let image = renderer.uiImage {
            savedImage = image
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            showSaved = true
        }
    }
}

struct PKDrawingView: UIViewRepresentable {
    let drawingData: Data

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isUserInteractionEnabled = false
        if let drawing = try? PKDrawing(data: drawingData) {
            canvas.drawing = drawing
        }
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}
