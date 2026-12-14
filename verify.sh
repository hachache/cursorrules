#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="${1:-$HOME/Documents}"
EXIT_CODE=0
MAX_ALWAYS_APPLY_BYTES=6000

green() { printf '\033[1;32m%s\033[0m' "$*"; }
red()   { printf '\033[1;31m%s\033[0m' "$*"; }
gray()  { printf '\033[2m%s\033[0m' "$*"; }

check_link() {
  local target="$1" expected="$2"
  printf '  %-45s ' "$target"
  if [[ ! -L "$target" ]]; then
    red "MISSING"; printf '\n'
    EXIT_CODE=1
    return
  fi
  local current
  current="$(readlink "$target")"
  if [[ "$current" == "$expected" ]]; then
    green "OK"; gray "  -> $expected"; printf '\n'
  else
    red "WRONG"; gray " -> $current (expected $expected)"; printf '\n'
    EXIT_CODE=1
  fi
}

count_glob() {
  local pattern="$1" label="$2" expected="$3"
  shopt -s nullglob
  local found=( $pattern )
  shopt -u nullglob
  printf '  %-45s ' "$label"
  if [[ ${#found[@]} -ge $expected ]]; then
    green "OK"; gray "  (${#found[@]} files)"; printf '\n'
  else
    red "MISSING"; gray " (${#found[@]} found, expected >= $expected)"; printf '\n'
    EXIT_CODE=1
  fi
}

check_rules_hygiene() {
  local bad_frontmatter=()
  local bad_globs=()
  local always_bytes=0
  local always_count=0
  local f fm

  for f in "$REPO_ROOT"/rules/*.mdc; do
    fm="$(awk 'NR==1 && /^---$/ {in_fm=1; next} in_fm && /^---$/ {exit} in_fm {print}' "$f")"
    if ! grep -q '^description:' <<<"$fm" || ! grep -q '^alwaysApply:' <<<"$fm"; then
      bad_frontmatter+=("$(basename "$f")")
    fi
    if grep -qE '^globs:.*\{[^}]*,[^}]*\}' <<<"$fm"; then
      bad_globs+=("$(basename "$f")")
    fi
    if grep -q '^alwaysApply:[[:space:]]*true' <<<"$fm"; then
      always_count=$((always_count + 1))
      always_bytes=$((always_bytes + $(wc -c < "$f")))
    fi
  done

  printf '  %-45s ' "rules frontmatter"
  if [[ ${#bad_frontmatter[@]} -eq 0 ]]; then
    green "OK"; printf '\n'
  else
    red "INVALID"; gray " (${bad_frontmatter[*]})"; printf '\n'
    EXIT_CODE=1
  fi

  printf '  %-45s ' "rules globs syntax (no comma in braces)"
  if [[ ${#bad_globs[@]} -eq 0 ]]; then
    green "OK"; printf '\n'
  else
    red "INVALID"; gray " (${bad_globs[*]})"; printf '\n'
    EXIT_CODE=1
  fi

  printf '  %-45s ' "alwaysApply budget (<= ${MAX_ALWAYS_APPLY_BYTES}B)"
  if [[ $always_bytes -le $MAX_ALWAYS_APPLY_BYTES ]]; then
    green "OK"; gray "  (${always_count} rules, ${always_bytes} bytes)"; printf '\n'
  else
    red "OVER"; gray "  (${always_count} rules, ${always_bytes} bytes)"; printf '\n'
    EXIT_CODE=1
  fi
}

check_agents_hygiene() {
  local bad_agents=()
  local f fm

  for f in "$REPO_ROOT"/agents/*.md; do
    fm="$(awk 'NR==1 && /^---$/ {in_fm=1; next} in_fm && /^---$/ {exit} in_fm {print}' "$f")"
    if ! grep -q '^name:' <<<"$fm" || grep -q '^model:' <<<"$fm" || ! grep -q '^description:' <<<"$fm"; then
      bad_agents+=("$(basename "$f")")
    fi
  done

  printf '  %-45s ' "agents frontmatter"
  if [[ ${#bad_agents[@]} -eq 0 ]]; then
    green "OK"; printf '\n'
  else
    red "INVALID"; gray " (${bad_agents[*]})"; printf '\n'
    EXIT_CODE=1
  fi
}

printf '\nSymlinks\n'
check_link "$HOME/.cursor/agents"          "$REPO_ROOT/agents"
check_link "$WORKSPACE/.cursor/rules"      "$REPO_ROOT/rules"
check_link "$WORKSPACE/AGENTS.md"          "$REPO_ROOT/AGENTS.md"

printf '\nContent\n'
count_glob "$REPO_ROOT/agents/*.md"  "agents/*.md"                       11
count_glob "$REPO_ROOT/rules/*.mdc"  "rules/*.mdc"                       5

printf '\nHygiene\n'
check_rules_hygiene
check_agents_hygiene

printf '\nGit\n'
printf '  %-45s ' "remote"
if (cd "$REPO_ROOT" && git remote get-url origin >/dev/null 2>&1); then
  green "OK"; gray "  $(cd "$REPO_ROOT" && git remote get-url origin)"; printf '\n'
else
  red "MISSING"; printf '\n'; EXIT_CODE=1
fi

printf '\n'
[[ $EXIT_CODE -eq 0 ]] && green "All checks passed." || red "Some checks failed."
printf '\n'
exit $EXIT_CODE
