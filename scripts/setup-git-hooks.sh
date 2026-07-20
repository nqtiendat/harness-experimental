#!/usr/bin/env bash
#
# Enable the repo's shared git hooks for the current clone.
#
# Git hooks live in .git/hooks/ which is NOT tracked, so a hook committed to
# the repo does nothing until each developer points git at the tracked
# .githooks/ directory. This one-time command does exactly that:
#
#   git config core.hooksPath .githooks
#
# Run this once after cloning. Re-running is harmless.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$repo_root"

hooks_dir=".githooks"

if [ ! -d "$hooks_dir" ]; then
  echo "Error: $hooks_dir/ not found. Run this from inside the repo." >&2
  exit 1
fi

# Make every hook executable (matters on macOS/Linux; harmless on Windows).
chmod +x "$hooks_dir"/* 2>/dev/null || true

git config core.hooksPath "$hooks_dir"

echo "Git hooks enabled: core.hooksPath -> $hooks_dir"
echo "The pre-commit gate is now active for this clone."
echo ""
echo "Try it:"
echo "  echo 'DO_NOT_COMMIT this line' > /tmp/demo.txt && git add /tmp/demo.txt && git commit -m test"
echo "  (the commit will be blocked)"
