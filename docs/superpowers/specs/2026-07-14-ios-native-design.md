# LoopDo 原生 iOS App 设计规格

日期: 2026-07-14

## 概述

将 LoopDo 从 PWA 转为原生 iOS 应用。核心定位：时间投资追踪工具（一万小时定律）+ 显化辅助（每日肯定语 + 锁屏小组件 + 智慧语录）。极简纸感视觉风格。先免费，核心价值是"时间投资可视化 + 精神支持"。用户可在设置中切换"经文"或"名人名言"作为日记页的智慧语录来源，增加灵活性。

## 1. 技术栈

| 层 | 技术 |
|---|---|
| UI 框架 | SwiftUI（iOS 17+） |
| 持久化 | SwiftData（ModelContainer + @Model） |
| 画布 | PencilKit（PKCanvasView） |
| 锁屏小组件 | WidgetKit（AccessoryWidgetGroup） |
| 计时通知 | UserNotifications（本地通知） |
| 经文 API | bolls.life REST API（URLSession） |
| 名人名言 | 内置 WisdomLibrary（中文）+ ZenQuotes API（英文，免费无 key） |
| 架构 | MVVM（@Observable view models） |

## 2. 视觉设计系统

### 2.1 设计方向

极简纸感工具风。温暖米白底，墨黑文字，沉稳番茄红仅用于关键操作。标题用衬线体增加纸感，正文用系统无衬线。

### 2.2 色彩系统

| 名称 | 值 | 用途 |
|---|---|---|
| paper | `#FAF8F4` | 页面背景 |
| card | `#FFFFFF` | 卡片背景 |
| ink | `#2C2825` | 主文字 |
| muted | `#A8A39D` | 辅助文字 |
| line | `#E8E4DD` | 分隔线、边框 |
| lineSoft | `#F0EDE8` | 进度条底色 |
| accent | `#C44838` | 强调色 |
| accentBg | `#FFF5F4` | 强调色浅底 |

SwiftUI Color extension 集中定义。

### 2.3 字体

- 标题/大数字: `.custom("Georgia", size:)`，CJK 回退到 Songti SC
- 正文/UI: `.system`（SF Pro + PingFang SC）
- 数字: `.monospacedDigit()`
- 标题 letter-spacing: 不适用于 CJK

### 2.4 几何

- 按钮圆角: `8px`
- 卡片圆角: `12px`
- 底部抽屉圆角: `20px` top
- 最小触摸区域: `44pt`
- 间距基准: `8pt`（8/12/16/20/24）

### 2.5 动画

- 计时圆点脉冲: `opacity 1 → 0.4 → 1`，`1.5s repeat`
- 按钮按下: `scaleEffect(0.97)` + `easeOut 120ms`
- 底部抽屉: `transition(.move(edge: .bottom))`，`spring(duration: 0.3)`
- 进度条: `width` 过渡，`easeOut 400ms`

## 3. 数据模型（SwiftData）

### 3.1 Direction（方向）

```swift
@Model final class Direction {
    var id: UUID
    var name: String
    var goal: String
    var totalMinutes: Int
    var todayPlanMinutes: Int
    var priority: Int
}
```

### 3.2 PomodoroRecord（番茄记录）

```swift
@Model final class PomodoroRecord {
    var id: UUID
    var direction: Direction?
    var minutes: Int
    var completed: String  // "有产出" | "有点卡" | "被打断"
    var blocked: Bool
    var blocker: String
    var nextAction: String
    var createdAt: Date
}
```

### 3.3 Task（每日任务）

```swift
@Model final class Task {
    var id: UUID
    var text: String
    var direction: Direction?
    var status: String  // "pending" | "running" | "done"
    var createdAt: Date
    var pomodoroRecord: PomodoroRecord?
    var completedAt: Date?
}
```

### 3.4 JournalEntry（日记）

```swift
@Model final class JournalEntry {
    var id: UUID
    var dateKey: String  // "2026-07-14"
    var mood: String?  // "grateful" | "calm" | "low" | "anxious"
    var verseBook: Int
    var verseChapter: Int
    var verseNumber: Int
    var verseText: String
    var strokeData: Data  // PKDrawing 序列化
    var notes: [Note]  // 关系
    var createdAt: Date
    var updatedAt: Date
}

@Model final class Note {
    var id: UUID
    var text: String
    var x: Double
    var y: Double
    var rotate: Double
    var journal: JournalEntry?
}
```

### 3.5 Interruption（干扰）

```swift
@Model final class Interruption {
    var id: UUID
    var text: String
    var direction: Direction?
    var createdAt: Date
}
```

### 3.6 AppSettings（设置）

```swift
@Model final class AppSettings {
    var id: UUID
    var wisdomSource: String  // "bible" | "quotes"
    var dailyAffirmationDate: String?  // "2026-07-14"
    var dailyAffirmationText: String?
}
```

首次启动时创建单例记录。`wisdomSource` 控制日记页语录来源: "bible" 用 bolls.life API，"quotes" 用内置 WisdomLibrary。

### 3.7 预置数据

4 个方向: 英语/编程/产品/健身，与现有 starterState 一致。首次启动时 seed。

## 4. 页面结构

### 4.1 导航

`TabView` 底部 5 项:

| Tab | 图标 | 页面 |
|---|---|---|
| 番茄 | `timer` | TimerView |
| 计划 | `checklist` | PlanView |
| 投入 | `chart.line.uptrend.xyaxis` | StatsView |
| 日记 | `square.and.pencil` | JournalView |
| 肯定语 | `sun.max` | AffirmationView |

### 4.2 TimerView（番茄钟）

**布局**（垂直居中）:

1. 顶部: eyebrow "Focus timer" + 标题 "LoopDo"（Georgia）+ 重置按钮（右上角）
2. 状态指示器: 小圆点（accent 色）+ "投入"/"专注中"/"已到点"
3. 大数字: `52pt` Georgia serif，tabular nums
4. 进度条: `180pt` 宽，`2pt` 高
5. 主线信息: "今日主线 · 编程 · 1h30m"
6. 当前方向卡: "现在做" + 方向名 + 累计 + 目标
7. 时长选择: 10m / 25m 两个按钮（8px 圆角，选中 accent 底）
8. 更多设置（折叠）: 换方向、5/15/45m、低能量模式
9. 主按钮: "开始"/"暂停"/"复盘"（ink 底 paper 字）
10. 次按钮: "结束复盘"

**计时逻辑**:
- `Timer.publish` 每秒 tick
- `endsAt` Date 存储，前后台切换时用 `Date()` 差值校准
- `scenePhase` 变化时触发校准
- 到点时发本地通知 + 系统声音 + 震动

**复盘底部抽屉**:
- `sheet` presentation（iOS 底部抽屉样式）
- grab handle + "这轮怎么样？" + 方向/时长
- 3 个快选标签: "有产出"/"有点卡"/"被打断"
- 备注输入框（可选，单行）
- 下一轮预填 + 可编辑
- 保存按钮

### 4.3 PlanView（计划）

1. 标题: "今天做什么" + 日期 + 合计
2. 添加任务栏: TextField + 方向 Picker + 确认
3. 任务列表:
   - 待开始: 空心方框 + 文字 + 方向标签 + "点击开始"
   - 专注中: accent 边框 + "● 专注中 · XX:XX 剩余"
   - 已完成: 半透明 + 勾选 + 划线
4. 编排建议（只读）
5. 干扰收集: 输入框 + 列表 + 清空

点击任务启动对应方向番茄钟，切换到 TimerView。

### 4.4 StatsView（投入）

**概览**:
- 每个方向一行: 名称 + 累计时数 + 进度条 + "还差 XXh 到 {里程碑}"
- 点击进入详情

**详情**:
- 返回按钮
- 方向名 + 目标
- 大数字: 累计时数
- 下一里程碑卡片: 目标 + 距离 + 百分比 + 预估天数
- 里程碑路径: 已完成（实心勾）/ 当前（半透明环）/ 未来（空心）
- 该方向记录列表

**里程碑规则**:
```
10h 入门 → 50h 上手 → 100h 熟练 → 1000h 精通 → 2000h/3000h/.../9000h → 10000h 大师
```
下一里程碑计算: < 10h → 10h; < 50h → 50h; < 100h → 100h; < 1000h → 1000h; >= 1000h → ceil(h/1000)*1000; >= 10000h → 已达成。

### 4.5 JournalView（日记）

1. 日期导航: ‹ 7月14日 ›
2. 心情选择: 4 种（🙏感恩 😐平静 😔低落 😤焦躁），单选
3. 智慧语录卡片（根据设置切换来源）:
   - 收起: 一句语录 + 出处 + "展开全文"
   - 展开: 完整段落 + 上下文 + 关键词解释 + 换一句/复制/读全文
   - 来源为 "bible" 时: 经文卡片，展开有上下文/解释/读全章
   - 来源为 "quotes" 时: 名人名言卡片，展开有作者简介/相关名言
4. 统一画布: PKCanvasView + 便签 overlay
5. 工具栏: 画笔/文字/橡皮 + 3 色选择

**经文 API**（wisdomSource == "bible" 时调用）:
- 随机: `GET https://bolls.life/get-random-verse/CUV/`
- 搜索: `GET https://bolls.life/v2/find/CUV?search={keyword}`
- 全章: `GET https://bolls.life/get-text/CUV/{book}/{chapter}/`
- 5 秒超时，失败显示"网络不可用"

**心情关键词映射**:
- 感恩: "喜乐"/"感谢"/"恩典"
- 平静: "平安"/"安息"/"安稳"
- 低落: "安慰"/"怜悯"/"力量"
- 焦躁: "忧虑"/"不要怕"/"信心"

**名人名言库**（wisdomSource == "quotes" 时调用）:

两种来源混合使用:

1. **内置中文库** `WisdomLibrary`（离线，主来源）:

```swift
struct WisdomLibrary {
    static let quotes: [Quote] = [
        Quote(text: "专注于过程，而非结果", author: "比尔·沃尔什", bio: "NFL 教练，以体系化训练著称", moods: ["grateful", "calm"]),
        Quote(text: "你不必每天都很棒，只要比昨天好一点", author: "詹姆斯·克利尔", bio: "《原子习惯》作者", moods: ["low", "anxious"]),
        // ... 约 60-80 条中文名言
    ]
}
```

2. **ZenQuotes API** `https://zenquotes.io/api/random`（在线，补充来源）:
- 免费，无需 API key
- 返回 `[{"q":"quote","a":"author","i":"image_url","h":"html"}]`
- 英文内容，直接显示原文（不做翻译，保留原味）
- 5 秒超时，失败回退到内置库

**获取逻辑**:
- 每次获取名言时，50% 概率从内置库取，50% 概率从 ZenQuotes API 取
- ZenQuotes 失败时回退到内置库
- 内置库按 mood 匹配，ZenQuotes 随机取
- 展开详情时: 内置库显示作者简介 + 相关名言；ZenQuotes 显示作者名 + 原文

**展开详情**:
- 完整名言 + 作者
- 作者简介（内置库有，ZenQuotes 无则显示"暂无简介"）
- 2-3 条同作者或同主题的 Related Quotes（内置库有，ZenQuotes 无则省略）
- 换一句 / 复制

**画布**:
- PencilKit PKCanvasView，支持手指和 Apple Pencil
- 便签用 SwiftUI overlay，绝对定位，可拖拽
- strokeData 序列化为 PKDrawing Data 存 SwiftData
- 3 色: accent / ink / muted

### 4.6 AffirmationView（肯定语）— 新增

1. 今日肯定语卡片: 大字 Georgia serif，居中
2. 来源方向: 显示当前主线方向
3. 心情标签: 显示当前日记心情（如有）
4. 操作: "换一句" / "设为锁屏" / "复制"
5. 锁屏预览: 点击"设为锁屏"展示锁屏风格预览，用户可截图保存
6. 肯定语历史列表: 最近 7 条

**肯定语模板库**:
内置 `AffirmationLibrary`，按方向 + 心情索引:

```swift
struct AffirmationLibrary {
    static let affirmations: [Affirmation] = [
        Affirmation(text: "每一分钟投入都在靠近精通", directions: ["programming", "english", "product", "health"], moods: ["grateful", "calm"]),
        Affirmation(text: "我正在成为想成为的人", directions: ["all"], moods: ["all"]),
        Affirmation(text: "专注此刻，未来自会到来", directions: ["all"], moods: ["anxious", "low"]),
        // ... 约 50-80 条
    ]
}
```

匹配逻辑: 先按 direction 精确匹配 + mood 匹配，无结果则取 `directions: ["all"]` + `moods: ["all"]`，每日随机取一条，存 SwiftData 避免重复。

### 4.7 锁屏小组件（WidgetKit）— 新增

**Widget target**: LoopDoWidget

**类型**: `accessoryRectangular`（锁屏矩形小组件）

**显示内容**:
- 肯定语文字（截断到 2 行）
- "LoopDo" 小字标识

**数据共享**: App Group + UserDefaults（suite name）共享今日肯定语

**刷新**: `TimelineProvider` 每 1 小时刷新，或在 App 中保存新肯定语时触发 `WidgetCenter.shared.reloadAllTimelines()`

**不做的**: Home Screen widget（先只做锁屏）、Interactive widget

## 5. 计时通知

### 5.1 本地通知

番茄钟到点时发送本地通知:
- 标题: "番茄钟到点了"
- 正文: "{方向名} {时长}分钟完成了，来复盘吧"
- 声音: `.default`
- 震动: 系统默认

### 5.2 前台提醒

App 在前台时:
- `AudioServicesPlaySystemSound` 播放短促提示音
- `UIImpactFeedbackGenerator` 触发震动

### 5.3 权限请求

首次启动番茄钟时请求通知权限。拒绝后仅前台提醒。

## 6. 商业逻辑

### 6.1 当前阶段: 免费

所有功能免费，无内购，无广告。

### 6.2 核心价值

1. **时间投资可视化**: 一万小时渐进式里程碑，让长期投入可见
2. **精神支持**: 经文 + 肯定语，陪伴专注过程
3. **每日仪式感**: Plan → 番茄钟 → 复盘 → 日记 → 肯定语，形成闭环

### 6.3 未来可能（不在本次范围）

- 高级肯定语包（付费解锁）
- 自定义方向编辑（付费）
- 数据导出（付费）
- AI 生成个性化肯定语（订阅）

## 7. 设置页

### 7.1 入口

TimerView 右上角的重置按钮改为齿轮图标，点击进入 SettingsView（`sheet` 或 `NavigationLink`）。

### 7.2 设置项

| 设置项 | 类型 | 说明 |
|---|---|---|
| 智慧语录来源 | Picker（二选一） | "圣经经文"（默认）/ "名人名言" |
| 重置示例数据 | 按钮 | 恢复 4 个方向的初始数据，清空所有记录 |
| 关于 | 文本 | 版本号、设计理念 |

### 7.3 交互

- 切换语录来源后立即生效，日记页刷新当前语录
- 切换来源不清空已有日记数据，仅影响新获取的语录
- 已有日记中存储的语录文字不变（保留历史记录）
- 重置数据前弹确认 Alert

## 8. 项目结构

```
LoopDo/
├── LoopDoApp.swift              # App 入口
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
│   ├── ContentView.swift         # TabView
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
│   │   └── CanvasView.swift      # PKCanvasView UIViewRepresentable
│   └── Affirmation/
│       ├── AffirmationView.swift
│       └── LockScreenPreview.swift
│   └── Settings/
│       └── SettingsView.swift
├── Services/
│   ├── BibleService.swift        # bolls.life API
│   ├── WisdomLibrary.swift       # 内置名人名言库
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

## 9. 不做的事情

- 不做用户系统/登录
- 不做云同步
- 不做内购/付费墙
- 不做 AI 生成内容（用内置模板）
- 不做 Home Screen widget（先只做锁屏）
- 不做任务拖拽排序/编辑/删除
- 不做日记日历选择器
- 不做多日日记合并查看
- 不做经文收藏/笔记功能
- 不做自定义方向编辑
- 不做数据导出
