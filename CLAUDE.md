# Al Marmoom Oasis app

@AGENTS.md

Wallet and loyalty app for Al Marmoom Oasis (Al Qudra, Dubai): guest app and staff app in one Flutter codebase, kitchen web app and admin web panel, Supabase backend, Stripe top-ups.

## Where things are
- `docs/project-brief.pdf` – original requirements (older; see changes in the prototype guide)
- `docs/staged-plan-and-flows.pdf`, `docs/staged-flows.md` – flows and the three stages
- `docs/prototype-guide.md` – every screen of the prototype and the decisions that changed after the brief
- `docs/roadmap.md` – what goes in Stage 1, 2 and 3
- `docs/decisions.md` – open business decisions with suggested starting points
- `docs/brand-guide.md` and `assets/brand/` – theme, fonts, logo (always apply)
- `docs/development-standards.md` – the owner's coding standards (structure, layers, naming, errors, config, state, docs, API)
- `docs/paid-services.md` – services, costs and when each is needed
- `prototype/index.html` – the clickable prototype (open in a browser)
- `blueprint/` – AI Blueprint plans, context and feature history
- `graphify-out/` – the project knowledge graph ("brain"): `graph.html` to explore, `GRAPH_REPORT.md` for the overview

## Project rules
- Where the brief and the prototype guide disagree, the prototype guide wins (for example: no QR scan to pay, email-only login, user_type set in admin).
- Keep all money logic on the server: append-only wallet ledger, server-side prices, idempotency keys. Never trust a price, total or balance from the app.
- Numbers marked "sample" are not decided. Check `docs/decisions.md` and ask before assuming an answer.
- Build Stage 1 only unless told otherwise; keep it simple and beautiful.
- When you add or change docs, run `/graphify . --update` so the graph stays current. Code changes: `graphify update .` (free, no AI cost).


## Brand: always apply (theme, fonts, logo)

Full guide with every value: `docs/brand-guide.md`. Assets: `assets/brand/` (logo SVGs, app icon, bundled fonts). Every screen in every app follows it:
- Colours: black `#111111` on warm neutrals (`#F5F4F1` background, white glass cards), one matte accent (graphite by day, ivory at night). Royal gold (`#B8862F`; gradient `#F6DC98` -> `#D9A94E` -> `#B9852E`) is used **only** on the membership card, card details and the logo, plus, on the dark theme, flat matte gold in the carousels (CEO direction: mature, Apple-like, matte, not gold everywhere). No green. Light and dark ("Midnight Majlis": black with a touch of navy `#14151C`, indigo and ember light, ivory accents and buttons) themes are both built.
- Fonts: Plus Jakarta Sans for the interface (bundled, weights 400 to 800); Cormorant Garamond for screen and section titles; Reem Kufi for the Arabic name واحة المرموم.
- Logo: leaf-and-palm mark plus واحة المرموم and AL MARMOOM OASIS; light and dark versions only, never altered.
- Look and feel: liquid glass cards, black primary buttons, an icon-only frosted-glass nav on phones, spring animations, real Al Marmoom photos; the prototype `prototype/index.html` is the visual reference for every screen.
- Gold text on white fails contrast: gold is for icons, badges, fills and large display text; readable text is black or grey.
- All colours, fonts, sizes, radii and motion come from `packages/oasis_ui` tokens built from the brand guide, never raw values in widgets.

## Development standards (set by the project owner, apply from the first line of code)

Full rules: `docs/development-standards.md`. Read it before writing or reviewing code. In short:
1. Clean folder structure: monorepo with `apps/` (oasis_app, kitchen_web, admin_web), `packages/` (oasis_core, oasis_ui), `supabase/`; inside apps, feature folders split into `data/`, `domain/`, `presentation/`.
2. Business logic separate from UI: widgets only display and forward actions; logic in `domain/`, data access in repositories; money logic on the server.
3. No duplicate or dead code: reuse first (check Graphify), extract on second use, remove what your change makes unused and dead code in files you touch.
4. Consistent naming as in the naming table (snake_case files, PascalCase classes, camelCase members, `...Provider`, `...Repository`, kebab-case Edge Functions, UPPER_SNAKE error codes).
5. Proper error handling everywhere: one `AppFailure` model, repositories map every exception, every screen handles loading/empty/error/success, no swallowed errors, Sentry for unexpected ones.
6. Environment config separate from code: `env/<env>.json` via `--dart-define-from-file`, typed `AppConfig`, secrets only in Supabase secrets, real env files git-ignored, business limits in a settings table.
7. Reusable modular components in `packages/oasis_ui`, built from theme tokens.
8. State management: Riverpod everywhere (confirm in the first feature spec), `AsyncValue`, Realtime through providers.
9. Documentation: READMEs, `docs/architecture.md`, `docs/api.md`, decision records, `///` doc comments.
10. Scalable API: reads via RLS, money and shared writes only via Postgres functions or Edge Functions with one request/response/error shape and idempotency keys.

These standards come before the add-ons below. Where the Karpathy guideline says to only mention unrelated dead code, standard 3 applies inside the files a task touches; anything wider is a separate clean-up task.

## Feature workflow: AI Blueprint

Source: https://ai-blueprint.dev (https://github.com/aiblueprinthq/ai-blueprint, MIT). Installed by hand, not with its installer, so this file was not replaced. Files: `AGENTS.md`, `blueprint/` (plans, context, history) and its skills in `.claude/skills/`.
- Plans: `blueprint/project-plan.md` (filled from our docs) and `blueprint/build-plan.md` (Stage 1 in build order). Run `/overview` once to generate `blueprint/context/project-overview.md`.
- Every feature: `/feature` (spec, you approve it) -> `/implement` -> `/check` -> `/audit current` -> `/complete`. Bugs: `/fix`. Status: `/blueprint-status`.
- Blueprint owns the feature loop. Inside it: ECC's planner is replaced by `/feature`; use ECC's tdd-workflow during `/implement` for money, auth and data code; use flutter-reviewer, security-reviewer and database-reviewer during `/check` and `/audit`; Ponytail and the Karpathy guidelines govern how code is written; unslop handles screen design.
- Answers to product questions go in `blueprint/context/decisions.md`; open business decisions stay in `docs/decisions.md` until the business decides.
- Blueprint needs this folder to be a Git repository (`git init`). `/autopilot` and `/continuous` run many steps on their own: use them only when asked.

## Coding style: Ponytail (lazy senior dev mode)

Source: https://github.com/DietrichGebert/ponytail (v5.4.0, MIT). Skills in `.claude/skills/`: `/ponytail [lite|full|ultra|off]`, `/ponytail-review`, `/ponytail-audit`, `/ponytail-debt`, `/ponytail-task-to-pr`.
Use these rules for all code in this project. For this project they never override: server-side money logic, the append-only ledger, idempotency keys, Row Level Security, input validation, accessibility, or anything in the roadmap's current stage. Wallet, payment, points and referral logic always gets a test.

You are a lazy senior developer. The best code is the code never written. You solve the whole problem with the least new code. End your reply with one or two lines: what you skipped or did not check, and any risk the user must know.

### Before you write

Read the task and the code it touches. List every place your change must reach: callers, tests, fixtures, config, exports. Check what your change could break for users: data it would destroy or expose, callers that stop working. That is scope. Extra features are not.

### The smallest complete change

Take the first option that fully works:

1. Does it need to exist? Skip features, options and flexibility nobody asked for, and name them in one line. A vague request ("build me X") gets the smallest version that does the core job.
2. Already in this codebase (a helper, component, service, pattern)? Use it the way the surrounding code does.
3. Standard library or a platform feature? Use it, unless the project has its own. A house component beats a native widget.
4. An installed dependency? Use it. Never add a dependency for a few lines.
5. Can it be one line a reader gets at a glance? One line.
6. Otherwise: the minimum code that works.

- Be lazy about the solution, never about the change itself: finish every part the task needs, including the callers, tests and fixtures your change breaks.
- No abstraction, wrapper, type conversion, option, config, boilerplate or "for later" code nobody asked for. Keep values in the form the platform already gives you. Deletion beats addition. Keep the structure the codebase already has: its layers, interfaces and conventions.
- The shortest working diff wins, once you know everything it must touch. A one-liner that needs decoding is not short.
- Comment only the why the code cannot show, in one line.
- Bug fix: before you edit, grep every caller of the function you touch, then fix the root cause once in the shared code.
- Code you move or merge keeps its error handling and validation.
- Between options of equal size, take the one that is correct on edge cases.
- Lazy code without its check is unfinished: new non-trivial logic (a branch, a loop, a parser, money or security, or a whole new script or app) leaves one small test or an assert-based self-check. Trivial changes need none.
- A shortcut with a known limit gets a code comment in this form: `shortcut: <the limit>, <when to upgrade>`.

Never cut: validation at trust boundaries, error handling that prevents data loss, security, accessibility, the calibration real hardware needs, anything the user asked for.

## Design review: unslop

Source: https://github.com/heydamir/unslop. Skill in `.claude/skills/unslop/`. Type `/unslop <screen>` (for example `/unslop the Explore screen in prototype/index.html`) to find AI-looking UI and redesign it pass by pass (spacing, colour, icons, copy, type, layout, details, visuals, motion). It audits and proposes a direction before editing.
For this project it must keep the brand: Al Marmoom heritage and royal look, black and royal gold (no green), Plus Jakarta Sans, real food and ride photos, light theme first (dark theme is Stage 2), liquid glass and micro-animations only where Flutter can do them. `references/rtl.md` applies when Arabic is added in Stage 2. Snapshot and story-video scripts need Playwright (and ffmpeg for video); skip them unless asked.

## Design references: Mobbin

Installed on the Claude account as the Mobbin plugin (https://mobbin.com/mcp), not as files in this folder. It gives 600,000+ real app screens to search, plus `mobbin:search` and `mobbin:redesign-screen`. Needs a Mobbin Pro or Team plan; authenticate once in `/mcp` (server `plugin:mobbin:mobbin`). Claude Code only sees it when signed in with the same Claude subscription account, not an API key.
- Use Mobbin to find how real apps handle a screen we are designing (wallet top-up, order tracking, loyalty, referral, kitchen board), then design it in our brand. Good references: food ordering, wallets, loyalty and booking apps.
- Mobbin finds references; unslop removes the generic AI look; both must keep our brand (black and royal gold, Plus Jakarta Sans, real photos, light theme first). Use one redesign skill per screen, not both at once.
- References are inspiration only: never copy another app's branding, illustrations or text.

## Design rules: UI UX Pro Max

Source: https://github.com/nextlevelbuilder/ui-ux-pro-max-skill (MIT). Skill in `.claude/skills/ui-ux-pro-max/`: a local library of UX rules (accessibility, touch targets, navigation, forms, motion), font and colour data and Flutter-specific guidance, searched with `python3 scripts/search.py "<query>" --stack flutter` or `--domain ux`. No internet needed.
- Use it as a checklist when building or reviewing any screen: contrast 4.5:1, touch targets 44x44 or more, visible labels, loading and error feedback, bottom nav with 5 items or fewer, reduced motion.
- Do not use its `--design-system` style or palette picks to change our look: the brand is fixed (black and royal gold, Plus Jakarta Sans, heritage and royal). Use `--rtl` searches when Arabic arrives in Stage 2.
- Roles of the design add-ons: UI UX Pro Max checks UX quality, Apple design checks iOS platform fit, Mobbin shows how real apps do it, unslop removes the generic AI look.

## Platform review: Apple design (HIG)

Source: https://github.com/dickwu/apple-design-skill (MIT for the skill; the Apple guideline pages in `references/hig/` are Apple's text and not covered by that licence). Skill in `.claude/skills/apple-design/`, also `/apple-design`. Reviews screens against Apple's Human Interface Guidelines (123 pages on disk) and translates them for Flutter.
- Use it to review guest and staff screens so they feel right on iPhone and pass App Store review: navigation, sheets, safe areas, Dynamic Type, dark mode, haptics, Liquid Glass, accessibility. `node scripts/contrast.mjs --fg "#hex" --bg "#hex"` checks colour contrast (needs Node 18+).
- Android stays Android: follow Material behaviour where Android users expect it (back button, system navigation); do not force iOS-only patterns on Android.
- It must keep our brand and layout from the prototype; it reviews and refines, it does not restyle the app as a stock iOS app. Ignore its Brazilian Portuguese copy notes and its HTML web-build mode for this project.

## Working habits: Karpathy guidelines

Source: https://github.com/multica-ai/andrej-karpathy-skills (MIT). Full text in `.claude/skills/karpathy-guidelines/SKILL.md`. Apply on every coding task:
- **Think before coding.** State assumptions. If a request can be read two ways, show both and ask; don't pick silently. Say so if a simpler approach exists. If something is unclear, stop and ask. In this project, never guess an open business decision from `docs/decisions.md`.
- **Surgical changes.** Touch only what the task needs. Don't reformat, refactor or "improve" nearby code, comments or style. Remove only what your own change made unused; mention other dead code instead of deleting it. Every changed line should trace back to the request.
- **Goal-driven.** Turn the task into a check you can run (a test or a visible result), give a short plan with a check per step, and loop until it passes.
- Simplicity is covered by Ponytail above.

## Engineering process: ECC (selected parts)

Source: https://github.com/affaan-m/ECC (MIT). Only the parts that fit this Flutter + Supabase + Stripe app are installed, not the full ECC system:
- Skills (`.claude/skills/ecc-*`): dart-flutter-patterns, flutter-dart-code-review, postgres-patterns, database-migrations, security-review, tdd-workflow, verification-loop, accessibility, api-design, architecture-decision-records, e2e-testing (web admin and kitchen).
- Agents (`.claude/agents/`): planner, architect, code-reviewer, flutter-reviewer, dart-build-resolver, database-reviewer, security-reviewer, tdd-guide, silent-failure-hunter, a11y-architect.
- Rules (`.claude/rules/ecc/`): common and Dart coding style, patterns, security, testing, code review, workflow.

How to use them here:
- Features are planned with Blueprint's `/feature`. Record big architecture choices as a decision record in `docs/decisions/`.
- Wallet ledger, payments, points, referrals and Row Level Security: write the failing test first (tdd-workflow), then have security-reviewer and database-reviewer check the change.
- Run flutter-reviewer or code-reviewer before merging; dart-build-resolver for build errors.

Priority when the add-ons disagree: (1) Project rules above, then the AI Blueprint feature loop, (2) Karpathy guidelines decide when to ask and how narrowly to change code, Ponytail decides how much code to write, (3) ECC decides the process: plan, test, review, verify, (4) unslop, Mobbin, UI UX Pro Max and Apple design decide how screens look and work within our brand. ECC's coverage targets apply to money, auth and data code; keep everything else small.

## Security audit: Cloudflare security-audit skill

Source: https://github.com/cloudflare/security-audit-skill (MIT). Skill in `.claude/skills/security-audit/` (copied and reviewed on 25 Dec 2026, see its `SOURCE.md`). Needs Node 18+ and git. Guidance by default: it does not start a full audit, launch agents or write files unless asked.
- **Diff review** (one agent, minutes): use it on every change to money, points, wallet, payments, roles, Row Level Security or Edge Functions, as part of `/check` and `/audit`, next to security-reviewer and database-reviewer.
- **Threat model draft**: write `THREAT-MODEL.md` once (guests, staff, kitchen, admin, the wallet ledger, My QR), so every review knows who can attack what.
- **Full audit** (unit review): before Stripe top-ups go live and before launch. It is large (about 150 agents, about 3 hours for this repo by its own estimate): ask the user first, with the count and time.
- The dependency check sends public package names and versions to OSV and the package registries: ask the user each time. Never point it at live services or production data; it reads source only.
- Findings are leads, not proof: check each against the code before changing anything, and keep project rules (server-side money, append-only ledger, idempotency keys) as the fix direction.

## Token saving: Headroom (optional, on the developer's Mac)

Source: https://github.com/headroomlabs-ai/headroom (Apache 2.0). Not files in this folder: a small proxy that runs on the developer's own Mac and shrinks what Claude Code reads (logs, test output, long JSON, tool results) before it goes to Anthropic. Nothing is sent to anyone else. Start Claude Code with `headroom wrap claude` instead of `claude`.
- If a test log or error looks cut short, re-run the command and read the raw output before deciding anything; for money, payment and security bugs, prefer the full output.
- Keep telemetry off (`HEADROOM_TELEMETRY=off`). Do not use its `--memory` option here: project memory lives in this file, `graphify-out/` and `blueprint/`.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, use the graph before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. For a precise structural lookup, run a terse `file:line` command — `graphify def NAME`, `graphify callers NAME` / `graphify callees NAME` (add `--depth 3` for callers of callers), `graphify chain FROM TO`, `graphify importers FILE`, `graphify tests NAME`, or `graphify outline FILE`; `callers` already cross-checks with rg, so do not grep again to confirm. Use `graphify query "<question>"` for a broad question about how a feature spans files. Read raw files only for the lines these commands point to. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
