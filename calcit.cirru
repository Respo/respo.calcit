
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |respo
  :entries $ {} $ :default
    {} (:init-fn 'respo.main/main!) (:reload-fn 'respo.main/reload!) (:target :browser)
      :feature-policy $ {} (:io :warn) (:state :warn)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'respo.app.schema/Op
  :files $ {}
    'respo.app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :states store
                tasks $ :tasks store
              div
                {} (; :class-name highlight-defcomp) (:class-name style-global)
                comp-todolist states tasks
                div
                  {} $ :style style-states
                  <> $ str "|states: " $ to-lispy-string states
          :schema $ quote $ Fn respo.app.schema/Store (-> respo.schema/Component) (:features :io :state)
        'style-global $ %{} 'CodeEntry
          :code $ quote $ defstyle style-global
            {}
              |& $ {} $ :font-family |Avenir,Verdana
              |& $ {} ('contained "|@media only screen and (max-width: 600px)")
                :background-color $ hsl 0 0 90
          :schema $ quote String
        'style-states $ %{} 'CodeEntry
          :code $ quote $ def style-states
            {} $ :padding 8
          :schema $ quote $ Map Tag Number
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.comp.container $ :require
          respo.core :refer $ defcomp div span <> >> a
          respo.util.format :refer $ hsl
          respo.css :refer $ defstyle
          respo.app.comp.todolist :refer $ comp-todolist
          respo.comp.space :refer $ space-x
          respo.comp.inspect :refer $ highlight-defcomp
    'respo.app.comp.task $ %{} 'FileEntry
      :defs $ {}
        'comp-task $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-task (states task)
            let
                cursor $ state-cursor states
                state $ pick-state states 'String |
                task-id $ :id task
                task-text $ :text task
                done? $ :done? task
              [] (effect-log task)
                div
                  {} $ :class-name style-task
                  comp-inspect |Task task $ {} $ :left 200
                  button $ {}
                    :class-name $ respo.schema/state-value style-done
                    :style $ respo.schema/state-value $ {}
                      :background-color $ if done? (hsl 200 20 80) (hsl 200 80 70)
                    :on-click $ respo.schema/state-value $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ Op :toggle task-id
                  space-x 8
                  input $ {}
                    :value $ respo.schema/state-value task-text
                    :class-name $ respo.schema/state-value widget/style-input
                    :on-input $ respo.schema/state-value $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ Op :update task-id $ event-value e
                  space-x 8
                  input $ {}
                    :value $ respo.schema/state-value state
                    :class-name $ respo.schema/state-value widget/style-input
                    :on-input $ respo.schema/state-value $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ Op :states cursor $ event-value e
                  space-x 8
                  div
                    {}
                      :class-name $ respo.schema/state-value widget/style-button
                      :on-click $ respo.schema/state-value $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ Op :remove task-id
                    <> |Remove
                  space-x 8
                  div
                    assert-type ({}) (Map Tag respo.schema/StateValue)
                    <> $ str state
          :schema $ quote $ Fn respo.schema/States respo.app.schema/Task (-> respo.schema/Component)
        'effect-log $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-log (task) (action parent at-place?) (; js/console.log "|Task effect" action at-place?)
            match action
              :mount $ let
                  x0 $ js/Math.random
                , &unit
              :update &unit
              :unmount &unit
              _ &unit
            , &unit
          :schema $ quote $ Fn respo.app.schema/Task (-> respo.schema/Effect) (:features :js-ffi)
        'style-done $ %{} 'CodeEntry
          :code $ quote $ defstyle style-done
            {} $ :& $ {} (:width 32) (:height 32) (:outline :none) (:border :none) (:vertical-align :middle) (:cursor :pointer)
          :schema $ quote String
        'style-task $ %{} 'CodeEntry
          :code $ quote $ defstyle style-task
            {} $ |& $ {} (:display :flex) (:padding "|4px 0px")
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.comp.task $ :require
          respo.core :refer $ defcomp div input span button <> defeffect pick-state state-cursor event-value
          respo.util.format :refer $ hsl
          respo.comp.space :refer $ space-x
          respo.comp.inspect :refer $ comp-inspect
          respo.app.style.widget :as widget
          respo.css :refer $ defstyle
          respo.app.schema :refer $ Op
    'respo.app.comp.todolist $ %{} 'FileEntry
      :defs $ {}
        'comp-todolist $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-todolist (states tasks)
            let
                slot $ use-state states respo.app.schema/TodoState $ respo.app.schema/TodoState :draft | :locked? false :message "|Press Ctrl+M to change message"
                cursor $ .cursor slot
                state $ .get slot
                draft $ :draft state
                locked? $ :locked? state
                message $ :message state
              [] (on-keydown cursor state) (effect-focus |#draft-input)
                div
                  {} (:class-name style-todo-root) (:data-name |todolist)
                  comp-inspect |States state $ {} $ :left |80px
                  div
                    {} $ :style style-panel
                    input $ {}
                      :placeholder $ respo.schema/state-value |Text
                      :id $ respo.schema/state-value |draft-input
                      :value $ respo.schema/state-value draft
                      :class-name $ respo.schema/state-value widget/style-input
                      :style $ respo.schema/state-value $ {}
                        :width $ &max 200 $ + 24 (text-width draft 16 |BlinkMacSystemFont)
                      :on-input $ respo.schema/state-value $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ Op :states-merge cursor state $ {}
                          :draft $ event-value e
                      :on-focus $ respo.schema/state-value on-focus
                    space-x 8
                    span
                      {}
                        :class-name $ respo.schema/state-value widget/style-button
                        :on-click $ respo.schema/state-value $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn Op (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ Op :add draft
                          d! $ Op :states cursor $ .assoc state :draft |
                      span $ {}
                        :on-click $ respo.schema/state-value $ assert-type None (Option respo.schema/StateValue)
                        :inner-text $ respo.schema/state-value |Add
                    space-x 8
                    span $ {}
                      :inner-text $ respo.schema/state-value |Clear
                      :class-name $ respo.schema/state-value widget/style-button
                      :on-click $ respo.schema/state-value $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ Op :clear
                    space-x 8
                    div
                      assert-type ({}) (Map Tag respo.schema/StateValue)
                      div
                        {}
                          :class-name $ respo.schema/state-value widget/style-button
                          :on-click $ respo.schema/state-value on-test
                        <> "|heavy tasks" style-bold!
                  respo.core/keyed->
                    {}
                      :class-name $ respo.schema/state-value |task-list
                      :style $ respo.schema/state-value style-list
                    map (reverse tasks)
                      fn (task)
                        let
                            task-id $ :id task
                          respo.core/keyed-component task-id $ memo-comp-by task-id comp-task (>> states task-id) task
                  let
                      toolbar-node $ if
                        > (count tasks) 0
                        Some $ div
                          {}
                            :spell-check $ respo.schema/state-value true
                            :class-name $ respo.schema/state-value style-toolbar
                          div
                            {}
                              :class-name $ respo.schema/state-value widget/style-button
                              :on-click $ if (not locked?)
                                respo.schema/state-value $ Some $ fn (e d!)
                                  fn-type $ Fn respo.schema/RespoEvent
                                    Fn Op (-> Unit) (:features :io :state)
                                    -> Unit
                                    :features :io :state
                                  d! $ Op :clear
                                respo.schema/state-value $ assert-type None $ Option respo.schema/StateValue
                            <> |Clear2
                          space-x 8
                          div
                            {}
                              :class-name $ respo.schema/state-value widget/style-button
                              :on-click $ respo.schema/state-value $ fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn Op (-> Unit) (:features :io :state)
                                  -> Unit
                                  :features :io :state
                                d! $ Op :states cursor $ .assoc state :locked?
                                  not $ :locked? state
                            <> (str-spaced |Lock? locked?)
                              {} $ :font-size 13
                          space-x 8
                          comp-wrap $ comp-zero
                        , None
                    , toolbar-node
                  comp-inspect |Tasks tasks $ {} (:left 500) (:top 20)
                  div
                    {} $ :style $ assert-type
                      {} (:padding |8px) (:font-size 12) (:color |#999) (:margin-top |16px)
                      Map Tag respo.schema/CssValue
                    <> message
          :schema $ quote $ Fn respo.schema/States (List respo.app.schema/Task) (-> respo.schema/Component) (:features :io :state)
        'effect-focus $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-focus (pattern) (action parent at-place?)
            when (= action :mount)
              match (query-selector pattern)
                (:none) &unit
                (:some target) (.select! target)
            , &unit
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :js-ffi)
        'number-order $ %{} 'CodeEntry
          :code $ quote $ defn number-order (a b)
            if (&< a b) -1 $ if (&> a b) 1 0
          :schema $ quote $ Fn Number Number (-> Number)
        'on-focus $ %{} 'CodeEntry
          :code $ quote $ defn on-focus (e dispatch!) (println "|Just focused~") &unit
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn Op $ -> Unit
            -> Unit
            :features :io
        'on-keydown $ %{} 'CodeEntry
          :doc "|Creates a keyboard listener for Ctrl+M shortcut. This function demonstrates how to create component-local listeners that can access component state through closures. Returns a RespoListener that updates the message state when Ctrl+M is pressed."
          :code $ quote $ defn on-keydown (cursor state)
            respo.schema/RespoListener :name :on-keydown :handler $ fn (event dispatch!)
              match (any:downcast event respo.app.schema/KeydownPayload)
                (:some payload)
                  if
                    and
                      &= |m $ .unwrap-or (:key payload) |
                      identical? true $ .unwrap-or (:ctrl payload) false
                    do
                      dispatch! $ Op :states cursor $ .assoc state :message "|Message changed by Ctrl+M!"
                      js/window.setTimeout
                        fn ()
                          dispatch! $ Op :states cursor $ .assoc state :message "|Press Ctrl+M to change message"
                          , &unit
                        , 2000
                      , &unit
                    , &unit
                (:none) &unit
          :examples $ [] $ quote
            on-keydown ([]) (respo.app.schema/TodoState :draft | :locked? false :message |ready)
          :schema $ quote $ Fn (List respo.schema/CoordKey) respo.app.schema/TodoState (-> respo.schema/RespoListener) (:features :io :js-ffi :state)
        'on-test $ %{} 'CodeEntry
          :code $ quote $ defn on-test (e dispatch!) (println "|trigger test!")
            try-test! dispatch! $ []
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn Op $ -> Unit
            -> Unit
            :features :io
        'style-bold! $ %{} 'CodeEntry
          :code $ quote $ defstyle style-bold!
            {} $ |& $ {} (:font-weight "|bold !important")
          :schema $ quote String
        'style-list $ %{} 'CodeEntry
          :code $ quote $ def style-list
            {} (:color :black)
              :background-color $ hsl 120 20 98
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-panel $ %{} 'CodeEntry
          :code $ quote $ def style-panel
            {} (:display :flex) (:margin-bottom 4)
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-todo-root $ %{} 'CodeEntry
          :code $ quote $ defstyle style-todo-root
            {} $ |& $ {} (:color :black)
              :background-color $ hsl 120 20 98
              :line-height |24px
              |font-size 16
              :padding 10
              :font-family "|\"微软雅黑\", Verdana"
          :schema $ quote String
        'style-toolbar $ %{} 'CodeEntry
          :code $ quote $ defstyle style-toolbar
            {} $ |& $ {} (:display :flex) (:flex-direction :row) (:justify-content :start) (:padding "|4px 0") (:white-space :nowrap)
          :schema $ quote String
        'try-test! $ %{} 'CodeEntry
          :code $ quote $ defn try-test! (dispatch! acc)
            let
                started $ shared/now-ms
              dispatch! $ Op :clear
              loop
                  x 20
                dispatch! $ Op :add |empty
                if (> x 0)
                  recur $ dec x
                  , &unit
              loop
                  x 20
                dispatch! $ Op :hit-first $ str (js/Math.random)
                if (> x 0)
                  recur $ dec x
                  , &unit
              dispatch! $ Op :clear
              loop
                  x 10
                dispatch! $ Op :add "|only 10 items"
                if (> x 0)
                  recur $ dec x
                  , &unit
              shared/queue-microtask! $ fn ()
                let
                    cost $ - (shared/now-ms) started
                  if
                    < (count acc) 40
                    do
                      js/setTimeout
                        fn ()
                          try-test! dispatch! $ conj acc cost
                          , &unit
                        , 0
                      , &unit
                    println |result: $ sort acc number-order
                , &unit
          :schema $ quote $ Fn
            Fn Op $ -> Unit
            List Number
            -> Unit
            :features :io :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.comp.todolist $ :require
          respo.core :refer $ defcomp div span input <> defeffect >> a memo-comp-by pick-state state-cursor event-value
          respo.util.format :refer $ hsl
          respo.app.comp.task :refer $ comp-task
          respo.comp.space :refer $ space-x
          respo.comp.inspect :refer $ comp-inspect
          respo.app.comp.zero :refer $ comp-zero
          respo.app.comp.wrap :refer $ comp-wrap
          respo.util.dom :refer $ text-width
          respo.app.style.widget :as widget
          respo.css :refer $ defstyle
          respo.app.schema :refer $ Op
          respo.ffi.browser :refer $ query-selector
          js-ffi.shared :as shared
          respo.hooks :refer $ use-state
    'respo.app.comp.wrap $ %{} 'FileEntry
      :defs $ {} $ 'comp-wrap
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-wrap (x)
            div ({}) x
          :schema $ quote $ Fn respo.schema/Component (-> respo.schema/Component)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.comp.wrap $ :require
          respo.core :refer $ defcomp div
    'respo.app.comp.zero $ %{} 'FileEntry
      :defs $ {} $ 'comp-zero
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-zero ()
            div $ {} $ :inner-text 0
          :schema $ quote $ Fn (-> respo.schema/Component)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.comp.zero $ :require
          respo.core :refer $ defcomp div
    'respo.app.core $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :doc "|Global state storage Ref for the Respo application.\n\nThis is a Ref containing all application state data, initialized with the structure defined by schema/store.\nIn Respo applications, all component states are stored in this global store and updated through the dispatch mechanism."
          :code $ quote $ defref *store schema/store
          :schema $ quote $ Ref schema/Store
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            if dev?
              do (js/console.log op) &unit
              , &unit
            let
                store $ updater @*store op $ generate-id!
              reset! *store store
              notify-render-watch!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'handle-ssr! $ %{} 'CodeEntry
          :code $ quote $ defn handle-ssr! (mount-target)
            realize-ssr! mount-target (comp-container @*store) dispatch!
          :schema $ quote $ Fn respo.dom/DomElement (-> Unit) (:features :io :state)
        'new-fn $ %{} 'CodeEntry
          :code $ quote $ defn new-fn () (println |hello) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! (mount-target)
            render-with! mount-target
              fn () $ comp-container @*store
              , dispatch!
          :schema $ quote $ Fn (JsNullish respo.dom/DomElement) (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.core $ :require
          respo.app.comp.container :refer $ comp-container
          respo.core :refer $ render-with! realize-ssr!
          respo.schema :refer $ dev?
          respo.app.schema :as schema
          respo.app.updater :refer $ updater
          respo.app.scheduler :refer $ notify-render-watch!
    'respo.app.scheduler $ %{} 'FileEntry
      :defs $ {}
        '*render-schedule-fn $ %{} 'CodeEntry
          :doc "|Active render scheduler callback invoked explicitly after store updates."
          :code $ quote $ defref *render-schedule-fn None
          :schema $ quote $ Ref
            Option $ Fn $ -> Unit
        '*render-watch-active? $ %{} 'CodeEntry
          :doc "|Whether the demo scheduler owns the rerender registration."
          :code $ quote $ defref *render-watch-active? false
          :schema $ quote $ Ref Bool
          :tags $ #{} :internal
        '*render-watch-generation $ %{} 'CodeEntry
          :code $ quote $ defref *render-watch-generation 0
          :schema $ quote $ Ref Number
        'notify-render-watch! $ %{} 'CodeEntry
          :doc "|Notify the active render scheduler after a store state update."
          :code $ quote $ defn notify-render-watch! ()
            match @*render-schedule-fn
              (:some schedule!) (schedule!)
              (:none) &unit
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'stop-render-watch! $ %{} 'CodeEntry
          :doc "|Invalidate queued render callbacks and remove the demo-owned watcher when active. Safe before installation and after repeated stops."
          :code $ quote $ defn stop-render-watch! () (swap! *render-watch-generation inc)
            when @*render-watch-active? (reset! *render-schedule-fn None) (reset! *render-watch-active? false)
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
          :tags $ #{} :internal
        'watch-render! $ %{} 'CodeEntry
          :doc "|Install the demo store watch with one scheduler per registration. Read application state when the render callback runs; replacing the watch invalidates pending callbacks from the previous registration. Pass Option:none for queueMicrotask or Option:some enqueue! for deterministic tests."
          :code $ quote $ defn watch-render! (render! enqueue-option) (stop-render-watch!)
            let
                generation @*render-watch-generation
                schedule! $ make-render-scheduler
                  fn ()
                    when (= generation @*render-watch-generation) (render!)
                    , &unit
                  , enqueue-option
              reset! *render-schedule-fn $ Some schedule!
            reset! *render-watch-active? true
            , &unit
          :schema $ quote $ Fn
            Fn $ -> Unit
            Option $ Fn
              Fn $ -> Unit
              -> Unit
            -> Unit
            :features :js-ffi :state
          :tags $ #{} :internal
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.scheduler $ :require
          respo.core :refer $ make-render-scheduler
    'respo.app.schema $ %{} 'FileEntry
      :defs $ {}
        'AppDensity $ %{} 'CodeEntry
          :code $ quote $ defunion AppDensity String Number
          :schema $ quote UnionDef
          :tags $ #{} :internal
        'AppState $ %{} 'CodeEntry
          :code $ quote $ defunion AppState respo.app.schema/TodoState respo.schema/StateValue
          :schema $ quote UnionDef
        'CursorAppDensityTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorAppDensityTestState (:density respo.app.schema/AppDensity)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'CursorNominalMode $ %{} 'CodeEntry
          :code $ quote $ defenum CursorNominalMode (:alpha) (:beta)
          :schema $ quote EnumDef
          :tags $ #{} :internal
        'CursorNominalPeer $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorNominalPeer (:label String)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'KeydownPayload $ %{} 'CodeEntry
          :code $ quote $ defstruct KeydownPayload
            :key $ Option String
            :ctrl $ Option Bool
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.app.schema/AppState
            :states-kv (List respo.schema/CoordKey) respo.schema/StateValue respo.schema/StateValue
            :states-merge (List respo.schema/CoordKey) respo.app.schema/TodoState respo.schema/StateValue
            :add String
            :remove String
            :clear
            :update String String
            :hit-first String
            :toggle String
          :schema $ quote EnumDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :tasks $ List respo.app.schema/Task
            :states respo.schema/States
            :cursor $ List respo.schema/CoordKey
          :schema $ quote StructDef
        'Task $ %{} 'CodeEntry
          :code $ quote $ defstruct Task (:id String) (:text String) (:done? Bool)
          :schema $ quote StructDef
        'TodoState $ %{} 'CodeEntry
          :code $ quote $ defstruct TodoState (:draft String) (:locked? Bool) (:message String)
          :schema $ quote StructDef
        'store $ %{} 'CodeEntry
          :doc "|Default immutable Store record value used by the example application."
          :code $ quote $ def store
            Store :tasks ([]) :states ({}) :cursor $ []
          :schema $ quote Store
        'task $ %{} 'CodeEntry
          :doc "|Default immutable Task record value used when constructing example tasks."
          :code $ quote $ def task (Task :id | :text | :done? false)
          :schema $ quote Task
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.schema
    'respo.app.style.widget $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry
          :code $ quote $ def button
            {} (:display :inline-block) (:padding "|0 6px 0 6px") (:font-family |Avenir,Verdana) (:cursor :pointer)
              :background-color $ hsl 0 80 70.9
              :color $ hsl 0 0 100
              :height 28
              :line-height |28px
              :transition-duration |200ms
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-button $ %{} 'CodeEntry
          :code $ quote $ defstyle style-button
            {} (:& button)
              |&:hover $ {} $ :transform "|scale(1.04)"
          :schema $ quote String
        'style-input $ %{} 'CodeEntry
          :code $ quote $ defstyle style-input
            {} $ |& $ {} (:font-size |16px) (:line-height |24px) (:padding "|0px 8px") (:outline :none) (:min-width |300px)
              :background-color $ hsl 0 0 94
              :border :none
          :schema $ quote String
        'style-nil-probe $ %{} 'CodeEntry
          :code $ quote $ defstyle style-nil-probe
            {} $ |& $ {} (:color nil) (:width 4)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.style.widget $ :require
          respo.util.format :refer $ hsl
          respo.css :refer $ defstyle
    'respo.app.task $ %{} 'FileEntry
      :defs $ {}
        'decode-saved-tasks $ %{} 'CodeEntry
          :code $ quote $ defn decode-saved-tasks (raw)
            match
              try-parse-cirru-edn-as raw $ List Task
              (:ok tasks) tasks
              (:err _msg) (raise |[Respo/main!]-expected-saved-tasks-as-a-list)
          :schema $ quote $ Fn String
            -> $ List Task
        'normalize-task $ %{} 'CodeEntry
          :code $ quote $ defn normalize-task (data)
            match (try-struct->map data)
              (:some m)
                struct-match data
                  Task matched $ match (try-decode-map-as m 'respo.app.schema/Task)
                    (:ok checked) (Some matched)
                    (:err _) None
                  _ _ $ match (try-decode-map-as m 'respo.app.schema/Task)
                    (:ok checked) (Some checked)
                    (:err _) None
              (:none)
                match (try-decode-map-as data 'respo.app.schema/Task)
                  (:ok task) (Some task)
                  (:err _) None
          :schema $ quote $ Fn Dynamic
            -> $ Option Task
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |restores-valid-task-data)
              :code $ quote $ do
                let
                    task $ Task :id |task-1 :text |saved :done? false
                    normalized $
                      normalize-task task
                      , .unwrap
                  assert |struct-id-is-kept $ = |task-1 $ &struct:nth normalized 1 :id
                  assert |struct-text-is-kept $ = |saved $ &struct:nth normalized 2 :text
                  assert |struct-status-is-kept $ = false $ &struct:nth normalized 0 :done?
                let
                    normalized $
                      normalize-task $ {} (:id |task-2) (:text |mapped) (:done? true)
                      , .unwrap
                  assert |map-input-is-restored $ = |task-2 $ &struct:nth normalized 1 :id
                assert |invalid-data-is-rejected $
                  normalize-task $ {} $ :id |missing-fields
                  , .none?
            %{} 'TestEntry (:name |rejects-invalid-task-fields)
              :code $ quote $ do
                assert |invalid-task-shape-or-field-is-rejected $
                  normalize-task $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , .none?
                assert |invalid-task-shape-or-field-is-rejected $
                  normalize-task 42
                  , .none?
                assert |invalid-task-shape-or-field-is-rejected $
                  normalize-task $ {} (:id |t) (:text |text) (:done? |wrong)
                  , .none?
                assert |invalid-task-shape-or-field-is-rejected $
                  normalize-task $ {} (:id 42) (:text |text) (:done? false)
                  , .none?
                assert |invalid-task-shape-or-field-is-rejected $
                  normalize-task $ {} (:id |t) (:text |text)
                  , .none?
              :tags $ #{} :unit
            %{} 'TestEntry (:name |rejects-other-nominal-struct)
              :code $ quote $ assert |other-nominal-struct-is-rejected
                (normalize-task (respo.core/span ({})))
                  , .none?
              :tags $ #{} :unit
            %{} 'TestEntry (:name |parsed-record-requires-field-validation)
              :code $ quote $ assert= true
                .err? $ try-parse-cirru-edn-as "|%{} 'Task (:done? |wrong) (:id |saved) (:text |bad)" 'respo.app.schema/Task
        'normalize-tasks $ %{} 'CodeEntry
          :code $ quote $ defn normalize-tasks (items)
            loop
                acc $ assert-type ([]) (List Task)
                xs items
              match (destruct-list xs)
                (:none) acc
                (:some head tail)
                  let
                      next-acc $ match (normalize-task head)
                        (:none) acc
                        (:some task) (append acc task)
                    recur next-acc tail
          :schema $ quote $ Fn (List Dynamic)
            -> $ List Task
            :open :decode
        'restore-tasks $ %{} 'CodeEntry
          :doc "|把已完成受检 normalization 的 Task 列表写入 Store；不接收原始开放输入。"
          :code $ quote $ defn restore-tasks (store tasks) (store.assoc :tasks tasks)
          :schema $ quote $ Fn respo.app.schema/Store (List Task) (-> respo.app.schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |restored-tasks-update-preserves-store)
              :code $ quote $ let
                  original respo.app.schema/store
                  restored $ restore-tasks original $ normalize-tasks
                    [] $ {} (:id |saved) (:text |restored) (:done? false)
                match
                  get (:tasks restored) 0
                  (:some task)
                    assert= |restored $ :text task
                  (:none) (raise |expected-restored-task)
                assert= 0 $ count $ :tasks original
                assert= (:cursor original) (:cursor restored)
            %{} 'TestEntry (:name |invalid-saved-items-keep-original-normalization)
              :code $ quote $ let
                  restored $ restore-tasks respo.app.schema/store $ normalize-tasks ([] 42)
                assert= 0 $ count $ :tasks restored
            %{} 'TestEntry (:name |serialized-tasks-recover-nominal-identity)
              :code $ quote $ let
                  task $ Task :id |persisted :text |reload :done? false
                  items $ parse-cirru-edn-as
                    format-cirru-edn $ [] task
                    List respo.app.schema/Task
                  restored $ restore-tasks respo.app.schema/store $ normalize-tasks items
                match
                  get (:tasks restored) 0
                  (:some recovered)
                    do
                      assert= |persisted $ :id recovered
                      assert= |reload $ :text recovered
                      assert= false $ :done? recovered
                  (:none) (raise |expected-serialized-task)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.task $ :require
          respo.app.schema :refer $ Task
    'respo.app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id)
            match op
              (:states cursor s)
                .assoc store :states $ respo.core/as-states-map $ update-state-tree (:states store) cursor s
              (:states-kv cursor k v)
                .assoc store :states $ respo.core/as-states-map $ update-state-tree-kv (:states store) cursor k v
              (:states-merge cursor s o)
                .assoc store :states $ respo.core/as-states-map $ update-state-tree-merge (:states store) cursor s o
              (:add text)
                .assoc store :tasks $ conj (:tasks store) (respo.app.schema/Task :text text :id op-id :done? false)
              (:remove task-id)
                .assoc store :tasks $ filter (:tasks store)
                  fn (task)
                    not $ = (:id task) task-id
              (:clear)
                .assoc store :tasks $ []
              (:update task-id text)
                .assoc store :tasks $ map (:tasks store)
                  fn (task)
                    if
                      = (:id task) task-id
                      .assoc task :text text
                      , task
              (:hit-first rd)
                let
                    tasks $ :tasks store
                  match (calcit.core/first tasks)
                    (:none) store
                    (:some first-task)
                      .assoc store :tasks $ &list:assoc tasks 0 $ .assoc first-task :text rd
              (:toggle task-id)
                .assoc store :tasks $ map (:tasks store)
                  fn (task)
                    if
                      = (:id task) task-id
                      .assoc task :done? $ not $ :done? task
                      , task
              _ $ do (eprintln |Unknown-op: op) store
          :schema $ quote $ Fn respo.app.schema/Store respo.app.schema/Op String (-> respo.app.schema/Store) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.app.updater $ :require
          respo.cursor :refer $ update-state-tree update-state-tree-kv update-state-tree-merge
    'respo.comp.global-keydown $ %{} 'FileEntry
      :defs $ {}
        'comp-global-keydown $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-global-keydown (options on-event)
            ; "|dirty solution: proxy window keydown event to a `<span/>`, comes with some restrictions. however Respo does not allow effects to modify states."
            [] (effect-listen-keyboard options |keydown)
              span $ {} $ :on-keydown on-event
          :schema $ quote $ Fn
            Map Tag $ Set String
            , respo.schema/EventHandler (-> respo.schema/Component)
        'comp-global-keyup $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-global-keyup (options on-event)
            ; "|dirty solution: proxy window keydown event to a `<span/>`, comes with some restrictions. however Respo does not allow effects to modify states."
            [] (effect-listen-keyboard options |keyup)
              span $ {} $ :on-keyup on-event
          :schema $ quote $ Fn
            Map Tag $ Set String
            , respo.schema/EventHandler (-> respo.schema/Component)
        'dirty-field $ %{} 'CodeEntry
          :doc "|Constant string key for the global keyboard listener."
          :code $ quote $ def dirty-field |_global_listener
          :schema $ quote String
        'effect-listen-keyboard $ %{} 'CodeEntry
          :doc "|Effect for listening to global keyboard events on the window object."
          :code $ quote $ defeffect effect-listen-keyboard (options event-name) (action el at?)
            cond
                or (= action :mount) (= action :update)
                let
                    disabled-commands $ let
                        raw-disabled $
                          get options :disabled-commands
                          , .unwrap-or $ #{} |p |s
                      decode-map-as raw-disabled $ Set String
                    handler $ fn (event)
                      fn-type $ Fn browser/EventHost $ -> Unit
                      let
                          kb-event $ browser/keyboard-event-host event
                          key kb-event.:key
                          ctrl-key? kb-event.:ctrl-key?
                          meta-key? kb-event.:meta-key?
                        when
                          and (contains? disabled-commands key) (or ctrl-key? meta-key?)
                          .prevent-default! event
                          , &unit
                        .dispatch-event! el $ calcit.js/new js/KeyboardEvent event.:event-type event
                        , &unit
                  remove-stored-listener! el $ str event-name
                  calcit.js/set! el.:global-listener handler
                  browser/add-event-listener! (str event-name) handler
              (= action :unmount)
                remove-stored-listener! el $ str event-name
              true &unit
          :schema $ quote $ Fn
            Map Tag $ Set String
            , String (-> respo.schema/Effect) (:features :js-ffi)
        'remove-stored-listener! $ %{} 'CodeEntry
          :doc "|Remove the window listener previously stored on the effect element, if any. The stored handler is read back from a JS property, so this is the one place it is trusted as a handler."
          :code $ quote $ defn remove-stored-listener! (el event-name)
            match (js-nullish->option el.:global-listener)
              (:some handler) (browser/remove-event-listener! event-name handler)
              (:none) &unit
            calcit.js/js-delete el dirty-field
            , &unit
          :schema $ quote $ Fn respo.dom/DomElement String (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.comp.global-keydown $ :require
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input a list->
          js-ffi.browser :as browser
          js-ffi.contract :as contract
    'respo.comp.inspect $ %{} 'FileEntry
      :defs $ {}
        'InspectStyle $ %{} 'CodeEntry
          :doc "|comp-inspect 的第三个参数：额外的 class-name 字符串，或覆盖位置等样式的 Map。不需要额外样式时传 `{}`。"
          :code $ quote $ defunion InspectStyle String (Map Tag respo.schema/CssValue)
          :schema $ quote UnionDef
        'comp-inspect $ %{} 'CodeEntry
          :doc "|Development helper for visualizing data in the UI.\n\nIt renders a labeled preview of arbitrary data and logs the original value when clicked. This is useful for debugging component props or local state and is usually disabled or removed in production."
          :code $ quote $ defcomp comp-inspect (tip data style)
            let
                class-name $ match style
                  (String extra) (str-spaced style-data extra)
                  _ style-data
                style-map $ match style
                  (Map m) m
                  _ $ assert-type ({}) (Map Tag respo.schema/CssValue)
              pre $ {}
                :class-name $ respo.schema/state-value class-name
                :inner-text $ respo.schema/state-value $ str tip "|: " (grab-info data)
                :style $ respo.schema/state-value style-map
                :on-click $ respo.schema/state-value $ fn (e d!)
                  if (js-present? js/window.devtoolsFormatters)
                    do (js/console.log data) &unit
                    do
                      js/console.log $ calcit.js/to-js-data data
                      , &unit
          :schema $ quote $ Fn String DataInput InspectStyle (-> respo.schema/Component) (:generics DataInput) (:features :js-ffi)
        'grab-info $ %{} 'CodeEntry
          :code $ quote $ defn grab-info (data)
            cond
                map? data
                str |Map/ $ count data
              (list? data)
                str |List/ $ count data
              (set? data)
                str |Set/ $ count data
              (nil? data) |nil
              (number? data) (str data)
              (tag? data) (str data)
              (bool? data) (str data)
              (fn? data) |Fn
              true $ to-lispy-string data
          :schema $ quote $ Fn Dynamic (-> String) (:open :decode)
        'highlight-defcomp $ %{} 'CodeEntry
          :code $ quote $ defstyle highlight-defcomp
            {} $ "|& *" $ {}
              :outline $ str "|1px dashed " $ hsl 200 40 50 0.5
          :schema $ quote String
        'style-data $ %{} 'CodeEntry
          :code $ quote $ defstyle style-data
            {} $ |& $ {} (:position :absolute) (:background-color "|hsl(240,100%,0%)") (:color :white) (:opacity 0.2) (:font-size |12px) (:font-family |Avenir,Verdana) (:line-height |1.4em) (:padding "|2px 6px") (:border-radius |4px) (:max-width 160) (:max-height 32) (:white-space :normal) (:text-overflow :ellipsis) (:cursor :default)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.comp.inspect $ :require
          respo.core :refer $ defcomp pre <>
          respo.css :refer $ defstyle
          respo.util.format :refer $ hsl
    'respo.comp.space $ %{} 'FileEntry
      :defs $ {}
        '=< $ %{} 'CodeEntry
          :doc "|Deprecated: use `space-x` or `space-y`. Inserts a tiny space, horizontally or vertically.\n\n- `8 nil` for horizontal width 8px,\n- `nil 8` for vertical height 8px.\n\nThe nil-means-unset arguments cannot be typed, and a non-nil `w` wins, so `=< 0 16` renders width 0 rather than height 16.\n"
          :code $ quote $ defcomp =< (w x)
            div $ {} (:class-name style-space)
              :style $ if (calcit.core/non-nil? w) (&{} :width w) (&{} :height x)
          :examples $ []
            quote $ =< 8 nil
            quote $ =< nil 16
            quote $ =< 12 nil
          :schema $ quote $ Fn Dynamic Dynamic (-> respo.schema/Component) (:open :decode)
          :tags $ #{} :deprecated
        'comp-space $ %{} 'CodeEntry
          :doc "|Deprecated: use `space-x` or `space-y`. A tiny spacer component that renders an empty styled `<div>` with either width or height.\n\nUse it for explicit horizontal or vertical gaps when you want spacing as a component, although plain CSS margin is often cheaper."
          :code $ quote $ defcomp comp-space (w h)
            div $ {} (:class-name style-space)
              :style $ if (calcit.core/non-nil? w) (&{} :width w) (&{} :height h)
          :examples $ []
            quote $ comp-space 10 nil
            quote $ comp-space nil 16
          :schema $ quote $ Fn Dynamic Dynamic (-> respo.schema/Component) (:open :decode)
          :tags $ #{} :deprecated
        'space-x $ %{} 'CodeEntry
          :doc "|Horizontal gap of width `w`, renders the same element as `=< w nil`. A Number is a pixel width; a String or Tag such as `|1em` is used as written."
          :code $ quote $ defcomp space-x (w)
            div $ assert-type
              {} (:class-name style-space)
                :style $ &{} :width w
              Map Tag respo.schema/StateValue
          :examples $ []
            quote $ space-x 8
            quote $ space-x |1em
          :schema $ quote $ Fn respo.schema/CssValue (-> respo.schema/Component)
        'space-y $ %{} 'CodeEntry
          :doc "|Vertical gap of height `h`, renders the same element as `=< nil h`. A Number is a pixel height; a String or Tag such as `|1em` is used as written."
          :code $ quote $ defcomp space-y (h)
            div $ {} (:class-name style-space)
              :style $ &{} :height h
          :examples $ []
            quote $ space-y 16
            quote $ space-y |1em
          :schema $ quote $ Fn respo.schema/CssValue (-> respo.schema/Component)
        'style-space $ %{} 'CodeEntry
          :code $ quote $ defstyle style-space
            {} $ :& $ {} (:height 1) (:width 1) (:display :inline-block)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.comp.space $ :require
          respo.core :refer $ div defcomp
          respo.css :refer $ defstyle
    'respo.controller.client $ %{} 'FileEntry
      :defs $ {}
        'activate-instance! $ %{} 'CodeEntry
          :doc "|Create and mount the initial DOM tree into a mount point.\n\nThis function clears previous content, builds event listeners from `deliver-event`, and appends the rendered root element. It is an internal mounting step used by `mount-app!`."
          :code $ quote $ defn activate-instance! (entire-dom mount-point deliver-event)
            let
                listener-builder $ fn (event-name) (build-listener event-name deliver-event)
              calcit.js/set! mount-point.:inner-html |
              mount-point .append-child! $ make-element entire-dom listener-builder ([]) false
            , &unit
          :schema $ quote $ Fn respo.schema/Component DomElement
            Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
            -> Unit
            :features :js-ffi :state
        'build-listener $ %{} 'CodeEntry
          :doc "|Creates a DOM event listener that converts events and dispatches them to Respo."
          :code $ quote $ defn build-listener (event-name deliver-event)
            fn (event coord)
              let
                  simple-event $ event->edn event
                deliver-event coord event-name simple-event
          :schema $ quote $ Fn Tag
            Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
            -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            :features :js-ffi
        'patch-instance! $ %{} 'CodeEntry
          :doc "|Apply collected patch operations to the mounted DOM root.\n\nIt builds event listeners from `deliver-event` and delegates concrete DOM mutations to `apply-dom-changes`."
          :code $ quote $ defn patch-instance! (changes mount-point deliver-event)
            let
                listener-builder $ fn (event-name) (build-listener event-name deliver-event)
              apply-dom-changes changes mount-point listener-builder
            , &unit
          :schema $ quote $ Fn (List respo.schema/DomPatch) DomElement
            Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
            -> Unit
            :features :io :js-ffi :state
        'send-to-component! $ %{} 'CodeEntry
          :code $ quote $ defn send-to-component! (event-tuple)
            let
                dispatch! $ deref *dispatch-fn
                tree @*global-element
              match tree
                (:none) &unit
                (:some component) (traverse-and-call component event-tuple dispatch!)
          :schema $ quote $ Fn Any (-> Unit) (:features :io :state)
        'traverse-and-call $ %{} 'CodeEntry
          :doc "|Traverses the rendered tree and invokes component listeners. Listeners receive the app dispatch function unchanged."
          :code $ quote $ defn traverse-and-call (element event-tuple dispatch!)
            loop
                xs $ [] $ respo.util.detect/as-render-node element
              fn-type $ Fn (List respo.schema/RenderNode) (-> Unit)
              if (empty? xs) &unit $ let
                  node $ &list:nth xs 0
                  pending $ &list:rest xs
                match node
                  (:component component)
                    do
                      each (:listeners component)
                        fn (listener)
                          (:handler listener) event-tuple dispatch!
                          , &unit
                      match (:tree component)
                        (:none) (recur pending)
                        (:some tree)
                          recur $ prepend pending tree
                  (:element markup)
                    recur $ foldl
                      reverse $ :children markup
                      , pending $ fn (acc pair)
                        match (:node pair)
                          (:none) acc
                          (:some child) (prepend acc child)
            , &unit
          :schema $ quote $ Fn respo.schema/NodeValue Any
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
          :tests $ []
            %{} 'TestEntry
              :name |tolerates-none-subtree-and-keeps-component-listener
              :code $ quote $ let
                  log $ ref $ assert-type ([]) (List Tag)
                  listener $ respo.schema/RespoListener :name :watch :handler $ fn (event _dispatch!)
                    match (any:downcast event Tag)
                      (:some tag)
                        reset! log $ [] tag
                      (:none) &unit
                    , &unit
                  component $ respo.schema/Component :name :empty :effects ([]) :listeners ([] listener) :tree None
                  ev $ any:box :changed
                traverse-and-call component ev $ fn (_op) &unit
                assert |listener-was-called $ &= 1 $ count @log
                assert |listener-received-event $ &= :changed $ &list:nth @log 0
              :tags $ #{} :unit
            %{} 'TestEntry
              :name |keeps-listener-order-dispatch-and-empty-children
              :code $ quote $ let
                  calls $ ref $ assert-type ([]) (List Tag)
                  op-tags $ ref $ assert-type ([]) (List Tag)
                  event $ any:box :changed
                  dispatch! $ fn (op)
                    fn-type $ Fn respo.app.schema/Op $ -> Unit
                    match op
                      (:states _cursor v)
                        reset! op-tags $ append @op-tags $ decode-map-as v Tag
                      _ &unit
                    , &unit
                  make-component $ fn (name tree)
                    fn-type $ Fn Tag (Option respo.schema/RenderNode) (-> respo.schema/Component)
                    respo.schema/Component :name name :effects ([]) :tree tree :listeners $ [] $ respo.schema/RespoListener :name :watch :handler
                      fn (received dispatch!) (assert= event received)
                        reset! calls $ append @calls name
                        dispatch! $ respo.app.schema/Op :states ([]) name
                        , &unit
                  first-component $ make-component :first None
                  second-component $ make-component :second None
                  element $ &struct:assoc
                    respo.core/div $ {}
                    , :children $ [] (respo.util.detect/make-child-pair :first first-component) (respo.schema/ChildPair :key :empty :node None) (respo.util.detect/make-child-pair :second second-component)
                  nested $ make-component :nested $ Some (respo.util.detect/as-render-node element)
                  root $ make-component :root $ Some (respo.util.detect/as-render-node nested)
                traverse-and-call root event dispatch!
                assert= ([] :root :nested :first :second) @calls
                assert= ([] :root :nested :first :second) @op-tags
        'try-patch-instance! $ %{} 'CodeEntry
          :doc "|Result-returning variant of patch-instance! that returns a structured RespoError without throwing."
          :code $ quote $ defn try-patch-instance! (changes mount-point deliver-event)
            let
                listener-builder $ fn (event-name) (build-listener event-name deliver-event)
              try-apply-dom-changes changes mount-point listener-builder
          :schema $ quote $ Fn (List respo.schema/DomPatch) DomElement
            Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
            -> $ Result Unit respo.schema/RespoError
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.controller.client $ :require
          respo.render.patch :refer $ apply-dom-changes try-apply-dom-changes
          respo.util.format :refer $ event->edn
          respo.render.dom :refer $ make-element
          respo.core :refer $ *dispatch-fn *global-element
          respo.util.detect :refer $ component? element? component-listeners component-tree element-children listener-handler
          respo.controller.resolve :refer $ extract-listeners
          respo.dom :refer $ DomElement
    'respo.controller.resolve $ %{} 'FileEntry
      :defs $ {}
        'build-deliver-event $ %{} 'CodeEntry
          :doc "|Creates a function to dispatch events from the DOM to Respo's event handling system."
          :code $ quote $ defn build-deliver-event (*global-element *dispatch-fn)
            fn (coord event-name simple-event)
              fn-type $ Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
              let
                  target-listener-option $ match @*global-element
                    (:none) None
                    (:some root-element)
                      match (find-event-target root-element coord event-name)
                        (:none)
                          do
                            js/console.warn
                              str "|[Respo] event " event-name "| target not found at " $ respo.schema/format-coord coord
                              , coord event-name
                            , None
                        (:some target-element)
                          match
                            get (element-event target-element) event-name
                            (:none) None
                            (:some handler)
                              if (js-present? handler) (Some handler) None
                match target-listener-option
                  (:none) &unit
                  (:some target-listener)
                    if
                      &= (&get-calcit-backend) :js
                      match
                        try-js $ target-listener simple-event $ deref *dispatch-fn
                        (:ok _) &unit
                        (:err msg)
                          let
                              empty-n-coord $ assert-type ([]) (List Number)
                              err $ respo.schema/RespoError :kind :event-handler-error :op event-name :coord coord :n-coord empty-n-coord :detail msg :hint "|An exception was thrown inside a Respo DOM event handler."
                            js/console.error $ respo.schema/format-respo-error err
                            raise msg
                      &let
                        _handled $ target-listener simple-event $ deref *dispatch-fn
                        , &unit
          :schema $ quote $ Fn
            Ref $ Option respo.schema/Component
            Ref $ Fn *dispatch-op (-> Unit) (:features :io :state)
            -> $ Fn (List respo.schema/CoordKey) Tag respo.schema/RespoEvent $ -> Unit
            :features :io :js-ffi :state
        'extract-listeners $ %{} 'CodeEntry
          :code $ quote $ defn extract-listeners (component-result)
            match
              try-decode-map-as component-result $ List Dynamic
              (:ok items)
                let
                    listeners $ filter items listener?
                    elements $ filter items $ fn (x)
                      not $ listener? x
                  {} (:listeners listeners)
                    :element $ first elements
              (:err _)
                {}
                  :listeners $ []
                  :element component-result
          :schema $ quote $ Fn Dynamic
            -> $ Map Tag Dynamic
            :open :decode
        'find-child-by-key $ %{} 'CodeEntry
          :code $ quote $ defn find-child-by-key (children expected-key)
            (find-child-node children expected-key) .map respo.util.detect/render-node-value
          :schema $ quote $ Fn (List respo.schema/ChildPair) respo.schema/CoordKey
            -> $ Option respo.schema/NodeValue
        'find-child-node $ %{} 'CodeEntry
          :code $ quote $ defn find-child-node (children expected-key)
            loop
                xs children
              fn-type $ Fn (List respo.schema/ChildPair)
                -> $ Option respo.schema/RenderNode
              if (empty? xs) None $ let
                  pair $ &list:nth xs 0
                if
                  &= (:key pair) expected-key
                  :node pair
                  recur $ &list:rest xs
          :schema $ quote $ Fn (List respo.schema/ChildPair) KeyInput
            -> $ Option respo.schema/RenderNode
            :generics KeyInput
        'find-event-target $ %{} 'CodeEntry
          :doc "|Traverses the virtual DOM to find the element that should handle a specific event."
          :code $ quote $ defn find-event-target (element coord event-name)
            let
                target-element-option $ loop
                    m-option $ get-render-node-at (respo.util.detect/as-render-node element) coord
                  fn-type $ Fn (Option respo.schema/RenderNode)
                    -> $ Option respo.schema/Element
                  match m-option
                    (:none) None
                    (:some node)
                      match node
                        (:component component)
                          recur $ :tree component
                        (:element target) (Some target)
                event-present? $ target-element-option .fold
                  fn () false
                  fn (target-element)
                    contains? (element-event target-element) event-name
              if event-present? target-element-option $ if (empty? coord) None $ recur element
                slice coord 0 $ Some $ - (count coord) 1
                , event-name
          :schema $ quote $ Fn respo.schema/NodeValue (List respo.schema/CoordKey) Tag
            -> $ Option respo.schema/Element
          :tests $ [] $ %{} 'TestEntry (:name |returns-none-through-empty-component-tree)
            :code $ quote $ let
                component $ respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
              assert |coordinate-descent-stops-at-none-tree $
                get-markup-at component $ [] :child
                , .none?
              assert |event-target-stops-at-none-tree $
                find-event-target component ([]) :click
                , .none?
            :tags $ #{} :unit
        'get-markup-at $ %{} 'CodeEntry
          :doc "|Retrieves the virtual DOM element at the specified coordinate."
          :code $ quote $ defn get-markup-at (markup coord)
            (get-render-node-at (respo.util.detect/as-render-node markup) coord)
              , .map respo.util.detect/render-node-value
          :schema $ quote $ Fn respo.schema/NodeValue (List respo.schema/CoordKey)
            -> $ Option respo.schema/NodeValue
        'get-render-node-at $ %{} 'CodeEntry
          :code $ quote $ defn get-render-node-at (node coord)
            match (destruct-list coord)
              (:none) (Some node)
              (:some coord-head cs)
                match node
                  (:component component)
                    match (:tree component)
                      (:none) None
                      (:some tree) (get-render-node-at tree cs)
                  (:element element)
                    let
                        children $ :children element
                      match (find-child-node children coord-head)
                        (:some child) (get-render-node-at child cs)
                        (:none)
                          raise $ str |child-not-found: coord $ map children
                            fn (pair) (:key pair)
          :schema $ quote $ Fn respo.schema/RenderNode (List K)
            -> $ Option respo.schema/RenderNode
            :generics K
          :tests $ [] $ %{} 'TestEntry (:name |preserves-component-segments-and-mixed-keys)
            :code $ quote $ let
                leaf $ respo.core/span $ {}
                wrapped $ respo.schema/Component :name :wrapped :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node leaf)
                numeric $ respo.core/div $ {}
                parent $ &struct:assoc
                  respo.core/div $ {}
                  , :children $ [] (respo.util.detect/make-child-pair |7 wrapped) (respo.util.detect/make-child-pair 7 numeric)
                root $ respo.schema/Component :name :root :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node parent)
              assert= wrapped $
                get-markup-at root $ [] :root |7
                , .unwrap
              assert= numeric $
                get-markup-at root $ [] :root 7
                , .unwrap
              assert= (respo.util.detect/as-render-node leaf)
                (get-render-node-at (respo.util.detect/as-render-node root) ([] :root |7 :wrapped))
                  , .unwrap
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.controller.resolve $ :require
          respo.util.detect :refer $ component? element? listener? component-tree element-children element-event
    'respo.core $ %{} 'FileEntry
      :defs $ {}
        '&event-field $ %{} 'CodeEntry
          :doc "|Read one field from a RespoEvent (or a plain event map); raises when the field is missing or nil. Internal helper for event-value, event-checked? and keyboard-info."
          :code $ quote $ defn &event-field (e field)
            let
                lookup-field $ fn (k)
                  fn-type $ {}
                    :args $ [] $ quote Tag
                    :return $ :: (quote Option) (quote Dynamic)
                  match (try-struct->map e)
                    (:some m) (&map:get m k)
                    (:none)
                      match
                        try-decode-map-as e $ Map Dynamic Dynamic
                        (:ok m) (&map:get m k)
                        (:err _) None
                missing! $ fn () $ raise
                  str "|[Respo] event has no " field "|, got type: " $ match (lookup-field :type)
                    (:some t)
                      match (try-decode-map-as t String)
                        (:ok s) s
                        (:err _)
                          match (try-decode-map-as t Tag)
                            (:ok tg) (to-string tg)
                            (:err _) (to-lispy-string t)
                    (:none) |unknown
              match (lookup-field field)
                (:some value)
                  if (nil? value) (missing!) (respo.schema/state-value value)
                (:none) (missing!)
          :schema $ quote $ Fn Dynamic Tag (-> schema/StateValue) (:features :erased-cache :js-ffi) (:open :decode)
        '&state-plain $ %{} 'CodeEntry
          :doc "|Internal helper of `pick-state`: turns Structs inside a stored state into Maps, recursively through Maps and Lists. Used only when decoding the shallow form fails, for states whose typed fields hold nested Structs."
          :code $ quote $ defn &state-plain (value)
            let
                target $ match (try-struct->map value)
                  (:some m) m
                  (:none) value
              match
                try-decode-map-as target $ Map Dynamic Dynamic
                (:ok m)
                  schema/state-value $ filter-map-kv m $ fn (k v)
                    fn-type $ Fn Dynamic Dynamic $ -> (MapEntryDecision Dynamic schema/StateValue)
                    MapEntryDecision :keep k $ &state-plain v
                (:err _)
                  match
                    try-decode-map-as target $ List Dynamic
                    (:ok xs)
                      schema/state-value $ map xs &state-plain
                    (:err _) (schema/state-value target)
          :schema $ quote $ Fn Dynamic (-> schema/StateValue) (:features :erased-cache :js-ffi) (:open :decode)
        '&state-raw $ %{} 'CodeEntry
          :doc "|Internal helper of `pick-state`: the branch's `:data` as an Option; nil counts as missing."
          :code $ quote $ defn &state-raw (states)
            if (js-nullish? states) None $ match
              try-decode-map-as states $ Map Dynamic Dynamic
              (:ok states-map)
                match (&map:get states-map :data)
                  (:some raw)
                    if (nil? raw) None $ Some $ respo.schema/state-value raw
                  (:none) None
              (:err _)
                raise $ str "|[Respo] expected states as a map, got: " $ str states
          :schema $ quote $ Fn StateInput
            -> $ Option schema/StateValue
            :generics StateInput
            :features :erased-cache :js-ffi
            :open :decode
        '&state-shallow $ %{} 'CodeEntry
          :doc "|Internal helper of `pick-state`: turns a stored top-level Struct into a Map for decoding and leaves nested values as they are, so Structs under Dynamic fields keep their type."
          :code $ quote $ defn &state-shallow (value)
            match (try-struct->map value)
              (:some m) (respo.schema/state-value m)
              (:none) (respo.schema/state-value value)
          :schema $ quote $ Fn Dynamic (-> schema/StateValue) (:features :erased-cache :js-ffi) (:open :decode)
        '*changes-logger $ %{} 'CodeEntry
          :doc "|Atom to hold a logging function for observing changes during rerenders. Function signature: (old-tree new-tree changes)."
          :code $ quote $ defref *changes-logger None
          :examples $ [] $ quote
            reset! *changes-logger $ Some $ fn (_old-tree _new-tree changes)
              fn-type $ Fn schema/Component schema/Component (List schema/DomPatch) (-> Unit)
              println changes
          :schema $ quote $ Ref
            Option $ Fn schema/Component schema/Component (List schema/DomPatch) (-> Unit)
        '*dispatch-fn $ %{} 'CodeEntry
          :doc "|internal Ref storing the dispatch function. used to handle events and state updates throughout the application."
          :code $ quote $ defref *dispatch-fn
            fn (op)
              fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
              raise |[Respo]-dispatch-before-render
          :schema $ quote $ Ref
            Fn *dispatch-op (-> Unit) (:features :io :state)
        '*global-element $ %{} 'CodeEntry
          :doc "|internal Ref storing the current virtual DOM tree. used by render! to track and update the application state."
          :code $ quote $ defref *global-element None
          :schema $ quote $ Ref (Option schema/Component)
        '*patch-stack $ %{} 'CodeEntry
          :code $ quote $ defref *patch-stack ([])
          :schema $ quote $ Ref
            List $ List schema/DomPatch
        '*scheduler-test-tasks $ %{} 'CodeEntry
          :code $ quote $ defref *scheduler-test-tasks ([])
          :schema $ quote $ Ref
            List $ Fn $ -> Unit
          :tags $ #{} :internal
        '<> $ %{} 'CodeEntry
          :doc "|Create a text node with `span`.\n\nThe first argument is the content string. The optional second argument is a `respo.schema/TextStyle`: a class-name string or a style map `Map Tag CssValue`. A style def passed here needs a `Map Tag respo.schema/CssValue` schema; a bare `Map` schema is rejected."
          :code $ quote $ defmacro <> (content & styles)
            if (empty? styles)
              quasiquote $ respo.core/make-text-node ~content None
              let
                  style-expr $ &list:nth styles 0
                quasiquote $ respo.core/make-text-node ~content $ Some ~style-expr
          :examples $ []
            quote $ <> |plain
            quote $ <> |label |text-label
            quote $ <> |warning $ {} (:color |red) (:font-size 12)
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        '>> $ %{} 'CodeEntry
          :doc "|Create a nested state cursor for a child branch.\n\nThe returned map reuses branch data and extends `:cursor` with the new key, so child components can manage local state without losing the parent path."
          :code $ quote $ defn >> (states k) (data-states states k)
          :examples $ [] $ quote
            >> ({}) :task-a
          :schema $ quote $ Fn StateInput schema/CoordKey (-> schema/States) (:generics StateInput) (:features :js-ffi)
          :tests $ []
            %{} 'TestEntry (:name |mixed-state-keys)
              :code $ quote $ let
                  root $ {}
                    :cursor $ [] :panel
                    |task-1 $ {} (:data |draft)
                      7 $ {} $ :data |nested
                    7 $ {} $ :data |number
                  branch $ >> root |task-1
                  nested $ >> branch 7
                assert=
                  .unwrap $ get branch :data
                  , |draft
                assert=
                  .unwrap $ get branch :cursor
                  [] :panel |task-1
                assert=
                  .unwrap $ get nested :data
                  , |nested
                assert=
                  .unwrap $ get nested :cursor
                  [] :panel |task-1 7
                assert=
                  .unwrap $ get (>> root 7) :data
                  , |number
                assert=
                  .unwrap $ calcit.core/get root :cursor
                  [] :panel
                assert= (contains? branch 7) true
                assert= (contains? branch |7) false
            %{} 'TestEntry (:name |nil-state-seed)
              :code $ quote $ do
                assert=
                  >>
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , |task-1
                  {} $ :cursor $ [] |task-1
                assert=
                  >> ({}) 7
                  {} $ :cursor $ [] 7
            %{} 'TestEntry (:name |absence-migration-state-branches)
              :code $ quote $ do
                assert=
                  &{} :cursor $ [] :child
                  >>
                    &{} :cursor
                      (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                      , :child $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                    , :child
                assert=
                  &{} :data false :cursor $ [] :child
                  >>
                    &{} :child $ &{} :data false
                    , :child
                assert=
                  &{} :data 0 :cursor $ [] 7 |leaf
                  >>
                    &{} :cursor ([] 7) |leaf $ &{} :data 0
                    , |leaf
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|[Respo] expected states cursor as a list, got: ") (:name |absence-migration-rejects-non-list-cursor)
              :code $ quote $ >> (&{} :cursor false) :child
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|[Respo] expected states as a map, got: ") (:name |absence-migration-rejects-non-map-states)
              :code $ quote $ >> (&{} :child false) :child
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |nominal-struct-data-state)
              :code $ quote $ let
                  payload $ schema/KeyboardInfo :key |a :code |KeyA :ctrl? false :meta? false :alt? false :shift? false
                  root $ {}
                    :cursor $ [] :root
                    :input $ {} $ :data payload
                  branch $ >> root :input
                assert=
                  Some $ schema/state-value payload
                  get branch :data
                assert=
                  Some $ [] :root :input
                  get branch :cursor
              :tags $ #{} :regression :unit
        'a $ %{} 'CodeEntry
          :doc "|Creates HTML link element (anchor tag).\n\nParameters:\n  props - Attribute map, can include standard HTML attributes like href, target, class-name, etc.\n  & children - Variable arguments for child elements, typically link display text or other elements\n\nReturns:\n  Created link element component\n\nUsed to create hyperlinks, supports all standard HTML link attributes."
          :code $ quote $ defmacro a (props & children)
            quasiquote $ respo.core/create-element :a ~props ~@children
          :examples $ [] $ quote
            a $ {} (:href |https://example.com) (:inner-text "|Visit Example")
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'append-dynamic! $ %{} 'CodeEntry
          :code $ quote $ defn append-dynamic! (target value)
            reset! target $ .append @target value
            , &unit
          :schema $ quote $ Fn
            Ref $ List T
            , T (-> Unit) (:generics T) (:features :state)
          :tests $ []
            %{} 'TestEntry (:name |preserves-number-ref-element-type)
              :code $ quote $ let
                  values $ ref $ assert-type ([]) (List Number)
                append-dynamic! values 7
                assert-type @values $ List Number
                assert= ([] 7) @values
              :tags $ #{} :unit
            %{} 'TestEntry (:name |preserves-nominal-ref-element-type)
              :code $ quote $ let
                  values $ ref $ assert-type ([]) (List FsPath)
                  item $ calcit.core/FsPath :value |demo
                append-dynamic! values item
                assert-type @values $ List FsPath
                assert= ([] item) @values
              :tags $ #{} :unit
        'as-states-map $ %{} 'CodeEntry (:doc "|在状态树开放边界校验 states map，nil 视为空。")
          :code $ quote $ defn as-states-map (value)
            if (nil? value)
              assert-type ({}) schema/States
              match
                try-decode-map-as value $ Map Dynamic Dynamic
                (:ok m) (unsafe-coerce m respo.schema/States)
                (:err _)
                  raise $ str "|[Respo] expected states as a map, got: " $ str value
          :schema $ quote $ Fn Dynamic (-> schema/States) (:features :erased-cache :js-ffi) (:open :decode)
        'attr-pair $ %{} 'CodeEntry
          :code $ quote $ defn attr-pair (k v) ([] k v)
          :schema $ quote $ Fn Tag schema/AttrValue
            -> $ Tuple Tag schema/AttrValue
        'blockquote $ %{} 'CodeEntry
          :code $ quote $ defmacro blockquote (props & children)
            quasiquote $ respo.core/create-element :blockquote ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'body $ %{} 'CodeEntry
          :doc "|create a body element with properties and children. first argument is a hashmap for properties, rest arguments are children elements."
          :code $ quote $ defmacro body (props & children)
            quasiquote $ respo.core/create-element :body ~props ~@children
          :examples $ []
            quote $ body ({})
              div ({}) (<> |Content)
            quote $ body $ {}
              :style $ {} $ :margin |0
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'build-effect $ %{} 'CodeEntry
          :code $ quote $ defn build-effect (name deps method)
            schema/Effect :name name :coord ([]) :args deps :method method
          :schema $ quote $ Fn Tag (List schema/StateValue)
            Fn (List schema/StateValue) schema/EffectParams $ -> Unit
            -> schema/Effect
          :tags $ #{} :internal
        'button $ %{} 'CodeEntry
          :doc "|Renders a <button> element. Wrapper around create-element."
          :code $ quote $ defmacro button (props & children)
            quasiquote $ respo.core/create-element :button ~props ~@children
          :examples $ [] $ quote
            button
              {} $ :on-click $ fn (_e d!)
                fn-type $ Fn schema/RespoEvent
                  Fn *dispatch-op (-> Unit) (:features :io :state)
                  -> Unit
                  :features :io :state
                d! $ respo.app.schema/Op :clear
              <> "|Click me"
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'check-static-content-children $ %{} 'CodeEntry
          :doc "|Compile-time macro helper that rejects elements statically combining non-nil :inner-text/:innerHTML literals with child elements."
          :code $ quote $ defn check-static-content-children (tag-name props children)
            when
              and
                not $ empty? children
                list? props
                not $ empty? props
                &= '{} $ &list:nth props 0
              loop
                  idx 1
                if
                  >= idx $ count props
                  , &unit $ let
                      pair $ &list:nth props idx
                    if
                      and (list? pair)
                        >= (count pair) 2
                      let
                          k $ &list:nth pair 0
                          v $ &list:nth pair 1
                        if
                          and
                            or (&= :inner-text k) (&= :innerHTML k)
                            or (string? v) (number? v) (bool? v) (tag? v)
                          raise $ str "|[Respo/compile] <" tag-name "|> cannot combine " k "| with child elements; use either " k "| or children, not both (mixing them overwrites child DOM nodes and causes DOM patch target mismatch)"
                          recur $ inc idx
                      recur $ inc idx
            , &unit
          :schema $ quote $ Fn Dynamic Dynamic (List Dynamic) (-> Unit) (:open :reflect)
          :tags $ #{} :internal
        'clear-cache! $ %{} 'CodeEntry
          :doc "|Clear memoized render caches used by Respo.\n\nThis is mainly useful during hot reloading or code swapping, where mounted DOM may stay in place but cached render results must be dropped before the next render."
          :code $ quote $ defn clear-cache! () (memo/reset-component-caches!)
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'code $ %{} 'CodeEntry
          :code $ quote $ defmacro code (props & children)
            quasiquote $ respo.core/create-element :code ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'collect-patches $ %{} 'CodeEntry
          :doc "|Runs f with a collect! callback and returns the DomPatch list it collected, in order."
          :code $ quote $ defn collect-patches (f)
            let
                depth $ count $ deref *patch-stack
              reset! *patch-stack $ append (deref *patch-stack)
                assert-type ([]) (List schema/DomPatch)
              f $ fn (op)
                let
                    stack $ deref *patch-stack
                    cur $ &list:nth stack depth
                  reset! *patch-stack $ assoc stack depth $ append cur op
                  , &unit
              let
                  stack $ deref *patch-stack
                  result $ &list:nth stack depth
                reset! *patch-stack $ slice stack 0 $ Some depth
                , result
          :schema $ quote $ Fn
            Fn
              Fn schema/DomPatch $ -> Unit
              -> T
              :features :pass
            -> $ List schema/DomPatch
            :generics T
            :features :state
          :tests $ [] $ %{} 'TestEntry (:name |ignores-callback-result)
            :code $ quote $ do
              assert= ([])
                collect-patches $ fn (collect!) 42
              assert= ([])
                collect-patches $ fn (collect!) |ignored
        'configure-events! $ %{} 'CodeEntry
          :doc "|Configure event installation before the first render! or realize-ssr!. EventConfig contains stop-propagation? (default true) and ListenerMode :property (default) or :add-event-listener. Configuration is immutable after mounting and is preserved during hot reload."
          :code $ quote $ defn configure-events! (config)
            match @*global-element
              (:none) (reset! events/*event-config config)
              (:some _)
                raise |[Respo/configure-events!]-configure-before-mount
            , &unit
          :schema $ quote $ Fn schema/EventConfig (-> Unit) (:features :state)
        'confirm-child $ %{} 'CodeEntry
          :doc "|Validates if the item is a valid Respo node (element, component, nil, or an Option of one, as `show` returns). Returns the item unchanged."
          :code $ quote $ defn confirm-child (x)
            match (resolve-prop-value x)
              (:some item)
                assert "|Invalid data in elements tree: " $ or (element? item) (component? item) (respo.util.detect/render-node? item)
              (:none) &unit
            , x
          :schema $ quote $ Fn Child (-> Child) (:generics Child)
          :tests $ []
            %{} 'TestEntry (:name |preserves-child-type)
              :code $ quote $ let
                  node $ div $ {}
                  typed $ assert-type (confirm-child node) schema/Element
                assert= node typed
                assert= None $ confirm-child None
                assert= (Some node)
                  confirm-child $ Some node
                assert=
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  confirm-child $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:name |accepts-render-node-children)
              :code $ quote $ let
                  leaf $ create-element :span $ {}
                  wrapped $ schema/RenderNode :element leaf
                  parent $ create-element :div ({}) wrapped $ Some wrapped
                  keyed $ create-list-element :ul ({})
                    [] ([] |a wrapped)
                      [] |b $ Some wrapped
                assert= wrapped $ confirm-child wrapped
                assert= 2 $ count $ :children parent
                assert= 2 $ count $ :children keyed
              :tags $ #{} :regression :unit
        'confirm-child-pair $ %{} 'CodeEntry
          :code $ quote $ defn confirm-child-pair (pair)
            let
                raw-pair $ decode-map-as pair $ List Dynamic
              assert "|expected pair" $ &= 2 $ count raw-pair
              assert "|[Respo] keyed child requires a non-nil key" $ calcit.core/non-nil? $ &list:nth raw-pair 0
              let
                  k $ respo.util.list/read-coord-key $ &list:nth raw-pair 0
                match
                  resolve-prop-value $ &list:nth raw-pair 1
                  (:some child)
                    do (confirm-child child)
                      Some $ respo.util.detect/make-child-pair k child
                  (:none) None
          :schema $ quote $ Fn Pair
            -> $ Option schema/ChildPair
            :generics Pair
            :open :decode
        'create-element $ %{} 'CodeEntry
          :doc "|Low-level helper for creating a virtual DOM element.\n\nPass a tag name, an optional props map, and child nodes; a child can also be an Option, and none is left out like nil. Public helpers such as `div`, `span`, `button`, and `input` are thin wrappers around this function."
          :code $ quote $ defmacro create-element (tag-name props & children) (respo.core/check-static-content-children tag-name props children)
            let
                typed-props $ respo.core/type-props-style-literals props
              quasiquote $ respo.core/create-element-list ~tag-name ~typed-props $ [] ~@children
          :examples $ []
            quote $ create-element :div $ {}
            quote $ create-element :span $ {} (:class-name |text)
            quote $ create-element :a
              {} $ :href |/home
              <> |Home
          :schema $ quote $ Macro Syntax Syntax (& Syntax)
            -> $ Expr schema/Element
          :tests $ []
            %{} 'TestEntry (:name |option-children)
              :code $ quote $ assert=
                create-element :div ({})
                  span $ {}
                  (fn () (fn-type (Fn (-> (JsNullish schema/ChildNode)) (:features :js-ffi))) nil)
                  span $ {} $ :class-name |b
                create-element :div ({})
                  Some $ span $ {}
                  , None $ Some $ span
                    {} $ :class-name |b
              :tags $ #{} :unit
            %{} 'TestEntry (:name |inline-style-mixed-and-open)
              :code $ quote $ let
                  el-inline $ div $ {}
                    :style $ {} (:padding-left 12) (:display :block) (|width |20px) (:margin nil)
                      :top $ Some 4
                      :bottom None
                  open-style $ assert-type
                    {} $ :padding-left 8
                    , Dynamic
                  el-open $ div $ {} (:style open-style)
                assert= (:style el-inline)
                  [] ([] :display :block) ([] :padding-left 12) ([] :top 4) ([] |width |20px)
                assert= (:style el-open)
                  [] $ [] :padding-left 8
              :tags $ #{} :unit
        'create-element-list $ %{} 'CodeEntry
          :code $ quote $ defn create-element-list (tag-name props children)
            let
                props-map $ normalize-dom-props props
                ref! $ normalize-ref (calcit.core/get props-map :ref) "|[Respo/create-element] expected :ref to be a function or nil"
                attrs $ pick-attrs props-map
                styles $ style-entries $ props-style-map (calcit.core/get props-map :style)
                event $ pick-event props-map
                children-nodes $ loop
                    acc $ []
                    xs children
                    idx 0
                  fn-type $ Fn (List schema/ChildPair)
                    List $ JsNullish schema/ChildNode
                    , Number $ -> (List schema/ChildPair)
                  match (destruct-list xs)
                    (:none) acc
                    (:some head tail)
                      match (resolve-prop-value head)
                        (:some item)
                          do (confirm-child item)
                            recur
                              append acc $ respo.util.detect/make-child-pair idx item
                              , tail $ inc idx
                        (:none)
                          recur acc tail $ inc idx
              schema/Element :name tag-name :coord None :attrs attrs :style styles :event event :children children-nodes :ref ref!
          :schema $ quote $ Fn Tag PropsInput
            List $ JsNullish schema/ChildNode
            -> schema/Element
            :generics PropsInput
            :where $ PropsInput Emptyable
        'create-keyed-element $ %{} 'CodeEntry
          :doc "|Typed counterpart of create-list-element. Takes ChildPair values, usually built with keyed-element or keyed-component, instead of [key child] lists. Keys must be non-nil; pairs whose :node is Option :none are omitted, like nil children in create-list-element. Keys, order and diffing behave the same as list->."
          :code $ quote $ defn create-keyed-element (tag-name props pairs)
            make-keyed-element |create-keyed-element tag-name props $ filter pairs $ fn (pair)
              match (:node pair)
                (:some _node) true
                (:none) false
          :examples $ [] $ quote
            create-keyed-element :ul
              {} $ :class-name |list
              [] $ keyed-element :item-1 $ span ({})
          :schema $ quote $ Fn Tag PropsInput (List schema/ChildPair) (-> schema/Element) (:generics PropsInput)
            :where $ PropsInput Emptyable
          :tests $ []
            %{} 'TestEntry (:name |matches-list-element)
              :code $ quote $ let
                  child $ span $ {}
                assert=
                  list-> ({})
                    [] ([] :a child)
                      [] :gone $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                  keyed-> ({})
                    [] (keyed-element :a child) (respo.schema/ChildPair :key :gone :node None)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |accepts-dom-props-and-emptyable)
              :code $ quote $ let
                  empty-props $ .empty $ schema/DomProps :id (Some |box)
                  el $ keyed->
                    schema/DomProps :class-name $ Some |list
                    [] $ keyed-element :a $ div ({})
                assert= (schema/DomProps) empty-props
                assert= :div $ :name el
                assert=
                  [] $ [] :class-name |list
                  :attrs el
              :tags $ #{} :unit
        'create-list-element $ %{} 'CodeEntry
          :doc "|Creates an element for ordered keyed children. Validates each [key child] pair and non-nil key before omitting absent children. Child values can be Option: some keeps the original key and child; none is omitted directly without erasing it to nil. Bare nil children remain omitted."
          :code $ quote $ defn create-list-element (tag-name props child-pairs)
            make-keyed-element |create-list-element tag-name props $ foldl (map child-pairs confirm-child-pair)
              assert-type ([]) (List schema/ChildPair)
              fn (acc item)
                match item
                  (:some child-pair) (append acc child-pair)
                  (:none) acc
          :examples $ [] $ quote
            create-list-element :div
              {} $ :class-name |list
              [] $ [] :item-1 $ span ({})
          :schema $ quote $ Fn Tag PropsInput (List Pair) (-> schema/Element) (:generics PropsInput Pair)
            :where $ PropsInput Emptyable
            :open :decode
          :tests $ []
            %{} 'TestEntry (:expect-trap true) (:name |rejects-invalid-child-collections)
              :code $ quote $ create-list-element-open :div ({}) :invalid
              :tags $ #{} :unit
            %{} 'TestEntry (:name |ignores-new-nil-child)
              :code $ quote $ let
                  patches $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (patch)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! patches patch
                  empty-tree $ list-> ({}) ([])
                  nil-tree $ list-> ({})
                    [] $ [] :missing $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                respo.render.diff/find-element-diffs collect! ([]) ([]) empty-tree nil-tree
                assert= ([]) @patches
              :tags $ #{} :unit
            %{} 'TestEntry (:name |replaces-and-removes-nil-children)
              :code $ quote $ let
                  patches $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (patch)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! patches patch
                  child $ span $ {}
                  live-tree $ list-> ({})
                    [] $ [] :live child
                  nil-tree $ list-> ({})
                    [] $ [] :live $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                  empty-tree $ list-> ({}) ([])
                respo.render.diff/find-element-diffs collect! ([]) ([]) live-tree nil-tree
                assert=
                  [] $ schema/DomPatch :rm-element ([] :live) ([] 0)
                  , @patches
                reset! patches $ []
                respo.render.diff/find-element-diffs collect! ([]) ([]) nil-tree empty-tree
                assert= ([]) @patches
                respo.render.diff/find-element-diffs collect! ([]) ([]) nil-tree live-tree
                assert=
                  [] $ schema/DomPatch :append-element ([] :live) ([]) child
                  , @patches
              :tags $ #{} :unit
            %{} 'TestEntry (:name |validates-before-omitting-nil-pairs)
              :code $ quote $ let
                  child $ span $ {}
                  tree $ list-> ({})
                    []
                      [] :nil-before $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                      [] :live child
                      [] :nil-after $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                assert=
                  [] $ respo.util.detect/make-child-pair :live child
                  respo.util.detect/element-children tree
              :tags $ #{} :unit
            %{} 'TestEntry (:name |normalizes-option-keyed-children)
              :code $ quote $ let
                  child $ span $ {}
                  none None
                  plain $ list-> ({})
                    [] $ [] :kept child
                  optional $ list-> ({})
                    [] ([] :before none)
                      [] :kept $ Some child
                      [] :after $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                assert= (respo.util.detect/element-children plain) (respo.util.detect/element-children optional)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-nil-key-before-omitting)
              :code $ quote $ list-> ({})
                [] $ []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-invalid-child-before-omitting)
              :code $ quote $ list-> ({})
                [] $ [] :invalid false
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-key-before-omitting)
              :code $ quote $ list-> ({})
                [] $ [] true $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-nil-key-with-none-child)
              :code $ quote $ list-> ({})
                [] $ []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , None
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-some-invalid-child)
              :code $ quote $ list-> ({})
                [] $ [] :invalid $ Some false
              :tags $ #{} :unit
        'create-list-element-open $ %{} 'CodeEntry
          :code $ quote $ defn create-list-element-open (name attrs children)
            create-list-element name attrs $ decode-map-as children $ List (List Dynamic)
          :schema $ quote $ Fn Tag (Map Tag Dynamic) Dynamic (-> schema/Element) (:features :js-ffi) (:open :decode)
        'data-list-> $ %{} 'CodeEntry
          :doc "|Render a whole keyed list whose keys are heterogeneous data. Every non-nil key is adapted together to a stable String CoordKey using full memo-key equality; state paths remain separate through data-states. Requires render-with! or explicit begin/finish/abort memo frames, also for SSR. Unused identities follow the existing memo lifecycle; no second global key registry is retained."
          :code $ quote $ defn data-list-> (props child-pairs)
            create-list-element :div props $ map child-pairs $ fn (pair)
              let[] (key child) pair $ [] (memo/data-key key) child
          :schema $ quote $ Fn PropsInput
            List $ Tuple Key Child
            -> schema/Element
            :generics PropsInput Key Child
            :where $ PropsInput Emptyable
            :features :state
        'data-states $ %{} 'CodeEntry
          :doc "|Descend a data inspector state tree using the original data key. Unlike the DOM coordinate helper >>, the data key and resulting cursor may be heterogeneous; branch data and raw key identity are preserved. Pair with data-list-> for rendering; this does not widen CoordKey."
          :code $ quote $ defn data-states (states k)
            let
                states-map $ if (js-nullish? states)
                  assert-type ({}) (Map Dynamic Dynamic)
                  match
                    try-decode-map-as states $ Map Dynamic Dynamic
                    (:ok m) m
                    (:err _)
                      raise $ str "|[Respo] expected states as a map, got: " $ str states
                parent-cursor $ match (&map:get states-map :cursor)
                  (:some raw)
                    if (nil? raw)
                      assert-type ([]) (List schema/StateValue)
                      match
                        try-decode-map-as raw $ List Dynamic
                        (:ok cursor) (map cursor respo.schema/state-value)
                        (:err _)
                          raise $ str "|[Respo] expected states cursor as a list, got: " $ str raw
                  (:none)
                    assert-type ([]) (List schema/StateValue)
                branch $ let
                    raw-branch $ match (&map:get states-map k)
                      (:some branch-value) (as-states-map branch-value)
                      (:none)
                        assert-type ({}) schema/States
                  match (&map:get states-map :respo/state-op)
                    (:some state-op)
                      match (&map:get raw-branch :respo/state-op)
                        (:some _) raw-branch
                        (:none)
                          &map:assoc raw-branch :respo/state-op $ respo.schema/state-value state-op
                    (:none) raw-branch
              &map:assoc branch :cursor $ respo.schema/state-value $ append parent-cursor (respo.schema/state-value k)
          :schema $ quote $ Fn StateInput Key (-> schema/States) (:generics StateInput Key) (:features :erased-cache :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |raw-heterogeneous-key-paths)
              :code $ quote $ let
                  key $ [] 1 2
                  child $ {} $ :data
                    {} $ :folded? false
                  base $ {}
                    :cursor $ [] :root
                    false child
                    key child
                  bool-branch $ data-states base false
                  list-branch $ data-states base $ [] 1 2
                assert=
                  Some $ [] :root false
                  get bool-branch :cursor
                assert=
                  Some $ [] :root key
                  get list-branch :cursor
                assert= (get child :data) (get list-branch :data)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |preserves-scoped-state-op-with-child-override)
              :code $ quote $ let
                  root-with-op $ {}
                    :cursor $ [] :root
                    :respo/state-op :root-builder
                    :overridden $ {} (:data |custom) (:respo/state-op :child-builder)
                  plain-branch $ data-states ({}) :plain
                  inherited $ data-states (data-states root-with-op :sub) :leaf
                  overridden $ data-states root-with-op :overridden
                assert= None $ &map:get plain-branch :respo/state-op
                assert=
                  Some $ respo.schema/state-value :root-builder
                  &map:get inherited :respo/state-op
                assert=
                  Some $ respo.schema/state-value :child-builder
                  &map:get overridden :respo/state-op
              :tags $ #{} :unit
        'decorate-defcomp $ %{} 'CodeEntry
          :doc "|Add the component name to the root element as one data-comp attribute at its sorted position. Preserves the property ordering required by the merge diff, replacing an existing marker when necessary."
          :code $ quote $ defn decorate-defcomp (c name)
            match (:tree c)
              (:none) c
              (:some tree)
                match tree
                  (:component _component) c
                  (:element element)
                    let
                        marker $ attr-pair :data-comp name
                        updated $ .assoc element :attrs $ loop
                            before $ assert-type ([])
                              List $ Tuple Tag schema/AttrValue
                            remaining $ :attrs element
                          fn-type $ Fn
                            List $ Tuple Tag schema/AttrValue
                            List $ Tuple Tag schema/AttrValue
                            -> $ List $ Tuple Tag schema/AttrValue
                          if (empty? remaining) (append before marker)
                            let
                                pair $ respo.util.list/first-pair remaining
                                order $ &compare (&list:nth pair 0) :data-comp
                              if (&< order 0)
                                recur (append before pair) (&list:rest remaining)
                                concat (append before marker)
                                  if (&= order 0) (&list:rest remaining) remaining
                      .assoc c :tree $ Some $ schema/RenderNode :element updated
          :schema $ quote $ Fn schema/Component String (-> schema/Component)
          :tests $ []
            %{} 'TestEntry (:name |title-removal-keeps-component-marker)
              :code $ quote $ let
                  patches $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (patch)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! patches patch
                  old-component $ decorate-defcomp
                    schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                      div $ {} (:href |/page) (:title |title)
                    , |comp-link
                  new-component $ decorate-defcomp
                    schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                      div $ {} $ :href |/page
                    , |comp-link
                respo.render.diff/find-props-diffs collect! ([]) ([])
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree old-component
                    , .unwrap
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree new-component
                    , .unwrap
                assert=
                  [] $ schema/DomPatch :rm-prop ([]) ([]) :title
                  , @patches
              :tags $ #{} :unit
            %{} 'TestEntry
              :name |property-addition-and-update-keep-component-marker
              :code $ quote $ let
                  patches $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (patch)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! patches patch
                  old-component $ decorate-defcomp
                    schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                      div $ {} $ :href |/old
                    , |comp-link
                  new-component $ decorate-defcomp
                    schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                      div $ {} (:class-name |styled) (:href |/new) (:id |link)
                    , |comp-link
                respo.render.diff/find-props-diffs collect! ([]) ([])
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree old-component
                    , .unwrap
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree new-component
                    , .unwrap
                assert=
                  []
                    schema/DomPatch :add-prop ([]) ([]) :class-name |styled
                    schema/DomPatch :replace-prop ([]) ([]) :href |/new
                    schema/DomPatch :add-prop ([]) ([]) :id |link
                  , @patches
              :tags $ #{} :unit
            %{} 'TestEntry (:name |marker-is-unique-and-sorted)
              :code $ quote $ let
                  component $ schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some
                    respo.util.detect/as-render-node $ div $ {} (:class-name |styled) (:data-comp |old) (:href |/page)
                  decorated $ decorate-defcomp (decorate-defcomp component |first) |final
                  class-only $ decorate-defcomp
                    schema/Component :name :link :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                      div $ {} $ :class-name |styled
                    , |comp-link
                assert=
                  [] ([] :class-name |styled) ([] :data-comp |final) ([] :href |/page)
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree decorated
                    , .unwrap
                assert=
                  [] ([] :class-name |styled) ([] :data-comp |comp-link)
                  respo.util.detect/element-attrs $ respo.util.detect/as-element $
                    respo.util.detect/component-tree class-only
                    , .unwrap
              :tags $ #{} :unit
        'defcomp $ %{} 'CodeEntry
          :doc "|Macro for defining a Respo component.\n\n`defcomp` expands to a function that returns a `respo.schema/Component`, decorates the component name, and extracts component effects declared from the render result. Use it for reusable view functions that accept props or state cursors and return virtual DOM."
          :code $ quote $ defmacro defcomp (comp-name params & body)
            assert (str "|[Respo/compile] defcomp " comp-name "| requires at least one body expression")
              &> (count body) 0
            quasiquote $ defn ~comp-name (~ params)
              decorate-defcomp
                extract-effects-list
                  ~ $ to-tag $ calcit.core/to-string comp-name
                  let
                      component-body-result $ do $ ~@ body
                    , component-body-result
                ~ $ calcit.core/to-string comp-name
          :examples $ []
            quote $ defcomp comp-demo () $ div ({}) (<> |Hello)
            quote $ let
                comp-button $ defcomp comp-button (text)
                  button ({}) (<> text)
              comp-button |Save
            quote $ let
                comp-link $ defcomp comp-link (href text)
                  a
                    {} $ :href href
                    <> text
              comp-link |https://respo-mvc.org |Respo
            quote $ let
                comp-with-effect $ defcomp comp-with-effect (value)
                  []
                    effect-on-update ([] value)
                      fn (_target) &unit
                    div ({}) (<> value)
              comp-with-effect |ready
          :schema $ quote $ Macro SyntaxSymbol SyntaxList (& Syntax)
            -> $ Definition Fn
        'defeffect $ %{} 'CodeEntry
          :doc "|Macro for defining component effects.\n\n`defeffect name (args...) (action el at-place?) body` builds an effect. Respo calls it with up to three lifecycle values: `action` (`:mount`, `:before-update`, `:update` or `:unmount`), the root element `el`, and `at-place?`. You may bind fewer than three; binding more raises when the macro expands, because Respo never supplies a fourth value.\n\nUse it inside a component effect vector like `[] (effect ...) child-tree`. `el` is typed as `respo.dom/DomElement` (the method receives a `respo.schema/EffectParams`), so members of that trait such as `.focus!`, `:offset-top` or `.query-selector` are checked."
          :code $ quote $ defmacro defeffect (effect-name args params & body)
            when
              not $ every? args symbol?
              raise "|args in symbol"
            when
              not $ every? params symbol?
              raise "|params like [action el at-place?]"
            when
              not $ &<= (count params) 3
              raise "|defeffect binds at most 3 lifecycle params: (action el at-place?)"
            let
                args-var $ gensym |_args
                params-var $ gensym |params
                param-fields $ [] :action :target :at-place?
                param-bindings $ map-indexed params $ fn (idx param)
                  [] param $ [] (&list:nth param-fields idx) params-var
                wrapped-args $ map args $ fn (arg)
                  quasiquote $ respo.schema/state-value ~arg
              quasiquote $ defn ~effect-name ~args $ schema/Effect :name
                ~ $ to-tag $ calcit.core/to-string effect-name
                , :coord ([]) :args
                  assert-type ([] ~@wrapped-args) (List respo.schema/StateValue)
                  , :method
                    fn (~args-var ~params-var)
                      fn-type $ Fn (List respo.schema/StateValue) respo.schema/EffectParams $ -> Unit
                      let ~param-bindings $ ~ $ if (empty? body)
                        quasiquote $ do $ println (str-spaced |WARNING: ~effect-name "|lack code for handling effects!")
                        quasiquote $ do ~@body
                      , &unit
          :examples $ []
            quote $ defeffect log-mount () (action _el _at-place?)
              if (= action :mount) (println |mounted)
            quote $ defeffect effect-reveal () (action el)
              when
                and (= action :mount) (> el.:offset-top 0)
                .scroll-into-view! el
          :schema $ quote $ Macro SyntaxSymbol SyntaxList SyntaxList (& Syntax)
            -> $ Definition Fn
          :tests $ []
            %{} 'TestEntry (:name |discards-body-result-after-running-effects)
              :code $ quote $ let
                  run-probe $ fn ()
                    fn-type $ Fn (-> Unit) (:features :state) (:open :decode)
                    let
                        hits $ ref 0
                        factory $ defeffect effect-result-probe (payload) (action target at?) (assert= :payload payload) (assert= :mount action)
                          assert |receives-target $ identical? (respo.core/stub-dom-target :target) target
                          assert= true at?
                          swap! hits inc
                          , |ignored-result
                        effect $ respo.util.detect/as-effect $ factory :payload
                      assert= &unit $
                        :method effect
                        :args effect
                        respo.schema/EffectParams :action :mount :target (respo.core/stub-dom-target :target) :at-place? true
                      assert= 1 $ deref hits
                run-probe
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|defeffect binds at most 3 lifecycle params") (:name |rejects-extra-lifecycle-params)
              :code $ quote $ macroexpand
                quote $ defeffect four-params () (action el local at?) &unit
              :tags $ #{} :unit
            %{} 'TestEntry (:name |accepts-two-lifecycle-params)
              :code $ quote $ let
                  check-expanded $ fn ()
                    fn-type $ Fn (-> Bool) (:open :reflect)
                    list? $ macroexpand $ quote
                      defeffect two-params () (action el) &unit
                assert= true $ check-expanded
              :tags $ #{} :unit
        'defplugin $ %{} 'CodeEntry
          :code $ quote $ defmacro defplugin (x params & body)
            assert "|expected some result" $ > (count body) 0
            quasiquote $ defn ~x ~params ~@body
          :schema $ quote $ Macro SyntaxSymbol SyntaxList (& Syntax)
            -> $ Definition Fn
        'dispatch-fn $ %{} 'CodeEntry
          :doc "|Macro for an inline callback that dispatches.\n\n`dispatch-fn (value d!) body` expands to a `fn` with a `fn-type`: every argument before the last is `Dynamic`, and the last one, `d!`, has type `Fn *dispatch-op (-> Unit) (:features :io :state)`; the callback itself returns `Unit` with `(:features :io :state)`. This matches `respo.schema/EventHandler` as well as typed component options such as `:on-click` or `:on-change`. The body's result is discarded and the callback returns `Unit`.\n\nUse `respo.core/event-fn` instead when the callback reads fields of `respo.schema/RespoEvent` and you want the event parameter statically typed rather than `Dynamic`.\n\nThe last argument is always treated as `d!`, so write it even when the body does not dispatch. The entry needs the `:dispatch-op` type slot bound (`calcit config set-type-slot :dispatch-op app.schema/Op`); without it, checking a typed field rejects the callback."
          :code $ quote $ defmacro dispatch-fn (args & body)
            assert "|expected args like (value d!), ending with d!" $ and (every? args symbol?)
              &> (count args) 0
            let
                arity $ count args
              cond
                  &= arity 1
                  quasiquote $ fn ~args
                    fn-type $ Fn
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                      :open :decode
                    ~@ body
                    , &unit
                (&= arity 2)
                  quasiquote $ fn ~args
                    fn-type $ Fn Dynamic
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                      :open :decode
                    ~@ body
                    , &unit
                (&= arity 3)
                  quasiquote $ fn ~args
                    fn-type $ Fn Dynamic Dynamic
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                      :open :decode
                    ~@ body
                    , &unit
                (&= arity 4)
                  quasiquote $ fn ~args
                    fn-type $ Fn Dynamic Dynamic Dynamic
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                      :open :decode
                    ~@ body
                    , &unit
                true $ raise "|dispatch-fn supports 1 to 4 arguments (ending with d!); write an explicit fn-type for larger arities"
          :examples $ []
            quote $ dispatch-fn (d!)
              d! $ respo.app.schema/Op :clear
            quote $ dispatch-fn (d!)
              d! $ respo.app.schema/Op :toggle |task-id
          :schema $ quote $ Macro SyntaxList
            & $ Expr Dynamic
            -> $ Expr Fn
            :capabilities :log
          :tests $ []
            %{} 'TestEntry (:name |forwards-op-and-returns-unit)
              :code $ quote $ let
                  *sent $ ref $ assert-type ([]) (List respo.app.schema/Op)
                  handler $ dispatch-fn (value d!)
                    d! $ respo.app.schema/Op :toggle $ decode-map-as value String
                    , |ignored-result
                  d! $ fn (op)
                    fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                    swap! *sent append op
                    , &unit
                assert= &unit $ handler |task-a d!
                assert=
                  [] $ respo.app.schema/Op :toggle |task-a
                  , @*sent
              :tags $ #{} :unit
            %{} 'TestEntry (:name |matches-event-handler-contract)
              :code $ quote $ let
                  *sent $ ref $ assert-type ([]) (List respo.app.schema/Op)
                  handler $ dispatch-fn (_e d!)
                    d! $ respo.app.schema/Op :clear
                  props $ schema/DomProps :on-click $ Some handler
                  d! $ fn (op)
                    fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                    swap! *sent append op
                    , &unit
                  make-event $ fn ()
                    fn-type $ Fn (-> schema/RespoEvent) (:features :js-ffi)
                    schema/RespoEvent :type :click :value nil :checked nil :original-event (unsafe-coerce nil respo.dom/DomEvent) :event (unsafe-coerce nil respo.dom/DomEvent) :key nil :code nil :key-code nil :keycode nil :ctrl? nil :meta? nil :alt? nil :shift? nil :msg nil
                assert-type handler schema/EventHandler
                assert-type props schema/DomProps
                assert= &unit $ handler (make-event) d!
                assert=
                  [] $ respo.app.schema/Op :clear
                  , @*sent
              :tags $ #{} :unit
        'div $ %{} 'CodeEntry
          :doc "|Create a `<div>` virtual element.\n\nThe first argument is an optional props map. Remaining arguments are child nodes. Put DOM props such as `:class-name`, `:style`, and event handlers in the props map."
          :code $ quote $ defmacro div (props & children)
            quasiquote $ respo.core/create-element :div ~props ~@children
          :examples $ []
            quote $ div ({}) (<> |text)
            quote $ div $ {} (:class-name |container)
            quote $ div $ {}
              :style $ {} $ :color |red
            quote $ div $ {}
              :on $ {} $ :click
                fn (_event _dispatch!) &unit
            quote $ div ({})
              div ({}) (<> |child1)
              div ({}) (<> |child2)
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'effect-on-mount $ %{} 'CodeEntry
          :doc "|Creates a component effect that calls mount! with the real DOM target after mounting."
          :code $ quote $ defn effect-on-mount (mount!)
            let
                mount-fn $ expect-function mount! "|[Respo/effect-on-mount] expected a callback function"
              build-effect :effect-on-mount ([])
                fn (_args params)
                  let
                      action $ :action params
                      target $ :target params
                    if (&= action :mount)
                      do (mount-fn target) &unit
                      , &unit
          :examples $ [] $ quote
            effect-on-mount $ fn (_target) &unit
          :schema $ quote $ Fn
            Fn dom/DomElement $ -> Unit
            -> schema/Effect
        'effect-on-unmount $ %{} 'CodeEntry
          :doc "|Creates a component effect that calls unmount! with the current DOM target before removal."
          :code $ quote $ defn effect-on-unmount (unmount!)
            let
                unmount-fn $ expect-function unmount! "|[Respo/effect-on-unmount] expected a callback function"
              build-effect :effect-on-unmount ([])
                fn (_args params)
                  let
                      action $ :action params
                      target $ :target params
                    if (&= action :unmount)
                      do (unmount-fn target) &unit
                      , &unit
          :examples $ [] $ quote
            effect-on-unmount $ fn (_target) &unit
          :schema $ quote $ Fn
            Fn dom/DomElement $ -> Unit
            -> schema/Effect
        'effect-on-update $ %{} 'CodeEntry
          :doc "|Creates a component effect that calls update! when the immutable dependency list changes."
          :code $ quote $ defn effect-on-update (deps update!)
            build-effect :effect-on-update deps $ fn (_args params)
              let
                  action $ :action params
                  target $ :target params
                if (&= action :update)
                  do (update! target) &unit
                  , &unit
          :examples $ [] $ quote
            effect-on-update ([] 1)
              fn (_target) &unit
          :schema $ quote $ Fn (List schema/StateValue)
            Fn dom/DomElement $ -> Unit
            -> schema/Effect
          :tests $ [] $ %{} 'TestEntry (:name |dispatches-only-matching-lifecycle-phases)
            :code $ quote $ let
                log $ ref $ assert-type ([])
                  List $ List Dynamic
                update-effect $ effect-on-update ([] :value)
                  fn (target)
                    do
                      swap! log conj $ [] :update target
                      , &unit
                unmount-effect $ effect-on-unmount $ fn (target)
                  do
                    swap! log conj $ [] :unmount target
                    , &unit
                update-method $ :method update-effect
                unmount-method $ :method unmount-effect
              update-method (:args update-effect)
                respo.schema/EffectParams :action :mount :target (respo.core/stub-dom-target :node) :at-place? false
              update-method (:args update-effect)
                respo.schema/EffectParams :action :update :target (respo.core/stub-dom-target :node) :at-place? false
              unmount-method (:args unmount-effect)
                respo.schema/EffectParams :action :update :target (respo.core/stub-dom-target :node) :at-place? false
              unmount-method (:args unmount-effect)
                respo.schema/EffectParams :action :unmount :target (respo.core/stub-dom-target :node) :at-place? false
              assert |only-matching-phases-run $ &=
                [] ([] :update :node) ([] :unmount :node)
                , @log
            :tags $ #{} :unit
        'effect-watch $ %{} 'CodeEntry
          :doc "|Creates a dependency-aware effect. setup! runs on mount and after dependency changes; cleanup! runs before a changed setup and on unmount. Cleanup uses the old render closure."
          :code $ quote $ defn effect-watch (deps setup! cleanup-option)
            build-effect :effect-watch deps $ fn (_args params)
              let
                  action $ :action params
                  target $ :target params
                match action
                  :mount $ do (setup! target) &unit
                  :before-update $ match cleanup-option
                    (:none) &unit
                    (:some cleanup!)
                      do (cleanup! target) &unit
                  :update $ do (setup! target) &unit
                  :unmount $ match cleanup-option
                    (:none) &unit
                    (:some cleanup!)
                      do (cleanup! target) &unit
                  _ &unit
          :examples $ [] $ quote
            effect-watch ([] 1)
              fn (_target) &unit
              Some $ fn (_target) &unit
          :schema $ quote $ Fn (List schema/StateValue)
            Fn dom/DomElement $ -> Unit
            Option $ Fn dom/DomElement $ -> Unit
            -> schema/Effect
          :tests $ []
            %{} 'TestEntry (:name |cleans-old-closure-before-new-setup)
              :code $ quote $ let
                  log $ ref $ assert-type ([])
                    List $ List Dynamic
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! ops op
                  element $ schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  old-effect $ effect-watch ([] 1)
                    fn (target)
                      append-dynamic! log $ [] :setup 1 target
                    some-effect-callback $ fn (target)
                      append-dynamic! log $ [] :cleanup 1 target
                  new-effect $ effect-watch ([] 2)
                    fn (target)
                      append-dynamic! log $ [] :setup 2 target
                    some-effect-callback $ fn (target)
                      append-dynamic! log $ [] :cleanup 2 target
                  old-tree $ schema/Component :name :watch :effects ([] old-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                  new-tree $ schema/Component :name :watch :effects ([] new-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                respo.render.effect/collect-updating collect! :before-update ([]) ([]) old-tree new-tree
                respo.render.effect/collect-updating collect! :update ([]) ([]) old-tree new-tree
                run-effect-ops! @ops $ stub-dom-target :target
                assert |two-lifecycle-actions-run $ &= 2 $ count @log
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-unchanged-effects-idle)
              :code $ quote $ let
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! ops op
                  element $ schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  old-effect $ effect-watch ([] 1)
                    fn (_target) &unit
                    , None
                  new-effect $ effect-watch ([] 1)
                    fn (_target) &unit
                    , None
                  old-tree $ schema/Component :name :watch :effects ([] old-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                  new-tree $ schema/Component :name :watch :effects ([] new-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                respo.render.effect/collect-updating collect! :before-update ([]) ([]) old-tree new-tree
                respo.render.effect/collect-updating collect! :update ([]) ([]) old-tree new-tree
                assert |unchanged-effects-produce-no-operations $ empty? @ops
              :tags $ #{} :unit
            %{} 'TestEntry (:name |handles-effect-list-addition-and-removal)
              :code $ quote $ let
                  log $ ref $ assert-type ([])
                    List $ List Dynamic
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! ops op
                  element $ schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  watch $ effect-watch ([])
                    fn (target)
                      append-dynamic! log $ [] :setup target
                    some-effect-callback $ fn (target)
                      append-dynamic! log $ [] :cleanup target
                  without-effect $ schema/Component :name :optional :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                  with-effect $ schema/Component :name :optional :effects ([] watch) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                respo.render.effect/collect-updating collect! :before-update ([]) ([]) without-effect with-effect
                respo.render.effect/collect-updating collect! :update ([]) ([]) without-effect with-effect
                run-effect-ops! @ops $ stub-dom-target :target
                reset! ops $ []
                respo.render.effect/collect-updating collect! :before-update ([]) ([]) with-effect without-effect
                respo.render.effect/collect-updating collect! :update ([]) ([]) with-effect without-effect
                run-effect-ops! @ops $ stub-dom-target :target
                assert |mount-and-unmount-both-run $ &= 2 $ count @log
              :tags $ #{} :unit
            %{} 'TestEntry (:name |replaces-effect-kinds-with-unmount-and-mount)
              :code $ quote $ let
                  log $ ref $ assert-type ([])
                    List $ List Dynamic
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List schema/DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn schema/DomPatch $ -> Unit
                    append-dynamic! ops op
                  element $ schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  old-effect $ effect-watch ([])
                    fn (_target) &unit
                    some-effect-callback $ fn (target)
                      append-dynamic! log $ [] :cleanup target
                  new-effect $ effect-on-mount $ fn (target)
                    append-dynamic! log $ [] :mount target
                  old-tree $ schema/Component :name :replace :effects ([] old-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                  new-tree $ schema/Component :name :replace :effects ([] new-effect) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                respo.render.effect/collect-updating collect! :before-update ([]) ([]) old-tree new-tree
                respo.render.effect/collect-updating collect! :update ([]) ([]) old-tree new-tree
                run-effect-ops! @ops $ stub-dom-target :target
                assert |replacement-runs-two-actions $ &= 2 $ count @log
              :tags $ #{} :unit
        'element-type $ %{} 'CodeEntry
          :code $ quote $ def element-type (resolve-element-constructor)
          :schema $ quote $ JsNullish JsObject
        'empty-effects $ %{} 'CodeEntry
          :code $ quote $ defn empty-effects () ([])
          :schema $ quote $ Fn
            -> $ List schema/Effect
        'empty-listeners $ %{} 'CodeEntry
          :code $ quote $ defn empty-listeners () ([])
          :schema $ quote $ Fn
            -> $ List schema/RespoListener
        'error-boundary $ %{} 'CodeEntry
          :doc "|Catches synchronous errors while evaluating one child expression and calls fallback with the error. It stores no hidden error state, so the next immutable store render retries the child."
          :code $ quote $ defmacro error-boundary (fallback & body)
            when
              not $ = 1 $ count body
              raise "|[Respo/error-boundary] expected exactly one child expression"
            let
                child $ &list:nth body 0
              quasiquote $ respo.core/run-error-boundary ~fallback $ fn () ~child
          :examples $ [] $ quote
            error-boundary
              fn (_error)
                div ({}) (<> |Failed)
              div ({}) (<> |Ready)
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr Dynamic
          :tests $ [] $ %{} 'TestEntry (:name |catches-render-errors)
            :code $ quote $ if
              &= (&get-calcit-backend) :js
              let
                  caught? $ ref false
                  result $ error-boundary
                    fn (_error) (reset! caught? true) |fallback
                    raise |boom
                assert |fallback-result-is-returned $ &= |fallback result
                assert |fallback-receives-the-error @caught?
              let
                  result $ error-boundary
                    fn (_error) |fallback
                    , |ready
                assert |ready-result-is-returned $ &= |ready result
            :tags $ #{} :unit
        'event-checked? $ %{} 'CodeEntry
          :doc "|Read :checked from an input or change event as a Bool. Raises when the event has no :checked or the value is not a bool."
          :code $ quote $ defn event-checked? (e)
            let
                raw $ &event-field e :checked
              match (try-decode-map-as raw 'Bool)
                (:ok checked?) checked?
                (:err message)
                  raise $ str "|[Respo] expected event :checked as a bool: " message
          :examples $ [] $ quote
            event-checked? $ {} (:type :change) (:checked true)
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |reads-checked)
              :code $ quote $ do
                assert= true $ event-checked? $ {} (:type :change) (:checked true)
                assert= false $ event-checked? $ {} (:type :change) (:checked false)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo] expected event :checked as a bool") (:name |rejects-non-bool-checked)
              :code $ quote $ event-checked?
                {} (:type :change) (:checked |on)
              :tags $ #{} :unit
        'event-fn $ %{} 'CodeEntry
          :doc "|Macro for an inline DOM event callback matching `respo.schema/EventHandler`.\n\n`event-fn (e d!) body` expands to a `fn` annotated with `Fn respo.schema/RespoEvent (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state)`. Use it for `:on-click`, `:on-input`, and other `EventHandler` fields when you want `e` statically typed as `respo.schema/RespoEvent` without `Dynamic` or `:open :decode`. The body's result is discarded and the callback returns `Unit`.\n\nRequires exactly two symbol arguments `(e d!)` and an entry with the `:dispatch-op` type slot bound."
          :code $ quote $ defmacro event-fn (args & body)
            assert "|expected args like (e d!), with event and d!" $ and (every? args symbol?)
              &= (count args) 2
            quasiquote $ fn ~args
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              ~@ body
              , &unit
          :schema $ quote $ Macro SyntaxList
            & $ Expr Dynamic
            -> $ Expr Fn
            :capabilities :log
          :tests $ [] $ %{} 'TestEntry (:name |types-event-as-respo-event-and-dispatches-op)
            :code $ quote $ let
                *sent $ ref $ assert-type ([]) (List respo.app.schema/Op)
                handler $ event-fn (e d!)
                  let
                      v $ event-value e
                    d! $ respo.app.schema/Op :toggle v
                    , |ignored
                props $ schema/DomProps :on-input $ Some handler
                d! $ fn (op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                  swap! *sent append op
                  , &unit
                make-event $ fn ()
                  fn-type $ Fn (-> schema/RespoEvent) (:features :js-ffi)
                  schema/RespoEvent :type :input :value |hello :checked nil :original-event (unsafe-coerce nil respo.dom/DomEvent) :event (unsafe-coerce nil respo.dom/DomEvent) :key nil :code nil :key-code nil :keycode nil :ctrl? nil :meta? nil :alt? nil :shift? nil :msg nil
              assert-type handler schema/EventHandler
              assert-type props schema/DomProps
              assert= &unit $ handler (make-event) d!
              assert=
                [] $ respo.app.schema/Op :toggle |hello
                , @*sent
            :tags $ #{} :unit
        'event-value $ %{} 'CodeEntry
          :doc "|Read :value from an input or change event as a String. Raises when the event has no :value or the value is not a string."
          :code $ quote $ defn event-value (e)
            let
                raw $ &event-field e :value
              match (try-decode-map-as raw 'String)
                (:ok value) value
                (:err message)
                  raise $ str "|[Respo] expected event :value as a string: " message
          :examples $ [] $ quote
            event-value $ {} (:type :input) (:value |draft)
          :schema $ quote $ Fn Dynamic (-> String) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |reads-value)
              :code $ quote $ do
                assert= |draft $ event-value $ {} (:type :input) (:value |draft)
                assert= | $ event-value $ {} (:type :input) (:value |)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo] event has no :value") (:name |rejects-missing-value)
              :code $ quote $ event-value
                {} $ :type :input
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo] expected event :value as a string") (:name |rejects-non-string-value)
              :code $ quote $ event-value
                {} (:type :input) (:value 1)
              :tags $ #{} :unit
        'extract-effects-list $ %{} 'CodeEntry
          :code $ quote $ defn extract-effects-list (component-name markup-body)
            match (resolve-prop-value markup-body)
              (:none)
                schema/Component :effects ([]) :name component-name :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node
                  span $ {}
              (:some markup-tree)
                match markup-tree
                  (List items)
                    loop
                        node-option $ none-render-node
                        effects $ empty-effects
                        listeners $ empty-listeners
                        xs items
                      match (destruct-list xs)
                        (:none)
                          match node-option
                            (:none) (raise |expected-render-node)
                            (:some node-tree)
                              schema/Component :effects effects :name component-name :listeners listeners :tree $ Some node-tree
                        (:some head tail)
                          match (resolve-prop-value head)
                            (:none) (recur node-option effects listeners tail)
                            (:some item)
                              let
                                  next-node $ if
                                    or (component? item) (element? item)
                                    Some $ respo.util.detect/as-render-node item
                                    , node-option
                                  next-effects $ if (effect? item)
                                    append effects $ respo.util.detect/as-effect item
                                    , effects
                                  next-listeners $ if (listener? item)
                                    append listeners $ respo.util.detect/as-listener item
                                    , listeners
                                recur next-node next-effects next-listeners tail
                  (Element el)
                    schema/Component :effects ([]) :name component-name :listeners ([]) :tree $ Some $ schema/RenderNode :element el
                  (Component comp)
                    schema/Component :effects ([]) :name component-name :listeners ([]) :tree $ Some $ schema/RenderNode :component comp
                  _ $ raise |invalid-component-tree
          :schema $ quote $ Fn Tag Dynamic (-> schema/Component) (:features :js-ffi) (:open :decode)
        'for-keyed $ %{} 'CodeEntry
          :doc "|Maps an ordered immutable list to keyed [key child] pairs for list->. key-fn receives the item; render-item receives item and index. Nil keys raise an indexed error."
          :code $ quote $ defn for-keyed (items key-fn render-item)
            let
                get-key $ expect-function key-fn "|[Respo/for-keyed] expected key-fn as a function"
                render-child $ expect-function render-item "|[Respo/for-keyed] expected render-item as a function"
              map-indexed items $ fn (idx item)
                fn-type $ Fn Number T $ -> (Tuple K Child)
                let
                    key $ get-key item
                  when (nil? key)
                    raise $ str "|[Respo/for-keyed] key-fn returned nil at index " idx
                  [] key $ confirm-child $ render-child item idx
          :examples $ [] $ quote
            for-keyed ([] |a |b)
              fn (item) item
              fn (item _idx)
                div ({}) (<> item)
          :schema $ quote $ Fn (List T)
            Fn T $ -> K
            Fn T Number $ -> Child
            -> $ List $ Tuple K Child
            :generics T K Child
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |preserves-order-and-rejects-nil-keys)
              :code $ quote $ let
                  items $ [] :a :b
                  pairs $ for-keyed items
                    fn (item)
                      fn-type $ Fn Tag $ -> Tag
                      , item
                    fn (_item _idx)
                      fn-type $ Fn Tag Number $ -> schema/Element
                      schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                            :features :js-ffi
                          , nil
                assert |keys-preserve-input-order $ &= ([] :a :b) (map pairs respo.util.list/pair-key)
                assert |all-items-are-rendered $ = 2 $ count pairs
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-nil-keys)
              :code $ quote $ for-keyed ([] 1)
                fn (_item)
                  fn-type $ Fn Number
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
                fn (_item _idx)
                  fn-type $ Fn Number Number $ -> schema/Element
                  schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
              :tags $ #{} :unit
        'h1 $ %{} 'CodeEntry
          :code $ quote $ defmacro h1 (props & children)
            quasiquote $ respo.core/create-element :h1 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'h2 $ %{} 'CodeEntry
          :code $ quote $ defmacro h2 (props & children)
            quasiquote $ respo.core/create-element :h2 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'h3 $ %{} 'CodeEntry
          :code $ quote $ defmacro h3 (props & children)
            quasiquote $ respo.core/create-element :h3 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'h4 $ %{} 'CodeEntry
          :code $ quote $ defmacro h4 (props & children)
            quasiquote $ respo.core/create-element :h4 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'h5 $ %{} 'CodeEntry
          :code $ quote $ defmacro h5 (props & children)
            quasiquote $ respo.core/create-element :h5 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'h6 $ %{} 'CodeEntry
          :code $ quote $ defmacro h6 (props & children)
            quasiquote $ respo.core/create-element :h6 ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'head $ %{} 'CodeEntry
          :code $ quote $ defmacro head (props & children)
            quasiquote $ respo.core/create-element :head ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'hr $ %{} 'CodeEntry
          :code $ quote $ defn hr (props)
            create-element-list :hr props $ []
          :schema $ quote $ Fn PropsInput (-> schema/Element) (:generics PropsInput)
            :where $ PropsInput Emptyable
        'html $ %{} 'CodeEntry
          :code $ quote $ defmacro html (props & children)
            quasiquote $ respo.core/create-element :html ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'img $ %{} 'CodeEntry
          :code $ quote $ defmacro img (props & children)
            quasiquote $ respo.core/create-element :img ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'input $ %{} 'CodeEntry
          :doc "|Creates HTML input element (input tag).\n\nParameters:\n  props - Attribute map, can include standard HTML attributes and event handlers like type, value, placeholder, on-input, etc.\n  & children - Variable arguments for child elements, usually empty since input is self-closing\n\nReturns:\n  Created input element component\n\nUsed to create various form input controls, supports text, password, number and other input types."
          :code $ quote $ defmacro input (props & children)
            quasiquote $ respo.core/create-element :input ~props ~@children
          :examples $ [] $ quote
            input $ {} (:type |text) (:placeholder "|Enter your name")
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
          :tests $ [] $ %{} 'TestEntry (:name |accepts-props-from-a-variable-map)
            :code $ quote $ let
                props $ {} (:placeholder |example) (:value |text)
                node $ input props
              assert= :input $ :name node
              assert=
                [] ([] :placeholder |example) ([] :value |text)
                :attrs node
            :tags $ #{} :regression :unit
        'keyboard-info $ %{} 'CodeEntry
          :doc "|Read :key, :code and the modifier flags (:ctrl? :meta? :alt? :shift?) from a keyboard event as a respo.schema/KeyboardInfo. Raises when a field is missing or has the wrong type."
          :code $ quote $ defn keyboard-info (e)
            let
                fields $ {}
                  :key $ &event-field e :key
                  :code $ &event-field e :code
                  :ctrl? $ &event-field e :ctrl?
                  :meta? $ &event-field e :meta?
                  :alt? $ &event-field e :alt?
                  :shift? $ &event-field e :shift?
              match (try-decode-map-as fields respo.schema/KeyboardInfo)
                (:ok info) info
                (:err message)
                  raise $ str "|[Respo] expected keyboard event fields: " message
          :examples $ [] $ quote
            keyboard-info $ {} (:type :keydown) (:key |Enter) (:code |Enter) (:ctrl? false) (:meta? false) (:alt? false) (:shift? false)
          :schema $ quote $ Fn Dynamic (-> schema/KeyboardInfo) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |reads-keyboard-fields)
              :code $ quote $ let
                  info $ keyboard-info $ {} (:type :keydown) (:key |Enter) (:code |Enter) (:ctrl? true) (:meta? false) (:alt? false) (:shift? false) (:key-code 13)
                assert= |Enter $ :key info
                assert= true $ :ctrl? info
                assert= false $ :shift? info
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo] event has no :key") (:name |rejects-missing-key)
              :code $ quote $ keyboard-info
                {} $ :type :click
              :tags $ #{} :unit
        'keyed-> $ %{} 'CodeEntry
          :doc "|Render typed keyed children inside a `<div>`. Same as list-> but takes a List of ChildPair, so the checker can verify each child is an Element or Component."
          :code $ quote $ defn keyed-> (props pairs) (create-keyed-element :div props pairs)
          :examples $ [] $ quote
            keyed-> ({})
              [] $ keyed-element :a $ div ({})
          :schema $ quote $ Fn PropsInput (List schema/ChildPair) (-> schema/Element) (:generics PropsInput)
            :where $ PropsInput Emptyable
        'keyed-component $ %{} 'CodeEntry
          :doc "|Build a ChildPair for keyed-> from a key and a Component."
          :code $ quote $ defn keyed-component (key component)
            respo.schema/ChildPair :key key :node $ Some $ respo.schema/RenderNode :component component
          :schema $ quote $ Fn schema/CoordKey schema/Component (-> schema/ChildPair)
        'keyed-element $ %{} 'CodeEntry
          :doc "|Build a ChildPair for keyed-> from a key and an Element."
          :code $ quote $ defn keyed-element (key element)
            respo.schema/ChildPair :key key :node $ Some $ respo.schema/RenderNode :element element
          :schema $ quote $ Fn schema/CoordKey schema/Element (-> schema/ChildPair)
        'li $ %{} 'CodeEntry
          :code $ quote $ defmacro li (props & children)
            quasiquote $ respo.core/create-element :li ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'link $ %{} 'CodeEntry
          :code $ quote $ defmacro link (props & children)
            quasiquote $ respo.core/create-element :link ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'list-> $ %{} 'CodeEntry
          :doc "|Render keyed children inside a `<div>`.\n\nPass an optional props map and a keyed children collection of `[key child]` pairs so diffing can reconcile inserts, removals, and reordering by key."
          :code $ quote $ defn list-> (props children) (create-list-element :div props children)
          :examples $ [] $ quote
            list-> ({})
              [] $ [] :a $ div ({})
          :schema $ quote $ Fn PropsInput (List Pair) (-> schema/Element) (:generics PropsInput Pair)
            :where $ PropsInput Emptyable
            :open :decode
        'make-keyed-element $ %{} 'CodeEntry
          :doc "|Shared builder for create-list-element and create-keyed-element: normalizes props, sorts styles and attaches already validated ChildPair children. label names the caller in error messages."
          :code $ quote $ defn make-keyed-element (label tag-name props children)
            let
                props-map $ normalize-dom-props props
                ref! $ normalize-ref (calcit.core/get props-map :ref) (str |[Respo/ label "|] expected :ref to be a function or nil")
                attrs $ pick-attrs props-map
                styles $ style-entries $ props-style-map (calcit.core/get props-map :style)
                event $ pick-event props-map
              schema/Element :name tag-name :coord None :attrs attrs :style styles :event event :children children :ref ref!
          :schema $ quote $ Fn String Tag PropsInput (List schema/ChildPair) (-> schema/Element) (:generics PropsInput)
            :where $ PropsInput Emptyable
        'make-render-scheduler $ %{} 'CodeEntry
          :doc "|Returns a zero-argument scheduler. Pass Option:none (or omit the trailing Option argument) to coalesce requests via queueMicrotask, or Option:some enqueue! to supply custom timing. The callback reads the latest application state when it runs; only queued metadata is stored. render! and render-with! themselves remain synchronous. Reuse one scheduler per store watch; resetting its queued flag before rendering allows later requests to schedule another callback."
          :code $ quote $ defn make-render-scheduler (render! enqueue-option)
            let
                queue! $ match enqueue-option
                  (:none) shared/queue-microtask!
                  (:some enqueue!) enqueue!
                *queued? $ ref false
              fn ()
                when (not @*queued?) (reset! *queued? true)
                  queue! $ fn () (reset! *queued? false) (render!)
                , &unit
          :examples $ [] $ quote
            make-render-scheduler
              fn () &unit
              Some $ fn (task) (task)
          :schema $ quote $ Fn
            Fn $ -> Unit
            Option $ Fn
              Fn $ -> Unit
              -> Unit
            -> $ Fn $ -> Unit
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |coalesces-custom-queue-requests)
            :code $ quote $ let
                render-count $ ref 0
                _ $ reset! *scheduler-test-tasks $ assert-type ([])
                  List $ Fn $ -> Unit
                schedule! $ make-render-scheduler
                  fn () $ do (swap! render-count inc) &unit
                  some-enqueue $ fn (task)
                    fn-type $ Fn
                      Fn $ -> Unit
                      -> Unit
                    append-dynamic! *scheduler-test-tasks task
              schedule!
              schedule!
              assert |requests-are-coalesced $ = 1 $ count @*scheduler-test-tasks
              run-first-task! @*scheduler-test-tasks
              assert |queued-task-renders-once $ = 1 @render-count
              schedule!
              assert |new-request-can-be-enqueued-after-run $ = 2 $ count @*scheduler-test-tasks
            :tags $ #{} :unit
        'make-text-node $ %{} 'CodeEntry
          :code $ quote $ defn make-text-node (content style-option)
            match style-option
              (:none)
                create-element-list :span
                  {} $ :inner-text content
                  []
              (:some style)
                match style
                  (String class-name)
                    create-element-list :span
                      {} (:inner-text content) (:class-name class-name)
                      []
                  (Map style-map)
                    create-element-list :span
                      assert-type
                        {} (:inner-text content) (:style style-map)
                        Map Tag schema/StateValue
                      []
          :schema $ quote $ Fn String (Option schema/TextStyle) (-> schema/Element)
        'memo-comp-by $ %{} 'CodeEntry
          :doc "|Memoize a component by key and its full argument list. Use it while building a tree inside render-with! so entries whose keys disappear are pruned after the frame. A nil key bypasses caching."
          :code $ quote $ defmacro memo-comp-by (key f & args)
            quasiquote $ respo.memo/memo-comp-by ~key ~f ~@args
          :examples $ [] $ quote
            let
                comp-label $ defcomp comp-label (label) (<> label)
                _preview $ comp-label |demo
              memo-comp-by :demo comp-label |demo
          :schema $ quote $ Macro Syntax Syntax (& Syntax)
            -> $ Expr schema/Component
        'memo-value-by $ %{} 'CodeEntry
          :doc "|Memoizes an immutable derived value by function, stable key, and complete argument list. Use inside render-with! so frame pruning follows the rendered tree. A nil key bypasses the cache."
          :code $ quote $ defmacro memo-value-by (key f & args)
            quasiquote $ respo.memo/memo-value-by ~key ~f ~@args
          :examples $ [] $ quote
            memo-value-by :task-count count $ [] :a :b :c
          :schema $ quote $ Macro Syntax Syntax (& Syntax)
            -> $ Expr Value
            :generics Value
        'merge-normalized-prop $ %{} 'CodeEntry
          :code $ quote $ defn merge-normalized-prop (acc key raw-val)
            match (resolve-prop-value raw-val)
              (:some value)
                if (= key :attrs)
                  match
                    try-decode-map-as value $ Map Tag schema/AttrValue
                    (:ok extra-attrs)
                      &map:fold-kv extra-attrs acc $ fn (inner-acc attr-k attr-v)
                        &map:assoc inner-acc attr-k $ schema/state-value attr-v
                    (:err _) (&map:assoc acc key value)
                  &map:assoc acc key value
              (:none) acc
          :schema $ quote $ Fn (Map Tag schema/StateValue) Tag V
            -> $ Map Tag schema/StateValue
            :generics V
            :features :erased-cache :js-ffi
            :open :decode
        'mount-app! $ %{} 'CodeEntry
          :doc "|Mounts the Respo application to the DOM. Initializes the global element and event listeners. Browser-only (needs a DOM mount target), so usage is shown here rather than as an executable example: `mount-app! mount-target (comp-app) *dispatch-fn`"
          :code $ quote $ defn mount-app! (target element *dispatch-fn)
            match (try-mount-app! target element *dispatch-fn)
              (:ok _) &unit
              (:err err)
                raise $ schema/format-respo-error err
          :schema $ quote $ Fn dom/DomElement schema/Component
            Ref $ Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'none-render-node $ %{} 'CodeEntry
          :code $ quote $ defn none-render-node () None
          :schema $ quote $ Fn
            -> $ Option schema/RenderNode
        'none-struct $ %{} 'CodeEntry
          :code $ quote $ defn none-struct () None
          :schema $ quote $ Fn
            -> $ Option schema/NodeValue
        'normalize-dom-props $ %{} 'CodeEntry
          :doc "|Normalize nil, map, or DomProps record input into a map. Option values are unwrapped and none drops the prop, so a DomProps record can omit its Option fields; nil and undefined are dropped too. This isolates the intentionally dynamic public props boundary before typed DOM processing."
          :code $ quote $ defn normalize-dom-props (props)
            if (js-nullish? props)
              assert-type ({}) (Map Tag schema/StateValue)
              match (try-struct->map props)
                (:some m)
                  struct-match props
                    schema/Element el $ raise $ str "|[Respo] expected props map or DomProps, got Element (" (:name el) "|) — pass props directly (e.g. keyed-> ({} ...)) instead of wrapping in an element call"
                    schema/Component comp $ raise $ str "|[Respo] expected props map or DomProps, got Component (" (:name comp) "|) — pass props directly (e.g. keyed-> ({} ...)) instead of wrapping in a component call"
                    _ _ $ &map:fold-kv m
                      assert-type ({}) (Map Tag schema/StateValue)
                      fn (acc key raw-val) (merge-normalized-prop acc key raw-val)
                (:none)
                  match
                    try-decode-map-as props $ Map Dynamic Dynamic
                    (:ok props-map)
                      &map:fold-kv props-map
                        assert-type ({}) (Map Tag schema/StateValue)
                        fn (acc raw-key raw-val)
                          match (try-decode-map-as raw-key Tag)
                            (:ok key) (merge-normalized-prop acc key raw-val)
                            (:err _)
                              raise $ str "|Expected DOM prop keys to be tags, got: " raw-key
                    (:err _)
                      raise $ str |Expected_DOM_props_map_or_record,_got: $ to-lispy-string props
          :schema $ quote $ Fn PropsInput
            -> $ Map Tag schema/StateValue
            :generics PropsInput
            :features :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |unwraps-option-props)
              :code $ quote $ assert=
                {} (:class-name |box) (:title |) (:disabled false)
                normalize-dom-props $ {}
                  :class-name $ Some |box
                  :title $ Some |
                  :disabled $ Some false
                  :id None
                  :href $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:name |dom-props-omits-option-fields)
              :code $ quote $ assert=
                {} (:class-name |box) (:checked false)
                normalize-dom-props $ respo.schema/DomProps :class-name (Some |box) :checked $ Some false
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-props-input)
              :code $ quote $ normalize-dom-props 0
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-props-input)
              :code $ quote $ normalize-dom-props false
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-list-props-input)
              :code $ quote $ normalize-dom-props ([])
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :expect-trap "|[Respo] expected props map or DomProps, got Element (:div)"
              :name |rejects-element-props-input
              :code $ quote $ normalize-dom-props
                div $ {}
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :expect-trap "|[Respo] expected props map or DomProps, got Component (:comp-demo)"
              :name |rejects-component-props-input
              :code $ quote $ normalize-dom-props
                respo.schema/Component :name :comp-demo :effects ([]) :listeners ([]) :tree None
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |webmcp-and-attrs-flattening)
              :code $ quote $ let
                  form-el $ respo.core/create-element :form $ respo.schema/DomProps :toolname (Some |search-docs) :tooldescription (Some "|Search documentation") :toolautosubmit (Some true) :attrs
                    Some $ {} $ :data-agent |webmcp
                  html-true $ respo.render.html/element->string form-el
                  form-no-auto $ respo.core/create-element :form $ respo.schema/DomProps :toolname (Some |search-docs) :toolautosubmit (Some false)
                  html-false $ respo.render.html/element->string form-no-auto
                  input-el $ respo.core/input $ respo.schema/DomProps :name (Some |q) :toolparamdescription (Some "|Search query")
                  html-input $ respo.render.html/element->string input-el
                assert |has-toolname $ includes? html-true "|toolname=\"search-docs\""
                assert |has-tooldescription $ includes? html-true "|tooldescription=\"Search documentation\""
                assert |has-toolautosubmit $ includes? html-true "|toolautosubmit=\"true\""
                assert |has-flattened-attrs $ includes? html-true "|data-agent=\"webmcp\""
                assert |no-literal-attrs-key $ not $ includes? html-true |attrs=
                assert |omits-false-toolautosubmit $ not $ includes? html-false |toolautosubmit
                assert |has-toolparamdescription $ includes? html-input "|toolparamdescription=\"Search query\""
        'normalize-ref $ %{} 'CodeEntry
          :doc "|在 props 的开放数据边界验证 ref，返回明确的 nullable DOM 回调；nil 保留，非法函数沿用调用方消息。"
          :code $ quote $ defn normalize-ref (value-option message)
            let
                no-ref $ dom/option->js-nullish $ assert-type None
                  Option $ Fn (JsNullish dom/DomElement) (-> Unit)
              match value-option
                (:none) no-ref
                (:some value)
                  if (js-nullish? value) no-ref $ if (fn? value)
                    unsafe-coerce value $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                    raise message
          :schema $ quote $ Fn (Option RefInput) String
            -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
            :generics RefInput
            :features :js-ffi
            :open :decode
          :tags $ #{} :internal
          :tests $ []
            %{} 'TestEntry (:name |preserves-nil-and-callback)
              :code $ quote $ let
                  callback $ fn (_target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    , &unit
                assert=
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  normalize-ref None |expected-ref
                assert=
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  normalize-ref
                    Some $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , |expected-ref
                assert |ref-identity-preserved $ identical? callback $ normalize-ref (Some callback) |expected-ref
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |expected-ref) (:name |rejects-invalid-ref)
              :code $ quote $ normalize-ref (Some :invalid) |expected-ref
              :tags $ #{} :unit
        'ol $ %{} 'CodeEntry
          :code $ quote $ defmacro ol (props & children)
            quasiquote $ respo.core/create-element :ol ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'option $ %{} 'CodeEntry
          :code $ quote $ defmacro option (props & children)
            quasiquote $ respo.core/create-element :option ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'p $ %{} 'CodeEntry
          :code $ quote $ defmacro p (props & children)
            quasiquote $ respo.core/create-element :p ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'pick-state $ %{} 'CodeEntry
          :doc "|Read the component's own state from `states` as a typed value.\n\n`pick-state states TypeExpr default-state` returns `default-state` when the branch has no `:data` (or `:data` is nil). Otherwise it decodes the stored value with `try-decode-map-as` against `TypeExpr`, so the result has that type. A Struct written through `:: :states cursor state` and a plain Map restored from storage both decode to the same Struct. A value that does not match raises an error naming the failing path.\n\nUse it together with `state-cursor`, which reads the cursor for writing the state back."
          :code $ quote $ defmacro pick-state (states type-expr default-state)
            let
                raw-var $ gensym |raw
                value-var $ gensym |value
                message-var $ gensym |message
                retry-message-var $ gensym |retry-message
              quasiquote $ match (respo.core/&state-raw ~states)
                (:none) ~default-state
                (:some ~raw-var)
                  match
                    try-decode-map-as (respo.core/&state-shallow ~raw-var) ~type-expr
                    (:ok ~value-var) ~value-var
                    (:err ~message-var)
                      match
                        try-decode-map-as (respo.core/&state-plain ~raw-var) ~type-expr
                        (:ok ~value-var) ~value-var
                        (:err ~retry-message-var)
                          raise $ str "|[Respo] component state does not match its type: " ~message-var
          :examples $ [] $ quote
            pick-state
              &{} :cursor ([] :draft) :data |hello
              , 'String |
          :schema $ quote $ Macro (Expr Dynamic) (Expr Dynamic) (Expr Dynamic)
            -> $ Expr Dynamic
          :tests $ []
            %{} 'TestEntry (:name |reads-missing-stored-and-persisted)
              :code $ quote $ let
                  fallback $ respo.cursor/CursorTestState :draft | :locked? false :message |hint
                  saved $ respo.cursor/CursorTestState :draft |saved :locked? true :message |m
                assert= fallback $ pick-state
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , respo.cursor/CursorTestState fallback
                assert= fallback $ pick-state ({}) respo.cursor/CursorTestState fallback
                assert= fallback $ pick-state
                  &{} :data $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , respo.cursor/CursorTestState fallback
                assert= saved $ pick-state (&{} :data saved) respo.cursor/CursorTestState fallback
                assert= saved $ pick-state
                  &{} :cursor ([] :todolist) :data $ {} (:draft |saved) (:locked? true) (:message |m)
                  , respo.cursor/CursorTestState fallback
                assert= |draft $ pick-state
                  >>
                    &{} :task $ &{} :data |draft
                    , :task
                  , 'String |
            %{} 'TestEntry
              :expect-trap "|[Respo] component state does not match its type: "
              :name |rejects-mismatched-state
              :code $ quote $ pick-state (&{} :data 1) 'String |
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-nested-structs)
              :code $ quote $ let
                  saved $ respo.cursor/CursorTestState :draft |saved :locked? true :message |m
                  dynamic-state $ pick-state
                    &{} :data $ {} $ :child saved
                    Map Tag Dynamic
                    {}
                  nested-state $ pick-state
                    &{} :data $ [] saved
                    List respo.cursor/CursorTestState
                    []
                assert= true $ .some? $ try-struct->map
                  .unwrap $ get dynamic-state :child
                assert= saved $ .unwrap $ get dynamic-state :child
                assert= ([] saved) nested-state
        'pre $ %{} 'CodeEntry
          :doc "|Renders a <pre> element. Wrapper around create-element."
          :code $ quote $ defmacro pre (props & children)
            quasiquote $ respo.core/create-element :pre ~props ~@children
          :examples $ [] $ quote
            pre
              {} $ :style $ {} (:color :red)
              <> "|Code block"
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'props-style-map $ %{} 'CodeEntry
          :doc "|在 props 开放数据边界检查 :style，nil 视为空 map；样式值可以是 Option，none 和 nil 的项被去掉。"
          :code $ quote $ defn props-style-map (value-option)
            match value-option
              (:none) ({})
              (:some value)
                if (nil? value) ({})
                  match
                    try-decode-map-as value $ Map Dynamic Dynamic
                    (:ok style-map)
                      &map:fold-kv style-map ({})
                        fn (acc raw-k raw-v)
                          &let
                            style-key $ respo.util.format/read-style-key raw-k
                            match (resolve-prop-value raw-v)
                              (:some style-value)
                                &map:assoc acc style-key $ respo.util.format/read-css-value style-value
                              (:none) acc
                    (:err _)
                      raise $ str "|[Respo] expected :style to be a map, got: " $ to-lispy-string value
          :schema $ quote $ Fn (Option V)
            -> $ Map schema/StyleKey schema/CssValue
            :generics V
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |decodes-style-entries)
              :code $ quote $ do
                assert= ([])
                  style-entries $ props-style-map None
                assert=
                  [] ([] :color |red) ([] :width 4)
                  style-entries $ props-style-map $ Some
                    {} (:width 4) (:color |red)
                      :height $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                      :margin None
                assert=
                  [] $ [] :display :block
                  style-entries $ props-style-map $ Some
                    {} $ :display $ Some :block
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-style-value)
              :code $ quote $ props-style-map
                Some $ {} $ :display true
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-style-key)
              :code $ quote $ props-style-map
                Some $ {} $ 1 |red
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-style-key-with-absent-value)
              :code $ quote $ props-style-map
                Some $ {} $ 1
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
              :tags $ #{} :unit
        'realize-ssr! $ %{} 'CodeEntry
          :doc "|Adopt server-rendered DOM before the first client render. It compares the component tree to the existing HTML, attaches events by diffing a muted tree against the live tree, and mounts effects once. The live tree and shared dispatch reference are recorded before patches run, so events work immediately and later render! calls update handlers and dispatch without remounting."
          :code $ quote $ defn realize-ssr! (target element dispatch!)
            assert (calcit.js/instance? element-type target) "|1st argument should be an element"
            assert (component? element) "|2nd argument should be a component"
            let
                app-element $ match (js-nullish->option target.:first-element-child)
                  (:none) (raise "|Detected no element from SSR!")
                  (:some child) child
                deliver-event $ build-deliver-event *global-element *dispatch-fn
              compare-to-dom!
                respo.util.format/purify-render-node $ respo.schema/RenderNode :component element
                host-element app-element
              let
                  changes $ collect-patches $ fn (collect!)
                    find-element-diffs collect! ([]) ([]) (mute-element element) element
                    collect-mounting collect! ([]) ([]) element true
                reset! *dispatch-fn dispatch!
                reset! *global-element $ Some element
                patch-instance! changes target deliver-event
            , &unit
          :schema $ quote $ Fn dom/DomElement schema/Component
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'render! $ %{} 'CodeEntry
          :doc "|Synchronize a component tree to a mount target.\n\nThe first call mounts the app. Later calls diff against `*global-element` and patch the existing DOM. `dispatch!` is stored internally and used by generated event listeners to deliver action tuples.\n\nThe stored example wraps the call in a function so `check-examples` validates the public call shape without executing browser DOM effects."
          :code $ quote $ defn render! (target markup dispatch!)
            match (try-render! target markup dispatch!)
              (:ok _) &unit
              (:err err)
                raise $ schema/format-respo-error err
          :examples $ [] $ quote
            fn (mount-target component dispatch!)
              fn-type $ Fn (JsNullish dom/DomElement) schema/Component
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :js-ffi :state
              render! mount-target component dispatch!
          :schema $ quote $ Fn (JsNullish dom/DomElement) schema/Component
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry (:expect-trap |[Respo/render!]-expected-mount-target) (:name |rejects-nil-mount-target)
            :code $ quote $ render!
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish dom/DomElement
                    :features :js-ffi
                  , nil
              respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
              fn (op) &unit
            :tags $ #{} :unit
        'render-with! $ %{} 'CodeEntry
          :doc "|在受管理的 memo 帧内构建 Component 树，并在实际 DOM 渲染成功后提交缓存。零参数建树函数使嵌套 memo/data-list-> 调用位于帧内；建树或 DOM 渲染错误都会 abort 并保留上一次成功缓存。仅浏览器，SSR 可显式使用 begin/finish/abort memo 帧。"
          :code $ quote $ defn render-with! (target render-tree dispatch!)
            memo/with-memo-frame $ fn () $ render! target (render-tree) dispatch!
          :schema $ quote $ Fn (JsNullish dom/DomElement)
            Fn (-> schema/Component) (:features :pass)
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
          :tests $ []
            %{} 'TestEntry (:name |failed-dom-render-retains-committed-memo)
              :code $ quote $ let
                  run-probe $ fn ()
                    fn-type $ Fn (-> Unit) (:features :erased-cache :io :js-ffi :state)
                    let
                        calls $ ref 0
                        derive $ fn (value)
                          fn-type $ Fn Number (-> Number) (:features :state)
                          swap! calls inc
                          , value
                        component $ respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
                        noop-dispatch! $ fn (_op)
                          fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                          , &unit
                      memo/reset-component-caches!
                      memo/begin-memo-frame!
                      memo/memo-value-by :kept derive 1
                      memo/finish-memo-frame!
                      if
                        &= (&get-calcit-backend) :js
                        match
                          try-js $ render-with! nil
                            fn ()
                              fn-type $ Fn (-> schema/Component) (:features :erased-cache :state)
                              memo/memo-value-by :new derive 2
                              , component
                            , noop-dispatch!
                          (:ok _) (assert |expected-nil-target-failure false)
                          (:err _) &unit
                        do (memo/begin-memo-frame!) (memo/memo-value-by :new derive 2) (memo/abort-memo-frame!)
                      memo/begin-memo-frame!
                      assert= 1 $ memo/memo-value-by :kept derive 1
                      memo/finish-memo-frame!
                      assert= 2 @calls
                      memo/reset-component-caches!
                run-probe
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/render!]-expected-mount-target) (:name |rejects-nil-mount-target-with-stateful-builder)
              :code $ quote $ let
                  *count $ ref 0
                  null-target $ fn ()
                    fn-type $ Fn
                      -> $ JsNullish dom/DomElement
                      :features :js-ffi
                    , nil
                  build-tree $ fn ()
                    fn-type $ Fn (-> schema/Component) (:features :state)
                    swap! *count inc
                    respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
                  noop-dispatch! $ fn (_op)
                    fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                    , &unit
                memo/reset-component-caches!
                render-with! (null-target) build-tree noop-dispatch!
              :tags $ #{} :unit
        'rerender-app! $ %{} 'CodeEntry
          :doc "|Diffs the new element against the global element and patches the DOM. Used internally by render!. Browser-only (needs a DOM mount target); usage: `rerender-app! mount-target (comp-demo) *dispatch-fn`"
          :code $ quote $ defn rerender-app! (target element *dispatch-fn)
            match (try-rerender-app! target element *dispatch-fn)
              (:ok _) &unit
              (:err err)
                raise $ schema/format-respo-error err
          :schema $ quote $ Fn dom/DomElement schema/Component
            Ref $ Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'resolve-element-constructor $ %{} 'CodeEntry
          :doc "|Resolves the browser Element constructor behind an explicit JavaScript FFI function so element-type remains a value rather than a zero-argument function."
          :code $ quote $ defn resolve-element-constructor ()
            if (calcit.js/exists? js/globalThis.Element) js/globalThis.Element js/Error
          :schema $ quote $ Fn
            -> $ JsNullish JsObject
            :features :js-ffi
        'resolve-prop-value $ %{} 'CodeEntry
          :doc "|A prop or style value as an Option: an Option stays as it is, nil and undefined become none, any other value is present. Absent values leave the attribute out."
          :code $ quote $ defn resolve-prop-value (value)
            cond
                js-nullish? value
                , None
              (identical? value js/undefined) None
              true $ match
                try-decode-map-as value $ Option Dynamic
                (:ok opt)
                  match opt
                    (:none) None
                    (:some inner)
                      Some $ respo.schema/state-value inner
                (:err _)
                  Some $ respo.schema/state-value value
          :schema $ quote $ Fn V
            -> $ Option schema/StateValue
            :generics V
            :features :erased-cache :js-ffi
            :open :decode
        'resolve-show-child $ %{} 'CodeEntry
          :code $ quote $ defn resolve-show-child (value)
            if (js-present? value)
              match value
                (Element el) (Some el)
                (Component comp) (Some comp)
                (RenderNode node) (Some node)
                (Option opt) opt
              , None
          :schema $ quote $ Fn (JsNullish schema/ChildNode)
            -> $ Option schema/ChildPresent
            :features :js-ffi
        'run-effect-ops! $ %{} 'CodeEntry
          :code $ quote $ defn run-effect-ops! (items target)
            &doseq (op items)
              let
                  run-checked! $ fn (run!)
                    fn-type $ Fn
                      Fn dom/DomElement $ -> Unit
                      -> Unit
                    &let
                      cb $ respo.util.detect/expect-function run! "|[Respo/test] expected effect callback"
                      cb target
                    , &unit
                match op
                  (:effect-mount _coord _n-coord run!) (run-checked! run!)
                  (:effect-unmount _coord _n-coord run!) (run-checked! run!)
                  (:effect-before-update _coord _n-coord run!) (run-checked! run!)
                  (:effect-update _coord _n-coord run!) (run-checked! run!)
                  _ &unit
            , &unit
          :schema $ quote $ Fn (List schema/DomPatch) dom/DomElement (-> Unit) (:features :js-ffi)
        'run-error-boundary $ %{} 'CodeEntry
          :code $ quote $ defn run-error-boundary (fallback child)
            if
              &= (&get-calcit-backend) :js
              match
                try-js $ child
                (:ok value) value
                (:err error) (fallback error)
              child
          :schema $ quote $ Fn
            Fn String (-> Value) (:features :erased-cache :io :js-ffi :state)
            Fn (-> Value) (:features :erased-cache :io :js-ffi :state)
            -> Value
            :generics Value
            :features :erased-cache :io :js-ffi :state
        'run-first-task! $ %{} 'CodeEntry
          :code $ quote $ defn run-first-task! (tasks)
            let
                task! $ &list:nth tasks 0
              if (fn? task!) (task!) (raise "|[Respo/test] expected queued task callback")
              , &unit
          :schema $ quote $ Fn (List Dynamic) (-> Unit) (:features :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |checks-queued-task-callability)
              :code $ quote $ let
                  calls $ ref 0
                run-first-task! $ [] $ fn () (swap! calls inc)
                assert= 1 @calls
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo/test] expected queued task callback") (:name |rejects-non-callable-task)
              :code $ quote $ run-first-task! ([] 42)
              :tags $ #{} :unit
        'script $ %{} 'CodeEntry
          :code $ quote $ defmacro script (props & children)
            quasiquote $ respo.core/create-element :script ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'select $ %{} 'CodeEntry
          :code $ quote $ defmacro select (props & children)
            quasiquote $ respo.core/create-element :select ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'show $ %{} 'CodeEntry
          :doc "|Conditional rendering macro. Accepts one child and an optional fallback without introducing hidden component state. Without a fallback it yields an Option: `Option :some child` when the condition holds, `Option :none` otherwise. Element children and component bodies leave none out, so no implicit nil branch reaches the caller."
          :code $ quote $ defmacro show (condition & branches)
            let
                branch-count $ count branches
              when
                not $ and (>= branch-count 1) (<= branch-count 2)
                raise |[Respo/show]-expected-a-child-and-an-optional-fallback
              match (destruct-list branches)
                (:none)
                  raise |[Respo/show]-expected-a-child-and-an-optional-fallback
                (:some child rest-branches)
                  match (destruct-list rest-branches)
                    (:some fallback _)
                      quasiquote $ if ~condition ~child ~fallback
                    (:none)
                      quasiquote $ if ~condition (respo.core/resolve-show-child ~child) (Option :none)
          :examples $ [] $ quote
            show true
              div ({}) (<> |Ready)
              div ({}) (<> |Loading)
          :schema $ quote $ Macro (Expr Dynamic)
            & $ Expr Dynamic
            -> $ Expr Dynamic
          :tests $ [] $ %{} 'TestEntry (:name |selects-one-branch)
            :code $ quote $ let
                child $ <> |child
                fallback $ <> |fallback
              assert |true-without-fallback-is-some $ =
                Some $ assert-type child schema/ChildPresent
                show true child
              assert |false-without-fallback-is-none $ = None $ show false child
              assert |nested-show-flattens $ = None $ show true (show false child)
              assert |false-selects-fallback $ = fallback $ show false child fallback
            :tags $ #{} :unit
        'some-effect-callback $ %{} 'CodeEntry
          :code $ quote $ defn some-effect-callback (callback) (Some callback)
          :schema $ quote $ Fn
            Fn dom/DomElement $ -> Unit
            -> $ Option $ Fn dom/DomElement (-> Unit)
        'some-enqueue $ %{} 'CodeEntry
          :code $ quote $ defn some-enqueue (enqueue!) (Some enqueue!)
          :schema $ quote $ Fn
            Fn
              Fn $ -> Unit
              -> Unit
            -> $ Option $ Fn
              Fn $ -> Unit
              -> Unit
        'span $ %{} 'CodeEntry
          :doc "|create a span element with properties and children. first argument is a hashmap for properties, rest arguments are children elements."
          :code $ quote $ defmacro span (props & children)
            quasiquote $ respo.core/create-element :span ~props ~@children
          :examples $ []
            quote $ span ({}) (<> |text)
            quote $ span $ {} (:class-name |highlight)
            quote $ span
              {} $ :style $ {} (:color |blue)
              <> |Blue
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'state-cursor $ %{} 'CodeEntry
          :doc "|Read the state cursor from `states` (the value `>>` returns). Missing or nil cursors become an empty list; a cursor that is not a list raises an error. Send it back with `:: :states cursor new-state`."
          :code $ quote $ defn state-cursor (states)
            if (js-nullish? states) ([])
              match
                try-decode-map-as states $ Map Dynamic Dynamic
                (:ok states-map)
                  match (&map:get states-map :cursor)
                    (:some raw)
                      if (nil? raw) ([])
                        match
                          try-decode-map-as raw $ List Dynamic
                          (:ok cursor) (map cursor respo.util.list/read-coord-key)
                          (:err _)
                            raise $ str "|[Respo] expected states cursor as a list, got: " $ str raw
                    (:none) ([])
                (:err _)
                  raise $ str "|[Respo] expected states as a map, got: " $ str states
          :examples $ [] $ quote
            state-cursor $ >> ({}) :todolist
          :schema $ quote $ Fn StateInput
            -> $ List schema/CoordKey
            :generics StateInput
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |reads-cursor)
              :code $ quote $ do
                assert= ([])
                  state-cursor $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                assert= ([])
                  state-cursor $ &{} :data 1
                assert= ([] :tasks |task-1)
                  state-cursor $ >>
                    >> ({}) :tasks
                    , |task-1
            %{} 'TestEntry (:name |mixed-paths-extra-fields-and-missing-states)
              :code $ quote $ let
                  root $ {}
                    :data $ schema/state-value |root-data
                    :extra $ schema/state-value 99
                    :panel $ schema/state-value $ {}
                      |row-1 $ schema/state-value $ {}
                        7 $ schema/state-value $ {} (:data |leaf) (:meta true)
                  leaf-branch $ >>
                    >> (>> root :panel) |row-1
                    , 7
                  missing-branch $ >> leaf-branch :absent
                assert= ([] :panel |row-1 7) (state-cursor leaf-branch)
                assert= ([] :panel |row-1 7 :absent) (state-cursor missing-branch)
                assert= |leaf $ pick-state leaf-branch 'String |fallback
                assert= |fallback $ pick-state missing-branch 'String |fallback
                assert=
                  Some $ schema/state-value true
                  get leaf-branch :meta
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|[Respo] expected states cursor as a list") (:name |rejects-non-list-cursor)
              :code $ quote $ state-cursor
                {} $ :cursor :not-a-list
              :tags $ #{} :unit
        'strong $ %{} 'CodeEntry
          :code $ quote $ defmacro strong (props & children)
            quasiquote $ respo.core/create-element :strong ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'stub-dom-target $ %{} 'CodeEntry
          :doc "|Test helper: stand in any value for the DOM element an effect receives, so native tests can drive `respo.schema/EffectParams` without a browser."
          :code $ quote $ defn stub-dom-target (value) (unsafe-coerce value 'respo.dom/DomElement)
          :schema $ quote $ Fn T (-> dom/DomElement) (:generics T) (:features :js-ffi)
        'style $ %{} 'CodeEntry
          :doc "|Creates HTML style element for defining CSS styles.\n\nParameters:\n  props - Attribute map, can include standard HTML attributes for style elements\n  & children - Variable arguments for child elements, typically CSS style content\n\nReturns:\n  Created style element component\n\nUsed to dynamically define CSS styles within components, supports nested and dynamic style generation."
          :code $ quote $ defmacro style (props & children)
            quasiquote $ respo.core/create-element :style ~props ~@children
          :examples $ [] $ quote
            style $ {} $ :innerHTML "|body { margin: 0; padding: 0; }"
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'style-entries $ %{} 'CodeEntry
          :code $ quote $ defn style-entries (styles)
            map
              sort
                .to-list $ keys styles
                , &compare
              fn (k)
                fn-type $ Fn schema/StyleKey $ -> (Tuple schema/StyleKey schema/CssValue)
                match (get styles k)
                  (:some v) ([] k v)
                  (:none)
                    raise "|[Respo] missing style key while sorting style entries"
          :schema $ quote $ Fn (Map schema/StyleKey schema/CssValue)
            -> $ List $ Tuple schema/StyleKey schema/CssValue
        'textarea $ %{} 'CodeEntry
          :code $ quote $ defmacro textarea (props & children)
            quasiquote $ respo.core/create-element :textarea ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
          :tests $ []
            %{} 'TestEntry (:name |paste-event-prop)
              :code $ quote $ let
                  handler $ event-fn (_event _dispatch!) &unit
                  element $ textarea $ {}
                    :on-paste $ respo.schema/state-value handler
                assert= handler $ .unwrap $ get (:event element) :paste
                assert= ([]) (:attrs element)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |accepts-props-from-a-variable-map)
              :code $ quote $ let
                  props $ {} (:placeholder |example) (:value |text)
                  node $ textarea props
                assert= :textarea $ :name node
                assert=
                  [] ([] :placeholder |example) ([] :value |text)
                  :attrs node
              :tags $ #{} :regression :unit
        'title $ %{} 'CodeEntry
          :code $ quote $ defmacro title (props & children)
            quasiquote $ respo.core/create-element :title ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'try-mount-app! $ %{} 'CodeEntry
          :doc "|Result-returning variant of mount-app! that rolls back *global-element if initial effect patching fails."
          :code $ quote $ defn try-mount-app! (target element *dispatch-fn)
            when schema/dev? $ warn-mount-target-inline-style! target
            let
                deliver-event $ build-deliver-event *global-element *dispatch-fn
              activate-instance! element target deliver-event
              let
                  changes $ collect-patches $ fn (collect!)
                    collect-mounting collect! ([]) ([]) element true
                reset! *global-element $ Some element
                match (try-patch-instance! changes target deliver-event)
                  (:ok _) (Result :ok &unit)
                  (:err err)
                    do
                      reset! *global-element $ assert-type None $ Option schema/Component
                      Result :err err
          :schema $ quote $ Fn dom/DomElement schema/Component
            Ref $ Fn *dispatch-op (-> Unit) (:features :io :state)
            -> $ Result Unit schema/RespoError
            :features :io :js-ffi :state
        'try-render! $ %{} 'CodeEntry
          :doc "|Synchronize a component tree to a mount target, returning Result Unit RespoError so callers can inspect structured component/DOM diagnostics instead of catching raw exceptions."
          :code $ quote $ defn try-render! (target markup dispatch!) (reset! *dispatch-fn dispatch!)
            if (js-nullish? target)
              let
                  empty-coord $ assert-type ([]) (List schema/CoordKey)
                  empty-n-coord $ assert-type ([]) (List Number)
                Result :err $ schema/RespoError :kind :missing-mount-target :op :render :coord empty-coord :n-coord empty-n-coord :detail "|mount target DOM element is null or undefined" :hint "|Ensure the DOM container exists before calling render! or try-render!."
              match @*global-element
                (:none) (try-mount-app! target markup *dispatch-fn)
                (:some _) (try-rerender-app! target markup *dispatch-fn)
          :schema $ quote $ Fn (JsNullish dom/DomElement) schema/Component
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> $ Result Unit schema/RespoError
            :features :io :js-ffi :state
          :tests $ [] $ %{} 'TestEntry (:name |returns-structured-err-on-nil-target)
            :code $ quote $ let
                make-nil-target $ fn ()
                  fn-type $ Fn
                    -> $ JsNullish dom/DomElement
                    :features :js-ffi
                  , nil
                comp $ respo.schema/Component :name :comp-test :effects ([]) :listeners ([]) :tree None
                res $ respo.core/try-render! (make-nil-target) comp $ fn (_op) &unit
              match res
                (:ok _) (assert "|expected err on nil mount target" false)
                (:err err)
                  do
                    assert= :missing-mount-target $ :kind err
                    assert= :render $ :op err
                    assert "|formatted message keeps legacy substring" $ includes? (respo.schema/format-respo-error err) |[Respo/render!]-expected-mount-target
        'try-rerender-app! $ %{} 'CodeEntry
          :doc "|Result-returning variant of rerender-app! that restores the previous *global-element snapshot if DOM patching fails, preventing cascading desync errors."
          :code $ quote $ defn try-rerender-app! (target element *dispatch-fn)
            match @*global-element
              (:none) (try-mount-app! target element *dispatch-fn)
              (:some old-element)
                if (identical? old-element element) (Result :ok &unit)
                  let
                      deliver-event $ build-deliver-event *global-element *dispatch-fn
                      changes-list $ collect-patches $ fn (collect!)
                        find-element-diffs collect! ([]) ([]) old-element element
                    match @*changes-logger
                      (:none) &unit
                      (:some logger) (logger old-element element changes-list)
                    reset! *global-element $ Some element
                    match (try-patch-instance! changes-list target deliver-event)
                      (:ok _) (Result :ok &unit)
                      (:err err)
                        do
                          reset! *global-element $ Some old-element
                          Result :err err
          :schema $ quote $ Fn dom/DomElement schema/Component
            Ref $ Fn *dispatch-op (-> Unit) (:features :io :state)
            -> $ Result Unit schema/RespoError
            :features :io :js-ffi :state
        'type-inline-style-expr $ %{} 'CodeEntry
          :code $ quote $ defn type-inline-style-expr (x)
            if (list? x)
              if (empty? x) x $ let
                  head $ &list:nth x 0
                cond
                    &= '{} head
                    loop
                        idx 1
                        acc $ assert-type ([] '{}) (List Dynamic)
                      if
                        >= idx $ count x
                        , acc $ let
                            pair $ &list:nth x idx
                          if
                            and (list? pair)
                              >= (count pair) 2
                            let
                                key $ &list:nth pair 0
                                raw-val $ &list:nth pair 1
                                typed-key $ quasiquote $ assert-type ~key respo.schema/StyleKey
                                typed-val $ if
                                  or (nil? raw-val) (&= raw-val 'nil)
                                  quasiquote $ assert-type (calcit.core/Option :none) (calcit.core/Option respo.schema/CssValue)
                                  quasiquote $ assert-type ~raw-val $ JsNullish respo.schema/CssEntryValue
                              recur (inc idx)
                                append acc $ assert-type ([] typed-key typed-val) Dynamic
                            recur (inc idx) (append acc pair)
                  (and (&= 'Some head) (&= 2 (count x)))
                    let
                        inner $ &list:nth x 1
                      assert-type
                        [] 'Some $ type-inline-style-expr inner
                        , Dynamic
                  true x
              , x
          :schema $ quote $ Fn Dynamic (-> Dynamic) (:open :reflect)
          :tags $ #{} :internal
        'type-props-style-literals $ %{} 'CodeEntry
          :code $ quote $ defn type-props-style-literals (props)
            if (list? props)
              if (empty? props) props $ if
                &= '{} $ &list:nth props 0
                loop
                    idx 1
                    acc $ assert-type ([] '{}) (List Dynamic)
                  if
                    >= idx $ count props
                    , acc $ let
                        pair $ &list:nth props idx
                      if
                        and (list? pair)
                          >= (count pair) 2
                          &= :style $ &list:nth pair 0
                        let
                            raw-style $ &list:nth pair 1
                            typed-style $ type-inline-style-expr raw-style
                          recur (inc idx)
                            append acc $ assert-type ([] :style typed-style) Dynamic
                        recur (inc idx) (append acc pair)
                , props
              if
                &= (quote nil) props
                assert-type
                  [] $ quote {}
                  , Dynamic
                , props
          :schema $ quote $ Fn Dynamic (-> Dynamic) (:open :reflect)
          :tags $ #{} :internal
        'ul $ %{} 'CodeEntry
          :code $ quote $ defmacro ul (props & children)
            quasiquote $ respo.core/create-element :ul ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr schema/Element
        'warn-mount-target-inline-style! $ %{} 'CodeEntry
          :doc "|Warn in dev mode when the mount target element carries a non-empty inline style attribute on first mount (for example, leftover boot-splash styles) without mutating user styles."
          :code $ quote $ defn warn-mount-target-inline-style! (target)
            match
              js-nullish->option $ target .get-attribute |style
              (:some raw-style)
                let
                    trimmed $ trim raw-style
                  when
                    not $ blank? trimmed
                    let
                        raw-id target.:id
                        raw-tag target.:tag-name
                        id-part $ if (blank? raw-id) | $ str |# raw-id
                        tag-part $ if (blank? raw-tag) |ELEMENT raw-tag
                      js/console.warn $ str "|[Respo] mount target <" tag-part id-part "|> has an inline style attribute (style=" trimmed "|). activate-instance! clears innerHTML on first mount, but keeps attributes on the mount container. If this style came from a boot splash or loading placeholder, move it onto a child element inside the mount container (or clear it before calling render!) so it does not affect your mounted app."
              (:none) &unit
            , &unit
          :schema $ quote $ Fn dom/DomElement (-> Unit) (:features :io :js-ffi)
        'with-attrs $ %{} 'CodeEntry
          :doc "|Merge serialized DOM attributes (Map<Tag, String>) into an Element without changing its children, event handlers, ref or styles. New values replace attributes with the same Tag; the result retains canonical Tag ordering. Use common props with create-element and this helper for SVG/custom attributes. Convert numbers explicitly with to-string; this is not an event/style props entry."
          :code $ quote $ defn with-attrs (element attrs)
            let
                retained $ filter (:attrs element)
                  fn (pair)
                    not $ attrs.contains-key? $ decode-map-as (&list:nth pair 0) 'Tag
                combined $ concat retained $ attrs.to-list
              element.assoc :attrs $ sort combined $ fn (x y)
                &compare (&list:nth x 0) (&list:nth y 0)
          :schema $ quote $ Fn schema/Element (Map Tag String) (-> schema/Element)
          :tests $ [] $ %{} 'TestEntry (:name |merge-preserves-element)
            :code $ quote $ let
                original $ create-element :svg $ {} (:class-name |common) (:id |before)
                extended $ with-attrs original $ {} (:width |320) (:id |after)
              assert=
                [] ([] :class-name |common) ([] :id |after) ([] :width |320)
                :attrs extended
              assert=
                [] ([] :class-name |common) ([] :id |before)
                :attrs original
              assert= (:children original) (:children extended)
              assert= (:event original) (:event extended)
              assert= original $ with-attrs original $ {}
      :ns $ %{} 'NsEntry
        :doc "|provide core APIs for Respo, many of them are elements. if expected element is not defined yet, use `create-element :tag-name ...` to use it dynamically.\n"
        :code $ quote $ ns respo.core
          :require
            respo.controller.resolve :refer $ build-deliver-event
            respo.render.diff :refer $ find-element-diffs
            respo.render.effect :refer $ collect-mounting
            respo.util.format :refer $ purify-element mute-element
            respo.ffi.browser :refer $ host-element
            respo.controller.client :refer $ activate-instance! patch-instance! try-patch-instance!
            respo.util.list :refer $ pick-attrs pick-event val-exists?
            respo.schema :as schema
            respo.util.dom :refer $ compare-to-dom!
            respo.util.detect :refer $ component? element? effect? listener? expect-function component-tree
            respo.memo :as memo
            js-ffi.shared :as shared
            respo.render.events :as events
            respo.dom :as dom
    'respo.css $ %{} 'FileEntry
      :defs $ {}
        '*style-caches $ %{} 'CodeEntry (:doc "|Atom for caching style information.")
          :code $ quote $ defref *style-caches ({})
          :schema $ quote $ Ref (Map String StyleCacheEntry)
        '*style-indices-in-nodejs $ %{} 'CodeEntry
          :code $ quote $ defref *style-indices-in-nodejs ({})
          :schema $ quote $ Ref (Map String Number)
        '*style-list-in-nodejs $ %{} 'CodeEntry
          :code $ quote $ defref *style-list-in-nodejs ([])
          :schema $ quote $ Ref (List String)
        'StyleCacheEntry $ %{} 'CodeEntry
          :code $ quote $ defstruct StyleCacheEntry
            :rules $ Map respo.schema/CssEntryKey respo.schema/CssEntryValue
            :el $ JsNullish respo.css/StyleElement
          :schema $ quote StructDef
        'StyleElement $ %{} 'CodeEntry (:doc "|样式缓存使用的宿主元素合同：仅包含 id 和 innerHTML。")
          :code $ quote $ deftrait StyleElement (:id 'String) (:inner-html 'String)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :inner-html |innerHTML
          :schema $ quote Trait
        'StyleSymbolMeta $ %{} 'CodeEntry
          :code $ quote $ defstruct StyleSymbolMeta (:ns String) (:val String) (:at-def String) (:kind Tag)
            :location $ List Number
          :schema $ quote StructDef
        'cache-node-style! $ %{} 'CodeEntry
          :doc "|Store one CSS block per style name in Node, preserving first registration order. Repeated blocks reuse their position; changed blocks replace it. Clearing the public CSS list resets the index cache on the next registration."
          :code $ quote $ defn cache-node-style! (style-name css-block)
            if (empty? @*style-list-in-nodejs)
              do
                reset! *style-indices-in-nodejs $ assert-type ({}) (Map String Number)
                , &unit
              , &unit
            match (get @*style-indices-in-nodejs style-name)
              (:some index)
                match (nth @*style-list-in-nodejs index)
                  (:some existing)
                    if
                      not $ = existing css-block
                      do
                        swap! *style-list-in-nodejs
                          fn (container key value) (.assoc container key value)
                          , index css-block
                        , &unit
                      , &unit
                  (:none) &unit
              (:none)
                let
                    index $ count @*style-list-in-nodejs
                  swap! *style-list-in-nodejs append css-block
                  swap! *style-indices-in-nodejs
                    fn (container key value) (.assoc container key value)
                    , style-name index
                  , &unit
            , style-name
          :schema $ quote $ Fn String String (-> String) (:features :state)
        'create-style! $ %{} 'CodeEntry
          :code $ quote $ defn create-style! (style-name rules)
            if nodejs?
              cache-node-style! style-name $ render-css-block style-name rules
              match (get @*style-caches style-name)
                (:some cached)
                  let
                      cached-entry $ assert-type cached StyleCacheEntry
                    if
                      &= rules $ :rules cached-entry
                      , style-name $ let
                          style-el $ present-element $ :el cached-entry
                          css-block $ render-css-block style-name rules
                        calcit.js/set! style-el.:inner-html css-block
                        reset! *style-caches $ .assoc @*style-caches style-name $ StyleCacheEntry :rules rules :el style-el
                        , style-name
                (:none)
                  let
                      css-block $ render-css-block style-name rules
                      style-el $ present-element $ js/document.createElement |style
                    calcit.js/set! style-el.:inner-html css-block
                    calcit.js/set! style-el.:id style-name
                    js/document.head.appendChild style-el
                    reset! *style-caches $ .assoc @*style-caches style-name $ StyleCacheEntry :rules rules :el style-el
                    , style-name
          :schema $ quote $ Fn String (Map respo.schema/CssEntryKey respo.schema/CssEntryValue) (-> String) (:features :js-ffi :state)
        'defstyle $ %{} 'CodeEntry
          :doc "|a macro for turning CSS rules into className, and only works for JavaScript.\n\nuse `defstyle` like:\n\n```cirru\ndefstyle style-demo $ {}\n  |& $ {} (:color :red)\n  \"|&:hover\" $ {}\n    :background-color :blue\n```\n\nwhere `&` refers to current element.\n\nIn the rules, it's nested hashmaps. `|&` and `|&:hover` are CSS queries. and in nested hashmaps there are CSS properties defined in calcit data.\n"
          :code $ quote $ defmacro defstyle (style-name rules) (warn-style-literals rules) &unit &unit
            let
                style-ns $ match
                  try-decode-map-as (&extract-code-into-edn style-name) StyleSymbolMeta
                  (:ok meta)
                    Some $ :ns meta
                  (:err _) None
                ns-str $ match style-ns
                  (:some style-ns)
                    match (try-decode-map-as style-ns String)
                      (:ok value) value
                      (:err _) (raise "|defstyle expected a namespaced symbol")
                  (:none) (raise "|defstyle expected a namespaced symbol")
                style-name-str $ str
                  -> (calcit.core/to-string style-name) (&str:replace |! |_EX_) (&str:replace |? |_QU_)
                  , |__ $ -> ns-str (&str:replace |. |_)
                typed-rules $ type-style-literals rules
              quasiquote $ def ~style-name $ create-style! ~style-name-str ~typed-rules
          :examples $ []
            quote $ defstyle style-button $ {}
              |& $ {} $ :color |blue
              |&:hover $ {} $ :transform "|scale(1.04)"
            quote $ defstyle style-input $ {}
              |& $ {} (:font-size |16px) (:padding "|0px 8px") (:background-color "|hsl(0,0%,94%)")
            quote $ defstyle style-bold $ {}
              |& $ {} $ :font-weight "|bold !important"
            quote $ defstyle style-space $ {}
              |& $ {} (:height 1) (:width 1) (:display :inline-block)
            quote $ defstyle style-global $ {}
              |& $ {} (:font-family |Avenir,Verdana) ('contained "|@media only screen and (max-width: 600px)") (:background-color "|hsl(0,0%,90%)")
            quote $ defstyle style-absolute $ {}
              |& $ {} (:position :absolute) (:top 0) (:left 0)
            quote $ defstyle style-card $ {}
              |& $ {} (:border-radius |8px) (:box-shadow "|0 2px 8px rgba(0,0,0,0.1)") (:padding |16px)
            quote $ defstyle style-flex $ {}
              |& $ {} (:display :flex) (:align-items :center) (:justify-content :space-between)
            quote $ defstyle style-link $ {}
              |& $ {} (:color |blue) (:text-decoration :none)
              |&:hover $ {} $ :text-decoration :underline
            quote $ defstyle style-text $ {}
              |& $ {} (:font-size |14px) (:line-height |1.6) (:color "|hsl(0,0%,20%)")
              |&::before $ {} $ :content "|\"→ \""
            quote $ defstyle style-nil-declaration $ {}
              |& $ {} (:color nil) (:width 4)
          :schema $ quote $ Macro SyntaxSymbol SyntaxList
            -> $ Expr String
            :capabilities :log
        'detect-nodejs? $ %{} 'CodeEntry
          :doc "|Detects Node.js behind an explicit JavaScript FFI function so nodejs? remains a Boolean value."
          :code $ quote $ defn detect-nodejs? () (js-present? js/globalThis.process)
          :schema $ quote $ Fn (-> Bool) (:features :js-ffi)
        'map-entries $ %{} 'CodeEntry
          :code $ quote $ defn map-entries (value)
            match
              try-decode-map-as value $ Map respo.schema/CssEntryKey respo.schema/CssEntryValue
              (:ok m) (&map:to-list m)
              (:err _) ([])
          :schema $ quote $ Fn Dynamic
            -> $ List $ Tuple respo.schema/CssEntryKey respo.schema/CssEntryValue
            :features :erased-cache
            :open :decode
        'nodejs? $ %{} 'CodeEntry
          :code $ quote $ def nodejs? (detect-nodejs?)
          :schema $ quote Bool
        'present-element $ %{} 'CodeEntry (:doc "|在 DOM 边界确认样式元素存在。")
          :code $ quote $ defn present-element (value)
            if (js-present? value) (js-cast value 'respo.css/StyleElement) (raise |[Respo]-expected-a-DOM-element-for-style-cache)
          :schema $ quote $ Fn (JsNullish T) (-> StyleElement) (:generics T) (:features :js-ffi)
        'render-css-block $ %{} 'CodeEntry
          :doc "|Generates a CSS string block from a map of style rules."
          :code $ quote $ defn render-css-block (style-name rules)
            let
                entries $ match
                  try-decode-map-as rules $ Map Dynamic Dynamic
                  (:ok rules-map) (&map:to-list rules-map)
                  (:err _)
                    raise $ str "|render-css-block expected a map of rules, got: " $ to-lispy-string rules
              loop
                  acc |
                  xs entries
                if (empty? xs) acc $ let
                    pair $ respo.util.list/first-pair xs
                    k $ respo.util.list/pair-key-text pair
                    raw-styles $ respo.util.list/pair-value pair
                    styles-map $ match
                      try-decode-map-as raw-styles $ Map Dynamic Dynamic
                      (:ok m) m
                      (:err _)
                        raise $ str "|render-css-block expected a style map, got: " $ to-lispy-string raw-styles
                    class-rule $ str |. style-name
                    rule-name $ &str:replace (&str:replace k |$0 class-rule) |& class-rule
                    contained $ calcit.core/get styles-map :contained
                    entries-in-block $ &map:to-list styles-map
                    declarations $ filter entries-in-block $ fn (entry)
                      and
                        .err? $ try-decode-map-as (&list:nth entry 1) (Map Dynamic Dynamic)
                        not $ &= :contained $ &list:nth entry 0
                    nested-blocks $ map
                      &list:sort-by
                        filter entries-in-block $ fn (entry)
                          .ok? $ try-decode-map-as (&list:nth entry 1) (Map Dynamic Dynamic)
                        , respo.util.list/pair-key-text
                      fn (entry)
                        str (respo.util.list/pair-key-text entry) (char-from-code 32) |{ &newline
                          style->string $ respo.css/map-entries $ &list:nth entry 1
                          , &newline |}
                    css-line $ cond
                        empty? nested-blocks
                        style->string declarations
                      (empty? declarations) (calcit.core/join-string nested-blocks &newline)
                      true $ str (style->string declarations) &newline $ calcit.core/join-string nested-blocks &newline
                    block $ match contained
                      (:some contained)
                        if (calcit.core/non-nil? contained)
                          str contained (char-from-code 32) |{ &newline rule-name (char-from-code 32) |{ &newline css-line &newline |} &newline |}
                          str rule-name (char-from-code 32) |{ &newline css-line &newline |}
                      (:none)
                        str rule-name (char-from-code 32) |{ &newline css-line &newline |}
                    next-acc $ if (empty? acc) block $ str acc &newline &newline block
                  recur next-acc $ &list:rest xs
          :schema $ quote $ Fn String Dynamic (-> String) (:features :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |renders-nested-blocks)
              :code $ quote $ do
                assert= "|.box {\ncolor:red;\n}" $ render-css-block |box $ {}
                  |& $ {} $ :color :red
                assert= "|@keyframes pulse {\nfrom {\nopacity:0.45;\n}\nto {\nopacity:1;\n}\n}" $ render-css-block |box $ {}
                  "|@keyframes pulse" $ {}
                    |to $ {} $ :opacity 1
                    |from $ {} $ :opacity 0.45
                assert= "|@media (max-width: 600px) {\n.box {\nwidth:4px;\n}\n}" $ render-css-block |box $ {}
                  |& $ {} (:width 4) (:contained "|@media (max-width: 600px)")
              :tags $ #{} :unit
            %{} 'TestEntry (:name |renders-typed-defstyle-nil-declaration)
              :code $ quote $ let
                  rendered $ render-css-block |nil-rule $ {}
                    |& $ {}
                      :color $ assert-type None $ Option respo.schema/CssValue
                      :width 4
                assert |includes-selector $ &str:includes? rendered "|.nil-rule {"
                assert |includes-empty-color $ &str:includes? rendered |color:;
                assert |includes-width-px $ &str:includes? rendered |width:4px;
              :tags $ #{} :regression :unit
        'resolve-element-constructor $ %{} 'CodeEntry
          :code $ quote $ defn resolve-element-constructor ()
            if (js-present? js/globalThis.Element) js/globalThis.Element js/Error
          :schema $ quote $ Fn
            -> $ JsNullish JsObject
            :features :js-ffi
        'type-style-literals $ %{} 'CodeEntry
          :code $ quote $ defn type-style-literals (x)
            if (list? x)
              if (empty? x) x $ if
                &= '{} $ &list:nth x 0
                let
                    typed-map $ loop
                        idx 1
                        acc $ assert-type ([] '{}) (List Dynamic)
                      if
                        >= idx $ count x
                        , acc $ let
                            pair $ &list:nth x idx
                          if
                            and (list? pair)
                              >= (count pair) 2
                            let
                                key $ &list:nth pair 0
                                raw-val $ &list:nth pair 1
                                typed-key $ quasiquote $ assert-type ~key respo.schema/CssEntryKey
                                inner-val $ if
                                  or (nil? raw-val) (&= raw-val 'nil)
                                  quasiquote $ assert-type (calcit.core/Option :none) (calcit.core/Option respo.schema/CssValue)
                                  type-style-literals raw-val
                                typed-val $ quasiquote $ assert-type ~inner-val respo.schema/CssEntryValue
                              recur (inc idx)
                                append acc $ assert-type ([] typed-key typed-val) Dynamic
                            , acc
                  quasiquote $ assert-type ~typed-map $ Map respo.schema/CssEntryKey respo.schema/CssEntryValue
                , x
              , x
          :schema $ quote $ Fn Dynamic (-> Dynamic) (:open :reflect)
        'warn-style-literals $ %{} 'CodeEntry
          :code $ quote $ defn warn-style-literals (x)
            if (list? x)
              if (empty? x) &unit $ if
                &= '{} $ &list:nth x 0
                loop
                    idx 1
                  fn-type $ Fn Number (-> Unit) (:features :io :js-ffi)
                  if
                    >= idx $ &list:count x
                    , &unit $ let
                        pair $ &list:nth x idx
                      if (list? pair)
                        if
                          < (&list:count pair) 2
                          raise "|defstyle expected a property pair with a value"
                          let
                              value $ &list:nth pair 1
                            when
                              &> (&list:count pair) 2
                              println |defstyle-extra-tokens
                            warn-style-literals value
                            recur $ inc idx
                        raise "|defstyle expected a List property pair"
                , &unit
              , &unit
          :schema $ quote $ Fn Dynamic (-> Unit) (:features :io :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |returns-unit-for-non-enum)
              :code $ quote $ do (warn-style-literals |plain) (assert |non-enum-style-is-accepted true)
            %{} 'TestEntry (:name |accepts-list-source-and-empty-input)
              :code $ quote $ do
                assert= &unit $ warn-style-literals $ []
                assert= &unit $ warn-style-literals $ quote
                  {} (:color :red)
                    |&:hover $ {} $ :color :blue
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|defstyle expected a List property pair") (:name |rejects-non-list-property-pair)
              :code $ quote $ warn-style-literals
                quote $ {} |bad
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|defstyle expected a property pair with a value") (:name |rejects-property-without-value)
              :code $ quote $ warn-style-literals
                quote $ {} $ :color
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|defstyle expected a List property pair") (:name |validates-nested-list-source)
              :code $ quote $ warn-style-literals
                quote $ {} $ |&:hover ({} |bad)
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.css $ :require
          respo.render.dom :refer $ style->string
    'respo.cursor $ %{} 'FileEntry
      :defs $ {}
        'CursorDynamicActionTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorDynamicActionTestState (:payload respo.schema/AttrValue)
            :action $ respo.resource/ResourceAction String String
          :schema $ quote StructDef
          :tags $ #{} :internal
        'CursorFlexTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorFlexTestState (:size respo.schema/CssValue)
            :note $ JsNullish String
            :title String
          :schema $ quote StructDef
        'CursorNestedGenericTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorNestedGenericTestState
            :resource-action $ respo.resource/ResourceAction (respo.resource/ResourceState String String) String
            :host-action $ respo.resource/ResourceAction JsObject String
            :deep-actions $ List $ List
              List $ respo.resource/ResourceAction String String
          :schema $ quote StructDef
          :tags $ #{} :internal
        'CursorNominalMode $ %{} 'CodeEntry
          :code $ quote $ defenum CursorNominalMode (:alpha) (:beta)
          :schema $ quote EnumDef
          :tags $ #{} :internal
        'CursorNominalPeer $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorNominalPeer (:label String)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'CursorStrictFieldTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorStrictFieldTestState (:byte UInt8) (:density respo.cursor/CursorUnlistedDensity) (:peer respo.cursor/CursorNominalPeer) (:mode respo.cursor/CursorNominalMode)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'CursorTestState $ %{} 'CodeEntry
          :code $ quote $ defstruct CursorTestState (:draft String) (:locked? Bool) (:message String)
          :schema $ quote StructDef
        'CursorUnlistedDensity $ %{} 'CodeEntry
          :code $ quote $ defunion CursorUnlistedDensity String Number
          :schema $ quote UnionDef
          :tags $ #{} :internal
        'JsEnumValue $ %{} 'CodeEntry
          :code $ quote $ deftrait JsEnumValue (:tag 'String)
            :fields $ List JsObject
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:fields |fields) (:tag |tag)
          :schema $ quote Trait
          :tags $ #{} :internal
        'JsNominalDef $ %{} 'CodeEntry
          :code $ quote $ deftrait JsNominalDef (:name 'String) (:short-name 'String) (:has-owner 'Bool)
            :cmp-key $ List JsObject
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:cmp-key |cmpKey) (:has-owner |hasOwner) (:short-name |shortName)
          :schema $ quote Trait
        'JsTypeRefValidatorMap $ %{} 'CodeEntry
          :code $ quote $ deftrait JsTypeRefValidatorMap
            .has? $ Fn T String (-> Bool) (:generics T)
            .get $ Fn T String
              -> $ Fn respo.schema/StateValue $ -> Bool
              :generics T
            .set! $ Fn T String
              Fn respo.schema/StateValue $ -> Bool
              -> JsObject
              :generics T
            .delete! $ Fn T String (-> Bool) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:delete! |delete) (:get |get) (:has? |has) (:set! |set)
          :schema $ quote Trait
          :tags $ #{} :internal
        'assoc-struct-field $ %{} 'CodeEntry
          :code $ quote $ defn assoc-struct-field (state k v)
            let
                open-state state
              match (try-struct->map state)
                (:none)
                  raise $ str-spaced "|expected Struct state, got:" state
                (:some fields-map)
                  struct-match state $ _ state $ let
                      field-tag $ if (tag? k) k $ if (string? k) (to-tag k)
                        raise $ str-spaced "|expected Tag or String field key for Struct state, got:" k
                    match (&map:get fields-map field-tag)
                      (:none)
                        raise $ str-spaced "|unknown Struct field:" field-tag
                      (:some _prev)
                        if
                          &= (&get-calcit-backend) :js
                          do
                            match (calcit.core/struct-definition state)
                              (:none) &unit
                              (:some s-def)
                                let
                                    host-def $ unsafe-coerce s-def respo.cursor/JsNominalDef
                                    owner-ns $ extract-owner-ns host-def.:has-owner host-def.:name
                                    cmp-key host-def.:cmp-key
                                  if
                                    &>= (&list:count cmp-key) 4
                                    let
                                        target-name $ to-string field-tag
                                      match
                                        try-decode-map-as (&list:nth cmp-key 2) (List Dynamic)
                                        (:err _) &unit
                                        (:ok field-names)
                                          match
                                            try-decode-map-as (&list:nth cmp-key 3) (List Dynamic)
                                            (:err _) &unit
                                            (:ok field-types)
                                              let
                                                  names-len $ &list:count field-names
                                                  types-len $ &list:count field-types
                                                loop
                                                    idx 0
                                                  if (&>= idx names-len) &unit $ if
                                                    &= (&list:nth field-names idx) target-name
                                                    if
                                                      and (&< idx types-len)
                                                        not $ js-value-matches-type-key? v (&list:nth field-types idx) owner-ns
                                                      raise $ str-spaced "|Struct field type mismatch on" field-tag
                                                      , &unit
                                                    recur $ inc idx
                                    , &unit
                            let
                                descs $ js/Object.getOwnPropertyDescriptors state
                                patch $ js-object (:value v) (:enumerable true) (:writable true) (:configurable true)
                              js/Reflect.set descs (to-string field-tag) patch
                              respo.schema/state-value $ js/Object.freeze $ js/Object.create (js/Object.getPrototypeOf state) descs
                          respo.schema/state-value $ &struct:assoc state field-tag v
          :schema $ quote $ Fn Dynamic Dynamic Dynamic (-> respo.schema/StateValue) (:features :erased-cache :js-ffi) (:open :decode)
        'coerce-cursor-test-state $ %{} 'CodeEntry
          :code $ quote $ defn coerce-cursor-test-state (value)
            match (try-struct->map value)
              (:none) (raise |[Respo/test]-expected-CursorTestState)
              (:some _)
                struct-match value (CursorTestState matched matched)
                  _ _ $ raise |[Respo/test]-expected-CursorTestState
          :schema $ quote $ Fn StateInput (-> CursorTestState) (:generics StateInput) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |checks-nominal-identity)
              :code $ quote $ let
                  original $ CursorTestState :draft |a :locked? false :message |ready
                assert |same-state $ identical? original $ coerce-cursor-test-state original
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/test]-expected-CursorTestState) (:name |rejects-nil)
              :code $ quote $ coerce-cursor-test-state
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/test]-expected-CursorTestState) (:name |rejects-number)
              :code $ quote $ coerce-cursor-test-state 42
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/test]-expected-CursorTestState) (:name |rejects-empty-map)
              :code $ quote $ coerce-cursor-test-state ({})
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/test]-expected-CursorTestState) (:name |rejects-matching-shape-map)
              :code $ quote $ coerce-cursor-test-state
                {} (:draft |a) (:locked? false) (:message |ready)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/test]-expected-CursorTestState) (:name |rejects-other-struct)
              :code $ quote $ coerce-cursor-test-state
                respo.schema/Component :name :other :effects ([]) :listeners ([]) :tree None
              :tags $ #{} :unit
        'create-js-type-ref-validators $ %{} 'CodeEntry
          :code $ quote $ defn create-js-type-ref-validators ()
            if
              &= (&get-calcit-backend) :js
              Some $ unsafe-coerce (calcit.js/new js/Map) respo.cursor/JsTypeRefValidatorMap
              , None
          :schema $ quote $ Fn
            -> $ Option JsTypeRefValidatorMap
            :features :js-ffi
          :tags $ #{} :internal
        'empty-states $ %{} 'CodeEntry (:doc "|Return an empty typed respo.schema/States map.")
          :code $ quote $ defn empty-states ()
            assert-type ({}) respo.schema/States
          :schema $ quote $ Fn (-> respo.schema/States)
          :tests $ [] $ %{} 'TestEntry (:name |empty-states-is-typed-map)
            :code $ quote $ let
                st $ empty-states
              assert= ({}) st
        'extract-owner-ns $ %{} 'CodeEntry
          :code $ quote $ defn extract-owner-ns (has-owner? full-name)
            if has-owner?
              let
                  idx $ &str:find-index full-name |/
                if (&>= idx 0) (&str:slice full-name 0 idx) |
              , |
          :schema $ quote $ Fn Bool String (-> String)
          :tags $ #{} :internal
        'get-state-at $ %{} 'CodeEntry
          :doc "|按 path 读取状态树。路径上任一中间分支缺失（或为 nil）时返回 `Option :none`，否则返回 `Option :some value`。Reads the state tree along path; returns `Option :none` when the value or any intermediate branch is missing or nil."
          :code $ quote $ defn get-state-at (states path)
            loop
                current states
                xs path
              fn-type $ Fn Dynamic (List KeyInput)
                -> $ Option respo.schema/StateValue
                :generics KeyInput
                :features :js-ffi :erased-cache
              if (nil? current) None $ if (empty? xs)
                Some $ respo.schema/state-value current
                match (.first xs)
                  (:none)
                    Some $ respo.schema/state-value current
                  (:some step)
                    match
                      try-decode-map-as current $ Map Dynamic Dynamic
                      (:ok current-map)
                        match (&map:get current-map step)
                          (:none) None
                          (:some next-val)
                            recur next-val $ .rest xs
                      (:err _)
                        match
                          try-decode-map-as current $ List Dynamic
                          (:ok current-list)
                            match (try-decode-map-as step Number)
                              (:ok step-num)
                                if
                                  and (&>= step-num 0)
                                    &< step-num $ &list:count current-list
                                    = (floor step-num) step-num
                                  recur (&list:nth current-list step-num) (.rest xs)
                                  , None
                              (:err _) None
                          (:err _)
                            match (try-struct->map current)
                              (:none) None
                              (:some fields-map)
                                match (try-decode-map-as step Tag)
                                  (:ok step-tag)
                                    match (&map:get fields-map step-tag)
                                      (:none) None
                                      (:some next-val)
                                        recur next-val $ .rest xs
                                  (:err _)
                                    match (try-decode-map-as step String)
                                      (:ok step-str)
                                        match
                                          &map:get fields-map $ to-tag step-str
                                          (:none) None
                                          (:some next-val)
                                            recur next-val $ .rest xs
                                      (:err _) None
          :schema $ quote $ Fn Dynamic (List KeyInput)
            -> $ Option respo.schema/StateValue
            :generics KeyInput
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |missing-intermediate-returns-none)
              :code $ quote $ do
                assert= None $ get-state-at ({}) ([] :child :data)
                assert= None $ get-state-at
                  {} $ :panel $ {}
                  [] :panel |task-1 :data
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |reads-struct-fields-and-missing-returns-none)
              :code $ quote $ let
                  s $ CursorTestState :draft |hello :locked? true :message |ready
                  tree $ {} $ :panel
                    {} $ :data s
                assert=
                  Some $ respo.schema/state-value |hello
                  get-state-at tree $ [] :panel :data :draft
                assert=
                  Some $ respo.schema/state-value true
                  get-state-at tree $ [] :panel :data |locked?
                assert= None $ get-state-at tree $ [] :panel :data :missing
                assert= None $ get-state-at tree $ [] :panel :data 0
              :tags $ #{} :regression :unit
        'js-child-present? $ %{} 'CodeEntry
          :code $ quote $ defn js-child-present? (v)
            match (try-struct->map v)
              (:some _)
                struct-match v (respo.schema/Element _ true) (respo.schema/Component _ true) (_ _ false)
              (:none)
                if (enum? v)
                  &= (calcit.core/enum-definition v) (Some respo.schema/RenderNode)
                  , false
          :schema $ quote $ Fn Dynamic (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-cirru-node? $ %{} 'CodeEntry
          :code $ quote $ defn js-cirru-node? (v)
            match (try-decode-map-as v String)
              (:ok _) true
              (:err _)
                match
                  try-decode-map-as v $ List Dynamic
                  (:ok xs) (every? xs js-cirru-node?)
                  (:err _) false
          :schema $ quote $ Fn Dynamic (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-css-entry-value? $ %{} 'CodeEntry
          :code $ quote $ defn js-css-entry-value? (v)
            .ok? $ try-decode-map-as v respo.schema/CssEntryValue
          :schema $ quote $ Fn Dynamic (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-nominal-def-matches-key? $ %{} 'CodeEntry
          :code $ quote $ defn js-nominal-def-matches-key? (host-def n-key)
            if (list? n-key)
              if
                &>= (&list:count n-key) 2
                let
                    expected-owner $ &list:nth n-key 0
                    expected-short $ &list:nth n-key 1
                  if (nil? expected-owner)
                    if host-def.:has-owner false $ &= host-def.:short-name expected-short
                    if host-def.:has-owner (&= host-def.:name expected-owner) false
                , false
              , false
          :schema $ quote $ Fn JsNominalDef Dynamic (-> Bool) (:features :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-number-matches-kind? $ %{} 'CodeEntry
          :code $ quote $ defn js-number-matches-kind? (v kind)
            if (number? v)
              if (string? kind)
                cond
                    or (&= kind |uint8) (&= kind |u8)
                    &number:fits? v :uint8
                  (or (&= kind |int8) (&= kind |i8))
                    &number:fits? v :int8
                  (or (&= kind |uint16) (&= kind |u16))
                    &number:fits? v :uint16
                  (or (&= kind |int16) (&= kind |i16))
                    &number:fits? v :int16
                  (or (&= kind |uint32) (&= kind |u32))
                    &number:fits? v :uint32
                  (or (&= kind |int32) (&= kind |i32))
                    &number:fits? v :int32
                  (or (&= kind |uint64) (&= kind |u64) (&= kind |usize))
                    &number:fits? v :uint64
                  (or (&= kind |int64) (&= kind |i64) (&= kind |isize))
                    &number:fits? v :int64
                  (or (&= kind |float32) (&= kind |f32))
                    &number:fits? v :float32
                  (or (&= kind |float64) (&= kind |f64))
                    &number:fits? v :float64
                  (&= kind |char)
                    if (&number:fits? v :uint32)
                      if (&<= v 1114111)
                        or (&< v 55296) (&> v 57343)
                        , false
                      , false
                  true false
                , false
              , false
          :schema $ quote $ Fn Dynamic Dynamic (-> Bool) (:features :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-state-value? $ %{} 'CodeEntry
          :code $ quote $ defn js-state-value? (v)
            if
              or (bool? v) (number? v) (string? v) (tag? v) (symbol? v) (buffer? v)
              , true $ match (try-struct->map v)
                (:some _)
                  struct-match v (respo.schema/OpaqueValue _ true) (respo.schema/Element _ true) (respo.schema/Component _ true) (respo.schema/Effect _ true) (respo.schema/RespoListener _ true) (respo.schema/EventConfig _ true) (_ _ false)
                (:none)
                  match
                    try-decode-map-as v $ Option Dynamic
                    (:ok opt)
                      match opt
                        (:none) true
                        (:some inner) (js-state-value? inner)
                    (:err _)
                      match
                        try-decode-map-as v $ List Dynamic
                        (:ok xs) (every? xs js-state-value?)
                        (:err _)
                          match
                            try-decode-map-as v $ Set Dynamic
                            (:ok s)
                              every? (&set:to-list s) js-state-value?
                            (:err _)
                              match
                                try-decode-map-as v $ Map Dynamic Dynamic
                                (:ok m)
                                  every? (&map:to-list m)
                                    fn (pair)
                                      and
                                        js-state-value? $ &list:nth pair 0
                                        js-state-value? $ &list:nth pair 1
                                (:err _) false
          :schema $ quote $ Fn Dynamic (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-type-ref-matches? $ %{} 'CodeEntry
          :code $ quote $ defn js-type-ref-matches? (v qualified-ref)
            cond
                or (&= qualified-ref |respo.schema/CssValue) (&= qualified-ref |respo.schema/CoordKey)
                .ok? $ try-decode-map-as v respo.schema/CssValue
              (&= qualified-ref |respo.schema/StyleKey)
                .ok? $ try-decode-map-as v respo.schema/StyleKey
              (&= qualified-ref |respo.schema/CssEntryKey)
                .ok? $ try-decode-map-as v respo.schema/CssEntryKey
              (&= qualified-ref |respo.schema/CssEntryValue) (js-css-entry-value? v)
              (&= qualified-ref |respo.schema/AttrValue)
                .ok? $ try-decode-map-as v respo.schema/AttrValue
              (or (&= qualified-ref |respo.schema/TextStyle) (&= qualified-ref |respo.comp.inspect/InspectStyle))
                .ok? $ try-decode-map-as v respo.schema/TextStyle
              (&= qualified-ref |respo.schema/NodeValue)
                match (try-struct->map v)
                  (:none) false
                  (:some _)
                    struct-match v (respo.schema/Element _ true) (respo.schema/Component _ true) (_ _ false)
              (&= qualified-ref |respo.schema/ChildPresent) (js-child-present? v)
              (&= qualified-ref |respo.schema/ChildNode)
                if (js-child-present? v) true $ match
                  try-decode-map-as v $ Option Dynamic
                  (:ok opt)
                    match opt
                      (:none) true
                      (:some inner) (js-child-present? inner)
                  (:err _) false
              (&= qualified-ref |respo.schema/StateValue) (js-state-value? v)
              (&= qualified-ref |respo.schema/States)
                match
                  try-decode-map-as v $ Map Dynamic Dynamic
                  (:ok m)
                    every? (&map:to-list m)
                      fn (pair)
                        and
                          js-state-value? $ &list:nth pair 0
                          js-state-value? $ &list:nth pair 1
                  (:err _) false
              (&= qualified-ref |respo.schema/EventHandler) (fn? v)
              (&= qualified-ref |respo.util.format/AttributeScalar)
                .ok? $ try-decode-map-as v respo.util.format/AttributeScalar
              (&= qualified-ref |calcit.core/CirruNode) (js-cirru-node? v)
              (&= qualified-ref |respo.cursor/CursorUnlistedDensity)
                .ok? $ try-decode-map-as v respo.cursor/CursorUnlistedDensity
              true $ match js-type-ref-validators
                (:none) false
                (:some registry)
                  if (.has? registry qualified-ref)
                    let
                        validator $ .get registry qualified-ref
                      validator $ respo.schema/state-value v
                    , false
          :schema $ quote $ Fn Dynamic String (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-type-ref-validators $ %{} 'CodeEntry
          :code $ quote $ def js-type-ref-validators (create-js-type-ref-validators)
          :schema $ quote $ Option JsTypeRefValidatorMap
          :tags $ #{} :internal
        'js-value-matches-type-key-in-env? $ %{} 'CodeEntry
          :code $ quote $ defn js-value-matches-type-key-in-env? (v type-key owner-ns type-env)
            if (list? type-key)
              if (empty? type-key) false $ let
                  key-len $ &list:count type-key
                  code $ &list:nth type-key 0
                cond
                    &= code 0
                    &= key-len 1
                  (&= code 1)
                    if (&>= key-len 2)
                      let
                          kind $ &list:nth type-key 1
                        cond
                            &= kind |Nil
                            nil? v
                          (&= kind |Unit) (identical? v js/undefined)
                          (&= kind |Bool) (bool? v)
                          (&= kind |Number) (number? v)
                          (&= kind |String) (string? v)
                          (&= kind |Tag) (tag? v)
                          (&= kind |Symbol) (symbol? v)
                          (&= kind |Buffer) (buffer? v)
                          (&= kind |JsObject)
                            and
                              not $ nil? v
                              not $ bool? v
                              not $ number? v
                              not $ string? v
                              not $ tag? v
                              not $ symbol? v
                              not $ list? v
                              not $ map? v
                              not $ set? v
                              not $ fn? v
                              not $ enum? v
                              not $ .some? $ try-struct->map v
                              not $ ref? v
                              not $ buffer? v
                          (&= kind |Never) false
                          true false
                      , false
                  (&= code 2)
                    if (&>= key-len 2)
                      js-number-matches-kind? v $ &list:nth type-key 1
                      , false
                  (or (&= code 3) (&= code 22))
                    fn? v
                  (&= code 4)
                    if (&>= key-len 2)
                      let
                          var-name $ &list:nth type-key 1
                        if (string? var-name)
                          if (map? type-env)
                            match (&map:get type-env var-name)
                              (:none) false
                              (:some binding)
                                if (list? binding)
                                  if
                                    &>= (&list:count binding) 3
                                    let
                                        bound-key $ &list:nth binding 0
                                        bound-ns $ &list:nth binding 1
                                        bound-env $ &list:nth binding 2
                                      if (string? bound-ns) (js-value-matches-type-key-in-env? v bound-key bound-ns bound-env) false
                                    , false
                                  , false
                            , false
                          , false
                      , false
                  (&= code 5)
                    if (&>= key-len 2)
                      let
                          elem-key $ &list:nth type-key 1
                        if (list? v)
                          every? v $ fn (item) (js-value-matches-type-key-in-env? item elem-key owner-ns type-env)
                          , false
                      , false
                  (&= code 6)
                    if (&>= key-len 2)
                      let
                          elem-key $ &list:nth type-key 1
                        if (set? v)
                          every? (&set:to-list v)
                            fn (item) (js-value-matches-type-key-in-env? item elem-key owner-ns type-env)
                          , false
                      , false
                  (&= code 7)
                    if (&>= key-len 3)
                      let
                          k-key $ &list:nth type-key 1
                          v-key $ &list:nth type-key 2
                        if (map? v)
                          every? (&map:to-list v)
                            fn (pair)
                              if (list? pair)
                                if
                                  &= (&list:count pair) 2
                                  and
                                    js-value-matches-type-key-in-env? (&list:nth pair 0) k-key owner-ns type-env
                                    js-value-matches-type-key-in-env? (&list:nth pair 1) v-key owner-ns type-env
                                  , false
                                , false
                          , false
                      , false
                  (&= code 8)
                    if (&>= key-len 2)
                      let
                          slots $ &list:nth type-key 1
                        if (list? v)
                          if (list? slots)
                            if
                              &= (&list:count v) (&list:count slots)
                              let
                                  slot-len $ &list:count slots
                                loop
                                    idx 0
                                  if (&>= idx slot-len) true $ if
                                    js-value-matches-type-key-in-env? (&list:nth v idx) (&list:nth slots idx) owner-ns type-env
                                    recur $ inc idx
                                    , false
                              , false
                            , false
                          , false
                      , false
                  (&= code 9) (ref? v)
                  (&= code 11)
                    if (&>= key-len 3)
                      let
                          origin $ &list:nth type-key 1
                          inner $ &list:nth type-key 2
                        or (nil? v)
                          and (&= origin |js-host) (identical? v js/undefined)
                          js-value-matches-type-key-in-env? v inner owner-ns type-env
                      , false
                  (&= code 12)
                    if (&>= key-len 2)
                      let
                          raw $ &list:nth type-key 1
                        cond
                            &= raw |:enum
                            enum? v
                          (or (&= raw |:struct) (&= raw |:record))
                            .some? $ try-struct->map v
                          (&= raw |:tuple) (list? v)
                          true false
                      , false
                  (&= code 13)
                    if (&>= key-len 2)
                      let
                          s-key $ &list:nth type-key 1
                          s-args $ if (&>= key-len 3) (&list:nth type-key 2) ([])
                        match (try-struct->map v)
                          (:none) false
                          (:some _)
                            struct-match v $ _ v $ match (calcit.core/struct-definition v)
                              (:none) false
                              (:some v-def)
                                let
                                    host-def $ unsafe-coerce v-def respo.cursor/JsNominalDef
                                  if (js-nominal-def-matches-key? host-def s-key)
                                    let
                                        full-s-key $ if
                                          and (list? s-key)
                                            &>= (&list:count s-key) 5
                                          , s-key host-def.:cmp-key
                                      if (list? full-s-key)
                                        if
                                          &>= (&list:count full-s-key) 5
                                          let
                                              expected-owner $ &list:nth full-s-key 0
                                              field-names $ &list:nth full-s-key 2
                                              field-types $ &list:nth full-s-key 3
                                              generics $ &list:nth full-s-key 4
                                              struct-owner-ns $ if (string? expected-owner) (extract-owner-ns true expected-owner) owner-ns
                                            if (list? field-names)
                                              if (list? field-types)
                                                if (list? generics)
                                                  if (list? s-args)
                                                    if
                                                      and
                                                        &= (&list:count field-names) (&list:count field-types)
                                                        &= (&list:count generics) (&list:count s-args)
                                                      let
                                                          gen-len $ &list:count generics
                                                          child-env $ loop
                                                              g-idx 0
                                                              acc $ assert-type ({}) (Map String Dynamic)
                                                            if (&>= g-idx gen-len) acc $ let
                                                                g-name $ &list:nth generics g-idx
                                                              if (string? g-name)
                                                                recur (inc g-idx)
                                                                  &map:assoc acc g-name $ [] (&list:nth s-args g-idx) owner-ns type-env
                                                                recur (inc g-idx) acc
                                                          fields-map $ &struct:to-map v
                                                          f-len $ &list:count field-names
                                                        loop
                                                            f-idx 0
                                                          if (&>= f-idx f-len) true $ let
                                                              f-name $ &list:nth field-names f-idx
                                                              f-type $ &list:nth field-types f-idx
                                                            if (string? f-name)
                                                              match
                                                                &map:get fields-map $ to-tag $ to-string f-name
                                                                (:none) false
                                                                (:some f-val)
                                                                  if (js-value-matches-type-key-in-env? f-val f-type struct-owner-ns child-env)
                                                                    recur $ inc f-idx
                                                                    , false
                                                              , false
                                                      , false
                                                    , false
                                                  , false
                                                , false
                                              , false
                                          if (list? s-args) (empty? s-args) false
                                        if (list? s-args) (empty? s-args) false
                                    , false
                      , false
                  (&= code 14)
                    if (&>= key-len 3)
                      let
                          e-key $ &list:nth type-key 1
                          e-args $ &list:nth type-key 2
                        if (enum? v)
                          if (list? e-key)
                            match (calcit.core/enum-definition v)
                              (:none) false
                              (:some v-def)
                                let
                                    host-def $ unsafe-coerce v-def respo.cursor/JsNominalDef
                                  if (js-nominal-def-matches-key? host-def e-key)
                                    let
                                        full-e-key $ if
                                          &>= (&list:count e-key) 5
                                          , e-key host-def.:cmp-key
                                      if (list? full-e-key)
                                        if
                                          &>= (&list:count full-e-key) 5
                                          let
                                              expected-owner $ &list:nth full-e-key 0
                                              generics $ &list:nth full-e-key 2
                                              variants $ &list:nth full-e-key 4
                                              enum-owner-ns $ if (string? expected-owner) (extract-owner-ns true expected-owner) owner-ns
                                            if (list? generics)
                                              if (list? e-args)
                                                if (list? variants)
                                                  if
                                                    &= (&list:count generics) (&list:count e-args)
                                                    let
                                                        gen-len $ &list:count generics
                                                        child-env $ loop
                                                            g-idx 0
                                                            acc $ assert-type ({}) (Map String Dynamic)
                                                          if (&>= g-idx gen-len) acc $ let
                                                              g-name $ &list:nth generics g-idx
                                                            if (string? g-name)
                                                              recur (inc g-idx)
                                                                &map:assoc acc g-name $ [] (&list:nth e-args g-idx) owner-ns type-env
                                                              recur (inc g-idx) acc
                                                        host-enum $ unsafe-coerce v respo.cursor/JsEnumValue
                                                        active-tag host-enum.:tag
                                                        payloads host-enum.:fields
                                                        var-len $ &list:count variants
                                                      if (list? payloads)
                                                        loop
                                                            v-idx 0
                                                          if (&>= v-idx var-len) false $ let
                                                              variant-entry $ &list:nth variants v-idx
                                                            if (list? variant-entry)
                                                              if
                                                                and
                                                                  &>= (&list:count variant-entry) 2
                                                                  &= (&list:nth variant-entry 0) active-tag
                                                                let
                                                                    declared-payloads $ &list:nth variant-entry 1
                                                                  if (list? declared-payloads)
                                                                    if
                                                                      &= (&list:count payloads) (&list:count declared-payloads)
                                                                      let
                                                                          p-len $ &list:count declared-payloads
                                                                        loop
                                                                            p-idx 0
                                                                          if (&>= p-idx p-len) true $ if
                                                                            js-value-matches-type-key-in-env? (&list:nth payloads p-idx) (&list:nth declared-payloads p-idx) enum-owner-ns child-env
                                                                            recur $ inc p-idx
                                                                            , false
                                                                      , false
                                                                    , false
                                                                recur $ inc v-idx
                                                              recur $ inc v-idx
                                                        , false
                                                    , false
                                                  , false
                                                , false
                                              , false
                                          let
                                              expected-owner $ &list:nth e-key 0
                                            cond
                                                &= expected-owner |calcit.core/Option
                                                if (list? e-args)
                                                  if
                                                    &= (&list:count e-args) 1
                                                    match
                                                      try-decode-map-as v $ Option Dynamic
                                                      (:err _) false
                                                      (:ok opt)
                                                        match opt
                                                          (:none) true
                                                          (:some inner)
                                                            js-value-matches-type-key-in-env? inner (&list:nth e-args 0) owner-ns type-env
                                                    , false
                                                  , false
                                              (&= expected-owner |calcit.core/Result)
                                                if (list? e-args)
                                                  if
                                                    &= (&list:count e-args) 2
                                                    match
                                                      try-decode-map-as v $ Result Dynamic Dynamic
                                                      (:err _) false
                                                      (:ok res)
                                                        match res
                                                          (:ok ok-v)
                                                            js-value-matches-type-key-in-env? ok-v (&list:nth e-args 0) owner-ns type-env
                                                          (:err err-v)
                                                            js-value-matches-type-key-in-env? err-v (&list:nth e-args 1) owner-ns type-env
                                                    , false
                                                  , false
                                              true $ and (list? e-args) (empty? e-args)
                                        , false
                                    , false
                            , false
                          , false
                      , false
                  (&= code 20)
                    if (&>= key-len 2)
                      let
                          ref-name $ &list:nth type-key 1
                        if (string? ref-name)
                          let
                              qualified-ref $ if (&str:includes? ref-name |/) ref-name $ if (&= owner-ns |) ref-name (str owner-ns |/ ref-name)
                            js-type-ref-matches? v qualified-ref
                          , false
                      , false
                  true false
              , false
          :schema $ quote $ Fn Dynamic Dynamic String Dynamic (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'js-value-matches-type-key? $ %{} 'CodeEntry
          :code $ quote $ defn js-value-matches-type-key? (v type-key owner-ns)
            js-value-matches-type-key-in-env? v type-key owner-ns $ {}
          :schema $ quote $ Fn Dynamic Dynamic String (-> Bool) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'merge-state-kv $ %{} 'CodeEntry
          :code $ quote $ defn merge-state-kv (state k v)
            match
              try-decode-map-as state $ Map Dynamic Dynamic
              (:ok state-map)
                respo.schema/state-value $ &map:assoc state-map k v
              (:err _)
                if
                  .some? $ try-struct->map state
                  respo.schema/state-value $ assoc-struct-field state k v
                  raise $ str-spaced |unknown-state-to-merge state
          :schema $ quote $ Fn Dynamic respo.schema/StateValue respo.schema/StateValue (-> respo.schema/StateValue) (:features :erased-cache :js-ffi) (:open :decode)
        'register-type-ref-validator! $ %{} 'CodeEntry
          :code $ quote $ defn register-type-ref-validator! (qualified-ref validator)
            match js-type-ref-validators
              (:none) &unit
              (:some registry)
                do (.set! registry qualified-ref validator) &unit
          :schema $ quote $ Fn String
            Fn respo.schema/StateValue $ -> Bool
            -> Unit
            :features :js-ffi
        'unregister-type-ref-validator! $ %{} 'CodeEntry
          :code $ quote $ defn unregister-type-ref-validator! (qualified-ref)
            match js-type-ref-validators
              (:none) &unit
              (:some registry)
                do (.delete! registry qualified-ref) &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'update-state-map $ %{} 'CodeEntry
          :doc "|Update a CoordKey state map while preserving its root type and legacy branch behavior."
          :code $ quote $ defn update-state-map (states cursor new-state)
            match (.first cursor)
              (:none)
                .assoc states :data $ respo.schema/state-value new-state
              (:some key)
                .assoc states key $ update-state-tree
                  .unwrap-or (.get states key)
                    assert-type ({}) respo.schema/StateValue
                  .rest cursor
                  , new-state
          :schema $ quote $ Fn (Map respo.schema/CoordKey respo.schema/StateValue) (List respo.schema/CoordKey) State
            -> $ Map respo.schema/CoordKey respo.schema/StateValue
            :generics State
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |preserves-root-and-legacy-branches)
            :code $ quote $ let
                states $ assert-type
                  {}
                    :extra $ respo.schema/state-value |keep
                    |panel $ respo.schema/state-value $ {}
                  Map respo.schema/CoordKey respo.schema/StateValue
                cursor $ assert-type ([] |panel 7) (List respo.schema/CoordKey)
                missing-cursor $ assert-type ([] :missing 7) (List respo.schema/CoordKey)
              assert= (update-state-tree states cursor false) (update-state-map states cursor false)
              assert= (update-state-tree states missing-cursor true) (update-state-map states missing-cursor true)
              assert=
                update-state-tree states ([]) 0
                update-state-map states ([]) 0
            :tags $ #{} :unit
        'update-state-map-path $ %{} 'CodeEntry
          :doc "|Update a typed root state map with separately typed path segments; the first segment must be a CoordKey."
          :code $ quote $ defn update-state-map-path (states cursor new-state)
            match (.first cursor)
              (:none)
                .assoc states :data $ respo.schema/state-value new-state
              (:some key)
                match (try-decode-map-as key respo.schema/CoordKey)
                  (:ok root-key)
                    .assoc states root-key $ update-state-tree
                      .unwrap-or (.get states root-key)
                        assert-type ({}) respo.schema/StateValue
                      .rest cursor
                      , new-state
                  (:err message) (raise message)
          :schema $ quote $ Fn (Map respo.schema/CoordKey respo.schema/StateValue) (List Key) State
            -> $ Map respo.schema/CoordKey respo.schema/StateValue
            :generics Key State
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |preserves-nested-edn-keys)
              :code $ quote $ let
                  states $ assert-type
                    {} $ :extra $ respo.schema/state-value |keep
                    Map respo.schema/CoordKey respo.schema/StateValue
                  cursor $ [] :root false
                assert= (update-state-tree states cursor true) (update-state-map-path states cursor true)
                assert=
                  update-state-tree states ([]) false
                  update-state-map-path states ([]) false
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|expected union :CoordKey") (:name |rejects-bool-root)
              :code $ quote $ let
                  states $ assert-type
                    {} $ :extra $ respo.schema/state-value |keep
                    Map respo.schema/CoordKey respo.schema/StateValue
                update-state-map-path states ([] false) true
              :tags $ #{} :unit
        'update-state-tree $ %{} 'CodeEntry
          :code $ quote $ defn update-state-tree (states cursor new-state)
            if (nil? states)
              update-state-tree ({}) cursor new-state
              match
                try-decode-map-as states $ Map Dynamic Dynamic
                (:ok states-map)
                  if (empty? cursor)
                    respo.schema/state-value $ &map:assoc states-map :data new-state
                    let
                        key $ &list:nth cursor 0
                      respo.schema/state-value $ &map:assoc states-map key $ update-state-tree
                        match (calcit.core/get states-map key)
                          (:some branch-value) branch-value
                          (:none) ({})
                        &list:rest cursor
                        , new-state
                (:err _)
                  match
                    try-decode-map-as states $ List Dynamic
                    (:ok states-list)
                      if (empty? cursor) (raise "|expected non-empty cursor for List state tree")
                        let
                            key $ &list:nth cursor 0
                          match (try-decode-map-as key Number)
                            (:ok key-num)
                              respo.schema/state-value $ &list:assoc (map states-list respo.schema/state-value) key-num $ update-state-tree
                                match (calcit.core/get states-list key-num)
                                  (:some branch-value) branch-value
                                  (:none) ({})
                                &list:rest cursor
                                , new-state
                            (:err _)
                              raise $ str-spaced "|expected Number index for List state tree, got:" key
                    (:err _)
                      match (try-struct->map states)
                        (:some fields-map)
                          struct-match states $ _ struct-state $ if (empty? cursor)
                            match (try-struct-assoc struct-state :data new-state)
                              (:ok updated) (respo.schema/state-value updated)
                              (:err msg) (raise msg)
                            let
                                key $ &list:nth cursor 0
                                field-tag $ match (try-decode-map-as key Tag)
                                  (:ok t) t
                                  (:err _)
                                    match (try-decode-map-as key String)
                                      (:ok s) (to-tag s)
                                      (:err _)
                                        raise $ str-spaced "|expected Tag or String field key for Struct state, got:" key
                                next-branch $ update-state-tree
                                  match (calcit.core/get fields-map field-tag)
                                    (:some branch-value) branch-value
                                    (:none) ({})
                                  &list:rest cursor
                                  , new-state
                              match (try-struct-assoc struct-state field-tag next-branch)
                                (:ok updated) (respo.schema/state-value updated)
                                (:err msg) (raise msg)
                        (:none)
                          raise $ str-spaced "|expected Map, List, Struct, or nil state tree, got:" states
          :schema $ quote $ Fn Dynamic (List KeyInput) ValueInput (-> respo.schema/StateValue) (:generics KeyInput ValueInput) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |updates-root-state)
              :code $ quote $ let
                  states1 $ update-state-tree ({}) ([]) :ready
                  value $ .unwrap $ get-state-at states1 ([] :data)
                match value
                  (Tag t)
                    assert |root-state-is-updated $ &= :ready t
                  _ $ raise "|expected :ready tag"
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |preserves-mixed-tag-string-path)
              :code $ quote $ let
                  states $ update-state-tree ({}) ([] :panel |task-1) :ready
                assert=
                  {} $ :panel $ {}
                    |task-1 $ {} $ :data :ready
                  , states
                assert= :ready $ .unwrap $ get-state-at states ([] :panel |task-1 :data)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |preserves-existing-number-key)
              :code $ quote $ let
                  states $ update-state-tree ({}) ([] 1) :ready
                assert=
                  {} $ 1 $ {} (:data :ready)
                  , states
                assert= :ready $ .unwrap $ get-state-at states ([] 1 :data)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |absence-migration-state-branches)
              :code $ quote $ do
                assert=
                  &{} :data $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  update-state-tree
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    []
                    (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                assert=
                  &{} :child $ &{} :data false
                  update-state-tree (&{}) ([] :child) false
                assert=
                  &{} :child $ &{} :data false
                  update-state-tree
                    &{} :child $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    [] :child
                    , false
                assert=
                  &{} :child $ &{} 7 $ &{} |leaf (&{} :data |)
                  update-state-tree
                    &{} :child $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    [] :child 7 |leaf
                    , |
                let
                    original $ &{} :child $ &{} :data false :kept 0
                  assert=
                    &{} :child $ &{} :data
                      (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                      , :kept 0
                    update-state-tree original ([] :child)
                      (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                  assert=
                    &{} :child $ &{} :data false :kept 0
                    , original
              :tags $ #{} :regression :unit
        'update-state-tree-kv $ %{} 'CodeEntry
          :code $ quote $ defn update-state-tree-kv (states cursor k v)
            let
                path $ append (map cursor respo.schema/state-value) (respo.schema/state-value :data)
                state-option $ get-state-at states path
              match state-option
                (:some raw-state)
                  match
                    try-decode-map-as raw-state $ Map Dynamic Dynamic
                    (:ok state-map)
                      update-state-tree states cursor $ &map:assoc state-map (respo.schema/state-value k) (respo.schema/state-value v)
                    (:err _)
                      if
                        .some? $ try-struct->map raw-state
                        update-state-tree states cursor $ assoc-struct-field raw-state k v
                        do (eprintln |:states-kv-invalid-state raw-state) (respo.schema/state-value states)
                (:none)
                  do (eprintln |:states-kv-missing-state) (respo.schema/state-value states)
          :schema $ quote $ Fn Dynamic (List KeyInput) K V (-> respo.schema/StateValue) (:generics KeyInput K V) (:features :erased-cache :io :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |updates-mixed-key-map-without-rewriting-path)
              :code $ quote $ let
                  states $ update-state-tree ({}) ([] :panel |task-1)
                    {} $ :draft |old
                  updated $ update-state-tree-kv states ([] :panel |task-1) :draft |new
                assert=
                  {} $ :draft |new
                  .unwrap $ get-state-at updated $ [] :panel |task-1 :data
                assert=
                  {} $ :draft |old
                  .unwrap $ get-state-at states $ [] :panel |task-1 :data
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |updates-existing-numeric-map-key)
              :code $ quote $ let
                  states $ update-state-tree ({}) ([] :panel 7)
                    {} $ 4 |old
                  updated $ update-state-tree-kv states ([] :panel 7) 4 |new
                assert=
                  {} $ 4 |new
                  .unwrap $ get-state-at updated $ [] :panel 7 :data
                assert=
                  {} $ 4 |old
                  .unwrap $ get-state-at states $ [] :panel 7 :data
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |updates-struct-state-after-shape-guard)
              :code $ quote $ let
                  initial $ CursorTestState :draft |old :locked? false :message |hello
                  states $ update-state-tree ({}) ([] :panel |task-1) initial
                  updated $ update-state-tree-kv states ([] :panel |task-1) :draft |new
                assert= (.assoc initial :draft |new)
                  .unwrap $ get-state-at updated $ [] :panel |task-1 :data
                assert= initial $ .unwrap $ get-state-at states ([] :panel |task-1 :data)
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |invalid-struct-key-keeps-existing-runtime-rejection
              :code $ quote $ let
                  initial $ CursorTestState :draft |old :locked? false :message |hello
                  states $ update-state-tree ({}) ([] :panel) initial
                assert= initial $ .unwrap $ get-state-at states ([] :panel :data)
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |validates-struct-writes-against-declared-field-types
              :code $ quote $ let
                  initial $ CursorFlexTestState :size |auto :note |memo :title |doc
                  states $ update-state-tree ({}) ([] :panel) initial
                  s1 $ update-state-tree-kv states ([] :panel) :size 4
                  s2 $ update-state-tree-kv s1 ([] :panel) :note $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  s3 $ update-state-tree-merge s2 ([] :panel) initial $ {} (:size :fit) (:note |restored)
                assert=
                  Some $ respo.schema/state-value 4
                  get-state-at s1 $ [] :panel :data :size
                assert= None $ get-state-at s2 $ [] :panel :data :note
                assert=
                  Some $ respo.schema/state-value :fit
                  get-state-at s3 $ [] :panel :data :size
                assert=
                  Some $ respo.schema/state-value |restored
                  get-state-at s3 $ [] :panel :data :note
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |enforces-uint8-bounds-and-custom-union-on-struct-writes
              :code $ quote $ let
                  initial $ CursorStrictFieldTestState :byte (assert-type 200 UInt8) :density |compact :peer (CursorNominalPeer :label |cursor-ns) :mode $ CursorNominalMode :alpha
                  states $ update-state-tree ({}) ([] :panel) initial
                  s-255 $ update-state-tree-kv states ([] :panel) :byte 255
                  s-mode $ update-state-tree-kv s-255 ([] :panel) :mode $ CursorNominalMode :beta
                  s-num-density $ update-state-tree-kv s-mode ([] :panel) :density 4
                  s-str-density $ update-state-tree-kv s-num-density ([] :panel) :density |wide
                assert=
                  Some $ respo.schema/state-value 255
                  get-state-at s-255 $ [] :panel :data :byte
                assert=
                  Some $ respo.schema/state-value 4
                  get-state-at s-num-density $ [] :panel :data :density
                assert=
                  Some $ respo.schema/state-value |wide
                  get-state-at s-str-density $ [] :panel :data :density
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |allows-dynamic-fields-and-parameterized-enum-payloads
              :code $ quote $ let
                  initial $ CursorDynamicActionTestState :payload |seed :action $ respo.resource/resource-started 0
                  states $ update-state-tree ({}) ([] :panel) initial
                  s-dyn-kv $ update-state-tree-kv states ([] :panel) :payload 42
                  s-dyn-merge $ update-state-tree-merge s-dyn-kv ([] :panel) initial $ {} (:payload true)
                  s-ready $ update-state-tree-kv s-dyn-merge ([] :panel) :action $ respo.resource/resource-ready 1 |ok
                  s-failed $ update-state-tree-merge s-ready ([] :panel) initial $ {}
                    :action $ respo.resource/resource-failed 2 |boom
                assert=
                  Some $ respo.schema/state-value 42
                  get-state-at s-dyn-kv $ [] :panel :data :payload
                assert=
                  Some $ respo.schema/state-value true
                  get-state-at s-dyn-merge $ [] :panel :data :payload
                assert=
                  Some $ respo.schema/state-value $ respo.resource/resource-ready 1 |ok
                  get-state-at s-ready $ [] :panel :data :action
                assert=
                  Some $ respo.schema/state-value $ respo.resource/resource-failed 2 |boom
                  get-state-at s-failed $ [] :panel :data :action
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |validates-nested-generic-struct-and-deep-enum-payloads
              :code $ quote $ let
                  ready-ok $ respo.resource/resource-ready 1 $ respo.resource/resource-idle (Some |ok)
                  deep-ok $ [] $ []
                    [] $ respo.resource/resource-ready 1 |ok
                  initial $ CursorNestedGenericTestState :resource-action (respo.resource/resource-started 0) :host-action (respo.resource/resource-started 0) :deep-actions $ []
                  states $ update-state-tree ({}) ([] :panel) initial
                  s-ok $ update-state-tree-kv states ([] :panel) :resource-action ready-ok
                  s-deep $ update-state-tree-kv s-ok ([] :panel) :deep-actions deep-ok
                assert=
                  Some $ respo.schema/state-value ready-ok
                  get-state-at s-ok $ [] :panel :data :resource-action
                assert=
                  Some $ respo.schema/state-value deep-ok
                  get-state-at s-deep $ [] :panel :data :deep-actions
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-struct-key)
              :code $ quote $ let
                  initial $ CursorTestState :draft |old :locked? false :message |hello
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) 7 |new
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-for-string-field-kv)
              :code $ quote $ let
                  initial $ CursorFlexTestState :size |auto :note |memo :title |doc
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :title 42
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-number-for-string-field-merge)
              :code $ quote $ let
                  initial $ CursorFlexTestState :size |auto :note |memo :title |doc
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-merge states ([] :panel) initial $ {} $ :title 42
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-for-union-field-kv)
              :code $ quote $ let
                  initial $ CursorFlexTestState :size |auto :note |memo :title |doc
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :size true
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-uint8-overflow)
              :code $ quote $ let
                  initial $ CursorStrictFieldTestState :byte (assert-type 200 UInt8) :density |compact :peer (CursorNominalPeer :label |cursor-ns) :mode $ CursorNominalMode :alpha
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :byte 256
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-uint8-negative)
              :code $ quote $ let
                  initial $ CursorStrictFieldTestState :byte (assert-type 200 UInt8) :density |compact :peer (CursorNominalPeer :label |cursor-ns) :mode $ CursorNominalMode :alpha
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :byte -1
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-uint8-fraction)
              :code $ quote $ let
                  initial $ CursorStrictFieldTestState :byte (assert-type 200 UInt8) :density |compact :peer (CursorNominalPeer :label |cursor-ns) :mode $ CursorNominalMode :alpha
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :byte 1.5
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-for-custom-union)
              :code $ quote $ let
                  initial $ CursorStrictFieldTestState :byte (assert-type 200 UInt8) :density |compact :peer (CursorNominalPeer :label |cursor-ns) :mode $ CursorNominalMode :alpha
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :density true
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bad-enum-payload-kv)
              :code $ quote $ let
                  initial $ CursorDynamicActionTestState :payload |seed :action $ respo.resource/resource-started 0
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :action $ respo.resource/resource-ready 1 42
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bad-enum-payload-merge)
              :code $ quote $ let
                  initial $ CursorDynamicActionTestState :payload |seed :action $ respo.resource/resource-started 0
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-merge states ([] :panel) initial $ {} $ :action (respo.resource/resource-failed 2 99)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bad-nested-generic-struct-field)
              :code $ quote $ let
                  ready-bad $ respo.resource/resource-ready 1 $ respo.resource/resource-idle (Some 42)
                  initial $ CursorNestedGenericTestState :resource-action (respo.resource/resource-started 0) :host-action (respo.resource/resource-started 0) :deep-actions $ []
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :resource-action ready-bad
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bad-deep-nested-enum-payload)
              :code $ quote $ let
                  deep-bad $ [] $ []
                    [] $ respo.resource/resource-ready 1 42
                  initial $ CursorNestedGenericTestState :resource-action (respo.resource/resource-started 0) :host-action (respo.resource/resource-started 0) :deep-actions $ []
                  states $ update-state-tree ({}) ([] :panel) initial
                update-state-tree-kv states ([] :panel) :deep-actions deep-bad
              :tags $ #{} :regression :unit
        'update-state-tree-merge $ %{} 'CodeEntry
          :code $ quote $ defn update-state-tree-merge (states cursor state0 changes)
            let
                path $ append (map cursor respo.schema/state-value) (respo.schema/state-value :data)
                current-state $ get-state-at states path
                state $ .unwrap-or current-state $ respo.schema/state-value state0
              match
                try-decode-map-as changes $ Map Dynamic Dynamic
                (:ok changes-map)
                  update-state-tree states cursor $ &map:fold-kv changes-map state $ fn (acc raw-k raw-v)
                    merge-state-kv acc (respo.schema/state-value raw-k) (respo.schema/state-value raw-v)
                (:err _)
                  do (eprintln |unknown-changes-to-merge changes) (respo.schema/state-value states)
          :schema $ quote $ Fn Dynamic (List KeyInput) S Changes (-> respo.schema/StateValue) (:generics KeyInput S Changes) (:features :erased-cache :io :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-tree-on-invalid-base)
              :code $ quote $ let
                  result $ update-state-tree-merge ({}) ([]) 1 $ {}
                match
                  get-state-at result $ [] :data
                  (:some value)
                    assert |invalid-base-preserves-state $ &= (respo.schema/state-value 1) value
                  (:none) (assert |invalid-base-keeps-data false)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |merges-mixed-key-map-without-rewriting-path)
              :code $ quote $ let
                  states $ update-state-tree ({}) ([] :panel |task-1)
                    {} (:draft |old) (:locked? false)
                  updated $ update-state-tree-merge states ([] :panel |task-1) ({})
                    {} $ :draft |new
                assert=
                  {} (:draft |new) (:locked? false)
                  .unwrap $ get-state-at updated $ [] :panel |task-1 :data
                assert=
                  {} (:draft |old) (:locked? false)
                  .unwrap $ get-state-at states $ [] :panel |task-1 :data
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |merges-struct-base-without-mutating-original)
              :code $ quote $ let
                  original $ respo.schema/EventConfig :stop-propagation? true :listener-mode $ respo.schema/ListenerMode :property
                  updated $ update-state-tree-merge ({}) ([]) original $ {} (:stop-propagation? false)
                assert=
                  respo.schema/EventConfig :stop-propagation? false :listener-mode $ respo.schema/ListenerMode :property
                  .unwrap $ get-state-at updated $ [] :data
                assert= original $ respo.schema/EventConfig :stop-propagation? true :listener-mode $ respo.schema/ListenerMode :property
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |keeps-tree-for-non-map-changes)
              :code $ quote $ let
                  original $ update-state-tree ({}) ([] :panel |task-1)
                    {} $ :draft |old
                assert= original $ update-state-tree-merge original ([] :panel |task-1) ({}) :not-a-map
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|unknown-state-to-merge 1") (:name |rejects-nonempty-merge-into-invalid-base)
              :code $ quote $ update-state-tree-merge ({}) ([]) 1
                {} $ :draft |new
              :tags $ #{} :regression :unit
        'update-states $ %{} 'CodeEntry
          :code $ quote $ defn update-states (store cursor new-state)
            assoc store :states $ update-state-tree
                get store :states
                , .unwrap-or $ assert-type ({}) respo.schema/StateValue
              , cursor new-state
          :schema $ quote $ Fn (Map Tag respo.schema/StateValue) (List KeyInput) S
            -> $ Map Tag respo.schema/StateValue
            :generics KeyInput S
            :features :js-ffi
            :open :decode
        'update-states-kv $ %{} 'CodeEntry
          :doc "|a quick dirty trick to partially update component state.\n\nnotice: need to handle empty state manually."
          :code $ quote $ defn update-states-kv (store cursor k v)
            .assoc store :states $ update-state-tree-kv
                get store :states
                , .unwrap-or $ assert-type ({}) respo.schema/StateValue
              , cursor k v
          :schema $ quote $ Fn (Map Tag respo.schema/StateValue) (List CursorKeyInput) K V
            -> $ Map Tag respo.schema/StateValue
            :generics K V CursorKeyInput
            :features :io :js-ffi
            :open :decode
        'update-states-merge $ %{} 'CodeEntry
          :code $ quote $ defn update-states-merge (store cursor state0 changes)
            let
                states $ match (calcit.core/get store :states)
                  (:some maybe-states)
                    if (js-nullish? maybe-states)
                      assert-type ({}) respo.schema/StateValue
                      , maybe-states
                  (:none)
                    assert-type ({}) respo.schema/StateValue
              .assoc store :states $ update-state-tree-merge states cursor state0 changes
          :schema $ quote $ Fn
            Map Tag $ JsNullish respo.schema/StateValue
            List KeyInput
            , S Changes
              -> $ Map Tag $ JsNullish respo.schema/StateValue
              :generics KeyInput S Changes
              :features :io :js-ffi
              :open :decode
          :tests $ []
            %{} 'TestEntry (:name |merges-struct-state-repeatedly)
              :code $ quote $ let
                  state0 $ CursorTestState :draft |a :locked? false :message |ready
                  store1 $ update-states-merge ({}) ([]) state0 $ {} (:draft |b)
                  store2 $ update-states-merge store1 ([]) state0 $ {} (:draft |c)
                  state2 $ coerce-cursor-test-state $ .unwrap
                    get-state-at store2 $ [] :states :data
                assert |state-remains-a-struct $ .some? $ try-struct->map state2
                assert |draft-is-updated $ &= |c $ :draft state2
                assert |other-field-is-preserved $ &= |ready $ :message state2
              :tags $ #{} :unit
            %{} 'TestEntry (:name |merges-into-missing-branch)
              :code $ quote $ let
                  store $ update-states-merge ({}) ([] :child) ({})
                    {} $ :value 1
                assert=
                  {} $ :states $ {}
                    :child $ {} $ :data
                      {} $ :value 1
                  , store
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |absence-migration-state-branches)
              :code $ quote $ let
                  seed $ &{} :ready? false :count 0
                  changes $ &{} :message | :nullable $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  as-store $ fn (m)
                    fn-type $ Fn
                      Map Tag $ JsNullish respo.schema/StateValue
                      -> $ Map Tag $ JsNullish respo.schema/StateValue
                    , m
                  result $ as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $ respo.schema/state-value $ &{} :data
                      &{} :ready? false :count 0 :message | :nullable $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                assert= result $ update-states-merge
                  as-store $ {} $ :other (respo.schema/state-value 7)
                  []
                  , seed changes
                assert= result $ update-states-merge
                  as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                  []
                  , seed changes
                assert= result $ update-states-merge
                  as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $ respo.schema/state-value $ &{}
                  []
                  , seed changes
                assert=
                  as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $ respo.schema/state-value $ &{} :child
                      &{} :data $ &{} :ready? false :count 0 :message | :nullable $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                  update-states-merge
                    as-store $ {}
                      :other $ respo.schema/state-value 7
                      :states $ respo.schema/state-value $ &{} :child
                        &{} :data $
                          fn ()
                            fn-type $ Fn
                              -> $ JsNullish Number
                              :features :js-ffi
                            , nil
                    [] :child
                    , seed changes
                assert=
                  as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $ respo.schema/state-value $ &{} :child
                      &{} :data $ &{} :ready? false :count 0 :message | :nullable $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                  update-states-merge
                    as-store $ {} $ :other (respo.schema/state-value 7)
                    [] :child
                    , seed changes
                assert=
                  as-store $ {}
                    :other $ respo.schema/state-value 7
                    :states $ respo.schema/state-value $ &{} :child
                      &{} :data $ &{} :ready? false :count 0 :message | :nullable $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                  update-states-merge
                    as-store $ {}
                      :other $ respo.schema/state-value 7
                      :states $ respo.schema/state-value $ &{} :child
                        (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                    [] :child
                    , seed changes
                let
                    existing $ as-store $ {}
                      :other $ respo.schema/state-value 7
                      :states $ respo.schema/state-value $ &{} :child
                        &{} :data $ &{} :preserved false
                  assert=
                    as-store $ {}
                      :other $ respo.schema/state-value 7
                      :states $ respo.schema/state-value $ &{} :child
                        &{} :data $ &{} :preserved false :message | :nullable $
                          fn ()
                            fn-type $ Fn
                              -> $ JsNullish Number
                              :features :js-ffi
                            , nil
                    update-states-merge existing ([] :child) seed changes
              :tags $ #{} :regression :unit
        'update-states-tree $ %{} 'CodeEntry
          :doc "|Update a states tree at cursor and return a typed respo.schema/States map directly, avoiding manual try-decode-map-as boilerplate in nominal store updaters."
          :code $ quote $ defn update-states-tree (states cursor new-state)
            let
                updated $ update-state-tree states cursor new-state
              match updated
                (Map m) m
                _ $ raise $ str-spaced "|expected States map from update-states-tree, got:" updated
          :schema $ quote $ Fn StateInput (List KeyInput) ValueInput (-> respo.schema/States) (:generics StateInput KeyInput ValueInput)
          :tests $ [] $ %{} 'TestEntry (:name |update-states-tree-returns-states)
            :code $ quote $ let
                st0 $ empty-states
                st1 $ update-states-tree st0 ([] :panel :filter) |active
                st2 $ update-states-tree st1 ([] :panel 2) 99
              assert=
                Some $ respo.schema/state-value |active
                get-state-at st2 $ [] :panel :filter :data
              assert=
                Some $ respo.schema/state-value 99
                get-state-at st2 $ [] :panel 2 :data
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.cursor
    'respo.dom $ %{} 'FileEntry
      :defs $ {}
        'DomCanvasContext $ %{} 'CodeEntry
          :doc "|Canvas 2D context capability used for text measurement."
          :code $ quote $ deftrait DomCanvasContext (:font 'String)
            .measure-text $ Fn T String (-> respo.dom/DomTextMetrics) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :measure-text |measureText
            :writable $ #{} :font
          :schema $ quote Trait
        'DomCanvasElement $ %{} 'CodeEntry
          :doc "|Canvas element capability; get-context returns a nullable 2D context in the subset Respo needs."
          :code $ quote $ deftrait DomCanvasElement
            .get-context $ Fn T String
              -> $ JsNullish respo.dom/DomCanvasContext
              :generics T
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :get-context |getContext
          :schema $ quote Trait
        'DomContainsNode $ %{} 'CodeEntry
          :doc "|Minimal external-object capability for Node.prototype.contains(target) across element and text-node targets."
          :code $ quote $ deftrait DomContainsNode
            .contains? $ Fn T JsObject (-> Bool) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :contains? |contains
          :schema $ quote Trait
        'DomDocument $ %{} 'CodeEntry
          :doc "|Document APIs used by Respo: querying elements, creating elements, and document roots."
          :code $ quote $ deftrait DomDocument (:head 'respo.dom/DomElement) (:body 'respo.dom/DomElement) (:document-element 'respo.dom/DomElement)
            .create-element $ Fn T String (-> respo.dom/DomElement) (:generics T)
            .query-selector $ Fn T String
              -> $ JsNullish respo.dom/DomElement
              :generics T
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:create-element |createElement) (:document-element |documentElement) (:query-selector |querySelector)
          :schema $ quote Trait
        'DomEditableTarget $ %{} 'CodeEntry
          :doc "|Minimal external-object capability for checking whether a DOM event target is an editable form control or contentEditable node."
          :code $ quote $ deftrait DomEditableTarget
            :tag-name $ JsNullish String
            :is-content-editable $ JsNullish Bool
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:is-content-editable |isContentEditable) (:tag-name |tagName)
          :schema $ quote Trait
        'DomElement $ %{} 'CodeEntry
          :doc "|Stable DOM element capability set used by renderer, patches and effects. Effects receive their root element as this trait (see `respo.schema/EffectParams`), so it also covers the layout reads (`:offset-*`, `:client-*`, `:scroll-*`), sibling navigation, `.closest`, `.contains?`, `.clone-node`, attribute access and `.scroll-into-view!` that effects commonly need."
          :code $ quote $ deftrait DomElement (:id 'String) (:text-content 'String) (:inner-html 'String) (:inner-text 'String) (:value 'String) (:checked 'Bool) (:disabled 'Bool) (:selected 'Bool) (:class-name 'String) (:type 'String) (:href 'String) (:dataset 'JsObject) (:style 'JsObject)
            :parent-element $ JsNullish respo.dom/DomElement
            :children 'respo.dom/DomElementCollection
            :first-element-child $ JsNullish respo.dom/DomElement
            :tag-name 'String
            :namespace-uri 'String
            :is-connected $ JsNullish Bool
            :move-before-fn $ JsNullish JsObject
            :scroll-top 'Number
            :scroll-left 'Number
            :scroll-width 'Number
            :scroll-height 'Number
            :client-width 'Number
            :client-height 'Number
            :offset-width 'Number
            :offset-height 'Number
            :offset-top 'Number
            :offset-left 'Number
            :next-element-sibling $ JsNullish respo.dom/DomElement
            :previous-element-sibling $ JsNullish respo.dom/DomElement
            .matches? $ Fn T String (-> Bool) (:generics T)
            .closest $ Fn T String
              -> $ JsNullish respo.dom/DomElement
              :generics T
            .contains? $ Fn T respo.dom/DomElement (-> Bool) (:generics T)
            .clone-node $ Fn T Bool (-> respo.dom/DomElement) (:generics T)
            .get-attribute $ Fn T String
              -> $ JsNullish String
              :generics T
            .set-attribute! $ Fn T String String (-> Unit) (:generics T)
            .scroll-into-view! $ Fn T (-> Unit) (:generics T)
            .click! $ Fn T (-> Unit) (:generics T)
            .query-selector $ Fn T String
              -> $ JsNullish respo.dom/DomElement
              :generics T
            .append-child! $ Fn T T (-> respo.dom/DomElement) (:generics T)
            .insert-before! $ Fn T T T (-> respo.dom/DomElement) (:generics T)
            .remove! $ Fn T (-> Unit) (:generics T)
            .move-before! $ Fn T respo.dom/DomElement (JsNullish respo.dom/DomElement) (-> Unit) (:generics T)
            .remove-attribute! $ Fn T String (-> Unit) (:generics T)
            .add-event-listener! $ Fn T String
              Fn respo.dom/DomEvent $ -> Unit
              -> Unit
              :generics T
            .remove-event-listener! $ Fn T String
              Fn respo.dom/DomEvent $ -> Unit
              -> Unit
              :generics T
            .dispatch-event! $ Fn T JsObject (-> Bool) (:generics T)
            .focus! $ Fn T (-> Unit) (:generics T)
            .focus-preserving-scroll! $ Fn T JsObject (-> Unit) (:generics T)
            .blur! $ Fn T (-> Unit) (:generics T)
            .select! $ Fn T (-> Unit) (:generics T)
            :owned-event-listeners $ JsNullish $ Map Tag
              Fn respo.dom/DomEvent $ -> Unit
            :global-listener $ JsNullish $ Fn js-ffi.browser/EventHost (-> Unit)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:click! |click) (:client-height |clientHeight) (:client-width |clientWidth) (:clone-node |cloneNode) (:contains? |contains) (:focus-preserving-scroll! |focus) (:get-attribute |getAttribute) (:global-listener |_global_listener) (:inner-html |innerHTML) (:insert-before! |insertBefore) (:is-connected |isConnected) (:move-before! |moveBefore) (:move-before-fn |moveBefore) (:namespace-uri |namespaceURI) (:next-element-sibling |nextElementSibling) (:offset-height |offsetHeight) (:offset-left |offsetLeft) (:offset-top |offsetTop) (:offset-width |offsetWidth) (:owned-event-listeners |__respo_calcit_event_listeners) (:parent-element |parentElement) (:previous-element-sibling |previousElementSibling) (:remove! |remove) (:scroll-height |scrollHeight) (:scroll-into-view! |scrollIntoView) (:scroll-left |scrollLeft) (:scroll-top |scrollTop) (:scroll-width |scrollWidth) (:set-attribute! |setAttribute)
            :writable $ #{} :checked :disabled :global-listener :id :inner-html :inner-text :owned-event-listeners :scroll-left :scroll-top :selected
          :schema $ quote Trait
        'DomElementCollection $ %{} 'CodeEntry
          :doc "|Indexed child element collection returned by the children property."
          :code $ quote $ deftrait DomElementCollection (:length 'Number)
            .item $ Fn T Number
              -> $ JsNullish respo.dom/DomElement
              :generics T
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'DomEvent $ %{} 'CodeEntry
          :doc "|Base native DOM event before Respo converts it into immutable event data."
          :code $ quote $ deftrait DomEvent (:type 'String)
            :target $ JsNullish respo.dom/DomElement
            :default-prevented 'Bool
            :key 'String
            :code 'String
            :key-code 'Number
            :ctrl-key 'Bool
            :meta-key 'Bool
            :alt-key 'Bool
            :shift-key 'Bool
            .prevent-default! $ Fn T (-> Unit) (:generics T)
            .stop-propagation! $ Fn T (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:alt-key |altKey) (:ctrl-key |ctrlKey) (:default-prevented |defaultPrevented) (:key-code |keyCode) (:meta-key |metaKey) (:prevent-default! |preventDefault) (:shift-key |shiftKey) (:stop-propagation! |stopPropagation)
          :schema $ quote Trait
        'DomInputEvent $ %{} 'CodeEntry
          :doc "|Input and change event surface used to read form values and checked state."
          :code $ quote $ deftrait DomInputEvent (:type 'String)
            :target $ JsNullish respo.dom/DomElement
            .prevent-default! $ Fn T (-> Unit) (:generics T)
            .stop-propagation! $ Fn T (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:prevent-default! |preventDefault) (:stop-propagation! |stopPropagation)
          :schema $ quote Trait
        'DomKeyboardEvent $ %{} 'CodeEntry
          :doc "|Keyboard event fields used by Respo key handlers and global keyboard forwarding."
          :code $ quote $ deftrait DomKeyboardEvent (:type 'String) (:key 'String) (:code 'String) (:key-code 'Number) (:ctrl-key 'Bool) (:meta-key 'Bool) (:alt-key 'Bool) (:shift-key 'Bool)
            :target $ JsNullish respo.dom/DomElement
            .prevent-default! $ Fn T (-> Unit) (:generics T)
            .stop-propagation! $ Fn T (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:alt-key |altKey) (:ctrl-key |ctrlKey) (:key-code |keyCode) (:meta-key |metaKey) (:prevent-default! |preventDefault) (:shift-key |shiftKey) (:stop-propagation! |stopPropagation)
          :schema $ quote Trait
        'DomMediaQueryList $ %{} 'CodeEntry
          :doc "|External-object capability for MediaQueryList exposing :matches? and addEventListener/removeEventListener."
          :code $ quote $ deftrait DomMediaQueryList (:matches? 'Bool)
            .add-event-listener! $ Fn T String
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :generics T
            .remove-event-listener! $ Fn T String
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :generics T
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:add-event-listener! |addEventListener) (:matches? |matches) (:remove-event-listener! |removeEventListener)
          :schema $ quote Trait
        'DomStorage $ %{} 'CodeEntry
          :doc "|Browser storage capability used by Respo persistence. Nullish reads model absent keys."
          :code $ quote $ deftrait DomStorage
            .get-item $ Fn T String
              -> $ JsNullish String
              :generics T
            .set-item! $ Fn T String String (-> Unit) (:generics T)
            .remove-item! $ Fn T String (-> Unit) (:generics T)
            .clear! $ Fn T (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:clear! |clear) (:get-item |getItem) (:remove-item! |removeItem) (:set-item! |setItem)
          :schema $ quote Trait
        'DomTextMetrics $ %{} 'CodeEntry
          :doc "|Canvas text measurement result used by Respo; width is the required stable field."
          :code $ quote $ deftrait DomTextMetrics (:width 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'DomWindow $ %{} 'CodeEntry
          :doc "|Window APIs used by Respo, including storage, timers, unload hooks, and global listeners."
          :code $ quote $ deftrait DomWindow (:document 'respo.dom/DomDocument) (:local-storage 'respo.dom/DomStorage) (:scroll-y 'Number) (:inner-height 'Number)
            :on-before-unload $ Fn respo.dom/DomEvent $ -> Unit
            :devtools-formatters $ JsNullish JsObject
            .add-event-listener! $ Fn T String
              Fn respo.dom/DomEvent $ -> Unit
              -> Unit
              :generics T
            .remove-event-listener! $ Fn T String
              Fn respo.dom/DomEvent $ -> Unit
              -> Unit
              :generics T
            .set-timeout $ Fn T
              Fn $ -> Unit
              , Number (-> Number) (:generics T)
            .scroll-to! $ Fn T Number Number (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:add-event-listener! |addEventListener) (:devtools-formatters |devtoolsFormatters) (:inner-height |innerHeight) (:local-storage |localStorage) (:on-before-unload |onbeforeunload) (:remove-event-listener! |removeEventListener) (:scroll-to! |scrollTo) (:scroll-y |scrollY) (:set-timeout |setTimeout)
          :schema $ quote Trait
        'clear-dom-prop! $ %{} 'CodeEntry
          :doc "|Clear a dynamic DOM element property (including on* event properties) to JS null."
          :code $ quote $ defn clear-dom-prop! (target prop-name)
            let
                reflect $ reflect-host
              .set reflect target prop-name $ js-null-unit
            , &unit
          :schema $ quote $ Fn DomElement String (-> Unit) (:features :js-ffi)
          :tags $ #{} :internal
        'clear-style-prop! $ %{} 'CodeEntry
          :doc "|Clear a camelCase inline CSS style property on target.style to JS null."
          :code $ quote $ defn clear-style-prop! (target style-name)
            let
                reflect $ reflect-host
              .set reflect target.:style style-name $ js-null-unit
            , &unit
          :schema $ quote $ Fn DomElement String (-> Unit) (:features :js-ffi)
          :tags $ #{} :internal
        'document-scroll-height $ %{} 'CodeEntry
          :doc "|Read document.documentElement.scrollHeight at the typed JS FFI boundary."
          :code $ quote $ defn document-scroll-height ()
            let
                doc $ js-cast js/document DomDocument
                root doc.:document-element
              , root.:scroll-height
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'editable-dom-target? $ %{} 'CodeEntry
          :doc "|Return true when a DOM event target is an INPUT, TEXTAREA, SELECT, or contentEditable element."
          :code $ quote $ defn editable-dom-target? (maybe-target)
            if (js-nullish? maybe-target) false $ let
                node $ js-cast maybe-target DomEditableTarget
                tag node.:tag-name
                editable? node.:is-content-editable
              if
                and (js-present? editable?) (identical? true editable?)
                , true $ if (js-present? tag)
                  or (= tag |INPUT) (= tag |TEXTAREA) (= tag |SELECT) (= tag |input) (= tag |textarea) (= tag |select)
                  , false
          :schema $ quote $ Fn (JsNullish JsObject) (-> Bool) (:features :js-ffi)
        'element-contains-object? $ %{} 'CodeEntry
          :doc "|Return true when DOM container contains the given event target object via Node.prototype.contains."
          :code $ quote $ defn element-contains-object? (container target)
            let
                node $ js-cast container DomContainsNode
              .contains? node target
          :schema $ quote $ Fn DomElement JsObject (-> Bool) (:features :js-ffi)
        'get-dataset-prop $ %{} 'CodeEntry
          :doc "|Read a DOM dataset property through the typed Reflect FFI boundary."
          :code $ quote $ defn get-dataset-prop (dataset prop-name)
            let
                reflect $ reflect-host
              .get reflect dataset prop-name
          :schema $ quote $ Fn JsObject String
            -> $ JsNullish JsObject
            :features :js-ffi
          :tags $ #{} :internal
        'js-null-unit $ %{} 'CodeEntry
          :doc "|Centralized JS null value for clearing DOM properties, styles, and event handlers."
          :code $ quote $ defn js-null-unit ()
            option->js-nullish $ assert-type None $ Option Unit
          :schema $ quote $ Fn
            -> $ JsNullish Unit
            :features :js-ffi
          :tags $ #{} :internal
        'match-media-list $ %{} 'CodeEntry
          :doc "|Call window.matchMedia(query) safely, returning Some<DomMediaQueryList> in browsers and None on Native/SSR."
          :code $ quote $ defn match-media-list (query)
            if
              = (&get-calcit-backend) :js
              match
                try-js $ let
                    win $ browser/window-host
                    mql $ .match-media win query
                  js-cast mql DomMediaQueryList
                (:ok mql) (Some mql)
                (:err _) None
              , None
          :schema $ quote $ Fn String
            -> $ Option DomMediaQueryList
            :features :js-ffi
        'media-query-matches? $ %{} 'CodeEntry
          :doc "|Safely evaluate window.matchMedia(query).matches, returning false on Native or SSR environments."
          :code $ quote $ defn media-query-matches? (query)
            if
              = (&get-calcit-backend) :js
              browser/media-matches? query
              , false
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'option->js-nullish $ %{} 'CodeEntry
          :doc "|Centralized Option-to-JsNullish conversion at the JS FFI boundary."
          :code $ quote $ defn option->js-nullish (opt)
            match opt
              (:none)
                assert-type nil $ JsNullish T
              (:some value) value
          :schema $ quote $ Fn (Option T)
            -> $ JsNullish T
            :generics T
            :features :js-ffi
          :tags $ #{} :internal
        'set-dataset-prop! $ %{} 'CodeEntry
          :doc "|Write a DOM dataset property through the typed Reflect FFI boundary."
          :code $ quote $ defn set-dataset-prop! (dataset prop-name value)
            let
                reflect $ reflect-host
              .set reflect dataset prop-name value
            , &unit
          :schema $ quote $ Fn JsObject String V (-> Unit) (:generics V) (:features :js-ffi)
          :tags $ #{} :internal
        'set-dom-prop! $ %{} 'CodeEntry
          :doc "|Set a dynamic DOM element property through the typed Reflect FFI boundary."
          :code $ quote $ defn set-dom-prop! (target prop-name value)
            let
                reflect $ reflect-host
              .set reflect target prop-name value
            , &unit
          :schema $ quote $ Fn DomElement String V (-> Unit) (:generics V) (:features :js-ffi)
          :tags $ #{} :internal
        'set-event-prop! $ %{} 'CodeEntry
          :doc "|Assign a DOM on* event handler property through the typed Reflect FFI boundary."
          :code $ quote $ defn set-event-prop! (target prop-name handler)
            let
                reflect $ reflect-host
              .set reflect target prop-name handler
            , &unit
          :schema $ quote $ Fn DomElement String
            Fn DomEvent $ -> Unit
            -> Unit
            :features :js-ffi
          :tags $ #{} :internal
        'set-inner-html! $ %{} 'CodeEntry
          :code $ quote $ defn set-inner-html! (style-el content) (calcit.js/set! style-el.:inner-html content) &unit
          :schema $ quote $ Fn DomElement String (-> Unit) (:features :js-ffi)
        'set-scroll-top! $ %{} 'CodeEntry
          :doc "|Set scrollTop on a DomElement at the typed JS FFI boundary."
          :code $ quote $ defn set-scroll-top! (el top) (calcit.js/set! el.:scroll-top top) &unit
          :schema $ quote $ Fn DomElement Number (-> Unit) (:features :js-ffi)
        'set-style-prop! $ %{} 'CodeEntry
          :doc "|Set a camelCase inline CSS style property on target.style through the typed Reflect FFI boundary."
          :code $ quote $ defn set-style-prop! (target style-name style-value)
            let
                reflect $ reflect-host
              .set reflect target.:style style-name style-value
            , &unit
          :schema $ quote $ Fn DomElement String String (-> Unit) (:features :js-ffi)
          :tags $ #{} :internal
        'window-inner-height $ %{} 'CodeEntry
          :doc "|Read window.innerHeight at the typed JS FFI boundary."
          :code $ quote $ defn window-inner-height ()
            let
                w $ js-cast js/window DomWindow
              , w.:inner-height
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
        'window-scroll-to-top! $ %{} 'CodeEntry
          :doc "|Scroll window to (0, 0) at the typed JS FFI boundary."
          :code $ quote $ defn window-scroll-to-top! ()
            let
                w $ js-cast js/window DomWindow
              .scroll-to! w 0 0
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'window-scroll-y $ %{} 'CodeEntry
          :doc "|Read window.scrollY at the typed JS FFI boundary."
          :code $ quote $ defn window-scroll-y ()
            let
                w $ js-cast js/window DomWindow
              , w.:scroll-y
          :schema $ quote $ Fn (-> Number) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.dom $ :require (js-ffi.browser :as browser)
          js-ffi.shared :refer $ reflect-host
    'respo.ffi.browser $ %{} 'FileEntry
      :defs $ {}
        'effect-element $ %{} 'CodeEntry
          :doc "|Deprecated: effects now receive `el` as a typed `respo.dom/DomElement` (see `respo.schema/EffectParams`), so this check is no longer needed. Raises a JS FFI contract violation when the value is not a DOM element host."
          :code $ quote $ defn effect-element (el)
            narrow-element $ browser/element-host el
          :schema $ quote $ Fn T (-> respo.dom/DomElement) (:generics T) (:features :js-ffi)
          :tags $ #{} :deprecated
        'host-element $ %{} 'CodeEntry
          :code $ quote $ defn host-element (element)
            unsafe-coerce element $ quote js-ffi.browser/DomElementHost
          :schema $ quote $ Fn T (-> browser/DomElementHost) (:generics T)
            :where $ T DomElement
            :features :js-ffi
        'narrow-element $ %{} 'CodeEntry
          :doc "|Narrow the generic js-ffi DOM host to Respo's richer renderer DOM trait at the sole cross-library object boundary."
          :code $ quote $ defn narrow-element (host-element)
            unsafe-coerce host-element $ quote respo.dom/DomElement
          :schema $ quote $ Fn browser/DomElementHost (-> respo.dom/DomElement) (:features :js-ffi)
        'query-selector $ %{} 'CodeEntry
          :doc "|查询浏览器 document，返回 Option<respo.dom/DomElement>，供 render! 等 Respo API 使用。命中时保留宿主对象身份，未命中返回 None，无效选择器及缺少 document 的宿主错误继续抛出。复用既有 narrow-element 跨库信任边界；不验证所有 DomElement 字段，不创建或修改元素。"
          :code $ quote $ defn query-selector (selector)
            match (browser/query-selector selector)
              (:none) None
              (:some element)
                Some $ narrow-element element
          :schema $ quote $ Fn String
            -> $ Option respo.dom/DomElement
            :features :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.ffi.browser $ :require (js-ffi.browser :as browser)
    'respo.hooks $ %{} 'FileEntry
      :defs $ {}
        '*click-outside-hooks $ %{} 'CodeEntry
          :code $ quote $ defref *click-outside-hooks ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) ClickOutsideHook
        '*click-outside-listeners $ %{} 'CodeEntry
          :code $ quote $ defref *click-outside-listeners ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey)
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        '*clipboard-timer-refs $ %{} 'CodeEntry
          :code $ quote $ defref *clipboard-timer-refs ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey)
              EphemeralRef $ Option Number
        '*debounce-runners $ %{} 'CodeEntry
          :code $ quote $ defref *debounce-runners ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) DebounceRunner
        '*default-states-op $ %{} 'CodeEntry
          :doc "|Internal Ref holding the optional application-level state-op builder registered via register-states-op!."
          :code $ quote $ defref *default-states-op None
          :schema $ quote $ Ref (Option StatesOpBuilder)
        '*ephemeral-store $ %{} 'CodeEntry
          :doc "|Cursor-keyed ephemeral cell store excluded from serialized States snapshots."
          :code $ quote $ defref *ephemeral-store ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) schema/StateValue
        '*escape-key-hooks $ %{} 'CodeEntry
          :code $ quote $ defref *escape-key-hooks ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) EscapeKeyHook
        '*escape-key-listeners $ %{} 'CodeEntry
          :code $ quote $ defref *escape-key-listeners ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey)
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        '*keydown-hooks $ %{} 'CodeEntry
          :code $ quote $ defref *keydown-hooks ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) KeydownHook
        '*keydown-listeners $ %{} 'CodeEntry
          :code $ quote $ defref *keydown-listeners ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey)
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        '*media-query-hooks $ %{} 'CodeEntry
          :code $ quote $ defref *media-query-hooks ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) MediaQueryHook
        '*media-query-subs $ %{} 'CodeEntry
          :code $ quote $ defref *media-query-subs ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) MediaQuerySubscription
        '*next-sandbox-payload-id $ %{} 'CodeEntry
          :code $ quote $ defref *next-sandbox-payload-id 1
          :schema $ quote $ Ref Number
        '*next-scoped-op-id $ %{} 'CodeEntry
          :code $ quote $ defref *next-scoped-op-id 1
          :schema $ quote $ Ref Number
        '*sandbox-payloads $ %{} 'CodeEntry
          :code $ quote $ defref *sandbox-payloads ({})
          :schema $ quote $ Ref (Map Number schema/StateValue)
        '*scoped-states-ops $ %{} 'CodeEntry
          :doc "|Internal registry mapping integer :respo/state-op tokens stored in States maps to their StatesOpBuilder."
          :code $ quote $ defref *scoped-states-ops ({})
          :schema $ quote $ Ref (Map Number StatesOpBuilder)
        '*window-scroll-hooks $ %{} 'CodeEntry
          :doc "|Internal cursor-keyed registry keeping the latest WindowScrollHook handle so passive window scroll listeners never capture stale ScrollFlags."
          :code $ quote $ defref *window-scroll-hooks ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey) WindowScrollHook
        '*window-scroll-listeners $ %{} 'CodeEntry
          :doc "|Internal cursor-keyed registry of active passive window scroll listeners for clean removal on unmount."
          :code $ quote $ defref *window-scroll-listeners ({})
          :schema $ quote $ Ref
            Map (List schema/CoordKey)
              Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        'ClickOutsideHook $ %{} 'CodeEntry
          :doc "|Cursor-scoped click-outside hook implementing DomBehavior (.attach attaches container ref) and RespoPlugin (.ui mounts document pointerdown listener)."
          :code $ quote $ defstruct ClickOutsideHook (:impls DomBehavior RespoPlugin)
            :cursor $ List schema/CoordKey
            :active? Bool
            :el-ref $ EphemeralRef $ Option dom/DomElement
            :on-outside $ Fn (-> Unit) (:features :io :state)
          :schema $ quote StructDef
        'ClickOutsideHook-DomBehavior $ %{} 'CodeEntry
          :code $ quote $ defimpl ClickOutsideHook DomBehavior
            .attach $ fn (self props)
              .chain-ref props $ fn (maybe-el)
                fn-type $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
                attach-click-outside-ref! self maybe-el
          :schema $ quote Impl
        'ClickOutsideHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl ClickOutsideHook RespoPlugin
            .ui $ fn (self)
              swap! *click-outside-hooks $ fn (m)
                assoc m (:cursor self) self
              schema/Component :name :click-outside-sentinel :effects
                [] $ effect-click-outside $ :cursor self
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |click-outside-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'ClipboardHook $ %{} 'CodeEntry
          :doc "|Cursor-scoped clipboard hook providing .copy! (via navigator.clipboard.writeText) and auto-resetting .copied? state (default 1500ms)."
          :code $ quote $ defstruct ClipboardHook (:impls ClipboardOps RespoPlugin)
            :cursor $ List schema/CoordKey
            :timeout-ms Number
            :copied-slot $ StateSlot Bool
            :timer-ref $ EphemeralRef $ Option Number
          :schema $ quote StructDef
        'ClipboardHook-ClipboardOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ClipboardHook ClipboardOps
            .copied? $ fn (self)
              .get $ :copied-slot self
            .copy! $ fn (self text d!) (write-clipboard-safe! text)
              cancel-timer-ref! $ :timer-ref self
              .set! (:copied-slot self) true d!
              when
                and
                  = (&get-calcit-backend) :js
                  > (:timeout-ms self) 0
                let
                    timer-ref $ :timer-ref self
                    copied-slot $ :copied-slot self
                    timer-id $ browser/set-timeout!
                      fn ()
                        fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
                        .set-ref! timer-ref None
                        .set! copied-slot false d!
                      :timeout-ms self
                  .set-ref! timer-ref $ Some timer-id
                  , &unit
              , &unit
            .reset! $ fn (self d!)
              cancel-timer-ref! $ :timer-ref self
              .set! (:copied-slot self) false d!
          :schema $ quote Impl
        'ClipboardHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl ClipboardHook RespoPlugin
            .ui $ fn (self)
              swap! *clipboard-timer-refs $ fn (m)
                assoc m (:cursor self) (:timer-ref self)
              schema/Component :name :clipboard-sentinel :effects
                [] $ effect-clipboard-cleanup $ :cursor self
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |clipboard-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'ClipboardOps $ %{} 'CodeEntry
          :doc "|Clipboard copy and copied-status operations implemented by ClipboardHook."
          :code $ quote $ deftrait ClipboardOps
            .copied? $ Fn Self $ -> Bool
            .copy! $ Fn Self String
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :js-ffi :state
            .reset! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :js-ffi :state
          :schema $ quote Trait
        'ComposedBehavior $ %{} 'CodeEntry
          :doc "|Composite DomBehavior that applies a list of heterogeneous (Dyn DomBehavior) values in order."
          :code $ quote $ defstruct ComposedBehavior (:impls DomBehavior)
            :attach-fn $ Fn respo.schema/DomProps (-> respo.schema/DomProps) (:features :io :state)
          :schema $ quote StructDef
        'ComposedBehavior-DomBehavior $ %{} 'CodeEntry
          :code $ quote $ defimpl ComposedBehavior DomBehavior
            .attach $ fn (self props)
              let
                  f $ :attach-fn self
                f props
          :schema $ quote Impl
        'DebounceRunner $ %{} 'CodeEntry
          :code $ quote $ defstruct DebounceRunner (:pending? Bool)
            :timer-ref $ EphemeralRef $ Option Number
            :commit! $ Fn (-> Unit) (:features :io :js-ffi :state)
          :schema $ quote StructDef
        'DebouncedValueHook $ %{} 'CodeEntry
          :doc "|Cursor-scoped debounced value handle backed by EphemeralRef timer and StateSlot<V>, implementing DebouncedValueOps and RespoPlugin."
          :code $ quote $ defstruct DebouncedValueHook (:generics V) (:impls DebouncedValueOps RespoPlugin)
            :cursor $ List schema/CoordKey
            :value V
            :delay-ms Number
            :slot $ StateSlot V
            :timer-ref $ EphemeralRef $ Option Number
          :schema $ quote StructDef
        'DebouncedValueHook-DebouncedValueOps $ %{} 'CodeEntry
          :code $ quote $ defimpl DebouncedValueHook DebouncedValueOps (.debounced debounced-value-get) (.pending? debounced-value-pending?) (.flush! debounced-value-flush!) (.cancel! debounced-value-cancel!)
          :schema $ quote Impl
        'DebouncedValueHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl DebouncedValueHook RespoPlugin (.ui debounced-value-ui)
          :schema $ quote Impl
        'DebouncedValueOps $ %{} 'CodeEntry
          :doc "|Operations on a cursor-scoped DebouncedValueHook<V>: read debounced value, check pending?, flush immediately, or cancel timer."
          :code $ quote $ deftrait DebouncedValueOps
            .debounced $ Fn (respo.hooks/DebouncedValueHook V) (-> V) (:generics V)
            .pending? $ Fn (respo.hooks/DebouncedValueHook V) (-> Bool) (:generics V)
              :where $ V Eq
            .flush! $ Fn (respo.hooks/DebouncedValueHook V)
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :generics V
              :where $ V Eq
              :features :io :js-ffi :state
            .cancel! $ Fn (respo.hooks/DebouncedValueHook V) (-> Unit) (:generics V) (:features :js-ffi :state)
          :schema $ quote Trait
        'DefaultStatesOp $ %{} 'CodeEntry
          :doc "|Nominal :states fallback action shape used when neither a scoped :respo/state-op nor register-states-op! is configured."
          :code $ quote $ defenum DefaultStatesOp (:generics V)
            :states (List respo.schema/CoordKey) V
          :schema $ quote EnumDef
        'DemoConfirmPlugin $ %{} 'CodeEntry
          :doc "|Internal test fixture demonstrating a stateful nominal RespoPlugin + OverlayOps dialog hook."
          :code $ quote $ defstruct DemoConfirmPlugin (:impls RespoPlugin OverlayOps)
            :open-slot $ StateSlot Bool
            :title String
          :schema $ quote StructDef
        'DemoConfirmPlugin-OverlayOps $ %{} 'CodeEntry
          :code $ quote $ defimpl DemoConfirmPlugin OverlayOps
            .open? $ fn (self)
              .get $ :open-slot self
            .open! $ fn (self d!)
              .set! (:open-slot self) true d!
            .close! $ fn (self d!)
              .set! (:open-slot self) false d!
            .toggle! $ fn (self d!)
              .set! (:open-slot self)
                not $ .get $ :open-slot self
                , d!
          :schema $ quote Impl
        'DemoConfirmPlugin-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl DemoConfirmPlugin RespoPlugin
            .ui $ fn (self)
              schema/Component :name :demo-confirm :effects ([]) :listeners ([]) :tree None
          :schema $ quote Impl
        'DisclosureHook $ %{} 'CodeEntry
          :doc "|Boolean disclosure hook implementing OverlayOps (.open?, .open!, .close!, .toggle!)."
          :code $ quote $ defstruct DisclosureHook (:impls OverlayOps)
            :slot $ StateSlot Bool
          :schema $ quote StructDef
        'DisclosureHook-OverlayOps $ %{} 'CodeEntry
          :code $ quote $ defimpl DisclosureHook OverlayOps
            .open? $ fn (self)
              .get $ :slot self
            .open! $ fn (self d!)
              .set! (:slot self) true d!
            .close! $ fn (self d!)
              .set! (:slot self) false d!
            .toggle! $ fn (self d!)
              .set! (:slot self)
                not $ .get $ :slot self
                , d!
          :schema $ quote Impl
        'DomBehavior $ %{} 'CodeEntry
          :doc "|Trait for headless DOM behaviors (scroll tracking, focus traps, keyboard shortcuts) that non-destructively enrich DomProps via .attach."
          :code $ quote $ deftrait DomBehavior
            .attach $ Fn Self respo.schema/DomProps (-> respo.schema/DomProps) (:features :io :state)
          :schema $ quote Trait
        'DomProps-DomPropsChainOps $ %{} 'CodeEntry
          :code $ quote $ defimpl respo.schema/DomProps DomPropsChainOps (.chain-ref chain-dom-ref) (.chain-on chain-dom-on)
            .attach-behavior $ fn (props behavior) (.attach behavior props)
          :schema $ quote Impl
        'DomPropsChainOps $ %{} 'CodeEntry
          :doc "|Composable, non-clobbering ref, event listener, and DomBehavior chaining operations implemented on respo.schema/DomProps."
          :code $ quote $ deftrait DomPropsChainOps
            .chain-ref $ Fn Self
              Fn (JsNullish respo.dom/DomElement) (-> Unit) (:features :io :state)
              -> respo.schema/DomProps
            .chain-on $ Fn Self Tag respo.schema/EventHandler $ -> respo.schema/DomProps
            .attach-behavior $ Fn Self B (-> respo.schema/DomProps) (:generics B)
              :where $ B respo.hooks/DomBehavior
              :features :io :state
          :schema $ quote Trait
        'ElementScrollHook $ %{} 'CodeEntry
          :doc "|Polymorphic DOM element scroll hook implementing both Scrollable and DomBehavior."
          :code $ quote $ defstruct ElementScrollHook (:impls Scrollable DomBehavior)
            :flags-slot $ StateSlot ScrollFlags
            :top-ref $ EphemeralRef Number
            :el-ref $ EphemeralRef $ Option respo.dom/DomElement
            :options ScrollOptions
          :schema $ quote StructDef
        'ElementScrollHook-DomBehavior $ %{} 'CodeEntry
          :code $ quote $ defimpl ElementScrollHook DomBehavior
            .attach $ fn (self props)
              let
                  with-ref $ .chain-ref props $ fn (maybe-el)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
                    attach-scroll-element-ref! self maybe-el
                .chain-on with-ref :scroll $ fn (_e d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  match
                    .get-ref $ :el-ref self
                    (:some el)
                      sync-scroll-metrics! self (read-dom-scroll-top el) (read-dom-scroll-height el) (read-dom-client-height el) d!
                    (:none) &unit
                  , &unit
          :schema $ quote Impl
        'ElementScrollHook-Scrollable $ %{} 'CodeEntry
          :code $ quote $ defimpl ElementScrollHook Scrollable
            .scrolled? $ fn (self)
              :scrolled? $ .get $ :flags-slot self
            .near-bottom? $ fn (self)
              :near-bottom? $ .get $ :flags-slot self
            .raw-top $ fn (self)
              .get-ref $ :top-ref self
            .scroll-to-top! $ fn (self)
              .set-ref! (:top-ref self) 0
              match
                .get-ref $ :el-ref self
                (:some el) (dom/set-scroll-top! el 0)
                (:none) &unit
              , &unit
          :schema $ quote Impl
        'EphemeralRef $ %{} 'CodeEntry
          :doc "|Typed cursor-scoped ephemeral reference returned by use-ref."
          :code $ quote $ defstruct EphemeralRef (:generics T) (:impls EphemeralRefOps)
            :cursor $ List respo.schema/CoordKey
            :initial T
          :schema $ quote StructDef
        'EphemeralRef-EphemeralRefOps $ %{} 'CodeEntry
          :code $ quote $ defimpl EphemeralRef EphemeralRefOps (.get-ref ephemeral-ref-get) (.set-ref! ephemeral-ref-set!) (.update-ref! ephemeral-ref-update!) (.clear-ref! ephemeral-ref-clear!)
          :schema $ quote Impl
        'EphemeralRefOps $ %{} 'CodeEntry
          :doc "|Mutable cursor-addressed ephemeral reference operations that do not trigger VDOM diffs or pollute serialized States."
          :code $ quote $ deftrait EphemeralRefOps
            .get-ref $ Fn (respo.hooks/EphemeralRef V) (-> V) (:generics V) (:features :state)
            .set-ref! $ Fn (respo.hooks/EphemeralRef V) V (-> Unit) (:generics V) (:features :state)
            .update-ref! $ Fn (respo.hooks/EphemeralRef V)
              Fn V (-> V) (:features :pass)
              -> Unit
              :generics V
              :features :state
            .clear-ref! $ Fn (respo.hooks/EphemeralRef V) (-> Unit) (:generics V) (:features :state)
          :schema $ quote Trait
        'EscapeKeyHook $ %{} 'CodeEntry
          :doc "|Cursor-scoped Escape key listener hook implementing RespoPlugin (.ui mounts a window keydown listener)."
          :code $ quote $ defstruct EscapeKeyHook (:impls RespoPlugin)
            :cursor $ List schema/CoordKey
            :active? Bool
            :on-escape $ Fn (-> Unit) (:features :io :state)
          :schema $ quote StructDef
        'EscapeKeyHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl EscapeKeyHook RespoPlugin
            .ui $ fn (self)
              swap! *escape-key-hooks $ fn (m)
                assoc m (:cursor self) self
              schema/Component :name :escape-key-sentinel :effects
                [] $ effect-escape-key $ :cursor self
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |escape-key-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'HookSandbox $ %{} 'CodeEntry
          :doc "|Headless Native/JS/WASM hook testing sandbox returned by make-hook-sandbox."
          :code $ quote $ defstruct HookSandbox (:impls HookSandboxOps)
            :states-ref $ Ref respo.schema/States
            :count-ref $ Ref Number
            :op-id Number
          :schema $ quote StructDef
        'HookSandbox-HookSandboxOps $ %{} 'CodeEntry
          :code $ quote $ defimpl HookSandbox HookSandboxOps
            .states $ fn (self)
              bind-states-op-id
                deref $ :states-ref self
                :op-id self
            .dispatcher $ fn (self)
              fn (op)
                fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                swap! (:count-ref self)
                  fn (n) (+ n 1)
                match (try-struct->map op)
                  (:some _)
                    struct-match op
                      SandboxStateOp sop $ match
                        take-sandbox-payload! $ :payload-id sop
                        (:some val)
                          do
                            swap! (:states-ref self)
                              fn (current)
                                put-sandbox-state-at current (:cursor sop) val
                            , &unit
                        (:none) &unit
                      _ _ &unit
                  (:none) &unit
                , &unit
            .dispatch-count $ fn (self)
              deref $ :count-ref self
            .reset-sandbox! $ fn (self)
              reset! (:states-ref self)
                assert-type ({}) schema/States
              reset! (:count-ref self) 0
              , &unit
          :schema $ quote Impl
        'HookSandboxOps $ %{} 'CodeEntry
          :doc "|Headless in-memory hook testing harness operations."
          :code $ quote $ deftrait HookSandboxOps
            .states $ Fn Self (-> respo.schema/States) (:features :state)
            .dispatcher $ Fn Self $ ->
              Fn *dispatch-op (-> Unit) (:features :io :state)
            .dispatch-count $ Fn Self (-> Number) (:features :state)
            .reset-sandbox! $ Fn Self (-> Unit) (:features :state)
          :schema $ quote Trait
        'HookTestRecord $ %{} 'CodeEntry
          :doc "|Internal test fixture struct for verifying nominal defstruct roundtrips through use-state."
          :code $ quote $ defstruct HookTestRecord (:title String) (:count Number)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'KeyShortcut $ %{} 'CodeEntry
          :doc "|Declarative keyboard shortcut specification for use-keydown (:ignore-inputs? defaults to true via key-shortcut)."
          :code $ quote $ defstruct KeyShortcut (:impls KeyShortcutOps) (:key String) (:meta? Bool) (:ctrl? Bool) (:shift? Bool) (:alt? Bool) (:ignore-inputs? Bool)
          :schema $ quote StructDef
        'KeyShortcut-KeyShortcutOps $ %{} 'CodeEntry
          :code $ quote $ defimpl KeyShortcut KeyShortcutOps
            .with-meta $ fn (self v) (assoc self :meta? v)
            .with-ctrl $ fn (self v) (assoc self :ctrl? v)
            .with-shift $ fn (self v) (assoc self :shift? v)
            .with-alt $ fn (self v) (assoc self :alt? v)
            .with-ignore-inputs $ fn (self v) (assoc self :ignore-inputs? v)
          :schema $ quote Impl
        'KeyShortcutOps $ %{} 'CodeEntry
          :doc "|Fluent builder methods for configuring KeyShortcut modifiers and input-ignoring policy."
          :code $ quote $ deftrait KeyShortcutOps
            .with-meta $ Fn Self Bool $ -> respo.hooks/KeyShortcut
            .with-ctrl $ Fn Self Bool $ -> respo.hooks/KeyShortcut
            .with-shift $ Fn Self Bool $ -> respo.hooks/KeyShortcut
            .with-alt $ Fn Self Bool $ -> respo.hooks/KeyShortcut
            .with-ignore-inputs $ Fn Self Bool $ -> respo.hooks/KeyShortcut
          :schema $ quote Trait
        'KeydownHook $ %{} 'CodeEntry
          :doc "|Cursor-scoped declarative keyboard shortcut hook implementing RespoPlugin (.ui mounts a window keydown listener)."
          :code $ quote $ defstruct KeydownHook (:impls RespoPlugin)
            :cursor $ List schema/CoordKey
            :active? Bool
            :shortcut KeyShortcut
            :on-trigger $ Fn (-> Unit) (:features :io :state)
          :schema $ quote StructDef
        'KeydownHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl KeydownHook RespoPlugin
            .ui $ fn (self)
              swap! *keydown-hooks $ fn (m)
                assoc m (:cursor self) self
              schema/Component :name :keydown-sentinel :effects
                [] $ effect-keydown $ :cursor self
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |keydown-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'MediaQueryHook $ %{} 'CodeEntry
          :doc "|Responsive media-query hook implementing MediaQueryOps (.matches?, .query) and RespoPlugin (.ui subscribes to matchMedia change events)."
          :code $ quote $ defstruct MediaQueryHook (:impls MediaQueryOps RespoPlugin)
            :cursor $ List schema/CoordKey
            :query String
            :slot $ StateSlot Bool
          :schema $ quote StructDef
        'MediaQueryHook-MediaQueryOps $ %{} 'CodeEntry
          :code $ quote $ defimpl MediaQueryHook MediaQueryOps
            .matches? $ fn (self)
              .get $ :slot self
            .query $ fn (self) (:query self)
          :schema $ quote Impl
        'MediaQueryHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl MediaQueryHook RespoPlugin
            .ui $ fn (self)
              swap! *media-query-hooks $ fn (m)
                assoc m (:cursor self) self
              schema/Component :name :media-query-sentinel :effects
                [] $ effect-media-query (:cursor self) (:query self)
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |media-query-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'MediaQueryOps $ %{} 'CodeEntry
          :doc "|Read-only media query matching operations implemented by MediaQueryHook."
          :code $ quote $ deftrait MediaQueryOps
            .matches? $ Fn Self $ -> Bool
            .query $ Fn Self $ -> String
          :schema $ quote Trait
        'MediaQuerySubscription $ %{} 'CodeEntry
          :code $ quote $ defstruct MediaQuerySubscription (:mql dom/DomMediaQueryList)
            :handler $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
          :schema $ quote StructDef
        'OverlayOps $ %{} 'CodeEntry
          :doc "|Polymorphic open/close/toggle contract for modal, drawer, popover, and disclosure hooks."
          :code $ quote $ deftrait OverlayOps
            .open? $ Fn Self $ -> Bool
            .open! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .close! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .toggle! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote Trait
        'RespoPlugin $ %{} 'CodeEntry
          :doc "|Trait for stateful UI plugins (modals, drawers, prompts, alerts) that expose a rendered Component via .ui alongside domain methods."
          :code $ quote $ deftrait RespoPlugin
            .ui $ Fn Self (-> respo.schema/Component) (:features :io :state)
          :schema $ quote Trait
        'SandboxStateOp $ %{} 'CodeEntry
          :doc "|Internal nominal state-update payload intercepted in memory by HookSandbox."
          :code $ quote $ defstruct SandboxStateOp
            :cursor $ List respo.schema/CoordKey
            :payload-id Number
          :schema $ quote StructDef
        'ScrollFlags $ %{} 'CodeEntry
          :doc "|Low-frequency boolean scroll state flags stored in States by use-scroll."
          :code $ quote $ defstruct ScrollFlags (:scrolled? Bool) (:near-bottom? Bool)
          :schema $ quote StructDef
        'ScrollOptions $ %{} 'CodeEntry
          :doc "|Configuration for use-scroll: :sticky-threshold (px before .scrolled? flips true, default 4), :bottom-offset (px from bottom for .near-bottom?, default 24), and optional :on-reach-bottom callback fired on false -> true bottom transition."
          :code $ quote $ defstruct ScrollOptions (:impls Emptyable ScrollOptionsOps) (:sticky-threshold Number) (:bottom-offset Number)
            :on-reach-bottom $ Option $ Fn
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote StructDef
        'ScrollOptions-Emptyable $ %{} 'CodeEntry
          :code $ quote $ defimpl ScrollOptions Emptyable
            .empty $ fn (_self) (scroll-options)
          :schema $ quote Impl
        'ScrollOptions-ScrollOptionsOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ScrollOptions ScrollOptionsOps
            .with-sticky-threshold $ fn (self threshold) (assoc self :sticky-threshold threshold)
            .with-bottom-offset $ fn (self offset) (assoc self :bottom-offset offset)
            .with-on-reach-bottom $ fn (self callback)
              assoc self :on-reach-bottom $ Some callback
          :schema $ quote Impl
        'ScrollOptionsOps $ %{} 'CodeEntry
          :doc "|Fluent builder methods for configuring ScrollOptions."
          :code $ quote $ deftrait ScrollOptionsOps
            .with-sticky-threshold $ Fn Self Number $ -> Self
            .with-bottom-offset $ Fn Self Number $ -> Self
            .with-on-reach-bottom $ Fn Self
              Fn
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              -> Self
          :schema $ quote Trait
        'Scrollable $ %{} 'CodeEntry
          :doc "|Polymorphic scroll capability trait covering threshold flags (.scrolled?, .near-bottom?), ephemeral 60fps position (.raw-top), and imperative reset (.scroll-to-top!)."
          :code $ quote $ deftrait Scrollable
            .scrolled? $ Fn Self $ -> Bool
            .near-bottom? $ Fn Self $ -> Bool
            .raw-top $ Fn Self (-> Number) (:features :state)
            .scroll-to-top! $ Fn Self (-> Unit) (:features :io :state)
          :schema $ quote Trait
        'StateSlot $ %{} 'CodeEntry
          :doc "|Typed local component state handle returned by use-state, use-text-state, and use-num-state."
          :code $ quote $ defstruct StateSlot (:generics S) (:impls StateSlotOps) (:states respo.schema/States)
            :cursor $ List respo.schema/CoordKey
            :value S
            :initial S
          :schema $ quote StructDef
        'StateSlot-StateSlotOps $ %{} 'CodeEntry
          :code $ quote $ defimpl StateSlot StateSlotOps (.get state-slot-get) (.cursor state-slot-cursor) (.set! state-slot-set!) (.update! state-slot-update!) (.reset! state-slot-reset!)
          :schema $ quote Impl
        'StateSlotOps $ %{} 'CodeEntry
          :doc "|Typed read/write operations on a cursor-addressed component StateSlot<S>."
          :code $ quote $ deftrait StateSlotOps
            .get $ Fn (respo.hooks/StateSlot V) (-> V) (:generics V)
            .cursor $ Fn (respo.hooks/StateSlot V)
              -> $ List respo.schema/CoordKey
              :generics V
            .set! $ Fn (respo.hooks/StateSlot V) V
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :generics V
              :features :io :state
            .update! $ Fn (respo.hooks/StateSlot V)
              Fn V (-> V) (:features :pass)
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :generics V
              :features :io :state
            .reset! $ Fn (respo.hooks/StateSlot V)
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :generics V
              :features :io :state
          :schema $ quote Trait
        'StatesOpBuilder $ %{} 'CodeEntry
          :doc "|Nominal carrier for a cursor-to-*dispatch-op state action constructor stored in *default-states-op or on a States map."
          :code $ quote $ defstruct StatesOpBuilder
            :build $ Fn (List respo.schema/CoordKey) respo.schema/StateValue (-> *dispatch-op) (:features :state)
          :schema $ quote StructDef
        'TestNominalOp $ %{} 'CodeEntry
          :doc "|Internal test fixture enum asserting runtime StateValue validation in %::."
          :code $ quote $ defenum TestNominalOp
            :states (List respo.schema/CoordKey) respo.schema/StateValue
          :schema $ quote EnumDef
          :tags $ #{} :internal
        'TestNominalStore $ %{} 'CodeEntry
          :doc "|Internal test fixture struct asserting runtime Map<CoordKey, StateValue> validation in &%{}."
          :code $ quote $ defstruct TestNominalStore
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
          :schema $ quote StructDef
          :tags $ #{} :internal
        'ToggleHook $ %{} 'CodeEntry
          :doc "|Typed boolean toggle hook handle returned by use-toggle."
          :code $ quote $ defstruct ToggleHook (:impls ToggleOps)
            :slot $ StateSlot Bool
          :schema $ quote StructDef
        'ToggleHook-ToggleOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ToggleHook ToggleOps
            .on? $ fn (self)
              .get $ :slot self
            .cursor $ fn (self)
              .cursor $ :slot self
            .set! $ fn (self flag d!)
              .set! (:slot self) flag d!
            .toggle! $ fn (self d!)
              .set! (:slot self)
                not $ .get $ :slot self
                , d!
            .turn-on! $ fn (self d!)
              .set! (:slot self) true d!
            .turn-off! $ fn (self d!)
              .set! (:slot self) false d!
          :schema $ quote Impl
        'ToggleOps $ %{} 'CodeEntry
          :doc "|Boolean state operations implemented by ToggleHook (use-toggle)."
          :code $ quote $ deftrait ToggleOps
            .on? $ Fn Self $ -> Bool
            .cursor $ Fn Self $ -> (List respo.schema/CoordKey)
            .set! $ Fn Self Bool
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .toggle! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .turn-on! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            .turn-off! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote Trait
        'WindowScrollHook $ %{} 'CodeEntry
          :doc "|Polymorphic window/document scroll hook implementing both Scrollable and RespoPlugin (.ui renders a zero-layout sentinel span that attaches a passive window scroll listener on mount and cleans it up on unmount)."
          :code $ quote $ defstruct WindowScrollHook (:impls Scrollable RespoPlugin)
            :cursor $ List schema/CoordKey
            :flags-slot $ StateSlot ScrollFlags
            :top-ref $ EphemeralRef Number
            :mounted?-ref $ EphemeralRef Bool
            :options ScrollOptions
          :schema $ quote StructDef
        'WindowScrollHook-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl WindowScrollHook RespoPlugin
            .ui $ fn (self)
              swap! *window-scroll-hooks $ fn (m)
                assoc m (:cursor self) self
              schema/Component :name :window-scroll-sentinel :effects
                [] $ effect-window-scroll $ :cursor self
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |window-scroll-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote Impl
        'WindowScrollHook-Scrollable $ %{} 'CodeEntry
          :code $ quote $ defimpl WindowScrollHook Scrollable
            .scrolled? $ fn (self)
              :scrolled? $ .get $ :flags-slot self
            .near-bottom? $ fn (self)
              :near-bottom? $ .get $ :flags-slot self
            .raw-top $ fn (self)
              .get-ref $ :top-ref self
            .scroll-to-top! $ fn (self)
              .set-ref! (:top-ref self) 0
              if
                .get-ref $ :mounted?-ref self
                dom/window-scroll-to-top!
                , &unit
              , &unit
          :schema $ quote Impl
        'as-behavior $ %{} 'CodeEntry
          :doc "|Upcast any concrete type implementing DomBehavior into a (Dyn DomBehavior) trait object for heterogeneous composition with compose-behaviors / attach-behaviors."
          :code $ quote $ defn as-behavior (behavior)
            ComposedBehavior :attach-fn $ fn (props)
              fn-type $ Fn DomProps (-> DomProps) (:features :io :state)
              .attach behavior props
          :schema $ quote $ Fn B (-> ComposedBehavior) (:generics B)
            :where $ B DomBehavior
        'attach-behaviors $ %{} 'CodeEntry
          :doc "|Apply a list of (Dyn DomBehavior) values in order onto DomProps without clobbering existing refs or event handlers."
          :code $ quote $ defn attach-behaviors (props behaviors)
            .attach (compose-behaviors behaviors) props
          :schema $ quote $ Fn DomProps (List ComposedBehavior) (-> DomProps) (:features :io :state)
        'attach-click-outside-ref! $ %{} 'CodeEntry
          :code $ quote $ defn attach-click-outside-ref! (self maybe-el)
            if (js-nullish? maybe-el)
              .set-ref! (:el-ref self) None
              .set-ref! (:el-ref self) (Some maybe-el)
            , &unit
          :schema $ quote $ Fn ClickOutsideHook (JsNullish dom/DomElement) (-> Unit) (:features :js-ffi :state)
        'attach-media-query! $ %{} 'CodeEntry
          :code $ quote $ defn attach-media-query! (cursor query) (detach-media-query! cursor)
            match (dom/match-media-list query)
              (:some mql)
                do
                  match (get @*media-query-hooks cursor)
                    (:some current-hook)
                      do (sync-media-query! current-hook mql.:matches? @*dispatch-fn) &unit
                    (:none) &unit
                  let
                      handler $ fn (_event)
                        fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                        match (get @*media-query-hooks cursor)
                          (:some current-hook)
                            do (sync-media-query! current-hook mql.:matches? @*dispatch-fn) &unit
                          (:none) &unit
                        , &unit
                    .add-event-listener! mql |change handler
                    swap! *media-query-subs $ fn (m)
                      assoc m cursor $ MediaQuerySubscription :mql mql :handler handler
                    , &unit
              (:none) &unit
          :schema $ quote $ Fn (List schema/CoordKey) String (-> Unit) (:features :io :js-ffi :state)
        'attach-scroll-element-ref! $ %{} 'CodeEntry
          :code $ quote $ defn attach-scroll-element-ref! (self maybe-el)
            if (js-nullish? maybe-el)
              .set-ref! (:el-ref self) None
              do
                .set-ref! (:el-ref self) (Some maybe-el)
                .set-ref! (:top-ref self) (read-dom-scroll-top maybe-el)
            , &unit
          :schema $ quote $ Fn ElementScrollHook (JsNullish dom/DomElement) (-> Unit) (:features :js-ffi :state)
        'bind-states-op $ %{} 'CodeEntry
          :doc "|Attach a scoped state-op constructor onto a States tree. Automatically inherited across every descendant (>> states k) branch unless overridden."
          :code $ quote $ defn bind-states-op (states builder)
            bind-states-op-id states $ register-scoped-states-op! builder
          :schema $ quote $ Fn StateInput
            Fn (List schema/CoordKey) S (-> *dispatch-op) (:features :state)
            -> schema/States
            :generics StateInput S
            :features :state
          :tests $ []
            %{} 'TestEntry
              :name |priority-order-scoped-over-registered-over-fallback
              :code $ quote $ do (clear-states-op!)
                let
                    fallback $ build-states-op ({}) ([] :a) |plain
                  match fallback
                    (:states c v)
                      do
                        assert= ([] :a) c
                        assert= (schema/state-value |plain) v
                    _ $ raise "|expected fallback :states op"
                register-states-op! $ fn (cursor _s)
                  respo.app.schema/Op :add $ schema/format-coord cursor
                let
                    registered-op $ build-states-op
                      >> ({}) :reg
                      [] :reg
                      , |v
                    scoped-root $ bind-states-op ({})
                      fn (cursor _s)
                        respo.app.schema/Op :toggle $ schema/format-coord cursor
                    deep-branch $ >> (>> scoped-root :lvl1) :lvl2
                    scoped-op $ build-states-op deep-branch (state-cursor deep-branch) |v
                  assert= (respo.app.schema/Op :add |reg) registered-op
                  assert= (respo.app.schema/Op :toggle "|lvl1 > lvl2") scoped-op
                clear-states-op!
              :tags $ #{} :unit
            %{} 'TestEntry (:name |deduplicates-repeated-top-level-builder)
              :code $ quote $ let
                  _first $ bind-states-op ({}) test-top-level-states-op
                  count-after-first $ count @*scoped-states-ops
                loop
                    i 0
                  if (< i 10)
                    do
                      bind-states-op ({}) test-top-level-states-op
                      recur $ + i 1
                    , &unit
                assert= count-after-first $ count @*scoped-states-ops
              :tags $ #{} :unit
        'bind-states-op-id $ %{} 'CodeEntry
          :code $ quote $ defn bind-states-op-id (states op-id)
            &map:assoc (coerce-states-input states) :respo/state-op $ schema/state-value op-id
          :schema $ quote $ Fn StateInput Number (-> schema/States) (:generics StateInput)
        'bind-states-value-op $ %{} 'CodeEntry
          :doc "|Attach a scoped state-op constructor with a concrete respo.schema/StateValue parameter onto a States tree, so inline (fn (cursor next-state) ...) builders require zero fn-type annotations."
          :code $ quote $ defn bind-states-value-op (states builder)
            bind-states-op-id states $ register-scoped-states-op! builder
          :schema $ quote $ Fn StateInput
            Fn (List schema/CoordKey) schema/StateValue (-> *dispatch-op) (:features :state)
            -> schema/States
            :generics StateInput
            :features :state
          :tests $ [] $ %{} 'TestEntry (:name |unannotated-inline-builder-works)
            :code $ quote $ let
                root $ bind-states-value-op ({})
                  fn (cursor next-state) (respo.app.schema/Op :states cursor next-state)
                branch $ >> root :panel
                op $ build-states-op branch (state-cursor branch) |ready
              assert=
                respo.app.schema/Op :states ([] :panel) |ready
                , op
            :tags $ #{} :unit
        'build-default-or-fallback-states-op $ %{} 'CodeEntry
          :code $ quote $ defn build-default-or-fallback-states-op (cursor raw-next)
            match @*default-states-op
              (:some builder)
                  :build builder
                  , cursor raw-next
              (:none) (fallback-states-op cursor raw-next)
          :schema $ quote $ Fn (List schema/CoordKey) schema/StateValue (-> *dispatch-op) (:features :state)
        'build-states-op $ %{} 'CodeEntry
          :doc "|Build a *dispatch-op state-update action in priority order: (1) scoped :respo/state-op on states, (2) app-registered *default-states-op, (3) DefaultStatesOp :states fallback."
          :code $ quote $ defn build-states-op (states cursor next-state)
            let
                states-map $ coerce-states-input states
                raw-next $ encode-hook-state next-state
              match (&map:get states-map :respo/state-op)
                (:some raw-token)
                  match raw-token
                    (Number op-id)
                      match (get @*scoped-states-ops op-id)
                        (:some builder)
                            :build builder
                            , cursor raw-next
                        (:none) (build-default-or-fallback-states-op cursor raw-next)
                    _ $ build-default-or-fallback-states-op cursor raw-next
                (:none) (build-default-or-fallback-states-op cursor raw-next)
          :schema $ quote $ Fn StateInput (List schema/CoordKey) NextState (-> *dispatch-op) (:generics StateInput NextState) (:features :state)
        'cancel-timer-ref! $ %{} 'CodeEntry
          :code $ quote $ defn cancel-timer-ref! (timer-ref)
            match (.get-ref timer-ref)
              (:some timer-id)
                do
                  when
                    = (&get-calcit-backend) :js
                    browser/clear-timeout! timer-id
                  .set-ref! timer-ref None
                  , &unit
              (:none) &unit
          :schema $ quote $ Fn
            EphemeralRef $ Option Number
            -> Unit
            :features :js-ffi :state
        'chain-dom-on $ %{} 'CodeEntry
          :doc "|Compose an EventHandler after any existing listener for event-tag on DomProps (handling both named :on-* fields and the :on map without overwriting)."
          :code $ quote $ defn chain-dom-on (props event-tag next-handler)
            let
                tag $ normalize-event-tag event-tag
                map-opt $ lookup-on-map-handler props tag
                cleaned $ drop-on-map-key props tag
              cond
                  = tag :click
                  assoc cleaned :on-click $ Some $ merge-prev-handlers map-opt (:on-click props) next-handler
                (= tag :input)
                  assoc cleaned :on-input $ Some $ merge-prev-handlers map-opt (:on-input props) next-handler
                (= tag :focus)
                  assoc cleaned :on-focus $ Some $ merge-prev-handlers map-opt (:on-focus props) next-handler
                (= tag :blur)
                  assoc cleaned :on-blur $ Some $ merge-prev-handlers map-opt (:on-blur props) next-handler
                (= tag :keydown)
                  assoc cleaned :on-keydown $ Some $ merge-prev-handlers map-opt (:on-keydown props) next-handler
                (= tag :keyup)
                  assoc cleaned :on-keyup $ Some $ merge-prev-handlers map-opt (:on-keyup props) next-handler
                (= tag :change)
                  assoc cleaned :on-change $ Some $ merge-prev-handlers map-opt (:on-change props) next-handler
                (= tag :mousedown)
                  assoc cleaned :on-mousedown $ Some $ merge-prev-handlers map-opt (:on-mousedown props) next-handler
                (= tag :paste)
                  assoc cleaned :on-paste $ Some $ merge-prev-handlers map-opt (:on-paste props) next-handler
                (= tag :mouseup)
                  assoc cleaned :on-mouseup $ Some $ merge-prev-handlers map-opt (:on-mouseup props) next-handler
                (= tag :scroll)
                  assoc cleaned :on-scroll $ Some $ merge-prev-handlers map-opt (:on-scroll props) next-handler
                true $ let
                    combined $ match map-opt
                      (:some prev-h) (compose-event-handlers prev-h next-handler)
                      (:none) next-handler
                    base-map $ match (:on cleaned)
                      (:some m) m
                      (:none)
                        assert-type ({})
                          Map Tag $ JsNullish schema/EventHandler
                  assoc cleaned :on $ Some $ assoc base-map tag
                    assert-type combined $ JsNullish schema/EventHandler
          :schema $ quote $ Fn DomProps Tag schema/EventHandler (-> DomProps) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry
            :name |composes-refs-and-named-or-custom-events-without-clobbering
            :code $ quote $ let
                *log $ ref $ assert-type ([]) (List String)
                push! $ fn (label)
                  fn-type $ Fn String (-> Unit) (:features :state)
                  swap! *log $ fn (xs) (append xs label)
                  , &unit
                r1 $ fn (_el)
                  fn-type $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
                  push! |ref-1
                r2 $ fn (_el)
                  fn-type $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
                  push! |ref-2
                h1 $ fn (_e _d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  push! |scroll-1
                h2 $ fn (_e _d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  push! |scroll-2
                h3 $ fn (_e _d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  push! |scroll-3
                w1 $ fn (_e _d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  push! |wheel-1
                w2 $ fn (_e _d!)
                  fn-type $ Fn schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  push! |wheel-2
                base $ DomProps :ref (Some r1) :on $ Some
                  {}
                    :scroll $ assert-type h1 $ JsNullish schema/EventHandler
                    :wheel $ assert-type w1 $ JsNullish schema/EventHandler
                chained $ -> base (.chain-ref r2) (.chain-on :scroll h2) (.chain-on :on-scroll h3) (.chain-on :wheel w2)
                noop-d! $ fn (_op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                  , &unit
                fake-el $ fn ()
                  fn-type $ Fn
                    -> $ JsNullish dom/DomElement
                    :features :js-ffi
                  , nil
                fake-ev $ fn ()
                  fn-type $ Fn (-> schema/RespoEvent) (:features :js-ffi)
                  schema/RespoEvent :type :scroll :value nil :checked nil :original-event (unsafe-coerce nil respo.dom/DomEvent) :event (unsafe-coerce nil respo.dom/DomEvent) :key nil :code nil :key-code nil :keycode nil :ctrl? nil :meta? nil :alt? nil :shift? nil :msg nil
                ref-cb $ .unwrap $ :ref chained
                scroll-cb $ .unwrap $ :on-scroll chained
                wheel-cb $ .unwrap $ lookup-on-map-handler chained :wheel
              ref-cb $ fake-el
              scroll-cb (fake-ev) noop-d!
              wheel-cb (fake-ev) noop-d!
              assert= ([] |ref-1 |ref-2 |scroll-1 |scroll-2 |scroll-3 |wheel-1 |wheel-2) @*log
            :tags $ #{} :unit
        'chain-dom-ref $ %{} 'CodeEntry
          :doc "|Compose a DOM ref callback after any existing :ref on DomProps."
          :code $ quote $ defn chain-dom-ref (props next-ref)
            let
                combined $ match (:ref props)
                  (:some prev-ref) (compose-dom-refs prev-ref next-ref)
                  (:none) next-ref
              assoc props :ref $ Some combined
          :schema $ quote $ Fn DomProps
            Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
            -> DomProps
        'clear-all-ephemeral-refs! $ %{} 'CodeEntry (:doc "|Reset all cursor-scoped ephemeral refs.")
          :code $ quote $ defn clear-all-ephemeral-refs! ()
            reset! *ephemeral-store $ {}
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'clear-ephemeral-refs-under! $ %{} 'CodeEntry
          :doc "|Remove all ephemeral ref entries at or beneath `cursor-prefix` (e.g. during component unmount cleanup)."
          :code $ quote $ defn clear-ephemeral-refs-under! (cursor-prefix)
            swap! *ephemeral-store $ fn (store)
              &map:fold-kv store
                assert-type ({})
                  Map (List schema/CoordKey) schema/StateValue
                fn (acc k v)
                  if (cursor-prefix? cursor-prefix k) acc $ assoc acc k v
            , &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> Unit) (:features :state)
        'clear-states-op! $ %{} 'CodeEntry
          :doc "|Reset the app-level state-op builder registered with register-states-op! back to None."
          :code $ quote $ defn clear-states-op! () (reset! *default-states-op None) &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'coerce-states-input $ %{} 'CodeEntry
          :code $ quote $ defn coerce-states-input (states)
            let
                _checked-cursor $ state-cursor states
              if
                js-nullish? $ unsafe-coerce states $ JsNullish respo.schema/States
                assert-type ({}) schema/States
                unsafe-coerce states respo.schema/States
          :schema $ quote $ Fn StateInput (-> schema/States) (:generics StateInput) (:features :erased-cache :js-ffi) (:open :decode)
        'compose-behaviors $ %{} 'CodeEntry
          :doc "|Combine a list of (Dyn DomBehavior) values into a single ComposedBehavior that can be attached via (.attach-behavior props ...)."
          :code $ quote $ defn compose-behaviors (behaviors)
            ComposedBehavior :attach-fn $ fn (props)
              fn-type $ Fn DomProps (-> DomProps) (:features :io :state)
              foldl behaviors props $ fn (acc b) (.attach b acc)
          :schema $ quote $ Fn (List ComposedBehavior) (-> ComposedBehavior)
          :tests $ [] $ %{} 'TestEntry (:name |combines-heterogeneous-behaviors)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                st $ .states sandbox
                scroll $ use-scroll (>> st :scroll) (scroll-options)
                outside $ use-click-outside (>> st :outside) true $ fn ()
                  fn-type $ Fn (-> Unit) (:features :io :state)
                  , &unit
                combined $ compose-behaviors $ [] (as-behavior scroll) (as-behavior outside)
                props $ ->
                  DomProps :class-name $ Some |panel
                  .attach-behavior combined
              assert= (Some |panel) (:class-name props)
              assert= true $ .some? $ :ref props
              assert= true $ .some? $ :on-scroll props
        'compose-dom-refs $ %{} 'CodeEntry
          :code $ quote $ defn compose-dom-refs (first-ref second-ref)
            fn (el)
              fn-type $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
              first-ref el
              second-ref el
              , &unit
          :schema $ quote $ Fn
            Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
            Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
            -> $ Fn (JsNullish dom/DomElement) (-> Unit) (:features :io :state)
        'compose-event-handlers $ %{} 'CodeEntry
          :code $ quote $ defn compose-event-handlers (first-handler second-handler)
            fn (e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              first-handler e d!
              second-handler e d!
              , &unit
          :schema $ quote $ Fn schema/EventHandler schema/EventHandler (-> schema/EventHandler)
        'cursor-prefix? $ %{} 'CodeEntry
          :doc "|Return true when `prefix` is a leading coordinate prefix of `full-cursor`."
          :code $ quote $ defn cursor-prefix? (prefix full-cursor)
            if (empty? prefix) true $ if (empty? full-cursor) false $ if
              = (&list:nth prefix 0) (&list:nth full-cursor 0)
              recur (&list:rest prefix) (&list:rest full-cursor)
              , false
          :schema $ quote $ Fn (List schema/CoordKey) (List schema/CoordKey) (-> Bool)
        'debounced-value-cancel! $ %{} 'CodeEntry
          :code $ quote $ defn debounced-value-cancel! (self)
            cancel-timer-ref! $ :timer-ref self
          :schema $ quote $ Fn (DebouncedValueHook V) (-> Unit) (:generics V) (:features :js-ffi :state)
        'debounced-value-flush! $ %{} 'CodeEntry
          :code $ quote $ defn debounced-value-flush! (self d!)
            cancel-timer-ref! $ :timer-ref self
            when
              not= (:value self)
                .get $ :slot self
              .set! (:slot self) (:value self) d!
            , &unit
          :schema $ quote $ Fn (DebouncedValueHook V)
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics V
            :where $ V Eq
            :features :io :js-ffi :state
        'debounced-value-get $ %{} 'CodeEntry
          :code $ quote $ defn debounced-value-get (self)
            .get $ :slot self
          :schema $ quote $ Fn (DebouncedValueHook V) (-> V) (:generics V)
        'debounced-value-pending? $ %{} 'CodeEntry
          :code $ quote $ defn debounced-value-pending? (self)
            not= (:value self)
              .get $ :slot self
          :schema $ quote $ Fn (DebouncedValueHook V) (-> Bool) (:generics V)
            :where $ V Eq
        'debounced-value-ui $ %{} 'CodeEntry
          :code $ quote $ defn debounced-value-ui (self)
            let
                cursor $ :cursor self
                slot $ :slot self
                value $ :value self
                timer-ref $ :timer-ref self
                pending? $ not= value $ .get slot
                runner $ DebounceRunner :pending? pending? :timer-ref timer-ref :commit! $ fn ()
                  fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
                  .set! slot value @*dispatch-fn
              swap! *debounce-runners $ fn (m) (assoc m cursor runner)
              schema/Component :name :debounce-sentinel :effects
                [] $ effect-debounce cursor (schema/state-value value) (:delay-ms self)
                , :listeners ([]) :tree $ Some $ schema/RenderNode :element
                  span $ DomProps :data-name (Some |debounce-sentinel) :aria-hidden (Some true) :style $ Some
                    {} $ :display :none
          :schema $ quote $ Fn (DebouncedValueHook V) (-> schema/Component) (:generics V)
            :where $ V Eq
            :features :io :js-ffi :state
        'default-clipboard-timeout-ms $ %{} 'CodeEntry
          :code $ quote $ def default-clipboard-timeout-ms 1500
          :schema $ quote Number
        'detach-media-query! $ %{} 'CodeEntry
          :code $ quote $ defn detach-media-query! (cursor)
            match (get @*media-query-subs cursor)
              (:some sub)
                do
                  when
                    = (&get-calcit-backend) :js
                    .remove-event-listener! (:mql sub) |change $ :handler sub
                  swap! *media-query-subs $ fn (m) (dissoc m cursor)
                  , &unit
              (:none) &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> Unit) (:features :js-ffi :state)
        'dispatch-click-outside! $ %{} 'CodeEntry
          :doc "|Invoke ClickOutsideHook callback when active and pointer target is outside the container; returns true if triggered."
          :code $ quote $ defn dispatch-click-outside! (hook inside?)
            if
              and (:active? hook) (not inside?)
              do
                  :on-outside hook
                , true
              , false
          :schema $ quote $ Fn ClickOutsideHook Bool (-> Bool) (:features :io :state)
        'dispatch-state! $ %{} 'CodeEntry
          :doc "|Resolve the polymorphic state-update Op via build-states-op and send it through d!."
          :code $ quote $ defn dispatch-state! (states cursor next-state d!)
            d! $ build-states-op states cursor next-state
            , &unit
          :schema $ quote $ Fn StateInput (List schema/CoordKey) NextState
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics StateInput NextState
            :features :io :state
        'drop-on-map-key $ %{} 'CodeEntry
          :code $ quote $ defn drop-on-map-key (props tag)
            match (:on props)
              (:some on-map)
                if (contains? on-map tag)
                  let
                      next-map $ dissoc on-map tag
                    assoc props :on $ if (empty? next-map) None $ Some next-map
                  , props
              (:none) props
          :schema $ quote $ Fn DomProps Tag (-> DomProps)
        'effect-click-outside $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-click-outside (cursor) (action _el _at?)
            cond
                = action :mount
                when
                  and
                    = (&get-calcit-backend) :js
                    browser/document-available?
                  match (get @*click-outside-listeners cursor)
                    (:some prev-handler) (browser/document-remove-event-listener! |pointerdown prev-handler)
                    (:none) &unit
                  let
                      handler $ fn (event)
                        fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                        match (get @*click-outside-hooks cursor)
                          (:some current-hook)
                            when (:active? current-hook)
                              match
                                .get-ref $ :el-ref current-hook
                                (:some container-el)
                                  let
                                      target event.:target
                                      inside? $ if (js-nullish? target) false $ dom/element-contains-object? container-el target
                                    dispatch-click-outside! current-hook inside?
                                    , &unit
                                (:none) &unit
                          (:none) &unit
                        , &unit
                    swap! *click-outside-listeners $ fn (m) (assoc m cursor handler)
                    browser/document-add-event-listener! |pointerdown handler
                    , &unit
              (= action :unmount)
                do
                  when
                    and
                      = (&get-calcit-backend) :js
                      browser/document-available?
                    match (get @*click-outside-listeners cursor)
                      (:some handler) (browser/document-remove-event-listener! |pointerdown handler)
                      (:none) &unit
                  swap! *click-outside-listeners $ fn (m) (dissoc m cursor)
                  match (get @*click-outside-hooks cursor)
                    (:some current-hook)
                      .clear-ref! $ :el-ref current-hook
                    (:none) &unit
                  swap! *click-outside-hooks $ fn (m) (dissoc m cursor)
                  , &unit
              true &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> schema/Effect) (:features :js-ffi :state)
        'effect-clipboard-cleanup $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-clipboard-cleanup (cursor) (action _el _at?)
            if (= action :unmount)
              do
                match (get @*clipboard-timer-refs cursor)
                  (:some timer-ref)
                    do (cancel-timer-ref! timer-ref) (.clear-ref! timer-ref) &unit
                  (:none) &unit
                swap! *clipboard-timer-refs $ fn (m) (dissoc m cursor)
                , &unit
              , &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> schema/Effect) (:features :js-ffi :state)
        'effect-debounce $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-debounce (cursor encoded-val delay-ms) (action _el _at?)
            cond
                or (= action :mount) (= action :update)
                match (get @*debounce-runners cursor)
                  (:some runner)
                    do
                      cancel-timer-ref! $ :timer-ref runner
                      when
                        and (:pending? runner)
                          = (&get-calcit-backend) :js
                        let
                            timer-id $ browser/set-timeout!
                              fn ()
                                fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
                                .set-ref! (:timer-ref runner) None
                                let
                                    commit! $ :commit! runner
                                  commit!
                              , delay-ms
                          .set-ref! (:timer-ref runner) (Some timer-id)
                          , &unit
                      , &unit
                  (:none) &unit
              (= action :unmount)
                do
                  match (get @*debounce-runners cursor)
                    (:some runner)
                      do
                        cancel-timer-ref! $ :timer-ref runner
                        .clear-ref! $ :timer-ref runner
                        , &unit
                    (:none) &unit
                  swap! *debounce-runners $ fn (m) (dissoc m cursor)
                  , &unit
              true &unit
          :schema $ quote $ Fn (List schema/CoordKey) schema/StateValue Number (-> schema/Effect) (:features :io :js-ffi :state)
        'effect-escape-key $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-escape-key (cursor) (action _el _at?)
            cond
                = action :mount
                when
                  = (&get-calcit-backend) :js
                  match (get @*escape-key-listeners cursor)
                    (:some prev-handler) (browser/remove-event-listener! |keydown prev-handler)
                    (:none) &unit
                  let
                      handler $ fn (event)
                        fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                        match (get @*escape-key-hooks cursor)
                          (:some current-hook)
                            let
                                kb $ browser/keyboard-event-host event
                                key-str $ browser/keyboard-event-key kb
                              handle-escape-key! current-hook key-str
                              , &unit
                          (:none) &unit
                        , &unit
                    swap! *escape-key-listeners $ fn (m) (assoc m cursor handler)
                    browser/add-event-listener! |keydown handler
                    , &unit
              (= action :unmount)
                do
                  when
                    = (&get-calcit-backend) :js
                    match (get @*escape-key-listeners cursor)
                      (:some handler) (browser/remove-event-listener! |keydown handler)
                      (:none) &unit
                  swap! *escape-key-listeners $ fn (m) (dissoc m cursor)
                  swap! *escape-key-hooks $ fn (m) (dissoc m cursor)
                  , &unit
              true &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> schema/Effect) (:features :js-ffi :state)
        'effect-keydown $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-keydown (cursor) (action _el _at?)
            cond
                = action :mount
                when
                  = (&get-calcit-backend) :js
                  match (get @*keydown-listeners cursor)
                    (:some prev-handler) (browser/remove-event-listener! |keydown prev-handler)
                    (:none) &unit
                  let
                      handler $ fn (event)
                        fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                        match (get @*keydown-hooks cursor)
                          (:some current-hook)
                            let
                                kb $ browser/keyboard-event-host event
                                key-str $ browser/keyboard-event-key kb
                                in-input? $ dom/editable-dom-target? event.:target
                                matched? $ handle-keydown-shortcut! current-hook key-str kb.:meta-key? kb.:ctrl-key? kb.:shift-key? kb.:alt-key? in-input?
                              when matched? $ .prevent-default! event
                              , &unit
                          (:none) &unit
                        , &unit
                    swap! *keydown-listeners $ fn (m) (assoc m cursor handler)
                    browser/add-event-listener! |keydown handler
                    , &unit
              (= action :unmount)
                do
                  when
                    = (&get-calcit-backend) :js
                    match (get @*keydown-listeners cursor)
                      (:some handler) (browser/remove-event-listener! |keydown handler)
                      (:none) &unit
                  swap! *keydown-listeners $ fn (m) (dissoc m cursor)
                  swap! *keydown-hooks $ fn (m) (dissoc m cursor)
                  , &unit
              true &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> schema/Effect) (:features :js-ffi :state)
        'effect-media-query $ %{} 'CodeEntry
          :code $ quote $ defeffect effect-media-query (cursor query) (action _el _at?)
            cond
                or (= action :mount) (= action :update)
                attach-media-query! cursor query
              (= action :unmount)
                do (detach-media-query! cursor)
                  swap! *media-query-hooks $ fn (m) (dissoc m cursor)
                  , &unit
              true &unit
          :schema $ quote $ Fn (List schema/CoordKey) String (-> schema/Effect) (:features :io :js-ffi :state)
        'effect-window-scroll $ %{} 'CodeEntry
          :doc "|Lifecycle effect attaching a passive window scroll listener on :mount and removing it on :unmount."
          :code $ quote $ defeffect effect-window-scroll (cursor) (action _el _at?)
            let
                passive-opts $ browser/EventListenerOptions :capture None :once None :passive $ Some true
              cond
                  = action :mount
                  do
                    match (get @*window-scroll-listeners cursor)
                      (:some prev-handler) (browser/remove-event-listener-with-options! |scroll prev-handler passive-opts)
                      (:none) &unit
                    match (get @*window-scroll-hooks cursor)
                      (:some current-hook)
                        .set-ref! (:mounted?-ref current-hook) true
                      (:none) &unit
                    let
                        handler $ fn (_event)
                          fn-type $ Fn browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                          match (get @*window-scroll-hooks cursor)
                            (:some current-hook)
                              sync-window-scroll-metrics! current-hook (dom/window-scroll-y) (dom/document-scroll-height) (dom/window-inner-height) @*dispatch-fn
                            (:none) &unit
                          , &unit
                      swap! *window-scroll-listeners $ fn (m) (assoc m cursor handler)
                      browser/add-event-listener-with-options! |scroll handler passive-opts
                      , &unit
                (= action :unmount)
                  do
                    match (get @*window-scroll-listeners cursor)
                      (:some handler) (browser/remove-event-listener-with-options! |scroll handler passive-opts)
                      (:none) &unit
                    swap! *window-scroll-listeners $ fn (m) (dissoc m cursor)
                    match (get @*window-scroll-hooks cursor)
                      (:some current-hook)
                        .set-ref! (:mounted?-ref current-hook) false
                      (:none) &unit
                    swap! *window-scroll-hooks $ fn (m) (dissoc m cursor)
                    , &unit
                true &unit
          :schema $ quote $ Fn (List schema/CoordKey) (-> schema/Effect) (:features :js-ffi :state)
        'encode-hook-state $ %{} 'CodeEntry
          :doc "|Encode a hook state payload into a runtime-valid respo.schema/StateValue. Converts non-Respo user defstructs into plain Maps via respo.core/&state-plain while leaving scalars, Option, List, Set, Map, and built-in respo.schema/* structs intact."
          :code $ quote $ defn encode-hook-state (value)
            match (try-struct->map value)
              (:some _)
                struct-match value
                  schema/OpaqueValue v $ schema/state-value v
                  schema/Element v $ schema/state-value v
                  schema/Component v $ schema/state-value v
                  schema/Effect v $ schema/state-value v
                  schema/RespoListener v $ schema/state-value v
                  schema/EventConfig v $ schema/state-value v
                  _ v $ &state-plain v
              (:none) (schema/state-value value)
          :schema $ quote $ Fn NextState (-> schema/StateValue) (:generics NextState) (:features :erased-cache :js-ffi) (:open :decode)
          :tests $ [] $ %{} 'TestEntry
            :name |nominal-defstruct-roundtrip-and-builtin-preservation
            :code $ quote $ let
                *store $ ref $ TestNominalStore :states ({})
                d! $ fn (_op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :io :state)
                  , &unit
                make-op $ fn (c v)
                  fn-type $ Fn (List schema/CoordKey) schema/StateValue (-> *dispatch-op) (:features :state)
                  let
                      nominal-op $ TestNominalOp :states c v
                    match nominal-op $
                      :states nc nv
                      swap! *store $ fn (st)
                        TestNominalStore :states $ cursor/update-state-map (:states st) nc nv
                    respo.app.schema/Op :states c v
                initial $ HookTestRecord :title |draft :count 0
                updated $ HookTestRecord :title |saved :count 7
                root0 $ bind-states-value-op (:states @*store) make-op
                slot0 $ use-state (>> root0 :editor) HookTestRecord initial
              assert= initial $ .get slot0
              .set! slot0 updated d!
              let
                  root1 $ bind-states-value-op (:states @*store) make-op
                  slot1 $ use-state (>> root1 :editor) HookTestRecord initial
                assert= updated $ .get slot1
              ; Verify scalars, Option, List, Set, Map, and built-in respo.schema/Element stay intact
              assert= (schema/state-value 42) (encode-hook-state 42)
              assert= (schema/state-value |ok) (encode-hook-state |ok)
              assert=
                schema/state-value $ Some |x
                encode-hook-state $ Some |x
              assert=
                schema/state-value $ [] 1 2
                encode-hook-state $ [] 1 2
              assert=
                schema/state-value $ #{} :a
                encode-hook-state $ #{} :a
              assert=
                schema/state-value $ {} $ :k 1
                encode-hook-state $ {} $ :k 1
              let
                  el $ span $ DomProps :class-name (Some |keep)
                assert= (schema/state-value el) (encode-hook-state el)
            :tags $ #{} :unit
        'ephemeral-ref-clear! $ %{} 'CodeEntry
          :code $ quote $ defn ephemeral-ref-clear! (self)
            swap! *ephemeral-store $ fn (store)
              dissoc store $ :cursor self
            , &unit
          :schema $ quote $ Fn (EphemeralRef V) (-> Unit) (:generics V) (:features :state)
        'ephemeral-ref-get $ %{} 'CodeEntry
          :code $ quote $ defn ephemeral-ref-get (self)
            read-ephemeral-value (:cursor self) (:initial self)
          :schema $ quote $ Fn (EphemeralRef V) (-> V) (:generics V) (:features :state)
        'ephemeral-ref-set! $ %{} 'CodeEntry
          :code $ quote $ defn ephemeral-ref-set! (self next-val)
            swap! *ephemeral-store $ fn (store)
              assoc store (:cursor self) (schema/state-value next-val)
            , &unit
          :schema $ quote $ Fn (EphemeralRef V) V (-> Unit) (:generics V) (:features :state)
        'ephemeral-ref-update! $ %{} 'CodeEntry
          :code $ quote $ defn ephemeral-ref-update! (self updater)
            let
                next-val $ updater $ read-ephemeral-value (:cursor self) (:initial self)
              swap! *ephemeral-store $ fn (store)
                assoc store (:cursor self) (schema/state-value next-val)
              , &unit
          :schema $ quote $ Fn (EphemeralRef V)
            Fn V (-> V) (:features :pass)
            -> Unit
            :generics V
            :features :state
        'fallback-states-op $ %{} 'CodeEntry
          :code $ quote $ defn fallback-states-op (cursor raw-next)
            unsafe-coerce (DefaultStatesOp :states cursor raw-next) *dispatch-op
          :schema $ quote $ Fn (List schema/CoordKey) schema/StateValue (-> *dispatch-op) (:features :erased-cache) (:open :decode)
        'handle-escape-key! $ %{} 'CodeEntry
          :doc "|Invoke EscapeKeyHook callback when active and key-str is \"Escape\"; returns true if triggered."
          :code $ quote $ defn handle-escape-key! (hook key-str)
            if
              and (:active? hook) (= key-str |Escape)
              do
                  :on-escape hook
                , true
              , false
          :schema $ quote $ Fn EscapeKeyHook String (-> Bool) (:features :io :state)
        'handle-keydown-shortcut! $ %{} 'CodeEntry
          :doc "|Invoke KeydownHook callback when active and the shortcut matches; returns true if triggered."
          :code $ quote $ defn handle-keydown-shortcut! (hook key meta? ctrl? shift? alt? in-input?)
            if
              and (:active? hook)
                shortcut-matches? (:shortcut hook) key meta? ctrl? shift? alt? in-input?
              do
                  :on-trigger hook
                , true
              , false
          :schema $ quote $ Fn KeydownHook String Bool Bool Bool Bool Bool (-> Bool) (:features :io :state)
        'join-classes $ %{} 'CodeEntry
          :doc "|Join non-empty CSS class strings with spaces, trimming whitespace and skipping blank entries."
          :code $ quote $ defn join-classes (classes)
            let
                cleaned $ foldl classes
                  assert-type ([]) (List String)
                  fn (acc item)
                    let
                        trimmed $ .trim item
                      if (= trimmed |) acc $ append acc trimmed
              join-string cleaned "| "
          :schema $ quote $ Fn (List String) (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |basic-joining)
            :code $ quote $ do
              assert= | $ join-classes $ []
              assert= "|btn btn-primary lg" $ join-classes $ [] |btn | "|  btn-primary  " "|   " |lg
              assert= |solo $ join-classes $ [] | |solo |
        'key-matches? $ %{} 'CodeEntry
          :code $ quote $ defn key-matches? (expected actual)
            if (= expected actual) true $ if
              and
                = 1 $ count expected
                = 1 $ count actual
              let
                  c1 $ .get-char-code expected
                  c2 $ .get-char-code actual
                  n1 $ if
                    and (>= c1 65) (<= c1 90)
                    + c1 32
                    , c1
                  n2 $ if
                    and (>= c2 65) (<= c2 90)
                    + c2 32
                    , c2
                = n1 n2
              , false
          :schema $ quote $ Fn String String (-> Bool)
        'key-shortcut $ %{} 'CodeEntry
          :doc "|Construct a KeyShortcut for key with all modifiers false and :ignore-inputs? true."
          :code $ quote $ defn key-shortcut (key)
            KeyShortcut :key key :meta? false :ctrl? false :shift? false :alt? false :ignore-inputs? true
          :schema $ quote $ Fn String (-> KeyShortcut)
        'lookup-on-map-handler $ %{} 'CodeEntry
          :code $ quote $ defn lookup-on-map-handler (props tag)
            match (:on props)
              (:some on-map)
                match (get on-map tag)
                  (:some raw-h)
                    if (js-nullish? raw-h) None $ Some raw-h
                  (:none) None
              (:none) None
          :schema $ quote $ Fn DomProps Tag
            -> $ Option schema/EventHandler
            :features :js-ffi
        'make-debounced-value-hook $ %{} 'CodeEntry
          :code $ quote $ defn make-debounced-value-hook (states slot value delay-ms)
            let
                cursor $ state-cursor states
                timer-ref $ use-ref (>> states :debounce-timer)
                  assert-type None $ Option Number
              DebouncedValueHook :cursor cursor :value value :delay-ms delay-ms :slot slot :timer-ref timer-ref
          :schema $ quote $ Fn StateInput (StateSlot V) V Number
            -> $ DebouncedValueHook V
            :generics StateInput V
        'make-hook-sandbox $ %{} 'CodeEntry
          :doc "|Create a pure Native headless HookSandbox for testing hooks (`use-state`, `use-toggle`, `use-disclosure`, `use-scroll`, custom hooks) in <1ms without a browser DOM."
          :code $ quote $ defn make-hook-sandbox ()
            HookSandbox :states-ref
              ref $ assert-type ({}) schema/States
              , :count-ref (ref 0) :op-id $ register-scoped-states-op! sandbox-state-op
          :schema $ quote $ Fn (-> HookSandbox) (:features :state)
          :tests $ [] $ %{} 'TestEntry (:name |custom-respo-plugin-and-multi-branch-isolation)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                render-plugin $ fn (p)
                  fn-type $ Fn P (-> schema/Component) (:generics P)
                    :where $ P RespoPlugin
                    :features :io :state
                  .ui p
                make-confirm $ fn (st title)
                  fn-type $ Fn schema/States String $ -> DemoConfirmPlugin
                  DemoConfirmPlugin :open-slot (use-state st Bool false) :title title
              let
                  c-a $ make-confirm
                    >> (.states sandbox) :confirm-a
                    , |Delete
                  c-b $ make-confirm
                    >> (.states sandbox) :confirm-b
                    , |Archive
                assert= :demo-confirm $ :name $ render-plugin c-a
                assert= false $ .open? c-a
                assert= false $ .open? c-b
                .open! c-a d!
              let
                  c-a2 $ make-confirm
                    >> (.states sandbox) :confirm-a
                    , |Delete
                  c-b2 $ make-confirm
                    >> (.states sandbox) :confirm-b
                    , |Archive
                assert= true $ .open? c-a2
                assert= false $ .open? c-b2
                assert= 1 $ .dispatch-count sandbox
            :tags $ #{} :unit
        'make-hook-sandbox-with $ %{} 'CodeEntry
          :doc "|Create a pure Native headless HookSandbox seeded with an initial States map (e.g. for testing persisted JSON/EDN map restoration)."
          :code $ quote $ defn make-hook-sandbox-with (initial-states)
            HookSandbox :states-ref
              ref $ coerce-states-input initial-states
              , :count-ref (ref 0) :op-id $ register-scoped-states-op! sandbox-state-op
          :schema $ quote $ Fn StateInput (-> HookSandbox) (:generics StateInput) (:features :state)
        'make-state-slot $ %{} 'CodeEntry
          :doc "|Construct a typed StateSlot<S> from states, a decoded current value, and the initial fallback value."
          :code $ quote $ defn make-state-slot (states current-value default-state)
            let
                cursor $ state-cursor states
                slot-states $ sanitize-slot-states states cursor
              StateSlot :states slot-states :cursor cursor :value current-value :initial default-state
          :schema $ quote $ Fn StateInput S S
            -> $ StateSlot S
            :generics StateInput S
        'make-test-respo-event $ %{} 'CodeEntry
          :doc "|Internal test fixture helper building a synthetic RespoEvent without leaking nil literals into strict tests."
          :code $ quote $ defn make-test-respo-event (event-type value-opt)
            let
                raw-val $ match value-opt
                  (:some s)
                    assert-type s $ JsNullish schema/AttrValue
                  (:none)
                    dom/option->js-nullish $ assert-type None $ Option schema/AttrValue
                no-bool $ dom/option->js-nullish $ assert-type None (Option Bool)
                no-str $ dom/option->js-nullish $ assert-type None (Option String)
                no-num $ dom/option->js-nullish $ assert-type None (Option Number)
                fake-dom-evt $ unsafe-coerce ({}) respo.dom/DomEvent
              schema/RespoEvent :type event-type :value raw-val :checked no-bool :original-event fake-dom-evt :event fake-dom-evt :key no-str :code no-str :key-code no-num :keycode no-num :ctrl? no-bool :meta? no-bool :alt? no-bool :shift? no-bool :msg no-str
          :schema $ quote $ Fn Tag (Option String) (-> schema/RespoEvent) (:features :js-ffi)
          :tags $ #{} :internal
        'merge-prev-handlers $ %{} 'CodeEntry
          :code $ quote $ defn merge-prev-handlers (map-opt named-opt next-handler)
            let
                after-map $ match map-opt
                  (:some map-h)
                    match named-opt
                      (:some named-h)
                        Some $ compose-event-handlers map-h named-h
                      (:none) (Some map-h)
                  (:none) named-opt
              match after-map
                (:some prev-h) (compose-event-handlers prev-h next-handler)
                (:none) next-handler
          :schema $ quote $ Fn (Option schema/EventHandler) (Option schema/EventHandler) schema/EventHandler (-> schema/EventHandler)
        'merge-style-options $ %{} 'CodeEntry
          :doc "|Merge a list of optional Respo style maps left-to-right, skipping None entries."
          :code $ quote $ defn merge-style-options (styles)
            foldl styles
              assert-type ({}) (Map schema/StyleKey schema/CssEntryValue)
              fn (acc item)
                match item
                  (:some m) (merge acc m)
                  (:none) acc
          :schema $ quote $ Fn
            List $ Option $ Map schema/StyleKey schema/CssEntryValue
            -> $ Map schema/StyleKey schema/CssEntryValue
          :tests $ [] $ %{} 'TestEntry (:name |skips-none)
            :code $ quote $ let
                base $ assert-type
                  {} $ :color |red
                  Map schema/StyleKey schema/CssEntryValue
                extra $ assert-type
                  {} $ :padding 12
                  Map schema/StyleKey schema/CssEntryValue
                items $ assert-type
                  [] (Some base) None $ Some extra
                  List $ Option $ Map schema/StyleKey schema/CssEntryValue
                merged $ merge-style-options items
              assert= (Some |red) (get merged :color)
              assert= (Some 12) (get merged :padding)
        'merge-styles $ %{} 'CodeEntry
          :doc "|Merge a list of Respo style maps left-to-right so later entries override earlier ones."
          :code $ quote $ defn merge-styles (styles)
            foldl styles
              assert-type ({}) (Map schema/StyleKey schema/CssEntryValue)
              fn (acc item) (merge acc item)
          :schema $ quote $ Fn
            List $ Map schema/StyleKey schema/CssEntryValue
            -> $ Map schema/StyleKey schema/CssEntryValue
          :tests $ [] $ %{} 'TestEntry (:name |left-to-right-override)
            :code $ quote $ let
                base $ assert-type
                  {} (:color |red) (:padding 8)
                  Map schema/StyleKey schema/CssEntryValue
                override $ assert-type
                  {} (:color |blue) (:margin 4)
                  Map schema/StyleKey schema/CssEntryValue
                merged $ merge-styles $ [] base override
              assert= (Some |blue) (get merged :color)
              assert= (Some 8) (get merged :padding)
              assert= (Some 4) (get merged :margin)
        'normalize-event-tag $ %{} 'CodeEntry
          :code $ quote $ defn normalize-event-tag (event-tag)
            let
                raw $ to-string event-tag
              if (starts-with? raw |on-)
                to-tag $ &str:slice raw 3
                , event-tag
          :schema $ quote $ Fn Tag (-> Tag)
        'on-input-slot $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that reads (:value e) via respo.core/event-value and calls (.set! slot val d!) on a StateSlot String."
          :code $ quote $ defn on-input-slot (slot)
            fn (e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .set! slot (event-value e) d!
          :schema $ quote $ Fn (StateSlot String) (-> schema/EventHandler)
        'on-reset-click $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that calls (.reset! slot d!)."
          :code $ quote $ defn on-reset-click (slot)
            fn (_e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .reset! slot d!
          :schema $ quote $ Fn (StateSlot V) (-> schema/EventHandler) (:generics V)
        'on-set-click $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that calls (.set! slot next-val d!)."
          :code $ quote $ defn on-set-click (slot next-val)
            fn (_e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .set! slot next-val d!
          :schema $ quote $ Fn (StateSlot V) V (-> schema/EventHandler) (:generics V)
        'on-toggle-click $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that calls (.toggle! toggle d!)."
          :code $ quote $ defn on-toggle-click (toggle)
            fn (_e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .toggle! toggle d!
          :schema $ quote $ Fn T (-> schema/EventHandler) (:generics T)
            :where $ T ToggleOps
          :tests $ [] $ %{} 'TestEntry (:name |event-handler-combinators-update-hooks)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                click-evt $ make-test-respo-event :click None
                input-evt $ make-test-respo-event :input $ Some |hello
                t0 $ use-toggle
                  >> (.states sandbox) :flag
                  , false
                s0 $ use-text-state
                  >> (.states sandbox) :text
                  , |init
              (on-toggle-click t0) click-evt d!
              assert= true $ .on? $ use-toggle
                >> (.states sandbox) :flag
                , false
              (on-turn-off-click (use-toggle (>> (.states sandbox) :flag) false))
                , click-evt d!
              assert= false $ .on? $ use-toggle
                >> (.states sandbox) :flag
                , false
              (on-turn-on-click (use-toggle (>> (.states sandbox) :flag) false))
                , click-evt d!
              assert= true $ .on? $ use-toggle
                >> (.states sandbox) :flag
                , false
              (on-set-click s0 |custom) click-evt d!
              assert= |custom $ .get $ use-text-state
                >> (.states sandbox) :text
                , |init
              (on-input-slot (use-text-state (>> (.states sandbox) :text) |init))
                , input-evt d!
              assert= |hello $ .get $ use-text-state
                >> (.states sandbox) :text
                , |init
              (on-reset-click (use-text-state (>> (.states sandbox) :text) |init))
                , click-evt d!
              assert= |init $ .get $ use-text-state
                >> (.states sandbox) :text
                , |init
            :tags $ #{} :unit
        'on-turn-off-click $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that calls (.turn-off! toggle d!)."
          :code $ quote $ defn on-turn-off-click (toggle)
            fn (_e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .turn-off! toggle d!
          :schema $ quote $ Fn T (-> schema/EventHandler) (:generics T)
            :where $ T ToggleOps
        'on-turn-on-click $ %{} 'CodeEntry
          :doc "|Build a typed EventHandler that calls (.turn-on! toggle d!)."
          :code $ quote $ defn on-turn-on-click (toggle)
            fn (_e d!)
              fn-type $ Fn schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              .turn-on! toggle d!
          :schema $ quote $ Fn T (-> schema/EventHandler) (:generics T)
            :where $ T ToggleOps
        'put-sandbox-state-at $ %{} 'CodeEntry
          :doc "|Pure cross-backend (Native, JS, WASM) recursive States tree updater used by HookSandbox."
          :code $ quote $ defn put-sandbox-state-at (states-map cursor value)
            if (empty? cursor) (&map:assoc states-map :data value)
              let
                  key $ schema/state-value $ &list:nth cursor 0
                  child-map $ match (&map:get states-map key)
                    (:some branch-val)
                      match branch-val
                        (Map m) m
                        _ $ assert-type ({}) schema/States
                    (:none)
                      assert-type ({}) schema/States
                  next-branch $ put-sandbox-state-at child-map (&list:rest cursor) value
                &map:assoc states-map key $ schema/state-value next-branch
          :schema $ quote $ Fn schema/States (List schema/CoordKey) schema/StateValue (-> schema/States)
        'read-dom-client-height $ %{} 'CodeEntry
          :code $ quote $ defn read-dom-client-height (el) el.:client-height
          :schema $ quote $ Fn dom/DomElement (-> Number) (:features :js-ffi)
        'read-dom-scroll-height $ %{} 'CodeEntry
          :code $ quote $ defn read-dom-scroll-height (el) el.:scroll-height
          :schema $ quote $ Fn dom/DomElement (-> Number) (:features :js-ffi)
        'read-dom-scroll-top $ %{} 'CodeEntry
          :code $ quote $ defn read-dom-scroll-top (el) el.:scroll-top
          :schema $ quote $ Fn dom/DomElement (-> Number) (:features :js-ffi)
        'read-ephemeral-value $ %{} 'CodeEntry
          :code $ quote $ defn read-ephemeral-value (cursor fallback)
            match (get @*ephemeral-store cursor)
              (:some raw) (unsafe-coerce raw T)
              (:none) fallback
          :schema $ quote $ Fn (List schema/CoordKey) T (-> T) (:generics T) (:features :erased-cache :state) (:open :decode)
        'register-scoped-states-op! $ %{} 'CodeEntry
          :code $ quote $ defn register-scoped-states-op! (builder)
            let
                wrapped $ wrap-states-op-builder builder
                existing $ foldl (to-pairs @*scoped-states-ops)
                  assert-type None $ Option Number
                  fn (acc pair)
                    fn-type $ Fn (Option Number) (Tuple Number StatesOpBuilder)
                      -> $ Option Number
                    match acc
                      (:some _) acc
                      (:none)
                        let
                            op-id $ nth pair 0
                            entry $ nth pair 1
                          if (= entry wrapped) (Some op-id) None
              match existing
                (:some op-id) op-id
                (:none)
                  let
                      op-id @*next-scoped-op-id
                    reset! *next-scoped-op-id $ + op-id 1
                    swap! *scoped-states-ops $ fn (m) (assoc m op-id wrapped)
                    , op-id
          :schema $ quote $ Fn
            Fn (List schema/CoordKey) S (-> *dispatch-op) (:features :state)
            -> Number
            :generics S
            :features :state
        'register-states-op! $ %{} 'CodeEntry
          :doc "|Register the application's nominal Op state constructor (fn (cursor next-state) -> Op) once at startup so hooks emit the app's exact Op variant."
          :code $ quote $ defn register-states-op! (builder)
            reset! *default-states-op $ Some $ wrap-states-op-builder builder
            , &unit
          :schema $ quote $ Fn
            Fn (List schema/CoordKey) S (-> *dispatch-op) (:features :state)
            -> Unit
            :generics S
            :features :state
        'sandbox-state-op $ %{} 'CodeEntry
          :code $ quote $ defn sandbox-state-op (cursor next-state)
            unsafe-coerce
              SandboxStateOp :cursor cursor :payload-id $ store-sandbox-payload! next-state
              , *dispatch-op
          :schema $ quote $ Fn (List schema/CoordKey) S (-> *dispatch-op) (:generics S) (:features :erased-cache :state) (:open :decode)
        'sanitize-slot-states $ %{} 'CodeEntry
          :code $ quote $ defn sanitize-slot-states (states cursor)
            let
                raw-states $ coerce-states-input states
                cursor-values $ map cursor schema/state-value
                base $ &map:assoc
                  assert-type ({}) schema/States
                  , :cursor $ schema/state-value cursor-values
              match (&map:get raw-states :respo/state-op)
                (:some token)
                  match token
                    (Number n)
                      &map:assoc base :respo/state-op $ schema/state-value n
                    _ base
                (:none) base
          :schema $ quote $ Fn StateInput (List schema/CoordKey) (-> schema/States) (:generics StateInput)
        'scroll-options $ %{} 'CodeEntry
          :doc "|Create default ScrollOptions (:sticky-threshold 4, :bottom-offset 24, :on-reach-bottom None)."
          :code $ quote $ defn scroll-options () (ScrollOptions :sticky-threshold 4 :bottom-offset 24 :on-reach-bottom None)
          :schema $ quote $ Fn (-> ScrollOptions)
        'shortcut-matches? $ %{} 'CodeEntry
          :doc "|Pure predicate testing whether a keydown event matches a KeyShortcut given modifier flags and whether focus is inside an editable input."
          :code $ quote $ defn shortcut-matches? (shortcut key meta? ctrl? shift? alt? in-input?)
            if
              and (:ignore-inputs? shortcut) in-input?
              , false $ and
                key-matches? (:key shortcut) key
                = meta? $ :meta? shortcut
                = ctrl? $ :ctrl? shortcut
                = shift? $ :shift? shortcut
                = alt? $ :alt? shortcut
          :schema $ quote $ Fn KeyShortcut String Bool Bool Bool Bool Bool (-> Bool)
        'state-slot-cursor $ %{} 'CodeEntry
          :code $ quote $ defn state-slot-cursor (self) (:cursor self)
          :schema $ quote $ Fn (StateSlot V)
            -> $ List schema/CoordKey
            :generics V
        'state-slot-get $ %{} 'CodeEntry
          :code $ quote $ defn state-slot-get (self) (:value self)
          :schema $ quote $ Fn (StateSlot V) (-> V) (:generics V)
        'state-slot-reset! $ %{} 'CodeEntry
          :code $ quote $ defn state-slot-reset! (self d!)
            dispatch-state! (:states self) (:cursor self) (:initial self) d!
          :schema $ quote $ Fn (StateSlot V)
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics V
            :features :io :state
        'state-slot-set! $ %{} 'CodeEntry
          :code $ quote $ defn state-slot-set! (self next-val d!)
            dispatch-state! (:states self) (:cursor self) next-val d!
          :schema $ quote $ Fn (StateSlot V) V
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics V
            :features :io :state
        'state-slot-update! $ %{} 'CodeEntry
          :code $ quote $ defn state-slot-update! (self updater d!)
            dispatch-state! (:states self) (:cursor self)
              updater $ :value self
              , d!
          :schema $ quote $ Fn (StateSlot V)
            Fn V (-> V) (:features :pass)
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :generics V
            :features :io :state
        'store-sandbox-payload! $ %{} 'CodeEntry
          :code $ quote $ defn store-sandbox-payload! (next-state)
            let
                pid @*next-sandbox-payload-id
              reset! *next-sandbox-payload-id $ + pid 1
              swap! *sandbox-payloads $ fn (m)
                &map:assoc m pid $ schema/state-value next-state
              , pid
          :schema $ quote $ Fn S (-> Number) (:generics S) (:features :state)
        'sync-media-query! $ %{} 'CodeEntry
          :doc "|Sync a boolean matchMedia result into MediaQueryHook StateSlot, dispatching only when the value changes."
          :code $ quote $ defn sync-media-query! (hook matches? d!)
            let
                slot $ :slot hook
              if
                not= matches? $ .get slot
                do (.set! slot matches? d!) true
                , false
          :schema $ quote $ Fn MediaQueryHook Bool
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Bool
            :features :io :state
        'sync-scroll-metrics! $ %{} 'CodeEntry
          :doc "|Record high-frequency scrollTop into the ephemeral ref and dispatch a ScrollFlags state update only when :scrolled? or :near-bottom? flips."
          :code $ quote $ defn sync-scroll-metrics! (hook top scroll-height client-height d!)
            .set-ref! (:top-ref hook) top
            let
                opts $ :options hook
                next-scrolled? $ > top $ :sticky-threshold opts
                remaining $ - scroll-height $ + top client-height
                next-near-bottom? $ <= remaining $ :bottom-offset opts
                prev-flags $ .get $ :flags-slot hook
                reached-bottom-now? $ and
                  not $ :near-bottom? prev-flags
                  , next-near-bottom?
              if
                or
                  not $ = next-scrolled? $ :scrolled? prev-flags
                  not $ = next-near-bottom? $ :near-bottom? prev-flags
                .set! (:flags-slot hook) (ScrollFlags :scrolled? next-scrolled? :near-bottom? next-near-bottom?) d!
                , &unit
              if reached-bottom-now?
                match (:on-reach-bottom opts)
                  (:some on-reach) (on-reach d!)
                  (:none) &unit
                , &unit
              , &unit
          :schema $ quote $ Fn ElementScrollHook Number Number Number
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'sync-window-scroll-metrics! $ %{} 'CodeEntry
          :doc "|Record high-frequency window.scrollY into the ephemeral ref and dispatch a ScrollFlags state update only when :scrolled? or :near-bottom? flips."
          :code $ quote $ defn sync-window-scroll-metrics! (hook top scroll-height inner-height d!)
            .set-ref! (:top-ref hook) top
            let
                opts $ :options hook
                next-scrolled? $ > top $ :sticky-threshold opts
                remaining $ - scroll-height $ + top inner-height
                next-near-bottom? $ <= remaining $ :bottom-offset opts
                prev-flags $ .get $ :flags-slot hook
                reached-bottom-now? $ and
                  not $ :near-bottom? prev-flags
                  , next-near-bottom?
              if
                or
                  not $ = next-scrolled? $ :scrolled? prev-flags
                  not $ = next-near-bottom? $ :near-bottom? prev-flags
                .set! (:flags-slot hook) (ScrollFlags :scrolled? next-scrolled? :near-bottom? next-near-bottom?) d!
                , &unit
              if reached-bottom-now?
                match (:on-reach-bottom opts)
                  (:some on-reach) (on-reach d!)
                  (:none) &unit
                , &unit
              , &unit
          :schema $ quote $ Fn WindowScrollHook Number Number Number
            Fn *dispatch-op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :state
        'take-sandbox-payload! $ %{} 'CodeEntry
          :code $ quote $ defn take-sandbox-payload! (pid)
            let
                found $ &map:get @*sandbox-payloads pid
              swap! *sandbox-payloads $ fn (m) (dissoc m pid)
              , found
          :schema $ quote $ Fn Number
            -> $ Option schema/StateValue
            :features :state
        'test-top-level-states-op $ %{} 'CodeEntry
          :doc "|Internal top-level state-op builder fixture for bind-states-op deduplication tests."
          :code $ quote $ defn test-top-level-states-op (cursor next-state) (respo.app.schema/Op :states cursor next-state)
          :schema $ quote $ Fn (List schema/CoordKey) schema/StateValue (-> *dispatch-op) (:features :state)
          :tags $ #{} :internal
        'use-click-outside $ %{} 'CodeEntry
          :doc "|Create a cursor-scoped ClickOutsideHook implementing DomBehavior and RespoPlugin. Attach via (.attach-behavior props hook) on the container and render (.ui hook) to register the document pointerdown listener."
          :code $ quote $ defn use-click-outside (states active? on-outside)
            let
                cursor $ state-cursor states
                el-ref $ use-ref (>> states :click-outside-el)
                  assert-type None $ Option dom/DomElement
              ClickOutsideHook :cursor cursor :active? active? :el-ref el-ref :on-outside on-outside
          :schema $ quote $ Fn StateInput Bool
            Fn (-> Unit) (:features :io :state)
            -> ClickOutsideHook
            :generics StateInput
          :tests $ [] $ %{} 'TestEntry (:name |active-and-inside-gating)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                hits $ use-ref
                  >> (.states sandbox) :hits
                  , 0
                hook-active $ use-click-outside
                  >> (.states sandbox) :menu
                  , true $ fn ()
                    fn-type $ Fn (-> Unit) (:features :io :state)
                    .update-ref! hits inc
                    , &unit
                hook-inactive $ use-click-outside
                  >> (.states sandbox) :menu
                  , false $ fn ()
                    fn-type $ Fn (-> Unit) (:features :io :state)
                    .update-ref! hits inc
                    , &unit
                attached $ .attach-behavior (DomProps) hook-active
                sentinel $ .ui hook-active
              assert= true $ .some? $ :ref attached
              assert= :click-outside-sentinel $ :name sentinel
              assert= false $ dispatch-click-outside! hook-active true
              assert= 0 $ .get-ref hits
              assert= true $ dispatch-click-outside! hook-active false
              assert= 1 $ .get-ref hits
              assert= false $ dispatch-click-outside! hook-inactive false
              assert= 1 $ .get-ref hits
              .clear-ref! hits
        'use-clipboard $ %{} 'CodeEntry
          :doc "|Create a ClipboardHook with .copy! (navigator.clipboard.writeText) and .copied? auto-resetting after timeout-ms (default 1500ms when None). Optionally render (.ui hook) to cancel pending timers on unmount."
          :code $ quote $ defn use-clipboard (states timeout-ms)
            let
                cursor $ state-cursor states
                ms $ match timeout-ms
                  (:some n) n
                  (:none) default-clipboard-timeout-ms
                copied-slot $ use-state (>> states :copied) Bool false
                timer-ref $ use-ref (>> states :clipboard-timer)
                  assert-type None $ Option Number
              ClipboardHook :cursor cursor :timeout-ms ms :copied-slot copied-slot :timer-ref timer-ref
          :schema $ quote $ Fn StateInput (Option Number) (-> ClipboardHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry (:name |copy-and-reset-flow)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                cb-default $ use-clipboard
                  >> (.states sandbox) :cp
                  , None
                cb-custom $ use-clipboard
                  >> (.states sandbox) :cp2
                  Some 2500
                sentinel $ .ui cb-default
              assert= 1500 $ :timeout-ms cb-default
              assert= 2500 $ :timeout-ms cb-custom
              assert= :clipboard-sentinel $ :name sentinel
              assert= false $ .copied? cb-default
              .copy! cb-default |secret-token d!
              assert= true $ .copied? $ use-clipboard
                >> (.states sandbox) :cp
                , None
              .reset!
                use-clipboard
                  >> (.states sandbox) :cp
                  , None
                , d!
              assert= false $ .copied? $ use-clipboard
                >> (.states sandbox) :cp
                , None
        'use-debounced-text $ %{} 'CodeEntry
          :doc "|Convenience String specialization of use-debounced-value returning DebouncedValueHook<String>."
          :code $ quote $ defn use-debounced-text (states value delay-ms)
            make-debounced-value-hook states
              use-text-state (>> states :debounced) value
              , value delay-ms
          :schema $ quote $ Fn StateInput String Number
            -> $ DebouncedValueHook String
            :generics StateInput
          :tests $ [] $ %{} 'TestEntry (:name |pending-flush-and-cancel)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                h0 $ use-debounced-text
                  >> (.states sandbox) :search
                  , |hello 300
                sentinel $ .ui h0
              assert= :debounce-sentinel $ :name sentinel
              assert= |hello $ .debounced h0
              assert= false $ .pending? h0
              .flush! h0 d!
              assert= 0 $ .dispatch-count sandbox
              .set! (:slot h0) |hello d!
              let
                  h1 $ use-debounced-text
                    >> (.states sandbox) :search
                    , |hello-world 300
                assert= |hello $ .debounced h1
                assert= true $ .pending? h1
                .cancel! h1
                .flush! h1 d!
                assert= |hello-world $ .debounced $ use-debounced-text
                  >> (.states sandbox) :search
                  , |hello-world 300
        'use-debounced-value $ %{} 'CodeEntry
          :doc "|Debounce a typed value using a cursor-scoped EphemeralRef timer and StateSlot<TypeExpr>. Render (.ui hook) to schedule updates and clean up timers on unmount."
          :code $ quote $ defmacro use-debounced-value (states type-expr value delay-ms)
            let
                states-var $ gensym |states
                val-var $ gensym |val
              quasiquote $ let
                  ~states-var ~states
                  ~val-var ~value
                respo.hooks/make-debounced-value-hook ~states-var
                  respo.hooks/use-state (respo.core/>> ~states-var :debounced) ~type-expr ~val-var
                  , ~val-var ~delay-ms
          :schema $ quote $ Macro Syntax Syntax Syntax Syntax
            -> $ Expr $ DebouncedValueHook Value
            :generics Value
        'use-disclosure $ %{} 'CodeEntry
          :doc "|Create a DisclosureHook at `states` implementing OverlayOps (.open?, .open!, .close!, .toggle!)."
          :code $ quote $ defn use-disclosure (states initial-open?)
            DisclosureHook :slot $ use-state states Bool initial-open?
          :schema $ quote $ Fn StateInput Bool (-> DisclosureHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry (:name |overlay-ops-open-close-toggle)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                check-open $ fn (ov)
                  fn-type $ Fn T (-> Bool) (:generics T)
                    :where $ T OverlayOps
                  .open? ov
              let
                  d0 $ use-disclosure
                    >> (.states sandbox) :modal
                    , false
                assert= false $ check-open d0
                .open! d0 d!
              let
                  d1 $ use-disclosure
                    >> (.states sandbox) :modal
                    , false
                assert= true $ check-open d1
                .toggle! d1 d!
              let
                  d2 $ use-disclosure
                    >> (.states sandbox) :modal
                    , false
                assert= false $ check-open d2
                .toggle! d2 d!
              let
                  d3 $ use-disclosure
                    >> (.states sandbox) :modal
                    , false
                assert= true $ check-open d3
                .close! d3 d!
              assert= false $ check-open $ use-disclosure
                >> (.states sandbox) :modal
                , false
            :tags $ #{} :unit
        'use-escape-key $ %{} 'CodeEntry
          :doc "|Create an EscapeKeyHook implementing RespoPlugin that invokes on-escape on window Escape keydown while active."
          :code $ quote $ defn use-escape-key (states active? on-escape)
            EscapeKeyHook :cursor (state-cursor states) :active? active? :on-escape on-escape
          :schema $ quote $ Fn StateInput Bool
            Fn (-> Unit) (:features :io :state)
            -> EscapeKeyHook
            :generics StateInput
          :tests $ [] $ %{} 'TestEntry (:name |escape-only-when-active)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                hits $ use-ref
                  >> (.states sandbox) :esc-hits
                  , 0
                hook-on $ use-escape-key
                  >> (.states sandbox) :esc
                  , true $ fn ()
                    fn-type $ Fn (-> Unit) (:features :io :state)
                    .update-ref! hits inc
                    , &unit
                hook-off $ use-escape-key
                  >> (.states sandbox) :esc
                  , false $ fn ()
                    fn-type $ Fn (-> Unit) (:features :io :state)
                    .update-ref! hits inc
                    , &unit
                sentinel $ .ui hook-on
              assert= :escape-key-sentinel $ :name sentinel
              assert= false $ handle-escape-key! hook-on |Enter
              assert= 0 $ .get-ref hits
              assert= true $ handle-escape-key! hook-on |Escape
              assert= 1 $ .get-ref hits
              assert= false $ handle-escape-key! hook-off |Escape
              assert= 1 $ .get-ref hits
              .clear-ref! hits
        'use-keydown $ %{} 'CodeEntry
          :doc "|Create a KeydownHook implementing RespoPlugin that binds a declarative KeyShortcut on window keydown while active."
          :code $ quote $ defn use-keydown (states active? shortcut on-trigger)
            KeydownHook :cursor (state-cursor states) :active? active? :shortcut shortcut :on-trigger on-trigger
          :schema $ quote $ Fn StateInput Bool KeyShortcut
            Fn (-> Unit) (:features :io :state)
            -> KeydownHook
            :generics StateInput
          :tests $ [] $ %{} 'TestEntry (:name |shortcut-matching-and-input-guard)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                hits $ use-ref
                  >> (.states sandbox) :kd-hits
                  , 0
                cmd-k $ -> (key-shortcut |k) (.with-meta true)
                allow-in-input $ -> (key-shortcut |Escape) (.with-ignore-inputs false)
                hook $ use-keydown
                  >> (.states sandbox) :cmdk
                  , true cmd-k $ fn ()
                    fn-type $ Fn (-> Unit) (:features :io :state)
                    .update-ref! hits inc
                    , &unit
                sentinel $ .ui hook
              assert= :keydown-sentinel $ :name sentinel
              assert= true $ :ignore-inputs? cmd-k
              assert= true $ shortcut-matches? cmd-k |k true false false false false
              assert= true $ shortcut-matches? cmd-k |K true false false false false
              assert= false $ shortcut-matches? cmd-k |k false false false false false
              assert= false $ shortcut-matches? cmd-k |k true false false false true
              assert= true $ shortcut-matches? allow-in-input |Escape false false false false true
              assert= true $ handle-keydown-shortcut! hook |k true false false false false
              assert= 1 $ .get-ref hits
              assert= false $ handle-keydown-shortcut! hook |k true false false false true
              assert= 1 $ .get-ref hits
              .clear-ref! hits
        'use-media-query $ %{} 'CodeEntry
          :doc "|Track window.matchMedia(query).matches in a StateSlot Bool (safe false fallback on SSR/Native). Render (.ui hook) to subscribe to live media query changes."
          :code $ quote $ defn use-media-query (states query)
            let
                initial? $ dom/media-query-matches? query
                slot $ use-state (>> states :media-query) Bool initial?
              MediaQueryHook :cursor (state-cursor states) :query query :slot slot
          :schema $ quote $ Fn StateInput String (-> MediaQueryHook) (:generics StateInput) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |fallback-and-dedup-sync)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                mq $ use-media-query
                  >> (.states sandbox) :mobile
                  , "|(max-width: 768px)"
                sentinel $ .ui mq
              assert= :media-query-sentinel $ :name sentinel
              assert= "|(max-width: 768px)" $ .query mq
              assert= false $ .matches? mq
              assert= false $ sync-media-query! mq false d!
              assert= 0 $ .dispatch-count sandbox
              assert= true $ sync-media-query! mq true d!
              assert= 1 $ .dispatch-count sandbox
              assert= true $ .matches? $ use-media-query
                >> (.states sandbox) :mobile
                , "|(max-width: 768px)"
        'use-num-state $ %{} 'CodeEntry (:doc "|Create a typed `StateSlot Number` at `states`.")
          :code $ quote $ defn use-num-state (states initial-num) (use-state states Number initial-num)
          :schema $ quote $ Fn StateInput Number
            -> $ StateSlot Number
            :generics StateInput
        'use-ref $ %{} 'CodeEntry
          :doc "|Create a cursor-scoped `EphemeralRef<T>` stored outside serialized `States` (use `(>> states :my-ref)` for multiple named refs in one component)."
          :code $ quote $ defn use-ref (states initial-val)
            EphemeralRef :cursor (state-cursor states) :initial initial-val
          :schema $ quote $ Fn StateInput T
            -> $ EphemeralRef T
            :generics StateInput T
          :tests $ [] $ %{} 'TestEntry (:name |cursor-scoped-ephemeral-refs-and-prefix-cleanup)
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  root $ >> ({}) :card
                  r-a $ use-ref (>> root :alpha) 1
                  r-b $ use-ref
                    >> (>> root :nested) :beta
                    , |init
                  other $ use-ref
                    >> ({}) :other
                    , 99
                assert= 1 $ .get-ref r-a
                assert= |init $ .get-ref r-b
                assert= 99 $ .get-ref other
                .set-ref! r-a 42
                .update-ref! r-b $ fn (s)
                  fn-type $ Fn String $ -> String
                  str s |-updated
                .set-ref! other 100
                assert= 42 $ .get-ref $ use-ref (>> root :alpha) 1
                assert= |init-updated $ .get-ref $ use-ref
                  >> (>> root :nested) :beta
                  , |init
                assert= 100 $ .get-ref other
                ; Ephemeral refs never leak into serialized States map
                assert=
                  {} $ :cursor $ [] :card
                  , root
                .clear-ref! r-a
                assert= 1 $ .get-ref r-a
                .set-ref! r-a 7
                clear-ephemeral-refs-under! $ [] :card
                assert= 1 $ .get-ref r-a
                assert= |init $ .get-ref r-b
                assert= 100 $ .get-ref other
                clear-all-ephemeral-refs!
            :tags $ #{} :unit
        'use-scroll $ %{} 'CodeEntry
          :doc "|Create a polymorphic ElementScrollHook (implementing Scrollable and DomBehavior) that tracks 60fps scrollTop in an EphemeralRef while dispatching ScrollFlags state updates only on threshold transitions."
          :code $ quote $ defn use-scroll (states options)
            let
                flags-slot $ use-state (>> states :scroll-flags) ScrollFlags $ ScrollFlags :scrolled? false :near-bottom? false
                top-ref $ use-ref (>> states :scroll-top) 0
                el-ref $ use-ref (>> states :scroll-el)
                  assert-type None $ Option dom/DomElement
              ElementScrollHook :flags-slot flags-slot :top-ref top-ref :el-ref el-ref :options options
          :schema $ quote $ Fn StateInput ScrollOptions (-> ElementScrollHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry
            :name |ephemeral-60fps-top-and-threshold-only-dispatches
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  *bottom-hits $ ref 0
                  sandbox $ make-hook-sandbox
                  d! $ .dispatcher sandbox
                  empty-opts $ .empty $ scroll-options
                  opts $ -> empty-opts (.with-sticky-threshold 10) (.with-bottom-offset 30)
                    .with-on-reach-bottom $ fn (_d!)
                      fn-type $ Fn
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      swap! *bottom-hits $ fn (n) (+ n 1)
                      , &unit
                  s0 $ use-scroll
                    >> (.states sandbox) :feed
                    , opts
                  attached $ ->
                    DomProps :class-name $ Some |feed
                    .attach-behavior s0
                assert= (Some |feed) (:class-name attached)
                assert= true $ .some? $ :ref attached
                assert= true $ .some? $ :on-scroll attached
                assert= false $ .scrolled? s0
                assert= false $ .near-bottom? s0
                assert= 0 $ .raw-top s0
                ; Sub-threshold movement updates ephemeral raw-top with ZERO state dispatches!
                sync-scroll-metrics! s0 5 1000 300 d!
                assert= 5 $ .raw-top s0
                assert= 0 $ .dispatch-count sandbox
                ; Crossing sticky-threshold (20 > 10) dispatches once
                sync-scroll-metrics! s0 20 1000 300 d!
                assert= 20 $ .raw-top s0
                assert= 1 $ .dispatch-count sandbox
                ; Subsequent mid-scroll ticks (40, 80) update raw-top with ZERO redundant dispatches!
                let
                    s1 $ use-scroll
                      >> (.states sandbox) :feed
                      , opts
                  assert= true $ .scrolled? s1
                  assert= false $ .near-bottom? s1
                  sync-scroll-metrics! s1 40 1000 300 d!
                  sync-scroll-metrics! s1 80 1000 300 d!
                  assert= 80 $ .raw-top s1
                  assert= 1 $ .dispatch-count sandbox
                  assert= 0 @*bottom-hits
                  ; Reaching bottom
                    1000 - (680 + 300) = 20 <= 30
                    , flips near-bottom? and fires on-reach-bottom once
                  sync-scroll-metrics! s1 680 1000 300 d!
                assert= 2 $ .dispatch-count sandbox
                assert= 1 @*bottom-hits
                ; Staying near bottom (690) does NOT re-fire on-reach-bottom or re-dispatch state!
                let
                    s2 $ use-scroll
                      >> (.states sandbox) :feed
                      , opts
                  assert= true $ .scrolled? s2
                  assert= true $ .near-bottom? s2
                  sync-scroll-metrics! s2 690 1000 300 d!
                  assert= 690 $ .raw-top s2
                  assert= 2 $ .dispatch-count sandbox
                  assert= 1 @*bottom-hits
                  .scroll-to-top! s2
                  assert= 0 $ .raw-top s2
                clear-all-ephemeral-refs!
            :tags $ #{} :unit
        'use-state $ %{} 'CodeEntry
          :doc "|Read and manage typed local component state at `states` as a `StateSlot<TypeExpr>`, supporting persisted map decoding via `respo.core/pick-state` and polymorphic state dispatch via `.set!`, `.update!`, and `.reset!`."
          :code $ quote $ defmacro use-state (states type-expr default-state)
            let
                states-var $ gensym |states
                default-var $ gensym |default
              quasiquote $ let
                  ~states-var ~states
                  ~default-var ~default-state
                respo.hooks/make-state-slot ~states-var (respo.core/pick-state ~states-var ~type-expr ~default-var) ~default-var
          :schema $ quote $ Macro Syntax Syntax Syntax
            -> $ Expr $ StateSlot Value
            :generics Value
          :tests $ [] $ %{} 'TestEntry
            :name |typed-slot-get-set-update-reset-and-persisted-restore
            :code $ quote $ let
                seeded $ {} $ :panel
                  {} $ :data $ {} (:draft |restored) (:locked? true) (:message |hello)
                sandbox $ make-hook-sandbox-with seeded
                d! $ .dispatcher sandbox
                default-todo $ respo.app.schema/TodoState :draft | :locked? false :message |init
                slot0 $ use-state
                  >> (.states sandbox) :panel
                  , respo.app.schema/TodoState default-todo
              assert= ([] :panel) (.cursor slot0)
              assert= |restored $ :draft $ .get slot0
              assert= true $ :locked? $ .get slot0
              .update! slot0
                fn (s)
                  fn-type $ Fn respo.app.schema/TodoState $ -> respo.app.schema/TodoState
                  .assoc s :draft |edited
                , d!
              assert= 1 $ .dispatch-count sandbox
              let
                  slot1 $ use-state
                    >> (.states sandbox) :panel
                    , respo.app.schema/TodoState default-todo
                assert= |edited $ :draft $ .get slot1
                .reset! slot1 d!
              assert= 2 $ .dispatch-count sandbox
              let
                  slot2 $ use-state
                    >> (.states sandbox) :panel
                    , respo.app.schema/TodoState default-todo
                assert= default-todo $ .get slot2
            :tags $ #{} :unit
        'use-text-state $ %{} 'CodeEntry (:doc "|Create a typed `StateSlot String` at `states`.")
          :code $ quote $ defn use-text-state (states initial-str) (use-state states String initial-str)
          :schema $ quote $ Fn StateInput String
            -> $ StateSlot String
            :generics StateInput
        'use-toggle $ %{} 'CodeEntry
          :doc "|Create a boolean ToggleHook at `states` with `.on?`, `.toggle!`, `.turn-on!`, `.turn-off!`, and `.set!`."
          :code $ quote $ defn use-toggle (states initial-bool)
            ToggleHook :slot $ use-state states Bool initial-bool
          :schema $ quote $ Fn StateInput Bool (-> ToggleHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry (:name |toggle-turn-on-turn-off-and-scalar-helpers)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
              let
                  t0 $ use-toggle
                    >> (.states sandbox) :flag
                    , false
                  txt0 $ use-text-state
                    >> (.states sandbox) :title
                    , |untitled
                  num0 $ use-num-state
                    >> (.states sandbox) :count
                    , 10
                assert= false $ .on? t0
                assert= |untitled $ .get txt0
                assert= 10 $ .get num0
                .toggle! t0 d!
                .set! txt0 |ready d!
                .update! num0
                  fn (n)
                    fn-type $ Fn Number $ -> Number
                    + n 5
                  , d!
              let
                  t1 $ use-toggle
                    >> (.states sandbox) :flag
                    , false
                  txt1 $ use-text-state
                    >> (.states sandbox) :title
                    , |untitled
                  num1 $ use-num-state
                    >> (.states sandbox) :count
                    , 10
                assert= true $ .on? t1
                assert= |ready $ .get txt1
                assert= 15 $ .get num1
                .turn-off! t1 d!
              let
                  t2 $ use-toggle
                    >> (.states sandbox) :flag
                    , false
                assert= false $ .on? t2
                .turn-on! t2 d!
              let
                  t3 $ use-toggle
                    >> (.states sandbox) :flag
                    , false
                assert= true $ .on? t3
              assert= 5 $ .dispatch-count sandbox
              .reset-sandbox! sandbox
              assert= 0 $ .dispatch-count sandbox
              assert= false $ .on? $ use-toggle
                >> (.states sandbox) :flag
                , false
            :tags $ #{} :unit
        'use-window-scroll $ %{} 'CodeEntry
          :doc "|Create a polymorphic WindowScrollHook (implementing Scrollable and RespoPlugin) for mobile-first document/window scrolling apps. Render (.ui scroll) inside your component tree to attach the passive window scroll listener."
          :code $ quote $ defn use-window-scroll (states options)
            let
                cursor $ state-cursor states
                flags-slot $ use-state (>> states :scroll-flags) ScrollFlags $ ScrollFlags :scrolled? false :near-bottom? false
                top-ref $ use-ref (>> states :scroll-top) 0
                mounted?-ref $ use-ref (>> states :scroll-mounted) false
              WindowScrollHook :cursor cursor :flags-slot flags-slot :top-ref top-ref :mounted?-ref mounted?-ref :options options
          :schema $ quote $ Fn StateInput ScrollOptions (-> WindowScrollHook) (:generics StateInput)
          :tests $ [] $ %{} 'TestEntry (:name |window-scroll-thresholds-and-sentinel-ui)
            :code $ quote $ do (clear-all-ephemeral-refs!)
              let
                  *bottom-hits $ ref 0
                  sandbox $ make-hook-sandbox
                  d! $ .dispatcher sandbox
                  opts $ -> (scroll-options) (.with-sticky-threshold 12) (.with-bottom-offset 40)
                    .with-on-reach-bottom $ fn (_d!)
                      fn-type $ Fn
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      swap! *bottom-hits $ fn (n) (+ n 1)
                      , &unit
                  w0 $ use-window-scroll
                    >> (.states sandbox) :page
                    , opts
                  sentinel $ .ui w0
                assert= :window-scroll-sentinel $ :name sentinel
                assert= 1 $ count $ :effects sentinel
                assert= false $ .scrolled? w0
                assert= false $ .near-bottom? w0
                assert= 0 $ .raw-top w0
                sync-window-scroll-metrics! w0 6 1200 600 d!
                assert= 6 $ .raw-top w0
                assert= 0 $ .dispatch-count sandbox
                sync-window-scroll-metrics! w0 20 1200 600 d!
                assert= 20 $ .raw-top w0
                assert= 1 $ .dispatch-count sandbox
                let
                    w1 $ use-window-scroll
                      >> (.states sandbox) :page
                      , opts
                  assert= true $ .scrolled? w1
                  assert= false $ .near-bottom? w1
                  sync-window-scroll-metrics! w1 570 1200 600 d!
                assert= 2 $ .dispatch-count sandbox
                assert= 1 @*bottom-hits
                let
                    w2 $ use-window-scroll
                      >> (.states sandbox) :page
                      , opts
                  assert= true $ .scrolled? w2
                  assert= true $ .near-bottom? w2
                  .scroll-to-top! w2
                  assert= 0 $ .raw-top w2
                swap! *window-scroll-hooks $ fn (m)
                  dissoc m $ :cursor w0
                clear-all-ephemeral-refs!
            :tags $ #{} :unit
        'wrap-states-op-builder $ %{} 'CodeEntry
          :code $ quote $ defn wrap-states-op-builder (builder)
            StatesOpBuilder :build $ unsafe-coerce builder $ Fn (List respo.schema/CoordKey) respo.schema/StateValue (-> *dispatch-op) (:features :state)
          :schema $ quote $ Fn
            Fn (List schema/CoordKey) S (-> *dispatch-op) (:features :state)
            -> StatesOpBuilder
            :generics S
            :features :erased-cache
            :open :decode
        'write-clipboard-safe! $ %{} 'CodeEntry
          :code $ quote $ defn write-clipboard-safe! (text)
            when
              = (&get-calcit-backend) :js
              match
                try-js $ browser/clipboard-write-text! text
                (:ok _) &unit
                (:err _) &unit
            , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.hooks $ :require
          respo.core :refer $ >> pick-state state-cursor defeffect span event-value &state-plain *dispatch-fn
          respo.dom :as dom
          respo.schema :as schema
          respo.schema :refer $ *dispatch-op DomProps
          js-ffi.browser :as browser
          respo.cursor :as cursor
    'respo.main $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            match (browser/storage-get |respo.calcit)
              (:none) &unit
              (:some raw)
                let
                    restored $ respo.app.task/decode-saved-tasks raw
                  reset! *store $ respo.app.task/restore-tasks @*store restored
                  , &unit
            render-app! mount-target
            browser/add-event-listener! |keydown $ fn (raw-event)
              let
                  event $ browser/keyboard-event-host raw-event
                  payload $ respo.app.schema/KeydownPayload :key
                    Some $ event.:key
                    , :ctrl $ Some (event.:ctrl-key?)
                send-to-component! $ any:box payload
            watch-render!
              fn () $ render-app! mount-target
              , None
            println |Loaded.
            browser/set-before-unload! $ fn (_event) (save-store!)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :doc "|Default DOM element selector (.app) for mounting the application."
          :code $ quote $ def mount-target (query-mount-target)
          :schema $ quote $ JsNullish dom/DomElement
        'query-mount-target $ %{} 'CodeEntry
          :doc "|Queries the default mount element behind an explicit JavaScript FFI function so mount-target remains an optional value."
          :code $ quote $ defn query-mount-target ()
            dom/option->js-nullish $ query-selector |.app
          :schema $ quote $ Fn
            -> $ JsNullish dom/DomElement
            :features :js-ffi
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            let
                _keep-list-open respo.core/create-list-element-open
                _keep-props-list respo.render.diff/props-as-list
                _keep-find-children respo.render.diff/find-children-diffs
              if (js-nullish? build-errors)
                do (stop-render-watch!) (clear-cache!) (render-app! mount-target)
                  watch-render!
                    fn () $ render-app! mount-target
                    , None
                  hud! |ok~ |Ok
                  js/console.log "|code updated."
                hud! |error build-errors
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state) (:open :decode)
        'save-store! $ %{} 'CodeEntry
          :code $ quote $ defn save-store! ()
            let
                store @*store
              browser/storage-set! |respo.calcit $ format-cirru-edn $ :tasks store
          :schema $ quote $ Fn (-> Unit) (:features :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.main $ :require
          respo.core :refer $ *changes-logger clear-cache!
          respo.app.core :refer $ render-app! *store
          respo.app.core :refer $ handle-ssr!
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
          respo.controller.client :refer $ send-to-component!
          respo.app.schema :refer $ Op Task
          respo.app.task :refer $ normalize-task
          js-ffi.browser :as browser
          respo.ffi.browser :refer $ query-selector
          respo.app.scheduler :refer $ watch-render! stop-render-watch!
          respo.dom :as dom
    'respo.memo $ %{} 'FileEntry
      :defs $ {}
        '*component-cache-count $ %{} 'CodeEntry
          :code $ quote $ defref *component-cache-count 0
          :schema $ quote $ Ref Number
          :tags $ #{} :internal
        '*component-caches $ %{} 'CodeEntry
          :code $ quote $ defref *component-caches ({})
          :schema $ quote $ Ref
            Map Number $ Map Number $ List MemoBucketItem
        '*data-key-counter $ %{} 'CodeEntry
          :code $ quote $ defref *data-key-counter 0
          :schema $ quote $ Ref Number
          :tags $ #{} :internal
        '*frame-component-cache-count $ %{} 'CodeEntry
          :code $ quote $ defref *frame-component-cache-count 0
          :schema $ quote $ Ref Number
          :tags $ #{} :internal
        '*frame-component-caches $ %{} 'CodeEntry
          :code $ quote $ defref *frame-component-caches ({})
          :schema $ quote $ Ref
            Map Number $ Map Number $ List MemoBucketItem
        '*js-component-caches $ %{} 'CodeEntry
          :code $ quote $ defref *js-component-caches None
          :schema $ quote $ Ref (Option JsMemoCallbackMap)
          :tags $ #{} :internal
        '*js-frame-component-caches $ %{} 'CodeEntry
          :code $ quote $ defref *js-frame-component-caches None
          :schema $ quote $ Ref (Option JsMemoCallbackMap)
          :tags $ #{} :internal
        '*memo-dependency-stack $ %{} 'CodeEntry
          :code $ quote $ defref *memo-dependency-stack ([])
          :schema $ quote $ Ref
            List $ List MemoCacheKey
        '*memo-frame-active? $ %{} 'CodeEntry
          :code $ quote $ defref *memo-frame-active? false
          :schema $ quote $ Ref Bool
        'JsMemoBucketMap $ %{} 'CodeEntry
          :code $ quote $ deftrait JsMemoBucketMap
            .has? $ Fn T Number (-> Bool) (:generics T)
            .get $ Fn T Number
              -> $ List MemoBucketItem
              :generics T
            .set! $ Fn T Number (List MemoBucketItem) (-> JsObject) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:get |get) (:has? |has) (:set! |set)
          :schema $ quote Trait
          :tags $ #{} :internal
        'JsMemoCallbackMap $ %{} 'CodeEntry
          :code $ quote $ deftrait JsMemoCallbackMap
            .has? $ Fn T Number (-> Bool) (:generics T)
            .get $ Fn T Number (-> respo.memo/JsMemoBucketMap) (:generics T)
            .set! $ Fn T Number respo.memo/JsMemoBucketMap (-> JsObject) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:get |get) (:has? |has) (:set! |set)
          :schema $ quote Trait
          :tags $ #{} :internal
        'MemoBucketItem $ %{} 'CodeEntry
          :code $ quote $ defstruct MemoBucketItem (:cache-key respo.memo/MemoCacheKey) (:entry respo.memo/MemoEntry)
          :schema $ quote StructDef
          :tags $ #{} :internal
        'MemoCacheKey $ %{} 'CodeEntry
          :code $ quote $ defstruct MemoCacheKey (:callback Any) (:key respo.schema/StateValue)
          :schema $ quote StructDef
        'MemoEntry $ %{} 'CodeEntry
          :code $ quote $ defstruct MemoEntry
            :args $ List respo.schema/StateValue
            :value respo.schema/StateValue
            :children $ List respo.memo/MemoCacheKey
          :schema $ quote StructDef
        'abort-memo-frame! $ %{} 'CodeEntry (:doc "|丢弃失败渲染帧的临时条目和依赖栈，保留上一次成功提交的缓存。")
          :code $ quote $ defn abort-memo-frame! () (reset! *memo-frame-active? false)
            if
              &= (&get-calcit-backend) :js
              js-memo-clear-frame!
              do
                reset! *frame-component-caches $ {}
                , &unit
            reset! *frame-component-cache-count 0
            reset! *memo-dependency-stack $ []
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |discards-only-failed-frame)
            :code $ quote $ let
                calls $ ref 0
                derive $ fn (value)
                  fn-type $ Fn Number (-> Number) (:features :state)
                  swap! calls inc
                  , value
              reset-component-caches!
              begin-memo-frame!
              memo-value-by :committed derive 1
              finish-memo-frame!
              begin-memo-frame!
              memo-value-by :partial derive 2
              abort-memo-frame!
              assert= false @*memo-frame-active?
              assert= ({}) @*frame-component-caches
              assert= ([]) @*memo-dependency-stack
              assert= 1 $ component-cache-size
              memo-value-by :committed derive 1
              memo-value-by :partial derive 2
              assert= 4 @calls
              begin-memo-frame!
              memo-value-by :committed derive 1
              assert= 4 @calls
              memo-value-by :partial derive 2
              assert= 5 @calls
              finish-memo-frame!
              assert= 2 $ component-cache-size
              reset-component-caches!
            :tags $ #{} :unit
        'begin-memo-frame! $ %{} 'CodeEntry
          :code $ quote $ defn begin-memo-frame! ()
            if
              &= (&get-calcit-backend) :js
              js-memo-begin-frame!
              do
                reset! *frame-component-caches $ {}
                , &unit
            reset! *frame-component-cache-count 0
            reset! *memo-frame-active? true
            reset! *memo-dependency-stack $ []
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'call-component $ %{} 'CodeEntry
          :code $ quote $ defn call-component (f compute)
            let
                value $ call-value f compute
              when
                not $ component? value
                raise "|[Respo/memo-comp-by] component function must return respo.schema/Component"
              respo.util.detect/as-component value
          :schema $ quote $ Fn FnInput
            Fn (-> Value) (:features :erased-cache :js-ffi :state)
            -> respo.schema/Component
            :generics FnInput Value
            :features :erased-cache :js-ffi :state
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |keeps-component-identity-and-calls-once)
            :code $ quote $ let
                expected $ respo.schema/Component :name :probe :effects ([]) :listeners ([]) :tree None
                calls $ ref 0
                build $ fn (number text)
                  fn-type $ Fn Number String (-> respo.schema/Component) (:features :state)
                  swap! calls inc
                  assert= 42 number
                  assert= |probe text
                  , expected
                actual $ call-component build $ fn () (build 42 |probe)
              assert |same-component $ identical? expected actual
              assert= 1 @calls
            :tags $ #{} :unit
        'call-value $ %{} 'CodeEntry
          :code $ quote $ defn call-value (f compute)
            if (fn? f)
              respo.schema/state-value $ compute
              raise "|[Respo/memo] expected a memo callback function"
          :schema $ quote $ Fn FnInput
            Fn (-> Value) (:features :erased-cache :js-ffi :state)
            -> respo.schema/StateValue
            :generics FnInput Value
            :features :erased-cache :js-ffi :state
            :open :decode
          :tags $ #{} :internal
        'component-cache-size $ %{} 'CodeEntry
          :code $ quote $ defn component-cache-size () @*component-cache-count
          :schema $ quote $ Fn (-> Number) (:features :state)
        'compute-memo-entry $ %{} 'CodeEntry
          :doc "|内部 memo 未命中计算器。记录直接嵌套的 memo key，并在回调成功或抛错后恢复依赖栈。"
          :code $ quote $ defn compute-memo-entry (f args compute)
            let
                previous-stack @*memo-dependency-stack
              swap! *memo-dependency-stack conj $ assert-type ([]) (List MemoCacheKey)
              let
                  value $ if
                    &= (&get-calcit-backend) :js
                    match
                      try-js $ call-value f compute
                      (:ok result) result
                      (:err error)
                        do (reset! *memo-dependency-stack previous-stack) (raise error)
                    call-value f compute
                  children $ match (.last @*memo-dependency-stack)
                    (:some xs) xs
                    (:none)
                      assert-type ([]) (List MemoCacheKey)
                reset! *memo-dependency-stack previous-stack
                MemoEntry :args args :value value :children children
          :schema $ quote $ Fn FnInput (List respo.schema/StateValue)
            Fn (-> Value) (:features :erased-cache :js-ffi :state)
            -> MemoEntry
            :generics FnInput Value
            :features :erased-cache :js-ffi :state
            :open :decode
          :tags $ #{} :internal
        'data-key $ %{} 'CodeEntry
          :doc "|Internal data-key boundary: use existing memo equality and frame lifecycle, not hashing or formatting, to reuse a String coordinate for equal keys. Reject nil and use only inside a managed memo frame."
          :code $ quote $ defn data-key (key)
            when (nil? key) (raise |[Respo/data-list->]-expected-non-nil-data-key)
            when (not @*memo-frame-active?) (raise |[Respo/data-list->]-requires-managed-memo-frame)
            let
                token $ memo-value-by key next-data-key!
              match (try-decode-map-as token String)
                (:ok value) value
                (:err _) (raise |[Respo/data-list->]-invalid-memo-token)
          :schema $ quote $ Fn Key (-> String) (:generics Key) (:features :state) (:open :decode)
          :tags $ #{} :internal
          :tests $ []
            %{} 'TestEntry (:name |heterogeneous-identity-and-frame-pruning)
              :code $ quote $ let
                  a $ ref |
                  b $ ref |
                reset-component-caches!
                begin-memo-frame!
                reset! a $ data-key false
                reset! b $ data-key $ [] 1 2
                assert= @b $ data-key $ [] 1 2
                let
                    ids $ #{} @a @b (data-key 0) (data-key |) (data-key |false) (data-key @a)
                  assert= 6 $ .len ids
                finish-memo-frame!
                begin-memo-frame!
                assert= @b $ data-key $ [] 1 2
                assert= @a $ data-key false
                finish-memo-frame!
                assert= 2 $ component-cache-size
                begin-memo-frame!
                finish-memo-frame!
                assert= 0 $ component-cache-size
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/data-list->]-expected-non-nil-data-key) (:name |requires-frame-and-preserves-nil-rejection)
              :code $ quote $ do (reset-component-caches!) (begin-memo-frame!)
                data-key $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |[Respo/data-list->]-requires-managed-memo-frame) (:name |requires-managed-memo-frame)
              :code $ quote $ do (reset-component-caches!) (data-key false)
              :tags $ #{} :unit
        'finish-memo-frame! $ %{} 'CodeEntry
          :code $ quote $ defn finish-memo-frame! ()
            when @*memo-frame-active?
              if
                &= (&get-calcit-backend) :js
                js-memo-commit-frame!
                do (reset! *component-caches @*frame-component-caches) &unit
              reset! *component-cache-count @*frame-component-cache-count
            reset! *memo-frame-active? false
            if
              &= (&get-calcit-backend) :js
              js-memo-clear-frame!
              do
                reset! *frame-component-caches $ {}
                , &unit
            reset! *frame-component-cache-count 0
            reset! *memo-dependency-stack $ []
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'js-memo-begin-frame! $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-begin-frame! ()
            reset! *js-frame-component-caches $ Some $ new-js-memo-callback-map!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
          :tags $ #{} :internal
        'js-memo-cache-get $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-cache-get (caches-option cache-key)
            match caches-option
              (:none) None
              (:some caches)
                let
                    cb-hash $ &hash $ :callback cache-key
                  if (.has? caches cb-hash)
                    let
                        by-key-hash $ .get caches cb-hash
                        key-hash $ &hash $ :key cache-key
                      if (.has? by-key-hash key-hash)
                        let
                            bucket $ .get by-key-hash key-hash
                            bucket-len $ &list:count bucket
                          loop
                              idx 0
                            if (&>= idx bucket-len) None $ let
                                item $ &list:nth bucket idx
                              if
                                memo-key-matches? (:cache-key item) cache-key
                                Some $ :entry item
                                recur $ inc idx
                        , None
                    , None
          :schema $ quote $ Fn (Option JsMemoCallbackMap) MemoCacheKey
            -> $ Option MemoEntry
            :features :js-ffi
          :tags $ #{} :internal
        'js-memo-clear-frame! $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-clear-frame! () (reset! *js-frame-component-caches None) &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
          :tags $ #{} :internal
        'js-memo-commit-frame! $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-commit-frame! () (reset! *js-component-caches @*js-frame-component-caches) &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
          :tags $ #{} :internal
        'js-memo-frame-put! $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-frame-put! (cache-key entry)
            let
                caches $ match @*js-frame-component-caches
                  (:none)
                    let
                        fresh $ new-js-memo-callback-map!
                      reset! *js-frame-component-caches $ Some fresh
                      , fresh
                  (:some existing) existing
                cb-hash $ &hash $ :callback cache-key
                key-hash $ &hash $ :key cache-key
                new-item $ MemoBucketItem :cache-key cache-key :entry entry
              if (.has? caches cb-hash)
                let
                    by-key-hash $ .get caches cb-hash
                  if (.has? by-key-hash key-hash)
                    let
                        bucket $ .get by-key-hash key-hash
                        bucket-len $ &list:count bucket
                      loop
                          idx 0
                        if (&>= idx bucket-len)
                          do
                            .set! by-key-hash key-hash $ conj bucket new-item
                            swap! *frame-component-cache-count inc
                            , &unit
                          let
                              item $ &list:nth bucket idx
                            if
                              memo-key-matches? (:cache-key item) cache-key
                              do
                                .set! by-key-hash key-hash $ .assoc bucket idx new-item
                                , &unit
                              recur $ inc idx
                    do
                      .set! by-key-hash key-hash $ [] new-item
                      swap! *frame-component-cache-count inc
                      , &unit
                let
                    by-key-hash $ new-js-memo-bucket-map!
                  .set! by-key-hash key-hash $ [] new-item
                  .set! caches cb-hash by-key-hash
                  swap! *frame-component-cache-count inc
                  , &unit
          :schema $ quote $ Fn MemoCacheKey MemoEntry (-> Unit) (:features :js-ffi :state)
          :tags $ #{} :internal
        'js-memo-reset-caches! $ %{} 'CodeEntry
          :code $ quote $ defn js-memo-reset-caches! () (reset! *js-component-caches None) (reset! *js-frame-component-caches None) &unit
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
          :tags $ #{} :internal
        'memo-cache-contains? $ %{} 'CodeEntry
          :code $ quote $ defn memo-cache-contains? (caches cache-key)
            match (memo-cache-get caches cache-key)
              (:none) false
              (:some _entry) true
          :schema $ quote $ Fn
            Map Number $ Map Number $ List MemoBucketItem
            , MemoCacheKey (-> Bool)
          :tags $ #{} :internal
        'memo-cache-get $ %{} 'CodeEntry
          :code $ quote $ defn memo-cache-get (caches cache-key)
            let
                cb-hash $ &hash $ :callback cache-key
              match (calcit.core/get caches cb-hash)
                (:none) None
                (:some by-key-hash)
                  let
                      key-hash $ &hash $ :key cache-key
                    match (calcit.core/get by-key-hash key-hash)
                      (:none) None
                      (:some bucket)
                        let
                            bucket-len $ &list:count bucket
                          loop
                              idx 0
                            if (&>= idx bucket-len) None $ let
                                item $ &list:nth bucket idx
                              if
                                memo-key-matches? (:cache-key item) cache-key
                                Some $ :entry item
                                recur $ inc idx
          :schema $ quote $ Fn
            Map Number $ Map Number $ List MemoBucketItem
            , MemoCacheKey
              -> $ Option MemoEntry
          :tags $ #{} :internal
        'memo-committed-get $ %{} 'CodeEntry
          :code $ quote $ defn memo-committed-get (cache-key)
            if
              &= (&get-calcit-backend) :js
              js-memo-cache-get @*js-component-caches cache-key
              memo-cache-get @*component-caches cache-key
          :schema $ quote $ Fn MemoCacheKey
            -> $ Option MemoEntry
            :features :state
          :tags $ #{} :internal
        'memo-comp-by $ %{} 'CodeEntry
          :code $ quote $ defmacro memo-comp-by (key f & args)
            let
                f-sym $ gensym |memo-fn
                arg-syms $ map args $ fn (_a) (gensym |memo-arg)
                bindings $ concat
                  [] $ [] f-sym f
                  map-indexed args $ fn (idx arg-expr)
                    [] (&list:nth arg-syms idx) arg-expr
                state-args $ map arg-syms $ fn (s)
                  quasiquote $ respo.schema/state-value ~s
              quasiquote $ let ~bindings $ respo.memo/memo-comp-with-args ~key ~f-sym ([] ~@state-args)
                fn () $ ~f-sym ~@arg-syms
          :schema $ quote $ Macro Syntax Syntax (& Syntax)
            -> $ Expr respo.schema/Component
          :tests $ [] $ %{} 'TestEntry (:name |caches-only-valid-components)
            :code $ quote $ let
                calls $ ref 0
                build $ fn (value)
                  fn-type $ Fn Number (-> respo.schema/Component) (:features :state)
                  swap! calls inc
                  respo.schema/Component :name
                    to-tag $ str |counted- value
                    , :effects ([]) :listeners ([]) :tree None
              reset-component-caches!
              begin-memo-frame!
              let
                  first-comp $ memo-comp-by :same build 1
                  second-comp $ memo-comp-by :same build 1
                  changed-comp $ memo-comp-by :same build 2
                assert |same-component-is-reused $ identical? first-comp second-comp
                assert |changed-args-produce-new-component $ not $ identical? second-comp changed-comp
                assert |component-builder-runs-only-on-miss $ = 2 @calls
              finish-memo-frame!
              assert |one-key-remains-cached $ = 1 $ component-cache-size
              reset-component-caches!
            :tags $ #{} :unit
        'memo-comp-with-args $ %{} 'CodeEntry
          :code $ quote $ defn memo-comp-with-args (key f args compute)
            let
                value $ memo-value-with-args key f args compute
              if
                not $ component? value
                raise "|[Respo/memo-comp-by] component function must return respo.schema/Component"
                , &unit
              respo.util.detect/as-component value
          :schema $ quote $ Fn KeyInput FnInput (List respo.schema/StateValue)
            Fn (-> Value) (:features :erased-cache :js-ffi :state)
            -> respo.schema/Component
            :generics KeyInput FnInput Value
            :features :erased-cache :js-ffi :state
            :open :decode
        'memo-entry-args $ %{} 'CodeEntry
          :code $ quote $ defn memo-entry-args (entry) (:args entry)
          :schema $ quote $ Fn MemoEntry
            -> $ List respo.schema/StateValue
        'memo-entry-value $ %{} 'CodeEntry
          :code $ quote $ defn memo-entry-value (entry) (:value entry)
          :schema $ quote $ Fn MemoEntry (-> respo.schema/StateValue)
        'memo-frame-contains? $ %{} 'CodeEntry
          :code $ quote $ defn memo-frame-contains? (cache-key)
            match (memo-frame-get cache-key)
              (:none) false
              (:some _entry) true
          :schema $ quote $ Fn MemoCacheKey (-> Bool) (:features :state)
          :tags $ #{} :internal
        'memo-frame-get $ %{} 'CodeEntry
          :code $ quote $ defn memo-frame-get (cache-key)
            if
              &= (&get-calcit-backend) :js
              js-memo-cache-get @*js-frame-component-caches cache-key
              memo-cache-get @*frame-component-caches cache-key
          :schema $ quote $ Fn MemoCacheKey
            -> $ Option MemoEntry
            :features :state
          :tags $ #{} :internal
        'memo-frame-put! $ %{} 'CodeEntry
          :code $ quote $ defn memo-frame-put! (cache-key entry)
            if
              &= (&get-calcit-backend) :js
              js-memo-frame-put! cache-key entry
              let
                  caches @*frame-component-caches
                  cb-hash $ &hash $ :callback cache-key
                  key-hash $ &hash $ :key cache-key
                  new-item $ MemoBucketItem :cache-key cache-key :entry entry
                match (calcit.core/get caches cb-hash)
                  (:none)
                    do
                      reset! *frame-component-caches $ &map:assoc caches cb-hash $ {}
                        key-hash $ [] new-item
                      swap! *frame-component-cache-count inc
                      , &unit
                  (:some by-key-hash)
                    match (calcit.core/get by-key-hash key-hash)
                      (:none)
                        do
                          reset! *frame-component-caches $ &map:assoc caches cb-hash $ &map:assoc by-key-hash key-hash ([] new-item)
                          swap! *frame-component-cache-count inc
                          , &unit
                      (:some bucket)
                        let
                            bucket-len $ &list:count bucket
                          loop
                              idx 0
                            if (&>= idx bucket-len)
                              do
                                reset! *frame-component-caches $ &map:assoc caches cb-hash $ &map:assoc by-key-hash key-hash (conj bucket new-item)
                                swap! *frame-component-cache-count inc
                                , &unit
                              let
                                  item $ &list:nth bucket idx
                                if
                                  memo-key-matches? (:cache-key item) cache-key
                                  do
                                    reset! *frame-component-caches $ &map:assoc caches cb-hash $ &map:assoc by-key-hash key-hash (.assoc bucket idx new-item)
                                    , &unit
                                  recur $ inc idx
          :schema $ quote $ Fn MemoCacheKey MemoEntry (-> Unit) (:features :state)
          :tags $ #{} :internal
        'memo-key-matches? $ %{} 'CodeEntry
          :code $ quote $ defn memo-key-matches? (a b)
            and
              &= (:callback a) (:callback b)
              &= (:key a) (:key b)
          :schema $ quote $ Fn MemoCacheKey MemoCacheKey (-> Bool)
          :tags $ #{} :internal
        'memo-value-by $ %{} 'CodeEntry
          :doc "|在受管理的渲染帧中，按回调、key 和完整参数列表的深度相等关系缓存不可变值。外层命中时递归保留已记录的嵌套依赖，未命中时替换依赖集合。nil key 或非活跃帧直接计算，不读取或增加缓存。"
          :code $ quote $ defmacro memo-value-by (key f & args)
            let
                f-sym $ gensym |memo-fn
                arg-syms $ map args $ fn (_a) (gensym |memo-arg)
                bindings $ concat
                  [] $ [] f-sym f
                  map-indexed args $ fn (idx arg-expr)
                    [] (&list:nth arg-syms idx) arg-expr
                state-args $ map arg-syms $ fn (s)
                  quasiquote $ respo.schema/state-value ~s
              quasiquote $ let ~bindings $ respo.memo/memo-value-with-args ~key ~f-sym ([] ~@state-args)
                fn () $ ~f-sym ~@arg-syms
          :schema $ quote $ Macro Syntax Syntax (& Syntax)
            -> $ Expr Value
            :generics Value
          :tests $ []
            %{} 'TestEntry (:name |caches-values-and-prunes-frames)
              :code $ quote $ let
                  calls $ ref 0
                  derive $ fn (value)
                    fn-type $ Fn Number
                      -> $ Map Tag Number
                      :features :state
                    swap! calls inc
                    {} $ :value value
                reset-component-caches!
                begin-memo-frame!
                let
                    first-value $ memo-value-by :same derive 1
                    second-value $ memo-value-by :same derive 1
                    changed-value $ memo-value-by :same derive 2
                  assert |same-key-and-args-reuse-identity $ identical? first-value second-value
                  assert |changed-args-recompute $ not $ identical? second-value changed-value
                  assert |changed-value-is-returned $ &=
                    {} $ :value 2
                    , changed-value
                  assert |only-misses-call-the-function $ = 2 @calls
                finish-memo-frame!
                reset-component-caches!
                reset! calls 0
                begin-memo-frame!
                memo-value-by
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , derive 1
                memo-value-by
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , derive 1
                finish-memo-frame!
                assert |nil-key-bypasses-cache $ = 2 @calls
                assert |nil-key-is-not-retained $ = 0 $ component-cache-size
                reset-component-caches!
                begin-memo-frame!
                memo-value-by :a derive 1
                memo-value-by :b derive 2
                finish-memo-frame!
                assert |first-frame-retains-two-keys $ = 2 $ component-cache-size
                begin-memo-frame!
                memo-value-by :b derive 2
                finish-memo-frame!
                assert |inactive-key-is-pruned $ = 1 $ component-cache-size
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:name |nested-hits-retain-transitive-children)
              :code $ quote $ let
                  inner-calls $ ref 0
                  outer-calls $ ref 0
                  inner $ fn (value)
                    fn-type $ Fn Number
                      -> $ Map Tag Number
                      :features :state
                    swap! inner-calls inc
                    {} $ :value value
                  middle $ fn (value)
                    fn-type $ Fn Number
                      -> $ Map Tag Number
                      :features :erased-cache :state
                    memo-value-by :inner inner value
                  outer $ fn (_version)
                    fn-type $ Fn Number
                      -> $ Map Tag Number
                      :features :erased-cache :state
                    swap! outer-calls inc
                    memo-value-by :middle middle 7
                reset-component-caches!
                begin-memo-frame!
                memo-value-by :outer outer 0
                finish-memo-frame!
                &doseq
                  _frame $ range 4
                  begin-memo-frame!
                  memo-value-by :outer outer 0
                  finish-memo-frame!
                  assert= 3 $ component-cache-size
                begin-memo-frame!
                memo-value-by :outer outer 1
                finish-memo-frame!
                assert= 2 @outer-calls
                assert= 1 @inner-calls
                begin-memo-frame!
                finish-memo-frame!
                assert= 0 $ component-cache-size
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:name |outside-frames-do-not-grow-cache)
              :code $ quote $ let
                  calls $ ref 0
                  derive $ fn (value)
                    fn-type $ Fn Number
                      -> $ Map Tag Number
                      :features :state
                    swap! calls inc
                    {} $ :value value
                reset-component-caches!
                &doseq
                  key $ range 40
                  memo-value-by key derive key
                assert= 40 @calls
                assert= 0 $ component-cache-size
                begin-memo-frame!
                memo-value-by :existing derive 1
                finish-memo-frame!
                memo-value-by :existing derive 1
                assert= 42 @calls
                assert= 1 $ component-cache-size
                begin-memo-frame!
                memo-value-by :existing derive 1
                finish-memo-frame!
                assert= 42 @calls
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:name |changed-parent-prunes-removed-dependencies)
              :code $ quote $ let
                  inner $ fn (value)
                    fn-type $ Fn Number $ -> Number
                    , value
                  outer $ fn (visible?)
                    fn-type $ Fn Bool (-> Number) (:features :erased-cache :state)
                    if visible? (memo-value-by :inner inner 1) 0
                reset-component-caches!
                begin-memo-frame!
                memo-value-by :outer outer true
                finish-memo-frame!
                assert= 2 $ component-cache-size
                begin-memo-frame!
                memo-value-by :outer outer false
                finish-memo-frame!
                assert= 1 $ component-cache-size
                begin-memo-frame!
                memo-value-by :outer outer false
                finish-memo-frame!
                assert= 1 $ component-cache-size
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:name |failed-callback-restores-dependency-stack)
              :code $ quote $ let
                  run-probe $ fn ()
                    fn-type $ Fn (-> Unit) (:features :erased-cache :js-ffi :state)
                    let
                        bad $ fn ()
                          fn-type $ Fn $ -> Number
                          raise |memo-failure
                        good $ fn (value)
                          fn-type $ Fn Number $ -> Number
                          , value
                      reset-component-caches!
                      begin-memo-frame!
                      if
                        &= (&get-calcit-backend) :js
                        match
                          try-js $ memo-value-by :bad bad
                          (:ok _) (assert |expected-memo-failure false)
                          (:err _) &unit
                        do (abort-memo-frame!) (begin-memo-frame!)
                      assert= ([]) @*memo-dependency-stack
                      memo-value-by :good good 1
                      finish-memo-frame!
                      assert= 1 $ component-cache-size
                      begin-memo-frame!
                      memo-value-by :good good 1
                      finish-memo-frame!
                      assert= 1 $ component-cache-size
                      reset-component-caches!
                run-probe
              :tags $ #{} :unit
            %{} 'TestEntry (:name |parent-hit-keeps-current-frame-child)
              :code $ quote $ let
                  calls $ ref 0
                  child $ fn (value)
                    fn-type $ Fn Number (-> Number) (:features :state)
                    swap! calls inc
                    , value
                  outer $ fn ()
                    fn-type $ Fn (-> Number) (:features :erased-cache :state)
                    memo-value-by :child child 1
                reset-component-caches!
                begin-memo-frame!
                memo-value-by :outer outer
                finish-memo-frame!
                begin-memo-frame!
                memo-value-by :child child 2
                memo-value-by :outer outer
                finish-memo-frame!
                assert= 2 @calls
                begin-memo-frame!
                assert= 2 $ memo-value-by :child child 2
                finish-memo-frame!
                assert= 2 @calls
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry
              :name |isolates-callbacks-in-hash-buckets-and-prunes-inactive-entries
              :code $ quote $ let
                  calls-a $ ref 0
                  calls-b $ ref 0
                  fn-a $ fn (v)
                    fn-type $ Fn Number (-> Number) (:features :state)
                    swap! calls-a inc
                    &+ v 10
                  fn-b $ fn (v)
                    fn-type $ Fn Number (-> Number) (:features :state)
                    swap! calls-b inc
                    &+ v 20
                reset-component-caches!
                begin-memo-frame!
                &doseq
                  idx $ range 50
                  assert= (&+ idx 10) (memo-value-by idx fn-a idx)
                &doseq
                  idx $ range 50
                  assert= (&+ idx 20) (memo-value-by idx fn-b idx)
                finish-memo-frame!
                assert= 100 $ component-cache-size
                assert= 50 @calls-a
                assert= 50 @calls-b
                begin-memo-frame!
                &doseq
                  idx $ range 50
                  assert= (&+ idx 10) (memo-value-by idx fn-a idx)
                finish-memo-frame!
                assert= 50 $ component-cache-size
                assert= 50 @calls-a
                assert= 50 @calls-b
                reset-component-caches!
              :tags $ #{} :regression :unit
            %{} 'TestEntry
              :name |preserves-concrete-element-and-list-return-types
              :code $ quote $ let
                  calls $ ref 0
                  noop-ref $ fn (_el)
                    fn-type $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                    , &unit
                  build-element $ fn (tag)
                    fn-type $ Fn Tag (-> respo.schema/Element) (:features :state)
                    swap! calls inc
                    respo.schema/Element :name tag :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref noop-ref
                  build-elements $ fn (tag)
                    fn-type $ Fn Tag
                      -> $ List respo.schema/Element
                      :features :state
                    swap! calls inc
                    [] $ respo.schema/Element :name tag :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref noop-ref
                reset-component-caches!
                let
                    bypass-el $ memo-value-by :outside build-element :span
                  assert-type bypass-el respo.schema/Element
                  assert= :span $ :name bypass-el
                begin-memo-frame!
                let
                    first-el $ memo-value-by :hdr build-element :div
                    second-el $ memo-value-by :hdr build-element :div
                    first-list $ memo-value-by :items build-elements :li
                    second-list $ memo-value-by :items build-elements :li
                  assert-type first-el respo.schema/Element
                  assert-type second-el respo.schema/Element
                  assert-type first-list $ List respo.schema/Element
                  assert-type second-list $ List respo.schema/Element
                  assert |same-element-hit-reuses-identity $ identical? first-el second-el
                  assert |same-list-hit-reuses-identity $ identical? first-list second-list
                  assert= :div $ :name second-el
                  assert= 1 $ count second-list
                  assert= 3 @calls
                finish-memo-frame!
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |memo-failure) (:name |propagates-callback-trap)
              :code $ quote $ let
                  bad $ fn ()
                    fn-type $ Fn $ -> Number
                    raise |memo-failure
                reset-component-caches!
                begin-memo-frame!
                memo-value-by :bad bad
              :tags $ #{} :unit
        'memo-value-with-args $ %{} 'CodeEntry
          :code $ quote $ defn memo-value-with-args (key f args compute)
            let
                raw $ if
                  or (js-nullish? key) (not @*memo-frame-active?)
                  call-value f compute
                  let
                      cache-key $ MemoCacheKey :callback
                        any:box $ unsafe-coerce f $ Fn (-> Unit)
                        , :key $ respo.schema/state-value key
                    record-memo-child! cache-key
                    let
                        frame-entry-option $ memo-frame-get cache-key
                        entry-option $ match frame-entry-option
                          (:none) (memo-committed-get cache-key)
                          (:some entry) (Some entry)
                        hit? $ match entry-option
                          (:none) false
                          (:some entry)
                            &= args $ memo-entry-args entry
                        resolved-entry $ if hit?
                          match entry-option
                            (:none) (raise |missing-memo-entry)
                            (:some entry) entry
                          compute-memo-entry f args compute
                      memo-frame-put! cache-key resolved-entry
                      if hit?
                        do (retain-memo-children! resolved-entry) &unit
                        , &unit
                      memo-entry-value resolved-entry
              unsafe-coerce raw Value
          :schema $ quote $ Fn KeyInput FnInput (List respo.schema/StateValue)
            Fn (-> Value) (:features :erased-cache :js-ffi :state)
            -> Value
            :generics KeyInput FnInput Value
            :features :erased-cache :js-ffi :state
            :open :decode
        'new-js-memo-bucket-map! $ %{} 'CodeEntry
          :code $ quote $ defn new-js-memo-bucket-map! ()
            unsafe-coerce (calcit.js/new js/Map) respo.memo/JsMemoBucketMap
          :schema $ quote $ Fn (-> JsMemoBucketMap) (:features :js-ffi)
          :tags $ #{} :internal
        'new-js-memo-callback-map! $ %{} 'CodeEntry
          :code $ quote $ defn new-js-memo-callback-map! ()
            unsafe-coerce (calcit.js/new js/Map) respo.memo/JsMemoCallbackMap
          :schema $ quote $ Fn (-> JsMemoCallbackMap) (:features :js-ffi)
          :tags $ #{} :internal
        'next-data-key! $ %{} 'CodeEntry
          :doc "|Internal monotonic render token. Never reset or reuse IDs while DOM nodes may still exist; fail before integer precision can repeat a token."
          :code $ quote $ defn next-data-key! ()
            when (>= @*data-key-counter 9007199254740991) (raise |[Respo/data-list->]-data-key-counter-exhausted)
            swap! *data-key-counter inc
            str |respo-data: @*data-key-counter
          :schema $ quote $ Fn (-> String) (:features :state)
          :tags $ #{} :internal
        'record-memo-child! $ %{} 'CodeEntry (:doc "|内部依赖记录器，将带 key 的 memo 调用加入当前最内层正在计算的回调依赖中。")
          :code $ quote $ defn record-memo-child! (cache-key)
            when
              not $ empty? @*memo-dependency-stack
              let
                  index $ dec $ count @*memo-dependency-stack
                when-let
                  children $ .get @*memo-dependency-stack index
                  reset! *memo-dependency-stack $ .assoc @*memo-dependency-stack index $ conj children cache-key
            , &unit
          :schema $ quote $ Fn MemoCacheKey (-> Unit) (:features :state)
          :tags $ #{} :internal
        'reset-component-caches! $ %{} 'CodeEntry
          :code $ quote $ defn reset-component-caches! ()
            if
              &= (&get-calcit-backend) :js
              js-memo-reset-caches!
              do
                reset! *component-caches $ {}
                reset! *frame-component-caches $ {}
                , &unit
            reset! *component-cache-count 0
            reset! *frame-component-cache-count 0
            reset! *memo-frame-active? false
            reset! *memo-dependency-stack $ []
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
          :tests $ [] $ %{} 'TestEntry (:name |unit-memo-lifecycle)
            :code $ quote $ let
                callback $ fn ()
                  fn-type $ Fn $ -> Number
                  , 1
                key $ MemoCacheKey :callback (any:box callback) :key :unit-contract
              assert= &unit $ reset-component-caches!
              assert= 0 $ component-cache-size
              assert= false @*memo-frame-active?
              assert= ([]) @*memo-dependency-stack
              assert= &unit $ record-memo-child! key
              assert= ([]) @*memo-dependency-stack
              assert= &unit $ begin-memo-frame!
              reset! *memo-dependency-stack $ [] $ []
              assert= &unit $ record-memo-child! key
              assert=
                [] $ [] key
                , @*memo-dependency-stack
              assert= &unit $ abort-memo-frame!
              assert= false @*memo-frame-active?
              assert= ([]) @*memo-dependency-stack
              assert= &unit $ begin-memo-frame!
              assert= &unit $ finish-memo-frame!
              assert= false @*memo-frame-active?
              assert= ([]) @*memo-dependency-stack
              assert= &unit $ reset-component-caches!
            :tags $ #{} :ref-write :unit
        'retain-memo-children! $ %{} 'CodeEntry
          :doc "|内部缓存命中依赖遍历。递归提升旧缓存中的子条目，优先保留当前帧已计算的条目；已访问 key 阻止共享路径和依赖环的重复处理。"
          :code $ quote $ defn retain-memo-children! (entry)
            &doseq
              child-key $ :children entry
              when
                not $ memo-frame-contains? child-key
                match (memo-committed-get child-key)
                  (:none) &unit
                  (:some child)
                    do (memo-frame-put! child-key child) (retain-memo-children! child)
          :schema $ quote $ Fn MemoEntry (-> Unit) (:features :state)
          :tags $ #{} :internal
        'with-memo-frame $ %{} 'CodeEntry
          :doc "|Build or render any result inside one managed memo frame. Commit only after the callback returns; abort on escaping errors. Nested calls reuse the active outer frame instead of resetting it. The synchronous callback uses `(:features :pass)` so its `:state` or `:io` effects are forwarded to the caller without forcing pure builders to declare `:io`."
          :code $ quote $ defn with-memo-frame (build)
            if @*memo-frame-active? (build)
              do (begin-memo-frame!)
                if
                  &= (&get-calcit-backend) :js
                  match
                    try-js $ build
                    (:ok value)
                      do (finish-memo-frame!) value
                    (:err error)
                      do (abort-memo-frame!) (raise error)
                  let
                      value $ build
                    finish-memo-frame!
                    , value
          :schema $ quote $ Fn
            Fn (-> Value) (:features :pass)
            -> Value
            :generics Value
            :features :js-ffi :state
          :tests $ []
            %{} 'TestEntry
              :name |nested-scopes-preserve-outer-keys-and-return-value
              :code $ quote $ let
                  output $ with-memo-frame $ fn ()
                    let
                        root-id $ data-key false
                        child-id $ with-memo-frame $ fn ()
                          data-key $ [] 1 2
                      assert= root-id $ data-key false
                      [] root-id child-id
                assert= 2 $ component-cache-size
                begin-memo-frame!
                assert=
                  .unwrap $ get output 1
                  data-key $ [] 1 2
                assert=
                  .unwrap $ get output 0
                  data-key false
                finish-memo-frame!
                reset-component-caches!
              :tags $ #{} :unit
            %{} 'TestEntry
              :name |forwards-state-and-io-effects-while-retaining-type
              :code $ quote $ let
                  *count $ ref 0
                  pure-run $ fn ()
                    fn-type $ Fn
                      -> $ Map Tag Number
                      :features :state
                    with-memo-frame $ fn ()
                      fn-type $ Fn
                        -> $ Map Tag Number
                        :features :state
                      swap! *count inc
                      {} $ :hits @*count
                  io-run $ fn ()
                    fn-type $ Fn (-> Number) (:features :io :state)
                    with-memo-frame $ fn ()
                      fn-type $ Fn (-> Number) (:features :io :state)
                      if false (println |unreachable) &unit
                      swap! *count inc
                      , @*count
                  m $ pure-run
                  n $ io-run
                assert-type m $ Map Tag Number
                assert-type n Number
                assert= (Some 1) (get m :hits)
                assert= 2 n
                reset-component-caches!
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.memo $ :require
          respo.util.detect :refer $ component?
    'respo.render.diff $ %{} 'FileEntry
      :defs $ {}
        'append-key-bucket! $ %{} 'CodeEntry
          :doc "|Append a typed Number index to a native Array bucket in the private JS Map, preserving representative order. The host operation explicitly returns undefined/Calcit Unit."
          :code $ quote $ defn append-key-bucket! (buckets key-hash index) (raise |JS-only-key-bucket-write)
          :ffi $ {} (:target :browser)
            :js $ {} $ :inline "|(buckets, keyHash, index) => { const positions = buckets.get(keyHash); if (positions === undefined) buckets.set(keyHash, [index]); else positions.push(index); }"
          :schema $ quote $ Fn JsObject Number Number (-> Unit) (:features :js-ffi)
          :tags $ #{} :internal
        'collect-event-refreshing $ %{} 'CodeEntry
          :doc "|Reattach live events with the current virtual and DOM coordinates after a component/element switch. Traverses shared descendants even when the normal diff skips identical subtrees. Ordinary diffing still handles removed events and lifecycle changes."
          :code $ quote $ defn collect-event-refreshing (collect! coord n-coord tree)
            if
              or (component? tree) (element? tree)
              collect-event-refreshing-node collect! coord n-coord $ respo.util.detect/as-render-node tree
              , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/NodeValue (-> Unit)
          :tests $ [] $ %{} 'TestEntry (:name |skips-nil-children-and-handlers)
            :code $ quote $ let
                ops $ do
                  reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                  , respo.schema/*test-patches
                collect! $ fn (op)
                  fn-type $ Fn DomPatch $ -> Unit
                  respo.core/append-dynamic! ops op
                leaf $ respo.schema/Element :name :span :coord None :attrs ([]) :style ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :children ([]) :event $ {}
                    :click $ fn (_event _d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      , &unit
                    :focus $ assert-type
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish respo.schema/EventHandler
                            :features :js-ffi
                          , nil
                      JsNullish respo.schema/EventHandler
                wrapped $ respo.schema/Component :name :inner :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node leaf)
                root $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :event ({}) :children $ [] (respo.schema/ChildPair :key :empty :node None) (respo.util.detect/make-child-pair :live wrapped)
              collect-event-refreshing collect! ([] :app) ([]) root
              assert=
                [] $ DomPatch :set-event ([] :app :live :inner) ([] 0) :click
                , @ops
            :tags $ #{} :unit
        'collect-event-refreshing-node $ %{} 'CodeEntry
          :code $ quote $ defn collect-event-refreshing-node (collect! coord n-coord tree)
            match tree
              (:component tree)
                match (:tree tree)
                  (:none) &unit
                  (:some child-tree)
                    collect-event-refreshing-node collect!
                      append coord $ :name tree
                      , n-coord child-tree
              (:element tree)
                do
                  &doseq
                    event-name $ present-event-keys $ :event tree
                    collect! $ DomPatch :set-event coord n-coord event-name
                  loop
                      children $ :children tree
                      idx 0
                    fn-type $ Fn (List respo.schema/ChildPair) Number $ -> Unit
                    match (destruct-list children)
                      (:none) &unit
                      (:some pair rest-children)
                        let
                            k $ :key pair
                          match (:node pair)
                            (:some child-node)
                              do
                                collect-event-refreshing-node collect! (append coord k) (append n-coord idx) child-node
                                recur rest-children $ inc idx
                            (:none) (recur rest-children idx)
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/RenderNode (-> Unit)
          :tests $ [] $ %{} 'TestEntry (:name |mixed-render-path)
            :code $ quote $ let
                ops $ do
                  reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                  , respo.schema/*test-patches
                collect! $ fn (op)
                  fn-type $ Fn DomPatch $ -> Unit
                  reset! ops $ append @ops op
                  , &unit
                leaf $ respo.schema/Element :name :span :coord None :attrs ([]) :style ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :children ([]) :event $ {}
                    :click $ fn (_event _d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      , &unit
                    :focus $ assert-type
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish respo.schema/EventHandler
                            :features :js-ffi
                          , nil
                      JsNullish respo.schema/EventHandler
                wrapped $ respo.schema/Component :name :inner :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node leaf)
                root $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :event ({}) :children $ [] (respo.schema/ChildPair :key :empty :node None) (respo.util.detect/make-child-pair |task wrapped) (respo.util.detect/make-child-pair 7 leaf)
              assert= &unit $ collect-event-refreshing-node collect! ([] :app 3) ([]) (respo.util.detect/as-render-node root)
              assert=
                []
                  DomPatch :set-event ([] :app 3 |task :inner) ([] 0) :click
                  DomPatch :set-event ([] :app 3 7) ([] 1) :click
                , @ops
            :tags $ #{} :unit
        'detect-keys-dup $ %{} 'CodeEntry
          :doc "|Checks for duplicate keys in a list of children. Useful for development mode warnings."
          :code $ quote $ defn detect-keys-dup (child-keys)
            match (first-duplicate-key child-keys)
              (:none) false
              (:some key)
                do (eprintln "|duplicated key" key) true
          :schema $ quote $ Fn (List respo.schema/CoordKey) (-> Bool) (:features :io)
        'find-children-diffs $ %{} 'CodeEntry
          :doc "|Reconcile whole keyed lists with common prefix/suffix trimming and an LIS over retained source positions. Update retained children before structural edits; remove missing nodes in descending order, append new nodes, and then move from right to left using stable node snapshots. Moves preserve DOM identity and component mount/unmount lifecycle."
          :code $ quote $ defn find-children-diffs (collect! coord n-coord index old-pairs-input new-pairs-input)
            let
                old-children $ filter old-pairs-input $ fn (pair)
                  (:node pair) .some?
                new-children $ filter new-pairs-input $ fn (pair)
                  (:node pair) .some?
              if
                =
                  map old-children $ fn (pair) (:key pair)
                  map new-children $ fn (pair) (:key pair)
                loop
                    old-pairs old-children
                    new-pairs new-children
                    position index
                  fn-type $ Fn (List respo.schema/ChildPair) (List respo.schema/ChildPair) Number $ -> Unit
                  match (destruct-list old-pairs)
                    (:none) &unit
                    (:some old-pair rest-old)
                      let
                          new-pair $ &list:nth new-pairs 0
                          key $ :key old-pair
                        find-render-node-diffs collect! (append coord key) (append n-coord position) (:node old-pair) (:node new-pair)
                        recur rest-old (&list:rest new-pairs) (inc position)
                match
                  keyed-rotation
                    map old-children $ fn (pair) (:key pair)
                    map new-children $ fn (pair) (:key pair)
                  (:none)
                    let
                        full-old-keys $ map old-children $ fn (pair) (:key pair)
                        full-new-keys $ map new-children $ fn (pair) (:key pair)
                        boundaries $ keyed-boundaries full-old-keys full-new-keys
                        prefix $ &list:nth boundaries 0
                        suffix $ &list:nth boundaries 1
                        middle-old-children $ slice old-children prefix $ Some
                          - (count old-children) suffix
                        middle-new-children $ slice new-children prefix $ Some
                          - (count new-children) suffix
                        suffix-keys $ slice full-old-keys $ - (count full-old-keys) suffix
                        index-offset $ + index prefix
                      &doseq
                        position $ range prefix
                        find-render-node-diffs collect!
                          append coord $ &list:nth full-old-keys position
                          append n-coord $ + index position
                          :node $ &list:nth old-children position
                          :node $ &list:nth new-children position
                      &doseq
                        position $ range suffix
                        let
                            old-position $ +
                              - (count old-children) suffix
                              , position
                            new-position $ +
                              - (count new-children) suffix
                              , position
                          find-render-node-diffs collect!
                            append coord $ &list:nth full-old-keys old-position
                            append n-coord $ + index old-position
                            :node $ &list:nth old-children old-position
                            :node $ &list:nth new-children new-position
                      let
                          old-keys $ map middle-old-children $ fn (pair) (:key pair)
                          new-keys $ map middle-new-children $ fn (pair) (:key pair)
                          old-index $ keyed-index old-keys
                          new-index $ keyed-index new-keys
                          retained-keys $ filter old-keys $ fn (key) (contains? new-index key)
                          added-keys $ filter new-keys $ fn (key)
                            not $ contains? old-index key
                          source-index $ keyed-index $ concat (concat retained-keys suffix-keys) added-keys
                          source-order $ map new-keys $ fn (key)
                            match (calcit.core/get source-index key)
                              (:some pos) pos
                              (:none) (raise "|[Respo/diff] missing keyed source position")
                          kept $ lis-values $ if (> suffix 0)
                            filter source-order $ fn (value)
                              < value $ count retained-keys
                            , source-order
                        &doseq (key retained-keys)
                          let
                              old-position $ match (calcit.core/get old-index key)
                                (:some pos) pos
                                (:none)
                                  raise "|[Respo/diff] missing retained old keyed position"
                              new-position $ match (calcit.core/get new-index key)
                                (:some pos) pos
                                (:none)
                                  raise "|[Respo/diff] missing retained new keyed position"
                            find-render-node-diffs collect! (append coord key)
                              append n-coord $ + index-offset old-position
                              :node $ &list:nth middle-old-children old-position
                              :node $ &list:nth middle-new-children new-position
                        &doseq
                          key $ reverse old-keys
                          when-not (contains? new-index key)
                            when-let
                              old-position $ calcit.core/get old-index key
                              when-let
                                child $ :node $ &list:nth middle-old-children old-position
                                let
                                    child-n-coord $ append n-coord $ + index-offset old-position
                                  respo.render.effect/collect-unmounting-node collect! (append coord key) child-n-coord child true
                                  collect! $ DomPatch :rm-element (append coord key) child-n-coord
                        &doseq (key added-keys)
                          when-let
                            new-position $ calcit.core/get new-index key
                            when-let
                              child $ :node $ &list:nth middle-new-children new-position
                              let
                                  child-coord $ append coord key
                                collect! $ DomPatch :append-element child-coord n-coord $ respo.util.detect/render-node-value child
                        loop
                            remaining $ reverse source-order
                            anchor $ if (> suffix 0)
                              Some $ count retained-keys
                              , None
                          fn-type $ Fn (List Number) (Option Number) (-> Unit)
                          match (destruct-list remaining)
                            (:none) &unit
                            (:some source rest-sources)
                              do
                                when-not (contains? kept source)
                                  collect! $ DomPatch :move-element n-coord (+ index-offset source)
                                    anchor .map $ fn (position) (+ index-offset position)
                                recur rest-sources $ Some source
                        &doseq (key added-keys)
                          when-let
                            new-position $ calcit.core/get new-index key
                            when-let
                              child $ :node $ &list:nth middle-new-children new-position
                              let
                                  child-coord $ append coord key
                                respo.render.effect/collect-mounting-node collect! child-coord
                                  append n-coord $ + index-offset new-position
                                  , child true
                  (:some offset)
                    let
                        size $ count old-children
                        sources $ concat (range offset size) (range offset)
                        kept $ .to-set $ if
                          > (- size offset) offset
                          range offset size
                          range offset
                      &doseq
                        position $ range size
                        let
                            old-pair $ &list:nth old-children position
                            new-position $ if (< position offset)
                              + position $ - size offset
                              - position offset
                            new-pair $ &list:nth new-children new-position
                          find-render-node-diffs collect!
                            append coord $ :key old-pair
                            append n-coord $ + index position
                            :node old-pair
                            :node new-pair
                      loop
                          remaining $ reverse sources
                          anchor $ assert-type None $ Option Number
                        fn-type $ Fn (List Number) (Option Number) (-> Unit)
                        match (destruct-list remaining)
                          (:none) &unit
                          (:some source rest-sources)
                            do
                              when-not (contains? kept source)
                                collect! $ DomPatch :move-element n-coord (+ index source)
                                  anchor .map $ fn (position) (+ index position)
                              recur rest-sources $ Some source
            , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , Number (List respo.schema/ChildPair) (List respo.schema/ChildPair) (-> Unit) (:features :io :js-ffi)
          :tests $ []
            %{} 'TestEntry (:name |accepts-list-map-representation-transitions)
              :code $ quote $ let
                  child $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  effects $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (effect)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! effects effect
                  child-list $ [] $ respo.util.detect/make-child-pair :a child
                  same-child-list $ [] $ respo.util.detect/make-child-pair :a child
                find-children-diffs collect! ([]) ([]) 0 child-list same-child-list
                assert |equivalent-keyed-lists-have-no-diff $ empty? @effects
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-dom-coordinates-dense-through-none)
              :code $ quote $ let
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  leaf $ respo.core/span $ {}
                  old-children $ [] (respo.schema/ChildPair :key :empty :node None) (respo.util.detect/make-child-pair :live leaf)
                  new-children $ [] (respo.util.detect/make-child-pair :empty leaf) (respo.schema/ChildPair :key :live :node None)
                find-children-diffs
                  fn (op) (swap! ops append op) &unit
                  [] :parent
                  []
                  , 0 old-children new-children
                assert=
                  []
                    DomPatch :rm-element ([] :parent :live) ([] 0)
                    DomPatch :append-element ([] :parent :empty) ([]) leaf
                  deref ops
              :tags $ #{} :unit
        'find-element-diffs $ %{} 'CodeEntry
          :doc "|Internal diff algorithm for comparing old and new virtual DOM trees.\n\nIt collects patch operations via `collect!`, handling components, plain elements, styles, events, keyed children, and effect lifecycle transitions."
          :code $ quote $ defn find-element-diffs (collect! coord n-coord old-tree new-tree)
            let
                to-node-option $ fn (tree)
                  fn-type $ Fn Dynamic $ ->
                    Result (Option respo.schema/RenderNode) Unit
                  cond
                      nil? tree
                      assert-type
                        Result :ok $ assert-type None $ Option respo.schema/RenderNode
                        Result (Option respo.schema/RenderNode) Unit
                    (or (component? tree) (element? tree))
                      assert-type
                        Result :ok $ Some $ respo.util.detect/as-render-node tree
                        Result (Option respo.schema/RenderNode) Unit
                    true $ assert-type (Result :err &unit)
                      Result (Option respo.schema/RenderNode) Unit
              if (identical? old-tree new-tree) &unit $ match (to-node-option old-tree)
                (:ok old-opt)
                  match (to-node-option new-tree)
                    (:ok new-opt) (find-render-node-diffs collect! coord n-coord old-opt new-opt)
                    (:err _)
                      do (js/console.warn "|Diffing unknown params" old-tree new-tree) &unit
                (:err _)
                  do (js/console.warn "|Diffing unknown params" old-tree new-tree) &unit
            , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , Dynamic Dynamic (-> Unit) (:features :io :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |clears-old-ref-before-setting-new-ref)
              :code $ quote $ let
                  log $ ref $ assert-type ([])
                    List $ List Dynamic
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  old-ref! $ fn (target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    respo.core/append-dynamic! log $ [] :old target
                  new-ref! $ fn (target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    respo.core/append-dynamic! log $ [] :new target
                  old-element $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref old-ref!
                  new-element $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref new-ref!
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                find-element-diffs collect! ([]) ([]) old-element new-element
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :dom-node
                assert |both-ref-actions-run $ &= 2 $ count @log
                assert |old-ref-runs-first $ &=
                  [] :old $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  &list:nth @log 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |handles-component-element-boundaries-once)
              :code $ quote $ let
                  log $ ref $ assert-type ([])
                    List $ List Dynamic
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                  plain $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  inner $ .assoc plain :ref $ fn (target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    respo.core/append-dynamic! log $ [] :ref target
                  watch $ respo.schema/Effect :name :effect-watch :coord ([]) :args ([]) :method $ fn (_args params)
                    fn-type $ Fn (List respo.schema/StateValue) respo.schema/EffectParams $ -> Unit
                    let
                        action $ :action params
                        target $ :target params
                      if (&= action :mount)
                        respo.core/append-dynamic! log $ [] :setup target
                        if (&= action :unmount)
                          respo.core/append-dynamic! log $ [] :cleanup target
                          , &unit
                  wrapped $ respo.schema/Component :name :boundary :effects ([] watch) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node inner)
                find-element-diffs collect! ([]) ([]) plain wrapped
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :target
                assert |entering-wrapper-runs-two-actions $ &= 2 $ count @log
                reset! log $ []
                reset! ops $ []
                find-element-diffs collect! ([]) ([]) wrapped plain
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :target
                assert |leaving-wrapper-runs-two-actions $ &= 2 $ count @log
              :tags $ #{} :unit
            %{} 'TestEntry (:name |handles-none-component-tree-transitions)
              :code $ quote $ let
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                  inner $ respo.schema/Element :name :span :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  plain $ .assoc inner :name :div
                  empty-old $ respo.schema/Component :name :same :effects ([]) :listeners ([]) :tree None
                  empty-new $ respo.schema/Component :name :same :effects ([]) :listeners ([]) :tree None
                  rendered $ respo.schema/Component :name :same :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node inner)
                find-element-diffs collect! ([]) ([]) empty-old empty-new
                assert |none-to-none-does-not-touch-dom $ empty? @ops
                find-element-diffs collect! ([]) ([]) empty-old rendered
                find-element-diffs collect! ([]) ([]) rendered empty-new
                find-element-diffs collect! ([]) ([]) empty-old plain
                find-element-diffs collect! ([]) ([]) plain empty-new
                assert |all-four-transitions-produce-patches $ = 4 $ count @ops
              :tags $ #{} :unit
            %{} 'TestEntry (:name |identical-tree-produces-no-patches)
              :code $ quote $ let
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                  tree $ respo.schema/Element :name :div :coord None :attrs
                    [] $ [] :inner-text |same
                    , :style ([]) :event ({}) :children ([]) :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
                find-element-diffs collect! ([]) ([]) tree tree
                assert |identical-tree-emits-no-dom-mutation $ empty? @ops
              :tags $ #{} :unit
        'find-props-diffs $ %{} 'CodeEntry
          :doc "|Compares old and new sorted property lists to identify additions, removals, and updates."
          :code $ quote $ defn find-props-diffs (collect! coord n-coord old-props new-props)
            let
                was-empty? $ empty? old-props
                now-empty? $ empty? new-props
              cond
                  and was-empty? now-empty?
                  , &unit
                (and was-empty? (not now-empty?))
                  let
                      new-pair $ respo.util.list/first-pair new-props
                      new-k $ &list:nth new-pair 0
                      new-v $ &list:nth new-pair 1
                    collect! $ DomPatch :add-prop coord n-coord new-k new-v
                    recur collect! coord n-coord old-props $ &list:rest new-props
                (and (not was-empty?) now-empty?)
                  let
                      old-pair $ respo.util.list/first-pair old-props
                      old-k $ &list:nth old-pair 0
                    collect! $ DomPatch :rm-prop coord n-coord old-k
                    recur collect! coord n-coord (&list:rest old-props) new-props
                true $ let
                    old-pair $ respo.util.list/first-pair old-props
                    new-pair $ respo.util.list/first-pair new-props
                    old-k $ &list:nth old-pair 0
                    old-v $ &list:nth old-pair 1
                    new-k $ &list:nth new-pair 0
                    new-v $ &list:nth new-pair 1
                    old-follows $ &list:rest old-props
                    new-follows $ &list:rest new-props
                  match (&compare old-k new-k)
                    -1 $ do
                      collect! $ DomPatch :rm-prop coord n-coord old-k
                      recur collect! coord n-coord old-follows new-props
                    1 $ do
                      collect! $ DomPatch :add-prop coord n-coord new-k new-v
                      recur collect! coord n-coord old-props new-follows
                    0 $ do
                      if
                        not $ &= old-v new-v
                        collect! $ DomPatch :replace-prop coord n-coord new-k new-v
                      recur collect! coord n-coord old-follows new-follows
                    _ $ &let
                      _logged $ eprintln |[Respo]-unknown-compare-result-for-props-keys
                      , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            List $ Tuple Tag respo.schema/AttrValue
            List $ Tuple Tag respo.schema/AttrValue
            -> Unit
            :features :io
          :tests $ [] $ %{} 'TestEntry (:name |reports-property-changes)
            :code $ quote $ let
                effects $ do
                  reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                  , respo.schema/*test-patches
                collect! $ fn (effect)
                  fn-type $ Fn DomPatch $ -> Unit
                  respo.core/append-dynamic! effects effect
              find-props-diffs collect! ([]) ([])
                [] $ [] :class-name |old
                [] $ [] :class-name |new
              assert |one-replacement-is-produced $ = 1 $ count @effects
            :tags $ #{} :unit
        'find-render-node-diffs $ %{} 'CodeEntry
          :code $ quote $ defn find-render-node-diffs (collect! coord n-coord old-option new-option)
            match old-option
              (:none)
                match new-option
                  (:none) &unit
                  (:some new-node)
                    do
                      collect! $ DomPatch :add-element coord n-coord $ respo.util.detect/render-node-value new-node
                      respo.render.effect/collect-mounting-node collect! coord n-coord new-node true
              (:some old-node)
                match new-option
                  (:none)
                    do (respo.render.effect/collect-unmounting-node collect! coord n-coord old-node true)
                      collect! $ DomPatch :rm-element coord n-coord
                  (:some new-node)
                    match old-node
                      (:component old-tree)
                        match new-node
                          (:component new-tree)
                            if (identical? old-tree new-tree) &unit $ let
                                next-coord $ append coord $ :name new-tree
                              if
                                = (:name old-tree) (:name new-tree)
                                do (collect-updating collect! :before-update coord n-coord old-tree new-tree)
                                  find-render-node-diffs collect! next-coord n-coord (:tree old-tree) (:tree new-tree)
                                  collect-updating collect! :update coord n-coord old-tree new-tree
                                do (respo.render.effect/collect-unmounting-node collect! coord n-coord old-node true)
                                  collect! $ DomPatch :replace-element coord n-coord new-tree
                                  respo.render.effect/collect-mounting-node collect! coord n-coord new-node true
                          (:element new-tree)
                            do (collect-own-unmounting collect! coord n-coord old-tree true)
                              match (:tree old-tree)
                                (:none)
                                  find-render-node-diffs collect! coord n-coord None $ Some new-node
                                (:some old-child-tree)
                                  do
                                    find-render-node-diffs collect! coord n-coord (Some old-child-tree) (Some new-node)
                                    collect-event-refreshing-node collect! coord n-coord new-node
                      (:element old-tree)
                        match new-node
                          (:component new-tree)
                            let
                                new-coord $ append coord $ :name new-tree
                              match (:tree new-tree)
                                (:none)
                                  find-render-node-diffs collect! new-coord n-coord (Some old-node) None
                                (:some new-child-tree)
                                  do
                                    find-render-node-diffs collect! new-coord n-coord (Some old-node) (Some new-child-tree)
                                    collect-event-refreshing-node collect! new-coord n-coord new-child-tree
                              collect-own-mounting collect! coord n-coord new-tree true
                          (:element new-tree)
                            if (identical? old-tree new-tree) &unit $ let
                                legacy-nil $ dom/option->js-nullish $ assert-type None (Option dom/DomElement)
                              if
                                not= (:name old-tree) (:name new-tree)
                                do (respo.render.effect/collect-unmounting-node collect! coord n-coord old-node true)
                                  collect! $ DomPatch :replace-element coord n-coord new-tree
                                  respo.render.effect/collect-mounting-node collect! coord n-coord new-node true
                                let
                                    old-children $ :children old-tree
                                    new-children $ :children new-tree
                                    children-first? $ and (empty? new-children) (owns-inner-content? new-tree)
                                  when dev?
                                    when
                                      and
                                        not $ empty? new-children
                                        owns-inner-content? new-tree
                                      js/console.warn $ str "|[Respo] <" (:name new-tree) "|> at " (respo.schema/format-coord coord) "| sets :inner-text/:innerHTML while also rendering " (count new-children) "| children; this overwrites child DOM nodes and will cause DOM patch mismatches."
                                    match
                                      first-duplicate-key $ map new-children $ fn (entry) (:key entry)
                                      (:none) &unit
                                      (:some dup-key)
                                        do
                                          js/console.error
                                            str "|[Respo] duplicate child key " (to-lispy-string dup-key) "| in <" (:name new-tree) "|> at " $ respo.schema/format-coord coord
                                            , new-tree
                                          , &unit
                                  when children-first? $ find-children-diffs collect! coord n-coord 0 old-children new-children
                                  find-props-diffs collect! coord n-coord (:attrs old-tree) (:attrs new-tree)
                                  let
                                      old-ref-option $ :ref old-tree
                                      new-ref-option $ :ref new-tree
                                    when
                                      and
                                        not $ and (js-nullish? old-ref-option) (js-nullish? new-ref-option)
                                        not $ identical? old-ref-option new-ref-option
                                      when (js-present? old-ref-option)
                                        let
                                            checked-old-ref old-ref-option
                                          collect! $ DomPatch :effect-before-update coord n-coord $ fn (_target) (checked-old-ref legacy-nil) &unit
                                      when (js-present? new-ref-option)
                                        let
                                            checked-new-ref new-ref-option
                                          collect! $ DomPatch :effect-update coord n-coord $ fn (target) (checked-new-ref target) &unit
                                  let
                                      old-style $ :style old-tree
                                      new-style $ :style new-tree
                                    if (not= old-style new-style) (find-style-diffs collect! coord n-coord old-style new-style)
                                  let
                                      old-events $ present-event-keys $ :event old-tree
                                      new-events $ present-event-keys $ :event new-tree
                                    when (not= old-events new-events)
                                      let
                                          added-events $ difference new-events old-events
                                          removed-events $ difference old-events new-events
                                        &doseq (event-name added-events)
                                          collect! $ DomPatch :set-event coord n-coord event-name
                                        &doseq (event-name removed-events)
                                          collect! $ DomPatch :rm-event coord n-coord event-name
                                  when (not children-first?) (find-children-diffs collect! coord n-coord 0 old-children new-children)
            , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            Option respo.schema/RenderNode
            Option respo.schema/RenderNode
            -> Unit
            :features :io :js-ffi
        'find-style-diffs $ %{} 'CodeEntry
          :doc "|Compares two style maps and collects effects for additions, removals, or updates."
          :code $ quote $ defn find-style-diffs (collect! c-coord coord old-style new-style)
            let
                was-empty? $ empty? old-style
                now-empty? $ empty? new-style
              if (identical? old-style new-style) &unit $ cond
                  and was-empty? now-empty?
                  , &unit
                (and was-empty? (not now-empty?))
                  let
                      entry $ &list:nth new-style 0
                      k $ nth entry 0
                      v $ nth entry 1
                      follows $ &list:rest new-style
                    collect! $ DomPatch :add-style c-coord coord k v
                    recur collect! c-coord coord old-style follows
                (and (not was-empty?) now-empty?)
                  let
                      entry $ &list:nth old-style 0
                      k $ nth entry 0
                      follows $ &list:rest old-style
                    collect! $ DomPatch :rm-style c-coord coord k
                    recur collect! c-coord coord follows new-style
                true $ let
                    old-entry $ &list:nth old-style 0
                    new-entry $ &list:nth new-style 0
                    old-k $ nth old-entry 0
                    old-v $ nth old-entry 1
                    new-k $ nth new-entry 0
                    new-v $ nth new-entry 1
                    old-follows $ &list:rest old-style
                    new-follows $ &list:rest new-style
                  match (&compare old-k new-k)
                    -1 $ do
                      collect! $ DomPatch :rm-style c-coord coord old-k
                      recur collect! c-coord coord old-follows new-style
                    1 $ do
                      collect! $ DomPatch :add-style c-coord coord new-k new-v
                      recur collect! c-coord coord old-style new-follows
                    0 $ do
                      if
                        not $ identical? old-v new-v
                        collect! $ DomPatch :replace-style c-coord coord new-k new-v
                      recur collect! c-coord coord old-follows new-follows
                    _ $ &let
                      _logged $ eprintln |[Respo]-unknown-compare-result-for-style-keys
                      , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            List $ Tuple respo.schema/StyleKey respo.schema/CssValue
            List $ Tuple respo.schema/StyleKey respo.schema/CssValue
            -> Unit
            :features :io
        'first-duplicate-key $ %{} 'CodeEntry
          :doc "|Find the first original key which occurs more than once, retaining deep Calcit equality and warning selection. Native evaluation uses hash sets; JavaScript uses hash-indexed buckets backed by native Map, with equality checks for collisions. Expected linear work in the number of keys, excluding key hashing/comparison costs and adversarial collisions."
          :code $ quote $ defn first-duplicate-key (child-keys)
            if
              = :js $ &get-calcit-backend
              first-duplicate-key-js child-keys
              first-duplicate-key-native child-keys
          :schema $ quote $ Fn (List K)
            -> $ Option K
            :generics K
            :features :js-ffi
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |preserves-warning-order-and-deep-equality)
            :code $ quote $ do
              assert= None $ first-duplicate-key $ []
              assert= None $ first-duplicate-key $ [] :a
              assert= None $ first-duplicate-key $ [] :a :b :c
              assert= (Some :a)
                first-duplicate-key $ [] :a :b :b :a
              assert=
                Some $ [] 1 2
                first-duplicate-key $ [] ([] 1 2) ([] 3) ([] 1 2)
              assert=
                Some $ {} $ :id 1
                first-duplicate-key $ []
                  {} $ :id 1
                  {} $ :id 2
                  {} $ :id 1
            :tags $ #{} :unit
        'first-duplicate-key-js $ %{} 'CodeEntry
          :doc "|JavaScript hash-set adapter backed by native Map. Store representative input indices per Calcit hash, confirm equality inside collision buckets, and remember the earliest original duplicate index."
          :code $ quote $ defn first-duplicate-key-js (child-keys)
            let
                buckets $ calcit.js/new js/Map
                size $ count child-keys
              loop
                  cursor 0
                  duplicate-position $ assert-type None $ Option Number
                let
                    index $ assert-type cursor Number
                    first-position $ assert-type duplicate-position $ Option Number
                  if (= index size)
                    match first-position
                      (:none) None
                      (:some position)
                        Some $ &list:nth child-keys position
                    let
                        key $ &list:nth child-keys index
                        key-hash $ &hash key
                        previous $ let
                            value $ key-bucket-positions buckets key-hash
                          if (js-nullish? value) None $ Some $ decode-map-as (calcit.js/to-calcit-data value) (List Number)
                        matched $ match previous
                          (:none) None
                          (:some positions) (index-of-equal-key child-keys positions key)
                        next-position $ match matched
                          (:none) first-position
                          (:some position)
                            match first-position
                              (:none) (Some position)
                              (:some first-index)
                                Some $ &min first-index position
                      match matched
                        (:some _) &unit
                        (:none) (append-key-bucket! buckets key-hash index)
                      recur (inc index) next-position
          :schema $ quote $ Fn (List K)
            -> $ Option K
            :generics K
            :features :js-ffi
          :tags $ #{} :internal
        'first-duplicate-key-native $ %{} 'CodeEntry
          :code $ quote $ defn first-duplicate-key-native (child-keys)
            let
                repeated $ loop
                    remaining child-keys
                    seen $ assert-type (#{}) (Set K)
                    duplicates $ assert-type (#{}) (Set K)
                  fn-type $ Fn (List K) (Set K) (Set K)
                    -> $ Set K
                  if (empty? remaining) duplicates $ let
                      key $ &list:nth remaining 0
                    recur (&list:rest remaining) (include seen key)
                      if (contains? seen key) (include duplicates key) duplicates
              if (empty? repeated) None $ loop
                  remaining child-keys
                fn-type $ Fn (List K)
                  -> $ Option K
                let
                    key $ &list:nth remaining 0
                  if (contains? repeated key) (Some key)
                    recur $ &list:rest remaining
          :schema $ quote $ Fn (List K)
            -> $ Option K
            :generics K
          :tags $ #{} :internal
          :tests $ []
            %{} 'TestEntry (:name |empty-and-distinct-keys)
              :code $ quote $ do
                assert= None $ first-duplicate-key-native $ []
                assert= None $ first-duplicate-key-native $ [] :a |a :b |b
              :tags $ #{} :unit
            %{} 'TestEntry (:name |earliest-repeated-original-key)
              :code $ quote $ assert= (Some :a)
                first-duplicate-key-native $ [] :a |a |b |b :a
              :tags $ #{} :unit
        'index-of-equal-key $ %{} 'CodeEntry
          :doc "|Compare the candidate against representative input keys inside one hash bucket. Hash collisions never imply equality."
          :code $ quote $ defn index-of-equal-key (child-keys positions key)
            loop
                remaining positions
              fn-type $ Fn (List Number)
                -> $ Option Number
              if (empty? remaining) None $ let
                  index $ &list:nth remaining 0
                if
                  &= key $ &list:nth child-keys index
                  Some index
                  recur $ &list:rest remaining
          :schema $ quote $ Fn (List K) (List Number) K
            -> $ Option Number
            :generics K
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |equal-key-index-keeps-bucket-order)
            :code $ quote $ do
              assert= (Some 2)
                index-of-equal-key ([] :a |a :a) ([] 1 2 0) :a
              assert= None $ index-of-equal-key ([] :a |a) ([] 0) |a
            :tags $ #{} :unit
        'key-bucket-positions $ %{} 'CodeEntry
          :doc "|Read a native Array of representative indices from the private, locally constructed JS Map. Absence remains JsNullish; the caller converts and validates the number list."
          :code $ quote $ defn key-bucket-positions (buckets key-hash) (raise |JS-only-key-bucket-read)
          :ffi $ {} (:target :browser)
            :js $ {} $ :inline "|(buckets, keyHash) => buckets.get(keyHash)"
          :schema $ quote $ Fn JsObject Number
            -> $ JsNullish JsObject
            :features :js-ffi
          :tags $ #{} :internal
        'keyed-boundaries $ %{} 'CodeEntry
          :code $ quote $ defn keyed-boundaries (old-keys new-keys)
            let
                old-size $ count old-keys
                new-size $ count new-keys
                shared-size $ &min old-size new-size
              loop
                  prefix 0
                if
                  and (< prefix shared-size)
                    =
                      &list:nth old-keys $ assert-type prefix Number
                      &list:nth new-keys $ assert-type prefix Number
                  recur $ inc prefix
                  loop
                      suffix 0
                    if
                      and
                        < suffix $ - shared-size prefix
                        =
                          &list:nth old-keys $ - (dec old-size) suffix
                          &list:nth new-keys $ - (dec new-size) suffix
                      recur $ inc suffix
                      [] prefix suffix
          :schema $ quote $ Fn (List K) (List K)
            -> $ List Number
            :generics K
            :where $ K Eq
        'keyed-index $ %{} 'CodeEntry
          :code $ quote $ defn keyed-index (input-keys)
            loop
                remaining input-keys
                index 0
                result $ {}
              fn-type $ Fn (List K) Number (Map K Number)
                -> $ Map K Number
              match (destruct-list remaining)
                (:none) result
                (:some key rest-keys)
                  recur rest-keys (inc index) (&map:assoc result key index)
          :schema $ quote $ Fn (List K)
            -> $ Map K Number
            :generics K
        'keyed-rotation $ %{} 'CodeEntry
          :code $ quote $ defn keyed-rotation (old-keys new-keys)
            if
              or (empty? new-keys)
                not= (count old-keys) (count new-keys)
              , None $ match
                find-index old-keys $ fn (key)
                  = key $ &list:nth new-keys 0
                (:none) None
                (:some offset)
                  if
                    = new-keys $ concat (slice old-keys offset) (take old-keys offset)
                    Some offset
                    , None
          :schema $ quote $ Fn (List K) (List K)
            -> $ Option Number
            :generics K
            :where $ K Eq
        'lis-lower-bound $ %{} 'CodeEntry
          :code $ quote $ defn lis-lower-bound (tails value)
            loop
                lo 0
                hi $ count tails
              if (< lo hi)
                let
                    mid $ floor $ / (+ lo hi) 2
                  if
                    < (&list:nth tails mid) value
                    recur (inc mid) hi
                    recur lo mid
                , lo
          :schema $ quote $ Fn (List Number) Number (-> Number)
        'lis-reconstruct $ %{} 'CodeEntry
          :code $ quote $ defn lis-reconstruct (values previous cursor)
            loop
                position cursor
                kept $ assert-type (#{}) (Set Number)
              fn-type $ Fn Number (Set Number)
                -> $ Set Number
              if (< position 0) kept $ match (nth values position)
                (:none) kept
                (:some val)
                  recur
                    .unwrap-or (nth previous position) -1
                    include kept val
          :schema $ quote $ Fn (List Number) (List Number) Number
            -> $ Set Number
        'lis-values $ %{} 'CodeEntry
          :code $ quote $ defn lis-values (values)
            loop
                remaining values
                index 0
                tails $ assert-type ([]) (List Number)
                positions $ assert-type ([]) (List Number)
                previous $ assert-type ([]) (List Number)
              fn-type $ Fn (List Number) Number (List Number) (List Number) (List Number)
                -> $ Set Number
              match (destruct-list remaining)
                (:none)
                  lis-reconstruct values previous $ .unwrap-or (last positions) -1
                (:some value rest-values)
                  let
                      slot $ lis-lower-bound tails value
                      predecessor $ if (= slot 0) -1 $ .unwrap-or
                        nth positions $ dec slot
                        , -1
                      new-tails $ if
                        = slot $ count tails
                        append tails value
                        .assoc tails slot value
                      new-positions $ if
                        = slot $ count positions
                        append positions index
                        .assoc positions slot index
                    recur rest-values (inc index) new-tails new-positions $ append previous predecessor
          :schema $ quote $ Fn (List Number)
            -> $ Set Number
          :tests $ [] $ %{} 'TestEntry (:name |increasing-and-reversed)
            :code $ quote $ do
              assert= (#{} 0 1 2)
                lis-values $ [] 0 1 2
              assert= (#{} 0)
                lis-values $ [] 2 1 0
              assert= (#{} 0 1 2)
                lis-values $ [] 3 0 1 2
              assert= (#{})
                lis-values $ []
            :tags $ #{} :unit
        'owns-inner-content? $ %{} 'CodeEntry
          :doc "|判断元素是否设置了非 nil 的 :innerHTML 或 :inner-text。这类属性会清空元素原有 DOM 子节点，diff 需要先移除旧子节点再写入内容。"
          :code $ quote $ defn owns-inner-content? (element)
            any? (:attrs element)
              fn (pair)
                and
                  contains? (#{} :innerHTML :inner-text) (&list:nth pair 0)
                  .ok? $ try-decode-map-as (&list:nth pair 1) respo.schema/AttrValue
          :schema $ quote $ Fn respo.schema/Element (-> Bool) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |detects-content-props)
            :code $ quote $ do
              assert= true $ owns-inner-content? $ respo.core/div
                {} (:class-name |a) (:innerHTML |<b>x</b>)
              assert= true $ owns-inner-content? $ respo.core/div
                {} $ :inner-text |
              assert= false $ owns-inner-content? $ respo.core/div
                {} $ :inner-text $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= false $ owns-inner-content? $ respo.core/div
                {} $ :title |t
            :tags $ #{} :unit
        'present-event-keys $ %{} 'CodeEntry
          :doc "|Returns the set of event tags whose handlers are currently present."
          :code $ quote $ defn present-event-keys (events)
            &map:fold-kv events (#{})
              fn (acc k v)
                if (js-present? v) (include acc k) acc
          :schema $ quote $ Fn
            Map Tag $ JsNullish respo.schema/EventHandler
            -> $ Set Tag
            :features :js-ffi
        'props-as-list $ %{} 'CodeEntry
          :code $ quote $ defn props-as-list (props)
            let
                raw-list $ match
                  try-decode-map-as props $ List Dynamic
                  (:ok _)
                    decode-map-as props $ List $ List Dynamic
                  (:err _)
                    match
                      try-decode-map-as props $ Map Dynamic Dynamic
                      (:ok m)
                        decode-map-as (&map:to-list m)
                          List $ List Dynamic
                      (:err _)
                        assert-type ([])
                          List $ List Dynamic
              map raw-list $ fn (pair) (map pair respo.schema/state-value)
          :schema $ quote $ Fn Dynamic
            -> $ List $ List respo.schema/StateValue
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |checks-open-props-list-shape)
              :code $ quote $ do
                assert=
                  [] $ [] :title |hello
                  props-as-list $ {} $ :title |hello
                assert= ([])
                  props-as-list $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-non-pair-list-entry)
              :code $ quote $ props-as-list ([] 42)
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.diff $ :require
          respo.util.format :refer $ purify-element
          respo.util.detect :refer $ component? element? component-name component-tree element-name element-attrs element-ref element-style element-event element-children
          respo.render.effect :refer $ collect-mounting collect-updating collect-unmounting collect-own-mounting collect-own-unmounting
          respo.util.list :refer $ val-of-first
          respo.schema :refer $ dev? DomPatch
          respo.dom :as dom
    'respo.render.dom $ %{} 'FileEntry
      :defs $ {}
        'make-element $ %{} 'CodeEntry
          :doc "|internal function to create a DOM element from a virtual element. handles properties, styles, events, and recursively creates child elements."
          :code $ quote $ defn make-element (virtual-element listener-builder coord svg-context)
            make-render-node-element (respo.util.detect/as-render-node virtual-element) listener-builder coord svg-context
          :schema $ quote $ Fn respo.schema/NodeValue
            Fn Tag $ -> $ Fn dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            , Bool (-> dom/DomElement) (:features :js-ffi :state)
        'make-render-node-element $ %{} 'CodeEntry
          :doc "|根据 RenderNode 变体递归创建 DOM，保留组件坐标、SVG 上下文、事件和子节点创建顺序。"
          :code $ quote $ defn make-render-node-element (node listener-builder coord svg-context)
            match node
              (:component component)
                match (:tree component)
                  (:none)
                    raise $ str "|[Respo] expected-component-tree-for-dom-element for component :" (:name component) "| at " $ respo.schema/format-coord
                      append coord $ :name component
                  (:some tree)
                    make-render-node-element tree listener-builder
                      append coord $ :name component
                      , svg-context
              (:element virtual-element)
                let
                    tag-name $ calcit.core/to-string $ :name virtual-element
                    svg? $ or (= tag-name |svg) svg-context
                    child-svg? $ and svg? $ not= tag-name |foreignObject
                    attrs $ :attrs virtual-element
                    style $ :style virtual-element
                    events $ :event virtual-element
                    children $ :children virtual-element
                    element $ narrow-element $ if svg? (browser/create-element-ns |http://www.w3.org/2000/svg tag-name) (browser/create-element tag-name)
                    child-elements $ foldl children
                      assert-type ([]) (List dom/DomElement)
                      fn (acc pair)
                        match (:node pair)
                          (:none) acc
                          (:some child)
                            append acc $ make-render-node-element child listener-builder
                              append coord $ :key pair
                              , child-svg?
                  each attrs $ fn (entry)
                    let
                        prop-str $ .to-string $ &list:nth entry 0
                        v $ &list:nth entry 1
                        present? $ .ok? $ try-decode-map-as v respo.schema/AttrValue
                      if (starts-with? prop-str |data-)
                        if present?
                          do
                            dom/set-dataset-prop!
                              browser/element-dataset $ host-element element
                              slice prop-str 5
                              , v
                            , &unit
                          do
                            calcit.js/js-delete
                              browser/element-dataset $ host-element element
                              slice prop-str 5
                            , &unit
                        if svg?
                          if present?
                            do
                              browser/element-set-attribute! (host-element element) (svg-attr-name prop-str) (respo.util.format/scalar-attribute-text v)
                              , &unit
                            , &unit
                          if (respo.util.format/webmcp-attr? prop-str)
                            if present? (set-webmcp-attr! element prop-str v) &unit
                            let
                                k $ dashed->camel prop-str
                              if present?
                                do (dom/set-dom-prop! element k v) &unit
                                , &unit
                      , &unit
                  each style $ fn (entry)
                    let
                        style-name $ respo.util.format/style-key-text $ nth entry 0
                        k $ dashed->camel style-name
                      dom/set-style-prop! element k $ respo.util.format/get-style-value (nth entry 1) k
                  &doseq
                    entry $ .to-list events
                    let
                        event-handler $ &list:nth entry 1
                      when (js-present? event-handler)
                        install-listener! element (&list:nth entry 0) listener-builder coord
                  each child-elements $ fn (child-element)
                    browser/append-child! (host-element element) (host-element child-element)
                  , element
          :schema $ quote $ Fn respo.schema/RenderNode
            Fn Tag $ -> $ Fn dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            , Bool (-> dom/DomElement) (:features :js-ffi :state) (:open :decode)
        'set-webmcp-attr! $ %{} 'CodeEntry
          :code $ quote $ defn set-webmcp-attr! (target prop-str prop-value)
            if (= prop-str |toolautosubmit)
              if (identical? true prop-value)
                do (target .set-attribute! |toolautosubmit |) &unit
                do (target .remove-attribute! |toolautosubmit) &unit
              if (js-present? prop-value)
                do
                  target .set-attribute! prop-str $ respo.util.format/scalar-attribute-text prop-value
                  , &unit
                do (target .remove-attribute! prop-str) &unit
          :schema $ quote $ Fn dom/DomElement String V (-> Unit) (:generics V) (:features :js-ffi)
        'style->string $ %{} 'CodeEntry
          :doc "|this functions is used inside DOM operations, inserting styles into a `<style>` element. to render to HTML, use `style->html` instead"
          :code $ quote $ defn style->string (raw-styles)
            match
              try-decode-map-as raw-styles $ List $ List Dynamic
              (:ok styles)
                loop
                    acc |
                    xs styles
                  if (empty? xs) acc $ let
                      entry $ respo.util.list/first-pair xs
                      k $ respo.util.list/pair-first entry
                    match (try-decode-map-as k Symbol)
                      (:ok _)
                        recur acc $ &list:rest xs
                      (:err _)
                        let
                            style-name $ match (try-decode-map-as k respo.schema/StyleKey)
                              (:ok key)
                                match key
                                  (Tag tag) (calcit.core/to-string tag)
                                  (String text) text
                              (:err _) (raise "|style->string expected a tag or string key")
                            v $ style-value-text (respo.util.list/pair-value entry) style-name
                          recur (str acc style-name |: v |;) (&list:rest xs)
              (:err _msg) (raise "|style->string expected a list of style pairs")
          :schema $ quote $ Fn Dynamic (-> String) (:features :js-ffi) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |formats-typed-keys-and-rejects-invalid-key)
              :code $ quote $ do
                assert= |color:red; $ style->string $ [] ([] :color :red)
                assert= |display:block; $ style->string $ [] ([] |display :block)
                assert= |line-height:4; $ style->string $ [] ([] :line-height 4)
                assert= |margin-top:4px; $ style->string $ [] ([] :margin-top 4)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |skips-symbol-style-keys)
              :code $ quote $ assert= |color:red;
                style->string $ [] ([] 'ignored 42) ([] :color :red)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|style->string expected a tag or string key") (:name |rejects-invalid-style-key)
              :code $ quote $ style->string
                [] $ [] 1 :red
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.dom $ :require
          respo.util.format :refer $ dashed->camel event->prop style-value-text svg-attr-name
          respo.util.detect :refer $ component? component-tree component-name element-name element-attrs element-style element-event element-children
          js-ffi.browser :as browser
          respo.ffi.browser :refer $ narrow-element host-element
          respo.render.events :refer $ install-listener!
          respo.dom :as dom
    'respo.render.effect $ %{} 'FileEntry
      :defs $ {}
        'collect-mounting $ %{} 'CodeEntry
          :doc "|internal function to collect mounting effects from component tree. recursively traverses the virtual DOM and collects effect:mount callbacks."
          :code $ quote $ defn collect-mounting (collect! coord n-coord tree at-place?)
            if
              or (component? tree) (element? tree)
              collect-mounting-node collect! coord n-coord (respo.util.detect/as-render-node tree) at-place?
              &let
                _warned $ js/console.warn |Unknown-entry-for-mounting: tree
                , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/NodeValue Bool (-> Unit) (:features :js-ffi)
          :tests $ []
            %{} 'TestEntry (:name |runs-ref-mount-and-unmount-lifecycle)
              :code $ quote $ let
                  log $ ref $ assert-type ([]) (List Dynamic)
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  ref! $ fn (target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    respo.core/append-dynamic! log target
                  element $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref ref!
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                collect-mounting collect! ([]) ([]) element false
                collect-unmounting collect! ([]) ([]) element false
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :dom-node
                assert |ref-receives-two-lifecycle-calls $ = 2 $ count @log
                assert |ref-receives-target-first $ &= :dom-node $ &list:nth @log 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-own-effects-for-none-component-tree)
              :code $ quote $ let
                  actions $ ref $ assert-type ([]) (List Dynamic)
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  effect $ respo.schema/Effect :name :watch :coord ([]) :args ([]) :method $ fn (_args params)
                    respo.core/append-dynamic! actions $ :action params
                  component $ respo.schema/Component :name :empty :effects ([] effect) :listeners ([]) :tree None
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                collect-mounting collect! ([]) ([]) component true
                collect-unmounting collect! ([]) ([]) component true
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :dom-node
                assert |own-effects-survive-none-tree $ &= ([] :mount :unmount) @actions
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-dom-indices-dense-through-empty-children)
              :code $ quote $ let
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  ref! $ fn (_target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    , &unit
                  leaf $ &struct:assoc
                    respo.core/span $ {}
                    , :ref ref!
                  parent $ &struct:assoc
                    respo.core/div $ {}
                    , :children $ [] (respo.schema/ChildPair :key :empty :node None) (respo.util.detect/make-child-pair |leaf leaf)
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                collect-mounting collect! ([]) ([]) parent false
                collect-unmounting collect! ([]) ([]) parent false
                assert= 2 $ count @ops
                match (&list:nth @ops 0)
                  (:effect-mount coord n-coord _run!)
                    do
                      assert= ([] |leaf) coord
                      assert= ([] 0) n-coord
                  _ $ raise |expected-mount
                match (&list:nth @ops 1)
                  (:effect-unmount coord n-coord _run!)
                    do
                      assert= ([] |leaf) coord
                      assert= ([] 0) n-coord
                  _ $ raise |expected-unmount
            %{} 'TestEntry (:name |keeps-root-at-place-flag-after-descending)
              :code $ quote $ let
                  flags $ ref $ assert-type ([]) (List Dynamic)
                  ops $ do
                    reset! respo.schema/*test-patches $ assert-type ([]) (List DomPatch)
                    , respo.schema/*test-patches
                  effect $ respo.schema/Effect :name :watch :coord ([]) :args ([]) :method $ fn (_args params)
                    respo.core/append-dynamic! flags $ :at-place? params
                  component $ respo.schema/Component :name :root :effects ([] effect) :listeners ([]) :tree $ Some
                    respo.util.detect/as-render-node $ respo.core/div $ {}
                  collect! $ fn (op)
                    fn-type $ Fn DomPatch $ -> Unit
                    respo.core/append-dynamic! ops op
                collect-mounting collect! ([]) ([]) component true
                respo.core/run-effect-ops! @ops $ respo.core/stub-dom-target :dom-node
                assert= ([] true) @flags
        'collect-mounting-node $ %{} 'CodeEntry
          :code $ quote $ defn collect-mounting-node (collect! coord n-coord node at-place?)
            match node
              (:component component-value)
                let
                    effects $ :effects component-value
                    next-coord $ append coord $ :name component-value
                  when
                    not $ empty? effects
                    &doseq (effect effects)
                      let
                          typed-effect effect
                          method $ :method typed-effect
                        collect! $ DomPatch :effect-mount next-coord n-coord $ fn (target)
                          method (:args typed-effect) (respo.schema/EffectParams :action :mount :target target :at-place? at-place?)
                  match (:tree component-value)
                    (:none) &unit
                    (:some child-tree) (collect-mounting-node collect! next-coord n-coord child-tree false)
              (:element tree)
                do
                  match
                    js-nullish->option $ :ref tree
                    (:none) &unit
                    (:some ref!)
                      collect! $ DomPatch :effect-mount coord n-coord $ fn (target) (ref! target) &unit
                  loop
                      children $ :children tree
                      idx 0
                    fn-type $ Fn (List respo.schema/ChildPair) Number $ -> Unit
                    match (destruct-list children)
                      (:none) &unit
                      (:some pair rest-children)
                        let
                            k $ :key pair
                          match (:node pair)
                            (:some child-node)
                              do
                                collect-mounting-node collect! (append coord k) (append n-coord idx) child-node false
                                recur rest-children $ inc idx
                            (:none) (recur rest-children idx)
            , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/RenderNode Bool (-> Unit) (:features :js-ffi)
        'collect-own-mounting $ %{} 'CodeEntry
          :code $ quote $ defn collect-own-mounting (collect! coord n-coord tree at-place?)
            when
              not $ component? tree
              raise |[Respo/collect-own-mounting]-expected-a-component
            let
                effects $ component-effects tree
                next-coord $ append coord $ component-name tree
              &doseq (effect effects)
                let
                    method $ :method effect
                  collect! $ DomPatch :effect-mount next-coord n-coord $ fn (target)
                    method (effect-args effect) (respo.schema/EffectParams :action :mount :target target :at-place? at-place?)
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/Component Bool (-> Unit)
          :tags $ #{} :internal
        'collect-own-unmounting $ %{} 'CodeEntry
          :code $ quote $ defn collect-own-unmounting (collect! coord n-coord tree at-place?)
            when
              not $ component? tree
              raise |[Respo/collect-own-unmounting]-expected-a-component
            let
                effects $ component-effects tree
                next-coord $ append coord $ component-name tree
              &doseq (effect effects)
                let
                    method $ :method effect
                  collect! $ DomPatch :effect-unmount next-coord n-coord $ fn (target)
                    method (effect-args effect) (respo.schema/EffectParams :action :unmount :target target :at-place? at-place?)
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/Component Bool (-> Unit)
          :tags $ #{} :internal
        'collect-unmounting $ %{} 'CodeEntry
          :doc "|internal function to collect unmounting effects from component tree. recursively traverses the virtual DOM and collects effect:unmount callbacks."
          :code $ quote $ defn collect-unmounting (collect! coord n-coord tree at-place?)
            if
              or (component? tree) (element? tree)
              collect-unmounting-node collect! coord n-coord (respo.util.detect/as-render-node tree) at-place?
              do (js/console.warn |Unknown-entry-for-unmounting: tree) &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/NodeValue Bool (-> Unit) (:features :js-ffi)
        'collect-unmounting-node $ %{} 'CodeEntry
          :code $ quote $ defn collect-unmounting-node (collect! coord n-coord node at-place?)
            match node
              (:component component-value)
                let
                    effects $ :effects component-value
                    new-coord $ append coord $ :name component-value
                  match (:tree component-value)
                    (:none) &unit
                    (:some child-tree) (collect-unmounting-node collect! new-coord n-coord child-tree false)
                  when
                    not $ empty? effects
                    &doseq (effect effects)
                      let
                          typed-effect effect
                          method $ :method typed-effect
                        collect! $ DomPatch :effect-unmount new-coord n-coord $ fn (target)
                          method (:args typed-effect) (respo.schema/EffectParams :action :unmount :target target :at-place? at-place?)
              (:element tree)
                do
                  loop
                      children $ :children tree
                      idx 0
                    fn-type $ Fn (List respo.schema/ChildPair) Number $ -> Unit
                    match (destruct-list children)
                      (:none) &unit
                      (:some pair rest-children)
                        let
                            k $ :key pair
                          match (:node pair)
                            (:some child-node)
                              do
                                collect-unmounting-node collect! (append coord k) (append n-coord idx) child-node false
                                recur rest-children $ inc idx
                            (:none) (recur rest-children idx)
                  match
                    js-nullish->option $ :ref tree
                    (:none) &unit
                    (:some ref!)
                      collect! $ DomPatch :effect-unmount coord n-coord $ fn (_target)
                        ref! $ dom/option->js-nullish $ assert-type None (Option dom/DomElement)
                        , &unit
            , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            List respo.schema/CoordKey
            List Number
            , respo.schema/RenderNode Bool (-> Unit) (:features :js-ffi)
        'collect-updating $ %{} 'CodeEntry
          :doc "|Compares effects between component updates and collects effect actions if arguments change."
          :code $ quote $ defn collect-updating (collect! action coord n-coord old-tree new-tree)
            when
              not $ component? new-tree
              raise |[Respo/collect-updating]-expected-the-new-tree-to-be-a-component
            let
                old-effects $ component-effects old-tree
                new-effects $ component-effects new-tree
                next-coord $ append coord $ component-name new-tree
                old-count $ count old-effects
                new-count $ count new-effects
                effect-count $ if (> old-count new-count) old-count new-count
              &doseq
                idx $ range effect-count
                let
                    old-effect-option $ nth old-effects idx
                    new-effect-option $ nth new-effects idx
                  if-let (old-effect old-effect-option)
                    do
                      if-let (new-effect new-effect-option)
                        do
                          if
                            = (effect-name old-effect) (effect-name new-effect)
                            when-not
                              =seq (effect-args new-effect) (effect-args old-effect)
                              let
                                  effect $ if (= action :before-update) old-effect new-effect
                                  method $ :method effect
                                collect! $ if (= :update action)
                                  DomPatch :effect-update next-coord n-coord $ fn (target)
                                    method (effect-args effect) (respo.schema/EffectParams :action action :target target :at-place? false)
                                  DomPatch :effect-before-update next-coord n-coord $ fn (target)
                                    method (effect-args effect) (respo.schema/EffectParams :action action :target target :at-place? false)
                            let
                                effect $ if (= action :before-update) old-effect new-effect
                                method $ :method effect
                                lifecycle-action $ if (= action :before-update) :unmount :mount
                              collect! $ if (= :update action)
                                DomPatch :effect-update next-coord n-coord $ fn (target)
                                  method (effect-args effect) (respo.schema/EffectParams :action lifecycle-action :target target :at-place? false)
                                DomPatch :effect-before-update next-coord n-coord $ fn (target)
                                  method (effect-args effect) (respo.schema/EffectParams :action lifecycle-action :target target :at-place? false)
                          , &unit
                        do
                          when (= action :before-update)
                            let
                                method $ :method old-effect
                              collect! $ DomPatch :effect-before-update next-coord n-coord $ fn (target)
                                method (effect-args old-effect) (respo.schema/EffectParams :action :unmount :target target :at-place? false)
                          , &unit
                      , &unit
                    do
                      when-let (new-effect new-effect-option)
                        when (= action :update)
                          let
                              method $ :method new-effect
                            collect! $ DomPatch :effect-update next-coord n-coord $ fn (target)
                              method (effect-args new-effect) (respo.schema/EffectParams :action :mount :target target :at-place? false)
                      , &unit
          :schema $ quote $ Fn
            Fn DomPatch $ -> Unit
            , Tag (List respo.schema/CoordKey) (List Number) respo.schema/Component respo.schema/Component (-> Unit)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.effect $ :require (respo.schema.op :as op)
          respo.util.detect :refer $ component? element? =seq as-component as-element as-effect component-name component-effects component-tree effect-name effect-method effect-args element-children element-ref
          respo.util.list :refer $ val-of-first
          respo.schema :refer $ DomPatch
          respo.dom :as dom
    'respo.render.events $ %{} 'FileEntry
      :defs $ {}
        '*event-config $ %{} 'CodeEntry
          :code $ quote $ defref *event-config default-config
          :schema $ quote $ Ref EventConfig
          :tags $ #{} :internal
        'default-config $ %{} 'CodeEntry
          :code $ quote $ def default-config
            EventConfig :stop-propagation? true :listener-mode $ ListenerMode :property
          :schema $ quote EventConfig
        'install-listener! $ %{} 'CodeEntry
          :doc "|Internal event installer shared by initial DOM creation and event patches. Captures the immutable mount configuration; independent mode replaces only the callback recorded on the node."
          :code $ quote $ defn install-listener! (target event-name listener-builder coord)
            let
                config @*event-config
                handler $ fn (event)
                  fn-type $ Fn DomEvent $ -> Unit
                  (listener-builder event-name) event coord
                  if (:stop-propagation? config)
                    do (.stop-propagation! event) &unit
                    , &unit
              match (:listener-mode config)
                (:property)
                  respo.dom/set-event-prop! target (event->prop event-name) handler
                (:add-event-listener)
                  do (remove-listener! target event-name)
                    let
                        listeners $ match (js-nullish->option target.:owned-event-listeners)
                          (:none)
                            assert-type ({})
                              Map Tag $ Fn DomEvent $ -> Unit
                          (:some listeners) listeners
                      calcit.js/set! target.:owned-event-listeners $ .assoc listeners event-name handler
                      .add-event-listener! target (calcit.core/to-string event-name) handler
                      , &unit
            , &unit
          :schema $ quote $ Fn DomElement Tag
            Fn Tag $ -> $ Fn DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            -> Unit
            :features :js-ffi :state
          :tags $ #{} :internal
        'remove-listener! $ %{} 'CodeEntry
          :doc "|Remove only the recorded independent Respo callback. Release the internal node field after its last callback is removed; user on* properties and other native listeners are untouched."
          :code $ quote $ defn remove-listener! (target event-name)
            match (js-nullish->option target.:owned-event-listeners)
              (:none) &unit
              (:some listeners)
                match (get listeners event-name)
                  (:none) &unit
                  (:some listener)
                    do
                      .remove-event-listener! target (calcit.core/to-string event-name) listener
                      let
                          remaining $ .dissoc listeners event-name
                        if (empty? remaining)
                          do (calcit.js/js-delete target |__respo_calcit_event_listeners) &unit
                          do (calcit.js/set! target.:owned-event-listeners remaining) &unit
            , &unit
          :schema $ quote $ Fn DomElement Tag (-> Unit) (:features :js-ffi)
          :tags $ #{} :internal
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.events $ :require
          respo.dom :refer $ DomElement DomEvent
          respo.util.format :refer $ event->prop
          respo.schema :refer $ ListenerMode EventConfig
    'respo.render.html $ %{} 'FileEntry
      :defs $ {}
        'boolean-attrs $ %{} 'CodeEntry
          :doc "|HTML boolean attributes: present means true, so SSR leaves them out when the value is false. Enumerated attributes such as draggable, spellcheck and contenteditable keep the text \"false\"."
          :code $ quote $ def boolean-attrs
            #{} |allowfullscreen |async |autofocus |autoplay |checked |controls |default |defer |disabled |formnovalidate |hidden |inert |ismap |itemscope |loop |multiple |muted |nomodule |novalidate |open |playsinline |readonly |required |reversed |selected |toolautosubmit
          :schema $ quote $ Set String
        'coerce-pairs $ %{} 'CodeEntry
          :code $ quote $ defn coerce-pairs (value) value
          :schema $ quote $ Fn Value (-> Value) (:generics Value)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-mixed-and-empty-pair-lists)
            :code $ quote $ let
                callback $ fn (value)
                  fn-type $ Fn Number $ -> Number
                  , value
                pairs $ [] ([] :id |probe) ([] :count 42) ([] :handler callback)
                  [] :missing $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                result $ coerce-pairs pairs
                empty-pairs $ []
              assert |same-pair-list $ identical? pairs result
              assert= pairs result
              assert |same-callback $ identical? callback $ &list:nth (&list:nth result 2) 1
              assert |same-empty-list $ identical? empty-pairs $ coerce-pairs empty-pairs
            :tags $ #{} :unit
        'element->string $ %{} 'CodeEntry (:doc "|which is actually `element->html`")
          :code $ quote $ defn element->string (element)
            let
                tag-name $ calcit.core/to-string $ element :name
                attrs $ foldl (element :attrs)
                  assert-type ({}) (Map Tag respo.schema/AttrValue)
                  fn (acc pair)
                    .assoc acc (&list:nth pair 0) (&list:nth pair 1)
                styles $ element :style
                children $ map (element :children)
                  fn (entry)
                    match (:node entry)
                      (:none) |
                      (:some node)
                        match node
                          (:element child) (element->string child)
                          (:component _) (raise |expected-purified-element)
                text-inside $ element-content (element :name) attrs children
                tailored-props $ &let
                  props $ .dissoc (.dissoc attrs :innerHTML) :inner-text
                  if (empty? styles) props $ .assoc props :style styles
                props-in-string $ props->html tailored-props
                opening-props $ if (blank? props-in-string) | $ str (char-from-code 32) props-in-string
              if (&set:includes? self-closing tag-name)
                str |< tag-name opening-props (char-from-code 32) |>
                str |< tag-name opening-props |> text-inside |</ tag-name |>
          :schema $ quote $ Fn respo.schema/Element (-> String) (:features :io)
          :tests $ []
            %{} 'TestEntry (:name |serializes-elements-and-escapes-values)
              :code $ quote $ do
                assert |plain-element $ = "|<div class=\"test\"></div>" $ element->string
                  respo.schema/Element :name :div :coord None :attrs
                    [] $ [] :class-name |test
                    , :style ([]) :event ({}) :children ([]) :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
                assert |textarea-content-is-escaped $ = "|<textarea value=\"a&#13;&#10;&quot;b&quot;\">a&#13;&#10;&quot;b&quot;</textarea>" $ element->string
                  respo.schema/Element :name :textarea :coord None :attrs
                    [] $ [] :value "|a\n\"b\""
                    , :style ([]) :event ({}) :children ([]) :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:name |serializes-nested-html-document)
              :code $ quote $ let
                  child $ respo.schema/Element :name :span :coord None :attrs
                    [] $ [] :inner-text |Demo
                    , :style ([]) :event ({}) :children ([]) :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
                  parent $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children
                    [] $ respo.util.detect/make-child-pair :child child
                    , :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
                assert |nested-document-is-serialized-in-child-order $ = |<div><span>Demo</span></div> $ element->string parent
              :tags $ #{} :unit
        'element-content $ %{} 'CodeEntry
          :code $ quote $ defn element-content (tag-name attrs children) &unit
            if (= tag-name :textarea)
              match (present-attr-option attrs :value)
                (:some value)
                  escape-html $ respo.util.format/scalar-attribute-text value
                (:none) (calcit.core/join-string children |)
              match (present-attr-option attrs :innerHTML)
                (:some html) (respo.util.format/scalar-attribute-text html)
                (:none)
                  match (present-attr-option attrs :inner-text)
                    (:some text) (text->html text)
                    (:none) (calcit.core/join-string children |)
          :schema $ quote $ Fn Tag (Map AttrKey AttrValue) (List String) (-> String) (:generics AttrKey AttrValue)
          :tests $ []
            %{} 'TestEntry (:name |absence-migration-html-values)
              :code $ quote $ do
                assert= |ab $ element-content :textarea (&{}) ([] |a |b)
                assert= |ab $ element-content :textarea
                  &{} :value $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  [] |a |b
                assert= |false $ element-content :textarea (&{} :value false) ([] |ignored)
                assert= |0 $ element-content :textarea (&{} :value 0) ([] |ignored)
                assert= | $ element-content :textarea (&{} :value |) ([] |ignored)
                assert= |&lt; $ element-content :textarea (&{} :value |<) ([] |ignored)
                assert= |ab $ element-content :div (&{}) ([] |a |b)
                assert= |safe $ element-content :div
                  &{} :innerHTML
                    (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                    , :inner-text |safe
                  [] |ignored
                assert= |ab $ element-content :div
                  &{} :innerHTML
                    (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                    , :inner-text $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                  [] |a |b
                assert= |false $ element-content :div (&{} :innerHTML false :inner-text |ignored) ([] |ignored)
                assert= |0 $ element-content :div (&{} :inner-text 0) ([] |ignored)
                assert= | $ element-content :div (&{} :innerHTML | :inner-text |ignored) ([] |ignored)
                assert= |&lt; $ element-content :div (&{} :inner-text |<) ([] |ignored)
                assert= |< $ element-content :div (&{} :innerHTML |<) ([] |ignored)
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:name |attribute-key-types-preserve-content)
              :code $ quote $ do
                assert= |AB $ element-content :div
                  {} $ 1 |one
                  [] |A |B
                assert= |AB $ element-content :div
                  {} $ |innerHTML |ignored
                  [] |A |B
                assert= |false $ element-content :div
                  {} (1 |one) (:innerHTML false)
                  [] |A |B
                assert= |0 $ element-content :textarea
                  {} (|extra |x) (:value 0)
                  [] |A |B
                assert= |safe $ element-content :div
                  {} (1 |one)
                    :innerHTML $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :inner-text |safe
                  [] |A |B
                assert= | $ element-content :div
                  {} (|extra 1) (:innerHTML |)
                  [] |A |B
              :tags $ #{} :regression :unit
        'entry->html $ %{} 'CodeEntry
          :code $ quote $ defn entry->html (entry)
            let
                k $ &list:nth entry 0
                v $ &list:nth entry 1
                value-text $ if
                  match (try-decode-map-as k Tag)
                    (:ok tag) (= tag :style)
                    (:err _) false
                  style->html $ coerce-pairs $ respo.util.list/checked-pairs v
                  match (try-decode-map-as v String)
                    (:ok text) (escape-html text)
                    (:err _) (respo.util.format/scalar-attribute-text v)
              str
                prop->attr $ match (try-decode-map-as k Tag)
                  (:ok tag) (to-string tag)
                  (:err _) (str k)
                , |= $ &str:escape value-text
          :schema $ quote $ Fn (Tuple AttrKey AttrValue) (-> String) (:generics AttrKey AttrValue) (:features :io)
        'escape-html $ %{} 'CodeEntry
          :code $ quote $ defn escape-html (text)
            &str:replace
              &str:replace
                &str:replace
                  &str:replace (&str:replace text |& |&amp;) "|\"" |&quot;
                  , |< |&lt;
                , |> |&gt;
              , &newline |&#13;&#10;
          :schema $ quote $ Fn String (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-literal-entities)
            :code $ quote $ assert= |&amp;&amp;amp;&lt;&gt;&quot; (escape-html "|&&amp;<>\"")
            :tags $ #{} :unit
        'make-string $ %{} 'CodeEntry
          :doc "|Render a component tree to an HTML string for SSR.\n\nIt strips live event handlers and serializes a purified tree so the output stays stable across environments. This is the current HTML output API that replaces older `make-html` references."
          :code $ quote $ defn make-string (element)
            let
                _k1 respo.css/warn-style-literals
                _k2 respo.css/present-element
              element->string $ respo.util.format/purify-render-node $ respo.util.detect/as-render-node element
          :schema $ quote $ Fn Dynamic (-> String) (:features :io) (:open :decode)
          :tests $ []
            %{} 'TestEntry
              :name |serializes-component-root-after-muting-option-tree
              :code $ quote $ let
                  element $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event
                    {} $ :click $ fn (_event _dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      , &unit
                    , :children ([]) :ref $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                          :features :js-ffi
                        , nil
                  component $ respo.schema/Component :name :root :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node element)
                assert |component-root-is-serialized $ &= |<div></div> $ make-string component
              :tags $ #{} :unit
            %{} 'TestEntry (:name |skips-empty-child-pairs)
              :code $ quote $ let
                  leaf $ respo.core/span $ {} (:inner-text |leaf)
                  parent $ &struct:assoc
                    respo.core/div $ {}
                    , :children $ [] (respo.schema/ChildPair :key :before :node None) (respo.util.detect/make-child-pair :leaf leaf) (respo.schema/ChildPair :key :after :node None)
                assert= |<div><span>leaf</span></div> $ make-string parent
        'present-attr-option $ %{} 'CodeEntry
          :doc "|Reads an HTML attribute from a map as an Option, treating nil as absent."
          :code $ quote $ defn present-attr-option (attrs key)
            match
              try-decode-map-as attrs $ Map Dynamic Dynamic
              (:err _)
                raise "|[Respo/present-attr-option] expected attrs as a Map"
              (:ok _) &unit
            &map:fold-kv attrs
              assert-type None $ Option AttrValue
              fn (acc k v)
                match (try-decode-map-as k Tag)
                  (:ok tag-key)
                    if
                      and (&= tag-key key) (calcit.core/non-nil? v)
                      assert-type (Some v) (Option AttrValue)
                      , acc
                  (:err _) acc
          :schema $ quote $ Fn (Map AttrKey AttrValue) Tag
            -> $ Option AttrValue
            :generics AttrKey AttrValue
            :open :decode
        'props->html $ %{} 'CodeEntry
          :code $ quote $ defn props->html (props)
            let
                pairs $ &map:to-list props
                visible $ filter pairs $ fn (pair)
                  let
                      k $ &list:nth pair 0
                      v $ &list:nth pair 1
                      attr $ match (try-decode-map-as k Tag)
                        (:ok tag) (to-string tag)
                        (:err _) (str k)
                    and (calcit.core/non-nil? v)
                      not $ starts-with? attr |on-
                      not $ and (identical? false v)
                        includes? boolean-attrs $ prop->attr attr
                sorted $ &list:sort visible $ fn (a b)
                  &compare (&list:nth a 0) (&list:nth b 0)
              calcit.core/join-string (map sorted entry->html) "| "
          :schema $ quote $ Fn (Map AttrKey AttrValue) (-> String) (:generics AttrKey AttrValue) (:features :io) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-original-key-formatting)
            :code $ quote $ do
              assert= "|1=\"one\"" $ props->html $ {} (1 |one)
              assert= "|data-label=\"hello\"" $ props->html $ {} (|data-label |hello)
              assert= "|title=\"safe\"" $ props->html $ {} (|on-click |ignored) (:title |safe)
              assert= "|type=\"button\"" $ props->html $ {} (:disabled false) (:type |button)
              assert= "|disabled=\"true\"" $ props->html $ {} (:disabled true)
              assert= | $ props->html $ {} (:read-only false) (:open false) (:checked false)
              assert= "|aria-hidden=\"false\" data-open=\"false\"" $ props->html $ {} (:aria-hidden false) (:data-open false)
              assert= "|draggable=\"false\" spellcheck=\"false\"" $ props->html $ {} (:draggable false) (:spell-check false)
            :tags $ #{} :regression :unit
        'self-closing $ %{} 'CodeEntry
          :code $ quote $ def self-closing
            #{} |area |base |br |col |embed |hr |img |input |link |meta |param |source |track |wbr
          :schema $ quote $ Set String
        'style->html $ %{} 'CodeEntry
          :doc "|this function is intended for HTML rendering since it escaped characters."
          :code $ quote $ defn style->html (raw-styles)
            match
              try-decode-map-as raw-styles $ List $ List Dynamic
              (:ok styles)
                calcit.core/join-string
                  map styles $ fn (entry)
                    let
                        style-name $ respo.util.list/pair-key-text entry
                        v $ style-value-text (respo.util.list/pair-value entry) (dashed->camel style-name)
                      str style-name |: (escape-html v) |;
                  , |
              (:err _msg) (raise "|style->html expected a list of style pairs")
          :schema $ quote $ Fn Dynamic (-> String) (:features :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.html $ :require
          respo.util.format :refer $ prop->attr purify-element mute-element text->html style-value-text dashed->camel
          respo.util.detect :refer $ component? element?
    'respo.render.patch $ %{} 'FileEntry
      :defs $ {}
        '*patch-child-snapshots $ %{} 'CodeEntry
          :code $ quote $ defref *patch-child-snapshots ({})
          :schema $ quote $ Ref
            Map (List Number) (List DomElement)
        '*patch-target-cache $ %{} 'CodeEntry
          :code $ quote $ defref *patch-target-cache ({})
          :schema $ quote $ Ref
            Map (List Number) DomElement
        'MissingTargetInfo $ %{} 'CodeEntry
          :code $ quote $ defstruct MissingTargetInfo (:detail String)
            :last-dom $ Option DomElement
          :schema $ quote StructDef
        'MoveScrollState $ %{} 'CodeEntry
          :code $ quote $ defstruct MoveScrollState (:node respo.dom/DomElement) (:top Number) (:left Number)
          :schema $ quote StructDef
        'add-element $ %{} 'CodeEntry
          :doc "|Inserts a new DOM element before a target element."
          :code $ quote $ defn add-element (target op listener-builder coord)
            let
                new-element $ make-element op listener-builder coord $ svg-parent? target
              insert-before-target! target new-element
            , &unit
          :schema $ quote $ Fn DomElement respo.schema/NodeValue
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            -> Unit
            :features :js-ffi :state
        'add-event $ %{} 'CodeEntry (:doc "|Attaches an event listener to a DOM element.")
          :code $ quote $ defn add-event (target event-name listener-builder coord) (install-listener! target event-name listener-builder coord)
          :schema $ quote $ Fn DomElement Tag
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            -> Unit
            :features :js-ffi :state
        'add-prop $ %{} 'CodeEntry
          :doc "|Adds or updates a property on a DOM element. Handles data attributes and style strings."
          :code $ quote $ defn add-prop (target p prop-value)
            let
                prop-str $ calcit.core/to-string p
              if (starts-with? prop-str |data-)
                if (js-present? prop-value)
                  respo.dom/set-dataset-prop! target.:dataset (slice prop-str 5) prop-value
                  do
                    calcit.js/js-delete target.:dataset $ slice prop-str 5
                    , &unit
                if (svg-target? target)
                  set-svg-prop! target p $ if (js-present? prop-value)
                    Some $ respo.util.format/scalar-attribute-text prop-value
                    , None
                  if (respo.util.format/webmcp-attr? prop-str) (respo.render.dom/set-webmcp-attr! target prop-str prop-value)
                    let
                        prop-name $ dashed->camel prop-str
                      match prop-name
                        |style $ respo.dom/set-dom-prop! target prop-name $ style->string (respo.util.list/checked-pairs prop-value)
                        _ $ respo.dom/set-dom-prop! target prop-name prop-value
          :schema $ quote $ Fn DomElement Tag V (-> Unit) (:generics V) (:features :js-ffi) (:open :decode)
        'add-style $ %{} 'CodeEntry
          :code $ quote $ defn add-style (target p v)
            let
                style-name $ dashed->camel $ respo.util.format/style-key-text p
                style-value $ respo.util.format/get-style-value v style-name
              respo.dom/set-style-prop! target style-name style-value
            , &unit
          :schema $ quote $ Fn DomElement respo.schema/StyleKey respo.schema/CssValue (-> Unit) (:features :js-ffi)
        'append-element $ %{} 'CodeEntry
          :doc "|Appends a new DOM element to the target container."
          :code $ quote $ defn append-element (target op listener-builder coord)
            &let
              new-element $ make-element op listener-builder coord $ svg-children? target
              .append-child! target new-element
            , &unit
          :schema $ quote $ Fn DomElement respo.schema/NodeValue
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            -> Unit
            :features :js-ffi :state
        'apply-dom-changes $ %{} 'CodeEntry
          :doc "|Internal DOM patch executor.\n\nIt walks collected diff operations, finds the target node by DOM coordinate, and applies prop, style, event, element, and effect changes in order."
          :code $ quote $ defn apply-dom-changes (changes mount-point listener-builder)
            match (try-apply-dom-changes changes mount-point listener-builder)
              (:ok _) &unit
              (:err err)
                raise $ format-respo-error err
          :schema $ quote $ Fn (List DomPatch) DomElement
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            -> Unit
            :features :io :js-ffi :state
        'collect-scroll-states $ %{} 'CodeEntry
          :code $ quote $ defn collect-scroll-states (node)
            let
                own $ if
                  and (= node.:scroll-top 0) (= node.:scroll-left 0)
                  assert-type ([]) (List MoveScrollState)
                  [] $ MoveScrollState :node node :top node.:scroll-top :left node.:scroll-left
                children $ snapshot-children node
              concat own $ mapcat children collect-scroll-states
          :schema $ quote $ Fn DomElement
            -> $ List MoveScrollState
            :features :js-ffi
        'describe-dom-element $ %{} 'CodeEntry
          :code $ quote $ defn describe-dom-element (el)
            let
                raw-tag $ assert-type (el.:tag-name) (JsNullish String)
                tag $ match (js-nullish->option raw-tag)
                  (:some s) s
                  (:none) |element
                raw-id $ assert-type (el.:id) (JsNullish String)
                id-part $ match (js-nullish->option raw-id)
                  (:some s)
                    if (empty? s) | $ str |# s
                  (:none) |
                raw-cls $ assert-type (el.:class-name) (JsNullish String)
                cls-part $ match (js-nullish->option raw-cls)
                  (:some s)
                    let
                        trimmed $ .trim s
                      if (empty? trimmed) | $ str |. $ .replace trimmed "| " |.
                  (:none) |
                len $ let
                    children $ el.:children
                  children.:length
              str |< tag id-part cls-part "|> (children=" len "|)"
          :schema $ quote $ Fn DomElement (-> String) (:features :js-ffi)
        'diagnose-missing-target $ %{} 'CodeEntry
          :code $ quote $ defn diagnose-missing-target (mount-point n-coord)
            match (js-nullish->option mount-point.:first-element-child)
              (:none)
                MissingTargetInfo :detail
                  str "|mount-point " (describe-dom-element mount-point) "| has no mounted root element"
                  , :last-dom $ Some mount-point
              (:some root)
                let
                    total $ count n-coord
                  loop
                      current root
                      depth 0
                    fn-type $ Fn DomElement Number $ -> MissingTargetInfo
                    if (>= depth total)
                      MissingTargetInfo :detail
                        str "|target unexpectedly missing at depth " depth |/ total "| on " $ describe-dom-element current
                        , :last-dom $ Some current
                      let
                          idx $ &list:nth n-coord depth
                          children $ current.:children
                        match
                          js-nullish->option $ .item children idx
                          (:some next-el)
                            recur next-el $ inc depth
                          (:none)
                            MissingTargetInfo :detail
                              str "|failed at depth " depth |/ total "|: index " idx "| out of bounds on " $ describe-dom-element current
                              , :last-dom $ Some current
          :schema $ quote $ Fn DomElement (List Number) (-> MissingTargetInfo) (:features :js-ffi)
        'find-target $ %{} 'CodeEntry
          :doc "|Locates a DOM node by traversing children using a coordinate path."
          :code $ quote $ defn find-target (root coord)
            match (destruct-list coord)
              (:none) root
              (:some index xss)
                let
                    children $ root.:children
                  let
                      child $ children .item index
                    if (js-present? child) (find-target child xss) child
          :schema $ quote $ Fn DomElement (List Number)
            -> $ JsNullish DomElement
            :features :js-ffi
        'find-target-cached $ %{} 'CodeEntry
          :doc "|Locate a DOM target with prefix reuse inside one patch application. Cache only successful lookups. Structural patches retain unchanged ancestors; content properties discard descendants, and lifecycle callbacks clear all targets."
          :code $ quote $ defn find-target-cached (root coord cache)
            match (get @cache coord)
              (:some node) (Some node)
              (:none)
                if (empty? coord)
                  do
                    swap! cache
                      fn (container key value) (.assoc container key value)
                      , coord root
                    Some root
                  let
                      parent-coord $ slice coord 0 $ Some
                        dec $ count coord
                      index $ &list:nth coord $ dec (count coord)
                    match (find-target-cached root parent-coord cache)
                      (:none) None
                      (:some parent)
                        match
                          js-nullish->option $ .item (parent.:children) index
                          (:none) None
                          (:some child)
                            do
                              swap! cache
                                fn (container key value) (.assoc container key value)
                                , coord child
                              Some child
          :schema $ quote $ Fn DomElement (List Number)
            Ref $ Map (List Number) DomElement
            -> $ Option DomElement
            :features :js-ffi :state
          :tags $ #{} :internal
        'insert-before-target! $ %{} 'CodeEntry
          :code $ quote $ defn insert-before-target! (target new-element)
            match
              js-nullish->option $ target :parent-element
              (:none)
                raise |[Respo/insert-before-target!]-target-has-no-parent-element
              (:some parent)
                let
                    parent-element parent
                  .insert-before! parent-element new-element target
                  , &unit
          :schema $ quote $ Fn DomElement DomElement (-> Unit) (:features :js-ffi)
        'invalidate-target-children! $ %{} 'CodeEntry
          :doc "|Conservatively discard cached targets after child structure changes, retaining only the unchanged parent and its ancestors. Work depends on coordinate depth rather than total cached targets, avoiding scans of unrelated cached branches on each move."
          :code $ quote $ defn invalidate-target-children! (cache parent-coord)
            loop
                remaining parent-coord
                retained $ {}
              fn-type $ Fn (List Number)
                Map (List Number) DomElement
                -> Unit
              let
                  path remaining
                  entries retained
                  next $ match (get @cache path)
                    (:none) entries
                    (:some node) (.assoc entries path node)
                if (empty? path)
                  do (reset! cache next) &unit
                  recur
                    slice path 0 $ Some $ dec (count path)
                    , next
          :schema $ quote $ Fn
            Ref $ Map (List Number) DomElement
            List Number
            -> Unit
            :features :state
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |unit-empty-target-cache)
            :code $ quote $ do
              reset! *patch-target-cache $ assert-type ({})
                Map (List Number) DomElement
              assert= &unit $ invalidate-target-children! *patch-target-cache $ [] 1 2
              assert= ({}) @*patch-target-cache
              assert= &unit $ invalidate-target-children! *patch-target-cache $ []
              assert= ({}) @*patch-target-cache
            :tags $ #{} :ref-write :unit
        'make-missing-target-error $ %{} 'CodeEntry
          :code $ quote $ defn make-missing-target-error (mount-point op coord n-coord extra-detail)
            let
                info $ diagnose-missing-target mount-point n-coord
                detail-body $ if (empty? extra-detail) (:detail info)
                  str extra-detail "|; " $ :detail info
                err $ RespoError :kind :missing-patch-target :op op :coord coord :n-coord n-coord :detail detail-body :hint "|Check if a parent element mixes :inner-text/:innerHTML with children, has duplicate keys, or was mutated outside Respo (defeffect / browser extension / SSR mismatch)."
              report-patch-error! err $ :last-dom info
              , err
          :schema $ quote $ Fn DomElement Tag (List respo.schema/CoordKey) (List Number) String (-> RespoError) (:features :io :js-ffi)
        'move-element! $ %{} 'CodeEntry
          :doc "|Move a source node before its snapshot anchor, or to the end. Prefer state-preserving moveBefore for connected nodes; fall back to insertion with focus and subtree scroll restoration."
          :code $ quote $ defn move-element! (parent nodes source anchor)
            let
                empty-coord $ assert-type ([]) (List respo.schema/CoordKey)
                empty-n-coord $ assert-type ([]) (List Number)
              match (try-move-element! parent nodes source anchor empty-coord empty-n-coord)
                (:ok _) &unit
                (:err err)
                  raise $ format-respo-error err
          :schema $ quote $ Fn DomElement (List DomElement) Number (Option Number) (-> Unit) (:features :io :js-ffi)
        'remove-target! $ %{} 'CodeEntry
          :code $ quote $ defn remove-target! (target) (.remove! target) &unit
          :schema $ quote $ Fn DomElement (-> Unit) (:features :js-ffi)
        'replace-element $ %{} 'CodeEntry
          :doc "|Replaces a DOM element with a new one created from an operation."
          :code $ quote $ defn replace-element (target op listener-builder coord)
            let
                new-element $ make-element op listener-builder coord $ svg-parent? target
              insert-before-target! target new-element
              remove-target! target
            , &unit
          :schema $ quote $ Fn DomElement respo.schema/NodeValue
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            List respo.schema/CoordKey
            -> Unit
            :features :js-ffi :state
        'replace-prop $ %{} 'CodeEntry
          :doc "|Updates a property on a DOM element. Handles data attributes and special cases like 'value'."
          :code $ quote $ defn replace-prop (target p prop-value)
            let
                prop-str $ calcit.core/to-string p
              if (starts-with? prop-str |data-)
                let
                    name $ slice prop-str 5
                    dataset target.:dataset
                  if (js-present? prop-value)
                    if
                      not $ &= prop-value $ respo.dom/get-dataset-prop dataset name
                      respo.dom/set-dataset-prop! dataset name prop-value
                      , &unit
                    do (calcit.js/js-delete dataset name) &unit
                if (svg-target? target)
                  set-svg-prop! target p $ if (js-present? prop-value)
                    Some $ respo.util.format/scalar-attribute-text prop-value
                    , None
                  if (respo.util.format/webmcp-attr? prop-str) (respo.render.dom/set-webmcp-attr! target prop-str prop-value)
                    let
                        prop-name $ dashed->camel prop-str
                      if (identical? prop-name |value)
                        if
                          not $ &= prop-value target.:value
                          respo.dom/set-dom-prop! target prop-name prop-value
                          , &unit
                        respo.dom/set-dom-prop! target prop-name prop-value
          :schema $ quote $ Fn DomElement Tag V (-> Unit) (:generics V) (:features :js-ffi) (:open :decode)
        'replace-style $ %{} 'CodeEntry
          :doc "|Updates a single style property on a DOM element."
          :code $ quote $ defn replace-style (target p v)
            let
                style-name $ dashed->camel $ respo.util.format/style-key-text p
              respo.dom/set-style-prop! target style-name $ respo.util.format/get-style-value v style-name
            , &unit
          :schema $ quote $ Fn DomElement respo.schema/StyleKey respo.schema/CssValue (-> Unit) (:features :js-ffi)
        'report-patch-error! $ %{} 'CodeEntry
          :code $ quote $ defn report-patch-error! (err last-dom)
            when dev?
              js/console.groupCollapsed $ str "|[Respo] DOM patch failed (" (:op err) "|) at " $ format-coord (:coord err)
              js/console.error $ format-respo-error err
              match last-dom
                (:some el) (js/console.log "|Last valid DOM ancestor:" el)
                (:none) &unit
              js/console.groupEnd
            , &unit
          :schema $ quote $ Fn RespoError (Option DomElement) (-> Unit) (:features :io :js-ffi)
        'rm-element $ %{} 'CodeEntry (:doc "|Removes the DOM element from the document.")
          :code $ quote $ defn rm-element (target)
            match target
              (:some element) (.remove! element)
              (:none)
                do
                  js/console.warn |Respo:-Element-already-removed!-Probably-by-:inner-text.
                  , &unit
          :schema $ quote $ Fn (Option DomElement) (-> Unit) (:features :js-ffi)
        'rm-event $ %{} 'CodeEntry
          :doc "|Remove an event according to the mount policy. Property mode clears its on* property as before; independent mode removes only the callback owned by Respo."
          :code $ quote $ defn rm-event (target event-name)
            match (:listener-mode @respo.render.events/*event-config)
              (:property)
                respo.dom/clear-dom-prop! target $ event->prop event-name
              (:add-event-listener) (remove-listener! target event-name)
            , &unit
          :schema $ quote $ Fn DomElement Tag (-> Unit) (:features :js-ffi :state)
        'rm-prop $ %{} 'CodeEntry
          :code $ quote $ defn rm-prop (target op)
            if (svg-target? target)
              do (set-svg-prop! target op None) &unit
              match op
                :inner-text $ do (calcit.js/set! target.:inner-text |) &unit
                :innerHTML $ do (calcit.js/set! target.:inner-html |) &unit
                :checked $ do (calcit.js/set! target.:checked false) &unit
                :disabled $ do (calcit.js/set! target.:disabled false) &unit
                :selected $ do (calcit.js/set! target.:selected false) &unit
                _ $ let
                    prop-str $ calcit.core/to-string op
                  if (starts-with? prop-str |data-)
                    do
                      calcit.js/js-delete target.:dataset $ slice prop-str 5
                      , &unit
                    do
                      respo.dom/clear-dom-prop! target $ dashed->camel prop-str
                      target .remove-attribute! $ respo.util.format/prop->attr prop-str
                      , &unit
          :schema $ quote $ Fn DomElement Tag (-> Unit) (:features :io :js-ffi)
        'rm-style $ %{} 'CodeEntry (:doc "|Removes a style property from a DOM element.")
          :code $ quote $ defn rm-style (target op)
            &let
              style-name $ dashed->camel $ respo.util.format/style-key-text op
              respo.dom/clear-style-prop! target style-name
          :schema $ quote $ Fn DomElement respo.schema/StyleKey (-> Unit) (:features :js-ffi)
        'run-effect $ %{} 'CodeEntry
          :doc "|Runs side effect functions.\n\nParameters:\n  target - Target DOM element or component instance, nil if target not found\n  method - Method function to execute on the target\n  coord - Coordinate information for identifying location in console warnings\n\nFunctionality:\n  If target exists, calls method function on target; if target is nil, outputs warning to console.\n  Mainly used to execute various side effects during rendering patch process, such as event listening, DOM operations, etc."
          :code $ quote $ defn run-effect (target method coord)
            if (js-present? target)
              do (method target) &unit
              do (js/console.warn "|Unknown effects target:" coord) &unit
          :schema $ quote $ Fn (JsNullish DomElement)
            Fn DomElement $ -> Unit
            List Number
            -> Unit
            :features :js-ffi
        'run-effect-at $ %{} 'CodeEntry
          :code $ quote $ defn run-effect-at (target method _phase _coord _n-coord) (method target) &unit
          :schema $ quote $ Fn DomElement
            Fn DomElement $ -> Unit
            , Tag (List respo.schema/CoordKey) (List Number) (-> Unit) (:features :io :js-ffi)
        'set-svg-prop! $ %{} 'CodeEntry
          :code $ quote $ defn set-svg-prop! (target p value)
            let
                attr $ svg-attr-name $ calcit.core/to-string p
              match value
                (:some text)
                  browser/element-set-attribute! (host-element target) attr text
                (:none)
                  browser/element-remove-attribute! (host-element target) attr
          :schema $ quote $ Fn DomElement Tag (Option String) (-> Unit)
        'snapshot-children $ %{} 'CodeEntry
          :code $ quote $ defn snapshot-children (parent)
            let
                children $ parent.:children
              loop
                  index 0
                  nodes $ []
                fn-type $ Fn Number (List DomElement)
                  -> $ List DomElement
                match
                  js-nullish->option $ .item children index
                  (:none) nodes
                  (:some node)
                    recur (inc index) (append nodes node)
          :schema $ quote $ Fn DomElement
            -> $ List DomElement
            :features :js-ffi
        'svg-children? $ %{} 'CodeEntry
          :code $ quote $ defn svg-children? (target)
            and (svg-target? target) (not= target.:tag-name |foreignObject)
          :schema $ quote $ Fn DomElement (-> Bool) (:features :js-ffi)
        'svg-parent? $ %{} 'CodeEntry
          :code $ quote $ defn svg-parent? (target)
            match (js-nullish->option target.:parent-element)
              (:some parent) (svg-children? parent)
              (:none) false
          :schema $ quote $ Fn DomElement (-> Bool) (:features :js-ffi)
        'svg-target? $ %{} 'CodeEntry
          :code $ quote $ defn svg-target? (target) (= target.:namespace-uri |http://www.w3.org/2000/svg)
          :schema $ quote $ Fn DomElement (-> Bool) (:features :js-ffi)
        'try-apply-dom-changes $ %{} 'CodeEntry
          :doc "|Result-returning DOM patch executor. Applies diff operations in order and short-circuits with a structured RespoError on missing targets or invalid moves without hot-path diagnostic overhead."
          :code $ quote $ defn try-apply-dom-changes (changes mount-point listener-builder)
            let
                target-cache $ do
                  reset! *patch-target-cache $ assert-type ({})
                    Map (List Number) DomElement
                  , *patch-target-cache
                find-target-at $ fn (n-coord)
                  fn-type $ Fn (List Number)
                    -> $ Option DomElement
                  match (js-nullish->option mount-point.:first-element-child)
                    (:none) None
                    (:some root) (find-target-cached root n-coord target-cache)
                child-snapshots $ do
                  reset! *patch-child-snapshots $ assert-type ({})
                    Map (List Number) (List DomElement)
                  , *patch-child-snapshots
                scroll-snapshot $ ref $ assert-type ({})
                  Map (List Number) (List MoveScrollState)
                flush-scroll! $ fn ()
                  fn-type $ Fn (-> Unit) (:features :js-ffi)
                  &doseq
                    states $ map-list-kv @scroll-snapshot $ fn (_coord states) states
                    &doseq (entry states)
                      let
                          node $ :node entry
                        calcit.js/set! node.:scroll-top $ :top entry
                        calcit.js/set! node.:scroll-left $ :left entry
                  reset! scroll-snapshot $ assert-type ({})
                    Map (List Number) (List MoveScrollState)
                  reset! child-snapshots $ assert-type ({})
                    Map (List Number) (List DomElement)
                  , &unit
                invalidate-at! $ fn (n-coord)
                  fn-type $ Fn (List Number) (-> Unit)
                  if (empty? n-coord)
                    do
                      reset! target-cache $ assert-type ({})
                        Map (List Number) DomElement
                      , &unit
                    invalidate-target-children! target-cache $ slice n-coord 0 $ Some
                      dec $ count n-coord
                  , &unit
                empty-coord $ assert-type ([]) (List respo.schema/CoordKey)
                total $ count changes
              loop
                  idx 0
                fn-type $ Fn Number $ -> (Result Unit RespoError)
                if (>= idx total)
                  do (flush-scroll!) (Result :ok &unit)
                  let
                      op $ &list:nth changes idx
                      step-result $ match op
                        (:replace-prop coord n-coord key value)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :replace-prop coord n-coord $ str |key= key
                              (:some target)
                                do (replace-prop target key value)
                                  if
                                    contains? (#{} :outerHTML :outer-html) key
                                    invalidate-at! n-coord
                                    if
                                      contains? (#{} :inner-text :innerHTML :inner-html :innerText :textContent :text-content) key
                                      invalidate-target-children! target-cache n-coord
                                      , &unit
                                  Result :ok &unit
                        (:add-prop coord n-coord key value)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :add-prop coord n-coord $ str |key= key
                              (:some target)
                                do (add-prop target key value)
                                  if
                                    contains? (#{} :outerHTML :outer-html) key
                                    invalidate-at! n-coord
                                    if
                                      contains? (#{} :inner-text :innerHTML :inner-html :innerText :textContent :text-content) key
                                      invalidate-target-children! target-cache n-coord
                                      , &unit
                                  Result :ok &unit
                        (:rm-prop coord n-coord key)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :rm-prop coord n-coord $ str |key= key
                              (:some target)
                                do (rm-prop target key)
                                  if
                                    contains? (#{} :outerHTML :outer-html) key
                                    invalidate-at! n-coord
                                    when
                                      contains? (#{} :inner-text :innerHTML :inner-html :innerText :textContent :text-content) key
                                      invalidate-target-children! target-cache n-coord
                                  Result :ok &unit
                        (:add-style coord n-coord key value)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :add-style coord n-coord $ str |style= (respo.util.format/style-key-text key)
                              (:some target)
                                do (add-style target key value) (Result :ok &unit)
                        (:replace-style coord n-coord key value)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :replace-style coord n-coord $ str |style= (respo.util.format/style-key-text key)
                              (:some target)
                                do (replace-style target key value) (Result :ok &unit)
                        (:rm-style coord n-coord key)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :rm-style coord n-coord $ str |style= (respo.util.format/style-key-text key)
                              (:some target)
                                do (rm-style target key) (Result :ok &unit)
                        (:set-event coord n-coord event-name)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :set-event coord n-coord $ str |event= event-name
                              (:some target)
                                do (add-event target event-name listener-builder coord) (Result :ok &unit)
                        (:rm-event coord n-coord event-name)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :rm-event coord n-coord $ str |event= event-name
                              (:some target)
                                do (rm-event target event-name) (Result :ok &unit)
                        (:add-element coord n-coord element)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :add-element coord n-coord "|inserting element"
                              (:some target)
                                do (add-element target element listener-builder coord) (invalidate-at! n-coord) (Result :ok &unit)
                        (:rm-element _coord n-coord)
                          do (flush-scroll!)
                            rm-element $ find-target-at n-coord
                            invalidate-at! n-coord
                            Result :ok &unit
                        (:replace-element coord n-coord element)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :replace-element coord n-coord "|replacing element"
                              (:some target)
                                do (replace-element target element listener-builder coord) (invalidate-at! n-coord) (Result :ok &unit)
                        (:append-element coord n-coord element)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :append-element coord n-coord "|appending element"
                              (:some target)
                                do (append-element target element listener-builder coord) (invalidate-target-children! target-cache n-coord) (Result :ok &unit)
                        (:move-element n-coord source anchor)
                          match (find-target-at n-coord)
                            (:none)
                              Result :err $ make-missing-target-error mount-point :move-element empty-coord n-coord $ str |source= source
                            (:some parent)
                              let
                                  nodes $ assert-type
                                    match (get @child-snapshots n-coord)
                                      (:none) (snapshot-children parent)
                                      (:some cached) cached
                                    List DomElement
                                reset! child-snapshots $ .assoc @child-snapshots n-coord nodes
                                when
                                  not $ contains? (deref scroll-snapshot) n-coord
                                  reset! scroll-snapshot $ .assoc @scroll-snapshot n-coord $ collect-scroll-states parent
                                let
                                    move-res $ try-move-element! parent nodes source anchor empty-coord n-coord
                                  invalidate-target-children! target-cache n-coord
                                  , move-res
                        (:effect-mount coord n-coord run!)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :effect-mount coord n-coord "|mount effect"
                              (:some target)
                                do (run-effect-at target run! :effect-mount coord n-coord)
                                  reset! target-cache $ assert-type ({})
                                    Map (List Number) DomElement
                                  Result :ok &unit
                        (:effect-unmount coord n-coord run!)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :effect-unmount coord n-coord "|unmount effect"
                              (:some target)
                                do (run-effect-at target run! :effect-unmount coord n-coord)
                                  reset! target-cache $ assert-type ({})
                                    Map (List Number) DomElement
                                  Result :ok &unit
                        (:effect-update coord n-coord run!)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :effect-update coord n-coord "|update effect"
                              (:some target)
                                do (run-effect-at target run! :effect-update coord n-coord)
                                  reset! target-cache $ assert-type ({})
                                    Map (List Number) DomElement
                                  Result :ok &unit
                        (:effect-before-update coord n-coord run!)
                          do (flush-scroll!)
                            match (find-target-at n-coord)
                              (:none)
                                Result :err $ make-missing-target-error mount-point :effect-before-update coord n-coord "|before-update effect"
                              (:some target)
                                do (run-effect-at target run! :effect-before-update coord n-coord)
                                  reset! target-cache $ assert-type ({})
                                    Map (List Number) DomElement
                                  Result :ok &unit
                    match step-result
                      (:ok _)
                        recur $ inc idx
                      (:err err)
                        do (flush-scroll!) (Result :err err)
          :schema $ quote $ Fn (List DomPatch) DomElement
            Fn Tag $ -> $ Fn respo.dom/DomEvent (List respo.schema/CoordKey) (-> Unit)
            -> $ Result Unit RespoError
            :features :io :js-ffi :state
        'try-move-element! $ %{} 'CodeEntry
          :code $ quote $ defn try-move-element! (parent nodes source anchor coord n-coord)
            match (nth nodes source)
              (:none)
                let
                    detail $ str "|missing move source element at index: " source "| on " (describe-dom-element parent) "| (snapshot=" (count nodes) "|)"
                    err $ RespoError :kind :missing-move-source :op :move-element :coord coord :n-coord n-coord :detail detail :hint "|Check for duplicate keys or external DOM mutation during keyed list reorder."
                  report-patch-error! err $ Some parent
                  Result :err err
              (:some node)
                let
                    focused $ if (.matches? node |:focus) (Some node)
                      js-nullish->option $ .query-selector node |:focus
                    move-result $ if
                      and (js-present? parent.:move-before-fn) (identical? true parent.:is-connected) (identical? true node.:is-connected)
                      match anchor
                        (:none)
                          do
                            .move-before! parent node $ respo.dom/option->js-nullish $ assert-type None (Option DomElement)
                            Result :ok &unit
                        (:some index)
                          match (nth nodes index)
                            (:none)
                              let
                                  detail $ str "|missing move anchor element at index: " index "| on " (describe-dom-element parent) "| (snapshot=" (count nodes) "|)"
                                  err $ RespoError :kind :missing-move-anchor :op :move-element :coord coord :n-coord n-coord :detail detail :hint "|Check for duplicate keys or external DOM mutation during keyed list reorder."
                                report-patch-error! err $ Some parent
                                Result :err err
                            (:some anchor-node)
                              do (.move-before! parent node anchor-node) (Result :ok &unit)
                      match anchor
                        (:none)
                          do (.append-child! parent node) (Result :ok &unit)
                        (:some index)
                          match (nth nodes index)
                            (:none)
                              let
                                  detail $ str "|missing move anchor element at index: " index "| on " (describe-dom-element parent) "| (snapshot=" (count nodes) "|)"
                                  err $ RespoError :kind :missing-move-anchor :op :move-element :coord coord :n-coord n-coord :detail detail :hint "|Check for duplicate keys or external DOM mutation during keyed list reorder."
                                report-patch-error! err $ Some parent
                                Result :err err
                            (:some anchor-node)
                              do (.insert-before! parent node anchor-node) (Result :ok &unit)
                  match move-result
                    (:err err) (Result :err err)
                    (:ok _)
                      do
                        match focused
                          (:none) &unit
                          (:some active)
                            when-not (.matches? active |:focus)
                              .focus-preserving-scroll! active $ js-object $ :preventScroll true
                        Result :ok &unit
          :schema $ quote $ Fn DomElement (List DomElement) Number (Option Number) (List respo.schema/CoordKey) (List Number)
            -> $ Result Unit RespoError
            :features :io :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.render.patch $ :require
          respo.util.format :refer $ dashed->camel event->prop style-value-text prop->attr svg-attr-name
          respo.render.dom :refer $ make-element style->string
          respo.schema.op :as op
          respo.dom :refer $ DomElement
          respo.schema :refer $ DomPatch RespoError format-respo-error format-coord dev?
          js-ffi.browser :as browser
          respo.ffi.browser :refer $ host-element
          respo.render.events :refer $ install-listener! remove-listener!
    'respo.resource $ %{} 'FileEntry
      :defs $ {}
        '*resource-id $ %{} 'CodeEntry
          :code $ quote $ defref *resource-id 0
          :schema $ quote $ Ref Number
        'ResourceAction $ %{} 'CodeEntry
          :doc "|Immutable request lifecycle enum, generic over the payload `T` and the error `E`: :started carries request-id; :ready carries request-id and data; :failed carries request-id and error."
          :code $ quote $ defenum ResourceAction (:generics T E) (:started Number) (:ready Number T) (:failed Number E)
          :schema $ quote EnumDef
          :tags $ #{} :data
        'ResourceState $ %{} 'CodeEntry
          :doc "|Immutable resource state record, generic over the payload `T` and the error `E`. :data and :error are Options around application payloads: :data holds the initial data given to resource-idle or the last :ready payload, :error the last failure; :status and :request-id drive deterministic reducer transitions."
          :code $ quote $ defstruct ResourceState (:generics T E) (:status Tag)
            :request-id $ Option Number
            :data $ Option T
            :error $ Option E
          :schema $ quote StructDef
          :tags $ #{} :data
        'load-resource! $ %{} 'CodeEntry
          :doc "|Invokes a zero-argument fetcher once, normalizes its value or Promise, and emits immutable :started then :ready or :failed ResourceAction values. Synchronous fetch errors and Promise-chain errors become :failed. Returns the numeric request id; it does not mutate application state."
          :code $ quote $ defn load-resource! (fetcher emit!)
            let
                fetch-resource $ expect-function fetcher |[Respo/load-resource!]-expected-fetcher
                emit-action! $ expect-function emit! |[Respo/load-resource!]-expected-emitter
                request-id $ next-resource-id!
              emit-action! $ resource-started request-id
              match
                try-js $ let
                    value $ fetch-resource
                  shared/promise-observe! value
                    fn (ready-value)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state :js-ffi)
                      emit-action! $ resource-ready request-id $ js-value:from ready-value
                    fn (error)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state :js-ffi)
                      emit-action! $ resource-failed request-id $ js-value:from error
                (:ok _) &unit
                (:err error)
                  emit-action! $ resource-failed request-id $ js-value:from error
              , request-id
          :schema $ quote $ Fn
            Fn (-> T) (:features :io :state)
            Fn (ResourceAction JsValue JsValue) (-> Unit) (:features :io :state)
            -> Number
            :generics T
            :features :io :js-ffi :state
        'next-resource-id! $ %{} 'CodeEntry
          :code $ quote $ defn next-resource-id! ()
            let
                request-id $ .add @*resource-id 1
              reset! *resource-id request-id
              , request-id
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |consecutive-ids)
            :code $ quote $ let
                before @*resource-id
                first-id $ next-resource-id!
                second-id $ next-resource-id!
              assert= (.add before 1) first-id
              assert= (.add first-id 1) second-id
              assert= second-id @*resource-id
              reset! *resource-id before
            :tags $ #{} :resource :unit
        'resource-action? $ %{} 'CodeEntry
          :code $ quote $ defn resource-action? (x)
            and (enum? x)
              match (calcit.core/enum-definition x)
                (:some calcit-absence-definition) (= calcit-absence-definition ResourceAction)
                (:none) false
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :reflect)
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-nominal-identity)
            :code $ quote $ do
              assert= true $ respo.resource/resource-action? $ ResourceAction :ready 1
                (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
              assert= false $ respo.resource/resource-action? $ Some
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= false $ respo.resource/resource-action? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ respo.resource/resource-action? false
              assert= false $ respo.resource/resource-action? 0
              assert= false $ respo.resource/resource-action? |
              assert= false $ respo.resource/resource-action? $ &{}
              assert= false $ respo.resource/resource-action? $ Result :ok 1
            :tags $ #{} :regression :unit
        'resource-failed $ %{} 'CodeEntry
          :doc "|Creates a :failed ResourceAction carrying the failure value."
          :code $ quote $ defn resource-failed (request-id error) (ResourceAction :failed request-id error)
          :schema $ quote $ Fn Number E
            -> $ ResourceAction T E
            :generics T E
        'resource-idle $ %{} 'CodeEntry
          :doc "|Creates an immutable idle ResourceState with optional initial data."
          :code $ quote $ defn resource-idle (initial-data-option)
            ResourceState :status :idle :request-id None :data initial-data-option :error None
          :examples $ []
            quote $ resource-idle None
            quote $ resource-idle $ Some
              {} $ :items $ []
          :schema $ quote $ Fn (Option T)
            -> $ ResourceState T E
            :generics T E
          :tests $ [] $ %{} 'TestEntry (:name |preserves-option-initial-data)
            :code $ quote $ let
                payload $ {} $ :items ([])
                supplied $ resource-idle $ Some payload
                absent $ resource-idle None
                nil-payload $ resource-idle $ Some
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
              assert= :idle $ :status supplied
              assert |idle-has-no-request $ .none? $ :request-id supplied
              assert |payload-identity $ identical? payload $
                :data supplied
                , .unwrap
              assert |absent-data-is-none $
                :data absent
                , .none?
              assert |some-nil-is-kept $ =
                Some $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                :data nil-payload
            :tags $ #{} :regression :unit
        'resource-loading? $ %{} 'CodeEntry
          :doc "|Returns true for :pending and :refreshing ResourceState values."
          :code $ quote $ defn resource-loading? (state)
            let
                status $ :status state
              or (= status :pending) (= status :refreshing)
          :examples $ [] $ quote
            resource-loading? $ resource-reducer (resource-idle) (resource-started 1)
          :schema $ quote $ Fn (ResourceState T E) (-> Bool) (:generics T E)
        'resource-ready $ %{} 'CodeEntry
          :doc "|Creates a :ready ResourceAction carrying resolved immutable data."
          :code $ quote $ defn resource-ready (request-id data) (ResourceAction :ready request-id data)
          :schema $ quote $ Fn Number T
            -> $ ResourceAction T E
            :generics T E
        'resource-reducer $ %{} 'CodeEntry
          :doc "|Purely applies a ResourceAction to ResourceState. Ready and failed actions with stale request ids return the identical current state; refreshes retain previous data."
          :code $ quote $ defn resource-reducer (state action)
            match action
              (:started request-id)
                ResourceState :status
                  let
                      status $ :status state
                    if
                      or (= :ready status) (= :refreshing status)
                      , :refreshing :pending
                  , :request-id (Some request-id) :data (:data state) :error $ assert-type None $ Option E
              (:ready request-id data)
                if
                  match (:request-id state)
                    (:some current-id) (= current-id request-id)
                    (:none) false
                  ResourceState :status :ready :request-id (Some request-id) :data (Some data) :error $ assert-type None $ Option E
                  , state
              (:failed request-id error)
                if
                  match (:request-id state)
                    (:some current-id) (= current-id request-id)
                    (:none) false
                  ResourceState :status :error :request-id (Some request-id) :data (:data state) :error $ Some error
                  , state
          :examples $ [] $ quote
            let
                idle $ resource-idle
                pending $ resource-reducer idle $ resource-started 1
              resource-reducer pending $ resource-ready 1 $ {}
                :items $ [] :a :b
          :schema $ quote $ Fn (ResourceState T E) (ResourceAction T E)
            -> $ ResourceState T E
            :generics T E
          :tests $ []
            %{} 'TestEntry (:name |handles-refresh-stale-and-error-results)
              :code $ quote $ let
                  idle $ resource-idle None
                  pending $ resource-reducer idle $ resource-started 1
                  ready $ resource-reducer pending $ resource-ready 1
                    {} $ :value |first
                  refreshing $ resource-reducer ready $ resource-started 2
                  stale $ resource-reducer refreshing $ resource-ready 1
                    {} $ :value |stale
                  failed $ resource-reducer refreshing $ resource-failed 2 |offline
                assert |started-resource-is-pending $ &= :pending $ &struct:nth pending 3 :status
                assert |pending-resource-is-loading $ resource-loading? pending
                assert |matching-result-is-ready $ &= :ready $ &struct:nth ready 3 :status
                assert |refresh-keeps-existing-data $ &=
                  Some $ {} $ :value |first
                  &struct:nth refreshing 0 :data
                assert |ready-resource-enters-refreshing $ &= :refreshing $ &struct:nth refreshing 3 :status
                assert |stale-result-is-ignored $ identical? refreshing stale
                assert |matching-failure-is-recorded $ &= :error $ &struct:nth failed 3 :status
                assert |failure-message-is-kept $ &= (Some |offline) (&struct:nth failed 1 :error)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |ready-nil-payload-is-present)
              :code $ quote $ let
                  pending $ resource-reducer (resource-idle None) (resource-started 3)
                  ready $ resource-reducer pending $ resource-ready 3
                    (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                assert= :ready $ :status ready
                assert=
                  Some $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  :data ready
                assert= None $ :error ready
                assert= :refreshing $ :status $ resource-reducer ready (resource-started 4)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |stores-request-id-as-option)
              :code $ quote $ let
                  idle $ resource-idle None
                  pending $ resource-reducer idle $ resource-started 7
                  ready $ resource-reducer pending $ resource-ready 7 |ok
                  stale $ resource-reducer pending $ resource-ready 8 |stale
                assert |idle-has-no-request $
                  &struct:nth idle 2 :request-id
                  , .none?
                match (&struct:nth pending 2 :request-id)
                  (:some id)
                    assert |pending-keeps-request-id $ = 7 id
                  (:none) (assert |pending-request-id-is-missing false)
                match (&struct:nth ready 2 :request-id)
                  (:some id)
                    assert |ready-keeps-request-id $ = 7 id
                  (:none) (assert |ready-request-id-is-missing false)
                assert |stale-result-keeps-option-state $ identical? pending stale
              :tags $ #{} :unit
        'resource-started $ %{} 'CodeEntry
          :doc "|Creates a :started ResourceAction for a numeric request id."
          :code $ quote $ defn resource-started (request-id) (ResourceAction :started request-id)
          :schema $ quote $ Fn Number
            -> $ ResourceAction T E
            :generics T E
        'resource-state? $ %{} 'CodeEntry
          :code $ quote $ defn resource-state? (x)
            match (try-struct->map x)
              (:none) false
              (:some _)
                struct-match x (ResourceState _ true) (_ _ false)
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :reflect)
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-nominal-identity)
            :code $ quote $ do
              assert= true $ respo.resource/resource-state? $ resource-idle None
              assert= false $ respo.resource/resource-state? $ respo.schema/Component :name :probe :effects ([]) :listeners ([])
              assert= false $ respo.resource/resource-state? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ respo.resource/resource-state? false
              assert= false $ respo.resource/resource-state? 0
              assert= false $ respo.resource/resource-state? |
              assert= false $ respo.resource/resource-state? $ &{}
              assert= false $ respo.resource/resource-state? $ Result :ok 1
            :tags $ #{} :regression :unit
      :ns $ %{} 'NsEntry
        :doc "|Immutable async resource helpers. Network completion emits ResourceAction values; applications keep ResourceState in their own store and apply resource-reducer from the updater."
        :code $ quote $ ns respo.resource
          :require
            respo.util.detect :refer $ expect-function
            js-ffi.shared :as shared
    'respo.schema $ %{} 'FileEntry
      :defs $ {}
        '*dispatch-op $ %{} 'CodeEntry
          :code $ quote $ deftype-slot :dispatch-op
          :schema $ quote Dynamic
        '*test-patches $ %{} 'CodeEntry
          :code $ quote $ defref *test-patches ([])
          :schema $ quote $ Ref (List DomPatch)
          :tags $ #{} :internal
        'AttrValue $ %{} 'CodeEntry
          :code $ quote $ defunion AttrValue Bool Number String Tag
            List $ Tuple respo.schema/StyleKey respo.schema/CssValue
          :schema $ quote UnionDef
        'ChildNode $ %{} 'CodeEntry
          :code $ quote $ defunion ChildNode respo.schema/Element respo.schema/Component respo.schema/RenderNode (Option respo.schema/ChildPresent)
          :schema $ quote UnionDef
        'ChildPair $ %{} 'CodeEntry
          :code $ quote $ defstruct ChildPair (:key CoordKey)
            :node $ Option respo.schema/RenderNode
          :schema $ quote StructDef
        'ChildPresent $ %{} 'CodeEntry
          :code $ quote $ defunion ChildPresent respo.schema/Element respo.schema/Component respo.schema/RenderNode
          :schema $ quote UnionDef
        'Component $ %{} 'CodeEntry
          :code $ quote $ defstruct Component (:name Tag)
            :effects $ List respo.schema/Effect
            :listeners $ List respo.schema/RespoListener
            :tree $ Option respo.schema/RenderNode
          :schema $ quote StructDef
        'CoordKey $ %{} 'CodeEntry
          :doc "|子节点 key 与 states cursor 的单个路径元素：Tag、String 或 Number。list-> 在 props 边界校验 key 并转换成这个类型。"
          :code $ quote $ defunion CoordKey Tag String Number
          :schema $ quote UnionDef
        'CssEntryKey $ %{} 'CodeEntry
          :code $ quote $ defunion CssEntryKey Tag String Symbol
          :schema $ quote UnionDef
        'CssEntryValue $ %{} 'CodeEntry
          :code $ quote $ defunion CssEntryValue String Number Tag (Option respo.schema/CssValue) (Map respo.schema/CssEntryKey respo.schema/CssEntryValue)
          :schema $ quote UnionDef
        'CssValue $ %{} 'CodeEntry
          :doc "|CSS 声明值：字符串、数字或 Tag。数字按属性决定是否补 px，Tag 去掉冒号。缺省值写在 union 外面（nil 或 Option :none 的项在 props 边界被去掉）。"
          :code $ quote $ defunion CssValue String Number Tag
          :schema $ quote UnionDef
        'DomPatch $ %{} 'CodeEntry
          :doc "|Nominal internal command protocol shared by Respo's virtual-tree diff producers and sole DOM patch consumer."
          :code $ quote $ defenum DomPatch
            :replace-prop (List CoordKey) (List Number) Tag respo.schema/AttrValue
            :add-prop (List CoordKey) (List Number) Tag respo.schema/AttrValue
            :rm-prop (List CoordKey) (List Number) Tag
            :add-style (List CoordKey) (List Number) respo.schema/StyleKey respo.schema/CssValue
            :replace-style (List CoordKey) (List Number) respo.schema/StyleKey respo.schema/CssValue
            :rm-style (List CoordKey) (List Number) respo.schema/StyleKey
            :set-event (List CoordKey) (List Number) Tag
            :rm-event (List CoordKey) (List Number) Tag
            :add-element (List CoordKey) (List Number) respo.schema/NodeValue
            :rm-element (List CoordKey) (List Number)
            :replace-element (List CoordKey) (List Number) respo.schema/NodeValue
            :append-element (List CoordKey) (List Number) respo.schema/NodeValue
            :move-element (List Number) Number $ Option Number
            :effect-mount (List CoordKey) (List Number)
              Fn respo.dom/DomElement $ -> Unit
            :effect-unmount (List CoordKey) (List Number)
              Fn respo.dom/DomElement $ -> Unit
            :effect-update (List CoordKey) (List Number)
              Fn respo.dom/DomElement $ -> Unit
            :effect-before-update (List CoordKey) (List Number)
              Fn respo.dom/DomElement $ -> Unit
          :schema $ quote EnumDef
          :tests $ []
            %{} 'TestEntry
              :name |constructs-and-exhaustively-matches-all-variants
              :code $ quote $ let
                  coord $ [] :root
                  n-coord $ [] 0
                  element $ Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                        :features :js-ffi
                      , nil
                  run! $ fn (_target)
                    fn-type $ Fn respo.dom/DomElement $ -> Unit
                    , &unit
                  patches $ [] (DomPatch :replace-prop coord n-coord :title |next) (DomPatch :add-prop coord n-coord :title |new) (DomPatch :rm-prop coord n-coord :title) (DomPatch :add-style coord n-coord :color |red) (DomPatch :replace-style coord n-coord :color |blue) (DomPatch :rm-style coord n-coord :color) (DomPatch :set-event coord n-coord :click) (DomPatch :rm-event coord n-coord :click) (DomPatch :add-element coord n-coord element) (DomPatch :rm-element coord n-coord) (DomPatch :replace-element coord n-coord element) (DomPatch :append-element coord n-coord element) (DomPatch :move-element n-coord 0 None) (DomPatch :effect-mount coord n-coord run!) (DomPatch :effect-unmount coord n-coord run!) (DomPatch :effect-update coord n-coord run!) (DomPatch :effect-before-update coord n-coord run!)
                assert |all-variants-construct $ = 17 $ count patches
                match (&list:nth patches 16)
                  (:effect-before-update _coord _n-coord _run!) (assert |last-variant-matches true)
                  _ $ assert |last-variant-is-wrong false
              :tags $ #{} :unit
            %{} 'TestEntry (:name |move-roundtrip)
              :code $ quote $ let
                  op $ DomPatch :move-element ([] 2) 3 $ Some 1
                  text $ format-cirru-edn op
                assert= true $ includes? text |'DomPatch
                assert= true $ includes? text |'move-element
                assert= true $ includes? text |'some
              :tags $ #{} :unit
        'DomProps $ %{} 'CodeEntry
          :doc "|Typed DOM props. Every field is an Option, so a constructor lists only the props it sets and the rest are filled with none; none leaves the attribute out. Supports non-clobbering .chain-ref, .chain-on, and .attach-behavior composition via respo.hooks/DomPropsChainOps."
          :code $ quote $ defstruct DomProps (:impls Emptyable respo.hooks/DomPropsChainOps)
            :class-name $ Option String
            :style $ Option $ Map respo.schema/StyleKey respo.schema/CssEntryValue
            :value $ Option respo.schema/AttrValue
            :inner-text $ Option respo.schema/AttrValue
            :id $ Option String
            :type $ Option String
            :href $ Option String
            :src $ Option String
            :placeholder $ Option String
            :name $ Option String
            :title $ Option String
            :disabled $ Option Bool
            :checked $ Option Bool
            :spell-check $ Option Bool
            :spellcheck $ Option Bool
            :autofocus $ Option Bool
            :tab-index $ Option Number
            :read-only $ Option Bool
            :data-name $ Option String
            :data-comp $ Option String
            :role $ Option String
            :aria-label $ Option String
            :aria-labelledby $ Option String
            :aria-describedby $ Option String
            :aria-hidden $ Option Bool
            :selected $ Option Bool
            :target $ Option String
            :on-click $ Option respo.schema/EventHandler
            :on-input $ Option respo.schema/EventHandler
            :on-focus $ Option respo.schema/EventHandler
            :on-blur $ Option respo.schema/EventHandler
            :on-keydown $ Option respo.schema/EventHandler
            :on-keyup $ Option respo.schema/EventHandler
            :on-change $ Option respo.schema/EventHandler
            :on-mousedown $ Option respo.schema/EventHandler
            :on-paste $ Option respo.schema/EventHandler
            :on-mouseup $ Option respo.schema/EventHandler
            :on-scroll $ Option respo.schema/EventHandler
            :innerHTML $ Option String
            :rel $ Option String
            :defer $ Option Bool
            :on $ Option $ Map Tag (JsNullish respo.schema/EventHandler)
            :alt $ Option String
            :draggable $ Option Bool
            :content $ Option String
            :charset $ Option String
            :multiple $ Option Bool
            :accept $ Option String
            :ref $ Option $ Fn (JsNullish respo.dom/DomElement) (-> Unit) (:features :io :state)
            :toolname $ Option String
            :tooldescription $ Option String
            :toolparamdescription $ Option String
            :toolautosubmit $ Option Bool
            :attrs $ Option $ Map Tag respo.schema/AttrValue
          :schema $ quote StructDef
        'DomProps-Emptyable $ %{} 'CodeEntry
          :doc "|Emptyable implementation for DomProps so typed DOM props satisfy the compile-time PropsInput constraint."
          :code $ quote $ defimpl DomProps Emptyable
            .empty $ fn (_self) (DomProps)
          :schema $ quote Impl
        'Effect $ %{} 'CodeEntry
          :code $ quote $ defstruct Effect (:name Tag)
            :coord $ List CoordKey
            :args $ List respo.schema/StateValue
            :method $ Fn (List respo.schema/StateValue) respo.schema/EffectParams $ -> Unit
          :schema $ quote StructDef
        'EffectParams $ %{} 'CodeEntry
          :doc "|Lifecycle values Respo passes to an effect method: `:action` (`:mount`, `:before-update`, `:update` or `:unmount`), the component's root DOM element as `:target`, and `:at-place?`. `defeffect` binds them to the names you write, so `(action el at-place?)` still works."
          :code $ quote $ defstruct EffectParams (:action Tag) (:target respo.dom/DomElement) (:at-place? Bool)
          :schema $ quote StructDef
        'Element $ %{} 'CodeEntry
          :code $ quote $ defstruct Element (:name Tag)
            :coord $ Option $ List CoordKey
            :attrs $ List $ Tuple Tag respo.schema/AttrValue
            :style $ List $ Tuple respo.schema/StyleKey respo.schema/CssValue
            :event $ Map Tag $ JsNullish respo.schema/EventHandler
            :children $ List respo.schema/ChildPair
            :ref $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
          :schema $ quote StructDef
        'EventConfig $ %{} 'CodeEntry
          :doc "|Mount-time event policy: whether Respo stops propagation, and whether handlers use on* properties or independent native listeners."
          :code $ quote $ defstruct EventConfig (:stop-propagation? Bool) (:listener-mode respo.schema/ListenerMode)
          :schema $ quote StructDef
        'EventHandler $ %{} 'CodeEntry
          :doc "|Event callback type. Respo delivers a RespoEvent and the application dispatch function for the entry's :dispatch-op type. This is a type alias, not a runtime callback value."
          :code $ quote $ deftype EventHandler
            Fn RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'KeyboardInfo $ %{} 'CodeEntry
          :doc "|Keyboard fields of a :keydown, :keyup or :keypress event, read with respo.core/keyboard-info."
          :code $ quote $ defstruct KeyboardInfo (:key String) (:code String) (:ctrl? Bool) (:meta? Bool) (:alt? Bool) (:shift? Bool)
          :schema $ quote StructDef
        'ListenerMode $ %{} 'CodeEntry
          :doc "|Event installation policy. :property preserves the existing on* property behavior; :add-event-listener preserves external property handlers and registers independent Respo callbacks."
          :code $ quote $ defenum ListenerMode (:property) (:add-event-listener)
          :schema $ quote EnumDef
        'NodeValue $ %{} 'CodeEntry
          :doc "|A render node payload without its RenderNode tag: an Element or a Component. respo.util.detect/as-render-node wraps it back."
          :code $ quote $ defunion NodeValue respo.schema/Element respo.schema/Component
          :schema $ quote UnionDef
        'OpaqueValue $ %{} 'CodeEntry
          :code $ quote $ defstruct OpaqueValue
          :schema $ quote StructDef
        'RenderNode $ %{} 'CodeEntry (:doc "|渲染节点的具名并集；每个变体保留具体 Element 或 Component payload。")
          :code $ quote $ defenum RenderNode (:element respo.schema/Element) (:component respo.schema/Component)
          :schema $ quote EnumDef
        'RespoError $ %{} 'CodeEntry
          :doc "|Structured Respo runtime error carrying logical component/key path (coord), DOM index path (n-coord), operation kind, diagnostic detail, and actionable hint."
          :code $ quote $ defstruct RespoError (:kind Tag) (:op Tag)
            :coord $ List CoordKey
            :n-coord $ List Number
            :detail String
            :hint String
          :schema $ quote StructDef
        'RespoEvent $ %{} 'CodeEntry
          :doc "|Event value passed to event handlers (see EventHandler), built by event->edn. `:type` is the event name as a Tag and `:original-event` / `:event` hold the native event; fields that do not apply to the event type are nil. Read fields with `(:value e)`, or use event-value, event-checked? and keyboard-info for checked reads."
          :code $ quote $ defstruct RespoEvent (:type Tag)
            :value $ JsNullish respo.schema/AttrValue
            :checked $ JsNullish Bool
            :original-event respo.dom/DomEvent
            :event respo.dom/DomEvent
            :key $ JsNullish String
            :code $ JsNullish String
            :key-code $ JsNullish Number
            :keycode $ JsNullish Number
            :ctrl? $ JsNullish Bool
            :meta? $ JsNullish Bool
            :alt? $ JsNullish Bool
            :shift? $ JsNullish Bool
            :msg $ JsNullish String
          :schema $ quote StructDef
        'RespoListener $ %{} 'CodeEntry
          :doc "|A component listener receives an application-defined enum event and the unchanged application dispatch function. The handler result is ignored."
          :code $ quote $ defstruct RespoListener (:name Tag)
            :handler $ Fn Any
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote StructDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue Bool Number String Tag Symbol Buffer respo.schema/OpaqueValue respo.schema/Element respo.schema/Component respo.schema/Effect respo.schema/RespoListener respo.schema/EventConfig (Option respo.schema/StateValue) (List respo.schema/StateValue) (Set respo.schema/StateValue) (Map respo.schema/StateValue respo.schema/StateValue)
          :schema $ quote UnionDef
        'States $ %{} 'CodeEntry
          :doc "|组件 states 树的类型别名 Map respo.schema/StateValue respo.schema/StateValue；:cursor 存当前路径，:data 存组件状态，其余键是子分支。此名称仅用于类型，不是运行时空 Map。"
          :code $ quote $ deftype States (Map respo.schema/StateValue respo.schema/StateValue)
        'StyleKey $ %{} 'CodeEntry
          :code $ quote $ defunion StyleKey Tag String
          :schema $ quote UnionDef
        'TextStyle $ %{} 'CodeEntry
          :doc "|Optional style argument of `respo.core/<>`: a class-name String or a style map."
          :code $ quote $ defunion TextStyle String (Map Tag respo.schema/CssValue)
          :schema $ quote UnionDef
        'cache-info $ %{} 'CodeEntry
          :code $ quote $ def cache-info
            {} (:value None) (:initial-loop None) (:last-hit None)
              :hit-times $ Some 0
          :schema $ quote $ Map Tag (Option Number)
        'dev? $ %{} 'CodeEntry
          :doc "|Boolean flag indicating if the application is running in development mode."
          :code $ quote $ def dev?
            &= |dev $
              get-env |mode
              , .unwrap-or |release
          :schema $ quote Bool
        'effect $ %{} 'CodeEntry
          :code $ quote $ def effect
            Effect :name :effect :coord ([]) :args ([]) :method $ fn (_args _params) &unit
          :schema $ quote Effect
        'format-coord $ %{} 'CodeEntry
          :doc "|Format a logical Respo coordinate (component names and keyed child segments) into a readable breadcrumb path."
          :code $ quote $ defn format-coord (coord)
            if (empty? coord) |<root> $ .join-string
              map coord $ fn (segment)
                match segment
                  (Tag t) (calcit.core/to-string t)
                  (String s) s
                  (Number n) (calcit.core/to-string n)
              , "| > "
          :schema $ quote $ Fn (List CoordKey) (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |formats-empty-and-nested-coords)
            :code $ quote $ do
              assert= |<root> $ respo.schema/format-coord $ []
              assert= "|comp-container > comp-list > item-42 > 0" $ respo.schema/format-coord $ [] :comp-container :comp-list |item-42 0
        'format-respo-error $ %{} 'CodeEntry
          :doc "|Format a structured RespoError into a human-readable diagnostic message suitable for both development and minified production environments."
          :code $ quote $ defn format-respo-error (err)
            let
                kind $ :kind err
                op $ :op err
                coord $ :coord err
                n-coord $ :n-coord err
                detail $ :detail err
                hint $ :hint err
                headline $ match kind (:missing-patch-target "|[Respo] missing DOM patch target") (:missing-move-source "|[Respo] missing move source element") (:missing-move-anchor "|[Respo] missing move anchor element") (:missing-mount-target |[Respo/render!]-expected-mount-target) (:empty-component-tree "|[Respo] expected-component-tree-for-dom-element") (:event-handler-error "|[Respo] error in event handler") (:effect-error "|[Respo] error in effect")
                  _ $ str "|[Respo] error (" kind "|)"
                coord-line $ if (empty? coord) | $ str "|\n  component: " (format-coord coord)
                n-coord-line $ if (empty? n-coord) | $ str "|\n  n-coord:   " (to-lispy-string n-coord)
                detail-line $ if (empty? detail) | $ str "|\n  detail:    " detail
                hint-line $ if (empty? hint) | $ str "|\n  hint:      " hint
              str headline coord-line "|\n  op:        " op n-coord-line detail-line hint-line
          :schema $ quote $ Fn RespoError (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |formats-structured-patch-error)
            :code $ quote $ let
                coord $ assert-type ([] :comp-container :comp-row |task-1) (List CoordKey)
                n-coord $ [] 1 2 0
                err $ respo.schema/RespoError :kind :missing-patch-target :op :replace-prop :coord coord :n-coord n-coord :detail "|key=:value; failed at depth 2/3 on <div.list> (children=1)" :hint "|Check :inner-text/:innerHTML mixed with children or duplicate keys."
                msg $ respo.schema/format-respo-error err
              assert "|contains headline" $ includes? msg "|[Respo] missing DOM patch target"
              assert "|contains component breadcrumb" $ includes? msg "|comp-container > comp-row > task-1"
              assert "|contains op" $ includes? msg |:replace-prop
              assert "|contains n-coord" $ includes? msg "|([] 1 2 0)"
              assert "|contains detail" $ includes? msg "|<div.list> (children=1)"
              assert "|contains hint" $ includes? msg "|duplicate keys"
        'state-value $ %{} 'CodeEntry
          :code $ quote $ defn state-value (x) (unsafe-coerce x respo.schema/StateValue)
          :schema $ quote $ Fn Input (-> StateValue) (:generics Input) (:features :erased-cache :js-ffi)
        'typed-listener $ %{} 'CodeEntry
          :doc "|Build a RespoListener from a checked event decoder and a handler with the concrete event type. Unknown events are ignored; the framework AnyEnum boundary stays inside this factory."
          :code $ quote $ defn typed-listener (name decode handler)
            RespoListener :name name :handler $ fn (event dispatch!)
              match (decode event)
                (:ok value) (handler value dispatch!)
                (:err _message) &unit
          :schema $ quote $ Fn Tag
            Fn Any $ -> $ Result T String
            Fn T
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
            -> RespoListener
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |typed-event-and-unknown)
            :code $ quote $ let
                seen $ ref $ assert-type None (Option Tag)
                listener $ respo.schema/typed-listener :demo
                  fn (raw)
                    match (any:downcast raw respo.app.schema/Op)
                      (:some op)
                        assert-type (Result :ok op) (Result respo.app.schema/Op String)
                      (:none)
                        assert-type (Result :err |unknown) (Result respo.app.schema/Op String)
                  fn (value _dispatch!)
                    fn-type $ Fn respo.app.schema/Op
                      Fn *dispatch-op (-> Unit) (:features :state :io)
                      -> Unit
                    match value
                      (:clear)
                        reset! seen $ Some :clear
                      _ &unit
                    , &unit
                handler $ :handler listener
                dispatch! $ fn (op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :state :io)
                  , &unit
              handler
                any:box $ respo.app.schema/Op :clear
                , dispatch!
              assert= (Some :clear) @seen
              handler (any:box :unknown) dispatch!
              assert= (Some :clear) @seen
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.schema
    'respo.schema.listener $ %{} 'FileEntry
      :defs $ {}
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.schema.listener
    'respo.test.dom $ %{} 'FileEntry
      :defs $ {}
        '*test-dispatched $ %{} 'CodeEntry
          :code $ quote $ defref *test-dispatched ([])
          :schema $ quote $ Ref (List *dispatch-op)
        '*test-later-dispatched $ %{} 'CodeEntry
          :code $ quote $ defref *test-later-dispatched ([])
          :schema $ quote $ Ref (List *dispatch-op)
        '*test-mounts $ %{} 'CodeEntry
          :code $ quote $ defref *test-mounts ([])
          :schema $ quote $ Ref (List respo.dom/DomElement)
        '*test-refs $ %{} 'CodeEntry
          :code $ quote $ defref *test-refs ([])
          :schema $ quote $ Ref (List respo.dom/DomElement)
        'TestOp $ %{} 'CodeEntry
          :code $ quote $ defenum TestOp (:tag Tag)
          :schema $ quote EnumDef
        'accept-dom-patches $ %{} 'CodeEntry
          :doc "|Typed test boundary used by compile-negative checks to prove application operations cannot be passed as DOM patches."
          :code $ quote $ defn accept-dom-patches (patches) &unit
          :schema $ quote $ Fn (List respo.schema/DomPatch) (-> Unit)
        'comp-event-shell $ %{} 'CodeEntry
          :code $ quote $ respo.core/defcomp comp-event-shell (tree) tree
          :schema $ quote $ Fn respo.schema/Element (-> respo.schema/Component)
        'fixture-entry! $ %{} 'CodeEntry
          :code $ quote $ defn fixture-entry! ()
            let
                _k1 respo.render.effect/collect-unmounting
                _k2 respo.util.format/purify-element
                _k3 respo.util.format/coerce-element
                _k4 respo.util.format/coerce-component
                _k5 respo.util.format/purify-events
                _k6 respo.render.html/make-string
                _k7 respo.render.html/coerce-pairs
                _k8 respo.render.html/props->html
              with-fixture-events
                with-fixture-children
                  respo.core/div $ {}
                  [] $ respo.util.detect/make-child-pair |child $ with-fixture-ref
                    respo.core/span $ {}
                    fn (_target)
                      fn-type $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                      , &unit
                {} $ :click $ fn (_event _dispatch!) &unit
              , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi) (:open :decode)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! (root-host html-host)
            assert |typed-DOM-host-traverses-nested-child $ = &unit $ compare-to-dom!
              div ({})
                span $ {}
              , root-host
            assert |typed-DOM-host-reads-innerHTML $ = &unit $ compare-to-dom!
              div $ {} $ :innerHTML |<b>x</b>
              , html-host
            assert= |backgroundColor $ dashed->camel |background-color
            assert= |fontSize $ dashed->camel |font-size
            assert= |spellcheck $ dashed->camel |spell-check
            println |typed-DOM-host-contract-ok
            svg-host-smoke!
            assert= true $
              dom-ffi/query-selector |#respo-query-missing
              , .none?
            , &unit
          :schema $ quote $ Fn browser/DomElementHost browser/DomElementHost (-> Unit) (:features :io :js-ffi :state)
        'svg-host-smoke! $ %{} 'CodeEntry
          :code $ quote $ defn svg-host-smoke! ()
            let
                child $ with-attrs
                  create-element :rect $ {}
                  {} (:fill |red)
                    :strokeWidth $ to-string 2
                root $ with-attrs
                  create-element :svg ({}) child $ create-element :foreignObject ({})
                    create-element :div $ {}
                  {} $ :width $ to-string 320
              let
                  host $ make-element root
                    fn (_name)
                      fn (_event _coord) &unit
                    []
                    , false
                append-element host
                  with-attrs
                    create-element :circle $ {}
                    {} $ :r $ to-string 5
                  fn (_name)
                    fn (_event _coord) &unit
                  []
                , host
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi :state)
        'verify-component-event-coords! $ %{} 'CodeEntry
          :doc "|DOM regression for component to element and element to component switches, including an identical nested defcomp child. Root and descendant clicks must resolve the current handlers; removed focus handlers must stay removed."
          :code $ quote $ defn verify-component-event-coords! (mount root child click!)
            let
                dispatched $ do
                  reset! *test-dispatched $ assert-type ([]) (List *dispatch-op)
                  , *test-dispatched
                dispatch! $ fn (op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :state)
                  respo.core/append-dynamic! dispatched op
                make-click $ fn (op)
                  fn-type $ Fn Tag $ ->
                    Fn respo.schema/RespoEvent
                      Fn *dispatch-op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                  fn (_event d!)
                    d! $ respo.app.schema/Op :add $ to-string op
                noop-focus $ fn (_event _d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn *dispatch-op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  , &unit
                child-tree $ comp-event-shell $ span
                  {} $ :on-click $ make-click :child
                wrapped $ comp-event-shell $ div
                  {}
                    :on-click $ make-click :wrapped-root
                    :on-focus noop-focus
                  , child-tree
                plain $ div
                  {} $ :on-click $ make-click :plain-root
                  , child-tree
                rewrapped $ comp-event-shell $ div
                  {} $ :on-click $ make-click :rewrapped-root
                  , child-tree
                make-app $ fn (tree)
                  fn-type $ Fn respo.schema/NodeValue $ -> respo.schema/Component
                  respo.schema/Component :name :coord-fixture :effects ([]) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node tree
              respo.core/realize-ssr! mount (make-app wrapped) dispatch!
              click! root
              click! child
              assert |wrapped-events-before-switch $ &=
                [] (respo.app.schema/Op :add |wrapped-root) (respo.app.schema/Op :add |child)
                , @dispatched
              respo.core/render! mount (make-app plain) dispatch!
              click! root
              click! child
              assert |component-to-element-refreshes-descendant-coords $ &=
                [] (respo.app.schema/Op :add |wrapped-root) (respo.app.schema/Op :add |child) (respo.app.schema/Op :add |plain-root) (respo.app.schema/Op :add |child)
                , @dispatched
              respo.core/render! mount (make-app rewrapped) dispatch!
              click! root
              click! child
              assert |element-to-component-refreshes-descendant-coords $ &=
                [] (respo.app.schema/Op :add |wrapped-root) (respo.app.schema/Op :add |child) (respo.app.schema/Op :add |plain-root) (respo.app.schema/Op :add |child) (respo.app.schema/Op :add |rewrapped-root) (respo.app.schema/Op :add |child)
                , @dispatched
              , &unit
          :schema $ quote $ Fn respo.dom/DomElement respo.dom/DomElement respo.dom/DomElement
            Fn respo.dom/DomElement $ -> Unit
            -> Unit
            :features :erased-cache :io :js-ffi :state
        'verify-dom-regressions! $ %{} 'CodeEntry
          :code $ quote $ defn verify-dom-regressions! (mount root child click!)
            let
                _k1 respo.app.schema/store
                _k2 respo.app.schema/task
                _k3 dom-ffi/effect-element
                _k4 respo.comp.space/comp-space
                _k5 respo.comp.space/space-x
                _k6 respo.comp.space/space-y
                _k7 respo.comp.space/=<
              verify-realize-ssr-ref! mount root child click!
              verify-component-event-coords! mount root child click!
          :schema $ quote $ Fn respo.dom/DomElement respo.dom/DomElement respo.dom/DomElement
            Fn respo.dom/DomElement $ -> Unit
            -> Unit
            :features :io :js-ffi :state
            :open :decode
        'verify-realize-ssr-ref! $ %{} 'CodeEntry
          :doc "|SSR adoption regression: preserve root and descendant DOM nodes, attach click handlers immediately, update shared dispatch and handlers on later renders, and run the ref and mount effect exactly once."
          :code $ quote $ defn verify-realize-ssr-ref! (mount root child click!)
            let
                refs $ do
                  reset! *test-refs $ assert-type ([]) (List respo.dom/DomElement)
                  , *test-refs
                mounts $ do
                  reset! *test-mounts $ assert-type ([]) (List respo.dom/DomElement)
                  , *test-mounts
                dispatched $ do
                  reset! *test-dispatched $ assert-type ([]) (List *dispatch-op)
                  , *test-dispatched
                later-dispatched $ do
                  reset! *test-later-dispatched $ assert-type ([]) (List *dispatch-op)
                  , *test-later-dispatched
                dispatch! $ fn (op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :state)
                  respo.core/append-dynamic! dispatched op
                later-dispatch! $ fn (op)
                  fn-type $ Fn *dispatch-op (-> Unit) (:features :state)
                  respo.core/append-dynamic! later-dispatched op
                ref! $ fn (target)
                  fn-type $ Fn respo.dom/DomElement $ -> Unit
                  respo.core/append-dynamic! refs target
                mount-effect $ respo.core/effect-on-mount $ fn (target) (respo.core/append-dynamic! mounts target)
                make-component $ fn (op)
                  fn-type $ Fn Tag $ -> respo.schema/Component
                  let
                      handler $ fn (_event d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ respo.app.schema/Op :add $ to-string op
                      child-element $ span $ respo.schema/DomProps :on-click (Some handler)
                      element $ div
                        {}
                          :on-click $ respo.schema/state-value handler
                          :ref $ respo.schema/state-value ref!
                        , child-element
                    respo.schema/Component :name :ssr-fixture :effects ([] mount-effect) :listeners ([]) :tree $ Some $ respo.util.detect/as-render-node element
                component $ make-component :adopted
              assert= |<div><span></span></div> $ respo.render.html/make-string component
              respo.core/realize-ssr! mount component dispatch!
              assert |SSR-ref-receives-adopted-root $ &= ([] root) @refs
              assert |SSR-mount-effect-runs-once $ &= ([] root) @mounts
              click! root
              click! child
              assert |SSR-events-work-during-adoption $ &=
                [] (respo.app.schema/Op :add |adopted) (respo.app.schema/Op :add |adopted)
                , @dispatched
              respo.core/render! mount component later-dispatch!
              click! root
              click! child
              assert |SSR-first-render-updates-dispatch $ &=
                [] (respo.app.schema/Op :add |adopted) (respo.app.schema/Op :add |adopted)
                , @later-dispatched
              respo.core/render! mount (make-component :updated) later-dispatch!
              click! root
              click! child
              assert |SSR-later-render-updates-handlers $ &=
                [] (respo.app.schema/Op :add |adopted) (respo.app.schema/Op :add |adopted) (respo.app.schema/Op :add |updated) (respo.app.schema/Op :add |updated)
                , @later-dispatched
              assert |SSR-old-dispatch-is-no-longer-used $ &=
                [] (respo.app.schema/Op :add |adopted) (respo.app.schema/Op :add |adopted)
                , @dispatched
              assert |SSR-ref-is-not-remounted $ &= ([] root) @refs
              assert |SSR-effect-is-not-remounted $ &= ([] root) @mounts
              , &unit
          :schema $ quote $ Fn respo.dom/DomElement respo.dom/DomElement respo.dom/DomElement
            Fn respo.dom/DomElement $ -> Unit
            -> Unit
            :features :erased-cache :io :js-ffi :state
        'with-fixture-children $ %{} 'CodeEntry
          :doc "|测试专用：通过静态 Element/ChildPair 合同构造合法 fixture，不是开放输入的 decoder。"
          :code $ quote $ defn with-fixture-children (element children) (element.assoc :children children)
          :schema $ quote $ Fn respo.schema/Element (List respo.schema/ChildPair) (-> respo.schema/Element)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-order-and-input)
            :code $ quote $ let
                element $ respo.core/div $ {}
                children $ []
                  respo.util.detect/make-child-pair |first $ respo.core/span $ {}
                  respo.schema/ChildPair :key |empty :node None
                changed $ with-fixture-children element children
              assert= children $ :children changed
              assert= 0 $ count $ :children element
              assert= :div $ :name changed
            :tags $ #{} :unit
        'with-fixture-events $ %{} 'CodeEntry (:doc "|测试专用：保留合法 Tag/nullable Fn 事件表，不是开放输入的 decoder。")
          :code $ quote $ defn with-fixture-events (element events) (element.assoc :event events)
          :schema $ quote $ Fn respo.schema/Element
            Map Tag $ JsNullish respo.schema/EventHandler
            -> respo.schema/Element
          :tests $ [] $ %{} 'TestEntry (:name |preserves-callback-and-null)
            :code $ quote $ let
                element $ respo.core/span $ {}
                callback $ respo.core/event-fn (_e _d!) &unit
                null-handler $ fn ()
                  fn-type $ Fn
                    -> $ JsNullish respo.schema/EventHandler
                    :features :js-ffi
                  , nil
                events $ assert-type
                  {} (:click callback)
                    :focus $ null-handler
                  Map Tag $ JsNullish respo.schema/EventHandler
                changed $ with-fixture-events element events
              assert= events $ :event changed
              assert= 0 $ count $ :event element
              assert= :span $ :name changed
            :tags $ #{} :unit
        'with-fixture-ref $ %{} 'CodeEntry
          :doc "|测试专用：给元素设置 DOM ref 回调（或 nil），经过静态证明的字段更新，供 JS 测试替代动态 assoc。"
          :code $ quote $ defn with-fixture-ref (element ref!) (element.assoc :ref ref!)
          :schema $ quote $ Fn respo.schema/Element
            JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
            -> respo.schema/Element
          :tests $ [] $ %{} 'TestEntry (:name |sets-and-clears-ref)
            :code $ quote $ let
                element $ respo.core/span $ {}
                callback $ fn (_target)
                  fn-type $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                  , &unit
                changed $ with-fixture-ref element callback
              assert |ref-identity-preserved $ identical? callback $ :ref changed
              assert |original-ref-untouched $ js-nullish? $ :ref element
              assert |ref-cleared $ js-nullish? $ :ref
                with-fixture-ref changed $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                      :features :js-ffi
                    , nil
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.test.dom $ :require
          respo.core :refer $ div span create-element with-attrs
          respo.util.dom :refer $ compare-to-dom!
          js-ffi.browser :as browser
          respo.util.format :refer $ dashed->camel
          respo.render.dom :refer $ make-element
          respo.render.patch :refer $ append-element
          respo.ffi.browser :as dom-ffi
    'respo.test.main $ %{} 'FileEntry
      :defs $ {}
        '*async-checks $ %{} 'CodeEntry
          :code $ quote $ defref *async-checks 0
          :schema $ quote $ Ref Number
        'effect-list-body-component $ %{} 'CodeEntry
          :code $ quote $ respo.core/defcomp effect-list-body-component ()
            []
              respo.core/effect-on-mount $ fn (_target) &unit
              respo.core/span $ {} $ :inner-text |ready
          :schema $ quote $ Fn (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |extracts-effects-and-keeps-struct-tree)
            :code $ quote $ let
                component $ effect-list-body-component
                tree-option $ respo.util.detect/component-tree component
              match tree-option
                (:none) (assert |effect-list-body-has-tree false)
                (:some tree)
                  assert |effect-list-body-keeps-a-struct-tree $ and (respo.util.detect/element? tree)
                    &= :span $ respo.util.detect/element-name $ respo.util.detect/as-element tree
              assert |one-effect-is-extracted $ = 1 $ count (respo.util.detect/component-effects component)
            :tags $ #{} :unit
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (reset! *async-checks 0)
            let
                tree $ div $ {} (:value "|a\"b\"c") (:data-name |y)
                  :style $ {} $ :content "|d\"e\"f"
              assert |JS-HTML-keeps-escaped-attributes-and-styles $ = "|<div data-name=\"y\" style=\"content:d&quot;e&quot;f;\" value=\"a&quot;b&quot;c\"></div>" $ make-string tree
            assert |JS-SSR-omits-ref-callbacks $ = |<div></div> $ make-string
              div $ {} $ :ref
                fn (_target)
                  fn-type $ Fn (JsNullish respo.dom/DomElement) (-> Unit) (:features :js-ffi)
                  , &unit
            assert |Node-without-Canvas-uses-zero-width $ = 0 $ text-width |demo 16 |sans-serif
            let
                render-count $ ref 0
                schedule! $ make-render-scheduler
                  fn () (swap! render-count inc) &unit
                  , None
              schedule!
              schedule!
              shared/queue-microtask! $ fn () (swap! *async-checks inc)
                assert |default-JS-scheduler-coalesces-microtasks $ = 1 @render-count
            let
                calls $ ref 0
                actions $ ref $ assert-type ([])
                  List $ respo.resource/ResourceAction JsValue JsValue
                request-id $ load-resource!
                  fn () (swap! calls inc) |ready
                  fn (action)
                    fn-type $ Fn (respo.resource/ResourceAction JsValue JsValue) (-> Unit) (:features :js-ffi :state)
                    swap! actions conj action
                    , &unit
              assert |resource-fetcher-runs-once $ = 1 @calls
              match (first @actions)
                (:some first-action)
                  assert |resource-load-starts-synchronously $ = (resource-started request-id) first-action
                (:none) (assert |resource-load-starts-synchronously false)
              shared/queue-microtask! $ fn () (swap! *async-checks inc)
                match (get @actions 1)
                  (:some second-action)
                    assert |resolved-resource-emits-ready $ =
                      resource-ready request-id $ js-value:from |ready
                      , second-action
                  (:none) (assert |resolved-resource-emits-ready false)
            let
                actions $ ref $ assert-type ([])
                  List $ respo.resource/ResourceAction JsValue JsValue
                request-id $ load-resource!
                  fn () $ raise |offline
                  fn (action)
                    fn-type $ Fn (respo.resource/ResourceAction JsValue JsValue) (-> Unit) (:features :js-ffi :state)
                    swap! actions conj action
                    , &unit
              assert |sync-fetch-failure-emits-two-actions $ = 2 $ count @actions
              match (last @actions)
                (:some last-action)
                  match last-action
                    (:failed failed-id error)
                      do
                        assert |failed-action-keeps-request-id $ = request-id failed-id
                        assert |sync-failure-keeps-error-message $ = |offline $ :message (shared/normalize-error error)
                    _ $ assert |expected-failed-resource-action false
                (:none) (assert |expected-failed-resource-action false)
            let
                actions $ ref $ assert-type ([])
                  List $ respo.resource/ResourceAction JsValue JsValue
                request-id $ load-resource!
                  fn () |ready
                  fn (action)
                    fn-type $ Fn (respo.resource/ResourceAction JsValue JsValue) (-> Unit) (:features :js-ffi :state)
                    swap! actions conj action
                    match action
                      (:ready _id _value) (raise |emit-ready-failed)
                      _ &unit
              shared/queue-microtask! $ fn () $ shared/queue-microtask!
                fn () (swap! *async-checks inc)
                  match (last @actions)
                    (:some last-action)
                      match last-action
                        (:failed failed-id error)
                          do
                            assert |emitter-failure-keeps-request-id $ = request-id failed-id
                            assert |emitter-failure-is-dispatched $ = |emit-ready-failed $ :message (shared/normalize-error error)
                        _ $ assert |expected-emitter-failure-action false
                    (:none) (assert |expected-emitter-failure-action false)
            browser/set-timeout!
              fn () $ assert |all-async-checks-ran $ = 3 @*async-checks
              , 0
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'nil-body-component $ %{} 'CodeEntry
          :code $ quote $ respo.core/defcomp nil-body-component () None
          :schema $ quote $ Fn (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |normalizes-nil-body-to-renderable-span)
            :code $ quote $ let
                component $ nil-body-component
                tree-option $ respo.util.detect/component-tree component
              match tree-option
                (:none) (assert |nil-body-should-produce-a-tree false)
                (:some tree)
                  assert |nil-body-becomes-renderable-span $ &= :span $ respo.util.detect/element-name (respo.util.detect/as-element tree)
            :tags $ #{} :unit
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (println |reload.) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'show-body-component $ %{} 'CodeEntry
          :doc "|Regression for an implicit nil branch: a component body and an element child built with `show` and no fallback."
          :code $ quote $ respo.core/defcomp show-body-component (visible?)
            respo.core/show visible? $ div ({})
              respo.core/show visible? $ div $ {}
              respo.core/button ({})
                respo.core/show visible? $ div $ {}
              respo.core/show (not visible?)
                div $ {}
          :schema $ quote $ Fn Bool (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |show-without-fallback-renders-or-skips)
            :code $ quote $ do
              match
                respo.util.detect/component-tree $ show-body-component true
                (:none) (assert |shown-body-should-produce-a-tree false)
                (:some tree)
                  do
                    assert |shown-body-is-div $ &= :div $ respo.util.detect/element-name (respo.util.detect/as-element tree)
                    assert |hidden-child-is-skipped $ &= 2 $ count
                      :children $ respo.util.detect/as-element tree
              match
                respo.util.detect/component-tree $ show-body-component false
                (:none) (assert |hidden-body-should-produce-a-tree false)
                (:some tree)
                  assert |hidden-body-becomes-span $ &= :span $ respo.util.detect/element-name (respo.util.detect/as-element tree)
            :tags $ #{} :unit
        'show-effect-body-component $ %{} 'CodeEntry
          :doc "|Regression: an effect list body whose render node comes from `show`, plus keyed children from `for-keyed`."
          :code $ quote $ respo.core/defcomp show-effect-body-component (visible?)
            []
              respo.core/effect-on-update ([] visible?)
                fn (_target) &unit
              respo.core/show visible? $ respo.core/list-> ({})
                respo.core/for-keyed ([] :a :b)
                  fn (item) item
                  fn (item _idx)
                    respo.core/show (= item :a)
                      div $ {}
          :schema $ quote $ Fn Bool (-> respo.schema/Component)
          :tests $ [] $ %{} 'TestEntry (:name |show-in-effect-list-body-renders)
            :code $ quote $ match
              respo.util.detect/component-tree $ show-effect-body-component true
              (:none) (assert |effect-body-should-produce-a-tree false)
              (:some tree)
                assert |effect-body-keeps-shown-node $ not $ &= :span
                  respo.util.detect/element-name $ respo.util.detect/as-element tree
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.test.main $ :require
          respo.core :refer $ div make-render-scheduler
          respo.render.html :refer $ make-string
          respo.util.dom :refer $ text-width
          respo.resource :refer $ load-resource! resource-started resource-ready
          js-ffi.shared :as shared
          js-ffi.browser :as browser
    'respo.util.detect $ %{} 'FileEntry
      :defs $ {}
        '=seq $ %{} 'CodeEntry (:doc "|Recursively checks if two sequences are equal.")
          :code $ quote $ defn =seq (xs ys)
            match (destruct-list xs)
              (:none) (empty? ys)
              (:some x rest-x)
                match (destruct-list ys)
                  (:none) false
                  (:some y rest-y)
                    if (&= x y) (recur rest-x rest-y) false
          :schema $ quote $ Fn (List A) (List B) (-> Bool) (:generics A B)
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-values)
            :code $ quote $ do
              assert= true $ respo.util.detect/=seq ([]) ([])
              assert= true $ respo.util.detect/=seq
                []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , false 0 |
                []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , false 0 |
              assert= false $ respo.util.detect/=seq
                [] $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                [] false
              assert= false $ respo.util.detect/=seq ([])
                [] $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= false $ respo.util.detect/=seq
                [] $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , 1
            :tags $ #{} :regression :unit
        'as-component $ %{} 'CodeEntry
          :code $ quote $ defn as-component (value)
            match (try-struct->map value)
              (:none)
                raise $ str "|as-component expected a Component, but received: " $ to-lispy-string value
              (:some _)
                struct-match value (respo.schema/Component matched matched)
                  _ _ $ raise $ str "|as-component expected a Component, but received: " (to-lispy-string value)
          :schema $ quote $ Fn Dynamic (-> schema/Component) (:open :decode)
        'as-effect $ %{} 'CodeEntry
          :code $ quote $ defn as-effect (value)
            match (try-struct->map value)
              (:none)
                raise $ str "|as-effect expected a Effect, but received: " $ to-lispy-string value
              (:some _)
                struct-match value (respo.schema/Effect matched matched)
                  _ _ $ raise $ str "|as-effect expected a Effect, but received: " (to-lispy-string value)
          :schema $ quote $ Fn Dynamic (-> schema/Effect) (:open :decode)
        'as-element $ %{} 'CodeEntry
          :code $ quote $ defn as-element (value)
            match (try-struct->map value)
              (:none)
                raise $ str "|as-element expected an Element, but received: " $ to-lispy-string value
              (:some _)
                struct-match value (respo.schema/Element matched matched)
                  _ _ $ raise $ str "|as-element expected an Element, but received: " (to-lispy-string value)
          :schema $ quote $ Fn Dynamic (-> schema/Element) (:open :decode)
        'as-listener $ %{} 'CodeEntry
          :code $ quote $ defn as-listener (value)
            match (try-struct->map value)
              (:none)
                raise $ str "|as-listener expected a RespoListener, but received: " $ to-lispy-string value
              (:some _)
                struct-match value (respo.schema/RespoListener matched matched)
                  _ _ $ raise $ str "|as-listener expected a RespoListener, but received: " (to-lispy-string value)
          :schema $ quote $ Fn Dynamic (-> schema/RespoListener) (:open :decode)
        'as-render-node $ %{} 'CodeEntry
          :doc "|在创建边界标记 Element 或 Component，保留 payload 的身份；非法节点报告组件树错误。"
          :code $ quote $ defn as-render-node (value)
            cond
                element? value
                respo.schema/RenderNode :element $ as-element value
              (component? value)
                respo.schema/RenderNode :component $ as-component value
              (render-node? value) (unsafe-coerce value respo.schema/RenderNode)
              true $ raise |invalid-component-tree
          :schema $ quote $ Fn Dynamic (-> schema/RenderNode) (:features :erased-cache) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-element-payload)
              :code $ quote $ let
                  element $ respo.core/span $ {}
                  node $ as-render-node element
                match node
                  (:element payload)
                    assert |element-identity $ identical? element payload
                  (:component _) (assert |expected-element false)
                assert |value-identity $ identical? element $ render-node-value node
              :tags $ #{} :unit
            %{} 'TestEntry (:name |preserves-component-payload-and-empty-tree)
              :code $ quote $ let
                  component $ respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
                  node $ as-render-node component
                match node
                  (:component payload)
                    assert |component-identity $ identical? component payload
                  (:element _) (assert |expected-component false)
                assert |value-identity $ identical? component $ render-node-value node
                assert |keeps-none-tree $
                  component-tree component
                  , .none?
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |invalid-component-tree) (:name |rejects-invalid-node)
              :code $ quote $ as-render-node ({})
              :tags $ #{} :unit
        'child-pair-value $ %{} 'CodeEntry
          :code $ quote $ defn child-pair-value (pair)
            match (:node pair)
              (:some node) (render-node-value node)
              (:none) (raise "|[Respo] expected present child pair node")
          :schema $ quote $ Fn schema/ChildPair (-> schema/NodeValue)
        'component-effects $ %{} 'CodeEntry
          :code $ quote $ defn component-effects (value) (:effects value)
          :schema $ quote $ Fn schema/Component
            -> $ List schema/Effect
        'component-listeners $ %{} 'CodeEntry
          :code $ quote $ defn component-listeners (value) (:listeners value)
          :schema $ quote $ Fn schema/Component
            -> $ List schema/RespoListener
        'component-name $ %{} 'CodeEntry
          :code $ quote $ defn component-name (value) (:name value)
          :schema $ quote $ Fn schema/Component (-> Tag)
        'component-tree $ %{} 'CodeEntry
          :code $ quote $ defn component-tree (value)
            (:tree value) .map respo.util.detect/render-node-value
          :schema $ quote $ Fn schema/Component
            -> $ Option schema/NodeValue
        'component? $ %{} 'CodeEntry
          :doc "|check if value is a Respo component. returns true for component records, false otherwise."
          :code $ quote $ defn component? (x)
            match (try-struct->map x)
              (:none) false
              (:some _)
                struct-match x (schema/Component _ true) (_ _ false)
          :examples $ []
            quote $ component? $ let
                comp-demo $ respo.core/defcomp comp-demo () $ respo.core/div ({})
              comp-demo
            quote $ component? $ respo.core/div ({})
            quote $ component? nil
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-nominal-identity)
            :code $ quote $ do
              assert= true $ respo.util.detect/component? $ respo.schema/Component :name :probe :effects ([]) :listeners ([])
              assert= false $ respo.util.detect/component? $ respo.schema/Element :name :div :attrs ([]) :style ([]) :event (&{}) :children ([]) :ref
                (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
              assert= false $ respo.util.detect/component? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ respo.util.detect/component? false
              assert= false $ respo.util.detect/component? 0
              assert= false $ respo.util.detect/component? |
              assert= false $ respo.util.detect/component? $ &{}
              assert= false $ respo.util.detect/component? $ Result :ok 1
            :tags $ #{} :regression :unit
        'effect-args $ %{} 'CodeEntry
          :code $ quote $ defn effect-args (value) (:args value)
          :schema $ quote $ Fn schema/Effect
            -> $ List schema/StateValue
        'effect-method $ %{} 'CodeEntry
          :code $ quote $ defn effect-method (value) (:method value)
          :schema $ quote $ Fn schema/Effect
            -> $ Fn (List schema/StateValue) schema/EffectParams $ -> Unit
        'effect-name $ %{} 'CodeEntry
          :code $ quote $ defn effect-name (value) (:name value)
          :schema $ quote $ Fn schema/Effect (-> Tag)
        'effect? $ %{} 'CodeEntry
          :doc "|Checks if the given value is a Respo Effect record."
          :code $ quote $ defn effect? (x)
            match (try-struct->map x)
              (:none) false
              (:some _)
                struct-match x (schema/Effect _ true) (_ _ false)
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-nominal-identity)
            :code $ quote $ do
              assert= true $ respo.util.detect/effect? $ respo.schema/Effect :name :probe :coord ([]) :args ([]) :method
                fn (_coord _args)
                  fn-type $ Fn (List schema/StateValue) schema/EffectParams $ -> Unit
                  , &unit
              assert= false $ respo.util.detect/effect? $ respo.schema/Component :name :probe :effects ([]) :listeners ([])
              assert= false $ respo.util.detect/effect? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ respo.util.detect/effect? false
              assert= false $ respo.util.detect/effect? 0
              assert= false $ respo.util.detect/effect? |
              assert= false $ respo.util.detect/effect? $ &{}
              assert= false $ respo.util.detect/effect? $ Result :ok 1
            :tags $ #{} :regression :unit
        'element-attrs $ %{} 'CodeEntry
          :code $ quote $ defn element-attrs (value) (:attrs value)
          :schema $ quote $ Fn schema/Element
            -> $ List $ Tuple Tag schema/AttrValue
        'element-children $ %{} 'CodeEntry
          :code $ quote $ defn element-children (value) (:children value)
          :schema $ quote $ Fn schema/Element
            -> $ List schema/ChildPair
        'element-event $ %{} 'CodeEntry
          :doc "|返回元素事件表，保留已有 nil/undefined handler 的语义；消费者在调用前排除 nullish 值。"
          :code $ quote $ defn element-event (value) (:event value)
          :schema $ quote $ Fn schema/Element
            -> $ Map Tag $ JsNullish schema/EventHandler
        'element-name $ %{} 'CodeEntry
          :code $ quote $ defn element-name (value)
            let
                element value
              :name element
          :schema $ quote $ Fn schema/Element (-> Tag)
        'element-ref $ %{} 'CodeEntry
          :code $ quote $ defn element-ref (value)
            let
                element value
              :ref element
          :schema $ quote $ Fn schema/Element
            -> $ JsNullish $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
        'element-style $ %{} 'CodeEntry
          :code $ quote $ defn element-style (value) (:style value)
          :schema $ quote $ Fn schema/Element
            -> $ List $ Tuple schema/StyleKey schema/CssValue
        'element? $ %{} 'CodeEntry
          :doc "|check if value is a Respo element. returns true for element records, false otherwise."
          :code $ quote $ defn element? (x)
            match (try-struct->map x)
              (:none) false
              (:some _)
                struct-match x (schema/Element _ true) (_ _ false)
          :examples $ []
            quote $ element? $ respo.core/div ({})
            quote $ element? $ respo.core/span
              {} $ :inner-text |text
            quote $ element? nil
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-nominal-identity)
            :code $ quote $ do
              assert= true $ respo.util.detect/element? $ respo.schema/Element :name :div :attrs ([]) :style ([]) :event (&{}) :children ([]) :ref
                (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
              assert= false $ respo.util.detect/element? $ respo.schema/Component :name :probe :effects ([]) :listeners ([])
              assert= false $ respo.util.detect/element? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ respo.util.detect/element? false
              assert= false $ respo.util.detect/element? 0
              assert= false $ respo.util.detect/element? |
              assert= false $ respo.util.detect/element? $ &{}
              assert= false $ respo.util.detect/element? $ Result :ok 1
            :tags $ #{} :regression :unit
        'expect-error-handler $ %{} 'CodeEntry (:doc "|验证错误处理回调可调用后保留 (Fn String (-> ResultValue)) 签名。")
          :code $ quote $ defn expect-error-handler (value message) (respo.util.detect/expect-function value message)
          :schema $ quote $ Fn
            Fn String $ -> ResultValue
            , String
              -> $ Fn String $ -> ResultValue
              :generics ResultValue
              :open :reflect
          :tags $ #{} :internal
        'expect-function $ %{} 'CodeEntry
          :doc "|验证值可调用后原样返回，保留调用方已有的具体函数签名；运行时仍对非法输入抛出指定消息。开放 Dynamic 输入仍需在业务边界建立具体合同。"
          :code $ quote $ defn expect-function (value message)
            let
                original value
              when
                not $ fn? value
                raise message
              , original
          :schema $ quote $ Fn Callback String (-> Callback) (:generics Callback) (:open :reflect)
          :tags $ #{} :internal
          :tests $ []
            %{} 'TestEntry (:name |preserves-concrete-callback)
              :code $ quote $ let
                  callback $ fn (n)
                    fn-type $ Fn Number $ -> Number
                    inc n
                  checked $ expect-function callback |expected-function
                assert |callback-identity-preserved $ identical? callback checked
                assert= 4 $ checked 3
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |expected-callback) (:name |rejects-non-function)
              :code $ quote $ expect-function :invalid |expected-callback
              :tags $ #{} :unit
        'listener-handler $ %{} 'CodeEntry
          :code $ quote $ defn listener-handler (value) (:handler value)
          :schema $ quote $ Fn schema/RespoListener
            -> $ Fn Any
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'listener? $ %{} 'CodeEntry
          :code $ quote $ defn listener? (item)
            match (try-struct->map item)
              (:none) false
              (:some _)
                struct-match item (schema/RespoListener _ true) (_ _ false)
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
        'make-child-pair $ %{} 'CodeEntry
          :code $ quote $ defn make-child-pair (key node)
            respo.schema/ChildPair :key key :node $ if (nil? node) None $ Some (as-render-node node)
          :schema $ quote $ Fn schema/CoordKey Dynamic (-> schema/ChildPair) (:open :decode)
        'render-node-value $ %{} 'CodeEntry (:doc "|通过具名变体读取原始节点；用于保留既有 component-tree 读取合同。")
          :code $ quote $ defn render-node-value (node)
            match node
              (:element element) (assert-type element schema/NodeValue)
              (:component component) (assert-type component schema/NodeValue)
          :schema $ quote $ Fn schema/RenderNode (-> schema/NodeValue)
        'render-node? $ %{} 'CodeEntry
          :code $ quote $ defn render-node? (x)
            if (enum? x)
              match (calcit.core/enum-definition x)
                (:some def-val) (= def-val schema/RenderNode)
                (:none) false
              , false
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.util.detect $ :require (respo.schema :as schema)
    'respo.util.dom $ %{} 'FileEntry
      :defs $ {}
        'compare-to-dom! $ %{} 'CodeEntry
          :code $ quote $ defn compare-to-dom! (vdom element)
            let
                virtual-name $ to-string $ :name vdom
                real-name $ element :local-name
              when (not= virtual-name real-name)
                js/console.warn "|SSR checking: tag names do not match:" (to-lispy-string vdom) element
            if
              not=
                count $ respo.util.detect/element-children vdom
                element :child-element-count
              let
                  maybe-html $ foldl (:attrs vdom)
                    assert-type None $ Option respo.schema/AttrValue
                    fn (acc pair)
                      if
                        &= (&list:nth pair 0) :innerHTML
                        Some $ &list:nth pair 1
                        , acc
                match maybe-html
                  (:some html)
                    do
                      when
                        not= (respo.util.format/scalar-attribute-text html) (element :inner-html)
                        js/console.warn "|SSR checking: noticed dom containing innerHTML:" element
                      , &unit
                  (:none)
                    do (js/console.error "|SSR checking: children sizes do not match!")
                      js/console.log |virtual: $ -> (respo.util.detect/element-children vdom)
                        map $ fn (pair)
                          match (:node pair)
                            (:some node)
                              match node
                                (:element child) (:name child)
                                (:component child) (:name child)
                            (:none) :none
                        , to-lispy-string
                      js/console.log |real: $ element :children
                      , &unit
              let
                  real-children $ element :children
                loop
                    acc 0
                    other-children $ respo.util.detect/element-children vdom
                  match (destruct-list other-children)
                    (:none) &unit
                    (:some head tail)
                      do
                        when-let
                          real-child $ browser/child-element-at real-children acc
                          compare-to-dom!
                            as-element $ respo.util.detect/child-pair-value head
                            , real-child
                        recur (inc acc) tail
            , &unit
          :schema $ quote $ Fn respo.schema/Element browser/DomElementHost (-> Unit) (:features :js-ffi) (:open :decode)
        'create-shared-canvas-context $ %{} 'CodeEntry
          :doc "|Creates the shared Canvas context behind an explicit JavaScript FFI boundary."
          :code $ quote $ defn create-shared-canvas-context ()
            if (browser/document-available?)
              (js-cast (browser/create-element |canvas) 'respo.dom/DomCanvasElement)
                , .get-context |2d
              respo.dom/option->js-nullish $ assert-type None $ Option DomCanvasContext
          :schema $ quote $ Fn
            -> $ JsNullish DomCanvasContext
            :features :js-ffi
        'shared-canvas-context $ %{} 'CodeEntry
          :doc "|Shared Canvas 2D context for measuring text width or other canvas operations."
          :code $ quote $ def shared-canvas-context (create-shared-canvas-context)
          :schema $ quote $ JsNullish DomCanvasContext
        'text-width $ %{} 'CodeEntry
          :doc "|Measures text with a shared Canvas 2D context. Returns 0 when Canvas is unavailable, including server-side rendering and Node.js tests."
          :code $ quote $ defn text-width (content font-size font-family)
            match (js-nullish->option shared-canvas-context)
              (:none) 0
              (:some context)
                do
                  calcit.js/set! context.:font $ str font-size |px (char-from-code 32) font-family
                  let
                      metrics $ context .measure-text content
                    metrics.:width
          :schema $ quote $ Fn String Number String (-> Number) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.util.dom $ :require
          respo.util.list :refer $ val-of-first
          respo.dom :refer $ DomCanvasContext DomTextMetrics
          js-ffi.browser :as browser
          respo.util.detect :refer $ as-element
    'respo.util.format $ %{} 'FileEntry
      :defs $ {}
        'AttributeScalar $ %{} 'CodeEntry
          :code $ quote $ defunion AttributeScalar String Tag Symbol Number Bool
          :schema $ quote UnionDef
        'capitalize-ascii $ %{} 'CodeEntry
          :code $ quote $ defn capitalize-ascii (s)
            if (empty? s) s $ let
                head-char $ &str:slice s 0 1
                code $ get-char-code head-char
                upper $ char-from-code $ - code 32
                tail $ &str:slice s 1
              if
                and (>= code 97) (<= code 122)
                str upper tail
                , s
          :schema $ quote $ Fn String (-> String)
        'coerce-component $ %{} 'CodeEntry
          :code $ quote $ defn coerce-component (markup) markup
          :schema $ quote $ Fn respo.schema/Component (-> respo.schema/Component)
        'coerce-element $ %{} 'CodeEntry
          :code $ quote $ defn coerce-element (markup) markup
          :schema $ quote $ Fn respo.schema/Element (-> respo.schema/Element)
        'create-dashed-letter-pattern $ %{} 'CodeEntry
          :doc "|Creates the JavaScript RegExp behind an explicit FFI function so dashed-letter-pattern remains a value."
          :code $ quote $ defn create-dashed-letter-pattern () (calcit.js/new js/RegExp |-[a-z] |g)
          :schema $ quote $ Fn (-> JsObject) (:features :js-ffi)
        'dashed->camel $ %{} 'CodeEntry
          :doc "|convert dashed-case CSS property names to camelCase. e.g. \"background-color\" -> \"backgroundColor\". JavaScript only (uses `.!replace`); check its examples with `--js`."
          :code $ quote $ defn dashed->camel (x)
            if (= x |spell-check) |spellcheck $ let
                parts $ split x |-
              calcit.core/join-string
                map-indexed parts $ fn (idx part)
                  if (= idx 0) part $ capitalize-ascii part
                , |
          :examples $ []
            quote $ dashed->camel |background-color
            quote $ dashed->camel |font-size
            quote $ dashed->camel |margin-top
          :schema $ quote $ Fn String (-> String)
        'dashed-letter-pattern $ %{} 'CodeEntry
          :doc "|Regex pattern for finding dashed-case letters (e.g. -a) to convert to camelCase."
          :code $ quote $ def dashed-letter-pattern (create-dashed-letter-pattern)
          :schema $ quote JsObject
        'event->edn $ %{} 'CodeEntry
          :doc "|Converts a native DOM event into the `respo.schema/RespoEvent` struct passed to event handlers."
          :code $ quote $ defn event->edn (event) (event-base-edn event event.:type)
          :schema $ quote $ Fn DomEvent (-> respo.schema/RespoEvent) (:features :js-ffi)
        'event->prop $ %{} 'CodeEntry
          :doc "|Converts an event keyword (e.g. :click) to a prop name string (e.g. 'onclick')."
          :code $ quote $ defn event->prop (x)
            str |on $ to-string x
          :examples $ [] $ quote (event->prop :click)
          :schema $ quote $ Fn Tag (-> String)
        'event->string $ %{} 'CodeEntry
          :code $ quote $ defn event->string (x)
            &str:slice (calcit.core/to-string x) 3
          :schema $ quote $ Fn T (-> String) (:generics T)
            :where $ T ToString
          :tests $ [] $ %{} 'TestEntry (:name |keeps-tag-and-string-event-names)
            :code $ quote $ do
              assert= |click $ respo.util.format/event->string :on-click
              assert= |change $ respo.util.format/event->string |on-change
            :tags $ #{} :unit
        'event-base-edn $ %{} 'CodeEntry
          :doc "|按事件类型构造 RespoEvent：先填好 :type 和原生事件，其余字段为 nil，再按事件类型补上键盘或输入字段。"
          :code $ quote $ defn event-base-edn (event event-type)
            let
                no-attr $ respo.dom/option->js-nullish $ assert-type None (Option respo.schema/AttrValue)
                no-bool $ respo.dom/option->js-nullish $ assert-type None (Option Bool)
                no-str $ respo.dom/option->js-nullish $ assert-type None (Option String)
                no-num $ respo.dom/option->js-nullish $ assert-type None (Option Number)
                base $ respo.schema/RespoEvent :type (to-tag event-type) :value no-attr :checked no-bool :original-event event :event event :key no-str :code no-str :key-code no-num :keycode no-num :ctrl? no-bool :meta? no-bool :alt? no-bool :shift? no-bool :msg no-str
              match event-type (|click base)
                |keydown $ -> (map-keyboard-event base event) (&struct:assoc :key-code event.:key-code) (&struct:assoc :keycode event.:key-code)
                |keypress $ map-keyboard-event base event
                |keyup $ map-keyboard-event base event
                |input $ -> base
                  &struct:assoc :value $ input-event-value event
                  &struct:assoc :checked $ input-event-checked? event
                |change $ -> base
                  &struct:assoc :value $ input-event-value event
                  &struct:assoc :checked $ input-event-checked? event
                |focus base
                _ $ &struct:assoc base :msg $ str "|Unhandled event: " event-type
          :schema $ quote $ Fn DomEvent String (-> respo.schema/RespoEvent) (:features :js-ffi)
        'format-hsl $ %{} 'CodeEntry
          :code $ quote $ defn format-hsl (h s l a)
            str "|hsl(" h |, s |%, l |%, a "|)"
          :schema $ quote $ Fn Number Number Number Number (-> String)
        'get-style-value $ %{} 'CodeEntry
          :doc "|Formats a typed style value for a given property. Adds px to numeric values when the property expects units and drops the colon from tags. Values from props or style maps are Dynamic; format them with `style-value-text`, which checks the value and turns nil into an empty string."
          :code $ quote $ defn get-style-value (x prop)
            match x
              (String s) s
              (Tag t) (to-string t)
              (Number n)
                if
                  or (contains? unitless-props prop) (includes? unitless-dashed-props prop)
                  str n
                  str n |px
          :examples $ []
            quote $ assert= |10px $ get-style-value 10 |width
            quote $ assert= |1 $ get-style-value 1 |opacity
          :schema $ quote $ Fn respo.schema/CssValue String (-> String)
          :tests $ []
            %{} 'TestEntry (:name |formats-style-values)
              :code $ quote $ do
                assert |string-is-kept $ = |12rem $ get-style-value |12rem |width
                assert |tag-is-stringified $ = |block $ get-style-value :block |display
                assert |length-numbers-use-pixels $ = |12px $ get-style-value 12 |width
                assert |unitless-numbers-stay-unitless $ = |0.5 $ get-style-value 0.5 |opacity
              :tags $ #{} :unit
            %{} 'TestEntry (:name |keeps-dashed-unitless-props)
              :code $ quote $ do
                assert= |500 $ get-style-value 500 |font-weight
                assert= |10 $ get-style-value 10 |z-index
                assert= |500 $ get-style-value 500 |fontWeight
                assert= |8px $ get-style-value 8 |margin-top
              :tags $ #{} :regression :unit
        'hsl $ %{} 'CodeEntry
          :doc "|Generates HSL color string. Arguments: h, s (percent), l (percent), optional alpha (0-1)."
          :code $ quote $ defmacro hsl (h s l & alpha-values)
            if (empty? alpha-values)
              quasiquote $ respo.util.format/format-hsl ~h ~s ~l 1
              let
                  alpha-expr $ &list:nth alpha-values 0
                quasiquote $ respo.util.format/format-hsl ~h ~s ~l ~alpha-expr
          :examples $ []
            quote $ hsl 200 80 50
            quote $ hsl 0 100 50 0.5
          :schema $ quote $ Macro Syntax Syntax Syntax (& Syntax)
            -> $ Expr String
        'input-event-checked? $ %{} 'CodeEntry
          :code $ quote $ defn input-event-checked? (event)
            let
                input-event event
              match
                js-nullish->option $ input-event.:target
                (:none)
                  raise |[Respo/input-event-checked?]-event-has-no-target
                (:some target) (target.:checked)
          :schema $ quote $ Fn DomEvent (-> Bool) (:features :js-ffi)
        'input-event-value $ %{} 'CodeEntry
          :code $ quote $ defn input-event-value (event)
            let
                input-event event
              match
                js-nullish->option $ input-event.:target
                (:none) (raise |[Respo/input-event-value]-event-has-no-target)
                (:some target) (target.:value)
          :schema $ quote $ Fn DomEvent (-> String) (:features :js-ffi)
        'map-keyboard-event $ %{} 'CodeEntry
          :doc "|Copies key information from a JavaScript KeyboardEvent into a RespoEvent."
          :code $ quote $ defn map-keyboard-event (base event)
            -> base (&struct:assoc :key event.:key) (&struct:assoc :code event.:code) (&struct:assoc :ctrl? event.:ctrl-key) (&struct:assoc :meta? event.:meta-key) (&struct:assoc :alt? event.:alt-key) (&struct:assoc :shift? event.:shift-key)
          :schema $ quote $ Fn respo.schema/RespoEvent DomEvent (-> respo.schema/RespoEvent) (:features :js-ffi)
        'mute-element $ %{} 'CodeEntry
          :doc "|Recursively remove event handlers from a component or element tree.\n\nThis is used in SSR-related flows where the initial HTML should not carry live client event functions."
          :code $ quote $ defn mute-element (element)
            respo.util.detect/render-node-value $ mute-render-node $ respo.util.detect/as-render-node element
          :schema $ quote $ Fn respo.schema/NodeValue (-> respo.schema/NodeValue)
          :tests $ [] $ %{} 'TestEntry (:name |clears-events-through-component-tree)
            :code $ quote $ let
                leaf $ respo.schema/Element :name :span :coord None :attrs ([]) :style ([]) :children ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :event $ {}
                    :click $ fn (_event _dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                      , &unit
                root $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :children
                  [] (respo.util.detect/make-child-pair :child leaf) (respo.schema/ChildPair :key :empty :node None)
                  , :ref
                    (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                    , :event $ {}
                      :click $ fn (_event _dispatch!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                        , &unit
                component $ respo.schema/Component :name :root :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node root)
                muted $ respo.util.detect/as-component $ mute-element component
                muted-root $ respo.util.detect/as-element $
                  respo.util.detect/component-tree muted
                  , .unwrap
                child-pair $
                  first $ respo.util.detect/element-children muted-root
                  , .unwrap
                muted-child $ respo.util.detect/as-element $ respo.util.detect/child-pair-value child-pair
                nil-pair $
                  last $ respo.util.detect/element-children muted-root
                  , .unwrap
              assert= 1 $ count $ :event root
              assert= 1 $ count $ :event leaf
              assert= ({}) (:event muted-root)
              assert= ({}) (:event muted-child)
              assert= :root $ :name muted
              assert= :empty $ :key nil-pair
              assert |empty-child-is-preserved $
                :node nil-pair
                , .none?
            :tags $ #{} :unit
        'mute-render-node $ %{} 'CodeEntry
          :code $ quote $ defn mute-render-node (node)
            match node
              (:component component)
                respo.schema/RenderNode :component $ &struct:assoc component :tree $
                  :tree component
                  , .map mute-render-node
              (:element element)
                respo.schema/RenderNode :element $ -> element
                  .assoc :event $ {}
                  .assoc :children $ map (:children element)
                    fn (pair)
                      &struct:assoc pair :node $
                        :node pair
                        , .map mute-render-node
          :schema $ quote $ Fn respo.schema/RenderNode (-> respo.schema/RenderNode)
        'prop->attr $ %{} 'CodeEntry
          :code $ quote $ defn prop->attr (x)
            when (includes? x |?) (println "|[Respo] warning: property includes `?` in" x)
            match x (|class-name |class) (|tab-index |tabindex) (|read-only |readonly) (|spell-check |spellcheck) (_ x)
          :schema $ quote $ Fn String (-> String) (:features :io)
        'purify-element $ %{} 'CodeEntry
          :doc "|Recursively normalize a component or element tree into serializable data.\n\nEvent handlers are purified, component wrappers are unwrapped to their rendered tree, and children are processed recursively. This is useful before HTML serialization or DOM comparison."
          :code $ quote $ defn purify-element (markup)
            let
                no-el $ respo.dom/option->js-nullish $ assert-type None (Option respo.schema/Element)
              cond
                  nil? markup
                  , no-el
                (component? markup)
                  purify-render-node $ respo.util.detect/as-render-node markup
                (element? markup)
                  purify-element-node $ respo.util.detect/as-element markup
                true $ do (js/console.warn |Unknown-markup-during-purify: markup) no-el
          :schema $ quote $ Fn Dynamic
            -> $ JsNullish respo.schema/Element
            :features :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |removes-live-refs-recursively)
              :code $ quote $ let
                  child $ respo.schema/Element :name :span :coord None :attrs ([]) :style ([]) :event ({}) :children ([]) :ref $ fn (_target) &unit
                  parent $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :event ({}) :children
                    [] $ respo.util.detect/make-child-pair :child child
                    , :ref $ fn (_target) &unit
                  purified $ coerce-element $ respo.util.detect/as-element (purify-element parent)
                  purified-child $ respo.util.detect/as-element $ respo.util.detect/child-pair-value
                    &list:nth (element-children purified) 0
                assert |parent-ref-is-removed $ js-nullish? $ element-ref purified
                assert |child-ref-is-removed $ js-nullish? $ element-ref purified-child
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |raises-explicitly-for-none-component-tree)
              :code $ quote $ purify-element
                respo.schema/Component :name :empty :effects ([]) :listeners ([]) :tree None
              :tags $ #{} :unit
        'purify-element-node $ %{} 'CodeEntry
          :code $ quote $ defn purify-element-node (markup)
            purify-render-node $ respo.schema/RenderNode :element markup
          :schema $ quote $ Fn respo.schema/Element (-> respo.schema/Element)
        'purify-events $ %{} 'CodeEntry
          :code $ quote $ defn purify-events (events)
            map
              filter (&map:to-list events)
                fn (pair)
                  fn-type $ Fn (Tuple Key Value) (-> Bool)
                  calcit.core/non-nil? $ &list:nth pair 1
              fn (pair)
                fn-type $ Fn (Tuple Key Value) (-> Tag)
                pair-tag-key pair
          :schema $ quote $ Fn (Map Key Value)
            -> $ List Tag
            :generics Key Value
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |keeps-live-tag-keys)
            :code $ quote $ let
                events $ {}
                  :click $ fn () 42
                  :gone $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  :zero 0
                names $ purify-events events
              assert= 2 $ count names
              assert= (#{} :click :zero) (.to-set names)
            :tags $ #{} :unit
        'purify-render-node $ %{} 'CodeEntry
          :doc "|通过 RenderNode 变体递归清理事件和 ref，移除组件包装；保留 ChildPair key、nil 节点和空组件树报错。"
          :code $ quote $ defn purify-render-node (node)
            match node
              (:component component)
                match (:tree component)
                  (:none) (raise |tree-is-empty)
                  (:some tree) (purify-render-node tree)
              (:element element)
                -> element
                  .assoc :ref $ respo.dom/option->js-nullish $ assert-type None
                    Option $ Fn (JsNullish respo.dom/DomElement) (-> Unit)
                  .assoc :event $ {}
                  .assoc :children $ map (:children element)
                    fn (pair)
                      &struct:assoc pair :node $
                        :node pair
                        , .map $ fn (child)
                          fn-type $ Fn respo.schema/RenderNode $ -> respo.schema/RenderNode
                          respo.schema/RenderNode :element $ purify-render-node child
          :schema $ quote $ Fn respo.schema/RenderNode (-> respo.schema/Element) (:features :js-ffi)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-nested-components-and-empty-child)
            :code $ quote $ let
                leaf $ respo.schema/Element :name :span :coord None :attrs
                  [] $ [] :inner-text |leaf
                  , :style ([]) :children ([]) :ref
                    (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                    , :event $ {}
                      :click $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish respo.schema/EventHandler
                            :features :js-ffi
                          , nil
                inner $ respo.schema/Component :name :inner :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node leaf)
                outer $ respo.schema/Component :name :outer :effects ([]) :listeners ([]) :tree $ Some (respo.util.detect/as-render-node inner)
                root $ respo.schema/Element :name :div :coord None :attrs ([]) :style ([]) :ref
                  (fn () (fn-type (Fn (-> (JsNullish (Fn (JsNullish respo.dom/DomElement) (-> Unit)))) (:features :js-ffi))) nil)
                  , :event ({}) :children $ [] (respo.util.detect/make-child-pair 7 outer) (respo.schema/ChildPair :key |empty :node None)
                purified $ purify-render-node $ respo.util.detect/as-render-node root
                child $ &list:nth (:children purified) 0
                empty-pair $ &list:nth (:children purified) 1
                cleaned $ respo.util.detect/as-element $ respo.util.detect/child-pair-value child
              assert= 7 $ :key child
              assert= |empty $ :key empty-pair
              assert |nil-child-preserved $
                :node empty-pair
                , .none?
              assert= :span $ :name cleaned
              assert= (:attrs leaf) (:attrs cleaned)
              assert= ({}) (:event cleaned)
              assert= 1 $ count $ :event leaf
              assert= outer $ respo.util.detect/child-pair-value $ &list:nth (:children root) 0
        'read-css-value $ %{} 'CodeEntry
          :code $ quote $ defn read-css-value (x)
            match (try-decode-map-as x respo.schema/CssValue)
              (:ok value) value
              (:err _)
                raise $ str "|[Respo] expected a style value as String, Number or Tag, got: " (to-lispy-string x) "| " $ to-lispy-string x
          :schema $ quote $ Fn Input (-> respo.schema/CssValue) (:generics Input)
        'read-style-key $ %{} 'CodeEntry
          :code $ quote $ defn read-style-key (x)
            match (try-decode-map-as x respo.schema/StyleKey)
              (:ok value) value
              (:err _)
                raise $ str "|[Respo] expected a style key as Tag or String, got: " (to-lispy-string x) "| " $ to-lispy-string x
          :schema $ quote $ Fn Input (-> respo.schema/StyleKey) (:generics Input)
        'scalar-attribute-text $ %{} 'CodeEntry (:doc "|将 DOM/SSR 属性值边界内已识别的标量转换为文本；拒绝集合及任意宿主对象。")
          :code $ quote $ defn scalar-attribute-text (x)
            match (try-decode-map-as x respo.util.format/AttributeScalar)
              (:ok value)
                match value
                  (String text) text
                  (Tag tag) (to-string tag)
                  (Symbol symbol) (to-string symbol)
                  (Number number) (to-string number)
                  (Bool boolean) (to-string boolean)
              (:err _) (raise "|Attribute value must be a scalar")
          :schema $ quote $ Fn Input (-> String) (:generics Input)
          :tests $ []
            %{} 'TestEntry (:name |accepts-supported-scalars)
              :code $ quote $ do
                assert= |value $ scalar-attribute-text |value
                assert= |red $ scalar-attribute-text :red
                assert= |12 $ scalar-attribute-text 12
                assert= |true $ scalar-attribute-text true
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Attribute value must be a scalar") (:name |rejects-collections)
              :code $ quote $ scalar-attribute-text ([] 1 2)
              :tags $ #{} :unit
        'style-key-text $ %{} 'CodeEntry
          :code $ quote $ defn style-key-text (k)
            match k
              (Tag t) (to-string t)
              (String s) s
          :schema $ quote $ Fn respo.schema/StyleKey (-> String)
        'style-value-text $ %{} 'CodeEntry
          :doc "|Formats a style value read from an open style map. nil gives an empty string so DOM updates and SSR output can clear the declaration; String, Number and Tag are passed to `get-style-value` as `respo.schema/CssValue`; any other value raises instead of being stringified."
          :code $ quote $ defn style-value-text (x prop)
            if (nil? x) | $ match
              try-decode-map-as x $ Option Dynamic
              (:ok opt-val)
                match opt-val
                  (:none) |
                  (:some inner)
                    if (nil? inner) | $ match (try-decode-map-as inner respo.schema/CssValue)
                      (:ok value) (get-style-value value prop)
                      (:err _)
                        raise $ str "|[Respo] expected a style value as String, Number, Tag or nil, got: " (to-lispy-string x) "| " $ to-lispy-string x
              (:err _)
                match (try-decode-map-as x respo.schema/CssValue)
                  (:ok value) (get-style-value value prop)
                  (:err _)
                    raise $ str "|[Respo] expected a style value as String, Number, Tag or nil, got: " (to-lispy-string x) "| " $ to-lispy-string x
          :schema $ quote $ Fn Input String (-> String) (:generics Input) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |reads-open-style-values)
              :code $ quote $ do
                assert= | $ style-value-text
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , |width
                assert= |12px $ style-value-text 12 |width
                assert= |block $ style-value-text :block |display
                assert= |red $ style-value-text |red |color
              :tags $ #{} :unit
            %{} 'TestEntry (:name |handles-option-style-values)
              :code $ quote $ do
                assert= | $ style-value-text None |color
                assert= | $ style-value-text
                  Some $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , |color
                assert= |4px $ style-value-text (Some 4) |width
                assert= |block $ style-value-text (Some :block) |display
                assert= |red $ style-value-text (Some |red) |color
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-style-value)
              :code $ quote $ style-value-text true |display
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-map-style-value)
              :code $ quote $ style-value-text
                {} $ :a 1
                , |display
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-option-bool-style-value)
              :code $ quote $ style-value-text (Some true) |display
              :tags $ #{} :regression :unit
        'svg-attr-name $ %{} 'CodeEntry
          :code $ quote $ defn svg-attr-name (x)
            match x (|strokeWidth |stroke-width) (|strokeLinecap |stroke-linecap) (|strokeLinejoin |stroke-linejoin) (|strokeDasharray |stroke-dasharray) (|strokeDashoffset |stroke-dashoffset) (|fillRule |fill-rule) (|fillOpacity |fill-opacity) (|clipPath |clip-path) (|stopColor |stop-color) (|stopOpacity |stop-opacity) (|class-name |class) (_ x)
          :schema $ quote $ Fn String (-> String)
          :tests $ []
            %{} 'TestEntry (:name |svg-attribute-cases)
              :code $ quote $ do
                assert= |stroke-width $ svg-attr-name |strokeWidth
                assert= |fill $ svg-attr-name |fill
                assert= |clip-path $ svg-attr-name |clipPath
            %{} 'TestEntry (:name |class-attribute)
              :code $ quote $ assert= |class (svg-attr-name |class-name)
        'text->html $ %{} 'CodeEntry
          :code $ quote $ defn text->html (x)
            if (nil? x) | $ &str:replace
              &str:replace
                &str:replace (scalar-attribute-text x) |& |&amp;
                , |> |&gt;
              , |< |&lt;
          :schema $ quote $ Fn Input (-> String) (:generics Input) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |preserves-literal-entities)
              :code $ quote $ assert= |&amp;&amp;amp;&lt;&gt; (text->html |&&amp;<>)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |renders-supported-scalars-and-nil)
              :code $ quote $ do
                assert= | $ text->html $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                assert= |true $ text->html true
                assert= |false $ text->html false
                assert= |12.5 $ text->html 12.5
                assert= |ready $ text->html :ready
                assert= |ready $ text->html $ to-symbol |ready
                assert= |&lt;ready&gt; $ text->html |<ready>
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Attribute value must be a scalar") (:name |rejects-list-text)
              :code $ quote $ text->html ([] 1)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Attribute value must be a scalar") (:name |rejects-map-text)
              :code $ quote $ text->html ({})
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Attribute value must be a scalar") (:name |rejects-set-text)
              :code $ quote $ text->html (#{} :ready)
              :tags $ #{} :unit
        'unitless-dashed-props $ %{} 'CodeEntry
          :doc "|Dashed spellings of unitless-props, for style names that reach get-style-value without camelCase conversion, such as defstyle rules."
          :code $ quote $ def unitless-dashed-props
            #{} |animation-delay |animation-duration |animation-iteration-count |aspect-ratio |border-image-outset |border-image-slice |border-image-width |box-flex |box-flex-group |box-ordinal-group |column-count |columns |fill-opacity |flex |flex-grow |flex-negative |flex-positive |flex-shrink |flood-opacity |font-size-adjust |font-weight |grid-area |grid-column |grid-column-end |grid-column-span |grid-column-start |grid-row |grid-row-end |grid-row-span |grid-row-start |line-clamp |line-height |opacity |order |orphans |stop-opacity |stroke-dasharray |stroke-dashoffset |stroke-miterlimit |stroke-opacity |stroke-width |tab-size |transition-delay |transition-duration |widows |z-index |zoom
          :schema $ quote $ Set String
        'unitless-props $ %{} 'CodeEntry (:doc "|gemini suggested from popular libs\n")
          :code $ quote $ def unitless-props
            {} (|animationDelay true) (|animationDuration true) (|animationIterationCount true) (|aspectRatio true) (|borderImageOutset true) (|borderImageSlice true) (|borderImageWidth true) (|boxFlex true) (|boxFlexGroup true) (|boxOrdinalGroup true) (|columnCount true) (|columns true) (|fillOpacity true) (|flex true) (|flexGrow true) (|flexNegative true) (|flexPositive true) (|flexShrink true) (|floodOpacity true) (|fontSizeAdjust true) (|fontWeight true) (|gridArea true) (|gridColumn true) (|gridColumnEnd true) (|gridColumnSpan true) (|gridColumnStart true) (|gridRow true) (|gridRowEnd true) (|gridRowSpan true) (|gridRowStart true) (|lineClamp true) (|lineHeight true) (|opacity true) (|order true) (|orphans true) (|stopOpacity true) (|strokeDasharray true) (|strokeDashoffset true) (|strokeMiterlimit true) (|strokeOpacity true) (|strokeWidth true) (|tabSize true) (|transitionDelay true) (|transitionDuration true) (|widows true) (|zIndex true) (|zoom true)
          :schema $ quote $ Map String Bool
        'uppercase-dashed-match $ %{} 'CodeEntry
          :code $ quote $ defn uppercase-dashed-match (matched _position _source)
            char-from-code $ -
              get-char-code $ &str:slice matched 1
              , 32
          :schema $ quote $ Fn String Number String (-> String)
        'webmcp-attr? $ %{} 'CodeEntry
          :doc "|Return true when prop-str is a declarative WebMCP HTML attribute (toolname, tooldescription, toolparamdescription, toolautosubmit) applied via DOM setAttribute/removeAttribute."
          :code $ quote $ defn webmcp-attr? (prop-str)
            or (= prop-str |toolname) (= prop-str |tooldescription) (= prop-str |toolparamdescription) (= prop-str |toolautosubmit)
          :schema $ quote $ Fn String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |webmcp-attribute-detection)
            :code $ quote $ do
              assert= true $ webmcp-attr? |toolname
              assert= true $ webmcp-attr? |tooldescription
              assert= true $ webmcp-attr? |toolparamdescription
              assert= true $ webmcp-attr? |toolautosubmit
              assert= false $ webmcp-attr? |class-name
              assert= false $ webmcp-attr? |id
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.util.format $ :require
          respo.util.detect :refer $ component? element? component-tree element-event element-children element-ref
          respo.dom :refer $ DomEvent DomKeyboardEvent
          respo.util.list :refer $ pair-tag-key
    'respo.util.list $ %{} 'FileEntry
      :defs $ {}
        'checked-pairs $ %{} 'CodeEntry (:doc "|在开放数据边界校验键值对列表。")
          :code $ quote $ defn checked-pairs (value)
            match
              try-decode-map-as value $ List Dynamic
              (:err _)
                raise $ str "|[Respo] expected a list of pairs, got: " $ to-lispy-string value
              (:ok items)
                foldl items
                  assert-type ([])
                    List $ List $ JsNullish respo.schema/StateValue
                  fn (acc item)
                    match
                      try-decode-map-as item $ List Dynamic
                      (:ok pair)
                        append acc $ map pair $ fn (entry)
                          if (nil? entry)
                            dom/option->js-nullish $ assert-type None $ Option respo.schema/StateValue
                            respo.schema/state-value entry
                      (:err _)
                        raise $ str "|[Respo] expected a key/value pair, got: " $ to-lispy-string item
          :schema $ quote $ Fn Dynamic
            -> $ List $ List (JsNullish respo.schema/StateValue)
            :features :erased-cache :js-ffi
            :open :decode
        'first-pair $ %{} 'CodeEntry
          :code $ quote $ defn first-pair (entries)
            match (calcit.core/first entries)
              (:some pair) pair
              (:none) (raise "|first-pair expected a non-empty list of pairs")
          :schema $ quote $ Fn (List T) (-> T) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |absence-migration-values)
              :code $ quote $ assert= ([] :a 1)
                respo.util.list/first-pair $ [] $ [] :a 1
              :tags $ #{} :regression :unit
            %{} 'TestEntry (:expect-trap "|first-pair expected a non-empty list of pairs") (:name |rejects-empty-list)
              :code $ quote $ respo.util.list/first-pair ([])
              :tags $ #{} :regression :unit
        'index-of-dynamic $ %{} 'CodeEntry
          :code $ quote $ defn index-of-dynamic (xs needle)
            loop
                rest-xs xs
                idx 0
              match (destruct-list rest-xs)
                (:none) None
                (:some head tail)
                  if (&= head needle) (Some idx)
                    recur tail $ inc idx
          :schema $ quote $ Fn (List T) T
            -> $ Option Number
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |absence-migration-values)
            :code $ quote $ do
              assert= None $ respo.util.list/index-of-dynamic ([])
                (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
              assert= (Some 0)
                respo.util.list/index-of-dynamic
                  []
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , false 0 |
                  (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
              assert= (Some 1)
                respo.util.list/index-of-dynamic
                  []
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , false 0 |
                  , false
              assert= (Some 2)
                respo.util.list/index-of-dynamic
                  []
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , false 0 |
                  , 0
              assert= (Some 3)
                respo.util.list/index-of-dynamic
                  []
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    , false 0 |
                  , |
              assert= None $ respo.util.list/index-of-dynamic
                []
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , false 0 |
                , :absent
            :tags $ #{} :regression :unit
        'map-with-idx $ %{} 'CodeEntry
          :doc "|按顺序对每个元素调用 f，返回 [idx (f x)] 对的列表。Maps xs with f and pairs each result with its index: ([] idx (f x))."
          :code $ quote $ defn map-with-idx (xs f)
            map-indexed xs $ fn (idx x)
              fn-type $ Fn Number A $ -> (Tuple Number B)
              [] idx $ f x
          :schema $ quote $ Fn (List A)
            Fn A $ -> B
            -> $ List $ Tuple Number B
            :generics A B
        'pair-first $ %{} 'CodeEntry
          :code $ quote $ defn pair-first (pair) (&list:nth pair 0)
          :schema $ quote $ Fn (List T) (-> T) (:generics T)
        'pair-key $ %{} 'CodeEntry
          :code $ quote $ defn pair-key (pair) (&list:nth pair 0)
          :schema $ quote $ Fn (Tuple K V) (-> K) (:generics K V)
        'pair-key-text $ %{} 'CodeEntry (:doc "|把键值对的键转成文本：Tag 去掉冒号，其他值按显示文本。")
          :code $ quote $ defn pair-key-text (pair)
            match
              try-decode-map-as pair $ List Dynamic
              (:ok items)
                &let
                  k $ &list:nth items 0
                  match (try-decode-map-as k Tag)
                    (:ok value) (to-string value)
                    (:err _) (str k)
              (:err _) (raise "|[Respo] expected a key/value pair list")
          :schema $ quote $ Fn Dynamic (-> String) (:open :decode)
        'pair-tag-key $ %{} 'CodeEntry (:doc "|读取键值对的 Tag 键并在运行时校验，用于事件名等必须为 Tag 的位置。")
          :code $ quote $ defn pair-tag-key (pair)
            match
              try-decode-map-as pair $ List Dynamic
              (:ok items)
                &let
                  k $ &list:nth items 0
                  match (try-decode-map-as k Tag)
                    (:ok value) value
                    (:err _)
                      raise $ str "|[Respo] expected a Tag key, got: " k
              (:err _)
                raise $ str "|[Respo] expected a list pair, got: " pair
          :schema $ quote $ Fn Dynamic (-> Tag) (:open :decode)
        'pair-value $ %{} 'CodeEntry
          :code $ quote $ defn pair-value (pair) (&list:nth pair 1)
          :schema $ quote $ Fn (List T) (-> T) (:generics T)
        'pick-attrs $ %{} 'CodeEntry
          :doc "|Extracts HTML attributes from a properties map, filtering out internal keys like :on, :event, :style."
          :code $ quote $ defn pick-attrs (props)
            unsafe-coerce
              -> props (&map:dissoc :on) (&map:dissoc :style) (&map:dissoc :ref)
                &map:filter-kv $ fn (k v)
                  and (js-present? v)
                    not $ starts-with? (to-string k) |on-
                &map:to-list
                sort $ fn (x y)
                  &compare (&list:nth x 0) (&list:nth y 0)
              List $ Tuple Tag respo.schema/AttrValue
          :schema $ quote $ Fn (Map Tag V)
            -> $ List $ Tuple Tag respo.schema/AttrValue
            :generics V
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |filters-internal-and-empty-properties)
              :code $ quote $ let
                  noop-ref $ fn (_target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    , &unit
                  attrs $ pick-attrs $ {} (:value |string) (:title |ok) (:data-id |x)
                    :on-click $ fn () &unit
                    :data-empty $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :style $ {} $ :color |red
                    :ref noop-ref
                assert |attributes-are-filtered $ &=
                  [] ([] :data-id |x) ([] :title |ok) ([] :value |string)
                  , attrs
              :tags $ #{} :unit
            %{} 'TestEntry (:name |preserves-falsy-attributes-and-order)
              :code $ quote $ let
                  noop-ref $ fn (_target)
                    fn-type $ Fn (JsNullish dom/DomElement) (-> Unit)
                    , &unit
                assert=
                  [] ([] :data-empty |) ([] :data-false false) ([] :data-zero 0) ([] :title |ok)
                  pick-attrs $ {} (:title |ok) (:data-zero 0) (:data-false false) (:data-empty |)
                    :data-nil $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :on-click $ fn () &unit
                    :style $ {} $ :color |red
                    :ref noop-ref
              :tags $ #{} :attribute-sort :unit
        'pick-event $ %{} 'CodeEntry
          :doc "|Extracts event listeners from a properties map. Handles both :on map and on-* keys."
          :code $ quote $ defn pick-event (props)
            let
                base-events $ match (calcit.core/get props :on)
                  (:some raw-on) (pick-on-events raw-on)
                  (:none) ({})
              &map:fold-kv props base-events $ fn (events k v)
                if
                  starts-with? (to-string k) |on-
                  if (fn? v)
                    assoc events
                      to-tag $ &str:slice (to-string k) 3
                      unsafe-coerce v $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                    if (js-nullish? v) events $ raise $ str "|[Respo] expected event listener to be a function: " k
                  , events
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag respo.schema/EventHandler
            :generics V
            :features :js-ffi
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |extracts-event-properties)
            :code $ quote $ let
                click! $ fn () &unit
                input! $ fn () &unit
                events $ pick-event $ {} (:value |ignored) (:on-click click!)
                  :on-change $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  :on $ {} $ :input input!
              assert |two-events-are-extracted $ = 2 $ count events
              assert |click-event-is-kept $ identical? click! $ .unwrap (calcit.core/get events :click)
              assert |input-event-is-merged $ identical? input! $ .unwrap (calcit.core/get events :input)
            :tags $ #{} :unit
        'pick-on-events $ %{} 'CodeEntry
          :doc "|校验 :on 事件 map：键必须是 Tag，值必须是函数（nil 值被丢弃），原函数原样返回，只在类型上记为 respo.schema/EventHandler，不做适配或签名转换。静态的 EventHandler 合同只在 DomProps 的 :on 与 :on-* 字段上检查。"
          :code $ quote $ defn pick-on-events (raw-on)
            match
              try-decode-map-as raw-on $ Map Dynamic Dynamic
              (:ok on-map)
                &map:fold-kv on-map ({})
                  fn (events k v)
                    match (try-decode-map-as k Tag)
                      (:ok event-key)
                        if (fn? v)
                          assoc events event-key $ unsafe-coerce v $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op (-> Unit) (:features :io :state)
                            -> Unit
                          if (nil? v) events $ raise $ str "|[Respo] expected event listener to be a function: " k
                      (:err _)
                        raise $ str "|[Respo] expected event names in :on to be tags: " k
              (:err _)
                if (js-nullish? raw-on) ({})
                  raise $ str "|[Respo] expected :on to be a map, got: " $ to-lispy-string raw-on
          :schema $ quote $ Fn V
            -> $ Map Tag respo.schema/EventHandler
            :generics V
            :features :js-ffi
            :open :decode
        'read-coord-key $ %{} 'CodeEntry
          :doc "|Checks a child key read from an open `[key child]` pair and returns it as `respo.schema/CoordKey`. Raises for nil, Bool, collections and other values."
          :code $ quote $ defn read-coord-key (k)
            match (try-decode-map-as k respo.schema/CoordKey)
              (:ok value) value
              (:err _)
                raise $ str "|[Respo] expected a child key as Tag, String or Number, got: " (to-lispy-string k) "| " $ to-lispy-string k
          :schema $ quote $ Fn Input (-> respo.schema/CoordKey) (:generics Input)
          :tests $ []
            %{} 'TestEntry (:name |reads-supported-keys)
              :code $ quote $ do
                assert= :a $ read-coord-key :a
                assert= |a $ read-coord-key |a
                assert= 1 $ read-coord-key 1
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-nil-key)
              :code $ quote $ read-coord-key
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-bool-key)
              :code $ quote $ read-coord-key true
              :tags $ #{} :unit
        'val-exists? $ %{} 'CodeEntry
          :doc "|Predicate to check if a key-value pair has a non-nil value."
          :code $ quote $ defn val-exists? (pair)
            match
              try-decode-map-as pair $ List Dynamic
              (:ok items)
                match (last items)
                  (:some value)
                    not $ nil? value
                  (:none) false
              (:err _) false
          :schema $ quote $ Fn Dynamic (-> Bool) (:open :decode)
        'val-of-first $ %{} 'CodeEntry
          :doc "|Extracts the value (second item) from the first entry of a list."
          :code $ quote $ defn val-of-first (x)
            &list:nth (respo.util.list/first-pair x) 1
          :examples $ [] $ quote
            val-of-first $ assert-type
              [] ([] :a 1) ([] :b 2)
              List $ Tuple Tag Number
          :schema $ quote $ Fn
            List $ Tuple K V
            -> V
            :generics K V
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo.util.list $ :require
          respo.util.detect :refer $ component? element?
          respo.dom :as dom
