# Extending Nanostack

Add your own skills that plug into Nanostack's workflow. Your skills save artifacts, read what other skills produced, and compose with `/nano-think`, `/nano-review`, and `/ship`. Multiple skills can compose into a custom workflow stack that gates `/ship` on its own evidence.

## Two starting points

| If you want | Start here |
|---|---|
| One skill that reuses Nanostack's artifact store + resolver + journal + analytics + conductor | `examples/custom-skill-template/audit-licenses/` (single-skill template; `bin/create-skill.sh` scaffolds from it by default) |
| A multi-skill stack that composes into a release gate before `/ship` | `examples/custom-stack-template/compliance-release/` (license + privacy + release-readiness composer; reference shape for any new stack) |

> **Quickest way to start a single skill:**
>
> ```bash
> bin/create-skill.sh license-audit --concurrency read --depends-on build
> bin/check-custom-skill.sh .nanostack/skills/license-audit
> ```
>
> The first command copies the bundled template, activates `SKILL.md.in` as `SKILL.md`, and registers a custom phase. It writes to the same store path the lifecycle scripts read from (your repo root's `.nanostack/`, or `$HOME/.nanostack/` outside git), so the skill is visible whether you invoke the tool from the project root or a subdirectory. The second runs a check that covers `SKILL.md` frontmatter shape, the frontmatter `name:` matches the directory, `agents/openai.yaml` has the required discovery keys, the `display_name` is consistent with the skill, `bash -n` on helpers, registration in config, no leaked example paths, and a `save-artifact` + `find-artifact` round-trip. Registration makes the phase available to Nanostack. To call it as a skill, expose that directory to the client as well. See the [project example](examples/custom-skill-template/README.md#use-it-from-your-agent).
>
> To scaffold from a different template instead of the bundled default, pass `--from <template-dir>` (for example `bin/create-skill.sh my-skill --from path/to/template`).
>
> The contract those tools enforce lives in [`reference/custom-stack-contract.md`](reference/custom-stack-contract.md). The 15-cell end-to-end harness that proves the journey works (including subdir-scaffold and no-git scaffold paths) is at [`ci/e2e-custom-stack-flows.sh`](ci/e2e-custom-stack-flows.sh).

> **Quickest way to start a workflow stack:**
>
> Copy the compliance-release example, which scaffolds three skills (`license-audit` + `privacy-check` + `release-readiness`) and wires them into a `phase_graph` so the conductor schedules them between `build` and `ship`:
>
> ```bash
> cp -R examples/custom-stack-template/compliance-release ~/.local/stacks/compliance-release
> # Then follow the install commands in compliance-release/README.md.
> ```
>
> The stack manifest schema, the directory contract any new stack must satisfy, and the runtime guarantees the framework gives a stack are documented in [`reference/custom-stack-examples-technical-spec.md`](reference/custom-stack-examples-technical-spec.md). The 15-cell runtime end-to-end harness for the example stack is at [`ci/e2e-custom-stack-examples.sh`](ci/e2e-custom-stack-examples.sh) (51 assertions).
>
> **Routing the context your skill needs.** A custom skill can declare a `phase_context` block in `.nanostack/config.json` so the resolver loads what the skill actually needs: strict integrity trust, required vs optional upstreams, per-phase age windows, tagged solutions from `know-how/solutions`, and diarizations filtered by path or keyword. The full contract lives in [`reference/custom-stack-contract.md`](reference/custom-stack-contract.md) under "Custom routing contract". Custom skills without a `phase_context` entry keep the dependency-only behavior, so the feature is opt-in.

## Configure your stack

nanostack has opinionated defaults for new projects (Next.js, Supabase, Drizzle, etc.). You can override any of them with your own preferences.

### Auto-detect from your project

```bash
bin/init-stack.sh
```

Reads package.json, go.mod, requirements.txt and generates `.nanostack/stack.json` with your detected stack. If nothing is detected, creates a template to edit.

### Global preferences (all projects)

```bash
bin/init-stack.sh --global
```

Saves to `~/.nanostack/stack.json`. Applies to every project where you don't have a project-level config.

### Manual config

Create `.nanostack/stack.json` in your project:

```json
{
  "web": {
    "framework": "Django",
    "auth": "django-allauth",
    "database": "PostgreSQL",
    "orm": "Django ORM",
    "hosting": "Railway",
    "css": "Tailwind + daisyUI"
  }
}
```

Only include categories you want to override. Everything else uses nanostack defaults.

### Priority order

1. `.nanostack/stack.json` (project) - highest
2. `~/.nanostack/stack.json` (user)
3. `plan/references/stack-defaults.md` (nanostack defaults) - fallback

If the project already has dependencies (package.json, go.mod, etc.), /nano uses the existing stack regardless of any config.

## Advanced: skill anatomy by hand

Most skills should be scaffolded with `bin/create-skill.sh` (see [Two
starting points](#two-starting-points) above). It generates the SKILL.md,
registers the custom phase, writes the `agents/openai.yaml` discovery file,
places the skill in the right store path, and passes
`bin/check-custom-skill.sh`. This section walks the core pieces by hand
(SKILL.md plus phase registration) so you understand how a skill reads and
writes artifacts, using a `/deploy` skill that verifies a deploy after
`/ship` creates the PR. It is illustrative, not a complete skill: a
validated skill also needs the `agents/openai.yaml` file the scaffolder
writes, so use `bin/create-skill.sh` for anything you intend to ship.

Use `name` and `description` for discovery. Put workflow details in `metadata` as strings, using **phase IDs** like `review`, not public commands like `/nano-review`. The loader also reads older top-level `concurrency`, `depends_on` and `estimated_tokens` fields. Use one format per field.

### 1. Create the skill file

Custom skills live under the store's `skills/` directory (the scaffolder
puts them there automatically):

```bash
mkdir -p .nanostack/skills/deploy
```

Create `.nanostack/skills/deploy/SKILL.md`:

```yaml
---
name: deploy
description: Verify deployment health after shipping. Check response times and error rates.
metadata:
  nanostack-concurrency: read
  nanostack-depends-on: "ship"
  nanostack-estimated-tokens: "200"
---

# /deploy - Post-deploy verification

After /ship creates the PR and it gets merged, verify the deploy is healthy.

## Process

### 1. Read the ship artifact

Find what was shipped:

bin/find-artifact.sh ship 2

Extract: PR number, branch, deploy URL (if available).

### 2. Health check

Run basic verification against the local or staging endpoint (never production unless explicitly configured):

- Hit the main endpoint, confirm 200 status
- Check response time is under 500ms
- Look for error spikes in the last 5 minutes (if monitoring URL is available)

### 3. Report

Print a summary:

Deployed: PR #123
Endpoint: http://localhost:3000
Status: 200 OK (142ms)
Errors: none detected

If anything fails, suggest rollback steps.

## Save Artifact

bin/save-artifact.sh deploy '<json with phase, summary including pr_number, endpoint, status_code, response_ms, errors>'

## Next Step

> Deploy verified. If issues appear later, run /deploy again to recheck.
```

### 2. Register the custom phase

So artifacts can be saved, add your phase to the project config:

```bash
# Create or update .nanostack/config.json in your project
cat > .nanostack/config.json << 'EOF'
{
  "custom_phases": ["deploy"]
}
EOF
```

### 3. Use it

```
You:    /ship
Agent:  PR #42 created. CI passed.

You:    /deploy
Agent:  Reading ship artifact... PR #42, branch feat/new-feature.
        Checking http://localhost:3000...
        Status: 200 OK (142ms). No errors detected.
        Deploy healthy.
```

That's it. Your skill reads what /ship produced and acts on it. The artifact it saves can be read by future skills or included in the sprint journal.

## How it works

### Artifacts

Every skill saves a JSON file to `.nanostack/<phase>/<timestamp>.json`. This is how skills communicate:

```
/nano-think  saves →  .nanostack/think/20260329-140000.json
/nano   saves →  .nanostack/plan/20260329-143000.json
/nano-review saves →  .nanostack/review/20260329-150000.json
/deploy saves →  .nanostack/deploy/20260329-160000.json  ← your custom skill
```

### Reading other skills

Use `bin/find-artifact.sh` to read what another skill produced:

```bash
# Find the most recent ship artifact (max 2 days old)
bin/find-artifact.sh ship 2

# Find the most recent review artifact (max 30 days old)
bin/find-artifact.sh review 30
```

Returns the file path. Read it with `jq`:

```bash
ARTIFACT=$(bin/find-artifact.sh ship 2)
PR_NUMBER=$(jq -r '.summary.pr_number' "$ARTIFACT")
```

### Saving artifacts

Use `bin/save-artifact.sh` to persist your skill's output:

```bash
bin/save-artifact.sh deploy '{"phase":"deploy","summary":{"pr_number":42,"status":"healthy","response_ms":142}}'
```

The script automatically adds: timestamp, project path, git branch.

### The flow

```
Your skill reads artifacts    →    Does its work    →    Saves its own artifact
     (find-artifact.sh)                                    (save-artifact.sh)
```

Any skill can read any other skill's artifact. This is how nanostack skills cross-reference: /nano-review reads /security findings, /security reads /nano-review findings. Your skills work the same way.

## Composing with nanostack

Your skills don't replace nanostack's workflow. They extend it. Common patterns:

### Before the sprint

Your skill runs before /nano-think to gather context:

```
/research-market → /nano-think → /nano → build → /nano-review → /ship
```

Example: a `/research-market` skill that pulls competitor data. /nano-think reads the research artifact to make better scope decisions.

### During the sprint

Your skill slots into the middle:

```
/nano-think → /nano → build → /nano-review → /your-skill → /ship
```

Example: a `/compliance` skill that checks regulatory requirements after review but before shipping.

### After the sprint

Your skill runs after /ship:

```
/nano-think → /nano → build → /nano-review → /ship → /deploy → /monitor
```

Example: the /deploy skill above, or a `/monitor` skill that watches error rates for 24 hours.

### Parallel with nanostack

Your skill runs alongside /nano-review, /qa and /security:

```
/nano-think → /nano → build ─┬─ /nano-review
                        ├─ /qa
                        ├─ /security
                        └─ /your-skill   ← runs in parallel
                        └─ /ship
```

Example: a `/performance` skill that runs load tests while review and security run their checks.

## Examples by domain

### Marketing

```
marketing/
  audience/SKILL.md       → research target audience
  content-plan/SKILL.md   → plan content calendar
  campaign/SKILL.md       → design campaign structure
```

Config: `{"custom_phases": ["audience", "content-plan", "campaign"]}`

Workflow: `/nano-think → /audience → /content-plan → /nano → build → /nano-review → /ship`

/audience saves audience research. /content-plan reads it and creates a content calendar. /nano plans the implementation. Standard nanostack skills handle the rest.

### DevOps

```
devops/
  deploy/SKILL.md         → post-deploy verification
  monitor/SKILL.md        → watch error rates after deploy
  rollback/SKILL.md       → automated rollback on failure
```

Config: `{"custom_phases": ["deploy", "monitor", "rollback"]}`

Workflow: `/ship → /deploy → /monitor`

/deploy reads the ship artifact, checks endpoint health. /monitor watches for 24 hours. /rollback triggers if error rates spike.

### Data Science

```
data/
  explore/SKILL.md        → EDA and data profiling
  hypothesis/SKILL.md     → form and test hypotheses
  model/SKILL.md          → train and evaluate models
  validate/SKILL.md       → statistical validation
```

Config: `{"custom_phases": ["explore", "hypothesis", "model", "validate"]}`

Workflow: `/nano-think → /explore → /hypothesis → /model → /validate → /nano-review → /ship`

Each skill saves its findings. /validate reads what /model produced and runs statistical tests. /nano-review checks the code quality of the pipeline.

### Design

```
design/
  research/SKILL.md       → user research and personas
  wireframe/SKILL.md      → low-fi wireframes
  prototype/SKILL.md      → interactive prototypes
  usability/SKILL.md      → usability testing
```

Config: `{"custom_phases": ["research", "wireframe", "prototype", "usability"]}`

Workflow: `/nano-think → /research → /wireframe → /prototype → /usability → /nano → build → /nano-review → /ship`

/nano-think challenges the design brief. /research produces user personas. Each subsequent skill reads the previous one's artifact.

## SKILL.md format

Every skill needs a `SKILL.md` with this structure:

```yaml
---
name: my-skill
description: One line. When to use it. Triggers on /my-skill.
---

# /my-skill - Short title

What this skill does in one paragraph.

## Process

### 1. First step
What to do.

### 2. Second step
What to do next.

## Save Artifact

bin/save-artifact.sh my-skill '<json>'

## Next Step

> What to run next.
```

The `name` field is the slash command. The `description` is what the agent reads to decide when to trigger the skill.

## API Reference

### bin/save-artifact.sh

```bash
bin/save-artifact.sh <phase> '<json>'
```

Saves to `.nanostack/<phase>/<timestamp>.json`. Validates JSON, checks phase is registered (core or custom). Adds timestamp, project, branch automatically.

### bin/find-artifact.sh

```bash
bin/find-artifact.sh <phase> [max-age-days]
```

Returns path to the most recent artifact for the phase. Default max age: 30 days. Exits 1 if not found.

### bin/sprint-journal.sh

```bash
bin/sprint-journal.sh
```

Reads all phase artifacts from today and writes a journal entry to `.nanostack/know-how/journal/`. Works with custom phases.

### bin/analytics.sh

```bash
bin/analytics.sh [--month YYYY-MM] [--json] [--obsidian]
```

Usage stats from all artifacts including custom phases.

### bin/capture-learning.sh

```bash
bin/capture-learning.sh "what you learned"
```

Appends to `.nanostack/know-how/learnings/ongoing.md`.

### bin/discard-sprint.sh

```bash
bin/discard-sprint.sh [--phase <name>] [--date YYYY-MM-DD] [--dry-run]
```

Removes artifacts from a bad session. Works with custom phases.

### .nanostack/config.json

```json
{
  "custom_phases": ["deploy", "monitor", "rollback"]
}
```

Register custom phases so `save-artifact.sh` accepts them. Without this, only the 6 core phases are accepted (think, plan, review, security, qa, ship).

## Contributing: running the checks

The CI suites are inventoried in [`ci/harnesses.json`](ci/harnesses.json)
and run through one local runner. The full local gauntlet is:

```bash
ci/run-harness.sh --all          # run every registered suite
ci/run-harness.sh --list         # see what exists
ci/run-harness.sh --suite artifact-trust   # run one suite
ci/run-harness.sh --tier pr      # just the always-on PR checks
```

`ci/check-harness-manifest.sh` keeps the inventory honest: it fails if a
suite is unregistered, a path is missing, or a workflow job no longer runs
the suite it claims. The heavier end-to-end suites are opt-in (they run via
`workflow_dispatch`, not on every PR).
