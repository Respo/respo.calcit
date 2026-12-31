---
title: "Respo Development Guide for LLM Agents"
scope: "module"
kind: "agent"
category: "docs"
aliases:
  - "Respo-Agent"
  - "Respo Agent"
  - "agent guide"
entry_for:
  - "docs agents"
  - "llm agent"
---

# Respo Development Guide for LLM Agents

**Scannable on-demand reference for LLM agents building and debugging Respo `0.23.x` apps.**

## Quick Lookup Index

Read only the section or guide matching your current task:

| Task | Jump To / File |
| --- | --- |
| Writing a component, `defcomp`, `memo-comp-by`, `:features` | [§1 Components & Memoization](#1-components--memoization) · [guide/render-list.md](./guide/render-list.md) |
| Styling, `defstyle` nesting, CSSOM `--*` vars, `!important` | [§2 Styling & CSS Variables](#2-styling--css-variables) · [guide/styles.md](./guide/styles.md) |
| DOM props, `aria-*` / `data-*`, `<select :value>`, cursor | [§3 DOM Props, ARIA & Forms](#3-dom-props-aria--forms) · [guide/dom-properties.md](./guide/dom-properties.md) |
| Events, `addEventListener`, IME `:is-composing?`, listeners | [§4 Events & IME](#4-events--ime) · [guide/dom-events.md](./guide/dom-events.md) |
| State, `>>`, `pick-state`, Hooks, Typed Dispatch | [§5 State, Hooks & Typed Dispatch](#5-state-hooks--typed-dispatch) · [guide/hooks.md](./guide/hooks.md) · [guide/type-slots.md](./guide/type-slots.md) |
| Context, Portal, ErrorBoundary, ResourceBoundary, ViewTransition | [§6 Context, Portals, Boundaries & Transitions](#6-context-portals-boundaries--transitions) · [guide/common-primitives.md](./guide/common-primitives.md) |
| Debugging, `__RESPO_DEBUG__`, tracing, DevTools, pitfalls | [§7 Debugging & DevTools](#7-debugging--devtools) · [guide/debugging.md](./guide/debugging.md) · [guide/error-diagnostics.md](./guide/error-diagnostics.md) |
| Calcit CLI editing, querying, verification | [§8 CLI Workflow & Hard Rules](#8-cli-workflow--hard-rules) · [../Agents.md](../Agents.md) · [api.md](./api.md) |

---

## 1. Components & Memoization

- Define components with `defcomp`; mount/update with `render!` or `render-with!`.
- Standard `render!` automatically commits `memo-comp-by` / `memo-value-by` frames and prunes unused keys each render; failed `try-render!` aborts staged memo entries without corrupting the cache.
- **Effect feature propagation (`:features :io :state`)**: When a `defcomp` uses stateful/IO APIs (e.g. `create-portal`, `comp-error-boundary`, `use-context`, `with-context`), declare `:features :io :state` (and `:js-ffi` if needed) on its schema. `memo-comp-by` uses `:features :pass`, so caller features propagate transparently without wrapper boilerplate.
- Call `clear-cache!` inside `reload!` during hot reload.

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ defcomp div <> list-> memo-comp-by >>

let
    comp-row $ fn (label)
      respo.core/div ({} (:class-name |row)) (respo.core/<> label)
  respo.core/div ({}) (comp-row |hello)
```

Keyed list with `memo-comp-by`:

```cirru.no-check
list-> ({} (:class-name |task-list))
  -> tasks .to-list $ map
    fn (task)
      let ((task-id (:id task)))
        [] task-id $ memo-comp-by task-id comp-task (>> states task-id) task
```

---

## 2. Styling & CSS Variables

- **Constructable `CSSStyleSheet`**: On modern browsers, `respo.css` adopts a single shared `CSSStyleSheet` via `document.adoptedStyleSheets` instead of creating per-style `<style>` tags (falls back to `<style>` automatically; SSR reads `@*style-list-in-nodejs`).
- **Compile-time static `defstyle` pre-rendering (0.23.0)**: When `defstyle` rules are purely static literals (nested `{}` maps with `Tag`/`String` keys and `String`/`Number`/`Tag` values), the macro pre-renders the CSS string at compile time and emits `respo.css/create-static-style!`, skipping runtime `render-css-block` at module load. Dynamic rules referencing variables or functions continue emitting `create-style!`.
- **CSSOM `--*` custom properties & `!important`**: Both inline `:style` maps and `defstyle` support CSS custom properties (`:--accent "|#3b82f6"`) and `!important` declarations (`:color "|red !important"`), routed via `style.setProperty(name, val, priority)`.
- **Multi-level `defstyle` nesting**: Selectors must be string leaves (`|&`, `|&:hover`, `"|& .child"`, `"|& > span:focus-visible"`); `'contained` wraps `@media` / `@container` rules.

```cirru.no-run
; ns app.styles $ :require
  respo.css :refer $ defstyle

let
    style-card $ respo.css/defstyle style-card $ {}
      |& $ {}
        :--card-bg "|#ffffff"
        :background-color "|var(--card-bg)"
        :padding "|12px 16px"
      |&:hover $ {}
        :--card-bg "|#f8fafc"
      "|& .title" $ {}
        :font-weight 600
      |& $ {} ('contained "|@media (max-width: 600px)")
        :padding "|8px 10px"
  respo.core/div ({} (:class-name style-card)) (respo.core/<> |Card)
```

---

## 3. DOM Props, ARIA & Forms

- **`DomProps` fast path & compile-time `{}` literal lowering (0.23.0)**: Passing a `respo.schema/DomProps` struct constructs `Element` directly without `try-struct->map` or `try-decode-map-as`. Passing a syntactic `{}` literal with static `Tag` keys to `create-element` / `div` / `span` lowers at macro time to `respo.core/make-static-element` and automatically annotates inline `(fn (e d!) ...)` `:on-*` callbacks with `respo.schema/EventHandler` (`*dispatch-op` checking without needing `event-fn`).
- **`aria-*` / `data-*` & HTML attributes**: `aria-*` and `data-*` (including camelCase keys converted to kebab-case) plus `role`, `html-for` (`for`), `list`, `form`, `popover-target`, `tab-index` route through `setAttribute` / `removeAttribute`.
- **Boolean property removal**: Removing `:disabled`, `:read-only`, `:required`, `:hidden`, `:checked` resets the DOM property to `false` (not `null`).
- **`<select :value>`**: Respo mounts `<option>` children before applying `:value`, so the initial selected option matches reliably.
- **Controlled `<input>` / `<textarea>` cursor preservation**: Updating `:value` on the focused input preserves `selectionStart` and `selectionEnd`.

```cirru.no-run
respo.core/div
  {}
    :role |region
    :aria-label "|Search panel"
    :data-testid |search-box
  respo.core/input
    {}
      :value |hello
      :read-only false
```

---

## 4. Events & IME

- **Modern `addEventListener` default & root event delegation (`ListenerMode :delegated`, 0.23.0)**: Respo defaults to `ListenerMode :add-event-listener` without global `stopPropagation()`. Opt into root-level event delegation before first render via `(configure-events! (EventConfig :stop-propagation? false :listener-mode (ListenerMode :delegated)))`: standard bubbling events (`click`, `input`, `change`, `keydown`, `keyup`, `pointerdown`, `pointerup`, `mousedown`, `mouseup`, `submit`, `focusin`, `focusout`, `dblclick`, `contextmenu`) attach a single listener on the mount root, while non-bubbling/passive events (`scroll`, `focus`, `blur`, `mouseenter`, `mouseleave`, `wheel`, `touchstart`, `touchmove`) remain direct listeners.
- **Exit-animation presence & async actions (0.23.0)**: Use `respo.hooks/use-presence` (or `respo.hooks/comp-presence`) for smooth CSS exit transitions (`:mounted?`, `:phase` `:entering`/`:open`/`:exiting`/`:closed`, `:data-state` `"open"`/`"closed"`, `.ui` sentinel timer cleanup), and `respo.resource/ActionState` + `action-idle` / `action-reducer` / `run-action!` / `use-action-state` for stale-request-guarded async form/mutation actions backed by `promise-settled!`.
- **IME composition**: `respo.schema/RespoEvent` exposes `:is-composing?` on keyboard events — guard Enter submission with `(not (:is-composing? e))` so CJK IME confirmation never submits prematurely.
- **Typed helpers**: Use `event-value`, `event-checked?`, `keyboard-info` (`:key :code :ctrl? :meta? :alt? :shift?`), and `dispatch-fn` / `event-fn` for typed callbacks.
- **Component listeners**: Include a `RespoListener` before the element in a `defcomp` body and trigger it with `respo.controller.client/send-to-component!`.

```cirru.no-check
input
  {}
    :value text
    :on-input $ fn (e d!)
      d! $ :: :set-text (event-value e)
    :on-keydown $ fn (e d!)
      when (and (= |Enter (:key (keyboard-info e))) (not (:is-composing? e)))
        d! $ :: :submit
```

---

## 5. State, Hooks & Typed Dispatch

- **Typed dispatch (`:dispatch-op`)**: Bind the entry's `Op` enum in config — never call `bind-type` in `main!`:
  ```bash
  calcit config set-type-slot :dispatch-op app.schema/Op
  calcit config type-slots
  ```
  Always dispatch one `Op` value (e.g. `d! $ :: :states cursor next-state`).
- **Polymorphic Hooks (`respo.hooks`)**:
  - Bind once at root with `bind-states-value-op` or `bind-states-op`; children inherit automatically across `>>`.
  - Use `use-state`, `use-toggle`, `use-disclosure`, `use-text-state`, `use-num-state`, `use-ref`, `use-scroll`, `use-window-scroll`, `use-clipboard`.
  - Use zero-boilerplate event combinators: `on-toggle-click`, `on-turn-on-click`, `on-turn-off-click`, `on-set-click`, `on-reset-click`, `on-input-slot`.
  - Test hooks headlessly in native `calcit test` with `make-hook-sandbox`.

```cirru
ns app.hooks-demo $ :require
  respo.core :refer $ >>
  respo.schema :refer $ DomProps
  respo.hooks :refer $ make-hook-sandbox use-toggle use-scroll scroll-options

let
    sandbox $ make-hook-sandbox
    d! $ .dispatcher sandbox
    flag $ use-toggle (>> (.states sandbox) :flag) false
    scroll $ use-scroll (>> (.states sandbox) :feed) (scroll-options)
    props $ -> (DomProps :class-name $ Some |feed) (.attach-behavior scroll)
  .toggle! flag d!
  assert= true $ .on? (use-toggle (>> (.states sandbox) :flag) false)
  assert= true $ .some? (:on-scroll props)
```

---

## 6. Context, Portals, Boundaries & Transitions

### Scoped Context (`create-context` / `with-context` / `use-context`)

Synchronously provides a strongly-typed `RespoContext<T>` down a subtree and restores the previous value even if rendering throws:

```cirru
ns app.ctx-demo $ :require
  respo.core :refer $ create-context with-context use-context

let
    theme-ctx $ create-context |theme |light
    observed $ with-context theme-ctx |dark
      fn () (use-context theme-ctx)
  assert= |dark observed
  assert= |light (use-context theme-ctx)
```

### Portals (`create-portal` / `comp-portal`)

Mount a subtree into an external DOM container (e.g. `#modal-root` or `body`) while forwarding `*dispatch-fn` events and cleaning up automatically on unmount:

```cirru.no-check
comp-portal |#modal-root
  div ({} (:class-name |modal))
    button ({} (:on-click (fn (_e d!) (d! (:: :close-modal))))) (<> |Close)
```

### Error Boundary (`comp-error-boundary` & `ErrorBoundaryInfo`)

Catches synchronous render errors, logs `[Respo ErrorBoundary <name>]` via `console.error`, and renders a fallback receiving `respo.schema/ErrorBoundaryInfo` (`:boundary`, `:message`):

```cirru.no-check
comp-error-boundary |billing-card
  fn () (comp-billing-details store)
  fn (info)
    div ({} (:class-name |error-box))
      <> $ str "|Failed in " (:boundary info) "|: " (:message info)
```

### Resource Boundary (`comp-resource-boundary`) & View Transitions (`start-view-transition!`)

Declaratively branch over `ResourceState<T, E>` (`idle`, `loading`, `failed`, `ready`):

```cirru
ns app.resource-demo $ :require
  respo.core :refer $ div <>
  respo.resource :refer $ resource-idle comp-resource-boundary

let
    state $ resource-idle
    node $ comp-resource-boundary state
      fn () (div ({}) (<> |Idle))
      fn () (div ({}) (<> |Loading...))
      fn (err) (div ({}) (<> (str "|Err: " err)))
      fn (val) (div ({}) (<> (str val)))
  assert= :div (:name node)
```

Wrap state updates or rerenders in `respo.dom/start-view-transition!` to use `document.startViewTransition` when supported (falling back synchronously otherwise):

```cirru.no-check
respo.dom/start-view-transition!
  fn () (d! (:: :switch-tab :settings))
```

---

## 7. Debugging & DevTools

Full guide: [docs/guide/debugging.md](./guide/debugging.md).

- **`respo.schema/dev?` auto-detection**: Automatically `true` on `localhost` / `127.0.0.1` / `::1` / `*.localhost` or `?mode=dev`.
- **Browser DevTools hook (`window.__RESPO_DEBUG__`)**: Installed automatically once on mount when `dev?` is `true` on `:js`:
  - `window.__RESPO_DEBUG__.tree()` — prints & returns `format-vdom-tree` of `@*global-element`.
  - `window.__RESPO_DEBUG__.stats()` — returns `{ renderCount, lastPatchCount, lastDurationMs, traceEnabled }`.
  - `window.__RESPO_DEBUG__.trace(true)` — enables live `[Respo Trace]` render/patch timing and `[Respo Event]` dispatch logs without rebuilding.
- **Calcit APIs**: `respo.core/format-vdom-tree`, `respo.core/get-render-stats` (`RenderStats`), `respo.core/set-debug-trace!`, `respo.core/*debug-trace?`, `respo.core/install-devtools-hook!`.

```cirru
ns app.debug-check $ :require
  respo.core :refer $ div <> format-vdom-tree get-render-stats set-debug-trace!

let
    rendered $ format-vdom-tree (div ({}) (<> |hi)) 0
    stats $ get-render-stats
  assert= true $ .includes? rendered |<div>
  assert= true $ >= (:render-count stats) 0
  set-debug-trace! false
```

---

## 8. CLI Workflow & Hard Rules

1. **NEVER text-edit `calcit.cirru`** — always read `calcit docs agents --contract` first and use `calcit query` / `calcit edit` / `calcit tree`.
2. **Inspect cheaply first**:
   ```bash
   calcit query ns
   calcit query defs respo.core --signatures
   calcit query def 'respo.core/render!' --summary
   calcit query usages 'respo.core/render!'
   calcit tree show 'ns/def' --path '' --depth 2
   ```
3. **Verify after edits**:
   ```bash
   calcit calcit.cirru --check-only
   yarn check-framework-types
   yarn test
   yarn check-docs
   ```
4. **Documentation links**: Always use relative paths (`./guide/...`, `../README.md`). Validate Markdown Cirru blocks with `calcit calcit.cirru docs check-md <file> --dep ./` (mark non-runnable illustrations as `cirru.no-check`).
