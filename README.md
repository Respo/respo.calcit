## Respo: A virtual DOM library in Calcit-js

在 <a href="https://repo.calcit-lang.org/calcit-viewer/?repo=Respo/respo.calcit" target="_blank" rel="noopener noreferrer">Calcit Viewer</a> 中在线浏览 `calcit.cirru` 源码。

### 0.23.0 / Zero-Erasure Props Fast Path, Static `defstyle`, Root Event Delegation & React 19 Primitives

0.23.0 是面向 `0.22.x` 的 100% 向后兼容次版本升级：

- **`DomProps` 零擦除快路径与编译期 `{}` 字面量 Props 降级**：`respo.core/create-element-list` 与 `normalize-dom-props` 直接按 `DomProps` 字段匹配构造 `Element`（不再走 `try-struct->map` / `try-decode-map-as`）；`create-element` 宏在遇到静态 `Tag` 键的 `{}` 字面量时直接降级为 `respo.core/make-static-element`，并自动为 `:on-*` 内联 `(fn (e d!) ...)` 标注 `respo.schema/EventHandler`（无需手写 `event-fn` 即可获得完整的 `*dispatch-op` 类型检查）。
- **编译期静态 `defstyle` 预渲染 (`respo.css/create-static-style!`)**：`defstyle` 规则为纯静态字面量时在宏展开阶段直接预渲染 CSS 字符串，模块加载时跳过运行期 `render-css-block`；引用变量或函数的动态规则保持走 `create-style!`。
- **挂载容器级事件委托 (`ListenerMode :delegated`)**：通过 `configure-events!` 启用 `ListenerMode :delegated` 后，常见冒泡事件（`click`、`input`、`change`、`keydown`、`keyup`、`pointerdown`/`up`、`mousedown`/`up`、`submit`、`focusin`/`out`、`dblclick`、`contextmenu`）仅在挂载容器上注册单个根监听器，非冒泡与 passive 事件（`scroll`、`focus`、`blur`、`mouseenter`/`leave`、`wheel`、`touchstart`/`move`）继续使用直接 `addEventListener`。默认保持 `:add-event-listener`。
- **退场动画 Presence 与异步 Action 原语**：
  - `respo.hooks/use-presence` 与 `respo.hooks/comp-presence`：提供 `:mounted?`、`:phase`（`:entering`/`:open`/`:exiting`/`:closed`）、`:data-state`（`"open"`/`"closed"`）与 `.ui` 哨兵定时器清理，便于在卸载前平滑播放 CSS 退场动画。
  - `respo.resource/ActionState`、`ActionEvent`、`action-idle`、`action-reducer`、`run-action!` 与 `use-action-state`：内置 `request-id` 过期响应防抖，并通过 `promise-settled!` 保证 UI 渲染异常不会被吞入 `:failed`。

### 0.21.0 / Polymorphic Hooks & DOM Behaviors (`respo.hooks`)

0.21.0 新增多态 Hooks 与 DOM 行为组合模块 `respo.hooks`，保持既有 `defcomp`、`>>`、`pick-state`、`DomProps`、事件与渲染 API 完全兼容：

- **多态特征**：`RespoPlugin`（`.ui`）、`DomBehavior`（`.attach`）、`Scrollable`（`.scrolled?`、`.near-bottom?`、`.raw-top`、`.scroll-to-top!`）、`OverlayOps`（`.open?`、`.open!`、`.close!`、`.toggle!`）以及 `DomProps` 上的非覆盖链式组合 `DomPropsChainOps`（`.chain-ref`、`.chain-on`、`.attach-behavior`）；`respo.schema/DomProps` 新增 `:on-scroll`，`respo.dom` 新增 `set-scroll-top!`。
- **静态类型本地状态与引用**：`use-state` 返回泛型 `StateSlot<S>`（`.get`、`.cursor`、`.set!`、`.update!`、`.reset!`，复用 `pick-state` 支持持久化 Map 恢复），提供 `use-toggle`、`use-disclosure`、`use-text-state`、`use-num-state`；`use-ref` 提供按 cursor 隔离且不污染序列化 `States` 的 `EphemeralRef<T>`，卸载时可用 `clear-ephemeral-refs-under!` 按前缀回收。
- **多态滚动 Hook 与 `state-op` 适配**：`use-scroll` 同时实现 `Scrollable` 与 `DomBehavior`，将 60fps `scrollTop` 保存在 `EphemeralRef`，仅在 `:scrolled?` 或 `:near-bottom?` 跨越阈值时派发状态更新；状态派发按作用域 `bind-states-op`（随 `>>` 自动向下继承）→ 应用级 `register-states-op!` → 默认 `:states` 回退的顺序解析。
- **纯 Native 无头测试沙箱**：`make-hook-sandbox`（及 `make-hook-sandbox-with`）在内存中直接驱动 `States` 树与派发计数，可在毫秒级 `calcit test` 中测试任意自定义 Hook。

```cirru.no-check
; ns app.demo $ :require
  respo.core :refer $ defcomp div >> <>
  respo.schema :refer $ DomProps
  respo.hooks :refer $ use-state use-toggle use-scroll scroll-options

let
    sandbox $ respo.hooks/make-hook-sandbox
    d! $ .dispatcher sandbox
    flag $ respo.hooks/use-toggle (respo.core/>> (.states sandbox) :flag) false
  .toggle! flag d!
```

### 0.20.13 / Calcit 0.62.0-alpha.3

`load-resource!` 的 `:ready` 和 `:failed` 载荷改为 `JsValue`，调用方需要先按实际宿主值解码，再转换为应用的 `ResourceAction T E`；原有泛型 reducer 保持不变。调用方和有状态或 IO 的回调需声明相应效果，配对 JS-FFI 0.2.43。成功值、异常和 Promise 拒绝的运行语义不变。0.20.13 配对 Calcit / `@calcit/procs` 0.62.0-alpha.3，尚未完成 alpha.4 迁移。

### 已发布：0.20.12 / Calcit 0.62.0-alpha.3

升级后需将 Calcit 与 `@calcit/procs` 同步到 0.62.0-alpha.3、JS-FFI 更新到 0.2.42，统一依赖图并重新生成 JavaScript。组件、事件和状态的既有运行行为不变，请使用对应的正式 Git 标签，不要将未发布的分支当作正式版本。

### 已发布：0.20.11 / Calcit 0.61.0

0.20.11 配对 Calcit / `@calcit/procs` 0.61.0 和 JS-FFI 0.2.37。

### 已发布：0.20.10 / Calcit 0.60.1

配对正式 Calcit 与 `@calcit/procs` 0.60.1、JS-FFI 0.2.37，统一依赖图并重新生成 JavaScript。

### 已发布：0.20.8 / Calcit 0.58.0

0.20.8 配对 Calcit 0.58.0 和 JS-FFI 0.2.35。`respo.schema/States` 和 `EventHandler` 仍是原结构的类型别名，但不再分别充当运行时空 Map 和空回调；若代码读取了这些值，请改为显式创建空 Map 或回调。

### 已发布：0.20.7 / Calcit 0.57.0

使用者需配对正式 Calcit 和 `@calcit/procs` 0.57.0、JS-FFI 0.2.34，统一依赖图后重新安装依赖并生成 JavaScript。公开组件、事件、状态合同与渲染行为保持不变；下游项目仍需分别验证。

### 已发布：0.20.4 / Calcit 0.52.0

使用者需配对正式 Calcit 和 `@calcit/procs` 0.52.0、JS-FFI 0.2.30，统一依赖图后重新安装依赖并生成 JavaScript。

### 已发布：0.20.3 / Calcit 0.52.0

使用者需配对正式 Calcit 和 `@calcit/procs` 0.52.0、JS-FFI 0.2.29，重新安装依赖并生成 JavaScript。借助泛型回调推导移除一处冗余类型提示；公开组件、事件和状态合同保持，下游仍需针对 0.52 的类型与旧写法门禁单独验证。

### 已发布：0.20.2 / Calcit 0.51.0

使用者需配对正式 Calcit 和 `@calcit/procs` 0.51.0、JS-FFI 0.2.27，重新安装依赖并生成 JavaScript。组件、事件、状态的原公开输入与页面 HUD 保持；受检边界会拒绝不符合合同的数据。旧异构状态和 DOM 等开放边界仍需继续收敛。

### 已发布：0.20.1 / Calcit 0.47.0

已发布版本配对正式 Calcit 和 `@calcit/procs` 0.47.0 及 JS-FFI 0.2.26；下游应在统一依赖图后重新生成 JS。本次清理了遗留 `keys-non-nil` 与冗余运行时类型谓词，收紧了 `defeffect`、`run-effect-ops!`、`element-children` 与事件键收集的类型表达，并保持公开 API 与渲染行为稳定。

### 已发布：0.20.0 / Calcit 0.46.0

正式 0.20.0 配对 Calcit 和 `@calcit/procs` 0.46.0 及 JS-FFI 0.2.26。公开泛型辅助函数 `keyed-boundaries` 和 `keyed-rotation` 的键类型要求 `Eq`；混合属性键排序和现有渲染行为保持。

### 已发布：0.19.18 / Calcit 0.45.1

正式 0.19.18 配对 Calcit 和 `@calcit/procs` 0.45.1 以及 JS-FFI 0.2.24。

### 历史：0.19.17 / Calcit 0.45.0

使用 Calcit 与 `@calcit/procs` 0.45.0；请统一依赖图并重新生成 JS。此版本包含已合并的 0.45 条件判断、DOM 更新及尾递归兼容修复；JS-FFI 保持正式 0.2.23。正式标签 0.19.17 已发布。

### 0.19.16 候选 / Calcit 0.44.0

对齐正式 JS-FFI 0.2.23，使用者需统一依赖图并重新生成 JS；公开 API、渲染行为和类型合同保持。请在正式标签发布后升级。

### 0.19.15 候选 / Calcit 0.44.0

对齐正式 JS-FFI 0.2.22，使用者需统一依赖图并重新生成 JS；公开 API、渲染行为和类型合同保持。正式标签发布前为候选。

### 0.19.14 候选 / Calcit 0.44.0

依赖正式 JS-FFI 0.2.20，使用者需统一依赖图并重新生成 JS。Respo 公开 API、渲染行为和类型合同不变。

### 0.19.13 候选 / Calcit 0.44.0

候选依赖正式 JS-FFI 0.2.19，使用者需在发版后统一更新依赖图并重新生成 JS。公开 API、渲染行为和类型合同不变；旧正式版本仍配对其原有依赖。

### 0.19.11 / Calcit 0.44.0

CLI 与 `@calcit/procs` 同步固定到 `0.44.0`，JS-FFI 配对正式 `0.2.18`，升级后重新生成 JS。
`collect-patches` 的回调返回值改用泛型表达；它仍会忽略该返回值并按原顺序收集补丁。
既有 `States` 和 `EventHandler` 值式别名仍有退役提示，其兼容迁移依赖 [Calcit #2884](https://github.com/calcit-lang/calcit/issues/2884)，本次保留旧公开值。
应用通过 `render!`、`render-with!`、`realize-ssr!` 传入的 dispatch 回调应如实声明 `:io`、`:state` 等效果。
SSR 和 DOM 测试的生成入口已显式引用所需模块，可以从干净目录运行。

### 历史 0.19.9 / 正式 Calcit 0.42.1

升级时同步 Calcit CLI 和 `@calcit/procs` 到 **0.42.1**，JS-FFI 仍配对正式 **0.2.16**，重新安装并生成 JS。
0.42.1 修好了别名类型上的 `get`，内部状态读取从 `&map:get` 改回 `get`。
用 `calcit fix --rule effect-features-v1` 给 80 个函数签名补上 `:state` / `:io` 效果声明，清掉 0.42 的
`W_STATE_FEATURE_REQUIRED` / `W_IO_FEATURE_REQUIRED`。调用读写全局 Ref 或打印输出的 Respo API 时，
自己的签名也需要声明相应的 feature（0.42 默认只警告）。运行逻辑不变。

### 历史 0.19.8 / 正式 Calcit 0.41.1

升级时同步 Calcit CLI 和 `@calcit/procs` 到 **0.41.1**，JS-FFI 仍配对正式 **0.2.16**，重新安装并生成 JS。
源码里直接调用的 `option:*` helper 全部改成 Option 方法（`.unwrap`、`.map`、`.none?` 等），清掉 0.41 的
`W_OPTION_HELPER_CALL`；并用 0.41.1 的 `calcit edit format` 迁移为 `Some` / `None` 与短类型名。运行逻辑不变。
0.41.1 下对 `respo.schema/States` 调用 `get` 可能误报 `E_UNSUPPORTED_INDEXED_RECEIVER`。
内部状态读取改用 `&map:get`，保留 `States` 签名与原有 Option 行为。

### 历史 0.19.7 / 正式 Calcit 0.40.0

升级时同步 Calcit CLI 和 `@calcit/procs` 到 **0.40.0**，JS-FFI 到正式 **0.2.16**，重新安装并生成 JS。
HTML 属性处理会保留调用方 Map 的值类型，现有 DOM 属性、HTML 输出与布尔属性行为保持。

### 历史 0.19.6 / 正式 Calcit 0.38.0

使用者注意：CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` 同步正式 **0.38.0**，
JS-FFI 仍配对 **0.2.13**。源码与运行逻辑不变。
`test/callback-type-boundaries.test.mjs` 重新用 `calcit eval --dep` 检查回调边界：
0.38.0 起 `eval --dep` 继承依赖入口的 `:type-slots`（calcit#2632），不再需要临时项目。

### 历史 0.19.5 / 正式 Calcit 0.37.0

使用者注意：CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` 同步正式 **0.37.0**，
JS-FFI 仍配对 **0.2.13**。源码由 0.36.0 的 `calcit edit format` 迁移：type slot 绑定写成 symbol，
`Fn` 剩余参数写成 `(& T)` 分组；`:tests` 里类型位置的复合类型去掉 `quote`，为 0.37.0 删除旧写法（calcit#2583）做准备。
运行逻辑不变。
已发布的 0.19.4 仍用旧的 `& T` 写法，在 0.37 下作为依赖载入即报错；0.37 项目需要固定本版本。
0.37.0 下 `edit format` 无变化，strict、174 项 tests 与 weak-types 上限（180）均保持。

### 历史 0.19.4 / 正式 Calcit 0.35.1

使用者注意：CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` 同步正式 **0.35.1**，
配对正式 JS-FFI **0.2.13**；下游需统一精确依赖图并重新生成 JS。
本 patch 保留 CoordKey、CSS/节点 union、开放异构状态树以及 DOM/SSR/事件合同。

相对 0.19.3，包含已在 main 合并的两处 listener `Fn` → `AnyFn` 拼写：这里需要容纳真实
异构函数签名，AnyFn 与原裸 Fn 是同一类型，不扩大调用能力或运行时信任。其余源码相同。
类型检查、原回归和实际部署结果以 PR 为准；原测试、预算、工作流与路径保留，正式 tag
发布前仍是候选。0.35.1 新检查发现的下游错误参数需在入口按实际合同修复。

### 历史 0.19.3 / 正式 Calcit 0.35.0

使用者注意：该版本配对 Calcit CLI、`deps.cirru :calcit-version` 与 `@calcit/procs` **0.35.0**，以及正式 JS-FFI **0.2.12**。下游需一起更新精确依赖图、重新安装并生成 JS；正式发布状态以 Git tag 为准。

通过官方格式化器迁移类型专用位置的复合类型语法，保留原 `CoordKey`、CSS 和节点 union 合同。`data-states` 的原始数据键可以是 Bool/List 等类型，开放状态树仍保留真实边界，不能把所有状态键误收窄为 `CoordKey`。原门禁与运行测试保持；候选需通过 CI、评审和真实消费者验收后发版。

### 0.19.2 数据键边界候选

使用者影响：原 `list->`、`>>` 和 `CoordKey = Tag | String | Number` 合同保持。
需要展示 Bool/List 等异构数据键的组件，可使用 `data-list->` 整组适配渲染键，
用 `data-states` 保留原始数据键及状态路径；不通过 hash、字符串化或行号替换原键。
nil 数据键仍拒绝。

`data-list->` 接收 `List (Tuple Key Child)`，必须在 managed memo 帧内同步构造。
浏览器使用既有 `render-with!`；SSR 或自定义 renderer 可用
`respo.memo/with-memo-frame` 包住“建树及渲染”，它保留回调的真实返回类型。
嵌套作用域复用外帧，不重置外层缓存；Promise 返回值不延长同步帧。
同一数据键按既有 memo 的完整相等关系复用内部 String 坐标，未使用的身份由既有帧清理，
没有第二套全局键表。移除后再插入的节点可获得新 DOM 身份，原始状态路径不变。

```cirru.no-check
respo.memo/with-memo-frame $ fn ()
  make-string $ data-list-> props keyed-pairs
```

`render-with!` 同时修复 DOM 渲染失败时提前提交 memo 缓存的问题：建树和 DOM 渲染
均成功后才提交，向外传播的错误保留上次成功缓存，见 [#342](https://github.com/Respo/respo.calcit/issues/342)。
边界方案与真实 Value/Reel 消费者见 [#341](https://github.com/Respo/respo.calcit/issues/341)。
配对仍为正式 Calcit / procs 0.34.2、JS-FFI 0.2.10，原类型门禁和预算保持；
0.19.2 尚为候选，完整门禁、消费者、浏览器和精确 CI/评审需全部核验后再发布。

### 0.19.1 / Calcit 0.34.2 迁移

常规 DOM props、HTML 输出和属性顺序保持；手动构造 `Element` 时，`:attrs` 需要是 `List (Tuple Tag Dynamic)`，每个成员是 Tag 键和属性值组成的两项列表。Map 转换产生的 Tuple 会保留键值类型，排序、属性合并、事件名和滚动恢复沿用该合同。当前候选配对 Calcit CLI / `@calcit/procs` 0.34.2、JS-FFI 0.2.10；应用需同步工具链与精确正式依赖图后重新构建。

`show` 只传一个子节点时，缺省分支使用 `Option :none`，命中分支也统一为 Option；直接作为子节点渲染的行为保持。提供显式 fallback 的双分支调用保持原返回合同。

### 0.19.0 事件接口

事件回调现在接收名义 `RespoEvent`。事件参数显式标注为 `Map Tag Dynamic` 的回调需要迁移为 `respo.schema/RespoEvent`，使用字段读取及受检 helper。未标注类型的回调仍可使用 `get e :value`。详细说明见 [DOM events 指南](docs/guide/dom-events.md)。

0.19.0 已发布，原版本配对 Calcit CLI / `@calcit/procs` 0.34.1 和 JS-FFI 0.2.10。

0.19.0 的 union 接口：配对 Calcit CLI / `@calcit/procs` `0.34.1`，开始使用受限 union（`defunion`）。新增 `respo.schema/CoordKey`（Tag、String、Number）和 `respo.schema/CssValue`（String、Number、Tag）。破坏性改动：`ChildPair :key`、`>>` 的 key、`keyed-element` / `keyed-component` 的 key 改为 `CoordKey`，传入 `Dynamic` 的调用要先用 `respo.util.list/read-coord-key` 检查；`list->` 遇到 Bool、集合等 key 会报错。`respo.util.format/get-style-value` 只接收 `CssValue`，开放样式值改用 `style-value-text`，它不再把其他类型的值转成字符串而是报错。`comp-inspect` 的第三个参数改为 `respo.comp.inspect/InspectStyle`（class-name 字符串或 `Map Tag CssValue`），不再接受 `nil`，没有额外样式时传 `{}`。逻辑坐标（`Element :coord`、`Effect :coord`、`DomPatch` 的坐标、`state-cursor` 的返回值）改为 `List CoordKey`；`Element :style` 改为 `List (Tuple StyleKey CssValue)`，新增 `respo.schema/StyleKey`（Tag、String），props 的 `:style` 在创建元素时就检查键和值，不合法时立即报错而不是渲染时才报；`add-style` / `replace-style` 不再接收 nil，清空用 `rm-style`。

0.19.0 的对外接口类型变化（破坏性）：事件回调的第一个参数从 `Map Tag Dynamic` 改为 `respo.schema/RespoEvent` struct（`(:value e)`、没写类型时的 `get e :value` 照常可用；未单独识别的事件 `:type` 从字符串改为 Tag），把事件标成 `Map Tag Dynamic` 的回调会被拒绝。effect 方法改收 `respo.schema/EffectParams`，`defeffect` 的 `el` 和 `effect-on-*` / `effect-watch` 回调参数都是 `respo.dom/DomElement`，`DomElement` trait 补上了布局读取、兄弟节点、`.closest`、`.clone-node`、属性读写等成员；`respo.ffi.browser/effect-element` 标记为 deprecated。`<>` 的样式参数改为 `respo.schema/TextStyle`（class-name 字符串或 `Map Tag CssValue`），传入的样式 def 需要写 `Map Tag respo.schema/CssValue` schema。`space-x` / `space-y` 接受任意 `CssValue`，`=<` / `comp-space` 标记 deprecated。`ResourceAction` / `ResourceState` 改为泛型 `ResourceAction T E` / `ResourceState T E`。

0.18.0 起 props 用 `Option` 表示缺省：`respo.schema/DomProps` 的字段从 `JsNullish` 改为 `Option`，构造时省略的字段自动填入 `Option :none`；props Map 与 `:style` Map 的值也可以是 `Option`，`none` 表示不写该属性；子节点同样可以是 `Option`，`none` 与 `nil` 一样被跳过。普通值和 `nil` 的行为不变。逐个字段写 `nil` 构造 `DomProps` 的代码需要改成只写用到的字段，并用 `Option :some` 包装取值。

0.17.2 在 0.17.1 之上收紧 `DomProps :on` 的类型为 `Map Tag (JsNullish EventHandler)`：`:on` 中把事件标成 `RespoEvent` 的回调会在预处理阶段被拒绝，`nil` 监听器仍被丢弃。见[DOM events 指南](docs/guide/dom-events.md)与 [#315](https://github.com/Respo/respo.calcit/pull/315)。

Respo 0.17 系列配对 Calcit CLI / `@calcit/procs` `0.32.1` 与正式 JS-FFI `0.2.9`。应用需同步工具链、重新生成 JS，并迁移下文说明的 typed dispatch 等累计变化。候选尚未发布，须完成原 CI、实际消费者和浏览器验收后再使用正式 tag。

本次使用官方 `edit format` 迁移类型标注，测试夹具与文档同步改用 `quote $ Fn …` / `fn-type $ Fn …`。已知签名的回调现在检查参数数量；旧的双参数派发会在检查时直接拒绝。`identical?` 在 native 与 JS 中都按容器引用判断身份，比较内容应使用 `=`。类型合同和原门禁保持，不改写历史 tag。

PR 保存的原 `dist/` 产物改用相对资源 base，避免本地验收去读取生产 CDN；main
仍使用原 COS URL、上传校验和 rsync 目录，不增加重复验证脚本。见 [#307](https://github.com/Respo/respo.calcit/issues/307)。

安装使用已发布的精确模块 tag，版本以 `deps.cirru :version` 为准；main 是开发候选。Router、UI、Reel 和应用还需请求同一精确依赖图，通过完整 strict、DOM/SSR 和各自业务验收后才能完成升级。步骤见[配对升级指南](docs/guide/alpha-pairing.md)。

### JS FFI 文件模块试验

Respo 的开发版本以 `deps.cirru` 固定 Calcit 与 js-ffi 依赖，通过普通 `:modules` 和 `:require` 调用 `js-ffi.browser/document-available?`。该实现由 js-ffi 模块携带单表达式 JS 文件，Respo 不引用文件路径，也不安装片段专用 npm 包。运行 `caps --strict --ci`、`yarn install --immutable` 和 `yarn test-dom-host`，可验证干净安装、生成模块中的内嵌实现及有无 `document` 时的行为。文件修改后需显式重新构建。

资源 ID helper 已省去可由编译器证明的重复 schema，普通 `.add` 和既有测试保持不变；见[推断验收记录](docs/guide/resource-helper-validation.md)。

升级时同时固定 `deps.cirru :calcit-version` 和 `package.json` 的 `@calcit/procs` 为同一精确版本，并执行 `yarn install --immutable`。只更新 CLI 而沿用旧 JS runtime，可能在运行时缺失新的 trait 实现；编译成功不能代替 DOM/SSR 测试。核心 API 迁移先用当前 CLI 的 `--check-only` 诊断和 `analyze weak-types` 只读视图定位，再根据真实类型契约和调用点，通过 `query`、`tree`、`edit` 按需改写。不要长期依赖旧版本的固定迁移 preset；开放输入和 macro 能力仍需审阅，并运行原有测试。

使用者影响：本分支计划作为 Respo `0.17.1` 发布，配对 Calcit CLI / `@calcit/procs` `0.32.1` 和正式 JS-FFI `0.2.9`。这是破坏性改动：`d!` 只接受一个参数，类型是当前 entry 用 `:dispatch-op` 类型槽绑定的应用 `Op`；`wrap-dispatch` 已删除，旧的 `d! cursor state`、`d! :tag payload` 写法改为 `d! $ :: :states cursor state`、`d! $ :: :tag payload`。`render!`、`render-with!`、`realize-ssr!` 直接接收应用的 `dispatch!`，demo 不再需要运行时解码。迁移步骤见[类型槽指南](docs/guide/type-slots.md)。升级应用时需一起选择请求同一 Respo / JS-FFI 版本的 Router、UI 等正式模块；不能只改根依赖并放宽 Caps。仍使用旧派发 API 的应用应留在 `maintenance/0.16` 的正式维护版本。旧正式 tag 保持原依赖，不改写历史版本。候选需通过原门禁并正式发版后才可消费。

当前源码逐步使用已有 `.assoc` / `.dissoc` 方法，显式 `slice` 终点传 `Option :some`，省略终点仍表示到末尾。SSR 内容查询直接匹配 `get-in` 的 `Result :ok / :err`，保留缺失属性、混合键及内容优先级。兼容 helper `append-dynamic!` 保留名字，但以同一个泛型关联 `Ref<List<T>>` 与写入值；初始化空 Ref 时声明实际元素类型，不把可变引用扩宽为任意元素类型。

js-ffi 使用正式 Git tag，不使用提交 hash。Respo `0.16.115` 增加 `respo.ffi.browser/query-selector`，返回可直接交给 Respo renderer 的 `Option<respo.dom/DomElement>`；应用无需自行强转跨库 DOM 类型。通过普通 Calcit 引用复用 JS FFI，不需要片段专用 npm 包。版本以 `deps.cirru :version` 为准，旧 Snapshot 的镜像字段不作为发布依据。此前 alpha 工具链的历史验收见[发布依赖验收](docs/guide/calcit-0.28-alpha3-validation.md)，不代表当前组合的完整验收。

升级 Calcit alpha 配对或改动公共 API 时，用下游回归矩阵检查 Router、UI、Reel 和应用，流程见[alpha 配对升级](docs/guide/alpha-pairing.md)。

演示页前端构建使用 `https://cos-sh.tiye.me/Respo/respo.calcit/` 作为资源 base。仅 main push 在测试、构建通过后上传 `dist/`，使用 `cos-upload-action@v1.2.0` 的 `public-base-url` 内置逐文件校验，不维护额外验证脚本。PR 只构建，不读取部署 secrets。原 rsync 页面路径 `/web-assets/repo/${github.repository}` 保持不变；生产运行串行且上传前检查 main SHA，跳过已过期提交，这并非原子发布。

当前组合保留原 definition `:tests` 及其断言，并增加缺失值、状态分支、名义类型和属性 key 合同回归；native 与生成 JS 的语义回归继续按原命令执行。框架检查也覆盖未被 demo 直接调用的公开定义。测试中的空列表 Ref 显式声明元素类型，避免初始化为 `List<Never>` 后再写入其他值；dispatch 测试使用 entry 绑定的 Op 类型，`yarn test-typed-dispatch` 覆盖正例与反例。SSR、DOM patch/lifecycle、正反类型检查、Markdown 示例和生产构建继续保留。EDN 解析所得 Task 名称与字段布局不是名义类型证明：恢复时复用受检 decoder 校验字段，恢复当前 Task 身份；已验证的当前 Task 保留对象身份。`yarn test-persisted-tasks` 验证生成 JS 的序列化往返和错误字段拒绝；真实浏览器继续验证新增、编辑、切换状态及刷新后，同一份任务的 ID、内容和完成状态恢复且控制台无错误。`with-attrs` 接收已序列化的 SVG 扩展属性；DOM anchor 末尾移动使用 null，保留宿主边界的运行时验证。

缺失值查询使用公共 `get`、`first`、`last`、`struct-definition` 和 `enum-definition` 的 Option 合同，不依赖底层原语曾经返回 nil 的行为。已证明非空的列表或已存在的内部索引用 `.unwrap`；可能缺失的属性与类型查询使用 `match`。宿主 ref、旧 states 和开放事件数据仍在既有边界保留 nil，并由原来的校验、默认值或错误分支处理；这不扩大参数类型，也不把 nil payload 与缺失混为一谈。源码使用 canonical core 名称。已弃用的 quality 计数基线、`check-quality` 命令及对应 CI 步骤已移除；类型正确性由严格检查、definition 测试和 DOM/SSR 等实际语义验收保证，不再以 nil/Dynamic 数量判断回退。新的 Calcit 版本仍须与同版本 `@calcit/procs` 配对验收后才升级 pin。

SSR 的属性 Map 保留自身 key 类型：内容读取通过现有路径 API 查询 `:value`、`:innerHTML`、`:inner-text`，不会把额外的 String 或 Number 键转换成 Tag。属性序列化仍沿用原有排序、事件属性过滤和转义规则；nil、false、0 与空字符串的内容优先级不变。非 Map 输入在读取内容前明确报错。演示程序的 microtask callback 显式返回 Unit，忽略宿主 timer handle，但不会吞掉调度错误。

Memo 帧生命周期、依赖记录、DOM 缓存失效和 demo 派发的 Unit 合同显式返回 `&unit`。`reset!` / `swap!` 本身返回写入值；`!` 表示有副作用，不代表返回 Unit。附带测试覆盖帧状态和空缓存的两条路径，原有 JS memo 与 DOM patch 测试继续检查缓存保留、失效顺序和宿主效果，同时断言这些接口的 Unit 返回。

早期候选工具链的七项失败分为五项回调边界和两项列表构造，恢复过程见[回调边界历史记录](history/20261004-callback-type-boundaries.md)。这是历史验证，不代表当前组合；当前套件保留原有列表构造的 nil 过滤与替换/移除用例，当前均已通过。

完整库的 Node target 和应用级 type-slot 贯通仍需分别验收；默认入口、框架定义检查和 demo 正例不能证明所有应用的 typed dispatch 已完成。

内部事件刷新沿用 `DomPatch` 的渲染坐标合同 `List<Dynamic>`：路径会组合组件名 Tag 与子节点 key（例如 String、Number），不会把它们统一转换成字符串；实际 DOM 子节点坐标仍为 `List<Number>`。这条内部路径不改变应用 StateKey 泛型或状态树结构，开放 key 边界的进一步收窄仍需另行验收。

`yarn check-framework-types` 使用当前固定工具链检查默认入口的动态方法，并逐一
检查 23 个非空框架命名空间中的全部定义；CI 执行相同命令，避免遗漏 demo 没有
调用的 helper。空的 `respo.schema.listener` 不计作覆盖；检查不执行 JavaScript
宿主，也不能替代 DOM host 和真实下游回归。事件 target 的现行合同见
[DOM events](docs/guide/dom-events.md#原生事件的类型边界)。

`yarn test-nominal-accessors` 检查 Component、Effect、Element 和 RespoListener
访问器和转换 helper 的名义类型参数、37 个错误或未验证输入的编译期拒绝，以及原有列表、事件表、回调
和 tree payload 的身份。开放输入应先在调用方完成分类或受检转换。
`component-tree` 保留 `Option<Struct>` 兼容返回值；该检查不证明 effect 参数、
Listener 回调或整个 strict workflow 已全部封闭。

> Inspired by React and Reagent. Previously [Respo/respo.cljs](https://github.com/Respo/respo.cljs).

- Home http://respo-mvc.org
- [Bundled example](http://repo.respo-mvc.org/respo.calcit/)
- [Guide](https://github.com/Respo/guidebook)

### Project Info

- **Version**: 见 `deps.cirru` 的 `:version`
- **Init Function**: `respo.main/main!`
- **Reload Function**: `respo.main/reload!`
- **Core Namespaces**: 33 namespaces providing virtual DOM, rendering, components, and utilities
- **Testing**: language built-in definition tests, plus a small JS-target smoke suite

### Usage

In `deps.cirru` and run `caps` (replace the version with the compatible published release):

```cirru
{}
  :dependencies $ {}
    |Respo/respo.calcit |0.16.113
```

![Latest](https://img.shields.io/github/v/release/Respo/respo.calcit)

DOM syntax

```cirru.no-check
; ns app.demo $ :require
  respo.core :refer $ div

let
    comp-demo $ fn (dispatch!)
      respo.core/div
        {}
          :class-name "|demo-container"
          :style $ {} (:color :red)
          :on-click $ fn (event dispatch!)
            dispatch! $ :: :clicked
        respo.core/div $ {}
```

### SVG 渲染

`create-element` 创建的 `:svg` 会为自身及其子节点使用 SVG 命名空间；进入 `:foreignObject` 后，子节点恢复 HTML 命名空间。SVG 的普通属性在首次渲染及后续补丁中都以 DOM attribute 写入、更新和移除，`strokeWidth` 等常见驼峰名称会转为 `stroke-width`。事件、`data-*` 和样式仍沿用 Respo 的现有处理路径。

共同属性继续传给 `create-element`，不把 SVG Map 强转为闭合的 DomProps。`with-attrs` 接收 `Element` 和 `Map<Tag, String>`，将已序列化的扩展属性合并到 Element；同名属性覆盖，其他属性、子节点、事件、ref 和样式不变。数字须显式转成字符串；它不是事件或样式 props 入口。

```cirru.no-run
respo.core/with-attrs
  respo.core/create-element :rect $ {} $ :class-name |shape
  {} (:fill |red)
    :strokeWidth $ to-string 2
```

本仓库的 `yarn test-dom-host` 覆盖 SVG 初次创建及属性增删改；消费者可用 Cross Stitch 页面验证图案显示及点击后的增量更新。

More examples adapted from `calcit.cirru`:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ defcomp a <>

let
    comp-link $ fn (href text)
      respo.core/a
        {} $ :href href
        respo.core/<> text
```

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ list-> div

let
    comp-list $ fn ()
      respo.core/list->
        {}
        [] $ [] :a $ respo.core/div ({})
```

Text Node:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ <>

let
    comp-text $ fn (content)
      respo.core/<> content

  ; with styles
  respo.core/<> "|demo" $ {}
    :color :red
    :font-size 14
```

Component definition:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ div <>

let
    comp-container $ fn (content)
      respo.core/div
        {}
          :class-name |demo-container
          :style $ {} (:color :red)
        respo.core/<> content
```

App initialization:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ render-with!

; initialize store and update store
let
    *store $ ref $ {} (:point 0) (:states {})
    updater $ fn (store op)
      fn-type $ Fn (Map Tag Dynamic) Dynamic (-> (Map Tag Dynamic))
      match op
        (:TODO a b) store
        _ store
    dispatch! $ fn (op)
      reset! *store $ updater @*store op
    mount-point nil
    comp-container $ fn (_state)
      respo.schema/Component :name :demo :effects ([]) :listeners ([]) :tree (Option :none)
  dispatch! $ :: :TODO 1 2

  ; 在受管理的 memo 帧内构建组件树，再渲染到 DOM
  defn render-app! ()
    respo.core/render-with! mount-point
      fn () $ comp-container @*store
      , dispatch!
```

与 demo 一样，将同一微任务前的 store 更新合并为一次渲染：

```cirru.no-check
let
    schedule! $ respo.core/make-render-scheduler
      fn () $ render-app!
      %:: Option :none
  add-watch! *store :changes $ fn (_current _previous) (schedule!)
```

`render!` 和 `render-with!` 仍同步执行。如果 dispatch 后需要立即读取更新后的 DOM，
让 watch 直接调用 `render-app!`。使用调度器的 DOM 测试应等待微任务或清空注入的队列。
详见[调度时机与测试示例](docs/api.md#make-render-scheduler)及
[热更新时替换 watch](docs/beginner-guide.md#rerender-on-updates)。

在 `render-with!` 构建的组件树中，为带业务 key 的列表组件启用缓存：

```cirru.no-check
; ns app.demo $ :require
  respo.core :refer $ list-> memo-comp-by >>

list->
  {} (:class-name |task-list)
  -> tasks .to-list .reverse $ map
    fn (task)
      let
          task-id $ :id task
        [] task-id $ memo-comp-by task-id comp-task (>> states task-id) task
```

`memo-comp-by` 按组件函数、key 和完整参数列表匹配缓存。每次 `render-with!` 调用都会记录
活跃的 key，并清除已从最新组件树中消失的条目。外层 memo 命中时，会保留其嵌套依赖的缓存。
在受管理的帧之外调用时，直接计算结果，不读取或增加缓存；传入 `nil` key 也会绕过缓存。
Respo 内部管理这些条目，应用无需再依赖 `memof` 缓存组件。
如果组件树构建抛出异常，当前帧会被丢弃，保留上次成功提交的缓存，并重新抛出原错误。
配置、生命周期和迁移方式见[列表渲染指南](docs/guide/render-list.md#memoizing-components)。

Reset virtual DOM caching during hot code swapping, and rerender:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ clear-cache! make-render-scheduler

let
    *store $ ref $ {} (:point 0)
    render-app! $ fn () &unit
    schedule-render! $ respo.core/make-render-scheduler render-app! None
    dispatch! $ fn (next-store)
      reset! *store next-store
      schedule-render!
  dispatch! $ {} (:point 1)
  respo.core/clear-cache!
  render-app!
```

Adding effects to component:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ div

let
    effect-a $ fn (text)
      fn (action parent-element at-place?)
        println action
        ; action could be :mount :update :amount
        when (&= :mount action) nil
    comp-a $ fn (text)
      []
        effect-a text
        respo.core/div ({})
```

Define a hooks plugin as a pure function that returns its rendered node together with its helpers:

```cirru.no-run
; ns app.demo $ :require
  respo.core :refer $ div <>

let
    plugin-x $ fn (states options)
      {}
        :ui $ respo.core/div ({}) (respo.core/<> "|Demo")
        :show $ fn (d! text) nil
```

### License

MIT

---

## Documentation Index (For LLM Tool Integration)

This index helps LLM tools automatically fetch and reference documentation using relative paths and the `calcit` CLI.

### Getting Started

- [Beginner Guide](./docs/beginner-guide.md) - Introduction to Respo concepts and component definition
- **[Respo-Agent Guide (On-Demand Topic Index)](./docs/Respo-Agent.md#quick-lookup-index)** - 🤖 Scannable on-demand reference for LLM agents (`0.22.x` APIs, hooks, debugging, CLI workflow)
- [Browser Debugging & DevTools](./docs/guide/debugging.md) - `window.__RESPO_DEBUG__`, live render/event tracing, Vite source maps, common pitfalls
- [API Documentation Overview](./docs/api.md) - Quick reference for all APIs

### Guides and Concepts (see `docs/guide/`)

| Topic             | Path                                                               | Overview                                                   |
| ----------------- | ------------------------------------------------------------------ | ---------------------------------------------------------- |
| Why Respo         | [docs/guide/why-respo.md](docs/guide/why-respo.md)                 | Motivation and design philosophy                           |
| Virtual DOM       | [docs/guide/virtual-dom.md](docs/guide/virtual-dom.md)             | Understanding virtual DOM concepts                         |
| Base Components   | [docs/guide/base-components.md](docs/guide/base-components.md)     | Core component patterns                                    |
| DOM Elements      | [docs/guide/dom-elements.md](docs/guide/dom-elements.md)           | HTML element creation and usage                            |
| Component States  | [docs/guide/component-states.md](docs/guide/component-states.md)   | Managing component state                                   |
| DOM Properties    | [docs/guide/dom-properties.md](docs/guide/dom-properties.md)       | DOM property binding                                       |
| DOM Events        | [docs/guide/dom-events.md](docs/guide/dom-events.md)               | Event handling in Respo                                    |
| Typed Dispatch    | [docs/guide/type-slots.md](docs/guide/type-slots.md)               | Entry-level `Op` binding and checks                        |
| API Types         | [docs/guide/api-types.md](docs/guide/api-types.md)                 | Schemas of public APIs and where they stay open            |
| Styles            | [docs/guide/styles.md](docs/guide/styles.md)                       | CSS and styling approach                                   |
| Render Lists      | [docs/guide/render-list.md](docs/guide/render-list.md)             | Efficient list rendering                                   |
| Renderer Upgrades | [docs/guide/upgrade.md](docs/guide/upgrade.md)                     | Internal patch protocol changes                            |
| Common Primitives | [docs/guide/common-primitives.md](docs/guide/common-primitives.md) | Conditional UI, lifecycle, resources, errors, and batching |
| Browser Debugging | [docs/guide/debugging.md](docs/guide/debugging.md)                 | `window.__RESPO_DEBUG__`, live tracing, DevTools & pitfalls |
| Error Diagnostics | [docs/guide/error-diagnostics.md](docs/guide/error-diagnostics.md) | `try-render!`, `RespoError`, DOM patch diagnostics         |
| Hot Swapping      | [docs/guide/hot-swapping.md](docs/guide/hot-swapping.md)           | Hot code reloading setup                                   |
| Server Rendering  | [docs/guide/server-rendering.md](docs/guide/server-rendering.md)   | SSR capabilities                                           |
| Pros and Cons     | [docs/guide/pros-and-cons.md](docs/guide/pros-and-cons.md)         | Framework comparison                                       |

### API Reference

Core API descriptions are now stored in source doc strings inside `calcit.cirru`.
Use `docs/api.md` for the overview, or inspect a definition directly with Calcit CLI:

```bash
calcit query def respo.core/defcomp
calcit query def respo.core/render!
calcit query def respo.render.html/make-string
```

| API                     | Namespace                                    | Purpose                                |
| ----------------------- | -------------------------------------------- | -------------------------------------- |
| `defcomp`               | `respo.core/defcomp`                         | Define components with macro           |
| `defeffect`             | `respo.core/defeffect`                       | Define lifecycle effects               |
| `dispatch-fn`           | `respo.core/dispatch-fn`                     | Inline callback with a typed `d!`      |
| `event-fn`              | `respo.core/event-fn`                        | Inline `EventHandler` callback `(e d!)`|
| `div`                   | `respo.core/div`                             | Create div elements                    |
| `create-element`        | `respo.core/create-element`                  | Dynamically create elements            |
| `render!`               | `respo.core/render!`                         | Sync virtual DOM to real DOM           |
| `render-with!`          | `respo.core/render-with!`                    | Render with managed memo frame         |
| `memo-comp-by`          | `respo.core/memo-comp-by`                    | Memoize keyed components               |
| `memo-value-by`         | `respo.core/memo-value-by`                   | Memoize immutable derived data         |
| `show`                  | `respo.core/show`                            | Render a child conditionally           |
| `for-keyed`             | `respo.core/for-keyed`                       | Build ordered keyed child pairs        |
| `effect-on-mount`       | `respo.core/effect-on-mount`                 | Run a mount-only lifecycle callback    |
| `effect-on-update`      | `respo.core/effect-on-update`                | Run when immutable dependencies change |
| `effect-on-unmount`     | `respo.core/effect-on-unmount`               | Run an unmount-only lifecycle callback |
| `effect-watch`          | `respo.core/effect-watch`                    | Dependency-aware lifecycle effect      |
| `error-boundary`        | `respo.core/error-boundary`                  | Render a synchronous fallback          |
| `make-render-scheduler` | `respo.core/make-render-scheduler`           | Coalesce render requests               |
| `resource-reducer`      | `respo.resource/resource-reducer`            | Reduce immutable async state           |
| `resource-idle`         | `respo.resource/resource-idle`               | Create initial resource state          |
| `load-resource!`        | `respo.resource/load-resource!`              | Emit async resource actions            |
| `<>`                    | `respo.core/<>`                              | Create text nodes                      |
| `comp-space`            | `respo.comp.space/comp-space`                | Spacing component                      |
| `comp-inspect`          | `respo.comp.inspect/comp-inspect`            | Inspection/debugging component         |
| `clear-cache!`          | `respo.core/clear-cache!`                    | Clear memoization cache                |
| `patch-instance!`       | `respo.controller.client/patch-instance!`    | Patch DOM instances                    |
| `activate-instance!`    | `respo.controller.client/activate-instance!` | Activate DOM instances                 |
| `>>`                    | `respo.core/>>`                              | Create state cursors                   |
| `purify-element`        | `respo.util.format/purify-element`           | Clean element markup                   |
| `mute-element`          | `respo.util.format/mute-element`             | Silence element output                 |
| `make-string`           | `respo.render.html/make-string`              | Serialize to string                    |
| `find-element-diffs`    | `respo.render.diff/find-element-diffs`       | Find DOM differences                   |
| `apply-dom-changes`     | `respo.render.patch/apply-dom-changes`       | Apply DOM patches                      |
| `realize-ssr!`          | `respo.core/realize-ssr!`                    | Server-side rendering                  |
| `list->`                | `respo.core/list->`                          | Create list containers                 |
| `use-state`             | `respo.hooks/use-state`                      | Typed local `StateSlot<S>` hook        |
| `use-toggle`            | `respo.hooks/use-toggle`                     | Boolean `ToggleHook`                   |
| `use-disclosure`        | `respo.hooks/use-disclosure`                 | `OverlayOps` open/close/toggle hook    |
| `use-ref`               | `respo.hooks/use-ref`                        | Cursor-scoped `EphemeralRef<T>`        |
| `use-scroll`            | `respo.hooks/use-scroll`                     | Polymorphic `Scrollable` `DomBehavior` |
| `bind-states-op`        | `respo.hooks/bind-states-op`                 | Scoped `state-op` inherited across `>>`|
| `register-states-op!`   | `respo.hooks/register-states-op!`            | App-level nominal `Op` state builder   |
| `make-hook-sandbox`     | `respo.hooks/make-hook-sandbox`              | Headless Native/JS hook test sandbox   |

Legacy page names such as `make-html` and `render-app` were removed during the migration to source doc strings.

### Agent Workflows

Agent-oriented CLI workflows (query/check-md automation) are maintained in [Agents.md](./Agents.md).
