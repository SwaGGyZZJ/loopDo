import SwiftUI
import SwiftData

struct AffirmationView: View {
    @Environment(\.modelContext) private var context
    @Query private var directions: [Direction]
    @Query private var settings: [AppSettings]
    @Query private var journals: [JournalEntry]
    @State private var showLockScreen = false
    @State private var showSettings = false
    @State private var affirmationShuffle = 0

    private var settingsRecord: AppSettings {
        settings.first ?? AppSettings.current(in: context)
    }

    private var dateKey: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date())
    }

    private var affirmation: String {
        if settingsRecord.dailyAffirmationDate == dateKey, let text = settingsRecord.dailyAffirmationText {
            return text
        }
        let todayJournal = journals.first { $0.dateKey == dateKey }
        let text = AffirmationLibrary.getDaily(direction: nil, mood: todayJournal?.mood, dateKey: dateKey, shuffleSeed: affirmationShuffle)
        settingsRecord.dailyAffirmationDate = dateKey
        settingsRecord.dailyAffirmationText = text
        try? context.save()
        if let defaults = UserDefaults(suiteName: "group.com.loopdo") {
            defaults.set(text, forKey: "dailyAffirmation")
        }
        return text
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.l) {
                Spacer()

                Text(affirmation)
                    .font(.custom("Georgia", size: 22))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
                    .lineSpacing(6)
                    .onLongPressGesture {
                        UIPasteboard.general.string = affirmation
                    }

                Spacer()

                VStack(spacing: AppSpacing.xs) {
                    Button {
                        affirmationShuffle += 1
                        settingsRecord.dailyAffirmationDate = nil
                        try? context.save()
                    } label: {
                        Text("换一句")
                            .font(AppFont.body)
                            .foregroundStyle(Color.accent)
                    }
                    Button {
                        showLockScreen = true
                    } label: {
                        Text("设为锁屏")
                            .font(AppFont.body)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.ink)
                            .foregroundStyle(Color.paper)
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal, AppSpacing.m)
                .padding(.bottom, AppSpacing.xl)
            }
            .background(Color.paper)
            .navigationTitle("")
            .overlay(alignment: .topTrailing) {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape")
                        .foregroundStyle(Color.muted)
                }
                .padding(.trailing, AppSpacing.m)
                .padding(.top, AppSpacing.xs)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .fullScreenCover(isPresented: $showLockScreen) {
                LockScreenPreview(affirmation: affirmation)
            }
        }
    }
}
