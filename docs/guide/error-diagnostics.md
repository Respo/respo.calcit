---
title: "错误诊断与调试指南"
scope: "module"
kind: "guide"
category: "tools"
aliases:
  - "error diagnostics"
  - "RespoError"
  - "try-render!"
  - "missing DOM patch target"
  - "debugging"
  - "报错排查"
entry_for:
  - "error diagnostics"
  - "RespoError"
  - "try-render!"
  - "missing DOM patch target"
  - "debugging respo"
---

# 错误诊断与调试指南

Respo 使用名义结构化错误 `respo.schema/RespoError` 与 `Result` 风格接口报告渲染与 DOM patch 异常，确保在开发环境和 Vite 压缩混淆后的生产包中都能快速定位到对应的业务组件与具体根因。

## 结构化错误 `RespoError` 与 `try-render!`

`respo.core/try-render!` 返回 `Result Unit respo.schema/RespoError`，适合希望显式处理渲染错误、上报监控或展示降级界面的应用。原有的 `respo.core/render!` 内部委托给 `try-render!`，并在失败时统一抛出经 `respo.schema/format-respo-error` 格式化后的可读错误。

`RespoError` 包含以下字段：

| 字段 | 类型 | 含义 |
| :--- | :--- | :--- |
| `:kind` | `Tag` | 错误类别（`:missing-patch-target`、`:missing-move-source`、`:missing-move-anchor`、`:missing-mount-target`、`:empty-component-tree`、`:event-handler-error`、`:effect-error`） |
| `:op` | `Tag` | 触发失败的具体操作（如 `:replace-prop`、`:add-style`、`:move-element`、`:render`、`:click`） |
| `:coord` | `List CoordKey` | 组件名与 keyed child key 组成的逻辑路径（由 `format-coord` 格式化为 `comp-a > comp-b > item-1`） |
| `:n-coord` | `List Number` | 对应真实 DOM 的数字子节点下标路径 |
| `:detail` | `String` | 断点的技术细节（如属性名、失败深度、最后有效父 DOM 标签/id/class 与实际子节点数） |
| `:hint` | `String` | 面向业务逻辑的常见排查建议 |

可直接调用 `format-coord` 与 `format-respo-error` 构造和格式化诊断信息：

```cirru
let
    coord $ assert-type ([] :comp-container :comp-list |task-42 :comp-row) (List respo.schema/CoordKey)
    n-coord $ [] 0 2 0
    err $ respo.schema/RespoError :kind :missing-patch-target :op :replace-prop :coord coord :n-coord n-coord :detail "|key=:title; failed at depth 1/3: index 2 out of bounds on <DIV#items.list> (children=1)" :hint "|Check :inner-text/:innerHTML mixed with children or duplicate keys."
    msg $ respo.schema/format-respo-error err
  assert= "|comp-container > comp-list > task-42 > comp-row" $ respo.schema/format-coord coord
  assert "|contains component breadcrumb" $ includes? msg "|component: comp-container > comp-list > task-42 > comp-row"
  assert "|contains parent DOM info" $ includes? msg "|<DIV#items.list> (children=1)"
```

在无挂载目标时，`try-render!` 会返回 `Result :err RespoError` 而不是直接抛异常：

```cirru
let
    make-nil-target $ fn ()
      fn-type $ Fn (-> (JsNullish respo.dom/DomElement)) (:features :js-ffi)
      , nil
    comp $ respo.schema/Component :name :comp-demo :effects ([]) :listeners ([]) :tree None
  match (respo.core/try-render! (make-nil-target) comp (fn (_op) &unit))
    (:ok _) (assert "|expected missing mount target error" false)
    (:err err)
      do
        assert= :missing-mount-target (:kind err)
        assert= :render (:op err)
```

### 失败回滚语义（避免级联雪崩）

`try-rerender-app!` 在应用 DOM patch 失败时，会自动将 `*global-element` 回滚到上一次成功渲染的虚拟树快照，而不会把未成功应用的虚拟树覆盖进去。这样即使单次渲染因外部 DOM 被改动而失败，也不会让后续交互持续失步。

## 如何排查 `missing DOM patch target`

当真实 DOM 与 Respo 虚拟树结构不一致时，会输出类似如下诊断信息：

```text
[Respo] missing DOM patch target
  component: comp-container > comp-list > task-42 > comp-row
  op:        :replace-prop
  n-coord:   ([] 0 2 0)
  detail:    key=:title; failed at depth 1/3: index 2 out of bounds on <DIV#items.list> (children=1)
  hint:      Check if a parent element mixes :inner-text/:innerHTML with children, has duplicate keys, or was mutated outside Respo (defeffect / browser extension / SSR mismatch).
```

排查顺序：

1. **按 `component` 面包屑定位业务组件**：直接找到对应 `defcomp` 与 keyed 列表项（如 `task-42`）。
2. **对照 `detail` 中的父 DOM 节点**：查看该父节点实际 `children` 数量为何少于目标下标（开发模式下还会通过 `console.groupCollapsed` 输出真实 DOM 节点引用，点击即可跳到浏览器 Elements 面板）。
3. **核对四类高频根因**：
   - 在同一元素上同时设置了 `:inner-text` / `:innerHTML` 与子元素（设置文本/HTML 会清空真实 DOM 子节点）；
   - `list->` / `keyed->` 中存在重复 key；
   - `defeffect`、第三方库或浏览器插件直接增删了 Respo 管理的子节点；
   - SSR 服务端输出 HTML 与客户端首次渲染树结构不一致。

## 编译期前置拦截

- **`:inner-text` / `:innerHTML` 与子元素混用**：`respo.core/create-element` 宏（以及基于它的 `div`、`span`、`button`、`p` 等元素宏）会在编译展开阶段检查静态 props 字面量：如果同一元素同时传入非 `nil` 静态字面量 `:inner-text` 或 `:innerHTML` 与子元素，编译阶段就会直接报错并阻止生成有缺陷的代码。显式传入 `:inner-text nil` 或动态条件表达式则正常放行。
- **Props 类型约束（拦截误传 `Element` / `Component`）**：`keyed->`、`create-keyed-element`、`list->`、`create-list-element`、`data-list->`、`create-element-list` 与 `hr` 对 props 参数要求 `:where (PropsInput Emptyable)`（`Map` 与 `respo.schema/DomProps` 均满足 `Emptyable`）。误把 `(div ({} ...))` 或组件实例传给 props 位置（例如 `keyed-> (div ({} ...)) pairs`）会在 `--check-only` 预处理阶段直接报 `E_GENERIC_WHERE_BOUND_MISMATCH`，而无需等到运行期才在 `normalize-dom-props` 暴露。

## 首次挂载容器的内联样式提示（开发模式）

首次调用 `render!` / `try-render!` 挂载应用时，`activate-instance!` 会清空挂载容器（例如 `#app`）的 `innerHTML`，但不会清除容器节点自身携带的属性。如果入口 HTML 为了启动占位（boot splash / loading placeholder）在 `#app` 上写了 `style="padding:24px;text-align:center"`，挂载后该样式仍会保留并影响应用布局。

开发模式（`dev?`）下，首次挂载检测到挂载容器带有非空内联 `style` 属性时，会通过 `console.warn` 输出明确提示（不自动修改或清除容器样式，避免破坏刻意设置的用户样式）。建议把启动占位样式放到 `#app` 内部的子节点上，或在调用 `render!` 前显式清理。

## 开发模式与生产环境的性能边界

- **热路径（正常渲染、diff 与 patch）**：生产模式（`not dev?`）下零额外字符串格式化、零额外 DOM 读取、零额外对象分配，不增加 `apply-dom-changes` 和 keyed moves 的常态开销。
- **开发模式（`dev?`）**：在 diff 阶段主动提示动态混用 `:inner-text`/`:innerHTML` 与子元素、打印带组件路径与具体 key 的重复 key 错误；patch 失败时额外输出可点击的父 DOM 节点分组日志。
- **冷路径（真正发生异常时）**：即使在生产压缩包中，DOM patch 失败、空组件树与 DOM 事件回调异常仍会构造并输出包含组件面包屑、操作名与父节点信息的诊断摘要。

## 限制

- `try-render!` 捕获的是 Respo 框架自身的可预期 DOM patch / 挂载错误；用户组件渲染函数、`defeffect` 或 ref 回调内主动抛出的 JS 异常仍保持原错误对象与堆栈向上抛出，以便配合 `error-boundary` 与浏览器调试器使用。
