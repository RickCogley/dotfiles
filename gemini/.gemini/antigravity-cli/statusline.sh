#!/usr/bin/env bash
set -euo pipefail

{
  read -r DIR
  read -r BRANCH
  read -r DIRTY
  read -r HAS_PCT
  read -r USED_PCT
} <<< "$(
  jq -r '
    (.workspace.project_dir // .workspace.current_dir // .cwd // ""),
    (.vcs.branch // ""),
    (if .vcs.dirty then "true" else "false" end),
    (if .context_window.used_percentage != null then "true" else "false" end),
    ((.context_window.used_percentage // 0) | round | tostring)
  ' 2>/dev/null || printf "\n\nfalse\nfalse\n0\n"
)"

[ -z "$DIR" ] && exit 0
REPO=$(basename "$DIR")

# Fall back to git if the JSON payload only reports {"vcs":{"type":"git"}}
if [ -z "$BRANCH" ] && [ -d "$DIR" ]; then
  BRANCH=$(git -C "$DIR" symbolic-ref --short HEAD 2>/dev/null || git -C "$DIR" rev-parse --short HEAD 2>/dev/null || true)
  if [ -n "$BRANCH" ] && [ -n "$(git -C "$DIR" status --porcelain --untracked-files=normal 2>/dev/null | head -n1)" ]; then
    DIRTY="true"
  fi
fi

# Standard 16-color palette (legible on both light and dark themes)
R="\033[0m"
B="\033[1m"
CYAN="\033[36m"
BLUE="\033[34m"
GREEN="\033[32m"
AMBER="\033[33m"
RED="\033[31m"
GRAY="\033[90m"

OUT="${B}${CYAN}${REPO}${R}"

if [ -n "$BRANCH" ]; then
  if [ "$DIRTY" = "true" ]; then
    OUT="${OUT} ${GRAY}(${RED}${BRANCH}${AMBER}*${GRAY})${R}"
  else
    OUT="${OUT} ${GRAY}(${BLUE}${BRANCH}${GRAY})${R}"
  fi
fi

if [ "$HAS_PCT" = "true" ]; then
  if [ "$USED_PCT" -ge 80 ]; then
    PCT_COLOR="$RED"
  elif [ "$USED_PCT" -ge 50 ]; then
    PCT_COLOR="$AMBER"
  else
    PCT_COLOR="$GREEN"
  fi
  OUT="${OUT}${GRAY} · ctx ${R}${PCT_COLOR}${USED_PCT}%${R}"
fi

printf "%b\n" "$OUT"
