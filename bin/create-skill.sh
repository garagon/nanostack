#!/usr/bin/env bash
# create-skill.sh — Scaffold a custom nanostack skill.
#
# Usage:
#   bin/create-skill.sh <name> \
#     [--from <template-dir>] \
#     [--concurrency <read|write|exclusive>] \
#     [--depends-on <phase>]... \
#     [--register | --no-register]
#
# Defaults:
#   --from        examples/custom-skill-template/audit-licenses
#   --concurrency keeps the template's frontmatter value
#   --depends-on  empty list
#   --register    true (omits the registration step with --no-register)
#
# Output:
#   Creates .nanostack/skills/<name>/ with SKILL.md, agents/openai.yaml,
#   and the template's bin/ helpers. Substitutes the source skill name
#   with <name> inside SKILL.md and agents/openai.yaml. Adds <name> to
#   .custom_phases in .nanostack/config.json unless --no-register.
#
# Prints one next-step line on success.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
NANOSTACK_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# Resolve NANOSTACK_STORE the same way lifecycle scripts do, so a
# skill scaffolded from a git subdirectory or a no-git project lands
# where save-artifact / resolve / conductor will look for it.
. "$SCRIPT_DIR/lib/store-path.sh"
. "$SCRIPT_DIR/lib/phases.sh"

NAME="${1:-}"
if [ -z "$NAME" ] || [ "${NAME#--}" != "$NAME" ]; then
  echo "Usage: bin/create-skill.sh <name> [--from <dir>] [--concurrency <read|write|exclusive>] [--depends-on <phase>]... [--register | --no-register]" >&2
  exit 2
fi
shift

if ! [[ "$NAME" =~ $NANO_PHASE_NAME_RE ]] || [[ "$NAME" == *--* || "$NAME" == *- || ${#NAME} -gt 64 ]]; then
  echo "ERROR: skill name '$NAME' must match ^[a-z][a-z0-9-]*$ (max 64 characters, no trailing or repeated hyphens)" >&2
  exit 2
fi

# Reserved: cannot reuse a core phase name.
case " $NANO_CORE_PHASES_LIST " in
  *" $NAME "*)
    echo "ERROR: '$NAME' is a core phase; choose a different skill name" >&2
    exit 2
    ;;
esac

TEMPLATE="$NANOSTACK_ROOT/examples/custom-skill-template/audit-licenses"
CONCURRENCY=""
DEPS=""
REGISTER=true

while [ $# -gt 0 ]; do
  case "$1" in
    --from)
      TEMPLATE="$2"
      shift 2
      ;;
    --concurrency)
      case "$2" in
        read|write|exclusive) CONCURRENCY="$2" ;;
        *) echo "ERROR: --concurrency must be read|write|exclusive" >&2; exit 2 ;;
      esac
      shift 2
      ;;
    --depends-on)
      if ! [[ "$2" =~ $NANO_PHASE_NAME_RE ]]; then
        echo "ERROR: --depends-on '$2' must match ^[a-z][a-z0-9-]*$" >&2
        exit 2
      fi
      DEPS="${DEPS:+$DEPS }$2"
      shift 2
      ;;
    --register)    REGISTER=true; shift ;;
    --no-register) REGISTER=false; shift ;;
    *) echo "ERROR: unknown flag '$1'" >&2; exit 2 ;;
  esac
done

if [ ! -d "$TEMPLATE" ]; then
  echo "ERROR: template directory '$TEMPLATE' does not exist" >&2
  exit 2
fi
declaration="$TEMPLATE/SKILL.md"
[ -f "$declaration" ] || declaration="$TEMPLATE/SKILL.md.in"
if [ ! -f "$declaration" ]; then
  echo "ERROR: template '$TEMPLATE' has no SKILL.md or SKILL.md.in" >&2
  exit 2
fi

# A template can live in a directory with a different name. Use its
# declared identifier for both the skill name and the picker prompt.
TEMPLATE_NAME=$(nano_skill_field "$declaration" name) || TEMPLATE_NAME=""
if ! [[ "$TEMPLATE_NAME" =~ $NANO_PHASE_NAME_RE ]]; then
  echo "ERROR: template '$TEMPLATE' needs a valid skill name" >&2
  exit 2
fi

# Skills root inside the resolved store. Conductor's
# nano_phase_skill_path walks <store>/skills first, so a skill written
# here is picked up automatically by the same scripts that read it
# (save-artifact, resolve, conductor) regardless of cwd.
DEST_ROOT="$NANOSTACK_STORE/skills"
DEST="$DEST_ROOT/$NAME"
if [ -e "$DEST" ]; then
  echo "ERROR: $DEST already exists; remove it or pick a different name" >&2
  exit 2
fi
mkdir -p "$DEST_ROOT"
cp -R "$TEMPLATE" "$DEST"
# Bundled examples stay opt-in even when a host scans the whole checkout.
if [ ! -f "$DEST/SKILL.md" ]; then
  mv "$DEST/SKILL.md.in" "$DEST/SKILL.md"
fi

# Substitute the template's source name with the new one wherever the
# source name appears as a literal token. The template is curated to
# only use the name in safe locations (frontmatter `name:`, code
# fences, /commands), so a global replacement is safe.
if [ "$TEMPLATE_NAME" != "$NAME" ]; then
  for f in "$DEST/SKILL.md" "$DEST/agents/openai.yaml" "$DEST/README.md"; do
    [ -f "$f" ] || continue
    # Use a temp file to keep the rename atomic and avoid in-place
    # editing differences between BSD and GNU sed.
    sed "s|$TEMPLATE_NAME|$NAME|g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
fi

# Override only the declaration, never example YAML in the body. Preserve
# the template's dialect so older custom stacks can still be copied.
if [ -n "$CONCURRENCY$DEPS" ]; then
  awk -v mode="$CONCURRENCY" -v deps="$DEPS" '
    /^---[[:space:]]*$/ { marks++; print; next }
    marks == 1 {
      if (/^[^[:space:]#-]/) meta=($0 ~ /^metadata:[[:space:]]*$/)
      if (skip && /^[[:space:]]*-[[:space:]]+/) next
      skip=0
      if (mode && (/^concurrency:/ || (meta && /^ +nanostack-concurrency:/)))
        sub(/:.*/, ": " mode)
      if (deps && meta && /^ +nanostack-depends-on:/)
        sub(/:.*/, ": \"" deps "\"")
      if (deps && /^depends_on:/) {
        skip=1
        gsub(/ /, ", ", deps)
        $0="depends_on: [" deps "]"
      }
    }
    { print }
  ' "$DEST/SKILL.md" > "$DEST/SKILL.md.tmp"
  mv "$DEST/SKILL.md.tmp" "$DEST/SKILL.md"
fi

# Registration in <store>/config.json (idempotent). Same path
# lifecycle scripts read from, so a registration here is visible to
# every consumer (save-artifact, resolve, analytics, conductor).
CONFIG="$NANOSTACK_STORE/config.json"
if [ "$REGISTER" = true ]; then
  mkdir -p "$NANOSTACK_STORE"
  if [ -f "$CONFIG" ]; then
    jq --arg n "$NAME" '.custom_phases = ((.custom_phases // []) + [$n] | unique)' \
      "$CONFIG" > "$CONFIG.tmp" \
      && mv "$CONFIG.tmp" "$CONFIG"
  else
    jq -n --arg n "$NAME" '{custom_phases: [$n]}' > "$CONFIG"
  fi
fi

echo "Created skill at $DEST"
if [ "$REGISTER" = true ]; then
  echo "Registered phase '$NAME' in $CONFIG"
fi
echo
echo "Next:"
echo "  bin/check-custom-skill.sh $DEST"
echo "  To invoke it directly, add $DEST to your agent's skill directory."
