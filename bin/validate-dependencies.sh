#!/usr/bin/env bash
# validate-dependencies.sh — Check that upstream phase artifacts exist before starting a phase
# Usage: validate-dependencies.sh <phase>
# Reads depends_on from the skill's SKILL.md frontmatter and verifies each dependency
# has a completed artifact for the current project.
# Exit 0 = all deps met. Exit 1 = missing dependencies (lists them).
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
NANOSTACK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/store-path.sh"

PHASE="${1:?Usage: validate-dependencies.sh <phase>}"

. "$SCRIPT_DIR/lib/phases.sh"
if [ "$PHASE" = build ]; then echo "OK"; exit 0; fi
SKILL_DIR=$(nano_phase_skill_path "$PHASE") || SKILL_DIR=""
DEPS=""
if [ -n "$SKILL_DIR" ]; then
  DEPS=$(nano_skill_field "$SKILL_DIR/SKILL.md" depends_on) || DEPS=""
fi

MISSING=""
FOUND=0

for dep in $DEPS; do
  if "$SCRIPT_DIR/find-artifact.sh" "$dep" 2 >/dev/null 2>&1; then
    FOUND=$((FOUND + 1))
  else
    MISSING="${MISSING:+$MISSING, }$dep"
  fi
done

if [ -n "$MISSING" ]; then
  echo "MISSING: $MISSING" >&2
  exit 1
fi

echo "OK"
