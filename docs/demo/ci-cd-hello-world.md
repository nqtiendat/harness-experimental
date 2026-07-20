# CI/CD Hello-World Demo: Two Stages

A minimal, runnable demo of two different quality gates, matching the request:

> "one that **blocks at commit time**, one that **warns at pull-request time**."

The key idea for the demo: these are **two different mechanisms**, not two jobs
in one file.

| Stage | Runs where | Runs when | Behavior | Mechanism |
|-------|-----------|-----------|----------|-----------|
| **1. Commit gate** | Developer's machine (local) | `git commit` | **Blocks** — commit is refused | Git `pre-commit` hook |
| **2. PR warning** | GitHub servers (remote) | Pull request opened/updated | **Warns** — never blocks merge | GitHub Actions, non-blocking |

Why not both on GitHub? Because at commit time the code has not left the laptop
yet, so only a **local** hook can stop the commit. GitHub Actions only sees code
after it is pushed, so the earliest it can react is at push / pull-request time.

---

## Stage 1 — Block at commit time (local hook)

Files:
- [`.githooks/pre-commit`](../../.githooks/pre-commit) — the gate.
- [`scripts/setup-git-hooks.sh`](../../scripts/setup-git-hooks.sh) — enables it.

The rule (kept trivial on purpose): a commit is **refused** if any staged text
file contains the marker `DO_NOT_COMMIT`.

### Enable it (once per clone)

Git hooks live in `.git/hooks/`, which is **not** part of the repo, so a
committed hook does nothing until each developer opts in:

```bash
bash scripts/setup-git-hooks.sh
# equivalent to: git config core.hooksPath .githooks
```

### Try it (live demo)

```bash
# This commit is BLOCKED:
printf 'temporary DO_NOT_COMMIT hack\n' > oops.txt
git add oops.txt
git commit -m "should be blocked"
#   pre-commit: BLOCKED — found 'DO_NOT_COMMIT' in oops.txt
#   commit refused.

# Remove the marker and it succeeds:
printf 'cleaned up\n' > oops.txt
git add oops.txt
git commit -m "now allowed"     # succeeds

# Emergency bypass (shows the gate is a safety net, not a wall):
git commit -m "forced" --no-verify
```

---

## Stage 2 — Warn at pull-request time (GitHub Actions, non-blocking)

File: [`.github/workflows/pr-warning-demo.yml`](../../.github/workflows/pr-warning-demo.yml)

On every pull request, this workflow runs and emits a **yellow warning
annotation** on the PR, but the job still ends **green**, so it never blocks the
merge. That is the "warning at pull request" half.

It shows the two non-blocking patterns:
- `::warning::` annotation — surfaces a note without failing anything.
- `continue-on-error: true` — lets a failing step fail while the job stays green.

### See it run

1. Create a branch, push it, and open a pull request into `main`.
2. On the PR's **Checks** tab, the **PR Warning Demo** run appears green with a
   yellow warning note — the PR is still mergeable.

> Contrast with the existing [`ci.yml`](../../.github/workflows/ci.yml): that one
> is a **blocking** PR check (a red X stops the merge). Stage 2 here is the
> **soft/warning** counterpart.

---

## One-line summary for the lead

- **Commit gate** = local `pre-commit` hook → hard block, before code leaves the
  laptop.
- **PR warning** = GitHub Actions with `::warning::` / `continue-on-error` →
  soft flag, does not stop the merge.

Both rules are deliberately "hello world" — swap the `DO_NOT_COMMIT` check and
the fake warning for real linters/tests once the shape is approved.
