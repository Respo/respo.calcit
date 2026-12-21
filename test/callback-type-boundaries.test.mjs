import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { copyFileSync, mkdirSync, mkdtempSync, rmSync, symlinkSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';

const root = fileURLToPath(new URL('../', import.meta.url));
const bin = process.env.CALCIT_BIN ?? 'calcit';

function evaluate(source) {
  const result = spawnSync(bin, ['eval', '--dep', './calcit.cirru', source], {
    cwd: root, encoding: 'utf8', timeout: 30_000,
  });
  assert.ifError(result.error);
  assert.equal(result.signal, null, 'Calcit must exit normally');
  return { status: result.status, output: result.stdout + result.stderr };
}

test('memo frames accept stateful builders and retain their result type', () => {
  const result = evaluate(`let
    state $ ref $ {} (:a 1)
    build $ fn ()
      fn-type $ Fn (-> (Map Tag Number)) (:features :state)
      deref state
    result $ respo.memo/with-memo-frame build
  assert-type result $ Map Tag Number`);
  assert.equal(result.status, 0, result.output);
});

test('with-memo-frame forwards :io and :state callback effects to an :io :state caller while retaining generic return type (#381)', () => {
  const result = evaluate(`let
    state $ ref $ {} (:count 7)
    io-caller $ fn ()
      fn-type $ Fn (-> (Map Tag Number)) (:features :io :state)
      respo.memo/with-memo-frame $ fn ()
        fn-type $ Fn (-> (Map Tag Number)) (:features :io :state)
        if false (println |scene-log) &unit
        deref state
    out $ io-caller
  assert-type out $ Map Tag Number`);
  assert.equal(result.status, 0, result.output);
});

test('with-memo-frame rejects an :io callback when the caller only declares :state (#381)', () => {
  const result = evaluate(`let
    pure-caller $ fn ()
      fn-type $ Fn (-> Number) (:features :state)
      respo.memo/with-memo-frame $ fn ()
        fn-type $ Fn (-> Number) (:features :io :state)
        println |leak
        , 1
  pure-caller`);
  assert.notEqual(result.status, 0, 'an :io callback must not bypass a non-:io caller');
  assert.match(result.output, /E_IO_FEATURE_REQUIRED/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'undeclared :io must fail preprocessing');
});

test('render-with! forwards :state from a typed tree builder (#381)', () => {
  const result = evaluate(`let
    store $ ref 1
    build-tree $ fn ()
      fn-type $ Fn (-> respo.schema/Component) (:features :state)
      let ((_ $ deref store))
        respo.schema/Component :name :app :effects ([]) :listeners ([]) :tree None
    caller $ fn ()
      fn-type $ Fn (-> Unit) (:features :io :state)
      respo.core/render-with! nil build-tree
        fn (_op)
          fn-type $ Fn respo.app.schema/Op (-> Unit)
          , &unit
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

test('DomProps :on-input and :on reject single-argument and legacy two-arg dispatch listeners (#275)', () => {
  const oneArg = evaluate(`respo.schema/DomProps :on-input $ Option :some $ fn (_e)
  fn-type $ Fn respo.schema/RespoEvent (-> Unit)
  , &unit`);
  assert.notEqual(oneArg.status, 0, '1-arg event handler must fail preprocessing');
  assert.match(oneArg.output, /field `:on-input` expects type/);

  const twoArgDispatch = evaluate(`respo.schema/DomProps :on $ Option :some $ {} $ :input $ fn (_e d!)
  fn-type $ Fn respo.schema/RespoEvent (Fn (List respo.schema/CoordKey) String (-> Unit)) (-> Unit)
  d! ([] :root) |draft`);
  assert.notEqual(twoArgDispatch.status, 0, 'legacy 2-arg d! listener must fail preprocessing');
  assert.match(twoArgDispatch.output, /field `:on` expects type/);
});

test('state-cursor accepts States, typed maps, and Dynamic while returning List CoordKey (#385)', () => {
  const result = evaluate(`let
    typed-states $ respo.core/>> ({}) :panel
    open-states $ assert-type ({} (:cursor ([] :a |b 3))) Dynamic
    c1 $ respo.core/state-cursor typed-states
    c2 $ respo.core/state-cursor open-states
  assert-type c1 $ List respo.schema/CoordKey
  assert-type c2 $ List respo.schema/CoordKey
  assert= ([] :panel) c1
  assert= ([] :a |b 3) c2`);
  assert.equal(result.status, 0, result.output);
});

test('event handlers may invoke the effectful application dispatch', () => {
  const result = evaluate(`let
    handler $ fn (event dispatch!)
      fn-type $ Fn respo.schema/RespoEvent (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state)
      dispatch! $ respo.app.schema/Op :clear
    checked $ assert-type handler respo.schema/EventHandler
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

test('component listeners may invoke the effectful application dispatch', () => {
  const result = evaluate(`let
    handler $ fn (event dispatch!)
      fn-type $ Fn Any (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state)
      dispatch! $ respo.app.schema/Op :clear
    listener $ respo.schema/RespoListener :name :test :handler handler
  assert-type listener respo.schema/RespoListener`);
  assert.equal(result.status, 0, result.output);
});

for (const [name, value, diagnostic] of [
  ['rejects a String in a Number collector', '|wrong', /E_FN_ARG_TYPE_MISMATCH/],
  ['rejects an unproved Dynamic in a Number collector', "(assert-type 7 'Dynamic)", /E_ERASED_GENERIC_RELATION/],
]) {
  test(`generic append ${name}`, () => {
    const result = evaluate(`let
    values $ ref $ assert-type ([]) $ List Number
  respo.core/append-dynamic! values ${value}`);
    assert.notEqual(result.status, 0, 'incompatible elements must fail preprocessing');
    assert.match(result.output, diagnostic);
    assert.match(result.output, /respo.core\/append-dynamic!/);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid collectors must not run');
  });
}

test('typed render fixtures preserve ChildPair and nullable callback contracts', () => {
  const result = evaluate(`respo.test.dom/fixture-entry!`);
  assert.equal(result.status, 0, result.output);
});

const renderBoundary = (type, result, body) => `let
    render! $ fn ()
      respo.core/render-with! nil
        fn () $ respo.schema/Component :name :fixture :effects ([]) :listeners ([]) :tree (Option :none)
        fn (op)
          fn-type $ Fn ${type} (-> ${result})
          , ${body}
  , &unit`;

test('render-with! accepts an open Dynamic Unit dispatch callback for the entry Op', () => {
  const result = evaluate(renderBoundary('Dynamic', 'Unit', '&unit'));
  assert.equal(result.status, 0, result.output);
});

test('demo SSR accepts the declared DomElement target without executing DOM work', () => {
  const result = evaluate(`let
    adopt! $ fn (target)
      fn-type $ Fn respo.dom/DomElement (-> Unit)
      respo.app.core/handle-ssr! target
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

test('demo SSR rejects a Number target before execution', () => {
  const result = evaluate('respo.app.core/handle-ssr! 42');
  assert.notEqual(result.status, 0);
  assert.match(result.output, /E_FN_ARG_TYPE_MISMATCH|E_DYNAMIC_NOMINAL_ARGUMENT|E_CALL_ARGUMENT_MISMATCH/);
  assert.match(result.output, /handle-ssr!/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid SSR targets must not execute');
});

test('render-with! rejects a non-Unit dispatch result', () => {
  const checked = evaluate(renderBoundary('Dynamic', 'Number', '42'));
  assert.notEqual(checked.status, 0, 'an incompatible dispatch callback must not compile');
  assert.match(checked.output, /E_FN_ARG_TYPE_MISMATCH|E_CALL_ARGUMENT_MISMATCH/);
  assert.match(checked.output, /render-with!/);
  assert.doesNotMatch(checked.output, /took [\d.]+ms:/, 'the invalid callback must not run');
});

function proveRenderDispatch(type) {
  const scratch = mkdtempSync(join(root, '.calcit', 'render-dispatch-proof-'));
  const invoke = args => {
    const result = spawnSync(bin, args, { cwd: scratch, encoding: 'utf8', timeout: 60_000 });
    assert.ifError(result.error);
    assert.equal(result.signal, null, 'Calcit must exit normally');
    return result;
  };
  try {
    copyFileSync(join(root, 'calcit.cirru'), join(scratch, 'calcit.cirru'));
    copyFileSync(join(root, 'deps.cirru'), join(scratch, 'deps.cirru'));
    mkdirSync(join(scratch, '.calcit'));
    symlinkSync(join(root, '.calcit', 'modules'), join(scratch, '.calcit', 'modules'));
    const source = `quote $ defn main! ()\n  ${renderBoundary(type, 'Unit', '&unit').replaceAll('\n', '\n  ')}`;
    const args = ['edit', 'transaction', '--code', JSON.stringify([
      ['edit', 'def', 'respo.main/main!', '--overwrite', '--input-format', 'cirru', '--code', source],
    ]), '--format', 'json'];
    const preview = invoke([...args, '--dry-run']);
    assert.equal(preview.status, 0, preview.stdout + preview.stderr);
    const applied = invoke([...args, '--expect-revision', JSON.parse(preview.stdout).scoped_revision]);
    assert.equal(applied.status, 0, applied.stdout + applied.stderr);
    const checked = invoke(['fix', '--rule', 'callable-contract-proof-v1', '--ns', 'respo.main', '--def', 'main!', '--format', 'json']);
    return { status: checked.status, output: checked.stdout + checked.stderr };
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

test('callable proof accepts dispatch narrowed to the entry Op', () => {
  const checked = proveRenderDispatch('respo.app.schema/Op');
  assert.equal(checked.status, 0, checked.output);
});

test('callable proof rejects dispatch narrowed to another type', () => {
  const checked = proveRenderDispatch('String');
  assert.notEqual(checked.status, 0, 'a dispatch callback for another type must not prove');
  assert.match(checked.output, /render-with!/);
});

for (const [name, source] of [
  ['children reject Number members', 'respo.test.dom/with-fixture-children (respo.core/div $ {}) ([] 42)'],
  ['children reject another nominal value', 'respo.test.dom/with-fixture-children (respo.core/div $ {}) ([] $ respo.core/span $ {})'],
  ['events reject String keys', 'respo.test.dom/with-fixture-events (respo.core/div $ {}) ({} (|click nil))'],
  ['events reject Number callbacks', 'respo.test.dom/with-fixture-events (respo.core/div $ {}) ({} (:click 42))'],
]) {
  test(`typed render fixtures ${name}`, () => {
    const result = evaluate(source);
    assert.notEqual(result.status, 0, 'invalid fixture input must fail preprocessing');
    assert.match(result.output, /E_FN_ARG_TYPE_MISMATCH|E_DYNAMIC_NOMINAL_ARGUMENT/);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid fixture input must not run');
  });
}

for (const helper of ['pair-first', 'pair-value']) {
  const selectedCallback = call => `let
    callback $ fn (value)
      fn-type $ Fn Number (-> Number)
      + value 1
    selected $ respo.util.list/${helper} $ [] callback callback
  ${call}`;

  test(`${helper} preserves the selected callback identity and result`, () => {
    const result = evaluate(selectedCallback(`do
    assert= callback selected
    assert= 3 $ selected 2
    , &unit`));
    assert.equal(result.status, 0, result.output);
  });

  test(`${helper} rejects String at the selected Number callback call`, () => {
    const result = evaluate(selectedCallback('selected |wrong'));
    assert.notEqual(result.status, 0, 'the selected callback must retain its parameter type');
    assert.match(result.output, /calling `selected` arg 1/);
    assert.match(result.output, /expects type `:number`, but got `:string`/);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'the invalid callback must not run');
  });
}

const guarded = call => `let
    callback $ fn (value)
      fn-type $ Fn Number (-> Number)
      + value 1
    checked $ respo.util.detect/expect-function callback |expected-fn
  ${call}`;

test('style updates accept the declared DomElement capability', () => {
  const result = evaluate(`let
    update! $ fn (target)
      fn-type $ Fn respo.dom/DomElement (-> Unit)
      respo.render.patch/add-style target :padding 4
      respo.render.patch/replace-style target :opacity 0.5
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

for (const helper of ['add-style', 'replace-style']) {
  test(`${helper} rejects Number as its DOM target before execution`, () => {
    const result = evaluate(`respo.render.patch/${helper} 42 :padding 4`);
    assert.notEqual(result.status, 0, 'a Number is not a DOM capability');
    assert.match(result.output, /E_FN_ARG_TYPE_MISMATCH/);
    assert.match(result.output, new RegExp(`Function .respo.render.patch/${helper}. arg 1`));
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'the invalid style update must not run');
  });
}

const effect = (args, types, result, body) => `respo.core/build-effect :test ([])
  fn (${args})
    fn-type $ Fn ${types} (-> ${result})
    , ${body}`;
const lists = "(List Dynamic) respo.schema/EffectParams";
const patchEffect = (variant, args, types, result, body) => `respo.schema/DomPatch :${variant} ([]) ([])
  fn (${args})
    fn-type $ Fn ${types} (-> ${result})
    , ${body}`;

for (const variant of ['effect-mount', 'effect-unmount', 'effect-update', 'effect-before-update']) {
  test(`${variant} retains a one-DOM-target Unit callback`, () => {
    const result = evaluate(patchEffect(variant, 'target', "respo.dom/DomElement", 'Unit', '&unit'));
    assert.equal(result.status, 0, result.output);
  });
}

for (const [name, source] of [
  ['guard preserves callback identity and result', guarded(`do
    assert |identity $ identical? callback checked
    assert |result $ = 3 $ checked 2
    , &unit`)],
  ['effect accepts its actual args-and-params Unit callback', effect('args params', lists, 'Unit', '&unit')],
]) {
  test(name, () => {
    const result = evaluate(source);
    assert.equal(result.status, 0, result.output);
  });
}

for (const [name, source, diagnostics] of [
  ['guard rejects String passed to the retained Number callback', guarded('checked |wrong'),
    [/E_FN_ARG_TYPE_MISMATCH/, /calling `checked` arg 1/, /expects type `:number`, but got `:string`/]],
  ['effect rejects one-argument callback', effect('value', "Number", 'Unit', '&unit'),
    [/E_FN_ARG_TYPE_MISMATCH/, /Function `respo.core\/build-effect` arg 3/, /but got `fn\(:number\) -> :unit`/]],
  ['effect rejects wrong callback parameter types', effect('args params', "Number Number", 'Unit', '&unit'),
    [/E_FN_ARG_TYPE_MISMATCH/, /Function `respo.core\/build-effect` arg 3/, /but got `fn\(:number, :number\) -> :unit`/]],
  ['effect rejects a non-Unit callback result', effect('args params', lists, 'Number', '42'),
    [/E_FN_ARG_TYPE_MISMATCH/, /Function `respo.core\/build-effect` arg 3/, /but got `fn\(list<dynamic>, 'respo.schema\/EffectParams\) -> :number`/]],
  ['mount patch rejects Number as callback target', patchEffect('effect-mount', 'target', "Number", 'Unit', '&unit'),
    [/Enum `DomPatch::effect-mount` payload 3 expects type/, /but got `fn\(:number\) -> :unit`/]],
  ['unmount patch rejects two callback parameters', patchEffect('effect-unmount', 'a b', "respo.dom/DomElement respo.dom/DomElement", 'Unit', '&unit'),
    [/Enum `DomPatch::effect-unmount` payload 3 expects type/, /but got `fn\([^)]*,[^)]*\) -> :unit`/]],
  ['update patch rejects non-Unit result', patchEffect('effect-update', 'target', "respo.dom/DomElement", 'Number', '42'),
    [/Enum `DomPatch::effect-update` payload 3 expects type/, /but got `fn\([^)]*\) -> :number`/]],
  ['before-update patch rejects Number as callback target', patchEffect('effect-before-update', 'target', "Number", 'Unit', '&unit'),
    [/Enum `DomPatch::effect-before-update` payload 3 expects type/, /but got `fn\(:number\) -> :unit`/]],
]) {
  test(name, () => {
    const result = evaluate(source);
    assert.notEqual(result.status, 0, 'invalid callback must fail preprocessing');
    for (const diagnostic of diagnostics) assert.match(result.output, diagnostic);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid callback must not run');
  });
}

// DomProps fields are Options; a constructor lists only the field under test and
// the others are filled with `Option :none`.
const domPropsWith = (field, value) => `let
    props $ respo.schema/DomProps ${field} ${value}
  , &unit`;

const listener = eventType => `(fn (e d!) (fn-type $ Fn ${eventType} (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit)) &unit)`;

for (const [field, wrap, absent] of [
  [':on-input', callback => `(Option :some ${callback})`, '(Option :none)'],
  [':on', callback => `(Option :some ({} (:input ${callback})))`, '(Option :some ({} (:input nil)))'],
]) {
  test(`DomProps ${field} accepts the RespoEvent delivered by event->edn`, () => {
    const result = evaluate(domPropsWith(field, wrap(listener('respo.schema/RespoEvent'))));
    assert.equal(result.status, 0, result.output);
  });

  test(`DomProps ${field} accepts an absent listener, which Respo drops`, () => {
    const result = evaluate(domPropsWith(field, absent));
    assert.equal(result.status, 0, result.output);
  });

  test(`DomProps ${field} rejects a Map-typed listener`, () => {
    const result = evaluate(domPropsWith(field, wrap(listener('(Map Tag Dynamic)'))));
    assert.notEqual(result.status, 0, 'listeners receive a RespoEvent Struct, not a Map');
    assert.match(result.output, new RegExp(`field \`${field}\` expects type`));
    assert.match(result.output, /map<:tag,dynamic>/);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'the invalid props must not run');
  });
}

const component = `respo.schema/Component :name :row :effects ([]) :listeners ([]) :tree (Option :none)`;

test('keyed-> accepts typed ChildPair entries', () => {
  const result = evaluate(`respo.core/keyed-> ({})
  [] (respo.core/keyed-element :a $ respo.core/span ({})) (respo.core/keyed-component :b $ ${component})`);
  assert.equal(result.status, 0, result.output);
});

test('keyed-> rejects untyped [key child] lists', () => {
  const result = evaluate(`respo.core/keyed-> ({})
  [] $ [] :a $ respo.core/span ({})`);
  assert.notEqual(result.status, 0, 'untyped pairs must fail preprocessing');
  assert.match(result.output, /ChildPair/);
});

test('keyed-element rejects a Component node', () => {
  const result = evaluate(`respo.core/keyed-element :a $ ${component}`);
  assert.notEqual(result.status, 0, 'Component must use keyed-component');
  assert.match(result.output, /respo\.schema\/Element/);
});

for (const name of ['space-x', 'space-y']) {
  test(`${name} rejects a non-CssValue size`, () => {
    const result = evaluate(`respo.comp.space/${name} true`);
    assert.notEqual(result.status, 0, 'sizes must be a CssValue');
    assert.match(result.output, /E_FN_ARG_TYPE_MISMATCH|E_CALL_ARGUMENT_MISMATCH/);
  });
}

test('inline style map literal rejects a Bool value at compile time (#355)', () => {
  const result = evaluate(`respo.core/div $ {} $ :style $ {} $ :padding-left false`);
  assert.notEqual(result.status, 0, 'Bool style value must fail preprocessing');
  assert.match(result.output, /E_ASSERT_TYPE_MISMATCH/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid inline style must not run');
});

test('inline style map literal rejects a Bool value inside a mixed style map (#355)', () => {
  const result = evaluate(`respo.core/span $ {} $ :style $ {} (:display :block) (:padding-left false)`);
  assert.notEqual(result.status, 0, 'Bool style value in mixed literal must fail preprocessing');
  assert.match(result.output, /E_ASSERT_TYPE_MISMATCH/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid inline style must not run');
});

test('inline style map literal inside Some rejects a Bool value at compile time (#355)', () => {
  const result = evaluate(`respo.core/div $ {} $ :style $ Some $ {} $ :padding-left false`);
  assert.notEqual(result.status, 0, 'Some-wrapped Bool style value must fail preprocessing');
  assert.match(result.output, /E_ASSERT_TYPE_MISMATCH/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid inline style must not run');
});

test('DomProps :style rejects a Bool value at compile time (#355)', () => {
  const result = evaluate(`respo.core/div $ respo.schema/DomProps :style $ Some $ {} $ :padding-left false`);
  assert.notEqual(result.status, 0, 'DomProps Bool style value must fail preprocessing');
  assert.match(result.output, /E_FN_ARG_TYPE_MISMATCH/);
  assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'invalid DomProps style must not run');
});

test('inline style accepts valid mixed keys/values, Option/nil, DomProps, and open maps (#355)', () => {
  const result = evaluate(`let
    a $ respo.core/div $ {} $ :style $ {} (:padding-left 12) (:display :block) (|width |20px) (:margin nil) (:top (Some 4)) (:bottom None)
    b $ respo.core/div $ respo.schema/DomProps :style $ Some $ {} (:padding-left 12) (:display :block) (|width |20px)
    open-style $ assert-type ({} (:padding-left 8)) Dynamic
    c $ respo.core/div $ {} $ :style open-style
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

test('dispatch-fn and event-fn satisfy EventHandler and DomProps :on-click (#389)', () => {
  const result = evaluate(`let
    h1 $ respo.core/dispatch-fn (_e d!)
      d! $ respo.app.schema/Op :clear
    h2 $ respo.core/event-fn (e d!)
      let ((v $ respo.core/event-value e))
        d! $ respo.app.schema/Op :toggle v
    p1 $ respo.schema/DomProps :on-click $ Option :some h1
    p2 $ respo.schema/DomProps :on-input $ Option :some h2
  assert-type h1 respo.schema/EventHandler
  assert-type h2 respo.schema/EventHandler
  assert-type p1 respo.schema/DomProps
  assert-type p2 respo.schema/DomProps
  , &unit`);
  assert.equal(result.status, 0, result.output);
});

test('memo-value-by preserves concrete Element and List Element return types (#391)', () => {
  const result = evaluate(`respo.memo/with-memo-frame $ fn ()
  let
      build-el $ fn (label)
        fn-type $ Fn String (-> respo.schema/Element)
        respo.core/div ({}) (respo.core/<> label)
      build-els $ fn (n)
        fn-type $ Fn Number (-> (List respo.schema/Element))
        [] (respo.core/span ({}) (respo.core/<> (str n)))
      el-1 $ respo.core/memo-value-by :hdr build-el |ok
      el-2 $ respo.core/memo-value-by :hdr build-el |ok
      els-1 $ respo.memo/memo-value-by :items build-els 3
      els-2 $ respo.memo/memo-value-by :items build-els 3
      direct $ respo.memo/memo-value-with-args :direct build-el ([] (respo.schema/state-value |hi))
        fn () $ build-el |hi
    assert-type el-1 respo.schema/Element
    assert-type el-2 respo.schema/Element
    assert-type els-1 $ List respo.schema/Element
    assert-type els-2 $ List respo.schema/Element
    assert-type direct respo.schema/Element
    assert |element-hit-reuses-identity $ identical? el-1 el-2
    assert |list-hit-reuses-identity $ identical? els-1 els-2
    , &unit`);
  assert.equal(result.status, 0, result.output);
});

for (const [name, source, expectedGot] of [
  [
    'memo-value-by rejects asserting Element as Number',
    `respo.memo/with-memo-frame $ fn ()
  let
      build-el $ fn (label)
        fn-type $ Fn String (-> respo.schema/Element)
        respo.core/div ({}) (respo.core/<> label)
      el $ respo.core/memo-value-by :hdr build-el |ok
    assert-type el Number`,
    /got `'respo\.schema\/Element`/,
  ],
  [
    'memo-value-by rejects asserting List Element as List Number',
    `respo.memo/with-memo-frame $ fn ()
  let
      build-els $ fn (n)
        fn-type $ Fn Number (-> (List respo.schema/Element))
        [] (respo.core/span ({}) (respo.core/<> (str n)))
      els $ respo.memo/memo-value-by :items build-els 3
    assert-type els $ List Number`,
    /got `list<'respo\.schema\/Element>`/,
  ],
  [
    'memo-value-with-args rejects asserting Element as Number',
    `respo.memo/with-memo-frame $ fn ()
  let
      build-el $ fn (label)
        fn-type $ Fn String (-> respo.schema/Element)
        respo.core/div ({}) (respo.core/<> label)
      el $ respo.memo/memo-value-with-args :direct build-el ([] (respo.schema/state-value |hi))
        fn () $ build-el |hi
    assert-type el Number`,
    /got `'respo\.schema\/Element`/,
  ],
]) {
  test(`${name} (#391)`, () => {
    const result = evaluate(source);
    assert.notEqual(result.status, 0, 'mismatched memo return assertion must fail preprocessing');
    assert.match(result.output, /E_ASSERT_TYPE_MISMATCH/);
    assert.match(result.output, expectedGot);
    assert.doesNotMatch(result.output, /took [\d.]+ms:/, 'mismatched memo assertion must not run');
  });
}
