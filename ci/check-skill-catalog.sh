#!/usr/bin/env bash
# Exercise the public catalog, not just the internal phase directories.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd -P)
source ci/lib/harness.sh
source bin/lib/phases.sh
nh_init skill-catalog nano-catalog
nh_require_cmd ruby jq git
export HOME="$NH_TMP/home" NANOSTACK_NO_TELEMETRY=1
unset NANOSTACK_STORE NANOSTACK_HOST CLAUDECODE CODEX_THREAD_ID CURSOR_AGENT GEMINI_CLI OPENCODE

# YAML is a CI-only cross-check. The runtime deliberately needs no YAML package.
ruby -ryaml <<'RUBY'
def check(ok, problem)
  abort problem unless ok
end

catalog = Dir.glob("skills/*")
rows = File.read("AGENTS.md").scan(/^\| ([a-z][a-z0-9-]*) +\| \x60([a-z][a-z0-9-]*)\/\x60 \|/)
check(rows.length == 13 && rows.map(&:first).sort == catalog.map { |p| File.basename(p) }.sort,
      "AGENTS.md and the 13 public skill directories disagree")
rows.each do |name, target|
  check(File.realpath("skills/#{name}") == File.realpath(target), "Wrong public link: #{name}")
end
check(Dir.glob("examples/**/SKILL.md").empty?, "Keep example skills opt-in; use SKILL.md.in")
files = catalog.map { |d| "#{d}/SKILL.md" } + Dir.glob("examples/**/SKILL.md.in")
files.each do |file|
  dir = File.dirname(file)
  name = File.basename(dir)
  header = File.read(file)[/\A---\n(.*?)\n---\n/m, 1]
  check(header, "#{file}: unclosed frontmatter")
  spec = YAML.safe_load(header)
  check(spec.keys.sort == %w[description metadata name], "#{file}: unexpected top-level fields")
  check(spec["name"] == name && name.length <= 64 && name.match?(/\A[a-z0-9]+(-[a-z0-9]+)*\z/),
        "#{file}: name must match its public directory")
  check(spec["description"].is_a?(String) && spec["description"].strip.size.between?(1, 1024),
        "#{file}: provide a trigger description")
  meta = spec["metadata"]
  check(meta.is_a?(Hash) && meta.values.all? { |v| v.is_a?(String) }, "#{file}: metadata must use strings")
  %w[concurrency depends-on estimated-tokens].each do |field|
    check(meta.key?("nanostack-#{field}"), "#{file}: missing metadata.nanostack-#{field}")
  end
  config = YAML.safe_load(File.read("#{dir}/agents/openai.yaml"))
  ui = config.fetch("interface")
  check(ui.fetch("display_name") == name, "#{file}: picker must show the public name") if file.start_with?("skills/")
  check(!ui.fetch("display_name").empty? && ui.fetch("short_description").size.between?(25,64) &&
        ui.fetch("default_prompt").include?("$#{name} "), "#{file}: invalid picker metadata")
  check(config.dig("policy", "allow_implicit_invocation") == false, "ship must be explicit") if name == "ship"
end
RUBY
nh_pass "portable declarations, picker metadata and opt-in examples"

for file in skills/*/SKILL.md; do
  for key in concurrency depends_on estimated_tokens; do
    nano_skill_field "$file" "$key" >/dev/null || { echo "Unreadable $key in $file" >&2; exit 1; }
  done
done
nh_pass "workflow runtime reads all skill metadata"

claude="$HOME/.claude/skills"
mkdir -p "$claude/think" "$HOME/.codex/skills"
printf 'other skill\n' > "$claude/think/SKILL.md"
ln -s "$ROOT/feature" "$claude/feature"
ln -s "$ROOT/review" "$claude/review"
ln -s "$ROOT/review" "$HOME/.codex/skills/nanostack-review"
./setup --host claude >/dev/null
./setup --host claude >/dev/null
nh_assert_eq "preserve unrelated command" "other skill" "$(cat "$claude/think/SKILL.md")"
nh_assert_false "retire old feature link" test -L "$claude/feature"
nh_assert_false "retire old review link" test -L "$claude/review"
nh_assert_false "Claude-only does not install shared skills" test -e "$HOME/.agents/skills"

check_links() {
  local dest="$1" src
  for src in "$ROOT"/skills/*; do
    [ "$dest/${src##*/}" -ef "$src" ] || return 1
  done
}
nh_assert_true "Claude catalog" check_links "$claude"
for host in codex cursor gemini opencode; do
  (
    export HOME="$NH_TMP/$host"
    ./setup --host "$host" >/dev/null
    ./setup --host configured >/dev/null
    ./setup >/dev/null
    ./setup --rename nano-review=team-review >/dev/null
    [ -f "$HOME/.agents/skills/team-review/SKILL.md" ]
    [ ! -L "$HOME/.agents/skills/nano-review" ]
    ./setup --rename reset >/dev/null
    [ ! -L "$HOME/.agents/skills/team-review" ]
    check_links "$HOME/.agents/skills"
    jq -e --arg host "$host" '.agents == [$host]' "$HOME/.nanostack/setup.json" >/dev/null
    [ ! -e "$HOME/.claude" ]
  )
  nh_pass "$host: install, refresh and reset aliases without opting into Claude"
done
./setup --host codex >/dev/null
nh_assert_false "no duplicate legacy Codex link" test -L "$HOME/.codex/skills/nanostack-review"
./setup --host claude --rename 'review=team-review' >/dev/null
./setup >/dev/null
nh_assert_file_contains "alias declaration" "$claude/team-review/SKILL.md" 'name: team-review'
nh_assert_file_contains "alias label" "$claude/team-review/agents/openai.yaml" 'display_name: "team-review"'
nh_assert_file_contains "alias prompt" "$claude/team-review/agents/openai.yaml" 'Use $team-review '
./setup --rename reset >/dev/null
nh_assert_false "reset removes only owned alias" test -L "$claude/team-review"
nh_assert_true "reset restores the catalog" check_links "$claude"

# The old installer copied a renamed SKILL.md next to symlinks into the
# checkout. Reproduce the previously documented review=nano-review upgrade.
(
  export HOME="$NH_TMP/previous install"
  checkout="$HOME/.claude/skills/nanostack"
  alias_dir="$HOME/.claude/skills/nano-review"
  mkdir -p "$checkout/review/bin" "$checkout/skills" "$alias_dir" "$HOME/.nanostack"
  cd "$checkout"
  checkout=$(pwd -P)
  git init -q
  printf '%s\n' '---' 'name: review' '---' 'previous instructions' > review/SKILL.md
  git add review/SKILL.md
  git -c user.name=Test -c user.email=test@example.invalid commit -qm previous
  jq -n --arg src "$checkout" --arg rev "$(git rev-parse --short HEAD)" \
    '{agents:["claude"], source:$src, version:$rev, renames:{review:"nano-review"}}' > "$HOME/.nanostack/setup.json"
  sed 's/name: review/name: nano-review/' review/SKILL.md > "$alias_dir/SKILL.md"
  ln -s "$checkout/review/bin" "$alias_dir/bin"
  ln -s ../review skills/nano-review
  cp "$ROOT/setup" .
  cp "$ROOT/review/SKILL.md" review/SKILL.md
  cp "$alias_dir/SKILL.md" "$HOME/original"
  printf 'custom content\n' >> "$alias_dir/SKILL.md"
  if ./setup --host configured >/dev/null 2>&1; then exit 1; fi
  grep -q 'custom content' "$alias_dir/SKILL.md"
  cp "$HOME/original" "$alias_dir/SKILL.md"
  touch "$alias_dir/.local"
  if ./setup --host configured >/dev/null 2>&1; then exit 1; fi
  mv "$alias_dir/.local" "$HOME/.local"
  ./setup --host configured >/dev/null
  [ "$alias_dir" -ef "$checkout/review" ]
  cmp -s "$HOME/original" "$HOME"/.nanostack/previous-alias.*/nano-review/SKILL.md
  ./setup --host configured >/dev/null
)
nh_pass "upgrade an intact legacy alias with a backup, never move local edits"

cp "$HOME/.nanostack/setup.json" "$NH_TMP/global.json"
mkdir -p "$NH_TMP/project with spaces/.claude/skills/nano-feature"
cd "$NH_TMP/project with spaces"
nh_assert_exit "stop on an occupied public name" 1 "$ROOT/setup" --local
nh_assert_true "preserve other provider directory" test -d .claude/skills/nano-feature
"$ROOT/setup" --local --rename nano-feature=team-feature >/dev/null
nh_assert_true "project-local alias" test -f .claude/skills/team-feature/SKILL.md
nh_assert_true "global setup unchanged" cmp -s "$NH_TMP/global.json" "$HOME/.nanostack/setup.json"
nh_assert_jq_file "local rename persisted" .nanostack/setup.json '.local_install and .renames["nano-feature"] == "team-feature"'

legacy="$NH_TMP/legacy.md"
printf '%s\n' '---' 'concurrency: read' 'depends_on:' '  - plan' '  - build' '---' > "$legacy"
nh_assert_eq "legacy concurrency" read "$(nano_skill_field "$legacy" concurrency)"
nh_assert_eq "legacy block list" "plan build" "$(nano_skill_field "$legacy" depends_on)"
printf '%s\n' '---' 'depends_on: [plan, build]' '---' > "$legacy"
nh_assert_eq "legacy inline list" "plan build" "$(nano_skill_field "$legacy" depends_on)"
printf '%s\n' '---' 'metadata:' '  nanostack-concurrency: read' > "$legacy"
nh_assert_exit "unclosed metadata is not a declaration" 1 nano_skill_field "$legacy" concurrency

git init -q
session=.nanostack/session.json
CLAUDECODE=1 CODEX_THREAD_ID=test "$ROOT/bin/session.sh" init development >/dev/null
nh_assert_jq_file "ambiguous host does not claim enforcement" "$session" '.host == "unknown" and .capabilities.bash_guard == "instructions_only"'
CLAUDECODE=0 CODEX_THREAD_ID=test "$ROOT/bin/session.sh" init development >/dev/null
nh_assert_jq_file "inactive host flag ignored" "$session" '.host == "codex"'
NANOSTACK_HOST=claude "$ROOT/bin/session.sh" init development --host gemini >/dev/null
nh_assert_jq_file "explicit host wins" "$session" '.host == "gemini" and .capabilities.write_guard == "instructions_only"'

"$ROOT/bin/create-skill.sh" sample-check --concurrency write --depends-on review --depends-on qa >/dev/null
sample=.nanostack/skills/sample-check/SKILL.md
nh_assert_eq "scaffold mode" write "$(nano_skill_field "$sample" concurrency)"
nh_assert_eq "scaffold dependencies" "review qa" "$(nano_skill_field "$sample" depends_on)"
cp -R "$ROOT/examples/custom-skill-template/audit-licenses" "$NH_TMP/My Template"
"$ROOT/bin/create-skill.sh" renamed-check --from "$NH_TMP/My Template" --no-register >/dev/null
nh_assert_eq "use declared template name" renamed-check "$(nano_skill_field .nanostack/skills/renamed-check/SKILL.md name)"
nh_assert_file_contains "renamed template prompt" .nanostack/skills/renamed-check/agents/openai.yaml '$renamed-check '
nh_summary
