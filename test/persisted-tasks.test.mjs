import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import { $assoc } from '../js-out/$runtime.mjs';
import { Task, store, task } from '../js-out/respo.app.schema.mjs';
import { normalize_task, normalize_tasks, restore_tasks } from '../js-out/respo.app.task.mjs';

const defOf = v => c.option_$o_unwrap_or(c._$n_struct_$o_definition(v), null);
const fieldOf = (v, k) => c.option_$o_unwrap(c.get(v, c.newTag(k)));

test('saved EDN tasks regain checked nominal identity before Store writes', () => {
  const saved = $assoc($assoc(task, c.newTag('id'), 'saved'), c.newTag('text'), 'restored');
  const parsed = c.parse_cirru_edn(c.format_cirru_edn(c.arrayToList([saved])));
  const original = c.listToArray(parsed)[0];
  assert.notEqual(defOf(original), Task, 'EDN is data, not a nominal type proof');
  const updated = restore_tasks(store, normalize_tasks(parsed));
  const recovered = c.listToArray(fieldOf(updated, 'tasks'))[0];
  assert.equal(defOf(recovered), Task);
  assert.equal(fieldOf(recovered, 'id'), 'saved');
  assert.equal(fieldOf(recovered, 'text'), 'restored');
  assert.equal(fieldOf(recovered, 'done?'), false);
  assert.equal(c.listToArray(fieldOf(store, 'tasks')).length, 0);
  assert.equal(fieldOf(updated, 'cursor'), fieldOf(store, 'cursor'));
  assert.equal(fieldOf(updated, 'states'), fieldOf(store, 'states'));
});

test('a parsed Task layout does not prove its fields or nominal identity', () => {
  const invalid = c.parse_cirru_edn("%{} 'Task (:done? |wrong) (:id |saved) (:text |bad)");
  const normalized = normalize_task(invalid);
  assert.equal(normalized.tag, 'none');
  const restored = restore_tasks(store, normalize_tasks(c.arrayToList([invalid, 42])));
  assert.equal(c.listToArray(fieldOf(restored, 'tasks')).length, 0);
});
