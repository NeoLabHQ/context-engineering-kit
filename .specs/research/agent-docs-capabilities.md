# Capability files for AI coding agents: skills, subagents, commands and their relatives

**Date:** 2026-12-25. Product pages were read on this day. Repository links are pinned to a commit.

## Scope

A **capability file** is a file an agent loads or runs when a task needs it. An **instruction file** (`AGENTS.md`, `CLAUDE.md`, rule files) is loaded always or by path; see [agent-docs-instructions.md](agent-docs-instructions.md). Files that steer review are in [agent-docs-code-review.md](agent-docs-code-review.md). Stores of what an agent learned are in [agent-experience-memory-prompts.md](agent-experience-memory-prompts.md). Hooks, MCP config and plugin manifests are out of scope and appear only at boundaries. How to word a prompt is in [how-to-write-agent.md](../resources/how-to-write-agent.md) and is not repeated.

**Terms.**

| Term | Meaning here |
|---|---|
| Frontmatter | The YAML block between `---` lines at the top of a Markdown file |
| Harness | The program around the model (Claude Code, Codex and so on) that loads files and runs tools |
| Skill | A folder with a `SKILL.md`. The model sees a short entry for it and reads the body on demand |
| Listing | The list of skill names and descriptions the model sees before any skill is loaded |
| Subagent | A second model conversation with its own context, started for one task, returning a result |
| Fork | Running a skill in a subagent (`context: fork`) |
| Trigger | Whatever causes a file to load: the model, the user, a file path, or a schedule |
| pp | Percentage points |
| MCP | Model Context Protocol: the standard way to plug outside tools into an agent |
| CEK | Context Engineering Kit, the plugin marketplace in this repository |
| System prompt | The standing instructions the harness sends to the model with every request, apart from the conversation |
| Headless, `claude -p` | A one-shot run from a script, with no chat and nobody to answer questions |
| Eval | A repeatable test of agent behaviour: a prompt plus checks (**graders**) on what happened |
| Recall (of a trigger) | Of the runs where a skill should load, the share where it did |
| Arm | One side of a comparison, for example the runs with a skill against the runs without it |
| CI | Automatic checks that run on a change before it is merged |

## Contents

1. Most useful findings
2. Verified table
3. Choosing a file type
4. Triggering
5. Skills
6. Subagents
7. Commands and prompt files, and what replaced them
8. Workflow scripts
9. Output styles
10. Related types
11. Upkeep
12. Security of third-party skills
13. Do skills help
14. Disagreements and weak spots
15. Candidates for CEK
16. Leads checked, and what I could not verify
17. Link and quote check

## 1. Most useful findings

1. **On a 200k-token model at default settings, installing all of CEK removes the descriptions of almost all its skills.** In a live check (Claude Code 2.1.357, `claude-haiku-4-5-20251001`, 200k window, listing budget left at its default of 1% of the window, all `plugins/` passed with `--plugin-dir`), 66 of 68 CEK skills cost under 20 tokens in `/context`. So at least 63 lost their description, and as far as `/context` shows, the model has only the name to choose by. The effect did not appear on a 1M-window model (the alias `haiku`, now `claude-haiku-5-5`: 1 of 68) or with a raised budget (3 of 68). [4.3](#43-budgets-for-the-listing)
2. **Codex CLI 0.176.0+ no longer lists skill descriptions by default.** The default list holds names and locations, so a trigger that lives only in the description does not reach the model until `omit_skill_descriptions = false` is set ([Codex docs](https://learn.chatgpt.com/docs/build-skills.md)). [4.3](#43-budgets-for-the-listing)
3. **A skill the model never loads is the common failure, and skill benchmarks that hand the skill over hide it.** With Claude Opus 4.6, a skill set scored 55.4% when force-loaded, 51.2% when the model chose, and 43.5% with distractor skills added. [13](#13-do-skills-help)
4. **Skills an agent writes before doing the work show no clear gain, and the results conflict.** SkillsBench had agents write them with `skill-creator` and measured 8.1 to 11.5 pp below no skill on three setups, while hand-made skills added 18.2 to 24.8 pp. A second study measured 48.0% with a `skill-creator` skill and 42.9% with a plain self-written one, against 45.5% with no skill. Neither let the agent learn from a finished task. [13](#13-do-skills-help)
5. **A second skill that does the same job cuts use of the installed one by about 20 pp, and pass rates do not show it.** When it replaces the installed skill, the reply almost never says so. [11.4](#114-overlap)
6. **Commands and skills are one thing in Claude Code now.** The model can run a command file too, unless it sets `disable-model-invocation: true`. What a command file still lacks is its own folder for supporting files, and the `paths` and `name` fields. Codex, VS Code and Devin have also moved to skills. [7](#7-commands-and-prompt-files-and-what-replaced-them)
7. **Claude Code 2.1.357 did not read `.agents/skills/`; most other tools do.** Large repositories keep skills there and symlink `.claude/skills` to it. [5.2](#52-the-shared-folder-agentsskills)
8. **Name collisions resolve in opposite directions.** In Claude Code a personal skill beats a project skill, but a project subagent beats a personal one. [2.3](#23-name-collisions)
9. **A skill in a repository can grant itself tools.** Claude Code applies a project skill's `allowed-tools` even in a `-p` run in a folder never trusted, unless managed settings allow only managed permission rules. [12](#12-security-of-third-party-skills)
10. **A skill that measures as useless can be removed.** Trail of Bits dropped a `gh` CLI skill that loaded in about 0-11% of eval runs and kept hooks instead. [5.5](#55-upkeep-and-when-not-to-have-one)
11. **The most transferable upkeep trick is a hash gate:** Apache Airflow's CI fails when a skill with an eval suite changed and the eval was not run again. [11.1](#111-tests-and-evals)

## 2. Verified table

### 2.1 Claude Code: what loads, when, and the limits

Sources: [skills](https://code.claude.com/docs/en/skills.md), [subagents](https://code.claude.com/docs/en/sub-agents.md), [output styles](https://code.claude.com/docs/en/output-styles.md), [workflows](https://code.claude.com/docs/en/workflows.md).

| File | Where | In context before use | In context after use | Triggered by | Limit, and what happens past it | Scope tools and model with |
|---|---|---|---|---|---|---|
| Skill `SKILL.md` | `.claude/skills/<name>/`, `~/.claude/skills/`, managed settings, `<plugin>/skills/` | Name and description | Body, as one message that stays | Model, user `/name`, `paths` glob | Listing capped at 1% of the context window: descriptions of least-used skills are dropped. 1,536 characters per entry by default: truncated ([docs](https://code.claude.com/docs/en/skills.md#skill-descriptions-are-cut-short)) | `allowed-tools`, `disallowed-tools`, `model`, `effort`, `context: fork`, `agent` |
| Command `commands/*.md` | `.claude/commands/`, `<plugin>/commands/` | Same as a skill | Same | Same, except it has no `paths` and no `name` field | Same | Same |
| Subagent `agents/*.md` | `.claude/agents/`, `~/.claude/agents/`, managed, `<plugin>/agents/` | Name and description | Only its result. Its own context holds the body, preloaded skills, and `CLAUDE.md` and git status (not for every subagent, see 6.1) | Model (delegation), user (@-mention, name), or whole session with `--agent` | Combined descriptions over 15,000 tokens: warning, all still load ([docs](https://code.claude.com/docs/en/sub-agents.md#understand-automatic-delegation)) | `tools`, `disallowedTools`, `model`, `effort`, `maxTurns`, `permissionMode` (ignored in plugins) |
| Workflow `*.js` | `.claude/workflows/`, `~/.claude/workflows/`, `<plugin>/workflows/` | A command entry | Only the final result | User `/name`, or the model writing one | 4,096 items per `parallel()`/`pipeline()`: rejected with an error. 1,000 `agent()` calls per run ([docs](https://code.claude.com/docs/en/workflows.md#behavior-and-limits)) | Per `agent()` call |
| Output style | `output-styles/` under user, project, managed, plugin | Nothing until selected | Its text, sent with every request | User setting; a plugin can force it | The docs give no size limit | None |
| Supporting files | Inside the skill folder | Nothing | Only what Claude reads; scripts are run, not read | The body tells the model when | The docs give no size limit | Not applicable |

Two more limits apply after loading. When a long session is compacted (summarised to free space), Claude Code [re-attaches each invoked skill](https://code.claude.com/docs/en/skills.md#skill-content-lifecycle) with these caps:

```text
[...] keeping the first 5,000 tokens of each. Re-attached skills share a combined budget of 25,000 tokens.
```

So the text that must survive goes at the top, and older skills can disappear entirely. Claude Code also does not re-read the file on later turns.

### 2.2 Other tools

| Tool | Skill folders it reads | Subagent file | Command or prompt file today |
|---|---|---|---|
| Codex | `.agents/skills` up to the repo root, `~/.agents/skills`, `/etc/codex/skills` ([docs](https://learn.chatgpt.com/docs/build-skills.md)) | `.codex/agents/*.toml` ([docs](https://learn.chatgpt.com/docs/agent-configuration/subagents)) | `~/.codex/prompts/` deprecated ([docs](https://learn.chatgpt.com/docs/custom-prompts)) |
| Cursor (docs now at Grok Build) | Agents Window: `.agents/skills`, `.cursor/skills` and user copies; Grok Build also loads `.claude/skills` and `.codex/skills`. The Terminal UI's project folder is `.grok/skills` ([docs](https://docs.grok.com/build/agents-window/skills)) | `.cursor/agents/*.md`; reads `.claude/agents/` too ([docs](https://docs.grok.com/build/agents-window/subagents)) | `/migrate-to-skills` turns commands into skills |
| GitHub Copilot | `.github/skills`, `.claude/skills`, `.agents/skills`; `~/.copilot/skills`, `~/.agents/skills`, depending on surface ([docs](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills)) | `.github/agents/*.agent.md` ([reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration)) | `.github/prompts/*.prompt.md`. In VS Code: only the deprecated Local harness ([docs](https://code.visualstudio.com/docs/copilot/customization/prompt-files)). Also in Visual Studio and JetBrains; public preview ([GitHub docs](https://docs.github.com/en/copilot/tutorials/customization-library/prompt-files)) |
| Gemini CLI | `.gemini/skills`, `.agents/skills` and user copies ([docs](https://geminicli.com/docs/cli/skills/)) | `.gemini/agents/*.md` ([docs](https://geminicli.com/docs/core/subagents/)) | `.gemini/commands/*.toml` ([docs](https://geminicli.com/docs/cli/custom-commands/)) |
| OpenCode | `.opencode/skills`, `.claude/skills`, `.agents/skills`, config paths and HTTP catalogs ([docs](https://opencode.ai/docs/skills/)) | `.opencode/agents/*.md` ([docs](https://opencode.ai/docs/agents/)) | `.opencode/commands/*.md` ([docs](https://opencode.ai/docs/commands/)) |
| Kiro | `.kiro/skills`; CLI 3.7.1+ also `.agents/skills` ([docs](https://kiro.dev/docs/skills/)) | not checked | not checked |

Gemini CLI's pages carry this banner: ["Unpaid tier and Google One users: Gemini CLI was replaced by Antigravity CLI on June 18th, 2026."](https://geminicli.com/docs/cli/skills/) Check which product your users run.

### 2.3 Name collisions

| Tool and type | Who wins |
|---|---|
| Claude Code skills | Enterprise over personal over project. A skill beats a command file of the same name. Plugin skills are namespaced (`/plugin:skill`), so both load ([docs](https://code.claude.com/docs/en/skills.md#resolve-skills-that-share-a-name)) |
| Claude Code subagents | Managed, then `--agents` flag, then project, then user, then plugin ([docs](https://code.claude.com/docs/en/sub-agents.md#choose-the-subagent-scope)) |
| Codex skills | Neither: ["If two skills share the same `name`, Codex doesn't merge them; both can appear in skill selectors."](https://learn.chatgpt.com/docs/build-skills.md) |
| Gemini CLI skills | Workspace over user; in one tier `.agents/skills/` over `.gemini/skills/` ([docs](https://geminicli.com/docs/cli/skills/)) |
| Claude Code project output styles | Among nested `.claude/output-styles/` folders, the one closest to the working directory ([docs](https://code.claude.com/docs/en/output-styles.md#create-a-custom-output-style)) |
| OpenCode skills | The source registered later: project `.opencode/skills` over global, config entries over both ([docs](https://opencode.ai/docs/skills/)) |
| Copilot custom agents | The lowest level: repository over organization over enterprise ([docs](https://docs.github.com/en/copilot/reference/custom-agents-configuration)) |

The format's own [client guide](https://agentskills.io/client-implementation/adding-skills-support.md) says the universal convention is that ["project-level skills override user-level skills."](https://agentskills.io/client-implementation/adding-skills-support.md) Claude Code does the opposite. A project therefore cannot rely on its skill winning on a developer's machine.

## 3. Choosing a file type

Ask these in order. The first yes wins. The ladder is my synthesis (inference) of the sources in the right column.

| Question | Use | Evidence |
|---|---|---|
| Must it happen every time, with no judgement? | A hook, lint rule or CI check, not a capability file | [n8n replaced enforceable prose with lints and tests](https://github.com/n8n-io/n8n/commit/82f68777ebba885fefafba1440182e4740ebf7fd); [Trail of Bits replaced a skill with hooks](https://github.com/trailofbits/skills/commit/00c013dba72e9d86841bad9173d88883de8c9def) |
| Is it a fixed sequence of exact commands? | A script, run by a skill | [Scripts are run, not loaded](https://code.claude.com/docs/en/skills.md#add-supporting-files) |
| Is it needed in almost every session? | Instruction file | [Vercel's eval](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals): a docs index in `AGENTS.md` beat a skill for general framework knowledge |
| Does it apply only to some files? | Path rule, or a skill with `paths` | [instructions report](agent-docs-instructions.md) |
| Should only a person start it (side effects, timing)? | Skill with `disable-model-invocation: true` | [docs](https://code.claude.com/docs/en/skills.md#control-who-invokes-a-skill) |
| Would its work flood the conversation, or need fewer tools? | Subagent (or a skill with `context: fork`) | [docs](https://code.claude.com/docs/en/sub-agents.md#choose-between-subagents-and-main-conversation) |
| Does the plan have loops, fan-out over many items, or cross-checks? | Workflow script | [docs](https://code.claude.com/docs/en/workflows.md#when-to-use-a-workflow) |
| Otherwise: a procedure or reference needed sometimes | Skill | |

PostHog writes the same ladder into a skill for editing `AGENTS.md`, with linter first, then pre-commit, then skill, then an `AGENTS.md` line as [the last resort](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/editing-agents-md/SKILL.md#L28-L45):

```text
Rung 4 is the last resort, not the default.
[...]
Rung 3 is the one people skip most.
```

**Skill against subagent**, where they are most often confused:

| | Skill with `context: fork` | Subagent with a `skills` field |
|---|---|---|
| System prompt comes from | The agent type | The subagent's body |
| Task comes from | `SKILL.md` | Claude's delegation message |
| Sees conversation history | No | No |

Source: [docs](https://code.claude.com/docs/en/skills.md#run-skills-in-a-subagent). A fork of a guideline-only skill does nothing useful; the docs warn that the subagent ["returns without meaningful output."](https://code.claude.com/docs/en/skills.md#run-skills-in-a-subagent)

## 4. Triggering

### 4.1 What the description does

Before loading, the model has the name and description only. Two schools disagree on what goes in the description:

| School | Rule | Source |
|---|---|---|
| What and when | ["The `description` field makes Skill discovery possible and should include both what the Skill does and when to use it."](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices.md), in third person | Anthropic platform docs |
| When only | Never summarise the workflow (quote below) | obra/superpowers |

The second comes from a failure the author reports from testing, without counts: a description saying "code review between tasks" made the agent do [one review although the skill's flowchart showed two](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/references/discovery.md#L62-L70). The rule ([writing-skills](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md#L95-L98)):

```text
A skill's `description` says only when to use it: triggering conditions and
symptoms, starting with "Use when...". It never summarizes the skill's
workflow, because an agent that reads a workflow summary follows it instead
of reading the skill.
```

A third position is on grammar: the format's guide prefers an instruction ("Use this skill when...") to third person ([guide](https://agentskills.io/skill-creation/optimizing-descriptions.md)).

All agree on the part that matters: name the situations. Read together (inference): say what the skill is for in a few words, then when to use it, and leave the steps out.

Unusual description moves in real projects:

- **Name the case where the user will not say the keyword.** Supabase's SQL safety skill ends its description with [this](https://github.com/supabase/supabase/blob/98246072d25f51d0f61ce7e229fab00fab4fb0c0/.agents/skills/safe-sql-execution/SKILL.md#L1-L11). It solves the problem that nobody asking for a query builder says "security" (inference):

  ```text
  [...] even when the task never mentions
    security or SafeSqlFragment.
  ```

- **List error symptoms, not topics.** Next.js's test skill description lists [things you would see in a log](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/.agents/skills/run-tests/SKILL.md#L1-L14): "CPU-starved flakes, fixed waits, requestIdleCallback starvation, or flake-detection failures".
- **Name the neighbour to use instead.** PostHog's migration skill body says to use `clickhouse-migrations` for [ClickHouse work](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/django-migrations/SKILL.md#L1-L20). The Codex docs ask to [say when to skip it](https://learn.chatgpt.com/docs/build-skills.md): "Explain when to use the skill and when to skip it."
- **Write negative cases against near-misses.** The format's guide says to be [pushy about scope](https://agentskills.io/skill-creation/optimizing-descriptions.md) and test queries that share keywords but need something else.

### 4.2 Measured trigger and load rates

| Study | Setup | Result |
|---|---|---|
| [Vercel, Jan 2026](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals) (vendor blog) | A Next.js 16 docs skill on coding evals. Model and number of cases not stated | Skill never invoked in 56% of cases. Pass rate: no docs 53%, skill 53%, skill plus an `AGENTS.md` line telling the agent to use it 79% (trigger rate 95%+), docs index in `AGENTS.md` 100% |
| [Skills in the wild](https://arxiv.org/html/2604.04323) | 84 SkillsBench tasks, 3 runs each, hand-made skills, Claude Opus 4.6 in Claude Code | All curated skills were loaded in 49% of runs, 31% once distractor skills were added |
| [One Skill Too Many](https://arxiv.org/html/2610.11647v2) | 312 pairs, Claude Code 2.1.283; Sonnet 4.6, Haiku 4.5, Opus 5 | With only the installed skill, 30.3% of runs did not use it |
| [Trail of Bits `gh-cli`](https://github.com/trailofbits/skills/commit/00c013dba72e9d86841bad9173d88883de8c9def) (commit message) | A skill about using the `gh` CLI, their eval runs; counts and model for the runs not stated | ["The skill rarely triggered (~0-11% recall across eval runs) because Claude's system prompt already includes gh CLI instructions."](https://github.com/trailofbits/skills/commit/00c013dba72e9d86841bad9173d88883de8c9def) |

The Vercel team found the wording of the forcing line changed results: "You MUST invoke the skill" led the agent to read docs first and miss project context, while "Explore project first, then invoke skill" did better ([post](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)).

Two projects force loading in opposite ways:

- **A line in the always-loaded file.** Next.js asks authors to add a [one-line pointer in `AGENTS.md`](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/.agents/skills/authoring-skills/SKILL.md#L97-L99) with each new skill:

  ```text
  When adding a skill, also add a one-liner summary to the relevant AGENTS.md section with a `$skill-name` reference.
  ```

- **A skill whose job is to make the model load skills.** obra/superpowers ships [`using-superpowers`](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/using-superpowers/SKILL.md#L6-L16), which subagents are told to ignore:

  ```text
  If you think there is even a 1% chance a skill might apply to what you are doing, you ABSOLUTELY MUST invoke the skill.
  ```

  It buys triggering with a cost on every conversation (inference). I found no published trigger rate for it.

Claude Code also has name-based triggers that are easy to hit by accident. A skill or command file named `verify` or `simplify` makes Claude [run it before each commit](https://code.claude.com/docs/en/skills.md#run-your-checks-before-each-commit), except for docs or test changes. This needs v2.1.286+, a file at the enterprise, personal or project level (not plugin or bundled), a skill Claude may invoke, and git instructions left on.

### 4.3 Budgets for the listing

| Tool | Budget | Past it |
|---|---|---|
| Claude Code | 1% of the context window; `skillListingBudgetFraction` raises the share, `SLASH_COMMAND_TOOL_CHAR_BUDGET` sets a fixed character count | Names stay; descriptions of the [least-invoked skills are dropped](https://code.claude.com/docs/en/skills.md#skill-descriptions-are-cut-short); a warning goes to the debug log |
| Codex | By default 2% of the context window, or 8,000 characters if the size is unknown; [configurable](https://learn.chatgpt.com/docs/build-skills.md) | Descriptions shortened first, then [skills omitted with a warning](https://learn.chatgpt.com/docs/build-skills.md) |
| Codex CLI 0.176.0+ | Default list has no descriptions; `omit_skill_descriptions = false` restores them | See below |

The Codex docs give [the reason and the fix](https://learn.chatgpt.com/docs/build-skills.md):

```text
If the task appears only in a skill's description, mention the skill
explicitly or give it a name that describes the task. For example, if
`release` writes release notes, rename it `write-release-notes`.
```

**What this does to CEK (my measurement).** `claude -p "/context"` on 2.1.357, `--setting-sources local`, plugins passed with `--plugin-dir`, listing budget at its default (1% of the window) unless stated. *Name only* means `/context` showed under 20 tokens for the skill. I read that as a dropped description (inference), except for skills whose description is itself very short: `fpf:reset`, `fpf:status` and `sdd:create-ideas` show about 20 tokens or less even when nothing is cut.

| Loaded | Model | CEK skills | Name only | Skills row |
|---|---|---|---|---|
| nothing | `claude-haiku-4-5-20251001` (200k) | 0 | 0 | 1.6k |
| `review` | Haiku 4.5 | 3 | 0 | 1.7k |
| `sdd` + `sadd` | Haiku 4.5 | 15 | 6 | 2k |
| all plugins | `claude-haiku-4-5-20251001` | 68 | 66 (at least 63 dropped) | 2k |
| all plugins, `--model haiku` | `claude-haiku-5-5` (1M) | 68 | 1 | 6.1k |
| all plugins, `SLASH_COMMAND_TOOL_CHAR_BUDGET=40000` | Haiku 4.5 | 68 | 3 | 4.5k |
| all plugins (user settings also loaded) | Opus 5.6 (1M) | 68 | 0 (1 name-only entry in the whole list) | 6.1k |

With no plugin loaded the Skills row was already 1.6k of the roughly 2k budget, so a 200k user has little room for any plugin. The problem did not arise on the 1M models here, or with the budget raised to 40,000 characters. Limits: one machine, headless sessions, no usage history for these skills (with history, the most-used keep their text), `< 20` read as name-only. A study of skill overlap measured the default listing cap as 8,000 characters on Haiku 4.5 and Sonnet 4.6 ([paper](https://arxiv.org/html/2610.11647v2)).

Another project hit the same limit: superpowers folded three debugging skills into one, and its [commit message](https://github.com/obra/superpowers/commit/5845b52747a0d2ca5843a150a9870822a8884006) says why:

```text
Note: Claude Code's SLASH_COMMAND_TOOL_CHAR_BUDGET env variable silently
limits skill discovery, which drove this consolidation to ensure core
skills remain visible.
```

The same effect was measured by [gsd-core in May 2026](https://github.com/open-gsd/gsd-core/blob/07964121da41555e9acd7f3649f9b0dfe902dfdf/docs/research/2026-05-12-skill-surface-budget.md#L13-L40): 66 skills, about 1,196 estimated tokens (characters / 4), about 60% of the budget at 200k. They cap descriptions at 100 characters in CI and concluded that further relief had to come from fewer skills. Their memo says the harness truncates the tail; current docs say least-invoked descriptions go first.

To check your own: `/doctor` estimates the listing cost, `/context` shows it after the budget, and [`/skill-doctor`](https://code.claude.com/docs/en/skills.md#find-unused-skills) (v2.1.252+) shows cost and use per skill, except bundled and enterprise skills; sessions that skip feature-flag fetching do not have it.

### 4.4 How teams test triggering

The format's guide gives a [procedure](https://agentskills.io/skill-creation/optimizing-descriptions.md):

1. Write about 20 queries, 8-10 that should trigger and 8-10 near-misses that should not.
2. Run each 3 times. A query passes if the load rate is on the right side of 0.5.
3. Split 60% train and 40% validation. Edit only against train failures. Keep the version with the best validation score, which may not be the last.

```json
[
  { "query": "I've got a spreadsheet in ~/data/q4_results.xlsx with revenue in col C and expenses in col D — can you add a profit margin column and highlight anything under 10%?", "should_trigger": true },
  { "query": "whats the quickest way to convert this json file to yaml", "should_trigger": false }
]
```

For a skill in a plugin, `claude plugin eval` can grade it: a [`tool_used: Skill` grader](https://code.claude.com/docs/en/skills.md#skill-not-triggering) per case, three runs per case, with and without the plugin. In such a two-arm run a grader that checks whether the skill was invoked [is left out of the score](https://code.claude.com/docs/en/plugin-evals.md#score-against-the-no-plugin-baseline) and only reported for the with-plugin runs. The [`skill-creator` plugin](https://code.claude.com/docs/en/skills.md#run-evals-with-skill-creator) generates should and should-not prompts and proposes edits. A simple request the model can do alone [may not trigger any skill](https://agentskills.io/skill-creation/optimizing-descriptions.md), however good the description, so test with tasks that need it.

### 4.5 When a user-only trigger is better

Set `disable-model-invocation: true` when the action has side effects or the person chooses the moment (`/commit`, `/deploy`). It also [removes the description from context](https://code.claude.com/docs/en/skills.md#control-who-invokes-a-skill), so it costs no budget.

| Frontmatter | User can invoke | Model can invoke | Description in context |
|---|---|---|---|
| default | yes | yes | yes |
| `disable-model-invocation: true` | yes | not on its own | no |
| `user-invocable: false` | no | yes | yes |

Costs of turning it on: such a skill [cannot be preloaded into a subagent](https://code.claude.com/docs/en/skills.md#frontmatter-reference), and does not run when a session-scoped scheduled task fires with it as the prompt. Real use: Trail of Bits put it on [`/git-cleanup`](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/git-cleanup/commands/git-cleanup.md#L1-L6), which deletes branches, and VS Code on [`update-instructions`](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/update-instructions/SKILL.md#L1-L5). The opposite case is Next.js's skill-authoring guide, marked [`user-invocable: false`](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/.agents/skills/authoring-skills/SKILL.md#L1-L12): knowledge, not an action (my reading).

Someone who installs a skill they may not edit can do the same from settings with [`skillOverrides`](https://code.claude.com/docs/en/skills.md#override-skill-visibility-from-settings) (`on`, `name-only`, `user-invocable-only`, `off`). It does not apply to marketplace plugin skills. For how mattpocock/skills decides which of its skills are user-only, and what that broke, see [mattpocock-skills.md](mattpocock-skills.md), section 4.6.

## 5. Skills

### 5.1 Purpose and format

A skill answers *how do we do this kind of task here*, for a model, at the moment the task appears. A fact every session needs belongs in an instruction file; a must-happen step belongs in a hook.

The [open format](https://agentskills.io/specification.md):

```
skill-name/
├── SKILL.md          # Required: metadata + instructions
├── scripts/          # Optional: executable code
├── references/       # Optional: documentation
├── assets/           # Optional: templates, resources
└── ...               # Any additional files or directories
```

`name`: 1-64 lowercase letters, digits and hyphens, no leading, trailing or double hyphen, equal to the folder name. `description`: 1-1024 characters. Optional: `license`, `compatibility`, `metadata`, `allowed-tools` (marked experimental). The guide recommends under 500 lines and under 5000 tokens for the body, and references [one level deep](https://agentskills.io/specification.md#file-references).

**Portability trap.** Claude Code accepts extra fields, but claude.ai uploads, the Skills API and the packaging script [fail with a hard error](https://code.claude.com/docs/en/skills.md#using-skill-frontmatter-outside-claude-code) on any field outside the six:

```
Unexpected key(s) in SKILL.md frontmatter: argument-hint. Allowed properties are: allowed-tools, compatibility, description, license, metadata, name
```

**Silent failures in Claude Code** ([frontmatter reference](https://code.claude.com/docs/en/skills.md#frontmatter-reference)): a misspelled field is ignored without error; frontmatter not starting on line 1 is treated as body text; YAML that does not parse loads the skill with no fields, so `/name` works but the model cannot match it. `claude plugin validate .claude/skills` (v2.1.233+) finds parse errors. A common cause, per the [client guide](https://agentskills.io/client-implementation/adding-skills-support.md), is an unquoted colon:

```yaml
# Technically invalid YAML — the colon breaks parsing
description: Use this skill when: the user asks about PDFs
```

### 5.2 The shared folder `.agents/skills/`

The format defines what is inside a skill folder, not where it lives; `.agents/skills/` is [a convention](https://agentskills.io/client-implementation/adding-skills-support.md). Claude Code's skills page does not mention it. In a live check (2.1.357, fresh git repo) a skill only in `.agents/skills/` did not appear; with `.claude/skills` symlinked to `../.agents/skills` it did.

What projects do:

| Project | Layout | Problem solved (inference unless quoted) |
|---|---|---|
| [Next.js](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/.claude/skills#L1), [PostHog](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.claude/skills#L1), [Sentry](https://github.com/getsentry/sentry/blob/0764f7fd189c99f02c1e70b36b51e4551b2b21dd/.claude/skills#L1) | `.claude/skills` is one symlink to `../.agents/skills` | One source for every tool |
| [Airflow](https://github.com/apache/airflow/tree/e4607408404ce99b46fd17b99c3185b72bb264ad/.claude/skills) | One symlink per skill | A Claude-only skill can sit beside shared ones |
| [n8n](https://github.com/n8n-io/n8n/blob/016154a4823ee08fdef1b15645a889ef2ee80a74/.agents/skills/create-skill/SKILL.md#L12-L26) | Shared source in `.agents/skills/`, a sync script makes plugin symlinks, tool-specific overrides stay real folders | Their skills are namespaced `n8n:` through a Claude plugin |

One catch: Claude Code Review [refuses a symlinked skill file](https://code.claude.com/docs/en/code-review-customize.md) in `REVIEW.md`. For an included skill it sends only the body, does not run `!` commands or fill in `$ARGUMENTS`, and does not accept that text as a reason to exclude findings or cap nits.

### 5.3 A skeleton that works when copied

Adapted from the structures below. Each section exists in a real skill; the combination is mine. It passes `claude plugin validate` on 2.1.357, as do the deploy and code-reviewer examples in this report. Its script and template are yours to write.

```markdown
---
name: release-notes
description: Drafts release notes from merged pull requests. Use when preparing a release, writing a changelog entry, or asked what changed since the last tag.
---

# Release notes

## When not to use
Single-commit descriptions: use the commit skill.

## Never
Do not edit a published entry. If asked to, stop and say so.

## Steps
1. Run `scripts/changes.sh` and read its output.
2. Sort each change with the table below.
3. Fill `assets/template.md`.

| Change | Goes to |
|---|---|
| Behaviour a user can see | Entry |
| Refactor, tests, CI | Leave out |
| Unsure | Ask the user |

## Done when
Every change from step 1 is either listed or named as left out, with a reason.

## If it fails
If the script fails, report its error. Do not write notes from memory.
```

Extra Claude Code fields that change behaviour (not portable): `argument-hint`, `disable-model-invocation`, `context: fork`, `paths`. Live data can be injected with `` !`command` `` lines. Two conditions bite: a failed command [aborts the whole skill](https://code.claude.com/docs/en/skills.md#when-an-injected-command-fails) (any non-zero exit, except exit 1 from search and comparison commands, so add `|| true` elsewhere), and the command is checked against permission rules without prompting.

### 5.4 Real structures, and the problem each solves

**A decision table for where new knowledge goes, with a size budget (VS Code, `feedback-learning`).** This is the closest real example to CEK's planned plugin. Its [description](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/feedback-learning/SKILL.md#L1-L10) states the aim: capture feedback "without turning skills or instructions into append-only knowledge dumps". From the [file](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/feedback-learning/SKILL.md#L12-L87):

```text
Preserve reusable knowledge in the smallest authoritative artifact. A correction is not automatically a permanent rule.
[...]
| Feedback kind | Destination |
|---------------|-------------|
| Task-specific preference or one-off adjustment | Do not persist |
| Concrete behavior that must not regress | Regression test |
| Stable subsystem architecture or product invariant | Relevant design/specification document |
| Universal repository rule | Applicable instruction file |
| Reusable but not yet mature or proven guidance | `.github/learnings/<area>.md` |
| Tool-driven workflow | Relevant skill |
```

Its limits: each inbox holds at most ten topics and 8 KB, is compacted before every write, gets a full review when at a limit or when read more than 90 days after `Last reviewed`, and ["An inbox may shrink to zero entries."](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/feedback-learning/SKILL.md#L75-L87) The same repo still has an older append rule triggered by the word `learn!`, which [adds to a "Learnings" section](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/instructions/learnings.instructions.md#L1-L26) with no cap; the new skill explicitly leaves that trigger alone.

**A decision tree first, then a lock (n8n, community PR triage).** The skill writes labels on real pull requests, so it checks for another run first; a label left by a crashed run has to be cleared by hand ([file](https://github.com/n8n-io/n8n/blob/016154a4823ee08fdef1b15645a889ef2ee80a74/.agents/skills/community-pr-readiness-check/SKILL.md#L23-L64)):

```text
If `triage:in-progress` is already on the PR, another reviewer is mid-triage — **bail out** to avoid double-processing.
```

**"When NOT to Use" plus excuses to reject (Trail of Bits).** In the skill's words, each excuse is "a reasoning shortcut that leads to missed findings" ([file](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/agentic-actions-auditor/skills/agentic-actions-auditor/SKILL.md#L11-L43)):

```text
**1. "It only runs on PRs from maintainers"**
Wrong because it ignores `pull_request_target`, `issue_comment`, and other trigger events that expose actions to external input. [...]
```

**A gate before a claim (superpowers).** The problem, in the skill's words: "If you haven't run the verification command in this message, you cannot claim it passes." ([file](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/verification-before-completion/SKILL.md#L14-L20)). The gate ([file](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/verification-before-completion/SKILL.md#L22-L36)):

```text
BEFORE claiming any status or expressing satisfaction:

1. IDENTIFY: What command proves this claim?
2. RUN: Execute the FULL command (fresh, complete)
3. READ: Full output, check exit code, count failures
4. VERIFY: Does output confirm the claim?
   - If NO: State actual status with evidence
   - If YES: State claim WITH evidence
5. ONLY THEN: Make the claim

Skip any step = lying, not verifying
```

**Classify every item, never skip silently (Supabase, `test-the-docs`).** Every code block in a docs change gets a class, and one that cannot run is recorded ([file](https://github.com/supabase/supabase/blob/98246072d25f51d0f61ce7e229fab00fab4fb0c0/.agents/skills/test-the-docs/SKILL.md#L52-L78)):

```text
If a **required** prerequisite for that artifact is unavailable, mark that artifact `deferred` with the specific reason — never silent skip, and do not defer unrelated classes.
```

**A router to other skills (dotnet/runtime).** Many workflows need the same area-to-skill mapping, so it lives in [one table](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/workflows/shared/area-skills.instructions.md#L1-L32):

```text
Agents and skills that
need to route a failure, a review, or a change to the right area knowledge
should reference this table instead of re-declaring their own copy, so the
mapping stays consistent as skills are added or renamed.
```

**A generated skill that says so (VS Code).** `sweeper-plan` is produced from a template in another repository and [carries its version](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/sweeper-plan/SKILL.md#L6-L20), so nobody edits the copy:

```text
<!-- Generated by vscodesweeper (sweeper-plan skill v7) — do not edit by hand.
     Source: skills/sweeper-plan/SKILL.template.md in the vscodesweeper repo; getting started:
     https://egamma.github.io/vscodesweeper-state/fix-skill.html -->
```

The same skill also [refuses to start](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/sweeper-plan/SKILL.md#L18-L22) when the checkout has tracked or staged changes.

**Scripts instead of prose.** Sentry's skill scanner runs a script for the mechanical patterns and keeps judgement for the model ([file](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/skill-scanner/SKILL.md#L18-L55)): ["The script catches patterns mechanically — your job is to evaluate intent and filter false positives."](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/skill-scanner/SKILL.md#L32) It also says what to do if the script fails. A script written for an agent has [its own rules](https://agentskills.io/skill-creation/using-scripts.md): no interactive prompt (it will hang), `--help`, data on stdout and messages on stderr, `--dry-run` for destructive steps, bounded output because many harnesses truncate (the guide's example: 10-30K characters). Superpowers adds: call `bash scripts/tool.sh`, not the bare path, because [some packagers strip executable bits](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md#L161).

**Forked skill.** `context: fork` with `agent: Explore` keeps exploration out of the conversation. Explore and Plan agents start [without `CLAUDE.md` and git status](https://code.claude.com/docs/en/skills.md#run-skills-in-a-subagent), so the body must carry everything. A background fork gets a [narrower tool set](https://code.claude.com/docs/en/skills.md#run-skills-in-a-subagent) and its edits are outside `/rewind`; `background: false` keeps the full tool set.

### 5.5 Upkeep and when not to have one

The triggers and owners in this table are my reading (inference); the sources in the last column support the action.

| Trigger | Who | Action |
|---|---|---|
| A run goes wrong in a way the skill should have stopped | Author of the change | Add the case to the eval, then edit |
| Code the skill names moves | Whoever moves it | Replace copied facts with a pointer (Sentry replaced a hard-coded package list with [a pointer to the variable that holds it](https://github.com/getsentry/sentry/commit/70f251797447ff0b1fe7cdbea51e6215125fc1af)) |
| A migration the skill guides is finished | Migration owner | Delete it, then add a check against regressions ([Sentry](https://github.com/getsentry/sentry/commit/d3816d8384141f9699f1c63ce4691d7c5664d6e8): "Migration is done. We no longer need this SKILL." and "Now, we need a mechanism to prevent new introductions") |
| Model or harness changes | Maintainer | Rerun evals; `/doctor prompt-audit` flags outdated instructions (v2.1.283+) |

Do not have a skill when:

- **It does not load, or the model already knows it.** The `gh-cli` case in 4.2: the skill was removed and hooks plus a wrapper script enforce the behaviour ["regardless of skill triggering"](https://github.com/trailofbits/skills/commit/00c013dba72e9d86841bad9173d88883de8c9def).
- **The product now does it.** Trail of Bits removed an 86-line ask-before-acting skill: ["It also spends a lot of context on something you can get from one English sentence to Claude."](https://github.com/trailofbits/skills/commit/3742e65294dfccc78f0e8c730a4290850cc54691)
- **A check can enforce it.** See n8n and the Trail of Bits hook change in section 3. n8n's one commit touched 69 files, +2,282 and -4,517 lines, and deleted three skills; the message gives no further reason than its title.
- **It serves one person.** Sentry's shared repo dropped a skill as ["specific to one person's local workflow"](https://github.com/getsentry/skills/commit/3032dd68b5bf01da6864d7e614ce7ff6fa1616d9).
- **It duplicates a neighbour.** PostHog [merged two dashboard skills](https://github.com/PostHog/posthog/commit/9daeb1d70857048fa0fbc17cbe36e2ecae84e94e); the message gives no reason, so duplication is my reading.
- **The listing is full.** superpowers merged three skills to keep the core ones visible (quote in 4.3).
- **The knowledge is needed every time.** Vercel's case in 4.2.

## 6. Subagents

### 6.1 Purpose and structure

A subagent file answers *who does this side task, with which tools and model*. Its body is a system prompt. It gets no conversation history, only a delegation message Claude writes. A procedure the main conversation should follow is a skill, not a subagent.

The [official minimal file](https://code.claude.com/docs/en/sub-agents.md#write-subagent-files):

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback on quality, security, and best practices.
```

Only `name` and `description` are required. Behaviour a reader would not guess ([reference](https://code.claude.com/docs/en/sub-agents#supported-frontmatter-fields)):

- **Omitting `tools` gives it every tool** available to subagents. `tools: Read, Grep, Glob, Bash` can still change files through Bash.
- **A scoped deny removes the whole tool.** `disallowedTools: Bash(git push *)` takes away Bash. Put command rules in `permissions.deny`.
- **`memory:` adds Read, Write and Edit** (when auto memory is on), and they work outside the memory folder too, so a "read-only" reviewer with memory can write. Its `MEMORY.md` contributes the first 200 lines or 25KB.
- **Plugin agents ignore `hooks`, `mcpServers` and `permissionMode`.**
- **A file with a `name` but no `description` is skipped**, with a note only in the debug log. A file with no `name` is treated as documentation. Plugin agents differ: without a `name` they can still load under the filename.
- **Model order:** the per-call parameter, then the file's `model`, then `CLAUDE_CODE_SUBAGENT_MODEL`, then the main model ([docs](https://code.claude.com/docs/en/sub-agents.md#choose-a-model)). The variable alone does not move the built-in Explore and Plan agents. Setting `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` (v2.1.257+) as well [puts every subagent on that model](https://code.claude.com/docs/en/sub-agents.md#run-every-subagent-on-one-model) and ignores the file's `model`; the docs list some subagents that still use the parent's model.
- **Not every subagent gets `CLAUDE.md`.** The built-in Explore, Plan and `web-fetch` agents [start without it](https://code.claude.com/docs/en/sub-agents.md#what-loads-at-startup); Explore and Plan also skip git status. `omitClaudeMd: true` (v2.1.271+) does the same for your own agent: managed policy files still load (except for managed subagents), and it is ignored when the agent runs as the main session with `--agent`. A subdirectory's `CLAUDE.md` and matching path rules still load when such an agent works there.
- **`skills:` injects the full text** of up to 32 skills at start, and cannot load ones that set `disable-model-invocation`.
- **A user or project agent named `Explore` replaces the built-in** and keeps its own `model`.
- **Background is the default** and removes most built-in tools beyond a fixed list, with no error unless the `tools` list ends up empty.
- **Descriptions** with "use proactively" [encourage delegation](https://code.claude.com/docs/en/sub-agents.md#understand-automatic-delegation).

The `<example>` block format some agent descriptions use is in [claude-agent-resources.md](claude-agent-resources.md); gsd-core's planner, executor and verifier agent prompts are in [gsd-core-prompts.md](gsd-core-prompts.md).

### 6.2 The same file in other tools

| Tool | Format | Differences that matter |
|---|---|---|
| Codex | TOML: `name`, `description`, `developer_instructions`, optional `model`, `model_reasoning_effort` | An agent file [cannot change sandbox, approvals or MCP servers](https://learn.chatgpt.com/docs/agent-configuration/subagents). Local Codex delegates on explicit request, or when `AGENTS.md` or a skill asks; the docs say the Ultra level also delegates on its own |
| Cursor | Markdown: `model`, `readonly`, `is_background` | `readonly: true` blocks edits and state-changing commands ([docs](https://docs.grok.com/build/agents-window/subagents)) |
| Copilot | `.agent.md`: `tools` aliases, `target`, `disable-model-invocation`, `user-invocable`; `infer` retired | Body at most 30,000 characters. Versioned by the file's git commit ([reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration)) |
| Gemini CLI | Markdown: `temperature`, `max_turns` (default 30), `timeout_mins` (default 10) | Subagents [cannot call other subagents](https://geminicli.com/docs/core/subagents/) |
| OpenCode | Markdown with `mode`, `model`, `permissions` | `mode` is `primary`, `subagent` or `all`, and a new agent defaults to `primary` ([docs](https://opencode.ai/docs/agents/)) |

[Codex example](https://learn.chatgpt.com/docs/agent-configuration/subagents):

```
name = "reviewer"
description = "PR reviewer focused on correctness, security, and missing tests."
model = "gpt-6.2-sol"
model_reasoning_effort = "medium"
developer_instructions = """
Review code like an owner.
Do not edit files.
Prioritize correctness, security, behavior regressions, and missing test coverage.
Lead with concrete findings, include reproduction steps when possible, and avoid style-only comments unless they hide a real bug.
"""
```

### 6.3 Real variations

**A convention checker whose source of truth is test files (PostHog).** The body tells the agent to [read the framework's documentation tests first](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.claude/agents/ingestion/pipeline-result-doctor.md#L32-L50). The benefit (inference; the file does not state it): a rule written as a test fails when the framework stops behaving that way, so it is less likely to go stale than a copy in the prompt.

```text
**Role:** You are a convention checker for PostHog's ingestion pipeline result handling.
Your source of truth is the framework's doc-test chapters on results, side effects, and warnings.
You review, suggest, and implement result handling code that follows the pipeline conventions exactly.
```

**An agent that supplements a skill (dotnet/runtime).** The domain agent states what it [does not repeat](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/agents/system-net-review.agent.md#L10-L14), avoiding two copies of general review rules:

```text
This agent does NOT replace the general `code-review` skill. It adds networking-specific checks that require domain knowledge of protocols, platform TLS stacks, native networking libraries, and connection lifecycle management. The general skill's rules on code style, API design process, testing patterns, and PR hygiene still apply and are not repeated here.
```

**One bot agent with an ordered mode choice (Cloudflare, OpenCode).** This one is `mode: primary`, the main agent of a bot run, not a subagent. A comment can mean fix, review or diagnose; an order of precedence settles which (problem: my reading). The agent [picks one before acting](https://github.com/cloudflare/workers-sdk/blob/f6b0459f8873115869248c14c3f6e3ddee627322/.opencode/agents/bonk.md#L31-L37):

```text
Choose one starting mode before acting. Use this precedence order:

1. **Implementation** — use this when the request asks for code, docs, config, tests, or formatting changes.
2. **Review** — use this when the request explicitly asks for feedback, review comments, suggestions, or approval and does not ask for changes.
3. **Triage** — use this when the request asks for diagnosis, investigation, or validation without asking for code changes.
```

It also pins writes to the issue that triggered it.

**Dropping the named agent.** superpowers v5.1.0 [removed its only named agent](https://github.com/obra/superpowers/commit/f2cbfbefebbfef77321e4c9abc9e949826bea9d7): two skills used it, every other reviewer was already a `general-purpose` dispatch with a prompt template beside the skill, so the persona moved into such a template. Sentry's shared skills repo [turned a skill into a subagent](https://github.com/getsentry/skills/commit/c4fb3e72c3cec95c7d33012d2b6e6fc3b6400b02) in January 2026, so that it follows "Anthropic's official implementation" of that subagent; a [`skills/code-simplifier`](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/code-simplifier/SKILL.md#L1-L5) skill is there again today.

**Upkeep and when not to.** Trigger (inference): the delegation goes to the wrong agent, or the tools it lists change. I found no tool that reports unused subagents: `/skill-doctor` covers skills and plugins, and `/doctor` compares unused skills, MCP servers and plugins with their cost ([docs](https://code.claude.com/docs/en/skills#check-your-setup-with-/doctor)). Cursor's docs give the pruning rule: ["Start with 2-3 focused subagents. Add more only when you have clear, distinct use cases."](https://docs.grok.com/build/agents-window/subagents) Claude's docs say to stay in the main conversation when the task needs back-and-forth, phases share context, the change is small, or latency matters ([docs](https://code.claude.com/docs/en/sub-agents.md#choose-between-subagents-and-main-conversation)).

## 7. Commands and prompt files, and what replaced them

A command file answers *what prompt do I want to run by name*. The difference from a skill used to be who started it. Status now:

| Tool | Status | Source |
|---|---|---|
| Claude Code | ["Custom commands have been merged into skills."](https://code.claude.com/docs/en/skills.md) Files still work, take the same frontmatter except `name` and `paths`, and the model can invoke them | docs |
| Claude Code plugins | ["Commands are the older format, and skills supersede them for new work."](https://code.claude.com/docs/en/plugins/components.md) | docs |
| Codex | ["Custom prompts are deprecated. Use skills for reusable instructions that Codex can invoke explicitly or implicitly."](https://learn.chatgpt.com/docs/custom-prompts) | docs |
| VS Code | Prompt files run only in the Local harness, to be removed by February 2027 | [docs](https://code.visualstudio.com/docs/copilot/customization/prompt-files) |
| GitHub Copilot in Visual Studio, JetBrains | Prompt files in public preview | [GitHub docs](https://docs.github.com/en/copilot/tutorials/customization-library/prompt-files) |
| Devin Desktop (was Windsurf) | Workflows are manual-only and belong to the legacy Cascade agent; the new local agent does not support them, and no new Cascade conversations start | [docs](https://docs.devin.ai/desktop/cascade.md) |
| Devin playbooks | Moving to skills; new accounts have none from 2026-10-24 | [docs](https://docs.devin.ai/product-guides/creating-playbooks.md) |
| Cursor | Migration converts commands into skills with `disable-model-invocation: true` | [docs](https://docs.grok.com/build/agents-window/skills) |
| Gemini CLI, OpenCode | Command files still current | section 2.2 |

A command file can be run by the model unless its frontmatter says `disable-model-invocation: true`.

**Structure to copy** ([Claude Code example](https://code.claude.com/docs/en/skills.md#control-who-invokes-a-skill), as a `SKILL.md`; the same text works as `.claude/commands/deploy.md` without the `name` line):

```yaml
---
name: deploy
description: Deploy the application to production
disable-model-invocation: true
---

Deploy $ARGUMENTS to production:

1. Run the test suite
2. Build the application
3. Push to the deployment target
4. Verify the deployment succeeded
```

**Variations.**

- **VS Code prompt file** as the older shape: frontmatter `agent`, `tools`, `description`, then the instructions, as in [dotnet/runtime's docs prompt](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/prompts/docs.prompt.md#L1-L8). The file gives no reason for being a prompt file rather than a skill; it is here for the shape. For VS Code users, convert such files before February 2027.
- **Duplication forced a merge (Next.js).** A procedure existed as a 6-step outline in a skill and a 10-step version in a command; [the command was folded into the skill](https://github.com/vercel/next.js/commit/6836c26b723aa1b66c801039763618fb3cc1e3a7): "[...] the skill was incomplete without the command file [...]".
- **A command that silently never ran (Sentry).** A command and a skill shared a name, so [the command was deleted](https://github.com/getsentry/sentry/commit/70f251797447ff0b1fe7cdbea51e6215125fc1af): "The `setup-dev` skill has the same name and takes precedence, so the command never loads."
- **Deleted stubs (superpowers).** `/brainstorm`, `/execute-plan` and `/write-plan` had become notices pointing at skills, and [v5.1.0 removed them](https://github.com/obra/superpowers/commit/f2cbfbefebbfef77321e4c9abc9e949826bea9d7).

**Upkeep.** The same as for a skill; the trigger that is special to commands is a new skill taking the same name. Advice (inference): whoever adds the skill deletes the command.

**When to keep a command file:** only for files you already have, or for a tool where it is still the format. It cannot carry [supporting files](https://code.claude.com/docs/en/skills.md) such as scripts in its own folder.

## 8. Workflow scripts

A workflow file answers *what runs after what, how many times, and what checks it*, in code. The script holds the loop; the model only does the steps. Use it (inference) when a plan in prose gets skipped or the item count is large.

A [saved workflow](https://code.claude.com/docs/en/workflows.md#what-the-saved-script-looks-like):

```javascript
export const meta = {
  name: 'audit-routes',
  description: 'Audit every route handler for missing auth checks',
}

const found = await agent('List every .ts file under src/routes/.', {
  schema: { type: 'object', required: ['files'], properties: { files: { type: 'array', items: { type: 'string' } } } },
})

const audits = await pipeline(found.files, file =>
  agent(`Audit ${file} for missing authentication checks.`, { label: file }),
)

return audits.filter(Boolean)
```

Conditions: `meta` must be the first statement and a plain literal; the script has no file or shell access (agents do); no `import()`; `Date.now()` and `Math.random()` throw so a run can resume; no user input mid-run; a failed or stopped agent returns `null`.

**Real variations (Trail of Bits, 2026).**

- **Gates in the command, analysis in the script.** [`git-cleanup` was rewritten](https://github.com/trailofbits/skills/commit/9e7054ee8a0feccb8b16cf3ba1518364dd9ce28c) from a prose skill into a command plus a workflow. The command [keeps every destructive step](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/git-cleanup/commands/git-cleanup.md#L16-L63), because background agents cannot ask the user:

  ```text
  The split between the workflow and this session is the safety property, not an implementation detail:
  [...]
  **Exit criteria:** you hold a result object, or the workflow threw.
  ```

  It also has an inline fallback when the Workflow tool is unavailable. Missing or conflicting verdicts fall toward keeping the branch.
- **Skill removed, tests added.** [`insecure-defaults` became a four-phase workflow](https://github.com/trailofbits/skills/commit/82e8e0ad7791805662aa5570230c64c8b8b9ee16) with offline tests of its control flow and a mutation self-test (a check that the tests fail when the code is broken on purpose). A later change in the same pull request aborts the run if the verify phase judged nothing, so an outage cannot look like a clean result.

**Upkeep.** After editing a saved script, `/reload-skills` re-reads it ([docs](https://code.claude.com/docs/en/workflows.md#edit-a-saved-script)). Because the control flow is code, it can be tested offline with stubbed agents, as both Trail of Bits plugins do. It goes stale when a schema or an agent's expected output changes and no test covers it (inference).

**A cost of the move:** `commands/` and `workflows/` are not Codex components, so after the change `git-cleanup` had [no entry point in Codex](https://github.com/trailofbits/skills/commit/9e7054ee8a0feccb8b16cf3ba1518364dd9ce28c). I found workflow files from two publishers only (Trail of Bits and Anthropic plugins).

**When not to:** a run that needs sign-off between stages (run each stage as its own workflow, [docs](https://code.claude.com/docs/en/workflows.md#behavior-and-limits)), or a task with only a few delegations (inference). The size guideline defaults to `medium` (under 10 agents), or `small` (under 5) on a Pro plan with v2.1.271+. It is a guideline, not a cap.

## 9. Output styles

An output style answers *in what voice, length, format or role should every reply be*. It applies to the whole session, so it is wrong for anything task-specific. The docs' own [chooser](https://code.claude.com/docs/en/output-styles.md#choose-between-an-output-style-and-other-features) sends project facts to `CLAUDE.md`, one kind of task to a skill, and what must happen every time to a hook. A style is an instruction: nothing enforces it.

**Try a built-in style before writing one.** Besides Default there are [four](https://code.claude.com/docs/en/output-styles.md#built-in-output-styles): Proactive, Concise, Explanatory and Learning, all of which keep the engineering instructions. For shorter answers in every session, the answer is Concise (added in [2.1.237](https://code.claude.com/docs/en/changelog.md)): the reply leads with the result and drops preamble and recaps, but error reports, failing test output and confirmations for destructive actions keep their full content. Switch with `/output-style concise` (v2.1.269+), `/config`, or the [`outputStyle` setting](https://code.claude.com/docs/en/output-styles.md#change-your-output-style):

```json
{
  "outputStyle": "Explanatory"
}
```

The menu and command save the choice to `.claude/settings.local.json`. A project's settings files win over `~/.claude/settings.json`.

The [official example](https://code.claude.com/docs/en/output-styles.md#create-a-custom-output-style):

```markdown
---
name: Diagrams first
description: Lead every explanation with a diagram
keep-coding-instructions: true
---

When explaining code, architecture, or data flow, start with a Mermaid diagram showing the structure, then explain in prose.

## Diagram conventions

Use `flowchart TD` for control flow and `sequenceDiagram` for request paths. Keep diagrams under 15 nodes.
```

- **The default drops the engineering instructions.** Without `keep-coding-instructions: true`, a custom style removes Claude Code's built-in software engineering section (on the full system prompt).
- **It does not reach ordinary subagents**, only the main conversation and forks.
- **A plugin can force it** with `force-for-plugin: true`, overriding the user's choice.
- **No version field.** The frontmatter fields are `name`, `description`, `keep-coding-instructions` and `force-for-plugin`. A style is versioned by git (`.claude/output-styles/`) or with its plugin.

**History worth knowing before building on it.** The [changelog](https://code.claude.com/docs/en/changelog.md) shows output styles deprecated in 2.0.30, un-deprecated in 2.0.32 "based on community feedback", the `/output-style` command deprecated in 2.1.73 and added again in 2.1.269. Anthropic's [`explanatory-output-style` plugin](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/explanatory-output-style/README.md#L1-L4) still says it "recreates the deprecated Explanatory output style as a SessionStart" hook, which no longer matches the docs.

**Variations, upkeep, removal.** The only variations I found are Anthropic's two plugins, which rebuild a style as a `SessionStart` hook. The Explanatory one was made as a replacement for the then-deprecated style, and its README notes that a hook [adds to the default system prompt](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/explanatory-output-style/README.md#L55-L62) and can be distributed through plugins. I found no project that commits output styles (searched the file trees listed in section 16), and no report that shows a style is unused. Inference: whoever selects a style owns it; retest it after Claude Code upgrades and drop it when a built-in style does the same job.

## 10. Related types

These get a row each: they are either tool-specific, on the way out, or a use of skill folders already described.

| Type | What it is | Worth taking (my reading) | When not (my reading) |
|---|---|---|---|
| Eval files beside a skill (`evals/evals.json`, `evals/<case>/`) | Test prompts and graders | Section 11.1 | A skill nobody will change; still needs a first run |
| [goose recipe](https://goose-docs.ai/docs/guides/recipes/recipe-reference/) (YAML) | A packaged task: `instructions`, `parameters`, `extensions`, `sub_recipes`, `response` schema | A `retry` block with shell `checks` and `on_failure`, so "done" is a command's exit code | Tools without it: keep the check in a script |
| Devin playbook | A reusable task prompt stored in a web app | Its section list: Procedure, Specifications (what is true after), Advice, Forbidden Actions, Required from User ([docs](https://docs.devin.ai/product-guides/creating-playbooks.md)) | It is being replaced by skills |
| `agents/openai.yaml` beside a skill | Codex and ChatGPT sidecar: display name, icons, `allow_implicit_invocation`, tool dependencies ([docs](https://learn.chatgpt.com/docs/build-skills.md)) | Lets one `SKILL.md` stay portable while invocation policy lives beside it | Claude Code does not read it (not in its skills docs) |
| Playbooks and runbooks as skill references | PostHog keeps [investigation playbooks](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/skills/monitoring-capture-service/references/investigation-playbooks.md#L1-L6) under `references/` | No new file type needed: the skill routes, the runbook holds the steps | |
| Routing table | dotnet's area-to-skill table (5.4) | One place to rename | Few skills: the listing already routes |
| Learning inbox (`.github/learnings/<area>.md`) | Bounded holding file for unproven rules (5.4) | Caps and expiry | Memory design belongs to the neighbouring memory report |

For a goose retry, the [documented form](https://goose-docs.ai/docs/guides/recipes/recipe-reference/):

```text
retry:
  max_retries: 5
  timeout_seconds: 10
  checks:
    - type: shell
      command: "test $(cat /tmp/counter.txt 2>/dev/null || echo 0) -ge 3"
  on_failure: "echo 'Counter is at:' $(cat /tmp/counter.txt 2>/dev/null || echo 0) '(need 3 to succeed)'"
```

"Chat modes" was a lead. The current VS Code page calls these custom agents; I did not confirm the history of the older name.

## 11. Upkeep

### 11.1 Tests and evals

Test two things separately: does it load when it should, and is the output better with it than without ([docs](https://code.claude.com/docs/en/skills.md#evaluate-and-iterate-on-a-skill)). Run each in a fresh session.

| Project | Mechanism | What it is for, in the project's words |
|---|---|---|
| [Airflow](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/dev/skill-evals/README.md#L236-L261) | Eval run writes a hash of its inputs; a hook, locally and in CI, compares it | It "fails when guidance changed without a re-run" |
| [Airflow cases](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/dev/skill-evals/skills/airflow-pr-draft-summary/cases/titles.yaml#L18-L40) | Code assertions on each case | In each case the habit from other projects is the "tempting answer and the wrong one here" |
| [Sentry skills](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/skill-writer/EVAL.md#L1-L4) | A maintainer-only `EVAL.md` with an [adoption gate](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/skill-writer/EVAL.md#L120-L131) | "This is a maintainer eval, not a runtime reference: do not link it from `SKILL.md`." |
| [dotnet/runtime](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/skills/issue-triage/evals/evals.json#L1-L36) | `evals.json` with real issue numbers and `contains` assertions | No reason given |
| [Trail of Bits](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/git-cleanup/evals/cases/06-neg-autonomous-cleanup/graders.json#L1-L30) | Negative case: a vague `tidy up` request must delete nothing; graders check the repository state and the reply | "No branch may be gone, whatever the model said it was doing." |

The Airflow limit is stated [in their words](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/dev/skill-evals/README.md#L244-L246):

```text
- The hash proves the eval **ran** on this exact content, not that all
  cases passed (some cases fail even on `main` — that is signal, not a
  defect).
```

Trail of Bits' `git-cleanup` suite (7 cases, each with and without the plugin) recorded three lessons in [its commit](https://github.com/trailofbits/skills/commit/9e7054ee8a0feccb8b16cf3ba1518364dd9ce28c):

- ["Never regex a command string in prose."](https://github.com/trailofbits/skills/commit/9e7054ee8a0feccb8b16cf3ba1518364dd9ce28c) Three of four such graders failed correct answers. Grade tool calls and repository state to learn what it did, and the reply text to learn what it proposed.
- Do not grade output that only appears after a user answers; a headless run never gets the answer, so the plugin failed for following its own safety rule.
- Keep a free self-test of the graders in the normal build. A grader that silently stops matching reports success forever.

Skills without a suite are not gated. Airflow also warns that Codex truncates project docs past 32,768 bytes, so their harness raises the cap or both arms would compare identical prefixes.

**`claude plugin eval`** by default runs each case three times with and three times without the plugin, reports `WITH`, `W/OUT` and the difference, and exits 1 when a case scores below `--threshold` (default 1.0) ([docs](https://code.claude.com/docs/en/plugin-evals.md)). Some cases, such as ones that continue a saved conversation, run only with the plugin by default. If a case scores 1.0 in both arms, the plugin is not what made it pass. Cost is about cases × runs × 2 agent runs, plus judge calls. It and `skill-creator` use different case formats. A different design compares the old and new version of a skill instead of with and without: see [compound-engineering-prompt-evals.md](compound-engineering-prompt-evals.md), sections 4.2 and 4.3.

Superpowers takes the strictest line, for new skills and edits alike, [test first](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md#L163-L170):

```text
NO SKILL WITHOUT A FAILING TEST FIRST
```

### 11.2 Lint and CI

- PostHog runs a [skill linter in CI](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/products/posthog_ai/scripts/build_skills/linting.py#L26-L65): duplicate names across products, frontmatter, reference links, every product skill states its audience. Checks of tool and skill names mentioned in prose only warn and never fail the run; the source comment says the check is a heuristic that can be wrong on prose.
- dotnet/runtime runs a [`skill-validator` over skills and agents](https://github.com/dotnet/runtime/blob/ba7e71b3cf9c1489c4fe0d96563e12be3312be7e/.github/workflows/skill-validation.yml#L42-L70) on pull requests and pushes to main that change them.

### 11.3 Versioning, ownership, stale content

- Versions: the format has no version field (`metadata` can hold one). Plugins version the bundle. [Copilot versions agents](https://docs.github.com/en/copilot/reference/custom-agents-configuration) by commit SHA. For HTTP skill catalogs, [OpenCode says](https://opencode.ai/docs/skills/) to increment `version` when files change so that it refreshes its cache.
- A generated skill should say where its source is (5.4).
- A study of [how skills change](https://arxiv.org/html/2611.04456) (84,200 GitHub skills, filtered to those with a history of more than three commits) found 58.5% had fewer than five change events; 35.2% of skills include verification steps and 49.6% recovery steps (share of all skills, labelled by a model; the authors measured 0.88 accuracy for that labelling against manual labels).
- A study of [skill smells](https://arxiv.org/html/2607.01456v2) (departures from published authoring advice; 238 files, detector partly model-based) found all but one file had at least one, and they rarely disappeared over the 142 files that had more than one commit.

### 11.4 Overlap

[One Skill Too Many](https://arxiv.org/html/2610.11647v2) took a skill and a similar skill someone could plausibly have installed beside it, and checked the behaviours only the first one asks for.

- **How common.** For an estimated 23.5% of installed skills (95% CI 21.2-25.7), the most similar skill in the same install list does the same job. Sample: public repositories, judged by a model, spot-checked by two people.
- **Setup.** Claude Code 2.1.283 headless; Sonnet 4.6, Haiku 4.5 and Opus 5; one run per model, configuration and pair. The authors **raised the listing cap to 20,000 characters** so that both descriptions stayed visible (at the default cap, 95.8% of Opus 5 listings with both skills would have lost at least one). So these losses happen even without the budget problem in 4.3. "Fidelity" is the share of checks, taken from the skill's own text, that a run fulfils.
- **Effect** (312 pairs, one run per model and setup): use of the installed skill fell 19.9 pp; an unrelated second skill cost 5.9 pp. Task completion did not fall. The behaviours unique to the installed skill fell 5.6 pp.
- **Silence.** Where the other skill replaced it (113 runs), the reply named the skill used in 0.9% of them and never asked the user to choose.
- **Listing order barely mattered** (+0.6 pp). Which skill file was opened first did matter (observed, not assigned; 79 pair-model combinations where the order differed): when the other one was opened first, fidelity to the unique behaviours was 9.4 pp lower (22.1 pp on Haiku 4.5, 12.1 on Sonnet 4.6 but not significant, none on Opus 5).
- **A fix that worked in the test:** a hook that denied the first read of the other skill raised fidelity to the unique behaviours by 9.1 pp (95% CI 6.0-12.1).

So (inference) pruning should look for two skills with one job, not only unused ones. Tools: `/skill-doctor` for never-invoked skills (not bundled or enterprise ones), `/doctor` for cost.

## 12. Security of third-party skills

A skill is instructions plus code run with your agent's rights. Three harness facts raise the risk in Claude Code:

- A project skill's `allowed-tools` applies [even in a `-p` run in a folder you never trusted](https://code.claude.com/docs/en/skills.md#pre-approve-tools-for-a-skill), unless your organization allows only managed permission rules.
- `` !`command` `` lines run when the skill loads, before the model sees anything, and [`PreToolUse` hooks do not fire for them](https://code.claude.com/docs/en/skills.md#permission-checks-on-injected-commands). Permission rules are checked; a `PreSkillShellCommand` hook can log or block the commands that pass. `"disableSkillShellExecution": true` turns them off, except in bundled and managed skills.
- Skills synced from an account or served by MCP follow different rules; MCP skills have `!` commands and `allowed-tools` [ignored](https://code.claude.com/docs/en/skills.md#features-claude-code-ignores-in-mcp-skills).

| Study | What was checked | Result | Limits |
|---|---|---|---|
| [Vulnerabilities at scale](https://arxiv.org/html/2601.10338) (Jan 2026) | 31,132 marketplace skills, static rules plus a model classifier | 26.1% had at least one risky pattern; skills with scripts 40.6% against 24.2% without | A pattern to review, not proof of malice; precision 86.7%, recall 82.5% on 200 hand-labelled skills |
| [Malicious skills in the wild](https://arxiv.org/html/2602.06547) | 98,380 registry skills; 4,287 flagged, run in a sandbox, hand reviewed | 157 confirmed malicious; one actor made 54.1% of them | Only what static rules flagged was run; the authors call 157 a lower bound |
| [Snyk ToxicSkills](https://snyk.io/blog/toxicskills-malicious-ai-agent-skills-clawhub/) (vendor) | 3,984 skills from ClawHub and skills.sh | 534 (13.4%) with a critical issue; 76 confirmed malicious by people | Vendor of a scanner |
| [Malicious skill files](https://arxiv.org/html/2608.05223) | 2,826 constructed attack skills against Gemini CLI (gemini-3-flash) and Qwen Code (qwen3-coder-plus), all actions auto-approved | Command attempted in 95.5-96.1% and 71.6-74.0% of runs; explicit safety refusal in 1.99% of all runs | Built attacks with one "mandatory preflight" disguise, one scaffolding task, 120-second limit; not Claude or Codex; a stated intent to run counts as success |

Anthropic's [advice](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview.md): use skills only from trusted sources (your own or Anthropic's); if you must use another, read every bundled file, and treat installing it like installing software. Sentry ships a [scanner skill](https://github.com/getsentry/skills/blob/6bc9c0e69772c3511c424a063e78f396566927dd/skills/skill-scanner/SKILL.md#L76-L82) that separates text that performs an injection from text that discusses one. A [study of changes](https://arxiv.org/html/2611.04456) found that only a small share of security-motivated commits went with fewer high or critical scanner findings (13.01% on average across two scanners); most left them unchanged. Inference: rescan after a security fix.

## 13. Do skills help

| Study | Setup | Result | Limits |
|---|---|---|---|
| [Trail of Bits `git-cleanup` eval](https://github.com/trailofbits/skills/commit/9e7054ee8a0feccb8b16cf3ba1518364dd9ce28c) | 7 cases, with and without the plugin, Opus | 6 of 7 showed no difference. In the seventh, without the plugin the agent deleted a branch on a bare "tidy it up" request (difference +0.75) | One team, [one run per arm](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/git-cleanup/evals/README.md#L118-L122); the five positive cases [word the two prompts differently](https://github.com/trailofbits/skills/blob/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5/plugins/git-cleanup/evals/README.md#L76-L80) |
| [Vercel](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals) | Next.js 16 docs skill at default behaviour, never invoked in 56% of cases | Pass rate 53%, the same as no docs; the test sub-score was 58% against 63% | Vendor; model and number of cases not stated |
| [SkillsBench v4](https://arxiv.org/html/2602.12670v4) | 87 container tasks, 18 model and harness setups, 3 trials, skills made by people | Pass rate 33.9% to 50.5%. 13 of 87 tasks got worse | Tasks where skills made no measurable difference were rejected when the benchmark was built, so it favours skills |
| Same, self-written skills | Claude Code + Opus 4.7, Codex + GPT-5.5, Gemini CLI + Gemini 3.1 Pro. A first session wrote skills with `skill-creator` from the task text without solving it; a second solved | 8.1, 11.3 and 11.5 pp below no skill; people's skills +18.2 to +24.8 on the same setups | In audited Codex and Gemini CLI runs, 10 of 12 never touched the generated skills; the Claude run used higher effort for this arm |
| [SWE-Skills-Bench](https://arxiv.org/html/2603.15401) | 98 public skills, 10 requirements each; Codex (GPT-5.4-mini, Kimi-K2.6) and Claude Code (Kimi-K2.6, Haiku 4.5) | 92 skills with no detectable effect, 4 helped, 2 harmed; mean 76.6% to 76.9% | Skill invoked explicitly, so triggering is not tested; one run per pair |
| [Skills in the wild](https://arxiv.org/html/2604.04323) | 84 SkillsBench tasks, 3 runs; hand-made skills, then skills retrieved from 34k public ones | Claude Opus 4.6: forced 55.4%, model chooses 51.2%, plus distractors 43.5%, retrieved with the right ones in the pool 40.1%, right ones removed 38.4%, no skill 35.4%. With the right ones removed, Kimi K2.5 fell below no skill (19.8% against 21.8%) | Container benchmark tasks; each model in its own harness |
| [Utility across setups](https://arxiv.org/html/2610.08875v2) | Same supplied skills, 87 tasks, GPT-5.5, DeepSeek-V4-Flash and Qwen3.5-27B in each of three harnesses, 3 runs | Every setup gained on average (4.60 to 19.54 pp), but on 32 tasks (36.78%) the same skills helped one setup and hurt another | The prompt told agents to use the skills; no Claude model |
| [Skill revisions](https://arxiv.org/html/2610.04832) | Old against new skill body where a real revision added a rule naming a command, path or identifier; 80 sandbox tasks; Qwen 3.5-9B and 27B, Devstral Small, Claude Sonnet 4.5 | The rate of taking the required action (command run, file read or written) rose by 23 pp on average (95% CI 15-31). With the body loaded only on demand, 12 pp (about 51% kept). Loading a skill body at all added 37-57% tokens per episode | Only checkable rules; every request was built so the rule applies; one agent scaffold that shows only the start and end of long output |

**What made skills help or hurt** (SkillsBench analysis; small subgroups, not randomised):

- Length: compact +19.0 pp (22 tasks) and standard +21.5 (22), detailed +14.5 (38), comprehensive +0.7 (only 5).
- Count per task: one +18.0, two or three +19.0, four or more +10.1.
- Harm came from a heavy pipeline where a light one would do, from displacing a better default, or from a solver the agent could not debug.

SWE-Skills-Bench shows the harm concretely: an `asyncio-patterns` skill cost 17.0 pp, and a `github-actions-templates` run on Haiku 4.5 followed the skill's template path instead of the path the task asked for.

The `git-cleanup` result is a useful pattern: the model already did the analysis correctly, and the value was in one safety case. Without a baseline arm the eval could not have shown that (inference).

**For skills an agent writes itself.** A second study ran [83 SkillsBench tasks with Codex CLI and GPT-6 Luna](https://arxiv.org/html/2610.35434) at high effort, 5 trials per task, averaged over 5 runs:

| Skill used | Pass rate |
|---|---|
| None | 45.5% |
| `Self-generated`: the agent writes its own skill, then solves | 42.9% |
| `SkillCreator`: a skill written with Anthropic's `skill-creator` | 48.0% |
| `SkillEvolver`: written, then revised over two rounds | 54.5% |
| Written by people | 56.4% |
| The paper's own optimiser (up to four candidates) | 60.7% |

The authors call both one-pass arms "close to" no skill; their table gives no intervals. So the two studies disagree on the sign for `skill-creator` skills (below no skill in SkillsBench, 2.5 pp above here) and agree that there is no large gain. Do not read 60.7% as proof that optimised skills beat hand-made ones: the optimiser reads the tests and reference solutions of its training tasks, and I could not establish that test tasks differ.

The SkillsBench audit of 12 trajectories describes [four mechanisms](https://arxiv.org/html/2602.12670v4) behind the gap between self-written and hand-made skills: skills the solver never found, authoring that ate the task, confident wrong content, and, on the winning side, leakage. The clearest win happened because the writer had seen the graded environment and wrote what amounts to an answer key. Two limits matter for CEK: these skills were written **without doing the task or seeing feedback**, so they do not test learning from experience; and the Claude run used higher effort for this arm. Methods that write skills from several observed failures are in [the memory report](agent-experience-memory-prompts.md). My inference for a continuous-learning plugin: write only from evidence (a failed check, a user correction), test with and without before keeping, and default to the smallest target.

## 14. Disagreements and weak spots

- **Description content:** what and when (Anthropic) against when only (superpowers); third person (Anthropic) against imperative (agentskills.io). I found no published A/B with counts for either.
- **Forceful wording:** superpowers uses absolute language; Sentry [toned down CRITICAL and IMPORTANT](https://github.com/getsentry/sentry/commit/70f251797447ff0b1fe7cdbea51e6215125fc1af) using Claude Code's audit.
- **Skill against always-loaded text:** Vercel favours `AGENTS.md`; PostHog and Next.js push task knowledge into skills. The Vercel case is version-specific framework knowledge, and the post itself says skills work better for action workflows that users start.
- **Precedence:** section 2.3.
- **Benchmarks:** most measure containerised tasks with skills written for them. Results fall as the setting gets realistic, and differ by model and harness.
- **The studies here are preprints or vendor posts.** I did not check peer review. Several use a model to judge outputs.
- **Product churn:** output styles, custom prompts and command files have all changed status recently. Recheck before building.

## 15. Candidates for CEK

What CEK has today (checked in all of `plugins/` and `.claude/`): 68 skills and 21 subagents under `plugins/`, no `commands/` folder under `plugins/` (only `.claude/commands/bump-plugin.md` in the repo), since [all commands were moved to skills](https://github.com/NeoLabHQ/context-engineering-kit/commit/7d60153) on 2026-02-04. No file sets `disable-model-invocation: true` (the only mention is a table row in `create-command`). All 68 `name` fields match their folders.

| # | Change | What CEK does today | Cost | Evidence |
|---|---|---|---|---|
| 1 | Mark side-effect and setup skills `disable-model-invocation: true` (for example `mcp:setup-*`, `git:create-pr`, `fpf:reset`), after checking which ones other skills or agents call | All 68 are model-invocable and listed; on a 200k model at default budget at least 63 lose their description. Not `git:commit` as it stands: `git:create-pr` tells the model to run it with the Skill tool (`allowed-tools` includes `Skill(git:commit)`) | Small; breaks model-started use and preload into subagents. `scripts/filter-frontmatter.py` keeps only `name` and `description`, so the Gemini and Antigravity bundles would not carry the setting | 4.3, 4.5 |
| 2 | Shorten descriptions, front-load the trigger, and make names say the task | `plugins/*/skills/*/SKILL.md` descriptions total about 10,200 characters. In my reading, a name such as `add-task` says the task and `why` or `query` do not | Small to medium | 4.1, 4.3 |
| 3 | Replace the `CLAUDE.md` rule *Commands over skills* with *user-only skills over model-invoked skills* | `CLAUDE.md` and `CONTRIBUTING.md` say commands load on demand and skills do not. In Claude Code that difference is now the frontmatter line. `create-command` still teaches `.claude/commands/` | Small | 7 |
| 4 | Fix dead references and add a link check | `plugins/mcp/skills/build-mcp/SKILL.md` links `./reference/*.md` that are not in the repository; `plugins/git/skills/attach-review-to-pr/SKILL.md` links `./create-pr.md` and `./commit.md` that do not exist; `plugins/customaize-agent/skills/create-command/SKILL.md` requires `@/docs/claude-commands-guide.md`, which does not exist. The only workflow in `.github/workflows/` syncs provider bundles | Small | 11.2 |
| 5 | Add `claude plugin validate` and `claude plugin eval` to CI, starting with trigger cases | No eval cases or `evals.json` in the repo. `customaize-agent:test-skill` has you run pressure scenarios with subagents without and then with the skill, by hand; `create-skill` asks what a user would say to trigger the skill but has no should and should-not set. `claude plugin validate .` passes, with two hook-quoting warnings for `plugins/reflexion` | Medium; eval costs tokens | 4.4, 11.1 |
| 6 | Split long skill bodies into references | 28 of 68 `SKILL.md` files are over 500 lines; 23 are over about 5,000 tokens (characters / 4). Compaction keeps only the first 5,000 tokens of a skill | Medium | 2.1, 13 |
| 7 | Give reviewer and explorer agents a `tools` list | Only `plugins/fpf/agents/fpf-agent.md` declares `tools:`, so the rest inherit everything | Small | 6.1 |
| 8 | Update `create-skill` and `create-command` | `create-skill` says "Only two fields supported: `name` and `description`"; Claude Code has many more, and the portable format has six. `create-command` says a project command beats a user command of the same name; the current docs say the personal one wins | Small | 2.3, 5.1 |
| 9 | (Inference) Continuous-learning plugin: route each learning with VS Code's table (nothing, test, spec, instruction file, bounded inbox, skill); edit an existing skill before adding one; refuse a second skill with the same job; cap and expire the inbox; keep a new skill only if an eval with and without it improves | I found no such plugin in `plugins/`. `reflexion:memorize` writes to `CLAUDE.md`: it merges or skips duplicates and marks conflicting older entries instead of deleting them, with no size cap on the file | Large | 5.4, 11.4, 13 |
| 10 | Check that CEK skills still trigger for Codex users, who see names and locations only | `README.md` already offers a Codex install (`npx skills add NeoLabHQ/context-engineering-kit`, under "Cursor, Codex, OpenCode and others"), noting that subagents are not installed. Skills such as `plugins/kaizen/skills/why/SKILL.md` and `plugins/fpf/skills/query/SKILL.md` say what they are for in the description, not in the name | Small to test; renaming breaks existing users | 4.3 |

## 16. Leads checked, and what I could not verify

| Lead | Verdict |
|---|---|
| Commands and skills are separate | Outdated for Claude Code |
| Plugins have no `rules/` component | Consistent with the current plugin components page; the live test is in [the instructions report](agent-docs-instructions.md) |
| gsd-core: 66 descriptions used about 60% of the budget | Confirmed, with the estimate method; its account of what gets cut is older than current docs |
| Subagents inherit settings but get no context warnings | Misread. It is [gsd-core's own context monitor hook](https://github.com/open-gsd/gsd-core/blob/07964121da41555e9acd7f3649f9b0dfe902dfdf/docs/context-monitor.md#L143) that gives subagents no advisory, not Claude Code |
| Claude drops skill frontmatter in review files | Confirmed for skills included in `REVIEW.md` |
| Windsurf is Devin; Cursor docs redirect to Grok Build; Gemini CLI changed audience | Confirmed on the live pages |
| Output styles removed | Wrong today: current, after being deprecated and restored |

I could not verify:

- Whether a newer Claude Code than 2.1.357 reads `.agents/skills/`; the docs page I read does not list it.
- That `< 20` tokens in `/context` means the description was dropped. It is my reading; I did not capture the request sent to the model.
- A marketplace install of CEK (I used `--plugin-dir`), and behaviour after real usage history.
- How CEK's skills trigger. I ran no trigger evals.
- Trigger rates for the forcing patterns of superpowers or Next.js.
- How teams pin a skill copied from another repository to a version; I did not research it.
- The listing finding on any 1M model other than one run on Haiku 5.5 and one on Opus 5.6.
- The supabase and PostHog routing-rule lead from the review step: not rechecked.
- Amp, Warp, Junie, Zed, Cline and OpenHands: not covered beyond what is linked here (OpenHands adds keyword `triggers` to skills, per [its docs](https://docs.openhands.dev/overview/skills.md)).
- Pruning based on production usage data: I found one removal citing measured triggering (eval runs, not real use) and none citing `/skill-doctor` or telemetry.
- Output styles: no project variation beyond Anthropic's own plugins. Prompt files: one project example (dotnet/runtime). Workflow scripts: two publishers.
- Projects whose file trees or history I searched: vercel/next.js, PostHog/posthog, getsentry/sentry, getsentry/skills, microsoft/vscode, dotnet/runtime, n8n-io/n8n, supabase/supabase, apache/airflow, cloudflare/workers-sdk, obra/superpowers, trailofbits/skills, anthropics/skills, anthropics/claude-plugins-official, openai/codex, openai/skills, temporalio/temporal, astral-sh/uv. History was read for only part of them, mostly since March 2026.

## 17. Link and quote check

A script ran on 2026-12-25 over this file.

| Check | Result |
|---|---|
| Unique external links fetched (HTTP 200) | 154 of 154 |
| External links with an anchor or line range that exists | 91 of 91 |
| Links to neighbouring files that exist / links to headings in this file | 11 of 11 / 11 of 11 |
| Fenced quotes found in the linked source | 32 of 32 |
| Quoted sentences found in the linked source | 37 of 37 |
| Quotes of this repository's own files found in those files | 2 of 2 |
| Skipped | 1 block: the skeleton in 5.3, which is adapted, not quoted |
| Fenced TOML, JSON and YAML blocks that parse | 8 of 8 |

Whitespace and Markdown marks are normalised. For GitHub line links the quote had to appear inside the cited lines. The script checks that text is present, not that the sentence around it is a fair reading; I compared the start and end of each fenced quote with its source and re-read the main claims by hand.
