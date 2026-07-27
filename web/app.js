const STORAGE_KEY = "loopdo-time-state-v1";

const starterState = {
  selectedTypeId: "programming",
  durationMinutes: 25,
  timer: {
    status: "idle",
    remainingSeconds: 25 * 60,
    typeId: "programming",
    startedAt: null,
    endsAt: null,
    endedAt: null,
  },
  timeTypes: [
    {
      id: "english",
      name: "英语",
      goal: "能在真实工作里自然开口",
      totalMinutes: 1260,
      todayPlanMinutes: 50,
      priority: 2,
    },
    {
      id: "programming",
      name: "编程",
      goal: "长期积累可交付的软件能力",
      totalMinutes: 3420,
      todayPlanMinutes: 90,
      priority: 1,
    },
    {
      id: "product",
      name: "产品",
      goal: "把想法变成简单可验证的 MVP",
      totalMinutes: 1880,
      todayPlanMinutes: 45,
      priority: 3,
    },
    {
      id: "health",
      name: "健身",
      goal: "保持稳定精力和身体状态",
      totalMinutes: 760,
      todayPlanMinutes: 30,
      priority: 4,
    },
  ],
  pomodoros: [],
  interruptions: [],
};

let state = loadState();
let tickHandle = null;

const focusList = document.querySelector("#focusList");
const focusCount = document.querySelector("#focusCount");
const timerTaskSelect = document.querySelector("#timerTaskSelect");
const timerStageBadge = document.querySelector("#timerStageBadge");
const timerTime = document.querySelector("#timerTime");
const timerMeta = document.querySelector("#timerMeta");
const timerReliability = document.querySelector("#timerReliability");
const mainlineStrip = document.querySelector("#mainlineStrip");
const nowTaskTitle = document.querySelector("#nowTaskTitle");
const nowNextAction = document.querySelector("#nowNextAction");
const startPauseButton = document.querySelector("#startPauseButton");
const finishButton = document.querySelector("#finishButton");
const mainlineCoach = document.querySelector("#mainlineCoach");
const nextActionCoach = document.querySelector("#nextActionCoach");
const focusGuard = document.querySelector("#focusGuard");
const coachLanes = document.querySelector("#coachLanes");
const interruptionInput = document.querySelector("#interruptionInput");
const interruptionList = document.querySelector("#interruptionList");
const summaryText = document.querySelector("#summaryText");
const reviewDialog = document.querySelector("#reviewDialog");
const reviewForm = document.querySelector("#reviewForm");
const doneInput = document.querySelector("#doneInput");
const blockedInput = document.querySelector("#blockedInput");
const nextActionInput = document.querySelector("#nextActionInput");

function loadState() {
  const saved = localStorage.getItem(STORAGE_KEY);
  if (!saved) return structuredClone(starterState);
  try {
    return mergeState(JSON.parse(saved));
  } catch {
    return structuredClone(starterState);
  }
}

function mergeState(saved) {
  return {
    ...structuredClone(starterState),
    ...saved,
    timer: { ...starterState.timer, ...(saved.timer || {}) },
    timeTypes: Array.isArray(saved.timeTypes) ? saved.timeTypes : starterState.timeTypes,
    pomodoros: Array.isArray(saved.pomodoros) ? saved.pomodoros : [],
    interruptions: Array.isArray(saved.interruptions) ? saved.interruptions : [],
  };
}

function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

function currentType() {
  return state.timeTypes.find((type) => type.id === state.selectedTypeId) || state.timeTypes[0];
}

function render() {
  syncTimerWithClock();
  normalizeTimerTask();
  renderFocus();
  renderTimer();
  renderCoach();
  renderSummary();
  saveState();
}

function normalizeTimerTask() {
  if (!state.timeTypes.some((type) => type.id === state.selectedTypeId)) {
    state.selectedTypeId = state.timeTypes[0]?.id || "";
  }
  if (!state.timer.typeId || !state.timeTypes.some((type) => type.id === state.timer.typeId)) {
    state.timer.typeId = state.selectedTypeId;
  }
}

function renderFocus() {
  const plannedTypes = state.timeTypes
    .slice()
    .sort((first, second) => first.priority - second.priority)
    .filter((type) => type.todayPlanMinutes > 0)
    .slice(0, 4);
  focusCount.textContent = `${plannedTypes.length}项`;
  focusList.innerHTML = plannedTypes
    .map((type, index) => {
      return `
        <button class="focusItem" type="button" data-type-id="${type.id}">
          <span class="focusIndex">${index + 1}</span>
          <span>
            <span class="focusTitle">${escapeHtml(type.name)} · 今天 ${formatHours(type.todayPlanMinutes)}</span>
            <span class="focusMeta">累计 ${formatHours(type.totalMinutes)} · ${escapeHtml(type.goal)}</span>
          </span>
        </button>
      `;
    })
    .join("");
}

function renderTimer() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  timerTaskSelect.innerHTML = state.timeTypes
    .map((item) => `<option value="${item.id}" ${item.id === type.id ? "selected" : ""}>${escapeHtml(item.name)} / 今日 ${formatHours(item.todayPlanMinutes)}</option>`)
    .join("");
  timerStageBadge.textContent = "投入";
  timerTime.textContent = formatTime(state.timer.remainingSeconds);
  mainlineStrip.textContent = `今日主线：${type.name} · 计划 ${formatHours(type.todayPlanMinutes)}`;
  nowTaskTitle.textContent = type.name;
  nowNextAction.textContent = `累计 ${formatHours(type.totalMinutes)} · ${type.goal}`;
  timerMeta.textContent = timerStatusLabel();
  timerReliability.innerHTML = reliabilityText();
  startPauseButton.querySelector("span").textContent =
    state.timer.status === "running" ? "暂停" : state.timer.status === "paused" ? "继续" : state.timer.status === "elapsed" ? "复盘" : "开始";
  document.querySelectorAll(".durationButton").forEach((button) => {
    button.classList.toggle("active", Number(button.dataset.minutes) === state.durationMinutes);
  });
}

function renderCoach() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  mainlineCoach.textContent = `${type.name} · 累计 ${formatHours(type.totalMinutes)}`;
  nextActionCoach.textContent = scheduleAdvice();
  focusGuard.textContent = `今日计划合计 ${formatHours(todayPlanTotal())}`;
  coachLanes.innerHTML = renderCoachLanes();
  const recentInterruptions = state.interruptions.slice(0, 3);
  interruptionList.innerHTML = recentInterruptions.length
    ? recentInterruptions
        .map((item) => {
          const type = state.timeTypes.find((entry) => entry.id === item.typeId);
          return `
            <div class="interruptionItem">
              <span>${escapeHtml(item.text)}</span>
              <small>${escapeHtml(type?.name || "LoopDo")} · ${formatShortTime(item.createdAt)}</small>
            </div>
          `;
        })
        .join("")
    : `<p class="emptyHint">干扰先放这里，番茄钟结束再处理。</p>`;
}

function renderCoachLanes() {
  return `
    <article class="laneCard">
      <h3>今日编排建议</h3>
      ${state.timeTypes
        .slice()
        .sort((first, second) => first.priority - second.priority)
        .filter((type) => type.todayPlanMinutes > 0)
        .map((type, index) => `<p><strong>${index + 1}. ${escapeHtml(type.name)}</strong><span>${formatPlanBlocks(type.todayPlanMinutes)} · 累计 ${formatHours(type.totalMinutes)}</span></p>`)
        .join("")}
    </article>
  `;
}

function renderSummary() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  summaryText.value = [
    `当前方向：${type.name}。`,
    `累计投入：${formatHours(type.totalMinutes)}，今日计划：${formatHours(type.todayPlanMinutes)}。`,
    `今日编排：${scheduleAdvice()}`,
    `所有方向：${state.timeTypes.map((item) => `${item.name} ${formatHours(item.totalMinutes)}`).join("；")}.`,
    `番茄钟记录：${state.pomodoros.length} 轮。`,
    `干扰收集箱：${state.interruptions.length ? state.interruptions.map((item) => item.text).slice(0, 3).join("；") : "暂无，继续当前下一步"}.`,
  ].join("\n");
}

function startTimer() {
  if (state.timer.status === "elapsed") {
    openReview();
    return;
  }
  const now = Date.now();
  state.timer.status = "running";
  state.timer.startedAt = state.timer.startedAt || new Date(now).toISOString();
  state.timer.endsAt = new Date(now + state.timer.remainingSeconds * 1000).toISOString();
  state.timer.endedAt = null;
  ensureTicking();
  render();
}

function pauseTimer() {
  syncTimerWithClock();
  state.timer.status = "paused";
  state.timer.endsAt = null;
  stopTicking();
  render();
}

function ensureTicking() {
  if (tickHandle) return;
  tickHandle = window.setInterval(() => {
    if (state.timer.status !== "running") return;
    syncTimerWithClock();
    if (state.timer.status === "elapsed") {
      stopTicking();
    }
    render();
  }, 1000);
}

function stopTicking() {
  if (tickHandle) {
    window.clearInterval(tickHandle);
    tickHandle = null;
  }
}

function resetTimer(minutes = state.durationMinutes) {
  state.durationMinutes = minutes;
  state.timer.remainingSeconds = minutes * 60;
  state.timer.status = "idle";
  state.timer.startedAt = null;
  state.timer.endsAt = null;
  state.timer.endedAt = null;
  stopTicking();
}

function openReview() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  doneInput.value = "";
  nextActionInput.value = `继续${type?.name || "当前方向"} 25 分钟`;
  blockedInput.value = "";
  reviewDialog.showModal();
}

function saveReview() {
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  if (!type) return;
  const record = {
    id: makeId("pomodoro"),
    typeId: type.id,
    typeName: type.name,
    minutes: state.durationMinutes,
    completed: doneInput.value.trim(),
    blocked: Boolean(blockedInput.value.trim()),
    blocker: blockedInput.value.trim(),
    nextAction: nextActionInput.value.trim(),
    createdAt: new Date().toISOString(),
  };
  state.pomodoros.unshift(record);
  type.totalMinutes += record.minutes;
  resetTimer();
  render();
}

function captureInterruption() {
  const text = interruptionInput.value.trim();
  if (!text) return;
  const type = state.timeTypes.find((item) => item.id === state.timer.typeId) || currentType();
  state.interruptions.unshift({
    id: makeId("interrupt"),
    text: text.slice(0, 120),
    typeId: type?.id || null,
    createdAt: new Date().toISOString(),
  });
  interruptionInput.value = "";
  render();
}

function enterLowEnergyMode() {
  resetTimer(10);
  render();
  document.querySelector("#timerTitle").scrollIntoView({ block: "start" });
}

function formatTime(seconds) {
  const minutes = Math.floor(seconds / 60);
  const rest = seconds % 60;
  return `${String(minutes).padStart(2, "0")}:${String(rest).padStart(2, "0")}`;
}

function formatHours(minutes) {
  if (minutes < 60) return `${minutes}m`;
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return rest ? `${hours}h${rest}m` : `${hours}h`;
}

function todayPlanTotal() {
  return state.timeTypes.reduce((sum, type) => sum + Number(type.todayPlanMinutes || 0), 0);
}

function formatPlanBlocks(minutes) {
  const count25 = Math.floor(minutes / 25);
  const rest = minutes % 25;
  const blocks = [];
  if (count25) blocks.push(`${count25} 个 25m`);
  if (rest) blocks.push(`${rest}m 收尾`);
  return blocks.length ? blocks.join(" + ") : "今天先不排";
}

function scheduleAdvice() {
  const planned = state.timeTypes
    .slice()
    .sort((first, second) => first.priority - second.priority)
    .filter((type) => type.todayPlanMinutes > 0);
  if (!planned.length) return "先给一个方向设定今日计划，再开始第一轮。";
  const first = planned[0];
  const total = todayPlanTotal();
  return `先做 ${first.name} ${formatPlanBlocks(first.todayPlanMinutes)}；今天合计 ${formatHours(total)}。`;
}

function syncTimerWithClock() {
  if (state.timer.status !== "running" || !state.timer.endsAt) return;
  const remaining = Math.ceil((new Date(state.timer.endsAt).getTime() - Date.now()) / 1000);
  if (remaining <= 0) {
    state.timer.remainingSeconds = 0;
    state.timer.status = "elapsed";
    state.timer.endedAt = state.timer.endedAt || new Date().toISOString();
    state.timer.endsAt = null;
    return;
  }
  state.timer.remainingSeconds = remaining;
}

function timerStatusLabel() {
  if (state.timer.status === "running") return `专注中，预计 ${formatShortTime(state.timer.endsAt)} 结束`;
  if (state.timer.status === "paused") return "已暂停";
  if (state.timer.status === "elapsed") return "已到点，点复盘保存结果";
  return "待开始";
}

function reliabilityText() {
  if (state.timer.status === "running") {
    return `<strong>后台校准中</strong><span>可切到别的页面，回来会按 ${formatShortTime(state.timer.endsAt)} 自动校准。</span>`;
  }
  if (state.timer.status === "elapsed") {
    return `<strong>番茄钟已到点</strong><span>页面可能刚从后台恢复，现在保存本轮复盘。</span>`;
  }
  return `<strong>后台校准已开启</strong><span>计时按目标结束时间恢复；iOS 锁屏提醒仍受系统限制。</span>`;
}

function formatShortTime(value) {
  if (!value) return "--:--";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "--:--";
  return date.toLocaleTimeString("zh-CN", { hour: "2-digit", minute: "2-digit" });
}

function makeId(prefix) {
  if (crypto.randomUUID) return crypto.randomUUID();
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

document.querySelector("#resetDemoButton").addEventListener("click", () => {
  if (!window.confirm("重置为示例数据？")) return;
  state = structuredClone(starterState);
  resetTimer(25);
  render();
});

document.querySelector("#lowEnergyButton").addEventListener("click", enterLowEnergyMode);
document.querySelector("#captureInterruptionButton").addEventListener("click", captureInterruption);
document.querySelector("#clearInterruptionsButton").addEventListener("click", () => {
  state.interruptions = [];
  render();
});

document.querySelector("#copySummaryButton").addEventListener("click", async () => {
  await navigator.clipboard.writeText(summaryText.value);
});

timerTaskSelect.addEventListener("change", (event) => {
  state.timer.typeId = event.target.value;
  state.selectedTypeId = event.target.value;
  render();
});

document.querySelectorAll(".durationButton").forEach((button) => {
  button.addEventListener("click", () => {
    resetTimer(Number(button.dataset.minutes));
    render();
  });
});

startPauseButton.addEventListener("click", () => {
  if (state.timer.status === "running") {
    pauseTimer();
  } else {
    startTimer();
  }
});

finishButton.addEventListener("click", openReview);

interruptionInput.addEventListener("keydown", (event) => {
  if (event.key !== "Enter") return;
  event.preventDefault();
  captureInterruption();
});

reviewForm.addEventListener("submit", (event) => {
  if (event.submitter?.value === "cancel") return;
  event.preventDefault();
  saveReview();
  reviewDialog.close();
});

focusList.addEventListener("click", (event) => {
  const button = event.target.closest("[data-type-id]");
  if (!button) return;
  const type = state.timeTypes.find((item) => item.id === button.dataset.typeId);
  if (!type) return;
  state.selectedTypeId = type.id;
  state.timer.typeId = type.id;
  render();
  document.querySelector("#timerTitle").scrollIntoView({ block: "start" });
});

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("./sw.js").catch(() => {});
}

function recoverTimerAfterResume() {
  syncTimerWithClock();
  if (state.timer.status !== "running") stopTicking();
  render();
}

document.addEventListener("visibilitychange", recoverTimerAfterResume);
window.addEventListener("focus", recoverTimerAfterResume);
window.addEventListener("pageshow", recoverTimerAfterResume);

if (state.timer.status === "running") ensureTicking();
render();
