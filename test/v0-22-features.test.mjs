import assert from 'node:assert/strict';
import test from 'node:test';
import { execFileSync } from 'node:child_process';
import { ElementHost } from './dom-host.mjs';

class SelectElementHost extends ElementHost {
  constructor() {
    super('select');
    this._selectedValue = '';
  }
  set value(next) {
    // Real browser <select>: assigning .value only selects an <option> already present in children!
    const hasMatchingOption = this.nodes.some(opt => opt.localName === 'option' && opt.value === String(next));
    this._selectedValue = hasMatchingOption ? String(next) : (this.nodes[0]?.value ?? '');
  }
  get value() {
    return this._selectedValue;
  }
}

class InputElementHost extends ElementHost {
  constructor() {
    super('input');
    this._val = '';
    this.selectionStart = 0;
    this.selectionEnd = 0;
    this.setSelectionCalls = [];
  }
  set value(next) {
    this._val = next == null ? '' : String(next);
    // Real browser <input>: assigning .value jumps cursor to end of text unless restored!
    this.selectionStart = this._val.length;
    this.selectionEnd = this._val.length;
  }
  get value() {
    return this._val;
  }
  setSelectionRange(start, end) {
    this.selectionStart = start;
    this.selectionEnd = end;
    this.setSelectionCalls.push([start, end]);
  }
}

const bodyHost = new ElementHost('body');
let activeElementRef = null;
let viewTransitionCalls = 0;

globalThis.Element = ElementHost;
globalThis.document = {
  body: bodyHost,
  get activeElement() {
    return activeElementRef;
  },
  createElement(name) {
    if (name === 'select') return new SelectElementHost();
    if (name === 'input') return new InputElementHost();
    return new ElementHost(name);
  },
  createElementNS(ns, name) {
    const el = new ElementHost(name);
    el.namespaceURI = ns;
    return el;
  },
  querySelector(selector) {
    if (selector === 'body') return bodyHost;
    return bodyHost.querySelector(selector);
  },
};

const c = await import('../js-out/calcit.core.mjs');
const m = await import('../js-out/respo.memo.mjs');
const { DomPatch, Component, RenderNode } = await import('../js-out/respo.schema.mjs');
const {
  render_$x_,
  try_render$bang,
  clear_cache$bang,
  _$starglobal_element,
  create_element_list,
  create_portal,
  comp_error_boundary,
  create_context,
  with_context,
  use_context,
  format_vdom_tree,
  get_render_stats,
  set_debug_trace_$x_,
  install_devtools_hook_$x_,
} = await import('../js-out/respo.core.mjs');
const { start_view_transition_$x_ } = await import('../js-out/respo.dom.mjs');
const { replace_prop, rm_prop, apply_dom_changes } = await import('../js-out/respo.render.patch.mjs');
const { event__GT_edn } = await import('../js-out/respo.util.format.mjs');
const { load_resource_$x_ } = await import('../js-out/respo.resource.mjs');

const tag = c.turn_tag;
const list = c.arrayToList;
const some = v => c._PCT__$o__$o_(c.Option, tag('some'), v);
const none = () => c._PCT__$o__$o_(c.Option, tag('none'));
const resetMount = () => {
  c.reset_$x_(_$starglobal_element, none());
  clear_cache$bang();
};

const el = (name, propsObj = {}, ...children) => {
  const entries = [];
  for (const [k, v] of Object.entries(propsObj)) {
    entries.push(tag(k), v);
  }
  return create_element_list(tag(name), c._$n__$M_(...entries), list(children));
};

const wrapComp = (name, childEl) =>
  c._$n__PCT__$M_(
    Component,
    tag('name'), tag(name),
    tag('effects'), list([]),
    tag('listeners'), list([]),
    tag('tree'), some(c._PCT__$o__$o_(RenderNode, tag('element'), childEl)),
  );

test('standard render! automatically commits memo frames and hits cache on rerender', () => {
  resetMount();
  m.reset_component_caches_$x_();
  const mount = new ElementHost('main');
  let computeCalls = 0;
  const expensive = n => {
    computeCalls++;
    return `computed:${n}`;
  };

  const buildDefcompLikeTree = n =>
    m.with_defcomp_memo_scope(() => {
      const text = m.memo_value_with_args('header', expensive, list([n]), () => expensive(n));
      return wrapComp('app-root', el('div', { 'inner-text': text }));
    });

  render_$x_(mount, buildDefcompLikeTree(1), () => {});
  assert.equal(computeCalls, 1);
  assert.equal(m.component_cache_size(), 1);
  assert.equal(mount.firstElementChild.innerText, 'computed:1');

  // Rerendering with unchanged args under standard render! hits the committed memo cache!
  render_$x_(mount, buildDefcompLikeTree(1), () => {});
  assert.equal(computeCalls, 1);

  // Failed try-render! aborts staged entries without corrupting committed cache
  const failedRes = try_render$bang(null, buildDefcompLikeTree(2), () => {});
  assert.equal(failedRes.tag, 'err');
  assert.equal(computeCalls, 2);

  render_$x_(mount, buildDefcompLikeTree(1), () => {});
  assert.equal(computeCalls, 2);
  resetMount();
});

test('<select :value> mounts children before attributes so initial option value is selected', () => {
  resetMount();
  const mount = new ElementHost('main');
  const tree = wrapComp(
    'select-demo',
    el(
      'select',
      { value: 'b' },
      el('option', { value: 'a', 'inner-text': 'Option A' }),
      el('option', { value: 'b', 'inner-text': 'Option B' }),
    ),
  );
  render_$x_(mount, tree, () => {});
  assert.equal(mount.firstElementChild.value, 'b');
  resetMount();
});

test('controlled focused <input :value> preserves selectionStart and selectionEnd across patches', () => {
  resetMount();
  const mount = new ElementHost('main');
  render_$x_(mount, wrapComp('input-demo', el('input', { value: 'helo' })), () => {});
  const inputEl = mount.firstElementChild;
  activeElementRef = inputEl;
  inputEl.selectionStart = 2;
  inputEl.selectionEnd = 2;

  try {
    replace_prop(inputEl, tag('value'), 'HELLO');
    assert.equal(inputEl.value, 'HELLO');
    assert.deepEqual(inputEl.setSelectionCalls, [[2, 2]]);
    assert.equal(inputEl.selectionStart, 2);
    assert.equal(inputEl.selectionEnd, 2);
  } finally {
    activeElementRef = null;
    resetMount();
  }
});

test('HTML attributes route via setAttribute and boolean rm-prop resets to false instead of null', () => {
  resetMount();
  const mount = new ElementHost('main');
  const tree = wrapComp(
    'attr-demo',
    el('input', {
      'aria-expanded': 'true',
      role: 'combobox',
      'html-for': 'field-1',
      list: 'suggestions',
      form: 'checkout-form',
      'popover-target': 'menu-pop',
      'tab-index': 0,
      'read-only': true,
      required: true,
      hidden: true,
    }),
  );
  render_$x_(mount, tree, () => {});
  const node = mount.firstElementChild;
  assert.equal(node.getAttribute('aria-expanded'), 'true');
  assert.equal(node.getAttribute('role'), 'combobox');
  assert.equal(node.getAttribute('for'), 'field-1');
  assert.equal(node.getAttribute('list'), 'suggestions');
  assert.equal(node.getAttribute('form'), 'checkout-form');
  assert.equal(node.getAttribute('popovertarget'), 'menu-pop');
  assert.equal(node.getAttribute('tabindex'), '0');
  assert.equal(node.readOnly, true);
  assert.equal(node.required, true);
  assert.equal(node.hidden, true);

  rm_prop(node, tag('read-only'));
  rm_prop(node, tag('required'));
  rm_prop(node, tag('hidden'));
  rm_prop(node, tag('list'));
  assert.equal(node.readOnly, false);
  assert.equal(node.required, false);
  assert.equal(node.hidden, false);
  assert.equal(node.getAttribute('list'), null);
  resetMount();
});

test('create-portal mounts, updates, forwards *dispatch-fn events, and cleans up on unmount without disturbing main app', () => {
  resetMount();
  bodyHost.clearChildren();
  const appMount = new ElementHost('div');
  appMount.id = 'app';
  const overlayRoot = new ElementHost('div');
  overlayRoot.id = 'overlay-root';
  bodyHost.appendChild(appMount);
  bodyHost.appendChild(overlayRoot);

  const dispatched = [];
  const dispatch = op => dispatched.push(op);

  const renderApp = (open, label) =>
    wrapComp(
      'portal-app',
      el(
        'div',
        { id: 'main-card' },
        open
          ? create_portal(
              '#overlay-root',
              el('button', {
                id: 'portal-btn',
                'inner-text': label,
                'on-click': (_e, d) => d('portal-clicked'),
              }),
            )
          : el('span', { 'inner-text': 'closed' }),
      ),
    );

  render_$x_(appMount, renderApp(true, 'Confirm'), dispatch);
  assert.equal(overlayRoot.nodes.length, 1);
  const portalWrapper = overlayRoot.firstElementChild;
  assert.equal(portalWrapper.style.getPropertyValue('display'), 'contents');
  const portalBtn = portalWrapper.firstElementChild;
  assert.equal(portalBtn.innerText, 'Confirm');

  // Event dispatched inside portal forwards through *dispatch-fn!
  portalBtn.dispatchEvent(new Event('click'));
  assert.deepEqual(dispatched, ['portal-clicked']);

  // Updating portal content patches in place without remounting wrapper
  render_$x_(appMount, renderApp(true, 'Updated Confirm'), dispatch);
  assert.equal(overlayRoot.firstElementChild, portalWrapper);
  assert.equal(portalWrapper.firstElementChild.innerText, 'Updated Confirm');

  // Unmounting portal removes wrapper cleanly while main app stays intact
  render_$x_(appMount, renderApp(false, ''), dispatch);
  assert.equal(overlayRoot.nodes.length, 0);
  assert.equal(appMount.firstElementChild.id, 'main-card');
  resetMount();
  bodyHost.clearChildren();
});

test('comp-error-boundary logs via console.error and passes structured ErrorBoundaryInfo to fallback', () => {
  const errLogs = [];
  const origError = console.error;
  console.error = (...args) => errLogs.push(args.join(' '));
  try {
    const recovered = comp_error_boundary(
      'payment-widget',
      () => {
        throw new Error('card token expired');
      },
      info => wrapComp('fallback-card', el('div', { 'inner-text': `${info.boundary}:${info.message}` })),
    );
    assert.equal(errLogs.length, 1);
    assert.match(errLogs[0], /\[Respo ErrorBoundary payment-widget\]/);
    assert.match(errLogs[0], /card token expired/);
    const mount = new ElementHost('main');
    resetMount();
    render_$x_(mount, recovered, () => {});
    assert.match(mount.firstElementChild.innerText, /payment-widget:.*card token expired/);
  } finally {
    console.error = origError;
    resetMount();
  }
});

test('with-context restores previous context value even when build-fn throws on JS', () => {
  const ctx = create_context('locale', 'en-US');
  assert.equal(use_context(ctx), 'en-US');
  assert.throws(() => {
    with_context(ctx, 'zh-CN', () => {
      assert.equal(use_context(ctx), 'zh-CN');
      throw new Error('render aborted');
    });
  }, /render aborted/);
  assert.equal(use_context(ctx), 'en-US');
});

test('load-resource! uses 2-arg promise-settled! so exceptions inside :ready handler are NOT misreported as :failed', () => {
  const resourceUrl = new URL('../js-out/respo.resource.mjs', import.meta.url).href;
  execFileSync(process.execPath, [
    '--input-type=module',
    '-e',
    `
    const { load_resource_$x_ } = await import(${JSON.stringify(resourceUrl)});
    const actions = [];
    let unhandledError = null;
    process.on('unhandledRejection', err => { unhandledError = err; });
    load_resource_$x_(
      () => Promise.resolve({ ok: true }),
      action => {
        actions.push(action.tag);
        if (action.tag === 'ready') throw new Error('reducer bug inside ready callback');
      },
    );
    await new Promise(resolve => setTimeout(resolve, 20));
    if (JSON.stringify(actions) !== JSON.stringify(['started', 'ready'])) {
      throw new Error('Unexpected resource actions: ' + JSON.stringify(actions));
    }
    if (!unhandledError || !unhandledError.message.includes('reducer bug inside ready callback')) {
      throw new Error('Expected ready callback exception to surface instead of being swallowed');
    }
  `,
  ]);
});

test('start-view-transition! invokes document.startViewTransition when present and falls back cleanly', () => {
  viewTransitionCalls = 0;
  let callbackRuns = 0;
  globalThis.document.startViewTransition = cb => {
    viewTransitionCalls++;
    cb();
    return { ready: Promise.resolve() };
  };
  try {
    start_view_transition_$x_(() => {
      callbackRuns++;
    });
    assert.equal(viewTransitionCalls, 1);
    assert.equal(callbackRuns, 1);
  } finally {
    delete globalThis.document.startViewTransition;
  }
  start_view_transition_$x_(() => {
    callbackRuns++;
  });
  assert.equal(viewTransitionCalls, 1);
  assert.equal(callbackRuns, 2);
});

test('respo.css adopts one shared Constructable CSSStyleSheet when supported instead of creating <style> nodes', () => {
  const moduleUrl = new URL('../js-out/respo.css.mjs', import.meta.url).href;
  const coreUrl = new URL('../js-out/calcit.core.mjs', import.meta.url).href;
  execFileSync(process.execPath, [
    '--input-type=module',
    '-e',
    `
    let styleTagsCreated = 0;
    class FakeCSSStyleSheet {
      constructor() { this.cssText = ''; }
      replaceSync(text) { this.cssText = text; }
    }
    globalThis.CSSStyleSheet = FakeCSSStyleSheet;
    globalThis.document = {
      adoptedStyleSheets: [],
      createElement() { styleTagsCreated++; return { id: '', innerHTML: '' }; },
      head: { appendChild() {} },
    };
    const c = await import(${JSON.stringify(coreUrl)});
    const css = await import(${JSON.stringify(moduleUrl)});
    const tags = c.init_tags(['color', 'padding']);
    css.create_style_$x_('btn-a', c._$n__$M_('&', c._$n__$M_(tags.color, 'red')));
    css.create_style_$x_('btn-b', c._$n__$M_('&', c._$n__$M_(tags.padding, 8)));
    await Promise.resolve();
    if (styleTagsCreated !== 0) throw new Error('Expected 0 <style> elements when adoptedStyleSheets is supported');
    if (globalThis.document.adoptedStyleSheets.length !== 1) throw new Error('Expected exactly 1 adopted CSSStyleSheet');
    const combined = globalThis.document.adoptedStyleSheets[0].cssText;
    if (!combined.includes('.btn-a') || !combined.includes('.btn-b')) {
      throw new Error('Expected combined CSS rules in adopted stylesheet, got: ' + combined);
    }
  `,
  ]);
});

test('event->edn populates :is-composing?, pointer modifiers, modern events, and safe contenteditable fallbacks', () => {
  const composingKey = event__GT_edn({
    type: 'keydown',
    key: 'Enter',
    code: 'Enter',
    keyCode: 229,
    isComposing: true,
    ctrlKey: false,
    metaKey: false,
    altKey: false,
    shiftKey: false,
    preventDefault() {},
    stopPropagation() {},
  });
  assert.equal(composingKey['is-composing?'], true);

  const pointerEv = event__GT_edn({
    type: 'pointerdown',
    metaKey: true,
    shiftKey: true,
    ctrlKey: false,
    altKey: false,
    preventDefault() {},
    stopPropagation() {},
  });
  assert.equal(pointerEv['meta?'], true);
  assert.equal(pointerEv['shift?'], true);
  assert.equal(pointerEv.msg, null);

  const contentEditableInput = event__GT_edn({
    type: 'input',
    target: { isContentEditable: true },
    preventDefault() {},
    stopPropagation() {},
  });
  assert.equal(contentEditableInput.value, '');
  assert.equal(contentEditableInput.checked, false);
});

test('unmount effect error isolation still runs sibling unmount cleanups before re-throwing', () => {
  const mount = new ElementHost('main');
  const root = new ElementHost('div');
  const first = new ElementHost('span');
  const second = new ElementHost('span');
  root.appendChild(first);
  root.appendChild(second);
  mount.appendChild(root);

  const cleanedUp = [];
  const p1 = c._PCT__$o__$o_(DomPatch, tag('effect-unmount'), list([tag('comp-a')]), list([0]), () => {
    cleanedUp.push('first-attempted');
    throw new Error('first unmount boom');
  });
  const p2 = c._PCT__$o__$o_(DomPatch, tag('effect-unmount'), list([tag('comp-b')]), list([1]), () => {
    cleanedUp.push('second-cleaned-up');
  });

  const origError = console.error;
  console.error = () => {};
  try {
    assert.throws(() => apply_dom_changes(list([p1, p2]), mount, () => () => {}), /first unmount boom/);
  } finally {
    console.error = origError;
  }
  assert.deepEqual(cleanedUp, ['first-attempted', 'second-cleaned-up']);
});

test('dev? auto-detects localhost in browser and set-dom-prop! warns on rejected Reflect.set writes', () => {
  const domUrl = new URL('../js-out/respo.dom.mjs', import.meta.url).href;
  const schemaUrl = new URL('../js-out/respo.schema.mjs', import.meta.url).href;
  execFileSync(process.execPath, [
    '--input-type=module',
    '-e',
    `
    delete process.env.mode;
    globalThis.location = {
      href: 'http://localhost:5173/',
      origin: 'http://localhost:5173',
      protocol: 'http:',
      host: 'localhost:5173',
      hostname: 'localhost',
      port: '5173',
      pathname: '/',
      search: '',
      hash: '',
      assign() {},
      replace() {},
      reload() {},
    };
    const { dev_$q_ } = await import(${JSON.stringify(schemaUrl)});
    if (dev_$q_ !== true) throw new Error('Expected dev? === true on localhost without ?mode=dev');
    const { set_dom_prop_$x_ } = await import(${JSON.stringify(domUrl)});
    const warnings = [];
    console.warn = (...args) => warnings.push(args.join(' '));
    const readOnlyTarget = {};
    Object.defineProperty(readOnlyTarget, 'readOnlyGetter', { get: () => 'fixed', configurable: false });
    set_dom_prop_$x_(readOnlyTarget, 'readOnlyGetter', 'mutated');
    if (warnings.length !== 1 || !warnings[0].includes('DOM property assignment rejected')) {
      throw new Error('Expected rejected Reflect.set warning, got: ' + JSON.stringify(warnings));
    }
  `,
  ]);
});

test('use-clipboard .copy! sets .copied? only on async Promise resolution and warns on rejection', async () => {
  const {
    use_clipboard,
    ClipboardHook_ClipboardOps$impl$copy$bang,
    ClipboardHook_ClipboardOps$impl$copied$q,
    ClipboardHook_ClipboardOps$impl$reset$bang,
  } = await import('../js-out/respo.hooks.mjs');
  const { empty_states, update_state_tree } = await import('../js-out/respo.cursor.mjs');
  const { _$g__$g_ } = await import('../js-out/respo.core.mjs');

  let resolveClip;
  let rejectClip;
  let shouldReject = false;
  const savedNav = globalThis.navigator;
  Object.defineProperty(globalThis, 'navigator', {
    configurable: true,
    value: {
      clipboard: {
        writeText: () =>
          new Promise((res, rej) => {
            if (shouldReject) rejectClip = rej;
            else resolveClip = res;
          }),
      },
    },
  });
  const warnings = [];
  const origWarn = console.warn;
  console.warn = (...args) => warnings.push(args.join(' '));
  try {
    let states = empty_states();
    const d = op => {
      if (op.tag === 'states') {
        states = update_state_tree(states, c._$n_enum_$o_nth(op, 1), c._$n_enum_$o_nth(op, 2));
      }
    };
    const readCb = () => use_clipboard(states, none());
    ClipboardHook_ClipboardOps$impl$copy$bang(readCb(), 'hello', d);
    // Before Promise settles, .copied? must still be false!
    assert.equal(ClipboardHook_ClipboardOps$impl$copied$q(readCb()), false);
    resolveClip();
    await new Promise(r => setTimeout(r, 15));
    assert.equal(ClipboardHook_ClipboardOps$impl$copied$q(readCb()), true);

    // Reset and test rejected clipboard Promise
    ClipboardHook_ClipboardOps$impl$reset$bang(readCb(), d);
    assert.equal(ClipboardHook_ClipboardOps$impl$copied$q(readCb()), false);
    shouldReject = true;
    ClipboardHook_ClipboardOps$impl$copy$bang(readCb(), 'blocked', d);
    rejectClip(new Error('NotAllowedError'));
    await new Promise(r => setTimeout(r, 15));
    assert.equal(ClipboardHook_ClipboardOps$impl$copied$q(readCb()), false);
    assert.equal(warnings.length, 1);
    assert.match(warnings[0], /\[Respo\] clipboard write failed:.*NotAllowedError/);
  } finally {
    console.warn = origWarn;
    if (savedNav === undefined) delete globalThis.navigator;
    else Object.defineProperty(globalThis, 'navigator', { configurable: true, value: savedNav });
  }
});

test('render telemetry, live trace logging, format-vdom-tree, and window.__RESPO_DEBUG__ work end-to-end', () => {
  resetMount();
  install_devtools_hook_$x_();
  assert.ok(globalThis.__RESPO_DEBUG__, 'Expected globalThis.__RESPO_DEBUG__ to be installed');
  assert.equal(Object.isFrozen(globalThis.__RESPO_DEBUG__), true);

  const debugLogs = [];
  const infoLogs = [];
  const logLogs = [];
  const origDebug = console.debug;
  const origInfo = console.info;
  const origLog = console.log;
  console.debug = (...args) => debugLogs.push(args.join(' '));
  console.info = (...args) => infoLogs.push(args.join(' '));
  console.log = (...args) => logLogs.push(args.join(' '));

  try {
    const beforeStats = get_render_stats();
    const mount = new ElementHost('main');
    let clicked = 0;

    // Enable live trace via DevTools hook
    assert.equal(globalThis.__RESPO_DEBUG__.trace(true), true);
    assert.match(infoLogs[0], /\[Respo Trace\] enabled/);

    const buildTree = label =>
      wrapComp(
        'debug-app',
        el(
          'div',
          { id: 'box' },
          el('button', {
            'inner-text': label,
            'on-click': () => {
              clicked++;
            },
          }),
        ),
      );

    render_$x_(mount, buildTree('First'), () => {});
    const afterMount = get_render_stats();
    assert.equal(afterMount['render-count'], beforeStats['render-count'] + 1);
    assert.ok(afterMount['last-duration-ms'] >= 0);
    assert.ok(debugLogs.some(line => line.includes('[Respo Trace] render #')));

    // Trigger DOM event and check [Respo Event] trace log
    const btn = mount.firstElementChild.firstElementChild;
    btn.dispatchEvent(new Event('click'));
    assert.equal(clicked, 1);
    assert.ok(debugLogs.some(line => line.includes('[Respo Event] :click @')));

    // Rerender with updated label
    render_$x_(mount, buildTree('Second'), () => {});
    const afterRerender = get_render_stats();
    assert.equal(afterRerender['render-count'], afterMount['render-count'] + 1);
    assert.ok(afterRerender['last-patch-count'] >= 1);

    // Inspect DevTools .stats() and .tree()
    const dtStats = globalThis.__RESPO_DEBUG__.stats();
    assert.equal(dtStats.renderCount, afterRerender['render-count']);
    assert.equal(dtStats.lastPatchCount, afterRerender['last-patch-count']);
    assert.equal(dtStats.traceEnabled, true);

    const treeText = globalThis.__RESPO_DEBUG__.tree();
    assert.match(treeText, /<Component :debug-app>/);
    assert.match(treeText, /<div>/);
    assert.match(treeText, /\[0\] <button>/);

    // Disable trace cleanly
    assert.equal(globalThis.__RESPO_DEBUG__.trace(false), false);
    assert.equal(globalThis.__RESPO_DEBUG__.stats().traceEnabled, false);
  } finally {
    set_debug_trace_$x_(false);
    console.debug = origDebug;
    console.info = origInfo;
    console.log = origLog;
    resetMount();
  }
});

