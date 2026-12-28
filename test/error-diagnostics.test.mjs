import assert from 'node:assert/strict';
import test from 'node:test';
import { execFileSync } from 'node:child_process';
import { ElementHost } from './dom-host.mjs';
import { optionStruct } from './dom-props.mjs';

globalThis.Element = ElementHost;
globalThis.document = { createElement: name => new ElementHost(name) };

const c = await import('../js-out/calcit.core.mjs');
const { DomPatch, DomProps, Component, RenderNode, format_respo_error } = await import('../js-out/respo.schema.mjs');
const { apply_dom_changes, try_apply_dom_changes, try_move_element$bang } = await import('../js-out/respo.render.patch.mjs');
const { $defref } = await import('../js-out/$runtime.mjs');
const { try_render$bang, _$starglobal_element, clear_cache$bang, keyed_$gt, list_$gt, warn_mount_target_inline_style$bang } = await import('../js-out/respo.core.mjs');
const { build_deliver_event } = await import('../js-out/respo.controller.resolve.mjs');
const { div } = await import('./tag-helpers.mjs');

const list = c.arrayToList;
const tag = c.turn_tag;
const some = v => c._PCT__$o__$o_(c.Option, tag('some'), v);
const none = () => c._PCT__$o__$o_(c.Option, tag('none'));

const makeDiv = (id, children = []) => {
  const props = optionStruct(
    c._$n__PCT__$M_,
    DomProps,
    ...DomProps.fields.flatMap(field => [
      field,
      (typeof field === 'string' ? field : field.value) === 'id' ? id : undefined,
    ]),
  );
  const el = div(props);
  // attach ChildPair list if provided
  if (children.length === 0) return el;
  const pairs = list(children);
  return c.assoc(el, tag('children'), pairs);
};

const makeComp = (name, treeEl) =>
  c._$n__PCT__$M_(
    Component,
    tag('name'), tag(name),
    tag('effects'), list([]),
    tag('listeners'), list([]),
    tag('tree'), some(c._PCT__$o__$o_(RenderNode, tag('element'), treeEl)),
  );

test('try-apply-dom-changes returns structured Result::err with component breadcrumb and DOM parent forensics', () => {
  const mount = new ElementHost('main');
  const root = new ElementHost('div');
  root.id = 'app';
  const listEl = new ElementHost('div');
  listEl.id = 'items';
  listEl.className = 'list primary';
  const onlyChild = new ElementHost('span');
  mount.appendChild(root);
  root.appendChild(listEl);
  listEl.appendChild(onlyChild);

  const coord = list([tag('comp-container'), tag('comp-list'), 'item-42', tag('comp-row')]);
  const nCoord = list([0, 2, 0]);
  const op = c._PCT__$o__$o_(DomPatch, tag('replace-prop'), coord, nCoord, tag('title'), 'updated');

  const res = try_apply_dom_changes(list([op]), mount, () => () => {});
  assert.equal(res.tag, 'err');
  const err = res.fields[0];
  assert.equal(err.kind, tag('missing-patch-target'));
  assert.equal(err.op, tag('replace-prop'));
  assert.match(err.detail, /key=:title/);
  assert.match(err.detail, /failed at depth 1\/3/);
  assert.match(err.detail, /index 2 out of bounds/);
  assert.match(err.detail, /<DIV#items\.list\.primary> \(children=1\)/);
  assert.match(err.hint, /inner-text\/:innerHTML/);

  const formatted = format_respo_error(err);
  assert.match(formatted, /\[Respo\] missing DOM patch target/);
  assert.match(formatted, /component: comp-container > comp-list > item-42 > comp-row/);
  assert.match(formatted, /op:\s+:replace-prop/);
  assert.match(formatted, /n-coord:\s+\(\[\] 0 2 0\)/);
  assert.match(formatted, /<DIV#items\.list\.primary> \(children=1\)/);
});

test('apply-dom-changes throws formatted error containing component breadcrumb even in minified stacks', () => {
  const mount = new ElementHost('main');
  const root = new ElementHost('div');
  mount.appendChild(root);

  const coord = list([tag('comp-page'), tag('comp-card'), 'card-7']);
  const nCoord = list([3, 0]);
  const op = c._PCT__$o__$o_(DomPatch, tag('add-style'), coord, nCoord, tag('color'), 'red');

  assert.throws(
    () => apply_dom_changes(list([op]), mount, () => () => {}),
    err => {
      assert.match(err.message, /\[Respo\] missing DOM patch target/);
      assert.match(err.message, /comp-page > comp-card > card-7/);
      assert.match(err.message, /style=color/);
      assert.match(err.message, /failed at depth 0\/2: index 3 out of bounds on <DIV> \(children=0\)/);
      return true;
    },
  );
});

test('try-move-element! returns structured RespoError for out-of-bounds source or anchor', () => {
  const parent = new ElementHost('ul');
  parent.id = 'todos';
  const a = new ElementHost('li');
  parent.appendChild(a);

  const resSource = try_move_element$bang(parent, list([a]), 5, none(), list([tag('comp-list')]), list([0]));
  assert.equal(resSource.tag, 'err');
  assert.equal(resSource.fields[0].kind, tag('missing-move-source'));
  assert.match(resSource.fields[0].detail, /<UL#todos> \(children=1\)/);

  const resAnchor = try_move_element$bang(parent, list([a]), 0, some(4), list([tag('comp-list')]), list([0]));
  assert.equal(resAnchor.tag, 'err');
  assert.equal(resAnchor.fields[0].kind, tag('missing-move-anchor'));
  assert.match(resAnchor.fields[0].detail, /index: 4/);
});

test('try-render! returns Result::err on nil target and rolls back *global-element on DOM desync', () => {
  clear_cache$bang();
  const comp1 = makeComp('comp-root', makeDiv('root-1'));
  const nilRes = try_render$bang(null, comp1, () => {});
  assert.equal(nilRes.tag, 'err');
  assert.equal(nilRes.fields[0].kind, tag('missing-mount-target'));
  assert.match(format_respo_error(nilRes.fields[0]), /\[Respo\/render!\]-expected-mount-target/);

  const mount = new ElementHost('main');
  const firstMount = try_render$bang(mount, comp1, () => {});
  assert.equal(firstMount.tag, 'ok');
  const savedAfterMount = c.deref(_$starglobal_element);
  assert.equal(savedAfterMount.tag, 'some');

  // Simulate external DOM corruption (e.g., third-party script wipes mount container)
  mount.clearChildren();
  const comp2 = makeComp('comp-root', makeDiv('root-2'));
  const failedRerender = try_render$bang(mount, comp2, () => {});
  assert.equal(failedRerender.tag, 'err');
  assert.equal(failedRerender.fields[0].kind, tag('missing-patch-target'));
  assert.match(format_respo_error(failedRerender.fields[0]), /comp-root/);
  assert.match(failedRerender.fields[0].detail, /has no mounted root element/);

  // *global-element must be rolled back to comp1, not left pointing at unapplied comp2
  const afterRollback = c.deref(_$starglobal_element);
  assert.equal(afterRollback.tag, 'some');
  assert.equal(afterRollback.fields[0], comp1);
  clear_cache$bang();
});

test('build-deliver-event logs component breadcrumb and event name when handler throws', () => {
  const errLogs = [];
  const origError = console.error;
  console.error = (...args) => errLogs.push(args.join(' '));
  try {
    const clickMap = new Map([[tag('click'), () => {
      throw new Error('business validation failed');
    }]]);
    const elProps = optionStruct(
      c._$n__PCT__$M_,
      DomProps,
      ...DomProps.fields.flatMap(field => {
        const name = typeof field === 'string' ? field : field.value;
        if (name === 'id') return [field, 'btn'];
        if (name === 'on') return [field, clickMap];
        return [field, undefined];
      }),
    );
    const el = div(elProps);
    const comp = makeComp('comp-checkout', el);
    const globalRef = $defref('test/global-element', () => some(comp));
    const dispatchRef = $defref('test/dispatch-fn', () => () => {});
    const deliver = build_deliver_event(globalRef, dispatchRef);

    assert.throws(
      () => deliver(list([tag('comp-checkout')]), tag('click'), {}),
      /business validation failed/,
    );
    assert.equal(errLogs.length, 1);
    assert.match(errLogs[0], /\[Respo\] error in event handler/);
    assert.match(errLogs[0], /component: comp-checkout/);
    assert.match(errLogs[0], /op:\s+:click/);
    assert.match(errLogs[0], /business validation failed/);
  } finally {
    console.error = origError;
  }
});

test('create-element macro rejects static :inner-text/:innerHTML combined with children at compile time', () => {
  assert.throws(
    () => {
      execFileSync(
        process.env.CALCIT_BIN || 'calcit',
        ['eval', '--dep', './calcit.cirru', 'respo.core/div ({} (:inner-text |hello)) (respo.core/span ({}))'],
        { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] },
      );
    },
    err => {
      const combined = `${err.stdout || ''}\n${err.stderr || ''}`;
      assert.match(combined, /\[Respo\/compile\].*cannot combine :inner-text with child elements/);
      return true;
    },
  );

  // Explicit nil :inner-text with children must remain valid (zero false positives)
  execFileSync(
    process.env.CALCIT_BIN || 'calcit',
    ['eval', '--dep', './calcit.cirru', 'respo.core/div ({} (:inner-text nil)) (respo.core/span ({}))'],
    { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] },
  );
});

test('keyed-> and list-> reject Element or Component passed as props with actionable error', () => {
  const el = makeDiv('accidental-div');
  const comp = makeComp('comp-card', el);

  for (const fn of [keyed_$gt, list_$gt]) {
    assert.throws(
      () => fn(el, list([])),
      err => {
        assert.match(err.message, /\[Respo\] expected props map or DomProps, got Element \(:div\)/);
        assert.match(err.message, /pass props directly.*instead of wrapping in an element call/);
        return true;
      },
    );

    assert.throws(
      () => fn(comp, list([])),
      err => {
        assert.match(err.message, /\[Respo\] expected props map or DomProps, got Component \(:comp-card\)/);
        assert.match(err.message, /pass props directly.*instead of wrapping in a component call/);
        return true;
      },
    );
  }
});

test('compile-time PropsInput check rejects Element or Component passed as props to keyed->, list->, and div', () => {
  const calcitBin = process.env.CALCIT_BIN || 'calcit';
  const invalidCases = [
    ['keyed-> (div ...)', 'respo.core/keyed-> (respo.core/div ({} (:class-name |list))) ([])'],
    ['list-> (div ...)', 'respo.core/list-> (respo.core/div ({} (:class-name |list))) ([])'],
    ['div (span ...)', 'respo.core/div (respo.core/span ({}))'],
    ['keyed-> (Component ...)', 'respo.core/keyed-> (respo.schema/Component :name :comp-card :effects ([]) :listeners ([]) :tree None) ([])'],
  ];

  for (const [label, expr] of invalidCases) {
    assert.throws(
      () => {
        execFileSync(calcitBin, ['eval', '--dep', './calcit.cirru', expr], {
          encoding: 'utf8',
          stdio: ['ignore', 'pipe', 'pipe'],
        });
      },
      err => {
        const combined = `${err.stdout || ''}\n${err.stderr || ''}`;
        assert.match(combined, /E_GENERIC_WHERE_BOUND_MISMATCH/, `${label} must fail at compile time`);
        return true;
      },
    );
  }

  // Valid props inputs (plain map, DomProps, and literal nil on element macros) must still pass
  execFileSync(
    calcitBin,
    [
      'eval',
      '--dep',
      './calcit.cirru',
      [
        'respo.core/keyed-> ({} (:class-name |list) (:on-click (fn (_e _d!) &unit))) ([])',
        'respo.core/keyed-> (respo.schema/DomProps :class-name (Some |list)) ([])',
        'respo.core/list-> ({} (:class-name |list)) ([])',
        'respo.core/div (respo.schema/DomProps :class-name (Some |box))',
        'respo.core/div nil (respo.core/span ({}))',
      ].join('\n'),
    ],
    { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] },
  );
});

test('warn-mount-target-inline-style! warns on non-empty inline style without mutating target', () => {
  const warnings = [];
  const origWarn = console.warn;
  console.warn = (...args) => warnings.push(args.join(' '));
  try {
    const mount = new ElementHost('div');
    mount.id = 'app';
    mount.setAttribute('style', 'padding:24px;text-align:center');

    warn_mount_target_inline_style$bang(mount);
    assert.equal(warnings.length, 1);
    assert.match(warnings[0], /\[Respo\] mount target <DIV#app> has an inline style attribute \(style=padding:24px;text-align:center\)/);
    assert.match(warnings[0], /boot splash/);
    // Must not mutate intentional user styles on the mount container
    assert.equal(mount.getAttribute('style'), 'padding:24px;text-align:center');

    // Empty or whitespace-only style attribute should stay silent
    warnings.length = 0;
    const cleanMount = new ElementHost('div');
    cleanMount.id = 'clean';
    warn_mount_target_inline_style$bang(cleanMount);
    cleanMount.setAttribute('style', '   ');
    warn_mount_target_inline_style$bang(cleanMount);
    assert.equal(warnings.length, 0);
  } finally {
    console.warn = origWarn;
  }
});
