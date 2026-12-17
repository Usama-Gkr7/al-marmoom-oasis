# Al Marmoom Oasis app – project folder with Graphify

This folder holds the project documents, the clickable prototype and a Graphify knowledge graph of all of them.

## One-time setup on your Mac
1. Install Graphify (needs `uv`; install it with `brew install uv` if you don't have it):
   ```
   uv tool install "graphifyy[pdf,office]"
   ```
2. Open this folder in Claude Code (`cd` into it and run `claude`). The `.claude/` folder already contains the Graphify skill and hooks, and `CLAUDE.md` tells Claude to check the graph first.

## Everyday use
- Ask Claude questions about the project; it reads the graph before opening files.
- `graphify query "how does cash top-up work"` – answer from the graph in the terminal
- `graphify explain "Prepaid wallet"` – one concept and its links
- `graphify path "Referral invite friends" "Prepaid wallet"` – how two things connect
- Open `graphify-out/graph.html` in a browser to explore the graph visually.
- Added or changed a document? In Claude Code type `/graphify . --update`.
- Once the Flutter code is in this folder, `graphify update .` maps the code too (free, runs locally).

## Ponytail (coding style)
The `.claude/skills/ponytail*` folders make Claude write the smallest, simplest code that works, with tests for risky logic (money, security). It is on through `CLAUDE.md`. Commands in Claude Code: `/ponytail lite|full|ultra|off`, `/ponytail-review`, `/ponytail-audit`, `/ponytail-debt`, `/ponytail-task-to-pr`.
Optional: for the full plugin (status band, task board) run `/plugin marketplace add DietrichGebert/ponytail` then `/plugin install ponytail@ponytail` in Claude Code; it needs Node.js.

## unslop (design review)
`.claude/skills/unslop/` lets Claude spot "AI-looking" UI and redesign a screen with real character while keeping our gold-and-black heritage brand. In Claude Code: `/unslop the Home screen` or `/unslop prototype/index.html`. It shows what it found and the direction before it changes anything.
Optional: `npm install -D playwright && npx playwright install chromium` to let it screenshot live pages; ffmpeg for before/after videos.

## ECC (engineering process, selected parts)
From the large ECC toolkit only the Flutter, Dart, Postgres, security, testing, accessibility and review parts are installed: 11 skills (`.claude/skills/ecc-*`), 10 agents (`.claude/agents/`) and rules (`.claude/rules/ecc/`). Claude plans before big features, writes tests first for money code, and runs reviewers (flutter-reviewer, security-reviewer, database-reviewer) before merging.
The full ECC plugin (hooks, memory, 300+ skills) is not installed on purpose; it would clash with Ponytail and unslop. To install it anyway: `npx ecc-universal@2.2.3 setup` (needs Node.js 18+).

## Karpathy guidelines (working habits)
`.claude/skills/karpathy-guidelines/` keeps Claude careful: it states its assumptions and asks when something is unclear, changes only the lines a task needs, and sets a check (usually a test) for each step before calling it done.

## AI Blueprint (feature workflow)
Builds the app one feature at a time with review gates. Plans are already filled in: `blueprint/project-plan.md` and `blueprint/build-plan.md` (16 Stage 1 features in order).
First time: run `git init` in this folder, open Claude Code here and type `/overview`. Then for each feature: `/feature` -> review and approve the spec -> `/implement` -> `/check` -> `/audit current` -> `/complete`. `/blueprint-status` shows where you are.

## Mobbin (design references)
Added to your Claude account as a plugin, so there are no files for it here. It lets Claude look up how real apps design the same screen. Needs a Mobbin Pro or Team plan. In Claude Code run `/mcp`, pick the Mobbin server and choose Authenticate to sign in to Mobbin. Then ask, for example, "use Mobbin to find good wallet top-up screens and redesign ours".

## UI UX Pro Max (design rules)
`.claude/skills/ui-ux-pro-max/` gives Claude a built-in library of UX rules and Flutter UI guidance (accessibility, touch sizes, navigation, forms, animation). Claude uses it as a checklist on every screen. It needs Python 3, which most Macs already have (check with `python3 --version`).

## Apple design (iOS guidelines review)
`.claude/skills/apple-design/` lets Claude review screens against Apple's Human Interface Guidelines and explain them in Flutter terms, so the iPhone app feels native and passes App Store review. Ask "review the Explore screen against Apple's guidelines" or type `/apple-design`. Its `references/hig/` folder holds Apple's own guideline text: keep this repository private.

## Headroom (optional: fewer tokens per session)
Headroom runs a small proxy on your Mac that compresses long logs, test results and tool output before Claude reads them, so sessions last longer and cost less. Compression happens on your Mac; your code is not sent anywhere else.
Set up once in Terminal:
```
uv tool install --python 3.13 "headroom-ai[all]"
echo 'export HEADROOM_TELEMETRY=off' >> ~/.zshrc && source ~/.zshrc
```
Then, in this folder, start Claude Code with `headroom wrap claude` instead of `claude`. To stop using it: `headroom unwrap claude`.

## Guest app (Flutter)
Install Flutter (`brew install --cask flutter`), then from this folder:
```
flutter pub get
cd apps/oasis_app
flutter run -d chrome --dart-define=DEMO_SEED=true   # quick look: signed-in guest with balance and live orders
flutter run                                          # fresh install flow on a simulator or phone
```
Demo sign-in code: `482913`. Structure and data flow: `docs/architecture.md`.
