---
title: "Polymorphic Hooks & DOM Behaviors (respo.hooks)"
scope: "module"
kind: "guide"
category: "ecosystem"
aliases:
  - "hooks"
  - "respo.hooks"
  - "polymorphic hooks"
  - "DomBehavior"
  - "RespoPlugin"
  - "make-hook-sandbox"
entry_for:
  - "use-state"
  - "use-toggle"
  - "use-disclosure"
  - "use-ref"
  - "use-scroll"
  - "use-window-scroll"
  - "join-classes"
  - "merge-styles"
  - "merge-style-options"
  - "compose-behaviors"
  - "attach-behaviors"
  - "as-behavior"
  - "use-click-outside"
  - "use-escape-key"
  - "use-keydown"
  - "key-shortcut"
  - "use-media-query"
  - "use-debounced-value"
  - "use-debounced-text"
  - "use-clipboard"
  - "bind-states-op"
  - "bind-states-value-op"
  - "on-toggle-click"
  - "on-input-slot"
  - "make-hook-sandbox"
---

# 多态 Hooks 与 DOM 行为（`respo.hooks`）

`respo.hooks` 在不改变 Respo 不可变 `States` 树与 `>>` 游标模型的前提下，提供显式 cursor 驱动的名义句柄（nominal handle）与多态 Trait 契约，替代手工读写 `(:cursor states)` / `(:data states)` 以及易互相覆盖的 DOM 属性拼接。

**📚 Documentation Index**

- [← Back to README](../../README.md)
- [Beginner Guide](../beginner-guide.md)
- [🤖 Respo-Agent Guide](../Respo-Agent.md)
- [API Reference](../api.md)
- [Component States](./component-states.md) | [Common Primitives](./common-primitives.md) | [Type Slots](./type-slots.md)

---

## 架构概览：显式 Cursor 句柄与核心 Trait

Respo 不使用隐式调用顺序栈。每个 Hook 都以显式 `states`（由 `>>` 划分）为位置标识，返回带具体类型的名义 Struct 句柄，并通过 Trait 暴露统一能力：

| Trait | 核心方法 | 适用场景 |
| --- | --- | --- |
| `RespoPlugin` | `.ui` | 有状态 UI 插件（Modal、Drawer、Alert、Prompt、Toast 等），统一产出 `Component` |
| `DomBehavior` | `.attach` | 无头 DOM 行为（滚动监听、焦点控制、快捷键等），无损增强 `DomProps` |
| `Scrollable` | `.scrolled?` `.near-bottom?` `.raw-top` `.scroll-to-top!` | 滚动状态阈值、60fps 瞬时位置与命令式回顶 |
| `OverlayOps` | `.open?` `.open!` `.close!` `.toggle!` | 弹层、抽屉、折叠面板、Disclosure 等开关契约 |
| `StateSlotOps` | `.get` `.cursor` `.set!` `.update!` `.reset!` | 泛型局部状态槽 `StateSlot<V>` |
| `ToggleOps` | `.on?` `.cursor` `.set!` `.toggle!` `.turn-on!` `.turn-off!` | 布尔开关句柄 `ToggleHook` |
| `EphemeralRefOps` | `.get-ref` `.set-ref!` `.update-ref!` `.clear-ref!` | 不进入序列化 `States` 的瞬时可变引用 `EphemeralRef<V>` |
| `DomPropsChainOps` | `.chain-ref` `.chain-on` `.attach-behavior` | 实现在 `respo.schema/DomProps` 上的非覆盖链式组合 |
| `KeyShortcutOps` | `.with-meta` `.with-ctrl` `.with-shift` `.with-alt` `.with-ignore-inputs` | 声明式键盘快捷键 `KeyShortcut` 构造器 |
| `MediaQueryOps` | `.matches?` `.query` | 响应式媒体查询句柄 `MediaQueryHook` |
| `DebouncedValueOps` | `.debounced` `.pending?` `.flush!` `.cancel!` | 游标隔离防抖值句柄 `DebouncedValueHook<V>` |
| `ClipboardOps` | `.copied?` `.copy!` `.reset!` | 剪贴板写入与自动复位句柄 `ClipboardHook` |

组件与生态库面向 Trait 编程，例如任何实现 `OverlayOps` 的插件都可由同一个触发按钮驱动，任何实现 `Scrollable` 的滚动源都可直接接入吸顶栏或回顶按钮。

---

## 根部 `state-op` 绑定（告别 `use-*-with`）

不同应用对 `:states` 更新动作的 `Op` 封装各不相同（如直接 `Op :states cursor value`，或经过 Reel 包装的 `ReelOp`）。`respo.hooks` 通过在根部一次性绑定状态动作构造器，消除层层透传 `use-*-with` 的样板代码。

派发解析按以下优先级执行：

1. **作用域绑定**：`respo.hooks/bind-states-op` 或 `respo.hooks/bind-states-value-op` 挂在根 `states` 上，经由 `>>` 自动向下继承。相同顶层构造器函数在重复渲染时自动复用已有注册槽（O(1) 内存，不随渲染次数增长）。
   - 当应用的 `:states` Op 载荷为 `respo.schema/StateValue` 时，优先使用 `bind-states-value-op`：其回调参数类型已固定为 `(List CoordKey) StateValue`，直接写 `(fn (cursor next-state) (Op :states cursor next-state))` 无需手写 `fn-type`。
2. **应用级默认注册**：`respo.hooks/register-states-op!`（测试清理可用 `clear-states-op!`）。
3. **默认回退**：构造标准 `(:states cursor value)` 动作。

```cirru
ns app.demo $ :require
  respo.core :refer $ >> state-cursor
  respo.hooks :refer $ bind-states-op build-states-op clear-states-op!

do (clear-states-op!)
  let
      root $ bind-states-op ({})
        fn (cursor next-state)
          respo.app.schema/Op :states cursor next-state
      child $ >> (>> root :panel) :filter
      op $ build-states-op child (state-cursor child) |active
    assert= (respo.app.schema/Op :states ([] :panel :filter) |active) op
```

在入口渲染处绑定一次后，整棵组件树内的所有 Hook 均自动构造正确的 `Op`：

```cirru.no-check
; 普通 Respo 应用（在根组件入口绑定一次）
let
    states $ respo.hooks/bind-states-op (:states store)
      fn (cursor next-state)
        app.schema/Op :states cursor next-state
  comp-container states store

; 使用 Reel 时（reel 0.12.0+）
let
    states $ reel.typed/bind-reel-states (:states store)
  comp-container states store
```

---

## 核心 Hooks

### 状态 Hooks：`use-state`、`use-text-state`、`use-num-state`、`use-toggle`、`use-disclosure`

- `use-state (states type-expr default-val)`：返回 `StateSlot<S>`，内部复用 `pick-state`，可无缝恢复来自 `localStorage` / EDN 存档的 Map 数据。派发时 `build-states-op` 会通过 `encode-hook-state` 自动将用户自定义 `defstruct` 编码为纯 `Map`（保留标量、`Option`、`List`、`Set`、`Map` 与内置 `respo.schema/*` 结构体），确保运行期满足闭合联合 `respo.schema/StateValue` 约束，并在下次渲染由 `pick-state` 自动还原为同名义 `defstruct`。
- `use-text-state (states default-str)` / `use-num-state (states default-num)`：标量特化版本，分别返回 `StateSlot String` 与 `StateSlot Number`。
- `use-toggle (states initial-on?)`：返回 `ToggleHook`（实现 `ToggleOps`：`.on?`、`.set!`、`.toggle!`、`.turn-on!`、`.turn-off!`）。
- `use-disclosure (states initial-open?)`：返回 `DisclosureHook`（实现 `OverlayOps`：`.open?`、`.open!`、`.close!`、`.toggle!`）。
- **零样板事件组合子**：`on-toggle-click`、`on-turn-on-click`、`on-turn-off-click`、`on-set-click`、`on-reset-click`、`on-input-slot` 直接返回 `respo.schema/EventHandler`，免去严格模式下的多行 `fn-type` 标注。
- **名义 Store 状态树辅助**：`respo.cursor/empty-states` 与 `respo.cursor/update-states-tree` 直接返回类型化的 `respo.schema/States`，在 `:states respo.schema/States` 的名义 `defstruct AppStore` updater 中无需手写 `try-decode-map-as`。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.hooks :refer $ make-hook-sandbox use-state use-text-state use-num-state use-toggle use-disclosure

let
    sandbox $ make-hook-sandbox
    d! $ .dispatcher sandbox
  let
      title $ use-text-state (>> (.states sandbox) :title) |untitled
      counter $ use-num-state (>> (.states sandbox) :count) 0
      pinned $ use-toggle (>> (.states sandbox) :pinned) false
      drawer $ use-disclosure (>> (.states sandbox) :drawer) false
    .set! title |Hooks d!
    .update! counter
      fn (n)
        fn-type $ Fn Number $ -> Number
        + n 1
      , d!
    .toggle! pinned d!
    .open! drawer d!
  let
      st $ .states sandbox
    assert= |Hooks $ .get (use-text-state (>> st :title) |untitled)
    assert= 1 $ .get (use-num-state (>> st :count) 0)
    assert= true $ .on? (use-toggle (>> st :pinned) false)
    assert= true $ .open? (use-disclosure (>> st :drawer) false)
```

### 瞬时引用：`use-ref` 与 `clear-ephemeral-refs-under!`

`use-ref (states initial-val)` 返回按 cursor 隔离的 `EphemeralRef<T>`，存储在独立的瞬时表中，不触发 VDOM diff，也不污染可序列化的 `States` 树。适合保存 DOM 节点句柄、高频滚动位置、定时器 ID 等非业务持久数据。

同一组件内需要多个引用时，用 `(>> states :my-ref)` 分配子 cursor；组件卸载时调用 `clear-ephemeral-refs-under! cursor` 按前缀批量清理。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.hooks :refer $ use-ref clear-ephemeral-refs-under! clear-all-ephemeral-refs!

do (clear-all-ephemeral-refs!)
  let
      card $ >> ({}) :card
      timer-ref $ use-ref (>> card :timer) 0
      other-ref $ use-ref (>> ({}) :other) 99
    .set-ref! timer-ref 42
    .set-ref! other-ref 100
    assert= 42 $ .get-ref (use-ref (>> card :timer) 0)
    ; EphemeralRef 不写入 States map
    assert= ({} $ :cursor $ [] :card) card
    clear-ephemeral-refs-under! $ [] :card
    assert= 0 $ .get-ref (use-ref (>> card :timer) 0)
    assert= 100 $ .get-ref (use-ref (>> ({}) :other) 99)
    clear-all-ephemeral-refs!
```

---

## 非侵入式 DOM 行为组合与 `use-scroll`

在传统 Props Map 中合并 `:ref` 或 `:on-scroll` 容易覆盖宿主组件已有回调。`respo.schema/DomProps` 实现了 `DomPropsChainOps`：

- `.chain-ref (fn (el) ...)`：在已有 `:ref` 之后串联新的 DOM ref 回调。
- `.chain-on :scroll (fn (e d!) ...)`：在已有事件监听之后串联新的 `EventHandler`。
- `.attach-behavior behavior`：调用实现了 `DomBehavior` 的 `.attach`，无损叠加所有所需 ref 与事件监听。

`use-scroll (states options)` 返回 `ElementScrollHook`，同时实现 `Scrollable` 与 `DomBehavior`：

- 将 60fps 的 `scrollTop` 保存在 `EphemeralRef` 中（`.raw-top` 读取），零冗余重渲染。
- 仅当跨越 `:sticky-threshold` 或 `:bottom-offset` 阈值时才派发 `ScrollFlags` 状态更新（`.scrolled?`、`.near-bottom?`），并触发一次 `:on-reach-bottom`。
- `.scroll-to-top!` 通过内部 DOM ref 命令式回到顶部。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.schema :refer $ DomProps
  respo.hooks :refer $ make-hook-sandbox use-scroll scroll-options sync-scroll-metrics! clear-all-ephemeral-refs!

do (clear-all-ephemeral-refs!)
  let
      sandbox $ make-hook-sandbox
      d! $ .dispatcher sandbox
      opts $ -> (scroll-options) (.with-sticky-threshold 16) (.with-bottom-offset 32)
      scroll $ use-scroll (>> (.states sandbox) :feed) opts
      props $ ->
        DomProps :class-name $ Some |feed-container
        .attach-behavior scroll
    assert= (Some |feed-container) (:class-name props)
    assert= true $ .some? (:ref props)
    assert= true $ .some? (:on-scroll props)
    ; 阈值内滚动不触发状态派发
    sync-scroll-metrics! scroll 8 1000 300 d!
    assert= 8 $ .raw-top scroll
    assert= 0 $ .dispatch-count sandbox
    ; 跨越 sticky-threshold 触发一次派发
    sync-scroll-metrics! scroll 24 1000 300 d!
    assert= 1 $ .dispatch-count sandbox
    assert= true $ .scrolled? (use-scroll (>> (.states sandbox) :feed) opts)
    clear-all-ephemeral-refs!
```

配合 `respo-ui`（0.17.0+）的 `comp-sticky-bar` 与 `comp-back-top`，可将任意 `Scrollable` 直接接入页面：

### 移动端文档/窗口滚动：`use-window-scroll`

移动端 PWA 通常直接在 `window` / 文档流上滚动（便于 iOS Safari 自动收起地址栏），而非内嵌滚动容器。`use-window-scroll (states options)` 返回 `WindowScrollHook`，同时实现 `Scrollable` 与 `RespoPlugin`：

- 在组件树中渲染 `(.ui scroll)`，挂载零布局隐藏哨兵 `<span data-name="window-scroll-sentinel">`，在 `:mount` 绑定 passive `window` `"scroll"` 监听、`:unmount` 自动卸载。
- 高频 `window.scrollY` 保存在 `EphemeralRef Number` 中（`.raw-top` 读取），仅在跨越 `:sticky-threshold` / `:bottom-offset` 时派发 `ScrollFlags` 更新；`.scroll-to-top!` 调用 `respo.dom/window-scroll-to-top!`。

```cirru.no-check
; ns app.comp.page
  :require
    respo.core :refer $ defcomp div >> <>
    respo.hooks :refer $ use-window-scroll scroll-options
    respo-ui.comp :refer $ comp-back-top

defcomp comp-page (states)
  let
      scroll $ use-window-scroll (>> states :scroll) (scroll-options)
    div ({})
      .ui scroll
      div ({}) (<> |Mobile-first document scroll content)
      comp-back-top scroll None
```

内嵌滚动容器的用法（`use-scroll`）：

```cirru.no-check
; ns app.comp.feed
  :require
    respo.core :refer $ defcomp div >> <>
    respo.schema :refer $ DomProps
    respo.hooks :refer $ use-scroll scroll-options
    respo-ui.comp :refer $ comp-sticky-bar comp-back-top

defcomp comp-feed (states items)
  let
      scroll $ use-scroll (>> states :feed)
        -> (scroll-options) (.with-sticky-threshold 12)
    div
      -> (DomProps :class-name $ Some |feed-scroll)
        .chain-on :click $ fn (_e _d!) &unit
        .attach-behavior scroll
      comp-sticky-bar scroll $ div ({}) (<> |Header)
      div ({}) (<> |Feed content)
      comp-back-top scroll
```

---

## 样式与行为组合辅助

`respo.hooks` 提供强类型的样式与 `DomBehavior` 组合工具，避免手工拼接空白类名或互相覆盖样式与事件监听：

- `join-classes (classes)`：去除空白并拼接非空 CSS 类名列表（`List String -> String`）。
- `merge-styles (styles)` / `merge-style-options (styles)`：按从左到右顺序合并 `StyleMap` 列表或 `Option StyleMap` 列表，后者覆盖前者，`None` 自动跳过。
- `as-behavior`、`compose-behaviors`、`attach-behaviors`：将多个异构 `DomBehavior`（如 `ElementScrollHook` 与 `ClickOutsideHook`）包装为 `(Dyn DomBehavior)` 并按顺序无损叠加到 `DomProps`。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.schema :refer $ DomProps StyleKey CssEntryValue
  respo.hooks :refer $ make-hook-sandbox join-classes merge-styles merge-style-options as-behavior compose-behaviors use-scroll scroll-options use-click-outside

let
    sandbox $ make-hook-sandbox
    st $ .states sandbox
    cls $ join-classes $ [] |btn | "|  btn-primary  " |lg
    base $ assert-type ({} (:color |red) (:padding 8)) (Map StyleKey CssEntryValue)
    extra $ assert-type ({} (:color |blue) (:margin 4)) (Map StyleKey CssEntryValue)
    merged $ merge-styles ([] base extra)
    scroll $ use-scroll (>> st :scroll) (scroll-options)
    outside $ use-click-outside (>> st :outside) true $ fn ()
      fn-type $ Fn (-> Unit) (:features :io :state)
      , &unit
    props $ ->
      DomProps :class-name (Some cls) :style (Some merged)
      .attach-behavior $ compose-behaviors ([] (as-behavior scroll) (as-behavior outside))
  assert= "|btn btn-primary lg" cls
  assert= (Some |blue) (get merged :color)
  assert= true $ .some? (:ref props)
  assert= true $ .some? (:on-scroll props)
```

---

## 交互与弹层 Hooks：`use-click-outside`、`use-escape-key`、`use-keydown`

- `use-click-outside (states active? on-outside)`：返回 `ClickOutsideHook`，同时实现 `DomBehavior` 与 `RespoPlugin`。通过 `.attach-behavior` 绑定容器 `ref`，并在组件树渲染 `(.ui hook)` 挂接 `document` 的 `pointerdown` 监听（卸载时自动清理）；当 `active?` 为 `true` 且点击目标在容器外时触发 `on-outside`。
- `use-escape-key (states active? on-escape)`：返回 `EscapeKeyHook`（实现 `RespoPlugin`），在 `active?` 为 `true` 时监听 `window` 的 `Escape` 按键并调用 `on-escape`。
- `use-keydown (states active? shortcut on-trigger)`：返回 `KeydownHook`（实现 `RespoPlugin`），配合 `key-shortcut` 构造名义 `KeyShortcut`（支持 `.with-meta`、`.with-ctrl`、`.with-shift`、`.with-alt`、`.with-ignore-inputs`，默认 `:ignore-inputs? true` 自动跳过输入框、`textarea`、`select` 及 `contentEditable`）。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.hooks :refer $ make-hook-sandbox use-ref use-click-outside dispatch-click-outside! use-escape-key handle-escape-key! use-keydown key-shortcut handle-keydown-shortcut!

let
    sandbox $ make-hook-sandbox
    st $ .states sandbox
    hits $ use-ref (>> st :hits) 0
    bump! $ fn ()
      fn-type $ Fn (-> Unit) (:features :io :state)
      .update-ref! hits inc
      , &unit
    outside $ use-click-outside (>> st :popover) true bump!
    esc $ use-escape-key (>> st :esc) true bump!
    cmd-k $ -> (key-shortcut |k) (.with-meta true)
    shortcut $ use-keydown (>> st :cmd-k) true cmd-k bump!
  assert= false $ dispatch-click-outside! outside true
  assert= true $ dispatch-click-outside! outside false
  assert= true $ handle-escape-key! esc |Escape
  assert= false $ handle-keydown-shortcut! shortcut |k true false false false true
  assert= true $ handle-keydown-shortcut! shortcut |k true false false false false
  assert= 3 $ .get-ref hits
  .clear-ref! hits
```

---

## 响应式、防抖与剪贴板 Hooks

- `use-media-query (states query)`：返回 `MediaQueryHook`（实现 `MediaQueryOps` 与 `RespoPlugin`），通过 `StateSlot Bool` 追踪 `window.matchMedia(query).matches`，在 Native / SSR 环境下安全回退为 `false`；渲染 `(.ui hook)` 订阅 `change` 事件并在卸载时自动解绑。
- `use-debounced-value (states type-expr value delay-ms)` 与 `use-debounced-text (states value delay-ms)`：返回 `DebouncedValueHook<V>`（实现 `DebouncedValueOps` 与 `RespoPlugin`），结合游标隔离的 `EphemeralRef` 定时器与 `StateSlot<V>` 实现防抖，暴露 `.debounced`、`.pending?`、`.flush!`、`.cancel!`，并在 `(.ui hook)` 卸载时自动清理定时器。
- `use-clipboard (states timeout-ms)`：返回 `ClipboardHook`（实现 `ClipboardOps` 与 `RespoPlugin`），`.copy!` 调用 `navigator.clipboard.writeText` 并将 `.copied?` 置为 `true`，在 `timeout-ms`（传 `None` 时默认 `1500` ms）后自动复位为 `false`。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.hooks :refer $ make-hook-sandbox use-media-query sync-media-query! use-debounced-text use-clipboard

let
    sandbox $ make-hook-sandbox
    d! $ .dispatcher sandbox
    mq $ use-media-query (>> (.states sandbox) :narrow) "|(max-width: 768px)"
    debounced $ use-debounced-text (>> (.states sandbox) :query) |hello 300
    cp $ use-clipboard (>> (.states sandbox) :copy) None
  assert= false $ .matches? mq
  sync-media-query! mq true d!
  assert= true $ .matches? (use-media-query (>> (.states sandbox) :narrow) "|(max-width: 768px)")
  assert= |hello $ .debounced debounced
  .copy! cp |copied-text d!
  assert= true $ .copied? (use-clipboard (>> (.states sandbox) :copy) None)
  .reset! (use-clipboard (>> (.states sandbox) :copy) None) d!
  assert= false $ .copied? (use-clipboard (>> (.states sandbox) :copy) None)
```

---

## 声明式 WebMCP HTML 属性（`DomProps`）

`respo.schema/DomProps` 原生支持 WebMCP 声明式属性与通用扩展属性表：

- `:toolname`（`Option String`）、`:tooldescription`（`Option String`）、`:toolautosubmit`（`Option Bool`）：用于 `<form>` 声明可被浏览器 Agent 发现的工具。
- `:toolparamdescription`（`Option String`）：用于 `<input>` / `<select>` / `<textarea>` 描述工具参数语义。
- `:attrs`（`Option (Map Tag AttrValue)`）：扩展自定义 HTML 属性，自动展开到元素的属性列表，不会泄漏字面量 `attrs` 属性。

在浏览器 DOM 创建与 Patch 阶段，WebMCP 属性通过 `setAttribute` / `removeAttribute` 直接写入 HTML 属性（`toolautosubmit` 为布尔属性，`false` 时自动移除）；SSR 同样遵循布尔属性规范。

```cirru
ns app.demo $ :require
  respo.core :refer $ create-element input
  respo.schema :refer $ DomProps
  respo.render.html :refer $ element->string

let
    form-html $ element->string $ create-element :form
      DomProps :toolname (Some |search) :tooldescription (Some "|Search items") :toolautosubmit (Some true)
    input-html $ element->string $ input
      DomProps :name (Some |q) :toolparamdescription (Some "|Search query")
  assert= true $ includes? form-html "|toolname=\"search\""
  assert= true $ includes? form-html "|toolautosubmit=\"true\""
  assert= true $ includes? input-html "|toolparamdescription=\"Search query\""
```

---

## 纯 Native 无头单元测试（`make-hook-sandbox`）

`make-hook-sandbox`（以及用于测试存档恢复的 `make-hook-sandbox-with`）在内存中维护 `States` 与派发计数，可在毫秒级纯 Native `calcit test` 中测试任意内置或自定义 Hook，无需浏览器 DOM。

`HookSandbox` 实现 `HookSandboxOps`：

- `.states`：读取当前内存 `States` 树（已自动绑定沙箱专用 `state-op`）。
- `.dispatcher`：返回沙箱 `d!`，直接更新内存 `States` 并递增派发计数。
- `.dispatch-count`：断言精确派发次数（例如验证高频滚动未触发多余重渲染）。
- `.reset-sandbox!`：重置沙箱状态与计数。

> **跨后端测试标签提示**：如果所在仓库除了 Native `calcit test` 外，还会通过 JS Typed-IR 重放 `:tests`，请在依赖 `make-hook-sandbox`（仅用于无头 Native 测试）的测试用例上标注 `:sandbox` 或 `native-only` tag，避免在无沙箱或纯浏览器回归路径下误选。

```cirru
ns app.demo $ :require
  respo.core :refer $ >>
  respo.hooks :refer $ make-hook-sandbox-with use-state

let
    seeded $ {} $ :editor
      {} $ :data $ {} (:draft |from-storage) (:locked? false) (:message |ok)
    sandbox $ make-hook-sandbox-with seeded
    d! $ .dispatcher sandbox
    default-val $ respo.app.schema/TodoState :draft | :locked? false :message |
    slot $ use-state (>> (.states sandbox) :editor) respo.app.schema/TodoState default-val
  assert= |from-storage $ :draft (.get slot)
  .reset! slot d!
  assert= 1 $ .dispatch-count sandbox
  assert= default-val $ .get (use-state (>> (.states sandbox) :editor) respo.app.schema/TodoState default-val)
```

---

## 生态适配矩阵

以下生态模块已对齐 `respo.hooks` 的多态 Trait、根部 `state-op` 绑定与名义 `*Options` 构造约定：

| 模块 | 版本 | 适配能力 |
| --- | --- | --- |
| `respo-ui` | `0.17.0` | `comp-sticky-bar`、`comp-back-top` 直接消费 `Scrollable` Trait |
| `alerts` (`respo-alerts`) | `0.15.0` | Alert / Confirm / Prompt / Modal / Drawer 插件实现 `RespoPlugin`（`.ui`）与 `OverlayOps`（`.open!` 等），支持 `.ask!` 与名义 `*Options` Struct |
| `form` (`form.calcit`) | `0.1.0` | 基于 `respo.hooks` 的表单状态与字段验证句柄，统一使用名义 Options |
| `respo-message` | `0.5.0` | 消息提示插件实现 `RespoPlugin`（`.ui`）并使用名义 Options |
| `respo-value` | `0.8.0` | 不可变数据检视器改用 `use-state` / 根部 `state-op` 与名义 Options |
| `respo-markdown` | `0.9.30` | Markdown 渲染与交互组件采用名义 Options 并兼容统一 `respo.hooks` 约定 |
| `reel` | `0.12.0` | 提供 `reel.typed/bind-reel-states`，在根部一次绑定 Reel 状态派发 |
| `respo-router` | `0.12.42` | 路由组件与状态树对齐 `respo.hooks` / 统一 `States` 约定 |

---

## 限制

- `use-ref` 的数据存放在进程内瞬时表中，不会随 `States` 序列化，也不参与热替换持久化；卸载动态子树时需显式调用 `clear-ephemeral-refs-under!`。
- `DomPropsChainOps` 仅作用于名义 `respo.schema/DomProps`，不适用于裸 `{}` Map Props。
- `make-hook-sandbox` 验证的是状态流转、阈值派发与 Hook 逻辑，不替代真实浏览器 DOM 渲染与事件冒泡验证。
