import assert from "node:assert/strict";
import test from "node:test";
import * as c from "../js-out/calcit.core.mjs";
import {
  configure_events_$x_,
  flush_scheduled_render_$x_,
  hydrate_app_$x_,
  install_devtools_hook_$x_,
  render_$x_,
  schedule_render_$x_,
  _$s_dispatch_fn,
  _$s_global_element,
} from "../js-out/respo.core.mjs";
import { cached_state_lookup, cached_state_store_$x_ } from "../js-out/respo.cursor.mjs";
import { attach_element_size_ref_$x_, use_element_size } from "../js-out/respo.hooks.mjs";
import { Component, Element, EventConfig, ListenerMode, RenderNode, ChildPair } from "../js-out/respo.schema.mjs";
import { default_config } from "../js-out/respo.render.events.mjs";
import { stripHarvestedDynamicStylesFromCode } from "../vite-plugin-respo-css.mjs";
import { ElementHost } from "./dom-host.mjs";
import { div, button } from "./tag-helpers.mjs";

const NONE = c._PCT__$o__$o_(c.Option, c.newTag("none"));
const some = (v) => c._PCT__$o__$o_(c.Option, c.newTag("some"), v);
const renderEl = (el) => c._PCT__$o__$o_(RenderNode, c.newTag("element"), el);

class HydratableElementHost extends ElementHost {
  constructor(tagName) {
    super(tagName);
    this.id = "";
    this.innerHTML = "";
    this.localName = String(tagName).toLowerCase();
    this._listeners = new Map();
  }
  get childElementCount() {
    return this.nodes.length;
  }
  get firstElementChild() {
    return this.nodes.length > 0 ? this.nodes[0] : null;
  }
  addEventListener(type, fn) {
    if (!this._listeners.has(type)) this._listeners.set(type, new Set());
    this._listeners.get(type).add(fn);
  }
  removeEventListener(type, fn) {
    this._listeners.get(type)?.delete(fn);
  }
}

function createFakeDocument() {
  const head = new HydratableElementHost("head");
  return {
    head,
    adoptedStyleSheets: [],
    createElement(tag) {
      return new HydratableElementHost(tag);
    },
    createElementNS(_ns, tag) {
      return new HydratableElementHost(tag);
    },
  };
}

function makeSimpleTree(label, onClick) {
  const btnProps = onClick
    ? c._$n__$M_(c.newTag("inner-text"), label, c.newTag("on-click"), onClick)
    : c._$n__$M_(c.newTag("inner-text"), label);
  const btn = button(btnProps);
  const rootEl = div(c._$n__$M_(), btn);
  return c._$n__PCT__$M_(
    Component,
    c.newTag("name"), c.newTag("demo-app"),
    c.newTag("tree"), some(renderEl(rootEl)),
    c.newTag("effects"), c.arrayToList([]),
    c.newTag("listeners"), c.arrayToList([]),
  );
}

test("stripHarvestedDynamicStylesFromCode strips nested calls, template literals, and comments safely", () => {
  const harvested = new Set(["style-a__ns", "style-b__ns"]);
  const code = `
    const style_a = respo$dotcss__create_layered_style$bang("style-a__ns", "respo.ui", $mapAssoc(new Map(), "&", $mapAssoc(new Map(), Symbol.for(":content"), "a (b) \\"c\\"", Symbol.for(":background"), \`url(\${foo(")")})\` /* ) */)));
    const style_b = create_style$bang("style-b__ns", $mapAssoc(new Map(), "&", $mapAssoc(new Map(), "color", "red")));
    const style_keep = create_layered_style$bang("unharvested__ns", "respo.app", $mapAssoc(new Map()));
  `;
  const { code: out, strippedNames } = stripHarvestedDynamicStylesFromCode(code, harvested);
  assert.deepEqual([...strippedNames].sort(), ["style-a__ns", "style-b__ns"]);
  assert.ok(out.includes('const style_a = "style-a__ns";'));
  assert.ok(out.includes('const style_b = "style-b__ns";'));
  assert.ok(out.includes('create_layered_style$bang("unharvested__ns"'));
});

test("WeakMap state decode cache returns identical reference in O(1) and isolates distinct types", () => {
  const raw = { __struct: "DemoState", count: 42 };
  const decodedA = Object.freeze({ __struct: "DemoState", count: 42 });
  const decodedB = Object.freeze({ __struct: "OtherState", count: 42 });

  const miss = cached_state_lookup(raw, "DemoState", decodedA);
  assert.equal(miss.tag, "none");

  const stored = cached_state_store_$x_(raw, "DemoState", decodedA);
  assert.strictEqual(stored, decodedA);

  const hitA = cached_state_lookup(raw, "DemoState", decodedA);
  assert.equal(hitA.tag, "some");
  assert.strictEqual(hitA.fields[0], decodedA);

  const missOther = cached_state_lookup(raw, "OtherState", decodedB);
  assert.equal(missOther.tag, "none");
  cached_state_store_$x_(raw, "OtherState", decodedB);
  assert.strictEqual(cached_state_lookup(raw, "OtherState", decodedB).fields[0], decodedB);
});

test("hydrate-app! adopts existing SSR DOM nodes without recreation, wires delegated events, and self-heals on mismatch", () => {
  const prevDocument = globalThis.document;
  const prevWindow = globalThis.window;
  try {
    const doc = createFakeDocument();
    globalThis.document = doc;
    globalThis.window = { document: doc, location: { search: "", hostname: "localhost" } };
    const delegatedCfg = c._$n__PCT__$M_(
      EventConfig,
      c.newTag("stop-propagation?"), false,
      c.newTag("listener-mode"), c._PCT__$o__$o_(ListenerMode, c.newTag("delegated")),
    );
    configure_events_$x_(delegatedCfg);

    // 1. Matching SSR DOM: existing nodes must be preserved by identity (===)
    const mount = doc.createElement("div");
    const ssrDiv = doc.createElement("div");
    const ssrBtn = doc.createElement("button");
    ssrBtn.innerText = "Click Me";
    ssrDiv.appendChild(ssrBtn);
    mount.appendChild(ssrDiv);

    c.reset_$x_(_$s_global_element, NONE);
    hydrate_app_$x_(mount, makeSimpleTree("Click Me", () => {}), () => {});

    assert.strictEqual(mount.firstElementChild, ssrDiv, "SSR root element should be preserved");
    assert.strictEqual(mount.firstElementChild.nodes[0], ssrBtn, "SSR button element should be preserved");

    // 2. Mismatched SSR DOM: should warn and self-heal by mounting clean client DOM
    const mount2 = doc.createElement("div");
    const wrongSpan = doc.createElement("span");
    mount2.appendChild(wrongSpan);

    const warnings = [];
    const origWarn = console.warn;
    try {
      console.warn = (...args) => warnings.push(args.join(" "));
      c.reset_$x_(_$s_global_element, NONE);
      hydrate_app_$x_(mount2, makeSimpleTree("Fresh", () => {}), () => {});
    } finally {
      console.warn = origWarn;
    }

    assert.ok(warnings.some((w) => w.includes("[Respo Hydration] Tag mismatch")), `Expected hydration mismatch warning, got: ${warnings}`);
    assert.equal(mount2.firstElementChild.tagName.toLowerCase(), "div");
    assert.notStrictEqual(mount2.firstElementChild, wrongSpan);
  } finally {
    c.reset_$x_(_$s_global_element, NONE);
    configure_events_$x_(default_config);
    globalThis.document = prevDocument;
    globalThis.window = prevWindow;
  }
});

test("schedule-render! coalesces 20 render requests into 1 VDOM build and flushes synchronously on demand", async () => {
  const prevDocument = globalThis.document;
  const prevRaf = globalThis.requestAnimationFrame;
  const prevCancelRaf = globalThis.cancelAnimationFrame;
  try {
    const doc = createFakeDocument();
    globalThis.document = doc;
    delete globalThis.requestAnimationFrame;
    delete globalThis.cancelAnimationFrame;

    const mount = doc.createElement("div");
    c.reset_$x_(_$s_global_element, NONE);

    let buildCount = 0;
    let latestValue = 0;
    for (let i = 1; i <= 20; i++) {
      latestValue = i;
      schedule_render_$x_(
        mount,
        () => {
          buildCount += 1;
          return makeSimpleTree(`v${latestValue}`, null);
        },
        () => {}
      );
    }
    assert.equal(buildCount, 0, "Should not synchronously build during coalescing");
    await Promise.resolve();
    assert.equal(buildCount, 1, "20 scheduled renders in one tick should coalesce into 1 build");
    assert.equal(mount.firstElementChild.nodes[0].innerText, "v20");

    // Explicit synchronous flush
    latestValue = 99;
    schedule_render_$x_(
      mount,
      () => {
        buildCount += 1;
        return makeSimpleTree(`v${latestValue}`, null);
      },
      () => {}
    );
    assert.equal(flush_scheduled_render_$x_(), true);
    assert.equal(buildCount, 2);
    assert.equal(mount.firstElementChild.nodes[0].innerText, "v99");
    await Promise.resolve();
    assert.equal(buildCount, 2, "Redundant microtask after manual flush must be a no-op");
  } finally {
    c.reset_$x_(_$s_global_element, NONE);
    configure_events_$x_(default_config);
    globalThis.document = prevDocument;
    if (prevRaf) globalThis.requestAnimationFrame = prevRaf;
    if (prevCancelRaf) globalThis.cancelAnimationFrame = prevCancelRaf;
  }
});

test("use-element-size observes ResizeObserver changes and disconnects on unmount", () => {
  const prevRO = globalThis.ResizeObserver;
  const prevDispatch = c.deref(_$s_dispatch_fn);
  const dispatched = [];
  let observedEl = null;
  let disconnected = 0;
  let storedCb = null;
  class MockResizeObserver {
    constructor(cb) {
      storedCb = cb;
    }
    observe(el) {
      observedEl = el;
    }
    disconnect() {
      disconnected += 1;
    }
  }
  globalThis.ResizeObserver = MockResizeObserver;
  c.reset_$x_(_$s_dispatch_fn, (op) => dispatched.push(op));
  try {
    const emptyStates = c._$n__$M_(c.newTag("cursor"), c.arrayToList([]));
    const hook = use_element_size(emptyStates);
    const fakeEl = { offsetWidth: 320, offsetHeight: 180 };
    attach_element_size_ref_$x_(hook, fakeEl);
    assert.strictEqual(observedEl, fakeEl);
    assert.equal(disconnected, 0);
    assert.equal(dispatched.length, 1, "Initial non-zero offsetWidth/offsetHeight should dispatch");

    // Simulate ResizeObserver callback
    storedCb([{ contentRect: { width: 640.4, height: 240.6 } }]);
    assert.equal(dispatched.length, 2, "ResizeObserver change should dispatch rounded dimensions");

    // Unmount (null ref) disconnects observer
    attach_element_size_ref_$x_(hook, null);
    assert.equal(disconnected, 1);
  } finally {
    c.reset_$x_(_$s_dispatch_fn, prevDispatch);
    if (prevRO) globalThis.ResizeObserver = prevRO;
    else delete globalThis.ResizeObserver;
  }
});

test("window.__RESPO_DEBUG__ exposes .profile() and .auditA11y() on mounted tree", () => {
  const prevDocument = globalThis.document;
  try {
    const doc = createFakeDocument();
    globalThis.document = doc;
    const mount = doc.createElement("div");
    c.reset_$x_(_$s_global_element, NONE);
    render_$x_(mount, makeSimpleTree("OK", null), () => {});
    install_devtools_hook_$x_();

    assert.ok(globalThis.__RESPO_DEBUG__);
    const prof = globalThis.__RESPO_DEBUG__.profile();
    assert.ok(Array.isArray(prof.components));
    assert.equal(prof.components.length, 1);
    assert.equal(prof.components[0].name, "demo-app");
    assert.equal(prof.components[0].vdomNodes, 2);

    const a11y = globalThis.__RESPO_DEBUG__.auditA11y();
    assert.ok(Array.isArray(a11y.issues));
    assert.equal(a11y.issues.length, 0);
  } finally {
    c.reset_$x_(_$s_global_element, NONE);
    configure_events_$x_(default_config);
    globalThis.document = prevDocument;
  }
});
