#!/bin/sh
# Saves the plan usage that Claude Code passes to the status line into .gauntlet/usage.json,
# so the gauntlet lead can read it between rounds. Writes nothing in projects without a .gauntlet folder.
# Usage: statusline.sh ['your existing status line command']
in=$(cat)
dir="$(printf '%s' "$in" | jq -r '.workspace.project_dir // .cwd')/.gauntlet"
if [ -d "$dir" ] && printf '%s' "$in" | jq -e '.rate_limits.five_hour' > /dev/null 2>&1; then
	printf '%s' "$in" | jq '{five_hour: .rate_limits.five_hour, seven_day: .rate_limits.seven_day, saved_at: (now | floor)}' > "$dir/usage.json.tmp" && mv "$dir/usage.json.tmp" "$dir/usage.json"
fi
if [ -n "$1" ]; then
	printf '%s' "$in" | sh -c "$1"
else
	printf '%s' "$in" | jq -r '"5h \(.rate_limits.five_hour.used_percentage // "?")% · week \(.rate_limits.seven_day.used_percentage // "?")%"'
fi
