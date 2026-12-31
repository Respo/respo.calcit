---
title: "Browser Debugging & DevTools Guide"
scope: "module"
kind: "guide"
category: "debugging"
aliases:
  - "debugging"
  - "devtools"
  - "__RESPO_DEBUG__"
  - "trace"
entry_for:
  - "browser debugging"
  - "respo debug"
  - "devtools hook"
---

# Browser Debugging & DevTools Guide

**📚 Navigation**

- [← Back to README](../../README.md)
- [🤖 Respo-Agent Guide](../Respo-Agent.md)
- [Error Diagnostics](./error-diagnostics.md)
- [API Reference](../api.md)

Respo `0.22.2+` includes lightweight built-in telemetry, live console tracing, virtual DOM tree formatting, and an automatic read-only Chrome DevTools hook (`window.__RESPO_DEBUG__`) with zero timer overhead when tracing is off.

---

## 1. Live Inspection in Chrome DevTools (`window.__RESPO_DEBUG__`)

When `respo.schema/dev?` is `true` (automatically detected on `localhost` / `127.0.0.1` / `::1` / `*.localhost` or `?mode=dev`), the first `render!` / `try-mount-app!` installs a frozen read-only `globalThis.__RESPO_DEBUG__` helper:

```js
// Pretty-print and return the currently mounted virtual DOM tree
window.__RESPO_DEBUG__.tree()
// <Component :app>
//   <div @ app>
//     [0] <header @ app > 0>
//     [:list] <Component :comp-list>
//       <ul @ app > :list>

// Read render telemetry snapshot
window.__RESPO_DEBUG__.stats()
// { renderCount: 4, lastPatchCount: 2, lastDurationMs: 0.4, traceEnabled: false }

// Toggle live render/patch/event console tracing without rebuilding
window.__RESPO_DEBUG__.trace(true)
// [Respo Trace] enabled
// [Respo Event] :click @ app > :list > 0
// [Respo Trace] render #5: 2 patch(es) in 1ms

window.__RESPO_DEBUG__.trace(false)
// [Respo Trace] disabled
```

You can also use the same helpers directly from Calcit code or unit tests:

```cirru
ns app.debug-demo $ :require
  respo.core :refer $ div <> format-vdom-tree get-render-stats set-debug-trace!

let
    tree-text $ format-vdom-tree (div ({}) (<> |hello)) 0
    stats $ get-render-stats
  assert= true $ .includes? tree-text |<div>
  assert= true $ >= (:render-count stats) 0
  set-debug-trace! false
```

### Zero-Overhead Telemetry Design

- `render-count` and `last-patch-count` are always recorded in `respo.core/RenderStats`.
- `last-duration-ms` is only measured on `:js` via `js-ffi.shared/now-ms` while `@respo.core/*debug-trace?` is `true`, keeping production and untraced renders free of timer overhead.
- `respo.controller.resolve/build-deliver-event` emits `[Respo Event] :<event-name> @ <coord>` via `console.debug` only while tracing is enabled.

---

## 2. Source Maps in Vite + Zero-Throw Decoding (Calcit `0.80.8+`)

Calcit emits `.mjs.map` source maps alongside `js-out/*.mjs`. Enable source maps in `vite.config.mjs` so Chrome DevTools maps stack frames and breakpoints back to Calcit expressions even in preview/production builds:

```js
// vite.config.mjs
export default {
  build: {
    sourcemap: true,
  },
};
```

Starting with **Calcit `0.80.8+`**, `$tryDecodeMapAs` uses a zero-throw return protocol instead of throwing and catching internal exceptions during map/union decoding. That means you can safely turn on **"Pause on caught exceptions"** in Chrome DevTools without stopping on normal Respo prop or state decoding!

---

## 3. Common Pitfalls & Quick Fixes

### A. Forgetting to call `render-app!` after `restore-storage!` or `dispatch-control!`

Store updates triggered outside a watched `dispatch!` path (for example, hydrating `*store` in `restore-storage!`, or mutating state inside `dispatch-control!` before `add-watch!` is registered) will not trigger a DOM patch automatically.

- **Fix**: Call `(render-app!)` immediately after `restore-storage!` / `dispatch-control!`, or route state restoration through the watched `*store` after `add-watch!` is installed.
- **Check in DevTools**: Run `window.__RESPO_DEBUG__.stats()` — if `renderCount` did not increment after an action, the watcher or `render-app!` call was skipped.

### B. Duplicate hook cursors in the same parent scope

Hooks (`use-state`, `use-toggle`, `use-disclosure`, `use-ref`, `use-scroll`) isolate state by the cursor created with `(>> states :key)`. Reusing the same key (or passing `states` directly without `>>`) in two hooks causes them to overwrite each other's state.

- **Fix**: Give every hook or child component a distinct stable key under `states`, e.g. `(>> states :search)` and `(>> states :filter)`.
- **Check in DevTools**: Inspect `window.__RESPO_DEBUG__.tree()` to verify child keys and coordinates (`[key] <tag @ coord>`).

### C. `Reflect.set` read-only DOM property warnings

In development mode (`respo.schema/dev?` is `true`), `respo.dom/set-dom-prop!` logs a warning (`[Respo] DOM property assignment rejected ...`) when a property write via `Reflect.set` returns `false` (for example, writing a read-only DOM getter or passing an HTML attribute that should use `setAttribute`).

- **Fix**: Check whether the prop should be an HTML attribute (`aria-*`, `data-*`, `:role`, `:html-for`, `:list`, `:form`, `:popover-target`) or a writable DOM property, and inspect `docs/guide/dom-properties.md`.

### D. Missing `:features :io :state` on `defcomp` / `memo-comp-by`

When a `defcomp` calls stateful or IO hooks/helpers (`create-portal`, `comp-error-boundary`, `use-context`, `with-context`, etc.), declare `:features :io :state` (and `:js-ffi` if calling browser APIs directly) on the component schema. `memo-comp-by` uses `:features :pass`, so effect features propagate automatically through memoized call sites.
