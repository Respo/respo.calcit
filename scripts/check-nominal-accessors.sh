#!/usr/bin/env bash
set -euo pipefail

calcit_bin=${CALCIT_BIN:-calcit}

# 名义类型反例必须在调用参数处拒绝，不能依赖运行时 assert-type 才失败。
expect_argument_failure() {
  local target=$1
  local value=$2
  local output
  if output=$("$calcit_bin" eval --dep ./calcit.cirru "$target $value" 2>&1); then
    printf 'Expected %s to reject %s before execution.\n' "$target" "$value" >&2
    exit 1
  fi
  if [[ "$output" != *"[E_FN_ARG_TYPE_MISMATCH]"* || "$output" != *"Function \`$target\` arg 1 expects type"* ]]; then
    printf 'Unexpected diagnostic for %s:\n%s\n' "$target" "$output" >&2
    exit 1
  fi
}

component='(respo.schema/Component :name :probe :effects ([]) :listeners ([]) :tree (Option :none))'
effect='(respo.schema/Effect :name :probe :coord ([]) :args ([]) :method (fn (args params) &unit))'

for accessor in effect-args effect-name effect-method; do
  expect_argument_failure "respo.util.detect/$accessor" 42
  expect_argument_failure "respo.util.detect/$accessor" "$component"
done
for accessor in component-effects component-listeners component-name component-tree; do
  expect_argument_failure "respo.util.detect/$accessor" 42
  expect_argument_failure "respo.util.detect/$accessor" "$effect"
done
for accessor in element-event element-attrs element-style element-ref listener-handler; do
  expect_argument_failure "respo.util.detect/$accessor" 42
  expect_argument_failure "respo.util.detect/$accessor" "$component"
done

for target in respo.util.detect/element-name respo.util.format/coerce-element; do
  expect_argument_failure "$target" 42
  expect_argument_failure "$target" "$component"
done
expect_argument_failure respo.util.format/coerce-component 42
expect_argument_failure respo.util.format/coerce-component "$effect"
expect_argument_failure respo.util.format/purify-element-node 42
expect_argument_failure respo.util.format/purify-element-node "$component"

element='(respo.schema/Element :name :span :coord (Option :none) :attrs ([]) :style ([]) :event ({}) :children ([]) :ref nil)'
for target in respo.util.detect/element-name respo.util.detect/element-ref respo.util.format/coerce-element respo.util.format/coerce-component respo.util.format/purify-element-node; do
  expect_argument_failure "$target" "(respo.util.format/purify-element $element)"
  if output=$("$calcit_bin" eval --dep ./calcit.cirru "fn (x) (hint-fn (Fn Dynamic (-> Unit) (:open :decode))) ($target x)" 2>&1); then
    printf 'Expected %s to reject an unvalidated Dynamic producer.\n' "$target" >&2
    exit 1
  fi
  if [[ "$output" != *"[E_DYNAMIC_NOMINAL_ARGUMENT]"* || "$output" != *"call to \`$target\`"* ]]; then
    printf 'Unexpected open-input diagnostic for %s:\n%s\n' "$target" "$output" >&2
    exit 1
  fi
done

positive=$(cat <<'CIRRU'
&let (args $ [] (respo.schema/state-value |original) (respo.schema/state-value 42))
  &let (effect $ respo.schema/Effect :name :probe :coord ([]) :args args :method (fn (args params) &unit))
    &let (effects $ [] effect)
      &let (component $ respo.schema/Component :name :probe :effects effects :listeners ([]) :tree (Option :none))
        assert |preserves-component-identity $ identical? component $ respo.util.format/coerce-component component
        assert |preserves-effect-list-identity $ identical? effects $ respo.util.detect/component-effects component
        assert |preserves-effect-args-identity $ identical? args $ respo.util.detect/effect-args effect
        assert |preserves-effect-method-identity $ identical? (:method effect) $ respo.util.detect/effect-method effect
        assert= :probe $ respo.util.detect/effect-name effect
CIRRU
)
"$calcit_bin" eval --dep ./calcit.cirru "$positive" >/dev/null

fields_positive=$(cat <<'CIRRU'
&let (attrs $ respo.util.list/pick-attrs ({} (:id |probe)))
  &let (styles $ respo.core/style-entries ({} (:color |red)))
    &let (events $ {} (:click nil))
      &let (element $ respo.schema/Element :name :span :coord (Option :none) :attrs attrs :style styles :event events :children ([]) :ref nil)
        assert= :span $ respo.util.detect/element-name element
        assert |preserves-element-identity $ identical? element $ respo.util.format/coerce-element element
        &let (opaque-ref $ fn (target) &unit)
          &let (with-ref $ assoc element :ref opaque-ref)
            assert |preserves-opaque-ref-identity $ identical? opaque-ref $ respo.util.detect/element-ref with-ref
        assert |preserves-attrs-identity $ identical? attrs $ respo.util.detect/element-attrs element
        assert |preserves-style-identity $ identical? styles $ respo.util.detect/element-style element
        assert |preserves-event-map-identity $ identical? events $ respo.util.detect/element-event element
        &let (handler $ fn (_event _dispatch!) &unit)
          &let (listener $ respo.schema/RespoListener :name :probe :handler handler)
            assert |preserves-handler-identity $ identical? handler $ respo.util.detect/listener-handler listener
            &let (listeners $ [] listener)
              &let (component $ respo.schema/Component :name :probe :effects ([]) :listeners listeners :tree (Option :some (respo.schema/RenderNode :element element)))
                assert= :probe $ respo.util.detect/component-name component
                assert |preserves-listeners-identity $ identical? listeners $ respo.util.detect/component-listeners component
                assert |preserves-tree-payload-identity $ identical? element $ (respo.util.detect/component-tree component) .unwrap
                &let (outer-component $ respo.schema/Component :name :outer :effects ([]) :listeners ([]) :tree (Option :some (respo.schema/RenderNode :component component)))
                  assert |preserves-component-payload-identity $ identical? component $ (respo.util.detect/component-tree outer-component) .unwrap
                &let (empty-component $ respo.schema/Component :name :probe :effects ([]) :listeners listeners :tree (Option :none))
                  assert |preserves-none-tree $ (respo.util.detect/component-tree empty-component) .none?
CIRRU
)
"$calcit_bin" eval --dep ./calcit.cirru "$fields_positive" >/dev/null
printf 'Nominal accessors: identity checks and 37 static rejection cases passed.\n'
