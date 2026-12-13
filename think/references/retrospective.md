# Retrospective

If the user said `/nano-think --retro` or `/nano-think retro` or "retrospective", run the retrospective process instead of the normal diagnostic. **Do not initialize a new session.** Retro looks backward at what was shipped, not forward at what to build.

### Retro Process

**1. Gather sprint data:**

```bash
"$NANOSTACK_ROOT"/bin/resolve.sh compound
"$NANOSTACK_ROOT"/bin/pattern-report.sh --json
```

Also read the most recent sprint journal if one exists:

```bash
. "$NANOSTACK_ROOT/bin/lib/store-path.sh"
ls -t "$NANOSTACK_STORE"/know-how/journal/*.md 2>/dev/null | head -1
```

If no sprint data exists (no artifacts, no journal, no sessions), tell the user: "No sprint data found. Run a sprint first, then come back with `/nano-think --retro`." Stop here.

**1b. Gather git metrics:**

```bash
"$NANOSTACK_ROOT"/bin/sprint-metrics.sh
```

The output is JSON with `git` (commits, lines added/removed, files changed) and `cycle_time` (total seconds, slowest phase, per-phase durations). Use these numbers in your diagnostic. Lines changed gives scale. Phase durations reveal bottlenecks. Commit frequency shows velocity.

**2. Retro diagnostic — four questions:**

Apply the same rigor as the forward-looking diagnostic, but to what was shipped:

| # | Question | What to read |
|---|----------|-------------|
| 1 | **Did we solve the right problem?** Re-read the think artifact's value proposition. Does the shipped code actually address it, or did scope drift change the product? | Think artifact + ship artifact |
| 2 | **What surprised us?** Which review/security/qa findings were unexpected? Which risks materialized? Did cycle time or lines changed deviate from what the plan estimated? | Review + security + qa artifacts, pattern-report risk accuracy, git metrics |
| 3 | **What's recurring?** Are the same findings showing up across sprints? If pattern-report shows a tag appearing 3+ times, that's a systemic issue, not a one-off. | pattern-report.sh recurring findings |
| 4 | **What should the next sprint be?** Based on what was shipped, what was deferred, and what broke — what's the highest-value next thing? | Out-of-scope from plan, unresolved findings, deferred risks |

**3. Retro output:**

```
## Sprint Retro

**Sprint:** <session ID or date>
**Shipped:** <what was built, one sentence>
**Scale:** <N commits, N lines changed, N files touched>
**Cycle time:** <total duration, slowest phase and why>

**Right problem?** <yes/no — and why>
**Surprises:** <unexpected findings or outcomes>
**Recurring patterns:** <systemic issues from pattern-report>
**Recommendation:** The next sprint should be: <specific, actionable>
```

Save the retro as a brief:

```bash
. "$NANOSTACK_ROOT/bin/lib/store-path.sh"
mkdir -p "$NANOSTACK_STORE"/know-how/briefs
```

Write to `$NANOSTACK_STORE/know-how/briefs/YYYY-MM-DD-retro.md` with the retro output above.

**Do not continue to /nano.** Retro is a standalone reflection, not a sprint kickoff. If the user wants to act on the recommendation, they start a new `/nano-think` or `/nano-think --autopilot` with the suggested next sprint.

**End of retro mode.** The sections below are for the normal forward-looking /nano-think process.

---
