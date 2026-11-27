#!/bin/sh
# finish-check.sh - read-only finish gate for the lean-builds skill.
#
# Usage: finish-check.sh [project-dir]   (default: current directory)
#
# Reports:
#   1. placeholder markers (TODO, TBD, FIXME, XXX, @@...@@, {{...}}, "coming soon")
#   2. world-readable files that look like secrets or databases
#   3. processes whose working directory is inside the project, and their
#      listening TCP ports
#
# It only reads. It never deletes, changes permissions, or kills anything.
# Exit status: 0 = nothing found, 1 = something to review, 2 = usage error.

set -u

PRUNE_DIRS='node_modules .git target dist build .next .venv venv __pycache__ vendor coverage'
MAX_LINES=40

dir=${1:-.}
if [ ! -d "$dir" ]; then
  printf 'finish-check: not a directory: %s\n' "$dir" >&2
  exit 2
fi
root=$(cd "$dir" && pwd -P) || exit 2
found=0

prune_expr() {
  # Prints a find(1) prune expression for the noisy directories.
  first=1
  printf '('
  for d in $PRUNE_DIRS; do
    if [ $first -eq 1 ]; then first=0; else printf ' -o'; fi
    printf ' -name %s' "$d"
  done
  printf ' ) -prune -o'
}
PRUNE=$(prune_expr)

section() { printf '\n== %s\n' "$1"; }

# ---------------------------------------------------------------- 1. markers
section "Placeholder markers"
# shellcheck disable=SC2086
markers=$(find "$root" $PRUNE -type f -size -2000k \
    \( -name '*.md' -o -name '*.txt' -o -name '*.rs' -o -name '*.go' \
       -o -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' \
       -o -name '*.mjs' -o -name '*.py' -o -name '*.svelte' -o -name '*.vue' \
       -o -name '*.html' -o -name '*.css' -o -name '*.sh' -o -name '*.toml' \
       -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '*.c' \
       -o -name '*.h' -o -name '*.cpp' -o -name '*.swift' -o -name '*.kt' \) \
    -exec grep -nIE '@@[A-Za-z0-9_]+@@|\{\{[A-Za-z0-9_ ]+\}\}|\bTODO\b|\bTBD\b|\bFIXME\b|\bXXX\b|[Cc]oming soon' {} + 2>/dev/null)
if [ -n "$markers" ]; then
  found=1
  count=$(printf '%s\n' "$markers" | wc -l | tr -d ' ')
  printf '%s\n' "$markers" | sed "s|^$root/||" | head -n "$MAX_LINES"
  [ "$count" -gt "$MAX_LINES" ] && printf '... %s matches in total\n' "$count"
else
  echo "none"
fi

# ------------------------------------------------------ 2. exposed secrets
section "World-readable secret or database files"
# shellcheck disable=SC2086
secrets=$(find "$root" $PRUNE -type f -perm -004 \
    \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' -o -name '*.db-wal' \
       -o -name '*.pem' -o -name '*.key' -o -name '*.p12' -o -name '*.pfx' \
       -o -name 'id_rsa*' -o -name 'id_ed25519*' -o -name '.env' -o -name '.env.*' \
       -o -iname '*secret*' -o -iname '*token*' -o -iname '*credential*' \
       -o -iname '*password*' \) -print 2>/dev/null)
if [ -n "$secrets" ]; then
  found=1
  printf '%s\n' "$secrets" | while IFS= read -r f; do
    ls -l "$f" 2>/dev/null | awk '{print $1}' | tr '\n' ' '
    printf '%s\n' "${f#"$root"/}"
  done | head -n "$MAX_LINES"
  echo "(check each: secrets belong in the OS keychain or 0600 files)"
else
  echo "none"
fi

# ------------------------------------------- 3. processes and listening ports
section "Processes running inside the project"
pids=""
if [ -d /proc ] && [ -r /proc/self/cwd ]; then
  for p in /proc/[0-9]*; do
    cwd=$(readlink "$p/cwd" 2>/dev/null) || continue
    case "$cwd" in "$root"|"$root"/*) pids="$pids ${p#/proc/}" ;; esac
  done
elif command -v lsof >/dev/null 2>&1; then
  pids=$(lsof -nP -a -d cwd -Fpn 2>/dev/null | awk -v r="$root" '
    /^p/ { pid = substr($0, 2) }
    /^n/ { n = substr($0, 2); if (n == r || index(n, r "/") == 1) print pid }')
else
  echo "(neither /proc nor lsof available; skipped)"
fi
self=$$
procs=""
for pid in $pids; do
  [ "$pid" = "$self" ] && continue
  line=$(ps -o pid=,ppid=,command= -p "$pid" 2>/dev/null) || continue
  case "$line" in *finish-check.sh*) continue ;; esac
  [ -n "$line" ] && procs="$procs$line
"
done
if [ -n "$procs" ]; then
  found=1
  printf '%s' "$procs" | head -n "$MAX_LINES"
else
  echo "none"
fi

section "Listening TCP ports from those processes"
if [ -n "$procs" ] && command -v lsof >/dev/null 2>&1; then
  plist=$(printf '%s' "$procs" | awk '{print $1}' | paste -sd, -)
  ports=$(lsof -nP -a -p "$plist" -iTCP -sTCP:LISTEN 2>/dev/null | awk 'NR > 1 {print $1, $2, $9}')
  if [ -n "$ports" ]; then
    printf '%s\n' "$ports"
    echo "(stop servers you started; anything on *:PORT is not bound to 127.0.0.1)"
  else
    echo "none"
  fi
else
  echo "none"
fi

echo
if [ $found -eq 0 ]; then
  echo "finish-check: clean"
else
  echo "finish-check: review the items above before the final response (nothing was changed)"
fi
exit $found
