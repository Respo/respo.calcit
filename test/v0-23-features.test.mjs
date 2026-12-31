import assert from 'node:assert/strict';
import test from 'node:test';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { ElementHost } from './dom-host.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const bin = process.env.CALCIT_BIN ?? 'calcit';

class DelegatableElementHost extends ElementHost {
  constructor(tagName) {
    super(tagName);
    this.id = '';
    this.innerHTML = '';
    this._listeners = new Map();
    this.recordedAdds = [];
  }
  addEventListener(type, fn, opts) {
    this.recordedAdds.push([type, opts]);
    if (!this._listeners.has(type)) this._listeners.set(type, new Set());
    this._listeners.get(type).add(fn);
  }
  removeEventListener(type, fn) {
    this._listeners.get(type)?.delete(fn);
  }
  dispatchEvent(ev) {
    if (!ev.target) {
      Object.defineProperty(ev, 'target', { value: this, configurable: true });
    }
    let stopped = false;
    const origStop = ev.stopPropagation?.bind(ev);
    ev.stopPropagation = () => {
      stopped = true;
      origStop?.();
    };
    let cur = this;
    while (cur && !stopped) {
      const fns = cur._listeners?.get(ev.type);
      if (fns) {
        for (const fn of [...fns]) fn(ev);
      }
      if (!ev.bubbles) break;
      cur = cur.parentElement;
    }
    return true;
  }
  appendChild(child) {
    child.parentElement = this;
    return super.appendChild(child);
  }
}

globalThis.Element = DelegatableElementHost;
if (!globalThis.document) {
  const bodyHost = new DelegatableElementHost('body');
  globalThis.document = {
    body: bodyHost,
    head: new DelegatableElementHost('head'),
    createElement(name) {
      return new DelegatableElementHost(name);
    },
    createElementNS(ns, name) {
      const el = new DelegatableElementHost(name);
      el.namespaceURI = ns;
      return el;
    },
    querySelector(selector) {
      if (selector === 'body') return bodyHost;
      return bodyHost.querySelector(selector);
    },
  };
}

const c = await import('../js-out/calcit.core.mjs');
const {
  create_element_list,
  normalize_dom_props,
  configure_events_$x_,
  _$s_global_element,
} = await import('../js-out/respo.core.mjs');
const { DomProps, EventConfig, ListenerMode } = await import('../js-out/respo.schema.mjs');
const {
  create_static_style_$x_,
  create_style_$x_,
  render_css_block,
  _$s_style_list_in_nodejs,
  _$s_style_indices_in_nodejs,
} = await import('../js-out/respo.css.mjs');
const {
  default_config,
  delegatable_event_name_$q_,
  teardown_root_delegation_$x_,
  register_mount_root_$x_,
  clear_mount_root_$x_,
} = await import('../js-out/respo.render.events.mjs');
const { add_event, rm_event } = await import('../js-out/respo.render.patch.mjs');
const { use_presence } = await import('../js-out/respo.hooks.mjs');
const {
  action_idle,
  action_reset,
  action_reducer,
  run_action_$x_,
  use_action_state,
} = await import('../js-out/respo.resource.mjs');

const tag = c.turn_tag;
const list = c.arrayToList;
const some = v => c._PCT__$o__$o_(c.Option, tag('some'), v);
const none = () => c._PCT__$o__$o_(c.Option, tag('none'));
const unwrap = opt => {
  assert.equal(opt?.tag, 'some', `expected Some, got ${JSON.stringify(opt)}`);
  return opt.fields[0];
};
const field = (struct, key) => unwrap(c.get(struct, tag(key)));

function makeDomProps(overrides) {
  const args = [];
  for (const fieldTag of DomProps.fields) {
    const keyName = c.to_string(fieldTag);
    args.push(fieldTag, keyName in overrides ? overrides[keyName] : none());
  }
  return c._$n__PCT__$M_(DomProps, ...args);
}

function evaluate(source) {
  const result = spawnSync(bin, ['eval', '--dep', './calcit.cirru', source], {
    cwd: root,
    encoding: 'utf8',
    timeout: 30_000,
  });
  assert.ifError(result.error);
  assert.equal(result.signal, null);
  return { status: result.status, output: result.stdout + result.stderr };
}

function makeEventConfig(stopProp, modeName) {
  return c._$n__PCT__$M_(
    EventConfig,
    tag('stop-propagation?'),
    stopProp,
    tag('listener-mode'),
    c._PCT__$o__$o_(ListenerMode, tag(modeName))
  );
}

function resetEvents() {
  c.reset_$x_(_$s_global_element, none());
  clear_mount_root_$x_();
  configure_events_$x_(default_config);
}

test('DomProps fast path builds Element directly without map decoding and matches map props', () => {
  const onClick = () => {};
  const extraAttrs = c._$n__$M_(tag('data-extra'), 'yes', tag('title'), 'override-title');
  const dp = makeDomProps({
    'class-name': some('card'),
    id: some('card-1'),
    title: some('orig-title'),
    disabled: some(true),
    'on-click': some(onClick),
    attrs: some(extraAttrs),
  });
  const el = create_element_list(tag('button'), dp, list([]));
  const attrs = c.listToArray(field(el, 'attrs')).map(pair => {
    const [k, v] = c.listToArray(pair);
    return [c.to_string(k), v];
  });
  assert.deepEqual(attrs, [
    ['class-name', 'card'],
    ['data-extra', 'yes'],
    ['disabled', true],
    ['id', 'card-1'],
    ['title', 'override-title'],
  ]);
  const events = field(el, 'event');
  assert.equal(unwrap(c.get(events, tag('click'))), onClick);

  const normalized = normalize_dom_props(dp);
  assert.equal(unwrap(c.get(normalized, tag('class-name'))), 'card');
  assert.equal(unwrap(c.get(normalized, tag('data-extra'))), 'yes');
  assert.equal(unwrap(c.get(normalized, tag('title'))), 'override-title');
});

test('compile-time {} literal props lowering auto-types inline fn (e d!) with *dispatch-op', () => {
  const ok = evaluate(`respo.core/div
  {}
    :class-name |btn
    :on-click $ fn (_e d!)
      d! $ respo.app.schema/Op :clear`);
  assert.equal(ok.status, 0, ok.output);

  const bad = evaluate(`respo.core/div
  {}
    :class-name |btn
    :on-click $ fn (_e d!)
      d! :not-an-op`);
  assert.notEqual(bad.status, 0, 'invalid op in bare inline fn (e d!) should fail type check');
});

test('static defstyle pre-renders via create-static-style! and matches create-style! CSS output', () => {
  // Verify macro expansion of static defstyle emits create-static-style! with pre-rendered CSS
  const expanded = evaluate(`ns app.main $ :require
  respo.css :refer $ defstyle

let
    form $ macroexpand $ quote $ defstyle style-badge $ {}
      |& $ {} (:color :red) (:font-size 14)
  assert= true $ .includes? (to-lispy-string form) |create-static-style!`);
  assert.equal(expanded.status, 0, expanded.output);

  // Verify browser <style> element creation & in-place update equivalence between create-static-style! and create-style!
  const rules = c._$n__$M_('&', c._$n__$M_(tag('color'), tag('red')));
  const expectedCss = render_css_block('demo_static__test', rules);
  const name1 = create_static_style_$x_('demo_static__test', expectedCss);
  assert.equal(name1, 'demo_static__test');
  const styleEl = globalThis.document.head.nodes.find(n => n.id === 'demo_static__test');
  assert.ok(styleEl, 'create-static-style! should mount <style> element');
  assert.equal(styleEl.innerHTML, expectedCss);

  // Updating with a new CSS block replaces in place without appending another <style>
  const countBefore = globalThis.document.head.nodes.length;
  const updatedCss = '.demo_static__test {\ncolor:blue;\n}';
  create_static_style_$x_('demo_static__test', updatedCss);
  assert.equal(globalThis.document.head.nodes.length, countBefore);
  assert.equal(styleEl.innerHTML, updatedCss);

  // Compare with create-style!
  const runtimeName = create_style_$x_('demo_runtime__test', rules);
  assert.equal(runtimeName, 'demo_runtime__test');
  const runtimeEl = globalThis.document.head.nodes.find(n => n.id === 'demo_runtime__test');
  assert.ok(runtimeEl);
  assert.equal(runtimeEl.innerHTML, render_css_block('demo_runtime__test', rules));
});

test('ListenerMode :delegated attaches single root listener for bubbling events and direct listeners for non-bubbling/passive events', () => {
  resetEvents();
  try {
    configure_events_$x_(makeEventConfig(false, 'delegated'));
    const container = new DelegatableElementHost('div');
    const parent = new DelegatableElementHost('div');
    const child = new DelegatableElementHost('button');
    container.appendChild(parent);
    parent.appendChild(child);
    register_mount_root_$x_(container);

    const log = [];
    const coord = list([]);
    add_event(parent, tag('click'), () => () => log.push('parent-click'), coord);
    add_event(child, tag('click'), () => () => log.push('child-click'), coord);
    add_event(child, tag('wheel'), () => () => log.push('child-wheel'), coord);
    add_event(child, tag('scroll'), () => () => log.push('child-scroll'), coord);

    assert.equal(child.recordedAdds.filter(([t]) => t === 'click').length, 0);
    assert.equal(parent.recordedAdds.filter(([t]) => t === 'click').length, 0);
    assert.equal(container.recordedAdds.filter(([t]) => t === 'click').length, 1);

    const wheelAdd = child.recordedAdds.find(([t]) => t === 'wheel');
    assert.ok(wheelAdd, 'wheel should attach directly');
    assert.equal(wheelAdd[1].passive, true);
    const scrollAdd = child.recordedAdds.find(([t]) => t === 'scroll');
    assert.ok(scrollAdd, 'scroll should attach directly');

    child.dispatchEvent(new Event('click', { bubbles: true }));
    assert.deepEqual(log, ['child-click', 'parent-click']);

    log.length = 0;
    c.reset_$x_(_$s_global_element, none());
    configure_events_$x_(makeEventConfig(true, 'delegated'));
    child.dispatchEvent(new Event('click', { bubbles: true }));
    assert.deepEqual(log, ['child-click']);

    rm_event(child, tag('click'));
    assert.equal(child.__respo_calcit_delegated_handlers, undefined);
    rm_event(parent, tag('click'));
    assert.equal(parent.__respo_calcit_delegated_handlers, undefined);

    teardown_root_delegation_$x_(container);
    assert.equal(container.__respo_calcit_root_delegation_events, undefined);
    assert.equal(delegatable_event_name_$q_('click'), true);
    assert.equal(delegatable_event_name_$q_('scroll'), false);
  } finally {
    resetEvents();
  }
});

test('use-presence tracks entering/open/exiting/closed phases and data-state', () => {
  const closedP = use_presence(c._$n__$M_(), false, 150);
  assert.equal(field(closedP, 'mounted?'), false);
  assert.equal(c.to_string(field(closedP, 'phase')), 'closed');
  assert.equal(field(closedP, 'data-state'), 'closed');

  const enteringStates = c._$n__$M_(
    tag('cursor'),
    list([tag('modal')]),
    tag('presence-mounted'),
    c._$n__$M_(tag('data'), false)
  );
  const enteringP = use_presence(enteringStates, true, 150);
  assert.equal(field(enteringP, 'mounted?'), true);
  assert.equal(c.to_string(field(enteringP, 'phase')), 'entering');
  assert.equal(field(enteringP, 'data-state'), 'open');

  const exitingStates = c._$n__$M_(
    tag('cursor'),
    list([tag('modal')]),
    tag('presence-mounted'),
    c._$n__$M_(tag('data'), true)
  );
  const exitingP = use_presence(exitingStates, false, 150);
  assert.equal(field(exitingP, 'mounted?'), true);
  assert.equal(c.to_string(field(exitingP, 'phase')), 'exiting');
  assert.equal(field(exitingP, 'data-state'), 'closed');
});

test('ActionState / action-reducer / run-action! / use-action-state guard stale responses and handle rejections/reset', async () => {
  let state = action_idle(none());
  const emit = ev => {
    state = action_reducer(state, ev);
  };

  let resolve1;
  let resolve2;
  const p1 = new Promise(r => { resolve1 = r; });
  const p2 = new Promise(r => { resolve2 = r; });

  const id1 = run_action_$x_(() => p1, emit);
  assert.equal(field(state, 'pending?'), true);
  assert.equal(field(state, 'submit-count'), 1);

  const id2 = run_action_$x_(() => p2, emit);
  assert.equal(field(state, 'pending?'), true);
  assert.equal(field(state, 'submit-count'), 2);
  assert.notEqual(id1, id2);

  // Stale p1 resolves AFTER p2 started -> must be ignored!
  resolve1('stale-result');
  await new Promise(r => setTimeout(r, 0));
  assert.equal(field(state, 'pending?'), true);

  // Fresh p2 resolves -> updates state!
  resolve2('fresh-result');
  await new Promise(r => setTimeout(r, 0));
  assert.equal(field(state, 'pending?'), false);
  assert.equal(field(state, 'submit-count'), 2);
  assert.equal(unwrap(field(state, 'data')), 'fresh-result');

  // use-action-state handle
  const handle = use_action_state(state, emit);
  assert.equal(field(handle, 'pending?'), false);
  assert.equal(field(handle, 'submit-count'), 2);

  // Rejected promise transitions to :failed
  run_action_$x_(() => Promise.reject('network-down'), emit);
  await new Promise(r => setTimeout(r, 0));
  assert.equal(field(state, 'pending?'), false);
  assert.equal(unwrap(field(state, 'error')), 'network-down');

  // Reset clears data and error
  emit(action_reset());
  assert.equal(field(state, 'pending?'), false);
  assert.equal(field(state, 'data').tag, 'none');
  assert.equal(field(state, 'error').tag, 'none');
  assert.equal(field(state, 'submit-count'), 3);
});
