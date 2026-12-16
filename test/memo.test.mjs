import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
const optionTags = c.init_tags(['none', 'some']);
const optionNone = () => c._PCT__$o__$o_(c.Option, optionTags.none);
const optionSome = value => c._PCT__$o__$o_(c.Option, optionTags.some, value);
import * as m from '../js-out/respo.memo.mjs';
import { Component } from '../js-out/respo.schema.mjs';
import { render_with_$x_ } from '../js-out/respo.core.mjs';

const memoValueBy = (key, f, ...args) =>
  m.memo_value_with_args(key, f, c.arrayToList(args), () => f(...args));
const memoCompBy = (key, f, ...args) =>
  m.memo_comp_with_args(key, f, c.arrayToList(args), () => f(...args));
const callComponent = (f, args = []) =>
  m.call_component(f, () => f(...args));

test('a failed render aborts its memo frame without committing partial entries', () => {
  assert.equal(m.reset_component_caches_$x_(), undefined);
  let calls = 0;
  const derive = value => { calls++; return value; };
  assert.equal(m.begin_memo_frame_$x_(), undefined);
  memoValueBy('committed', derive, 1);
  assert.equal(m.finish_memo_frame_$x_(), undefined);

  assert.throws(() => render_with_$x_(null, () => {
    memoValueBy('partial', derive, 2);
    throw new Error('tree construction failed');
  }, () => {}), /tree construction failed/);
  assert.equal(m.component_cache_size(), 1);
  assert.equal(m.abort_memo_frame_$x_(), undefined);
  // Both old and partially computed keys must bypass caches outside a frame.
  memoValueBy('committed', derive, 1);
  memoValueBy('partial', derive, 2);
  for (let key = 0; key < 40; key++) memoValueBy(key, derive, key);
  assert.equal(calls, 44);
  assert.equal(m.component_cache_size(), 1);

  // A fresh frame can still reuse the last successfully committed entry.
  m.begin_memo_frame_$x_();
  memoValueBy('committed', derive, 1);
  assert.equal(calls, 44);
  memoValueBy('partial', derive, 2);
  assert.equal(calls, 45);
  m.finish_memo_frame_$x_();
  assert.equal(m.component_cache_size(), 2);
  m.reset_component_caches_$x_();
});

test('compiled memo retains nested hits, prunes removed children, and compares args deeply', () => {
  m.reset_component_caches_$x_();
  let calls = 0;
  const child = values => { calls++; return values; };
  const middle = () => memoValueBy('child', child, c.arrayToList([1, 2]));
  const outer = visible => visible ? memoValueBy('middle', middle) : null;
  for (let frame = 0; frame < 6; frame++) {
    m.begin_memo_frame_$x_();
    memoValueBy('outer', outer, true);
    m.finish_memo_frame_$x_();
    assert.equal(m.component_cache_size(), 3);
  }
  m.begin_memo_frame_$x_();
  memoValueBy('child', child, c.arrayToList([1, 2]));
  m.finish_memo_frame_$x_();
  assert.equal(calls, 1);
  assert.equal(m.component_cache_size(), 1);
  m.begin_memo_frame_$x_();
  memoValueBy('outer', outer, false);
  m.finish_memo_frame_$x_();
  assert.equal(m.component_cache_size(), 1);
  m.reset_component_caches_$x_();
});

test('compiled memo calls outside frames compute without reading or writing caches', () => {
  m.reset_component_caches_$x_();
  let calls = 0;
  const derive = value => { calls++; return value; };
  for (let key = 0; key < 40; key++) memoValueBy(key, derive, key);
  assert.equal(m.component_cache_size(), 0);
  m.begin_memo_frame_$x_();
  memoValueBy('existing', derive, 1);
  m.finish_memo_frame_$x_();
  memoValueBy('existing', derive, 1);
  assert.equal(calls, 42);
  assert.equal(m.component_cache_size(), 1);
  m.reset_component_caches_$x_();
});


test('component call boundaries retain identity, callback arguments, errors and cache behavior', () => {
  const tags = c.init_tags(['name', 'effects', 'listeners', 'tree', 'probe']);
  const expected = c._$n__PCT__$M_(Component, tags.name, tags.probe, tags.effects, c.arrayToList([]), tags.listeners, c.arrayToList([]), tags.tree, optionNone());
  let calls = 0;
  const build = (...args) => { calls++; assert.deepEqual(args, [42, 'probe']); return expected; };
  assert.equal(callComponent(build, [42, 'probe']), expected);
  assert.equal(calls, 1);
  m.reset_component_caches_$x_();
  m.begin_memo_frame_$x_();
  assert.equal(memoCompBy('same', build, 42, 'probe'), expected);
  assert.equal(memoCompBy('same', build, 42, 'probe'), expected);
  assert.equal(calls, 2);
  m.finish_memo_frame_$x_();
  assert.equal(m.component_cache_size(), 1);
  m.reset_component_caches_$x_();
  const message = '[Respo/memo-comp-by] component function must return respo.schema/Component';
  for (const invalid of [null, undefined, 42, c.arrayToList([]), c._$n__$M_(), () => {}]) {
    assert.throws(() => callComponent(() => invalid), { message });
    assert.throws(() => memoCompBy('invalid', () => invalid), { message });
  }
  const failure = new Error('builder failed');
  assert.throws(() => callComponent(() => { throw failure; }), /builder failed/);
  assert.throws(() => memoCompBy('throw', () => { throw failure; }), /builder failed/);
  assert.throws(() => callComponent(null), { message: '[Respo/memo] expected a memo callback function' });
});

test('DOM mount failure retains the last committed memo frame', () => {
  m.reset_component_caches_$x_();
  let calls = 0;
  const derive = value => { calls++; return value; };
  m.begin_memo_frame_$x_();
  memoValueBy('kept', derive, 1);
  m.finish_memo_frame_$x_();
  const tags = c.init_tags(['name', 'effects', 'listeners', 'tree', 'empty']);
  const empty = c._$n__PCT__$M_(Component, tags.name, tags.empty,
    tags.effects, c._$L_(), tags.listeners, c._$L_(), tags.tree, optionNone());
  assert.throws(() => render_with_$x_(null, () => {
    memoValueBy('new', derive, 2);
    return empty;
  }, () => {}), /expected-mount-target/);
  m.begin_memo_frame_$x_();
  assert.equal(memoValueBy('kept', derive, 1), 1);
  m.finish_memo_frame_$x_();
  assert.equal(calls, 2);
  m.reset_component_caches_$x_();
});

test('data identities resolve hash collisions and survive key reorder without retaining inactive keys', () => {
  m.reset_component_caches_$x_();
  const first = c._$L_('key-lrpz5e'), second = c._$L_('key-1un07y6');
  assert.equal(c.hashFunction(first), c.hashFunction(second));
  assert.equal(c._$e_(first, second), false);
  m.begin_memo_frame_$x_();
  const firstId = m.data_key(first), secondId = m.data_key(second);
  assert.notEqual(firstId, secondId);
  const falseId = m.data_key(false);
  assert.notEqual(falseId, m.data_key('false'));
  assert.notEqual(m.data_key(0), m.data_key(''));
  assert.notEqual(falseId, m.data_key(falseId));
  m.finish_memo_frame_$x_();
  const equalFirst = c._$L_('key-lrpz5e'), equalSecond = c._$L_('key-1un07y6');
  m.begin_memo_frame_$x_();
  assert.equal(m.data_key(equalSecond), secondId);
  assert.equal(m.data_key(equalFirst), firstId);
  m.finish_memo_frame_$x_();
  assert.equal(m.component_cache_size(), 2);
  m.begin_memo_frame_$x_();
  m.finish_memo_frame_$x_();
  assert.equal(m.component_cache_size(), 0);
  assert.throws(() => m.data_key(false), /requires-managed-memo-frame/);
  m.reset_component_caches_$x_();
});

test('bucketed memo index isolates callbacks, reuses large object-keyed lists without linear scan, and prunes inactive rows', () => {
  m.reset_component_caches_$x_();
  let callsA = 0;
  let callsB = 0;
  const renderA = (id, label) => { callsA++; return `A:${id}:${label}`; };
  const renderB = (id, label) => { callsB++; return `B:${id}:${label}`; };
  const rowCount = 600;
  const rowKeys = Array.from({ length: rowCount }, (_, i) => c.arrayToList(['row', i]));

  m.begin_memo_frame_$x_();
  for (let i = 0; i < rowCount; i++) {
    assert.equal(memoValueBy(rowKeys[i], renderA, i, 'v1'), `A:${i}:v1`);
    assert.equal(memoValueBy(rowKeys[i], renderB, i, 'v1'), `B:${i}:v1`);
  }
  m.finish_memo_frame_$x_();
  assert.equal(callsA, rowCount);
  assert.equal(callsB, rowCount);
  assert.equal(m.component_cache_size(), rowCount * 2);

  // Reusing all 600 object-keyed rows with fresh equal List keys hits without recomputation.
  m.begin_memo_frame_$x_();
  for (let i = 0; i < rowCount; i++) {
    const freshKey = c.arrayToList(['row', i]);
    assert.equal(memoValueBy(freshKey, renderA, i, 'v1'), `A:${i}:v1`);
    assert.equal(memoValueBy(freshKey, renderB, i, 'v1'), `B:${i}:v1`);
  }
  m.finish_memo_frame_$x_();
  assert.equal(callsA, rowCount);
  assert.equal(callsB, rowCount);
  assert.equal(m.component_cache_size(), rowCount * 2);

  // Changing one row's argument recomputes only that row, and omitting renderB prunes all B entries.
  m.begin_memo_frame_$x_();
  for (let i = 0; i < rowCount; i++) {
    const freshKey = c.arrayToList(['row', i]);
    const label = i === 42 ? 'v2' : 'v1';
    assert.equal(memoValueBy(freshKey, renderA, i, label), `A:${i}:${label}`);
  }
  m.finish_memo_frame_$x_();
  assert.equal(callsA, rowCount + 1);
  assert.equal(callsB, rowCount);
  assert.equal(m.component_cache_size(), rowCount);

  // Updating some rows and inserting many new rows inside an aborted frame must not mutate the committed index.
  m.begin_memo_frame_$x_();
  for (let i = 0; i < rowCount; i++) {
    const freshKey = c.arrayToList(['row', i]);
    assert.equal(memoValueBy(freshKey, renderA, i, 'aborted-v3'), `A:${i}:aborted-v3`);
    assert.equal(memoValueBy(c.arrayToList(['extra', i]), renderB, i, 'aborted'), `B:${i}:aborted`);
  }
  assert.equal(m.abort_memo_frame_$x_(), undefined);
  assert.equal(callsA, rowCount * 2 + 1);
  assert.equal(callsB, rowCount * 2);
  assert.equal(m.component_cache_size(), rowCount);

  // A subsequent frame still sees every row's committed args/values untouched.
  m.begin_memo_frame_$x_();
  for (let i = 0; i < rowCount; i++) {
    const freshKey = c.arrayToList(['row', i]);
    const label = i === 42 ? 'v2' : 'v1';
    assert.equal(memoValueBy(freshKey, renderA, i, label), `A:${i}:${label}`);
  }
  m.finish_memo_frame_$x_();
  assert.equal(callsA, rowCount * 2 + 1);
  assert.equal(m.component_cache_size(), rowCount);
  m.reset_component_caches_$x_();
});
