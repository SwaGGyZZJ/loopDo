# LoopDo 纸感打磨实现计划

> **面向 AI 代理的工作者：** 必需子技能：使用 superpowers:subagent-driven-development（推荐）或 superpowers:executing-plans 逐任务实现此计划。步骤使用复选框（`- [ ]`）语法来跟踪进度。

**目标：** 将 LoopDo 从暖色番茄主题转为极简纸感风格，简化复盘流程，新增一万小时统计页、Plan 任务页和日记画布页。

**架构：** 纯 vanilla HTML/CSS/JS 单页 PWA，无构建步骤无依赖。所有状态存 localStorage，bolls.life API 提供经文。5 项底部导航：番茄 / 计划 / 投入 / 日记 / 总结。

**技术栈：** HTML5 + CSS3 + ES Modules + Canvas API + Web Audio API + bolls.life REST API

**规格文档：** `docs/superpowers/specs/2026-07-10-paper-polish-design.md`

**验证方式：** 无测试框架。每个任务完成后 `python3 -m http.server 5180 --bind 0.0.0.0`，浏览器打开 `http://localhost:5180` 手动验证。缓存版本号从 v8 → v9。

---

## 文件结构

| 文件 | 职责 | 操作 |
|---|---|---|
| `index.html` | 页面结构、section 布局、导航、dialog | 重写 |
| `styles.css` | 全部样式、色彩系统、响应式 | 重写 |
| `app.js` | 状态管理、渲染、事件、画布、API | 重写 |
| `sw.js` | 缓存版本号 | 小改 |

---

## 任务 1：色彩系统与字体替换

**文件：**
- 修改：`styles.css` `:root` 变量（第 1-15 行）和 `body`（第 25-31 行）

- [ ] **步骤 1：替换 CSS 变量**

将 `styles.css` 开头的 `:root` 块替换为：

```css
:root {
  color-scheme: light;
  --ink: #2c2825;
  --muted: #a8a39d;
  --line: #e8e4dd;
  --line-soft: #f0ede8;
  --paper: #faf8f4;
  --card: #ffffff;
  --accent: #c44838;
  --accent-bg: #fff5f4;
  --danger: #b42318;
}
```

- [ ] **步骤 2：替换 body 字体和背景**

将 `body` 规则替换为：

```css
body {
  margin: 0;
  background: var(--paper);
  color: var(--ink);
  font-family: -apple-system, "PingFang SC", "Helvetica Neue", sans-serif;
  letter-spacing: 0;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}
```

- [ ] **步骤 3：添加标题字体规则**

在 `h1, h2, h3, p` 规则之后添加：

```css
h1, h2, h3 {
  font-family: Georgia, "Songti SC", serif;
}

h1 { letter-spacing: -0.01em; }
h2 { letter-spacing: -0.01em; }
```

- [ ] **步骤 4：验证**

启动服务器，打开浏览器。页面背景应为米白色 `#faf8f4`，标题应为衬线体，文字应为墨黑色。旧番茄红/绿色变量不应在任何地方生效（此时会有样式断裂，后续任务修复）。

---

## 任务 2：appShell 背景与全局按钮重写

**文件：**
- 修改：`styles.css` `.appShell`、按钮相关规则

- [ ] **步骤 1：替换 appShell 背景**

将 `.appShell` 的 `background` 属性替换为：

```css
  background: var(--paper);
```

移除 `radial-gradient` 和 `linear-gradient`。其余 padding 不变。

- [ ] **步骤 2：重写全局按钮样式**

将 `.iconButton, .textButton, .durationButton, .primaryButton, .secondaryButton, .miniButton` 规则块替换为：

```css
.iconButton,
.textButton,
.durationButton,
.primaryButton,
.secondaryButton,
.miniButton {
  min-height: 42px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--card);
  color: var(--ink);
  transition: transform 120ms ease-out;
}

.iconButton:active,
.textButton:active,
.durationButton:active,
.primaryButton:active,
.secondaryButton:active,
.miniButton:active {
  transform: scale(0.97);
}

@media (prefers-reduced-motion: reduce) {
  .iconButton, .textButton, .durationButton,
  .primaryButton, .secondaryButton, .miniButton {
    transition: none;
  }
}
```

- [ ] **步骤 3：重写 iconButton**

```css
.iconButton {
  display: grid;
  width: 32px;
  height: 32px;
  min-height: 32px;
  place-items: center;
  border: 1px solid var(--line);
  border-radius: 8px;
}
```

- [ ] **步骤 4：重写 textButton**

```css
.textButton {
  padding: 0 12px;
  color: var(--accent);
  font-weight: 600;
}
```

- [ ] **步骤 5：重写 durationButton**

```css
.durationButton {
  background: transparent;
  color: var(--ink);
  font-weight: 600;
}

.durationButton.active {
  background: var(--accent);
  color: var(--paper);
  border-color: var(--accent);
}
```

- [ ] **步骤 6：重写 primaryButton 和 secondaryButton**

```css
.primaryButton,
.secondaryButton {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  min-height: 48px;
  padding: 0 16px;
  font-weight: 600;
}

.primaryButton {
  background: var(--ink);
  color: var(--paper);
  border: 0;
  box-shadow: none;
}

.secondaryButton {
  background: transparent;
  color: var(--ink);
  border: 1px solid var(--line);
}
```

- [ ] **步骤 7：验证**

刷新页面。按钮应为 8px 圆角、边框样式，主按钮为墨黑底白字。旧胶囊形和重阴影应消失。

---

## 任务 3：计时器显示重写（去掉番茄造型）

**文件：**
- 修改：`index.html` 第 37-42 行（tomatoHero 区域）
- 修改：`styles.css` `.tomatoHero` 相关全部规则
- 修改：`app.js` `renderTimer()` 函数

- [ ] **步骤 1：替换 index.html 番茄造型**

将 `index.html` 中的 `<div class="tomatoHero">...` 整块替换为：

```html
        <div class="timerDisplay">
          <div class="timerStatus">
            <span class="timerDot" id="timerDot"></span>
            <span id="timerStatusLabel">投入</span>
          </div>
          <div class="timerTime" id="timerTime">25:00</div>
          <div class="timerProgress">
            <div class="timerProgressFill" id="timerProgressFill"></div>
          </div>
        </div>
```

- [ ] **步骤 2：删除旧番茄样式**

删除 `styles.css` 中以下全部规则：`.tomatoHero`、`.tomatoHero::before`、`.tomatoLeaf`、`.leafLeft`、`.leafRight`、`.tomatoShine`、`.timerTime`（旧版）。

- [ ] **步骤 3：添加新计时器样式**

在 `styles.css` 中添加：

```css
.timerDisplay {
  text-align: center;
  margin: 16px 0 12px;
}

.timerStatus {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 8px;
}

.timerDot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--accent);
}

.timerStatus.running .timerDot {
  animation: pulse 1.5s ease-in-out infinite;
}

.timerStatus.elapsed .timerDot {
  background: var(--muted);
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.4; }
}

@media (prefers-reduced-motion: reduce) {
  .timerStatus.running .timerDot { animation: none; }
}

.timerStatus span:last-child {
  color: var(--muted);
  font-size: 11px;
  letter-spacing: 0.5px;
}

.timerStatus.running span:last-child {
  color: var(--accent);
}

.timerTime {
  color: var(--ink);
  font-variant-numeric: tabular-nums;
  font-size: clamp(44px, 14vw, 52px);
  font-weight: 700;
  line-height: 1;
  letter-spacing: -0.02em;
  font-family: Georgia, serif;
}

.timerProgress {
  width: 180px;
  height: 2px;
  margin: 12px auto 0;
  background: var(--line);
  border-radius: 1px;
  overflow: hidden;
}

.timerProgressFill {
  height: 100%;
  width: 0%;
  background: var(--accent);
  border-radius: 1px;
  transition: width 400ms ease-out;
}

@media (prefers-reduced-motion: reduce) {
  .timerProgressFill { transition: none; }
}
```

- [ ] **步骤 4：更新 renderTimer() 添加进度条和状态**

在 `app.js` 的 `renderTimer()` 函数中，在 `timerTime.textContent = ...` 之后添加：

```js
  const timerStatus = document.querySelector(".timerStatus");
  const timerStatusLabel = document.querySelector("#timerStatusLabel");
  const timerProgressFill = document.querySelector("#timerProgressFill");
  if (timerStatus) {
    timerStatus.className = "timerStatus" + (state.timer.status === "running" ? " running" : state.timer.status === "elapsed" ? " elapsed" : "");
  }
  if (timerStatusLabel) {
    timerStatusLabel.textContent = state.timer.status === "running" ? "专注中" : state.timer.status === "elapsed" ? "已到点" : "投入";
  }
  if (timerProgressFill) {
    const total = state.durationMinutes * 60;
    const elapsed = total - state.timer.remainingSeconds;
    const pct = total > 0 ? (elapsed / total) * 100 : 0;
    timerProgressFill.style.width = Math.min(pct, 100) + "%";
  }
```

- [ ] **步骤 5：验证**

刷新页面。计时器区域应显示：小圆点 + "投入" 标签、大号数字 25:00、细进度条。开始计时后圆点应脉冲动画、标签变为"专注中"、进度条应随时间填充。

---

## 任务 4：分隔线与边框颜色更新

**文件：**
- 修改：`styles.css` 中所有 `rgba(220, 63, 45, ...)` 引用

- [ ] **步骤 1：全局替换旧色值**

将 `styles.css` 中所有 `rgba(220, 63, 45, 0.16)` 替换为 `var(--line)`，所有 `rgba(220, 63, 45, 0.12)` 替换为 `var(--line-soft)`，所有 `rgba(220, 63, 45, 0.18)` 替换为 `var(--line)`。

- [ ] **步骤 2：更新 todayBand/frankBand/summaryBand 边框**

```css
.todayBand,
.frankBand,
.summaryBand {
  margin: 10px 0;
  padding: 14px 0;
  border-top: 1px solid var(--line);
}
```

- [ ] **步骤 3：更新 eyebrow 颜色**

```css
.eyebrow {
  margin: 0 0 4px;
  color: var(--muted);
  font-size: 11px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.8px;
}
```

- [ ] **步骤 4：更新 foldPanel 边框**

```css
.foldPanel {
  border-top: 1px solid var(--line);
}
```

- [ ] **步骤 5：更新 foldPanel summary 颜色**

```css
.foldPanel > summary {
  min-height: 38px;
  color: var(--ink);
  font-size: 13px;
  font-weight: 600;
  line-height: 38px;
  list-style-position: inside;
  cursor: pointer;
}
```

- [ ] **步骤 6：验证**

刷新页面。所有分隔线和边框应为暖灰色 `#e8e4dd`，不应有番茄红色调的线条。eyebrow 文字应为灰色而非番茄红。

---

## 任务 5：复盘底部抽屉重写

**文件：**
- 修改：`index.html` 第 161-180 行（dialog 区域）
- 修改：`styles.css` `.dialog` 相关规则
- 修改：`app.js` `openReview()`、`saveReview()`

- [ ] **步骤 1：替换 index.html dialog 内容**

将 `<dialog>` 到 `</dialog>` 整块替换为：

```html
    <dialog class="reviewSheet" id="reviewDialog">
      <div class="reviewSheetBody">
        <div class="reviewGrab"></div>
        <div class="reviewHeader">
          <h2>这轮怎么样？</h2>
          <span class="reviewMeta" id="reviewMeta">编程 · 25m</span>
        </div>

        <p class="fieldLabel">产出如何</p>
        <div class="reviewTags" id="reviewTags">
          <button class="reviewTag active" data-status="有产出" type="button">有产出</button>
          <button class="reviewTag" data-status="有点卡" type="button">有点卡</button>
          <button class="reviewTag" data-status="被打断" type="button">被打断</button>
        </div>

        <p class="fieldLabel">一句话备注（可选）</p>
        <input id="reviewNote" class="textInput" type="text" placeholder="写完了一个功能" maxlength="120" />

        <p class="fieldLabel">下一轮</p>
        <div class="reviewNext" id="reviewNext">
          <span id="reviewNextText">继续编程 25 分钟</span>
          <button class="textButton" id="reviewEditNext" type="button">编辑</button>
        </div>

        <button class="primaryButton fullWidth" id="reviewSave" type="button">保存</button>
        <button class="textButton fullWidth" id="reviewCancel" type="button">取消</button>
      </div>
    </dialog>
```

- [ ] **步骤 2：添加底部抽屉 CSS**

删除旧 `.dialog` 相关样式，替换为：

```css
.reviewSheet {
  width: min(100%, 480px);
  border: 0;
  border-radius: 20px 20px 0 0;
  padding: 0;
  margin: 0;
  position: fixed;
  bottom: 0;
  max-height: 80vh;
  overflow-y: auto;
  overscroll-behavior: contain;
  box-shadow: 0 -8px 30px rgba(44, 40, 37, 0.12);
}

.reviewSheet::backdrop {
  background: rgba(44, 40, 37, 0.4);
}

.reviewSheetBody {
  padding: 12px 20px calc(34px + env(safe-area-inset-bottom));
  background: var(--paper);
}

.reviewGrab {
  width: 36px;
  height: 4px;
  border-radius: 2px;
  background: var(--line);
  margin: 0 auto 16px;
}

.reviewHeader {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.reviewHeader h2 {
  margin: 0;
  font-size: 16px;
  font-weight: 700;
}

.reviewMeta {
  color: var(--muted);
  font-size: 12px;
}

.reviewTags {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
}

.reviewTag {
  padding: 8px 14px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: transparent;
  color: var(--ink);
  font-size: 12px;
  font-weight: 500;
  min-height: 36px;
  transition: transform 120ms ease-out;
}

.reviewTag:active {
  transform: scale(0.97);
}

.reviewTag.active {
  background: var(--accent);
  color: var(--paper);
  border-color: var(--accent);
}

.reviewNext {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--line-soft);
  color: var(--ink);
  font-size: 13px;
  margin-bottom: 16px;
}

.reviewNext input {
  flex: 1;
  border: 0;
  background: transparent;
  font-size: 13px;
  color: var(--ink);
  outline: 0;
}
```

- [ ] **步骤 3：重写 openReview()**

在 `app.js` 中替换 `openReview()`:

```js
function openReview() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  const reviewMeta = document.querySelector("#reviewMeta");
  const reviewNote = document.querySelector("#reviewNote");
  const reviewNextText = document.querySelector("#reviewNextText");
  if (reviewMeta) reviewMeta.textContent = `${type?.name || "LoopDo"} · ${state.durationMinutes}m`;
  if (reviewNote) reviewNote.value = "";
  if (reviewNextText) reviewNextText.textContent = `继续${type?.name || "当前方向"} ${state.durationMinutes} 分钟`;
  document.querySelectorAll(".reviewTag").forEach((tag) => {
    tag.classList.toggle("active", tag.dataset.status === "有产出");
  });
  const reviewNext = document.querySelector("#reviewNext");
  if (reviewNext) {
    reviewNext.querySelector("input")?.remove();
    reviewNextText.style.display = "";
    document.querySelector("#reviewEditNext").textContent = "编辑";
  }
  reviewDialog.showModal();
}
```

- [ ] **步骤 4：重写 saveReview()**

替换 `saveReview()`:

```js
function saveReview() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  if (!type) return;
  const activeTag = document.querySelector(".reviewTag.active");
  const status = activeTag?.dataset.status || "有产出";
  const note = document.querySelector("#reviewNote")?.value.trim() || "";
  const nextInput = document.querySelector("#reviewNext input");
  const nextText = nextInput ? nextInput.value.trim() : document.querySelector("#reviewNextText")?.textContent || "";
  const record = {
    id: makeId("pomodoro"),
    typeId: type.id,
    typeName: type.name,
    minutes: state.durationMinutes,
    completed: status,
    blocked: status !== "有产出",
    blocker: note,
    nextAction: nextText,
    createdAt: new Date().toISOString(),
  };
  state.pomodoros.unshift(record);
  type.totalMinutes += record.minutes;
  completeRunningTask(record.id);
  resetTimer();
  render();
}
```

- [ ] **步骤 5：添加事件绑定**

在 `app.js` 事件绑定区域（`reviewForm` 事件附近）替换为：

```js
document.querySelector("#reviewSave").addEventListener("click", () => {
  saveReview();
  reviewDialog.close();
});

document.querySelector("#reviewCancel").addEventListener("click", () => {
  reviewDialog.close();
});

document.querySelectorAll(".reviewTag").forEach((tag) => {
  tag.addEventListener("click", () => {
    document.querySelectorAll(".reviewTag").forEach((t) => t.classList.remove("active"));
    tag.classList.add("active");
  });
});

document.querySelector("#reviewEditNext").addEventListener("click", () => {
  const reviewNext = document.querySelector("#reviewNext");
  const reviewNextText = document.querySelector("#reviewNextText");
  const editBtn = document.querySelector("#reviewEditNext");
  const existingInput = reviewNext.querySelector("input");
  if (existingInput) {
    reviewNextText.textContent = existingInput.value.trim() || reviewNextText.textContent;
    existingInput.remove();
    reviewNextText.style.display = "";
    editBtn.textContent = "编辑";
  } else {
    const input = document.createElement("input");
    input.type = "text";
    input.value = reviewNextText.textContent;
    reviewNextText.style.display = "none";
    reviewNext.insertBefore(input, editBtn);
    input.focus();
    editBtn.textContent = "完成";
  }
});
```

- [ ] **步骤 6：验证**

刷新页面，启动一个番茄钟，点击"结束复盘"。底部应弹出抽屉（不是居中 modal），有 grab handle、3 个快选标签、备注输入框、预填的下一轮。选择"有点卡"后保存，检查 localStorage 中 pomodoros 数组的 completed 字段应为"有点卡"。

---

## 任务 6：状态结构扩展（tasks + journals）

**文件：**
- 修改：`app.js` `starterState`、`mergeState()`

- [ ] **步骤 1：扩展 starterState**

在 `app.js` 的 `starterState` 对象中，在 `interruptions: []` 之后添加：

```js
  tasks: [],
  journals: {},
```

- [ ] **步骤 2：扩展 mergeState()**

在 `mergeState()` 函数中，在 `interruptions` 行之后添加：

```js
    tasks: Array.isArray(saved.tasks) ? saved.tasks : [],
    journals: saved.journals && typeof saved.journals === "object" ? saved.journals : {},
```

- [ ] **步骤 3：添加 completeRunningTask() 占位**

在 `app.js` 中添加（saveReview 会调用它）：

```js
function completeRunningTask(pomodoroId) {
  const task = state.tasks.find((t) => t.status === "running");
  if (task) {
    task.status = "done";
    task.pomodoroId = pomodoroId;
    task.completedAt = new Date().toISOString();
  }
}
```

- [ ] **步骤 4：验证**

刷新页面，打开 DevTools Console，输入 `JSON.parse(localStorage.getItem("loopdo-time-state-v1")).tasks` 应返回 `[]`，`.journals` 应返回 `{}`。现有功能不受影响。

---

## 任务 7：Plan 页 HTML 结构

**文件：**
- 修改：`index.html` 第 86-128 行（todayBand + frankBand）

- [ ] **步骤 1：替换 todayBand 和 frankBand**

将 `<details class="todayBand...` 到 `</details>`（todayBand）和 `<details class="frankBand...` 到 `</details>`（frankBand）两块替换为：

```html
      <section class="planBand" aria-labelledby="planTitle">
        <div class="sectionHead">
          <div>
            <p class="eyebrow">Plan</p>
            <h2 id="planTitle">今天做什么</h2>
          </div>
          <span class="countPill" id="planCount">0 项</span>
        </div>
        <p class="planDate" id="planDate"></p>

        <div class="taskAddBar">
          <input id="taskInput" class="textInput" type="text" placeholder="添加任务..." />
          <select id="taskTypeSelect" class="selectInput"></select>
        </div>

        <div class="taskList" id="taskList"></div>

        <div class="planCoach" id="planCoach"></div>

        <div class="interruptionSection">
          <label class="fieldLabel" for="interruptionInput">干扰收集</label>
          <div class="inlineCapture">
            <input id="interruptionInput" class="textInput" type="text" placeholder="先记下来，不打断当前番茄钟" />
            <button class="miniButton primary" id="captureInterruptionButton" type="button">收起</button>
          </div>
          <div class="interruptionList" id="interruptionList"></div>
          <button class="textButton flushLeft" id="clearInterruptionsButton" type="button">清空干扰收集箱</button>
        </div>
      </section>
```

- [ ] **步骤 2：验证**

刷新页面。旧的"今日计划"和"编排建议"两个折叠面板应消失，替换为新的 Plan section（此时内容为空，后续任务填充）。干扰收集区应在 Plan 页内。

---

## 任务 8：Plan 页 CSS

**文件：**
- 修改：`styles.css`

- [ ] **步骤 1：删除旧 section 样式**

删除 `.todayBand`、`.frankBand`、`.coachGrid`、`.coachTile`、`.laneGrid`、`.laneCard` 及其子规则的样式。

- [ ] **步骤 2：添加 Plan 页样式**

```css
.planBand {
  margin: 10px 0;
  padding: 14px 0;
  border-top: 1px solid var(--line);
}

.planDate {
  margin: 0 0 12px;
  color: var(--muted);
  font-size: 12px;
}

.taskAddBar {
  display: grid;
  grid-template-columns: 1fr auto;
  gap: 8px;
  margin-bottom: 14px;
}

.taskAddBar .selectInput {
  min-width: 80px;
}

.taskList {
  display: grid;
  gap: 8px;
}

.taskItem {
  padding: 12px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--card);
  cursor: pointer;
  transition: transform 120ms ease-out;
}

.taskItem:active {
  transform: scale(0.99);
}

.taskItem.running {
  border-color: var(--accent);
  background: var(--accent-bg);
}

.taskItem.done {
  opacity: 0.5;
}

.taskItemTop {
  display: flex;
  align-items: center;
  gap: 10px;
}

.taskCheckbox {
  width: 20px;
  height: 20px;
  border-radius: 6px;
  border: 2px solid var(--line);
  flex-shrink: 0;
  display: grid;
  place-items: center;
}

.taskItem.done .taskCheckbox {
  background: var(--accent);
  border-color: var(--accent);
  color: var(--paper);
  font-size: 11px;
}

.taskText {
  flex: 1;
  font-size: 13px;
  color: var(--ink);
}

.taskItem.done .taskText {
  text-decoration: line-through;
}

.taskTypeTag {
  padding: 2px 6px;
  border-radius: 4px;
  background: var(--line-soft);
  color: var(--muted);
  font-size: 9px;
  white-space: nowrap;
}

.taskItem.running .taskTypeTag {
  background: var(--accent);
  color: var(--paper);
}

.taskMeta {
  margin-left: 30px;
  margin-top: 4px;
  color: var(--muted);
  font-size: 10px;
}

.taskItem.running .taskMeta {
  color: var(--accent);
  font-weight: 500;
}

.planCoach {
  margin-top: 16px;
  padding: 12px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--line-soft);
  color: var(--muted);
  font-size: 12px;
  line-height: 1.5;
}

.planCoach strong {
  color: var(--ink);
}

.interruptionSection {
  margin-top: 20px;
  border-top: 1px solid var(--line);
  padding-top: 14px;
}
```

- [ ] **步骤 3：验证**

刷新页面。Plan 页应有正确的样式框架，任务输入栏、列表区域、编排建议框、干扰收集区布局正常。

---

## 任务 9：Plan 页 JS 逻辑

**文件：**
- 修改：`app.js`

- [ ] **步骤 1：添加 DOM 引用和渲染函数**

在 `app.js` DOM 引用区域添加：

```js
const taskInput = document.querySelector("#taskInput");
const taskTypeSelect = document.querySelector("#taskTypeSelect");
const taskList = document.querySelector("#taskList");
const planCount = document.querySelector("#planCount");
const planDate = document.querySelector("#planDate");
const planCoach = document.querySelector("#planCoach");
```

- [ ] **步骤 2：添加 renderPlan() 函数**

```js
function renderPlan() {
  const now = new Date();
  planDate.textContent = `${now.getMonth() + 1}月${now.getDate()}日 · ${state.tasks.length} 项计划 · 合计 ${formatHours(todayPlanTotal())}`;
  planCount.textContent = `${state.tasks.length} 项`;
  taskTypeSelect.innerHTML = state.timeTypes
    .map((t) => `<option value="${t.id}">${escapeHtml(t.name)}</option>`)
    .join("");
  taskList.innerHTML = state.tasks
    .map((task) => {
      const type = state.timeTypes.find((t) => t.id === task.typeId);
      const meta = task.status === "running"
        ? `● 专注中 · ${formatTime(state.timer.remainingSeconds)} 剩余`
        : task.status === "done"
          ? `✓ ${state.pomodoros.find((p) => p.id === task.pomodoroId)?.minutes || state.durationMinutes}m · ${formatShortTime(task.completedAt)}`
          : `点击开始 · ${state.durationMinutes}m`;
      return `
        <div class="taskItem ${task.status}" data-task-id="${task.id}">
          <div class="taskItemTop">
            <div class="taskCheckbox">${task.status === "done" ? "✓" : ""}</div>
            <span class="taskText">${escapeHtml(task.text)}</span>
            <span class="taskTypeTag">${escapeHtml(type?.name || "")}</span>
          </div>
          <div class="taskMeta">${meta}</div>
        </div>
      `;
    })
    .join("");
  planCoach.innerHTML = `<strong>编排建议</strong><br>${scheduleAdvice()}`;
}
```

- [ ] **步骤 3：在 render() 中调用 renderPlan()**

在 `render()` 函数中，将 `renderFocus()` 和 `renderCoach()` 的调用替换为 `renderPlan()`:

```js
function render() {
  syncTimerWithClock();
  normalizeTimerTask();
  renderPlan();
  renderTimer();
  renderStats();
  renderSummary();
  saveState();
}
```

注意：删除旧的 `renderFocus()` 和 `renderCoach()` 调用。保留这两个函数但不从 render 调用（或删除它们）。

- [ ] **步骤 4：添加 addTask() 函数**

```js
function addTask() {
  const text = taskInput.value.trim();
  if (!text) return;
  state.tasks.push({
    id: makeId("task"),
    text: text.slice(0, 200),
    typeId: taskTypeSelect.value,
    status: "pending",
    createdAt: new Date().toISOString(),
    pomodoroId: null,
    completedAt: null,
  });
  taskInput.value = "";
  render();
}
```

- [ ] **步骤 5：添加 startTask() 函数**

```js
function startTask(taskId) {
  const task = state.tasks.find((t) => t.id === taskId);
  if (!task || task.status !== "pending") return;
  state.tasks.forEach((t) => { if (t.status === "running") t.status = "pending"; });
  task.status = "running";
  state.timer.typeId = task.typeId;
  state.selectedTypeId = task.typeId;
  startTimer();
}
```

- [ ] **步骤 6：添加事件绑定**

```js
document.querySelector("#taskInput").addEventListener("keydown", (event) => {
  if (event.key !== "Enter") return;
  event.preventDefault();
  addTask();
});

taskList.addEventListener("click", (event) => {
  const item = event.target.closest("[data-task-id]");
  if (!item) return;
  const task = state.tasks.find((t) => t.id === item.dataset.taskId);
  if (!task) return;
  if (task.status === "pending") {
    startTask(task.id);
    document.querySelector("#timerTitle").scrollIntoView({ block: "start" });
  }
});
```

- [ ] **步骤 7：保留干扰收集事件**

确保现有干扰收集的事件绑定不变（`captureInterruptionButton`、`clearInterruptionsButton`、`interruptionInput` 的 Enter 键）。这些元素 ID 没变，事件绑定应仍有效。

- [ ] **步骤 8：验证**

刷新页面。在 Plan 页输入任务文字 + 选择方向 + Enter，任务应出现在列表中。点击待开始任务应启动番茄钟并跳转到计时器，任务变为"专注中"状态。完成复盘后任务应变为"已完成"。编排建议显示在任务列表下方。

---

## 任务 10：统计页 HTML 结构

**文件：**
- 修改：`index.html`（在 summaryBand 之前插入）

- [ ] **步骤 1：添加统计页 section**

在 `<section class="summaryBand"` 之前插入：

```html
      <section class="statsBand" aria-labelledby="statsTitle">
        <div class="sectionHead">
          <div>
            <p class="eyebrow">Investment</p>
            <h2 id="statsTitle">时间投入</h2>
          </div>
        </div>
        <div class="statsOverview" id="statsOverview"></div>
        <div class="statsDetail" id="statsDetail" style="display:none;"></div>
      </section>
```

- [ ] **步骤 2：验证**

刷新页面。统计页 section 应出现在总结区之前，内容为空。

---

## 任务 11：统计页 CSS

**文件：**
- 修改：`styles.css`

- [ ] **步骤 1：添加统计页样式**

```css
.statsBand {
  margin: 10px 0;
  padding: 14px 0;
  border-top: 1px solid var(--line);
}

.statsOverview {
  display: grid;
  gap: 18px;
}

.statDirection {
  cursor: pointer;
}

.statDirectionTop {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 6px;
}

.statDirectionName {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
  font-weight: 600;
  font-family: Georgia, "Songti SC", serif;
  color: var(--ink);
}

.statMainlineTag {
  padding: 1px 5px;
  background: var(--accent);
  color: var(--paper);
  font-size: 9px;
  border-radius: 4px;
  font-weight: 500;
  font-family: -apple-system, "PingFang SC", sans-serif;
}

.statHours {
  font-size: 13px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
  color: var(--ink);
}

.statProgress {
  width: 100%;
  height: 6px;
  background: var(--line-soft);
  border-radius: 3px;
  margin-bottom: 4px;
}

.statProgressFill {
  height: 100%;
  border-radius: 3px;
  transition: width 400ms ease-out;
}

.statProgressFill.mainline {
  background: var(--accent);
}

.statProgressFill.other {
  background: var(--muted);
}

.statProgressInfo {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: var(--muted);
}

.statProgressInfo .left {
  color: var(--ink);
  font-weight: 500;
}

.statsRecent {
  margin-top: 20px;
  border-top: 1px solid var(--line);
  padding-top: 14px;
}

.statsRecent h3 {
  margin: 0 0 10px;
  font-size: 13px;
  color: var(--ink);
  font-weight: 600;
  font-family: -apple-system, "PingFang SC", sans-serif;
}

.statsRecentItem {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid var(--line-soft);
}

.statsRecentItem:last-child {
  border-bottom: 0;
}

.statsBack {
  display: flex;
  align-items: center;
  gap: 6px;
  color: var(--muted);
  font-size: 12px;
  margin-bottom: 16px;
  cursor: pointer;
}

.milestoneCard {
  padding: 14px 16px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--card);
  margin-bottom: 20px;
}

.milestoneCardTop {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  margin-bottom: 8px;
}

.milestoneCardLabel {
  font-size: 13px;
  font-weight: 600;
  color: var(--ink);
}

.milestoneCardGap {
  font-size: 20px;
  font-weight: 700;
  color: var(--accent);
  font-family: Georgia, serif;
}

.milestonePath {
  display: grid;
  gap: 10px;
  margin-bottom: 20px;
}

.milestoneRow {
  display: flex;
  align-items: center;
  gap: 10px;
}

.milestoneDot {
  width: 20px;
  height: 20px;
  border-radius: 50%;
  flex-shrink: 0;
  display: grid;
  place-items: center;
}

.milestoneDot.done {
  background: var(--accent);
  color: var(--paper);
  font-size: 9px;
}

.milestoneDot.current {
  border: 2px solid var(--accent);
  position: relative;
}

.milestoneDot.future {
  border: 2px solid var(--line);
}

.milestoneRowText {
  font-size: 12px;
  color: var(--muted);
}

.milestoneRowText.done {
  text-decoration: line-through;
}

.milestoneRowText.current {
  color: var(--ink);
  font-weight: 600;
}

.milestoneDots {
  padding-left: 10px;
  color: var(--line);
  font-size: 14px;
  line-height: 0.5;
}

.statBigNumber {
  text-align: center;
  margin: 16px 0 20px;
}

.statBigNumber span:first-child {
  font-size: 52px;
  font-weight: 700;
  color: var(--ink);
  font-family: Georgia, serif;
  letter-spacing: -0.02em;
  line-height: 1;
}

.statBigNumber span:last-child {
  color: var(--muted);
  font-size: 20px;
  font-family: Georgia, serif;
}
```

- [ ] **步骤 2：验证**

刷新页面，统计页样式框架就绪。

---

## 任务 12：统计页 JS 逻辑

**文件：**
- 修改：`app.js`

- [ ] **步骤 1：添加 nextMilestone() 函数**

```js
function nextMilestone(totalMinutes) {
  const hours = totalMinutes / 60;
  if (hours < 10) return { target: 600, label: "入门", hours: 10 };
  if (hours < 50) return { target: 3000, label: "上手", hours: 50 };
  if (hours < 100) return { target: 6000, label: "熟练", hours: 100 };
  if (hours < 1000) return { target: 60000, label: "精通", hours: 1000 };
  if (hours >= 10000) return { target: 600000, label: "大师", hours: 10000, achieved: true };
  const next = Math.ceil(hours / 1000) * 1000;
  return { target: next * 60, label: "", hours: next };
}
```

- [ ] **步骤 2：添加 renderStats() 函数**

```js
let statsDetailTypeId = null;

function renderStats() {
  const statsOverview = document.querySelector("#statsOverview");
  const statsDetail = document.querySelector("#statsDetail");
  if (!statsOverview || !statsDetail) return;
  if (statsDetailTypeId) {
    statsOverview.style.display = "none";
    statsDetail.style.display = "";
    statsDetail.innerHTML = renderStatsDetail(statsDetailTypeId);
    statsDetail.querySelector(".statsBack")?.addEventListener("click", () => {
      statsDetailTypeId = null;
      renderStats();
    });
    return;
  }
  statsOverview.style.display = "";
  statsDetail.style.display = "none";
  const sorted = state.timeTypes.slice().sort((a, b) => a.priority - b.priority);
  statsOverview.innerHTML = sorted
    .filter((t) => t.totalMinutes > 0 || t.todayPlanMinutes > 0)
    .map((type) => {
      const m = nextMilestone(type.totalMinutes);
      const pct = Math.min((type.totalMinutes / m.target) * 100, 100);
      const gap = Math.max(m.target - type.totalMinutes, 0);
      const isMain = type.priority === 1;
      return `
        <div class="statDirection" data-type-id="${type.id}">
          <div class="statDirectionTop">
            <span class="statDirectionName">${escapeHtml(type.name)}${isMain ? '<span class="statMainlineTag">主线</span>' : ""}</span>
            <span class="statHours">${formatHours(type.totalMinutes)}</span>
          </div>
          <div class="statProgress"><div class="statProgressFill ${isMain ? "mainline" : "other"}" style="width:${pct}%"></div></div>
          <div class="statProgressInfo">
            <span class="left">还差 ${formatHours(gap)} 到 ${m.hours}h${m.label ? " · " + m.label : ""}</span>
            <span>${Math.round(pct)}%</span>
          </div>
        </div>
      `;
    }).join("") + `
      <div class="statsRecent">
        <h3>最近记录</h3>
        ${state.pomodoros.slice(0, 5).map((p) => `
          <div class="statsRecentItem">
            <div><span style="color:var(--ink);font-size:12px;font-weight:500">${escapeHtml(p.typeName)}</span> <span style="color:var(--muted);font-size:11px;margin-left:6px">${escapeHtml(p.completed || "")}</span></div>
            <span style="color:var(--muted);font-size:10px">${p.minutes}m · ${formatShortTime(p.createdAt)}</span>
          </div>
        `).join("") || '<p style="color:var(--muted);font-size:12px">还没有记录</p>'}
      </div>
    `;
  statsOverview.querySelectorAll("[data-type-id]").forEach((el) => {
    el.addEventListener("click", () => {
      statsDetailTypeId = el.dataset.typeId;
      renderStats();
    });
  });
}
```

- [ ] **步骤 3：添加 renderStatsDetail() 函数**

```js
function renderStatsDetail(typeId) {
  const type = state.timeTypes.find((t) => t.id === typeId);
  if (!type) return "";
  const m = nextMilestone(type.totalMinutes);
  const gap = Math.max(m.target - type.totalMinutes, 0);
  const pct = Math.min((type.totalMinutes / m.target) * 100, 100);
  const records = state.pomodoros.filter((p) => p.typeId === typeId).slice(0, 10);
  const milestones = [
    { h: 10, label: "入门" },
    { h: 50, label: "上手" },
    { h: 100, label: "熟练" },
    { h: 1000, label: "精通" },
  ];
  for (let h = 2000; h <= 9000; h += 1000) milestones.push({ h, label: "" });
  milestones.push({ h: 10000, label: "大师" });
  const currentHours = type.totalMinutes / 60;
  let pathHtml = "";
  let hiddenCount = 0;
  let startedHidden = false;
  milestones.forEach((ms, i) => {
    if (ms.h > 1000 && ms.h < currentHours - 1000 && ms.h !== m.hours) {
      if (!startedHidden) { hiddenCount++; startedHidden = true; }
      else if (ms.h < currentHours - 1000 && ms.h !== m.hours && i < milestones.length - 1) { hiddenCount++; return; }
    }
    startedHidden = false;
    const done = currentHours >= ms.h;
    const current = m.hours === ms.h && !done;
    const dotClass = done ? "done" : current ? "current" : "future";
    const textClass = done ? "done" : current ? "current" : "";
    const gapText = current ? ` <span style="color:var(--accent);font-size:10px;margin-left:4px">还差 ${formatHours(gap)}</span>` : "";
    pathHtml += `<div class="milestoneRow"><div class="milestoneDot ${dotClass}">${done ? "✓" : ""}</div><span class="milestoneRowText ${textClass}">${ms.h}h${ms.label ? " · " + ms.label : ""}${gapText}</span></div>`;
  });
  if (hiddenCount > 1) pathHtml = pathHtml.replace(/<div class="milestoneRow"><div class="milestoneDot future"><\/div><span class="milestoneRowText">2000h<\/span><\/div>/, '<div class="milestoneDots">···</div>');
  return `
    <div class="statsBack">‹ 投入</div>
    <h2 style="margin:0 0 4px;font-size:22px;color:var(--ink);font-weight:700;font-family:Georgia,'Songti SC',serif">${escapeHtml(type.name)}</h2>
    <p style="margin:0 0 20px;color:var(--muted);font-size:12px">${escapeHtml(type.goal)}</p>
    <div class="statBigNumber"><span>${Math.floor(currentHours)}</span><span>h</span></div>
    <div class="milestoneCard">
      <div class="milestoneCardTop">
        <span class="milestoneCardLabel">下一站 · ${m.hours}h${m.label ? " " + m.label : ""}</span>
        <span class="milestoneCardGap">${formatHours(gap)}</span>
      </div>
      <div class="statProgress"><div class="statProgressFill mainline" style="width:${pct}%"></div></div>
      <div class="statProgressInfo">
        <span>已完成 ${Math.round(pct)}%</span>
        <span>每天 2h · 约 ${Math.ceil(gap / 120)} 天后</span>
      </div>
    </div>
    <h3 style="margin:0 0 12px;font-size:13px;color:var(--ink);font-weight:600;font-family:-apple-system,sans-serif">里程碑路径</h3>
    <div class="milestonePath">${pathHtml}</div>
    <div class="statsRecent" style="border-top:1px solid var(--line);padding-top:14px">
      <h3 style="margin:0 0 10px;font-size:13px;color:var(--ink);font-weight:600;font-family:-apple-system,sans-serif">${escapeHtml(type.name)}记录</h3>
      ${records.map((p) => `
        <div class="statsRecentItem">
          <div><span style="color:var(--ink);font-size:12px">${escapeHtml(p.completed || "")}</span></div>
          <span style="color:var(--muted);font-size:10px">${p.minutes}m · ${formatShortTime(p.createdAt)}</span>
        </div>
      `).join("") || '<p style="color:var(--muted);font-size:12px">暂无记录</p>'}
    </div>
  `;
}
```

- [ ] **步骤 4：验证**

刷新页面。统计页应显示每个方向的进度条和下一里程碑信息。点击方向应进入详情页，显示大数字、里程碑卡片、里程碑路径和记录列表。点击"‹ 投入"返回概览。

---

## 任务 13：日记页 HTML 结构

**文件：**
- 修改：`index.html`（在 statsBand 之后、summaryBand 之前插入）

- [ ] **步骤 1：添加日记页 section**

在 `<section class="statsBand"` 块之后、`<section class="summaryBand"` 之前插入：

```html
      <section class="journalBand" aria-labelledby="journalTitle">
        <div class="sectionHead">
          <div>
            <p class="eyebrow">Journal</p>
            <h2 id="journalTitle">日记</h2>
          </div>
          <div class="journalNav">
            <button class="iconButton" id="journalPrev" type="button" aria-label="前一天">‹</button>
            <span class="journalDate" id="journalDate"></span>
            <button class="iconButton" id="journalNext" type="button" aria-label="后一天">›</button>
          </div>
        </div>

        <div class="moodSelector" id="moodSelector">
          <button class="moodBtn" data-mood="grateful" type="button">🙏</button>
          <button class="moodBtn" data-mood="calm" type="button">😐</button>
          <button class="moodBtn" data-mood="low" type="button">😔</button>
          <button class="moodBtn" data-mood="anxious" type="button">😤</button>
        </div>

        <div class="verseCard" id="verseCard">
          <p class="verseText" id="verseText">加载经文中...</p>
          <p class="verseRef" id="verseRef"></p>
          <div class="verseActions">
            <button class="textButton" id="verseExpand" type="button">展开全文 ▾</button>
            <button class="textButton" id="verseRefresh" type="button">换一句</button>
          </div>
        </div>

        <div class="verseDetail" id="verseDetail" style="display:none;"></div>

        <div class="canvasContainer" id="canvasContainer">
          <canvas id="journalCanvas" class="journalCanvas"></canvas>
          <div class="notesLayer" id="notesLayer"></div>
        </div>

        <div class="canvasToolbar">
          <button class="toolBtn active" id="toolPen" type="button" aria-label="画笔">✎</button>
          <button class="toolBtn" id="toolText" type="button" aria-label="文字">T</button>
          <button class="toolBtn" id="toolEraser" type="button" aria-label="橡皮">⌫</button>
          <div class="toolDivider"></div>
          <button class="colorBtn active" data-color="#c44838" type="button"><span style="background:#c44838"></span></button>
          <button class="colorBtn" data-color="#2c2825" type="button"><span style="background:#2c2825"></span></button>
          <button class="colorBtn" data-color="#8a857f" type="button"><span style="background:#8a857f"></span></button>
        </div>
      </section>
```

- [ ] **步骤 2：验证**

刷新页面。日记页 section 应出现在统计页和总结区之间。

---

## 任务 14：日记页 CSS

**文件：**
- 修改：`styles.css`

- [ ] **步骤 1：添加日记页样式**

```css
.journalBand {
  margin: 10px 0;
  padding: 14px 0;
  border-top: 1px solid var(--line);
}

.journalNav {
  display: flex;
  align-items: center;
  gap: 8px;
}

.journalNav .iconButton {
  width: 28px;
  height: 28px;
  min-height: 28px;
  font-size: 14px;
}

.journalDate {
  font-size: 13px;
  color: var(--muted);
  min-width: 80px;
  text-align: center;
}

.moodSelector {
  display: flex;
  gap: 8px;
  margin: 12px 0;
}

.moodBtn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: 1px solid var(--line);
  background: transparent;
  font-size: 18px;
  display: grid;
  place-items: center;
  transition: transform 120ms ease-out;
}

.moodBtn:active { transform: scale(0.95); }

.moodBtn.active {
  border-color: var(--accent);
  background: var(--accent-bg);
}

.verseCard {
  padding: 12px 14px;
  border-left: 3px solid var(--accent);
  border-radius: 0 8px 8px 0;
  background: var(--card);
  margin-bottom: 12px;
}

.verseText {
  margin: 0 0 6px;
  color: var(--ink);
  font-size: 13px;
  font-family: Georgia, "Songti SC", serif;
  line-height: 1.6;
}

.verseRef {
  margin: 0 0 8px;
  color: var(--muted);
  font-size: 10px;
}

.verseActions {
  display: flex;
  gap: 8px;
}

.verseDetail {
  border: 1px solid var(--line);
  border-radius: 12px;
  background: var(--card);
  overflow: hidden;
  margin-bottom: 12px;
}

.verseDetailHeader {
  padding: 12px 14px 8px;
  border-bottom: 1px solid var(--line-soft);
}

.verseDetailHeader h3 {
  margin: 0 0 2px;
  font-size: 15px;
  font-weight: 700;
  font-family: Georgia, "Songti SC", serif;
}

.verseDetailVerses {
  padding: 10px 14px;
}

.verseDetailVerse {
  margin-bottom: 8px;
  font-size: 13px;
  font-family: Georgia, "Songti SC", serif;
  line-height: 1.7;
  color: var(--ink);
}

.verseDetailVerse sup {
  color: var(--accent);
  font-size: 9px;
  font-weight: 600;
  margin-right: 4px;
}

.verseDetailSection {
  padding: 10px 14px;
  border-top: 1px solid var(--line-soft);
}

.verseDetailSection h4 {
  margin: 0 0 6px;
  font-size: 9px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.8px;
  color: var(--muted);
}

.verseDetailSection p {
  font-size: 12px;
  line-height: 1.6;
  color: var(--muted);
}

.verseExplanation {
  padding: 8px 10px;
  background: var(--line-soft);
  border-radius: 6px;
  margin-bottom: 6px;
}

.verseExplanation strong {
  color: var(--accent);
  font-size: 10px;
}

.verseExplanation p {
  margin: 2px 0 0;
  color: var(--ink);
  font-size: 11px;
  line-height: 1.5;
}

.verseDetailActions {
  padding: 10px 14px;
  border-top: 1px solid var(--line-soft);
  display: flex;
  gap: 8px;
}

.verseDetailActions button {
  flex: 1;
  padding: 8px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--card);
  color: var(--ink);
  font-size: 11px;
  font-weight: 500;
}

.canvasContainer {
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--card);
  height: 240px;
  position: relative;
  overflow: hidden;
  touch-action: none;
}

.journalCanvas {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
}

.notesLayer {
  position: absolute;
  inset: 0;
  pointer-events: none;
}

.noteTag {
  position: absolute;
  padding: 6px 10px;
  background: var(--accent-bg);
  border: 1px solid var(--line);
  border-radius: 6px;
  max-width: 160px;
  font-size: 11px;
  color: var(--ink);
  pointer-events: auto;
  cursor: move;
  user-select: none;
  touch-action: none;
}

.noteInput {
  position: absolute;
  padding: 6px 10px;
  background: var(--accent-bg);
  border: 1px solid var(--accent);
  border-radius: 6px;
  font-size: 11px;
  color: var(--ink);
  outline: 0;
  min-width: 80px;
  box-shadow: 0 2px 8px rgba(196, 72, 56, 0.15);
}

.canvasToolbar {
  display: flex;
  gap: 6px;
  margin-top: 10px;
  justify-content: center;
  align-items: center;
}

.toolBtn {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  border: 1px solid var(--line);
  background: var(--card);
  font-size: 14px;
  color: var(--muted);
  display: grid;
  place-items: center;
  transition: transform 120ms ease-out;
}

.toolBtn:active { transform: scale(0.95); }

.toolBtn.active {
  border-color: var(--accent);
  background: var(--accent-bg);
  color: var(--accent);
}

.toolDivider {
  width: 1px;
  height: 20px;
  background: var(--line);
  margin: 0 4px;
}

.colorBtn {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  border: 1px solid var(--line);
  background: var(--card);
  display: grid;
  place-items: center;
}

.colorBtn span {
  width: 14px;
  height: 14px;
  border-radius: 50%;
  display: block;
}

.colorBtn.active {
  border-color: var(--accent);
}

.fullChapter {
  margin-bottom: 12px;
}

.fullChapterVerse {
  margin-bottom: 8px;
  font-size: 13px;
  font-family: Georgia, "Songti SC", serif;
  line-height: 1.7;
  color: var(--muted);
}

.fullChapterVerse.highlight {
  padding: 8px 10px;
  background: var(--accent-bg);
  border-radius: 6px;
  border-left: 3px solid var(--accent);
  color: var(--ink);
  font-weight: 500;
}

.fullChapterVerse sup {
  color: var(--accent);
  font-size: 10px;
  font-weight: 600;
  margin-right: 4px;
}
```

- [ ] **步骤 2：验证**

刷新页面。日记页样式框架就绪。

---

## 任务 15：日记页 JS — 心情与经文

**文件：**
- 修改：`app.js`

- [ ] **步骤 1：添加常量和 DOM 引用**

```js
const MOOD_KEYWORDS = {
  grateful: ["喜乐", "感谢", "恩典"],
  calm: ["平安", "安息", "安稳"],
  low: ["安慰", "怜悯", "力量"],
  anxious: ["忧虑", "不要怕", "信心"],
};

const VERSE_COMMENTARY = {};

const journalDate = document.querySelector("#journalDate");
const verseCard = document.querySelector("#verseCard");
const verseText = document.querySelector("#verseText");
const verseRef = document.querySelector("#verseRef");
const verseDetail = document.querySelector("#verseDetail");
const moodSelector = document.querySelector("#moodSelector");
let journalCurrentDate = new Date().toISOString().slice(0, 10);
let canvasTool = "pen";
let canvasColor = "#c44838";
```

- [ ] **步骤 2：添加 todayKey() 和 getJournal()**

```js
function todayKey() {
  return journalCurrentDate;
}

function getJournal() {
  if (!state.journals[todayKey()]) {
    state.journals[todayKey()] = {
      mood: null,
      verse: null,
      strokes: [],
      notes: [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };
  }
  return state.journals[todayKey()];
}
```

- [ ] **步骤 3：添加 fetchVerse() 和 stripHtml()**

```js
function stripHtml(html) {
  const tmp = document.createElement("div");
  tmp.innerHTML = html;
  return tmp.textContent || tmp.innerText || "";
}

async function fetchVerse(mood) {
  const keywords = MOOD_KEYWORDS[mood];
  if (!keywords) {
    const res = await fetch("https://bolls.life/get-random-verse/CUV/", { signal: AbortSignal.timeout(5000) });
    const data = await res.json();
    return { book: data.book, chapter: data.chapter, verse: data.verse, text: stripHtml(data.text), translation: "CUV" };
  }
  const keyword = keywords[Math.floor(Math.random() * keywords.length)];
  const res = await fetch(`https://bolls.life/v2/find/CUV?search=${encodeURIComponent(keyword)}&limit=50&page=1`, { signal: AbortSignal.timeout(5000) });
  const data = await res.json();
  if (!data.results || !data.results.length) {
    const fallback = await fetch("https://bolls.life/get-random-verse/CUV/", { signal: AbortSignal.timeout(5000) });
    const fb = await fallback.json();
    return { book: fb.book, chapter: fb.chapter, verse: fb.verse, text: stripHtml(fb.text), translation: "CUV" };
  }
  const pick = data.results[Math.floor(Math.random() * Math.min(data.results.length, 20))];
  return { book: pick.book, chapter: pick.chapter, verse: pick.verse, text: stripHtml(pick.text), translation: "CUV" };
}

async function fetchChapter(book, chapter) {
  const res = await fetch(`https://bolls.life/get-text/CUV/${book}/${chapter}/`, { signal: AbortSignal.timeout(5000) });
  const data = await res.json();
  return data.map((v) => ({ verse: v.verse, text: stripHtml(v.text) }));
}
```

- [ ] **步骤 4：添加 renderJournal()**

```js
function renderJournal() {
  const j = getJournal();
  const d = new Date(todayKey());
  journalDate.textContent = `${d.getMonth() + 1}月${d.getDate()}日`;
  moodSelector.querySelectorAll(".moodBtn").forEach((btn) => {
    btn.classList.toggle("active", btn.dataset.mood === j.mood);
  });
  if (j.verse) {
    verseText.textContent = `"${j.verse.text}"`;
    const bookNames = { 1: "创世记", 2: "出埃及记", 3: "利未记", 4: "民数记", 5: "申命记", 19: "诗篇", 20: "箴言", 22: "雅歌", 40: "马太福音", 41: "马可福音", 42: "路加福音", 43: "约翰福音", 44: "使徒行传", 45: "罗马书", 46: "哥林多前书", 47: "哥林多后书", 48: "加拉太书", 49: "以弗所书", 50: "腓立比书", 51: "歌罗西书", 52: "帖撒罗尼迦前书", 53: "帖撒罗尼迦后书", 54: "提摩太前书", 55: "提摩太后书", 56: "提多书", 57: "腓利门书", 58: "希伯来书", 59: "雅各书", 60: "彼得前书", 61: "彼得后书", 62: "约翰一书", 63: "约翰二书", 64: "约翰三书", 65: "犹大书", 66: "启示录", 9: "撒母耳记上", 10: "撒母耳记下", 11: "列王纪上", 12: "列王纪下", 13: "历代志上", 14: "历代志下", 15: "以斯拉记", 16: "尼希米记", 17: "以斯帖记", 18: "约伯记", 21: "传道书", 23: "以赛亚书", 24: "耶利米书", 25: "耶利米哀歌", 26: "以西结书", 27: "但以理书", 28: "何西阿书", 29: "约珥书", 30: "阿摩司书", 31: "俄巴底亚书", 32: "约拿书", 33: "弥迦书", 34: "那鸿书", 35: "哈巴谷书", 36: "西番雅书", 37: "哈该书", 38: "撒迦利亚书", 39: "玛拉基书", 6: "约书亚记", 7: "士师记", 8: "路得记" };
    const bookName = bookNames[j.verse.book] || `书卷${j.verse.book}`;
    verseRef.textContent = `${bookName} ${j.verse.chapter}:${j.verse.verse} · 和合本`;
  } else {
    verseText.textContent = "选择心情或点击换一句获取经文";
    verseRef.textContent = "";
  }
  verseDetail.style.display = "none";
  verseDetail.innerHTML = "";
  renderCanvas();
}
```

- [ ] **步骤 5：添加经文展开和事件**

```js
async function expandVerse() {
  const j = getJournal();
  if (!j.verse) return;
  verseDetail.style.display = "";
  verseDetail.innerHTML = '<p style="padding:14px;color:var(--muted);font-size:12px">加载中...</p>';
  try {
    const chapter = await fetchChapter(j.verse.book, j.verse.chapter);
    const start = Math.max(1, j.verse.verse - 2);
    const end = Math.min(chapter.length, j.verse.verse + 3);
    const verses = chapter.filter((v) => v.verse >= start && v.verse <= end);
    const bookNames = {};
    const key = `${j.verse.book}-${j.verse.chapter}`;
    const commentary = VERSE_COMMENTARY[key];
    verseDetail.innerHTML = `
      <div class="verseDetailHeader">
        <h3>经文详情</h3>
        <span style="color:var(--muted);font-size:10px">和合本（CUV）</span>
      </div>
      <div class="verseDetailVerses">
        ${verses.map((v) => `<div class="verseDetailVerse"><sup>${v.verse}</sup>${v.text}</div>`).join("")}
      </div>
      ${commentary ? `
        <div class="verseDetailSection">
          <h4>上下文</h4>
          <p>${escapeHtml(commentary.context)}</p>
        </div>
        <div class="verseDetailSection">
          <h4>解释</h4>
          ${commentary.explanations.map((e) => `<div class="verseExplanation"><strong>${escapeHtml(e.word)}</strong><p>${escapeHtml(e.text)}</p></div>`).join("")}
        </div>
      ` : '<div class="verseDetailSection"><h4>解释</h4><p style="color:var(--muted)">暂无解释</p></div>'}
      <div class="verseDetailActions">
        <button id="verseReadChapter" type="button">📖 读全章</button>
        <button id="verseCopy" type="button">📋 复制</button>
        <button id="verseCollapse" type="button">▴ 收起</button>
      </div>
    `;
    document.querySelector("#verseReadChapter")?.addEventListener("click", () => readFullChapter(chapter, j.verse));
    document.querySelector("#verseCopy")?.addEventListener("click", () => {
      navigator.clipboard.writeText(`${verses.map((v) => v.text).join(" ")} (${verseRef.textContent})`);
    });
    document.querySelector("#verseCollapse")?.addEventListener("click", () => {
      verseDetail.style.display = "none";
      verseDetail.innerHTML = "";
    });
  } catch {
    verseDetail.innerHTML = '<p style="padding:14px;color:var(--muted);font-size:12px">网络不可用，稍后再试。</p>';
  }
}

async function readFullChapter(chapter, verse) {
  verseDetail.innerHTML = `
    <div class="verseDetailHeader"><h3>第 ${verse.chapter} 章</h3></div>
    <div class="verseDetailVerses fullChapter">
      ${chapter.map((v) => `<div class="fullChapterVerse ${v.verse === verse.verse ? "highlight" : ""}"><sup>${v.verse}</sup>${v.text}</div>`).join("")}
    </div>
    <div class="verseDetailActions">
      <button id="verseBackToDetail" type="button">‹ 返回</button>
    </div>
  `;
  document.querySelector("#verseBackToDetail")?.addEventListener("click", expandVerse);
}

moodSelector.addEventListener("click", async (event) => {
  const btn = event.target.closest("[data-mood]");
  if (!btn) return;
  const mood = btn.dataset.mood;
  const j = getJournal();
  j.mood = mood;
  saveState();
  moodSelector.querySelectorAll(".moodBtn").forEach((b) => b.classList.toggle("active", b.dataset.mood === mood));
  verseText.textContent = "加载经文中...";
  verseRef.textContent = "";
  try {
    j.verse = await fetchVerse(mood);
    saveState();
    renderJournal();
  } catch {
    verseText.textContent = "网络不可用，稍后再试。";
  }
});

document.querySelector("#verseExpand").addEventListener("click", () => {
  if (verseDetail.style.display === "none") expandVerse();
  else { verseDetail.style.display = "none"; verseDetail.innerHTML = ""; }
});

document.querySelector("#verseRefresh").addEventListener("click", async () => {
  const j = getJournal();
  verseText.textContent = "加载经文中...";
  verseRef.textContent = "";
  try {
    j.verse = await fetchVerse(j.mood);
    saveState();
    renderJournal();
  } catch {
    verseText.textContent = "网络不可用，稍后再试。";
  }
});

document.querySelector("#journalPrev").addEventListener("click", () => {
  const d = new Date(todayKey());
  d.setDate(d.getDate() - 1);
  journalCurrentDate = d.toISOString().slice(0, 10);
  renderJournal();
});

document.querySelector("#journalNext").addEventListener("click", () => {
  const d = new Date(todayKey());
  d.setDate(d.getDate() + 1);
  journalCurrentDate = d.toISOString().slice(0, 10);
  renderJournal();
});
```

- [ ] **步骤 6：在 render() 中调用 renderJournal()**

在 `render()` 函数中添加 `renderJournal();`:

```js
function render() {
  syncTimerWithClock();
  normalizeTimerTask();
  renderPlan();
  renderTimer();
  renderStats();
  renderJournal();
  renderSummary();
  saveState();
}
```

- [ ] **步骤 7：验证**

刷新页面。日记页应显示日期、心情选择器、经文卡片（加载中）、空白画布、工具栏。选择心情后应 fetch 对应经文。点击"展开全文"应加载经文详情。点击"读全章"应展开整章。换日期应切换日记。

---

## 任务 16：日记页 JS — 画布交互

**文件：**
- 修改：`app.js`

- [ ] **步骤 1：添加 renderCanvas() 和画布初始化**

```js
let canvasCtx = null;
let currentStroke = null;

function renderCanvas() {
  const canvas = document.querySelector("#journalCanvas");
  const notesLayer = document.querySelector("#notesLayer");
  if (!canvas || !notesLayer) return;
  const dpr = window.devicePixelRatio || 1;
  const rect = canvas.getBoundingClientRect();
  canvas.width = rect.width * dpr;
  canvas.height = rect.height * dpr;
  canvasCtx = canvas.getContext("2d");
  canvasCtx.scale(dpr, dpr);
  canvasCtx.lineCap = "round";
  canvasCtx.lineJoin = "round";
  canvasCtx.lineWidth = 2;
  redrawCanvas();
  renderNotes(notesLayer);
}

function redrawCanvas() {
  if (!canvasCtx) return;
  const canvas = document.querySelector("#journalCanvas");
  const rect = canvas.getBoundingClientRect();
  canvasCtx.clearRect(0, 0, rect.width, rect.height);
  const j = getJournal();
  j.strokes.forEach((stroke) => {
    canvasCtx.strokeStyle = stroke.color;
    canvasCtx.beginPath();
    stroke.points.forEach((pt, i) => {
      if (i === 0) canvasCtx.moveTo(pt[0], pt[1]);
      else canvasCtx.lineTo(pt[0], pt[1]);
    });
    canvasCtx.stroke();
  });
}

function renderNotes(notesLayer) {
  const j = getJournal();
  notesLayer.innerHTML = "";
  j.notes.forEach((note) => {
    const el = document.createElement("div");
    el.className = "noteTag";
    el.style.left = note.x + "px";
    el.style.top = note.y + "px";
    el.style.transform = `rotate(${note.rotate}deg)`;
    el.textContent = note.text;
    el.dataset.noteId = note.id;
    notesLayer.appendChild(el);
    setupNoteDrag(el, note);
  });
}
```

- [ ] **步骤 2：添加画笔交互**

```js
function setupCanvasEvents() {
  const canvas = document.querySelector("#journalCanvas");
  const container = document.querySelector("#canvasContainer");
  if (!canvas || !container) return;

  container.addEventListener("pointerdown", (e) => {
    if (canvasTool === "pen") {
      const rect = canvas.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;
      currentStroke = { color: canvasColor, points: [[x, y]] };
      getJournal().strokes.push(currentStroke);
      canvasCtx.strokeStyle = canvasColor;
      canvasCtx.beginPath();
      canvasCtx.moveTo(x, y);
      container.setPointerCapture(e.pointerId);
    } else if (canvasTool === "text") {
      const rect = container.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;
      if (e.target.classList.contains("noteTag") || e.target.classList.contains("noteInput")) return;
      createNoteInput(x, y);
    } else if (canvasTool === "eraser") {
      const rect = canvas.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;
      eraseAtPoint(x, y);
    }
  });

  container.addEventListener("pointermove", (e) => {
    if (!currentStroke || canvasTool !== "pen") return;
    const rect = canvas.getBoundingClientRect();
    const x = e.clientX - rect.left;
    const y = e.clientY - rect.top;
    currentStroke.points.push([x, y]);
    canvasCtx.lineTo(x, y);
    canvasCtx.stroke();
  });

  container.addEventListener("pointerup", (e) => {
    if (currentStroke) {
      currentStroke = null;
      saveState();
    }
  });
}

function eraseAtPoint(x, y) {
  const j = getJournal();
  const tolerance = 10;
  const before = j.strokes.length + j.notes.length;
  j.strokes = j.strokes.filter((s) => !s.points.some((pt) => Math.hypot(pt[0] - x, pt[1] - y) < tolerance));
  if (j.strokes.length + j.notes.length < before) {
    redrawCanvas();
    saveState();
  }
}

function createNoteInput(x, y) {
  const notesLayer = document.querySelector("#notesLayer");
  const input = document.createElement("input");
  input.className = "noteInput";
  input.type = "text";
  input.style.left = x + "px";
  input.style.top = y + "px";
  input.placeholder = "输入文字...";
  notesLayer.appendChild(input);
  input.focus();
  const commit = () => {
    const text = input.value.trim();
    if (text) {
      const note = {
        id: makeId("note"),
        text: text.slice(0, 200),
        x, y,
        rotate: (Math.random() * 6 - 3),
      };
      getJournal().notes.push(note);
      saveState();
    }
    input.remove();
    renderNotes(notesLayer);
  };
  input.addEventListener("blur", commit);
  input.addEventListener("keydown", (e) => {
    if (e.key === "Enter") { e.preventDefault(); commit(); }
    if (e.key === "Escape") input.remove();
  });
}

function setupNoteDrag(el, note) {
  let startX, startY, origX, origY;
  let pressTimer = null;
  el.addEventListener("pointerdown", (e) => {
    e.stopPropagation();
    startX = e.clientX;
    startY = e.clientY;
    origX = note.x;
    origY = note.y;
    pressTimer = setTimeout(() => {
      const j = getJournal();
      j.notes = j.notes.filter((n) => n.id !== note.id);
      saveState();
      renderNotes(document.querySelector("#notesLayer"));
    }, 500);
    el.setPointerCapture(e.pointerId);
  });
  el.addEventListener("pointermove", (e) => {
    if (pressTimer) { clearTimeout(pressTimer); pressTimer = null; }
    note.x = origX + (e.clientX - startX);
    note.y = origY + (e.clientY - startY);
    el.style.left = note.x + "px";
    el.style.top = note.y + "px";
  });
  el.addEventListener("pointerup", () => {
    if (pressTimer) { clearTimeout(pressTimer); pressTimer = null; }
    saveState();
  });
}
```

- [ ] **步骤 3：添加工具栏事件**

```js
document.querySelector("#toolPen").addEventListener("click", () => {
  canvasTool = "pen";
  document.querySelectorAll(".toolBtn").forEach((b) => b.classList.remove("active"));
  document.querySelector("#toolPen").classList.add("active");
});

document.querySelector("#toolText").addEventListener("click", () => {
  canvasTool = "text";
  document.querySelectorAll(".toolBtn").forEach((b) => b.classList.remove("active"));
  document.querySelector("#toolText").classList.add("active");
});

document.querySelector("#toolEraser").addEventListener("click", () => {
  canvasTool = "eraser";
  document.querySelectorAll(".toolBtn").forEach((b) => b.classList.remove("active"));
  document.querySelector("#toolEraser").classList.add("active");
});

document.querySelectorAll(".colorBtn").forEach((btn) => {
  btn.addEventListener("click", () => {
    canvasColor = btn.dataset.color;
    document.querySelectorAll(".colorBtn").forEach((b) => b.classList.remove("active"));
    btn.classList.add("active");
  });
});
```

- [ ] **步骤 4：在文件末尾初始化画布**

在 `app.js` 末尾（`render()` 调用之前）添加：

```js
setupCanvasEvents();
```

- [ ] **步骤 5：验证**

刷新页面。画笔模式下拖动应画线条，切换颜色后线条颜色变化。文字模式下点击空白应出现输入框，输入文字 Enter 后固定为便签。便签可拖动，长按 500ms 删除。橡皮模式下点击线条附近应删除。刷新页面后画布内容应保持。

---

## 任务 17：底部导航更新

**文件：**
- 修改：`index.html` 第 141-158 行（bottomNav）
- 修改：`styles.css` `.bottomNav`

- [ ] **步骤 1：替换导航项**

将 `<nav class="bottomNav">` 内容替换为：

```html
      <nav class="bottomNav" aria-label="主导航">
        <a href="#timerTitle">
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="13" r="8"/><path d="M12 9v5l3 2M9 2h6"/></svg>
          番茄
        </a>
        <a href="#planTitle">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 11l3 3L22 4M21 12v7H3V5h12"/></svg>
          计划
        </a>
        <a href="#statsTitle">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 3v18h18M7 14l3-3 4 4 5-5"/></svg>
          投入
        </a>
        <a href="#journalTitle">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 19l7-7 3 3-7 7-3-3zM18 13l-1.5-7.5L2 2l3.5 14.5L13 18zM2 2l7.586 7.586M11 11a2 2 0 1 1-4 0 2 2 0 0 1 4 0z"/></svg>
          日记
        </a>
        <a href="#summaryTitle">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h14v16H5zM8 8h8M8 12h8M8 16h5"/></svg>
          总结
        </a>
      </nav>
```

- [ ] **步骤 2：更新 grid 列数**

```css
.bottomNav {
  grid-template-columns: repeat(5, 1fr);
}
```

- [ ] **步骤 3：验证**

刷新页面。底部应有 5 个导航项，点击各项目应跳转到对应 section。

---

## 任务 18：计时结束提示音

**文件：**
- 修改：`app.js`

- [ ] **步骤 1：添加 playChime()**

```js
function playChime() {
  try {
    const ctx = new (window.AudioContext || window.webkitAudioContext)();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.type = "square";
    osc.frequency.value = 800;
    gain.gain.setValueAtTime(0.3, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.2);
    osc.start();
    osc.stop(ctx.currentTime + 0.2);
  } catch {}
  try {
    if (navigator.vibrate) navigator.vibrate(200);
  } catch {}
}
```

- [ ] **步骤 2：在 syncTimerWithClock 中调用**

在 `syncTimerWithClock()` 函数中，`state.timer.status = "elapsed"` 之后添加：

```js
    playChime();
```

- [ ] **步骤 3：验证**

启动一个 5 分钟番茄钟，等待结束后（或临时改 duration 为 1 分钟测试），应听到短促提示音。

---

## 任务 19：运行状态交互禁用

**文件：**
- 修改：`app.js` `renderTimer()`
- 修改：`styles.css`

- [ ] **步骤 1：在 renderTimer 中禁用时长按钮**

在 `renderTimer()` 函数的 `document.querySelectorAll(".durationButton")` 部分替换为：

```js
  const isRunning = state.timer.status === "running";
  document.querySelectorAll(".durationButton").forEach((button) => {
    button.classList.toggle("active", Number(button.dataset.minutes) === state.durationMinutes);
    button.classList.toggle("disabled", isRunning);
  });
```

- [ ] **步骤 2：添加 disabled 样式**

```css
.durationButton.disabled {
  opacity: 0.4;
  pointer-events: none;
}
```

- [ ] **步骤 3：验证**

启动番茄钟后，时长按钮（10m/25m）应变灰且不可点击。暂停或结束后恢复可用。

---

## 任务 20：总结区文案更新

**文件：**
- 修改：`app.js` `renderSummary()`

- [ ] **步骤 1：更新 renderSummary()**

```js
function renderSummary() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  const m = nextMilestone(type.totalMinutes);
  const gap = Math.max(m.target - type.totalMinutes, 0);
  summaryText.value = [
    `当前方向：${type.name}。`,
    `累计投入：${formatHours(type.totalMinutes)}，下一里程碑：${m.hours}h${m.label ? " " + m.label : ""}，还差 ${formatHours(gap)}。`,
    `今日计划：${formatHours(type.todayPlanMinutes)}。`,
    `今日编排：${scheduleAdvice()}`,
    `番茄钟记录：${state.pomodoros.length} 轮。`,
    `所有方向：${state.timeTypes.map((item) => `${item.name} ${formatHours(item.totalMinutes)}`).join("；")}。`,
  ].join("\n");
}
```

- [ ] **步骤 2：验证**

总结区文本应包含里程碑信息。

---

## 任务 21：缓存版本更新

**文件：**
- 修改：`index.html`、`sw.js`、`app.js`（如有 service worker 注册）

- [ ] **步骤 1：更新 index.html 版本号**

将 `styles.css?v=8` 改为 `styles.css?v=9`，`app.js?v=8` 改为 `app.js?v=9`。

- [ ] **步骤 2：更新 sw.js**

```js
const CACHE_NAME = "loopdo-v9";
```

- [ ] **步骤 3：更新 app.js 中 focusList 旧引用清理**

检查 `app.js` 中是否还有引用已删除的 DOM 元素（`focusList`、`focusCount`、`mainlineStrip`、`coachLanes` 等）。删除这些变量声明和所有引用。确保 `renderFocus()` 和 `renderCoach()` 函数被删除或不再被调用。

- [ ] **步骤 4：验证**

完整刷新页面（清除 service worker 缓存）。所有 5 个导航页面应正常工作：番茄钟计时、Plan 添加任务并启动、统计查看里程碑、日记画图和经文、总结复制。localStorage 数据保持连续。

---

## 自检

**1. 规格覆盖度：**
- 视觉设计系统 → 任务 1-4, 17 ✅
- 复盘流程简化 → 任务 5 ✅
- 统计页 → 任务 10-12 ✅
- Plan 页 → 任务 7-9 ✅
- 日记页（心情+经文+画布） → 任务 13-16 ✅
- 体验改进（提示音、禁用、空状态） → 任务 18-19 ✅
- 导航更新 → 任务 17 ✅
- 缓存版本 → 任务 21 ✅
- 数据结构扩展 → 任务 6 ✅

**2. 占位符扫描：** 无 TODO、无"待定"、所有步骤含完整代码。✅

**3. 类型一致性：** `nextMilestone` 返回 `{ target, label, hours }`，在 `renderStats`、`renderStatsDetail`、`renderSummary` 中一致使用。`getJournal()` 返回 `{ mood, verse, strokes, notes }`，在画布和经文函数中一致。`completeRunningTask` 在任务 6 定义，在任务 5 的 `saveReview` 中调用。✅
