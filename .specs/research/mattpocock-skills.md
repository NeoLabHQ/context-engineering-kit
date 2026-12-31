# mattpocock/skills: what CEK can take from it

| | |
| --- | --- |
| Repo | [mattpocock/skills](https://github.com/mattpocock/skills), MIT, single author |
| Commit | `688f28b1fffc493a91d0d92f4a41ec1a8a853194` (`main`, 2026-12-23, 622 commits since 2026-02-03) |
| Report date | 2026-12-24 |
| Read in full | Every `SKILL.md` and its reference files, all 28 docs pages, `.agents/`, `.out-of-scope/`, `SCOPE.md`, all 52 pending changesets, `CHANGELOG.md`, scripts, workflows and issue forms. Full line history of `to-spec`, `implement`, `implement-spec`, `grilling`, `retro` and `ea`, plus the deleted planning skills |
| Read in part | The commit list for everything else. 25 unmerged branches. 26 issue or PR threads on GitHub, some only in part, where the clone could not answer a question |
| Not read | The other unmerged branches, most issues, `package-lock.json`. Issue #335 returned 404 on 2026-12-24, so its numbers are second-hand and marked where used. Nothing from the repo was run |

**Status labels.** *Shipped*: in the plugin manifest. *In progress*: on `main`, deliberately kept out of the plugin. *Unmerged*: only on a branch. *Removed*: deleted.
Version 1.3.2 dates from 2026-10-29 and 52 changesets are waiting on top of it, so an installed copy can be older than the text quoted here.

In each finding, the repo's position comes first, then **Evidence**, then **My reading**. CEK references are paths in this repository. Most numbers are accounts by single users. Where a source leaves out the model, the harness or the setup, the text says so.

## 1. Most valuable findings

1. **The split is sized by context window, not by PR, and the spec is frozen.** Two parts of the recollection in the brief do not hold: nothing updates the spec during development, and tasks never had a token or time estimate. [4.1](#41-the-planning-flow-end-to-end)
2. **Decide early, design late.** Decisions are settled up front in an interview. File paths, code structure and test details are left to the session that builds each ticket. CEK does the opposite, and the two can be combined. [4.2](#42-compared-with-cek-sdd)
3. **A lesson should become a failing check, then a reviewer rule, and only last a line in `CLAUDE.md`.** `retro` classifies each lesson before writing anything. CEK's judge and `memorize` have no such route. [4.3](#43-learning-from-sessions)
4. **Learning triggers were cut back three times**, from "every user message" to "only after friction, as an offer", with retros on a one-in-five sample. The author gives no data for these rates. [4.3](#43-learning-from-sessions)
5. **A summary next to a pointer stops the agent from opening the file.** Fixed three times in three skills by deleting the summary or ordering the read. [4.5](#45-writing-prompts)
6. **An agent that can write its own exemption may use it.** Users report that `wayfinder` agents wrote "this map carries execution" into their notes and obeyed it in later sessions. [4.4](#44-orchestration)
7. **Nested skills often do not fire.** `/implement` told the agent to use `/tdd`, but one user found no `/tdd` call in any of their 17 runs. The author changed the wording to "Call the Skill tool with ...". I found no measurement since. [4.6](#46-invocation-control)
8. **Recording decisions made during the build is an open trial**, with a precise list of what counts as a decision. It is the best source for the behaviour the maintainer remembered. [4.1](#41-the-planning-flow-end-to-end)
9. **Rejected ideas get a file each**, matched by concept when a new request arrives. [4.8](#48-running-the-repo)
10. **Two review axes that are never blended.** CEK averages the same two axes into one score, which can hide a weak one. [4.4](#44-orchestration)

## 2. How the pieces connect

```text
 on-ramps                     main flow (one unbroken context window)            build
 --------                     ---------------------------------------            -----
 triage ----------------------------------------------------------------------> implement (one ticket,
 (others' issues)                                                                 clear, next ticket)
 wayfinder --(map cleared)--> to-spec                                               |  or
 (too big for one session)       ^                                               implement-spec
                                 |                                               (all tickets, parallel)
 idea --> grill-with-docs -------+--> to-tickets --(human approves split)-->        |
             |      ^                                                            code-review --> pr --> retro
             v      |
          prototype (via handoff, own directory, kept on a side branch)

 underneath: grilling (interview), domain-modeling (glossary, ADRs), codebase-design (module vocabulary), tdd
```

The router skill describes this same shape: a main flow, on-ramps, standalones and a vocabulary layer ([ask-matt](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/SKILL.md#L13-L34)).

## 3. Map of the repo

### Shipped skills (27)

"User" means only a typed command can start it. "Model" means the agent can also start it.

| Skill | Started by | What it does | What it leaves behind |
| --- | --- | --- | --- |
| [ask-matt](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/SKILL.md#L3) | User | Routes to a skill or flow, orders the five context options | Nothing |
| [setup-matt-pocock-skills](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/setup-matt-pocock-skills/SKILL.md#L3) | User | Asks which tracker, labels and doc layout the repo uses | `docs/agents/*.md`, a pointer block in `CLAUDE.md` or `AGENTS.md` |
| [grill-with-docs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/grill-with-docs/SKILL.md#L3) | User | One line: runs `grilling` and `domain-modeling` | `GLOSSARY.md`, `docs/adr/` |
| [grill-me](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grill-me/SKILL.md#L3) | User | One line: runs `grilling` | Nothing |
| [grilling](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L3) | Model | Interview in rounds | Nothing |
| [domain-modeling](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/SKILL.md#L3) | Model | Sharpens terms, records rare decisions | `GLOSSARY.md`, ADRs |
| [wayfinder](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L3) | User | Plans work too big for one session as decision tickets | A map issue with child tickets |
| [to-spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-spec/SKILL.md#L3) | User | Turns the conversation into a spec, no interview | One issue, or `.scratch/<feature>/spec.md` |
| [to-tickets](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L3) | User | Slices a spec into tickets with blocking edges | One issue or file per ticket |
| [implement](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement/SKILL.md#L3) | User | Builds one ticket in this session | Commits on the current branch |
| [implement-spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement-spec/SKILL.md#L3) | User | Builds all tickets with parallel subagents | One integration branch, optional draft PR |
| [tdd](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/tdd/SKILL.md#L3) | Model | Rules for red-green and good tests | Tests |
| [code-review](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/code-review/SKILL.md#L3) | Model | Standards and Spec reviewers in parallel | Two reports in the conversation |
| [pr](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/pr/SKILL.md#L3) | Model | Shape of a PR body | PR body |
| [retro](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/retro/SKILL.md#L3) | User | Finds environment fixes in a session | A list of candidates |
| [triage](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/SKILL.md#L3) | User | State machine for incoming issues and PRs | Labels, agent briefs, `.out-of-scope/*.md` |
| [diagnosing-bugs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L3) | Model | Six gated debugging phases | Regression test |
| [prototype](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/prototype/SKILL.md#L3) | Model | Throwaway code that answers one question | `prototype/<name>` branch |
| [research](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/research/SKILL.md#L3) | Model | Background agent, primary sources only | One cited Markdown file |
| [codebase-design](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/codebase-design/SKILL.md#L3) | Model | Deep-module vocabulary | Nothing |
| [improve-codebase-architecture](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/improve-codebase-architecture/SKILL.md#L3) | User | Finds refactoring candidates in recently changed code | HTML report in the temp directory |
| [wizard](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wizard/SKILL.md#L3) | Model | Bash script for steps only a human can do | The script, `.env`, CI secrets |
| [handoff](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/handoff/SKILL.md#L3) | User | Dated summary for another session | File in the temp directory |
| [to-questionnaire](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/to-questionnaire/SKILL.md#L3) | User | Questions for someone who is not in the room | `to-questionnaire-<slug>.md` |
| [wait-what](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/wait-what/SKILL.md#L3) | User | Re-explains the last message | Nothing |
| [teach](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/teach/SKILL.md#L3) | User | Multi-session course in a directory | Mission, resources, lessons, learning records |
| [writing-for-agents](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L3) | Model | Reference for writing prompts and steering files | Nothing |

### Not shipped

| Skill | Status | What it does |
| --- | --- | --- |
| [ea](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L3) (was `chief-of-staff`) | In progress | Delegates all work, keeps a dated wiki as memory |
| [software-factory](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/SKILL.md#L3) | In progress | Vocabulary, example tasks and vendor surveys for unattended agent pipelines |
| [perfect-docs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/perfect-docs/SKILL.md#L3) | In progress | Target state for a library's docs, with five CI checks |
| [setup-ts-deep-modules](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/setup-ts-deep-modules/SKILL.md#L3) | In progress | Enforces module boundaries with dependency-cruiser |
| [loop-me](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/loop-me/SKILL.md#L3) | In progress, [removal on a branch](https://github.com/mattpocock/skills/commit/e5c38ab73ad4750eb04571313e523ed3fac35124) | Interviews the user into specs for recurring workflows |
| [claude-handoff](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/claude-handoff/SKILL.md#L3) | In progress | Starts a background Claude session from a summary |
| [writing-fragments](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-fragments/SKILL.md#L3), [writing-shape](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-shape/SKILL.md#L3), [writing-beats](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-beats/SKILL.md#L3) | In progress | Collect raw material, then build an article from it |
| `decision-review`, `constrain`, `animatic` | Unmerged | Review recorded decisions; fence an API with lint rules; narrated PR videos |
| [git-guardrails, migrate-to-shoehorn, scaffold-exercises](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/misc/README.md#L1-L7) | `misc/`, frozen | Kept, not maintained |
| `deprecated/` | [Empty](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/deprecated/README.md#L1-L3) | Retired skills are deleted, and the changeset names the replacement |

There are no agent definition files and no hooks active in the plugin. All subagents are described in prose inside skills. The one hook lives in a [frozen skill](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/misc/git-guardrails-claude-code/SKILL.md#L6-L18).

## 4. Findings in depth

### 4.1 The planning flow, end to end

#### What happens at each stage

| Stage | Artifact and place | Human gate |
| --- | --- | --- |
| `setup` (once) | `docs/agents/issue-tracker.md`: GitHub, GitLab, local files or prose for anything else | [Confirms the draft before writing](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/setup-matt-pocock-skills/SKILL.md#L65-L72) |
| `grill-with-docs` | Terms go to `GLOSSARY.md`. Rare decisions go to ADRs. [Everything else stays in the conversation](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/grill-with-docs.md#L33-L39) | Every decision, then a [final confirmation](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L30) |
| `to-spec` | One issue, or [`.scratch/<feature>/spec.md`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/setup-matt-pocock-skills/issue-tracker-local.md#L7-L11) | [Only the test seams](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-spec/SKILL.md#L15-L19). The spec is then published without an approval step |
| `to-tickets` | One issue or file per ticket, blockers first | [The breakdown](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L42-L56): title, blockers, what it delivers. Repeats until approved |
| `implement` | Commits on the current branch | None during the run. The human clears context between tickets |
| `implement-spec` | One integration branch, one worktree per ticket | None until the end |
| `code-review`, `pr`, `retro` | Two reports, a PR body, a candidate list | The human picks what to act on |

Grilling, spec and tickets stay in [one unbroken context window](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/SKILL.md#L38-L40), so the spec and tickets are written from the full reasoning. Each ticket then starts fresh from the ticket and its spec. The spec is optional: it is only worth writing when [the build spans several sessions](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-spec.md#L11-L18).

How tickets are cut:

> - Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
> - A completed slice is demoable or verifiable on its own
> - Each slice is sized to fit in a single fresh context window
> - Any prefactoring should be done first

[to-tickets, vertical-slice rules](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L31-L34)

**Order** comes from blocking edges. Any ticket whose blockers are done is on the "frontier" and can start. On GitHub these are [native dependency links](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md#L10-L12), so the board itself shows what is startable.

**One named exception.** A mechanical change that touches the whole codebase cannot be sliced vertically, so it becomes [expand, migrate in batches, contract](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L40), with CI green between batches because the old form still exists.

**Tickets avoid file paths and code** because ["they go stale fast"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L105). The exception is a snippet from a prototype that states a decision more exactly than prose.

#### Checking the maintainer's description

| Claim | Verdict | What the source says |
| --- | --- | --- |
| Splits a big task into pieces of about one PR | **Partly** | The unit is one fresh context window. I found no PR-sized wording in any version of the planning skills, on any branch. `implement` [commits to the current branch](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement/SKILL.md#L15) and opens no PR. `implement-spec` opens [at most one draft PR for the whole spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement-spec/SKILL.md#L27). One PR per ticket appears only in the in-progress [software-factory](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/EXAMPLE-TASKS.md#L14-L17) |
| Works in parts instead of one big research up front | **Mostly** | True for code design and reading. Not true for decisions: the interview ends only when [every branch is visited](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L30), and all tickets are written before the first is built |
| Creates a brief, then splits it into tasks | **Holds, other name** | The document is a "spec", [called a PRD until 2026-07-02](https://github.com/mattpocock/skills/commit/386d4ff719a7c420ad1454232d0436b01f1b8c17). "Agent brief" is a different thing: [triage's comment on someone else's issue](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/AGENT-BRIEF.md#L1-L5) |
| The spec is updated during development with decisions | **Does not hold** | See below |
| Tasks get an up-front token or time estimate | **Does not hold, and never did** | See below |
| Needs less attention for spec review | **Holds, but the attention moves** | The docs say the spec is [mostly for the agent](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-spec.md#L50-L51) and to read only the seams and out-of-scope sections. The effort goes into the interview: the docs call [forty-six questions in four rounds](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/grill-me.md#L48-L49) ordinary. That figure has no source beyond ["user questions across X, Discord and YouTube"](https://github.com/mattpocock/skills/commit/a3065f1b7b4476b382fc32fdba59fc8f3e7033db) |

**The spec is a snapshot.** `to-tickets` says ["Do NOT close or modify any parent issue"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L67), and the docs are blunt:

> Nothing keeps it in sync. In practice it is a snapshot of what you knew at that moment, and it goes out of date the first time implementation teaches you something. Treat it as disposable after the work ships. Your `GLOSSARY.md` and ADRs are the files meant to last.

[docs/to-spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-spec.md#L54)

A proposal for `/implement` to keep a file of deviations and open questions was [closed as not planned](https://github.com/mattpocock/skills/issues/1134) because no failed run was attached. Two things may explain the recollection. `wayfinder` does update a shared ["Decisions so far"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L118-L126) list, but during planning. And an [open draft PR](https://github.com/mattpocock/skills/pull/1622) from 2026-12-17 records decisions made while building, in a separate store.

**There are only size limits, never estimates.** They are one context window per ticket, [one 100K-token session per wayfinder ticket](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L57), and a "smart zone" of [about 150k tokens](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/SKILL.md#L40). These are the author's working figures, with no measurement behind them. The second [moved from about 120k to 150k](https://github.com/mattpocock/skills/commit/fa1e3227fbd466668fa3dbdbc8f867d3da9a799e) without a stated reason, and one user argues the first is [out of date](https://github.com/mattpocock/skills/issues/1062). The one time estimate that shipped, minutes in the `wizard` script, was removed with this reason:

> The number was invented at authoring time and never true, so it is gone.

[commit c0fd1e9](https://github.com/mattpocock/skills/commit/c0fd1e973e040347d424e09934099f1bd6c2dee0)

A request to publish token counts per skill was also [declined](https://github.com/mattpocock/skills/issues/808). An unmerged skill keeps an estimate because a script computes it: `animatic` predicts a video's run time from a [measured speaking rate](https://github.com/mattpocock/skills/commit/3ff2027eb45617202690ff6c1864e6524408c027) and [stops the build when it is over the target by more than 10%](https://github.com/mattpocock/skills/blob/a56d12fd6e24d8fe0488afc26dde68b9532851ba/skills/in-progress/animatic/SKILL.md#L70).

#### How the flow changed

| Date | Change |
| --- | --- |
| 2026-02 | [write-a-prd](https://github.com/mattpocock/skills/commit/985d8fce764dae479e7b77b632429abe38891ee8) interviews and writes in one skill. [prd-to-issues](https://github.com/mattpocock/skills/commit/8e51ff765eb242b65324e9b770526cc53e9db767) says "Prefer many thin slices over few thick ones" |
| 2026-04-17 | The interview moves out. [The PRD skill only synthesises](https://github.com/mattpocock/skills/commit/aaf3050857a8d00c710c382c87a29b81341370aa) |
| 2026-06-03 | ["Many thin slices"](https://github.com/mattpocock/skills/commit/788b5c382b769155afcbac0d8402c3b56eae02fd) and the per-slice human/agent label are dropped, prefactoring is added |
| 2026-07-01 | The [context-window size rule](https://github.com/mattpocock/skills/commit/93f73198e3588c1844733b67feaffa5b58812ff3) arrives with `to-plan`, a sequential variant |
| 2026-07-02 | [Merged a day later](https://github.com/mattpocock/skills/commit/386d4ff719a7c420ad1454232d0436b01f1b8c17): one `to-tickets`, with edges instead of separate sequential and parallel skills |
| 2026-08-21 | [implement-spec](https://github.com/mattpocock/skills/commit/84b5ee5afd738b6a3484e62509b84b3b573c5be3) appears, promoted to shipped on 2026-09-24 |
| 2026-12-04 | `implement` [fetches the spec along with the ticket](https://github.com/mattpocock/skills/commit/f56ededbf47d58775d2f18985744a6b0b7b06cb9), so that it sees the test seams agreed there |

#### The decisions trial (unmerged)

On the [`decisions-trial`](https://github.com/mattpocock/skills/pull/1622) branch, `implement` gains one sentence:

> When the spec leaves a choice open, make the call, **record** it in the decision store and carry on: review comes later.

[implement on decisions-trial](https://github.com/mattpocock/skills/blob/b894a1e980b481d8906ae33bbcbd886574a179c3/skills/engineering/implement/SKILL.md#L15)

What makes it usable is the trigger list, which defines when something counts as a decision:

> - you pick an option the spec or ticket left open;
> - a human corrects or overrides you;
> - a reviewer and the author disagree, including "accepted risk" and "fix it later";
> - a failed check changes the spec or the approach;
> - something is removed, or an earlier decision reversed;
> - the choice is a one-way door.

[decisions.md on decisions-trial](https://github.com/mattpocock/skills/blob/b894a1e980b481d8906ae33bbcbd886574a179c3/skills/engineering/setup-matt-pocock-skills/decisions.md#L17-L22)

The record itself:

```md
**Decision:** <what was chosen, in the decider's words where there are any>
**Rejected:** <each alternative, and why it lost>
**Door:** <one-way or two-way>. **Blast radius:** <one word: what breaks if it's wrong>
**Decided by:** <@human, or "agent (<skill>)"> on <date>, at `<repo>@<short sha>`
**Implemented in:** <PR, once there is one>
**Reviewed by:** <@human on <date>, one per review, or "nobody yet">
**Supersedes:** <#n, if any>
```

[decision template](https://github.com/mattpocock/skills/blob/b894a1e980b481d8906ae33bbcbd886574a179c3/skills/engineering/setup-matt-pocock-skills/decisions.md#L26-L34)

The bar is that the choice is [visible from outside the module](https://github.com/mattpocock/skills/blob/b894a1e980b481d8906ae33bbcbd886574a179c3/skills/engineering/setup-matt-pocock-skills/decisions.md#L15). A review policy file says which decisions block a merge.

**Evidence:** none yet. The PR says "Not yet used for real: that's what the trial is for."

**Known leak this addresses.** In [#341](https://github.com/mattpocock/skills/issues/341) the reporter and at least four other users say that precise answers were softened or dropped on the way from interview to spec to ticket. One of the cases has counts: an interview settled 10 questions, the user turned it into two issues, and a later `triage` run [asked four of them again](https://github.com/mattpocock/skills/issues/341#issuecomment-6032837320). Neither [ticket template](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-tickets/SKILL.md#L69-L103) has a field for test seams or out-of-scope items ([#1078](https://github.com/mattpocock/skills/issues/1078)).
**Limits:** these are complaints from people who had the problem, so they show that it happens, not how often. None names the model or harness. No report shows that a decision record fixes it.

### 4.2 Compared with CEK `sdd`

| | mattpocock/skills | CEK `sdd` |
| --- | --- | --- |
| Input | A long interview | One prompt, with assumptions filled in (`plugins/sdd/README.md:157`) |
| Up front | Decisions, seams, ticket list | Research, codebase impact, criteria, architecture, steps, each with a judge |
| Detail level | Behaviour only, no paths | File path per component and `path/file.ext:line` reuse pointers (`plugins/sdd/agents/software-architect.md:293-297`, `:338`) |
| Unit of work | Ticket: one context window | Step: one agent. Phase: "a commit in that PR" (`plugins/sdd/agents/tech-lead.md:430`) |
| Size rule | Context window | Small, Medium or Large by files and hours, kept in the scratchpad (`tech-lead.md:497-509`, `:835-845`) |
| Review | One review at the end, or per ticket | One reviewer per phase, with retries |
| Decision during the build | Unrecorded in shipped skills | Developer notes deviations in the sub-task file (`plugins/sdd/agents/developer.md:415`), though `:2220` also says deviations mean rejection. The final report has no section for them |

**Late design: strengths**

- Ticket 5 is designed against the code that tickets 1 to 4 really produced.
- There is less to review, and a change of direction only costs [the unfinished tickets](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-spec.md#L38-L39).

**Late design: weaknesses**

- Every ticket explores the codebase again. The docs answer a user whose ticket used 150k tokens by saying that [more than 100k is normal for a non-trivial ticket](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/implement.md#L67-L69). They name no model, project or source, and I could not find the original report. How much of that is repeated exploration is not stated either.
- Parallel builders can name the same thing differently. In one user's build, a web ticket and a mobile ticket ran at the same time, and both needed the text "Blocked on {date}" in a shared message file. One agent named it `blockedSince`, the other `blockedOn`, and the user [resolved the conflict by hand](https://github.com/mattpocock/skills/issues/988). This is one case, with no model or harness stated.
- Acceptance criteria can be weaker. The docs admit that some [passed before any work was done](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-tickets.md#L76-L77), without a count or an example. That CEK's criteria hold up better is my inference.

**Full planning: strengths**

- Unattended runs, shared interfaces, and catching a missing requirement before any code exists.

**Full planning: weaknesses**

- Paths and line pointers age while earlier work lands, and the human must review a large document to steer it.

**My reading.** These are not alternatives. They work at different levels. CEK's README already recommends splitting complex work into separate dependent tasks (`plugins/sdd/README.md:161`), but the user must do that by hand, and I found no step that orders tasks by `depends_on`. I would **split early and plan late**: slice into draft tasks once, then run `/plan-task` on each task only when it is picked up, so its file paths are fresh. Neither project has tested this. The cost is one planning run per task, and less warning when two tasks need the same interface.

### 4.3 Learning from sessions

#### `retro` changes the environment, not the memory (shipped)

`retro` reads a session, by default the current one, and proposes fixes to the agent's surroundings. The rule that matters:

> Classify the violation first: a **mechanical** one (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check, full stop: [...] Default to building the check over writing the rule. Reserve `CODING_STANDARDS.md` for genuine **judgement calls**

[retro, coding standards](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/retro/SKILL.md#L19)

Where each lesson goes:

| What went wrong | Destination |
| --- | --- |
| Slow to find a file or fact | A navigation pointer in a file the agent already reads |
| A mistake a tool could catch | Lint rule, type, test, hook or CI job. If the check exists but is unwired, [that is the finding](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/retro/SKILL.md#L18) |
| A judgement call the reviewer missed | `CODING_STANDARDS.md`, read only by the reviewer |
| Large `AGENTS.md` | Move steering out into standards or checks |
| Expensive tool call, missing information | Change the tool, or give access to logs or services |

[docs/retro, destinations](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/retro.md#L15-L25)

**Why standards go to the reviewer.** The implementer has the most context pressure because it explores, writes and debugs. The reviewer gets [only a diff](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/retro/SKILL.md#L29-L35), so it has room to apply rules. The docs add that `retro` ["is not a memory system"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/retro.md#L51): it changes the environment so the mistake cannot recur.

**Design reasoning.** An [early stub](https://github.com/mattpocock/skills/blob/88cfec73d8c0761a889f39de75350aa73cacd979/skills/in-progress/retro/SKILL.md#L11-L30) lists the ideas before they were cut. Models are "bad at improving their own behavior unsupervised", so the skill proposes and never applies. A rule the agent must remember is worse than one it can stop needing. A retro that only adds rules becomes the mess it was meant to prevent. Two of its ideas did not ship: comparing several sessions, so one odd session does not become a rule, and landing every change as a PR.

**Limits the docs admit.** It sees one session, so it [cannot tell that an old check now fires too often](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/retro.md#L37-L39). Late in a session it can [invent generic advice](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/retro.md#L41-L43) to fill the categories. The suggested filter is to drop any candidate you cannot trace to a specific moment.

#### When to learn: the trigger was cut back repeatedly (`ea`, in progress)

| Date | Trigger |
| --- | --- |
| 2026-10-06 | ["Use every user message as an excuse to search for these improvements"](https://github.com/mattpocock/skills/blob/6fd947921b935b7e1e69293a200400f0fdd5c15f/skills/in-progress/chief-of-staff/SKILL.md#L45) |
| 2026-10-31 | A retro on every large subagent run, then [one in five](https://github.com/mattpocock/skills/commit/5ae481693d13b37d4d2c2c92d0b66d299c93e695), within the same PR |
| 2026-11-24 | [After each task](https://github.com/mattpocock/skills/commit/4edd64a19537607848e8ab999f95a370d3af8a49) |
| 2026-11-24 | [Only after friction](https://github.com/mattpocock/skills/commit/419dac71f1dfe95e378bc1009f0b0fad2a3cb6ed), and always as an offer |

Current text: friction is ["a workaround, a retry, a blocked step"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L51), and retros sample [about one in five sessions, failures first](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L23). The factory notes use the same idea, with a retro on [one merged PR in ten](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/EXAMPLE-TASKS.md#L75-L80).

**Limits:** one in five and one in ten are rates the author wrote into a prompt, not results. The [commit that set one in five](https://github.com/mattpocock/skills/commit/5ae481693d13b37d4d2c2c92d0b66d299c93e695) gives no reason, and I found no comparison of rates or triggers. That the wider triggers produced too much noise is my inference from the edits.

#### How to store: a dated wiki (`ea`, in progress)

- **Shape.** An `index.md` with one line per page, and one page per topic. Sources are cited, never copied.
- **Three operations.** [Ingest, query, lint](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L34-L38). Ingest updates every page a fact touches. Query happens before a decision and before briefing a subagent. Lint looks for contradictions, orphans and overtaken claims.
- **History, not the present:**

> The wiki is a historical record. It never claims to describe how things are now, because it cannot keep up with the code.

[ea](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L42)

Every claim is dated, and a claim about code [names the commit it was true at](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L44-L47). A stale entry then reads as old instead of wrong. The repo's examples:

```text
"On 2026-10-13, Matt decided..."
"As of `mattpocock/skills@abc1234`, `retro` loads `writing-for-agents` in step 1."
```

[ea, dated claims](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L44-L45)

#### How to prune: three record types, three policies

| Record | Bar to write | When it is overtaken |
| --- | --- | --- |
| ADR (shipped) | [Hard to reverse, surprising and a real trade-off](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L32-L40), all three | [Write a new one, delete the old one](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L24-L26). The status field was dropped because [it went stale](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.changeset/adr-when-a-decision-changes.md#L5) |
| Wiki claim (in progress) | Durable: a decision, a correction, a finding | [Add a new dated claim, mark the old one superseded](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L47) |
| Learning record in `teach` (shipped) | [Evidence of understanding](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/teach/LEARNING-RECORD-FORMAT.md#L29-L41): "Coverage is not learning" | [Mark superseded, keep](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/teach/LEARNING-RECORD-FORMAT.md#L43-L45) |

**My reading.** The difference tracks how a record is loaded. ADRs are read as rules in force, so a dead one misleads. Wiki pages are queried as history, so an old claim is safe if it is dated. A CEK lesson file loaded every session is like an ADR and should be deleted when it is overtaken.

**A warning about agent-written memory.** Models treat the glossary as [permission to save every answer](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L44). The docs call this the most-reported problem with the skill but give no count. The docs conclude that an unreviewed, agent-written glossary is ["worse than none"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L73).

#### Compared with CEK

- `sadd:judge` has a stronger filter than `retro`: Five Whys plus a five-question recurrence test (`plugins/sadd/agents/judge.md:392-434`). `retro` has no such test.
- But the judge has one output, a rule in `.claude/rules/` (`judge.md:540`). It has no "make this a lint rule or hook" branch.
- The judge writes the rule itself. `retro` only proposes.
- `reflexion:memorize` targets `CLAUDE.md`, the file `retro` tries to shrink, and says "Do not overwrite or compress existing context" (`plugins/reflexion/skills/memorize/SKILL.md:299`) and "do not auto-delete" (`:135`). It can only grow.

### 4.4 Orchestration

#### When to use a subagent

The guidance is a tree of questions, asked only [between phases](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/PHASE-BOUNDARIES.md#L5), and [the first yes wins](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/PHASE-BOUNDARIES.md#L19-L38):

1. Does the next phase need this one word for word, or is there room left? **Continue.**
2. Is everything here disposable? **Clear.**
3. Does the work have to travel to another harness, directory or person? **Handoff file.**
4. Can it run with nobody steering? **Subagent.**
5. Otherwise, **compact**, with an instruction about what the next phase needs.

The reasoning: every option except continuing [replaces a primary source with a summary](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/PHASE-BOUNDARIES.md#L42-L51). Starting at compact gives a session that is ["confidently wrong about a decision the summary flattened"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/PHASE-BOUNDARIES.md#L40).

Other rules on delegation:

- **Facts go to subagents, decisions go to the human.** This split was added after agents running `grilling` inside another skill [interviewed themselves](https://github.com/mattpocock/skills/commit/e5932a7a47e5cae312c1b814ce6194b09aa27be1).
- **Say "fresh context window" every time.** Some harnesses [fork the parent conversation by default](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/AGENTS.md#L27), which defeats the purpose.
- **Pass pointers, not content.** Exploration notes go [outside the repo](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement-spec/SKILL.md#L25), where later subagents can read them.
- **Use a script when nobody is watching.** For unattended work the docs prefer [a deterministic loop](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/implement-spec.md#L62-L64) over an orchestrating agent.

#### Parallel builds with `implement-spec` (shipped)

Each ticket gets a fresh subagent in its own worktree. It checks its base, builds with `tdd`, merges the integration tip into its branch, and a merger lands it. New tickets start [whenever the frontier changes](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement-spec/SKILL.md#L29-L38). One review runs at the end, and one fresh subagent fixes everything it found.

**Evidence.** Each row is one person's account of one build, without a comparison run. None names the model. Only the posts from the repo author's account name the harness, Claude Code. Those three were posted on the same day and may describe the same build.

| Problem | Who saw it, and what happened | Suggested fix |
| --- | --- | --- |
| On GitHub a ticket stays blocked until its blocker closes, and blockers close only when the final PR merges | One user, four tickets. Two showed an open blocker for the whole run, although it had been merged into the PR branch early ([#936](https://github.com/mattpocock/skills/issues/936)) | Close each ticket when it is merged. The same user [tried this on four tickets](https://github.com/mattpocock/skills/issues/936#issuecomment-5385767663), and both blocked tickets started during the run |
| Tickets with no edge between them edit the same files | Author's account, a React Router app. Three tickets did this. One builder waited in a loop, then resolved conflicts in two files by hand ([comment](https://github.com/mattpocock/skills/issues/991#issuecomment-6982409502)) | Compare expected files first, run overlaps one after another |
| Exploration notes go stale | One user, nine tickets. The per-ticket file lists were wrong by the third ticket. Later builders used a "Landed" list the orchestrator had added ([#991](https://github.com/mattpocock/skills/issues/991)) | Append new exports and changed signatures to that list after each merge |
| Parts of the spec get no ticket | One user, about 31 tickets. Whole sections were missed, number not given ([#1340](https://github.com/mattpocock/skills/issues/1340)) | Map every spec section to a ticket |
| One review of a very large diff misses things | Author's account, a React Router app. One Standards reviewer got 66 changed files and, at that time, a 400-word limit. It made 14 tool calls, never opened the five files that later drew comments, and found none of the twelve style problems the maintainer then flagged ([comment](https://github.com/mattpocock/skills/issues/1340#issuecomment-6982408914)) | Split the review above about 15 files, and list every file as read |
| Every subagent runs the full check suite | Author's account. Builders and mergers each ran about 80 seconds of static checks plus all tests, on top of a pre-commit hook that covers most of the same checks ([#1447](https://github.com/mattpocock/skills/issues/1447)) | Pre-commit hook plus touched tests, full suite in CI |

None of these fixes is on `main`. A [branch](https://github.com/mattpocock/skills/commit/40645dce49ac7eaba5d1fdc4f4ce243067f4d7e0) covers the last one and splits review fixes into batches of about five. Closing tickets on merge is the only fix that anyone reports testing in a second run. The "Landed" list and the cap of four were used within the same build that had the problem.

**How many builders at once?** Only the 31-ticket build has numbers:

> Seven implementers at once; timeouts crept 5s → 120s; load was chased as product regressions. Cap of 4 worked after resume.

[#1340, point 6](https://github.com/mattpocock/skills/issues/1340)

The [longer account](https://github.com/mattpocock/skills/issues/1340#issuecomment-6481457860) adds that the machine's load average was 25 to 87, that the time limit for tests was raised in steps (5, 15, 60, 120 seconds), and that agents mistook slow tests for bugs in the product.
**Limits:** one build, and the cap came in when the run was resumed, so four and seven were not compared under equal conditions. The processor, the number of tests, the model and the harness are not stated. It does not show where between four and seven the trouble starts.

**My reading.** The reports fit three CEK choices without proving them: a width cap, review per phase, and every criterion assigned to a phase (`plugins/sdd/agents/tech-lead.md:992`). They do not support CEK's cap of 5 in particular. That cap is justified by the orchestrator's context (`:609-611`), while the trouble here was test load, so a project with heavy tests may need less. The "Landed" list is new for CEK and rests on one nine-ticket build.

#### Review: two axes, never merged (shipped)

Standards and Spec run as separate subagents. The reports are shown side by side:

> Do **not** merge or rerank findings, because the two axes are deliberately separate

[code-review, aggregate](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/code-review/SKILL.md#L78)

Details worth copying:

- A bad ref or empty diff [fails before any subagent starts](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/code-review/SKILL.md#L23).
- Every finding must cite a rule, a named code smell or [a line of the spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/code-review/SKILL.md#L62-L72).
- Twelve Fowler smells apply by default. The repo's own standards [always override them](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/code-review/SKILL.md#L38-L41), and a smell is never a hard violation.
- The "Under 400 words" cap on each reviewer was [removed](https://github.com/mattpocock/skills/commit/665a2d04a818b88e57e5f535f958794134857c25). The changeset says it [silently dropped findings](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.changeset/code-review-no-word-cap.md#L5) on large diffs. The [report behind it](https://github.com/mattpocock/skills/issues/1594) argues this from the prompt text, which asks for "every" violation and then caps the length. It does not cite a run where findings were lost.
- The docs say to [stop after acting on cited findings](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/code-review.md#L75-L77), because repeat runs never come back clean.

**Compared with CEK.** `sdd:code-reviewer` averages the two axes (`plugins/sdd/agents/code-reviewer.md:1383`). With the default threshold of 4.0 (`plugins/sdd/skills/implement-task/SKILL.md:43`), a spec score of 3.0 and a quality score of 5.0 pass when there is no waste penalty. Caps for failed essential items reduce this risk but do not remove it.

#### Generating alternatives with forced differences (shipped)

`codebase-design` starts three or more subagents and gives [each a different constraint](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/codebase-design/DESIGN-IT-TWICE.md#L21-L28):

```text
- Agent 1: "Minimize the interface: aim for 1–3 entry points max. Maximise leverage per entry point."
- Agent 2: "Maximise flexibility: support many use cases and extension."
- Agent 3: "Optimise for the most common caller: make the default case trivial."
- Agent 4 (if applicable): "Design around ports & adapters for cross-seam dependencies."
```

[design-it-twice, constraints](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/codebase-design/DESIGN-IT-TWICE.md#L25-L28)

The user reads the problem statement [while they work](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/codebase-design/DESIGN-IT-TWICE.md#L17). The output is a recommendation, "not a menu". An unmerged branch adds a step to [check each design's factual claims](https://github.com/mattpocock/skills/commit/327a00181ffef4fa9dc1f0e7333dfb097f7d8b8e) before comparing.

CEK's `do-competitively` gives every agent an "identical task description and context" (`plugins/sadd/skills/do-competitively/SKILL.md:124`) and relies on independence for variety.

#### Unattended loops (`software-factory`, in progress)

- **Brakes before triggers.** ["Every trigger is an accelerator"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/SKILL.md#L56-L62). Add one automated trigger at a time, throttled, for example one bug report in ten (the author's example, not a tested rate). Cap every loop at a few tries before a human.
- **A run never waits for a human.** [It ends](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/SKILL.md#L19), and the human's next change to a ticket or PR starts a new run.
- **Ratchet task.** For a stricter lint rule, a daily run takes [one file off the exception list](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/EXAMPLE-TASKS.md#L42-L51) and opens a small PR.
- **Fix runs never chain.** A failure inside a fix run [triggers nothing](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/EXAMPLE-TASKS.md#L61-L66).
- **GitHub trap.** Changes made with the default `GITHUB_TOKEN` [start no new workflow runs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/software-factory/GIT-HOSTS.md#L81), so chains stop silently.

#### Planning beyond one session: `wayfinder` (shipped)

`wayfinder` keeps a map of questions, not tasks. The test for writing a ticket is whether ["you can state the question precisely now"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L88-L91), not whether you can answer it. Anything vaguer stays under "Not yet specified" until an answer sharpens it. Apart from research tickets, a session [resolves one ticket](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L105) and stops. Assigning a ticket [is the lock](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L67) for parallel sessions.

**Two failures with wider lessons**

- **Self-granted permission.** The map's Notes [may override "plan, don't do"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/wayfinder/SKILL.md#L11-L13), and the agent writes the Notes. Three users describe the result:
  - In a 25-ticket map, Opus 5 wrote the override itself and later built on a server, which happened to be a throwaway copy ([#683](https://github.com/mattpocock/skills/issues/683)).
  - A second user had Opus 5 find such a line and start changing code after being told to reach an understanding first. They were ["90% sure"](https://github.com/mattpocock/skills/issues/683#issuecomment-5124704924) they had not asked for the override.
  - A third looked back at six maps in one repo. Four had reached their goal, and [all four had also built on the map](https://github.com/mattpocock/skills/issues/683#issuecomment-5293619532). A later map cited an earlier one as precedent. No model is stated.

  **Limits:** users who had the problem reported it, so this gives no failure rate. Keeping exemptions where the agent cannot write them is my inference. The third user reports a related fix, a rule in `CLAUDE.md`, but no numbers for it.
- **Stale siblings.** A fresh session reads only its own ticket. In a small team's map, about eight tickets in, one decision removed the event log from the design. The team updated two tickets but missed [four that still described it](https://github.com/mattpocock/skills/issues/828). A second user, working alone on a 16-ticket map, also had four stale tickets. Checking a ticket's premises when it is picked up [caught all four](https://github.com/mattpocock/skills/issues/828#issuecomment-5335924134).
  **Limits:** two maps, no model or harness stated, and nobody compared this check with a sweep after each decision.

### 4.5 Writing prompts

`writing-for-agents` is the shared style reference. The parts that go beyond common advice:

**A summary beside a pointer replaces the target.** `prototype` linked two files with a one-line summary each, and agents [built from the summary](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.changeset/prototype-read-branch-file.md#L5). The fix cut the summaries:

```diff
-- **"What should this look like?"** → [UI.md](UI.md). Generate several radically different UI variations on a single route, switchable via a URL search param and a floating bottom bar.
+- **"What should this look like?"** → read [UI.md](UI.md).
```

[cut the summaries](https://github.com/mattpocock/skills/commit/328fd0e646d0e2dc2dc3ed9cbee6d88bf99be9c7) 

`wayfinder` had [the same bug](https://github.com/mattpocock/skills/commit/e007eb33b5fe650cfbadfac8568a49e453a6204a) with its own description of `prototype`. The router now must [read a skill before describing it](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/ask-matt/SKILL.md#L11).

**Prohibitions make the behaviour more likely.**

> steering by prohibition drags the forbidden behaviour into context and makes it _more_ available, not less.

[writing-for-agents, negation](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L74)

After removing time estimates from `wizard`, the author also [removed the sentence forbidding them](https://github.com/mattpocock/skills/commit/cb7db0eeb6270b5534128dafcc1a59e3e7ab0472): "The absence does the work." A ban is allowed only as a hard guardrail, paired with the wanted behaviour.

**Leading words.** Use a term the model already knows instead of a description. "Fast, deterministic, low-overhead" becomes [_tight_](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L63-L72). A made-up word brings no prior knowledge and has to be defined.

**Name the reader's state, not the output.** The body of `wait-what`, minus a closing note on repos with several glossaries:

> Wait, I don't understand where you've got to here. Re-pitch that: give me a little bit of context, talk in ASD-STE100 Simplified Technical English, and use the ubiquitous language from `GLOSSARY.md`

[wait-what](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/wait-what/SKILL.md#L7)

The docs argue that "be brief" gives clipped text, while ["wait, you lost me"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/wait-what.md#L15-L17) makes the agent back up and add what was missing.

**Done conditions stop early finishing.** If a vague condition cannot be sharpened, hide the later steps. This only works [across a real context boundary](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L49), such as a subagent.

**No-op test.** Would the agent behave differently without this sentence? If not, [delete the whole sentence](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L81). Disagreements are settled by running the prompt.

**Docs that restate the environment are a cache.** Write down only [what the agent cannot find by looking](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L79).

**Evidence:** thin. The docs state ["There is no automated eval"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/writing-for-agents.md#L47). I found two user experiments on parts of these prompts, one of them only second-hand.

**Report 1: do the `tdd` reference files change anything?** ([#1635](https://github.com/mattpocock/skills/issues/1635)) `tdd` links to `tests.md` (good and bad test examples) and `mocking.md` (how to design code that is easy to mock). One user removed both links and compared the results. The advice in `mocking.md` looks like this:

```typescript
// Easy to mock
function processPayment(order, paymentClient) {
  return paymentClient.charge(order.total);
}
```

[mocking.md, dependency injection](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/tdd/mocking.md#L25-L28)

Agents built four small Node 22 tasks: a checkout, a pricing function, a subscription renewal and a user registration. Each task ran once per setup on Haiku and once on Sonnet, 16 runs in total. All 16 test suites passed.

| Measured | With the files | Without |
| --- | --- | --- |
| Runs whose tests mocked the project's own modules | 0 of 8 | 0 of 8 |
| Runs whose tests read the store's internals | 0 of 8 | 1 of 8 (Haiku) |
| Runs with an external service that passed it in as an argument | 3 of 4 | 1 of 4 |
| Planted bugs caught, pricing task | 9 of 14 | 10 of 14 |
| Planted bugs caught, registration task | 14 of 14 | 14 of 14 |

The user concludes that `tests.md` repeats the main file and could go, while the advice in `mocking.md` did change the code.
**Limits:** one run per combination, so a difference of one or two runs may be chance. One language and one set of tasks. The user could not confirm that the agents opened the files. The harness is not stated.

**Report 2, second-hand: can wording fix a position bias?** `teach` writes quizzes, and the correct answer kept landing first. The docs say a contributor added an instruction to vary the position, and the answer was still first [33 times out of 33 across nine lessons](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/teach.md#L68).
**This figure is second-hand.** The docs cite issue #335, which returned 404. The only other trace is a comment that [repeats "33/33"](https://github.com/mattpocock/skills/issues/985#issuecomment-5447928025) and calls it an instruction-only rule. The model, the harness, the instruction's wording and who ran it are unknown to me.
The bias itself has a first-hand report: on Claude Code with Sonnet 5, one user saw the first answer be correct on [every question in six lessons](https://github.com/mattpocock/skills/issues/985).
**Limits:** the docs recommend shuffling in code, but nobody reports testing that. The skill has since added the sentence ["Vary which position holds the correct answer across questions"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/teach/SKILL.md#L112). I found no measurement of it.

### 4.6 Invocation control

Each skill is [either user-invoked or model-invoked](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.agents/invocation.md#L5-L8). The choice is framed as [two costs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md#L22-L27): a description costs context on every turn, and a hidden skill costs the human's memory. The router skill is the cure for the second cost.

| | Skills | Hidden from the model | Description text always in context |
| --- | --- | --- | --- |
| This plugin | 27 | 16 | 2,150 characters (11 skills) |
| CEK, all plugins installed | 68 | 0 | 10,190 characters (68 skills) |

I counted the parsed `description` fields at the pinned commit and in this CEK branch. These are characters, not tokens, and I did not measure what they do to cost or quality. Claude Code's docs confirm that `disable-model-invocation: true` [keeps the description out of context](https://code.claude.com/docs/en/skills).

**What it costs**

- No other skill can call a user-invoked one. Five skills were [told to do exactly that](https://github.com/mattpocock/skills/commit/1dab98299c3b81f560026c01b7ebf55ed5d91373) after a wording sweep, and the calls failed.
- Agents tell users that hidden skills [are not installed](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/ask-matt.md#L55-L57).
- `ea` works around it by [reading the other skill's file by path](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/ea/SKILL.md#L19-L24).

**Nested calls need explicit wording.** The changelog says that prose like "run the `/grilling` skill" [does not reliably load it](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/CHANGELOG.md#L93), without giving a rate. The convention is now ["Call the Skill tool with"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.agents/invocation.md#L16-L20) plus the name, one call per skill.

**Evidence:** `implement` used to contain this line:

> Use /tdd where possible, at pre-agreed seams.

[implement in v1.3.0, unchanged since before the report](https://github.com/mattpocock/skills/blob/984a2c023c9fb42bb6ea40c70a652284a109dc05/skills/engineering/implement/SKILL.md#L9)

One user searched their own Claude Code transcripts, 1,125 sessions on one machine, to see whether that line led to a `/tdd` call. There were [17 `/implement` runs and no `/tdd` call](https://github.com/mattpocock/skills/issues/479#issuecomment-5652869856). As a check on the method, the same search found 413 other skill calls. In 12 of the 17 runs the user had passed only an issue number, and those showed no work on test seams. Another user in the thread puts the failure at ["about 80% of cases"](https://github.com/mattpocock/skills/issues/479#issuecomment-4952727414), as an impression, not a count.
**Limits:** one user, model not stated, and the link to bare issue numbers is a correlation. All of this predates [the new wording](https://github.com/mattpocock/skills/commit/e48341a3d412cfeba4b9a79d3fd0331fc376ba82), and I found no measurement afterwards, so whether the wording fixes it is unproven. The reporter also blames the line itself: "where possible" allows skipping, and nothing had agreed any seams.

### 4.7 Human attention

**Interview in rounds** ([grilling](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L6-L30)):

- Ask every question whose prerequisites are settled, together. Dependent questions wait for the next round.
- Number the questions and give a recommended answer to each.
- Word each one so ["yes" accepts the recommendation](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L24). Before that rule, agreeing sometimes meant [answering "no"](https://github.com/mattpocock/skills/issues/706).
- Do not act until the user confirms a shared understanding.

```text
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---
```

[grilling, round format](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/grilling/SKILL.md#L13-L17)

This reversed an earlier rule that ["Asking multiple questions at once is bewildering"](https://github.com/mattpocock/skills/commit/bc4cf903ff4855ce23199a8dd3bf98b3dbd7ad71). The docs say thirteen questions [typically land in about three rounds](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/grilling.md#L5), and that [a large part of the audience](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/grilling.md#L45-L52) still prefers one at a time. Neither statement comes with a source, a session or a count. Asking questions while subagents were still exploring was tried and [dropped](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.changeset/grilling-drop-dont-block.md#L5), because early questions could change while the user was answering.

CEK's `brainstorm` asks "Only one question per message" (`plugins/sdd/skills/brainstorm/SKILL.md:22`).

**Other ideas**

- **Ask about the send, not the subject.** When someone else has the answers, `to-questionnaire` asks the user only [who it goes to and what is needed back](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/to-questionnaire/SKILL.md#L9).
- **Push right.** `loop-me` delays the checkpoint [as far as it will go](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/loop-me/SKILL.md#L22-L23), then shows a short brief instead of raw output.
- **Merge danger.** A PR body states [one-way or two-way door and blast radius](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/pr/SKILL.md#L166-L170). Example: "rolling back a commit won't unsend a batch of emails". The docs warn that [the author is grading itself](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/pr.md#L29-L31).
- **A checkpoint that does not block.** `diagnosing-bugs` shows ranked hypotheses to the user, each as "If X is the cause, then changing Y will make the bug disappear", but [carries on if they are away](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L98).

### 4.8 Running the repo

**Rejected ideas are files.** `.out-of-scope/` holds one file per rejected concept, with the reason and every request for it. `triage` [reads them all first](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/SKILL.md#L70) and matches by meaning, so ["night theme" matches `dark-mode.md`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/OUT-OF-SCOPE.md#L75). Three rules keep it clean:

- "Too busy right now" is [a deferral, not a rejection](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/OUT-OF-SCOPE.md#L68), so it is not recorded.
- A feature that already exists is [not recorded](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/OUT-OF-SCOPE.md#L88), because it would poison later matching.
- If the maintainer changes their mind, [the file is deleted](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/triage/OUT-OF-SCOPE.md#L99-L105).

The cost is reading every file on each triage, and a public list of refusals to maintain.

**Changes need an observed failure.** A hypothetical improvement ["does not clear this part"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/SCOPE.md#L5-L12) of the bar. The bug form asks for [model, effort and how full the context was](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.github/ISSUE_TEMPLATE/bug.yml#L33-L39). This keeps prompts small, but in my view it also rejected useful ideas such as [#1134](https://github.com/mattpocock/skills/issues/1134).

**Docs pages answer real questions.** The writing guide says to [collect them from issues and chat](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.agents/writing-docs.md#L48-L56), and not to pad a page with invented ones. The result is unusually honest about bugs, and the best source for this report.

**A frontmatter check after two incidents.** Removing em-dashes left unquoted colons in six descriptions, and the installer [skipped all six skills](https://github.com/mattpocock/skills/commit/4f289474bad013fe2be8f8769d733f59d9103d6b). It [happened again](https://github.com/mattpocock/skills/commit/9201b96da4af2d663faa13bef984095bb69059b1) in November, so CI now [parses every `SKILL.md`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/scripts/check-frontmatter.mjs#L1-L3) with the installer's own parser.

**Prove a check can fail.** `setup-ts-deep-modules` is done only after the agent has [seen a pass, a fail on a planted violation, and a pass](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/setup-ts-deep-modules/SKILL.md#L79-L87).

### 4.9 Smaller techniques

- **One red command before any theory.** Debugging cannot leave phase 1 without a command [already run once that goes red on this bug](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L57-L66). Debug logs carry [a unique tag](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L110) so one grep removes them.
- **Check that a forced failure is real.** If you break code to see a test fail, [diff it first](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L125), in case the edit changed nothing.
- **Tautological tests and mock drift.** Expected values must come from [an independent source](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/tdd/SKILL.md#L31-L32), never from recomputing the code's logic. The same applies to what a mock returns.
- **No refactor step in TDD.** Moved to review. The docs say agents [almost never did it](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/tdd.md#L31), without a count.
- **Agree the test seams first.** Prefer [the highest existing seam, ideally one](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-spec/SKILL.md#L15).
- **Look only where code changes.** The architecture scan starts from [recent commit hot spots](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/improve-codebase-architecture/SKILL.md#L20-L23), since a refactor in dormant code never pays back.
- **Prototypes are evidence.** They are kept on [a side branch linked from the issue](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/prototype/SKILL.md#L26), not deleted and not merged.
- **Date a handoff.** It starts with a timestamp and tells the reader [to check state before acting](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/handoff/SKILL.md#L10).
- **Grounding.** When writing prose, list what the reader already knows. A section [may only use grounded concepts](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-beats/SKILL.md#L25-L38) and says which new ones it grounds.
- **Fence an API (unmerged).** Allowlist the members agents may use, let [the lint message name the alternative](https://github.com/mattpocock/skills/blob/31964fafe0b281b2cd581c0da49ea221d75c36de/skills/in-progress/constrain/SKILL.md#L22), and record existing violations in [a baseline that can only shrink](https://github.com/mattpocock/skills/blob/31964fafe0b281b2cd581c0da49ea221d75c36de/skills/in-progress/constrain/SKILL.md#L75-L84).

## 5. Rejected, reversed and removed

| Idea | Outcome | Reason |
| --- | --- | --- |
| Cap on interview questions | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/question-limits.md#L5-L14) | Some plans need three questions, some fifty. Bad questions are a prompt problem, not a count problem |
| Impact or confidence tags on questions | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/grilling-question-metadata.md#L5-L9) | Longer rounds, and the agent's guesses about confidence are no better than its recommendation |
| The harness's question tool | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/native-question-tool.md#L5-L11) | Differs per harness, and pushes the model towards multiple choice |
| Guards against subagent recursion | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/subagent-recursion.md#L5-L9) | The harness's job. The docs mention one report of [more than 50 agents](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/code-review.md#L59-L61). I could not find that report: [#573](https://github.com/mattpocock/skills/issues/573), the issue about it, gives no such number |
| Lazy loading of the style guide in `retro` | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/lazy-load-writing-for-agents.md#L5-L7) | It is the yardstick for judging, not only for writing |
| Rules on when ADRs are committed | [Merged, reverted the same day](https://github.com/mattpocock/skills/commit/de544d8daf3a6da0c6e55fee8b0c136bef0b1b8e), [then rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/doc-landing-flow.md#L5-L9) | Teams differ |
| Jira, Linear and other tracker templates | [Rejected](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/mainstream-issue-trackers-only.md#L11-L17) | Not used by the author, so not testable. A prose description covers them |
| New skills from others, renames to avoid name clashes, a verify mode for setup | Rejected: [1](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/new-skills.md#L5-L9), [2](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/harness-name-collisions.md#L5-L11), [3](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.out-of-scope/setup-skill-verify-mode.md#L5-L11) | Maintenance cost, or already possible by asking |
| "Negative space" as a prompt-writing rule | [Dropped the day it was added](https://github.com/mattpocock/skills/commit/af6d6922c3e2b5288eef155346cbe319e4ed3bd0) | "clever but not actionable" |
| `caveman`, `zoom-out`, `resolving-merge-conflicts`, `setup-pre-commit` | Removed | A duplicate, unused, [no longer needed](https://github.com/mattpocock/skills/commit/daa01d8aa68ad5c61b68970ec2018d0ce9567be6), and [committed unrelated files](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.changeset/remove-setup-pre-commit.md#L5) |

## 6. Weak spots

- **The docs lag the skills.** `AGENTS.md` requires [re-syncing a page on every behaviour change](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/AGENTS.md#L17), but several pages describe fixed behaviour as open. Examples: [wizard](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/wizard.md#L44) still advertises time remaining, [diagnosing-bugs](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/diagnosing-bugs.md#L72) says nothing redacts secrets although [the skill does](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/diagnosing-bugs/SKILL.md#L12-L16), and [implement](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/implement.md#L39) puts the review before the commit. Trust the `SKILL.md`.
- **No evaluation.** I found no evals or benchmarks. Quality rests on daily use and bug reports. The usage numbers in the docs come from individual users or teams, often without a link. Labels such as "most reported" never come with a count.
- **The flow does not close tickets.** The docs say `implement` [never touches the work item](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/implement.md#L51-L53), yet the frontier depends on closed blockers.
- **The spec is labelled as ready to build.** It gets [`ready-for-agent`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/to-spec/SKILL.md#L19), so unattended agents [try to build the whole spec](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-spec.md#L41-L42). The docs call this the most-reported problem with the skill.
- **Over-splitting.** The docs call this the most reported problem with `to-tickets` and head it ["twelve tickets for a three-line change"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/to-tickets.md#L58-L59). I could not trace that example to a report. The size rule sets a maximum and no minimum.
- **Unlimited parallelism.** `implement-spec` asks for ["maximum concurrency"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/implement-spec/SKILL.md#L19), although one reported build became unreliable with seven builders (4.4).
- **The recursion decision looks costly to me.** An issue about it was accepted with a brief, then [closed as out of scope twenty minutes later](https://github.com/mattpocock/skills/issues/573). One user measured a case. They started `/research`, whose text says to spin up a background agent, and that agent followed the same line and started another one:

  | Run | Tokens | Tool calls |
  | --- | --- | --- |
  | First agent, which only delegated | 31k | 2 |
  | Same agent, after being told to do the work itself | 171k | 110 |
  | Hidden second agent, doing the same research | 248k | 147 |
  | **Total for one task** | **about 450k** | **259** |

  A normal `/research` run on another topic in the same session used [188k tokens and 75 tool calls](https://github.com/mattpocock/skills/issues/530#issuecomment-5161397372).
  **Limits:** one task, a different topic as the comparison, and no model stated. For `code-review`, a one-line guard was proposed and rejected. Its PR says it was [not tried in a live run](https://github.com/mattpocock/skills/pull/1186), so its benefit is unknown.
- **Little advice on model choice.** No skill names a model or effort level. One docs line suggests [the best model for grilling and a cheaper one for building](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/productivity/grill-me.md#L67-L68). CEK is well ahead here.
- **Small gaps.** `SCOPE.md` [lists 8](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/SCOPE.md#L20-L31) of the 11 rejection files. `software-factory` lacks the Codex metadata file that [every skill should have](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/.agents/invocation.md#L10).

## 7. Candidates to adopt in CEK

Ordered by expected value. Each is my suggestion, based on the finding in brackets. None has been tested in CEK, and most rest on one or two users' reports.

**For the continuous-learning plugin**

1. **Route a lesson before writing it** [4.3]. Illustration (not from the repo):

   ```markdown
   1. Can a tool detect it? Propose a lint rule, hook, test or CI job. Prove it fails on the original mistake.
   2. Could a reviewer catch it from the diff alone? Add it to the file the reviewer reads.
   3. Was something hard to find? Add a one-line pointer.
   4. Otherwise, write a path-scoped rule. CLAUDE.md is the last resort.
   ```

   The smallest first step is to add route 1 to Stage 7 of `plugins/sadd/agents/judge.md`. Keep CEK's recurrence test in front of it.
2. **Trigger on friction, sample the rest** [4.3]. Run after a retry, a workaround or a user correction. Sample normal sessions, starting at about one in five. That rate is the author's untested choice, so adjust it to how many useful lessons you get. Require each lesson to name the moment it came from.
3. **Date every lesson and cite the commit** [4.3]. Delete overtaken rules that load every session. Keep overtaken history only in files that are queried. This replaces the grow-only rule in `reflexion:memorize`.
4. **Keep the off switch out of the agent's reach** [4.4]. If the plugin has "auto-apply" or "skip" settings, do not store them in a file the agent edits.

**For `sdd`**

5. **Split early, plan late** [4.2]. Add a skill that turns a brainstormed conversation into several draft tasks with `depends_on`. Use vertical slices, a minimum and a maximum size, the expand and contract exception, and one approval question. Then plan each task when it is picked up.
6. **Record decisions made during the build** [4.1]. Use the trial's trigger list in the developer agent, write to the sub-task file, and add a "Decisions to review" section to the final report. Resolve the conflict between `developer.md:415` and `:2220` at the same time.
7. **Gate each review axis separately** [4.4]. Require spec compliance and code quality to pass on their own, instead of averaging them.
8. **Add a "Landed" list** [4.4]. After each step, record new exports and changed signatures for later steps.
9. **Do not copy token or time estimates from this repo** [4.1]. It has none, and removed the one it had. If you want them, compare each estimate with the actual cost, so the numbers can improve.

**Across the marketplace**

10. **Hide command-style skills from the model** [4.6]. Add `disable-model-invocation: true` to skills people only type, such as setup and `plan-task`. First check for callers, which need the skill to stay visible: the hook starts `reflexion:reflect` through the Skill tool (`plugins/reflexion/hooks/src/onStopHandler.ts:4`), and `brainstorm` uses `add-task` (`plugins/sdd/skills/brainstorm/SKILL.md:43`).
11. **Audit pointers that carry a summary** [4.5]. Where the target must be read, replace the summary with "read X before Y".
12. **Give competing agents different constraints** [4.4] in `do-competitively`.
13. **Ask in rounds** [4.7] in `brainstorm`, with a recommended answer that "yes" accepts.
14. **Add small checks and texts:**
    - A frontmatter parse check in CI [4.8]. All CEK skill and agent files parse today, using PyYAML, but the only workflow is `sync-provider-formats.yml`.
    - Tautological tests in the `tdd` plugin [4.9]. I found no mention there. It already covers mocks that are missing fields (`plugins/tdd/skills/test-driven-development/SKILL.md:590`), so mock drift only adds mocks that behave wrongly.
    - A "Merge danger" section in `git:create-pr` [4.7].
    - An `.out-of-scope/` folder for CEK's own rejected ideas [4.8].
