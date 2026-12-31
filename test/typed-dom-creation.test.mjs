import assert from 'node:assert/strict';
import test from 'node:test';
import { ElementHost } from './dom-host.mjs';

const creation = [];
class Host extends ElementHost {
  set title(value) { creation.push(`title:${value}`); this.titleValue = value; }
  get title() { return this.titleValue; }
}
globalThis.Element = Host;
globalThis.document = {
  createElement(name) { creation.push(`create:${name}`); return new Host(name); },
  createElementNS(namespace, name) {
    creation.push(`create-ns:${name}`);
    const element = new Host(name);
    element.namespaceURI = namespace;
    return element;
  },
};

const c = await import('../js-out/calcit.core.mjs');
const optionTags = c.init_tags(['none', 'some']);
const optionNone = () => c._PCT__$o__$o_(c.Option, optionTags.none);
const optionSome = value => c._PCT__$o__$o_(c.Option, optionTags.some, value);
const { Component } = await import('../js-out/respo.schema.mjs');
const { div, span } = await import('./tag-helpers.mjs');
const { as_render_node, make_child_pair } = await import('../js-out/respo.util.detect.mjs');
const { make_element } = await import('../js-out/respo.render.dom.mjs');
const { compare_to_dom_$x_ } = await import('../js-out/respo.util.dom.mjs');
const { add_style, replace_style, rm_style, replace_prop } = await import('../js-out/respo.render.patch.mjs');
const { with_fixture_children, with_fixture_events } = await import('../js-out/respo.test.dom.mjs');
const t = c.init_tags(['name', 'effects', 'listeners', 'tree', 'children', 'root', 'child']);
const event = c.init_tags(['event', 'click', 'input']);
const component = (name, element) => c._$n__PCT__$M_(Component,
  t.name, name, t.effects, c.arrayToList([]), t.listeners, c.arrayToList([]),
  t.tree, optionSome(as_render_node(element)));

test('SSR mismatch diagnostics preserve element and component child names', () => {
  const leaf = span(c.parse_cirru_edn('{}'));
  const root = with_fixture_children(div(c.parse_cirru_edn('{}')), c.arrayToList([
    make_child_pair('element', leaf), make_child_pair('component', component(t.child, leaf)),
  ]));
  const host = new Host('div');
  host.childElementCount = 0;
  const errors = [];
  const logs = [];
  const originalError = console.error;
  const originalLog = console.log;
  try {
    console.error = (...args) => errors.push(args);
    console.log = (...args) => logs.push(args);
    compare_to_dom_$x_(root, host);
  } finally {
    console.error = originalError;
    console.log = originalLog;
  }
  assert.deepEqual(errors, [['SSR checking: children sizes do not match!']]);
  assert.deepEqual(logs, [['virtual:', '([] :span :child)'], ['real:', host.children]]);
});

test('dataset updates preserve object identity, read order and unchanged-value writes', () => {
  const operations = [];
  const values = { name: 'before', keep: 'untouched' };
  const dataset = new Proxy(values, {
    set(object, key, value) {
      operations.push(`set:${key}:${value}`);
      object[key] = value;
      return true;
    },
    deleteProperty(object, key) {
      operations.push(`delete:${key}`);
      return Reflect.deleteProperty(object, key);
    },
  });
  const target = new Host('div');
  Object.defineProperty(target, 'dataset', {
    get() { operations.push('dataset'); return dataset; },
  });
  const prop = c.init_tags(['data-name'])['data-name'];
  assert.equal(replace_prop(target, prop, 'after'), undefined);
  assert.deepEqual(operations, ['dataset', 'set:name:after']);
  assert.deepEqual(values, { name: 'after', keep: 'untouched' });
  operations.length = 0;
  replace_prop(target, prop, 'after');
  assert.deepEqual(operations, ['dataset']);
  operations.length = 0;
  replace_prop(target, prop, null);
  assert.deepEqual(operations, ['dataset', 'delete:name']);
  assert.deepEqual(values, { keep: 'untouched' });
  assert.equal(target.dataset, dataset);
});

test('style updates retain the style object, CSSOM custom properties, time units, priority and clearing', () => {
  const target = new Host('div');
  const style = target.style;
  const props = c.init_tags(['padding', 'opacity', 'background-color', '--brand-gap', 'transition-duration']);
  add_style(target, props.padding, 4);
  replace_style(target, props.padding, 8);
  add_style(target, props.opacity, 0.5);
  replace_style(target, props['background-color'], 'red !important');
  add_style(target, props['--brand-gap'], 16);
  add_style(target, props['transition-duration'], 240);
  assert.equal(target.style, style);
  assert.equal(style.getPropertyValue('padding'), '8px');
  assert.equal(style.getPropertyValue('opacity'), '0.5');
  assert.equal(style.getPropertyValue('background-color'), 'red');
  assert.equal(style.getPropertyPriority('background-color'), 'important');
  assert.equal(style.getPropertyValue('--brand-gap'), '16');
  assert.equal(style.getPropertyValue('transition-duration'), '240ms');
  rm_style(target, props.padding);
  assert.equal(style.getPropertyValue('padding'), '');
});

test('DOM creation keeps child order, component event coordinates, properties and styles', () => {
  creation.length = 0;
  const leaf = with_fixture_events(span(c.parse_cirru_edn('{} (:title |leaf) (:inner-text |ready)')),
    c._$n__$M_(event.click, () => {}, event.input, null));
  const child = component(t.child, leaf);
  const rootElement = with_fixture_children(div(c.parse_cirru_edn('{} (:title |parent) (:data-name |root) (:style ({} (:padding 4)))')),
    c.arrayToList([
      make_child_pair('empty', null), make_child_pair('row', child),
    ]));
  const root = component(t.root, with_fixture_events(rootElement,
    c._$n__$M_(event.click, () => {})));
  const deliveries = [];
  const dom = make_element(root, name => (_event, coord) => {
    const unTag = v => typeof v === 'symbol' ? Symbol.keyFor(v).slice(1) : (v?.value ?? v);
    deliveries.push([unTag(name), c.listToArray(coord).map(unTag)]);
  }, c.arrayToList([]), false);
  assert.equal(dom.localName, 'div');
  assert.equal(dom.title, 'parent');
  assert.equal(dom.dataset.name, 'root');
  assert.equal(dom.style.padding, '4px');
  assert.equal(dom.nodes.length, 1);
  assert.equal(dom.nodes[0].localName, 'span');
  assert.equal(dom.nodes[0].title, 'leaf');
  assert.equal(dom.nodes[0].innerText, 'ready');
  assert.deepEqual(creation, ['create:div', 'create:span', 'title:leaf', 'title:parent']);
  dom.dispatchEvent(new Event('click'));
  dom.nodes[0].dispatchEvent(new Event('click'));
  assert.equal(dom.nodes[0].oninput, undefined);
  assert.deepEqual(deliveries, [['click', ['root']], ['click', ['root', 'row', 'child']]]);
});

test('DOM creation preserves an explicit inherited SVG context through components', () => {
  creation.length = 0;
  const root = component(t.root, span(c.parse_cirru_edn('{}')));
  const dom = make_element(root, () => () => {}, c.arrayToList([]), true);
  assert.equal(dom.namespaceURI, 'http://www.w3.org/2000/svg');
  assert.deepEqual(creation, ['create-ns:span']);
});

test('DOM creation rejects invalid virtual node input', () => {
  assert.throws(() => make_element(null, () => () => {}, c.arrayToList([]), false), /invalid-component-tree/);
});
