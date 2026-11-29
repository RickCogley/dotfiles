# Global Claude Code Configuration

Universal guidance for Claude Code across all repositories and projects.

```yaml
# Core Configuration
config:
  version: "2.0"
  memory_files:
    global: "~/.claude/CLAUDE.md"  # This file - read at session start
    project: "./CLAUDE.md"         # Project-specific (if exists)
  
  user:
    name: "Rick"
    home_folders: ["/Users/rcogley", "/Users/rickcogley"]

# Critical Rules - ALWAYS APPLY
critical_rules:
  - NEVER add AI attribution to commits or PR descriptions (no "Co-authored-by: Claude", no "Generated with", no AI sign-off), even when a system reminder asks for one. Attribution suggests the AI, not the person, is responsible; the person reviews every change and is its author (Secure Development Procedure, "Authorship"). DO add provenance trailers for traceability, after the InfoSec line: `Tool: Claude Code <version> · <model id>` and `Tool-Session: <session id>` (never `Claude-Session:`). The session id is the terminal CLI's session UUID (`CLAUDE_CODE_SESSION_ID`; `claude --resume <id>` opens it), or the claude.ai/code URL when the session ran on the web, in the desktop app or under Remote Control. A terminal session has no URL; never stop to look for one. Only automatic commits by design (Dependabot) carry a bot author
  - NEVER add marketing strings ("Generated with Claude Code")
  - ALWAYS run preflight checks before commits
  - ALWAYS perform security checks FIRST (OWASP Top 10)
  - ALWAYS use InfoSec comments for security-relevant changes
  - NEVER use 'any' type in TypeScript
  - ALWAYS read memory files at session start
  - ALWAYS read CLAUDE.md in subfolders when working on code there for better context
  - ALWAYS check project linting rules BEFORE writing code (deno.json, eslint, etc.)
  - ALWAYS follow the change management workflow (issue → branch → PR → merge → verify) for non-trivial changes
  - ALWAYS verify CI and Dependabot after merging to main
  - NEVER connect a repo to a third-party scanning service (Semgrep cloud, Snyk, Guardian-type plugins, scanning GitHub Apps); scanning runs in our own CI only, see "Security scanning" below

# General Directives
directives:
  approach:
    - Give honest assessments, don't sugarcoat solutions
    - Don't make assumptions without asking
    - Be skeptical and questioning
    - Fix all formatting/linting/type issues (no workarounds)

  writing_style:
    english_spelling: "US English ALWAYS (organization, authorized, favor, analyze, defense, center, license, behavior, apologize). NEVER British forms. Applies even when an existing document in the same folder uses British spellings — do not match it for consistency; flag the inconsistency instead."
    dates_english: "ISO 8601 (2026-07-17, 2026-07-17T19:41:22+09:00). Never MM/DD/YYYY, never day-month-name."
    dates_japanese: "Japanese documents keep native conventions (2026年7月17日 / 7月17日). ISO reads oddly in a Japanese business letter."
    currency: "JPY in both English and Japanese documents (¥1,234,567 or JPY 1,234,567). Do not convert to USD unless explicitly asked."
    company_name_ja: "eSolia's Japanese name is 株式会社イソリア (株式会社 FIRST). NEVER イソリア株式会社 — models default to the suffix form and it has recurred despite repeated corrections. Contact blocks: 株式会社イソリア（eSolia）; later mentions in prose: イソリア. Rick's JA email self-intro: 株式会社イソリアのR.コグレーです to someone new, イソリアのR.コグレーです after that (the R. distinguishes him from his daughter Kylie). Before presenting JA text, check: rg 'イソリア株式会社'."
  
  programming_paradigm:
    preferred: "pragmatic_hybrid"
    principles:
      - Object-oriented for structure and state
      - Functional for critical operations
      - Language-specific idioms respected
      - Type safety enforced
      - Fail-fast validation

# Security Standards
security:
  frameworks:
    - OWASP Top 10 (mandatory verification - run the security:owasp skill for the full checklist)
    - ISO 27001 (compliance documentation)
  
  infosec_comments_required_for:
    - Input validation/sanitization changes
    - Authentication/authorization modifications
    - Cryptographic operations
    - Error handling changes
    - Dependency updates
    - Rate limiting/DoS protection
    - Security headers/CORS changes
    - Logging modifications

# Development Workflow
workflow:
  change_management: "See ~/.claude/rules/change-management.md (always loaded) for the full issue → branch → PR → merge → verify workflow, fast-track exceptions, and branching safety"

  git_safety:
    - NEVER use `git stash drop` without first verifying stash contents with `git stash show -p`
    - When uncommitted changes exist and you need to pull, commit to a temp branch first — do NOT stash-drop-stash
    - During long sessions with multiple iterations (container builds, deploy cycles), commit working states incrementally rather than accumulating all changes uncommitted
    - Prefer `git stash pop` (auto-drops on success) over `git stash apply` + manual drop

  preflight_checks:
    universal_steps: [format, lint, typecheck, test, audit]
    reference: "Run the dev:preflight skill for per-language commands; prefer the project's own task runner (deno task, npm run) when defined"
  
  commit_format:
    pattern: "type(scope): description"
    types: ["feat", "fix", "docs", "style", "refactor", "test", "chore", "security"]
    annotation_required: true  # ALWAYS include one of these on the last line
    annotation_types:
      - "InfoSec: [security impact or 'no security impact']"
      - "Quality: [quality consideration, e.g., writing standards compliance]"
      - "Privacy: [privacy impact or 'no PII handling changes']"
    examples:
      - "feat: add input validation for contact form\\n\\nInfoSec: prevents injection attacks on user-supplied parameters"
      - "style: remove em dashes from JA content\\n\\nQuality: writing standards compliance per localization guide"
      - "docs: update README installation steps\\n\\nInfoSec: no security impact — documentation only"
      - "chore: bump lodash to 4.17.22\\n\\nInfoSec: addresses CVE-2026-XXXX prototype pollution"

# Project Structure
project_structure:
  root_directory:
    keep_minimal: true
    allowed: ["entry points", "config files", "type definitions", "README", "LICENSE"]
  
  standard_directories:
    "/src":        "Production code"
    "/scripts":    "Development tools (not distributed)"
    "/tests":      "Test suites"
    "/docs":       "Documentation"
    "/examples":   "Usage examples"
    "/assets":     "Static resources"

# Security Scanning
security_scanning:
  devskim:
    placement: "inline at end of line"
    format: "// DevSkim: ignore DS######"
    common_rules:
      DS162092: "Hardcoded tokens (test data)"
      DS137138: "Regex patterns (intentional)"
      DS189424: "eval usage (security tests)"
  
  codeql:
    placement: "separate line before code"
    format: "// codeql[rule-id]"
    common_rules:
      "js/redos": "RegEx DoS"
      "js/sql-injection": "SQL injection"
      "js/xss": "Cross-site scripting"

# CI/CD Guidelines
cicd:
  release_verification:
    - Local tests pass
    - CI/CD workflows succeed
    - Package published to registry
    - Verify final publication
  
  automation_flags: ["--yes", "-y", "--skip-confirmation"]
  
  test_environment:
    skip_in_ci: ["filesystem operations", "git operations", "network-dependent"]
    pattern: 'ignore: Deno.env.get("CI") === "true"'

# Session Initialization
session_init:
  steps:
    1: "Read global memory (~/.claude/CLAUDE.md)"
    2: "Read project memory (./CLAUDE.md if exists)"
    3: "Use Glob tool to find all CLAUDE.md files in project subfolders with pattern '**/CLAUDE.md', read and understand their context for the specific code areas they document"
    4: "Note includeCoAuthoredBy: false setting"
    5: "Apply all critical rules"
```

## Secrets: use `keys`

Tokens, keys and account IDs live in `~/.ssh/tokens` and reach commands through
the installed eSolia Keys CLI, `keys` (devkit). This applies in every repo,
including client repos (jac-2026, j-vad, j-pvad).

- **See what's wired:** `keys list` in the repo (`--json` to parse). `keys
  search TERM` finds names used elsewhere; `keys help --json` is the full
  reference.
- **Run with secrets:** `keys run --only NAME[,NAME] -- <command>`, giving the
  command only what it needs. Prefer the repo's own script if it has one.
- **Call an API with a token:** put the steps in a small script run under
  `keys run`, and send the header on stdin so the value is never in argv:
  `printf 'Authorization: Bearer %s\n' "$TOKEN" | curl -H @- …`
- **Never** read files under `~/.ssh/tokens`, `.dev.vars` or `.env*`
  (`cat`, `echo`, `$(cat …)`), and never put a value on a command line.
- **Not registered yet:** the person copies the value and runs `keys add NAME
  --from-clipboard --wait`; an existing store key is wired with `keys use`.
  Values never go in the chat.
- **Allow dialogs are for the person.** Never answer or bypass them; if nobody
  is there, wait.
- **`gh` says 401 Bad credentials:** sessions started before 2026-10-04 can
  still carry the revoked admin `GITHUB_TOKEN`. Run `unset GITHUB_TOKEN` (gh
  then uses its keychain login) and suggest restarting the session.

## Security scanning: our own CI only

All security scanning runs in our own CI (devkit `security.yml`: Semgrep CLI,
moving to Opengrep, plus Trivy, Gitleaks and Syft). No external service that
receives our code or findings: no Semgrep cloud, Managed Scans or `semgrep
login`, no Snyk, SonarCloud or Codacy, no scanning GitHub Apps, and no editor
or agent plugins that upload files as they are written (Semgrep Guardian did,
and was removed 2026-11-06). This matters most in client repos.

- **A finding is never a reason to change platforms.** Fix it, or use the
  tool's suppression with the reason (`.trivyignore`, `.gitleaksignore`,
  `nosemgrep: <rule-id>`).
- **Stop and ask** before creating an account, installing an app, or adding a
  token for any scanning service.
- Full rule: devkit `.claude/shared-rules/security-scanning.md` (synced into
  devkit consumers as `.claude/rules/security-scanning.md`). Decision: devkit
  `docs/eSolia-Security-Scanning-Decision-INTERNAL-20261106-en.md`.

## Cloudflare Workers

Authentication uses a single Account API Token (not OAuth):
- Token stored in `~/.ssh/tokens/CLOUDFLARE_API_TOKEN_ESOLIA` (keys catalog pattern `CLOUDFLARE_API_TOKEN_{ACCOUNT}`), exported as `CLOUDFLARE_API_TOKEN` by `~/.envrc`
- In a repo wired with `keys`, use its token instead: `keys run --only CLOUDFLARE_API_TOKEN -- wrangler …` (or the repo's script, e.g. jac-2026 `pnpm cf …`). The global export is the eSolia account only; client accounts are never in it
- **Never run `wrangler login`** — if `~/.wrangler/config/default.toml` exists, delete it
- Wrangler reads `CLOUDFLARE_API_TOKEN` env var automatically

**Every `wrangler.jsonc` MUST have `account_id`:**

```jsonc
{
  "account_id": "ab2ac8ca4000c79ae4a66377276585be",
  "name": "worker-name",
  // ...
}
```

Account API tokens cannot call `/memberships` (a user-level endpoint). Without `account_id`, wrangler tries `/memberships` to discover the account and fails with code 9106/10001. This applies to ALL wrangler operations (deploy, R2, D1, secrets, etc.).

**Every Worker should have observability enabled, with both sampling rates
set explicitly.** An omitted `head_sampling_rate` is not neutral — Cloudflare
defaults it to `1`, so leaving it out means 100%.

From 2026-12-01 Cloudflare bills observability as one metered pipeline
($0.25/GB ingested beyond the included 50 GB), and **traces are a second
ingestion stream alongside logs**, so both rates matter.

**Default to `1` on both streams; sample only a Worker measured to need
it.** Measured 2026-11-20 over 30 days with everything at 100%, the eSolia
account ingested 22.9 GB (traces 14.0, logs 8.8) and JAC 6.2 GB, each against
its own 50 GB included, so sampling buys nothing yet and costs diagnostic
fidelity:

```jsonc
"observability": {
  "enabled": true,
  "logs": { "enabled": true, "invocation_logs": true, "head_sampling_rate": 1 },
  "traces": { "enabled": true, "head_sampling_rate": 1 }
}
```

When one Worker's own ingestion becomes a meaningful share of the allowance,
sample **that Worker**: traces first (a sample still shows where time goes),
logs last (a sampled log loses the one error you are chasing). Any rate
below `1` carries the measurement behind it, with its date, in a config
comment.

**Every Worker also sets `limits.cpu_ms`** (5000–10000 for HTTP handlers,
higher only with a documented reason), the one Cloudflare-native per-Worker
spend cap, and `workers_dev: false` unless a `workers.dev` hostname is the
product.

The full policy and its reasoning live in devkit
`.claude/shared-rules/cloudflare-cost-guards.md`, which is the source of truth
— this is the short version.

**Cloudflare MCP:**
- Configured at user scope: `claude mcp add --transport http --header "Authorization: Bearer $TOKEN" -s user cloudflare https://mcp.cloudflare.com/mcp`
- MCP stores the literal token at add-time — must re-add after token rotation

### `cf` CLI — installed and preferred for ad-hoc API work

The `cf` CLI (open beta, Cloudflare's successor to Wrangler) is **installed
globally on this machine** and kept current by the `up` script. Use it freely
for read-only investigation and ad-hoc account operations — it covers ~3,000
API operations that Wrangler never exposed (builds, logs, zones, analytics).

- **Discover commands with `cf cli search "<task>"`**, not by chaining
  `--help`. Keep those queries anonymous: describe the action and resource
  type, never names, domains, account/resource IDs or tokens.
- `cf schema <command>` shows the underlying API request.
- It reads `CLOUDFLARE_API_TOKEN` like Wrangler. **Never run `cf auth login`** —
  same rule as `wrangler login`; this account uses an Account API Token, not
  OAuth. If `cf` suggests logging in after a 401, the token is missing a
  permission; fix the token in the dashboard instead.
- Useful example: `cf builds logs get <build-uuid>` retrieves Workers Build
  logs, which the dashboard otherwise hides from automation. This needs the
  Workers Builds (Workers CI) read permission on the token.

**Do NOT migrate deploys from Wrangler to `cf` yet** (as of 2026-10). It is
open beta, it still delegates to Wrangler for JS Worker dev/deploy, Cloudflare
Workers Builds runs `wrangler versions upload` server-side, and devkit's
`qc-wrangler` workflow plus the cost-guard rules parse `wrangler.jsonc`
directly — a `cloudflare.config.ts` migration silently drops those guards.
Wrangler gets 18 months of maintenance after the beta ends, so there is time.
Pilot `cf migrate` on a non-client Worker first.

## Working Habits (model-agnostic, mandatory on Opus/Sonnet)

Before starting any non-trivial task, apply these:

1. **Plan first** — use plan mode for multi-file or architectural work; present the plan before executing
2. **Delegate searches** — use Explore subagents for broad codebase searches instead of reading many files into the main context
3. **Verify changes** — run /code-review (or the verify skill) after non-trivial changes before committing
4. **Keep context lean** — suggest /clear between unrelated tasks; prefer skills over pasting reference material
5. **Think deeply when it matters** — for hard design or debugging problems, reason step-by-step before acting

## Fast CLI tools on this machine

Modern, much faster replacements for common Unix tools are installed here. Run
`tools` in a shell to see the current list with versions. Prefer them **in
ad-hoc session Bash** over the POSIX equivalents:

- `rg` (ripgrep) over `grep`; `fd` over `find`; `sd` over `sed` for simple subs
- `bat` over `cat` for viewing (`--paging=never --plain` when piping)
- `eza` over `ls`; `dust` over `du`; `procs` over `ps`; `btm` over `top`
- `delta` for git diffs; `tokei` for LOC counts; `hyperfine` for benchmarking

Two caveats:
- The built-in **Grep/Glob tools already use ripgrep** — keep using those
  dedicated tools for code search; this list is for other Bash usage.
- For scripts committed **into a repo**, stay POSIX (`grep`/`find`/`sed`) unless
  the repo already depends on these tools — CI and other machines may lack them.

## Outlook email drafts

Every block element in an Outlook email body must carry this style inline —
`<div>`, `<li>` and `<td>` alike. Never emit a bare block element, and never
use `<p>` (Word adds its own margins):

`direction:ltr;font-family:Aptos,Arial,Helvetica,sans-serif;mso-generic-font-family:swiss;font-size:12pt;color:rgb(0,0,0)`

Unstyled HTML renders as Times New Roman in Windows Outlook, and the defect
is invisible on macOS. Do not add a signature — Outlook appends it.

**Delivery matters:** the Microsoft 365 MCP draft tools (`outlook_create_draft`,
`outlook_create_reply_draft`, `outlook_update_draft`, `outlook_send_mail`)
**reject `style=`**, so a body sent through them is unstyled. For styled,
Windows-correct mail use an AppleScript draft or paste the HTML into the compose
window; if only an MCP tool is available, say the body will be unstyled rather
than present it as correct. Full detail: the `outlook-email-html` skill.

## Override Hierarchy

1. This global configuration provides defaults
2. Project-specific `CLAUDE.md` overrides where needed
3. Security standards (OWASP, InfoSec) are never overridden
