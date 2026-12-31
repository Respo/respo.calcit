---
title: "Respo API"
scope: "module"
kind: "overview"
category: "reference"
aliases:
  - "API"
  - "API Overview"
  - "respo api"
  - "api docs"
  - "respo.core"
entry_for:
  - "api reference"
  - "respo.core"
  - "component api"
---

## Respo API

**📚 Documentation Index**

- [← Back to README](../README.md)
- [Beginner Guide](beginner-guide.md)
- [🤖 Respo-Agent Guide (On-Demand Topic Index)](Respo-Agent.md#quick-lookup-index) - For LLM development
- [Browser Debugging & DevTools](guide/debugging.md)
- [Guide Topics](guide/)
- [CLI Tools Reference](../Agents.md)

Detailed API descriptions now live in source doc strings inside `calcit.cirru`.
Use Calcit CLI to inspect them:

```bash
calcit query def respo.core/defcomp
calcit query def respo.core/render!
calcit query def respo.render.html/make-string
```

`calcit query examples <ns/def>` is also useful when an API has runnable examples.

The type contract of each public API (which positions are precise and which stay open on purpose) is collected in [公共 API 的类型契约](guide/api-types.md).
Error handling (`Result`-based `try-render!`, structured `RespoError`, compile-time checks, and DOM patch diagnostics) is documented in [错误诊断与调试指南](guide/error-diagnostics.md).
Browser live inspection (`window.__RESPO_DEBUG__`, render telemetry, live tracing, Vite source maps) is documented in [Browser Debugging & DevTools](guide/debugging.md).

### User APIs

| Namespace            | Function          |
| -------------------- | ----------------- |
| `respo.core`         | `defcomp`         |
| `respo.hooks`        | `use-state` `use-toggle` `use-disclosure` `use-text-state` `use-num-state` |
|                      | `use-ref` `clear-ephemeral-refs-under!` `use-scroll` `use-window-scroll` `scroll-options` |
|                      | `use-presence` `comp-presence` `PresenceOps` `PresenceState` |
|                      | `RespoPlugin` `DomBehavior` `Scrollable` `OverlayOps` `DomPropsChainOps` |
|                      | `register-states-op!` `bind-states-op` `bind-states-value-op` `encode-hook-state` `dispatch-state!` `make-hook-sandbox` |
|                      | `on-toggle-click` `on-turn-on-click` `on-turn-off-click` `on-set-click` `on-reset-click` `on-input-slot` |
|                      | `div`             |
|                      | `<>`              |
|                      | `defeffect`       |
|                      | `dispatch-fn`     |
|                      | `event-fn`        |
|                      | `create-element`  |
|                      | `render!`         |
|                      | `try-render!`     |
|                      | `configure-events!` |
|                      | `render-with!`    |
|                      | `memo-comp-by`    |
|                      | `memo-value-by`   |
|                      | `clear-cache!`    |
|                      | `realize-ssr!`    |
|                      | `list->`          |
|                      | `keyed->`         |
|                      | `keyed-element`   |
|                      | `keyed-component` |
|                      | `for-keyed`       |
|                      | `show`            |
|                      | `effect-on-mount` |
|                      | `effect-on-update` |
|                      | `effect-on-unmount` |
|                      | `effect-watch`    |
|                      | `error-boundary` `comp-error-boundary` |
|                      | `create-context` `with-context` `use-context` |
|                      | `create-portal` `comp-portal` |
|                      | `format-vdom-tree` `get-render-stats` `RenderStats` |
|                      | `set-debug-trace!` `*debug-trace?` `install-devtools-hook!` |
|                      | `make-render-scheduler` |
|                      | `>>`              |
|                      | `pick-state` `state-cursor` |
|                      | `event-value` `event-checked?` `keyboard-info` |
| `respo.cursor`       | `empty-states` `update-states-tree` `update-state-map` `update-state-tree` `get-state-at` |
| `respo.dom`          | `window-scroll-y` `document-scroll-height` `window-inner-height` `window-scroll-to-top!` `start-view-transition!` |
| `respo.css`          | `defstyle` `create-style!` `create-static-style!` `render-css-block` |
| `respo.resource`     | `resource-idle` `resource-reducer` `load-resource!` `comp-resource-boundary` |
|                      | `ActionState` `ActionEvent` `action-idle` `action-reducer` `run-action!` `use-action-state` |
| `respo.schema`       | `DomProps` `EventConfig` `ListenerMode` (`:property` `:add-event-listener` `:delegated`) `RespoError` `ErrorBoundaryInfo` `dev?` `format-coord` `format-respo-error` |
| `respo.comp.space`   | `comp-space` `=<` `space-x` `space-y` |
| `respo.comp.inspect` | `comp-inspect`    |
| `respo.render.html`  | `make-string`     |
| `respo.ffi.browser`  | `query-selector`：查询并返回 `Option<respo.dom/DomElement>` |
|                      | `effect-element`（deprecated）：effect 收到的 `el` 已经是 `respo.dom/DomElement` |

### Lower level APIs

Normally you do not need these lower level APIs for everyday component work, but they are useful for understanding the rendering pipeline.

| Namespace                 | Function             |
| ------------------------- | -------------------- |
| `respo.util.format`       | `purify-element`     |
|                           | `mute-element`       |
| `respo.util.list`         | `map-with-idx`       |
| `respo.render.diff`       | `find-element-diffs` |
| `respo.render.patch`      | `apply-dom-changes` `try-apply-dom-changes` |
| `respo.controller.client` | `activate-instance!` |
|                           | `patch-instance!` `try-patch-instance!` |

Legacy standalone API pages were merged into source doc strings. Older names such as `make-html` and `render-app` are no longer separate API pages.

The immutable-data-oriented conditional, keyed list, lifecycle, ref, resource, error, and batching APIs are introduced together in [Common primitives](guide/common-primitives.md).

### APIs

#### make-render-scheduler

`respo.core/make-render-scheduler` takes a zero-argument render callback and a
trailing `Option<enqueue!>`, and returns a zero-argument request function.
`Option :none` (or omission of that trailing argument) uses `queueMicrotask`.
Calls made before the queued callback runs are coalesced into one render. Create
the scheduler once per watch registration and read the authoritative store inside
the callback:

```cirru.no-check
let
    schedule! $ respo.core/make-render-scheduler
      fn () $ render-app!
      %:: Option :none
  add-watch! *store :rerender $ fn (_current _previous) (schedule!)
```

The scheduler stores only a queued flag. It resets that flag before invoking the
callback, allowing a later request to enqueue another render. It does not cancel
callbacks when a watch is removed; use a registration guard during hot swapping,
as shown in the [beginner guide](beginner-guide.md#rerender-on-updates).

`Option :some enqueue!` supplies custom timing. The enqueue function receives the
zero-argument callback; it should enqueue it once. A synchronous enqueue function
renders immediately and does not provide microtask batching. This runnable example
captures callbacks to test batching without a browser:

```cirru
let
    *renders $ ref 0
    *enqueued $ ref 0
    request! $ respo.core/make-render-scheduler
      fn () (swap! *renders inc)
        , &unit
      Option :some $ fn (_task)
        fn-type $ Fn (Fn (-> Unit)) (-> Unit)
        swap! *enqueued inc
        , &unit
  request!
  request!
  assert= 0 @*renders
  assert= 1 @*enqueued
```

**Choosing timing:** `render!` and `render-with!` always update the DOM
synchronously. Use a direct call or synchronous watch for tests that inspect the
DOM immediately after dispatch. Use the scheduler for store update bursts; await
its microtask before inspecting the DOM, or inject and explicitly flush a test queue.

##### map-with-idx

```cirru.no-check
respo.util.list/map-with-idx ([] :a :b) identity
; [] ([] 0 :a) ([] 1 :b)
```
