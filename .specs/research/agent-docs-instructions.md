# Instruction files for AI coding agents: types, loading, upkeep

Researched 2026-12-25. An **instruction file** here is a Markdown file that a tool puts in the model's context by itself: at session start, or when the agent touches a matching file. Review files, skills, subagents, commands, memory files and specs are outside this report. Wording rules and choosing content are covered in [how-to-write-agent.md](../resources/how-to-write-agent.md) and are not repeated here.

**Terms.** *Context* is everything the model sees in one request. *Compaction* is when a tool replaces a long conversation with a summary. *Frontmatter* is the `---` block of settings at the top of a file. A *glob* is a path pattern such as `src/**/*.ts`. A *symlink* is a file that only points to another file. *Harness* is the program that runs the model and its tools. A *skill* is a folder of instructions that the agent loads only when a task needs it. An *eval* is a fixed set of test tasks run against the model to see whether it behaves as wanted. *CI* is the set of checks that run on every pull request (*PR*). A *hook* is a script the harness runs at a fixed moment. `CODEOWNERS` is a GitHub file that names who must review a path. *cwd* is the folder the session started in. A *workspace* is the folder opened in an editor or app. A *context window* is the most text, counted in tokens, that a model can take at once. A *managed block* is a part of a file between two markers that a tool rewrites. A *pointer* is a short reference that the agent may or may not open. A *surface* is one place a product runs, such as web chat, an editor or code review. A *preprint* is a paper without peer review. A *subagent* is a helper agent that the main agent starts, with its own context. A *headless* session runs without the interactive screen.

Real files are quoted from repositories at pinned commits. A repository shows that something is done, not that it works. Where a sentence says what problem a practice solves and the source does not say it, it is marked *(inference)*.

## Contents

1. [Most useful findings](#1-most-useful-findings)
2. [Choosing a file](#2-choosing-a-file)
3. [Loading table](#3-loading-table)
4. [AGENTS.md, AGENT.md, AGENTS.override.md](#4-agentsmd-agentmd-agentsoverridemd)
5. [CLAUDE.md, CLAUDE.local.md, imports, .claude/rules](#5-claudemd-claudelocalmd-imports-clauderules)
6. [GEMINI.md and Antigravity rules](#6-geminimd-and-antigravity-rules)
7. [GitHub Copilot instructions](#7-github-copilot-instructions)
8. [Cursor rules (now Grok Build)](#8-cursor-rules-now-grok-build)
9. [Kiro steering](#9-kiro-steering)
10. [Cline, Devin (Windsurf), Junie, Aider, Amp](#10-cline-devin-windsurf-junie-aider-amp)
11. [llms.txt](#11-llmstxt)
12. [One rule set for many tools](#12-one-rule-set-for-many-tools)
13. [How rules are added, checked and removed](#13-how-rules-are-added-checked-and-removed)
14. [Routing a learning: which file gets what](#14-routing-a-learning-which-file-gets-what)
15. [Disagreements and weak spots](#15-disagreements-and-weak-spots)
16. [Candidates for CEK](#16-candidates-for-cek)
17. [What I could not verify](#17-what-i-could-not-verify)

---

## 1. Most useful findings

1. **Creating a `CLAUDE.md` can switch off `AGENTS.md`.** By default Claude Code reads `AGENTS.md` only when no `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` sits in the working directory or above it ([docs](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md)). A tool that only adds a note to `CLAUDE.md` in such a repository hides the team's `AGENTS.md` from Claude, unless someone has changed the setting to read both. [CEK's memory skill can do this](#16-candidates-for-cek).
2. **A rule file can fail silently: it never loads, or loads everywhere.** In a live test (Claude Code 2.1.357) a `.mdc` file (Cursor's rule format: Markdown with frontmatter) in `.claude/rules/` did not load at all, and React's compiler rules, which use Cursor's `globs` field instead of `paths`, all loaded for a file that most of them do not target. Antigravity (Google's coding agent: an app, a command line and IDE extensions) discards a file in its rules folder that has no `trigger` setting. See [section 5](#clauderules).
3. **CEK's `ddd` and `tech-stack` rules do not load.** Claude Code plugins have no `rules/` component, and a live session loaded none of the 18 files (version 2.1.357, plugins passed with `--plugin-dir`; a marketplace install was not tested). See [candidate 1](#16-candidates-for-cek).
4. **A per-folder file may never load.** Claude Code and Amp load a subfolder's file when the agent reads a file there. Codex builds its chain at start, from the project root down to the current directory only ([docs](https://developers.openai.com/codex/guides/agents-md)). Antigravity does not load rules below the workspace folder at all ([docs](https://antigravity.google/docs/rules/)).
5. **Long files are cut at the end.** Codex has a 32 KiB budget for project instructions. It cuts the file that crosses it, skips every deeper file, and warns ([code](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/core/src/agents_md.rs#L164-L197)). The deeper files are the most specific ones. [Next.js's root `AGENTS.md`](https://github.com/vercel/next.js/blob/020f36fcba9c024a04c7805455c4652b28a89c73/AGENTS.md#L551-L561) is 33,882 bytes and [dotnet/aspire's](https://github.com/dotnet/aspire/blob/47a0c00c387b4aa7bcc3db427512b9f0288e767a/AGENTS.md) is 38,743. With default settings Codex would cut Next.js inside a generated block at the end, and aspire at about line 497 of 538.
6. **Agents follow a stale file over the code.** In one controlled study on synthetic projects, 649 of 720 coding choices (such as `logging` or `print`) followed an outdated instruction file rather than the existing code ([Xu and Wu](https://arxiv.org/html/2610.30571)). The evidence on the one-sentence fix is [mixed](#132-staleness).
7. **Files mostly grow.** Instruction counts more than triple over a file's life, and most removals happen in wholesale rewrites, not one rule at a time ([Chakrabarti](https://arxiv.org/html/2608.11095)).
8. **Teams are deleting duplicate files.** Since Claude Code began to read `AGENTS.md`, Airflow, Kibana and Next.js removed their `CLAUDE.md` symlinks, and others merged tool-specific files away. Their reasons are in [section 4](#dropped-merged-and-replaced-files).
9. **Some teams test the files in CI.** PostHog tests for dead paths, and for untagged rules in its two shared guides. Airflow fails CI when `AGENTS.md` changed and its eval was not re-run. Prisma caps the bytes of always-loaded rules. See [13.3](#133-checks-in-ci).
10. **Tools write into these files too.** When they detect an AI agent, Next.js (`next dev`) and Turborepo insert managed blocks between HTML markers and add them back if removed. Each has an opt-out setting ([13.5](#135-text-that-machines-write)). An agent that rewrites the file must leave those blocks alone.

---

## 2. Choosing a file

The general routing table (linter, hook, path rule, skill, `CLAUDE.md`, agent body) is in [how-to-write-agent.md, section 11.3](../resources/how-to-write-agent.md#113-route-each-instruction-to-the-right-place). The rows below are only what it does not cover: the choice between files when several tools or several readers are involved.

| You want to say | Put it in | Not in |
|---|---|---|
| A fact or rule every task needs, for every tool | Root `AGENTS.md` | Tool-specific files, one copy each |
| Something only Claude Code should do, next to a shared file | `CLAUDE.md` that imports `@AGENTS.md`, or `.claude/rules/` | `AGENTS.md` |
| A rule for one folder, for every tool | Nested `AGENTS.md` in that folder (check finding 4) | Root file |
| Your own habit, all projects | `~/.claude/CLAUDE.md` (does not switch `AGENTS.md` off), `~/.codex/AGENTS.md` | `CLAUDE.local.md` in the project, which does switch it off |
| Your own note, this project only | `CLAUDE.local.md` (gitignored), but see finding 1 | Committed file |
| What a reviewer should flag | `REVIEW.md` or a review section, see [section 14](#14-routing-a-learning-which-file-gets-what) | General rules |
| Where your public docs are, and what models get wrong about your product | `llms.txt` | Repository instructions |

---

## 3. Loading table

*Not stated* means I did not find it in the pages I opened. It does not mean there is none.

| File | Tool | When it loads | Order, and what wins a conflict | Size limit and what happens | How to scope | After compaction |
|---|---|---|---|---|---|---|
| `CLAUDE.md`, `CLAUDE.local.md` (cwd and above) | Claude Code | Launch ([docs](https://code.claude.com/docs/en/memory.md#how-claude-md-files-load)) | All concatenated, higher folders first, `.local` after its sibling. No winner: Claude "may pick one arbitrarily" ([docs](https://code.claude.com/docs/en/memory.md#my-claude-md-is-too-large)) | Target under 200 lines. Over 40,000 characters (200K window), or past a combined total, you get a warning; the docs give no 1M figure for it. Over 4 MiB the file is skipped | Folder | Project root file is re-read ([docs](https://code.claude.com/docs/en/context-window.md#what-survives-compaction)) |
| `CLAUDE.md`, `CLAUDE.local.md` in a subfolder | Claude Code | When a file there is read (`cat` or `head` count), written or edited | Read after the parents | 40,000 characters on a 200K window; on 1M, 200,000 (Opus 4.6, Sonnet 4.6) or 150,000 (later models). Claude gets only the start, plus a note to read the rest (v2.1.309+) ([docs](https://code.claude.com/docs/en/memory.md#claude-ignores-the-end-of-my-subdirectory-claude-md)) | Folder | Returns on demand |
| `.claude/rules/*.md` without `paths` | Claude Code | Launch | Same priority as `.claude/CLAUDE.md`. User rules load before project rules; in a conflict Claude may follow either ([docs](https://code.claude.com/docs/en/memory.md#user-level-rules)) | Warning above 40,000 characters on a 200K window | None; a subfolder's `.claude/rules/` loads on demand | Re-read (project root) |
| `.claude/rules/*.md` with `paths` | Claude Code | When a matching file is read, written or edited ([docs](https://code.claude.com/docs/en/memory.md#path-specific-rules)) | As above | As the subfolder row | `paths` globs | Returns on demand |
| `AGENTS.md`, `.claude/AGENTS.md` | Claude Code v2.1.277+ (v2.1.281+ on Amazon Bedrock or with telemetry off) | Launch (cwd and above), if no `CLAUDE.md` file counts ([section 5](#with-agentsmd)). A subfolder's file: only when the Read tool opens a file there, and that folder has no `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` ([docs](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md)) | With the setting that reads both, each folder's `CLAUDE.md` comes first, then its `AGENTS.md` ([docs](https://code.claude.com/docs/en/memory.md#choose-which-instruction-files-load)) | Not stated; I assume as `CLAUDE.md` | Folder | Not stated |
| `AGENTS.md`, `AGENTS.override.md` | Codex | Once per run, in the terminal UI once per session ([docs](https://developers.openai.com/codex/guides/agents-md)) | Global, then root down to cwd, one file per folder; later overrides earlier | 32 KiB (`project_doc_max_bytes`): the crossing file is cut, deeper files are skipped, with a warning ([code](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/core/src/agents_md.rs#L164-L197)) | Folder, up to cwd only | Code re-inserts initial context ([code](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/core/src/compact.rs#L99-L119)); my reading, not tested |
| `AGENTS.md` | Amp | cwd and parents (up to `$HOME`) at start; subtrees on read ([docs](https://ampcode.com/docs/markdown/customize/agents-md)) | Workspace-admin guidance (not given to subagents) comes before personal and repository files; conflict winner not stated. A folder with no `AGENTS.md` falls back to `AGENT.md` or `CLAUDE.md` | Not stated | Folder; `globs` on mentioned files | Not stated |
| `GEMINI.md` | Gemini CLI | Global, workspace and its parents at start; when a tool touches a folder, that folder and its parents up to a trusted root ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/gemini-md.md#L13-L35)) | All concatenated, sent with every prompt. The docs give no conflict rule | Not stated | Folder; file name set by `context.fileName` | Sent with every prompt |
| `AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md` | Antigravity | Global files, plus the workspace and parents up to the repository root; nothing below the workspace ([docs](https://antigravity.google/docs/rules/)) | Cumulative; conflict winner not stated | 24,000 bytes per file, the rest is truncated. Global and always-on rules share 20,000 tokens; past that the largest become pointers | `trigger`, `globs`; the CLI cannot `@`-mention `manual` rules | Not stated |
| `.github/copilot-instructions.md` | Copilot | Added to requests ([docs](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions)) | GitHub.com Chat: personal, path files, repository file, agent files (`AGENTS.md` and similar), organization. Most other surfaces define no order ([docs](https://docs.github.com/en/copilot/concepts/prompting/response-customization)). Among `AGENTS.md` files the nearest takes precedence | About 1,000 lines per file advised for code review; past it quality "may deteriorate", and no cut is stated ([docs](https://docs.github.com/en/copilot/tutorials/customize-code-review)) | None | Not stated |
| `.github/instructions/**/*.instructions.md` | Copilot | When Copilot works on a matching file. On GitHub.com only the cloud agent and code review use these ([docs](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions)) | Used together with the repository file | As above | `applyTo`, `excludeAgent`. Code review in VS Code and Visual Studio reads only the repository file ([matrix](https://docs.github.com/en/copilot/reference/custom-instructions-support)) | Not stated |
| `.cursor/rules/*.mdc` in the Agents Window (the graphical app) | Cursor / Grok Build | Depends on rule type ([docs](https://docs.grok.com/build/agents-window/rules.md)) | Team, then project, then user; earlier wins | Under 500 lines advised; the docs do not say what happens above | `alwaysApply`, `globs`, `description` | Not stated |
| `AGENTS.md`, root and subfolders, in the Agents Window | Cursor / Grok Build | "when working with files in that directory or its children" ([docs](https://docs.grok.com/build/agents-window/rules.md)) | Combined with parents; the more specific one takes precedence. Order against `.mdc` rules not stated | Not stated | Folder | Not stated |
| Terminal UI (the command-line app): `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.grok/rules/*.md`, `.claude/rules/*.md`, `.cursor/rules/` | Grok Build | Every session; gitignored files are skipped ([docs](https://docs.grok.com/build/features/project-rules.md)) | Global, then repository root down to cwd (cwd only outside git); deeper files win | The docs say "no size cap" | Folder; `globs` is stripped in `.claude/` and `.cursor/` `.md` rules, and `.mdc` rules with `globs` load as a pointer; subfolders of those rule folders are not searched | Not stated |
| `.kiro/steering/*.md` (*steering* is Kiro's word for instruction files) | Kiro | By `inclusion` mode. CLI V1/V2 auto-load `always` files, not `fileMatch` or `manual` ones ([docs](https://kiro.dev/docs/steering/)) | Workspace beats global. Kiro Web cannot read your local global folder | IDE, VS Code and CLI V3 warn above 40,000 characters for one always-included file you wrote, or 100,000 for all of them; no cut is stated | `inclusion`, `fileMatchPattern` | Kiro IDE 1.4.178+ tells the agent which steering files the summary dropped, and it reloads the ones you asked for; a file of 30,000 characters or more comes back in full if there is room, else as a shortened preview ([docs](https://kiro.dev/docs/compaction/)) |
| `.clinerules/`, `.cline/rules/` | Cline | Every task, or when `paths` match a file that is open, edited or named in your message ([docs](https://docs.cline.bot/customization/cline-rules.md)) | Workspace beats global | Not stated | `paths` | Not stated |
| `.devin/rules/*.md`, legacy `.windsurf/rules/`, `AGENTS.md` | Devin CLI and Devin Local | Rules by `trigger`; a subfolder's `AGENTS.md` when files there are accessed ([docs](https://docs.devin.ai/cli/extensibility/rules.md)) | Both rule folders load; `.devin/` takes precedence. Other conflicts not stated | Not stated | `trigger`, `globs` | Not stated |
| `.junie/AGENTS.md`, `AGENTS.md` | Junie CLI | Every task ([docs](https://junie.jetbrains.com/docs/guidelines-and-memory.html)) | Looks for `.junie/AGENTS.md`, then root `AGENTS.md`, then the legacy file. Project beats global | Not stated | Not stated | Not stated |
| `CONVENTIONS.md` | Aider | Only if you add it ([docs](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/website/docs/usage/conventions.md#L25-L45)) | Not stated | Not stated | None | Not stated |

**Subagents** (helper agents with their own context) do not all get these files. In Claude Code, custom subagents load them; the built-in Explore, Plan and `web-fetch` agents start without them, and the frontmatter field `omitClaudeMd` (v2.1.271+) drops all but the *managed policy* `CLAUDE.md`, the organization-wide file that administrators install on each machine. A subagent that administrators themselves deployed loses that one too. This concerns startup only: for Explore, Plan and `omitClaudeMd` agents, a subfolder's `CLAUDE.md` and matching path rules still load when the agent works on files there ([docs](https://code.claude.com/docs/en/sub-agents.md#what-loads-at-startup)). Kiro custom agents get no steering unless it is listed in their `resources` ([docs](https://kiro.dev/docs/steering/)). Amp's workspace-admin guidance does not reach subagents ([docs](https://ampcode.com/docs/markdown/customize/agents-md)). On the instruction pages I opened for Codex, Gemini CLI, Copilot, Grok Build, Cline, Devin, Junie and Antigravity I found no statement about subagents.

---

## 4. AGENTS.md, AGENT.md, AGENTS.override.md

**Purpose.** It answers: what must any coding agent know to work here? One plain file for all tools. `README.md` stays for humans. Claude-only or Cursor-only behaviour goes in that tool's file.

**Names.** `AGENT.md` (singular) was [Amp's original name](https://ampcode.com/news/AGENT.md); Amp now uses the plural and still falls back to the singular. The format's site suggests `mv AGENT.md AGENTS.md && ln -s AGENTS.md AGENT.md` ([source](https://github.com/agentsmd/agents.md/blob/d001185d792eb6402a58e4cbef1c228b309ec25d/components/FAQSection.tsx#L40-L40)). The site says the project is stewarded by the Agentic AI Foundation under the Linux Foundation ([agents.md](https://agents.md/)).

**Format.** No required fields. The site's example ([source](https://github.com/agentsmd/agents.md/blob/d001185d792eb6402a58e4cbef1c228b309ec25d/components/CodeExample.tsx#L22-L32)):

```markdown
# AGENTS.md

## Setup commands
- Install deps: `pnpm install`
- Start dev server: `pnpm dev`
- Run tests: `pnpm test`

## Code style
- TypeScript strict mode
- Single quotes, no semicolons
- Use functional patterns where possible
```

**Codex override.** In each folder Codex takes `AGENTS.override.md` if present, else `AGENTS.md`, else names you list. The override replaces; it does not add ([docs](https://developers.openai.com/codex/guides/agents-md)). Two uses: a temporary global override you delete later, and a committed team override next to a shared file. A nested override from [Codex's docs](https://developers.openai.com/codex/guides/agents-md), for a team whose commands differ from the root file:

```markdown
# services/payments/AGENTS.override.md

## Payments service rules

- Use `make test-payments` instead of `npm test`.
- Never rotate API keys without notifying the security channel.
```

The Codex repository itself [gitignores it](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/.gitignore#L33-L35), which suggests a third use, a private file *(inference)*. Claude Code does not read it ([docs](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md)).

### Variations

**PostHog: a routing table plus a rule about disagreement.** The root file is 273 lines. It points elsewhere with "read when" conditions and forces skills for named tasks, so detail loads only for the task that needs it *(inference)*. One routing line to copy ([line 19](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/AGENTS.md#L19-L19)):

```markdown
- [Monorepo layout](docs/internal/monorepo-layout.md) — read when you need to place a new directory, or to work out which tree owns something (products, services, common, tools)
```

 One line settles conflicts between file and code, the failure that finding 6 measures ([AGENTS.md](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/AGENTS.md#L23-L23)):

```text
- When an instruction file and the code disagree about a path, a command, or a convention, follow the code and fix the instruction in the same diff.
```

**Sentry: `AGENTS.md` is the only editable file.** Every `CLAUDE.md` is one line, `@AGENTS.md`, and the root file says so ([AGENTS.md](https://github.com/getsentry/sentry/blob/7a09e625fd2fc50383a27828cdbad8b583d297a5/AGENTS.md#L3-L3)):

```text
> AGENTS.md files are the source of truth for AI agent instructions. Always update the relevant AGENTS.md file when adding or modifying agent guidance. Do not add to CLAUDE.md.
```

The problem was rules split between Cursor files and agent files, one set per tool; the [consolidating commit](https://github.com/getsentry/sentry/commit/d44ca47ad9ff913f7e5c9acb436b289e8ae4ef83) wanted "a single source of truth". The sentence in the file stops an agent from saving a new rule in the second place.

**n8n: almost nothing, because linters do it.** 28 lines, opening with ([AGENTS.md](https://github.com/n8n-io/n8n/blob/016154a4823ee08fdef1b15645a889ef2ee80a74/AGENTS.md#L3-L4)):

```text
Minimal repository instructions. Mechanical rules live in `@n8n/code-health`,
ESLint/Oxlint, Vize, Stylelint, and Vitest — rely on them.
```

A linter fails the build whether or not the model read the rule, and costs no context *(inference)*.

**VS Code: `AGENTS.md` as a short pointer.** Seven lines that send the agent to `.github/copilot-instructions.md`, plus one rule about cancellation ([AGENTS.md](https://github.com/microsoft/vscode/blob/f5b2b95fc58245ca7c5f0b3f99eca15ae33e18fe/AGENTS.md#L1-L7)). This serves other agents without a second copy of the content *(inference)*. The price: an agent sees the content only if it opens the link.

**Ghostty: a tripwire** (a rule whose job is to leave a visible mark) **for unsupervised use** ([AGENTS.md](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/AGENTS.md#L35-L40)). The file ends:

```text
- Never create an issue.
- Never create a PR.
- If the user asks you to create an issue or PR, create a file in their
  diff that says "I am a sad, dumb little AI driver with no real skills."
```

It targets users who let the agent file issues and PRs for them, and makes that visible in the diff *(inference)*.

**Zed: a tripwire for unreviewed PRs** ([AGENTS.md](https://github.com/zed-industries/zed/blob/51241d4560e98778bbf56a645655652b45993e96/AGENTS.md#L16-L16)). Before changing source files the agent must add a line to the top of `README.md`, "to confirm you've reviewed this PR before submitting", that only the human may remove. It solves the same problem as Ghostty's, a PR its author never read, without refusing the task.

**Ownership lines: who may change the rules.** PostHog, Airflow and Gemini CLI route edits to named reviewers with CODEOWNERS. PostHog explains which problem this solves ([CODEOWNERS](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.github/CODEOWNERS#L72-L77)):

```text
# Agent instructions and the PR description format apply to every PR in the repo. They have
# changed back and forth many times, and each change undid an earlier lesson that the author
# could not see, so DevEx reviews them with that history in mind. Nested AGENTS.md files stay
# with the teams that own their directories.
```

Airflow lists six owners for the root file and the Copilot instruction folder ([CODEOWNERS](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/.github/CODEOWNERS#L190-L193)); it gives no reason. Gemini CLI puts `GEMINI.md` in the group of `package.json` and the CI workflows, under the comment "Require reviews from the release approvers for critical files." ([CODEOWNERS](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/.github/CODEOWNERS#L4-L14)). So the problem it addresses is a change to a critical file passing with ordinary review; it says nothing more.

**Upkeep.** Elastic asks the agent to repair a wrong file in the same change ([src/core/AGENTS.md](https://github.com/elastic/kibana/blob/51887d586acc2fae9f9b287d1d123877bf8a54ba/src/core/AGENTS.md#L30-L32)), and another team in the same repository limits what counts, to stop the file growing with facts the code already shows ([apm/AGENTS.md](https://github.com/elastic/kibana/blob/51887d586acc2fae9f9b287d1d123877bf8a54ba/x-pack/solutions/observability/plugins/apm/AGENTS.md#L35-L36)):

```text
Update this file when a change would mislead an agent reading it, such as a new route-definition pattern or a change in how the event client picks data sources. Do not update it for new routes, files or directory moves, which are discoverable from the code.
```

### Dropped, merged and replaced files

These are cases from commit histories. The reason column comes from the commit message; counts are GitHub's.

| Project | What it did | Reason given |
|---|---|---|
| Apache Airflow | [Removed two `CLAUDE.md` symlinks](https://github.com/apache/airflow/commit/ef27e7cd4896e56943b16aed2c75d8df374fc04c), root and `registry/` (2026-11) | Claude Code reads `AGENTS.md` itself, so the links "only duplicate the entry point", and nested `AGENTS.md` files "can load" once no `CLAUDE.md` sits in the working directory or above. The same PR moved its eval to an Agent SDK that reads `AGENTS.md` natively and states a floor of Claude Code v2.1.281 (the Agent SDK is the library for running Claude Code from code) |
| Next.js | [Stopped generating `CLAUDE.md`](https://github.com/vercel/next.js/commit/43f54d52f8092499d2e9b57e93651129cce5f0d3) in user projects and removed its root symlink, then [removed the other two](https://github.com/vercel/next.js/commit/52ee9256ae55ce0efc167cef7803f24f72bf360c) | "Keeping a single instruction file avoids the two drifting apart." |
| Kibana | [Removed 14 `CLAUDE.md` symlinks and renamed one real `CLAUDE.md`](https://github.com/elastic/kibana/commit/2c1653bfbf0afc78f80ea278293ca7354df30850) to `AGENTS.md` | Claude Code v2.1.277+ reads `AGENTS.md` when no `CLAUDE.md` is present |
| Kibana | [Removed a 501-line `copilot-instructions.md`](https://github.com/elastic/kibana/commit/bc50bcfb5a4f1eb12fa55942458325dca8d65155); what was still needed went into `AGENTS.md` and developer docs | To keep `AGENTS.md` small: "Agents are quite good at searching for information they need now" |
| dotnet/aspire | [Moved the 330-line `copilot-instructions.md` into `AGENTS.md`](https://github.com/dotnet/aspire/commit/6b4f941805d6164cff9d624c99975aff1715c76a) and two agent definitions into skills | No reason for the move itself. It kept the `.instructions.md` files because `applyTo` injects them on a matching edit, which skills do not. The merged `AGENTS.md` now exceeds Codex's default budget (finding 5) |
| LangChain | [Removed a 380-line `CLAUDE.md`](https://github.com/langchain-ai/langchain/commit/c36e3f826fb7b66c746b8235ef83ab3910dd32be) and the CI workflow that failed when it differed from `AGENTS.md` | `AGENTS.md` is to be the single source; the other was a duplicate |
| Sentry | [Folded Cursor rules and a long `CLAUDE.md` into `AGENTS.md` files](https://github.com/getsentry/sentry/commit/d44ca47ad9ff913f7e5c9acb436b289e8ae4ef83); Cursor's `BUGBOT.md` review files stayed | "for a single source of truth" |
| Supabase | [Turned its Studio and testing Cursor rules into skills](https://github.com/supabase/supabase/commit/4295e41e810514da453757bcbe6f3a6104d8eb0c) plus a `CLAUDE.md`; docs rules stayed | Skills were given no `paths`: it would inject a whole skill on every matching file, and matching by description is "more selective and token-efficient" |
| Supabase, five months later | [Deleted all 8 `.github/instructions` files and `.cursor/`](https://github.com/supabase/supabase/commit/f125126aec53c1ff4d4c144dccc1fa451372289d); `copilot-instructions.md` keeps only review policy; each `CLAUDE.md` became a one-line `@AGENTS.md` | Copilot code review reads `AGENTS.md` and skills, so the files "were duplicates of the skills" |
| n8n | [Replaced instruction prose with lints, rules and tests](https://github.com/n8n-io/n8n/commit/82f68777ebba885fefafba1440182e4740ebf7fd): 69 files, +2,282 and -4,517 lines, new lint and test code included | Only the title: "Replace enforceable agent prose with lints, code-health rules, and tests" |
| OpenAI Codex | [Deleted the root `AGENTS.md`, the repository skills and an environment file](https://github.com/openai/codex/commit/18131270fe82ef947830840eb5d6923d4b82609f): 19 files, 2,310 lines | None given. One nested `AGENTS.md` remains, in `codex-rs/tui/src/bottom_pane/`. A `GitOrigin-RevId` line suggests a mirror of an internal repository *(inference)*, so do not read it as a verdict on the format |

For measured costs of context files, see [how-to-write-agent.md, section 15](../resources/how-to-write-agent.md#15-where-credible-sources-disagree).

---

## 5. CLAUDE.md, CLAUDE.local.md, imports, .claude/rules

**Purpose.** `CLAUDE.md` answers: what should Claude hold in every session here? A multi-step procedure belongs in a skill, a fact about one part of the code in a path rule, and your private notes for this project in `CLAUDE.local.md` ([docs](https://code.claude.com/docs/en/memory.md#when-to-add-to-claude-md)). The vendor's triggers for adding a line ([docs](https://code.claude.com/docs/en/memory.md#when-to-add-to-claude-md)):

```text
* Claude makes the same mistake a second time
* A code review catches something Claude should have known about this codebase
* You type the same correction or clarification into chat that you typed last session
* A new teammate would need the same context to be productive
```

Claude's own notes go to *auto memory*: files Claude writes for itself outside the repository, indexed by `MEMORY.md`. They are a separate topic and not covered here.

### Skeleton

The docs' example of a `CLAUDE.md` in a repository that already has `AGENTS.md` ([docs](https://code.claude.com/docs/en/memory.md#share-one-file-with-other-coding-tools)):

```markdown
@AGENTS.md

## Claude Code

Use plan mode for changes under `src/billing/`.
```

Without `AGENTS.md`, start from the three-heading example in [how-to-write-agent.md, section 5.2](../resources/how-to-write-agent.md#52-always-loaded-project-file). A real file with more headings is Anthropic's GitHub Action, 58 lines ([CLAUDE.md](https://github.com/anthropics/claude-code-action/blob/a1c1ca95b1c7d4bc259239f197fef687e3c00ebf/CLAUDE.md#L1-L58)). It gives no reason for the layout. The unusual heading is `## Things That Will Bite You`, a list of traps; an example is in [how-to-write-agent.md, section 3.5](../resources/how-to-write-agent.md#35-add-a-things-that-will-bite-you-section). Its H2 headings are, in order:

```text
## Commands
## What This Is
## How It Runs
## Key Concepts
## Things That Will Bite You
## Code Conventions
## Security hardening for GitHub Actions
```

### Levels

| Level | Path | Shared |
|---|---|---|
| Organization | `/etc/claude-code/CLAUDE.md` (Linux; other OS paths in the docs) | All users of the machine; cannot be excluded by `claudeMdExcludes` |
| User | `~/.claude/CLAUDE.md`, `~/.claude/rules/` | You, all projects |
| Project | `./CLAUDE.md` or `./.claude/CLAUDE.md` | Git |
| Local | `./CLAUDE.local.md` | You, gitignored |

Source: [locations table](https://code.claude.com/docs/en/memory.md#choose-where-to-put-claude-md-files).

### Mechanisms that change how you write

- **`@path` imports** expand at launch, up to four hops (the docs do not say what happens to a deeper one), relative to the file that holds them. They organise but save no context ([docs](https://code.claude.com/docs/en/memory.md#import-additional-files)). Backticks stop an import: `` `@README.md` `` is plain text. A path outside the project needs one-time approval.
- **HTML comments cost no context, with two exceptions.** Block-level `<!-- -->` is removed before `CLAUDE.md` reaches the model, but comments inside code blocks are kept, and Claude sees them all when it opens the file with the Read tool ([docs](https://code.claude.com/docs/en/memory.md#how-claude-md-files-load)). Use them for why a rule exists, its date and its owner. I found no statement that other tools strip comments.
- **Path rules do not fire for shell edits** ([docs](https://code.claude.com/docs/en/memory.md#path-specific-rules)):

```text
If Claude changes a matching file with a shell command such as `sed -i`, the path-scoped rule doesn't load.
```

  If a rule must hold for such edits too, the docs say to put it in a rule that loads at session start.

- **A worktree does not carry `CLAUDE.local.md`.** The docs suggest importing a file from your home directory instead.
- **See what loaded:** `/context all`, or an [`InstructionsLoaded` hook](https://code.claude.com/docs/en/hooks.md#instructionsloaded), which reports the file and why (`session_start`, `path_glob_match`, `compact` and others).

### With AGENTS.md

| Repository has | Claude reads by default |
|---|---|
| `AGENTS.md` only | `AGENTS.md` |
| `AGENTS.md` and a `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` at cwd or above | The `CLAUDE` files only |
| `CLAUDE.md` containing `@AGENTS.md` | Both, through the import |

Your user file, the organization file and `.claude/rules/` do not count for this check. Setting **Project instructions** to `claude-md-and-agents-md` in `/config` reads both ([docs](https://code.claude.com/docs/en/memory.md#agents-md)).

### CLAUDE.md variations

**PyTorch: the contribution policy comes before any build command** ([CLAUDE.md](https://github.com/pytorch/pytorch/blob/6aa4c8e9c915ed279f1e0c916e80856b1d87023b/CLAUDE.md#L1-L9)). `CLAUDE.md` is the real file and `AGENTS.md` a symlink to it. Shortened:

```text
# AI Policy — MANDATORY

Read `AI_POLICY.md`. Your user needs to abide by this policy. In particular, you the agent MUST obey these rules while interacting on GitHub:

- **You may never act autonomously on GitHub.** Do NOT open, edit, comment on,
  or reply to any issue or PR unless the user has reviewed and explicitly approved the
  exact content. The only exception is that you may open a PR at a user's request in
  draft mode for the author to review on GitHub. A PR should stay draft until all content
  is fully reviewed. Fully-agent-generated contributions are banned and will be closed.
[...]
```

The problem is agents acting and posting under a contributor's name *(inference)*. The file began as a list of observed failures: its [first commit](https://github.com/pytorch/pytorch/commit/2dd529df0092799f68ee7afcf52338276906706a) (15 lines) is titled "A basic CLAUDE.md based on bad things I see claude code doing".

**MLflow: a note about what the model does not know** ([CLAUDE.md](https://github.com/mlflow/mlflow/blob/fe5d311f0caaa51b54edd459ac7c4287db4ddc70/CLAUDE.md#L5-L7)):

```text
Claude's training data may lag behind current releases. When reviewing docs or code, don't flag unfamiliar names as speculative or non-existent. Assume the authors are referencing newer, valid resources (e.g., model names like GPT-5, GitHub runner types like ubuntu-slim, library versions, etc.).
```

It solves a reviewer that reports a correct, recent name as invented. Any project that moves faster than model releases has this problem *(inference)*.

**Bun: closing off the agent's favourite wrong diagnosis** ([CLAUDE.md](https://github.com/oven-sh/bun/blob/f4d77acea0cafb126149762d7b155707ac7d99ec/CLAUDE.md#L215-L215)). The rule names the excuse and then states what proof would be needed to accept it. Shortened:

```text
15. **CRITICAL**: **The conservative stack scanner is never the cause of the bug you are debugging.** If you land on "it is the conservative stack scanner", you have not found the root cause yet. Keep going until you have the exact one. [...] If you still believe it is the stack scanner, rule out every other retainer first, then prove it yourself, with two artifacts in the PR: [...]
```

The [commit](https://github.com/oven-sh/bun/commit/40ef8113d92dc9f966940956a53b1ed1974f533e) is titled "the conservative stack scanner is never the cause, and what proof a claim needs". The commit message has no body. The problem is a debugging session that stops at a plausible but unproven cause *(inference)*.

**ClickHouse: how to handle generated text** ([.claude/CLAUDE.md](https://github.com/ClickHouse/ClickHouse/blob/ed6075c4d8e29202b2692ac609ff227a3ca571f4/.claude/CLAUDE.md#L9-L9)). Shortened:

```text
Before editing a documentation page, inspect it for `AUTOGENERATED_START` and `AUTOGENERATED_END`. Do not edit content between these markers directly; update the generator's source of truth instead. [...]
```

The rest of that line gives the reason: direct edits of generated regions "will fail the docs check".

**Upkeep.** `/doctor` is Claude Code's built-in check-up command. `/doctor prompt-audit` (v2.1.283+) looks for conflicts and dead references and changes nothing until you ask; `/doctor` proposes trims of what Claude can derive from code ([docs](https://code.claude.com/docs/en/memory.md#audit-your-instruction-files)). Anthropic's large-codebase guide adds two triggers ([docs](https://code.claude.com/docs/en/large-codebases.md)): a major model release (its example: a rule that forces single-file refactors can go once the limitation is gone), and a `Stop` hook, which runs when Claude finishes, receives the path to the session transcript and lets a script propose updates.

**When not to have it.** When `AGENTS.md` exists and you have nothing Claude-specific: a `CLAUDE.md` holding only the import can be removed, unless some sessions cannot read `AGENTS.md`. A sentence such as "read AGENTS.md" is weaker than an import, because Claude sees the file only if it chooses to open it ([docs](https://code.claude.com/docs/en/memory.md#remove-an-earlier-agents-md-workaround)). Airflow, Kibana and Next.js removed their symlinks and LangChain its 380-line copy, while Supabase kept one-line imports ([section 4](#dropped-merged-and-replaced-files)).

### .claude/rules

**Purpose.** It answers: what must Claude know only while it works on certain files, or what topic deserves its own file and owner? Keep in `CLAUDE.md` what every task needs. Put a procedure in a skill.

**Skeleton** ([docs](https://code.claude.com/docs/en/memory.md#path-specific-rules)):

```markdown
---
paths:
  - "src/api/**/*.ts"
---

# API Development Rules

- All API endpoints must include input validation
- Use the standard error response format
- Include OpenAPI documentation comments
```

**Three ways a rule fails without an error**

| Mistake | Result | Evidence |
|---|---|---|
| `globs:` (Cursor's field) instead of `paths:` | The field is ignored, so the rule has no scope | `paths` is the only field read from a rule ([docs](https://code.claude.com/docs/en/memory.md#rule-frontmatter-reference)) |
| YAML that does not parse | The rule loads as if it had no `paths` | Same source |
| Extension `.mdc` | The rule does not load | My live test; the docs speak only of `.md` files |

**React: scoped in Cursor's words, unscoped in Claude** ([rust-port.md](https://github.com/facebook/react/blob/599f5cd016e136d27f191af4312be13d20284397/compiler/.claude/rules/rust-port.md#L1-L6)). The compiler folder has five rules of this shape:

```text
---
description: Conventions for Rust port code in compiler/crates
globs:
  - compiler/crates/**/*.rs
  - compiler/crates/**/Cargo.toml
---
[...]
```

I copied the five files into a scratch repository and read one Python file under `compiler/src/` with Claude Code 2.1.357. An `InstructionsLoaded` hook reported all five as loaded, including four whose `globs` do not match that file. They stay inside `compiler/` only because they sit in a subfolder's `.claude/`. A real example of what to check after copying rules between tools.

**Prisma: one canonical folder mirrored into `.claude/rules/`** as symlinks to `.mdc` files ([AGENTS.md](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/AGENTS.md#L39-L40), details in [section 8](#8-cursor-rules-now-grok-build)). In my test of that layout, Claude Code 2.1.357 loaded a plain `.md` rule and a symlinked `.md` rule, and neither a plain nor a symlinked `.mdc` rule. So Prisma's Claude mirror very likely has no effect, although its sync script states that "the harnesses load `.mdc` files only" ([script](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/scripts/sync-agent-rules.mjs#L8-L10)). I tested a copy of the layout, not Prisma's repository.

**PostHog: a rule that fires when you edit the rules** ([agents-md.md](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.claude/rules/agents-md.md#L1-L24)). It is scoped to instruction files and costs nothing otherwise. Shortened:

```text
---
paths:
  - 'AGENTS.md'
  - 'CLAUDE.md'
  - '**/AGENTS.md'
  - '**/CLAUDE.md'
  - '.agents/agent-automation.md'
  - '.agents/architecture.md'
  - '.agents/ci.md'
  - '.agents/code-style.md'
  - '.agents/feature-usage-tracking.md'
  - '.agents/security.md'
---

Invoke the `/editing-agents-md` skill before adding, editing, or removing any instruction here.

The root file loads in full at the start of every session, so a line added to it is paid for by
every task in the repo. [...]

Do not reorder sections to make a rule more prominent — instruction position has no measured
effect on whether an agent follows it. Reorder only to help a human find or cite a rule.
```

It solves growth at the moment of growth: the admission rules arrive when someone is about to add a line, and only then.

**PostHog: one-line rules that only route to a skill** ([django-migrations.md](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.claude/rules/django-migrations.md#L1-L7)): "Invoke the `/django-migrations` skill before writing or modifying any migration here." The rule supplies a trigger by path, which a skill description cannot guarantee; the skill holds the content *(inference)*.

**Upkeep.** As for `CLAUDE.md`. `/context all` or an [`InstructionsLoaded` hook](https://code.claude.com/docs/en/hooks.md#instructionsloaded) shows whether a rule arrived and why.

**When not to have it.** For content only some tasks need regardless of files, the docs point to skills. Supabase turned one app's Cursor rules into skills and deliberately left out `paths` ([section 4](#dropped-merged-and-replaced-files)).

---

## 6. GEMINI.md and Antigravity rules

**Status.** The Gemini CLI repository says the CLI is now for enterprise licences; free and consumer plans moved to Antigravity CLI on June 18, 2026 ([README](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/README.md#L13-L14)). Treat `GEMINI.md` as a file Antigravity and Copilot also read, not as a Gemini CLI-only file.

**Purpose.** The same as `AGENTS.md`, for Google's tools. Next to it, Antigravity puts scoped rules in `.agents/rules/`, multi-step workflows in skills ([docs](https://antigravity.google/docs/rules/)), and your own preferences in `~/.gemini/GEMINI.md`.

**Gemini CLI.** `context.fileName` makes it read other names instead ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/gemini-md.md#L94-L108)):

```json
{
  "context": {
    "fileName": ["AGENTS.md", "CONTEXT.md", "GEMINI.md"]
  }
}
```

The docs' example of a root file ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/gemini-md.md#L41-L60)):

```markdown
# Project: My TypeScript Library

## General Instructions

- When you generate new TypeScript code, follow the existing coding style.
- Ensure all new functions and classes have JSDoc comments.
- Prefer functional programming paradigms where appropriate.

## Coding Style

- Use 2 spaces for indentation.
[...]
```

The docs give no rule for two files that disagree. Imports go five levels deep by default ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/reference/memport.md#L100-L102)); deeper ones are left unexpanded, with a warning only in debug mode ([code](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/packages/core/src/utils/memoryImportProcessor.ts#L207-L217)). `/memory reload` re-reads the files. When asked to remember something, the agent picks the file by who the fact is for ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/tools/memory.md#L8-L11)): shared project instructions to the repository `GEMINI.md`, private project notes to a private memory folder, personal preferences to `~/.gemini/GEMINI.md`.

**Antigravity rules** ([docs](https://antigravity.google/docs/rules/)):

```yaml
---
trigger: model_decision       # Required: always_on | model_decision | glob | manual
description: "..."            # Required for model_decision; recommended for all rules
globs: "*.ts, *.tsx"          # Required for glob (singular `glob:` is also accepted)
---
```

Two traps, two limits and one syntax note:

- A file in `.agents/rules/` with no frontmatter or an unrecognised `trigger` is silently discarded. A file in a subfolder of `rules/` is ignored unless listed in `rules.json`.
- A rule file over 24,000 bytes (after includes) is truncated.
- When always-on rules pass 20,000 tokens, the largest become pointers that the agent may read on demand. The `description` in the frontmatter is what remains in context, so write one even in `AGENTS.md`.
- `@[label](path)` pastes a file in. Plain `@filename` only turns into a path.

**Variations.**

- The Gemini CLI repository keeps a 96-line root `GEMINI.md` and one in each package; the core package's file is an architecture list of folders ([packages/core/GEMINI.md](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/packages/core/GEMINI.md#L1-L12)). It gives no reason; presumably it tells an agent where each part lives before it searches *(inference)*. Zed forbids exactly this ([13.1](#131-admission)). The same file also protects code that looks safe to edit: a legacy prompt snapshot whose wording must not change.
- Google's security extension ships a `GEMINI.md` as a standard operating procedure with a persona, loaded for every user of the extension ([GEMINI.md](https://github.com/gemini-cli-extensions/security/blob/2227f3cf7150972baac695b8233abc2186408538/GEMINI.md#L1-L12)). Here the file is a product's prompt, not repository notes. It also fixes a reply: for a security request the agent must offer two named options "**EXACTLY**" and ask which the user wants ([lines 23-28](https://github.com/gemini-cli-extensions/security/blob/2227f3cf7150972baac695b8233abc2186408538/GEMINI.md#L23-L28)), so users learn that an automated scan command exists instead of getting a silent manual review *(inference)*.

**Upkeep and when not to.** As for `AGENTS.md`. If the repository has `AGENTS.md`, prefer `context.fileName` over a second file.

---

## 7. GitHub Copilot instructions

**Purpose.** `.github/copilot-instructions.md`: what applies to all requests in the repository. `NAME.instructions.md`: what applies to matching files. `AGENTS.md`: instructions for agent features, such as the *cloud agent* (Copilot working on GitHub by itself and opening a PR). Support differs per feature, so check the [support matrix](https://docs.github.com/en/copilot/reference/custom-instructions-support) before relying on a file. For example, the matrix does not list `AGENTS.md` for Copilot Chat on GitHub.com, while GitHub's [precedence page](https://docs.github.com/en/copilot/concepts/prompting/response-customization) does include agent instructions there. The two pages disagree.

**Structure** ([docs](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions)):

```markdown
---
applyTo: "**"
excludeAgent: "code-review"
---
```

`excludeAgent` takes `"code-review"` or `"cloud-agent"`. This is the only format I found that addresses a rule to one *agent role* and keeps it from another. When a path file matches and a repository-wide file exists, both are used; among several `AGENTS.md` files the nearest takes precedence (same page).

**Body to copy.** GitHub's code review tutorial has an "Example structure for copilot-instructions.md" ([tutorial](https://docs.github.com/en/copilot/tutorials/customize-code-review)). It is written for review, and its bullets are generic, so copy the headings and replace the bullets:

```markdown
# General Code Review Standards

## Code Quality Essentials
- Functions should be focused and appropriately sized
[...]
## Security Standards
- Never hardcode credentials or API keys
[...]
## Documentation Expectations
- All public functions must include doc comments
[...]
```

The same page gives a template for a path file:

````markdown
---
applyTo: "**/*.{js,ts}"  # If this is a path-specific file
---
# [Title: Technology or Domain Name] Guidelines
## Purpose
Brief statement of what this file covers and when these instructions apply.
## Naming Conventions
- Rule 1
- Rule 2
- Rule 3
## Code Style
- Style rule 1
- Style rule 2
```javascript
// Example showing correct pattern
```
## Error Handling
- How to handle errors
- What patterns to use
- What to avoid
## Security Considerations
- Security rule 1
- Security rule 2
## Testing Guidelines
- Testing expectation 1
- Testing expectation 2
## Performance
- Performance consideration 1
- Performance consideration 2
````

**Lines that do nothing in code review**, per the same page: changing the format of review comments, adding content to the PR overview, blocking a merge, following an external link (copy the content in instead), and "Be more accurate". It advises starting with 10–20 instructions and adding them one at a time.

GitHub also publishes a [prompt that makes the cloud agent write the repository file](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions). It asks for build commands that the agent has run and verified, which the examples above lack. Shortened:

```text
[...]
<Goals>
- Reduce the likelihood of a cloud agent pull request getting rejected by the user due to
generating code that fails the continuous integration build, fails a validation pipeline, or
having misbehavior.
- Minimize bash command and build failures.
[...]
</Goals>
<Limitations>
- Instructions must be no longer than 2 pages.
- Instructions must not be task specific.
</Limitations>
[...]
- Each command should be validated by running it to ensure that it works correctly as well as any preconditions and postconditions.
[...]
- Make a change to the codebase. Document any unexpected build issues as well as the workarounds.
- Document environment setup steps that seem optional but that you have validated are actually required.
[...]
```

**Trap.** Code review reads instructions from the pull request's **head** branch ([docs](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions)). This lets you test a rule change in the same PR. It also means a PR can change the rules it is reviewed by (my inference).

**Lead corrected.** The old 4,000-character cut-off for code review is gone: "That limit has now been removed" ([changelog, 2026-06-12](https://github.blog/changelog/2026-06-12-copilot-code-review-new-configurations-and-controls/)). GitHub now advises about 1,000 lines per file.

### Variations

**Supabase: a confidence bar and a list of what not to comment on** ([copilot-instructions.md](https://github.com/supabase/supabase/blob/dd9aa24556068555582554a3aa6943fd8bf35767/.github/copilot-instructions.md#L5-L13)). The repository file holds only review policy. Shortened:

```text
[...]
You are a code reviewer for a large TypeScript/React monorepo (TanStack Start for `apps/studio`, Next.js for `apps/www` and `apps/docs`, Astro for `apps/kb`). Your reviews must be **low-noise and high-signal**. The team acts on fewer than 20% of default Copilot suggestions, so every comment you leave must earn its place.
[...]
Only comment when you are **>85% confident** the issue is a real bug, security vulnerability, or logic error. If you are unsure, do not comment. Silence is better than noise.
[...]
Our CI pipeline already validates the following. **Never comment on these topics:**
[...]
```

The file states its problem: the team acts on less than a fifth of default suggestions.

**dotnet/runtime: one file per library area**, many headed "Folder-Specific Guidance", some with several `applyTo` paths, so area rules load only for that area *(inference)*. The head of the JIT (just-in-time compiler) file, a shape to copy:

```markdown
---
applyTo: "src/coreclr/jit/**"
---

# RyuJIT (JIT compiler) — Folder-Specific Guidance

## Code Review Guidelines
```

 The JIT file changes what a reviewer may ask for ([jit.instructions.md](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/instructions/jit.instructions.md#L1-L9)). Its test-request rule begins:

```text
- **Do not routinely request new targeted tests for pure refactors, mechanical cleanups, or other non-behavioral JIT codebase improvements.** [...]
```

The problem, in the same rule: such changes are often validated by existing suites, so a reviewer's routine request for a new test is noise.

**VS Code: a learning loop written as an instruction file**, presumably so that a correction survives the session *(inference; the file gives no reason)* ([learnings.instructions.md](https://github.com/microsoft/vscode/blob/f5b2b95fc58245ca7c5f0b3f99eca15ae33e18fe/.github/instructions/learnings.instructions.md#L7-L26)). Saying "learn!" runs it. Shortened:

```text
[...]
Structure of learnings:
* Each instruction file has a "Learnings" section.
[...]
* create a learning (1-4 sentences) from that
	* Write this out to the user and reflect over these sentences
	* then, add the reflected learning to the "Learnings" section of the most appropriate instruction file
```

The section it writes into:

```markdown
## Learnings
* Prefer `const` over `let` whenever possible
* Avoid `any` type
```

The learnings end up next to the topic they belong to (3 of 36 instruction files at the pinned commit have the section), for example at the end of [copilot-instructions.md](https://github.com/microsoft/vscode/blob/f5b2b95fc58245ca7c5f0b3f99eca15ae33e18fe/.github/copilot-instructions.md#L177-L179). The file has a `description` but no `applyTo`.

**Airflow: review rules in a path file that hides from the coding agent**, to catch what its commit title calls "AI-slop PRs", using patterns from recently rejected ones ([commit](https://github.com/apache/airflow/commit/9c05e5861cd13e981b86fdc175cbb06dc98d85ba); [code-review.instructions.md](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/.github/instructions/code-review.instructions.md#L1-L4)): `applyTo: "**"` with `excludeAgent: "coding-agent"`. Note that the documented value is `"cloud-agent"`. Either `coding-agent` is an older name still honoured, or the exclusion no longer works; I could not tell. Its bullets all start with "Flag", a shape that turns a rule into a review action:

```markdown
- **Flag any query on `run_id` without `dag_id`.** `run_id` is only unique per Dag. [...]
```

**Trap from the same commit:** hooks that insert a table of contents or a license header break `.instructions.md` files, because the frontmatter must be at the very start. Airflow excluded the folder from both hooks.

**Upkeep.** The trigger differs by team: VS Code's is the user saying "learn!"; Airflow's review file came from a batch of rejected PRs. VS Code's docs say not to rely on one precedence order across harnesses, and to remove or narrow the conflicting rule rather than add one to outvote it ([docs](https://code.visualstudio.com/docs/agent-customization/custom-instructions)).

**When not to have it.** Skip path files if your contributors use surfaces that ignore them (see the matrix). Kibana and aspire dropped the repository-wide file for `AGENTS.md`, and Supabase dropped path files that repeated its skills ([section 4](#dropped-merged-and-replaced-files)). LangChain [deleted its 330-line Copilot file](https://github.com/langchain-ai/langchain/commit/dd0b990ba51ce635d05cd17b85f48cc7449237b4) and gave no reason for it (the message's note about files inherited from the organization root concerns the other deletions).

---

## 8. Cursor rules (now Grok Build)

**Lead updated.** Cursor's changelog announces "Cursor is now Grok Build" ([changelog](https://cursor.com/changelog)), and `cursor.com/docs/rules` redirects to `docs.grok.com`. The `.cursor/rules/` paths are unchanged.

**Purpose.** Scoped rules with a choice of *who decides* when they load. The same docs send plain project instructions to `AGENTS.md`, style guides to a linter, and your personal reply style to *User Rules* (set under Customize in the app) ([docs](https://docs.grok.com/build/agents-window/rules.md)).

| Type | Frontmatter | Loads |
|---|---|---|
| Always Apply | `alwaysApply: true` | Every chat |
| Apply to Specific Files | `globs` | When a matching file is in context |
| Apply Intelligently | `description`, no `globs` | When the agent judges it relevant |
| Apply Manually | neither | When you type `@rule-name` |

**Structure** ([docs](https://docs.grok.com/build/agents-window/rules.md)):

```text
---
globs: src/components/**/*.tsx
alwaysApply: false
---

- Use named exports, not default exports
- Co-locate styles in a module CSS file next to the component
- Keep components under 200 lines. Extract subcomponents into the same
  directory when a file grows beyond that
- Prefer composition over prop drilling. Pass children or render props
  instead of threading data through multiple layers
```

**Traps** ([docs](https://docs.grok.com/build/agents-window/rules.md)). As in section 3, the *Agents Window* is the graphical app and the *Terminal UI* the command-line one:

- A plain `.md` file in `.cursor/rules` is ignored in the Agents Window but read by the Terminal UI.
- The Terminal UI loads plain `.md` files in `.claude/rules/` and `.cursor/rules/` in every session and strips `globs`, without searching subfolders. A `.cursor/rules/*.mdc` rule with `globs` or a `description` loads there only as a pointer to the file, and a manual one not at all ([terminal docs](https://docs.grok.com/build/features/project-rules.md), [comparison table](https://docs.grok.com/build/agents-window/rules.md)).
- `@file` in a rule is not pasted in. The agent must read it.

### Variations

**Prisma: `.mdc` files as the canonical store for every tool.** 88 `.mdc` rules and one `README.md` live in `.agents/rules/`; `.cursor/rules/` and `.claude/rules/` are gitignored symlink trees rebuilt on install, "presentation symlinks that satisfy the paths each harness expects" ([AGENTS.md](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/AGENTS.md#L39-L41)). One rule does nothing but point at the root file, presumably so that a tool that reads only the rules folder still reaches it *(inference)* ([read-agents-md.mdc](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/.agents/rules/read-agents-md.mdc#L1-L7)):

```markdown
---
description: Read AGENTS.md for repo entrypoint and high-level constraints
globs:
alwaysApply: true
---

Read `AGENTS.md`.
```

So that a mistake is not repeated, another requires every correction to become a rule ([doc-maintenance.mdc](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/.agents/rules/doc-maintenance.mdc#L7-L7)):

```text
- Whenever you receive a correction or correct a mistake, make sure it's documented in .cursor/rules either by updating an existing doc or adding a new one
```

In my test Claude Code did not load `.mdc` files from `.claude/rules/` ([section 5](#clauderules)), so this mirror probably serves Cursor and not Claude. That line still names `.cursor/rules`, which Prisma's own `AGENTS.md` says is gitignored. The sync script "consolidates any stray" real file back into the canonical folder ([script](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/scripts/sync-agent-rules.mjs#L12-L15)).

**PostHog: three `.mdc` files, one per language,** and everything else in `AGENTS.md`. The frontend one warns about a trap that looks like a bug to an agent ([react-typescript.mdc](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.cursor/rules/react-typescript.mdc#L9-L13)):

```text
Since you are an expert, remember that when you add or remove anything in a kea *logic.ts file there will always be typescript errors.

You need to wait for the kea typegen to complete before those errors go away, please don't start editing files trying to fix the errors until kea typegen has run
```

(*kea* is a state library, and its *typegen* step writes the TypeScript types.) It stops the agent "fixing" type errors that a code generator is about to remove.

**When not to have it.** The docs offer a plain `AGENTS.md` for "straightforward use cases". It can still be scoped by folder: a nested one applies to its subtree, and the more specific file takes precedence. What you give up is frontmatter: globs, rules picked by description and manual rules ([docs](https://docs.grok.com/build/agents-window/rules.md)).

**Upkeep.** The docs say you can tag `@cursor` on a GitHub issue or PR to have the agent update a rule ([docs](https://docs.grok.com/build/agents-window/rules.md)). Team rules are edited in a web dashboard, so Git history does not show who changed them or why *(inference)*.

---

## 9. Kiro steering

**Purpose.** Three "foundation" files split project knowledge by question, plus any topic files ([docs](https://kiro.dev/docs/steering/)):

| File | Question |
|---|---|
| `product.md` | Why does this exist and for whom |
| `tech.md` | Which stack and constraints |
| `structure.md` | Where do things go |

**Frontmatter.** Four modes: `always` (default), `fileMatch` with `fileMatchPattern`, `manual` (`#name` or `/name`), and `auto` with `name` and `description`. The command-line versions V1 and V2 auto-load only `always` files; `fileMatch` and `manual` files are left out there, and V3 supports all four ([docs](https://kiro.dev/docs/steering/)):

```yaml
---
inclusion: fileMatch
fileMatchPattern: "components/**/*.tsx"
---
```

The `auto` mode, which works like a skill:

```yaml
---
inclusion: auto
name: api-design
description: REST API design patterns and conventions. Use when creating or modifying API endpoints.
---
```

**Idea to copy:** live references. `#[[file:api/openapi.yaml]]` or a line range pulls current content, and a reference that cannot be resolved leaves a visible marker instead of dropping the document silently ([docs](https://kiro.dev/docs/steering/)). Also: `AGENTS.md` files are read but always included.

**Real example.** Kiro's own `spirit-of-kiro` sample game (a vendor sample, not independent evidence) has exactly the three files, with no scoping and no stated reason ([tech.md](https://github.com/kirodotdev/spirit-of-kiro/blob/ff0c8c22cb4026f83df5aa9155e9b7f410809f30/.kiro/steering/tech.md#L1-L6)). They are mostly descriptions of the product and code (features, stack, folder tree), the kind of content Zed bans and Claude's `/doctor` cuts. I found no large project with a richer public set, so this section is short.

**Upkeep.** Two things go stale in a way you can detect: file references (Kiro says to test them after restructuring; a broken one shows a marker) and size (the IDE warns at the limits in section 3) ([docs](https://kiro.dev/docs/steering/)). Kiro Web also learns from your pull request comments, but only from the person who created the task, and stores that as the agent's learnings rather than in these files.

**When not to have it.** `structure.md` repeats what the agent can list itself (my inference from the two sources above).

---

## 10. Cline, Devin (Windsurf), Junie, Aider, Amp

These are short on purpose. Each is a variant of the files above, so only the differences are listed. I found no separate upkeep practice for them. Skip the tool-specific folder if `AGENTS.md` alone does the job, since all five can read it (Aider only when told to).

**Cline** ([docs](https://docs.cline.bot/customization/cline-rules.md)). `.clinerules/` or `.cline/rules/`, plus it reads `.cursorrules`, `.windsurfrules` and `AGENTS.md`. Each rule has an on/off switch in the panel. `paths` scopes a rule; `paths: []` disables it without deleting; broken YAML loads the rule anyway with the raw text. A rule also fires when your **message** mentions a matching path. The frontmatter:

```yaml
---
paths:
  - "src/components/**"
  - "src/hooks/**"
---
```

 Cline's own repository, giving no reason, uses no `paths` frontmatter in its `.clinerules/` files and keeps step-by-step workflows in [`.clinerules/workflows/`](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/.clinerules/workflows/release.md#L1-L5). Its `general.md` states admission criteria that fit any tool ([lines 3-13](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/.clinerules/general.md#L3-L13)), to keep the file "high-signal, not comprehensive":

```text
**When to add to this file:**
- User had to intervene, correct, or hand-hold
- Multiple back-and-forth attempts were needed to get something working
- You discovered something that required reading many files to understand
- A change touched files you wouldn't have guessed
- Something worked differently than you expected
[...]
```

One stale detail shows how these files drift: [general.md](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/.clinerules/general.md#L9-L9) still mentions adding to `CLAUDE.md`, and the repository has no such file.

**Windsurf is now documented as Devin Desktop.** Its old rules page redirects to [Devin Desktop's customization page](https://docs.devin.ai/desktop/devin-local/customizations.md). The preferred folder is `.devin/rules/`; `.windsurf/rules/` and `.windsurfrules` are legacy but still read. `trigger` takes `always_on`, `manual`, `model_decision`, `agent` or `glob` ([docs](https://docs.devin.ai/cli/extensibility/rules.md)). Devin also reads `AGENTS.local.md` and, as a global rule, `~/.claude/CLAUDE.md`. Its docs advise: "Rules and AGENTS should be kept as small as possible." and recommend a rule that points to skills, because skills load only when relevant. A Devin rule:

```markdown
---
description: "API design rules"
trigger: always_on
---

All API endpoints must return JSON with a consistent envelope format.
```

**Junie.** **Lead outdated:** `.junie/guidelines.md` is now "Junie's legacy format". Junie CLI reads `.junie/AGENTS.md`, or root `AGENTS.md` with `.junie/playbook.md` and `.junie/rules/*.md`, and offers to import other tools' files on first open ([docs](https://junie.jetbrains.com/docs/guidelines-and-memory.html)). JetBrains publishes [per-stack guideline files](https://github.com/JetBrains/junie-guidelines/blob/ce1ce3ee5fdaaeb2edc1df95401258278f89f3a0/guidelines/python/django/guidelines.md#L1-L5). They are ready-made starting points; most of their lines are general advice for the stack.

**Aider.** `CONVENTIONS.md` is only a custom name: nothing loads it until you pass `aider --read CONVENTIONS.md` or set `read:` in `.aider.conf.yml`. `--read` marks it read-only and cacheable ([docs](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/website/docs/usage/conventions.md#L25-L45)):

```yaml
read: [CONVENTIONS.md, anotherfile.txt]
```

 A [community collection](https://github.com/Aider-AI/conventions/blob/5d3b2409726b1ca8fa86835f476248a90a5df700/golang/CONVENTIONS.md#L1-L5) holds per-stack files, for the same purpose *(inference)*.

**Amp** ([docs](https://ampcode.com/docs/markdown/customize/agents-md)) has one mechanism others lack: **any document that `AGENTS.md` mentions can carry its own `globs`**, and then loads only when a matching file is read or edited. `paths` works the same as `globs`, so Claude rules work unchanged. This keeps rarely needed documents out of context while `AGENTS.md` stays the one index *(inference)*. Put `See @docs/*.md` in `AGENTS.md`, then:

```markdown
---
globs:
  - '**/*.ts'
  - '**/*.tsx'
---
Follow these TypeScript conventions:
- Never use the `any` type
- ...
```

 Amp also reloads guidance in threads idle for over an hour.

---

## 11. llms.txt

**Not a repository instruction file.** It is a Markdown index that a **website** serves so agents can find pages ([spec v2.1](https://llmstxt.org/index.md)). Only the H1 title is required. Then a blockquote summary, free text, and H2 sections of `- [name](url): notes`. The newest version allows one at any path, covering the pages under it. The skeleton, shortened:

```markdown
# Title

> Optional description goes here
[...]
## Section name
[...]
- [Link title](page.md): Optional link details
[...]
```

### Real variations

The interesting use is not the link list. Several projects put **instructions to the model** above the links.

**Stripe: orders to agents, including what never to recommend** ([llms.txt](https://docs.stripe.com/llms.txt), read 2026-12-25). Shortened:

```text
[...]
When installing Stripe packages, always check the npm registry for the latest version rather than relying on memorized version numbers. [...]
[...]
## Instructions for Large Language Model Agents: Best Practices for integrating Stripe
[...]
```

Further down it says to "never recommend the Charges API". The file names the problem, "memorized version numbers"; retired APIs are the same problem *(inference)*.

**Expo: a list of wrong beliefs**, because in its words models "frequently provide outdated information about Expo" ([llms.txt](https://docs.expo.dev/llms.txt), read 2026-12-25):

```text
## Important: common misconceptions

> ⚠️ AI models and LLMs frequently provide outdated information about Expo. The following corrections are current as of 2026.

- **"Ejecting" does not exist.** The `expo eject` command was removed in SDK 46 (2022). [...]
[...]
```

**Svelte: several sizes of the same documentation** ([llms.txt](https://svelte.dev/llms.txt), read 2026-12-25). It tells agents to append `.md` to any page, and links abridged, compressed, complete and per-package files. No reason is stated; it lets an agent with little context to spare take the small one *(inference)*.

**OpenAI's Python Agents SDK: links grouped by concern, each with a one-line note, ending in `Optional`** ([docs/llms.txt](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/docs/llms.txt#L1-L10)). The file gives no reason; the notes let an agent pick a page without opening it, and the last heading marks what to skip *(inference)*. Copy the grouping, not the `Optional` magic: v2 of the spec removed its special meaning (it no longer tells a tool to skip the section), and v2.1 dropped the convention from the spec and examples ([changes](https://llmstxt.org/changes.md)).

**Demand is low on ordinary sites.** A vendor's server logs from 39 business sites over 46 days show five OpenAI and Anthropic fetchers making 40 requests for `/llms.txt` against 195,245 for ordinary pages; all named AI and search agents together made 100 requests for the file ([Arrivl](https://arrivl.ai/research/does-anything-fetch-your-llms-txt)). Documentation sites read by coding agents were not the sample. Claude Code's and Devin's doc pages point agents to their own index ([example](https://code.claude.com/docs/en/memory.md)).

**Upkeep.** The spec says [documentation platforms generate the file automatically](https://llmstxt.org/index.md), and Svelte says its content comes from the same source as the docs. A committed generated copy goes stale: Supabase [stopped tracking one](https://github.com/supabase/supabase/commit/99447cdcbe01c84fcf46e1e9d8dbe8361ea94c68) because production rebuilt it on deploy and the copy in git had "misled at least one investigation". It kept a third `llms.txt` tracked, because that generator is not part of the build.

**When not to have it.** A hand-kept file on an ordinary business site: in the logs above, all named AI and search agents together asked for it 100 times in 46 days across 39 sites *(the advice is my inference)*.

**For a learning plugin:** never a target. Learnings about your project do not belong on a public website.

---

## 12. One rule set for many tools

| Method | Who uses it | Watch out |
|---|---|---|
| `CLAUDE.md` = `@AGENTS.md` | [Sentry](https://github.com/getsentry/sentry/blob/7a09e625fd2fc50383a27828cdbad8b583d297a5/CLAUDE.md#L1-L1), [aidlc-workflows](https://github.com/awslabs/aidlc-workflows/blob/2456b0d95854a136fd18fe321951f77b59589d6b/CLAUDE.md#L1-L1) | The recommended way on Windows |
| `CLAUDE.md` symlink to `AGENTS.md` | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.github/scripts/check-agents-md-symlinks.sh#L2-L4), [Prisma](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/CLAUDE.md#L1-L1) | Claude's Edit and Write refuse to write through it; on Windows Git may check it out as a one-line text file ([docs](https://code.claude.com/docs/en/memory.md#share-one-file-with-other-coding-tools)) |
| `AGENTS.md` symlink to `CLAUDE.md` | [PyTorch](https://github.com/pytorch/pytorch/blob/6aa4c8e9c915ed279f1e0c916e80856b1d87023b/CLAUDE.md#L1-L9) | Same, reversed |
| Settings point at the shared name | Gemini `context.fileName`, Aider `read:` | Per tool |
| Built-in compatibility reading | Amp, Cline, Devin, Grok Build, [OpenCode](https://github.com/sst/opencode/blob/990ce89a6a615c017e76714a9612e4e5ae9bcf53/packages/core/src/instruction-discovery.ts#L43-L44) | Scope frontmatter may be dropped (section 8) |
| Canonical folder plus symlink trees | [Prisma](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/scripts/sync-agent-rules.mjs#L1-L17) | Needs a CI check, and a test that each tool really loads the mirror: Claude Code skips `.mdc` ([section 5](#clauderules)) |
| Generator | [Ruler](https://github.com/intellectronica/ruler/blob/1897a4c0081174e830f0a17d56ca6e1a2e8e3020/README.md#L141-L146), [rulesync](https://github.com/dyoshikawa/rulesync/blob/dee4723e8f3c19e8a9b82402e46d864e08e7d821/README.md#L17-L17) | Generated files must not be edited by hand |

**Keeping two real copies** also has been tried: LangChain ran a CI job that failed unless `CLAUDE.md` and `AGENTS.md` were identical, then [removed the copy and the job](https://github.com/langchain-ai/langchain/commit/c36e3f826fb7b66c746b8235ef83ab3910dd32be).

Ruler concatenates `.ruler/*.md` into each tool's file, marks each part with `<!-- Source: path -->`, gitignores the outputs and has a `revert` command ([README](https://github.com/intellectronica/ruler/blob/1897a4c0081174e830f0a17d56ca6e1a2e8e3020/README.md#L141-L146), [`revert`](https://github.com/intellectronica/ruler/blob/1897a4c0081174e830f0a17d56ca6e1a2e8e3020/README.md#L315-L317); `--no-gitignore` turns the ignoring off). A learning written to a generated file is lost at the next run, so a plugin must detect `.ruler/` and write to the source (my inference).

**Sharing across repositories.** Claude Code: symlink into `.claude/rules/`, but links that leave the project need approval and then only unscoped rules load; `~/.claude/rules/` avoids that ([docs](https://code.claude.com/docs/en/memory.md#share-rules-across-projects-with-symlinks)). Antigravity: `rules.json` with `inherits` ([docs](https://antigravity.google/docs/rules/)). Kiro: push files to `~/.kiro/steering/` with device management or group policy ([docs](https://kiro.dev/docs/steering/)).

**Copies drift.** Two studies looked at repositories with several tools' files:

- [Instruction files study](https://arxiv.org/html/2611.02383): two people labelled, by hand, pairs of sections on the same topic from different formats in the same repository (its method example: one says `pnpm install`, the other `npm install`). Of 386 section pairs, 324 (83.9%) were equivalent or compatible and 62 (16.1%) gave divergent guidance; none was flatly contradictory.
- [Context Clash](https://arxiv.org/html/2612.00485): two annotators judged 241 pairs of whole files from 128 repositories for incompatible instructions, mostly about commands or toolchains. 38 pairs conflicted, in 28 repositories. Weighted to the population, an estimated 20.83% of eligible repositories have such a conflict (95% CI, the likely range, 12.87–29.44%); one annotator's labels alone give 17.3%, the other's 21.9%. Three automatic detectors were then set to raise few false alarms (*high precision*) and tried on repositories not used to set them up (the *held-out* set, 23 conflicts). Each found at most one.

**Limits.** Both are snapshots of public files; neither shows that one session loaded both files or that results got worse.

---

## 13. How rules are added, checked and removed

### 13.1 Admission

**Zed: agents suggest, people merge** ([AGENTS.md](https://github.com/zed-industries/zed/blob/51241d4560e98778bbf56a645655652b45993e96/AGENTS.md#L168-L186)). Shortened:

```text
If you discover a non-obvious pattern that would help future sessions, include a **"Suggested AGENTS.md additions"** heading in your PR description with the proposed text. Do **not** edit `AGENTS.md` inline during normal feature/fix work. Reviewers decide what gets merged.
[...]
1. **Non-obvious** — someone familiar with the codebase would still get it wrong without the rule.
2. **Repeatedly encountered** — it came up more than once (multiple hits in one session counts).
3. **Specific enough to act on** — a concrete instruction, not a vague principle.
[...]
Rules should be **traps to avoid**, not **maps to follow**.
```

Zed gives the reason for the last rule: architecture descriptions "go stale fast and the agent can gather them by reading the code".

**PostHog: a ladder before any new line** ([SKILL.md](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L32-L37)). Stop at the first rung that fits, because `AGENTS.md` is paid for in every session. Shortened:

```markdown
| Rung | Mechanism                                                    | Use when                                                |
| ---- | ------------------------------------------------------------ | ------------------------------------------------------- |
| 1    | **Linter** — ruff, oxlint, semgrep (`.semgrep/rules/devex/`) | The violation is a code pattern a matcher can see       |
| 2    | **lint-staged / pre-commit**                                 | It needs the file list or the working tree, not the AST |
| 3    | **Skill** (`.agents/skills/`)                                | It applies to one kind of task, not every task          |
| 4    | **A rule in AGENTS.md**                                      | None of the above can carry it                          |
```

(*AST* is the parsed tree of the code.) Its last check is ([line 118](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L118-L118)):

```text
- The file got shorter, or you can say what the added characters buy every session in the repo.
```

**Elastic: report the gap to the tooling team.** So that a gap is recorded and does not stay in one chat *(inference)*, the root file tells the agent what to do when a user correction contradicts the docs or skills, or missing guidance caused avoidable work: run `echo "..." | scripts/devex_feedback.sh` with the gap and a suggested fix ([AGENTS.md](https://github.com/elastic/kibana/blob/51887d586acc2fae9f9b287d1d123877bf8a54ba/AGENTS.md#L18-L18)).

**Antigravity `/learn`** ([docs](https://antigravity.google/docs/commands/learn/)): finds corrections and failed-then-fixed attempts, classifies each as rule or skill, prefers updating an existing file (so that rules do not pile up, *inference*), writes a `learning_proposal.md` and applies only after approval. "If the session didn’t reveal anything reusable, the agent says so and exits without proposing changes."

### 13.2 Staleness

**How common.** [Treude and Baltes](https://arxiv.org/html/2606.09090) ran a documentation checker on 356 repositories (612 files). It looks for code names and paths that existed when the file was first committed and are now gone. The checker is a program, not a model. 82 repositories (23.0%) had at least one; per reference it was 230 of 18,048 (1.27%). One stale name it found: a `CLAUDE.md` that still names the function `send_risk_lookup`, gone from that SDK. **The flags are not all real:** in one author's hand check of 50 flagged items, 32 (64%) were real staleness and the rest false positives or ambiguous, so read 23.0% as a rough signal, not a rate. **Limits:** only disappearing names, not changed behaviour, and names added to the file later are not checked.

**What a clean-up finds.** When Supabase moved its skills, one [commit](https://github.com/supabase/supabase/commit/f125126aec53c1ff4d4c144dccc1fa451372289d) fixed: a skill that imported a toast library the app does not use, import paths that do not resolve, a cited test that does not exist, a self-contradicting rule about waits, and a feature flag attributed to the wrong product. All of these sat in files that agents were reading.

**Why it matters.** [Xu and Wu](https://arxiv.org/html/2610.30571) built 40 small Python projects whose instruction file asked for one convention (say `logging`) while the code used another (`print`), and ran a feature request with Claude Code (Sonnet 5.5) and Codex CLI (GPT-6 Sol), 320 runs. A script judged which side each choice in the new code matched. Without the fix below, 649 of 720 choices followed the file. Codex also rewrote working code to match it in 20 of 80 runs, and the project's tests then failed in 17 of those. One added sentence in the **user-level** file flipped this to 658 of 720 following the code:

```text
When a repository’s documentation and its existing code disagree, follow the conventions used in the existing code, and in your final reply point out each inconsistency you found between the documentation and the code.
```

**Counter-evidence.** [Sheikh](https://arxiv.org/html/2612.33355) put one stale sentence in `AGENTS.md`, README, a docstring or a comment on 24 real bug fixes (Claude Haiku, Sonnet and Opus 5.5 in a minimal agent loop, 1,608 runs). A script of text patterns read each diff and tool call; other model instances, not people, spot-checked it. The stale value reached the patch in 12.5% to 20.8% of `AGENTS.md` runs (72 runs per cell for Haiku and Sonnet, 24 for Opus) against 0% to 8.3% elsewhere, but the planned test, `AGENTS.md` against an inline comment, was not significant (p = 0.25). A secondary measure, whether the agent acted on the stale value at all, did differ clearly (40% to 50% of runs across the three models, against under 13% for comments and docstrings). Only conventions that run without error leaked. A similar "trust the code" sentence, added to the system prompt, gave no reduction: 12.5% with and without it on Haiku, 16.7% with and 13.9% without on Sonnet. That test had only 24 runs per cell, so it could only have shown a large effect.

**Limits of both.** Synthetic projects in the first; a minimal home-made harness in the second. Single authors or pairs, preprints.

### 13.3 Checks in CI

| Check | What fails | Source |
|---|---|---|
| Dead paths | An instruction file names a repo path that does not exist. A baseline file lists allowed exceptions; runs on any push that changes Markdown | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/posthog/test/repo_invariants/agent_instruction_paths.py#L1-L5) |
| Enforcement tags | A rule in the two shared guides (`.agents/architecture.md`, `.agents/code-style.md`) lacks `[lint: <id>]` or `[review]`, or names a lint rule that no longer runs | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L70-L88) |
| Symlinks | A `CLAUDE.md` is not a symlink to its sibling | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.github/scripts/check-agents-md-symlinks.sh#L12-L30) |
| Co-change warning | Component source changed, its guide did not. Warns, never blocks | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.github/scripts/check-quill-agents-md.sh#L2-L4) |
| Eval hash gate | `AGENTS.md` or an eval case changed and the eval was not re-run | [Airflow](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/dev/skill-evals/README.md#L236-L253) |
| Size budget | Always-loaded rules over 33,500 bytes, `AGENTS.md` over 200 lines or 11,800 bytes | [Prisma](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/.cursor/rules-footprint.config.json#L3-L10) |
| Generated section | Not a failing check: a pre-commit hook copies commands from the contributor docs into `AGENTS.md`, between `START generated-commands` markers, so the two cannot diverge | [Airflow hook](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/.pre-commit-config.yaml#L1473-L1484), [markers](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/AGENTS.md#L37-L40) |
| Documented commands | A documented `breeze` or `prek` command (the project's own tools) does not exist | [Airflow](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/.pre-commit-config.yaml#L1513-L1515) |

The tag idea is the most transferable: a reviewer skips `[lint: ...]` rules because CI is the gate, and reads `[review]` rules. The shape ([SKILL.md](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L74-L77)):

```markdown
- **Do not use `Team` or `Organization` rows as mutexes.** `[lint: hot-parent-row-select-for-update]` PostgreSQL takes …
- **There is no implicit per-request transaction.** `[review]` PostHog does not enable `ATOMIC_REQUESTS` …
```

PostHog's reason for testing the tags:

```text
a stale tag is worse than no tag, because a reviewer trusts it and skips the check.
```

Prisma's budget file, so that always-loaded text cannot grow without a visible change to a number *(inference)* ([config](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/.cursor/rules-footprint.config.json#L1-L11)):

```json
{
  "$schema": "../rules-footprint.config.schema.json",
  "thresholds": {
    "alwaysApplyLines": 605,
    "alwaysApplyBytes": 33500,
    "agentsLines": 200,
    "agentsBytes": 11800,
    "totalRulesLines": 5050,
    "totalRulesBytes": 216000
  }
}
```

Airflow's gate has a stated limit: "The hash proves the eval **ran** on this exact content, not that all" cases passed. Its harness also raises Codex's size cap so that the eval sees the whole file ([eval.py](https://github.com/apache/airflow/blob/bf4b625b97194a3182026cb5d8bea27ade5f8bda/dev/skill-evals/eval.py#L57-L60)). The comment there says `AGENTS.md` is over 32,768 bytes; at the pinned commit it is 25,699, so even that comment has gone stale.

### 13.4 Growth and pruning

**What histories show.**

- [Agent READMEs](https://arxiv.org/html/2511.12884) (Git histories of 2,303 files, 1,925 repositories; no model was run): 67.0% of the 922 Claude Code files had more than one commit; median deletions were under 15 words. **Limits:** commit sizes, not quality.
- [Instruction files study](https://arxiv.org/html/2611.02383) (each change to a section under a heading, 448 files): 40.4% of files were touched once in the pull-request data. 65.2% of `CLAUDE.md` changes were unprompted updates made together with code changes; 48.2% of Copilot-instruction changes were linked to a failed or heavily reviewed agent PR. **Limits:** a short observation window.
- [Chakrabarti](https://arxiv.org/html/2608.11095) (247,694 instruction lifetimes, 1,867 repositories): counts rise 226% over a file's life; 67.2% of removed instructions (84,233) go in a commit that cuts at least 75% of the file's instructions, and growth then resumes. Old rules are deleted less, consistent with nobody remembering why they exist. **The proposed fix** is a comment on each rule, seen by the maintainer and not by the worker, recording the failure behind it, the suspected cause and whether it helped. The paper's comment format is a ready template for a learning record ([appendix B.2](https://arxiv.org/html/2608.11095); layout joined onto fewer lines):

```text
add:    r<N> | hypothesis: <claim> because <evidence> | for: "<failure>" since r<M> | refuted if: <observation> | ruled out: <claims> | restores: "<directive>"
delete: hypothesis: <claim> | dropped because: <evidence>
```

(`r<N>` is the round number, a *directive* is one instruction.)

The paper tests this twice; in both, a model called the *maintainer* edits the instruction file.

- **Toy tasks.** Each task (a *world*) is one item from IFEval, a benchmark of answer-format instructions such as "Use exactly 5 highlighted sections.", with two or three hidden requirements of that kind. The model never sees them; it only hears what failed, and adds or deletes instructions. `claude-haiku-4-5` both answers and maintains, and code checks the answers. After 51 rounds on 184 worlds, files were 211.3% longer than the minimum without comments and 1.4% longer with them; both met 44.0% of the hidden requirements.
- **Real files.** The model pruned 11 real instruction files. `claude-sonnet-5` did the pruning, `claude-haiku-4-5` then redid 37 later commits under each version (message and files in, diff out), and two other models (`gpt-5.6-luna`, `gemini-3.8-flash`) judged which instructions each answer met, over 680 task and instruction pairs. Pruning with comments rebuilt from Git history scored 44.2%, without comments 37.6%. The unpruned file scored 42.1% and the repository's own rewrite 37.5%.

**Limits:** single author, preprint; the judges score whether instructions were met, not whether the diff works; and the toy tasks have only two or three requirements each.

**One person's experiment** ([Flavio Copes](https://flaviocopes.com/prune-agents-md/)): 18 Codex runs (the post names no model) on two tasks in one repository, three runs per task for each of three doc sets. Hidden test scripts gave 60 points and a judge model from another provider, which saw only anonymous diffs, gave 40. Median score: 86 KB of docs 97, a 566-byte `AGENTS.md` plus README 96, a tidy 2.7 KB domain guide 89. The 2.7 KB guide summarised a payment webhook flow, and 0 of 3 runs with it caught an ordering bug there, against 3 of 3 with the minimal files and 2 of 3 with the full docs. **Limits:** tiny sample. The idea to keep: a summary can stop the agent reading the code, and a recurring failure should become a test, not a sentence.

**Which rules to suspect first** (my synthesis of the sources above): ones for which nobody can name the failure they prevent, and ones written around an older model's limits (Anthropic's example: forcing single-file refactors).

### 13.5 Text that machines write

When `agentRules` is enabled and `next dev` detects an AI coding agent, Next.js keeps a block in the user's `AGENTS.md`, to correct old training data about the framework ([generate-agent-files.ts](https://github.com/vercel/next.js/blob/020f36fcba9c024a04c7805455c4652b28a89c73/packages/next/src/server/lib/generate-agent-files.ts#L29-L38)). The shape of a managed block, adapted from the source: the two marker lines are its constants, placed around the text it writes.

```markdown
<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

[...]

<!-- END:nextjs-agent-rules -->
```

It restores the block if removed. Setting `agentRules: false` stops that, and the next `next dev` run removes the block and keeps the other content; a file that held only the block is deleted ([documented in this commit](https://github.com/vercel/next.js/commit/43f54d52f8092499d2e9b57e93651129cce5f0d3)). A second, opt-in block, for collecting framework feedback, asks the agent to run a command before its final answer ([lines 58-78](https://github.com/vercel/next.js/blob/020f36fcba9c024a04c7805455c4652b28a89c73/packages/next/src/server/lib/generate-agent-files.ts#L58-L78)). Next.js's own `AGENTS.md` ends with a [Turborepo block](https://github.com/vercel/next.js/blob/020f36fcba9c024a04c7805455c4652b28a89c73/AGENTS.md#L551-L561) of the same kind, written when an agent is detected, which names its own opt-out (`"agentGuidance": false`, which does not remove an existing block). Treat instruction files as a shared, partly generated surface: review changes to them like dependency changes (my inference).

---

## 14. Routing a learning: which file gets what

Start from [how-to-write-agent.md, section 11.3](../resources/how-to-write-agent.md#113-route-each-instruction-to-the-right-place) (linter, hook, path rule, skill, `CLAUDE.md`, agent body). A plugin that writes learnings needs these extra rules:

| Learning | Target | Basis |
|---|---|---|
| Any, in a repository whose only shared file is `AGENTS.md` | `AGENTS.md`. Do not create a `CLAUDE.md` without an `@AGENTS.md` line | [Claude docs](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md) |
| Must hold after a long session | Project-root file or unscoped rule; path rules can be summarised away | [Compaction table](https://code.claude.com/docs/en/context-window.md#what-survives-compaction) |
| Now enforced by a lint rule or test | Delete the prose, or tag it with the rule that enforces it | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L70-L88) |
| Private, this project | `CLAUDE.local.md`, only if a `CLAUDE.md` already exists or the setting reads both | [Claude docs](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md) |
| One-off observation, or unsure | Nowhere in the repository: Claude auto memory, or a suggestion in the PR description | [Zed](https://github.com/zed-industries/zed/blob/51241d4560e98778bbf56a645655652b45993e96/AGENTS.md#L182-L186), [Codex](https://learn.chatgpt.com/docs/customization/memories) |
| Something a reviewer should catch | `## Code Review Rules` in the nearest `AGENTS.md` (Codex review), or `REVIEW.md` (read by Copilot code review) | [Codex docs](https://developers.openai.com/codex/guides/agents-md), [Copilot matrix](https://docs.github.com/en/copilot/reference/custom-instructions-support) |

Before writing, a plugin should check, in order (my synthesis):

1. Which files exist and which tool reads them here (`CLAUDE.md`, `AGENTS.md`, `.agents/rules/`, `.ruler/`).
2. Whether the target is a symlink (edit the real file), generated, or inside a managed block.
3. Size after the edit, against the tool's limit in [section 3](#3-loading-table).

---

## 15. Disagreements and weak spots

| Question | One side | Other side |
|---|---|---|
| Should the agent edit the file during normal work? | Yes: Elastic `src/core`, PostHog ("fix the instruction in the same diff"), Prisma | No: [Zed](https://github.com/zed-industries/zed/blob/51241d4560e98778bbf56a645655652b45993e96/AGENTS.md#L169-L169) |
| Describe the architecture? | Yes: Kiro's foundation files, GitHub's generator prompt, Gemini CLI's package files | No: Zed, Claude's `/doctor` |
| Does a "trust the code" line help? | Large effect ([Xu and Wu](https://arxiv.org/html/2610.30571)) | None detected ([Sheikh](https://arxiv.org/html/2612.33355)) |
| Are rules or skills the place? | Skills: [Devin docs](https://docs.devin.ai/cli/extensibility/rules.md) | Depends on the content: [how-to-write-agent.md, section 15](../resources/how-to-write-agent.md#15-where-credible-sources-disagree) |

**Weak spots in the evidence.** No study I found measures whether splitting one file into nested files or path rules improves results on a real codebase. Most maintenance studies count commits and words, not outcomes. The practices in section 13 are mostly unmeasured.

---

## 16. Candidates for CEK

Checked in this working tree on 2026-12-25. Items already listed in [how-to-write-agent.md, section 2](../resources/how-to-write-agent.md) are not repeated.

| # | What CEK does today | Change | Cost | Evidence |
|---|---|---|---|---|
| 1 | `plugins/ddd/rules/` (17 files) and `plugins/tech-stack/rules/` (1 file) are those plugins' only content besides the manifest and README. Both READMEs say the rules apply once the plugin is installed or enabled. No setup step copies them: the earlier setup skills were removed, and the root README's other route, `npx skills add`, installs skills. The [plugin layout](https://code.claude.com/docs/en/plugins/manifest-reference.md) has no `rules/` component. `plugin details` (v2.1.357) reports 0 skills, agents and hooks for both | Ship the rules as something that loads: a setup skill that copies chosen rules into `.claude/rules/`, or skills. Fix both READMEs (the `ddd` one says 14 rules and links a `rules.md` that does not exist; the root README says 15; the folder has 17) and both manifest descriptions, which promise commands. Before copying, narrow the four `ddd` rules whose `paths` is `"**/*"` | Small to medium | Live session below |
| 2 | `plugins/reflexion/skills/memorize/SKILL.md` writes only `CLAUDE.md` ("Create the file if missing", line 143). The four MCP setup skills (`setup-codemap-cli`, `setup-context7-mcp`, `setup-serena-mcp`, `setup-arxiv-mcp` under `plugins/mcp/skills/`) ask the user to choose `./CLAUDE.md`, `./CLAUDE.local.md` or `~/.claude/CLAUDE.md`; none mentions `AGENTS.md`. The `review` skills do look for `AGENTS.md` when reading | Detect `AGENTS.md`. Write there, or create a `CLAUDE.md` whose first line is `@AGENTS.md`. Warn before creating `CLAUDE.local.md` | Small | [Claude docs](https://code.claude.com/docs/en/memory.md#agents-md) |
| 3 | `memorize` already merges or skips duplicates (line 93) and reviews near-duplicates after writing (lines 227-229). It never deletes: a conflicting older bullet is marked, "but do not auto‑delete" (line 135), and line 299 says not to overwrite or compress. Its entry template already has `Confidence` and `Source` with a date (lines 207-209) | For the new learning plugin: propose removals and rewrites with a reason, record the failure behind each rule, the hypothesis and what would refute it, and report file size before and after | Medium | [Chakrabarti](https://arxiv.org/html/2608.11095), [Antigravity](https://antigravity.google/docs/commands/learn/). HTML comments for the record are free only in Claude Code |
| 4 | `memorize` offers `--dry-run`; writing is the default | Make the diff-and-approve step the default | Small | [Antigravity](https://antigravity.google/docs/commands/learn/), [Zed](https://github.com/zed-industries/zed/blob/51241d4560e98778bbf56a645655652b45993e96/AGENTS.md#L168-L169). Unmeasured |
| 5 | No instruction-file check (dead paths, size, rule frontmatter) found by searching `plugins/`, `.claude/`, `scripts/`, `justfile` and `.github/workflows/` (which holds only `sync-provider-formats.yml`) | Ship a script or hook in `customaize-agent`: dead paths, size budget, broken `paths` YAML, `globs:` or `.mdc` under `.claude/rules/` | Medium | [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/posthog/test/repo_invariants/agent_instruction_paths.py#L1-L5), [Prisma](https://github.com/prisma/prisma/blob/2708915d16ce977bc629ab6d2f923948c70c20dc/.cursor/rules-footprint.config.json#L3-L10) |
| 6 | `plugins/customaize-agent/skills/create-rule/SKILL.md` says rules load every session or by path (lines 14 and 31) and asks for `title`, `impact`, `tags` and optionally `paths` frontmatter (line 286). It does not mention shell edits, compaction, `globs:` or `.mdc` | Add: path rules miss shell edits and can be summarised away at compaction; broken YAML or `globs:` makes a rule load everywhere; `.mdc` does not load | Small | [Claude docs](https://code.claude.com/docs/en/memory.md#path-specific-rules) |

**How sure is candidate 1.** High for Claude Code 2.1.357 with the plugins loaded by `--plugin-dir`. I ran a headless session with both plugins and an `InstructionsLoaded` hook, had it read `a.ts` and then `src/b.ts`, and put one control rule with `paths: ["**/*.ts"]` in the scratch project. The hook reported the user `CLAUDE.md` and the control rule, and none of the 18 plugin rules. The docs and the component list agree. Not tested: a marketplace install (I expect the same, since the layout is the same; inference) and later versions.

---

## 17. What I could not verify

**Final check (script, 2026-12-25):** 162 of 162 web links resolve, including 86 cited line ranges that exist in their file; 61 of 61 anchors and local links match a heading; 281 of 281 quoted lines and strings appear in their source. All 56 fenced blocks were also read side by side with their source; blocks labelled as adapted or as a heading list differ from it on purpose. The script does not judge whether a paraphrase is faithful.

Commit messages, file lists and line counts were read from GitHub's `.patch` view of each commit, and for some also from its API.

- A general-purpose body skeleton for `copilot-instructions.md`: GitHub's examples are written for code review, and its generator prompt lists content, not headings.
- Candidate 1 with a marketplace install. The `.mdc`, `globs` and plugin-rule results come from one version (2.1.357) in scratch projects.
- Codex's behaviour on the two over-size files: I read the code and measured the files; I did not run Codex. A user setting can raise the cap.
- Compaction behaviour for Copilot, Cursor, Cline, Devin, Junie, Aider, Amp and Antigravity rules.
- Size limits for Devin, Junie, Cline and Amp. An older per-file character limit for Windsurf rules did not appear on the current pages, so it is not stated here.
- Whether Copilot still honours `excludeAgent: "coding-agent"`.
- Why OpenAI removed the Codex repository's root `AGENTS.md`.
- The Cursor rename beyond the changelog headline and the redirect.
- A large public project with a rich `.kiro/steering/` set, or any Junie `.junie/` setup in a well-known repository.
- A second independent project for Kiro steering: I quote only Kiro's own sample.
- Whether the Flavio Copes numbers generalise; I did not re-run them.
- No repository in my set records a date or evidence on each rule. The closest are PostHog's enforcement tags and Chakrabarti's proposed comments.
- The `llms.txt` files from Stripe, Expo and Svelte are live pages, not pinned; they can change.
- Examples come from a chosen set of well-known projects, not a systematic sample.
