---
title: "Respo Beginner Guide"
scope: "module"
kind: "guide"
category: "intro"
aliases:
  - "beginner guide"
  - "getting started"
  - "quick start"
entry_for:
  - "start respo"
  - "learn respo"
---

## Respo Beginner Guide

**📚 Documentation Index**

- [← Back to README](../README.md)
- [🤖 Respo-Agent Guide](Respo-Agent.md) - For LLM development
- [API Overview](api.md)
- [Guide Topics](guide/)
- [CLI Tools Reference](../Agents.md)

Want to explore by yourself?

- Minimal App <https://github.com/Respo/minimal-respo>
- Examples <https://github.com/Respo/respo-examples>
- Complicated editor in Respo <https://github.com/Cirru/calcit-editor>

### What is Respo?

Respo is a virtual DOM library like React, built with Calcit-js to embrace functional programming.

### Before start

Besides experiences on Web apps, you also need to know:

- Calcit-js <http://calcit-lang.org>

### Component definition

Components are defined with a macro called `defcomp`:

```cirru.no-check
defcomp comp-space (w h)
  div $ {}
    :style $ {}
```

where `div` is a macro for creating virtual element for `<div>`.

The full code looks like:

```cirru.no-run
; ns respo.comp.space
  :require
    respo.core :refer $ defcomp div

let
    style-space $ {}
      :width "|1px"
      :display "|inline-block"
      :height "|1px"
    compute $ the (Fn (Option String) String (-> (Map Tag String)))
      fn (w h)
        match w
          (:some width) (assoc style-space :width width)
          (:none) (assoc style-space :height h)
    comp-space $ the (Fn (Option String) String (-> respo.schema/Element))
      fn (w h)
        respo.core/div $ {}
          :style (compute w h)
  , comp-space
```

Internally, `defcomp` will expand the expression to:

```
defn comp-space (w h)
  merge respo.schema/component
    {}
      :args (list w h)
      :name :comp-space
      :render $ fn (w h)
        div $ {}
          :style (compute w h)
```

So `comp-space` is a function:

```cirru.no-check
comp-space nil 16
```

DOM properties are divided into `style` `on`(events) and attributes. Specify them in HashMaps or nothing:

```cirru.no-check
input
  {}
    :style $ {}
      :color "|grey"
    ; a function for each event, will explain later
    :on-input $ on-text-statecursor
    ; attributes
    :placeholder "|A name"
```

### Short hands

`<>` is a macro, like alias:

```cirru.no-check
<> text style
```

expands to

```cirru.no-check
span $ {}
  :inner-text text
  :style style
```

Being a multiple arity macro, it also supports:

```cirru.no-check
<> text
```

`=<` is an alias for `comp-space`, just use it like that:

```cirru.no-check
=< 8 nil
; (comp-space 8 nil)
```

For pixel gaps, `space-x` and `space-y` from `respo.comp.space` take a single Number, so the direction is explicit and the size is type checked. They render the same element as `=<`, as their own components:

```cirru.no-check
space-x 8
; (=< 8 nil)
space-y 16
; (=< nil 16)
```

Keep `=<` or `comp-space` for other CSS length values such as strings.

### States

A component can also be created with states, it also need a `cursor` for updating states:

```cirru.no-check
defcomp comp-demo (states
  let
      ; "passing togather with states"
      cursor (:cursor states)
      ; "setting initial state with `(or nil |)`"
      state (or (:data states) {:text "|"})]
    input $ {}
      :value (:text state)
      :on-input $ fn (e dispatch!)
        ; will update component state(saved in global store)
        dispatch! $ :: :states cursor (assoc state :text (:value e)))
```

`(dispatch! (:: :states cursor new-state))` updates state of current component. The `:states` variant must be declared in the entry's `Op`, and the `updater` function handles it.

Component states are not saved inside components, but as a tree in the store. Suppose store is:

```cirru
{}
  :states $ {}
```

Use `respo.core/>>` to specify a new branch of the state tree:

```cirru.no-check
comp-demo (>> states :demo)
```

Then the state of `comp-demo` would be in global store:

```cirru
{}
  :states $ {}
    :cursor $ []
    :data $ {}
    :demo $ {}
      :data $ {}
```

Actually it is still `{:states {}}`. A missing branch is absence in the deep
state tree; component code should supply an initial state rather than pass a
missing value into typed application logic.

For a state tree keyed by `respo.schema/CoordKey`, use
`respo.cursor/update-state-map` to preserve the root Map type. Keep the
application Store nominal so the compiler can check its `:states` field:

```cirru.no-check
defstruct Store $ :states $ Map respo.schema/CoordKey Dynamic

defref *store $ %{} Store (:states $ {})

defn updater (store op op-id)
  match op
    (:states cursor new-state)
      assoc store :states $ respo.cursor/update-state-map (:states store) cursor new-state
    _ store
```

For paths whose later segments can also be other EDN keys (for example a
Boolean key), `respo.cursor/update-state-map-path` accepts a generic path while
keeping the root `Map<CoordKey, Dynamic>`. It checks that the first segment is
a `CoordKey` and rejects other root keys; later segments retain the legacy
`update-state-tree` behavior. An empty path updates the root `:data`.

`update-state-tree` still accepts legacy roots, including nil.
The older `update-states*` helpers accept Map stores for compatibility.

### Render to the DOM

In order to render, you need to define `store` and `states`.
Use Atoms here since they are the data sources that change over time:

```cirru.no-check
defref *store $ {}
  :states $ {}

defn id! () (.!valueOf (new js/Date))

defn dispatch! (op)
  let
      op-id $ id!
      new-store (updater @*store op op-id)
    reset! *store new-store

def mount-target (js/document.querySelector "|#app")

defn render-app! ()
  let
      app (comp-container @*store)
    render! mount-target app dispatch!
```

Note that you need to define `dispatch!` function by yourself.

### Adding effects

To define effects, use `defeffect`:

```cirru.no-check
defeffect effect-a (x y) (action el at-place?)
  println "|action" action el
```

A vector is required to add effects into component:

```cirru.no-check
defcomp comp-a (a b)
  []
    effect-a a b
    div $ {}
```

Effects will be called multiple during moumting, updating and unmounting with different `action` value.
Users need to detect and insert effects by need.

Effects can be shared across component, it's just a piece of data.
Dispatching actions is not allowed inside effects, which is unlike React.

### Rerender on updates

Render immediately on page load, then coalesce store changes in a microtask.
Import `make-render-scheduler` from `respo.core`. The callback reads `@*store`
when it runs, so several dispatches in one tick produce one render of the newest state:

```cirru.no-check
defref *render-generation 0

defn watch-render! ()
  swap! *render-generation inc
  let
      generation @*render-generation
      schedule! $ make-render-scheduler
        fn ()
          when (= generation @*render-generation) (render-app!)
          , &unit
        %:: Option :none
    add-watch! *store :rerender $ fn (_current _previous) (schedule!)

defn main! ()
  render-app!
  watch-render!

set! (.-onload js/window) main!
```

To cooperate with hot swapping:

```cirru.no-check
defn reload! ()
  remove-watch! *store :rerender
  clear-cache!
  render-app!
  watch-render!
```

Notice that `clear-cache!` is from `respo.core` and it clears component caches after code updated.
Caching is a mechanism to speed up virtual DOM rendering. It's invalidated after code changes.
`add-watch!` replaces the watch registered under the same key. The generation guard
also skips callbacks queued by the previous registration during hot swapping.

`render!` and `render-with!` remain synchronous. A scheduled watch updates the DOM
after the current call stack; use the following watch when callers or tests need
to read the updated DOM immediately after `dispatch!`:

```cirru.no-check
add-watch! *store :rerender $ fn (_current _previous) (render-app!)
```

For scheduled integration tests, await the queued microtask before checking the DOM.
For deterministic scheduler tests, pass `Option :some enqueue!` and run the captured
callback explicitly. See [the scheduler API](api.md#make-render-scheduler).

### Handling events

To make state update, you need to pass a function to `:on-input` field.
This function will be called with parameters of `event`(wrapped in `:original-event` of `e`), `dispatch!`(function we defined before). And you also need a cursor:

```cirru.no-check
input $ {}
  :value (:text task)
  :style style-input
  :on-input $ fn (e dispatch!)
    dispatch! $ :: :states cursor (:value e)
```

To handle a global action, call `dispatch!` with one Op tuple carrying the action type and its parameter:

```cirru.no-check
div
  {}
    :style style-button
    :on-click $ fn (e dispatch!)
      dispatch! $ :: :remove (:id (:task props))
  <> "|Remove"
```

`dispatch!` will cause a change in `*store`. Also note previously `:on` was `:event`.

### Composing component

Reusing components is easy. They are wrapped functions that return components:

```cirru.no-check
div
  {}
    :style style-task
  comp-debug task $ {}
    :left "|160px"
  button $ {}
    :style (style-done (:done task))
  =< 8 nil
  input $ {}
    :value (:text task)
    :style style-input
    :on-input (on-text-change props state)
  =< 8 nil
  div
    {}
      :style style-time
    span $ {}
      :inner-text (:time state)
      :style style-time
```

### Others

Find working examples:

- Minimal app <https://github.com/Respo/minimal-respo>
- Wanderlist <https://github.com/Memkits/wanderlist>

Find me on [Twitter](https://twitter.com/jiyinyiyong) if you got interested.
