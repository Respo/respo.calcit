import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";

const LAYER_ORDER_CSS = "@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;";

const STATIC_STYLE_CALL_RE =
  /(?:\b[\w$]*__)?create_static_style(?:\$bang|_\$x_)\(\s*("(?:[^"\\]|\\.)*")\s*,\s*("(?:[^"\\]|\\.)*")\s*\)/g;

const DYNAMIC_STYLE_CALL_RE =
  /(?:\b[\w$]*__)?create_(?:layered_)?style(?:\$bang|_\$x_)\(/;

const DYNAMIC_STYLE_CALL_START_RE =
  /(?:\b[\w$]+\.)?(?:\b[\w$]*__)?create_(?:layered_)?style(?:\$bang|_\$x_)\(\s*("(?:[^"\\]|\\.)*")\s*,/g;

/**
 * Pure transform helper: extracts `create_static_style$bang(name, css)` calls
 * from Calcit-generated ESM code, returning the transformed code and extracted
 * `[styleName, cssBlock]` pairs.
 */
export function extractStaticStylesFromCode(code) {
  const entries = [];
  if (!code.includes("create_static_style")) {
    return { code, entries };
  }
  const transformed = code.replace(STATIC_STYLE_CALL_RE, (full, nameLiteral, cssLiteral) => {
    try {
      const styleName = JSON.parse(nameLiteral);
      const cssBlock = JSON.parse(cssLiteral);
      if (typeof styleName === "string" && typeof cssBlock === "string") {
        entries.push([styleName, cssBlock]);
        return JSON.stringify(styleName);
      }
    } catch {
      // Leave unparseable call intact
    }
    return full;
  });
  return { code: transformed, entries };
}

/**
 * Scan forward from an opening `(` at `openParenIdx` using a JS-lexer-aware
 * balanced parenthesis counter (respecting string literals, template literals
 * including `${...}` expressions, line comments, and block comments).
 * Returns the index of the matching `)` or `-1` if unbalanced.
 */
function findMatchingParen(code, openParenIdx) {
  let depth = 0;
  const len = code.length;
  let i = openParenIdx;

  while (i < len) {
    const ch = code[i];

    // Single-quoted or double-quoted string
    if (ch === '"' || ch === "'") {
      const quote = ch;
      i += 1;
      while (i < len) {
        if (code[i] === "\\") {
          i += 2;
          continue;
        }
        if (code[i] === quote) {
          i += 1;
          break;
        }
        i += 1;
      }
      continue;
    }

    // Template literal (may contain nested `${ ... }`)
    if (ch === "`") {
      i += 1;
      while (i < len) {
        if (code[i] === "\\") {
          i += 2;
          continue;
        }
        if (code[i] === "`") {
          i += 1;
          break;
        }
        if (code[i] === "$" && code[i + 1] === "{") {
          i += 2;
          let braceDepth = 1;
          while (i < len && braceDepth > 0) {
            const inner = code[i];
            if (inner === '"' || inner === "'") {
              const q = inner;
              i += 1;
              while (i < len) {
                if (code[i] === "\\") {
                  i += 2;
                  continue;
                }
                if (code[i] === q) {
                  i += 1;
                  break;
                }
                i += 1;
              }
              continue;
            }
            if (inner === "{") braceDepth += 1;
            else if (inner === "}") braceDepth -= 1;
            i += 1;
          }
          continue;
        }
        i += 1;
      }
      continue;
    }

    // Line comment
    if (ch === "/" && code[i + 1] === "/") {
      i += 2;
      while (i < len && code[i] !== "\n") i += 1;
      continue;
    }

    // Block comment
    if (ch === "/" && code[i + 1] === "*") {
      i += 2;
      while (i < len && !(code[i] === "*" && code[i + 1] === "/")) i += 1;
      i += 2;
      continue;
    }

    if (ch === "(") {
      depth += 1;
    } else if (ch === ")") {
      depth -= 1;
      if (depth === 0) return i;
    }
    i += 1;
  }

  return -1;
}

/**
 * Pure helper: replaces harvested `create_layered_style$bang("name", ...)` /
 * `create_style$bang("name", ...)` calls with plain `"name"` string literals
 * so dynamic style rule maps are completely eliminated from JS bundles.
 */
export function stripHarvestedDynamicStylesFromCode(code, harvestedNames) {
  const strippedNames = new Set();
  if (!harvestedNames || harvestedNames.size === 0 || !code.includes("create_")) {
    return { code, strippedNames };
  }

  DYNAMIC_STYLE_CALL_START_RE.lastIndex = 0;
  let out = "";
  let cursor = 0;
  let match;

  while ((match = DYNAMIC_STYLE_CALL_START_RE.exec(code)) !== null) {
    const startIdx = match.index;
    if (startIdx < cursor) continue;

    let styleName;
    try {
      styleName = JSON.parse(match[1]);
    } catch {
      continue;
    }
    if (typeof styleName !== "string" || !harvestedNames.has(styleName)) {
      continue;
    }

    const openParenIdx = code.indexOf("(", startIdx);
    if (openParenIdx === -1) continue;

    const closeParenIdx = findMatchingParen(code, openParenIdx);
    if (closeParenIdx === -1) continue;

    out += code.slice(cursor, startIdx) + JSON.stringify(styleName);
    cursor = closeParenIdx + 1;
    strippedNames.add(styleName);
    DYNAMIC_STYLE_CALL_START_RE.lastIndex = cursor;
  }

  if (strippedNames.size === 0) {
    return { code, strippedNames };
  }

  out += code.slice(cursor);
  return { code: out, strippedNames };
}

/**
 * Harvest dynamic style definitions (`create_layered_style$bang` / `create_style$bang`)
 * by importing the compiled `.mjs` modules in an isolated Node subprocess where
 * `respo.css` runs in SSR cache mode (`document` absent).
 */
export function harvestDynamicStylesInNode(respoCssModulePath, modulePaths) {
  if (!respoCssModulePath || modulePaths.length === 0) {
    return [];
  }
  const script = `
    import path from "node:path";
    import { pathToFileURL } from "node:url";
    const cssPath = process.argv[1];
    const corePath = path.join(path.dirname(cssPath), "calcit.core.mjs");
    const coreMod = await import(pathToFileURL(corePath).href);
    const cssMod = await import(pathToFileURL(cssPath).href);
    const modules = JSON.parse(process.argv[2]);
    for (const filePath of modules) {
      try {
        await import(pathToFileURL(filePath).href);
      } catch {
        // Skip browser-only modules; they remain runtime-injected
      }
    }
    const indicesRef = cssMod._$s_style_indices_in_nodejs || cssMod._$starstyle_indices_in_nodejs;
    const listRef = cssMod._$s_style_list_in_nodejs || cssMod._$starstyle_list_in_nodejs;
    const out = [];
    if (indicesRef && listRef) {
      const indices = coreMod.deref(indicesRef);
      const list = coreMod.deref(listRef);
      const arr = typeof coreMod.listToArray === "function" ? coreMod.listToArray(list) : Array.from(list || []);
      if (indices && typeof indices.entries === "function") {
        const pairs = [];
        for (const [name, idx] of indices.entries()) {
          pairs.push([idx, name, arr[idx]]);
        }
        pairs.sort((a, b) => a[0] - b[0]);
        for (const [, name, css] of pairs) {
          if (typeof name === "string" && typeof css === "string") {
            out.push([name, css]);
          }
        }
      }
    }
    process.stdout.write(JSON.stringify(out));
  `;
  try {
    const raw = execFileSync(
      process.execPath,
      ["--input-type=module", "-e", script, respoCssModulePath, JSON.stringify(modulePaths)],
      { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], timeout: 15000 }
    );
    const parsed = JSON.parse(raw || "[]");
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

/**
 * Vite plugin for extracting Respo `defstyle` CSS into a static hashed `.css` asset
 * during `vite build`. In dev (`vite serve`), it is a no-op so HMR works normally.
 *
 * Options:
 * - `harvestDynamic` (default `true`): evaluate dynamic `create-layered-style!`
 *   modules (e.g. token-driven styles) in Node during build and include them in the
 *   extracted CSS asset.
 * - `stripDynamic` (default `true`): also replace harvested `create_layered_style$bang`
 *   calls in output JS chunks with plain class name strings so rule-map builders are
 *   eliminated from production JS bundles.
 * - `fileNamePrefix` (default `"assets/respo"`): output asset path prefix.
 */
export function respoCssPlugin(options = {}) {
  const harvestDynamic = options.harvestDynamic !== false;
  const stripDynamic = options.stripDynamic !== false;
  const fileNamePrefix = options.fileNamePrefix || "assets/respo";

  let isBuild = false;
  let baseUrl = "/";
  let respoCssModulePath = null;
  let emittedFileName = null;
  let preloadedDynamicMap = null;
  let harvestedOnce = false;
  const staticExtracted = new Map();
  const harvestedDynamic = new Map();
  const strippedDynamicNames = new Set();
  const dynamicModules = new Set();

  function ensureDynamicHarvested() {
    if (harvestedOnce) return;
    harvestedOnce = true;
    if (!harvestDynamic || !respoCssModulePath || dynamicModules.size === 0) return;
    const harvested = harvestDynamicStylesInNode(
      respoCssModulePath,
      Array.from(dynamicModules)
    );
    for (const [name, css] of harvested) {
      if (!staticExtracted.has(name)) {
        harvestedDynamic.set(name, css);
      }
    }
  }

  return {
    name: "vite-plugin-respo-css",
    enforce: "pre",

    configResolved(config) {
      isBuild = config.command === "build";
      baseUrl = config.base || "/";
      if (!baseUrl.endsWith("/")) {
        baseUrl += "/";
      }
    },

    buildStart() {
      staticExtracted.clear();
      harvestedDynamic.clear();
      strippedDynamicNames.clear();
      dynamicModules.clear();
      respoCssModulePath = null;
      emittedFileName = null;
      preloadedDynamicMap = null;
      harvestedOnce = false;
    },

    transform(code, id) {
      if (!isBuild) return null;
      const cleanId = id.split("?")[0];
      if (!cleanId.endsWith(".mjs") && !cleanId.endsWith(".js")) return null;

      if (cleanId.endsWith("/respo.css.mjs") || cleanId.endsWith("\\respo.css.mjs")) {
        respoCssModulePath = cleanId;
        return null;
      }

      if (harvestDynamic && DYNAMIC_STYLE_CALL_RE.test(code)) {
        dynamicModules.add(cleanId);
      }

      const { code: transformed, entries } = extractStaticStylesFromCode(code);
      if (entries.length === 0) return null;

      for (const [styleName, cssBlock] of entries) {
        staticExtracted.set(styleName, cssBlock);
      }

      return {
        code: transformed,
        map: null,
      };
    },

    renderChunk(code) {
      if (!isBuild || !stripDynamic) return null;
      ensureDynamicHarvested();
      if (harvestedDynamic.size === 0) return null;

      const { code: stripped, strippedNames } = stripHarvestedDynamicStylesFromCode(
        code,
        harvestedDynamic
      );
      if (strippedNames.size === 0) return null;

      for (const name of strippedNames) {
        strippedDynamicNames.add(name);
      }
      return {
        code: stripped,
        map: null,
      };
    },

    generateBundle() {
      if (!isBuild) return;
      ensureDynamicHarvested();

      const allStyles = new Map();
      const unstrippedDynamic = {};

      for (const [name, css] of harvestedDynamic.entries()) {
        allStyles.set(name, css);
        if (!strippedDynamicNames.has(name)) {
          unstrippedDynamic[name] = 1;
        }
      }

      for (const [name, css] of staticExtracted.entries()) {
        allStyles.set(name, css);
      }

      if (allStyles.size === 0) return;

      const blocks = [LAYER_ORDER_CSS, ...allStyles.values()];
      const combinedCss = blocks.join("\n\n") + "\n";
      const hash = createHash("sha256").update(combinedCss).digest("hex").slice(0, 8);
      emittedFileName = `${fileNamePrefix}-${hash}.css`;
      preloadedDynamicMap = Object.keys(unstrippedDynamic).length > 0 ? unstrippedDynamic : null;

      this.emitFile({
        type: "asset",
        fileName: emittedFileName,
        source: combinedCss,
      });
    },

    transformIndexHtml(html) {
      if (!isBuild || !emittedFileName) return html;

      const tags = [
        {
          tag: "link",
          attrs: {
            rel: "stylesheet",
            href: `${baseUrl}${emittedFileName}`,
          },
          injectTo: "head",
        },
      ];

      if (preloadedDynamicMap) {
        tags.push({
          tag: "script",
          children: `globalThis.__RESPO_EXTRACTED_STYLES__=${JSON.stringify(preloadedDynamicMap)};`,
          injectTo: "head-prepend",
        });
      }

      return { html, tags };
    },
  };
}

export default respoCssPlugin;
