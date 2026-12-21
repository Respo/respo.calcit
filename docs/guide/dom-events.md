---
title: "DOM events"
scope: "module"
kind: "guide"
category: "ecosystem"
aliases:
  - "dom events"
  - "event handling"
entry_for:
  - "input events"
  - "event props"
---

## DOM events

**📚 Documentation Index**

- [← Back to README](../../README.md)
- [Beginner Guide](../beginner-guide.md)
- [API Reference](../api.md)
- [All Guides](./): [Why Respo](./why-respo.md) | [Base Components](./base-components.md) | [Virtual DOM](./virtual-dom.md) | [Component States](./component-states.md)

输入事件处理示例：

```cirru.no-check
input $ {}
  :on-input $ fn (e dispatch!)
    println $ event-value e
```

`e` 是 `respo.schema/RespoEvent` struct，包含事件类型、表单字段和原生事件。`:type` 是 Tag，
例如 `:input`；未单独识别的事件（例如 paste）也转成 Tag（`:paste`），并在 `:msg` 里说明。

### 回调类型

回调合同是 `respo.schema/EventHandler`：第一个参数为 `respo.schema/RespoEvent`，
第二个参数为单参数应用级 dispatch 函数 `Fn *dispatch-op (-> Unit) (:features :io :state)`。
用 `(:value e)` 这样的字段访问读取，字段名会被检查；与当前事件无关的字段（例如 click 事件的 `:key`）为 nil。
没写类型的回调里 `get e :value` 仍然可用，返回 Option。内联回调推荐使用 `respo.core/event-fn`
（将首个参数静态约束为 `RespoEvent`）或 `respo.core/dispatch-fn`。

- **受检边界（`DomProps`）**：`DomProps` 的 `:on-*` 字段（`Option EventHandler`）与 `:on` Map 的值都按 `EventHandler` 静态检查。把事件参数标成 `Map Tag Dynamic`、回调参数个数不符，或仍沿用旧版双参数 `d! cursor state` 的回调，在 `DomProps` 入口都会在预处理阶段被拒绝。
- **开放兼容边界（普通 `{}` props Map）**：普通 props Map（`{} (:on-input …)`）的值是开放类型，Respo 只在运行时检查它是否为函数，不校验参数类型或派发 arity。迁移项目时不要仅凭 `calcit fix --workflow strict` 通过就假定普通 `{}` props Map 内的回调签名或变参测试替身已完成校验；需要编译期保障时应切换到 `DomProps` 并配合 `event-fn` / `dispatch-fn` 与单具名 `Op :states`。

### 读取常用字段

`respo.core` 提供三个读取函数，返回有类型的值，字段缺失或类型不符时直接报错，
错误信息带上字段名和事件类型：

| 函数 | 返回 | 适用事件 |
| --- | --- | --- |
| `event-value` | `String` | `:input` / `:change` 的 `:value` |
| `event-checked?` | `Bool` | checkbox / radio 的 `:checked` |
| `keyboard-info` | `respo.schema/KeyboardInfo` | `:keydown` / `:keyup` / `:keypress` |

```cirru
ns app.demo $ :require
  respo.core :refer $ event-value event-checked? keyboard-info

let
    input-event $ {} (:type :input) (:value |draft) (:checked false)
    key-event $ {} (:type :keydown) (:key |Enter) (:code |Enter) (:ctrl? true) (:meta? false) (:alt? false) (:shift? false)
    info $ keyboard-info key-event
  assert= |draft $ event-value input-event
  assert= false $ event-checked? input-event
  assert= |Enter $ :key info
  assert= true $ :ctrl? info
```

`(:value e)` 的类型是开放的 `Dynamic`（自定义元素的 value 可以是任意宿主值），
这些函数在边界检查类型并返回精确值。它们也接受普通 Map，方便测试里直接构造事件。

```cirru.no-check
; ns app.demo

let
    e $ {}
      :type :input
      :value |draft
      :checked false
      :original-event nil
  :type e
```

### 原生事件的类型边界

框架通过 `respo.util.format/event->edn` 转换事件，`:original-event` 与
`:event` 都保留同一个原生对象。读取事件类型使用 `respo.dom/DomEvent`；
input / change 的 target 使用该接口已经声明的
`JsNullish<DomElement>`，不需要再次强转事件。

`input-event-value` 与 `input-event-checked?` 将 target 转为 Option 后读取
原宿主字段。null 或 undefined target 会抛出各 helper 原有的
`event-has-no-target` 错误，空字符串和 `false` 保持原值。value 仍是开放类型，
这里没有添加字段校验、类型转换或默认值。

键盘分支使用 `DomKeyboardEvent` 描述 key、code 和修饰键等宿主字段；
这一真实事件种类边界的转换仍保留。应用读写额外的原生字段时，也应在
自己的浏览器边界声明相应合同。可查询当前实现与签名：

```bash
calcit query def 'respo.util.format/event->edn'
calcit query def 'respo.util.format/input-event-checked?'
calcit query def respo.dom/DomEvent
```

默认通过元素的 `on*` 属性绑定事件，Respo 在交付事件后调用 `stopPropagation`。
浏览器默认行为保持启用；没有配置事件的应用沿用原有行为。

<a id="mount-time-event-configuration"></a>

### 挂载前配置事件

在首次 `render!`、`render-with!` 或 `realize-ssr!` 前调用
`respo.core/configure-events!`，参数为 `respo.schema/EventConfig`：

```cirru
respo.core/configure-events! $ respo.schema/EventConfig :stop-propagation? false
  , :listener-mode $ respo.schema/ListenerMode :add-event-listener
```

| 选项 | 默认值 | 行为 |
| --- | --- | --- |
| `:stop-propagation?` | `true` | 设为 `false` 时允许冒泡到祖先和 document，应用处理器仍可自行阻止传播。 |
| `:listener-mode` | `ListenerMode :property` | `ListenerMode :add-event-listener` 注册独立原生监听器，保留用户的 `on*` 属性。 |

document 级的外部点击检测等集成可使用 `:stop-propagation? false`；此时 Respo
祖先节点的处理器也会接收冒泡事件。其他代码需要在同一节点处理事件时，可选择
`:add-event-listener`。Respo 更新和移除时只处理自己注册的回调，用户属性处理器和
其他原生监听器继续工作。SSR 接管也使用相同配置，并在独立模式下保留原有属性处理器。

挂载后配置固定，再次调用会抛出 `[Respo/configure-events!]-configure-before-mount`。
热更新保留初始配置：应在启动时、首次渲染前配置，不要放入 reload 回调。
处理单个事件时仍可对 `:original-event` 调用 `preventDefault` 或 `stopPropagation`。

`DomProps` 的 `:on-paste` 与其他事件字段一样，类型是 `Option EventHandler`；普通 props Map 里直接写回调：

```cirru.no-check
respo.core/textarea $ respo.schema/DomProps
  :on-paste $ Some $ respo.core/event-fn (_event _dispatch!) &unit
```

Paste 沿用通用事件转换：`:type` 是 Tag `:paste`，`:msg` 说明这是未单独识别的事件，
`:original-event` 和 `:event` 均保留原生事件。剪贴板数据从浏览器边界的 `clipboardData` 读取。
默认阻止传播，但保留浏览器粘贴行为；应用需要覆盖默认行为时，对原生事件调用
`preventDefault`。移除 `:on-paste` 会按照配置的监听模式移除 Respo 处理器。

同一位置在 `defcomp` 组件与普通元素之间切换时，Respo 会刷新结果子树的事件
坐标。根节点与后代事件均解析当前处理器，包括复用未变化虚拟节点的后代。
移除事件 prop 仍会移除对应 DOM 处理器。
