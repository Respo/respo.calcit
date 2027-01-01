要求必须查看 Calcit 命令行工具的用法:

```bash
calcit docs agents --full
```

一般开发者会运行:

- `calcit js` 默认单次编译 JavaScript
- `calcit js -w` 监听变更并持续编译
- `yarn vite` 启动 Vite 开发服务器

浏览器调试（受控 Chrome DevTools）：

- 开始前先运行 `chrome-devtools -v`，以本机实际安装版本输出的命令集为准；不要假设 MCP 工具已在当前 Agent 会话中注册。
- 用 `chrome-devtools start --headless=false` 启动或重启受控浏览器服务，再用 `chrome-devtools status` 确认服务可用。
- 访问开发页使用 `chrome-devtools new_page http://localhost:5173/`；已有页面使用 `chrome-devtools list_pages` 后以 `chrome-devtools select_page <pageId>` 选中，再执行 `chrome-devtools navigate_page --url http://localhost:5173/` 或 `navigate_page --type reload`。
- 每次页面导航或刷新后，先执行 `chrome-devtools list_console_messages --types error`，再对每个消息 ID 执行 `chrome-devtools get_console_message <msgid>`，读取真实错误与堆栈。不要以编译成功代替浏览器验证。
- 用 `chrome-devtools take_snapshot` 检查页面可访问树与渲染结果；需要执行页面内诊断时，用 `chrome-devtools evaluate_script '<function>'`，其返回值必须可 JSON 序列化。
- 浏览器验证完毕后，保留最小的控制台错误证据；若无需继续调试，以 `chrome-devtools stop` 停止受控服务。
- 运行时 VDOM / 渲染统计 / 实时事件追踪 / 性能与无障碍审计可直接调用页面中的 `window.__RESPO_DEBUG__.tree()` / `.stats()` / `.trace(true)` / `.profile()` / `.auditA11y()`，详见 [docs/guide/debugging.md](docs/guide/debugging.md)；按任务速查 Respo 能力请看 [docs/Respo-Agent.md](docs/Respo-Agent.md#quick-lookup-index)。

类型标注建议（schema-first）:

- 优先使用 `calcit edit schema <ns/def>` 维护顶层函数签名（`:schema`），使用紧凑类型语法（例如 `Fn Number (-> Unit)`）；具体输入结构先查当前 CLI 指南，不使用旧 `:: 'Fn` 或 schema map 形式。
- 局部闭包优先依赖调用点双向推导；确需显式标注闭包或值时，使用 `(the (Fn Number (-> Unit)) $ fn ...)`（异步闭包使用 `(the Async $ fn () ...)`），不再新增内联 `fn-type` 或旧 schema map 形式。
- 修改签名后，优先用 `calcit js` 验证，确保不会因类型告警阻断编译。

Typed dispatch / type slot:

- Respo 通过 `respo.schema/*dispatch-op` 为事件回调传递应用级 `Op` 类型。应用应使用 `calcit config set-type-slot :dispatch-op app.schema/Op` 为每个 entry 单独绑定，不要在 `main!` 中写 `bind-type` 或依赖 `with-type-slot` wrapper。
- 修改 `d! $ :: ...`、事件 handler schema 或 entry 配置前，优先复用模块指南：`calcit docs search 'typed dispatch' --module respo.calcit`，再运行 `calcit docs read type-slots.md --full --module respo.calcit`。
- 命名 entry 不继承默认 `:configs.type-slots`；用 `calcit config type-slots [--entry name]` 确认实际绑定，并以同一个 `--entry` 运行 `--check-only` / `js`。

AI 先查询实际 subtree，再用 `calcit edit transaction` 的 dry-run 和 revision 前置条件提交修改；已有 `calcit js -w` 会观察源码更新并重新编译。

文档示例校验建议:

- 对 README/文档中的 Cirru 代码块，使用 `check-md` 并显式加载当前项目 `calcit.cirru` 作为依赖:
  - `calcit calcit.cirru docs check-md README.md --dep ./`
- `--dep ./` 会按目录加载 `./calcit.cirru`，用于在代码块中访问 `respo.core` 等命名空间函数。
- 若代码块是“示意片段”而非可独立运行程序，优先标记为 `cirru.no-check`。
- 若需要在单个代码块里串联多个表达式并共享中间值，使用 `let` 显式绑定；默认不会把前面表达式自动注册为全局定义。

Respo 特有约束（不要上推到 Calcit 主程序）:

- `defstyle`、`:class-name`、DOM props、样式字符串等约定，只放在 Respo 文档或 Agent 文件中说明，不要要求 Calcit CLI/Rust 主程序内置这些领域知识。
- 编辑 `defstyle` 时，selector 使用字符串叶子，如 `|&`、`|&:hover`、`|input&`；不要写裸符号 `&`。
- 样式值只要带空格或特殊字符，优先按字符串处理，并尽量复用 CLI 已输出的序列化形式。例如 `"|4px 10px"`、`"|1px solid "`、`"|calc(100vh - 76px)"`。
- 遇到这类字符串，不要期待 Calcit 主程序理解它们的前端语义；应通过 Respo 文档里的工作流来规避误写：先 `calcit query def` 看当前序列化，再用 `calcit edit def --overwrite --file ...` 覆盖。
- 现代 CSS 管线：`defstyle` 自动按命名空间归入 `@layer respo.reset, respo.tokens, respo.ui, respo.widgets, respo.app;`（也可用 `:$layer` 或 `deflayer-style` 显式指定）；编译期自动检查 CSS 属性拼写并提示建议；`adoptedStyleSheets` 合并为单次微任务/首帧 `flush-adopted-stylesheet!`；生产构建可在 `vite.config.mjs` 中引入 `vite-plugin-respo-css.mjs` 静态提取外部 `.css` 并跳过重复运行时注入。
- 相关细节统一收敛到 `docs/guide/styles.md`，Agent 文件只保留高频提醒，避免重复扩写。

CLI 查询速查(面向 Agent):

- 列出命名空间:
  - `calcit query ns`
- 查看核心 API:
  - `calcit query defs respo.core --signatures`
  - `calcit query def respo.core/defcomp --summary`
  - `calcit query def respo.core/render!`
  - `calcit query def respo.core/defcomp --only examples`
- 搜索功能与用法:
  - `calcit query find render!`
  - `calcit query usages respo.core/render!`
  - `calcit query search render --filter respo.core`
- 查看项目配置:
  - `calcit query config`
