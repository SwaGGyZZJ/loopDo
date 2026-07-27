# LoopDo 打卡积分 + 奖品兑换系统设计规格

日期: 2026-07-14

## 概述

在现有投入页基础上增加打卡积分 + 奖品兑换系统。用户可为每个方向设定多个独立打卡目标（如"编程30分钟"），完成番茄钟后自动判定打卡，获得自定义积分。连击天数触发徽章。积分可兑换用户自定义奖品。去掉固定里程碑（10h/50h/100h等），改为用户自定义打卡目标驱动。Duolingo 式通知+弹窗鼓励。

## 1. 数据模型

### 1.1 CheckInGoal（打卡目标）

```swift
@Model final class CheckInGoal {
    var id: UUID
    var direction: Direction?
    var title: String           // "编程30分钟"
    var targetMinutes: Int      // 30
    var points: Int             // 20
    var streak: Int             // 当前连击天数
    var lastCheckInDate: String? // "2026-07-14"
    var totalCheckIns: Int      // 累计打卡次数
    var createdAt: Date
    var isActive: Bool
}
```

### 1.2 Reward（奖品）

```swift
@Model final class Reward {
    var id: UUID
    var title: String           // "看一部电影"
    var cost: Int               // 200
    var redeemed: Bool
    var redeemedAt: Date?
    var createdAt: Date
}
```

### 1.3 Badge（徽章）

```swift
@Model final class Badge {
    var id: UUID
    var goal: CheckInGoal?
    var type: String            // "bronze" | "silver" | "gold"
    var threshold: Int          // 7 | 30 | 100
    var earnedAt: Date
}
```

### 1.4 积分记录

```swift
@Model final class PointRecord {
    var id: UUID
    var points: Int             // 正数=获得, 负数=兑换
    var reason: String          // "编程30分钟打卡" / "兑换：看一部电影"
    var goal: CheckInGoal?
    var createdAt: Date
}
```

### 1.5 AppSettings 扩展

新增字段:
```swift
    var totalPoints: Int        // 当前可用积分
    var lastEncouragementDate: String? // 避免同一天重复弹窗
```

## 2. 打卡逻辑

### 2.1 自动打卡判定

在 `ReviewSheet.saveReview()` 之后，调用 `CheckInService.checkAutoCheckIns(direction:minutes:context:)`:

1. 查询该方向所有 `isActive == true` 的 CheckInGoal
2. 计算该方向今日已完成的番茄总时长（从 PomodoroRecord 聚合）
3. 如果今日总时长 >= goal.targetMinutes 且今日未打卡（lastCheckInDate != today）:
   - 更新 lastCheckInDate = today
   - streak += 1
   - totalCheckIns += 1
   - totalPoints += goal.points
   - 创建 PointRecord
   - 检查徽章: streak == 7 → bronze, == 30 → silver, == 100 → gold
4. 断线判定: 每次打开 App 时检查，如果 lastCheckInDate 不是昨天也不是今天 → streak = 0

### 2.2 积分变动

- 获得积分: 打卡成功时 totalPoints += goal.points
- 兑换奖品: totalPoints -= reward.cost, reward.redeemed = true
- 积分不足时不可兑换

## 3. 徽章规则

| 徽章 | 连击天数 | 视觉 |
|---|---|---|
| 铜 | 7 天 | 🥉 铜色圆形 |
| 银 | 30 天 | 🥈 银色圆形 |
| 金 | 100 天 | 🥇 金色圆形 |

每个打卡目标独立计算连击。徽章一旦获得不会丢失（即使断线）。

## 4. Duolingo 式鼓励

### 4.1 通知

- 每天午间（12:00）和晚间（20:00）各一次本地通知
- 文案根据未完成目标动态生成:
  - 有未完成目标: "你还差 X 分钟完成今日打卡，连击 N 天别断了！"
  - 全部完成: "今天的打卡全部完成，太棒了！连击 N 天 🔥"
  - 断线: "连击断了没关系，今天重新开始吧"
- 用 `UNTimeIntervalNotificationTrigger` + 重复

### 4.2 弹窗

- App 从后台回到前台时触发检查
- 如果今日有未完成打卡目标 且 今天还没弹过（lastEncouragementDate != today）:
  - 弹出底部卡片: "还差 X 分钟完成今日打卡" + 今日目标列表 + "去专注"按钮
- 如果今日全部完成:
  - 弹出庆祝卡片: "今日全部打卡完成！获得 N 积分" + "收下"按钮

## 5. 投入页重构

### 5.1 概览页（默认视图）

```
┌─────────────────────────────┐
│ Investment                  │  ← eyebrow
│ 时间投入                     │  ← h2
│                      ⚙️    │  ← 设置
├─────────────────────────────┤
│  ┌─────────────────────┐    │
│  │  320 积分           │    │  ← 大数字，Georgia
│  │  连击 7 天 🔥       │    │  ← 最长连击
│  │  今日 2/3 打卡      │    │  ← 今日进度
│  └─────────────────────┘    │
├─────────────────────────────┤
│  今日打卡                    │
│  ┌───┐ ┌───┐ ┌───┐         │  ← 打卡目标圆形进度
│  │ ✓ │ │ ✓ │ │ ○ │         │  ← 完成=accent填充, 未完成=空心
│  │编程│ │英语│ │健身│         │
│  │30m │ │15m │ │20m │         │
│  └───┘ └───┘ └───┘         │
├─────────────────────────────┤
│  打卡目标                    │
│  编程30分钟  连击7天  20分/次 │  ← 点击进入详情
│  英语15分钟  连击3天  10分/次 │
│  健身20分钟  连击0天  15分/次 │
│  + 添加打卡目标              │
├─────────────────────────────┤
│  奖品兑换                    │
│  看一部电影    200分  [兑换]  │
│  吃一顿火锅    500分  [兑换]  │
│  + 添加奖品                  │
├─────────────────────────────┤
│  徽章                        │
│  🥉 🥈 🥇                   │  ← 已获得徽章
├─────────────────────────────┤
│  最近记录                    │  ← 保留现有
│  ...                        │
└─────────────────────────────┘
```

### 5.2 方向详情页

保留现有里程碑路径（一万小时追踪），增加:
- 该方向的打卡目标列表
- 该方向的徽章
- 该方向的打卡日历（最近30天热力图，简单点阵）

### 5.3 添加打卡目标（sheet）

- 方向选择（Picker）
- 目标标题（TextField，如"编程30分钟"）
- 每日时长门槛（Stepper，5-120分钟，步长5）
- 积分值（Stepper，5-100，步长5）

### 5.4 添加奖品（sheet）

- 奖品名称（TextField）
- 所需积分（Stepper，50-5000，步长50）

### 5.5 精简措施

- 去掉固定里程碑（10h/50h/100h/1000h 等），保留一万小时总进度条作为底部参考线
- 去掉"最近记录"从概览页移到方向详情页
- 概览页只显示打卡+积分+奖品，方向详情页显示里程碑+记录
- 用留白和层次感代替密集信息：卡片间距 20pt，卡片内 padding 16pt

## 6. 界面精简

### 6.1 全局精简原则

- 每 Tab 首屏不超过 3 个信息层次
- 卡片圆角 12pt，间距 20pt，内 padding 16pt
- 主操作按钮统一 18pt semibold，高 50pt
- 辅助信息用 14pt muted 色
- 去掉多余的 Divider，用间距分隔

### 6.2 番茄页精简

- 去掉"更多时长"折叠区，把 5/15/45m 直接放在 10/25m 旁边（横向滚动）
- 去掉"低能量模式"（YAGNI）
- 方向选择器保持横向胶囊

### 6.3 计划页精简

- 去掉"编排建议"（用户不需要系统帮忙排）
- 干扰收集改为可折叠，默认收起
- 任务行高度增大到 60pt，文字 16pt

### 6.4 日记页精简

- 心情选择器缩小到顶部一行
- 经文卡片和画布之间不留间隔，共用一个背景

## 7. 文件变更

### 新增文件

- `Models/CheckInGoal.swift`
- `Models/Reward.swift`
- `Models/Badge.swift`
- `Models/PointRecord.swift`
- `Services/CheckInService.swift`
- `Services/EncouragementService.swift`
- `Views/Stats/CheckInSection.swift` — 打卡目标列表
- `Views/Stats/RewardSection.swift` — 奖品兑换区
- `Views/Stats/BadgeRow.swift` — 徽章行
- `Views/Stats/AddCheckInGoalSheet.swift`
- `Views/Stats/AddRewardSheet.swift`
- `Views/Stats/EncouragementCard.swift` — Duolingo 弹窗

### 修改文件

- `Models/AppSettings.swift` — 新增 totalPoints, lastEncouragementDate
- `Models/Direction.swift` — 无变更
- `Views/Stats/StatsView.swift` — 重构概览页
- `Views/Stats/StatsDetailView.swift` — 增加打卡和徽章
- `Views/Stats/MilestonePath.swift` — 保留但移到详情页底部
- `Views/Timer/ReviewSheet.swift` — saveReview 后调用 CheckInService
- `Views/Timer/TimerView.swift` — 精简更多时长区
- `Views/Plan/PlanView.swift` — 去掉编排建议，干扰收集折叠
- `Views/Journal/JournalView.swift` — 精简
- `LoopDoApp.swift` — onAppear 调用断线检查 + 鼓励弹窗
- `project.yml` — 新增文件纳入编译

## 8. 不做的事情

- 不做积分排行榜（YAGNI）
- 不做社交分享
- 不做奖品图片上传（文字描述即可）
- 不做自定义徽章（系统固定铜银金三种）
- 不做打卡日历的完整月历视图（只做 30 天热力图）
- 不做积分过期机制
- 不做多设备积分同步
