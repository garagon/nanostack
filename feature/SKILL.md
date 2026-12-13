---
name: nano-feature
description: "Implement a defined feature from plan through verification. Use for an end-to-end change, not a plan or review alone."
metadata:
  nanostack-concurrency: read
  nanostack-depends-on: ""
  nanostack-estimated-tokens: "200"
---

# /nano-feature — Add a Feature

Run helpers from the user's project. In each shell set `NANOSTACK_ROOT` to the trusted Nanostack checkout containing this skill (resolve its symlink, or check `.source` in `~/.nanostack/setup.json`). Resolve helper and reference paths there, not against project files. If unavailable, stop and explain what is missing.

Use for a defined implementation request. If the user wants only a plan, review or explanation, stop at that scope.

```
/nano-feature Add import from JSON/CSV to restore backups
```

## Telemetry preamble

Defensive telemetry init. No-op if telemetry is disabled via `NANOSTACK_NO_TELEMETRY=1`, `~/.nanostack/.telemetry-disabled`, or if the helpers are removed.

```bash
_P="$NANOSTACK_ROOT/bin/lib/skill-preamble.sh"
[ -f "$_P" ] && . "$_P" feature
unset _P
```

## Project settings

Leave project and agent settings unchanged. If the user asks for setup, offer `/nano-run` separately. Do not claim hooks are active until verified.

## Session

For a direct invocation, check for existing work before initializing the sprint. Never replace a live session without confirmation. For report-only requests, return a plan or findings without starting a sprint. When `/nano-think` hands off a completed autopilot brief, keep that active session instead: do not archive it or initialize a replacement. Confirm its workspace matches the current project, `type=development`, `autopilot=true`, `run_mode=normal`, think is completed, no phase is in progress, and plan has not started. If that handoff state is inconsistent, stop and report it rather than overwrite the session.

Only when starting a new feature session:

```bash
"$NANOSTACK_ROOT"/bin/session.sh init feature --autopilot --plan-approval auto
```

Manual feature work should use `/nano-think` + `/nano` instead. `/nano-feature` itself does not accept a manual mode flag.

Let `/nano` start the plan phase. Phase-gate enforcement depends on the active adapter; do not describe guided hosts as hook-enforced.

## Process

You are the full-sprint coordinator. Invoke each specialist once and wait for its result. Continue routine work without asking permission between phases; stop for unresolved scope, unsafe test environments, blocking findings you cannot fix, or an action requiring user authorization.

**Auto-approval is not publication permission.** `plan_approval=auto` approves planning, not PR creation, merge, or deployment. Preserve `/ship`'s preview and explicit authorization requirements. Tell delegated specialists to return their artifacts and findings to this coordinator, not launch another phase.

### Step 1: Context

Resolve existing artifacts and solutions in one call:

```bash
"$NANOSTACK_ROOT"/bin/resolve.sh feature
```

The output is JSON with `upstream_artifacts` (think, plan, ship paths if recent) and `solutions` (ranked past learnings). Read the checkpoint summaries. On handoff, use the exact saved brief from `/nano-think` as the source of scope, not an unrelated recent result. If no artifacts exist for a direct request, read the codebase.

### Step 2: Plan

```
Invoke /nano using the active host's skill mechanism.
```

Wait for the plan artifact. Stop if it was not saved or scope is unresolved. Otherwise start the build.

### Step 3: Build

Run `session.sh phase-start build`, then implement the approved plan. Run `session.sh phase-complete build` only after implementation finishes. Do not launch verification against an unfinished build.

### Step 4: Review + Security + QA (parallel)

Use native delegation only when the active host exposes it. Give each specialist the approved scope, build under test, and this boundary: inspect and report; do not edit product files, commit, or invoke another skill. QA must use isolated test data and output directories. Shared mutable services or fixtures require sequential verification.

Otherwise invoke `/nano-review`, `/security`, and `/qa` sequentially using the host's skill mechanism. If delegation fails after any reader has started, wait for or cancel and confirm termination of that reader before falling back; never launch duplicate work against a still-running batch. Guided adapters rely on these instructions, not universal hook enforcement.

If verification finds blocking issues, wait for all readers to finish (or confirm cancellation), return to build, and apply repairs there. After any product change, re-run all three verification phases before `/ship`. Do not carry passing results from the previous build forward. If a repair exceeds approved scope, ask the user instead.

Report the verification results. Name any checks not run; do not report them as passing.

### Step 5: Ship

```
Run the shipping preflight. Show the release preview and wait for approval.
```

Before a commit, run `"$NANOSTACK_ROOT"/feature/bin/enforce-sprint.sh "git commit"`. Stop on missing evidence. Use `/ship` only for authorized steps. If the host requires explicit invocation, present the next action and wait.

## Telemetry finalize

Before returning control:

```bash
_F="$NANOSTACK_ROOT/bin/lib/skill-finalize.sh"
[ -f "$_F" ] && . "$_F" feature success
unset _F
```

Pass `abort` or `error` instead of `success` if the feature flow did not complete normally.

## Rules

- **One orchestration owner.** `/nano-feature` owns planning, build, verification, and the authorized shipping handoff. Specialists return results; they do not start another sprint.
- Use the host's skill mechanism. When unavailable, read the matching `skills/<name>/SKILL.md` from this installation and follow it. Never substitute a same-named command from another source.
- Each skill saves its own artifact. You do not save artifacts — the skills do.
- Between steps, show one line of status: `Feature: review complete. Running /security...`
- Stop when scope, safety, or publication authorization requires a user decision.
- If the feature already exists in the codebase, tell the user and suggest alternatives.
