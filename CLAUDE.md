> Canonical language: English. Korean mirror: docs/kr/CLAUDE_kr.md (convenience only). On conflict, English prevails. Sync: /finish (best-effort).

@AGENTS.md

# CLAUDE.md — how Claude works in this repository

## Prerequisites
- Exactly one superpowers plugin is enabled at user level: `superpowers@superpowers-dev` (5.1.0). Keep `superpowers@claude-plugins-official` disabled (it double-injects the SessionStart hook).
- The Spec Kit CLI (`specify`, installed with `uv`, in `~/.local/bin`) is needed only for init, upgrade, and extension management; daily commands use `.specify/scripts/powershell/*.ps1`.
- Hooks run as `pwsh -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PROJECT_DIR}/.claude/hooks/<name>.ps1"` (Git Bash is the hook shell on Windows); PowerShell 7 must be on PATH.

## Tool boundaries
- **Spec Kit owns WHAT**: constitution, `specs/NNN-slug/{spec,plan,tasks,research,…}`, analyze, converge, archive. `speckit-*` skills are listed name-only (settings `skillOverrides`: descriptions hidden so they never auto-trigger); invoke one only when the user asks or the lifecycle step below calls for it — never guess.
- **superpowers owns HOW**: brainstorming (architecture-level intake only), test-driven-development, subagent-driven-development, requesting-code-review, receiving-code-review, finishing-a-development-branch, using-git-worktrees, systematic-debugging, verification-before-completion.
- **This repository owns the gates**: the `tester` agent, `/approval-review`, `/finish`, and the hooks in `.claude/hooks/`.
- Do NOT use `speckit-implement`; superpowers subagent-driven-development executes `tasks.md`.
- Do NOT use superpowers `writing-plans`; `tasks.md` is the only implementation plan (the sole exception was `specs/001-claude-setup/plan.md`).
- When brainstorming is used, the design is saved as `specs/NNN-slug/spec.md` in Spec Kit spec-template format: run `.specify/scripts/powershell/create-new-feature.ps1 -ShortName <slug> -Json` to allocate the directory, fill that `spec.md`, then continue with `/speckit-plan`.
- Give subagents task slices and the relevant sections only — never whole spec or plan files.
- `/speckit-tasks`: the resolved template (`.specify/templates/overrides/tasks-template.md`) says tests are MANDATORY; that overrides the generated skill prompt's "tests optional" wording. Every user story phase gets test-first tasks plus one E2E task for the `tester`.
- Hooks resolve their scripts through `${CLAUDE_PROJECT_DIR}`, so they survive `cd`; still prefer `git -C` and absolute paths over `cd` so relative paths in commands stay valid.
- Read `.specify/memory/constitution.md` before planning and `docs/decisions/` before any architectural change.

## Lifecycle
1. Intake: `/speckit-specify "<description>"` (the git extension creates branch `NNN-slug`) → `/speckit-clarify` when ambiguous. Architecture-level work: superpowers brainstorming → spec.md as above.
2. Plan: `/speckit-plan` → `/speckit-checklist` → `/speckit-tasks`.
3. Approval: when the user approves, run `/approval-review` first; set `**Status**: Approved` only after the user confirms.
4. Build: superpowers subagent-driven-development over `tasks.md` (TDD, per-task review, one commit per task, tick `[X]`).
5. Converge: `/speckit-converge` until it reports Converged.
6. Verify: dispatch the `tester` agent with the feature directory, the spec's User Scenarios section, and the test command.
7. Finish: `/finish`, then `superpowers:finishing-a-development-branch` from the feature branch (the finish-gate hook denies it until the finish artifacts exist).
8. After merge: `/speckit-archive-run specs/<NNN-slug>` so `.specify/memory/` reflects the merged feature; set the spec Status to Done and regenerate `specs/README.md`.

## Active feature resolution
`SPECIFY_FEATURE_DIRECTORY` → current branch `NNN-slug` ↔ `specs/<branch>/` → `.specify/feature.json` (consistency check only; it never resolves a feature by itself). Sources must agree; if none resolves, ask. `feature.json` is a per-checkout convenience, not the record; the record is the git branch plus `specs/<feature>/`.

## Project-owned hooks, skills, agents
| Item | Location | Role |
|---|---|---|
| approval-review hook | `.claude/hooks/approval-review.ps1` (UserPromptSubmit) | approval keyword → instructs to run `/approval-review` first |
| finish-gate hook | `.claude/hooks/finish-gate.ps1` (PreToolUse, Skill) | denies finishing until the newest finish review is Approved and `report.md` + study note exist |
| tester-write-guard | `.claude/hooks/tester-write-guard.ps1` (tester PreToolUse) | the tester may write test paths inside the repo only |
| `/approval-review` | `.claude/skills/approval-review/` | five boundary subagents → `reviews/*-approval.md` |
| `/finish` | `.claude/skills/finish/` | report, study note, CHANGELOG, mirrors, four boundary subagents → `reviews/*-finish.md` |
| `tester` | `.claude/agents/tester.md` | E2E per user story, PASS/FAIL/SKIP report |
| rules | `.claude/rules/{specs,docs,content}.md` | path-scoped formats and contracts |

The gates check artifact existence and path shape, not provenance; a manual `git merge`/`gh pr merge` bypasses them — do not merge outside `finishing-a-development-branch`. Hook tests: `pwsh -NoProfile -File tests/hooks/run-hook-tests.ps1`. All checks: `pwsh -NoProfile -File tests/run-all.ps1`.

## Language
Agent files (this file, `AGENTS.md`, the constitution, rules, agents, project skills) are English with mirrors in `docs/kr/`. Conversation, specs, plans, reports, learning notes, and comments are Korean. Identifiers, slugs, and file names are English/ASCII.

## Documentation index
`docs/README.md`.

## Active Technologies
- PowerShell 7.6.5 (`pwsh`) — hooks, tests, and repository scripts (`.claude/hooks/*.ps1`, `tests/**/*.ps1`, `scripts/*.ps1`)
- Spec Kit `specify` 1.0.2.dev0 (integration `claude`, script `ps`) with extensions git, agent-context, archive
- superpowers 5.1.0 (`superpowers@superpowers-dev`, the only enabled superpowers plugin)
- SP-1 stack (recorded in ADR 0002–0010): Node 24 + pnpm 10 workspace (apps/web, packages) · Python 3.13 + uv (Django 6.1 / Ninja 1.7 pods)
- OpenTofu (oci, cloudflare, vault, grafana) · K3s v1.36.4 + Argo CD 3.5.2 GitOps (platform-gitops repo)

## Project Structure
Layout table: `AGENTS.md` (imported above). Added since: `scripts/` (`update-specs-index.ps1`), `tests/scripts/` (its tests and fixtures), `specs/002-smoke/`; SP-1 (003): `apps/ packages/ templates/ infra/ e2e/` (see the AGENTS.md Layout rows), path-scoped rules `.claude/rules/{web,django-pod,fastapi-pod,infra,events}.md`, builder agents `.claude/agents/{web,api,infra}-builder.md`.

## Commands
Commands table: `AGENTS.md`. Archive a merged feature: `/speckit-archive-run specs/<NNN-slug>`.
Regenerate the specs index: `pwsh -NoProfile -File scripts/update-specs-index.ps1` (fail-closed, idempotent; `tests/run-all.ps1` check `specs-index-fresh` runs it for real, so a stale `specs/README.md` FAILs and is regenerated as a side effect — commit the result).
Platform tests (agent-view gated; SKIP summary without `KUBECONFIG`): `pwsh -NoProfile -File tests/platform/run-platform-tests.ps1`.
SP-1 toolchain entry points: pnpm (`pnpm install`, `pnpm -r test`), uv (`uv sync`), OpenTofu (`tofu -chdir=infra/<stack> plan`); `AGENTS.md` remains the canonical command table.

## Recent Changes
- specs/002-smoke: specs index regeneration script (`scripts/update-specs-index.ps1`, fail-closed, atomic, idempotent) + 40-assertion harness + run-all checks `scripts`/`specs-index-fresh`; first full lifecycle run (approval-review → SDD → converge → tester → finish)
- specs/001-claude-setup: SP-0 tooling — Spec Kit + superpowers + repo gates (hooks/skills/tester/rules/tests), docs policy, smoke feature 002 merged

## Known Issues & Gotchas
### ⚠️ Two superpowers plugins enabled at once
**Issue:** `using-superpowers` was injected twice at SessionStart, and the two plugin versions competed for one namespace.
**Root Cause:** `superpowers@superpowers-dev` (5.1.0) and `superpowers@claude-plugins-official` (6.x) both register a SessionStart hook under the same plugin name.
**Prevention Rule:** Keep exactly one superpowers plugin enabled (`superpowers@superpowers-dev`); check `enabledPlugins` in `~/.claude/settings.json` after any plugin change.

### ⚠️ `skillOverrides: user-invocable-only` breaks skill chaining
**Issue:** `/speckit-specify` could not call `speckit-git-feature`, and the controller could not invoke any overridden skill.
**Root Cause:** `user-invocable-only` blocks every model-side `Skill` call, not just auto-triggering; only `name-only` hides the description while keeping calls possible.
**Prevention Rule:** Use `name-only` for skills that must stay explicit; never `user-invocable-only` on a skill that another skill or the controller calls.

### ⚠️ adrkit does not install on Spec Kit 1.0.x
**Issue:** `specify extension add adrkit` fails; the SP-0 ADRs were written by hand in MADR format.
**Root Cause:** adrkit 0.1.2 declares `spec-kit >=0.13,<0.16`, needs the separate npm `@adrkit/cli`, and reads its ADR path only from `ADRKIT_DIR`.
**Prevention Rule:** Check an extension's `spec-kit` range with `specify extension info <name>` before planning around it; adrkit stays Tier 2 until the gate lifts.

### ⚠️ `.specify/feature.json` disagreeing with the branch
**Issue:** The finish-gate denies `finishing-a-development-branch` when `feature.json` names a feature other than the current `NNN-slug` branch (typical right after a merge).
**Root Cause:** `feature.json` is a gitignored per-checkout file written by `create-new-feature.ps1`; branches switch, it does not.
**Prevention Rule:** Resolve the feature from `SPECIFY_FEATURE_DIRECTORY` or the branch and treat `feature.json` as a consistency check only; delete it after a merge.

### ⚠️ Hook tests that treat "no output" as allow
**Issue:** Six harness assertions passed while a hook crashed, because a crashed PreToolUse hook also prints nothing.
**Root Cause:** The assertions checked stdout only, not the exit code; the path guard likewise accepted `tests/../src` and repo-prefix collisions before normalization.
**Prevention Rule:** Every "allow" assertion requires exit code 0 and empty output; guards normalize with `GetFullPath` and require the `<root>/` prefix; gate logic fails closed, only input parsing fails open.

### ⚠️ PowerShell `-ceq` is a culture-sensitive comparison
**Issue:** A `specs/README.md` holding only a UTF-8 BOM compared equal to the regenerated text, so `update-specs-index.ps1` reported `(unchanged)` forever and never rewrote it.
**Root Cause:** `-eq`/`-ceq` are linguistic (invariant-culture) comparisons that skip "ignorable" code points such as U+FEFF; the `c` prefix only toggles case sensitivity, it does not make the comparison ordinal.
**Prevention Rule:** Compare file contents, paths, and identifiers with `[string]::Equals($a, $b, [StringComparison]::Ordinal)`; whenever an idempotency or "unchanged" check rests on string equality, add a BOM-only fixture to the harness.

### ⚠️ `[IO.Path]::GetFullPath` resolves against the .NET cwd, not `$PWD`
**Issue:** A relative `-Root` given to `update-specs-index.ps1` was resolved against the process's .NET working directory, which does not follow `Set-Location`, so the script scanned the wrong tree.
**Root Cause:** PowerShell keeps its own location (`$PWD`) apart from `[Environment]::CurrentDirectory`, and every .NET path API — `GetFullPath`, `File.*` — uses the latter.
**Prevention Rule:** Resolve user-supplied relative paths with `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p)` before any .NET I/O; reserve `GetFullPath` for paths that are already absolute (as the hook guards above do), and default script roots from `$PSScriptRoot`, never from the cwd.

### ⚠️ Bash tool mangles large Korean heredocs and collapses backslash pairs
**Issue:** Writing Korean spec/report prose or regex-bearing script text through Bash heredocs produced corrupted text and turned a doubled backslash into a single one, silently breaking patterns.
**Root Cause:** The Bash tool's quoting layer re-interprets backslashes and does not reliably round-trip long multibyte heredocs (observed on Windows / Git Bash during 002-smoke).
**Prevention Rule:** Use the Write/Edit tools for Korean documents and for any file containing regexes or backslash paths; keep Bash for running commands. Verify a regex edit by running the harness, not by eyeballing the diff.

### ⚠️ Test harnesses reach the real operator home and environment
**Issue:** Harness runs reached the operator's real home or environment three times: review probes run with the real environment left session tokens in pytest `-vv` failure output (T072), a mutation run most likely deleted the real `~/.cloudflared` Access token cache (T103, 2026-12-11), and a harness wrote every child variable as `name=value` into hundreds of result files (T098, 2026-12-16).
**Root Cause:** Child processes inherit the parent's home variables and whole environment; a mutant that removes the code-under-test's own guard falls back to default paths under the real home, and diagnostic output repeats whatever the environment holds.
**Prevention Rule:** A harness that runs repository scripts or their mutants points the child's `HOME`, `USERPROFILE`, `APPDATA`, `LOCALAPPDATA` and `OneDrive*` at a fixture directory, builds the child environment from an allow-list, compares values inside the child and never writes environment values to result files, and self-checks that the real home listing (names and times) is unchanged and that a canary planted only in the parent appears nowhere in its work folder.

### ⚠️ PowerShell splits unquoted `-flag=value.ext` native arguments
**Issue:** `tofu plan -out=t099.tfplan` reached tofu as two arguments, `-out=t099` and `.tfplan` (measured in T099; T044 had already recorded the same `-out=` split).
**Root Cause:** PowerShell cuts an unquoted native-command argument that starts with a single `-` at its first `.` and passes the rest separately (`-chdir=../infra` becomes `-chdir=` + `../infra`); arguments without a `.`, `--name=x.y` and `-name:x.y` pass whole.
**Prevention Rule:** Quote every dash-prefixed native argument that carries a value (`"-out=t099.tfplan"`, `"-chdir=$dir"`) in scripts and operator blocks; when unsure, probe the exact argument list with `cmd /c echo` first.

### ⚠️ `ConvertFrom-Json` turns ISO timestamps into `DateTime`
**Issue:** After JSON timestamps passed through PowerShell, a certificate-expiry assertion ran 9 hours off (T049) and a live-record time nearly did too (T098); seed readback blocks need `-DateKind String` so date-shaped secret values are compared unconverted (T045).
**Root Cause:** By default `ConvertFrom-Json` parses ISO-8601 strings into `DateTime` (Kind `Utc`); its text form drops the `Z` (`12/16/2026 00:00:00`), and re-parsing that yields Kind `Unspecified`, which is then read as local time (+09:00).
**Prevention Rule:** Parse with `ConvertFrom-Json -DateKind String` (pwsh ≥ 7.5) wherever values are compared or re-emitted, keep timestamps as the original strings, and convert explicitly with `[DateTimeOffset]::Parse($s, [Globalization.CultureInfo]::InvariantCulture)`.

### ⚠️ OpenTofu plans mask sensitive nested blocks, but saved plan files are unencrypted
**Issue:** In the T099 Grafana plan the email and Discord contact-point blocks showed only `At least one attribute in this block is (or was) sensitive` — no address or URL — so a review step that asked for those lines could never be met; meanwhile that stack's saved plan file carries, unencrypted, the Discord webhook URL a data source reads.
**Root Cause:** The provider models those settings as set-nested blocks containing a sensitive attribute, and OpenTofu redacts such a block whole in the readable plan; a saved plan file also carries a refreshed state copy, data-source reads included, and no stack here configures OpenTofu state or plan encryption.
**Prevention Rule:** Review a masked block by its mask line plus a separate, non-secret confirmation of the input value, and never ask for plan lines the plan cannot show. Treat every saved plan file as sensitive: read its `tofu show -json` output only in memory for a machine judgment (break-glass J, `tests/infra/tofu.tests.ps1`), never print it or write it to a file, log or report, and do not inspect at all — not even in memory — a plan that reads a secret through a data source (`infra/grafana`); delete the file on every path (success, plan error, apply error, abort).

### ⚠️ OCI's S3-compatible API is documented to reject default AWS SDK checksums
**Issue:** Oracle's backend guide and the barman-cloud plugin docs call for checksum opt-outs on OCI Object Storage's S3-compatible endpoint, so every `backend "s3"` and the CNPG barman sidecar carry them; the OpenTofu state also runs without a lock, and only the configured path has been exercised (T007 `init -migrate-state`, T053 first base backup) — the defaults were never measured.
**Root Cause:** Current AWS SDKs add CRC checksums by default (boto3/botocore ≥ 1.36 under barman and the AWS CLI; an upstream report needed the env opt-out on Terraform 1.11.2+, while OpenTofu 1.12's need is unmeasured), and `use_lockfile` needs conditional writes (`If-None-Match`), which the compat API does not document (oracle/terraform-provider-oci#2323, unmeasured here).
**Prevention Rule:** Set `AWS_REQUEST_CHECKSUM_CALCULATION=when_required` in the shell or container env (plus `AWS_RESPONSE_CHECKSUM_VALIDATION=when_required` where barman or the AWS CLI run), keep `skip_s3_checksum = true` and `use_lockfile = false` in every `backend "s3"`, and never run two plans or applies against one state at once; drop an opt-out or turn `use_lockfile` on only after the operator measures it on a scratch key (a write without the env var; `aws s3api put-object --if-none-match '*'` twice).

### ⚠️ Helm chart values are version-bound, and open schemas swallow typos
**Issue:** The approved T038 text spelled Traefik access-log leaf keys the upstream 41.x way (`defaultMode`, `statusCodes: [...]`), but K3s bundles chart 40.1.x, which spells them in lowercase (`logs.access.filters.statuscodes: "400-599"`); its closed `filters` block rejects camelCase, while a mistyped key under an open schema (vault-helm, External Secrets, Reloader; Authentik ships none) renders with exit 0 and is silently ignored.
**Root Cause:** Values keys belong to the chart version actually deployed, `values.schema.json` catches typos only where it sets `additionalProperties: false`, and for K3s-bundled charts `HelmChart` `spec.set` values override `HelmChartConfig` `valuesContent`.
**Prevention Rule:** Take key names from the pinned chart's own `values.yaml`/`values.schema.json`, never from the latest docs; write chart defaults explicitly and assert the rendered manifests (for bundled charts, the live Deployment args) in a static check — a clean render proves nothing.

### ⚠️ Origin mTLS (Cloudflare AOP) refuses every connection that bypasses Cloudflare
**Issue:** Since T043 set Traefik's default `TLSOption` to `RequireAndVerifyClientCert`, every TLS connection that does not come from the Cloudflare edge is refused at the handshake: node-local `curl` probes whose `200` predated T043 now fail by design, and so would any in-cluster caller or uptime check that reaches the origin directly under a public hostname.
**Root Cause:** Only the Cloudflare edge presents the origin-pull client certificate, and the default `TLSOption` covers every websecure router; with the CA Secret missing or misnamed, Traefik cannot build the option (`CAFiles is required`) and every websecure router breaks while pods stay Ready (liveness is the plain-port `/ping`) and the helm Job succeeds.
**Prevention Rule:** In-cluster calls use Service DNS (`<service>.<namespace>.svc`), never a public hostname; the only in-cluster exceptions are the Argo CD and Vault OIDC discovery calls to `auth.`, through Cloudflare (FR-046). Change `clientAuth` only in the order CA Secret → `VerifyClientCertIfGiven` (check `TLSClientSubject` in the access log) → `RequireAndVerifyClientCert`, and judge 443 by edge responses, not pod readiness.

### ⚠️ OpenNext on Workers: page GETs are Worker calls, and the build is Linux-only
**Issue:** Every page GET and every default `next/link` prefetch (two per link — a four-link page reached 9 of the guard's 10 per 30 s) is a billed Worker invocation, and a local Windows `opennextjs-cloudflare build` failed with `Access is denied` at "Bundling the OpenNext server".
**Root Cause:** OpenNext serves prerendered pages from the Worker rather than as static assets, any path listed in `assets.run_worker_first` skips the free asset path, and OpenNext does not guarantee Windows builds (ADR 0004, ADR 0011).
**Prevention Rule:** List only `/api/*` in `run_worker_first`, keep `prefetch={false}` on `next/link` (turning prefetch on is a user decision), and serve icons from `public/`; build and measure the Worker in a Linux container or CI only — Windows results are not authoritative.

<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
at specs/003-platform-foundation/plan.md
<!-- SPECKIT END -->
