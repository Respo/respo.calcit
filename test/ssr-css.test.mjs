import assert from 'node:assert/strict';
import test from 'node:test';
import { execFileSync } from 'node:child_process';
import * as c from '../js-out/calcit.core.mjs';
import { DomProps } from '../js-out/respo.schema.mjs';
import { div } from './tag-helpers.mjs';
import { element_content, make_string } from '../js-out/respo.render.html.mjs';
import { text__GT_html } from '../js-out/respo.util.format.mjs';
import { create_style_$x_, render_css_block, warn_style_literals, _$s_style_list_in_nodejs, _$s_style_indices_in_nodejs, nodejs_$q_, present_element } from '../js-out/respo.css.mjs';
import { optionStruct } from './dom-props.mjs';

test('CSS module detects browser DOM via document presence rather than process global', () => {
  const moduleUrl = new URL('../js-out/respo.css.mjs', import.meta.url).href;
  // Bundler / Electron environment: both process AND document exist -> browser mode (nodejs? === false)
  execFileSync(process.execPath, ['--input-type=module', '-e', `
    globalThis.document = { createElement: () => ({ id: '', innerHTML: '' }), head: { appendChild() {} } };
    globalThis.location = { search: '' };
    const css = await import(${JSON.stringify(moduleUrl)});
    if (css.nodejs_$q_ !== false) throw new Error('Expected browser mode when document is present');
  `]);
  // Web Worker / Edge SSR environment: neither process NOR document exists -> safe SSR mode (nodejs? === true)
  execFileSync(process.execPath, ['--input-type=module', '-e', `
    delete globalThis.process;
    delete globalThis.document;
    globalThis.location = { search: '' };
    const css = await import(${JSON.stringify(moduleUrl)});
    if (css.nodejs_$q_ !== true) throw new Error('Expected SSR cache mode when document is absent');
  `]);
});

test('stylesheet cast requires only id and innerHTML and preserves host identity', () => {
  const element = { id: 'style-fixture', innerHTML: '' };
  assert.equal(present_element(element), element);
  assert.equal('__respo_calcit_event_listeners' in element, false);
  assert.equal('checked' in element, false);
  assert.equal('select' in element, false);
});

test('stylesheet cast still rejects absent hosts and missing required members', () => {
  for (const element of [null, undefined]) {
    assert.throws(() => present_element(element), /expected-a-DOM-element-for-style-cache/);
  }
  assert.throws(() => present_element({ innerHTML: '' }), /missing field "id"/);
  assert.throws(() => present_element({ id: 'style-fixture' }), /missing field "innerHTML"/);
});

test('Style source validation reports extra tokens inside nested List forms', () => {
  const tags = c.init_tags(['color']);
  const source = c.arrayToList([
    c.to_symbol('{}'),
    c.arrayToList(['&:hover', c.arrayToList([
      c.to_symbol('{}'), c.arrayToList([tags.color, 'red', 'extra']),
    ])]),
  ]);
  const messages = [];
  const originalWarn = console.warn;
  try {
    console.warn = (...args) => messages.push(args.join(' '));
    warn_style_literals(source);
    assert.deepEqual(messages, ['defstyle-extra-tokens']);
  } finally {
    console.warn = originalWarn;
  }
});

test('SSR preserves literal ampersands in text and attributes', () => {
  const value = '& &amp; < > "';
  const props = optionStruct(c._$n__PCT__$M_, DomProps, ...DomProps.fields.flatMap(field => [field,
    ['title', 'inner-text'].includes((typeof field === "string" ? field : field.value)) ? value : undefined]));
  assert.equal(make_string(div(props)),
    '<div title="&amp; &amp;amp; &lt; &gt; &quot;">&amp; &amp;amp; &lt; &gt; "</div>');
});

test('SSR content still rejects non-Map attribute inputs from JavaScript', () => {
  for (const attrs of [null, undefined, false, 7, 'text', c.arrayToList([]), {}]) {
    assert.throws(() => element_content(c.newTag('div'), attrs, c.arrayToList(['child'])), /map/i);
  }
});

test('HTML text keeps scalar formatting and rejects arbitrary hosts', () => {
  const tags = c.init_tags(['ready']);
  for (const [value, expected] of [
    [null, ''], [true, 'true'], [false, 'false'], [12.5, '12.5'],
    [tags.ready, 'ready'], [c.to_symbol('ready'), 'ready'], ['<ready>&amp;', '&lt;ready&gt;&amp;amp;'],
  ]) {
    assert.equal(text__GT_html(value), expected);
  }
  for (const value of [undefined, {}, new Date(0), () => 'text']) {
    assert.throws(() => text__GT_html(value), /Attribute value must be a scalar/);
  }
});

test('Node style registration deduplicates names and replaces rules in place', () => {
  assert.equal(nodejs_$q_, true);
  const tags = c.init_tags(['color']);
  const rules = color => c._$n__$M_('&', c._$n__$M_(tags.color, color));
  const originalList = c.deref(_$s_style_list_in_nodejs);
  const originalIndices = c.deref(_$s_style_indices_in_nodejs);
  const original = c.listToArray(originalList);
  try {
    const firstName = 'ssr-style-first';
    const secondName = 'ssr-style-second';
    assert.equal(create_style_$x_(firstName, rules('red')), firstName);
    create_style_$x_(firstName, rules('red'));
    create_style_$x_(secondName, rules('blue'));
    create_style_$x_(firstName, rules('green'));
    create_style_$x_(firstName, rules('green'));
    assert.deepEqual(c.listToArray(c.deref(_$s_style_list_in_nodejs)), [
      ...original, render_css_block(firstName, rules('green')), render_css_block(secondName, rules('blue')),
    ]);
    c.reset_$x_(_$s_style_list_in_nodejs, c.arrayToList([]));
    create_style_$x_(secondName, rules('purple'));
    create_style_$x_(firstName, rules('orange'));
    assert.deepEqual(c.listToArray(c.deref(_$s_style_list_in_nodejs)), [
      render_css_block(secondName, rules('purple')), render_css_block(firstName, rules('orange')),
    ]);
  } finally {
    c.reset_$x_(_$s_style_list_in_nodejs, originalList);
    c.reset_$x_(_$s_style_indices_in_nodejs, originalIndices);
  }
});

test('defstyle rule with nil declaration registers empty declaration without raising', async () => {
  const originalList = c.deref(_$s_style_list_in_nodejs);
  const originalIndices = c.deref(_$s_style_indices_in_nodejs);
  try {
    const widget = await import('../js-out/respo.app.style.widget.mjs');
    assert.equal(widget.style_nil_probe, 'style-nil-probe__respo_app_style_widget');
    const blocks = c.listToArray(c.deref(_$s_style_list_in_nodejs));
    const nilBlock = blocks.find(item => item.includes('.style-nil-probe__respo_app_style_widget'));
    assert.ok(nilBlock, 'expected registered CSS block for style-nil-probe');
    assert.match(nilBlock, /color:;/);
    assert.match(nilBlock, /width:4px;/);
  } finally {
    c.reset_$x_(_$s_style_list_in_nodejs, originalList);
    c.reset_$x_(_$s_style_indices_in_nodejs, originalIndices);
  }
});
