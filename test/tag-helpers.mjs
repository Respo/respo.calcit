import { arrayToList, init_tags } from '../js-out/calcit.core.mjs';
import { create_element_list } from '../js-out/respo.core.mjs';

const tagCache = new Map();
const tag = (name) => {
  let cached = tagCache.get(name);
  if (!cached) {
    cached = init_tags([name])[name];
    tagCache.set(name, cached);
  }
  return cached;
};

const makeTag = (name) => (props, ...children) =>
  create_element_list(tag(name), props, arrayToList(children));

export const div = makeTag('div');
export const span = makeTag('span');
export const a = makeTag('a');
export const button = makeTag('button');
export const input = makeTag('input');
export const textarea = makeTag('textarea');
