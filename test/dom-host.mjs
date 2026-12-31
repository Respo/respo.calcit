export class MockStyleDeclaration {
  constructor() {
    this.cssText = '';
    this._props = new Map();
    this._priorities = new Map();
  }
  _toCamel(name) {
    if (name.startsWith('--')) return name;
    return name.replace(/-([a-z])/g, (_, ch) => ch.toUpperCase());
  }
  setProperty(name, value, priority = '') {
    const str = value == null ? '' : String(value);
    if (str === '') {
      return this.removeProperty(name);
    }
    this._props.set(name, str);
    if (priority) this._priorities.set(name, String(priority));
    else this._priorities.delete(name);
    this[name] = str;
    const camel = this._toCamel(name);
    if (camel !== name) this[camel] = str;
  }
  removeProperty(name) {
    const prev = this._props.get(name) ?? '';
    this._props.delete(name);
    this._priorities.delete(name);
    delete this[name];
    const camel = this._toCamel(name);
    if (camel !== name) delete this[camel];
    return prev;
  }
  getPropertyValue(name) {
    return this._props.get(name) ?? '';
  }
  getPropertyPriority(name) {
    return this._priorities.get(name) ?? '';
  }
}

export class ElementHost {
  static reads = 0;
  constructor(name = 'div') {
    this.localName = name;
    this.tagName = name.toUpperCase();
    this.namespaceURI = 'http://www.w3.org/1999/xhtml';
    this.nodeType = 1;
    this.nodes = [];
    this.dataset = {};
    this.style = new MockStyleDeclaration();
    this.scrollTop = 0;
    this.scrollLeft = 0;
    this._listeners = new Map();
    this.listenerOptions = new Map();
    this.children = { item: index => { ElementHost.reads++; return this.nodes[index] ?? null; } };
    Object.defineProperty(this.children, 'length', { get: () => this.nodes.length });
  }
  get firstElementChild() { return this.nodes[0] ?? null; }
  appendChild(node) {
    node.remove();
    this.nodes.push(node);
    node.parentElement = this;
    return node;
  }
  insertBefore(node, anchor) {
    if (node === anchor) return node;
    node.remove();
    const index = this.nodes.indexOf(anchor);
    if (index < 0) throw new Error('move anchor must remain in the parent');
    this.nodes.splice(index, 0, node);
    node.parentElement = this;
    return node;
  }
  remove() {
    if (this.parentElement) {
      this.parentElement.nodes.splice(this.parentElement.nodes.indexOf(this), 1);
      this.parentElement = null;
    }
  }
  set innerText(value) { this.text = value; this.clearChildren(); }
  get innerText() { return this.text ?? ''; }
  set innerHTML(value) { this.html = value; this.clearChildren(); }
  get innerHTML() { return this.html ?? ''; }
  clearChildren() { for (const node of [...this.nodes]) node.remove(); }
  getAttribute(name) {
    if (name === 'style') return typeof this.styleAttr === 'string' ? this.styleAttr : null;
    return Object.hasOwn(this, name) ? this[name] : null;
  }
  removeAttribute(name) {
    if (name === 'style') {
      delete this.styleAttr;
      return;
    }
    delete this[name];
  }
  setAttribute(name, value) {
    if (name === 'style') {
      this.styleAttr = String(value);
      return;
    }
    this[name] = String(value);
  }
  addEventListener(type, fn, options) {
    if (!this._listeners.has(type)) this._listeners.set(type, []);
    const list = this._listeners.get(type);
    if (!list.includes(fn)) list.push(fn);
    this.listenerOptions.set(type, options);
  }
  removeEventListener(type, fn) {
    const list = this._listeners.get(type);
    if (!list) return;
    const idx = list.indexOf(fn);
    if (idx >= 0) list.splice(idx, 1);
  }
  dispatchEvent(event) {
    if (event && event.target === undefined) {
      try { Object.defineProperty(event, 'target', { value: this, configurable: true }); } catch {}
    }
    if (event && !('defaultPrevented' in event)) event.defaultPrevented = false;
    if (event && typeof event.preventDefault !== 'function') event.preventDefault = () => {};
    if (event && typeof event.stopPropagation !== 'function') event.stopPropagation = () => {};
    if (event && typeof event.type !== 'string') event.type = 'custom';
    const list = [...(this._listeners.get(event.type) ?? [])];
    for (const fn of list) fn(event);
    return !event.defaultPrevented;
  }
  querySelector(selector) {
    for (const child of this.nodes) {
      if (selector.startsWith('#') && child.id === selector.slice(1)) return child;
      if (selector.startsWith('.') && String(child.className || '').split(/\s+/).includes(selector.slice(1))) return child;
      if (child.localName === selector) return child;
      const found = child.querySelector(selector);
      if (found) return found;
    }
    return null;
  }
  matches(selector) { return selector === 'svg' && this.localName === 'svg'; }
  getContext() { return null; }
}
