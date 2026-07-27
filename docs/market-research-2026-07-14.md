# 市面畅销 Todo/番茄钟 App 调研报告

日期: 2026-07-14

## 一、畅销榜单（按评论量排序）

### Todo 类

| 应用 | 评分 | 评论量 | 价格 | 核心卖点 |
|---|---|---|---|---|
| Microsoft To Do | 4.72 | 263,736 | 免费 | 微软生态集成、跨平台同步 |
| Me+ Lifestyle Routine | 4.80 | 244,387 | 免费 | 习惯追踪 + 每日例行可视化 |
| Structured | 4.80 | 162,440 | 免费 | 可视化时间线、拖拽排日程、ADHD 友好 |
| Todoist | 4.80 | 127,293 | 免费 | 自然语言输入、50M+用户、项目协作 |
| Google Tasks | 4.80 | 104,897 | 免费 | Google 生态集成、极简 |
| Any.do | 4.63 | 50,308 | 免费 | 语音输入、日历集成 |
| TickTick | 4.86 | 44,424 | 免费 | Todo + 番茄钟 + 习惯 + 日历一体 |
| Things 3 | 4.82 | 27,738 | $9.99 | 付费买断、获奖设计、Today/Upcoming 视图 |

### 番茄钟类

| 应用 | 评分 | 评论量 | 核心卖点 |
|---|---|---|---|
| Productive (Habit) | 4.60 | 91,099 | 习惯追踪 + 提醒 |
| Flora | 4.76 | 82,410 | 种树 + 好友组队专注、强制锁机 |
| Forest | 4.81 | 48,749 | 种树游戏化、白噪音 |
| Focus Keeper | 4.79 | 31,483 | 经典番茄钟、可自定义时长 |
| Focus To-Do | 4.80 | 14,535 | 番茄钟 + 任务管理 + 多平台同步 |

## 二、界面设计总结

### 1. Structured（最值得参考）
- **可视化时间线**：任务排在一天的时间轴上，拖拽调整
- **颜色编码 + 图标**：每个任务可配色和图标
- **收件箱 + 排程**：先快速记录，后排到时间线
- **Live Activities**：番茄钟计时在灵动岛/锁屏实时显示
- **ADHD 友好设计**：字体可调、dyslexia-friendly 字体选项

### 2. Things 3（设计标杆）
- **Today / Upcoming / Anytime / Someday** 四级视图
- **Magic Plus**：拖拽 + 按钮到列表任意位置插入任务
- **极简留白**：大量白色空间，任务行高足够，不拥挤
- **今日聚焦**：每天只看 Today 列表，不过载
- **Widget**：锁屏和桌面都有

### 3. TickTick（功能最全）
- **Todo + 番茄钟 + 习惯打卡 + 日历** 四合一
- **自然语言解析**："明天下午3点开会"自动设时间
- **灵活重复**：自定义重复规则
- **白噪音**：专注时播放

### 4. Forest / Flora（游戏化）
- **种树激励**：专注成功种树，失败树枯死
- **好友组队**：一起专注，互相监督
- **白名单**：专注时允许部分 App 使用

## 三、用户评论高频需求

### 🔴 最高频（多个 App 反复出现）

1. **字体可调 / 字体偏小** — 用户反馈看不清，尤其中文
   > "字体太小了，希望可以调大" — 多个 App
   > Structured 专门做了 dyslexia-friendly 字体 + 字号调节

2. **跨设备同步** — 手机/iPad/Mac/Apple Watch
   > "I love the device sync, but I want more independence for my Apple Watch." — Focus To-Do

3. **数据不丢失** — 更新后数据消失
   > "Update deleted all of my history. Painful." — TickTick

4. **无广告 / 不过度付费墙**
   > "No ads & no subscription. App is not locked behind a paywall." — Focus To-Do ★5
   > "Every single time I tap something, I get a pop-up for premium." — Focus To-Do ★1

5. **简单易上手** — 打开即用，不需要配置
   > "Simple and works as intended." — Focus To-Do ★5
   > "Not too many things going on. Has exactly what it needs." — Focus To-Do ★5

### 🟡 中频

6. **提醒通知可靠** — 到时间必须提醒
   > "Alarm is not automatically going off." — Focus To-Do ★1

7. **小组件好用** — 锁屏/桌面实时显示
   > "The widgets on iPhone are horrendous." — Focus To-Do ★3

8. **可视化时间线** — 看到一天安排
   > Structured 以此为核心卖点，16万评论

9. **任务可拖拽排序** — 自由调整顺序
   > Things 3 的 Magic Plus 被用户高度赞赏

10. **重复任务 / 习惯** — 每日/每周自动重复
    > "Flexible recurring tasks." — TickTick

### 🟢 低频但值得注意

11. **深色模式** — 晚上用不刺眼
12. **数据导出** — 导出 CSV/JSON 备份
13. **Apple Watch 独立运行**
14. **Live Activities** — 灵动岛显示计时
15. **白噪音** — 专注时背景音

## 四、LoopDo 对标差距分析

### 字号对比（最急需修复）

| 元素 | LoopDo 当前 | Things 3 | Structured | 建议 |
|---|---|---|---|---|
| 页面标题 H1 | 22pt Georgia | ~28pt SF | ~26pt | **26pt** |
| 区块标题 H2 | 18pt Georgia | ~22pt | ~20pt | **22pt** |
| 卡片标题 H3 | 16pt Georgia | ~17pt | ~17pt | **18pt** |
| 正文 body | 14pt system | 16pt | 16pt | **16pt** |
| 辅助 caption | 12pt system | 14pt | 13pt | **14pt** |
| 微标签 micro | 10pt system | 12pt | 12pt | **12pt** |
| 计时器数字 | 52pt Georgia | — | — | 52pt（保持） |
| 任务文字 | 13pt system | 16pt | 15pt | **15pt** |
| 经文/名言 | 13-14pt Georgia | — | — | **15pt** |

### 功能差距

| 功能 | 竞品覆盖率 | LoopDo | 优先级 |
|---|---|---|---|
| 字号放大 | 100% | ❌ 偏小 | **P0** |
| 任务拖拽排序 | 80% | ❌ | P1 |
| 重复任务 | 70% | ❌ | P1 |
| 深色模式 | 90% | ❌ | P1 |
| 数据导出 | 60% | ❌ | P2 |
| Live Activities | 40% | ❌ | P2 |
| 白噪音 | 50% | ❌ | P2 |
| Apple Watch | 40% | ❌ | P3 |
| 跨设备同步 | 80% | ❌ | P3 |

### LoopDo 独有优势（保持）

| 优势 | 说明 |
|---|---|
| 一万小时里程碑 | 竞品无此概念，差异化核心 |
| 经文/名言/肯定语三合一 | 精神支持独有 |
| 纸感设计 | 与 Things 3 的极简风格类似但更温暖 |
| 完全免费无广告 | 用户最赞赏的特质 |
| 画布日记 | PencilKit 手绘 + 便签，竞品无 |

## 五、建议改进项

### P0（立即）
1. **全局字号放大** — body 14→16, caption 12→14, micro 10→12, h1 22→26, h2 18→22, h3 16→18
2. **任务文字放大** — 13→15pt
3. **经文/名言放大** — 13→15pt

### P1（近期）
4. **深色模式** — 自动跟随系统
5. **任务拖拽排序** — 长按拖动
6. **重复任务** — 每日/每周自动创建
7. **Live Activities** — 灵动岛显示计时

### P2（后续）
8. **数据导出** — JSON/CSV 备份
9. **白噪音** — 专注时可选背景音
10. **Apple Watch** — 独立计时
