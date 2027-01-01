---
title: "Dispatch 类型槽：d! 只接受应用 Op"
summary: "按 entry 绑定应用 Op；d! 只收一个 Op；库组件发元组；什么位置会被检查"
scope: "module"
kind: "guide"
category: "ecosystem"
aliases:
  - "type slot"
  - "typed dispatch"
  - "dispatch op"
  - "dispatch-op"
entry_for:
  - "calcit config set-type-slot"
  - "*dispatch-op"
  - "d! migration"
---

# Dispatch 类型槽：d! 只接受应用 Op

Respo 定义了类型槽 `respo.schema/*dispatch-op`。`render!`、`render-with!`、
`realize-ssr!`、保存的 dispatch 函数和 `EventHandler` 的 `d!` 都引用它，
所以 `d!` 只接受一个参数，类型是当前 entry 绑定的应用 Op。Respo 在运行时
不再改写 op，原样交给应用的 dispatch。

渲染和事件交付的 dispatch 合同允许 `:io` 与 `:state`，也接受纯回调。
在 Calcit 0.43 工具链下，显式编写 DOM handler 的签名时，使用
`Fn *dispatch-op (-> Unit) (:features :io :state)` 作为 `d!` 的类型。
调用 `d!` 的 handler 也要声明使用到的效果。

## 每个 entry 绑定一次

```bash
calcit config set-type-slot :dispatch-op app.schema/Op
calcit config type-slots
```

命名 entry 不继承默认入口的绑定，需要各自配置：

```bash
calcit config set-type-slot --entry test :dispatch-op app.test-schema/TestOp
```

每个实际使用该类型槽的 entry 都应绑定具名类型；绑定 `:dynamic` 仍视为未绑定，会触发 `E_UNBOUND_TYPE_SLOT`，不能用于关闭 dispatch 检查。

## 发送 op

应用里用 Op 构造器或者普通元组都可以，元组按 Op 的变体检查：

```cirru.no-check
d! $ app.schema/Op :clear
d! $ :: :toggle task-id
d! $ :: :states cursor new-state
```

库组件拿不到应用的 Op 构造器，统一发普通元组。约定如下，应用的 Op
缺少对应变体时会在编译期报错：

| 用途 | 元组 | 应用 Op 需要的变体 |
| --- | --- | --- |
| 组件局部状态 | `:: :states cursor state` | `:states (List respo.schema/CoordKey) State` |
| reel 的 `comp-reel` 控制面板 | `:: :reel/toggle`、`:: :reel/recall idx` 等 | `:reel/toggle` `:reel/recall Number` `:reel/run` `:reel/step` `:reel/merge` `:reel/reset` `:reel/remove 'Number` |
| respo-router 的路由 handler | `:: :router/route route-map` | `:router/route Router` |

表中的 `State` 和 `Router` 表示应用实际选择的具名类型；库组件发送的载荷也必须符合该类型，不能仅通过标注把开放值当作已验证。

alerts 的组件只发 `:states`，respo-ui 的组件转发调用方传入的 op。router 的 `listen!` 和 reel 的
`listen-devtools!` 调用的是应用自己传入的 dispatch 函数，不经过 `d!`。

## 从旧写法迁移

| 旧写法 | 新写法 |
| --- | --- |
| `d! cursor state` | `d! $ :: :states cursor state` |
| `d! :clear` | `d! $ :: :clear` |
| `d! :add text` | `d! $ :: :add text` |
| `respo.controller.client/wrap-dispatch` | 已删除，直接使用应用的 dispatch 函数 |

## 哪些位置会被检查

检查器需要知道回调的期望类型，才会给 `d!` 套上 Op 类型：

- 有 `:schema` 的 handler 定义、通过 `(the (Fn ...) $ fn ...)` 标注过的回调、`DomProps` 等 struct 字段里的回调（以及 `create-element` 宏降级的静态 `{}` 字面量 `:on-*` 内联回调）：会通过双向推导或显式签名检查 dispatch 参数、变体名、载荷个数和可证明的载荷类型。例如 `:toggle String` 的载荷写成数字或漏掉载荷时会报错。
- 动态构造的普通 `{}` props map 里内联的回调：无法从 map 字面量值获得期望类型时不会自动检查。需要检查时，把回调提成带 `:schema` 的顶层定义，或用 `(the respo.schema/EventHandler $ fn (e d!) ...)` / `(the (Fn ...) $ fn ...)` 标注。

内联 `(the (Fn …) $ fn …)` 与持久化 `:schema`（`quote $ Fn …`）中都使用类型槽名 `*dispatch-op`（历史代码中的 `fn-type` 仍兼容保留，新代码优先使用双向推导、`:schema` 或 `the`）：

```cirru.no-check
:on-click $ the (Fn respo.schema/RespoEvent (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state))
  fn (e d!)
    d! $ :: :toggle task-id
```

回调放进带类型的字段时（比如 respo-ui 组件的 `:on-click`、`:on-change` 选项），调用点双向推导会自动传入期望类型；若在普通 map 边界需要简写，也可以用
`respo.core/dispatch-fn` 或 `respo.core/event-fn`：

- `respo.core/dispatch-fn` 展开成带类型标注的回调：最后一个参数是 `d!`，类型为
  `Fn *dispatch-op (-> Unit) (:features :io :state)`；前面的参数都是 `Dynamic`；回调自身返回 `Unit` 且带
  `(:features :io :state)`，与 `respo.schema/EventHandler` 以及其他带效果的选项回调兼容，body 的结果被丢弃。
- `respo.core/event-fn` 专用于 `respo.schema/EventHandler`（固定两参 `(e d!)`），把 `e` 精确标注为
  `respo.schema/RespoEvent`，不引入 `Dynamic` 或 `:open :decode`，适合回调内需要读取事件字段的场景。

```cirru.no-check
comp-input text $ Option :some $ InputOptions
  , :on-change $ Option :some $ dispatch-fn (value d!)
    d! $ :: :update task-id value
```

```cirru.no-check
div $ DomProps :on-click $ Option :some $ event-fn (e d!)
  d! $ :: :toggle $ event-value e
```

`d!` 仍然按 Op 检查：传错类型的值、不存在的变体都会报错。`dispatch-fn` 支持 1 到 4 个参数，最后一个参数总被当作 `d!`，
即使 body 不发 op 也要写上；更长参数列表请使用 `(the (Fn ...) $ fn ...)` 或带 `:schema` 的顶层定义。这两个宏都依赖 entry 绑定了 `:dispatch-op`；没绑定时，
带类型的字段会拒绝这个回调。

`test/typed-dispatch.test.mjs` 在 demo 的 entry 上验证正例与反例，可以用
`yarn test-typed-dispatch` 运行。

## 编译器版本

当前模块使用 Calcit CLI 与 `@calcit/procs` `0.42.1` 配对。`0.30.1-alpha.4` 修复了 codegen 线程丢失 entry 类型槽绑定的问题（calcit-lang/calcit#2108，由 #2109 修复）：此前可能出现 `--check-only` 通过而 `calcit js` 报 `E_UNBOUND_TYPE_SLOT`。

迁移调查的过程记录保留在 `history/20261004-dispatch-boundary-probe.md` 等文件中。

安装为模块后，可以通过 CLI 重读本指南：

```bash
calcit docs search 'typed dispatch' --module respo.calcit
calcit docs read type-slots.md --full --module respo.calcit
```
