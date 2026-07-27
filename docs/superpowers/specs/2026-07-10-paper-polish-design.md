# LoopDo 渐进式打磨设计规格

日期: 2026-07-10

## 概述

将 LoopDo 从暖色番茄主题转为极简纸感风格，简化复盘流程，新增一万小时追踪统计页，合并计划+编排为新 Plan 页（任务直接绑定番茄钟），新增日记页（无限画布 + 文字便签 + 每日经文）。保持现有架构（单页 PWA、localStorage 持久化、无构建步骤、无依赖）。

## 1. 视觉设计系统

### 1.1 设计方向

极简纸感工具风，参考 iA Writer 的克制感。温暖米白底，墨黑文字，沉稳番茄红仅用于关键操作。标题用衬线体增加纸感，正文用系统无衬线。

### 1.2 色彩系统

| 名称 | 值 | 用途 |
|---|---|---|
| `--paper` | `#faf8f4` | 页面背景 |
| `--card` | `#ffffff` | 卡片背景 |
| `--ink` | `#2c2825` | 主文字 |
| `--muted` | `#a8a39d` | 辅助文字 |
| `--line` | `#e8e4dd` | 分隔线、边框 |
| `--line-soft` | `#f0ede8` | 进度条底色、次级分隔 |
| `--accent` | `#c44838` | 强调色（按钮、进度、主线标记） |
| `--accent-bg` | `#fff5f4` | 强调色浅底 |

去掉渐变背景、番茄红暖色系（`#dc3f2d`、`#aa271d`、`#ffe3dc` 等）、绿色系（`#2f7d43`、`#e8f4df`）。

### 1.3 字体

- 标题（h1/h2/方向名称/大数字）: `Georgia, "Songti SC", serif`
- 正文/UI（按钮、标签、辅助文字）: `-apple-system, "PingFang SC", "Helvetica Neue", sans-serif`
- 数字: `font-variant-numeric: tabular-nums`
- 标题 letter-spacing: `-0.01em`（CJK 不加负 letter-spacing）

### 1.4 几何

- 按钮圆角: `8px`（替代 `999px` 胶囊）
- 卡片圆角: `12px`
- 底部抽屉圆角: `20px 20px 0 0`
- 最小触摸区域: `40px`
- `iconButton`: `32px` + `8px` 圆角 + `1px` 边框

### 1.5 番茄造型处理

去掉番茄拟物（tomatoHero、tomatoLeaf、tomatoShine、tomatoHero::before）。替换为：
- 居中大号数字（`52px` Georgia serif）
- 数字上方：小圆点状态指示器（`6px` 圆点 + 文字标签"投入"/"专注中"/"已到点"）
- 数字下方：细进度条（`180px` 宽，`2px` 高，`#e8e4dd` 底，`#c44838` 填充）
- 运行状态圆点用 CSS `@keyframes pulse` 脉冲动画（`prefers-reduced-motion` 时禁用）

### 1.6 按钮样式

- 默认按钮: 透明背景 + `1px solid var(--line)` + `8px` 圆角
- 激活态按钮: `var(--accent)` 背景 + 白色文字 + `1px solid var(--accent)`
- 主按钮（开始/保存）: `var(--ink)` 背景 + `var(--paper)` 文字 + 无边框
- 次按钮（暂停/复盘）: 透明背景 + `1px solid var(--line)` + `var(--ink)` 文字
- 按下: `transform: scale(0.97)` + `transition: transform 120ms ease-out`
- hover 仅在 `@media(hover:hover)` 生效

### 1.7 间距系统

统一使用 `8px` 基准：
- 小间距: `8px`
- 中间距: `12px`、`16px`
- 大间距: `20px`、`24px`
- 区块间距: `18px`（方向卡片之间）

### 1.8 动画

- 计时圆点脉冲: `opacity 1 → 0.4 → 1`，`1.5s ease-in-out infinite`
- 按钮按下: `transform: scale(0.97)`，`120ms ease-out`
- 底部抽屉滑入: `transform: translateY(100% → 0)`，`280ms cubic-bezier(0.16, 1, 0.3, 1)`
- 进度条填充: `width` 过渡，`400ms ease-out`
- 所有动画在 `prefers-reduced-motion: reduce` 时禁用

## 2. 复盘流程简化

### 2.1 现状问题

当前复盘用 `<dialog>` modal + 3 个 textarea（产出必填、卡点选填、下一步必填），心理负担重。

### 2.2 新设计：底部抽屉 + 快选

将 `<dialog>` 改为底部抽屉（CSS 定位 + transform 动画，仍用 `<dialog>` 元素或自定义 overlay）：

1. **状态快选**（3 个标签按钮，单选）:
   - "有产出"（默认选中，绿色不用，用 accent 色）
   - "有点卡"
   - "被打断"

2. **备注**（1 个单行 input，可选）:
   - placeholder: "一句话备注（可选）"
   - 最多 120 字

3. **下一轮**（预填 + 可编辑）:
   - 预填内容: `继续{方向名} {durationMinutes} 分钟`
   - 点击"编辑"可切换为 input 输入

4. **保存按钮**: 单按钮，保存后关闭抽屉

### 2.3 数据结构适配

`pomodoros` 数组中的 record 结构不变，但字段映射调整：
- `completed`: 存快选标签文字（"有产出"/"有点卡"/"被打断"），统计页"最近记录"展示此字段
- `blocked`: 保留，根据快选标签设置（"有点卡"和"被打断"为 true）
- `blocker`: 存备注文字（单行 input 内容），统计页可在详情记录中展示
- `nextAction`: 存预填或编辑后的下一轮文本

`saveReview()` 函数逻辑调整：从快选标签 + input 取值，而非 3 个 textarea。

## 3. 统计页（投入）

### 3.1 导航

底部导航从 4 项扩展为 5 项：番茄 / **计划** / **投入** / **日记** / 总结。

- "计划"替代原有"今日计划"+"编排建议"两个 section（详见第 5 节）
- "投入"为新增统计页
- "日记"为新增画布日记页（详见第 6 节）
- 原有"编排"导航项移除，合入计划页

### 3.2 概览页

新增 `<section class="statsBand">`，放在总结区之前。

内容：
1. **标题区**: eyebrow "Investment" + h2 "时间投入"
2. **方向列表**（按 priority 排序，仅显示 `todayPlanMinutes > 0` 或 `totalMinutes > 0` 的方向）:
   - 方向名称（Georgia serif）+ 主线标记（accent 色 "主线" pill，仅 priority=1）
   - 右侧: 累计时数（`XXh` 格式，tabular-nums）
   - 进度条: `6px` 高，宽度 = `当前时数 / 下一里程碑时数`
   - 下方左: "还差 XXh 到 {里程碑时数}h · {里程碑名称}"
   - 下方右: 百分比
3. **最近记录**（最近 5 条番茄记录）:
   - 方向名 + 备注 + 时长 + 时间

### 3.3 详情页

点击方向进入详情视图（同一 section 内切换，不新建页面）：

1. **返回**: "‹ 投入" 文字按钮
2. **方向名称 + 目标描述**
3. **大数字**: 累计时数（`52px` Georgia serif）
4. **下一里程碑卡片**:
   - "下一站 · {里程碑时数}h {里程碑名称}"
   - 右侧: 距离时数（accent 色，大号）
   - 进度条 + 完成百分比 + "每天 2h · 约 X 天后"估算
5. **里程碑路径**:
   - 已完成: 实心圆 + 删除线文字
   - 当前: 半透明 accent 圆环 + 加粗文字 + "还差 XXh"
   - 未来: 空心圆 + muted 文字
   - 1000h 以上每 1000h 一个，超过 5 个时中间用省略号折叠
6. **该方向记录列表**: 最近 10 条

### 3.4 里程碑规则

```
10h     入门
50h     上手
100h    熟练
1000h   精通
2000h   
3000h   （每 1000h 一个里程碑）
...
9000h
10000h  大师
```

**下一里程碑计算逻辑**:
- `totalMinutes < 600`（10h）→ 下一站 10h 入门
- `< 3000`（50h）→ 50h 上手
- `< 6000`（100h）→ 100h 熟练
- `< 60000`（1000h）→ 1000h 精通
- `>= 60000` → 下一个 `Math.ceil(totalMinutes / 60000) * 60000`，但不超过 600000（10000h）
- `>= 600000` → 已达成大师

百分比 = `totalMinutes / 下一里程碑分钟数 * 100`，进度条宽度 = `min(百分比, 100)%`。

里程碑名称: 10h="入门"，50h="上手"，100h="熟练"，1000h="精通"，10000h="大师"，其余里程碑无名称。

### 3.5 数据来源

- `totalMinutes`: 现有字段，每次 `saveReview()` 时已累加
- `pomodoros`: 现有数组，按 `typeId` 过滤
- 无需新增数据字段

## 4. 其他体验改进

### 4.1 计时结束提示

计时结束时播放短促提示音（Web Audio API 生成，不引入音频文件）：
- 一个 `800Hz` 方波，`200ms`，`0.3` 音量
- 如果 `navigator.vibrate` 可用，触发 `vibrate(200)`
- 用 `try-catch` 包裹，失败静默

### 4.2 空状态文案

- 番茄记录为空时: "还没有记录，开始第一个番茄钟。"
- 干扰收集箱为空时: 保留现有"干扰先放这里，番茄钟结束再处理。"

### 4.3 运行状态交互

运行中时：
- 时长按钮（10m/25m）禁用（`opacity: 0.4` + `pointer-events: none`）
- 主按钮变为"暂停"
- 次按钮变为"结束复盘"
- 干扰输入框始终可用

## 5. Plan 页（每日任务清单）

### 5.1 定位

合并现有"今日计划"+"编排建议"+"干扰收集"三个区域为统一 Plan 页。任务直接绑定番茄钟：点击任务启动对应方向的番茄钟，完成后任务自动打勾。

### 5.2 数据结构

在 `state` 中新增 `tasks` 数组:

```js
{
  id: "task-xxx",
  text: "写完 Plan 页面原型",
  typeId: "programming",
  status: "pending",  // pending | running | done
  createdAt: "2026-07-10T09:00:00Z",
  pomodoroId: null,  // 关联的 pomodoro record id，完成后填入
  completedAt: null,
}
```

`mergeState()` 中新增 `tasks: Array.isArray(saved.tasks) ? saved.tasks : []`。

### 5.3 UI 结构

新增 `<section class="planBand">`，替换原有 `todayBand` + `frankBand`:

1. **标题区**: eyebrow "Plan" + h2 "今天做什么" + 日期 + 计划合计
2. **添加任务栏**: input + 方向选择 dropdown + 确认
3. **任务列表**: 按 createdAt 排序
   - 待开始: 空心方框 + 任务文字 + 方向标签 + "点击开始 · 25m"
   - 专注中: accent 色边框 + 空心方框 + 任务文字 + 方向标签 + "● 专注中 · XX:XX 剩余"
   - 已完成: 半透明 + 实心勾选 + 删除线文字 + "✓ 25m · HH:MM"
4. **干扰收集**: 从 frankBand 移入，保留现有交互

### 5.4 交互

- 点击"待开始"任务: 设置 `state.timer.typeId = task.typeId`，启动番茄钟，`task.status = "running"`
- 番茄钟完成复盘后: 找到 `status === "running"` 的 task，设为 `done`，填入 `pomodoroId` 和 `completedAt`
- 添加任务: input 输入文字 + 选方向 + Enter 或点击确认按钮
- 不做任务编辑、删除、拖拽排序（YAGNI）

### 5.5 编排建议

编排建议（`scheduleAdvice()` + `coachLanes`）合入 Plan 页底部，作为只读参考信息显示，不再单独 section。

## 6. 日记页（画布 + 便签 + 经文）

### 6.1 定位

每日一条日记，按日期索引。包含: 心情选择、每日经文（可展开详情）、统一画布（手绘 + 文字便签）。

### 6.2 数据结构

在 `state` 中新增 `journals` 对象:

```js
{
  "2026-07-10": {
    mood: "grateful",  // grateful | calm | low | anxious
    verse: { book: 57, chapter: 4, verse: 4, translation: "CUV" },
    strokes: [
      { color: "#c44838", points: [[20,30],[50,10],[80,40]] }
    ],
    notes: [
      { id: "note-1", text: "今天状态不错", x: 16, y: 95, rotate: -2 }
    ],
    createdAt: "2026-07-10T09:00:00Z",
    updatedAt: "2026-07-10T14:00:00Z",
  }
}
```

`mergeState()` 中新增 `journals: saved.journals || {}`。

当日 key 用 `new Date().toISOString().slice(0, 10)` 生成。

### 6.3 心情选择

4 种心情，单选:
- 🙏 感恩 (grateful)
- 😐 平静 (calm)
- 😔 低落 (low)
- 😤 焦躁 (anxious)

选择心情后自动触发经文刷新，按心情主题搜索经文。

### 6.4 经文系统

**数据来源**: bolls.life API

- 随机经文: `GET https://bolls.life/get-random-verse/CUV/`
- 全章文本: `GET https://bolls.life/get-text/CUV/{book}/{chapter}/`
- 返回 JSON 数组，每条含 `pk`, `book`, `chapter`, `verse`, `text`（HTML 格式，需 strip 标签）

**心情主题经文映射**（内置关键词搜索表）:

| 心情 | 搜索关键词 | 示例书卷 |
|---|---|---|
| 感恩 | "喜乐"、"感谢"、"恩典" | 腓立比书、诗篇 |
| 平静 | "平安"、"安息"、"安稳" | 以赛亚书、约翰福音 |
| 低落 | "安慰"、"怜悯"、"力量" | 诗篇、以赛亚书 |
| 焦躁 | "忧虑"、"不要怕"、"信心" | 马太福音、彼得前书 |

心情经文获取逻辑: 调用 `GET /v2/find/CUV?search={关键词}` 搜索，从结果中随机取一条。网络失败时回退到内置经文缓存。

**经文展示三层**:

1. **收起卡片**: 一节经文 + 出处 + "展开全文 ▾"。点击展开
2. **展开详情**:
   - 完整经文段落（当前节 ±2 节，或同一章节连续段落）
   - 上下文背景（内置注释库，按 book+chapter 索引）
   - 关键词解释（内置，每节经文 2-3 个关键词卡片）
   - 操作按钮: 换一句 / 复制 / 读全章
3. **读全章**: 调用 `GET /get-text/CUV/{book}/{chapter}/`，展示整章，当前经文用 accent 色左边框高亮，"‹ 返回日记"按钮回到画布

**网络处理**:
- 首次加载日记页时，如果当天还没有经文，fetch 随机经文并存入 `journal.verse`
- "换一句"重新 fetch
- 读全章按需 fetch，不预加载
- 所有 fetch 失败时显示: "网络不可用，稍后再试。" + 保留上次缓存的经文
- fetch 用 `try-catch` + `AbortController`（5 秒超时）

**上下文和解释注释库**:
- 内置在 app.js 中，为一个对象，key 为 `{book}-{chapter}`
- 每条含 `context`（字符串）和 `explanations`（数组，每项含 `word` + `text`）
- 覆盖心情主题映射中涉及的常见书卷（约 20-30 章节）
- 不覆盖的章节显示经文但不显示解释，提示"暂无解释"

### 6.5 统一画布

**画布元素**: `<canvas>` 占据剩余空间，白色背景，`1px` 边框，`10px` 圆角。

**两种工具模式**（工具栏切换）:

1. **画笔模式**（默认）:
   - `pointerdown` 开始记录 stroke，`pointermove` 添加点，`pointerup` 结束
   - 每条 stroke 存为 `{ color, points: [[x,y],...] }`
   - 实时绘制到 canvas
   - 支持 3 色: `#c44838`（accent）、`#2c2825`（ink）、`#8a857f`（muted）

2. **文字模式**:
   - 点击画布空白处弹出一个便签输入框（`<input>` 或 `contenteditable div`）
   - 输入文字 + Enter 确认，便签固定在点击位置
   - 便签用绝对定位 div，带轻微随机旋转角度（-3° ~ 3°）
   - 便签可拖动（pointer 拖拽更新 x/y）
   - 长按便签 500ms 触发删除

3. **橡皮擦**:
   - 点击 stroke 或 note 则删除该条

**渲染**:
- 页面加载时遍历 `strokes` 数组重绘所有线条
- notes 用 DOM 元素绝对定位渲染
- canvas 按 devicePixelRatio 设置内部分辨率（保证清晰度），但 resize 时不做坐标转换（已存储的 stroke 坐标基于初始 canvas 尺寸，resize 后可能偏移，YAGNI）

**存储**:
- 每次 pointerup / note 确认 / note 拖拽结束 / note 删除时，更新 `state.journals[today]` 并 `saveState()`
- strokes 坐标基于 canvas 像素坐标，resize 时不做坐标转换（简化实现，YAGNI）

### 6.6 工具栏

水平排列，居中:
- 画笔按钮（✎）- 激活时 accent 色边框 + 浅底
- 文字按钮（T）- 激活时 accent 色边框 + 浅底
- 橡皮擦按钮（⌫）
- 分隔线
- 3 个颜色选择圆点（accent / ink / muted），当前选中色有边框

### 6.7 日记日期导航

- 默认显示当天日记
- 标题区可左右切换日期（‹ 7月10日 ›）
- 无记录的日期显示空白画布 + "暂无记录"
- 不做日历选择器（YAGNI）

## 7. 文件变更范围

### index.html

- 移除番茄造型 HTML（`tomatoHero`、`tomatoLeaf`、`tomatoShine`）
- 替换为数字 + 圆点 + 进度条结构
- 移除 `<dialog>` modal 内的 3 个 textarea，替换为快选标签 + input + 预填区
- 移除 `todayBand` + `frankBand`，替换为 `<section class="planBand">`
- 新增 `<section class="statsBand">` 统计区
- 新增 `<section class="journalBand">` 日记区
- 底部导航从 4 项改为 5 项: 番茄 / 计划 / 投入 / 日记 / 总结
- `?v=8` → `?v=9`

### styles.css

- 重写 `:root` 色彩变量
- 移除 `.tomatoHero` 相关全部样式，新增计时器显示样式
- 重写按钮样式（圆角、边框、背景）
- 重写 `.dialog` 为底部抽屉样式
- 移除 `.todayBand`、`.frankBand`、`.coachGrid`、`.coachTile`、`.laneGrid`、`.laneCard` 样式
- 新增 `.planBand`、`.taskItem`、`.taskAddBar` 样式
- 新增 `.statsBand`、`.milestoneCard`、`.milestonePath` 样式
- 新增 `.journalBand`、`.verseCard`、`.verseDetail`、`.canvasArea`、`.noteTag`、`.toolbar` 样式
- 底部导航 `grid-template-columns` 改为 `repeat(5, 1fr)`
- 桌面端 900px+ 布局适配

### app.js

- `renderTimer()`: 渲染数字 + 进度条 + 状态圆点
- `openReview()`: 打开底部抽屉，预填下一轮
- `saveReview()`: 从快选标签 + input 取值
- 新增 `renderPlan()`: 渲染任务列表 + 添加栏 + 干扰收集
- 新增 `addTask()` / `startTask()` / `completeTask()`
- 新增 `renderStats()` / `renderStatsDetail(typeId)` / `nextMilestone()`
- 新增 `playChime()`: 计时结束提示音
- 新增 `renderJournal()`: 渲染日记页（心情 + 经文 + 画布）
- 新增 `fetchVerse()` / `fetchChapter()` / `expandVerse()` / `readFullChapter()`
- 新置 `VERSE_COMMENTARY` 内置注释库对象
- 新增 `MOOD_KEYWORDS` 心情-关键词映射
- 新增画布交互: `initCanvas()` / `startStroke()` / `addNote()` / `dragNote()` / `deleteNote()`
- `mergeState()` 新增 `tasks` 和 `journals` 字段
- `syncTimerWithClock()` 中计时结束时调用 `playChime()`

### sw.js

- `CACHE_NAME` 从 `"loopdo-v8"` 改为 `"loopdo-v9"`

## 8. 不做的事情

- 不修改现有 `pomodoros` 和 `timeTypes` 数据结构（新增 `tasks` 和 `journals` 不影响旧数据）
- 不新增数据导出
- 不引入字体文件（Georgia 和系统字体已满足）
- 不引入 npm 依赖
- 不修改 service worker 缓存策略
- 不做任务拖拽排序、编辑、删除
- 不做日记日历选择器
- 不做画布坐标 resize 适配
- 不做多日日记合并查看
- 不做经文收藏 / 笔记功能
