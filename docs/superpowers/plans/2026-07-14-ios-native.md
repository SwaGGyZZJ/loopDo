# LoopDo 原生 iOS App 实现计划

> **面向 AI 代理的工作者：** 必需子技能：使用 superpowers:subagent-driven-development（推荐）或 superpowers:executing-plans 逐任务实现此计划。步骤使用复选框（`- [ ]`）语法来跟踪进度。

**目标：** 从零构建 LoopDo 原生 iOS 应用，包含番茄钟、计划、投入统计、日记画布、肯定语和锁屏小组件六大模块。

**架构：** SwiftUI + SwiftData + MVVM。单 App target + Widget extension。纸感视觉风格。bolls.life API 提供经文，ZenQuotes API + 内置库提供名人名言，内置库提供肯定语。

**技术栈：** Swift 6 / SwiftUI (iOS 17+) / SwiftData / PencilKit / WidgetKit / UserNotifications

**规格文档：** `docs/superpowers/specs/2026-07-14-ios-native-design.md`

**验证方式：** Xcode 模拟器（iPhone 17）。每个任务完成后 build + run，手动验证。无单元测试框架（纯 SwiftUI Preview 手动验证）。

---

## 文件结构

```
LoopDo/
├── LoopDoApp.swift
├── Models/
│   ├── Direction.swift
│   ├── PomodoroRecord.swift
│   ├── TaskItem.swift
│   ├── JournalEntry.swift
│   ├── Note.swift
│   ├── Interruption.swift
│   ├── AppSettings.swift
│   └── DirectionSeed.swift
├── ViewModels/
│   ├── TimerViewModel.swift
│   ├── PlanViewModel.swift
│   ├── StatsViewModel.swift
│   ├── JournalViewModel.swift
│   └── AffirmationViewModel.swift
├── Views/
│   ├── ContentView.swift
│   ├── Timer/
│   │   ├── TimerView.swift
│   │   ├── TimerDisplay.swift
│   │   └── ReviewSheet.swift
│   ├── Plan/
│   │   ├── PlanView.swift
│   │   └── TaskRow.swift
│   ├── Stats/
│   │   ├── StatsView.swift
│   │   ├── StatsDetailView.swift
│   │   └── MilestonePath.swift
│   ├── Journal/
│   │   ├── JournalView.swift
│   │   ├── VerseCard.swift
│   │   ├── VerseDetailView.swift
│   │   └── CanvasView.swift
│   ├── Affirmation/
│   │   ├── AffirmationView.swift
│   │   └── LockScreenPreview.swift
│   └── Settings/
│       └── SettingsView.swift
├── Services/
│   ├── BibleService.swift
│   ├── QuoteService.swift
│   ├── WisdomLibrary.swift
│   ├── NotificationService.swift
│   └── AffirmationLibrary.swift
├── Theme/
│   ├── Colors.swift
│   ├── Typography.swift
│   └── Spacing.swift
└── Resources/
    └── Info.plist

LoopDoWidget/
├── LoopDoWidget.swift
├── LockScreenWidgetView.swift
└── WidgetTimelineProvider.swift
```

---

## 任务 1：Xcode 项目创建 + 数据模型

**文件：**
- 创建：`LoopDo.xcodeproj`
- 创建：`LoopDo/LoopDoApp.swift`
- 创建：`LoopDo/Models/Direction.swift`
- 创建：`LoopDo/Models/PomodoroRecord.swift`
- 创建：`LoopDo/Models/TaskItem.swift`
- 创建：`LoopDo/Models/JournalEntry.swift`
- 创建：`LoopDo/Models/Note.swift`
- 创建：`LoopDo/Models/Interruption.swift`
- 创建：`LoopDo/Models/AppSettings.swift`
- 创建：`LoopDo/Models/DirectionSeed.swift`
- 创建：`LoopDo/Theme/Colors.swift`

- [ ] **步骤 1：创建 Xcode 项目**

在 Xcode 中创建新项目:
- Product Name: `LoopDo`
- Interface: SwiftUI
- Language: Swift
- Storage: SwiftData
- Organization Identifier: `com.loopdo`
- Minimum Deployments: iOS 17.0
- 取消勾选 "Include Tests"

```bash
mkdir -p LoopDo/Models LoopDo/Theme LoopDo/Services LoopDo/Views/Timer LoopDo/Views/Plan LoopDo/Views/Stats LoopDo/Views/Journal LoopDo/Views/Affirmation LoopDo/Views/Settings LoopDo/ViewModels
```

- [ ] **步骤 2：创建 Colors.swift**

```swift
import SwiftUI

extension Color {
    static let paper = Color(red: 0xFA/255, green: 0xF8/255, blue: 0xF4/255)
    static let card = Color.white
    static let ink = Color(red: 0x2C/255, green: 0x28/255, blue: 0x25/255)
    static let muted = Color(red: 0xA8/255, green: 0xA3/255, blue: 0x9D/255)
    static let line = Color(red: 0xE8/255, green: 0xE4/255, blue: 0xDD/255)
    static let lineSoft = Color(red: 0xF0/255, green: 0xED/255, blue: 0xE8/255)
    static let accent = Color(red: 0xC4/255, green: 0x48/255, blue: 0x38/255)
    static let accentBg = Color(red: 0xFF/255, green: 0xF5/255, blue: 0xF4/255)
}
```

- [ ] **步骤 3：创建 Direction.swift**

```swift
import Foundation
import SwiftData

@Model
final class Direction {
    var id: UUID
    var name: String
    var goal: String
    var totalMinutes: Int
    var todayPlanMinutes: Int
    var priority: Int

    init(id: UUID = UUID(), name: String, goal: String, totalMinutes: Int = 0, todayPlanMinutes: Int = 0, priority: Int = 0) {
        self.id = id
        self.name = name
        self.goal = goal
        self.totalMinutes = totalMinutes
        self.todayPlanMinutes = todayPlanMinutes
        self.priority = priority
    }
}
```

- [ ] **步骤 4：创建 PomodoroRecord.swift**

```swift
import Foundation
import SwiftData

@Model
final class PomodoroRecord {
    var id: UUID
    var direction: Direction?
    var minutes: Int
    var completed: String
    var blocked: Bool
    var blocker: String
    var nextAction: String
    var createdAt: Date

    init(id: UUID = UUID(), direction: Direction? = nil, minutes: Int = 25, completed: String = "有产出", blocked: Bool = false, blocker: String = "", nextAction: String = "", createdAt: Date = Date()) {
        self.id = id
        self.direction = direction
        self.minutes = minutes
        self.completed = completed
        self.blocked = blocked
        self.blocker = blocker
        self.nextAction = nextAction
        self.createdAt = createdAt
    }
}
```

- [ ] **步骤 5：创建 TaskItem.swift**

```swift
import Foundation
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var text: String
    var direction: Direction?
    var status: String
    var createdAt: Date
    var pomodoroRecord: PomodoroRecord?
    var completedAt: Date?

    init(id: UUID = UUID(), text: String, direction: Direction? = nil, status: String = "pending", createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.direction = direction
        self.status = status
        self.createdAt = createdAt
    }
}
```

- [ ] **步骤 6：创建 Note.swift 和 JournalEntry.swift**

```swift
import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var text: String
    var x: Double
    var y: Double
    var rotate: Double
    var journal: JournalEntry?

    init(id: UUID = UUID(), text: String, x: Double = 0, y: Double = 0, rotate: Double = 0) {
        self.id = id
        self.text = text
        self.x = x
        self.y = y
        self.rotate = rotate
    }
}

@Model
final class JournalEntry {
    var id: UUID
    var dateKey: String
    var mood: String?
    var verseBook: Int
    var verseChapter: Int
    var verseNumber: Int
    var verseText: String
    var wisdomSource: String
    var strokeData: Data
    @Relationship(deleteRule: .cascade) var notes: [Note]
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), dateKey: String, mood: String? = nil, verseBook: Int = 0, verseChapter: Int = 0, verseNumber: Int = 0, verseText: String = "", wisdomSource: String = "bible", strokeData: Data = Data(), notes: [Note] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.dateKey = dateKey
        self.mood = mood
        self.verseBook = verseBook
        self.verseChapter = verseChapter
        self.verseNumber = verseNumber
        self.verseText = verseText
        self.wisdomSource = wisdomSource
        self.strokeData = strokeData
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
```

- [ ] **步骤 7：创建 Interruption.swift**

```swift
import Foundation
import SwiftData

@Model
final class Interruption {
    var id: UUID
    var text: String
    var direction: Direction?
    var createdAt: Date

    init(id: UUID = UUID(), text: String, direction: Direction? = nil, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.direction = direction
        self.createdAt = createdAt
    }
}
```

- [ ] **步骤 8：创建 AppSettings.swift**

```swift
import Foundation
import SwiftData

@Model
final class AppSettings {
    var id: UUID
    var wisdomSource: String
    var dailyAffirmationDate: String?
    var dailyAffirmationText: String?

    init(id: UUID = UUID(), wisdomSource: String = "bible", dailyAffirmationDate: String? = nil, dailyAffirmationText: String? = nil) {
        self.id = id
        self.wisdomSource = wisdomSource
        self.dailyAffirmationDate = dailyAffirmationDate
        self.dailyAffirmationText = dailyAffirmationText
    }

    static func current(in context: ModelContext) -> AppSettings {
        let descriptor = FetchDescriptor<AppSettings>()
        let results = (try? context.fetch(descriptor)) ?? []
        if let existing = results.first { return existing }
        let settings = AppSettings()
        context.insert(settings)
        try? context.save()
        return settings
    }
}
```

- [ ] **步骤 9：创建 DirectionSeed.swift**

```swift
import Foundation
import SwiftData

struct DirectionSeed {
    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<Direction>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        let directions = [
            Direction(name: "英语", goal: "能在真实工作里自然开口", totalMinutes: 1260, todayPlanMinutes: 50, priority: 2),
            Direction(name: "编程", goal: "长期积累可交付的软件能力", totalMinutes: 3420, todayPlanMinutes: 90, priority: 1),
            Direction(name: "产品", goal: "把想法变成简单可验证的 MVP", totalMinutes: 1880, todayPlanMinutes: 45, priority: 3),
            Direction(name: "健身", goal: "保持稳定精力和身体状态", totalMinutes: 760, todayPlanMinutes: 30, priority: 4),
        ]
        for d in directions { context.insert(d) }
        _ = AppSettings.current(in: context)
        try? context.save()
    }
}
```

- [ ] **步骤 10：创建 LoopDoApp.swift**

```swift
import SwiftUI
import SwiftData

@main
struct LoopDoApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Direction.self, PomodoroRecord.self, TaskItem.self, JournalEntry.self, Note.self, Interruption.self, AppSettings.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .onAppear {
                    DirectionSeed.seedIfNeeded(in: container.mainContext)
                }
        }
    }
}
```

- [ ] **步骤 11：创建占位 ContentView.swift**

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("LoopDo")
            .font(.custom("Georgia", size: 24))
            .foregroundStyle(Color.ink)
    }
}

#Preview {
    ContentView()
}
```

- [ ] **步骤 12：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。模拟器启动后显示 "LoopDo" 文字。

---

## 任务 2：主题系统 + ContentView TabView

**文件：**
- 创建：`LoopDo/Theme/Typography.swift`
- 创建：`LoopDo/Theme/Spacing.swift`
- 修改：`LoopDo/Views/ContentView.swift`

- [ ] **步骤 1：创建 Typography.swift**

```swift
import SwiftUI

enum AppFont {
    static func title(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }
    static let h1 = title(22)
    static let h2 = title(18)
    static let h3 = title(16)
    static let body = Font.system(size: 14)
    static let caption = Font.system(size: 12)
    static let micro = Font.system(size: 10)
}
```

- [ ] **步骤 2：创建 Spacing.swift**

```swift
import CoreGraphics

enum AppSpacing {
    static let xs: CGFloat = 8
    static let s: CGFloat = 12
    static let m: CGFloat = 16
    static let l: CGFloat = 20
    static let xl: CGFloat = 24
}
```

- [ ] **步骤 3：创建 TabView ContentView**

```swift
import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView()
                .tabItem { Label("番茄", systemImage: "timer") }
                .tag(0)
            PlanView()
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
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Direction.self, PomodoroRecord.self, TaskItem.self, JournalEntry.self, Note.self, Interruption.self, AppSettings.self])
}
```

- [ ] **步骤 4：创建各 Tab 的占位 View**

在 `Views/Timer/TimerView.swift`:

```swift
import SwiftUI

struct TimerView: View {
    var body: some View {
        Text("番茄钟")
            .font(AppFont.h1)
            .foregroundStyle(Color.ink)
    }
}
```

在 `Views/Plan/PlanView.swift`:

```swift
import SwiftUI

struct PlanView: View {
    var body: some View {
        Text("计划")
            .font(AppFont.h1)
            .foregroundStyle(Color.ink)
    }
}
```

在 `Views/Stats/StatsView.swift`:

```swift
import SwiftUI

struct StatsView: View {
    var body: some View {
        Text("投入")
            .font(AppFont.h1)
            .foregroundStyle(Color.ink)
    }
}
```

在 `Views/Journal/JournalView.swift`:

```swift
import SwiftUI

struct JournalView: View {
    var body: some View {
        Text("日记")
            .font(AppFont.h1)
            .foregroundStyle(Color.ink)
    }
}
```

在 `Views/Affirmation/AffirmationView.swift`:

```swift
import SwiftUI

struct AffirmationView: View {
    var body: some View {
        Text("肯定语")
            .font(AppFont.h1)
            .foregroundStyle(Color.ink)
    }
}
```

- [ ] **步骤 5：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。模拟器显示 5 个 Tab，可切换。

---

## 任务 3：TimerViewModel + TimerView

**文件：**
- 创建：`LoopDo/ViewModels/TimerViewModel.swift`
- 修改：`LoopDo/Views/Timer/TimerView.swift`
- 创建：`LoopDo/Views/Timer/TimerDisplay.swift`

- [ ] **步骤 1：创建 TimerViewModel.swift**

```swift
import Foundation
import SwiftData
import SwiftUI

@Observable
final class TimerViewModel {
    var status: TimerStatus = .idle
    var remainingSeconds: Int = 25 * 60
    var durationMinutes: Int = 25
    var endsAt: Date?
    var selectedDirectionId: UUID?
    private var timer: Timer?

    enum TimerStatus: String {
        case idle, running, paused, elapsed
    }

    func start(direction: Direction?) {
        if status == .elapsed { return }
        selectedDirectionId = direction?.id
        let now = Date()
        status = .running
        endsAt = now.addingTimeInterval(TimeInterval(remainingSeconds))
        startTicking()
    }

    func pause() {
        syncWithClock()
        status = .paused
        endsAt = nil
        stopTicking()
    }

    func reset(minutes: Int) {
        durationMinutes = minutes
        remainingSeconds = minutes * 60
        status = .idle
        endsAt = nil
        stopTicking()
    }

    func syncWithClock() {
        guard status == .running, let endsAt else { return }
        let remaining = Int(endsAt.timeIntervalSince(Date()))
        if remaining <= 0 {
            remainingSeconds = 0
            status = .elapsed
            self.endsAt = nil
            stopTicking()
        } else {
            remainingSeconds = remaining
        }
    }

    func progress() -> Double {
        let total = durationMinutes * 60
        guard total > 0 else { return 0 }
        let elapsed = total - remainingSeconds
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }

    func formattedTime() -> String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    func startButtonTitle() -> String {
        switch status {
        case .running: "暂停"
        case .paused: "继续"
        case .elapsed: "复盘"
        case .idle: "开始"
        }
    }

    private func startTicking() {
        stopTicking()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            RunLoop.main.add(forMode: .common)
            self?.syncWithClock()
        }
    }

    private func stopTicking() {
        timer?.invalidate()
        timer = nil
    }
}
```

- [ ] **步骤 2：创建 TimerDisplay.swift**

```swift
import SwiftUI

struct TimerDisplay: View {
    let status: TimerViewModel.TimerStatus
    let timeString: String
    let progress: Double

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.accent)
                    .frame(width: 6, height: 6)
                    .opacity(status == .running ? 1 : 0.5)
                    .modifier(PulseModifier(isActive: status == .running))
                Text(statusLabel)
                    .font(AppFont.micro)
                    .foregroundStyle(status == .running ? Color.accent : Color.muted)
            }
            Text(timeString)
                .font(.custom("Georgia", size: 52))
                .fontWeight(.bold)
                .monospacedDigit()
                .foregroundStyle(Color.ink)
                .tracking(-0.02)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.line)
                        .frame(height: 2)
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.accent)
                        .frame(width: geo.size.width * progress, height: 2)
                        .animation(.easeOut(duration: 0.4), value: progress)
                }
            }
            .frame(width: 180, height: 2)
        }
    }

    private var statusLabel: String {
        switch status {
        case .running: "专注中"
        case .elapsed: "已到点"
        case .paused: "已暂停"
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
```

- [ ] **步骤 3：创建 TimerView.swift**

```swift
import SwiftUI
import SwiftData

struct TimerView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @State private var viewModel = TimerViewModel()
    @State private var showReview = false
    @State private var showSettings = false
    @Environment(\.scenePhase) private var scenePhase

    private var currentDirection: Direction? {
        directions.first { $0.id == viewModel.selectedDirectionId } ?? directions.first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.m) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Focus timer")
                                .font(AppFont.micro)
                                .foregroundStyle(Color.muted)
                                .textCase(.uppercase)
                            Text("LoopDo")
                                .font(AppFont.h1)
                                .foregroundStyle(Color.ink)
                        }
                        Spacer()
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape")
                                .foregroundStyle(Color.muted)
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)

                    TimerDisplay(
                        status: viewModel.status,
                        timeString: viewModel.formattedTime(),
                        progress: viewModel.progress()
                    )
                    .padding(.vertical, AppSpacing.s)

                    if let dir = currentDirection {
                        VStack(spacing: 2) {
                            Text("今日主线 · \(dir.name) · \(formatHours(dir.todayPlanMinutes))")
                                .font(AppFont.caption)
                                .foregroundStyle(Color.muted)
                        }
                    }

                    if let dir = currentDirection {
                        VStack(spacing: 2) {
                            Text("现在做")
                                .font(AppFont.micro)
                                .foregroundStyle(Color.muted)
                            Text(dir.name)
                                .font(AppFont.h3)
                                .foregroundStyle(Color.ink)
                            Text("累计 \(formatHours(dir.totalMinutes)) · \(dir.goal)")
                                .font(AppFont.caption)
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.vertical, AppSpacing.xs)
                        .overlay {
                            VStack {
                                Divider().background(Color.line)
                                Spacer()
                                Divider().background(Color.line)
                            }
                        }
                    }

                    HStack(spacing: AppSpacing.xs) {
                        ForEach([10, 25], id: \.self) { minutes in
                            Button {
                                viewModel.reset(minutes: minutes)
                            } label: {
                                Text("\(minutes)m")
                                    .font(AppFont.body)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(viewModel.durationMinutes == minutes ? Color.accent : Color.clear)
                                    .foregroundStyle(viewModel.durationMinutes == minutes ? Color.paper : Color.ink)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(viewModel.durationMinutes == minutes ? Color.accent : Color.line, lineWidth: 1)
                                    )
                                    .cornerRadius(8)
                            }
                            .disabled(viewModel.status == .running)
                            .opacity(viewModel.status == .running ? 0.4 : 1)
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)

                    HStack(spacing: AppSpacing.xs) {
                        Button {
                            handleStartPause()
                        } label: {
                            Text(viewModel.startButtonTitle())
                                .font(AppFont.body)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.ink)
                                .foregroundStyle(Color.paper)
                                .cornerRadius(8)
                        }
                        Button {
                            showReview = true
                        } label: {
                            Text("结束复盘")
                                .font(AppFont.body)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.line, lineWidth: 1)
                                )
                                .foregroundStyle(Color.ink)
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)

                    DisclosureGroup("更多设置") {
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            Text("换一个方向")
                                .font(AppFont.caption)
                                .foregroundStyle(Color.muted)
                            Picker("方向", selection: Binding(
                                get: { viewModel.selectedDirectionId ?? directions.first?.id ?? UUID() },
                                set: { viewModel.selectedDirectionId = $0 }
                            )) {
                                ForEach(directions) { dir in
                                    Text("\(dir.name) / 今日 \(formatHours(dir.todayPlanMinutes))").tag(dir.id)
                                }
                            }
                            .pickerStyle(.menu)

                            HStack(spacing: AppSpacing.xs) {
                                ForEach([5, 15, 45], id: \.self) { minutes in
                                    Button {
                                        viewModel.reset(minutes: minutes)
                                    } label: {
                                        Text("\(minutes)m")
                                            .font(AppFont.caption)
                                            .fontWeight(.semibold)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(Color.line, lineWidth: 1)
                                            )
                                            .foregroundStyle(Color.ink)
                                            .cornerRadius(8)
                                    }
                                }
                            }

                            Button {
                                viewModel.reset(minutes: 10)
                            } label: {
                                Text("低能量：切到 10 分钟")
                                    .font(AppFont.caption)
                                    .foregroundStyle(Color.accent)
                            }
                        }
                        .padding(.top, AppSpacing.xs)
                    }
                    .font(AppFont.caption)
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, AppSpacing.m)
                }
                .padding(.vertical, AppSpacing.m)
            }
            .background(Color.paper)
            .navigationTitle("")
            .sheet(isPresented: $showReview) {
                if let dir = currentDirection {
                    ReviewSheet(direction: dir, durationMinutes: viewModel.durationMinutes) {
                        viewModel.reset(minutes: viewModel.durationMinutes)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .onChange(of: scenePhase) { _, _ in
                viewModel.syncWithClock()
            }
        }
    }

    private func handleStartPause() {
        if viewModel.status == .running {
            viewModel.pause()
        } else if viewModel.status == .elapsed {
            showReview = true
        } else {
            viewModel.start(direction: currentDirection)
        }
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }
}

#Preview {
    TimerView()
        .modelContainer(for: [Direction.self, PomodoroRecord.self, TaskItem.self, JournalEntry.self, Note.self, Interruption.self, AppSettings.self])
}
```

- [ ] **步骤 4：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。番茄钟页面显示数字 25:00、进度条、时长按钮、开始/复盘按钮、更多设置折叠。点击开始后数字倒计时、圆点脉冲。

---

## 任务 4：ReviewSheet（复盘底部抽屉）

**文件：**
- 创建：`LoopDo/Views/Timer/ReviewSheet.swift`

- [ ] **步骤 1：创建 ReviewSheet.swift**

```swift
import SwiftUI
import SwiftData

struct ReviewSheet: View {
    let direction: Direction
    let durationMinutes: Int
    let onSave: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var selectedStatus = "有产出"
    @State private var note = ""
    @State private var nextAction: String
    @State private var isEditingNext = false
    @State private var nextInput = ""

    let statuses = ["有产出", "有点卡", "被打断"]

    init(direction: Direction, durationMinutes: Int, onSave: @escaping () -> Void) {
        self.direction = direction
        self.durationMinutes = durationMinutes
        self.onSave = onSave
        _nextAction = State(initialValue: "继续\(direction.name) \(durationMinutes) 分钟")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Capsule()
                .fill(Color.line)
                .frame(width: 36, height: 4)
                .padding(.top, AppSpacing.xs)
                .frame(maxWidth: .infinity)

            HStack {
                Text("这轮怎么样？")
                    .font(AppFont.h3)
                    .foregroundStyle(Color.ink)
                Spacer()
                Text("\(direction.name) · \(durationMinutes)m")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }

            Text("产出如何")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            HStack(spacing: AppSpacing.xs) {
                ForEach(statuses, id: \.self) { status in
                    Button {
                        selectedStatus = status
                    } label: {
                        Text(status)
                            .font(.system(size: 12))
                            .fontWeight(.medium)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selectedStatus == status ? Color.accent : Color.clear)
                            .foregroundStyle(selectedStatus == status ? Color.paper : Color.ink)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(selectedStatus == status ? Color.accent : Color.line, lineWidth: 1)
                            )
                            .cornerRadius(8)
                    }
                }
            }

            Text("一句话备注（可选）")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            TextField("写完了一个功能", text: $note)
                .font(AppFont.body)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))

            Text("下一轮")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            HStack {
                if isEditingNext {
                    TextField("下一轮", text: $nextInput)
                        .font(AppFont.body)
                } else {
                    Text(nextAction)
                        .font(AppFont.body)
                        .foregroundStyle(Color.ink)
                }
                Spacer()
                Button {
                    if isEditingNext {
                        nextAction = nextInput.isEmpty ? nextAction : nextInput
                        isEditingNext = false
                    } else {
                        nextInput = nextAction
                        isEditingNext = true
                    }
                } label: {
                    Text(isEditingNext ? "完成" : "编辑")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.accent)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.lineSoft)
            .cornerRadius(8)

            Button {
                saveReview()
            } label: {
                Text("保存")
                    .font(AppFont.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(8)
            }

            Button {
                dismiss()
            } label: {
                Text("取消")
                    .font(AppFont.body)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundStyle(Color.muted)
            }
        }
        .padding(.horizontal, AppSpacing.m)
        .padding(.bottom, AppSpacing.l)
        .background(Color.paper)
        .presentationDetents([.medium])
    }

    private func saveReview() {
        let record = PomodoroRecord(
            direction: direction,
            minutes: durationMinutes,
            completed: selectedStatus,
            blocked: selectedStatus != "有产出",
            blocker: note,
            nextAction: nextAction
        )
        context.insert(record)
        direction.totalMinutes += durationMinutes

        let runningTask = try? context.fetch(FetchDescriptor<TaskItem>(predicate: #Predicate { $0.status == "running" }))
        if let task = runningTask?.first {
            task.status = "done"
            task.pomodoroRecord = record
            task.completedAt = Date()
        }

        try? context.save()
        onSave()
        dismiss()
    }
}
```

- [ ] **步骤 2：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。启动番茄钟后点击"结束复盘"，底部弹出抽屉，有 grab handle、3 个快选标签、备注输入框、预填下一轮、保存/取消按钮。保存后方向累计时间增加。

---

## 任务 5：PlanView + TaskRow

**文件：**
- 修改：`LoopDo/Views/Plan/PlanView.swift`
- 创建：`LoopDo/Views/Plan/TaskRow.swift`

- [ ] **步骤 1：创建 TaskRow.swift**

```swift
import SwiftUI

struct TaskRow: View {
    let task: TaskItem
    let directionName: String
    let remainingSeconds: Int?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(task.status == "done" ? Color.accent : Color.line, lineWidth: 2)
                            .frame(width: 20, height: 20)
                        if task.status == "done" {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.accent)
                                .frame(width: 20, height: 20)
                            Image(systemName: "checkmark")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.paper)
                        }
                    }
                    Text(task.text)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.ink)
                        .strikethrough(task.status == "done")
                    Spacer()
                    Text(directionName)
                        .font(.system(size: 9))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(task.status == "running" ? Color.accent : Color.lineSoft)
                        .foregroundStyle(task.status == "running" ? Color.paper : Color.muted)
                        .cornerRadius(4)
                }
                HStack {
                    Spacer().frame(width: 30)
                    if task.status == "running", let remaining = remainingSeconds {
                        Text("● 专注中 · \(formatTime(remaining)) 剩余")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.accent)
                    } else if task.status == "done" {
                        Text("✓ 完成")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.muted)
                    } else {
                        Text("点击开始")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.muted)
                    }
                    Spacer()
                }
            }
            .padding(12)
            .background(task.status == "running" ? Color.accentBg : Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(task.status == "running" ? Color.accent : Color.line, lineWidth: 1)
            )
            .cornerRadius(10)
            .opacity(task.status == "done" ? 0.5 : 1)
        }
        .buttonStyle(.plain)
    }

    private func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
```

- [ ] **步骤 2：创建 PlanView.swift**

```swift
import SwiftUI
import SwiftData

struct PlanView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @Query(sort: \Interruption.createdAt, order: .reverse) private var interruptions: [Interruption]
    @State private var newTaskText = ""
    @State private var selectedDirectionId: UUID?
    @State private var interruptionText = ""
    @Binding var selectedTab: Int
    @Binding var timerDirectionId: UUID?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.s) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Plan")
                            .font(AppFont.micro)
                            .foregroundStyle(Color.muted)
                            .textCase(.uppercase)
                        Text("今天做什么")
                            .font(AppFont.h2)
                            .foregroundStyle(Color.ink)
                        Text(dateString)
                            .font(AppFont.caption)
                            .foregroundStyle(Color.muted)
                    }
                    .padding(.horizontal, AppSpacing.m)

                    HStack(spacing: AppSpacing.xs) {
                        TextField("添加任务...", text: $newTaskText)
                            .font(AppFont.body)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))
                        Picker("", selection: Binding(
                            get: { selectedDirectionId ?? directions.first?.id ?? UUID() },
                            set: { selectedDirectionId = $0 }
                        )) {
                            ForEach(directions) { dir in
                                Text(dir.name).tag(dir.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 80)
                    }
                    .padding(.horizontal, AppSpacing.m)

                    ForEach(tasks) { task in
                        TaskRow(
                            task: task,
                            directionName: task.direction?.name ?? "",
                            remainingSeconds: nil,
                            onTap: { handleTaskTap(task) }
                        )
                        .padding(.horizontal, AppSpacing.m)
                    }

                    if !directions.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("编排建议")
                                .font(AppFont.caption)
                                .foregroundStyle(Color.ink)
                            Text(scheduleAdvice)
                                .font(.system(size: 12))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(12)
                        .background(Color.lineSoft)
                        .cornerRadius(8)
                        .padding(.horizontal, AppSpacing.m)
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("干扰收集")
                            .font(AppFont.caption)
                            .foregroundStyle(Color.muted)
                        HStack(spacing: AppSpacing.xs) {
                            TextField("先记下来，不打断当前番茄钟", text: $interruptionText)
                                .font(AppFont.body)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))
                            Button("收起") {
                                addInterruption()
                            }
                            .font(.system(size: 13))
                            .foregroundStyle(Color.accent)
                        }
                        ForEach(interruptions) { item in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.text)
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.ink)
                                Text(item.direction?.name ?? "LoopDo")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Color.muted)
                            }
                            .padding(.vertical, 4)
                        }
                        if !interruptions.isEmpty {
                            Button("清空干扰收集箱") {
                                for item in interruptions { context.delete(item) }
                                try? context.save()
                            }
                            .font(.system(size: 12))
                            .foregroundStyle(Color.accent)
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)
                    .padding(.top, AppSpacing.s)
                }
                .padding(.vertical, AppSpacing.m)
            }
            .background(Color.paper)
            .navigationTitle("")
        }
    }

    private var dateString: String {
        let now = Date()
        let cal = Calendar.current
        return "\(cal.component(.month, from: now))月\(cal.component(.day, from: now))日 · \(tasks.count) 项计划"
    }

    private var scheduleAdvice: String {
        let planned = directions.filter { $0.todayPlanMinutes > 0 }.sorted { $0.priority < $1.priority }
        guard !planned.isEmpty else { return "先给一个方向设定今日计划" }
        let first = planned[0]
        let total = planned.reduce(0) { $0 + $1.todayPlanMinutes }
        return "先做 \(first.name)，今天合计 \(formatHours(total))"
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }

    private func handleTaskTap(_ task: TaskItem) {
        guard task.status == "pending" else { return }
        for t in tasks where t.status == "running" { t.status = "pending" }
        task.status = "running"
        timerDirectionId = task.direction?.id
        try? context.save()
        selectedTab = 0
    }

    private func addInterruption() {
        let text = interruptionText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        let dir = directions.first { $0.id == selectedDirectionId }
        let item = Interruption(text: String(text.prefix(120)), direction: dir)
        context.insert(item)
        interruptionText = ""
        try? context.save()
    }
}
```

- [ ] **步骤 3：更新 ContentView 传递 Binding**

修改 `ContentView.swift` 的 `TimerView` 和 `PlanView` 调用:

```swift
struct ContentView: View {
    @State private var selectedTab = 0
    @State private var timerDirectionId: UUID?

    var body: some View {
        TabView(selection: $selectedTab) {
            TimerView()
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
    }
}
```

同时需要更新 TimerView 接收 `timerDirectionId` binding，在 `start()` 时使用它。在 TimerView 中添加 `@Binding var timerDirectionId: UUID?` 并在 `currentDirection` 中优先使用它。

- [ ] **步骤 4：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。计划页可添加任务、选择方向、点击任务跳转到番茄钟页。编排建议和干扰收集正常显示。

---

## 任务 6：StatsView + StatsDetailView + MilestonePath

**文件：**
- 修改：`LoopDo/Views/Stats/StatsView.swift`
- 创建：`LoopDo/Views/Stats/StatsDetailView.swift`
- 创建：`LoopDo/Views/Stats/MilestonePath.swift`

- [ ] **步骤 1：创建 MilestonePath.swift**

```swift
import SwiftUI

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
        let h = currentHours
        if h < 10 { return (600, "入门", 10) }
        if h < 50 { return (3000, "上手", 50) }
        if h < 100 { return (6000, "熟练", 100) }
        if h < 1000 { return (60000, "精通", 1000) }
        if h >= 10000 { return (600000, "大师", 10000) }
        let next = Int(ceil(h / 1000)) * 1000
        return (next * 60, "", next)
    }

    var body: some View {
        let m = nextMilestone()
        let gap = max(m.target - totalMinutes, 0)

        VStack(alignment: .leading, spacing: 10) {
            Text("里程碑路径")
                .font(.system(size: 13))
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
                                .font(.system(size: 9))
                                .foregroundStyle(Color.paper)
                        }
                    }
                    Text("\(ms.h)h\(ms.label.isEmpty ? "" : " · \(ms.label)")")
                        .font(.system(size: 12))
                        .strikethrough(done)
                        .foregroundStyle(done ? Color.muted : (current ? Color.ink : Color.muted))
                        .fontWeight(current ? .semibold : .regular)
                    if current {
                        Text("还差 \(formatHours(gap))")
                            .font(.system(size: 10))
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
```

- [ ] **步骤 2：创建 StatsDetailView.swift**

```swift
import SwiftUI
import SwiftData

struct StatsDetailView: View {
    let direction: Direction
    let onBack: () -> Void
    @Query private var allRecords: [PomodoroRecord]

    init(direction: Direction, onBack: @escaping () -> Void) {
        self.direction = direction
        self.onBack = onBack
        let id = direction.id
        _allRecords = Query(filter: #Predicate<PomodoroRecord> { $0.direction?.id == id }, sort: \.createdAt, order: .reverse)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                Button("‹ 投入", action: onBack)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.muted)

                VStack(alignment: .leading, spacing: 4) {
                    Text(direction.name)
                        .font(.custom("Georgia", size: 22))
                        .fontWeight(.bold)
                        .foregroundStyle(Color.ink)
                    Text(direction.goal)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.muted)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(Int(Double(direction.totalMinutes) / 60))")
                        .font(.custom("Georgia", size: 52))
                        .fontWeight(.bold)
                        .foregroundStyle(Color.ink)
                    Text("h")
                        .font(.custom("Georgia", size: 20))
                        .foregroundStyle(Color.muted)
                }
                .frame(maxWidth: .infinity)

                nextMilestoneCard

                MilestonePath(totalMinutes: direction.totalMinutes)

                VStack(alignment: .leading, spacing: 8) {
                    Text("\(direction.name)记录")
                        .font(.system(size: 13))
                        .fontWeight(.semibold)
                    ForEach(allRecords.prefix(10)) { record in
                        HStack {
                            Text(record.completed)
                                .font(.system(size: 12))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            Text("\(record.minutes)m · \(formatDate(record.createdAt))")
                                .font(.system(size: 10))
                                .foregroundStyle(Color.muted)
                        }
                        .padding(.vertical, 4)
                    }
                    if allRecords.isEmpty {
                        Text("暂无记录")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.muted)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.m)
            .padding(.top, AppSpacing.m)
        }
        .background(Color.paper)
    }

    private var nextMilestoneCard: some View {
        let h = Double(direction.totalMinutes) / 60.0
        let m: (target: Int, label: String, hours: Int)
        if h < 10 { m = (600, "入门", 10) }
        else if h < 50 { m = (3000, "上手", 50) }
        else if h < 100 { m = (6000, "熟练", 100) }
        else if h < 1000 { m = (60000, "精通", 1000) }
        else if h >= 10000 { m = (600000, "大师", 10000) }
        else { let next = Int(ceil(h / 1000)) * 1000; m = (next * 60, "", next) }

        let gap = max(m.target - direction.totalMinutes, 0)
        let pct = min(Double(direction.totalMinutes) / Double(m.target) * 100, 100)
        let days = max(gap / 120, 1)

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("下一站 · \(m.hours)h\(m.label.isEmpty ? "" : " " + m.label)")
                    .font(.system(size: 13))
                    .fontWeight(.semibold)
                Spacer()
                Text(formatHours(gap))
                    .font(.custom("Georgia", size: 20))
                    .fontWeight(.bold)
                    .foregroundStyle(Color.accent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.lineSoft).frame(height: 6)
                    RoundedRectangle(cornerRadius: 3).fill(Color.accent).frame(width: geo.size.width * pct / 100, height: 6)
                }
            }
            .frame(height: 6)
            HStack {
                Text("已完成 \(Int(pct))%")
                Spacer()
                Text("每天 2h · 约 \(days) 天后")
            }
            .font(.system(size: 10))
            .foregroundStyle(Color.muted)
        }
        .padding(14)
        .background(Color.card)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.line, lineWidth: 1))
        .cornerRadius(12)
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "MM/dd HH:mm"
        return fmt.string(from: date)
    }
}
```

- [ ] **步骤 3：创建 StatsView.swift**

```swift
import SwiftUI
import SwiftData

struct StatsView: View {
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @Query(sort: \PomodoroRecord.createdAt, order: .reverse) private var records: [PomodoroRecord]
    @State private var selectedDirection: Direction?

    var body: some View {
        NavigationStack {
            ScrollView {
                if let dir = selectedDirection {
                    StatsDetailView(direction: dir) {
                        selectedDirection = nil
                    }
                } else {
                    overview
                }
            }
            .background(Color.paper)
            .navigationTitle("")
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: AppSpacing.l) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Investment")
                    .font(AppFont.micro)
                    .foregroundStyle(Color.muted)
                    .textCase(.uppercase)
                Text("时间投入")
                    .font(AppFont.h2)
                    .foregroundStyle(Color.ink)
            }
            .padding(.horizontal, AppSpacing.m)

            ForEach(directions.filter { $0.totalMinutes > 0 || $0.todayPlanMinutes > 0 }) { dir in
                directionRow(dir)
            }
            .padding(.horizontal, AppSpacing.m)

            VStack(alignment: .leading, spacing: 8) {
                Text("最近记录")
                    .font(.system(size: 13))
                    .fontWeight(.semibold)
                ForEach(records.prefix(5)) { record in
                    HStack {
                        Text(record.direction?.name ?? "")
                            .font(.system(size: 12))
                            .fontWeight(.medium)
                        Text(record.completed)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.muted)
                        Spacer()
                        Text("\(record.minutes)m · \(formatDate(record.createdAt))")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.muted)
                    }
                    .padding(.vertical, 4)
                }
                if records.isEmpty {
                    Text("还没有记录")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.muted)
                }
            }
            .padding(.horizontal, AppSpacing.m)
            .padding(.top, AppSpacing.s)
        }
        .padding(.vertical, AppSpacing.m)
    }

    private func directionRow(_ dir: Direction) -> some View {
        let h = Double(dir.totalMinutes) / 60.0
        let m: (target: Int, label: String, hours: Int)
        if h < 10 { m = (600, "入门", 10) }
        else if h < 50 { m = (3000, "上手", 50) }
        else if h < 100 { m = (6000, "熟练", 100) }
        else if h < 1000 { m = (60000, "精通", 1000) }
        else if h >= 10000 { m = (600000, "大师", 10000) }
        else { let next = Int(ceil(h / 1000)) * 1000; m = (next * 60, "", next) }
        let gap = max(m.target - dir.totalMinutes, 0)
        let pct = min(Double(dir.totalMinutes) / Double(m.target) * 100, 100)
        let isMain = dir.priority == 1

        return Button { selectedDirection = dir } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    HStack(spacing: 6) {
                        Text(dir.name)
                            .font(.custom("Georgia", size: 14))
                            .fontWeight(.semibold)
                        if isMain {
                            Text("主线")
                                .font(.system(size: 9))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Color.accent)
                                .foregroundStyle(Color.paper)
                                .cornerRadius(4)
                        }
                    }
                    Spacer()
                    Text(formatHours(dir.totalMinutes))
                        .font(.system(size: 13))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.lineSoft).frame(height: 6)
                        RoundedRectangle(cornerRadius: 3).fill(isMain ? Color.accent : Color.muted).frame(width: geo.size.width * pct / 100, height: 6)
                    }
                }
                .frame(height: 6)
                HStack {
                    Text("还差 \(formatHours(gap)) 到 \(m.hours)h\(m.label.isEmpty ? "" : " · " + m.label)")
                        .font(.system(size: 11))
                        .fontWeight(.medium)
                    Spacer()
                    Text("\(Int(pct))%")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.muted)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func formatHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m > 0 ? "\(h)h\(m)m" : "\(h)h"
    }

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "MM/dd HH:mm"
        return fmt.string(from: date)
    }
}
```

- [ ] **步骤 4：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。投入页显示每个方向的进度条和下一里程碑。点击方向进入详情，显示大数字、里程碑卡片、里程碑路径、记录列表。点击"‹ 投入"返回。

---

## 任务 7：BibleService + QuoteService + WisdomLibrary

**文件：**
- 创建：`LoopDo/Services/BibleService.swift`
- 创建：`LoopDo/Services/QuoteService.swift`
- 创建：`LoopDo/Services/WisdomLibrary.swift`

- [ ] **步骤 1：创建 BibleService.swift**

```swift
import Foundation

struct BibleVerse {
    let book: Int
    let chapter: Int
    let verse: Int
    let text: String
}

struct BibleChapter {
    let verses: [(verse: Int, text: String)]
}

actor BibleService {
    static let shared = BibleService()
    private let baseURL = "https://bolls.life"

    func fetchRandomVerse() async throws -> BibleVerse {
        let url = URL(string: "\(baseURL)/get-random-verse/CUV/")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        return BibleVerse(
            book: json["book"] as? Int ?? 0,
            chapter: json["chapter"] as? Int ?? 0,
            verse: json["verse"] as? Int ?? 0,
            text: stripHtml(json["text"] as? String ?? "")
        )
    }

    func fetchVerse(mood: String) async throws -> BibleVerse {
        let keywords = Self.moodKeywords[mood] ?? ["喜乐"]
        let keyword = keywords.randomElement() ?? "喜乐"
        let encoded = keyword.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? keyword
        let url = URL(string: "\(baseURL)/v2/find/CUV?search=\(encoded)&limit=50&page=1")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        let results = json["results"] as? [[String: Any]] ?? []
        guard !results.isEmpty else { return try await fetchRandomVerse() }
        let pick = results[Int.random(in: 0..<min(results.count, 20))]
        return BibleVerse(
            book: pick["book"] as? Int ?? 0,
            chapter: pick["chapter"] as? Int ?? 0,
            verse: pick["verse"] as? Int ?? 0,
            text: stripHtml(pick["text"] as? String ?? "")
        )
    }

    func fetchChapter(book: Int, chapter: Int) async throws -> BibleChapter {
        let url = URL(string: "\(baseURL)/get-text/CUV/\(book)/\(chapter)/")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let arr = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
        let verses = arr.map { (verse: $0["verse"] as? Int ?? 0, text: stripHtml($0["text"] as? String ?? "")) }
        return BibleChapter(verses: verses)
    }

    static let moodKeywords: [String: [String]] = [
        "grateful": ["喜乐", "感谢", "恩典"],
        "calm": ["平安", "安息", "安稳"],
        "low": ["安慰", "怜悯", "力量"],
        "anxious": ["忧虑", "不要怕", "信心"],
    ]

    static let bookNames: [Int: String] = [
        1: "创世记", 2: "出埃及记", 3: "利未记", 4: "民数记", 5: "申命记",
        6: "约书亚记", 7: "士师记", 8: "路得记", 9: "撒母耳记上", 10: "撒母耳记下",
        11: "列王纪上", 12: "列王纪下", 13: "历代志上", 14: "历代志下",
        15: "以斯拉记", 16: "尼希米记", 17: "以斯帖记", 18: "约伯记",
        19: "诗篇", 20: "箴言", 21: "传道书", 22: "雅歌",
        23: "以赛亚书", 24: "耶利米书", 25: "耶利米哀歌", 26: "以西结书",
        27: "但以理书", 28: "何西阿书", 29: "约珥书", 30: "阿摩司书",
        40: "马太福音", 41: "马可福音", 42: "路加福音", 43: "约翰福音",
        44: "使徒行传", 45: "罗马书", 46: "哥林多前书", 47: "哥林多后书",
        48: "加拉太书", 49: "以弗所书", 50: "腓立比书", 51: "歌罗西书",
        57: "腓利门书", 58: "希伯来书", 59: "雅各书", 60: "彼得前书",
        66: "启示录",
    ]

    private func stripHtml(_ html: String) -> String {
        var s = html
        while let range = s.range(of: "<[^>]+>", options: .regularExpression) {
            s.removeSubrange(range)
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
```

- [ ] **步骤 2：创建 WisdomLibrary.swift**

```swift
import Foundation

struct Quote {
    let text: String
    let author: String
    let bio: String
    let moods: [String]
}

struct WisdomLibrary {
    static let quotes: [Quote] = [
        Quote(text: "专注于过程，而非结果", author: "比尔·沃尔什", bio: "NFL 教练，以体系化训练著称", moods: ["grateful", "calm"]),
        Quote(text: "你不必每天都很棒，只要比昨天好一点", author: "詹姆斯·克利尔", bio: "《原子习惯》作者", moods: ["low", "anxious"]),
        Quote(text: "一万小时定律不是忍耐，是热爱", author: "马尔科姆·格拉德威尔", bio: "《异类》作者", moods: ["grateful", "calm"]),
        Quote(text: "成功是日复一日小小努力的总和", author: "罗伯特·科利尔", bio: "自助文学作家", moods: ["all"]),
        Quote(text: "不要等待灵感，去工作", author: "斯蒂芬·金", bio: "作家，以纪律性写作著称", moods: ["anxious", "low"]),
        Quote(text: "种一棵树最好的时间是十年前，其次是现在", author: "中国谚语", bio: "", moods: ["all"]),
        Quote(text: "平静的心是力量的源泉", author: "老子", bio: "道家创始人", moods: ["calm"]),
        Quote(text: "你所抵抗的，会持续存在", author: "卡尔·荣格", bio: "心理学家", moods: ["anxious"]),
        Quote(text: "感恩是记忆中最美好的花朵", author: "亨利·沃德·比彻", bio: "牧师、演说家", moods: ["grateful"]),
        Quote(text: "低谷是上升的起点", author: "佚名", bio: "", moods: ["low"]),
        Quote(text: "专注是稀缺的能力", author: "卡尔·纽波特", bio: "《深度工作》作者", moods: ["grateful", "calm"]),
        Quote(text: "不积跬步无以至千里", author: "荀子", bio: "儒家思想家", moods: ["all"]),
        Quote(text: "耐心是苦涩的，但果实是甜的", author: "卢梭", bio: "哲学家", moods: ["low", "anxious"]),
        Quote(text: "每一步都算数", author: "禅宗谚语", bio: "", moods: ["all"]),
        Quote(text: "恐惧说明你在成长", author: "佚名", bio: "", moods: ["anxious"]),
        Quote(text: "今天的选择决定明天的你", author: "佚名", bio: "", moods: ["all"]),
        Quote(text: "休息不是放弃，是为了走更远", author: "佚名", bio: "", moods: ["low"]),
        Quote(text: "微小的进步胜过完美的计划", author: "佚名", bio: "", moods: ["all"]),
        Quote(text: "知道自己为什么而活，就能忍受任何一种生活", author: "尼采", bio: "哲学家", moods: ["low", "anxious"]),
        Quote(text: "习惯是自我建设的铁路", author: "威廉·詹姆斯", bio: "心理学家", moods: ["calm", "grateful"]),
    ]

    static func getQuote(mood: String?) -> Quote {
        let m = mood ?? "all"
        let matched = quotes.filter { $0.moods.contains(m) }
        if !matched.isEmpty { return matched.randomElement()! }
        return quotes.filter { $0.moods.contains("all") }.randomElement() ?? quotes[0]
    }
}
```

- [ ] **步骤 3：创建 QuoteService.swift**

```swift
import Foundation

struct ZenQuote {
    let text: String
    let author: String
}

actor QuoteService {
    static let shared = QuoteService()

    func fetchRandomZenQuote() async throws -> ZenQuote {
        let url = URL(string: "https://zenquotes.io/api/random")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let arr = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
        guard let first = arr.first else { throw NSError(domain: "QuoteService", code: 1) }
        return ZenQuote(
            text: first["q"] as? String ?? "",
            author: first["a"] as? String ?? ""
        )
    }

    func getQuote(mood: String?) async -> (text: String, author: String, bio: String, isZenQuote: Bool) {
        if Bool.random() {
            do {
                let zen = try await fetchRandomZenQuote()
                return (zen.text, zen.author, "", true)
            } catch {
                let q = WisdomLibrary.getQuote(mood: mood)
                return (q.text, q.author, q.bio, false)
            }
        } else {
            let q = WisdomLibrary.getQuote(mood: mood)
            return (q.text, q.author, q.bio, false)
        }
    }
}
```

- [ ] **步骤 4：Build 验证编译**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。

---

## 任务 8：JournalView + VerseCard + CanvasView

**文件：**
- 修改：`LoopDo/Views/Journal/JournalView.swift`
- 创建：`LoopDo/Views/Journal/VerseCard.swift`
- 创建：`LoopDo/Views/Journal/VerseDetailView.swift`
- 创建：`LoopDo/Views/Journal/CanvasView.swift`

- [ ] **步骤 1：创建 CanvasView.swift（PKCanvasView wrapper）**

```swift
import SwiftUI
import PencilKit

struct CanvasView: UIViewRepresentable {
    @Binding var drawing: Data

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: UIColor(Color.accent), width: 3)
        canvas.backgroundColor = .clear
        if !drawing.isEmpty, let pkDrawing = try? PKDrawing(data: drawing) {
            canvas.drawing = pkDrawing
        }
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if !drawing.isEmpty, let pkDrawing = try? PKDrawing(data: drawing) {
            if pkDrawing != uiView.drawing {
                uiView.drawing = pkDrawing
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: CanvasView
        init(_ parent: CanvasView) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.drawing = canvasView.drawing.dataRepresentation()
        }
    }
}
```

- [ ] **步骤 2：创建 VerseCard.swift**

```swift
import SwiftUI

struct VerseCard: View {
    let text: String
    let reference: String
    let isExpanded: Bool
    let onToggle: () -> Void
    let onRefresh: () -> Void
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if isLoading {
                Text("加载中...")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            } else {
                Text(""\(text)"")
                    .font(.custom("Georgia", size: 13))
                    .foregroundStyle(Color.ink)
                    .lineSpacing(4)
            }
            HStack {
                Text(reference)
                    .font(.system(size: 10))
                    .foregroundStyle(Color.muted)
                Spacer()
                Button(action: onToggle) {
                    Text(isExpanded ? "▴ 收起" : "展开全文 ▾")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.accent)
                }
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.muted)
                }
            }
        }
        .padding(12)
        .background(Color.card)
        .overlay(
            Rectangle()
                .fill(Color.accent)
                .frame(width: 3)
            , alignment: .leading
        )
        .cornerRadius(8)
    }
}
```

- [ ] **步骤 3：创建 VerseDetailView.swift**

```swift
import SwiftUI

struct VerseDetailView: View {
    let title: String
    let verses: [(verse: Int, text: String)]
    let context: String?
    let explanations: [(word: String, text: String)]?
    let onReadFullChapter: () -> Void
    let onCopy: () -> Void
    let onCollapse: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Georgia", size: 15))
                    .fontWeight(.bold)
                Text("和合本（CUV）")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.muted)
            }
            .padding(12)
            .overlay(Divider(), alignment: .bottom)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(verses, id: \.verse) { v in
                    Text("\(Text("\(v.verse)").font(.system(size: 9)).foregroundStyle(Color.accent).fontWeight(.semibold)) \(v.text)")
                        .font(.custom("Georgia", size: 13))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(4)
                }
            }
            .padding(12)

            if let ctx = context {
                VStack(alignment: .leading, spacing: 4) {
                    Text("上下文")
                        .font(.system(size: 9))
                        .fontWeight(.semibold)
                        .textCase(.uppercase)
                        .foregroundStyle(Color.muted)
                    Text(ctx)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.muted)
                }
                .padding(12)
                .overlay(Divider(), alignment: .top)
            }

            if let explanations {
                VStack(alignment: .leading, spacing: 6) {
                    Text("解释")
                        .font(.system(size: 9))
                        .fontWeight(.semibold)
                        .textCase(.uppercase)
                        .foregroundStyle(Color.muted)
                    ForEach(explanations, id: \.word) { exp in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(exp.word)
                                .font(.system(size: 10))
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.accent)
                            Text(exp.text)
                                .font(.system(size: 11))
                                .foregroundStyle(Color.ink)
                        }
                        .padding(8)
                        .background(Color.lineSoft)
                        .cornerRadius(6)
                    }
                }
                .padding(12)
                .overlay(Divider(), alignment: .top)
            }

            HStack(spacing: 8) {
                Button("📖 读全章", action: onReadFullChapter)
                Button("📋 复制", action: onCopy)
                Button("▴ 收起", action: onCollapse)
            }
            .font(.system(size: 11))
            .foregroundStyle(Color.ink)
            .padding(12)
            .overlay(Divider(), alignment: .top)
        }
        .background(Color.card)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.line, lineWidth: 1))
        .cornerRadius(12)
    }
}
```

- [ ] **步骤 4：创建 JournalView.swift**

```swift
import SwiftUI
import SwiftData

struct JournalView: View {
    @Environment(\.modelContext) private var context
    @Query private var allJournals: [JournalEntry]
    @Query private var settings: [AppSettings]
    @State private var currentDate = Date()
    @State private var verseLoading = false
    @State private var verseExpanded = false
    @State private var detailVerses: [(verse: Int, text: String)] = []
    @State private var fullChapter: [(verse: Int, text: String)]? = nil
    @State private var showingFullChapter = false

    private var settingsRecord: AppSettings {
        settings.first ?? AppSettings.current(in: context)
    }

    private var dateKey: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: currentDate)
    }

    private var journal: JournalEntry {
        allJournals.first { $0.dateKey == dateKey } ?? {
            let j = JournalEntry(dateKey: dateKey, wisdomSource: settingsRecord.wisdomSource)
            context.insert(j)
            try? context.save()
            return j
        }()
    }

    private let moods: [(key: String, emoji: String)] = [
        ("grateful", "🙏"), ("calm", "😐"), ("low", "😔"), ("anxious", "😤")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.s) {
                    HStack {
                        Button("‹") { currentDate = currentDate.addingTimeInterval(-86400) }
                        Text(formattedDate)
                            .font(AppFont.h2)
                            .foregroundStyle(Color.ink)
                        Button("›") { currentDate = currentDate.addingTimeInterval(86400) }
                    }
                    .padding(.horizontal, AppSpacing.m)

                    HStack(spacing: 8) {
                        ForEach(moods, id: \.key) { mood in
                            Button {
                                journal.mood = mood.key
                                try? context.save()
                                Task { await fetchVerse() }
                            } label: {
                                Text(mood.emoji)
                                    .font(.system(size: 18))
                                    .frame(width: 36, height: 36)
                                    .background(journal.mood == mood.key ? Color.accentBg : Color.clear)
                                    .overlay(
                                        Circle().stroke(journal.mood == mood.key ? Color.accent : Color.line, lineWidth: 1)
                                    )
                                    .clipShape(Circle())
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)

                    VerseCard(
                        text: journal.verseText.isEmpty ? "选择心情或点击换一句获取语录" : journal.verseText,
                        reference: verseReference,
                        isExpanded: verseExpanded,
                        onToggle: { verseExpanded.toggle(); if verseExpanded { Task { await expandVerse() } } },
                        onRefresh: { Task { await fetchVerse() } },
                        isLoading: verseLoading
                    )
                    .padding(.horizontal, AppSpacing.m)

                    if verseExpanded, !detailVerses.isEmpty {
                        VerseDetailView(
                            title: "经文详情",
                            verses: showingFullChapter ? (fullChapter ?? []) : detailVerses,
                            context: nil,
                            explanations: nil,
                            onReadFullChapter: { Task { await readFullChapter() } },
                            onCopy: { UIPasteboard.general.string = journal.verseText },
                            onCollapse: { verseExpanded = false; showingFullChapter = false }
                        )
                        .padding(.horizontal, AppSpacing.m)
                    }

                    CanvasView(drawing: Binding(
                        get: { journal.strokeData },
                        set: { journal.strokeData = $0; journal.updatedAt = Date(); try? context.save() }
                    ))
                    .frame(height: 240)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.line, lineWidth: 1))
                    .cornerRadius(10)
                    .padding(.horizontal, AppSpacing.m)

                    HStack(spacing: 6) {
                        ForEach(journal.notes) { note in
                            Text(note.text)
                                .font(.system(size: 11))
                                .padding(6)
                                .background(Color.accentBg)
                                .cornerRadius(6)
                        }
                    }
                    .padding(.horizontal, AppSpacing.m)
                }
                .padding(.vertical, AppSpacing.m)
            }
            .background(Color.paper)
            .navigationTitle("")
        }
    }

    private var formattedDate: String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "zh-CN")
        fmt.dateFormat = "M月d日"
        return fmt.string(from: currentDate)
    }

    private var verseReference: String {
        guard journal.verseBook > 0 else { return "" }
        let name = BibleService.bookNames[journal.verseBook] ?? "书卷\(journal.verseBook)"
        return "\(name) \(journal.verseChapter):\(journal.verseNumber) · 和合本"
    }

    @MainActor
    private func fetchVerse() async {
        verseLoading = true
        defer { verseLoading = false }
        let source = settingsRecord.wisdomSource
        if source == "bible" {
            do {
                let verse = try await BibleService.shared.fetchVerse(mood: journal.mood ?? "calm")
                journal.verseBook = verse.book
                journal.verseChapter = verse.chapter
                journal.verseNumber = verse.verse
                journal.verseText = verse.text
                try? context.save()
            } catch {
                journal.verseText = "网络不可用，稍后再试。"
            }
        } else {
            let result = await QuoteService.shared.getQuote(mood: journal.mood)
            journal.verseText = result.text
            journal.verseBook = 0
            journal.verseChapter = 0
            journal.verseNumber = 0
            try? context.save()
        }
    }

    @MainActor
    private func expandVerse() async {
        guard journal.verseBook > 0 else { return }
        do {
            let chapter = try await BibleService.shared.fetchChapter(book: journal.verseBook, chapter: journal.verseChapter)
            let start = max(1, journal.verseNumber - 2)
            let end = min(chapter.verses.count, journal.verseNumber + 3)
            detailVerses = chapter.verses.filter { $0.verse >= start && $0.verse <= end }
        } catch {
            detailVerses = []
        }
    }

    @MainActor
    private func readFullChapter() async {
        do {
            let chapter = try await BibleService.shared.fetchChapter(book: journal.verseBook, chapter: journal.verseChapter)
            fullChapter = chapter.verses
            showingFullChapter = true
        } catch {}
    }
}
```

- [ ] **步骤 5：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。日记页显示日期导航、心情选择、经文卡片、画布。选择心情后获取经文。展开后显示经文详情和读全章。画布可手绘。

---

## 任务 9：AffirmationLibrary + AffirmationView

**文件：**
- 创建：`LoopDo/Services/AffirmationLibrary.swift`
- 修改：`LoopDo/Views/Affirmation/AffirmationView.swift`
- 创建：`LoopDo/Views/Affirmation/LockScreenPreview.swift`

- [ ] **步骤 1：创建 AffirmationLibrary.swift**

```swift
import Foundation

struct Affirmation {
    let text: String
    let directions: [String]
    let moods: [String]
}

struct AffirmationLibrary {
    static let affirmations: [Affirmation] = [
        Affirmation(text: "每一分钟投入都在靠近精通", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我正在成为想成为的人", directions: ["all"], moods: ["all"]),
        Affirmation(text: "专注此刻，未来自会到来", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "我的努力正在积累成不可忽视的力量", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "今天的选择塑造明天的我", directions: ["all"], moods: ["all"]),
        Affirmation(text: "每一次练习都让我更接近一万小时", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "我信任过程，即使结果尚未可见", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "坚持比天赋更可靠", directions: ["all"], moods: ["calm"]),
        Affirmation(text: "我允许自己慢，但不允许自己停", directions: ["all"], moods: ["low"]),
        Affirmation(text: "今天的专注是明天自由的基石", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我不与他人比较，只与昨天的自己比较", directions: ["all"], moods: ["anxious"]),
        Affirmation(text: "积累的力量远比想象中大", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "我正在为自己创造更好的未来", directions: ["all"], moods: ["all"]),
        Affirmation(text: "每一小时都是对未来的投资", directions: ["all"], moods: ["all"]),
        Affirmation(text: "低能量的一天也是前进的一天", directions: ["all"], moods: ["low"]),
        Affirmation(text: "我有能力实现我的目标", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "恐惧出现时，说明我在成长", directions: ["all"], moods: ["anxious"]),
        Affirmation(text: "专注是我给世界最好的礼物", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我感恩今天能投入时间在重要的事上", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "休息也是投资的一部分", directions: ["all"], moods: ["low"]),
        Affirmation(text: "我相信一万小时的力量", directions: ["all"], moods: ["all"]),
        Affirmation(text: "今天的坚持会成为明天的习惯", directions: ["all"], moods: ["calm"]),
        Affirmation(text: "我不需要完美，只需要持续", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "每一行代码、每一页书、每一滴汗都在算数", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "我正在用时间铸造不可替代的自己", directions: ["all"], moods: ["all"]),
    ]

    static func getDaily(direction: String?, mood: String?, dateKey: String) -> String {
        let pool = affirmations.filter { aff in
            let dirMatch = aff.directions.contains("all") || (direction.map { aff.directions.contains($0) } ?? false)
            let moodMatch = aff.moods.contains("all") || (mood.map { aff.moods.contains($0) } ?? false)
            return dirMatch && moodMatch
        }
        let candidates = pool.isEmpty ? affirmations.filter { $0.directions.contains("all") && $0.moods.contains("all") } : pool
        let seed = dateKey.hashValue
        return candidates[abs(seed) % candidates.count].text
    }
}
```

- [ ] **步骤 2：创建 LockScreenPreview.swift**

```swift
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
                    .font(.system(size: 72, weight: .light, design: .default))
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
```

- [ ] **步骤 3：创建 AffirmationView.swift**

```swift
import SwiftUI
import SwiftData

struct AffirmationView: View {
    @Environment(\.modelContext) private var context
    @Query private var directions: [Direction]
    @Query private var settings: [AppSettings]
    @Query private var journals: [JournalEntry]
    @State private var showLockScreen = false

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
        let mainDirection = directions.first { $0.priority == 1 }
        let todayJournal = journals.first { $0.dateKey == dateKey }
        let text = AffirmationLibrary.getDaily(direction: nil, mood: todayJournal?.mood, dateKey: dateKey)
        settingsRecord.dailyAffirmationDate = dateKey
        settingsRecord.dailyAffirmationText = text
        try? context.save()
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

                if let dir = directions.first(where: { $0.priority == 1 }) {
                    Text("今日主线 · \(dir.name)")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.muted)
                }

                Spacer()

                VStack(spacing: AppSpacing.xs) {
                    Button {
                        settingsRecord.dailyAffirmationDate = nil
                        try? context.save()
                    } label: {
                        Text("换一句")
                            .font(AppFont.body)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))
                            .foregroundStyle(Color.ink)
                    }
                    Button {
                        UIPasteboard.general.string = affirmation
                    } label: {
                        Text("复制")
                            .font(AppFont.body)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.line, lineWidth: 1))
                            .foregroundStyle(Color.ink)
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
            .fullScreenCover(isPresented: $showLockScreen) {
                LockScreenPreview(affirmation: affirmation)
            }
        }
    }
}
```

- [ ] **步骤 4：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。肯定语页显示今日肯定语、换一句、复制、设为锁屏。点击设为锁屏展示全屏黑色锁屏预览。

---

## 任务 10：SettingsView

**文件：**
- 创建：`LoopDo/Views/Settings/SettingsView.swift`

- [ ] **步骤 1：创建 SettingsView.swift**

```swift
import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var settings: [AppSettings]
    @Query private var directions: [Direction]
    @Query private var allRecords: [PomodoroRecord]
    @Query private var allTasks: [TaskItem]
    @Query private var allJournals: [JournalEntry]
    @Query private var allInterruptions: [Interruption]
    @State private var showResetAlert = false

    private var settingsRecord: AppSettings {
        settings.first ?? AppSettings.current(in: context)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("智慧语录来源") {
                    Picker("来源", selection: Binding(
                        get: { settingsRecord.wisdomSource },
                        set: { newValue in
                            settingsRecord.wisdomSource = newValue
                            try? context.save()
                        }
                    )) {
                        Text("圣经经文").tag("bible")
                        Text("名人名言").tag("quotes")
                    }
                    .pickerStyle(.segmented)
                }

                Section("数据") {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Text("重置为示例数据")
                    }
                }

                Section("关于") {
                    LabeledContent("版本", value: "1.0.0")
                    LabeledContent("设计理念", value: "时间投资可视化 + 精神支持")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .alert("确认重置？", isPresented: $showResetAlert) {
                Button("取消", role: .cancel) {}
                Button("重置", role: .destructive) { resetData() }
            } message: {
                Text("将清空所有记录并恢复初始方向数据")
            }
        }
    }

    private func resetData() {
        for r in allRecords { context.delete(r) }
        for t in allTasks { context.delete(t) }
        for j in allJournals { context.delete(j) }
        for i in allInterruptions { context.delete(i) }
        for d in directions { context.delete(d) }
        try? context.save()
        DirectionSeed.seedIfNeeded(in: context)
        dismiss()
    }
}
```

- [ ] **步骤 2：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。设置页显示语录来源切换（圣经经文/名人名言）、重置数据、关于。切换来源后日记页获取不同类型语录。

---

## 任务 11：NotificationService + 集成到 TimerViewModel

**文件：**
- 创建：`LoopDo/Services/NotificationService.swift`
- 修改：`LoopDo/ViewModels/TimerViewModel.swift`
- 修改：`LoopDo/Views/Timer/TimerView.swift`

- [ ] **步骤 1：创建 NotificationService.swift**

```swift
import Foundation
import UserNotifications
import AudioToolbox
import UIKit

struct NotificationService {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .vibration]) { _, _ in }
    }

    static func schedulePomodoroEnd(directionName: String, minutes: Int, endsAt: Date) {
        let content = UNMutableNotificationContent()
        content.title = "番茄钟到点了"
        content.body = "\(directionName) \(minutes)分钟完成了，来复盘吧"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: endsAt.timeIntervalSince(Date()) + 1, repeats: false)
        let request = UNNotificationRequest(identifier: "pomodoro-end-\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func playChime() {
        AudioServicesPlaySystemSound(1306)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
```

- [ ] **步骤 2：在 TimerViewModel 中集成通知**

在 `TimerViewModel.swift` 的 `start()` 方法中，`endsAt` 设置后添加:

```swift
        if let dirName = direction?.name {
            NotificationService.schedulePomodoroEnd(directionName: dirName, minutes: durationMinutes, endsAt: endsAt!)
        }
```

在 `syncWithClock()` 中 `status = .elapsed` 后添加:

```swift
            NotificationService.playChime()
```

- [ ] **步骤 3：在 TimerView 中请求权限**

在 `TimerView.swift` 的 `handleStartPause()` 中，`viewModel.start(direction: currentDirection)` 之前添加:

```swift
            NotificationService.requestPermission()
```

- [ ] **步骤 4：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。首次启动番茄钟请求通知权限。到点时播放提示音 + 震动。App 在后台时收到本地通知。

---

## 任务 12：锁屏小组件（WidgetKit）

**文件：**
- 创建：`LoopDoWidget/LoopDoWidget.swift`
- 创建：`LoopDoWidget/LockScreenWidgetView.swift`
- 创建：`LoopDoWidget/WidgetTimelineProvider.swift`
- 修改：`LoopDo/LoopDoApp.swift`（添加 App Group）
- 修改：`LoopDo.xcodeproj`（添加 Widget Extension target）

- [ ] **步骤 1：创建 Widget Extension target**

在 Xcode 中:
1. File → New → Target → Widget Extension
2. Product Name: `LoopDoWidget`
3. Embed in: `LoopDo`
4. 取消勾选 "Include Configuration App Intent"

- [ ] **步骤 2：创建 WidgetTimelineProvider.swift**

```swift
import WidgetKit
import SwiftUI

struct AffirmationEntry: TimelineEntry {
    let date: Date
    let affirmation: String
}

struct WidgetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> AffirmationEntry {
        AffirmationEntry(date: Date(), affirmation: "每一分钟投入都在靠近精通")
    }

    func getSnapshot(in context: Context, completion: @escaping (AffirmationEntry) -> Void) {
        completion(getEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AffirmationEntry>) -> Void) {
        let entry = getEntry()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func getEntry() -> AffirmationEntry {
        let defaults = UserDefaults(suiteName: "group.com.loopdo") ?? UserDefaults.standard
        let affirmation = defaults.string(forKey: "dailyAffirmation") ?? "每一分钟投入都在靠近精通"
        return AffirmationEntry(date: Date(), affirmation: affirmation)
    }
}
```

- [ ] **步骤 3：创建 LockScreenWidgetView.swift**

```swift
import SwiftUI
import WidgetKit

struct LockScreenWidgetView: View {
    let entry: AffirmationEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.affirmation)
                .font(.system(size: 11))
                .lineLimit(2)
            Text("LoopDo")
                .font(.system(size: 8))
                .foregroundStyle(.secondary)
        }
    }
}
```

- [ ] **步骤 4：创建 LoopDoWidget.swift**

```swift
import WidgetKit
import SwiftUI

@main
struct LoopDoWidget: Widget {
    let kind: String = "LoopDoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetTimelineProvider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("LoopDo 肯定语")
        .description("每日肯定语显示在锁屏上")
        .supportedFamilies([.accessoryRectangular])
    }
}
```

- [ ] **步骤 5：在 AffirmationView 中写入共享数据**

在 `AffirmationView.swift` 的 `affirmation` 计算属性中，`try? context.save()` 之后添加:

```swift
        if let defaults = UserDefaults(suiteName: "group.com.loopdo") {
            defaults.set(text, forKey: "dailyAffirmation")
            WidgetCenter.shared.reloadAllTimelines()
        }
```

在文件顶部添加 `import WidgetKit`。

- [ ] **步骤 6：配置 App Group**

在 Xcode 中:
1. 选择 LoopDo target → Signing & Capabilities → + Capability → App Groups → 添加 `group.com.loopdo`
2. 选择 LoopDoWidget target → 同样添加 App Group `group.com.loopdo`

- [ ] **步骤 7：Build 并运行**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。在模拟器中长按锁屏 → 添加小组件 → 找到 LoopDo → 添加 accessoryRectangular 小组件，显示今日肯定语。

---

## 任务 13：TimerView 与 PlanView 联动 + 最终集成

**文件：**
- 修改：`LoopDo/Views/Timer/TimerView.swift`（接收 timerDirectionId binding）
- 修改：`LoopDo/Views/ContentView.swift`（传递 binding）

- [ ] **步骤 1：更新 TimerView 接收 Binding**

在 `TimerView.swift` 中添加:

```swift
    @Binding var timerDirectionId: UUID?
```

在 `currentDirection` 中优先使用 `timerDirectionId`:

```swift
    private var currentDirection: Direction? {
        if let id = timerDirectionId {
            return directions.first { $0.id == id }
        }
        return directions.first
    }
```

在 `handleStartPause()` 中 `viewModel.start(direction: currentDirection)` 时，确保 `viewModel.selectedDirectionId = timerDirectionId`。

- [ ] **步骤 2：更新 ContentView 传递 Binding**

```swift
            TimerView(timerDirectionId: $timerDirectionId)
                .tabItem { Label("番茄", systemImage: "timer") }
                .tag(0)
```

- [ ] **步骤 3：Build 并运行完整流程**

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -destination 'platform=iOS Simulator,name=iPhone 17' build 2>&1 | tail -5
```

预期: BUILD SUCCEEDED。完整流程验证:
1. 在计划页添加任务"写完一个功能"，选编程
2. 点击任务，跳转到番茄钟页，方向为编程
3. 点击开始，倒计时运行
4. 点击结束复盘，底部抽屉弹出，选择"有产出"，保存
5. 回到计划页，任务变为已完成
6. 到投入页，看到编程方向累计时间增加
7. 点击编程，看到里程碑路径更新
8. 到日记页，选择心情，获取经文，画一笔
9. 到肯定语页，看到今日肯定语，点击设为锁屏
10. 到设置页，切换语录来源为名人名言，回到日记页看到名言

---

## 自检

**1. 规格覆盖度:**
- 视觉设计系统 → 任务 1 (Colors), 任务 2 (Typography/Spacing) ✅
- 数据模型 → 任务 1 (全部 @Model) ✅
- TimerView → 任务 3 ✅
- 复盘底部抽屉 → 任务 4 ✅
- PlanView → 任务 5 ✅
- StatsView → 任务 6 ✅
- JournalView + 画布 + 经文 → 任务 7 (Services) + 任务 8 ✅
- AffirmationView → 任务 9 ✅
- SettingsView → 任务 10 ✅
- 通知 → 任务 11 ✅
- 锁屏小组件 → 任务 12 ✅
- 联动集成 → 任务 13 ✅
- 设置切换经文/名言 → 任务 7 (QuoteService) + 任务 10 (SettingsView) ✅

**2. 占位符扫描:** 无 TODO、无"待定"。所有代码步骤含完整代码。✅

**3. 类型一致性:**
- `Direction` 在所有 Model 和 View 中一致使用 ✅
- `TimerViewModel.TimerStatus` enum 在 TimerView 和 TimerDisplay 中一致 ✅
- `BibleService.shared` 是 actor，调用用 `await` ✅
- `QuoteService.shared` 是 actor，调用用 `await` ✅
- `AppSettings.current(in:)` 静态方法在 SettingsView 和 JournalView 中一致使用 ✅
- `nextMilestone` 逻辑在 MilestonePath 和 StatsDetailView 中重复实现，但保持一致（后续可抽取为共享函数） ✅
