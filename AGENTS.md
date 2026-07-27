# AGENTS.md

## Project

LoopDo — a single-page Pomodoro + TODO PWA for personal time-investment tracking. Vanilla HTML/CSS/JS, no build step, no dependencies, no framework.

## Run / Verify

```bash
python3 -m http.server 5180 --bind 0.0.0.0
# open http://localhost:5180
```

No tests, lint, or typecheck exist. Verification is manual: serve, open in browser or iOS Simulator.

```bash
xcrun simctl boot "iPhone 17"
xcrun simctl openurl booted "http://127.0.0.1:5180/?v=8"
```

Use `127.0.0.1` (not `localhost`) in Simulator to bypass stale service-worker cache.

## Cache Versioning (critical gotcha)

When changing any asset, bump the version in **three places together**:

1. `index.html` — `?v=N` query string on `styles.css` and `app.js` (currently `v8`)
2. `sw.js` — `CACHE_NAME` constant (currently `"loopdo-v8"`)
3. Simulator/URL — `?v=N` query string when testing

Forgetting any one leaves users/Simulator with stale cached assets.

## State & Persistence

- All state persists to `localStorage` under key `loopdo-time-state-v1`.
- `mergeState()` spreads `starterState` first, then saved state — adding new fields to `starterState` auto-migrates for existing users. Changing existing field shapes requires explicit migration logic.
- `structuredClone(starterState)` is used for reset; keep `starterState` as a plain serializable object.

## Architecture

- `index.html` — markup, loads `app.js` and `styles.css` with cache-bust query param.
- `app.js` — single ES module: state management, rendering, event handlers, service worker registration. No imports.
- `styles.css` — all styling, mobile-first (480px max), desktop grid at 900px+.
- `sw.js` — cache-first service worker. Caches the full asset list in `ASSETS` array; update both that array and `CACHE_NAME` when adding files.
- `manifest.webmanifest` — PWA manifest, portrait, standalone display.

## Timer Recovery

Timer stores `endsAt` (ISO timestamp) and recalculates `remainingSeconds` on `visibilitychange`, `focus`, and `pageshow` via `syncTimerWithClock()`. Do not rely on `setInterval` alone — it pauses when the tab is backgrounded on iOS.

## Deploy

- **Vercel** (current preview): static deploy, `vercel.json` sets `cleanUrls`, `trailingSlash: false`, and `Cache-Control: no-cache` for `sw.js`.
- **China access**: Vercel requires VPN; for domestic hosting see `DOMESTIC_PWA_HOSTING.md` (Aliyun OSS + ICP-filed domain).

## Conventions

- UI text is in Chinese (`lang="zh-CN"`).
- No comments in code; keep it that way.
- No package manager — do not add `package.json` or npm dependencies unless asked.
- `escapeHtml()` is used for all user-provided text injected via `innerHTML`; reuse it for any new dynamic HTML.
