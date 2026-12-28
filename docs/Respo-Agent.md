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

**🤖 This guide is specifically designed for LLM agents to develop, debug, and maintain Respo applications.**

📚 **Related Documentation**:

- [← Back to README](../README.md)
- [Beginner Guide](./beginner-guide.md)
- [Polymorphic Hooks Guide](./guide/hooks.md)
- [CLI Tools Reference](../Agents.md)
- [API Reference](./api.md)

---

## Project Structure

The Respo project is a virtual DOM library written in Calcit-js, containing:

- **Source Snapshot**: `calcit.cirru`, edited through `calcit edit` / `calcit tree`
- **Generated JavaScript**: `js-out/`, produced by `calcit js`; do not commit it
- **Namespaces**: inspect the current project with `calcit query ns`
- **Version**: read the module metadata with `caps version get`
- **Testing**: `calcit test` definition-attached tests and a JS-target smoke suite; no external test module

### Core Namespace Organization

**User-facing APIs** (what you typically use):

- `respo.core` - Core APIs: defcomp, div, render-with!, memo-comp-by, clear-cache!, etc.
- `respo.hooks` - Polymorphic Hooks & DOM Behaviors: `use-state`, `use-toggle`, `use-disclosure`, `use-ref`, `use-scroll`, `use-window-scroll`, `bind-states-op`, `bind-states-value-op`, `on-toggle-click`, `on-input-slot`, `make-hook-sandbox`, and traits (`RespoPlugin`, `DomBehavior`, `Scrollable`, `OverlayOps`)
- `respo.resource` - Immutable async resource actions and reducer
- `respo.comp.space` - Utility component comp-space (=<)
- `respo.comp.inspect` - Debugging component comp-inspect
- `respo.render.html` - HTML generation: make-string, make-html

**Application layer** (in example app):

- `respo.app.core` - Main application logic (\*store, dispatch!, render-app!)
- `respo.app.schema` - Data structures and schemas
- `respo.app.updater` - State management and updates
- `respo.app.comp.*` - Application components (container, task, todolist, wrap, zero)
- `respo.app.style.widget` - Application styles

**Rendering and internal** (low-level):

- `respo.render.diff` - Find differences between virtual DOM trees
- `respo.render.dom` - DOM element creation and manipulation
- `respo.render.effect` - Component lifecycle effects
- `respo.render.patch` - Apply DOM patches
- `respo.controller.client` - Client-side state management (activate-instance!, patch-instance!, send-to-component!)
- `respo.controller.resolve` - Event handling and resolution (build-deliver-event)

**Utilities**:

- `respo.util.dom` - DOM utilities
- `respo.util.format` - Element formatting (purify-element, mute-element)
- `respo.util.list` - List utilities (map-with-idx)
- `respo.util.detect` - Type detection (component?, element?, effect?)
- `respo.css` - CSS utilities
- `respo.cursor` - Cursor management for nested states

---

## Essential Calcit CLI Commands for Development

CLI 套件完整参考见 `calcit docs agents --full`。以下只列出 Respo 开发中高频使用的命令。

### 探索与定位

```bash
calcit query ns                            # 列出命名空间
calcit query ns respo.core                 # 阅读命名空间详情
calcit query defs respo.core               # 列出定义
calcit query peek 'respo.core/render!'     # 轻量签名预览
calcit query def 'respo.core/render!'      # 完整定义
calcit query find render!                  # 全局搜索
calcit query usages 'respo.core/render!'   # 查找引用
```

### 结构化编辑

```bash
# 看结构
calcit tree show 'respo.app.updater/updater' --path  --depth 1
calcit tree show 'respo.app.updater/updater' --path @2 --depth 1

# 改内容（--code 自动识别 JSON vs Cirru）
calcit tree replace 'respo.app.updater/updater' --path @2.1.0 --code '["fn", ["x"], "x"]'

# 定义操作
calcit edit def 'respo.demo/greet' --code '["defn", "greet", ["name"], ["println", "|Hello", "name"]]'
calcit edit imports respo.demo --code '[["respo.core", ":refer", ["div", "span"]]]'
calcit edit rm-def 'respo.demo/old-fn'
```

### 项目配置

```bash
calcit config show
calcit config version "0.16.22"
calcit config init-fn "respo.main/main!"
```

### 架构探索

```bash
# 调用图分析
calcit analyze call-graph --root 'respo.app.core/render-app!' --ns-prefix respo.app. --max-depth 3

# 模式搜索
calcit query search-expr '>> states'
calcit query search-expr ':: :states'
calcit query search-expr 'fn (e d!)'
```

---

## Development Workflow for LLM Agents

CLI 命令的详细用法见 `calcit docs agents --full`。以下是 Respo 开发常用的工作流模板：

```bash
# 1. 探索
calcit query ns 'respo.app.updater'
calcit query usages 'respo.core/render!'

# 2. 定位 → 修改 → 验证
calcit tree show 'respo.app.updater/updater' --path  --depth 1
calcit tree replace 'namespace/function-name' --path @2.1.0 --code '["new", "code"]'
calcit tree show 'namespace/function-name' --path @2.1

# 3. 编译与运行
calcit --check-only
calcit js --check-only
calcit
calcit --watch

# 4. 排错
calcit query error
calcit query find problem-symbol
calcit query def 'namespace/definition'
```

---

## Common Patterns and Best Practices

### 1. Component Definition Pattern

**Cirru (Read):**

```cirru.no-run
; ns app.demo
  :require
    respo.core :refer $ defcomp div <>

let
    comp-name $ fn (param1 param2)
      respo.core/div
        {} $ :class-name "|component-name"
        respo.core/<> "|Content"
```

**JSON AST (Write - for `calcit edit`):**

```json
[
  "defcomp",
  "comp-name",
  ["param1", "param2", "&", "options"],
  [
    "div",
    ["{}", [":class-name", "|component-name"], [":style", "comp-style"]],
    ["<>", "|Content"]
  ]
]
```

### 2. State Management Pattern

```cirru.no-check
; Define store atom at app.core level
defref *store $ {}
  :states $ {}
  :data $ {}

; Create dispatcher
defn dispatch! (op)
  reset! *store (updater @*store op)

; Updater function pattern
defn updater (store op)
  match op
    (:action-name value) $
      assoc store :data (process-action (:data store) value)
    (:nested-action id op2) $
      update-in store [:data :nested id] (process-nested op2)
    _ store
```

### 3. Rendering Pattern

```cirru.no-check
; Initial render
defn render-app! ()
  render-with! mount-point
    fn () $ comp-container @*store
    , dispatch!

; Watch for store changes
add-watch! *store :changes $ fn (next previous)
  render-app!

; Hot reload with cache clearing
defn reload! ()
  remove-watch! *store :changes
  add-watch! *store :changes $ fn (next previous)
    render-app!
  clear-cache!
  render-app!
```

### 4. DOM Element Creation

```cirru.no-check
; Using predefined elements (defn wrappers for create-element)
div $ {} (<> "text")
button $ {} (<> "Click me")
input $ {:value "|default"}
span $ {:class-name "|style-name"} (<> "content")

; Dynamic elements with create-element
create-element :custom-tag $ {:prop-name "|value"}
  <> "|child"

; List rendering with list->
list-> $ {}
  :style $ {} (:display "|flex")
  , $ {}
    :a $ comp-item item-1
    :b $ comp-item item-2
    :c $ comp-item item-3
```

For keyed lists, call `memo-comp-by` while the tree builder passed to
`render-with!` is running. It reuses the exact `Component` value when the component
function, key, and all arguments are unchanged; this lets diffing stop immediately
at that subtree. Keys not visited in the latest frame are pruned automatically.

```cirru.no-check
list->
  {} (:class-name |task-list)
  -> tasks .to-list .reverse $ map
    fn (task)
      let
          task-id $ :id task
        [] task-id $ memo-comp-by task-id comp-task (>> states task-id) task
```

Use stable domain IDs as keys. A `nil` key deliberately bypasses memoization. Call
`clear-cache!` during hot reload to clear Respo's managed component caches.

Applications do not need `memof` for component memoization. For the complete
`render-with!` setup, cache semantics, and migration rules for `memof1-call-by`,
`memof1-call`, and `memof1-as`, see
[Render list: memoization and memof migration](guide/render-list.md#memoizing-components).

For conditional rendering, keyed pair construction, derived-value memoization,
lifecycle helpers, DOM refs, immutable resources, error boundaries, and render
batching, follow [Common primitives](guide/common-primitives.md). These APIs keep
application state in immutable store data and reserve effects for explicit external
boundaries.

### 5. Styling Pattern

**A. Dynamic Inline Styles (Style Maps)**

```cirru.no-run
; ns app.demo

let
    style-container $ {}
      :display "|flex"
      :padding "|10px"
      :background-color "|#f0f0f0"
    style-for-state $ fn (state)
      fn-type $ Fn Tag (-> (Map Tag String))
      if (= state :active)
        assoc style-container :background-color "|#3388ff"
        , style-container
  style-for-state :active
```

```cirru.no-check
; Merge styles
let
  base $ {} (:color "|black")
  extended $ merge base $ {} (:font-size 14)
  extended
```

**B. Static CSS Styles with `defstyle` (Recommended for Performance)**

`defstyle` is a macro that generates CSS classes and injects them into `<style>` tags. Use it for static styles that don't need runtime computation.

```cirru.no-run
; ns my.namespace
  :require
    respo.css :refer $ defstyle

let
    style-button $ respo.css/defstyle style-button $ {}
      |& $ {} (:padding "|8px 16px") (:border-radius "|4px")
        :background-color $ respo.util.format/hsl 200 80 50
        :color "|white"
    style-link $ respo.css/defstyle style-link $ {}
      |& $ {} (:color "|blue") (:text-decoration :none)
      |&:hover $ {} (:text-decoration :underline)
    style-text $ respo.css/defstyle style-text $ {}
      |& $ {} (:font-size "|14px") (:line-height "|1.6")
      |&::before $ {} (:content "|\"→ \"")
    style-responsive $ respo.css/defstyle style-responsive $ {}
      |& $ {} (:font-family "|Avenir,Verdana")
      |& $ {} ('contained "|@media only screen and (max-width: 600px)")
        :background-color $ respo.util.format/hsl 0 0 90
  respo.core/div
    {} $ :class-name style-button
    respo.core/<> "|Click Me"
```

**Key Points:**

- `|&` refers to the current element (required)
- Use string prefix `|` for CSS selectors like `|&:hover`, `|&::before`
- `'contained` for media queries and container queries
- `defstyle` generates unique class names automatically
- Styles are injected into `<head>` before render
- For SSR: read from `@*style-list-in-nodejs` to extract CSS

**Testing Style to String Conversion:**

```bash
# Basic example (thread-first pipeline avoids bash escaping issues)
calcit eval 'thread-first ({} (:display "|flex") (:color "|red") (:padding "|10px")) .to-list respo.render.dom/style->string println' --dep respo.calcit/
# Output: padding:10px;color:red;display:flex;
```

**Notes:**

- `--dep respo.calcit/` loads the module from `~/.config/calcit/modules/`
- `thread-first` (or `->`) chains operations: create map → convert to list → style->string → print
- Direct `ns/def` format to reference functions from loaded modules

**Inline Style Object Format:**

```cirru.no-check
# Map format (key-value pairs)
my-styles $ {}
  :display "|flex"
  :color "|red"
  :padding "|10px"
  :font-size "|14px"
```

### 6. Event Handling

**DOM Event Handlers:**

```cirru.no-check
; Simple click handler
div
  {}
    :on-click $ fn (e dispatch!)
      dispatch! $ :: :button-clicked

; Input with value tracking
input
  {}
    :value "|current-value"
    :on-input $ fn (e dispatch!)
      ; event-value reads :value as a String, raises on other shapes
      dispatch! $ :: :input-changed $ event-value e

; Keyboard events
div
  {}
    :on-keydown $ fn (e dispatch!)
      ; keyboard-info returns respo.schema/KeyboardInfo: :key :code :ctrl? :meta? :alt? :shift?
      when (= |Enter $ :key $ keyboard-info e)
        dispatch! $ :: :submit-form
```

**Component-Level Event Listeners:**

Components can define custom listeners that respond to events sent via `send-to-component!`. This is useful for global shortcuts, external triggers, or testing.

```cirru.no-check
; Define a listener function that returns a RespoListener record
defn on-keydown (cursor state)
  %{} respo.schema/RespoListener (:name :on-keydown)
    :handler $ fn (event dispatch!)
      match event $
        :keydown info
        when
          and
            = |m $ :key info
            :ctrl info
          ; Handle Ctrl+M shortcut
          dispatch! $ :: :states cursor
            assoc state :message "|Shortcut triggered!"

; Use listener in component by including it in the component body
defcomp comp-with-listener (states data)
  let
      cursor $ state-cursor states
      state $ pick-state states app.schema/FormState $ app.schema/FormState :message |
    [] (on-keydown cursor state)  ; Add listener to component
      div $ {}
        <> $ :message state
```

**Triggering Component Listeners:**

Use `send-to-component!` (from `respo.controller.client`) to programmatically send events to the component tree:

```cirru.no-check
; Send keyboard event to all listening components
send-to-component! $ :: :keydown
  {} $ :key "|m"
    :ctrl true

; Trigger from timer or external source
js/window.setTimeout
  fn ()
    send-to-component! $ :: :custom-event
      {} $ :data |some-value
  , 1000

; Useful for:
; - Global keyboard shortcuts (Ctrl+S, Escape, etc.)
; - WebSocket message handlers
; - Timer-based triggers
; - Testing component event handlers
```

### 7. Type Slot — Typed Dispatch with Enum Validation

**Type slots** let the application choose the concrete `Op` enum accepted by Respo's `dispatch!` callbacks without passing a generic through every component API. The canonical, reusable guide is [Typed dispatch with type slots](./guide/type-slots.md); when Respo is installed, reopen it with:

```bash
calcit docs search 'typed dispatch' --module respo.calcit
calcit docs read type-slots.md --full --module respo.calcit
```

Bind the slot in the configuration for every entry that builds Respo components:

```bash
calcit config set-type-slot :dispatch-op app.schema/Op
calcit config set-type-slot --entry test :dispatch-op app.test-schema/TestOp
calcit config type-slots
```

The path must be a full `namespace/definition`. Named entries are independent and do not inherit the default binding. No `bind-type` call or `with-type-slot` wrapper belongs in `main!`.

`d!` 只接受一个当前 entry 的 Op 值。用 Op 构造器或者普通元组，局部状态写成
`d! $ :: :states cursor state`，旧的 `d! cursor state` 和 `d! :tag` 已经移除：

```cirru.no-check
button $ {}
  :on-click $ fn (e d!)
    d! $ :: :toggle (:id task)
```

普通 `{}` props 里的内联回调目前不做检查；带 schema 或 `fn-type` 标注的回调会检查。
传给带类型字段（例如组件选项里的 `:on-change`）的内联回调可以写成
`dispatch-fn (value d!) ...`，宏会补上 `fn-type`，`d!` 按 Op 检查。
迁移表和库组件的约定见 [dispatch 类型槽指南](./guide/type-slots.md)。

### 8. Polymorphic Hooks & DOM Behaviors (`respo.hooks`)

新代码和重构统一遵循 `respo.hooks` 的多态句柄与 Trait 约定，完整文档见 [Polymorphic Hooks Guide](./guide/hooks.md)：

1. **根部绑定 `state-op` 一次，不再使用 `use-*-with`**：在应用根组件入口调用 `respo.hooks/bind-states-value-op`（Op 载荷为 `respo.schema/StateValue` 时免写 `fn-type`）或 `respo.hooks/bind-states-op`（或 Reel 项目使用 `reel.typed/bind-reel-states`），子组件通过 `>>` 自动继承；相同顶层构造器自动去重（O(1) 内存），不要再逐层传递 `use-*-with` 变体。
2. **优先使用 typed Hooks 与零样板事件组合子**：用 `respo.hooks/use-state`（自动通过 `encode-hook-state` 将用户 `defstruct` 编码为运行期安全的 `StateValue` Map 并在 `pick-state` 自动还原）、`use-text-state`、`use-num-state`、`use-toggle`、`use-disclosure`、`use-ref` 管理局部状态，配合 `on-toggle-click`、`on-turn-on-click`、`on-turn-off-click`、`on-set-click`、`on-reset-click`、`on-input-slot` 省去事件回调 `fn-type` 样板；名义 Store updater 使用 `respo.cursor/empty-states` 与 `respo.cursor/update-states-tree` 直接返回 `respo.schema/States`。
3. **优先用 `DomBehavior` + `DomProps` 链式组合或 `use-window-scroll`**：容器滚动使用 `use-scroll` 配合 `.attach-behavior` / `.chain-on` / `.chain-ref`；移动端整页 `window` 滚动使用 `use-window-scroll` 并在树中挂载 `(.ui scroll)`，两者都实现 `Scrollable`。
4. **生态插件统一走 Trait 与名义 `*Options`**：在 `respo-alerts`（`alerts 0.15.0+`）、`respo-message`（`0.5.0+`）、`respo-value`（`0.8.0+`）、`respo-markdown`（`0.9.30+`）和 `form.calcit`（`0.1.0+`）中，统一通过 `.ui`（`RespoPlugin`）、`.open!` / `.close!` / `.toggle!`（`OverlayOps`）、`.ask!` 与名义 `*Options` Struct 交互，不拼裸 Map 选项。
5. **用 `make-hook-sandbox` 编写纯 Native 无头 Hook 测试**：在 definition `:tests` 中通过 `respo.hooks/make-hook-sandbox`（或 `make-hook-sandbox-with`）直接测试 Hook 状态流转与派发次数；若仓库同时通过 JS Typed-IR 重放 `:tests`，给沙箱测试打上 `:sandbox` / `native-only` tag。

```cirru
ns app.demo $ :require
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

## Debugging Common Issues

### Issue: Component not re-rendering

**Diagnosis**:

```bash
# Check if render-app! is being called
calcit query find render-app!
calcit query usages 'respo.main/render-app!'

# Verify store watcher is set up
calcit query def 'respo.app.core/dispatch!'
calcit query def 'respo.main/main!'
```

**Solution Pattern**:

```cirru.no-check
; Ensure watch is on *store
add-watch! *store :changes $ fn (next previous)
  render-app!

; Ensure clear-cache! is called on reload
defn reload! ()
  remove-watch! *store :changes
  clear-cache!
  add-watch! *store :changes $ fn (next previous)
    render-app!
  render-app!
```

### Issue: State not updating

**Diagnosis**:

```bash
# Check updater function logic
calcit query def 'respo.app.updater/updater'

# Verify dispatch! is calling updater correctly
calcit query def 'respo.app.core/dispatch!'

# Check the state path in component
calcit query def 'respo.app.comp.container/comp-container'
```

**Solution Pattern**:

```cirru.no-check
; Verify native match patterns against the dispatched action
match op
  (:action-name params) $
    ; Make sure return value is updated store
    assoc store :data new-value
  _ store  ; Default case needed!

; Ensure dispatch! is called with one Op tuple whose variant the entry's Op declares
dispatch! $ :: :action-name actual-value
```

### Issue: Component effects not triggering

**Diagnosis**:

```bash
# Check effect definition
calcit query def 'respo.core/defeffect'  # macro documentation

# Find effect in component
calcit query find my-effect
calcit query usages 'respo.app.comp.task/my-effect'
```

**Solution Pattern**:

```cirru.no-check
; Effects must be first in component body
defcomp comp-with-effect (props)
  []
    effect-name param1 param2  ; First!
    div $ {}                   ; Then render
      <> "|content"

; Effect must match action lifecycle; bind at most (action el at-place?)
; `el` is a typed respo.dom/DomElement (effects receive respo.schema/EffectParams)
defeffect my-effect (initial-value)
  (action element at-place?)
  when (= action :mount)
    do (println "|mounted")
  when (= action :update)
    do (println "|updated")
```

### Issue: Hot reload breaking state

**Diagnosis**:

```bash
# Check reload! function
calcit query def 'respo.main/reload!'

# Verify clear-cache! is called
calcit query usages 'respo.core/clear-cache!'
```

**Solution Pattern**:

```cirru.no-check
; clear-cache! must be called during reload
defn reload! ()
  remove-watch! *store :changes
  clear-cache!  ; Critical!
  add-watch! *store :changes $ fn (next previous)
    render-app!
  render-app!
```

---

## Modification Strategy: Safe Editing Guide

结构化编辑操作的完整参考见 `calcit docs agents --full`。修改前先执行：

```bash
calcit query ns namespace-name
calcit query peek '<namespace/def>'
calcit tree show '<namespace/def>' --path '' --depth 2
calcit tree show '<namespace/def>' --path @2 --depth 2
calcit tree replace '<namespace/def>' --path @2.1.0 --code 'quote |new-value'
calcit tree show '<namespace/def>' --path @2.1  # 确认
calcit --check-only
```

---

## Testing and Validation

详见 `calcit docs agents --full`。常用验证命令：

```bash
calcit --check-only           # 语法检查
calcit js --check-only        # JS 编译检查
calcit                        # 运行
calcit query error            # 查看错误
calcit query def 'respo.test.main/test-fn'
```

---

## Important Notes for LLM Agents

### ⚠️ Critical Rules

1. **NEVER directly edit `calcit.cirru`** — 使用 `calcit edit` 命令操作 AST
2. **ALWAYS use relative paths** for documentation links
3. **运行 `calcit --check-only` 验证语法**
4. **修改后立即验证**：`calcit tree show` + `calcit --check-only`
5. **优先 `calcit query peek`** 看签名，需要时再用 `calcit query def`

### 🎯 Optimization Tips for Token Usage

```bash
calcit query peek 'respo.core/defcomp'              # 5-10 行签名
calcit query def 'respo.app.updater/updater'        # 完整 AST
calcit tree show 'ns/def' --path @2.1 --depth 1            # 浅层
calcit tree show 'ns/def' --path @2.1 --depth 3            # 中层
calcit query find my-function                       # 先搜再深入
calcit query usages 'ns/def'
```

### 📖 Documentation Strategy

When stuck, use these resources in order:

1. This file (Respo-Agent.md) - you are here
2. [README.md](../README.md) - Project overview and index
3. [Beginner Guide](./beginner-guide.md) - Conceptual introduction
4. [API Reference](./api.md) - Specific API documentation
5. [Guide docs](./guide/) - Detailed topics
6. `calcit docs api <keyword>` - Language documentation
7. Project code itself: `calcit query ns <namespace>`

---

## Quick Reference

完整参考见 `calcit docs agents --full`。Respo 常用命令：

```bash
calcit query def 'respo.core/render!'
calcit query usages 'respo.core/render!'
calcit tree show 'ns/def' --path @2.1 --depth 1
calcit edit def 'ns/def' --code '["defn", "func", [], "body"]'
calcit tree replace 'ns/def' --path @2.1.0 --code 'quote |value'
calcit --check-only
```

### File Paths in Documentation

When referring to files from within `docs/`:

- `./` - same directory
- `../` - parent (docs/ to root)
- `../../` - grandparent (for example from `docs/guide/` back to project root)

Example from `docs/guide/server-rendering.md`:

```markdown
- [← Back to README](../../README.md)
- [Beginner Guide](../beginner-guide.md)
- [API Reference](../api.md)
```
