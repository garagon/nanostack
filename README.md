
<p align="center">
<img width="404" height="139" alt="Image" src="https://github.com/user-attachments/assets/839805e9-979f-4c95-9e24-eba9d7ae6236" />
</p>

<br>

<p align="center">
  An agent harness for planning, reviewing, and testing the code you ship.
</p>

<p align="center">
  <em>A delivery workflow for your AI coding agent.</em>
</p>

<p align="center">
  Give your agent a repeatable process, with plans and check results you can inspect. Use the built-in skills or build your own workflow stack.
</p>

<p align="center"><strong>Open source. Editable skills. Inspectable results.</strong></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache%202.0-blue.svg" alt="License"></a>
  <a href="https://github.com/garagon/nanostack/stargazers"><img src="https://img.shields.io/github/stars/garagon/nanostack?style=flat" alt="GitHub Stars"></a>
  <a href="https://skills.sh/garagon/nanostack"><img src="https://img.shields.io/badge/skills.sh-available-brightgreen" alt="skills.sh"></a>
</p>

<p align="center">
  <a href="#what-is-nanostack">What is it</a> &middot;
  <a href="#quick-start">Install</a> &middot;
  <a href="#the-sprint">The Sprint</a> &middot;
  <a href="#visual-artifacts">Visual artifacts</a> &middot;
  <a href="#build-on-nanostack">Extend</a> &middot;
  <a href="RELEASE_NOTES.md">Release notes</a> &middot;
  <a href="README.es.md">Español</a>
</p>

<br>


Nanostack adds planning, code review, security checks, and testing to your AI coding workflow. It saves the plan and results as files, so you can see what changed and how it was checked.

Verified adapters: **Claude Code, Cursor, OpenAI Codex, OpenCode, and Gemini CLI**. Claude Code supports blocking hooks; the other adapters use guided instructions. See the [per-agent capabilities](#what-enforces-on-which-agent) and [verification records](adapters/) for dates and test scope. Installation checks do not guarantee a full sprint on every host version.

## Quick start

```bash
npx create-nanostack
```

Type `y` at the Nanostack prompt to install skills for the agents it detects, or press Enter to cancel. After installation, open a new agent session in your project and choose `nano-run`.

See [requirements](#requirements) or [install from Git](#install-from-git) to choose a single client.

Use `/nano-think` to narrow an idea, `/nano` for a plan, `/nano-feature <goal>` to implement and verify a change, or `/nano-review` to review a diff. Automatic plan approval does not authorize publishing.

**Upgrading?** `/think`, `/feature` and `/review` are now `/nano-think`, `/nano-feature` and `/nano-review` to avoid command conflicts. [Refresh the links](#updating-an-existing-install) after updating your checkout.

## What changes after installing Nanostack

- **Plan the change.** Record the scope, files, risks, and checks before implementation.
- **Review the result.** Check the code against the plan, audit security, and test behavior.
- **Inspect the work.** Read saved reports or open them as [visual artifacts](#visual-artifacts) in your browser.
- **Adapt the workflow.** Edit the skills or add your own phases with [custom stacks](#build-on-nanostack).

Inspired by [gstack](https://github.com/garrytan/gstack) from [Garry Tan](https://x.com/garrytan). Apache 2.0. No Nanostack cloud. See [privacy](#privacy) for telemetry and agent-provider details, and [release notes](RELEASE_NOTES.md) for recent changes.

## Try it safely first

Not sure yet? Start with a disposable sandbox from the Examples Library. It gives you a real sprint without risking your product.

| Example | Best for | Stack | Time |
|---|---|---|---|
| [`starter-todo`](examples/starter-todo/) | new and non-technical users | one HTML file | 5-10 min |
| [`cli-notes`](examples/cli-notes/) | CLI workflows | Bash | 5-15 min |
| [`api-healthcheck`](examples/api-healthcheck/) | backend flows | Node stdlib HTTP | 10-15 min |
| [`static-landing`](examples/static-landing/) | founders and designers | static HTML/CSS | 10-15 min |
| [`compliance-release`](examples/custom-stack-template/compliance-release/) | teams building a custom workflow stack | license + privacy + release gate | 15-30 min |

Each example has a copy-paste prompt, expected sprint flow, success criteria, and reset steps. Full Examples Library: [`examples/`](examples/).

`compliance-release` is advanced. It is not a starter app and it is not a compliance certification. It shows how several custom skills can compose into one release workflow.

## Choose your path

| If you are... | Start here |
|---|---|
| New to agent workflows | Try [`starter-todo`](examples/starter-todo/), then run `/nano-run` |
| Already shipping with AI agents | Install Nanostack, then start with `/nano-think` or `/nano-feature` |
| Evaluating safety | Read [Guard](#guard) and the [host enforcement matrix](#what-enforces-on-which-agent) |
| Building your own workflow | Start with [`EXTENDING.md`](EXTENDING.md) and [`compliance-release`](examples/custom-stack-template/compliance-release/) |
| Inspecting what the agent did | Render any phase as local HTML with [visual artifacts](#visual-artifacts) (`bin/render-artifact.sh`) |

## What is Nanostack?

Your agent can already edit files and run commands. Nanostack gives it a method: 13 built-in skills, a seven-phase default sprint, and a framework for composing your own workflow stacks.

The default sprint turns a request into a scoped, reviewed, security-checked, tested change with a PR and a sprint journal. Each phase writes a structured artifact: a small local file that records what was decided and what was checked. Later phases read those files instead of depending only on chat history.

The bet is artifact-first delivery:

- Skills are plain text.
- Artifacts are local JSON.
- Gates verify evidence before release.
- Visual artifacts render the same evidence as local HTML.
- Custom workflow stacks extend the same pipeline with your own phases.

On Claude Code, Nanostack can enforce parts of the workflow through PreToolUse hooks. On other agents, the same workflow runs as guided instructions. See [What enforces on which agent](#what-enforces-on-which-agent) for the honest per-host table.

The built-in sprint is the default stack:

|        | Step              | What the specialist does                                                |
| ------ | ----------------- | ----------------------------------------------------------------------- |
| **01** | `/nano-think`          | Refines your rough idea through questions. Finds the smallest useful version. |
| **02** | `/nano`           | Plans the implementation. Names files, risks, and checks.               |
| **03** | build             | You or the agent writes the code.                                       |
| **04** | `/nano-review`         | Checks the diff against the plan and reports problems for the builder. |
| **05** | `/security`       | OWASP A01-A10 audit + STRIDE threat modeling. Graded A-F.               |
| **06** | `/qa`             | Tests the thing. Browser, API, CLI, or root-cause debug.                |
| **07** | `/ship`           | PR creation, CI verification, release notes, sprint journal. Production deployment stays explicit and user-controlled. |

## Two profiles, same rigor

Nanostack adapts the explanation, not the standard.

| Profile | What changes |
|---------|--------------|
| **Guided** | Plain language, one next action, safer defaults, no hidden jargon. |
| **Professional** | Denser output, deeper tradeoffs, explicit files, commands, and risks. |

Local mode uses Guided language by default. A git project can still use Guided if the user wants simpler explanations.

The wording rules live in [`reference/plain-language-contract.md`](reference/plain-language-contract.md). The session fields that select the profile live in [`reference/session-state-contract.md`](reference/session-state-contract.md).

## What is enforced depends on your agent

Nanostack is agent-agnostic, but agent hosts do not expose the same control points. The adapter files in [`adapters/`](adapters/) are the source of truth for each host.

| Level | Meaning |
|-------|---------|
| **L0 Guided** | The skill tells the agent what to do but cannot block it. Also covers a capability the host cannot provide at all. |
| **L1 Checked** | Nanostack can detect and report the issue, but cannot block it. |
| **L2 Guarded** | The host runs a nanostack hook before the action. |
| **L3 Enforced** | The hook can block the action and the host honors the block. |
| **L4 Continuously verified** | A CI job exercises the capability on every change. |

A detailed per-host matrix (Bash guard, Write/Edit guard, phase gate) lives further down in [What enforces on which agent](#what-enforces-on-which-agent).

## The sprint

Nanostack is a process, not a collection of tools. The skills run in the order a sprint runs:

```
/nano-think → /nano → build → /nano-review → /security → /qa → /ship
```

Each skill feeds into the next. `/nano` writes an artifact that `/nano-review` reads for scope drift detection. `/nano-review` catches conflicts with `/security` findings. `/ship` verifies everything is clean before creating the PR. On Claude Code the phase gate enforces the pipeline at the hook layer: `git commit` is blocked until review, security, and qa have fresh artifacts. On agents without hook support the same gate runs as guided instructions, so the safety depends on the agent following them; see [What enforces on which agent](#what-enforces-on-which-agent).

| Skill | Your specialist | What they do |
|-------|----------------|--------------|
| `/nano-think` | **Product discovery** | Activates before you build. Refines a rough idea through questions, one at a time. Explores 2-3 approaches with trade-offs. Walks the design with you, section by section. Saves a brief your next steps read. Supports guided archetypes, search privacy modes (`local_only`, `private`, `public`), `--retro` for sprint reflection, and `--autopilot` after the brief is complete. |
| `/nano` | **Eng Manager** | Auto-generates product specs (Medium scope) or product + technical specs (Large scope) before implementation steps. Product standards for web (shadcn/ui), CLI/TUI (Bubble Tea, Rich, Ink, Ratatui). Stack defaults with CLI preference for beginners. |
| `/nano-review` | **Staff Engineer** | Two-pass code review: structural then adversarial. Reports proposed repairs and decisions needing your input. Detects scope drift against the plan. Cross-references `/security` with 10 conflict precedents. |
| `/qa` | **QA Lead** | Functional testing + Visual QA. Takes screenshots and analyzes UI against product standards. Browser, API, CLI and debug modes. Reports reproducible bugs without editing product code. |
| `/security` | **Security Engineer** | Auto-detects your stack, scans secrets, injection, auth, CI/CD, AI/LLM vulnerabilities. Graded report (A-F). Cross-references `/nano-review` for conflict detection. Every finding includes the fix. |
| `/ship` | **Release Engineer** | Pre-flight + repo quality checks. PR creation, CI monitoring, sprint journal. After commit, asks: run locally, deploy to production, or done. Production path guides through hosting, domain, monitoring, costs. |

### Power tools

| Skill | What it does |
|-------|-------------|
| `/compound` | **Knowledge** | Documents solved problems after each sprint. Three types: bug, pattern, decision. Solutions evolve across sprints: validated and applied_count track which solutions actually work. `/nano` and `/nano-review` search past solutions automatically, ranked by proven value. Checks if any solutions are ready to graduate into skill files. |
| `/guard` | **Safety** | Layered safety: block rules run first, then the global gates run before any allowlist or in-project shortcut (phase-aware concurrency that blocks writes during read-only phases, phase gate that blocks commit/push until review+security+qa pass, and budget gate), so a safe-listed or in-project command cannot skip them. Safe reads (git status, ls, cat) are allowlisted only after those gates pass. Write/Edit hooks deny protected secret and system paths after resolving symlinks, and block every Write/Edit/MultiEdit during a read-only phase via the same shared concurrency check. Blocked commands get a safer alternative. `/freeze` asks the agent to keep edits within one directory (guided, not hook-enforced). Rules in `guard/rules.json`. |
| `/conductor` | **Orchestrator** | Parallel agent sessions with auto-batching. `sprint.sh batch` reads skill concurrency metadata and groups parallel-safe phases. Session resume on crash. Dependency validation before each phase. No daemon, just atomic file ops. |
| `/nano-feature` | **Builder** | Add functionality to an existing project. Skips /nano-think, goes straight to plan, build, review, audit, test, ship. |
| `/nano-run` | **Onboarding** | First-time setup. Reads session profile and host capabilities, writes a setup artifact, detects legacy installs, and refuses silent permission repair. Configures stack, permissions, and work preferences through a conversation. |
| `/nano-help` | **Reference** | Quick reference for all nanostack commands and how to use them. |

### Intensity modes

Not every change needs a full audit. `/nano-review`, `/qa` and `/security` support three modes:

| Mode | Flag | When to use |
|------|------|-------------|
| **Quick** | `--quick` | Typos, config, docs. Only report the obvious. |
| **Standard** | (default) | Normal features and bug fixes. |
| **Thorough** | `--thorough` | Auth, payments, infra. Flag everything suspicious. |

### Specs by scope

`/nano` generates specs automatically based on project complexity:

| Scope | What you get |
|-------|-------------|
| **Small** (1-3 files) | Implementation steps only |
| **Medium** (4-10 files) | Product spec + implementation steps |
| **Large** (10+ files) | Product spec + technical spec + implementation steps |

The product spec covers: problem, solution, user stories, acceptance criteria, user flow, edge cases, out of scope. The technical spec adds: architecture, data model, API contracts, integrations, technical decisions, security considerations, migration/rollback.

Specs are presented for approval before implementation. If the spec is wrong, everything downstream is wrong.

## Full sprint walkthrough

```
You:    I want to build a security scanner for cloud misconfigurations.
        We keep finding S3 buckets left public and IAM roles that are
        way too broad. Last month a public bucket caused an incident.
You:    /nano-think

Agent:  I'm going to push back on "security scanner." A scanner finds
        problems after they exist. But you said last month a public
        bucket caused an incident. You don't want to find misconfigs,
        you want to stop them from reaching production.

        That's a prevention gate, not a scanner. Different product.

        The scanner is 10% better than what you have (manual audits).
        A pre-deploy gate is 10x. The misconfiguration never ships.

        Who would use a broken v1 tomorrow? Your platform team. They
        got paged for that incident. They'd use anything that blocks
        public S3 buckets before deploy, even if it only checks one rule.

        RECOMMENDATION: Reduce scope. One rule. S3 public access check,
        pre-deploy. Ship tomorrow. The full scanner is a 3-month project.

You:    That makes sense. Let's start with S3.
You:    /nano
        [5 steps, 4 files, risks listed, out-of-scope explicit]

You:    [builds the feature]

You:    /nano-review
        Review: 3 findings (2 proposed repairs, 1 decision). Scope drift: CLEAN.

You:    /security
        Security: CRITICAL (0) HIGH (0) MEDIUM (1) LOW (1). Score: A.

You:    /qa
        Provisioned a sandbox bucket, attempted a public-grant
        action, confirmed the gate blocked it, confirmed normal
        ops still work. 8 checks pass.

You:    /ship
        PR ready. CI passed. Sprint journal saved.
```

You said "security scanner." The agent said "you're building a prevention gate" because it listened to your pain, not your feature request. Seven commands, start to shipped.

## Think brief

Every `/nano-think` run saves a shareable markdown brief to `.nanostack/know-how/briefs/`. Not the JSON artifact. A clean document you can send to your team, paste into a doc, or open in Obsidian.

```markdown
# Think Brief: S3 Public Access Prevention Gate

**Date:** 2026-04-12
**Mode:** Startup
**Scope:** Reduce

## Value Proposition
Prevent public S3 buckets from reaching production.

## Target User
Platform team. They got paged for the incident.

## Starting Point
One rule: block S3 public access pre-deploy.

## Key Risk
False positives blocking legitimate public assets (CDN, static sites).

## Premise
Validated. Scanner finds problems after they exist, gate prevents them.
```

The brief answers: what are we building, for whom, why this scope, and what could go wrong. Share it before writing code.

On your second sprint onward, `/nano-think` reads your last 3 briefs and the latest retro. Instead of starting from zero, it opens with context: "Last sprints: webhook signature gate, IAM role checks. The retro recommended rate limiting. What are we working on next?"

## Retro

After a sprint, use `/nano-think --retro` to reflect on what shipped:

```
You:    /nano-think --retro

Agent:  Reading sprint data...

        Sprint Retro

        Shipped: S3 public access gate (4 files, PR #42)

        Right problem? Yes, prevention not detection. The gate
        blocked 2 misconfigs in staging within 24 hours of deploy.

        Surprises: /security found the gate itself had no rate
        limiting. Fixed in the sprint but wasn't in the plan.

        Recurring: This is the third sprint with missing rate
        limiting findings. Consider adding it to /nano-review's
        graduated rules.

        Recommendation: Next sprint should add IAM role scope
        checks. Same gate pattern, broader coverage.
```

Retro reads the sprint journal, compound solutions, pattern report, and git metrics (`bin/sprint-metrics.sh` for commits, lines changed, cycle time per phase). It applies the same forcing questions to what was built, not what will be built. It doesn't start a new sprint. It's standalone reflection.

## Autopilot

Start with a rough idea and let the agent coordinate the work:

```
/nano-think --autopilot
```

`/nano-think` hands the completed brief to `/nano-feature` in the same session. It coordinates planning, implementation and verification. Opening a PR, merging or deploying still requires your approval.

```
/nano → build → /nano-review → /security → /qa → /ship
```

On Claude Code the phase gate enforces the pipeline at the hook layer: even if the agent judges a task as "simple" and tries to skip review or security, `git commit` is blocked until all phases have fresh artifacts. The hook stops the commit, no instructions involved. On agents that do not support pre-action hooks the same gate runs as a rule the agent reads; the gate is honest about the difference and `/nano-doctor` reports the actual level for your install.

**Autopilot continues after a complete brief, not after blind guessing.** `/nano-think --autopilot` always produces a brief first. If the brief has the required fields (`value_proposition`, `target_user`, `narrowest_wedge`, `key_risk`, `premise_validated`), `/nano-feature` starts with `/nano` without asking you to repeat the brief. If any required field is missing, `/nano-think` stops once and asks one focused question. It does not invent fields to keep moving.

If the premise is not validated yet, that is allowed as long as the brief says so explicitly. Nanostack will steer the sprint toward a probe instead of pretending the idea is proven.

Autopilot pauses when it needs your input. For example:
- `/nano-think` cannot fill the brief from context (asks one question, then continues)
- `/nano-review` finds blocking issues that need your decision
- `/security` finds critical or high vulnerabilities
- `/qa` tests fail
- A product question comes up the agent can't answer from context
- The loop guard detects 2+ phases with no repository changes (agent is stuck)

Between steps the agent shows status:
```
Autopilot: build complete. Running /nano-review...
Autopilot: review clean (5 findings, 0 blocking). Running /security...
Autopilot: security grade A. Running /qa...
Autopilot: qa passed (12 tests, 0 failed). Running /ship...
```

## Parallel sprints

Nanostack works well with one agent. It gets interesting with three running at once.

`/conductor` coordinates multiple sessions. Each agent claims a phase, executes it and the next agent picks up the artifact. Review, QA and security run in parallel because they all depend on build, not on each other.

```
/nano-think → /nano → build ─┬─ /nano-review (Agent A) ─┐
                             ├─ /security    (Agent B) ─┼─ /ship
                             └─ /qa          (Agent C) ─┘
```

No daemon. No message queue. Just `mkdir` for atomic locking, JSON for state, symlinks for artifact handoff.

`sprint.sh batch` reads each skill's `concurrency` metadata (read, write, exclusive) and outputs execution batches. Review, QA and security are all `read` and share the same dependency, so they batch together automatically.

### Coordination commands

`sprint.sh next` prints the first phase that is not done, has all dependencies met, and is not currently locked. An agent that just joined the sprint runs this to know what to claim, without parsing `status` JSON.

`sprint.sh unstuck <phase>` force-releases a stuck lock when its owner PID is dead, so a crashed agent does not block the sprint for the 1-hour grace period that auto-recovery uses. Refuses if the PID is alive; pass `--force` to override with a warning.

### Session resume

If the agent crashes mid-sprint, `session.sh resume` detects the last session state and `restore-context.sh` reads all completed phase checkpoints. The agent skips completed phases and restarts from where it left off. Each checkpoint is a compact summary (~50 tokens) with the key findings, files and decisions from that phase.

### Goal context

Pass a business objective when starting a sprint:

```bash
session.sh init development --goal "Pass SOC2 audit by July"
```

The goal propagates through the resolver to every phase. `/nano-think` uses it to frame scope decisions: "does this feature serve the goal, or is it a tangent?" `/nano-review` uses it to prioritize findings. `/security` uses it to weight compliance-related checks. The goal is optional; sprints work fine without one.

### Budget and circuit breaker

`budget.sh set --max-usd 15 --model opus-4` sets a cost limit for the sprint. At each phase transition, `budget.sh check` calculates spent vs budget. Warns at 80%. At 95%, the guard pipeline hard-blocks all non-allowlisted commands. Not a suggestion the model can ignore, a wall. The agent can still run `git status` and `ls` (to save work) but can't execute anything else. Override with `NANOSTACK_SKIP_BUDGET=1`.

`circuit.sh` tracks consecutive failures. After 3 failures on the same approach, the circuit opens and the agent must pivot or stop. Changing approach resets the counter.

## Guard

AI agents make mistakes. They run `rm -rf` when they mean `rm -r`, force push to main when they mean to push to a branch, pipe untrusted URLs to shell. `/guard` catches these before they execute.

### Six tiers

Inspired by [Claude Code auto mode](https://www.anthropic.com/engineering/claude-code-auto-mode), guard evaluates every Bash command through six tiers in this order. The order matters: the global gates run before the allowlist and in-project shortcuts, so a safe-listed or in-project command cannot skip them.

**Tier 1: Block rules.** Patterns for mass deletion, history destruction, database drops, production deploys, remote code execution, secret reads, security degradation and safety bypasses run first. A match exits 1 immediately, even if the command's binary is on the allowlist below. This ordering closes the bypass class where `find . -delete` or `cat .env` slipped past the allowlist because `find` and `cat` were safe-listed. Block rule definitions live in [`guard/rules.json`](guard/rules.json); query the live count with `jq '[.tiers.block.rules[].id] | length' guard/rules.json`.

**Tier 2: Phase-aware concurrency.** During read-only phases (review, security, qa), write operations are blocked so phases that run in parallel cannot mutate shared state. Detection covers more than the obvious utilities: output redirection, in-place editors (`sed -i`, `perl -i`), inline interpreter code (`python -c`, `node -e`, `sh -c`, `eval`), package-manager writes, and git index, worktree, or ref mutations. The agent reports findings instead of auto-fixing. Locked by `ci/e2e-read-phase-writes.sh`.

**Tier 3: Phase gate.** When a sprint is active, `git commit` and `git push` are blocked until review, security, and qa artifacts exist and are fresher than the latest code change. This prevents the agent from skipping pipeline phases on simple tasks. Bypass with `NANOSTACK_SKIP_GATE=1` for non-sprint commits.

**Tier 4: Budget gate.** When a sprint budget is set and 95%+ spent, all non-allowlisted commands are blocked. The agent can still run safe commands (`ls`, `git status`, `cat`) to save work, but cannot execute builds, tests, or deploys. Bypass with `NANOSTACK_SKIP_BUDGET=1`.

**Tier 5: Allowlist.** Only after the gates above clear do safe reads like `git status`, `ls`, `cat`, `jq` short-circuit the rest. They are read-only or otherwise side-effect-free for safe arguments. Running the allowlist after the global gates is what stops a safe-listed binary from skipping a read-only phase or the phase gate.

**Tier 6: In-project.** Operations that only touch files inside the current git repo pass through, after the gates have run. If the agent writes a bad file, you revert it. Version control is the safety net.

Plus a Tier 7 of warn rules for operations that need attention but not blocking. Warn rule definitions also live in `guard/rules.json`.

### Write and Edit are hooked too

`Write`, `Edit`, and `MultiEdit` go through their own PreToolUse hook (`guard/bin/check-write.sh`) that denies a narrow list of paths: secret files (`.env` and variants, `*.pem`, `*.key`, SSH keys, shell history), credential JSON basenames (`credentials.json`, `secrets.json`, `service-account*.json`, `firebase-adminsdk*.json`, `google-credentials*.json`, `aws-credentials*.json`, plus the same-stem variants with environment or region suffixes), and system or user-secret directories (`/etc`, `/var`, `/usr/bin`, `~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.gcp`, `~/.kube`). Safe templates (`.env.example`, `.env.sample`, `.env.template`, `credentials.example.json`, `service-account.template.json`, etc.) pass through so first-run onboarding does not fight the guard. Matching is case-insensitive and mirrors the read-side G-035 rule. Symlinks are resolved before matching so `mylink/config -> ~/.ssh/config` is treated as the resolved target. See [`SECURITY.md`](SECURITY.md) for the full denylist and the manual wire-up for installs that predate the hook.

### Deny-and-continue

When guard blocks a command, it doesn't just say "no." It suggests a safer alternative:

```
BLOCKED [G-007] Force push overwrites remote history
Category: history-destruction
Command: git push --force origin main

Safer alternative: git push --force-with-lease (safer, fails if remote changed)
```

The agent reads this and retries with the safer command. No manual intervention needed.

### Configurable rules

All rules live in [`guard/rules.json`](guard/rules.json). Each rule has an ID, regex pattern, category, description and (for block rules) a safer alternative. Add your own:

```json
{
  "id": "G-100",
  "pattern": "terraform destroy",
  "category": "infra-destruction",
  "description": "Destroy all Terraform-managed infrastructure",
  "alternative": "terraform plan -destroy first to review what would be removed"
}
```

### What enforces on which agent

Honest scope. Nanostack shares one skill catalog across agents. Invocation syntax and the **enforcement layer** (hooks that block commands before they run) depend on the host. The capability that ships for each host lives in [`adapters/`](adapters/) as a small JSON file; setup, doctor, and this table all read from those files. Levels follow the L0-L4 vocabulary documented in [`reference/host-adapter-schema.md`](reference/host-adapter-schema.md).

| Agent | Bash guard | Write/Edit guard | Phase gate | What this means |
|---|---|---|---|---|
| Claude Code | enforced (L3) | enforced (L3) | enforced (L3) | Block rules and the Write/Edit denylist run before every tool call. The user does not have to read the rules; the hook does. CI continuously verifies the hook still blocks. |
| Cursor | guided (L0) | guided (L0) | guided (L0) | Shared skill directory. Installation checked, editor discovery untested. |
| OpenAI Codex | guided (L0) | guided (L0) | guided (L0) | Skill folder under `~/.agents/skills/`; no hook integration today. |
| OpenCode | guided (L0) | guided (L0) | guided (L0) | Native skill folder; no hook integration today. |
| Gemini CLI | guided (L0) | guided (L0) | guided (L0) | Shared skill directory or an optional Gemini extension; no blocking hooks. |

When hooks are not available, the protection downgrades from "blocked at the system call" to "agent should know better." Run `/nano-doctor` after install on any agent to see the actual state, including any drift between what the adapter declares and what your install really wires. If you want hard enforcement, use Claude Code; if you accept agent-level discipline, the rest still ship the same workflow.

This gap is the single biggest known caveat in the framework. The roadmap is to add the same enforcement layer per agent as their tooling exposes the right hooks. Each adapter file carries a `last_verified` date and a verification source so users can tell which guarantees are CI-asserted today and which are manual.

## Install

### Using the CLI

The [quick start](#quick-start) uses [create-nanostack](https://www.npmjs.com/package/create-nanostack). npm may ask to download the CLI first. Nanostack then asks before installing or refreshing skills. With no arguments and input or output redirected, the CLI prints help instead.

```bash
npx create-nanostack doctor
```

`doctor` checks the installed files and links. Open a new session to check what your agent actually loaded. The examples use Claude Code's slash syntax. In Codex or a plugin, look for the same skill name with a prefix, such as `nanostack:nano-think`.

### Install from Git

Use Git instead of the CLI to choose a single client or install without Node.js:

```bash
git clone https://github.com/garagon/nanostack.git
cd nanostack
./setup --host auto
```

Replace `auto` with `claude`, `codex`, `cursor`, `opencode` or `gemini` for one client.

### Alternative: Gemini CLI

```bash
gemini extensions install https://github.com/garagon/nanostack --consent
```

### Updating an existing install

For a CLI installation, run `npx create-nanostack update`. For a manual Git installation, run `bin/upgrade.sh` from the Nanostack checkout. To refresh links for your saved clients, run `./setup --host configured` there. For a project-only install, run the updated checkout's `setup --local` from that project.

Setup replaces old short names only when they link to this checkout. It backs up unchanged aliases created by the previous installer and stops if it cannot verify a copy. Keep local edits before moving a conflicting folder. Saved sprint data stays in place.

### Rename skills

If another tool already uses a name, give the Nanostack skill an alias. Run this from your checkout to update your configured clients:

```bash
./setup --rename "nano-review=my-review,security=my-security"
```

Renames persist between updates. Other useful commands:

```bash
./setup --list           # show current skill names
./setup --rename reset   # restore original names
```

### Project setup

Optional for Claude Code. Run from the project only if you want Nanostack's hooks and permission rules. The example assumes a checkout under `~/.claude/skills/nanostack`.

```bash
~/.claude/skills/nanostack/bin/init-project.sh
```

This can modify `.claude/settings.json` and `.gitignore`. Inspect those changes before using the project. Run `/nano-doctor` to check the active configuration.

### Windows

Use WSL, or [Git for Windows](https://git-scm.com/downloads/win) with Bash and symbolic links enabled. The catalog uses symlinks. If Git checked them out as plain text files, install from a fresh clone inside WSL.

## Requirements

- macOS or Linux shell environment (Windows works with Git Bash or WSL)
- `bash`
- [`git`](https://git-scm.com/)
- [`jq`](https://jqlang.github.io/jq/) (`brew install jq`, `apt install jq`, or `choco install jq`)
- Node.js 18 or later with npm and npx for the CLI only
- One AI coding agent with a verified adapter: Claude Code, Cursor, OpenAI Codex, OpenCode, or Gemini CLI

Nanostack has no app runtime dependency and no build step. The scripts use standard local tools.

Nanostack works best with git but adapts automatically when there is no repo. With git, artifacts are stored relative to the git root, the phase gate verifies sprint compliance, scope drift compares planned files against `git diff`, and guard uses the repo boundary for in-project safety. Without git, Nanostack detects local mode and adapts the sprint: review checks files from the plan instead of a diff, ship opens the result instead of creating a PR, and all skills use plain language without git terminology.

## The Zen of Nanostack

```
Question the requirement before writing the code.
Delete what shouldn't exist.
If nobody would use a broken v1, the scope is wrong.
Narrow the scope, not the ambition.
Ship the version that ships today.
Fix it or ask. Never ignore it.
Security is not a tradeoff. It is a constraint.
The output should look better than what was asked for.
If the plan is hard to explain, the plan is wrong.
```

Full version in [`ZEN.md`](ZEN.md).

## Know-how

Most AI coding tools are stateless. Every session starts from zero. Nanostack builds knowledge as you work without extra commands.

### Every skill saves automatically

Every skill persists its output to `.nanostack/` after every run. You don't add flags. It just happens.

```
/nano-think     →  .nanostack/think/20260325-140000.json
/nano →  .nanostack/plan/20260325-143000.json
/nano-review    →  .nanostack/review/20260325-150000.json
/qa        →  .nanostack/qa/20260325-151500.json
/security  →  .nanostack/security/20260325-152000.json
/ship      →  .nanostack/ship/20260325-160000.json
```

A review artifact captures everything: findings, scope drift, conflicts resolved.

```json
{
  "phase": "review",
  "mode": "standard",
  "summary": { "blocking": 0, "should_fix": 2, "nitpicks": 1, "positive": 3 },
  "scope_drift": { "status": "drift_detected", "out_of_scope_files": ["src/unplanned.ts"] },
  "conflicts": [
    { "finding_id": "REV-005", "conflicts_with": "SEC-003",
      "tension": "complementary", "resolution": "structured error codes" }
  ]
}
```

Every artifact `bin/save-artifact.sh` writes carries a SHA-256 `integrity` field over the canonical JSON, so a downstream consumer can detect a tampered file. Strict consumers call `bin/find-artifact.sh --require-integrity` to also reject artifacts whose `.integrity` field is missing. The save path validates the structured shape per phase (see `bin/lib/artifact-schemas.sh`); the legacy `--from-session` form is for manual recovery only and skips that validation, so it is gated behind `NANOSTACK_ALLOW_LEGACY_ARTIFACT=1` and writes `schema_legacy: true` so downstream tools know the artifact was reconstructed instead of produced by the structured flow.

Full schema in [`reference/artifact-schema.md`](reference/artifact-schema.md). To disable auto-save, set `auto_save: false` in `.nanostack/config.json`.

### Skills read each other

Every skill starts with one call to `bin/resolve.sh`, a centralized context resolver. It loads upstream artifacts, past solutions, conflict precedents, diarizations and project config in one JSON blob. Each phase has its own routing table: `/nano-review` gets the plan artifact and solutions matched by file overlap with the current diff. `/security` gets the plan, review artifact (up to 30 days back) and conflict precedents. `/compound` gets all six phase artifacts.

The resolver also exposes trust state to the caller. `upstream_status` per phase reports `verified`, `integrity_missing`, `integrity_mismatch`, or `missing`, so a release gate can tell a tampered artifact apart from a never-saved one. Custom skills can declare a `phase_context` block in `.nanostack/config.json` to ask the resolver for `trust: strict` (rejects integrity-missing upstreams), a per-phase `max_age_days`, required vs optional upstreams, and tagged solution / diarization lookup. The applied context comes back in `routing` so consumers see what the resolver did, not just what they asked for.

`/nano-review` checks scope drift: did you touch files outside the plan? Did you skip files that were in it?

```
/nano     →  saves planned_files list
/nano-review   →  resolver loads plan, compares against git diff, reports:
              "drift_detected: src/unplanned.ts out of scope, tests/auth.test.ts missing"
```

`/security` detects conflicts with `/nano-review`. `/nano-review` says "add detail to error messages." `/security` says "don't expose internals." The resolution gets matched against [10 built-in precedents](reference/conflict-precedents.md) and recorded.

```
/nano-review   →  saves "REV-003: error messages too vague"
/security →  resolver loads review, detects conflict, resolves:
              "structured errors: code + generic msg to user, details to logs"
```

No flags needed. The resolver knows what each phase needs. If an artifact exists, the next skill reads it.

### Sprint journal on /ship

When you run `/ship` and the PR lands, it automatically generates a sprint journal:

```
/ship  →  saves PR data
       →  runs bin/sprint-journal.sh
       →  writes .nanostack/know-how/journal/2026-03-25-myproject.md
```

The journal reads every phase artifact from the sprint and writes one file with the full decision trail: what `/nano-think` reframed, what `/nano` scoped, what `/nano-review` found, how conflicts were resolved, what `/security` graded.

### Visual artifacts

Every phase artifact is JSON. JSON is what every skill reads, what trust verification hashes, what the sprint journal aggregates. That layer stays canonical.

On top of it, `bin/render-artifact.sh` renders core and registered custom phase artifacts, sprint journals, and custom stack DAGs as local HTML views so a human can inspect the same evidence in a browser:

```bash
bin/render-artifact.sh plan --latest             # render the latest plan
bin/render-artifact.sh review --latest           # review with severity counters
bin/render-artifact.sh security --latest         # OWASP / STRIDE breakdown
bin/render-artifact.sh license-audit --latest    # registered custom phase
bin/render-artifact.sh journal --today           # whole sprint timeline
bin/render-artifact.sh stack compliance-release  # custom workflow DAG
```

Output lands under `.nanostack/visual/` next to the JSON it came from. Every render writes a companion manifest that records source path, source integrity, render timestamp, and renderer version. Delete a generated HTML file at any time; the JSON is unchanged and the view can be regenerated from it.

The renderer is offline-only: every page ships its own CSS, the Content-Security-Policy header blocks external network, no fonts or scripts are loaded from a CDN. A `--strict` flag fails the render when any source artifact's SHA-256 integrity hash does not match (`integrity_mismatch`) or is missing (`integrity_missing`).

`--interactive` adds copy-only buttons to the `plan` and `review` views: copy as prompt, copy as Markdown, copy as JSON patch. The buttons use the local clipboard API only. No filesystem writes, no network calls, no form submission.

Visual artifacts are an optional inspection layer. Nothing depends on them: removing `.nanostack/visual/` does not change skill behavior or sprint state. The contract lives in `reference/visual-artifact-contract.md`.

### Knowledge compounding on /compound

After shipping, run `/compound` to document what you learned:

```
/compound  →  reads sprint artifacts
           →  identifies problems solved
           →  writes to .nanostack/know-how/solutions/bug/
           →  writes to .nanostack/know-how/solutions/pattern/
           →  writes to .nanostack/know-how/solutions/decision/
```

Next sprint, `/nano` automatically searches past solutions before planning. `/nano-review` checks if current code follows documented resolutions. Solutions that reference files no longer on disk are ranked lower automatically.

Solutions evolve over time. Each time `/compound` confirms a solution was applied, it increments `applied_count`, marks it `validated`, adjusts `confidence` (1-10 scale: +2 if it worked perfectly, -2 if it failed), and rewrites the compiled truth (Problem, Solution, Prevention) to reflect the current best understanding. The History section is append-only evidence of how that understanding evolved. Solutions are ranked by confidence, validation status, severity, and recency, so high-confidence proven solutions surface first.

Search manually:

```bash
bin/find-solution.sh "stripe webhook"        # by keyword
bin/find-solution.sh --type bug              # by type
bin/find-solution.sh --tag security          # by tag
bin/find-solution.sh --file src/api/webhooks # by file
```

### Failure capture

`/compound` captures what worked. Failures get captured too, automatically, without waiting for a successful ship.

```bash
bin/capture-failure.sh review "scope-drift.sh failed" "manual file comparison" "save plan artifact first"
```

Appends to `.nanostack/know-how/learnings/failures.jsonl`. Every skill can call this when something goes wrong: CLI errors, wrong approaches, project quirks. Next sprint, the same mistake is avoided. No `/compound` needed, no success needed. Just log and move on.

### Skill graduation

Solutions that prove themselves get promoted into skill files. When a solution has been applied 3+ times, is validated, and its referenced files still exist, `bin/graduate.sh` proposes inserting it as a permanent rule in the target skill's `## Graduated Rules` section.

```bash
bin/graduate.sh              # dry run: show candidates
bin/graduate.sh --apply      # insert rules into SKILL.md files
bin/graduate.sh --status     # show budget: how many rules per skill
bin/graduate.sh --prune      # detect stale rules (referenced files gone)
```

Bug solutions graduate into `/nano-review` (adversarial pass checklist). Pattern and decision solutions graduate into `/nano` (planning constraints). Security-tagged solutions graduate into `/security` (audit checklist). Each skill has a cap: review 10 rules, plan 8, security 8.

A graduated rule is a one-line check the skill applies every sprint without searching for solutions at runtime. The original solution is marked `graduated: true` but not deleted, so it retains the full history. If a graduated rule goes stale (source files deleted), `--prune` detects it.

```
Sprint 1:  /compound documents "webhook signature verification" bug
Sprint 2:  /compound updates it, applied_count: 2, validated: true
Sprint 3:  /compound updates it, applied_count: 3
           /compound runs graduate.sh, reports:
           "1 solution ready to graduate into security/SKILL.md"
You:       bin/graduate.sh --apply
           Rule is now baked into /security. No more runtime lookup.
```

### Diarization

When you revisit a module after weeks, context is scattered across artifacts, solutions and git history. `bin/gather-subject.sh` collects everything about a subject into one JSON blob for synthesis.

```bash
bin/gather-subject.sh src/api/webhooks/    # directory
bin/gather-subject.sh auth                 # keyword
bin/gather-subject.sh src/lib/errors.ts    # exact file
```

Output includes: matched files, git history, ownership (who contributed most), related solutions, related artifacts from past sprints, and any existing diarization. The model reads the gathered sources and produces a structured brief: what the module does, who owns it, what keeps breaking, what the docs say versus what the code actually does, and unresolved tensions between skills.

Diarizations are stored in `.nanostack/know-how/diarizations/` and surfaced by the resolver when changed files overlap with the subject. Skills decide whether to read one based on age and relevance.

### Analytics, token usage and patterns

```bash
bin/analytics.sh --tokens      # phase counts, security trends, token usage
bin/token-report.sh            # token consumption per session and subagent
bin/token-report.sh --all      # all projects with cost breakdown
bin/pattern-report.sh          # recurring issues, risk accuracy, phase bottlenecks
bin/graduate.sh --status       # graduation budget: rules per skill vs caps
bin/doctor.sh                  # know-how health: stale, unused, unvalidated solutions
bin/sprint-metrics.sh          # git stats + cycle time per phase (used by /nano-think --retro and /nano)
bin/about.sh                   # generate .nanostack/ABOUT.md (compact self-description for any agent)
bin/capture-learning.sh "..."  # append a learning to the knowledge base
```

`token-report.sh` reads Claude Code's session logs and breaks down where tokens go. Cache-aware pricing (reads at 10%, creation at 125%). Flags runaway sessions and heavy subagents. Requires Claude Code; skips silently on other agents.

`pattern-report.sh` detects patterns across sprints: which findings keep recurring, whether predicted risks materialized, which phases take the longest, and how often solutions get reused.

`doctor.sh` checks know-how health: solutions referencing deleted files (stale), solutions never applied after 60 days (unused), solutions unvalidated after 90 days. Scores 0-10, reports issues, and `--fix` auto-removes stale entries. Run it periodically to keep the knowledge base clean.

Every sprint lifecycle event is logged to `.nanostack/audit.log` (JSONL, append-only): session init, phase start/complete with duration, artifact saves, solution creation, graduation. When a sprint goes wrong, the audit trail shows exactly what happened and when.

### Discard a bad session

If a sprint went wrong (agent hallucinated findings, aborted halfway, bad data), discard it:

```bash
bin/discard-sprint.sh                     # discard all artifacts from today for this project
bin/discard-sprint.sh --phase review      # discard only review artifacts
bin/discard-sprint.sh --date 2026-03-24   # discard artifacts from a specific date
bin/discard-sprint.sh --dry-run           # show what would be deleted without deleting
```

This removes artifacts and the journal entry. Analytics recalculate on next run.

### The Obsidian vault

Open `.nanostack/know-how/` in Obsidian. Sprint journals link to conflict precedents. The dashboard links to journals. Graph view shows how sprints, conflicts and learnings connect over time.

## Build on nanostack

Use Nanostack as-is, or build your own workflow stack on top. Custom skills can compose into a domain workflow that gates `/ship`, and they inherit the same artifact store, resolver, sprint journal, analytics, conductor, and local vault that the built-in skills run on. No SaaS, no daemon, no build step.

### Single skill

Scaffold a skill from the template, validate it, restart your agent:

```bash
bin/create-skill.sh license-audit --concurrency read --depends-on build
bin/check-custom-skill.sh .nanostack/skills/license-audit
```

The framework guarantees that one skill inherits, all proven by `ci/e2e-custom-stack-flows.sh`:

- `save-artifact.sh license-audit` and `find-artifact.sh license-audit` accept the custom phase the same way they accept a core phase.
- `resolve.sh license-audit` returns `phase_kind: "custom"` with `upstream_artifacts` driven by the skill's `depends_on` (or by `phase_graph` in `.nanostack/config.json`).
- `sprint-journal.sh` emits a `## /license-audit` section with the skill's status, headline, and artifact path.
- `analytics.sh --json` adds the skill to `sprints.custom.license-audit` and counts it in `sprints.total`.
- `discard-sprint.sh --dry-run` lists the skill's artifacts alongside the core ones.
- `conductor/bin/sprint.sh start --phases <json>` accepts a graph that includes the custom phase; `conductor/bin/sprint.sh batch` reads `metadata.nanostack-concurrency` from `SKILL.md`.

### Workflow stack

A stack is multiple custom skills wired together with a `phase_graph` so the conductor knows the dependency order. The compliance-release example proves the framework: three custom phases (`/license-audit` + `/privacy-check` + `/release-readiness`) compose into a release decision before `/ship`. `ci/e2e-custom-stack-examples.sh` walks the full new-user journey on a real `/tmp` project (scaffold, validate, save, resolve, journal, analytics, discard, conductor scheduling) and runs in the opt-in E2E workflow. 15 cells, 51 assertions.

Copy the stack starting point:

```
examples/custom-stack-template/compliance-release/
```

The stack's [README](examples/custom-stack-template/compliance-release/README.md) walks through the install. The directory contract for any new stack is in [`reference/custom-stack-examples-technical-spec.md`](reference/custom-stack-examples-technical-spec.md); the framework contract those skills inherit is in [`reference/custom-stack-contract.md`](reference/custom-stack-contract.md).

A marketing team builds `/audience` and `/campaign`. A data team builds `/explore` and `/model`. A design team builds `/wireframe` and `/usability`. A compliance team builds `/license-audit`, `/privacy-check`, and `/release-readiness`. All compose with Nanostack's `/nano-think` for ideation, `/nano-review` for quality, and `/ship` for delivery.

Full walkthrough: [`EXTENDING.md`](EXTENDING.md).

## Privacy

Nanostack itself has no cloud service.

By default, sprint artifacts, plans, journals, and know-how are written locally under `.nanostack/`.

Nanostack itself stores sprint state, artifacts, and know-how locally. It does not send your code, prompts, project names, or file paths to a Nanostack server. Your AI agent provider may still process the context you give it. Use your agent provider's privacy settings and your own data policies for sensitive work.

`/nano-think` supports `local_only`, `private`, and `public` search modes, so sensitive ideas do not require public web search.

Telemetry is opt-in and limited to aggregate usage events. It is not required for the workflow. If you opt in, events go to the Cloudflare Worker documented in [`TELEMETRY.md`](TELEMETRY.md); the Worker source, schema, privacy invariants, and adversarial smoke tests all live in this repo.

Tiers: `off` (default), `anonymous`, `community`. Installs from v0.4 and earlier default to `off` and see no prompt. New installs see a one-time prompt on first skill run.

Change your tier at any time:

```sh
nanostack-config set telemetry off
nanostack-config set telemetry anonymous
nanostack-config set telemetry community
```

Run `bin/analytics.sh` to see your own usage: which skills you run, how often, in what mode. Reads local artifacts only.

## Troubleshooting

Quick fixes for the most common issues. For the full guide (Windows setup, proxy installs, stuck sprints, name conflicts, autopilot loops), see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

**Skills don't appear as slash commands.**
Restart your agent (Cursor and Codex need this; Claude Code does not). Re-run `./setup` if symlinks broke.

**`jq: command not found` when running scripts.**
Install jq: `brew install jq` (macOS) or `apt install jq` (Linux).

**Port in use when running /qa browser tests.**
Find it: `lsof -ti:3000`. Kill it: `kill $(lsof -ti:3000)`.

**`/conductor` claim fails with BLOCKED.**
Dependencies not finished. Run `conductor/bin/sprint.sh status` to check.

**Phase gate blocked my git commit.**
Complete `/nano-review`, `/security`, `/qa` for the active sprint, or bypass with `NANOSTACK_SKIP_GATE=1 git commit ...` for non-sprint commits.

**Skills seem outdated.**
Follow [Updating an existing install](#updating-an-existing-install), then restart your agent session.

## Uninstall

Run `./setup --list` from the checkout and inspect the links in `~/.claude/skills/` (Claude Code), `.claude/skills/` (project-only), or `~/.agents/skills/` (shared clients). Remove only links that point to this installation, including `nano-update.md` in the corresponding Claude commands directory. Removing shared links affects all clients using them.

For plugins or extensions, use the host's uninstall command. Review any project hooks in `.claude/settings.json` before deleting the checkout. Keep `.nanostack/` if you want your saved work.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, project structure and PR guidelines.

- [Bug reports](https://github.com/garagon/nanostack/issues/new?template=bug_report.yml)
- [Feature requests](https://github.com/garagon/nanostack/issues/new?template=feature_request.yml)
- Security vulnerabilities: [SECURITY.md](SECURITY.md)

## License

Apache 2.0
