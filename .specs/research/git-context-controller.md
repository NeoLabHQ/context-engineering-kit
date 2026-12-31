# GCC (Git Context Controller): files, commands, results and two implementations

GCC is a proposal to give a coding or web-search agent a memory folder that works like git. The agent
saves milestones (COMMIT), tries ideas on the side (BRANCH), folds them back (MERGE) and reads old
memory (CONTEXT). This report covers the paper ([arXiv 2508.00031](https://arxiv.org/abs/2508.00031),
versions 1-3), the repository the paper links to, and two community implementations. Sources were read
on 2026-12-25. Nothing from any repository was run.

The names `main.md`, `log.md` and `commit.md` are correct, and they belong to GCC, the Git Context Controller. The paper adds a fourth file,
[`metadata.yaml`](https://arxiv.org/pdf/2508.00031v3#page=3). The `.md` commit file is `commit.md`
(singular) in the paper and `commits.md` in one implementation.

## 1. Findings, most useful first

1. **The paper publishes no prompts and no code for its experiments.** It says the command descriptions
   are ["given to the agents in the system prompts"](https://arxiv.org/pdf/2508.00031v3#page=4), but
   none of the three versions prints them. The repository linked from v3 is a copy of a third-party
   Claude Code skill (section 2).
2. **The gain over the best baseline is 1.8 to 7.2 points, not "over 13%".** The 13.6 points for
   Claude 4 Sonnet is measured against a weaker baseline. Several reported numbers also disagree with
   each other (section 7).
3. **None of the results tests resuming in a new session or handing work to another agent.** The abstract
   names that as one of the aims (["recover and transfer reasoning across sessions"](https://arxiv.org/pdf/2508.00031v3#page=1)), but each benchmark item is
   [one task](https://arxiv.org/pdf/2508.00031v3#page=5).
4. **Neither current implementation has the agent log each reasoning step as the paper does.** The skill's
   git mode keeps [a hash, a one-line intent and an optional note](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L8-L10); without git
   it appends a `log.md` entry only at commit time. The plugin logs tool events by hook (a script the host runs on an event) and
   [does not return them in its history levels](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/mcp/operations/context.ts#L49-L61).
5. **Neither implementation enforces saving a milestone, and the paper describes no enforcement.** The
   strongest mechanism found is a hook that gives a [reminder every 30 edit or shell calls](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/post-tool-use.ts#L29-L37).
6. **The plugin once saved memory automatically with a second model, then removed it.** Its first
   release [extracted a milestone from the transcript](https://github.com/thatainomadlife/open-gcc/blob/69483d3895ddc137adafb8f208b112342f6e44a3/src/extractor.ts#L23-L38); version 2
   [replaced that with tools the agent must call](https://github.com/thatainomadlife/open-gcc/commit/d47cf81d029b79780720b85af0ca94b67f0d5be4).
7. **A "current branch" pointer in shared memory breaks with parallel sessions.** The plugin stores
   [one active branch per project](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/schema.ts#L46-L49). If one session branches, every
   other session now writes to that branch (inference from the schema; not run).

## 2. Where the code is

| Link | State on 2026-12-25 |
|---|---|
| v1: `github.com/theworldofagents/GCC` ([v1 abstract](https://arxiv.org/pdf/2508.00031v1#page=1)) | Redirects to `github.com/human-re/GCC`, which returns 404. An [Internet Archive copy from 2025-08-04](https://web.archive.org/web/20250804135919/https://github.com/theworldofagents/GCC) reads "This repository is empty." |
| v2 | No link: the code ["will be open-sourced"](https://arxiv.org/pdf/2508.00031v2#page=1) |
| v3: [`ImprintLab/git-context-controller`](https://github.com/ImprintLab/git-context-controller) | Shares the history of [`faugustdev/git-context-controller`](https://github.com/faugustdev/git-context-controller) up to `fb25540`. Its default branch `dev` has two merge commits that faugustdev's `dev` lacks ([`69192ac`](https://github.com/ImprintLab/git-context-controller/commit/69192ac5fdedfe5f9424167c09db4a8a60408a64), which is faugustdev's `main`, and [`78e274e` by "JD Wu", 2026-07-24](https://github.com/ImprintLab/git-context-controller/commit/78e274e9f350dec75c236a0c0cc5f6f419df71b0)). It lacks faugustdev's latest commit `80b7fa5`, a one-line README badge. The files at its head equal those at `fb25540` |

The v3 repository holds a `SKILL.md`, five shell scripts and docs. It has no agent harness, no
SWE-bench or BrowseComp runner and no prompts. Its README says it is
["Based on the research paper"](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/README.md#L14). That "JD Wu" is the first author Junde Wu is my
inference.

| Name | What it is | Commit read |
|---|---|---|
| Paper | Method and results | v3, compared with v1 and v2 |
| Skill | `faugustdev`: instructions plus shell scripts | [`80b7fa5`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md) |
| Plugin | [`thatainomadlife/open-gcc`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md): hooks, SQLite database, MCP server. MCP is the protocol for giving an agent extra tools | `6dda4f7` |

The plugin's README does not claim to implement the paper, and I found no reference to the paper in
its files. It only shares the name "Git-style Context Controller".

### What changed between paper versions

| | [v1](https://arxiv.org/pdf/2508.00031v1) (Jul 2025) | [v2](https://arxiv.org/pdf/2508.00031v2) (Mar 2026) | [v3](https://arxiv.org/pdf/2508.00031v3) (Jul 2026) |
|---|---|---|---|
| Title | ...Context of LLM-based Agents like Git | ...Context of Agents by Agentic Git | as v2 |
| Authors | 1 | 7 | 7 |
| Benchmarks | SWE-bench Lite, self-replication study | BrowseComp-Plus, SWE-bench Verified, Lite | as v2 |
| Ablation (parts switched on or off to see what each adds) | none | yes | yes |
| `CONTEXT --branch` returns | ["The latest 10 commits"](https://arxiv.org/pdf/2508.00031v1#page=5) | a window of size K, [set to 1 in all experiments](https://arxiv.org/pdf/2508.00031v3#page=5) | as v2 |

v2 and v3 have the same extracted text apart from the repository link and date. The arXiv listing
still shows the v1 title.

## 3. Files (as the paper defines them)

Layout, [from section 2.1](https://arxiv.org/pdf/2508.00031v3#page=3) (adapted: line wraps of the PDF
joined):

```text
.GCC/
|-- main.md          # a global roadmap summarizing project high-level intent, milestones,
|                    #   and shared planning state across all branches
|-- branches/
    |-- <branch-name>/
    |   |-- commit.md      # recording the progress of each commit
    |   |-- log.md         # a detailed execution trace of OTA cycles, continuously
    |   |                  #   recorded during the agent reasoning loop
    |   |-- metadata.yaml  # a structured file storing branch-specific architectural and
    |                      #   contextual metadata (file structures, dependencies, configs)
    |-- <another-branch>/...
```

OTA means one Observation-Thought-Action step of the agent.

| File | Purpose | Written by and when | Read by | Limit, end of life |
|---|---|---|---|---|
| `main.md` | Goal, milestones, to-do list | Agent at project start; "optionally" revised after COMMIT, MERGE or BRANCH; the [MERGE description](https://arxiv.org/pdf/2508.00031v3#page=4) updates it every time | CONTEXT | No limit or end stated |
| `commit.md` | One entry per milestone | Controller appends on COMMIT; BRANCH creates it; MERGE writes the unified record | COMMIT and BRANCH (last record), CONTEXT, MERGE | Reading is windowed (K entries). The paper does not say what happens to a merged branch's folder |
| `log.md` | Raw trace of steps | "Each reasoning step is appended to log.md in real-time". It "includes every OTA (Observation–Thought–Action) cycle that occurs between commits" | COMMIT (to build the summary), `CONTEXT --log`, MERGE | Windowed reading. The paper says nothing about pruning or clearing it at a commit; reading "between commits" as "it restarts at each commit" is my inference and is not stated |
| `metadata.yaml` | File tree, file roles, environment, dependencies, interfaces | "updated on demand—typically during or after a COMMIT, when structural or configuration changes are detected"; human users may add entries | `CONTEXT --metadata <segment>` | No limit or end stated |

The exact wording that defines each file ([page 3](https://arxiv.org/pdf/2508.00031v3#page=3)):

```text
The agent is prompted to initialize this file with the project goal and initial to-do list at the
beginning of the project. It may be revised later when a conclusion is reached, a major outcome is
completed, or significant changes to the roadmap occur.
```

```text
Each time the agent calls COMMIT, the controller appends a new entry to commit.md following a
standardized template consisting of three blocks: (1) Branch Purpose – a reiteration of the overall
project goal and the specific rationale for creating this branch (as defined at BRANCH); (2)
Previous Progress Summary – a coarse-grained summary of the branch’s history, generated by giving
the last commit’s Previous Progress Summary and This Commit’s Contribution; and (3) This Commit’s
Contribution – a detailed narrative of what was achieved in the current commit.
```

The third quote defines `metadata.yaml`
([page 4](https://arxiv.org/pdf/2508.00031v3#page=4)):

```text
By default, commonly useful segments like file structure and env config are defined, while additional
entries can be manually added by human users as needed. This file is updated on demand—typically
during or after a COMMIT, when structural or configuration changes are detected.
```

The paper gives no skeleton for `main.md`, `log.md` or `metadata.yaml`. v3's
[Figure 2](https://arxiv.org/pdf/2508.00031v3#page=3) shows one-line commit and merge messages. The only
filled examples of file text are two fragments of `commit.md` in v1's case study ([page 7](https://arxiv.org/pdf/2508.00031v1#page=7),
[page 8](https://arxiv.org/pdf/2508.00031v1#page=8)), removed with the case study in v2 (no reason given in the v2 or v3 text):

```text
## This Commit Contribution
Defines a reusable file output abstraction `write_file(path, content)` in `io.py`. Validated with a
test to ensure correctness and future extensibility.
```

```text
Branch Purpose
Prototype a retriever-augmented memory system that indexes fine-grained OTA records to support
semantic retrieval and long-horizon reasoning.
```

The paper gives no reason for the wording of any definition or trigger quoted in sections 3 and 4 beyond
what the quotes say.

**The design point to copy or avoid.** `Previous Progress Summary` is rewritten at every commit from
the previous one plus one contribution. With K = 1, as in all experiments, the CONTEXT window holds only
the newest entry, so that rolling summary is all the agent sees of older work unless it scrolls or asks
for a commit. My inference: this is repeated
compaction (squeezing older context into a shorter summary), the thing the [introduction argues against](https://arxiv.org/pdf/2508.00031v3#page=1),
with the difference that older entries stay on disk.

## 4. Commands and workflow (paper)

**Who decides.** The agent. The commands are ["autonomously invoked"](https://arxiv.org/pdf/2508.00031v3#page=2),
and the triggers below are the agent's own judgement. The paper describes no human approval. It does not
say why K is 1, or why v1's window of 10 commits was replaced.

| Command | When the agent is told to call it | Reads | Writes |
|---|---|---|---|
| `COMMIT <summary>` | A coherent milestone: function implemented, test completed, subgoal resolved | `log.md` slice, previous summary | `commit.md`; `main.md` if the plan changed; `metadata.yaml` on structural or configuration changes; a real git commit |
| `BRANCH <name>` | A change of direction: other algorithm, parallel module, new hypothesis | Last commit record | Empty `log.md`, new `commit.md` with purpose |
| `MERGE <branch>` | A branch reached a conclusion | Both branches (runs CONTEXT on the target first) | Unified `commit.md`, `main.md`, both logs joined with origin tags, a git commit |
| `CONTEXT <options>` | **Required** "in specific scenarios, such as" a new agent resuming, and before MERGE (there the controller calls it itself); otherwise when useful | See below | nothing |

COMMIT, verbatim ([page 4](https://arxiv.org/pdf/2508.00031v3#page=4)):

```text
The COMMIT command is called when the agent identifies that its recent reasoning has resulted in a
coherent and meaningful milestone, such as implementing a function, completing a test, or resolving
a subgoal.
```

BRANCH and MERGE ([page 4](https://arxiv.org/pdf/2508.00031v3#page=4)):

```text
The BRANCH command is called when the agent detects a meaningful divergence in direction, such as
exploring an alternative algorithm, implementing a parallel module, or testing a new design
hypothesis.
```

```text
The execution traces stored in log.md are combined as [...], with explicit origin
annotations to preserve the provenance of observation–thought–action steps.
```

The cut part is a formula: the merged trace is the union of both branches' traces. v1 shows an origin
tag as [`== Branch A ==`](https://arxiv.org/pdf/2508.00031v1#page=5).

The paper states one requirement about reading memory
([page 4](https://arxiv.org/pdf/2508.00031v3#page=4), continued on
[page 5](https://arxiv.org/pdf/2508.00031v3#page=5)):

```text
Agents are required to call CONTEXT in specific scenarios, such as when a new agent resumes an ongoing task, or before the MERGE command.
```

The paper does not say whether a prompt or the controller holds the agent to the resume case. For
MERGE it says [the controller calls CONTEXT](https://arxiv.org/pdf/2508.00031v3#page=4). This is also the whole handover method: a new
session or another agent runs CONTEXT on the same folder.

One detail differs from normal git use: the git commit's message is
[the coarse summary of the whole branch](https://arxiv.org/pdf/2508.00031v3#page=4) (`St`), not the
description of this commit's work. v1 said
["the agent-authored summary"](https://arxiv.org/pdf/2508.00031v1#page=4).

| CONTEXT form | Returns ([pages 4-5](https://arxiv.org/pdf/2508.00031v3#page=5)) |
|---|---|
| no option | Project purpose and milestone progress from `main.md`, list of branches |
| `--branch <b>` | Branch intent, latest progress summary, K recent commit records; scroll for more |
| `--commit <hash>` | One full commit record |
| `--log` | A window of `log.md` (v1: [the last 20 lines](https://arxiv.org/pdf/2508.00031v1#page=5)) |
| `--metadata <segment>` | One segment of `metadata.yaml` |

My summary of sections 2.1 and 2.2:

```text
start      agent writes main.md (goal, to-do)
             |
work loop    every step ------------------------> log.md  (append)
             milestone?  COMMIT  --- reads log.md + last summary
             |                   --> commit.md, maybe main.md and metadata.yaml, git commit
             new idea?   BRANCH  --- reads the last commit record
             |                   --> branches/<name>/{commit.md, log.md}
             |             work and COMMIT there
             |           MERGE   <-- CONTEXT on that branch first
             |                   --> commit.md, main.md, log.md, git commit
             |
resume       CONTEXT             <-- main.md, branch list
             CONTEXT --branch x  <-- latest summary + K commits
             CONTEXT --log / --commit / --metadata  (only when needed)
```

No human approval step and no stop rule are described.

| Case (paper) | What is read, and what makes it happen | What is lost |
|---|---|---|
| New session or new agent | CONTEXT, "required". The plain form gives `main.md` and the branch list; `--branch` adds the summary and K commits | Steps after the last commit are not in either; they need `--log` |
| Compaction (the host replaces the conversation with a summary) | Not addressed. The paper does not require CONTEXT after the host shortens the context. Its [ablation text](https://arxiv.org/pdf/2508.00031v3#page=8) credits the uneven context length to "periodic summarization and retrieval" | The paper does not say |
| Crash mid-work | Not addressed. My inference: `log.md`, written step by step, and the earlier commits remain | The paper does not say, including what a half-finished COMMIT or MERGE leaves behind. No experiment checks it |

## 5. Implementation 1: the skill (`faugustdev`)

Two terms: a git worktree is a second working folder of the same repository on another branch, and
`aiyoucli` is an external tool that the skill's [bridge script](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_bridge.sh) feeds as a search
memory.

### 5.1 Version 1 followed the paper

[v1 of the skill](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/SKILL.md#L16-L27) kept the main branch's files at the root and added a
`summary.md` per branch. Its [file formats](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/references/file_formats.md#L29-L91) are, in my judgement, the most
concrete templates for the paper's files among the sources read here:

```markdown
## [C003] Implement retry logic for API calls
- **Date**: 2025-01-15T10:30:00Z
- **Branch**: feature-resilience
- **Branch Purpose**: Add fault tolerance to external API integrations
- **Previous Progress**: Identified failure patterns in logs; designed retry strategy with exponential backoff
- **This Commit's Contribution**: Implemented `retry_with_backoff(fn, max_retries=3)` in `utils/http.py`. Added unit tests covering timeout, 5xx, and network error scenarios. Validated against staging API.
- **Files touched**: utils/http.py, tests/test_http.py
```

```markdown
---
**[OTA-042]** 2025-01-15T10:15:00Z | Branch: feature-resilience
- **Observation**: API calls to /users endpoint failing with 503 errors intermittently
- **Thought**: Need exponential backoff rather than fixed delay; should cap at 3 retries to avoid infinite loops
- **Action**: Implementing retry_with_backoff() in utils/http.py
```

The same file gives skeletons for the files the paper only describes
([`main.md`](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/references/file_formats.md#L7-L27),
[`metadata.yaml`](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/references/file_formats.md#L65-L91),
[`summary.md`](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/references/file_formats.md#L106-L120)):

```markdown
# Project Roadmap

## Objectives
- [ ] Objective 1
- [x] Objective 2 (completed)

## Milestones
### M1: Feature X implemented
- Branch: feature-x
- Commits: 3
- Status: merged
[...]
## Active Branches
- `experiment-z`: Testing alternative approach for caching
```

```yaml
version: 1
created: "2025-01-10T08:00:00Z"
proactive_commits: true
branches:
[...]
  - name: experiment-cache
    status: abandoned
    created: "2025-01-12T14:00:00Z"
    reason: "Redis dependency too heavy for this use case"
file_tree:
  - src/main.py
  - src/utils/http.py
  - tests/test_http.py
dependencies:
  - requests>=2.28
  - pytest>=7.0
config:
  language: python
  framework: fastapi
```

```markdown
# Branch: feature-resilience

## Purpose
Add fault tolerance to external API integrations to handle intermittent 503 errors.

## Status: active
## Parent: main
## Created: 2025-01-15T09:00:00Z

## Key Decisions
- Using exponential backoff (not fixed delay)
- Max 3 retries to prevent cascade failures
- Logging all retry attempts for observability
```

A new session was told to read in this order, with no reason given for the order ([v1 skill](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/SKILL.md#L134-L139)):

```text
1. Read `metadata.yaml` to understand project state and active branches
2. Read `main.md` for the global roadmap and objectives
3. Read the active branch's latest commits and log entries
4. Resume work with full context of what was accomplished and what remains
```

The v1 text also asked for a cap on the log, which the paper does not. Only the prompt and a header line
in the template held it: v1 shipped one script, `gcc_init.sh`, and it trims nothing
([v1 skill](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/SKILL.md#L120-L130)):

```text
Append entries to the active branch's `log.md`. Keep a maximum of 50 entries; when exceeding, remove the oldest entries.
[...]
Log OTA entries at meaningful decision points — not every single action, but significant observations, strategy changes, and outcomes.
```

No reason is given for the number 50 (searched the v1 files and all commit messages). v2 dropped both
sentences from `SKILL.md`; the [standalone `log.md` header](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_init.sh#L100-L106) still says
it.

### 5.2 Version 2 replaced the files with an index

[v2](https://github.com/faugustdev/git-context-controller/commit/a8a18cfa71fbd716aed2523761d6c04cdb226d23) (2026-03-30) stores pointers into git
and rebuilds detail with `git show` ([format](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L43-L81)):

```yaml
version: 2
mode: git              # or "standalone"
created: "2026-03-28T00:00:00Z"
config:
  proactive_commits: true
  worktree_ttl: 24h
  bridge_to_aiyoucli: auto   # auto | off | manual

current_branch: main

timeline:
  - id: C001
    hash: 85c8539
    intent: "release prep"
    branch: main
    date: "2026-02-25T21:40:00Z"

  - id: C002
    hash: a3f1b22
    intent: "auth middleware rewrite"
    note: "descartamos passport.js — too opinionated for our use case"
    branch: main
    date: "2026-02-26T10:00:00Z"

worktrees:
  - name: refactor-auth
    path: ../gcc-wt-refactor-auth
    branch: refactor-auth
    created: "2026-03-28T10:00:00Z"
    ttl: 24h
    status: active

decisions: []
```

The rule behind it is, in my judgement, [the most reusable sentence in the repository](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L81):

```text
**Key principle**: `hash` is the pointer to git truth. `intent` is why. `note` is only for decisions git can't capture (rejected alternatives, trade-offs).
```

No separate reason is given for that sentence. The reason for the whole format, in the
[`a8a18cf` commit message](https://github.com/faugustdev/git-context-controller/commit/a8a18cfa71fbd716aed2523761d6c04cdb226d23),
is token cost: [about 500 tokens per entry for `commit.md`, 50 for an index entry,
200 with `git show`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/references/file_formats.md#L78-L84). These are the author's estimates; no
measurement is in the repository.

| File | Who writes it, and when | Who reads it | Limit and end |
|---|---|---|---|
| `.GCC/index.yaml` | `gcc_init.sh` creates it; `gcc_commit.sh` appends (git mode only); [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L44-L174) marks worktrees expired and prunes entries; the agent records merges and worktrees | `gcc_context.sh`, cleanup, bridge | Grows until someone runs `--prune-index N`, which deletes the oldest entries and their notes without asking |
| `.GCC/.bridge-log` | Bridge script: one synced hash per line | Bridge script | Never trimmed |
| `.GCC/main.md` | Only without git (`standalone` mode): the script creates it, the agent edits it "on MERGE and significant COMMITs" ([format notes](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/references/file_formats.md#L90-L92)) | Agent | None stated |
| `.GCC/log.md` | Standalone only: `gcc_commit.sh` appends one entry per commit | Agent | The header asks for 50 entries; no script trims |
| `.GCC/branches/<name>/{summary.md, log.md}` | [Agent, standalone mode](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L161-L163) | Agent at MERGE | On merge the status is updated; nothing deletes the folder |

Nothing removes `.GCC/` at the end of a project, and the docs describe no end.

In git mode there is no roadmap and no reasoning log. `commit.md` is gone in both modes. The
[two standalone templates](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_init.sh#L86-L106), in full:

```markdown
# Project Roadmap

## Objectives
- [ ] (Define project objectives here)

## Milestones
(Milestones will be populated as commits are made)

## Active Branches
(No active branches)
```

```markdown
# OTA Execution Log

> Most recent entries at the bottom. Keep last 50 entries max.

---
```

What `gcc_commit.sh` appends to `log.md` without git ([source](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L121-L128)). The branch is always `main`
and the observation is fixed text:

```bash
  cat >> "$LOG" << EOF
**[$NEXT_ID]** $NOW | Branch: main
- **Observation**: Commit requested
- **Thought**: $INTENT_RAW
- **Action**: $( [ -n "$NOTE_RAW" ] && echo "$NOTE_RAW" || echo "Progress saved" )

---
EOF
```

### 5.3 Workflow and prompts

**Who decides.** Mostly the user. With `proactive_commits: true` the text tells the agent only to
[*suggest* a commit](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L145-L148). COMMIT, BRANCH and MERGE each list
[user phrases and `/gcc` commands as triggers](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L130-L181)
("checkpoint", "try a different approach", "branch X is done"). BRANCH and MERGE have no proactive rule.
No text requires an approval before the agent runs a script, and the commit script asks for none.

My summary of `SKILL.md`, with the files each step touches:

```text
first use    agent   gcc_init.sh                   writes .GCC/index.yaml (standalone: + main.md, log.md)
milestone    user says so, or agent suggests
             git:    gcc_commit.sh "intent" ["note"]  git add -u, git commit -> index.yaml, bridge
             alone:  gcc_commit.sh "intent"           -> log.md only
branch       user    git:    git worktree add ../gcc-wt-<name> -b <name>; agent writes index.yaml
                     alone:  agent writes branches/<name>/{summary.md, log.md}, index.yaml
merge        user    git:    git merge; agent appends to index.yaml; git worktree remove
                     alone:  agent reads the branch files, appends to the timeline
new session  agent   gcc_context.sh --summary -> --last 5 (reads index.yaml, git)
                     -> gcc_cleanup.sh --dry-run (reads index.yaml)
stop         no stop rule
```

What makes the skill load at all is the description in its frontmatter (the YAML block at the top of
`SKILL.md`). That [description](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L3) lists trigger phrases:

```yaml
description: "Git Context Controller (GCC) v2 — Lean agent memory backed by real git. Stores hash + intent + optional decision notes instead of verbose markdown. Auto-bridges to aiyoucli vector memory when available. Dual mode: git-backed (lean index.yaml) or standalone (markdown fallback). Triggers on /gcc commands or natural language like 'commit this progress', 'branch to try an alternative', 'merge results', 'recover context'."
```

The [triggers for proactive commits](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L145-L148) and the
[recovery procedure](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L206-L213):

```text
**Proactive behavior**: When `proactive_commits: true`, suggest a commit after:
- Completing a function, module, or coherent unit of work
- Fixing a bug and verifying the fix
- Finishing a research/exploration phase with conclusions
```

```text
1. Run `scripts/gcc_context.sh --summary` for quick orientation
2. If more detail needed, run `scripts/gcc_context.sh --last 5`
3. Check `scripts/gcc_cleanup.sh --dry-run` for expired worktrees
4. Resume work with full context reconstructed from git
```

Reasons, after searching `git log -S`, the README and `CONTRIBUTING.md`:

| Text | Reason |
|---|---|
| Frontmatter description | No reason given for the trigger phrases |
| Proactive triggers | No reason given. v1 had a [fourth trigger](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/SKILL.md#L65), "Any point where losing context would mean re-doing significant work". v2 removed it, no reason given |
| Recovery procedure | The section exists [since `05e09dc`](https://github.com/faugustdev/git-context-controller/commit/05e09dc) and was rewritten in `a8a18cf`, whose message says "Context is reconstructed on demand via git show". The section adds [its cost argument](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L215): "~50 tokens for summary vs ~2500 tokens loading all v1 markdowns" |

**The three cases for v2:**

| Case | What is read, and what makes it happen | What is lost |
|---|---|---|
| New session | The procedure above. Only the text of `SKILL.md` causes it, so the skill must have loaded | Anything not committed to git or the index. Standalone: `gcc_context.sh` reads only `index.yaml`, and standalone commits go only to `log.md`, so it does not show them; the procedure does not say to read `log.md` |
| Compaction | The skill does not mention it (searched `SKILL.md`, README, `references/`, scripts) and ships no hook | Not said |
| Crash mid-work | Not mentioned. From the code (inference): the script runs `git commit`, then writes the index through a temporary file and `mv` | A stop between the two leaves a commit with no index entry, and no script repairs it. A stop between `git worktree add` and the agent's registration leaves a worktree that cleanup does not list |

v1 had one hint: `CONTEXT --log` was for ["debugging or resuming interrupted work"](https://github.com/faugustdev/git-context-controller/blob/85c85391b7a7f7463fa53e19e370b3d1530086ca/SKILL.md#L112).

| `gcc_context.sh` option | Loads ([script](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_context.sh#L25-L133)) |
|---|---|
| `--summary` | One line per entry, no git calls |
| `--last N` (default 5) | Entry fields plus `git show --stat` |
| `--hash H` | Message, body and file statistics of one commit |
| `--decisions` | Only entries that have a `note` |
| `--full` | `--last 999` |

The skill's docs call `--hash` a ["Full diff"](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/README.md#L193). The script prints
[file statistics only](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_context.sh#L97-L101).

### 5.4 Enforced or requested

The skill has no hooks. Everything about *when* to act is a request in `SKILL.md`. The scripts
enforce only the mechanics. Problems found by reading them (no script was run):

| Behaviour | Source |
|---|---|
| In git mode a memory commit runs `git add -u` unless called with `--staged`, so by default it commits every modified or deleted tracked file under a one-line intent. New files are left out unless already staged | [`gcc_commit.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L52-L75) |
| `proactive_commits` and `bridge_to_aiyoucli` are written at init and read by no script. The bridge script is called even when set to `off`; it stores nothing unless `aiyoucli` is installed | [`gcc_commit.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L108-L112) |
| The next ID is the count of entries. After `--prune-index 50`, IDs repeat | [`gcc_commit.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L78-L80) |
| The documented `gcc_init.sh --upgrade` passes the flag as the folder name (`$1`); the script looks for the flag in `$2`, and `mkdir` rejects the name. `gcc_init.sh .GCC --upgrade` would reach the code | [`gcc_init.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_init.sh#L7-L14) |
| "Upgrade" never converts v1 entries. Without git it overwrites `main.md` and `log.md` with blank templates (after copying them to `.v1-backup/`), though the docs say [they are preserved](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/references/file_formats.md#L135-L138) | [`gcc_init.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_init.sh#L86-L106) |
| Worktrees expire 24 h (the default TTL) after *creation*, not last use. `--force` removes expired ones even with uncommitted changes | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L112-L163) |
| Interactive cleanup cannot ask the user about a dirty worktree: `read -r confirm` sits inside a loop fed by a pipe, so it reads the next worktree line, never `y`, and skips. On the last line `read` fails and `set -e` ends the script (my own bash test of the pattern) | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L110-L151) |
| **Cleanup removes a clean expired worktree without asking**, although its header says "ask before removing". It runs `git worktree remove --force` on the path written in `index.yaml`, and `rm -rf` on that path if git fails. Ignored files do not count as changes, so they go too. The git branch stays | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L126-L164) |
| `--dry-run` still runs `git worktree prune`, which drops git's records of worktrees whose folders are gone | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L180-L184) |
| `--prune-index 0` also drops everything after the timeline, the worktree list included (my test of the `awk` rule) | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L60-L70) |
| For the documented `- name:` list format, cleanup reads the name as the text `name:`. When it removes one expired worktree it marks **every** `active` entry `expired`, fresh ones included; later runs no longer list them. I ran copies of the two `awk` rules on a two-entry sample, not the script | [`gcc_cleanup.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_cleanup.sh#L96-L171) |
| Standalone commits never reach `index.yaml`, the only file `gcc_context.sh` reads | [`gcc_commit.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L114-L130) |
| The format allows a decision with no commit (`hash: null`), but no script writes one: `gcc_commit.sh` exits when nothing is staged | [`gcc_commit.sh`](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/scripts/gcc_commit.sh#L63-L67) |

### 5.5 Filled example

An illustrative transcript written by the author, not captured output. From the repository's [sample session](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/examples/sample_session.md):

```text
$ bash scripts/gcc_context.sh --decisions
# GCC Decisions
---
2026-03-28T10:30:00Z [C002] 7c8d9e0 — add SQLite integration
  -> descartamos PostgreSQL — overkill para single-user todo app
```

## 6. Implementation 2: the plugin (`open-gcc`)

### 6.1 Files

```text
.gcc/
├── state.db                 # SQLite, source of truth
├── context/                 # markdown views, regenerated on every write
│   ├── main.md
│   └── branches/
│       ├── _registry.md
│       └── <branch>/{commits.md, log.md}
├── context.v2-backup/
├── config.json              # optional
└── error.log
```

([README layout](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L94-L111), adapted: comments shortened.) The README states
["The DB is authoritative. Markdown files are disposable views"](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L111). `.gcc/` is
created on session start in any project and, where there is a `.git`, it is
[added to `.gitignore`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/util.ts#L100-L126), so the memory does not travel with the
repository, although the README says the files can be
[tracked by git](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L3).
The README adds that ["most edits are safe: the renderer only overwrites on mutation, not on read"](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L111).
The code renders after [every call that goes through `withDb`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/context.ts#L50-L60), and session start
[is one](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/session-start.ts#L40-L47), so a hand edit lasts at most until the next session.

| File | Written by, and when | Read by | Limit and end |
|---|---|---|---|
| `state.db` | Hooks (log rows), MCP tools (commits, branches) | Hooks, tools, `gcc` CLI | Nothing deletes rows: the pruning function has no caller. **Warning:** `uninstall.sh --purge` deletes the memory of every project, not one (below) |
| `main.md`, `commits.md`, `log.md`, `_registry.md` | Renderer, after `withDb` calls. Hook logging [skips rendering](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/context.ts#L156-L158), so `log.md` lags | Session start and `gcc_context` read `main.md`; the others are for the agent or you | `main.md`: 5 titles and 3 entries. `log.md`: newest 500 rows. `commits.md`: all entries |
| `config.json` | You (optional) | Hooks | |
| `error.log` | Hooks on failure | `gcc_status` | Above 100 lines it [keeps the last 50](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/util.ts#L145-L151) |
| `context.v2-backup/` | Migration, once | Nothing | Never deleted automatically |

The tables of `state.db` ([schema](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/schema.ts#L22-L129); indexes, the version table, the full-text search
table `commits_fts` and its triggers are cut):

```sql
CREATE TABLE IF NOT EXISTS branches (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT    UNIQUE NOT NULL,
  purpose     TEXT,
  hypothesis  TEXT,
  conclusion  TEXT,
  outcome     TEXT CHECK (outcome IN ('success','failure','partial','inconclusive') OR outcome IS NULL),
  status      TEXT    NOT NULL DEFAULT 'active' CHECK (status IN ('active','merged','abandoned')),
  parent_id   INTEGER REFERENCES branches(id),
  created_at  TEXT    NOT NULL,
  merged_at   TEXT,
  confidence  TEXT CHECK (confidence IN ('high','medium','low') OR confidence IS NULL),
  template    TEXT CHECK (template IN ('investigation','feature','incident','refactor') OR template IS NULL),
  evidence_files TEXT
);
[...]
CREATE TABLE IF NOT EXISTS active_branch (
  id         INTEGER PRIMARY KEY CHECK (id = 1),
  branch_id  INTEGER NOT NULL REFERENCES branches(id)
);
[...]
CREATE TABLE IF NOT EXISTS commits (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  commit_id   TEXT    UNIQUE NOT NULL,
  branch_id   INTEGER NOT NULL REFERENCES branches(id),
  ts          TEXT    NOT NULL,
  title       TEXT    NOT NULL,
  what        TEXT    NOT NULL,
  why         TEXT    NOT NULL,
  next_step   TEXT    NOT NULL
);
[...]
CREATE TABLE IF NOT EXISTS commit_files (
  commit_id INTEGER NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
  path      TEXT    NOT NULL,
  PRIMARY KEY (commit_id, path)
);
[...]
CREATE TABLE IF NOT EXISTS commit_tags (
  commit_id INTEGER NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
  tag       TEXT    NOT NULL,
  PRIMARY KEY (commit_id, tag)
);
[...]
CREATE TABLE IF NOT EXISTS commit_links (
  from_commit_id INTEGER NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
  to_commit_id   INTEGER NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
  kind           TEXT    NOT NULL CHECK (kind IN ('related','supersedes','follows-up')),
  PRIMARY KEY (from_commit_id, to_commit_id, kind)
);
[...]
CREATE TABLE IF NOT EXISTS logs (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  branch_id    INTEGER NOT NULL REFERENCES branches(id),
  ts           TEXT    NOT NULL,
  event        TEXT    NOT NULL,
  tool_name    TEXT,
  summary      TEXT,
  payload_json TEXT
);
[...]
CREATE TABLE IF NOT EXISTS project_meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

**Warning: `uninstall.sh --purge` wipes all projects.** After one y/N prompt it runs
[`find "${HOME}" -maxdepth 6 -name '.gcc' -type d -exec rm -rf {} +`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/uninstall.sh#L82-L91): every folder named
`.gcc` under your home folder, down to depth 6, with errors hidden. The
[README](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L213-L215) says "Also remove all .gcc/ directories" and does not name the scope.

**What else the install and uninstall scripts delete.** Neither asks or makes a backup for these:

| Script | What it removes or changes, and where |
|---|---|
| `install.sh` | In `~/.claude/settings.json`, first [removes every hook group in which any command contains `gcc-` or `claude-gcc`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L381-L409), so a user hook that calls a tool such as `arm-none-eabi-gcc-13` matches, and the other commands in its group go with it (tested on the `jq` filter) |
| `install.sh` | For six events it then [keeps one hook group per matcher](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L412-L429). Your other groups with the same matcher (or with none) are dropped, and if you already had one, the plugin's is not added (my test of the `jq` expression) |
| `install.sh` | [`rm -rf` on `~/.claude/skills/gcc-{commit,branch,merge,context,status,search}`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L447-L455), a link or a real folder, then links its own |
| `install.sh` | [Removes any `~/.local/bin/gcc`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L489-L497) and links its CLI there, under the C compiler's name |
| `uninstall.sh` | Filters hooks by the same text for [11 of the 28 events](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/uninstall.sh#L27-L38). It matches the path, so from a folder named `open-gcc`, the name `git clone` gives, it matches none of the plugin's hooks, yet prints "Hooks removed." (my test of the `jq` filter) |
| `uninstall.sh` | Removes [five skill links](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/uninstall.sh#L47-L53) (not `gcc-search`), the MCP server entry and its tool permissions. It leaves `~/.local/bin/gcc`, although the README says it removes it |

`main.md` is [generated from this template](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L53-L66):

```text
# Project Context

## Current Focus
${focus}

## Recent Milestones
${milestonesSection}

## Open Branches
${openBranchesSection}

## Recent Commit Details
${detailsSection}
```

One entry, the same in `main.md` and `commits.md`
([renderer](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L197-L205)):

```text
## [${c.commit_id}] ${formatDateTime(c.ts)} | branch:${c.branch_name} | ${c.title}
**What**: ${c.what}
**Why**: ${c.why}
**Files**: ${filesLine}
**Next**: ${c.next_step}${tagsLine}
```

A branch's `commits.md` adds `Purpose`, `Hypothesis`, `Conclusion`
([renderer](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L116-L132)) and, by template, extra headings
([table](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L130-L139)):

| Template | Extra sections |
|---|---|
| `investigation` | Evidence Log |
| `feature` | Acceptance Criteria |
| `incident` | Timeline, Impact |
| `refactor` | Scope, Risks |

These headings are placeholders only. No tool writes into them, and the next render overwrites any
hand edit. The [whole branch file template](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L116-L131) is below; `main`'s
`commits.md` is only `# Milestone Journal` and the entries.

```text
# Branch: ${branch.name}${templateTag}

## Purpose
${branch.purpose ?? '(not set)'}

## Hypothesis
${branch.hypothesis ?? '(not set)'}
${templateSections}
## Conclusion
${conclusionBlock}

---

# Milestone Journal

${milestones}
```

Before a merge, the conclusion reads `(Fill in at merge time — success/failure/partial)`. `log.md` has
[this shape](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L185-L195), and is empty when there are no rows:

```text
| timestamp | event | detail | summary |
|-----------|-------|--------|---------|
${rendered}
```

Each row is time, event, then the tool name and summary only if present, so columns can shift.

`_registry.md` holds the current branch and a history table
([renderer](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L77-L84)):

```text
## Active Branch
${active.name}

## Branch History
| Branch | Status | Created |
|--------|--------|---------|
${rows}
```

The optional `config.json`, with its defaults ([README](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L185-L192)):

```json
{
  "recentCommitCount": 3,
  "milestonesKept": 5,
  "logMaxLines": 500,
  "nudgeAfterToolUses": 30
}
```

`log.md` records events, not reasoning. For shell
commands it stores the [first 80 characters](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/post-tool-use.ts#L17-L20), which can
include secrets passed on the command line (inference).

**"Current Focus" is never filled.** Only the
[migration from the old format](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/migrate-v3.ts#L197) sets it. New projects keep
[`(Auto-created by GCC. Update with current goals.)`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L36). The roadmap with
objectives and to-dos is gone; "milestones" are the last five commit titles.

### 6.2 Tools: how commands are worded

Six MCP tools replace the four commands. Each description says when to call it (four are quoted)
([server](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/mcp/server.ts#L52-L120)):

```text
gcc_commit: Record a milestone in the GCC context. Call this after completing a subtask, fixing a bug, reaching a checkpoint, or every 15-30 minutes of active work. Creates a structured commit entry on the active branch with auto-generated ID and timestamp. Updates the project's main.md milestones summary. Use PROACTIVELY — don't wait to be asked.
```

```text
gcc_branch: Create an exploration branch for uncertain approaches, investigations, or hypotheses. Use BEFORE starting work you might abandon — trying a new architecture, debugging an unknown issue, comparing alternatives. Must be on main branch. [...]
```

```text
gcc_merge: Merge an exploration branch back to main and consolidate findings. Call when investigation is complete — whether it succeeded, failed, or was partially useful. Records conclusion in branch header, creates merge commit on main, switches back to main. Must be on the branch being merged (not main).
```

```text
gcc_context: Retrieve project context at varying levels of detail. Use at session start, after context compaction, when resuming work, or whenever you need to recall what was happening. [...]
```

(Adapted in all four: the tool name is prefixed, and the server's `\'` escapes are written as `'`.)

**Why worded so.** The [`d47cf81` commit message](https://github.com/thatainomadlife/open-gcc/commit/d47cf81d029b79780720b85af0ca94b67f0d5be4), which introduced the first four tools, says
"Rewrite all MCP tool descriptions with clear triggers and proactive guidance". No reason is given for a
particular phrase such as "every 15-30 minutes" (searched `git log -S`, README, CHANGELOG,
CONTRIBUTING).

The text injected at session start ([source](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/session-start.ts#L14-L21)):

```text
You have 6 MCP tools for context management:
- gcc_commit: Record milestones after completing subtasks, fixing bugs, or reaching checkpoints (supports tags[])
- gcc_branch: Create exploration branches before uncertain/speculative work (supports template: investigation|feature|incident|refactor)
- gcc_merge: Consolidate branch findings when exploration is complete (supports confidence + evidence_files[])
- gcc_context: Recall project state at session start or when context is unclear (levels 1-5)
- gcc_status: Quick status check — active branch, last commit, tool count, recent errors
- gcc_search: Full-text search across all commits (SQLite FTS5 — AND/OR/NOT/"phrase"/prefix*)
Use gcc_commit PROACTIVELY after significant work. Call gcc_context or gcc_search to recall prior work.
```

The reason for the menu is in the [hook's header comment](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/session-start.ts#L4-L6): it is
injected even when rendering fails "so Claude knows the tools exist".

| Tool | Required fields | Guard in code |
|---|---|---|
| `gcc_commit` | `title`, `what`, `why`, `files_changed`, `next_step` | All non-empty |
| `gcc_branch` | `name`, `purpose`, `hypothesis` | Kebab-case, new name; [must be on main](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/mcp/operations/branch.ts#L40): no nesting |
| `gcc_merge` | `branch_name`, `outcome` (`success`, `failure`, `partial`), `conclusion`; optional `confidence`, `evidence_files` | [Must be on that branch](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/mcp/operations/merge.ts#L35) |
| `gcc_context` | `level` 1-5 | |
| `gcc_status`, `gcc_search` | none; `query` | |

Two ideas look worth copying (my judgement, not measured). `failure` is a first-class merge outcome, so a dead end is recorded.
`next_step` is mandatory, so every entry says where to resume.

A merge copies [only the conclusion string](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/context.ts#L127-L134) to main, with a fixed `why`
of `Consolidate findings from exploration.`. Branch commits stay in the branch folder.

[History levels](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/mcp/operations/context.ts#L49-L61), with the
[token figures the plugin's skill states](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/skills/context/SKILL.md): 1 = `main.md` (~200);
2 = plus 3 commits (~600); 3 = plus branch purpose, off `main` only (~800); 4 = 10 commits
instead of 3 (~1500); 5 = plus one commit by ID or a full-text search (~2000+). `main.md` already holds
three full entries, so level 1 is more than a project focus, and level 2 can repeat them.

### 6.3 Hooks: what is enforced

A hook is a script that Claude Code runs on an event. The plugin manifest registers
[7 events](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/hooks/hooks.json); the [installer registers 28](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L55-L372). The
manifest's commands are [relative paths such as `node dist/hooks/session-start.js`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/hooks/hooks.json#L9).
Claude Code runs hooks [in the current directory](https://code.claude.com/docs/en/hooks), so my inference
is that the manifest route fails in any other project; the installer writes full paths.

| Event | Effect | Message, verbatim | Works per [current hook docs](https://code.claude.com/docs/en/hooks)? |
|---|---|---|---|
| SessionStart | Injects tool list, `main.md`, then recent commits again | [`Use gcc_commit PROACTIVELY after significant work. Call gcc_context or gcc_search to recall prior work.`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/session-start.ts#L14-L21) | Yes |
| UserPromptSubmit | Short reminder | [`[GCC active: branch=${active}. Tools: gcc_commit, gcc_branch, gcc_merge, gcc_context, gcc_status]`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/user-prompt-submit.ts#L24) | Yes. But it logs `user_prompt`; [the field is `prompt`](https://code.claude.com/docs/en/hooks#userpromptsubmit-input), so the log line is empty |
| PostToolUse | Nudge at every 30th edit/shell call since the last commit on the branch | [`You've made ${count} tool operations since your last gcc_commit. Consider recording a milestone.`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/post-tool-use.ts#L34) | Yes |
| PreCompact | Asks for a commit before compaction | [`Context compaction imminent. Call gcc_commit now if you have unrecorded work.`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/pre-compact.ts#L19) | Not as written. No `additionalContext` is documented for it; stdout [becomes instructions for the summary](https://code.claude.com/docs/en/hooks#precompact-output) |
| PostCompact | Re-injects context | [code](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/post-compact.ts#L60-L65) | No. [No decision control](https://code.claude.com/docs/en/hooks#postcompact) and no documented context field |
| StopFailure, SessionEnd (the latter installer only) | Log why it ended | [reads `source`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/stop-failure.ts#L14) | No: they log `unknown`. Docs name the fields [`error`](https://code.claude.com/docs/en/hooks#stopfailure-input) and [`reason`](https://code.claude.com/docs/en/hooks#sessionend-input) |
| The rest | Append to the log | none | |

The last column is a comparison with the documentation, not a test run. Compaction is still covered,
because [SessionStart also matches `compact`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L59).

Nothing blocks a turn or a compaction until a commit exists.

**Why these messages.** The [`b929056` commit message](https://github.com/thatainomadlife/open-gcc/commit/b929056) lists the nudge ("reminds after 30 tool uses
without a gcc_commit (configurable)") and the PostCompact hook ("re-injects GCC context after context
compaction"). It gives no reason for 30. For the PreCompact line, the hook's comment gives the purpose,
["nudge agent to commit before compaction"](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/pre-compact.ts#L1-L3); for the per-prompt reminder no reason is given.

**Size limit.** The host caps hook context at
[10,000 characters](https://code.claude.com/docs/en/hooks); over that, it saves the text to a file and
shows a preview of up to 2,000 characters. The hook does not trim, and it appends the
[recent commits](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/hooks/session-start.ts#L54-L63) that `main.md` already contains. Long entries
could push the injection over the cap (inference; not run).

### 6.4 Workflow and crash behaviour

My summary of the hooks and tools:

```text
session start/resume/compact        hook -> inject main.md + 3 commits (clear: installer only)
each prompt                         hook -> "GCC active: branch=..."
each edit/shell call                hook -> row in logs; every 30th: nudge
milestone (agent's choice)          gcc_commit -> DB, re-render markdown
uncertain work (agent's choice)     gcc_branch -> state.db, _registry.md, branch folder
                                    gcc_commit on the branch
                                    gcc_merge  -> conclusion + a commit on main, re-render
new session                         same as session start; gcc_search for older work
no human approval step, no stop rule
```

The `clear` matcher exists only in [`install.sh`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/install.sh#L59); the manifest's
[`hooks.json`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/hooks/hooks.json#L5) has `startup|resume|compact`.

| Case (plugin) | What is read, and what makes it happen | What is lost |
|---|---|---|
| New session | SessionStart hook injects the menu, `main.md` and recent commits | Uncommitted reasoning. Event rows are not injected |
| Compaction | The same hook, matcher `compact`; no action by the agent | The same. The PreCompact request to commit does not work as written |
| Crash mid-work | Nothing special: the next SessionStart reads the database | Reasoning since the last commit. Finished writes survive a process crash, but SQLite's write-ahead log (WAL) mode with `synchronous=NORMAL` ([code](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/index.ts#L106-L111)) [can roll back a commit after power loss](https://sqlite.org/pragma.html#pragma_synchronous). A merge is several separate writes, so a crash inside it can leave the branch marked merged but still active (inference) |

### 6.5 The automatic version that was removed

The first release ran a small model from the `Stop` hook (after turns with edits) and from
`PreCompact`, only with an LLM provider configured and `autoExtract` on, with a 120 s cooldown, on the
last 30 non-system messages (text only, 1,000 characters each)
([`extractor.ts`](https://github.com/thatainomadlife/open-gcc/blob/69483d3895ddc137adafb8f208b112342f6e44a3/src/extractor.ts#L23-L38)):

```text
You are a milestone extraction assistant for a software project. Review this conversation and extract what was done. This runs after file edits — your job is to RECORD the work, not judge its importance. Every edit matters for project continuity.

Format your response as a structured milestone:
Title: <short title, 5-10 words>
What: <what was accomplished, 1-2 sentences>
Why: <why it matters, 1 sentence>
Files: <key files touched, comma-separated paths>
Next: <immediate next step, 1 sentence>

Rules:
- ALWAYS extract a milestone if files were edited (the system only calls you after edits)
- Be concise — each field should be one line
- Only respond with "Nothing to commit." if the conversation contains zero file edits
```

(Adapted: the source's `\` line continuations are joined.) The
[v2 commit message](https://github.com/thatainomadlife/open-gcc/commit/d47cf81d029b79780720b85af0ca94b67f0d5be4) says "Hooks inject context
and nudge — zero LLM calls". It records no quality problem, so the reason for removal is unknown. For the prompt's "ALWAYS extract"
wording, the only reason given is the prompt's own "Every edit matters for project continuity".

### 6.6 Other history, and unused settings

| Item | Source |
|---|---|
| SQLite's write-ahead mode (lets readers and one writer work together) had never been on, and `busy_timeout` was set after it. The project reports 9 lock errors with 20 concurrent writers before these two fixes and 0 after | [Changelog 3.1.0](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/CHANGELOG.md#L35-L37) |
| Concurrent appends to the Markdown log could lose entries during the truncation window of log rotation; moving to a database fixed it | [Changelog 3.0.0](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/CHANGELOG.md#L79) |
| The changelog's ["94-test concurrency regression"](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/CHANGELOG.md#L67) for this: the [200 appends run one after another in a loop](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/tests/db.test.ts#L158-L166), so it does not test concurrency | Test file |
| Some MCP clients send arrays as JSON strings; the server now accepts both | [Changelog 3.1.1](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/CHANGELOG.md#L10) |
| `logMaxLines` and `milestonesKept` are documented but not applied: the pruning function has no caller and the renderer uses constants | [config table](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/README.md#L194-L199), [`render.ts`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/render.ts#L13-L15) |

## 7. Results

### 7.1 Main comparison

**What was tested.** The same six models ran as five agents (SWE-Agent on coding only): ReAct (keeps full history), SWE-Agent,
Summary Agent (summarises when full), Folding Agent (summarises periodically) and GCC, which is
[built on top of SWE-Agent](https://arxiv.org/pdf/2508.00031v3#page=5) for coding. SWE-bench Verified
asks for a patch that fixes a real GitHub issue (500 tasks). BrowseComp-Plus asks hard web-research
questions with `search` and `open_page` tools. Score: share solved on the first try (Pass@1).

[Table 1](https://arxiv.org/pdf/2508.00031v3#page=6), coding:

| Model | SWE-Agent | Best baseline | GCC | Gain over best (mine) | Tool calls: best → GCC |
|---|---|---|---|---|---|
| GPT-5 | 65.0 | 74.6 Folding | 79.0 | 4.4 | 95.3 → 101.5 |
| GPT-4.1 | 39.6 | 62.6 Folding | 64.4 | 1.8 | 88.4 → 98.7 |
| DeepSeek-V3.1 | 42.0 | 62.6 Summary | 66.2 | 3.6 | 55.6 → 118.2 |
| GLM-4.5-Air | 54.2 | 59.6 Folding | 63.4 | 3.8 | 92.9 → 112.5 |
| Qwen3-235B-A22B | 40.6 | 40.6 SWE-Agent | 47.8 | 7.2 | 60.6 → 95.4 |
| Claude 4 Sonnet | 66.6 | 74.0 Folding | 80.2 | 6.2 | 84.1 → 110.7 |

On BrowseComp-Plus the gains over the best baseline are 1.9 to 6.6 points, always over Folding
(for example GPT-5: 81.5 → 83.4).

**Does it isolate GCC?** Partly. The paper says all agents used
[the same models, tools and protocol](https://arxiv.org/pdf/2508.00031v3#page=5), which in my judgement
is the right design. But:

- GCC uses more tool calls in every row, with no cap on calls reported. Part of the gain may come from
  working longer. The paper reads the extra calls as a
  [benefit of GCC](https://arxiv.org/pdf/2508.00031v3#page=6) and does not separate the two.
- The abstract's "over 13%" matches Claude against SWE-Agent (80.2 − 66.6). The
  [introduction's "over 24%"](https://arxiv.org/pdf/2508.00031v3#page=2) for GPT-4.1 and DeepSeek is
  also against SWE-Agent, the weakest baseline for both.
- No repeated runs, seeds, variance or significance test is reported. No prompts are given.

### 7.2 Ablation

An ablation switches parts of a system on or off to see what each adds.

**What was tested.** Claude 4 Sonnet on SWE-bench Verified, adding parts one group at a time
([Table 3](https://arxiv.org/pdf/2508.00031v3#page=8)):

| Setup | Resolved |
|---|---|
| No structured memory | 67.2 |
| + `main.md` and COMMIT | 69.1 |
| + `log.md` and CONTEXT | 75.3 |
| + `metadata.yaml` | 77.8 |
| + BRANCH and MERGE | 80.2 |

**Limits.** Parts are only added in one order, never removed one at a time, so the 6.2 points credited
to logs plus retrieval and the 2.4 points for branching may depend on that order. One model, no
repeats. The starting point, 67.2, matches no Claude score
on SWE-bench in Table 1 (68.2 ReAct, 66.6 SWE-Agent). It does equal Claude's ReAct score on
BrowseComp-Plus, the other benchmark.

### 7.3 Numbers that do not add up

| Problem | Evidence |
|---|---|
| Context window is given as [32,768 tokens](https://arxiv.org/pdf/2508.00031v3#page=5) for all models; Table 1 and the baselines text say 327K | [Table 1](https://arxiv.org/pdf/2508.00031v3#page=6). Figure 3 plots context lengths that stay near or below 32K |
| BrowseComp-Plus is labelled N=150 while the text says all instances were used; the dataset has [830 queries](https://arxiv.org/pdf/2508.06600v1#page=6) | My check: 14 of the 24 scores cannot be any whole number out of 150, even allowing truncation |
| Ablation values 69.1 and 75.3 are not possible as a single run of 500 tasks (345.5 and 376.5 tasks) | My arithmetic |
| Table 1's bracketed gains do not all equal GCC minus the next best (beyond 0.1-point rounding): DeepSeek shows +4.6, which is the gain over Folding (over the next best, Summary, it is 3.6); Qwen shows +6.3 (it is 7.2 over the next best) | [Table 1](https://arxiv.org/pdf/2508.00031v3#page=6) |

### 7.4 SWE-bench Lite table

The paper compares GCC on 300 tasks with 26 published systems that use different models and tools. It
says this is [not a controlled ablation](https://arxiv.org/pdf/2508.00031v3#page=7).

**Main result:** GCC with Claude 3.5 Sonnet ranks first of the listed systems,
[48.0% against 43.0% for the next](https://arxiv.org/pdf/2508.00031v3#page=7) (CodeStory Aide, which mixes
GPT-4o and Claude 3.5 Sonnet). That is 144 against 129 of 300 tasks. It compares whole systems, so it
does not show what the memory design alone adds.

| Row | [v1](https://arxiv.org/pdf/2508.00031v1#page=6) | [v3](https://arxiv.org/pdf/2508.00031v3#page=7) |
|---|---|---|
| GCC, Claude 3.5 Sonnet: resolved | 144/300 (48.0%) | 144/300 (48.0%) |
| Same row: average cost, tokens | $2.77, 569,468 | $1.21, 468,549 |
| GCC, GPT-4o | absent | 138/300 (46.0%) |
| GCC, GPT-3.5 | absent | 90/300 (30.0%) |

Cost and token figures changed while the solved count and all three location scores stayed the same,
with no note. The same table has the retrieval-only (RAG) baseline with GPT-3.5 solving 1/300,
against 90/300 for GCC with GPT-3.5. The paper does not explain either.

### 7.5 v1's self-replication study (removed later)

A Claude Code agent was asked to build a new coding CLI from scratch, with and without GCC, and each
result was scored on SWE-bench. [Original 72.7%, rebuilt without GCC 11.7%, with GCC
40.7%](https://arxiv.org/pdf/2508.00031v1#page=7). No task count, run count or protocol is given. In
the same study the agent used BRANCH to try a retrieval-based memory and abandoned it as slower and
less successful than the summary memory. That is an anecdote with no numbers. v2 and v3 drop the study
and give no reason.

## 8. GCC compared with git commits, git notes and a progress file

| | Git commit message | `git notes` | Plain progress file | GCC (paper) |
|---|---|---|---|---|
| Unit | One code change | Annotation on a commit | Free-form entry | Milestone with rolling summary |
| Rejected ideas | In the body, if written; needs a commit | Can be added later | Yes | Branch record and merge note |
| Raw trace | No | No | No | `log.md` |
| Travels with `git push` | Yes | Not by default: [`push.default=simple` pushes the current branch](https://git-scm.com/docs/git-push), so name the notes refs. A plain clone does not fetch them either (my test) | Yes, if tracked | Folder can be tracked; paper does not say |
| Survives rebase/amend | Message yes | Copied only if [`notes.rewriteRef` is set; it has no default](https://git-scm.com/docs/git-notes). Not copied on cherry-pick | Yes | Hashes change; effect not discussed |

In my judgement the closest published alternative is Anthropic's
[long-running agent harness](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents):
a `claude-progress.txt` file, git commits, and a feature list. Each session starts by reading them and
running a basic test, and ends with a commit and a progress update. It adds two things GCC lacks: a
**check of the real state on resume**, and a pass/fail list kept in JSON because "the model is less
likely to inappropriately change or overwrite JSON files compared to Markdown files". It is an
engineering report without a controlled measurement. I found no comparison with GCC (two web searches
on 2026-12-25; that does not show none exists).

My inference: GCC adds over commits plus a progress file mainly (a) fixed fields, (b) a place for
abandoned attempts and (c) read levels. The evidence does not show that the folder or the git-like
verbs matter.

## 9. Weak spots

- **Git branches and memory branches are separate things.** The paper does not say whether BRANCH
  creates a git branch, so abandoned code may stay in the working tree. The skill uses real worktrees.
  The plugin creates database rows only and leaves code untouched.
- **Nothing gets corrected.** I found no way in any of the three to mark an old entry wrong or replaced.
  The plugin has a [`commit_links` table with `supersedes`](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/schema.ts#L81) that no tool
  writes.
- **No prompt-injection defence.** I found none: neither the paper nor either implementation marks
  stored text as untrusted when it returns it to the agent.
- **Parallel agents.** The paper describes handover and branches, not two agents writing the folder at
  once, and no locking. The plugin has WAL and a 5 s busy timeout, but reads the next commit ID
  [before its transaction starts](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/index.ts#L225-L233), so two simultaneous commits could collide on the unique ID and one
  fail (inference). The
  skill isolates code by worktree, but `.GCC/` stays untracked unless someone adds it (`git add -u` never
  does), and the skill's own repository [ignores it](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/.gitignore) with the comment that it should not be
  committed. An untracked folder does not appear in a new worktree, so the branch would not see the
  memory (inference).

## 10. Candidates for CEK

CEK files were checked at `2b52e32`. None of these adopts GCC as a whole.

| # | Change | CEK today | Cost | Evidence |
|---|---|---|---|---|
| 1 | In a learning entry, require a pointer to proof (commit hash or file) and a line for the rejected alternative and why | `plugins/reflexion/skills/memorize/SKILL.md` L64 already requires evidence before memorizing. The entry template (L189-L209) has Context, Pattern, Avoid, Confidence, and `Source` as "reflection/critique/experience date": no hash or file | A few lines | [Skill's hash + intent + note](https://github.com/faugustdev/git-context-controller/blob/80b7fa5627a200bea2487a95b3d3387a618d5083/SKILL.md#L81). Design argument only |
| 2 | In the planned continuous-learning plugin, re-inject learned or in-progress state with a `SessionStart` hook matching `compact`, not `PreCompact`/`PostCompact` messages | The one plugin `hooks.json` (`plugins/reflexion/hooks/`) registers `Stop` and `UserPromptSubmit`; `plugins/mcp/skills/setup-codemap-cli/SKILL.md` writes a `SessionStart` hook without a matcher into the user's or project's settings file. `plugins/customaize-agent/skills/create-hook/SKILL.md` L463-L490 already documents the `compact` matcher | One small hook | [Hook docs](https://code.claude.com/docs/en/hooks); plugin's failure in 6.3 |
| 3 | In the planned continuous-learning plugin, do not depend on the agent remembering to save. Trigger from a hook (counter or `Stop`) | `plugins/reflexion/hooks/src/onStopHandler.ts` already blocks `Stop` to run reflection when the prompt contains the word "reflect" (needs `bun`); `memorize` is manual | Medium | Neither implementation here enforces saving. I found no measurement of which trigger works best |
| 4 | Fix the git-notes rewrite advice: add `notes.rewriteRef`, naming every namespace to keep (next paragraph) | `plugins/git/skills/git-notes/SKILL.md` L61-L66 and L337-L344 set `notes.rewrite.rebase`/`amend` and `rewriteMode`, never `rewriteRef`. L73 and L85 repeat the same fix, and the sample `.gitconfig` (L349-L361) has no `rewriteRef` either. The skill's examples use `reviews` (L45), `testing` (L385) and `audit` refs | A few lines | [git-notes docs](https://git-scm.com/docs/git-notes); my test below |
| 5 | If the planned continuous-learning plugin keeps shared state, key the current task or branch by session or worktree, never one value per project | No such state yet | Design rule | [Single-row active branch](https://github.com/thatainomadlife/open-gcc/blob/6dda4f7c5233c0d6b633704f3549e9536e33910d/src/db/schema.ts#L46-L49) |
| 6 | Do not add BRANCH/MERGE memory commands to any plugin, the planned one included | n/a | none | 2.4 points in one order-dependent ablation on one model |

**Item 4 in detail.** [git-notes docs](https://git-scm.com/docs/git-notes):
`notes.rewrite.<command>` "Defaults to true", and `notes.rewriteRef` "Does not have a default value; you
must configure this variable to enable note rewriting". So CEK's two settings change nothing alone
(`concatenate` is also the default). `refs/notes/commits` alone would not cover CEK's `--ref` namespaces.

```bash
git config --add notes.rewriteRef refs/notes/commits
git config --add notes.rewriteRef refs/notes/audit   # one line per ref to keep
# or every namespace: git config notes.rewriteRef 'refs/notes/*'
```

My test with git 2.56.1 in throwaway repositories, notes on `commits`, `reviews` and `testing`:

| Configuration | Kept after rebase and after amend |
|---|---|
| Nothing set, or CEK's current three settings | none |
| `rewriteRef refs/notes/commits` | `commits` only |
| `rewriteRef 'refs/notes/*'` | all three |

`git cherry-pick` did not copy a note even with the glob; the setting covers amend and rebase only. Be
careful with the glob (my inference): "APPROVED" or "Tests passed" would move to a rewritten commit whose
content nobody reviewed or tested. Keep such refs out, or redo them after a rewrite.

The skill's "Notes not on remote" fix (L74) pushes `refs/notes/commits` only. For its namespaces use
`git push origin 'refs/notes/*'`, and fetch them explicitly too (both shown in its command reference).

CEK already resumes work from a progress record:
`plugins/sdd/skills/implement-task/SKILL.md` L78-L85 reads `[DONE]` and `[REVIEWED]` markers in the
task file on `--continue`.

## 11. What I could not verify

- The experiment code, prompts and run logs. Whether any result reproduces.
- The contents of `theworldofagents/GCC` at any time other than the one archived snapshot.
- Whether the repository linked in v3 was chosen by the authors knowing it is a third-party skill,
  and whether its author agreed.
- Runtime behaviour of either implementation. Statements about bugs come from reading code and
  documentation.
- Figure 1's BrowseComp-Plus Claude label (+8.5%) against Table 1: no baseline row gives that exact
  difference or ratio; I read the bars by eye.
- Why the plugin dropped automatic extraction.
- Whether anyone reproduced the paper independently. One web search found no replication; that is not
  proof there is none.
- The `.gcc` manifest route, the cleanup name bug and the commit ID collision were not run as shipped.
- The plugin's concurrency numbers; the stress test is not in the repository.

## 12. Checks run on this report

Run on 2026-12-25.

| Check | Count | Failed |
|---|---|---|
| Links to files in the two cloned repositories (path and line range exist) | 116 | 0 |
| Other unique links, fetched | 36 | 0 |
| Quotes and quoted blocks found by the triage script | 70 inline and block quotes | 15 not found word for word in a linked file; each opened by hand |

The unfound ones are this report's own diagrams, commands and readings in quotation marks, quotes from
pages outside the clones (confirmed on the fetched page or in the paper text), and blocks labelled as
adapted. None is an invented quote. Online line anchors of GitHub links were not opened one by one.
