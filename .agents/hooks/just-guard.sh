#!/usr/bin/env bash
set -euo pipefail

deny_recipes=(
  # keep-sorted start
  bootstrap
  install
  # keep-sorted end
)

ask_recipes=(
  # keep-sorted start
  boot
  darwin-bootstrap
  darwin-deploy
  deploy
  gc
  rdeploy
  rdeploy-host
  rdeploy-host-bare
  # keep-sorted end
)

cmd="$(jq -r '.toolCall.args.CommandLine // ""')"
decision=""

while IFS= read -r segment; do
  read -ra words <<<"$segment"
  i=0
  [ "${words[i]:-}" = rtk ] && i=$((i + 1))
  [ "${words[i]:-}" = just ] || continue
  i=$((i + 1))
  start=$i
  while [[ ${words[i]:-} == -* ]]; do i=$((i + 1)); done
  [ -z "${words[i]:-}" ] && [ "$i" -gt "$start" ] && continue

  recipe="${words[i]:-}"
  if [[ " ${deny_recipes[*]} " == *" $recipe "* ]]; then
    decision=deny
    break
  elif [ -z "$recipe" ] || [[ " ${ask_recipes[*]} " == *" $recipe "* ]]; then
    decision=ask
  fi
done < <(printf '%s\n' "$cmd" | sed -E 's/(&&|\|\||[;|&])/\n/g')

if [ -n "$decision" ]; then
  jq -nc --arg d "$decision" '{decision: $d, reason: "just recipe changes the live system or is destructive"}'
else
  printf '{}\n'
fi
