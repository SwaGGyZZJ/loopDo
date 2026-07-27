import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: Int
    @State private var timerDirectionId: UUID?
    @State private var showEncouragement = false

    init() {
        #if DEBUG
        let opensContracts = ProcessInfo.processInfo.arguments.contains("-openStudyContracts") ||
            ProcessInfo.processInfo.environment["LOOPDO_OPEN_STUDY_CONTRACTS"] == "1"
        _selectedTab = State(initialValue: opensContracts ? 1 : 0)
        #else
        _selectedTab = State(initialValue: 0)
        #endif
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView(selectedTab: $selectedTab, timerDirectionId: $timerDirectionId)
                .tabItem { Label("番茄", systemImage: "timer") }
                .tag(0)
            PlanView(selectedTab: $selectedTab, timerDirectionId: $timerDirectionId)
                .tabItem { Label("计划", systemImage: "checklist") }
                .tag(1)
            StatsView()
                .tabItem { Label("投入", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(2)
            JournalView()
                .tabItem { Label("日记", systemImage: "square.and.pencil") }
                .tag(3)
            AffirmationView()
                .tabItem { Label("肯定语", systemImage: "sun.max") }
                .tag(4)
        }
        .tint(Color.accent)
        .sheet(isPresented: $showEncouragement) {
            EncouragementCard()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                checkEncouragement()
            }
        }
    }

    private func checkEncouragement() {
        let settings = AppSettings.current(in: context)
        let today = CheckInService.todayKey()
        guard settings.lastEncouragementDate != today else { return }

        let goals = (try? context.fetch(FetchDescriptor<CheckInGoal>(predicate: #Predicate { $0.isActive }))) ?? []
        guard !goals.isEmpty else { return }

        let pending = goals.filter { $0.lastCheckInDate != today }
        if !pending.isEmpty || goals.filter({ $0.lastCheckInDate == today }).count == goals.count {
            settings.lastEncouragementDate = today
            try? context.save()
            showEncouragement = true
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Direction.self, PomodoroRecord.self, TaskItem.self, JournalEntry.self, Note.self, Interruption.self, AppSettings.self, CheckInGoal.self, Reward.self, Badge.self, PointRecord.self, StudyContract.self])
}
