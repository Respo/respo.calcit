import assert from "node:assert/strict";
import test from "node:test";
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { build as viteBuild } from "vite";
import * as c from "../js-out/calcit.core.mjs";
import {
  collect_styles_css,
  create_layered_style_$x_,
  create_static_style_$x_,
  infer_style_layer,
  layer_order_css,
  reset_nodejs_styles_$x_,
  validate_css_property,
  warn_style_literals,
  wrap_css_layer,
} from "../js-out/respo.css.mjs";
import { extractStaticStylesFromCode, respoCssPlugin } from "../vite-plugin-respo-css.mjs";

test("layer cascade helpers produce deterministic @layer order and wrapping", () => {
  assert.equal(layer_order_css, "@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;");
  assert.equal(infer_style_layer("respo-ui.tokens"), "respo.tokens");
  assert.equal(infer_style_layer("respo-ui.css"), "respo.ui");
  assert.equal(infer_style_layer("respo-alerts.style"), "respo.widgets");
  assert.equal(infer_style_layer("reel.style"), "respo.widgets");
  assert.equal(infer_style_layer("reel.app.comp.container"), "respo.app");
  assert.equal(infer_style_layer("app.comp.header"), "respo.app");
  assert.equal(
    wrap_css_layer("respo.ui", ".btn {\ncolor:red;\n}"),
    "@layer respo.ui {\n.btn {\ncolor:red;\n}\n}"
  );

  reset_nodejs_styles_$x_();
  create_static_style_$x_("demo__app", "@layer respo.app {\n.demo__app {\ncolor:red;\n}\n}");
  const collected = collect_styles_css();
  assert.ok(collected.startsWith(layer_order_css + "\n\n"));
  assert.ok(collected.includes("@layer respo.app"));
  reset_nodejs_styles_$x_();
  assert.equal(collect_styles_css(), "");
});

test("compile-time CSS property validation flags typos with suggestions and ignores valid/custom keys", () => {
  const tags = c.init_tags(["backgrond-color", "container-type", "color-scheme", "$layer"]);
  const source = c.arrayToList([
    c.to_symbol("{}"),
    c.arrayToList([tags["$layer"], "respo.app"]),
    c.arrayToList([
      "&",
      c.arrayToList([
        c.to_symbol("{}"),
        c.arrayToList([tags["backgrond-color"], "red"]),
        c.arrayToList([tags["container-type"], "inline-size"]),
        c.arrayToList([tags["color-scheme"], "light dark"]),
        c.arrayToList(["--custom-token", "12px"]),
      ]),
    ]),
  ]);
  const messages = [];
  const originalWarn = console.warn;
  try {
    console.warn = (...args) => messages.push(args.join(" "));
    warn_style_literals(source);
    assert.equal(messages.length, 1);
    assert.match(messages[0], /Unknown CSS property "backgrond-color"/);
    assert.match(messages[0], /background-color/);
  } finally {
    console.warn = originalWarn;
  }
});

test("adoptedStyleSheets batches 50 registrations into 1 replaceSync call and skips preloaded styles", () => {
  const moduleUrl = new URL("../js-out/respo.css.mjs", import.meta.url).href;
  const output = execFileSync(
    process.execPath,
    [
      "--input-type=module",
      "-e",
      `
      let replaceCount = 0;
      let lastCss = "";
      class MockCSSStyleSheet {
        replaceSync(css) {
          replaceCount += 1;
          lastCss = css;
        }
      }
      globalThis.CSSStyleSheet = MockCSSStyleSheet;
      globalThis.document = {
        adoptedStyleSheets: [],
        createElement: () => ({ id: "", innerHTML: "" }),
        head: { appendChild() {} },
      };
      globalThis.location = { search: "" };
      globalThis.__RESPO_EXTRACTED_STYLES__ = { "preloaded__app": 1 };

      const css = await import(${JSON.stringify(moduleUrl)});
      // Preloaded style should be completely skipped
      css.create_static_style_$x_("preloaded__app", "@layer respo.app { .preloaded__app { color: blue; } }");
      await Promise.resolve();
      const countAfterPreloaded = replaceCount;

      // Register 50 styles in the same synchronous tick
      for (let i = 0; i < 50; i++) {
        css.create_static_style_$x_(
          "batch-" + i + "__app",
          "@layer respo.app { .batch-" + i + "__app { width: " + i + "px; } }"
        );
      }
      const countBeforeMicrotask = replaceCount;
      await Promise.resolve();
      const countAfterMicrotask = replaceCount;

      // Explicit synchronous flush before microtask also coalesces
      for (let i = 50; i < 60; i++) {
        css.create_static_style_$x_(
          "batch-" + i + "__app",
          "@layer respo.app { .batch-" + i + "__app { width: " + i + "px; } }"
        );
      }
      css.flush_adopted_stylesheet_$x_();
      const countAfterSyncFlush = replaceCount;
      await Promise.resolve();
      const countAfterRedundantMicrotask = replaceCount;

      process.stdout.write(JSON.stringify({
        countAfterPreloaded,
        countBeforeMicrotask,
        countAfterMicrotask,
        countAfterSyncFlush,
        countAfterRedundantMicrotask,
        hasLayerOrder: lastCss.startsWith("@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;"),
        hasFirstBatch: lastCss.includes(".batch-0__app"),
        hasLastBatch: lastCss.includes(".batch-59__app"),
        skippedPreloaded: !lastCss.includes(".preloaded__app"),
      }));
      `,
    ],
    { encoding: "utf8" }
  );

  const stats = JSON.parse(output);
  assert.equal(stats.countAfterPreloaded, 0);
  assert.equal(stats.countBeforeMicrotask, 0);
  assert.equal(stats.countAfterMicrotask, 1);
  assert.equal(stats.countAfterSyncFlush, 2);
  assert.equal(stats.countAfterRedundantMicrotask, 2);
  assert.equal(stats.hasLayerOrder, true);
  assert.equal(stats.hasFirstBatch, true);
  assert.equal(stats.hasLastBatch, true);
  assert.equal(stats.skippedPreloaded, true);
});

test("extractStaticStylesFromCode strips static CSS strings to plain class names", () => {
  const sample = `
    export const style_done = respo$dotcss__create_static_style$bang("style-done__app", "@layer respo.app {\\n.style-done__app {\\ncursor:pointer;\\n}\\n}");
    export const other = 42;
  `;
  const { code, entries } = extractStaticStylesFromCode(sample);
  assert.equal(entries.length, 1);
  assert.equal(entries[0][0], "style-done__app");
  assert.match(entries[0][1], /cursor:pointer;/);
  assert.ok(code.includes('export const style_done = "style-done__app";'));
  assert.ok(!code.includes("create_static_style$bang"));
});

test("vite-plugin-respo-css extracts static + dynamic CSS and injects stylesheet link into index.html", async () => {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "respo-vite-css-test-"));
  const repoRoot = path.resolve(import.meta.dirname, "..");
  const taskMod = path.join(repoRoot, "js-out/respo.app.comp.task.mjs");
  const widgetMod = path.join(repoRoot, "js-out/respo.app.style.widget.mjs");

  try {
    fs.writeFileSync(
      path.join(tmpDir, "index.html"),
      `<!DOCTYPE html><html><head><title>Respo CSS Test</title></head><body><script type="module" src="/entry.mjs"></script></body></html>`
    );
    fs.writeFileSync(
      path.join(tmpDir, "entry.mjs"),
      `import { style_done, style_task } from ${JSON.stringify(taskMod)};
import { style_input } from ${JSON.stringify(widgetMod)};
console.log(style_done, style_task, style_input);
`
    );

    await viteBuild({
      root: tmpDir,
      logLevel: "silent",
      plugins: [respoCssPlugin()],
      build: {
        outDir: path.join(tmpDir, "dist"),
        emptyOutDir: true,
        minify: false,
      },
    });

    const distDir = path.join(tmpDir, "dist");
    const assetsDir = path.join(distDir, "assets");
    const assetFiles = fs.readdirSync(assetsDir);
    const cssFile = assetFiles.find((f) => f.startsWith("respo-") && f.endsWith(".css"));
    const jsFile = assetFiles.find((f) => f.endsWith(".js"));
    assert.ok(cssFile, `Expected respo-*.css asset in ${assetFiles.join(", ")}`);
    assert.ok(jsFile, `Expected .js chunk in ${assetFiles.join(", ")}`);

    const cssContent = fs.readFileSync(path.join(assetsDir, cssFile), "utf8");
    assert.ok(cssContent.startsWith("@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;\n\n"));
    assert.ok(cssContent.includes(".style-done__respo_app_comp_task"));
    assert.ok(cssContent.includes(".style-task__respo_app_comp_task"));
    assert.ok(cssContent.includes(".style-input__respo_app_style_widget"));

    const jsContent = fs.readFileSync(path.join(assetsDir, jsFile), "utf8");
    assert.ok(!jsContent.includes("vertical-align:middle;outline:none;"), "Static CSS body should be stripped from JS bundle");
    assert.ok(!jsContent.includes("create_layered_style$bang"), "Harvested dynamic style call should be stripped from JS bundle by default");
    assert.ok(jsContent.includes("style-done__respo_app_comp_task"));
    assert.ok(jsContent.includes("style-input__respo_app_style_widget"));

    const htmlContent = fs.readFileSync(path.join(distDir, "index.html"), "utf8");
    assert.ok(
      htmlContent.includes(`<link rel="stylesheet" href="/assets/${cssFile}">`),
      `Expected stylesheet link in index.html, got:\n${htmlContent}`
    );
    assert.ok(
      !htmlContent.includes("__RESPO_EXTRACTED_STYLES__"),
      `When all dynamic styles are stripped, index.html should not need __RESPO_EXTRACTED_STYLES__`
    );

    // Also verify stripDynamic: false keeps __RESPO_EXTRACTED_STYLES__ fallback
    await viteBuild({
      root: tmpDir,
      logLevel: "silent",
      plugins: [respoCssPlugin({ stripDynamic: false })],
      build: {
        outDir: path.join(tmpDir, "dist-keep"),
        emptyOutDir: true,
        minify: false,
      },
    });
    const keepHtml = fs.readFileSync(path.join(tmpDir, "dist-keep/index.html"), "utf8");
    assert.ok(keepHtml.includes("__RESPO_EXTRACTED_STYLES__"), "stripDynamic: false should inject __RESPO_EXTRACTED_STYLES__");
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});
