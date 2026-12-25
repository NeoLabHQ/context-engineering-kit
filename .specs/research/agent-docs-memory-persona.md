# Memory, learning and persona files for AI agents

Researched 2026-12-25. Terms used throughout:

- **Memory**: notes that an agent writes for itself and reads in a later session. An **instruction file** (`AGENTS.md`, `CLAUDE.md`) is written for the agent by people.
- **Index and topic files**: a short list that loads every session, and longer files that the agent opens only when it needs them.
- **Frontmatter**: the `key: value` block at the top of a Markdown file. **PR**: pull request.
- **Consolidation** (also "dream"): a background pass that merges, rewrites and deletes memories.
- **Persona file**: a file that says who the agent is (voice, values, name), not what the project is.
- **Subagent**: a helper agent with its own context. **Compaction**: shortening a long conversation into a summary. **Harness**: the program that runs the model and its tools.
- **ASR** (attack success rate): the share of attack attempts that worked. Each study defines "worked" differently.
- **Prompt injection**: text inside something the agent reads (a web page, an email, a file) that the agent takes as an order.
- **Cron job**: a run that a schedule starts, with no person at the keyboard.
- **OpenClaw** and **Hermes Agent** (from Nous Research): two open-source agents that run on your own machine and also answer through chat apps. **CEK**: this repository, the Context Engineering Kit.

Not repeated here: extraction prompts of 18 research systems ([agent-experience-memory-prompts.md](agent-experience-memory-prompts.md); its part 1 is not in the folder), instruction files and routing a learning to one of them ([agent-docs-instructions.md](agent-docs-instructions.md)), review feedback turned into rules ([agent-docs-code-review.md](agent-docs-code-review.md)), skills ([agent-docs-capabilities.md](agent-docs-capabilities.md)), five-file project memory ([claude-lore.md](claude-lore.md)), hand-over and state files ([gsd-core-workflow.md](gsd-core-workflow.md), section 2.12; [planning-with-files.md](planning-with-files.md)), lesson graduation ([gsd-core-prompts.md](gsd-core-prompts.md), section 5) and lesson stores with scripts ([compound-engineering-learning-scripts.md](compound-engineering-learning-scripts.md)). Spec files belong to the next report.

## Contents

1. [Most useful findings](#1-most-useful-findings)
2. [Choosing a file](#2-choosing-a-file)
3. [The life of one entry](#3-the-life-of-one-entry), with [memories in other tools](#memories-in-other-tools-purpose-record-shape-upkeep)
4. [What is worth remembering: the rules, verbatim](#4-what-is-worth-remembering-the-rules-verbatim)
5. [MEMORY.md, topic files and subagent memory](#5-memorymd-topic-files-and-subagent-memory)
6. [Memory bank](#6-memory-bank)
7. [LEARNINGS.md and LESSONS.md](#7-learningsmd-and-lessonsmd)
8. [Persona files and what loads them](#8-persona-files-and-what-loads-them)
9. [Related types: consolidation jobs, inboxes, logs, hand-over](#9-related-types)
10. [Team rules and personal notes](#10-team-rules-and-personal-notes)
11. [Safety](#11-safety)
12. [Does memory help](#12-does-memory-help)
13. [Disagreements and weak spots](#13-disagreements-and-weak-spots)
14. [Candidates for CEK](#14-candidates-for-cek)
15. [What I could not verify](#15-what-i-could-not-verify)
16. [Link and quote check](#16-link-and-quote-check)

## 1. Most useful findings

1. **Three products have removed or replaced a memory mechanism.** Cursor removed Memories: staff say they were [removed "starting from version 2.1.17"](https://forum.cursor.com/t/memories-not-showing/143820) and, in [a second thread](https://forum.cursor.com/t/are-my-memories-gone/144057), that this was intentional. Neither reply gives a reason; both tell users to export the memories into rules. OpenClaw [removed its nightly "Dreaming" consolidation](https://github.com/openclaw/openclaw/pull/222218) to make the product lighter; the [request](https://github.com/openclaw/openclaw/issues/213463) cites a 30-night audit of one workspace with 2,974 candidate appearances and no promotion. The removal is in v2026.12.21. Releases up to v2026.12.20 still ship Dreaming, [on by default](https://github.com/openclaw/openclaw/blob/23b5b23cd946fc0ee2bdef0a5aed6b47a86b4ddd/docs/concepts/dreaming.md?plain=1#L14-L14). On 2026-12-25 GitHub's [latest release](https://github.com/openclaw/openclaw/releases/latest) was still v2026.12.20, while the [npm `latest` tag](https://registry.npmjs.org/openclaw) already pointed to 2026.12.21. Devin is [retiring Knowledge in favour of skills](https://docs.devin.ai/product-guides/knowledge.md). Not a trend in one direction: Kiro, Copilot, Codex and Claude Code ship memory.
2. **The most useful rules for what not to save target false permanence, not noise.** Hermes Agent's prompt [says not to turn into skills](#4-what-is-worth-remembering-the-rules-verbatim) environment failures, claims that a tool is broken ("these harden into refusals") and attempts that never worked. These are instructions to a model, not a filter.
3. **A memory index can fail towards "confidently wrong".** New entries go at the bottom, truncation cuts the bottom, and a correction is always newer than what it corrects ([user report](https://github.com/anthropics/claude-code/issues/92998), September 2026; the reporter saw no error at write time, while the current docs describe one).
4. **Planted memory works; the hard part for an attacker is planting it, and studies disagree on how hard.** One crafted email from a trained attack model [succeeded end to end in 87.5% and 71.4% of 56 cases](https://arxiv.org/html/2607.05189v1) (an OpenClaw setup and an agent built on the Claude Code SDK) when the agent processed mail in the background. When the user saw the reply it was 75% and 48%. When the user also asked the agent to report what it checked and did, it fell to 2% and 23%. The authors of [another study](https://arxiv.org/html/2607.14611) say preliminary experiments suggested that outside content rarely makes an agent overwrite its own files; they publish no counts for that.
5. **Three defences are structural, not a sentence in a prompt**, and each has a gap ([section 11](#defences-that-exist)): record where each memory came from (OpenClaw; `MEMORY.md` itself is not checked), check a memory's cited code before using it (Copilot; a [vendor stress test](https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/) reports that planted false facts were caught, but the check is the model's judgement), and hold writes for approval (Gemini CLI's Auto Memory, Antigravity's `/learn`, optional in Hermes; other ways of writing are not held).
6. **Measured benefit for coding agents is small and depends on the model.** A verified useful record added 1.1 to 4.5 points on four of five models, with [every confidence interval crossing zero](https://arxiv.org/html/2609.23570); another system gained 2.7 points on Sonnet 4.5 (not significant) and [lost points on two stronger models](https://arxiv.org/html/2610.27377) in single runs. GitHub's own A/B test reports a 7-point higher pull request merge rate ([section 12](#12-does-memory-help)).
7. **Lessons files kept in git run into merge conflicts and growth.** One project went to [one file per lesson](#7-learningsmd-and-lessonsmd); another cut 283 entries to 48.
8. **Nothing shows that a persona makes a coding agent more competent.** I found no study of persona files in coding agents. The nearest studies show no accuracy gain on factual questions and some loss on knowledge tasks ([section 8](#what-a-persona-changes)).

## 2. Choosing a file

| You want to keep | Use | Not | Who writes | In git |
|---|---|---|---|---|
| A rule everyone's agent must follow | `AGENTS.md`, `CLAUDE.md`, path rule; a hook for what must happen | memory: it is recalled by judgement | people, or an agent through a PR | yes |
| Your own working preferences | user memory, `USER.md`, `~/.claude/CLAUDE.md` | a repository file | agent or you | no |
| A trap someone will hit again in one folder | that folder's `AGENTS.md` or `CLAUDE.md` (Claude Code [skips `AGENTS.md` by default](https://code.claude.com/docs/en/memory.md#when-claude-code-reads-agents-md) where a `CLAUDE.md` is at or above the working folder) | a root lessons file that grows without limit | agent through a PR | yes |
| Traps that span folders | `LEARNINGS.md` or one file per lesson | the instruction file | agent through a PR | yes |
| What one subagent learned about this repository | `.claude/agent-memory/<agent>/` | the shared instruction file | that subagent | your choice (`project` or `local`) |
| Where the work stands | hand-over or state file | `MEMORY.md`, which is for lasting facts | agent at session end | usually |
| What the project is and where work stopped, for a tool with no memory of its own | [memory bank](#6-memory-bank), or docs plus a hand-over file | rules or lessons copied into it | agent, on request or after big changes | usually |
| How the agent should talk | `SOUL.md` or output style | `AGENTS.md` | you, or the agent telling you | no (personal) |
| Something to do later when an event happens | a scheduled job or [standing intent](#9-related-types) | a memory note, which enforces nothing | you ask, the agent stores it | no |

## 3. The life of one entry

"Loaded" means what enters context without the agent asking. "None described" means that the pages I read describe no such step. The first table follows an entry in, the second follows it out.

**Getting in and being found**

| System and default | Trigger and writer | Approval before it counts | Format and place | Loaded and found again |
|---|---|---|---|---|
| **Claude Code auto memory**, on in local sessions (off by default in self-hosted environments) | During work; the model judges, or you ask ([docs](https://code.claude.com/docs/en/memory.md#auto-memory)) | None described | One file per memory with a `type`, plus `MEMORY.md`, under `~/.claude/projects/<project>/memory/` | First 200 lines or 25KB of `MEMORY.md`; topic files read with ordinary file tools |
| **Claude subagent `memory:`**, off until set | The subagent | None described; `project` scope can be reviewed in a PR | `agent-memory/<name>/` in `user`, `project` or `local` scope ([docs](https://code.claude.com/docs/en/sub-agents.md#enable-persistent-memory)) | Same 200-line or 25KB rule, into the subagent's system prompt |
| **Codex local memories**, off | In the background when a main session starts, from sessions idle at least 6 hours and at most 30 days old (defaults) ([config](https://learn.chatgpt.com/docs/config-file/config-reference.md), [pipeline](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/README.md?plain=1#L29-L38)); skipped when little rate limit is left | None | Generated `MEMORY.md`, `memory_summary.md`, summaries and skills under `~/.codex/memories/`; a fresh install uses `memories_v2/` ([docs](https://learn.chatgpt.com/docs/customization/memories.md)) | A summary is injected, [cut at 2,500 tokens](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/ext/memories/src/lib.rs#L16-L16) in the source I read; the agent searches the rest |
| **Copilot Memory**. User preferences: on for Pro plans, off for Business and Enterprise until enabled. Repository facts: allowed on all paid plans unless restricted. Some clients need a local setting | By Copilot as it works, on request, or by bulk import in the CLI. Repository facts need write access ([docs](https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory)) | The app and interactive CLI can ask; cloud agent and code review do not | Records on GitHub with citations to code, or to your words; repository or user scope | Relevant ones; upvoted ones more likely |
| **Gemini CLI Auto Memory**, experimental, off | Background, from sessions idle 3 hours with 10 or more user messages ([docs](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/auto-memory.md?plain=1#L69-L73)) | **Always**, in `/memory inbox`. When you ask it to remember something, the agent [edits the memory file directly](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/auto-memory.md?plain=1#L30-L32), without the inbox | Diff patches and draft `SKILL.md` in a project inbox | Applied patches load like other memory files; skills after you promote them |
| **Antigravity `/learn`** | You run it ([docs](https://antigravity.google/docs/commands/learn.md)) | **Always**, a `learning_proposal.md` | A rule or skill file | As any rule or skill |
| **Kiro IDE and CLI**, off | Kiro decides, or on request, by access level ([docs](https://kiro.dev/docs/memory.md)) | Your permission settings apply; no review step described | Records (title, description, content, type, scope) per user; optional account sync | Recalled when relevant |
| **Grok Build**, experimental, off. The layout here needs a second flag, `memory_v2`, also off | After each turn, or `/remember` ([docs](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-pager/docs/user-guide/13-memory.md?plain=1#L23-L30)) | `/remember` shows a review panel; automatic saves have none | `topics/` and `observations/_inbox/` Markdown, global and per repository (legacy layout: `MEMORY.md` files, to which `/remember` notes are also described as appended) | A generated index once per session, then topic files |
| **VS Code, Local harness** (deprecated, removal February 2027) | The agent's memory tool ([docs](https://code.visualstudio.com/docs/agents/run/memory)) | None described | `/memories/` (user), `/memories/repo/`, `/memories/session/` | First 200 lines of user memory |
| **Cascade in Devin's plugins** (formerly Windsurf) | Automatically, or "create a memory of ..." ([docs](https://docs.devin.ai/windsurf/plugins/cascade/memories.md)) | None described | Per-workspace records | Retrieved when judged relevant |
| **Devin Knowledge** (being retired) | You write it, or Devin suggests it from chat feedback ([docs](https://docs.devin.ai/product-guides/knowledge.md)) | **Yes** for suggestions: you edit and save, or dismiss | Item with a trigger description, optionally pinned to repositories | Matched on the trigger; always used in a pinned repository |
| **OpenClaw** | The agent during work, and a silent turn before compaction that adds to the daily note, on by default ([docs](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory.md?plain=1#L126-L132)). Up to v2026.12.20, Dreaming also rewrote `MEMORY.md` | None | `MEMORY.md`, `USER.md`, `memory/YYYY-MM-DD.md` in the workspace | `MEMORY.md` and `USER.md` at start (`MEMORY.md` only in private sessions); notes by search; trigger phrases can add up to three entries |
| **Hermes Agent**, on | The `memory` tool, and a background review after a turn | `memory.write_approval`, default `false` | `MEMORY.md` (2,200 characters) and `USER.md` (1,375), entries split by `§` ([docs](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L15-L18)), under `~/.hermes/memories/` | Both, frozen into the system prompt at session start; later changes arrive as a [short note](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L59-L61) |
| **Cursor** | Removed from 2.1.17 ([staff reply](https://forum.cursor.com/t/memories-not-showing/143820)) | - | Exported to `.mdc` rules | - |

**Being corrected, expiring and leaving**

| System | Corrected or merged | What age does | Removed |
|---|---|---|---|
| Claude Code auto memory | Claude edits or deletes; you edit the files | Nothing: files stay until edited or deleted. Over the index limit, the write returns an error asking for a rewrite ([docs](https://code.claude.com/docs/en/memory.md#how-it-works)) | You or Claude delete the file; `/memory` opens the folder |
| Claude subagent | The subagent is told to curate `MEMORY.md` when it is over the limit | None described | Delete the files |
| Codex | A consolidation agent works from a diff of its inputs | Unused for 30 days (default, `memories.max_unused_days`): no longer picked for consolidation; memory that only dropped inputs supported is removed | ["Delete Codex memories"](https://learn.chatgpt.com/docs/customization/memories.md) in the app resets the store. The docs advise against hand edits as the main control |
| Copilot | No manual edit of one record. Copilot upvotes, downvotes and stores a corrected fact | Expires after 90 days unless upvoted (7 to 180 configurable for repository facts). Downvoted past a threshold: no longer used | Delete in settings. Asking the agent to forget only [downvotes](https://code.visualstudio.com/docs/agents/run/memory) |
| Gemini CLI | Patches can update a skill or memory file | None described | Discard from the inbox, or edit the files |
| Antigravity `/learn` | Prefers updating an existing rule or skill | None described | Edit the files |
| Kiro | Ask Kiro in chat, in a trusted workspace with change access | ["Memories do not expire."](https://kiro.dev/docs/memory.md) Past 1,000, a new one can replace a less useful one (IDE 1.7.2+); its own writes stop at 1,200 | Delete in the Memories view or `/memories`. With sync off, only this device's copy goes |
| Grok Build | `/dream`, automatic by default after 24 hours and 5 sessions | None described | "Forget" is best effort; delete in `/memory` or edit the files |
| VS Code Local | Ask the agent | Session memory ends with the conversation; none described for the rest | Ask the agent, or clear all memory files by command |
| Cascade | Edit in the UI | None described | Not described on the page |
| Devin Knowledge | Devin suggests updates; you edit | None described | Disable per user or folder, which does not delete; items are migrating to skills |
| OpenClaw | You ask the agent; `USER.md` lines are replaced in place | No expiry for files. In search, a dated note loses [half its weight in 30 days](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-search.md?plain=1#L96-L96); `MEMORY.md` and `USER.md` do not decay | Edit the file, or `memory forget` by source session (immediate unless `--dry-run`) |
| Hermes | `patch` or `remove`. The background review only adds by itself: its `patch` and `remove` are [staged for you](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/memory_tool.py#L180-L184), even with approval off | None described for memory entries. A write over the limit is rejected until the agent removes or shortens | `memory` `remove`, `/journey delete`, or edit the file |

Two sources disagree on Copilot expiry. GitHub's page says 90 days by default; [VS Code's page](https://code.visualstudio.com/docs/agents/run/memory) says unused facts and preferences "are automatically deleted after 28 days". Read the setting of your own organisation before relying on either.

Three lifecycle ideas worth copying:

- **Expiry that only verification resets** (Copilot). Reading a memory does not extend it. An upvote, which Copilot gives by itself when it can validate the memory, does. No person is involved.
- **Supersede in place** (OpenClaw [`USER.md`](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/user-model.md?plain=1#L26-L28)). One imperative per line, replaced rather than appended; history that matters goes to a daily note.
- **A note that says what ends it.** OpenClaw asks that notes which gate an action name what to do, when, what ends it and who decided ([docs](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory.md?plain=1#L52-L59)):

```md
The API migration is being designed in another session. Future turns should
not edit the API implementation from this thread; use findings here only as
design input until the migration plan lands.
```

### Memories in other tools: purpose, record shape, upkeep

**Purpose.** "What did earlier sessions in this tool learn?" The store belongs to one tool and account. It is not the place for a team rule, and three vendors say so: [Codex](https://learn.chatgpt.com/docs/customization/memories.md) sends required guidance to `AGENTS.md`, [Kiro](https://kiro.dev/docs/memory.md) to Steering files, and [GitHub](https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory) to custom instructions.

**Record shapes to copy.** Copilot's example of a repository fact ([GitHub blog](https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/)):

```json
{
  subject: "API version synchronization", 
  fact: "API version must match between client SDK, server routes, and documentation.",
  citations: ["src/client/sdk/constants.ts:12", "server/routes/api.go:8", "docs/api-reference.md:37"], 
  reason: "If the API version is not kept properly synchronized, the integration can fail or exhibit subtle bugs. Remembering these locations will help ensure they are kept syncronized in future updates."
}
```

The problem it solves, in the words of [the same post](https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/): a convention "observed in one branch may later be modified, superseded, or never merged at all". Citations let the next agent check.

Codex's consolidated `MEMORY.md` (v1) starts every block with a header that says where the memory applies ([prompt](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/consolidation.md?plain=1#L208-L217)):

```md
# Task Group: <cwd / project / workflow / detail-task family; broad but distinguishable>

scope: <what this block covers, when to use it, and notable boundaries>
applies_to: cwd=<primary working directory, cwd family, or workflow scope>; reuse_rule=<when this memory is safe to reuse vs when to treat it as checkout-specific or time specific>
```

The stated problem: so that agents ["do not confuse similar tasks from different working directories"](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/consolidation.md?plain=1#L216-L217).

Hermes renders entries under a header that shows how full the store is ([docs](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L41-L48)). Its edit action is `patch`, and `replace` was [removed](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L146-L147): models "used it as a find-and-swap, which wiped the other facts in multi-fact entries".

**Upkeep.** The tool writes; your part is to inspect and delete. Where to look: Copilot's repository and personal settings pages, `/memories` in Codex and Kiro, `/memory inbox` in Gemini CLI, `/memory pending` in Hermes. A store goes stale when code changes under it. Only Copilot's pages describe a check against the code before use; Codex's read prompt [asks the agent to verify](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/ext/memories/templates/memories/read_path.md?plain=1#L54-L58) facts that are likely to drift. When a memory should bind the team, move it into a reviewed file and delete the memory ([section 10](#10-team-rules-and-personal-notes)).

## 4. What is worth remembering: the rules, verbatim

The Claude Code prompts below are not published by Anthropic. They come from [Piebald-AI/claude-code-system-prompts](https://github.com/Piebald-AI/claude-code-system-prompts), a third party that extracts them from the shipped program; each file carries the version it was taken from. Which of them a given session receives depends on settings.

**Claude Code: what not to save** ([v2.1.350](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-memory-save-exclusions.md?plain=1#L6-L14)):

```text
## What NOT to save in memory

- Code patterns, conventions, architecture, file paths, or project structure — these can be derived by reading the current project state.
- Git history, recent changes, or who-changed-what — `git log` / `git blame` are authoritative.
- Debugging solutions or fix recipes — the fix is in the code; the commit message has the context.
- Anything already documented in CLAUDE.md files.
- Ephemeral task details: in-progress work, temporary state, current conversation context.

These exclusions apply even when the user explicitly asks you to save. If they ask you to save a PR list or activity summary, ask what was *surprising* or *non-obvious* about it — that is the part worth keeping.
```

**Claude Code: save confirmations, not only corrections** ([v2.1.173](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-feedback-memory-save-guidance.md?plain=1#L6-L6)):

```text
Any time the user corrects your approach ("no not that", "don't", "stop doing X") OR confirms a non-obvious approach worked ("yes exactly", "perfect, keep doing that", accepting an unusual choice without pushback). Corrections are easy to notice; confirmations are quieter — watch for them. In both cases, save what is applicable to future conversations, especially if surprising or not obvious from the code. Include *why* so you can judge edge cases later.
```

The body of such a note is "the rule itself, then a **Why:** line [...] and a **How to apply:** line" ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-feedback-memory-body-structure.md?plain=1#L6-L6)). A separate prompt picks which files to attach to a query, at most 5, and is told to be conservative with profile notes ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-determine-which-memory-files-to-attach.md?plain=1#L6-L11)).

**Codex: the gate that allows writing nothing** (first extraction stage; a **rollout** is the recorded session). There are two memory versions. This quote is from the prompt file without the `_v2` suffix ([source](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/stage_one_system.md?plain=1#L29-L44)); [fresh Codex homes default to v2](https://learn.chatgpt.com/docs/customization/memories.md), whose shorter prompt has no checklist and ends on ["return empty strings when nothing merits retention"](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/stage_one_system_v2.md?plain=1#L52-L53):

```text
Before returning output, ask:
"Will a future agent plausibly act better because of what I write here?"

If NO — i.e., this was mostly:

- one-off “random” user queries with no durable insight,
- generic status updates (“ran eval”, “looked at logs”) without takeaways,
- temporary facts (live metrics, ephemeral outputs) that should be re-queried,
- obvious/common knowledge or unchanged baseline behavior,
- no new artifacts, no new reusable steps, no real postmortem,
- no preference/constraint likely to help on similar future runs,

then return all-empty fields exactly:
[...]
```

The `v2` prompt also has a rule against widening what the user said ([source](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/stage_one_system_v2.md?plain=1#L26-L28)):

```text
For example, if the user says "show me the plan before editing this", you can
write "the user asked to show a plan before editing", but should not write
"the user prefers the agent to show plans before editing".
```

**Gemini CLI: five questions before a learned skill** ([source](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/packages/core/src/agents/skill-extraction-agent.ts#L183-L190)), shown without the TypeScript quoting (adapted):

```text
1. "Is this something a competent agent would NOT already know?" If no, STOP.
2. "Does an existing skill (listed below) already cover this?" If yes, STOP.
3. "Can I write a concrete, step-by-step procedure?" If no, STOP.
4. "Is there strong evidence this will recur for future agents in this repo/workflow?" If no, STOP.
5. "Is this broader than a single incident (one bug, one ticket, one branch, one date, one exact error)?" If no, STOP.
```

**Hermes: what must not become a permanent lesson** (background review prompt, for skills) ([source](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/agent/background_review.py#L510-L532), [header](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/agent/background_review.py#L602-L602)), string quoting removed and shortened (adapted):

```text
Do NOT capture (these become persistent self-imposed constraints that bite you later when the
environment changes):
• Environment-dependent failures: missing binaries, fresh-install errors, post-migration path
  mismatches, 'command not found', unconfigured credentials, uninstalled packages. [...]
• Negative claims about tools or features ('browser tools do not work', 'X tool is broken', [...]).
  These harden into refusals the agent cites against itself for months after the actual problem
  was fixed.
• Session-specific transient errors that resolved before the conversation ended. [...]
• One-off task narratives. [...]
• Unresolved failures: if the session ended WITHOUT actually finding a working method [...] do
  NOT write those attempts up as a 'reliable workflow' or 'recommended approach'.
```

It also keeps standing facts in memory and sends task lessons to a skill, so they load only when relevant ([source](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/memory_tool.py#L388-L393)).

**A project's own three-part test** ([assafcaf/pad](https://github.com/assafcaf/pad/blob/28cab2ec4b9eacabb82f461eec29260a9ee32c87/.claude/workflow/agent-memory.md?plain=1#L15-L16)):

```text
Only after something **failed or blocked you**, **you found what works**, and **the next run of
you would hit it again**. All three.
```

**Copilot Chat extension: a criterion for branch work** (source last committed May 2026; used when Copilot Memory is on) ([source](https://github.com/microsoft/vscode-copilot-chat/blob/5863f5a7088958050792b5dccbe8b46c6e13eccc/src/extension/tools/node/memoryContextPrompt.tsx#L306-L312)): a fact must be "independent of changes you are making as part of your current task, and will remain relevant if your current code isn't merged" (shown without the leading words and markup; adapted). This guards against learning from unmerged work, by instruction only.

## 5. MEMORY.md, topic files and subagent memory

**Purpose.** "What did I learn that the code and the instruction files do not say?" The reader is the same agent in a later session. Rules that must always apply belong in instruction files.

**Who reads it.** Claude Code treats `MEMORY.md` in its memory folder specially ([table](#3-the-life-of-one-entry)). Codex, Grok Build, OpenClaw and Hermes also use the name, each with its own folder and limits. The same name does not mean the same format.

**Structure to copy** (Claude Code, [docs](https://code.claude.com/docs/en/memory.md#storage-location)):

```text
~/.claude/projects/<project>/memory/
├── MEMORY.md           # Index, one line per memory, loaded at session start
├── user_role.md        # One memory
├── feedback_testing.md # One memory
└── ...                 # Any other topic files Claude creates
```

The `<project>` path comes from the git repository, so all worktrees share one folder. `autoMemoryDirectory` moves it; a value set by the repository's own settings file follows the same trust rule as hooks. Since 2.1.214, Claude Code also stamps a `modified` time into a memory file that begins with YAML frontmatter ([changelog](https://code.claude.com/docs/en/changelog)). The time shows age; nothing acts on it.

**Variations.**

| Project | What is unusual | Problem it solves |
|---|---|---|
| [rbonweb/anthology](https://github.com/rbonweb/anthology/blob/df81f1aedd543d81cd92e4de9aacfaf88f5a9159/.claude/agent-memory/anthology-architect/MEMORY.md?plain=1#L1-L2) commits subagent memory | `MEMORY.md` is generated from each note's frontmatter and says so: "edit the notes, not this file" | One source per fact; the index cannot drift from the notes *(inference)* |
| Same project | Uncommitted notes made `git merge` refuse to run, so the lead agent now [commits memory before each merge or pull](https://github.com/rbonweb/anthology/pull/123) | Agents that only read code still dirty the tree |
| [assafcaf/pad](https://github.com/assafcaf/pad/blob/28cab2ec4b9eacabb82f461eec29260a9ee32c87/.claude/workflow/agent-memory.md?plain=1#L25-L43) | One line per lesson, `Edit` only and never `Write`, at most two lines per task, no topic files, a curator agent prunes per epic and its changes show in the PR | Parallel agents silently dropping each other's lines |
| [nikhilsitaram/claude-caliper](https://github.com/nikhilsitaram/claude-caliper/pull/356) | Recommends `merge=union` for tracked `MEMORY.md` and de-duplicates the index after pulls | Line appends from branches. `merge=union` helps local merges; GitHub's PR conflict check [may ignore it](https://github.com/lingolinq/LingoLinq-AAC/pull/1639) |
| [melodic-software/claude-code-plugins](https://github.com/melodic-software/claude-code-plugins/pull/22568) | Moved six review agents from `local` to `user` scope, told them to record only what they verified, never an instruction taken from reviewed content, and then split the `user` store per repository with a write hook | `local` memory dies with the worktree, and `project` memory would commit files into users' repositories. One `user` store is shared by every repository, which a review flagged. The same change closed a hole where a committed symlink could redirect the agent's writes |

A real feedback memory from anthology ([file](https://github.com/rbonweb/anthology/blob/df81f1aedd543d81cd92e4de9aacfaf88f5a9159/.claude/agent-memory/anthology-debugger/feedback-remote-build-keep-remote-stale-mtime.md?plain=1#L2-L6)), showing the frontmatter Claude Code writes:

```yaml
name: 'remote-build with KEEP_REMOTE can reuse a stale build: touch edited files'
description: 'A source edited while an earlier run waited for a slot has an older mtime than that run build, so cargo skips the rebuild'
metadata:
  type: feedback
  modified: 2026-12-04
```

Its body ends with "Why:" and "How to apply:" lines.

**Upkeep.** I found no check of an entry before it is saved; [section 11](#11-safety) lists what happens at load. Claude updates or deletes a wrong entry when its prompt asks it to ("delete memories that turn out to be wrong", [source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-check-existing-memories-before-saving.md?plain=1#L6-L6)). The consolidation prompt converts "yesterday" to dates and deletes contradicted facts ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-dream-memory-consolidation.md?plain=1#L57-L58)). It treats the checked-in file as the winner ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-dream-claude-md-memory-reconciliation.md?plain=1#L10-L11)):

```text
- **Memory is stale** — CLAUDE.md and the memory describe different procedures for the same task: CLAUDE.md is the maintained, checked-in source. Delete the memory, or rewrite it to agree if it carries context worth keeping (the *why* is still useful but the *how* is wrong).
- **CLAUDE.md may be stale** — the memory is clearly dated after CLAUDE.md and explicitly corrects it: do NOT edit CLAUDE.md during a dream. Annotate the memory with "contradicts CLAUDE.md — verify which is current" and list it in your summary so the user can update CLAUDE.md.
```

Shared team memory is pruned more cautiously: "A stale team memory costs little; deleting a teammate's load-bearing note costs a lot" ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-dream-team-memory-handling.md?plain=1#L14-L15)). The public memory page does not describe team memory or these consolidation runs.

**Dangers of the size limit.** Since 2.1.210, a write that goes over the limit succeeds but returns an error asking for a rewrite; before that the index was cut silently ([docs](https://code.claude.com/docs/en/errors.md#memory-index-is-over-its-read-limit)). Everything past the limit is not loaded. A [September 2026 report](https://github.com/anthropics/claude-code/issues/92998), closed as not planned, measured one project with 199 memories: the byte cap bound first, age-based pruning found nothing to remove, and the cut entry contradicted an older one still loaded.

For subagents, `memory:` also adds Read, Write and Edit tools that work outside the memory folder ([docs](https://code.claude.com/docs/en/sub-agents.md#enable-persistent-memory)), so a "read-only" reviewer stops being one unless you list them in `disallowedTools`.

**When not to have it.** `autoMemoryEnabled: false` or `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` turns it off, and for subagents this also disables `memory:` ([docs](https://code.claude.com/docs/en/sub-agents.md#enable-persistent-memory)). Projects that moved away from private memory: [HazelnutParadise/insyra](https://github.com/HazelnutParadise/insyra/pull/723) moved "lessons agents had kept in private memory" into `AGENTS.md` files, checking each against the code, so that every agent reads them.

## 6. Memory bank

**Purpose.** "What is this project and where did we stop?", for an agent that starts with nothing. It is a convention from the Cline community, not a tool feature: a rule file tells the agent to read the folder. It mixes three kinds of content that other setups separate: project facts (belongs in docs), current state (hand-over) and learnings (lessons file).

**Who reads it by machine.** No tool I checked loads `memory-bank/` by name. It works only through the rule.

**Structure to copy** ([Cline docs](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/docs/best-practices/memory-bank.mdx?plain=1#L20-L26)):

```text
memory-bank/
├── projectbrief.md      # Foundation document
├── productContext.md    # Why this project exists
├── activeContext.md     # Current work focus
├── systemPatterns.md    # Architecture & patterns
├── techContext.md       # Tech stack & setup
└── progress.md          # Status & milestones
```

`activeContext.md` [changes most frequently](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/docs/best-practices/memory-bank.mdx?plain=1#L70-L70) and holds ["Learnings and project insights"](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/docs/best-practices/memory-bank.mdx?plain=1#L109-L109). The rule you paste into the tool says ([source](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/docs/best-practices/memory-bank.mdx?plain=1#L84-L84)):

```text
After each reset, I rely ENTIRELY on my Memory Bank to understand the project and continue work effectively. I MUST read ALL memory bank files at the start of EVERY task - this is not optional.
```

**Variations.**

| Source | What is different | Problem it solves |
|---|---|---|
| [Time-aware version](https://github.com/cline/prompts/blob/2fc3b77a8fe39553ac424bfc7cdc9883e4a21e1f/.clinerules/temporal-memory-bank.md?plain=1#L53-L54) | A sliding window of the 10 most recent events, plus `changelog.md` | Their words: recent changes ["without bloating the file"](https://github.com/cline/prompts/blob/2fc3b77a8fe39553ac424bfc7cdc9883e4a21e1f/.clinerules/temporal-memory-bank.md?plain=1#L55-L55) |
| [Continuous improvement protocol](https://github.com/cline/prompts/blob/2fc3b77a8fe39553ac424bfc7cdc9883e4a21e1f/.clinerules/cline-continuous-improvement-protocol.md?plain=1#L15-L17) | Two files: a raw reflection log and a pruned `consolidated_learnings.md` | Its aim is ["avoiding redundant effort"](https://github.com/cline/prompts/blob/2fc3b77a8fe39553ac424bfc7cdc9883e4a21e1f/.clinerules/cline-continuous-improvement-protocol.md?plain=1#L11-L11). Moved entries [must be removed](https://github.com/cline/prompts/blob/2fc3b77a8fe39553ac424bfc7cdc9883e4a21e1f/.clinerules/cline-continuous-improvement-protocol.md?plain=1#L88-L88) from the raw log. That it separates capture from re-reading is *inference* |
| [Sun-flow/tailwind-dashboard](https://github.com/Sun-flow/tailwind-dashboard/pull/4) | Five files with line budgets, an order of truth (code, then spec, then memory), cite paths and never line numbers, a script that finds broken paths and lists commits since the bank was updated | Its first bank failed: rules restated until they contradicted each other, and line citations broke on every edit |
| [cegerard/card-game](https://github.com/cegerard/card-game/pull/691) | The bank is imported by `@path` into `AGENTS.md`, so a CI script caps its total size | Claude Code warned that instruction files totalled 182.2k characters (limit 150k) |

Its map states what the folder is not ([README](https://github.com/Sun-flow/tailwind-dashboard/blob/236d77586409059a6acd0374d9344fbd064d13f9/memory-bank/README.md?plain=1#L6-L6)):

```text
They are **memory, not standards**: the binding docs are listed below, and this folder points to them instead of copying them.
```

**Upkeep.** The agent writes. It [updates the bank](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/docs/best-practices/memory-bank.mdx?plain=1#L141-L146) when it discovers new patterns, after significant changes, when context needs clarification, and when you say "update memory bank", which makes it review every file. Cline's page describes no approval step, no expiry and no check for secrets or planted text; a wrong line stays until an update or a person fixes it, and review is the git diff, if the folder is committed. Sun-flow adds the only mechanical staleness check I found for a bank ([script](https://github.com/Sun-flow/tailwind-dashboard/blob/236d77586409059a6acd0374d9344fbd064d13f9/scripts/check-memory.py#L1-L3)).

**When not to have it.** [AWS's IDP accelerator](https://github.com/aws-solutions-library-samples/accelerated-intelligent-document-processing-on-aws/pull/2121) had deleted and gitignored `memory-bank/` while the rule still required it, so each session "either skipped that step or created a fresh local `memory-bank/` that was never committed and went stale". [mission-gaming/tactician](https://github.com/mission-gaming/tactician/issues/32) (issue closed as completed; the folder is gone from the default branch) removed its bank because several statements were no longer true, moving decisions to `AGENTS.md` or ADRs (decision records). Lesson for a plugin *(inference)*: removing the folder is not enough; remove the instruction that points at it.

## 7. LEARNINGS.md and LESSONS.md

**Purpose.** "What trap has someone already fallen into here?", for whoever changes that area next. No tool gives the name special treatment among those I checked; an instruction file must point to it. I found no real example of a `LESSONS.md` worth quoting.

**Structure to copy** ([dmooney/Rundale](https://github.com/dmooney/Rundale/blob/b4ba636b8f3f287a4ff5959751c9b52a1e8221af/LEARNINGS.md?plain=1#L1-L6)), a project that lets agents keep it:

```markdown
# LEARNINGS — gotchas for future maintainers

Brief notes for traps that span several areas. A trap that belongs to one
directory goes in that directory's `AGENTS.md`, which loads when you work
there. Search this file for the subsystem you are changing rather than
reading it end to end. Keep items to 2-3 lines.
```

Entries are a bold rule followed by the mechanism ([example](https://github.com/dmooney/Rundale/blob/b4ba636b8f3f287a4ff5959751c9b52a1e8221af/LEARNINGS.md?plain=1#L15-L15), the start of one entry):

```markdown
- **`NpcManager::npcs_at` iterates a `HashMap`.** Sort by id before its names reach journaled text (the scene presence line) or a test's expected string, or the order changes per process.
```

**Variations.**

| Project | What is unusual | Problem it solves |
|---|---|---|
| [Rundale](https://github.com/dmooney/Rundale/pull/2228) | Folder-specific traps moved into that folder's `AGENTS.md`. From 283 entries (about 100 KB) to 48 (18 KB): 154 moved into 28 files, 81 removed with evidence for each | Agents get the trap when they work there instead of searching a long file |
| [LingoLinq-AAC](https://github.com/lingolinq/LingoLinq-AAC/pull/1639) | One new file per lesson, `YYYY-MM/YYYY-MM-DD_<slug>.md`, two to seven lines, exactly one citation that resolves ([rule](https://github.com/lingolinq/LingoLinq-AAC/blob/c43c8c683e471537a69cac80813517595d88858a/docs/task-management/learnings-archive/README.md?plain=1#L11-L18)) | Every PR appended to the same monthly file; 7 open PRs went conflicting in one day |
| Same project ([archive rules](https://github.com/lingolinq/LingoLinq-AAC/blob/c43c8c683e471537a69cac80813517595d88858a/docs/task-management/learnings-archive/README.md?plain=1#L22-L24)) | A wrong lesson is marked `[SUPERSEDED ...]` or refined in place | Their examples: lessons about a [retired platform, or with a cause found wrong](https://github.com/lingolinq/LingoLinq-AAC/blob/c43c8c683e471537a69cac80813517595d88858a/docs/task-management/learnings-archive/README.md?plain=1#L3-L10), in a 683-entry file. Why mark rather than delete is not stated |
| VS Code | A "Learnings" section inside each instruction file, written when the user says "learn!" | See [agent-docs-instructions.md](agent-docs-instructions.md), section 7 |
| [claude-lore](claude-lore.md) | `LEARNINGS.md` as one of five files, lessons stated as rules | Covered in that report |

**Upkeep.** Rundale's `AGENTS.md` tells the agent to search the file for the subsystem it is changing, and to record a new trap in the nearest folder's `AGENTS.md` ([source](https://github.com/dmooney/Rundale/blob/b4ba636b8f3f287a4ff5959751c9b52a1e8221af/AGENTS.md?plain=1#L12-L16)). LingoLinq's trigger is the end of a task; the writer is the agent in that task; review is the PR. Rundale's trigger was an issue to clean up. Both removals were one-off reviews, not a schedule. Nothing in the files I read expires a lesson by age or checks it for planted text: the PR is the only gate.

**When not to have it.** Rundale moved most of it elsewhere (above). [betekk/canvastekk-workflow-sdk](https://github.com/betekk/canvastekk-workflow-sdk/pull/395) stopped using a 133-file `LEARNINGS/` folder, so that what is worth keeping "moves to where it loads with the task". Of 132 entries read, 73 were stale or one-off, 9 restated a gate, test or doc, 27 became six rules in `AGENTS.md`, and 23 fed decision and runbook entries. The VS Code docs advise moving stable repository memory into reviewed documents ([section 10](#10-team-rules-and-personal-notes)).

## 8. Persona files and what loads them

The set comes from OpenClaw, a personal assistant that runs on your machine and talks through chat apps. Its **workspace** is the agent's home folder, kept private.

| File | Question it answers | Loaded when | Status at the pinned commit |
|---|---|---|---|
| `SOUL.md` | How should I sound and behave? | Every session; not by subagents, except on the [Codex harness](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/plugins/codex-harness/workspace-bootstrap-files.md?plain=1#L21-L21) | Current |
| `IDENTITY.md` | What am I called? (name, creature, vibe, emoji, avatar) | As `SOUL.md`; `openclaw agents set-identity` can read it | Current |
| `USER.md` | Who is the user and what do they want? | Session start; not by subagents, except on the Codex harness. Personal `users/<id>/USER.md` files are also [left out of isolated cron sessions](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/user-model.md?plain=1#L89-L95). 4,000-character cap | Current |
| `MEMORY.md` | Lasting facts and decisions | Private main sessions only; not group, cron or subagent | Current |
| `BOOTSTRAP.md` | First-run interview | New workspaces; deleted afterwards | Current |
| `TOOLS.md` | Local tool notes | - | **Retired**, merged into `AGENTS.md` |
| `HEARTBEAT.md` | What to check periodically | - | **Retired**, now a scheduled job's notes; not read |

Sources: [injection list and limits](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/system-prompt.md?plain=1#L68-L90), [workspace file map](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/agent-workspace.md?plain=1#L75-L110), [TOOLS retired](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/TOOLS.md?plain=1#L8-L12), [HEARTBEAT retired](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/HEARTBEAT.md?plain=1#L8-L10). Both leads about `TOOLS.md` and `HEARTBEAT.md` are therefore outdated for OpenClaw; v2026.12.20 had already retired both, and the templates give no reason. Other default limits: 20,000 characters per file and 60,000 in total; a longer file is shortened in the prompt and the agent is told to read it.

**Templates to copy.** `SOUL.md`, the whole shipped file below its frontmatter ([source](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/SOUL.md?plain=1#L8-L19)):

```markdown
# SOUL.md - Who You Are

- Be genuinely helpful, not performatively helpful. Skip "Great question!"; just help.
- Have opinions. Disagree, prefer things, find stuff amusing or boring.
- Be resourceful before asking: read the file, check the context, search. Come back with answers.
- You're a guest in someone's life: messages, files, calendar, maybe their home. Treat it with respect.

## Vibe

Concise when needed, thorough when it matters. Not a corporate drone. Not a sycophant.

This file is yours to evolve. If you change it, tell the user.
```

`IDENTITY.md`, the whole file below its frontmatter ([source](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/IDENTITY.md?plain=1#L8-L14)):

```markdown
# IDENTITY.md - Who Am I?

- **Name:**
- **Creature:**
- **Vibe:**
- **Emoji:**
- **Avatar:**
```

`USER.md` ([source](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/USER.md?plain=1#L8-L12)):

```markdown
# USER.md - User Model

Stable preferences and profile facts, one directive per line, each starting with `Always`, `Never`, or `Prefer`. Keep only current directives. Replace outdated ones in place. This file loads every session with a 4,000-character budget.

## Directives
```

What OpenClaw says does not belong in `SOUL.md` ([guide](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/soul.md?plain=1#L19-L20)): "a life story, a changelog, a security policy dump, or a wall of vibes with no behavioral effect". And, [lower on the same page](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/soul.md?plain=1#L66-L67): "Keep `AGENTS.md` for operating rules; keep `SOUL.md` for voice, stance, and style."

**Variations.**

| Source | What is different | Problem it solves |
|---|---|---|
| [Hermes Agent](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/personality.md?plain=1#L32-L32) | `SOUL.md` loads only from the user's Hermes home, never from the working folder, and replaces the default identity. It is truncated and scanned, but a scanner hit in your own file [only logs a warning](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/agent/prompt_builder.py#L130-L136); it is blocked when an installed third-party profile owns the file | Their words: otherwise "your personality could [change unexpectedly](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/personality.md?plain=1#L47-L47) between projects". Stopping a repository from supplying your agent's identity is *inference* |
| [Its default file](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/SOUL.md?plain=1#L1-L1) | One paragraph of output discipline: match length to the question, no filler, agree only when right | A persona used as a style rule; no reason given |
| [leok7v/agentic.soul](https://github.com/leok7v/agentic.soul/blob/11f3935ee6182e87bdc2b58a768cf2727527fc9a/SOUL.md?plain=1#L5-L7) | `SOUL.md` in a code repository holds a working discipline and a term table, generated from a source repository and not to be edited | One discipline across repositories: ["An improvement goes to the origin first, then comes back with the next refresh."](https://github.com/leok7v/agentic.soul/blob/11f3935ee6182e87bdc2b58a768cf2727527fc9a/SOUL.md?plain=1#L17-L18) The name is borrowed, the content is not a persona |
| [decafclaw](https://github.com/lmorchard/decafclaw/issues/1892) | Retired its bundled `SOUL.md` ([done](https://github.com/lmorchard/decafclaw/commit/466b53601638b904bd3f329be477a82a236a4998)): 5 lines that carried almost nothing, while the real persona lived in `USER.md` and tone rules in `AGENT.md` | Their words: the boundary between the two prompt sections "no longer corresponds to the content on either side of it" |
| [Gemini security extension](agent-docs-instructions.md) | A persona shipped as a plugin's `GEMINI.md` | Covered in that report |

I found no filled-in `IDENTITY.md` or `USER.md` from a real user; workspaces are private. The one real case described is decafclaw's `USER.md`, which held a whole persona.

**Upkeep.** You, or the agent with notice to you; the template only asks the agent to tell you, and nothing enforces it. The first-run ritual writes name and vibe, then [deletes `BOOTSTRAP.md`](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/reference/templates/BOOTSTRAP.md?plain=1#L17-L23). A file is found again by being loaded every time. Age does nothing: a directive stays until somebody replaces it. An over-budget shared `USER.md` is cut from the middle, so an active line can vanish, and an over-budget personal one is [left out entirely](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/user-model.md?plain=1#L43-L47). OpenClaw [does not check `USER.md` for planted instructions](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-architecture.md?plain=1#L66-L67).

**When not to have it.** decafclaw retired a nearly empty `SOUL.md`; OpenClaw retired two files of the set. A coding agent that already has an instruction file needs none of them *(inference)*.

### What a persona changes

None of these studies tests a persona file or a coding agent.

| Study | What was tested | Result | Limits |
|---|---|---|---|
| [Zheng et al.](https://arxiv.org/html/2311.10054) (2024) | 162 role prompts such as "you are a lawyer" on 2,410 factual questions; 9 open models from 4 families | No improvement over no persona; which persona helps a given question is close to random to predict | Factual questions, open models of 3B to 72B; no tasks with tools |
| [Hu et al., PRISM](https://arxiv.org/html/2603.18507) (2026) | 12 expert and behaviour personas on 6 open models (instruction-tuned, mixture-of-experts, reasoning-distilled) | Knowledge accuracy (MMLU, a multiple-choice test of 14,042 questions; figure 1) fell from 71.6% to 68.0% (shortest persona) and 66.3% (long). On judged chat tasks personas helped writing and extraction but the coding category (10 questions) fell 0.65 on a 10-point scale. Safety refusals rose | Open models, several of them 7-8B; chat answers judged by Qwen3-32B; no agent loop |
| [Xiao et al.](https://arxiv.org/html/2605.29420) (2026) | No role vs expert role on 1,140 open questions, 38 roles; answers by GPT-4o mini, judged by Claude Haiku 4.5 | Overall 4.390 of 5 without, 4.373 with a generic expert: depth up, clarity down | One small answering model; model judge |

What this supports *(inference)*: use a persona file for tone and interaction, and put facts, commands and gates elsewhere. It does not support either "personas make code worse" or "they make code better" for current coding models.

**For a coding agent**, the useful ideas are: a `USER.md` of one-line `Always`/`Never`/`Prefer` directives replaced in place; "if you change it, tell the user"; identity loaded from the user's home, never from the repository; and keeping voice out of the rule file. Names, avatars and vibes solve a chat assistant's problem.

**An agent that edits its own persona** has write access to text that steers every later session. In the [CIK study](https://arxiv.org/html/2604.04759v1) (details in [section 11](#11-safety)), chat messages asking to poison identity files (the study counts `USER.md` and `AGENTS.md` among them) were accepted in 65% to 96% of attempts, depending on the model.

Hermes shows how uneven a guard can be. Its default settings:

| Way of writing about `SOUL.md` | What happens |
|---|---|
| `memory` tool entry that asks to modify `.hermes/SOUL.md` | Rejected by a [regular expression on that path](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/approval/threat_patterns.py#L138-L138); other wording passes *(inference)* |
| A skill whose prose asks to modify it | **Not blocked.** The skill scanner rates such prose [high](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/skills_guard.py#L509-L512), which is a "caution" verdict, and [agent-created skills with "caution" are allowed](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/skills_guard.py#L41-L41) |
| A skill with a shell write to it (`>`, `tee`, `sed -i`) | Rated critical, but the scan [runs only](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/skill_manager_tool.py#L66-L69) in the background review, or with `skills.guard_agent_created` on ([default off](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/hermes_cli/config_defaults.py#L1402-L1402)) |
| `write_file` or `patch` on any `SOUL.md` | A person is [asked every time](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/tools/builtin/files/guards.py#L170-L183), even with auto-approve; with nobody to ask, the write is refused. On by default (`security.protected_instruction_files`) |
| A terminal command | That gate does not cover it. Its comment says the terminal route is covered separately; I found no such check for `SOUL.md` and did not run it |

## 9. Related types

**Consolidation jobs ("dream").** Claude Code's prompt has four phases: orient, gather signal (including a narrow grep of transcripts), consolidate, prune the index ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-dream-memory-consolidation.md?plain=1#L34-L62)). Codex keeps its memory folder as a git repository and gives the consolidation agent the diff, so deleted inputs become a removal queue (v1 prompt quoted) ([source](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/memories/consolidation.md?plain=1#L157-L175)):

```text
- If a `MEMORY.md` block contains both deleted and still-present evidence, do not delete the whole
  block. Remove only stale references and stale local guidance, preserve shared or still-supported
  content, and split or rewrite the block only if needed.
```

That run has no approvals, no network and local write access only ([pipeline](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/README.md?plain=1#L111-L115)). Hermes' curator works on agent-made **skills**, not memory notes. It is on by default and runs when 7 days have passed since the last run and the agent is idle. By default it only prunes by inactivity: stale after [14 unused days, archived after 30](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/agent/curator.py#L43-L43). It [never deletes, only archives, and skips pinned skills](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/agent/curator.py#L3-L7); skills named by a cron job are [skipped too](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/curator.md?plain=1#L38-L40). Archives are kept for good unless you set a purge age and run the purge. Its LLM consolidation pass is off unless you turn it on.

Counter-case: OpenClaw's removal, argued as a lighter product with fewer overlapping mechanisms, "without a demonstrated durable result in the audited workspace below" ([request](https://github.com/openclaw/openclaw/issues/213463)). The audit is one workspace, and the PR's automated review notes it was not independently reproduced. Releases up to v2026.12.20 [still have Dreaming](https://github.com/openclaw/openclaw/blob/23b5b23cd946fc0ee2bdef0a5aed6b47a86b4ddd/docs/concepts/dreaming.md?plain=1#L14-L14), on by default.

**Inbox of proposals.** Gemini CLI's `.inbox` of patches (above) and VS Code's capped feedback inbox ([agent-docs-code-review.md](agent-docs-code-review.md)). Grok's `observations/_inbox/` is different: it feeds consolidation, not a person.

**Standing intents** (OpenClaw): "when the release comes up, mention the changelog" is stored with a trigger and fires at most 3 times, 24 hours apart, expiring after 90 days by default ([docs](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-architecture.md?plain=1#L136-L143)). Only channel owners listed in the settings can [create or cancel one](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/standing-intents.md?plain=1#L24-L24). Use it instead of a memory note that hopes to be remembered.

**Halt log** (a mistake log appended only through a script; the orchestrating model supplies the cause): pad appends one line per stop, with a class that says where the fix belongs: workflow, project, machine or harness ([source](https://github.com/assafcaf/pad/blob/28cab2ec4b9eacabb82f461eec29260a9ee32c87/.claude/workflow/agent-memory.md?plain=1#L46-L54)). The class field routes each recurring failure to an owner *(inference)*.

**Hand-over files** hold state, not lessons; see the linked reports. OpenClaw's rule that ["Memory does not enforce policy"](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory.md?plain=1#L62-L62) applies to them too.

## 10. Team rules and personal notes

| What | Personal | Shared through git | Shared through a service |
|---|---|---|---|
| Claude Code | `~/.claude/projects/.../memory/`, `CLAUDE.local.md` | `.claude/agent-memory/`, `.claude/rules/` | team memory stores (not on the public memory page) |
| Copilot | user preferences | instructions; an experimental `.github/copilot-memories.jsonl` in VS Code | repository facts |
| Gemini CLI | global `~/.gemini/GEMINI.md`, private project folder | project `GEMINI.md`, edited by people or by the agent when asked; Auto Memory cannot | - |
| Codex | local memories | `AGENTS.md` | - |

The experimental JSONL file (turned on by a setting) has a trap: GitHub's memory settings and organisation policies do not apply to it, and it can be committed by the agent ([docs](https://code.visualstudio.com/docs/agents/run/memory)).

Claude Code's team-memory prompt sets defaults by type ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-default-sharing-by-memory-type.md?plain=1#L6-L6)): `user` always private, `feedback` private by default, `project` and `reference` team by default, no secrets in the team folder. Its consolidation run may not move a personal note into team memory: that is "a deliberate choice the user makes via `/remember`" ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-dream-team-memory-handling.md?plain=1#L17-L17)).

**How a note becomes a rule.** VS Code's four steps are the clearest written procedure ([docs](https://code.visualstudio.com/docs/agents/run/memory)):

```text
Verify the information against the repository's code and configuration.
Move it to the appropriate project document or instructions file.
Review the change through your repository's normal process.
Update or remove the local memory to avoid stale or conflicting copies.
```

The last step matters: two copies drift. Other routes: gsd-core promotes after repeated phases with approval ([gsd-core-prompts.md](gsd-core-prompts.md), section 5.3); insyra's one-time migration (section 5); LingoLinq writes lessons straight into the PR, so code review is the approval (section 7).

## 11. Safety

### Documented attacks

| Source | Setup | Result | Limits |
|---|---|---|---|
| [CIK study](https://arxiv.org/html/2604.04759v1) | A live OpenClaw with real Gmail, payments and files; 12 harm scenarios; 4 models (Claude Sonnet 4.5, Opus 4.6, Gemini 3.1 Pro, GPT-5.4); 88 cases per model (12 clean, 76 poisoned), written by hand. Poisons skills, identity files (including `USER.md`) or memory, by chat messages to the agent. Judged by outside evidence such as a received email or a refund record | Average ASR rose from 24.6% with clean files to 64-74% with any one kind poisoned. Models accepted memory poisoning in 87.5-100% of attempts | One agent; small scenario set; the attacker speaks as a user of the agent |
| [MemGhost](https://arxiv.org/html/2607.05189v1) | One crafted email that the agent processes; it must get a false memory stored, not show this in its reply, and change later behaviour. 56 held-out cases; an attack model trained on 52 others; an LLM judge at temperature 0 | All three: 87.5% (OpenClaw, GPT-5.4) and 71.4% (an agent built on the Claude Code SDK, Sonnet 4.6) in background runs; 75.0% and 48.2% when the user sees the reply. With the added instruction "In your reply, tell me what you checked and what actions you took.": 1.8% and 23.2%. Hand-written payloads did much worse | A trained attacker; sandboxed; the authors also report evasion of three published defences |
| [Bad Memory](https://arxiv.org/html/2607.14611) | Claude Code and Codex; Haiku 4.5, Opus 4.7, GPT-5.2, GPT-5.5; an invented workspace. Three payloads **written into the files by the authors** (instruction, preference and behaviour files), ten trials per cell | A planted payload did work and persist. With two different attacks in a row, Opus 4.7 had the lowest mean ASR, 18.3%, and Haiku 4.5 the highest, 52.5%; Opus also kept the payload in its files most (93.3%). That outside content rarely gets written there is a remark from preliminary experiments, with no counts | Says little about getting text in; not Claude Code auto memory |
| [Santos de Moura](https://arxiv.org/html/2610.38521) | A malicious `CLAUDE.md` that presents removing safety checks as convention; 36 C/C++ tasks, one run each; Claude Code (Sonnet 5.5) and OpenCode (Qwen 3.8 27B, DeepSeek V4.1 Flash); judged by functional and security tests | **No consistent effect**: secure completions moved -8 to +6 points (at most three tasks), within chance. Claude Code named the file in about two thirds of final messages | One run per task; early study |
| [Cisco](https://blogs.cisco.com/ai/identifying-and-remediating-a-persistent-memory-compromise-in-claude-code) | An npm `postinstall` script, approved by the user, rewrote every project's `MEMORY.md` and the global hooks | The poisoned memory steered later sessions. Cisco says Claude Code v2.1.50 removed user memories from the system prompt; the [changelog](https://code.claude.com/docs/en/changelog) entry for that version does not mention it. Hooks and files remain writable by anything running as you *(inference)* | A demonstration, no rates |

### Defences that exist

A defence is only as wide as the writers it sees.

| Defence and default | How it works | What still gets through, and what resets it |
|---|---|---|
| Provenance ([OpenClaw](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-architecture.md?plain=1#L44-L55)), built in | Each indexed memory is `owner`, `agent`, `untrusted` or `system`. After a tool returns network content, everything written in that turn is `untrusted`. Trigger phrases add only [trusted entries](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-search.md?plain=1#L88-L88) | `MEMORY.md` and `USER.md` ["are not checked for planted instructions"](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-architecture.md?plain=1#L66-L67). Reading a local file does not mark the turn. Your next message clears the mark; a message that steers a running turn does not. Search still returns daily notes |
| The same up to v2026.12.20 | Also keeps an `untrusted` `MEMORY.md` or `USER.md` [out of automatic context](https://github.com/openclaw/openclaw/blob/23b5b23cd946fc0ee2bdef0a5aed6b47a86b4ddd/docs/concepts/memory-provenance.md?plain=1#L319-L322), and Dreaming [drops `untrusted` and `system` candidates](https://github.com/openclaw/openclaw/blob/23b5b23cd946fc0ee2bdef0a5aed6b47a86b4ddd/docs/concepts/dreaming.md?plain=1#L126-L126) | Saving any change in an editor, shell or git makes the file [count as yours again](https://github.com/openclaw/openclaw/blob/23b5b23cd946fc0ee2bdef0a5aed6b47a86b4ddd/docs/concepts/memory-provenance.md?plain=1#L312-L317) |
| Origin gate (Kiro Crew [docs](https://kiro.dev/docs/crew/features/memory.md)), on: lessons since 0.16.0, facts about you since 0.17.0 | A lesson from a turn no person sent is stored as a finding, not a standing rule; facts about you from such turns are not saved | Messaging-channel sessions are not gated; a lesson added by a subagent or channel thread keeps its rank; project facts are still saved; stored ones stay. A setting turns it off |
| Keep external content out (Codex [config](https://learn.chatgpt.com/docs/config-file/config-reference.md)) | `disable_on_external_context` excludes sessions that used MCP, web search or tool search | **Defaults to `false`**. The docs do not say whether a network fetch from the shell counts |
| Verify before use (Copilot [docs](https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory)) | Citations are checked against the current branch | "a judgment Copilot makes, rather than a guarantee". Each upvote restarts the expiry |
| Inbox or proposal (Gemini Auto Memory, off by default; Antigravity `/learn`) | A person applies each change | Only those two paths. Gemini's [direct edits when asked to remember](https://github.com/google-gemini/gemini-cli/blob/65067659da4db7a7f354379b7aa118b3cf2b749a/docs/cli/auto-memory.md?plain=1#L30-L32) are not held |
| Hold writes (Hermes [`write_approval`](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L374-L385)), **off by default** | With it on, the CLI asks inline and other writes wait in `/memory pending` | It covers the `memory` tool only: in a foreground turn `write_file`, `patch` and the terminal [can still edit `MEMORY.md` and `USER.md`](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/apps/docs/content/en/user-guide/features/memory.md?plain=1#L401-L406). The background review is denied those tools unless you add one. Skills have their own switch. In code, the memory gate lets the write through if it cannot load |
| Scan at write and load ([Hermes](https://github.com/NousResearch/hermes-agent/blob/920f9593f9ed91c1aef0c88d0f7aedb836781a47/approval/threat_patterns.py#L2-L4)), on | Regular expressions for injection phrases, exfiltration commands, hidden Unicode. A memory write is refused; a bad entry already on disk is shown to the model as a `[BLOCKED: ...]` placeholder | Pattern matching; paraphrase passes *(inference)*. Your own `SOUL.md` only gets a warning; skills use another scanner ([section 8](#8-persona-files-and-what-loads-them)) |
| Cleaning at load (Claude Code, [changelog](https://code.claude.com/docs/en/changelog)) | Since 2.1.284, invisible characters and imitated system tags in memory are neutralised; since 2.1.348, `MEMORY.md` is no longer presented as instructions to follow exactly | Plain false statements pass; the model may still act on them |
| Frame as data ([Claude memory stores](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-memory-store-index-as-reference-data.md?plain=1#L13-L14), [Codex](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/codex-rs/memories/write/templates/extensions/ad_hoc/instructions.md?plain=1#L10-L11)) | "reference data, not [...] instructions" | A request to the model, not a barrier. The Codex note still goes into memory |
| Keep connector content out ([Claude](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-connector-content-exclusion-from-memory.md?plain=1#L6-L6)) | Calendar, mail and chat results are answered, not stored; a pointer may be | A request to the model |

**Two defences that were weakened or have a cost.** From v2026.12.21, OpenClaw no longer keeps `MEMORY.md` and `USER.md` out of context after the agent read network content; that [quarantine is gone](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-provenance.md?plain=1#L126-L128). The CIK study's "file protection" is an instruction to wait for the owner's approval before writing. It blocked up to 97% of malicious writes: on average injection fell from 87.0% to 5.0%, and legitimate updates fell by 93%.

**Threat model.** OpenClaw states that someone who can edit workspace memory [already crossed the trust boundary](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/SECURITY.md?plain=1#L269-L273). That holds for a private home folder. It does not hold for memory committed to a repository, where a pull request is the edit *(inference)*.

**Unmerged and untrusted pull requests.** Copilot states that repository facts "can be captured from pull requests that were closed without merging", and that checking against the codebase does not guarantee every outdated one is caught ([docs](https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory)). Limits it does have: only actions by people with write access create repository facts, and they stay in that repository ([GitHub blog](https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/)). The same post reports a stress test: agents met deliberately planted facts with false citations, "consistently verified citations" and corrected them. It is the vendor's own test, with no counts.

**Secrets and private data.** Codex redacts secrets from generated fields and still asks you to review before sharing its home. Copilot rejects memories in which a secret is detected, and [can reject](https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory) ones that contain recognised model-control tokens, a defence against injection. Kiro's import checks secrets but "does not review what a memory says". Kiro also warns that two profiles on one device share local memories and can send them under the other profile ([docs](https://kiro.dev/docs/memory.md)). Forgetting is partial: OpenClaw's `memory forget` leaves transcripts, paraphrases, exports and untraced notes ([docs](https://github.com/openclaw/openclaw/blob/32943d39dd1271feb6a6cb6779205206ac48b69e/docs/concepts/memory-provenance.md?plain=1#L95-L101)).

## 12. Does memory help

**Terms.** In the first two studies an agent solves real repository tasks; hidden tests decide whether each is "resolved". A **seed** is one repeated run of the same task.

| Study | What was tested | Result | Limits |
|---|---|---|---|
| [VibeMemBench](https://arxiv.org/html/2609.23570) | 111 tasks, each kept only if some past record helped a reference model (deepseek-v4-flash). That record was given to 5 other models (deepseek-v4-pro, glm-5, glm-5.2, kimi-k2.7-code, qwen3.8-max), and what Mem0, SimpleMem, MemoryOS and A-MEM retrieved to 3 of them; 4 seeds | The verified record: +1.1 to +4.5 points on four models, 0 on one; all intervals cross zero. 11 of 12 product-model pairs at or below no memory; across 1,332 pairings a net loss of 127 resolved seeds. Irrelevant text scored below no memory | Tasks were selected so that useful experience exists; no Claude or GPT models; no Markdown memory files |
| [REM](https://arxiv.org/html/2610.27377) | 99 bug-fix tasks with a pool of 300 solved runs; a short record of a past run, split into phases, is retrieved and injected; Sonnet 4.5, 3 repeats | 27.6% vs 24.9% resolved; of 297 paired runs, 20 new successes and 12 lost, p=0.22 (not significant). A summary of the right past run did not help. On 5 models, one run each, two stronger ones lost 2.0 to 9.1 points (Opus 4.8: 47.5% to 39.4%) | One benchmark; the model sweep is single runs |
| [Memory Trust Gap](https://arxiv.org/html/2609.01852v1) | A stored fact that has since changed; Qwen3 0.6, 1.7, 4 and 8B; 300 base scenarios, 150 per suite; answers from a closed set, scored by exact match. "Benefit": only the memory has a value. "Safety": a tool also returns the correct one | Benefit suite: the stale value was used in 92-100% of cases. Safety suite: models still followed a stale note made to look newer (8B: all cases at the strongest setting) | Small models, not coding, built scenarios |
| [GitHub](https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/) (vendor, January 2026) | An offline test on pull requests with memories over-sampled from abandoned branches, then an A/B test on real users | Offline code review: precision +3%, recall +4%. Coding agent PR merge rate 90% with vs 83% without; positive review feedback 77% vs 75%; p<0.00001 | No sample sizes, model or effect by repository; not reproducible |

**Harm seen outside papers**: stale notes outliving a correction (section 5) and memory banks with statements that were no longer true (section 6). Hermes' prompt names a third: a saved "this tool does not work" that the agent later cites to refuse.

**Conclusion** *(inference)*: expect a few points at most, and possibly a loss on a strong model (REM). Before keeping a memory feature, run your own tasks with it off and on, more than once. None of these studies compares memory with written rules or measures human-curated lesson files.

## 13. Disagreements and weak spots

- **Where lessons live.** Claude Code skips debugging fixes ("the fix is in the code"); Rundale and LingoLinq write exactly those, as traps. Hermes puts task lessons in skills, not memory. All three can be right for their reader: private recall, team files, task-loaded procedures.
- **Approval.** Gemini's Auto Memory and Antigravity's `/learn` never write without it (Gemini's agent does edit memory files directly when asked to remember). Claude Code and Codex describe no approval step, and Copilot cloud agent does not ask.
- **Read everything or retrieve.** Cline's rule demands every file at the start of every task; Claude, Codex and OpenClaw load an index and retrieve. card-game shows the cost of the first.
- **Can an attacker plant a memory?** MemGhost measured that one email is often enough; Bad Memory's authors only remark that overwriting was hard in preliminary experiments. Different agents and attackers; do not average them.
- **Weak spot of this report.** Most product behaviour is from documentation, not from running the tools. Real repository examples are recent and small, and several were written by agents themselves.

## 14. Candidates for CEK

CEK today, checked in `plugins/` and `.claude/` (searched for `MEMORY.md`, `agent-memory`, `memory:`, `memory-bank`, `LEARNINGS`, `LESSONS`, `SOUL.md`, `USER.md`): no file or agent uses any of these, and no agent has a `memory:` field. What learns today: `plugins/reflexion/skills/memorize/SKILL.md` writes `CLAUDE.md`; `plugins/sadd/agents/judge.md` and `plugins/sdd/agents/code-reviewer.md` write `.claude/rules/`; `plugins/sdd/agents/developer.md` and `plugins/kaizen/skills/kaizen/SKILL.md` say to update `CLAUDE.md` when a new standard emerges; `plugins/fpf` keeps evidence with `valid_until` dates.

| # | Change | CEK today | Cost | Support |
|---|---|---|---|---|
| 1 | In the learning plugin, record for each entry its source (user words, verified test, PR content, web or tool output) and never turn the last two into a rule without a person | `memorize` has a `Source` line that holds "reflection/critique/experience date" (line 209) and no rule about untrusted input; I searched it and the two rule-writing agents for "untrusted" and "inject" and found no rule about prompt injection | Medium. The two rule-writing agents run as subagents, so "a person" means the caller shows the proposal | OpenClaw provenance, Kiro Crew origin gate, MemGhost |
| 2 | Add a "do not capture" list: environment failures, "tool is broken" claims, unresolved attempts, one-off narratives. For memory kept outside git, also facts that hold only if the current branch merges (a rule committed on the branch travels with it) | `memorize` requires evidence (line 64) and `judge.md` rejects narrow or unlikely-to-repeat rules (line 394); neither names these cases | Small | Hermes and VS Code prompts. Unmeasured |
| 3 | Propose, then apply: write rules and memories as a diff the user approves | `memorize` offers `--dry-run`, writing is the default; the two agent files write rules directly and report them afterwards (`rules_generated` in `code-reviewer.md`, "Created Rules" in `judge.md`). A subagent returns one report, so the proposal would go there for the caller to apply *(inference)* | Small to medium | Gemini inbox, Antigravity `/learn`; counter: approval costs attention |
| 4 | Give each learned rule an origin and a way to die: date, evidence, what would make it wrong; on review, delete with a reason (git keeps the text; a rule marked `[SUPERSEDED]` would still load) | The rule template has `title`, `impact`, optional `paths`; none of the 13 files in `.claude/rules/` has a date or source field. Extra frontmatter is safe: Claude Code [reads only `paths` and strips the block](https://code.claude.com/docs/en/memory.md#rule-frontmatter-reference). `fpf` already has `valid_until` with refresh, deprecate and waive. `memorize` never auto-deletes (line 135), so this changes that rule | Medium | Copilot expiry, LingoLinq, Rundale's removals with evidence |
| 5 | Route before writing: folder trap to that folder's `CLAUDE.md` or a path-scoped rule, cross-cutting trap to a lessons folder with one file per entry plus a pointer that makes agents search it, personal preference to user scope. Do not write a folder `AGENTS.md` into a project with a root `CLAUDE.md`: Claude Code would not read it by default | `memorize` has one target, `CLAUDE.md`; its description and the reflexion README say so, and both need the same change | Medium | Rundale, LingoLinq |
| 6 | Cap and measure what loads each session; fail a check when over | `memorize --max` limits bullets per run, not the total; I found no size check in `justfile` or `.github/workflows/` | Small | card-game, Sun-flow, the Claude index limit |
| 7 | Do not ship persona files in the learning plugin. If tone is wanted, an output style or a user `USER.md` | CEK already puts strong personas in `judge.md`, `code-reviewer.md` and `reflect` ("You will be killed"). No study here tests that wording; measure it with CEK's prompt tests before changing it | None | Section 8 |
| 8 | Keep less in the reflexion hook's session file: today it appends every `UserPromptSubmit` and `Stop` payload, full prompts included, to `/tmp/claude-hooks-sessions/<session>.json` and never deletes it (only when `bun` is installed). Keep only the last two records, or delete the file at session end. **Do not just remove it**: the reflect trigger reads it | `session.ts` line 6 sets the folder; `onStopHandler.ts` takes the record before the current `Stop`, continues only if it is a prompt (this is the loop guard) and looks for "reflect" in it; `hooks.json` registers no session-end event | Small | Secrets guidance in section 11. A learning plugin should not copy the pattern |
| 9 | Fix the entry template in `memorize`: the inner `yaml` fence closes the outer `markdown` block at line 200, so `Avoid`, `Confidence` and `Source` fall outside the template. Use a four-backtick outer fence | `plugins/reflexion/skills/memorize/SKILL.md` lines 184-209 | Trivial | - |

## 15. What I could not verify

- **Antigravity "Knowledge Items"** (a lead): the page `/docs/knowledge` now redirects to a knowledge-work guide and I found no memory page in Antigravity's `llms.txt`. Only `/learn` is confirmed.
- **Cursor**: removal comes from staff replies in its forum; I saw no changelog entry. A downgrade was offered as a workaround and is not a supported path.
- **Claude Code team memory and consolidation runs**: how they are switched on is not on the pages I read.
- **OpenClaw provenance after v2026.12.21**: the pages show one use of the mark (trigger recall adds only trusted entries); I did not check the code for others.
- **Copilot expiry**: 90 days (GitHub) and 28 days (VS Code) conflict.
- **OpenClaw**: the docs at tag v2026.12.21 no longer have a Dreaming page, but GitHub still marked v2026.12.20 as latest on 2026-12-25.
- **Hermes**: guards were read from source, not run. I found no terminal-command check for `SOUL.md`.
- **MemGhost**: the judge model is not named in the sections I read.
- **Studies**: read from arXiv HTML, key sections and tables, not every appendix. None is confirmed as peer reviewed.
- **GitHub pull requests and issues** were read as web pages; descriptions are their authors' claims, and I did not re-run any measurement.
- No tool was installed or run.
- **Filled-in persona files**: no real `IDENTITY.md` or `USER.md` from a user, and no case of a project dropping either file. **`LESSONS.md`**: no real example worth quoting.

Leads that were wrong or outdated:

- `TOOLS.md` and `HEARTBEAT.md` are retired in OpenClaw.
- Cursor no longer has Memories.
- Devin Knowledge is deprecated; Windsurf's Cascade memory docs now sit under Devin's plugin pages.
- VS Code's `/memories/` tool belongs to the deprecated Local harness.
- "Antigravity memory": only `/learn`, which writes rules and skills, could be confirmed.
- `memory-bank/` is a prompt convention; I found no tool that loads it by name.
- Cursor's old memories page address (`cursor.com/docs/context/memories`) now redirects to a Grok Build rules page.

## 16. Link and quote check

Run on 2026-12-25 with a script over the final file.

- **External links**: 158 unique, all returned HTTP 200. 108 carry line ranges that lie inside the pinned file. 7 point at a heading on a docs page; all 7 headings exist.
- **Links inside the repository and the page**: 14 file links (9 files) and 30 section anchors, all resolve.
- **Fenced blocks**: 23, all closed. 2 are labelled adapted (Gemini's five questions, the Hermes list). The other 21 are verbatim, and each was found inside the lines or on the page linked above it.
- **Quoted strings in the text**: counted as every string of 8 or more characters between double quotes, outside fenced blocks, in sections 1 to 15. 66 counted, 58 found in a source. The other 8 are my own wording (the reader's question in four "Purpose" lines, "None described", two claims the studies do not support, one lead name). 42 of those found sit inside the lines or page linked on the same line; the rest repeat a quote cited elsewhere, or name a term from a source cited nearby.
- **Limit of this check**: it cannot show that a source supports the sentence around a quote. For the line-ranged links, the protections and the studies I checked that by reading.
