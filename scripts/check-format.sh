#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."
project_list=$(mktemp)
trap 'rm -f -- "$project_list"' EXIT

git ls-files -z -- '*.csproj' > "$project_list"
count=0
while IFS= read -r -d '' project; do
  echo "=== $project ==="
  dotnet restore "$project" --locked-mode
  dotnet format whitespace "$project" --no-restore --verify-no-changes
  count=$((count + 1))
done < "$project_list"

if (( count == 0 )); then
  echo 'No tracked C# projects found.' >&2
  exit 1
fi
printf 'PASS: %s C# projects checked.\n' "$count"
