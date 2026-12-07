# Change Management Rule (ISO 27001)

> **Provenance.** This global copy condenses the canonical rule at
> `eSolia/devkit` → `.claude/shared-rules/change-management.md`, which is
> auto-synced into consumer repos' `.claude/rules/`. This dotfiles copy is
> **not** a devkit consumer, so it does not update automatically. When the
> canonical rule changes, update it there first, then mirror the change here.
> It leaves out the client review branch flow and the ISO 27001 rationale:
> consumer repos load the full rule, so this copy stays small for sessions
> that load both.
> If the two diverge, the devkit `shared-rules` copy wins.

All code and content changes must follow a traceable workflow that an auditor can verify: **issue → branch → PR → merge → verify**.

## Standard Workflow

Every change that modifies behavior, configuration, content, or dependencies:

1. **Issue first.** Create a GitHub issue describing the change before starting work. Use the `change-request` issue template. If an issue already exists, reference it.
2. **Branch.** Create a feature branch from `main` named `{type}/{short-description}` (e.g., `feat/engagement-model`, `fix/ja-em-dash-cleanup`).
3. **Work.** Make changes on the branch. Run the project's verify/preflight checks before committing.
4. **PR.** Create a pull request linking to the issue with `Closes #N` or `Fixes #N` in the body. PR body must include a Summary and Test Plan. Then set it up as you would in the browser:

   - **Assign it to the person whose session it is,** the account `gh` is signed in as (`gh api user --jq .login`).
   - **Request review from `esoliakanri`** when the repo belongs to the eSolia organization. GitHub doesn't let authors
     approve their own pull requests, so `esoliakanri` is the account that approves. A repo under a personal account
     gets the assignment only.

   ```bash
   # Terminal: set both when you create it
   gh pr create --assignee @me --reviewer esoliakanri --body-file <path> ...
   # Cloud session, or a PR that already exists (REST; cloud sessions can't use GraphQL)
   gh api -X POST repos/{owner}/{repo}/issues/{n}/assignees -f 'assignees[]=<login>' --jq '.assignees[].login'
   gh api -X POST repos/{owner}/{repo}/pulls/{n}/requested_reviewers -f 'reviewers[]=esoliakanri' --jq '.requested_reviewers[].login'
   ```

   Read both responses. GitHub can leave an assignee out without returning an error, and a 422 on the review
   request usually means `esoliakanri` isn't a collaborator on that repo. If either didn't take, say so in your
   final message; don't skip it quietly. Agents request the review and never submit it: approving as
   `esoliakanri` is the person's step.

5. **Merge.** Merge with `gh pr merge --admin --merge --delete-branch` (org policy blocks auto-merge; admin override is authorized for the repo owner).
6. **Post-merge verification.** After every merge to main:
   - Check GitHub CI: `gh run list --limit 3`
   - Check Cloudflare build logs (if the repo deploys to CF): verify the build succeeds and deploy completes
   - Check Dependabot: `gh api repos/{owner}/{repo}/dependabot/alerts --jq '[.[] | select(.state=="open")] | length'` — address any new alerts
7. **Release.** Releases are created periodically (not per-change) via `gh release create` with hand-written notes. The release cadence is at the developer's discretion.

## Branching correctly

The `git push -u origin <branch>` in step 2 of the Standard Workflow does **not** reliably push to a remote branch of the same name. What it actually does is push to whatever upstream the local branch is tracking. If the branch was created in a way that sets the upstream to `origin/main`, a push meant for a feature branch lands directly on `main` — bypassing the whole PR process. This has happened in production; it's quiet and easy to miss.

**Correct patterns:**

```bash
# From an already-up-to-date local main:
git switch main && git pull --ff-only
git switch -c feat/whatever
# ...work...
git push -u origin HEAD          # creates origin/feat/whatever

# Or equivalently:
git checkout -b feat/whatever
git push -u origin HEAD
```

**The incorrect pattern that causes the direct-push incident:**

```bash
# ✗ Don't do this:
git checkout origin/main -b feat/whatever
# Upstream is now origin/main. A later `git push -u origin feat/whatever`
# pushes to origin/main, not to a new remote branch.
```

If you genuinely need `origin/<something>` as the starting point, use `--no-track` to avoid inheriting its upstream:

```bash
git switch -c feat/whatever origin/main --no-track
```

**Pre-push sanity check** before your first push on a new branch:

```bash
git branch -vv
# The line for your current branch should NOT show [origin/main] or any
# [origin/something-else] upstream. An unset upstream (no brackets) is
# what you want on a fresh feature branch.
```

If `git branch -vv` shows an upstream set to a branch you didn't intend (typically `origin/main`), fix it before pushing:

```bash
git branch --unset-upstream
git push -u origin HEAD
```

## Client review branches

Repos with a client review branch (`dev` or `staging`) are devkit consumers and carry the full rule in `.claude/rules/change-management.md`, with the branch named in `.claude/rules/local/branch-strategy.md`. Read both before branching there.

## Fast Track (Exceptions)

These changes may go directly to `main` without an issue or PR:

- Single-file typo corrections
- Whitespace/formatting-only changes (e.g., Prettier runs)
- Cosmetic copy edits that don't change meaning

Fast-track changes still require:
- A descriptive conventional commit message
- The InfoSec/quality annotation line
- Post-push CI verification

## Conventional Commits

All commits must follow the conventional commits format:

```
type(scope): description

Body explaining the change (if needed).

InfoSec: [security/quality/privacy consideration]
```

**Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

**InfoSec line** — required for all changes. Examples:
- `InfoSec: input validation added for user-supplied query parameters`
- `InfoSec: no security impact — content-only change`
- `InfoSec: dependency update addresses CVE-2026-XXXX`
- `Quality: writing standards compliance — em dash removal per localization guide`
- `Privacy: no PII handling changes`

If a change has no security, quality, or privacy implications, state that explicitly. The purpose is auditability, not bureaucracy.
