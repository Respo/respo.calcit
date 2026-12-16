import assert from 'node:assert/strict';
import test from 'node:test';
import { spawnSync } from 'node:child_process';
import * as c from '../js-out/calcit.core.mjs';
import {
  CursorDynamicActionTestState,
  CursorFlexTestState,
  CursorNestedGenericTestState,
  CursorNominalMode as CursorOwnedMode,
  CursorNominalPeer as CursorOwnedPeer,
  CursorStrictFieldTestState,
  CursorTestState,
  coerce_cursor_test_state,
  get_state_at,
  js_value_matches_type_key$q,
  register_type_ref_validator_$x_,
  unregister_type_ref_validator_$x_,
  update_state_map_path,
  update_state_tree,
  update_state_tree_kv,
  update_state_tree_merge,
} from '../js-out/respo.cursor.mjs';
import {
  resource_failed,
  resource_idle,
  resource_ready,
  resource_started,
} from '../js-out/respo.resource.mjs';
import {
  CursorAppDensityTestState,
  CursorNominalMode as ForeignOwnedMode,
  CursorNominalPeer as ForeignOwnedPeer,
} from '../js-out/respo.app.schema.mjs';
import { EventConfig, ListenerMode } from '../js-out/respo.schema.mjs';
import { _GT__GT_ as child_states } from '../js-out/respo.core.mjs';

const tags = c.init_tags(['panel', 'data', 'draft', 'locked?']);
const path = (...keys) => c.arrayToList(keys);
// get-state-at returns an Option; tests read present values.
const stateAt = (states, keys) => c.option_$o_unwrap(get_state_at(states, keys));

test('>> preserves String and Number branches alongside Tag cursor metadata', () => {
  const nested = c._$n__$M_(tags.data, 'nested');
  const branch = c._$n__$M_(tags.data, 'draft', 7, nested);
  const root = c._$n__$M_(c.turn_tag('cursor'), path(tags.panel),
    'task-1', branch, 7, c._$n__$M_(tags.data, 'number'));
  const selected = child_states(root, 'task-1');
  const leaf = child_states(selected, 7);
  assert.equal(c.option_$o_unwrap(c._$n_map_$o_get(selected, tags.data)), 'draft');
  assert.ok(c._$n__$e_(c.option_$o_unwrap(c._$n_map_$o_get(selected, c.turn_tag('cursor'))), path(tags.panel, 'task-1')));
  assert.equal(c.option_$o_unwrap(c._$n_map_$o_get(selected, 7)), nested);
  assert.equal(c.get(selected, '7').tag, 'none');
  assert.equal(c.option_$o_unwrap(c._$n_map_$o_get(leaf, tags.data)), 'nested');
  assert.ok(c._$n__$e_(c.option_$o_unwrap(c._$n_map_$o_get(leaf, c.turn_tag('cursor'))), path(tags.panel, 'task-1', 7)));
  assert.equal(c.option_$o_unwrap(c._$n_map_$o_get(child_states(root, 7), tags.data)), 'number');
  assert.ok(c._$n__$e_(c.option_$o_unwrap(c._$n_map_$o_get(root, c.turn_tag('cursor'))), path(tags.panel)));
  assert.equal(c.get(branch, c.turn_tag('cursor')).tag, 'none');
});

test('>> retains nil seeds and rejects malformed map or cursor boundaries', () => {
  const cursor = c.turn_tag('cursor');
  assert.ok(c._$n__$e_(child_states(null, 'task-1'), c._$n__$M_(cursor, path('task-1'))));
  assert.throws(() => child_states(1, 'task-1'), /expected states as a map/);
  assert.throws(() => child_states(c._$n__$M_('task-1', 1), 'task-1'), /expected states as a map/);
  assert.throws(() => child_states(c._$n__$M_(cursor, 1), 'task-1'), /expected states cursor as a list/);
});

test('mixed Tag/String cursor keys keep their types through writes, reads and partial updates', () => {
  const cursor = path(tags.panel, 'task-1');
  const original = update_state_tree(c._$n__$M_(), cursor,
    c._$n__$M_(tags.draft, 'old', tags['locked?'], false));
  const branch = stateAt(original, path(tags.panel));
  assert.equal(c.get(branch, 'task-1').tag, 'some');
  assert.equal(c.get(branch, c.turn_tag('task-1')).tag, 'none');
  const changed = update_state_tree_kv(original, cursor, tags.draft, 'new');
  const merged = update_state_tree_merge(changed, cursor, c._$n__$M_(),
    c._$n__$M_(tags['locked?'], true));
  assert.equal(stateAt(original, path(tags.panel, 'task-1', tags.data, tags.draft)), 'old');
  assert.equal(stateAt(merged, path(tags.panel, 'task-1', tags.data, tags.draft)), 'new');
  assert.equal(stateAt(merged, path(tags.panel, 'task-1', tags.data, tags['locked?'])), true);
});

test('typed state root retains Boolean keys within EDN paths', () => {
  const states = c._$n__$M_(tags.panel, c._$n__$M_(true, 'old'), tags.draft, 'keep');
  const cursor = path(tags.panel, false);
  const updated = update_state_map_path(states, cursor, true);
  assert.ok(c._$n__$e_(updated, update_state_tree(states, cursor, true)));
  assert.equal(stateAt(updated, path(tags.panel, false, tags.data)), true);
  assert.equal(stateAt(updated, path(tags.panel, true)), 'old');
  assert.equal(stateAt(updated, path(tags.draft)), 'keep');
  assert.throws(() => update_state_map_path(states, path(false), true));
});

test('existing Number cursor keys remain Number keys', () => {
  const states = update_state_tree(c._$n__$M_(), path(1), 'ready');
  assert.equal(c.get(states, 1).tag, 'some');
  assert.equal(c.get(states, '1').tag, 'none');
  assert.equal(stateAt(states, path(1, tags.data)), 'ready');
});

test('partial Struct updates preserve their generated nominal definition and original value', () => {
  const fields = c.init_tags(['stop-propagation?', 'listener-mode', 'property']);
  const original = c._$n__PCT__$M_(EventConfig,
    fields['stop-propagation?'], true,
    fields['listener-mode'], c._PCT__$o__$o_(ListenerMode, fields.property));
  const updated = update_state_tree_merge(c._$n__$M_(), path(), original,
    c._$n__$M_(fields['stop-propagation?'], false));
  const state = stateAt(updated, path(tags.data));
  assert.equal(c.option_$o_unwrap(c._$n_struct_$o_definition(state)), c.option_$o_unwrap(c._$n_struct_$o_definition(original)));
  assert.equal(c.option_$o_unwrap_or(c.get(state, fields['stop-propagation?']), null), false);
  assert.equal(c.option_$o_unwrap_or(c.get(original, fields['stop-propagation?']), null), true);
});

test('partial Map update retains a Number key without converting it to a Tag', () => {
  const cursor = path(tags.panel, 7);
  const original = update_state_tree(c._$n__$M_(), cursor, c._$n__$M_(4, 'old'));
  const changed = update_state_tree_kv(original, cursor, 4, 'new');
  const value = stateAt(changed, path(tags.panel, 7, tags.data));
  assert.equal(c.option_$o_unwrap_or(c.get(value, 4), null), 'new');
  assert.equal(c.get(value, '4').tag, 'none');
  assert.equal(stateAt(original, path(tags.panel, 7, tags.data, 4)), 'old');
});

test('partial Struct field update preserves nominal identity after the shape guard', () => {
  const fields = c.init_tags(['stop-propagation?', 'listener-mode', 'property']);
  const original = c._$n__PCT__$M_(EventConfig,
    fields['stop-propagation?'], true,
    fields['listener-mode'], c._PCT__$o__$o_(ListenerMode, fields.property));
  const states = update_state_tree(c._$n__$M_(), path(tags.panel, 'task-1'), original);
  const changed = update_state_tree_kv(states, path(tags.panel, 'task-1'), fields['stop-propagation?'], false);
  const value = stateAt(changed, path(tags.panel, 'task-1', tags.data));
  assert.equal(c.option_$o_unwrap(c._$n_struct_$o_definition(value)), c.option_$o_unwrap(c._$n_struct_$o_definition(original)));
  assert.equal(c.option_$o_unwrap_or(c.get(value, fields['stop-propagation?']), null), false);
  assert.throws(() => update_state_tree_kv(states, path(tags.panel, 'task-1'), 7, false));
  assert.equal(c.option_$o_unwrap_or(c.get(original, fields['stop-propagation?']), null), true);
});


test('cursor Struct regression validates nominal identity after consecutive updates', () => {
  const fields = c.init_tags(['draft', 'locked?', 'message']);
  const original = c._$n__PCT__$M_(CursorTestState, fields.draft, 'a', fields['locked?'], false, fields.message, 'ready');
  assert.equal(coerce_cursor_test_state(original), original);
  const first = update_state_tree_merge(c._$n__$M_(), path(), original, c._$n__$M_(fields.draft, 'b'));
  const second = update_state_tree_merge(first, path(), original, c._$n__$M_(fields.draft, 'c'));
  const state = stateAt(second, path(tags.data));
  assert.equal(coerce_cursor_test_state(state), state);
  assert.equal(c.option_$o_unwrap(c.get(state, fields.draft)), 'c');
  assert.equal(c.option_$o_unwrap(c.get(state, fields.message)), 'ready');
  assert.equal(c.option_$o_unwrap(c.get(original, fields.draft)), 'a');
  const sameFields = c._$n__$M_(fields.draft, 'a', fields['locked?'], false, fields.message, 'ready');
  const otherStruct = c._$n__PCT__$M_(EventConfig, c.turn_tag('stop-propagation?'), false, c.turn_tag('listener-mode'), c._PCT__$o__$o_(ListenerMode, c.turn_tag('property')));
  for (const invalid of [null, undefined, 42, c.arrayToList([]), sameFields, otherStruct]) {
    assert.throws(() => coerce_cursor_test_state(invalid), { message: '[Respo/test]-expected-CursorTestState' });
  }
});

test('state writes preserve nested update behavior for nil, mixed Map keys and List fallback', () => {
  const value = c.parse_cirru_edn('{} (:payload |unchanged)');
  const cases = [
    [null, path(), c._$n__$M_(tags.data, value)],
    [c._$n__$M_(), path(tags.panel, 'task-1', 7), c._$n__$M_(tags.panel, c._$n__$M_('task-1', c._$n__$M_(7, c._$n__$M_(tags.data, value))))],
    [c._$n__$M_(tags.panel, null), path(tags.panel, 'task-1'), c._$n__$M_(tags.panel, c._$n__$M_('task-1', c._$n__$M_(tags.data, value)))],
    [c.arrayToList([c._$n__$M_()]), path(0), c.arrayToList([c._$n__$M_(tags.data, value)])],
    [c._$n__$M_(tags.panel, c.arrayToList([c._$n__$M_()])), path(tags.panel, 0), c._$n__$M_(tags.panel, c.arrayToList([c._$n__$M_(tags.data, value)]))],
  ];
  for (const [states, cursor, expected] of cases) {
    const fullPath = c.concat(cursor, path(tags.data));
    const actual = update_state_tree(states, cursor, value);
    assert.equal(c.format_cirru_edn(actual), c.format_cirru_edn(expected));
    assert.equal(stateAt(actual, fullPath), value, 'written value retains identity');
  }
});

test('Struct cursor updates accept String fields and reject invalid fields and values', () => {
  const fields = c.init_tags(['draft', 'locked?', 'message']);
  const original = c._$n__PCT__$M_(CursorTestState,
    fields.draft, 'old', fields['locked?'], false, fields.message, 'ready');
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), original);
  const changed = update_state_tree_kv(states, path(tags.panel), 'draft', 'new');
  assert.equal(c.option_$o_unwrap(c.get(stateAt(changed, path(tags.panel, tags.data)), fields.draft)), 'new');
  assert.equal(c.option_$o_unwrap(c.get(original, fields.draft)), 'old');
  for (const key of [42, 'missing-field']) {
    assert.throws(() => update_state_tree_kv(states, path(tags.panel), key, 'bad'));
    assert.throws(() => update_state_tree_merge(states, path(tags.panel), original, c._$n__$M_(key, 'bad')));
  }
  assert.throws(() => update_state_tree_kv(states, path(tags.panel), fields['locked?'], 'bad'));
});

test('Struct field writes validate against declared union and nullable types and get-state-at traverses Structs', () => {
  const fields = c.init_tags(['size', 'note', 'title', 'fit', 'missing']);
  const original = c._$n__PCT__$M_(CursorFlexTestState,
    fields.size, 'auto', fields.note, 'memo', fields.title, 'doc');
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), original);
  assert.equal(stateAt(states, path(tags.panel, tags.data, fields.size)), 'auto');
  assert.equal(stateAt(states, path(tags.panel, tags.data, 'note')), 'memo');
  assert.equal(get_state_at(states, path(tags.panel, tags.data, fields.missing)).tag, 'none');
  assert.equal(get_state_at(states, path(tags.panel, tags.data, 0)).tag, 'none');

  const s1 = update_state_tree_kv(states, path(tags.panel), fields.size, 4);
  assert.equal(stateAt(s1, path(tags.panel, tags.data, fields.size)), 4);
  const s2 = update_state_tree_kv(s1, path(tags.panel), fields.note, null);
  assert.equal(get_state_at(s2, path(tags.panel, tags.data, fields.note)).tag, 'none');

  const s3 = update_state_tree_merge(s2, path(tags.panel), original,
    c._$n__$M_(fields.size, fields.fit, fields.note, 'restored'));
  assert.equal(stateAt(s3, path(tags.panel, tags.data, fields.size)), fields.fit);
  assert.equal(stateAt(s3, path(tags.panel, tags.data, fields.note)), 'restored');

  assert.throws(() => update_state_tree_kv(s3, path(tags.panel), fields.title, 42));
  assert.throws(() => update_state_tree_merge(s3, path(tags.panel), original, c._$n__$M_(fields.title, 42)));
  assert.throws(() => update_state_tree_kv(s3, path(tags.panel), fields.title, null));
  assert.throws(() => update_state_tree_kv(s3, path(tags.panel), fields.size, true));
});

test('Struct field writes enforce UInt8 bounds, qualified Struct/Enum owners, and reject unresolved unions', () => {
  const f = c.init_tags(['byte', 'density', 'peer', 'mode', 'label', 'alpha', 'beta']);
  const ownedPeer = c._$n__PCT__$M_(CursorOwnedPeer, f.label, 'cursor-ns');
  const ownedPeerNext = c._$n__PCT__$M_(CursorOwnedPeer, f.label, 'cursor-ns-2');
  const foreignPeer = c._$n__PCT__$M_(ForeignOwnedPeer, f.label, 'app-schema-ns');
  const ownedAlpha = c._PCT__$o__$o_(CursorOwnedMode, f.alpha);
  const ownedBeta = c._PCT__$o__$o_(CursorOwnedMode, f.beta);
  const foreignBeta = c._PCT__$o__$o_(ForeignOwnedMode, f.beta);

  const initial = c._$n__PCT__$M_(
    CursorStrictFieldTestState,
    f.byte, 128,
    f.density, 'compact',
    f.peer, ownedPeer,
    f.mode, ownedAlpha,
  );
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), initial);

  // Code-2 numeric refinement (UInt8): 0 and 255 stay valid; 256, negative, fractional, NaN reject.
  const s0 = update_state_tree_kv(states, path(tags.panel), f.byte, 0);
  assert.equal(stateAt(s0, path(tags.panel, tags.data, f.byte)), 0);
  const s255 = update_state_tree_kv(s0, path(tags.panel), f.byte, 255);
  assert.equal(stateAt(s255, path(tags.panel, tags.data, f.byte)), 255);
  for (const outOfRange of [256, -1, 1.5, Number.NaN, Number.POSITIVE_INFINITY]) {
    assert.throws(() => update_state_tree_kv(s255, path(tags.panel), f.byte, outOfRange), /Struct field type mismatch/);
    assert.throws(() => update_state_tree_merge(s255, path(tags.panel), initial, c._$n__$M_(f.byte, outOfRange)), /Struct field type mismatch/);
  }

  // Code-13 Struct & Code-14 Enum: same shortName from a different namespace must be rejected.
  const sPeer = update_state_tree_kv(s255, path(tags.panel), f.peer, ownedPeerNext);
  assert.equal(stateAt(sPeer, path(tags.panel, tags.data, f.peer)), ownedPeerNext);
  assert.throws(() => update_state_tree_kv(sPeer, path(tags.panel), f.peer, foreignPeer), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(sPeer, path(tags.panel), initial, c._$n__$M_(f.peer, foreignPeer)), /Struct field type mismatch/);

  const sMode = update_state_tree_kv(sPeer, path(tags.panel), f.mode, ownedBeta);
  assert.equal(stateAt(sMode, path(tags.panel, tags.data, f.mode)), ownedBeta);
  assert.throws(() => update_state_tree_kv(sMode, path(tags.panel), f.mode, foreignBeta), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(sMode, path(tags.panel), initial, c._$n__$M_(f.mode, foreignBeta)), /Struct field type mismatch/);

  // Unowned nominal definitions match only unowned type keys, never qualified expected owners.
  const unownedStructKey = c.arrayToList([13, c.arrayToList([null, 'CursorNominalPeer', c.arrayToList(['label'])]), c.arrayToList([])]);
  assert.equal(js_value_matches_type_key$q(ownedPeer, unownedStructKey, ''), false);

  // Union-typed field (:density CursorUnlistedDensity = String | Number) accepts String/Number and rejects Bool.
  const sDensityNum = update_state_tree_kv(sMode, path(tags.panel), f.density, 4);
  assert.equal(stateAt(sDensityNum, path(tags.panel, tags.data, f.density)), 4);
  const sDensityStr = update_state_tree_merge(sDensityNum, path(tags.panel), initial, c._$n__$M_(f.density, 'wide'));
  assert.equal(stateAt(sDensityStr, path(tags.panel, tags.data, f.density)), 'wide');
  assert.throws(() => update_state_tree_kv(sMode, path(tags.panel), f.density, true), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(sMode, path(tags.panel), initial, c._$n__$M_(f.density, true)), /Struct field type mismatch/);

  // Code-0 Dynamic encoding ([0]) accepts values; malformed [0, ...] and unresolvable keys fail closed.
  assert.equal(js_value_matches_type_key$q(42, c.arrayToList([0]), 'app.schema'), true);
  assert.equal(js_value_matches_type_key$q(true, c.arrayToList([0, 'extra']), 'app.schema'), false);
  for (const unresolvableKey of [
    c.arrayToList([4, 'T']),
    c.arrayToList([20, 'app.schema/Density', c.arrayToList([])]),
    c.arrayToList([21, 'slot']),
    c.arrayToList([99]),
  ]) {
    assert.equal(js_value_matches_type_key$q(true, unresolvableKey, 'app.schema'), false);
  }
});

test('Struct field writes allow Dynamic fields and validate parameterized enum payloads', () => {
  const f = c.init_tags(['payload', 'action']);
  const initial = c._$n__PCT__$M_(
    CursorDynamicActionTestState,
    f.payload, 'seed',
    f.action, resource_started(0),
  );
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), initial);

  const sDynNum = update_state_tree_kv(states, path(tags.panel), f.payload, 42);
  assert.equal(stateAt(sDynNum, path(tags.panel, tags.data, f.payload)), 42);
  const sDynBool = update_state_tree_merge(sDynNum, path(tags.panel), initial, c._$n__$M_(f.payload, true));
  assert.equal(stateAt(sDynBool, path(tags.panel, tags.data, f.payload)), true);

  const validReady = resource_ready(1, 'ok');
  const sReady = update_state_tree_kv(sDynBool, path(tags.panel), f.action, validReady);
  assert.equal(stateAt(sReady, path(tags.panel, tags.data, f.action)), validReady);
  const validFailed = resource_failed(2, 'err');
  const sFailed = update_state_tree_merge(sReady, path(tags.panel), initial, c._$n__$M_(f.action, validFailed));
  assert.equal(stateAt(sFailed, path(tags.panel, tags.data, f.action)), validFailed);

  const badReadyPayload = resource_ready(1, 42);
  const badFailedPayload = resource_failed(2, 99);
  for (const invalidAction of [badReadyPayload, badFailedPayload, 'not-an-enum']) {
    assert.throws(() => update_state_tree_kv(sFailed, path(tags.panel), f.action, invalidAction), /Struct field type mismatch/);
    assert.throws(() => update_state_tree_merge(sFailed, path(tags.panel), initial, c._$n__$M_(f.action, invalidAction)), /Struct field type mismatch/);
  }
});

test('Struct field writes validate application-defined unions via registered validators and stay fail-closed when unregistered', () => {
  const densityTag = c.turn_tag('density');
  const initial = c._$n__PCT__$M_(CursorAppDensityTestState, densityTag, 'compact');
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), initial);

  assert.throws(() => update_state_tree_kv(states, path(tags.panel), densityTag, 4), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(states, path(tags.panel), initial, c._$n__$M_(densityTag, 4)), /Struct field type mismatch/);

  register_type_ref_validator_$x_('respo.app.schema/AppDensity', v => typeof v === 'string' || typeof v === 'number');
  try {
    const sNum = update_state_tree_kv(states, path(tags.panel), densityTag, 4);
    assert.equal(stateAt(sNum, path(tags.panel, tags.data, densityTag)), 4);
    const sStr = update_state_tree_merge(sNum, path(tags.panel), initial, c._$n__$M_(densityTag, 'wide'));
    assert.equal(stateAt(sStr, path(tags.panel, tags.data, densityTag)), 'wide');
    assert.throws(() => update_state_tree_kv(sStr, path(tags.panel), densityTag, true), /Struct field type mismatch/);
    assert.throws(() => update_state_tree_merge(sStr, path(tags.panel), initial, c._$n__$M_(densityTag, true)), /Struct field type mismatch/);
  } finally {
    unregister_type_ref_validator_$x_('respo.app.schema/AppDensity');
  }

  assert.throws(() => update_state_tree_kv(states, path(tags.panel), densityTag, 4), /Struct field type mismatch/);
});

test('Struct field writes validate nested generic structs, JsObject payloads, and depth > 4 parameterized enums', () => {
  const f = c.init_tags(['resource-action', 'host-action', 'deep-actions']);
  const optTags = c.init_tags(['none', 'some']);
  const optSome = v => c._PCT__$o__$o_(c.Option, optTags.some, v);
  const initial = c._$n__PCT__$M_(
    CursorNestedGenericTestState,
    f['resource-action'], resource_started(0),
    f['host-action'], resource_started(0),
    f['deep-actions'], c.arrayToList([]),
  );
  const states = update_state_tree(c._$n__$M_(), path(tags.panel), initial);

  // Generic Struct inside Enum payload: ResourceState<String, String> validates fields recursively.
  const validResourceAction = resource_ready(1, resource_idle(optSome('ok')));
  const sRes = update_state_tree_kv(states, path(tags.panel), f['resource-action'], validResourceAction);
  assert.equal(stateAt(sRes, path(tags.panel, tags.data, f['resource-action'])), validResourceAction);
  const validResourceMerge = resource_ready(2, resource_idle(optSome('merged')));
  const sResMerge = update_state_tree_merge(sRes, path(tags.panel), initial, c._$n__$M_(f['resource-action'], validResourceMerge));
  assert.equal(stateAt(sResMerge, path(tags.panel, tags.data, f['resource-action'])), validResourceMerge);

  const badResourceAction = resource_ready(1, resource_idle(optSome(42)));
  assert.throws(() => update_state_tree_kv(sResMerge, path(tags.panel), f['resource-action'], badResourceAction), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(sResMerge, path(tags.panel), initial, c._$n__$M_(f['resource-action'], badResourceAction)), /Struct field type mismatch/);

  // JsObject payload in parameterized Enum ([1, "JsObject"]) accepts JS host objects and rejects Numbers/unrecognized primitives.
  const hostObj = { ok: true };
  const validHostAction = resource_ready(1, hostObj);
  const sHost = update_state_tree_kv(sResMerge, path(tags.panel), f['host-action'], validHostAction);
  assert.equal(stateAt(sHost, path(tags.panel, tags.data, f['host-action'])), validHostAction);
  const hostObjMerged = { ok: false };
  const mergedHostAction = resource_ready(2, hostObjMerged);
  const sHostMerge = update_state_tree_merge(sHost, path(tags.panel), initial, c._$n__$M_(f['host-action'], mergedHostAction));
  assert.equal(stateAt(sHostMerge, path(tags.panel, tags.data, f['host-action'])), mergedHostAction);

  for (const invalidHostAction of [resource_ready(1, 42), resource_ready(1, 'text')]) {
    assert.throws(() => update_state_tree_kv(sHostMerge, path(tags.panel), f['host-action'], invalidHostAction), /Struct field type mismatch/);
    assert.throws(() => update_state_tree_merge(sHostMerge, path(tags.panel), initial, c._$n__$M_(f['host-action'], invalidHostAction)), /Struct field type mismatch/);
  }
  assert.equal(js_value_matches_type_key$q(hostObj, c.arrayToList([1, 'UnknownPrimitive']), 'app.schema'), false);

  // Depth > 4 nested Enum (cmpKey omitted variants in field key) still resolves definition variants and keeps field type arguments.
  const deepValid = c.arrayToList([c.arrayToList([c.arrayToList([resource_ready(1, 'ok')])])]);
  const sDeep = update_state_tree_kv(sHostMerge, path(tags.panel), f['deep-actions'], deepValid);
  assert.equal(stateAt(sDeep, path(tags.panel, tags.data, f['deep-actions'])), deepValid);
  const deepValidMerge = c.arrayToList([c.arrayToList([c.arrayToList([resource_ready(2, 'ok-2')])])]);
  const sDeepMerge = update_state_tree_merge(sDeep, path(tags.panel), initial, c._$n__$M_(f['deep-actions'], deepValidMerge));
  assert.equal(stateAt(sDeepMerge, path(tags.panel, tags.data, f['deep-actions'])), deepValidMerge);

  const deepInvalid = c.arrayToList([c.arrayToList([c.arrayToList([resource_ready(1, 42)])])]);
  assert.throws(() => update_state_tree_kv(sDeepMerge, path(tags.panel), f['deep-actions'], deepInvalid), /Struct field type mismatch/);
  assert.throws(() => update_state_tree_merge(sDeepMerge, path(tags.panel), initial, c._$n__$M_(f['deep-actions'], deepInvalid)), /Struct field type mismatch/);
});

test('native framework regressions emit no dynamic method or untyped host access warnings', () => {
  const result = spawnSync(process.env.CALCIT_BIN ?? 'calcit',
    ['calcit.cirru', 'test', '--require-match', '--summary-only', '--format', 'json'],
    { encoding: 'utf8', timeout: 900000 });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stdout + result.stderr);
  const summary = JSON.parse(result.stdout);
  assert.ok(summary.selected > 0);
  assert.equal(summary.failed, 0);
  assert.doesNotMatch(result.stderr, /\[warn-dyn-method\]|W_JS_FFI_UNTYPED_ACCESS/);
});
