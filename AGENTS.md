# AGENTS.md

Instructions for AI coding agents working in this project. This is the cross-tool
entry point. Codex, Google Antigravity, and OpenCode read `AGENTS.md`. Other
compatible tools do too. Claude Code reads `CLAUDE.md`, which imports this file,
so there is a single source of truth.

Claude Code, Codex, and every other AI tool must not add AI attribution to
commits or pull requests, including AI `Co-Authored-By` trailers or generated-by
signatures. Preserve genuine human attribution. See
[Commit and PR attribution](blueprint/context/ai-interaction.md#commit-and-pr-attribution)
for optional tool settings.

## What this is

Al Marmoom Oasis wallet and loyalty app: guests top up a prepaid wallet and pay
for food, rides, henna and venues at the oasis, earning points on every order.
Guest and staff apps in Flutter, kitchen board and admin panel on the web,
Supabase backend, Stripe top-ups. Project rules, add-on priorities and where
every document lives are in `CLAUDE.md`.

This project uses the **AI Blueprint** workflow layer. Create the Flutter app
with `flutter create` in a separate empty folder and move it in, or run
`flutter create .` here only after confirming it will not overwrite
`AGENTS.md`, `CLAUDE.md`, `.claude/` or `blueprint/`.

The workflow is defined by the local skills and context files below.

## Proportional engineering

Build for established requirements, not hypothetical scale, threats, or future
flexibility. Reuse existing code, the standard library, native platform features,
and installed dependencies before adding machinery.

- Unknown scale or extensibility defaults to the smaller reversible design. Do
  not infer enterprise, multi-tenant, hostile-user, or compliance requirements.
- Derive trust and data-integrity boundaries from actual reachability: untrusted
  input, auth/session/ownership, shared persisted data, destructive operations,
  payments, secrets, and sensitive data.
- Ask only when an unknown materially changes behavior, architecture, persisted
  data, interoperability, a real security boundary, or cost. Otherwise choose the
  simplest repository-native implementation.
- Add an abstraction, dependency, service, configuration surface, compatibility
  layer, or security mechanism only for a current requirement.
- Simplicity never removes real trust-boundary validation, data-loss prevention,
  accessibility, explicit security requirements, configured tests, or project rules.
- Stack-specific template standards apply only when the project uses that stack.

## Read these when relevant

- `blueprint/config.json` - deterministic project workflow settings
- `blueprint/workflow.md` - workflow reference for configuration, skills, dashboard activity, and checks
- `blueprint/context/project-overview.md` - the project's source of truth
- `docs/development-standards.md` - the project owner's standards; read before changing code
- `docs/brand-guide.md` - theme, fonts, logo; read before building or changing any screen
- `blueprint/context/coding-standards.md` - short version of the standards for Blueprint skills
- `blueprint/context/ai-interaction.md` - read when running the Blueprint workflow
- `blueprint/context/current-feature.md` - the one feature or fix being built in this checkout
- `blueprint/context/decisions.md` - the user's recorded answers to product questions

Reuse relevant context already loaded in the session. Claude Code imports only
this file; its Blueprint skills load the other files on demand.

## Workflow

Build one feature or fix at a time, behind review gates. The feature
loop is `/feature` -> `/implement` -> `/check` -> `/audit current` ->
`/complete`; approve the Feature spec before Implement. Each command is a local
skill at `.agents/skills/<skill>/SKILL.md` or `.claude/skills/<skill>/SKILL.md`
that carries its own instructions. Claude Code and Google Antigravity use slash
commands such as `/feature`, Codex uses `$feature`, and other tools can follow
the matching `SKILL.md` when asked.

Skills: `adopt`, `audit`, `blueprint-doctor`, `blueprint-status`, `brief`,
`check`, `ci`, `complete`, `debug`, `discovery`, `explore`, `feature`, `fix`,
`implement`, `onboard`, `overview`, `prototype`, and `tests`, plus the
explicit-only `autopilot` and `continuous`.

- Feature and fix specs copy exact wording from the requirements source the
  project plan names. When the user answers a product question during
  `/feature`, `/implement`, or `/fix`, record it in
  `blueprint/context/decisions.md` so later features read it.
- Keep one active work item per checkout. Parallel work needs its own clone or
  Git worktree and branch; never replace another worker's active spec.
- `blueprint/config.json` can make review or verification stricter and tune
  local workflow settings. It never grants permission to commit, merge, push,
  deploy, publish, send, delete data, waive a failing check, or accept a finding.
- Never create or edit `blueprint/.state/run.json` directly. Tracked skills
  record dashboard activity through the managed helper.

## Commands

The app code does not exist yet; these are the planned commands. Update them
when the first feature creates the app.

- Get packages: `flutter pub get`
- Run (guest/staff app): `flutter run`
- Analyze: `flutter analyze`
- Test: `flutter test`
- Local backend: `supabase start` (Docker on the Mac); rebuild with `supabase db reset`
- Database tests: `supabase test db`
- Push to live (the user runs it, after local passes): `supabase db push --remote --dry-run`, then `supabase db push --remote`
- Build web: `flutter build web`

Browser testing is opt-in. Run `/tests browser` to add a harness for the
kitchen board and admin panel and document its exact command as `Browser tests`.
