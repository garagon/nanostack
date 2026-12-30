#!/usr/bin/env bash
# git-context.sh — Detect git availability for local mode adaptation
# Source this file, then call: detect_git_mode
# Returns: "full" (git + remote), "local-git" (git, no remote), "local" (no git)

detect_git_mode() {
  if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "local"
    return 0
  fi
  if git remote get-url origin >/dev/null 2>&1; then
    echo "full"
    return 0
  fi
  echo "local-git"
}

# Match a complete inspection, never a command prefix. Keep file arguments
# separate so the guard can check quoted paths without treating a search
# for a filename as an attempt to read it.
nano_is_literal_inspection() {
  NANO_INSPECTION_PATHS=""
  local path='[[:alnum:]_./][[:alnum:]_./-]*'
  local quoted="($path|[*][.][[:alnum:]]+)"
  local file="($path|'$quoted'|\"$quoted\")"
  local flag='(-[EFcilnw]+|--fixed-strings|--line-number|-e|--)'
  local text='[[:alnum:]_./][[:alnum:]_ ./|:-]*'
  local query="('$text'|\"$text\"|$path)"
  local git="git +(--no-pager +)?(-C +$path +)?"
  local search="^ *(${git}grep|rg|grep) +($flag +)*$query( +--)?"
  local listing='^ *((cat|git +ls-files)( +--)?|git +diff( +--stat)? +--|git +log( +--oneline)? +--)'
  local log="^ *git +log +--grep=$query *$"
  local help='^git (commit|push|add) (-h|--help)$'
  [[ "$1" =~ $help || "$1" =~ $log ]] && return 0
  [[ "$1" =~ $search || "$1" =~ $listing ]] || return 1
  local files="${1#"${BASH_REMATCH[0]}"}"
  local paths="^( +$file)* *$"
  [[ "$files" =~ $paths ]] || return 1
  NANO_INSPECTION_PATHS="${files//\'/}"
  NANO_INSPECTION_PATHS="${NANO_INSPECTION_PATHS//\"/}"
}
