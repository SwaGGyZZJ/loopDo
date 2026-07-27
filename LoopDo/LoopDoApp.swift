import SwiftUI
import SwiftData

@main
struct LoopDoApp: App {
    let container: ModelContainer
    let usesRecoveryStore: Bool

    init() {
        let schema = Schema([
            Direction.self, PomodoroRecord.self, TaskItem.self,
            JournalEntry.self, Note.self, Interruption.self,
            AppSettings.self, CheckInGoal.self, Reward.self,
            Badge.self, PointRecord.self, StudyContract.self
        ])

        do {
            container = try ModelContainer(for: schema)
            usesRecoveryStore = false
        } catch {
            let memConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: schema, configurations: [memConfig])
            usesRecoveryStore = true
        }
    }

    var body: some Scene {
        WindowGroup {
            StartupContentView(usesRecoveryStore: usesRecoveryStore)
                .modelContainer(container)
                .onAppear {
                    DirectionSeed.seedIfNeeded(in: container.mainContext)
                    #if DEBUG
                    if ProcessInfo.processInfo.environment["LOOPDO_SEED_STUDY_CONTRACT"] == "1" {
                        StudyContractDebugSeed.seedIfNeeded(in: container.mainContext)
                    }
                    if ProcessInfo.processInfo.environment["LOOPDO_RUN_STUDY_CONTRACT_FLOW"] == "1" {
                        StudyContractDebugSeed.runFullLifecycle(in: container.mainContext)
                    }
                    if ProcessInfo.processInfo.environment["LOOPDO_RESET_STUDY_CONTRACT"] == "1" {
                        StudyContractDebugSeed.resetToAwaiting(in: container.mainContext)
                    }
                    #endif
                    CheckInService.checkStreakBreaks(context: container.mainContext)
                    CheckInService.scheduleEncouragementNotifications(context: container.mainContext)
                    let defaults = UserDefaults(suiteName: "group.com.loopdo")
                    if defaults?.object(forKey: "dailyAffirmation") == nil {
                        let dateKey = ISO8601DateFormatter().string(from: Date()).prefix(10)
                        defaults?.set(AffirmationLibrary.getDaily(direction: nil, mood: nil, dateKey: String(dateKey)), forKey: "dailyAffirmation")
                    }
                    if defaults?.object(forKey: "dailyQuote") == nil {
                        defaults?.set(WisdomLibrary.getQuote(mood: nil).text, forKey: "dailyQuote")
                    }
                }
        }
    }
}

private struct StartupContentView: View {
    let usesRecoveryStore: Bool
    @State private var showDataError: Bool

    init(usesRecoveryStore: Bool) {
        self.usesRecoveryStore = usesRecoveryStore
        _showDataError = State(initialValue: usesRecoveryStore)
    }

    var body: some View {
        ContentView()
            .alert("本机数据暂时无法载入", isPresented: $showDataError) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text("原数据已安全保留。本次打开为临时只读恢复环境，请不要录入新内容，并在重启后重试。")
            }
    }
}
