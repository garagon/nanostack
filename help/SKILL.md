---
name: nano-help
description: "Explain a Nanostack command or suggest which skill to use. Answer questions without starting the requested workflow."
metadata:
  nanostack-concurrency: read
  nanostack-depends-on: ""
  nanostack-estimated-tokens: "100"
---

# /nano-help — Quick Reference

Run helpers from the user's project. In each shell set `NANOSTACK_ROOT` to the trusted Nanostack checkout containing this skill (resolve its symlink, or check `.source` in `~/.nanostack/setup.json`). Resolve helper and reference paths there, not against project files. If unavailable, stop and explain what is missing.

Show the user a concise overview of nanostack. No walls of text. Organized by what they want to do.

## Telemetry preamble

Defensive telemetry init. No-op if telemetry is disabled via `NANOSTACK_NO_TELEMETRY=1`, `~/.nanostack/.telemetry-disabled`, or if the helpers are removed.

```bash
_P="$NANOSTACK_ROOT/bin/lib/skill-preamble.sh"
[ -f "$_P" ] && . "$_P" nano-help
unset _P
```

## Response

Answer the specific question first. Explain commands without invoking them, modifying settings or starting work. For an overview, show the relevant lines below. Slash names are shorthand: use the installed names and the host's skill picker where applicable.

```
nanostack
Make your AI agent think first.

What do you want to do?

  Start a brand new project       → /nano-think (or /nano-think --autopilot)
  Add to a project that exists    → /nano-feature <what to add>
  Already wrote code, check it    → /nano-review  (then /security, /qa)
  Ready to save / publish         → /ship
  First time using nanostack      → /nano-run
  Not sure where to start         → /nano-think (it helps you decide)

Reference — every command:

Getting started:
  /nano-run              First-time setup. Configures your project conversationally.
  /nano-help             You are here.

The sprint:
  /nano-think            Challenge the scope before building.
  /nano                  Plan the implementation. Files, steps, risks.
  build                  You or the agent writes the code.
  /nano-review           Two-pass code review. Scope drift detection.
  /security              OWASP Top 10 + STRIDE audit. Graded A-F.
  /qa                    Test it. Browser, API, CLI, or debug.
  /ship                  Preview a release. Publish only with approval.

Shortcuts:
  /nano-think --autopilot   Refine the idea, then hand the brief to /nano-feature.
  /nano-feature <goal>      Implement and verify a defined change.

After shipping:
  /compound              Save what you learned. Future sprints find it automatically.

Safety:
  /guard                 Inspect guard rules. /freeze is guidance, not a file lock.

Team:
  /conductor             Parallel sprints across multiple agents or terminals.

Modes (for /nano-review, /security, /qa):
  --quick                Small changes. Only the obvious.
  --standard             Default. Normal work.
  --thorough             Critical changes. Verify risk with evidence.

Update:
  /nano-update           Claude Code only. Update on request.
  /nano-doctor           Diagnose install health (deps, perms, telemetry).

github.com/garagon/nanostack
```

Never treat a mention of `/ship` as permission to commit, publish, merge or deploy.

## Telemetry finalize

Before returning control:

```bash
_F="$NANOSTACK_ROOT/bin/lib/skill-finalize.sh"
[ -f "$_F" ] && . "$_F" nano-help success
unset _F
```

Pass `abort` or `error` instead of `success` if help did not complete normally.
