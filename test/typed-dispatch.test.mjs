import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, mkdirSync, mkdtempSync, rmSync, symlinkSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

// d! is typed by the entry's :dispatch-op slot (respo.app.schema/Op in the demo).
// A handler checked against EventHandler must reject values that are not Op.
const root = fileURLToPath(new URL('../', import.meta.url));
const bin = process.env.CALCIT_BIN ?? 'calcit';
const handlerSchema = `quote $ Fn respo.schema/RespoEvent (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state)`;

// Each edit is [def, code, schema] written into respo.app.comp.task before checking.
function check(edits) {
  const dir = mkdtempSync(resolve(tmpdir(), 'respo-typed-dispatch-'));
  try {
    mkdirSync(resolve(dir, '.calcit'));
    symlinkSync(resolve(root, '.calcit/modules'), resolve(dir, '.calcit/modules'));
    for (const file of ['calcit.cirru', 'deps.cirru']) copyFileSync(resolve(root, file), resolve(dir, file));
    const run = args => spawnSync(bin, args, { cwd: dir, encoding: 'utf8', timeout: 60_000 });
    for (const [name, code, schema] of edits) {
      const target = `respo.app.comp.task/${name}`;
      for (const args of [
        ['edit', 'def', target, '--code', code],
        ...(schema ? [['edit', 'schema', target, '--code', schema]] : []),
      ]) {
        const result = run(args);
        assert.equal(result.status, 0, result.stdout + result.stderr);
      }
    }
    const result = run(['--check-only', '--ns', 'respo.app.comp.task']);
    return { status: result.status, output: result.stdout + result.stderr };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const checkHandler = body =>
  check([['probe-handler', `quote $ defn probe-handler (_event d!) (${body})`, handlerSchema]]);

// dispatch-fn callbacks passed through an Option field, like a component's :on-change option.
const takerSchema = `quote $ Fn (Option (Fn String (Fn *dispatch-op (-> Unit) (:features :io :state)) (-> Unit) (:features :io :state))) (-> Unit)`;
const checkDispatchFn = body =>
  check([
    ['probe-take', 'quote $ defn probe-take (_f) &unit', takerSchema],
    ['probe-use', `quote $ defn probe-use () (probe-take $ Option :some $ respo.core/dispatch-fn (value d!) (${body}))`],
  ]);

const eventTakerSchema = `quote $ Fn (Option respo.schema/EventHandler) (-> Unit)`;
const checkEventHandlerOption = callback =>
  check([
    ['probe-event-take', 'quote $ defn probe-event-take (_f) &unit', eventTakerSchema],
    ['probe-event-use', `quote $ defn probe-event-use () (probe-event-take $ Option :some $ ${callback})`],
  ]);

for (const [name, body] of [
  ['an Op constructor', 'd! $ respo.app.schema/Op :clear'],
  ['an Op constructor with payload', 'd! $ respo.app.schema/Op :toggle |task-id'],
]) {
  test(`d! accepts ${name}`, () => {
    const result = checkHandler(body);
    assert.equal(result.status, 0, result.output);
  });
}

for (const [name, body, diagnostic] of [
  ['a Number', 'd! 42', /calling `d!` arg 1 expects type `type-slot\(dispatch-op\)`, but got `:number`/],
  ['an unknown variant', 'd! $ respo.app.schema/Op :not-an-op', /enum `Op` does not have variant `:not-an-op`/i],
  ['a wrong variant payload', 'd! $ respo.app.schema/Op :toggle 1', /Op::toggle.*payload 1 expects type.*string.*number/],
  ['a missing variant payload', 'd! $ respo.app.schema/Op :toggle', /Op::toggle.*expects 1 payload.*got 0/],
  ['the removed cursor shorthand', 'd! ([] :field) :value', /Function `'d!` expects 1 args, got 2/],
]) {
  test(`d! rejects ${name}`, () => {
    const result = checkHandler(body);
    assert.notEqual(result.status, 0, 'invalid dispatch must fail checking');
    assert.match(result.output, diagnostic);
  });
}

test('dispatch-fn accepts an Op constructor with payload', () => {
  const result = checkDispatchFn('match (try-decode-map-as value String) ((:ok text) (d! $ respo.app.schema/Op :toggle text)) ((:err _) &unit)');
  assert.equal(result.status, 0, result.output);
});

test('dispatch-fn keeps d! checked against Op', () => {
  const result = checkDispatchFn('d! 42');
  assert.notEqual(result.status, 0, 'invalid dispatch must fail checking');
  assert.match(result.output, /calling `d!` arg 1 expects type `type-slot\(dispatch-op\)`, but got `:number`/);
});

test('dispatch-fn explains a missing d! argument', () => {
  const result = check([['probe-bad', 'quote $ defn probe-bad () (respo.core/dispatch-fn () (println 1))']]);
  assert.notEqual(result.status, 0, 'dispatch-fn without arguments must fail checking');
  assert.match(result.output, /expected args like \(value d!\), ending with d!/);
});

test('dispatch-fn satisfies Option EventHandler for button/DOM click callbacks (#389)', () => {
  const result = checkEventHandlerOption('respo.core/dispatch-fn (_e d!) (d! $ respo.app.schema/Op :clear)');
  assert.equal(result.status, 0, result.output);
});

test('event-fn satisfies Option EventHandler with statically typed RespoEvent (#389)', () => {
  const result = checkEventHandlerOption('respo.core/event-fn (e d!) (let ((v $ respo.core/event-value e)) (d! $ respo.app.schema/Op :toggle v))');
  assert.equal(result.status, 0, result.output);
});

test('event-fn keeps d! checked against Op (#389)', () => {
  const result = checkEventHandlerOption('respo.core/event-fn (_e d!) (d! 42)');
  assert.notEqual(result.status, 0, 'invalid dispatch in event-fn must fail checking');
  assert.match(result.output, /calling `d!` arg 1 expects type `type-slot\(dispatch-op\)`, but got `:number`/);
});

test('event-fn rejects wrong argument count (#389)', () => {
  const result = check([['probe-bad-event', 'quote $ defn probe-bad-event () (respo.core/event-fn (d!) (d! $ respo.app.schema/Op :clear))']]);
  assert.notEqual(result.status, 0, 'event-fn must require exactly (e d!)');
  assert.match(result.output, /expected args like \(e d!\), with event and d!/);
});
