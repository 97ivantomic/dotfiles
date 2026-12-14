#!/bin/bash
input=$(cat)
now=$(date +%s)
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
ctx_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
cache_warm=$(echo "$input" | jq -r '.prompt_cache.warm')
cache_expires=$(echo "$input" | jq -r '.prompt_cache.expires_at // empty')
cache_ttl=$(echo "$input" | jq -r '.prompt_cache.ttl // empty')
cache_misses=$(echo "$input" | jq -r '.prompt_cache.misses // 0')
cache_miss_tokens=$(echo "$input" | jq -r '.prompt_cache.miss_recache_tokens // 0')
cache_last_miss=$(echo "$input" | jq -r '.prompt_cache.last_miss_at // empty')
cache_miss_cause=$(echo "$input" | jq -r '
  .prompt_cache.last_miss_cause.causes // empty
  | map({
      "ttl_expired_5m": "idle 5m",
      "ttl_expired_1h": "idle 1h",
      "tools_changed": "tools/MCP changed",
      "system_prompt_changed": "CLAUDE.md/prompt changed",
      "messages_rewritten": "history changed",
      "likely_server_side": "server-side"
    }[.] // gsub("_"; " "))
  | join(", ")')
five_h=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_h_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
week_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

# Prints a percentage, yellow from 70% and red from 90%
percent() {
  local value
  value=$(printf '%.0f' "$1")
  if [ "$value" -ge 90 ]; then
    printf '\033[31m%s%%\033[0m' "$value"
    return
  fi
  if [ "$value" -ge 70 ]; then
    printf '\033[33m%s%%\033[0m' "$value"
    return
  fi
  printf '%s%%' "$value"
}

# Prints text in yellow
yellow() {
  printf '\033[33m%s\033[0m' "$1"
}

# Prints text in red
red() {
  printf '\033[31m%s\033[0m' "$1"
}

# Prints text in cyan
cyan() {
  printf '\033[36m%s\033[0m' "$1"
}

# Prints text dimmed, for labels and secondary values
dim() {
  printf '\033[2m%s\033[0m' "$1"
}

# Prints a token count as e.g. 96k or 1.2M
tokens() {
  if [ "$1" -ge 1000000 ]; then
    printf '%gM' "$(echo "$1 / 1000000" | bc -l)"
    return
  fi
  printf '%sk' $(( $1 / 1000 ))
}

# Dimmed separators: between groups and between items within a group
group_sep=$' \033[2m│\033[0m '
item_sep=$' \033[2m·\033[0m '

model_name="$model"
[ -n "$effort" ] && model_name="${model_name:+$model_name }$effort"
out=""
[ -n "$model_name" ] && out=$(dim "$model_name")

[ -n "$ctx" ] && out="${out:+$out$group_sep}$(dim "Context") $(percent "$ctx")"
[ -n "$ctx" ] && [ -n "$ctx_tokens" ] && out="$out $(dim "($(tokens "$ctx_tokens"))")"

limits=""
if [ -n "$five_h" ]; then
  limits="$(dim "5h") $(percent "$five_h")"
  [ -n "$five_h_reset" ] && limits="$limits $(dim "($(date -r "$five_h_reset" +%H:%M))")"
fi
if [ -n "$week" ]; then
  limits="${limits:+$limits$item_sep}$(dim "7d") $(percent "$week")"
  [ -n "$week_reset" ] && limits="$limits $(dim "($(date -r "$week_reset" +%a))")"
fi
[ -n "$limits" ] && out="${out:+$out$group_sep}$(dim "Limits") $limits"

# Cache time left, yellow when running low, red when nearly expired and cyan when cold;
# the thresholds scale with the cache lifetime
cache=""
if [ "$cache_warm" = "true" ] && [ -n "$cache_expires" ]; then
  minutes_left=$(( (cache_expires - now) / 60 ))
  low_at=30
  critical_at=10
  cache="${minutes_left}m"
  if [ "$cache_ttl" = "5m" ]; then
    low_at=3
    critical_at=1
    cache="${minutes_left}m/5m"
  fi
  if [ "$minutes_left" -lt "$critical_at" ]; then
    cache=$(red "$cache")
  elif [ "$minutes_left" -lt "$low_at" ]; then
    cache=$(yellow "$cache")
  fi
elif [ "$cache_warm" = "false" ]; then
  cache=$(cyan "cold")
fi

# Session miss count and the tokens they re-cached in yellow, with the last cause for 5 minutes after a miss
if [ -n "$cache" ] && [ "$cache_misses" -gt 0 ]; then
  misses="$cache_misses miss"
  [ "$cache_misses" -gt 1 ] && misses="${misses}es"
  [ "$cache_miss_tokens" -gt 0 ] && misses="$misses ($(tokens "$cache_miss_tokens"))"
  [ -n "$cache_last_miss" ] && [ $(( now - cache_last_miss )) -lt 300 ] && misses="$misses: ${cache_miss_cause:-unknown cause}"
  cache="$cache$item_sep$(yellow "$misses")"
fi
[ -n "$cache" ] && out="${out:+$out$group_sep}$(dim "Cache") $cache"

printf '%s' "$out"
