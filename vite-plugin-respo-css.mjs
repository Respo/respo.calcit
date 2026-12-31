import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import { pathToFileURL } from "node:url";

const LAYER_ORDER_CSS = "@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;";

const STATIC_STYLE_CALL_RE =
  /(?:\b[\w$]*__)?create_static_style(?:\$bang|_\$x_)\(\s*("(?:[^"\\]|\\.)*")\s*,\s*("(?:[^"\\]|\\.)*")\s*\)/g;

const DYNAMIC_STYLE_CALL_RE =
  /(?:\b[\w$]*__)?create_(?:layered_)?style(?:\$bang|_\$x_)\(/;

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
 * - `harvestDynamic` (default `true`): also evaluate dynamic `create-layered-style!`
 *   modules (e.g. token-driven styles) in Node during build and include them in the
 *   extracted CSS asset, injecting `globalThis.__RESPO_EXTRACTED_STYLES__` so the
 *   browser skips duplicate runtime injection.
 * - `fileNamePrefix` (default `"assets/respo"`): output asset path prefix.
 */
export function respoCssPlugin(options = {}) {
  const harvestDynamic = options.harvestDynamic !== false;
  const fileNamePrefix = options.fileNamePrefix || "assets/respo";

  let isBuild = false;
  let baseUrl = "/";
  let respoCssModulePath = null;
  let emittedFileName = null;
  let preloadedDynamicMap = null;
  const staticExtracted = new Map();
  const dynamicModules = new Set();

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
      dynamicModules.clear();
      respoCssModulePath = null;
      emittedFileName = null;
      preloadedDynamicMap = null;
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

    generateBundle() {
      if (!isBuild) return;

      const allStyles = new Map();
      const dynamicNames = {};

      if (harvestDynamic && respoCssModulePath && dynamicModules.size > 0) {
        const harvested = harvestDynamicStylesInNode(
          respoCssModulePath,
          Array.from(dynamicModules)
        );
        for (const [name, css] of harvested) {
          if (!staticExtracted.has(name)) {
            allStyles.set(name, css);
            dynamicNames[name] = 1;
          }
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
      preloadedDynamicMap = Object.keys(dynamicNames).length > 0 ? dynamicNames : null;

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
