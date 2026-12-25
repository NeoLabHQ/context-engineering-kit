# EveryInc/compound-engineering-plugin: what CEK can learn from it

## 1. Scope of this pass

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin
- **Commit:** `58772c33a194cf357392147c3718b82d54e2f812` (2026-12-24), plugin version 3.42.0
- **Report date:** 2026-12-24
- **Depth:** a first pass. The learning loop's prompts are covered in full. The rest is covered for breadth.
- **Corrected:** the follow-up reports below found errors in this pass. They were checked against the source and fixed here on 2026-12-24. Where a topic report goes deeper, prefer it.

| Topic report | Covers |
|---|---|
| [planning](compound-engineering-planning.md) | `ce-ideate`, `ce-brainstorm`, `ce-plan` |
| [review](compound-engineering-review.md) | `ce-code-review`, `ce-doc-review`, `ce-simplify-code` |
| [execution](compound-engineering-execution.md) | `ce-work`, `lfg`, `ce-debug`, `ce-worktree` |
| [autonomy](compound-engineering-autonomy.md) | `afg`, `ce-babysit-pr`, `ce-resolve-pr-feedback`, commit skills |
| [judgment](compound-engineering-judgment.md) | `ce-pov`, `ce-bakeoff`, `ce-optimize`, cross-model work |
| [prompt-evals](compound-engineering-prompt-evals.md) | How they write and test prompts, index of all 51 skill-design lessons |
| [human](compound-engineering-human.md) | `ce-noslop`, `ce-handoff`, `ce-strategy`, prototypes and other human-facing skills |
| [learning-scripts](compound-engineering-learning-scripts.md) | The scripts and state behind the learning loop |

CE is this plugin and CEK is your kit. Text marked **My reading** or **Vs CEK**, and sections 6 to 8, are my judgment. The rest is what the repo says or what I measured in the clone.

**Read in full**

- Every `SKILL.md` body (39). For about fifteen of the smaller skills, very long lines were clipped.
- Learning loop: `ce-compound` (every reference except six optional reviewer prompts), `ce-compound-refresh`, `ce-retro` and `ce-retune` (all markdown), `ce-sweep` (`SKILL.md` and `run.md` only), `ce-setup`'s standards and directive files.
- `learnings-researcher.md` in `ce-plan`; its three sibling copies by diff.
- `AGENTS.md`, the root, `skills/` and `tests/` `CODING_STANDARDS.md`, `docs/guides/packs.md`, `.agents/skills/ce-skill-work/SKILL.md` and `evaluate.md`.
- 21 of 51 lessons in `docs/solutions/skill-design/`, plus three elsewhere in `docs/solutions/`.
- Two eval packs: `ce-retro.md`, `ce-compound-repeat.md`.

**Read in part**

- 12 more skill-design lessons.
- References of `ce-plan`, `ce-work`, `ce-code-review`, `ce-doc-review`, `ce-ideate`, `ce-optimize`, `ce-bakeoff`, `ce-pov`, `afg`, `lfg`, `ce-handoff`, `ce-noslop`: one to three files each.
- Three plans behind the loop, one brainstorm, the eval harness README, excerpts of `catalog.ts`, the `ce-compound` and configuration guides.
- Git history: file-level diffs of about ten commits. Commit bodies are almost all empty, because the repo squash-merges with a blank message ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L76](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L76)), so reasons here come from docs, not from `git log`. The PR descriptions on GitHub hold most reasons and eval tables. This pass did not read them; the follow-ups did.

**Not read**

- 18 skill-design lessons (listed in section 8, group 6) and most of the other solution folders.
- Bundled scripts, apart from the header of `validate-doc-claims.py`.
- `src/` (converters), `site/`, `docs/specs/`, release tooling, most plans and brainstorms, most guides.
- The 923 fixture files under `tests/skill-eval-cell/fixtures/`. None opened.
- GitHub issues and PR threads. `gh` was not logged in and I did not browse them.

I ran nothing from the repo. One outside page was checked: Claude Code's skills documentation, for [D3](#d3).

## 2. The most valuable findings

1. **Split the trigger from the bar.** The caller only decides whether a wrong belief was corrected. The skill decides whether the lesson is worth keeping. Putting the bar in the caller lost lessons. [A1](#a1), [A2](#a2)
2. **A lesson goes into the cheapest form that stops the repeat:** a proven test or lint rule, then a coding standard, then a document. [A3](#a3)
3. **A lesson that returns proves the note failed.** The duplicate check doubles as a recurrence detector and moves the lesson into a stronger form. [A4](#a4)
4. **Their first store did not survive their own bar.** The day after they added it they removed 34 of 89 learnings and cut the store by about 60% in bytes. [A2](#a2)
5. **Restraint is the value of a retrospective.** In their blind eval an agent with no skill found the same planted friction. The skill differed by staying quiet when nothing was wrong. [A13](#a13)
6. **Audit rules that do nothing.** Silent rules never show up as friction, so the audit has to start from the instruction file. [A13](#a13)
7. **Plans shrink when you delete prose that asks for more, not when you add prose that asks for less.** [C1](#c1)
8. **After compaction Claude Code keeps only the first 5,000 tokens of a skill.** CEK's largest `SKILL.md` is 118 KB. Order decides what survives. [D3](#d3)
9. **Review cost is in entering the pipeline, not in the diff.** One change with 56 executable lines cost 12.5M cache-read tokens in the orchestrator alone. [B5](#b5)
10. **An easy eval corpus flattered a matcher.** It made no wrong merges there and found 57-100% of the duplicates, but only 20-36% on a real case. [E1](#e1)

## 3. Map of the repo

CE is **skills only**. There are no hooks, no slash commands and no standalone agent files in the shipped plugin. Specialist roles are plain prompt files inside each skill, handed to a generic subagent ([`AGENTS.md` L222-232](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L222-L232)). Each skill directory is self-contained, so shared text is copied and held together by parity tests ([`AGENTS.md` L234-250](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L234-L250)).

```
 ce-strategy ─▶ STRATEGY.md ─────────────┐ read as grounding
 ce-ideate ─▶ docs/ideation/             ▼
     └▶ ce-brainstorm ─▶ docs/plans/*-plan.md (what) ─▶ ce-plan (how, same file)
           └▶ ce-prototype        ce-doc-review ◀──────────┘ always, non-interactive
 ce-bakeoff, ce-pov: judgment on request
                                             ▼
                                       ce-work ─▶ ce-simplify-code ─▶ ce-code-review
 ce-debug (fixes and commits itself) ─────────────────────▲
                                             ▼
                     ce-compound ─▶ test | standard | docs/solutions/ | CONCEPTS.md
                                             ▼
             ce-commit-push-pr ─▶ ce-babysit-pr ─▶ ce-resolve-pr-feedback / ce-debug
 lfg  = runs that chain for one request, hands-off, up to an open PR
 afg  = picks jobs for a whole repo on a schedule, gives each to lfg, lands within a saved policy
 ce-retro, ce-compound refresh, ce-setup standards = upkeep of the knowledge
```

### 3.1 Skills

(m) = manual only (`disable-model-invocation: true`). Lines are markdown lines in the skill directory.

| Skill | What it does | Hands to / reads | Lines |
|---|---|---|---|
| **Learning loop** | | | |
| `ce-compound` | Holds one solved problem's lesson in its cheapest form; `refresh` audits the store | writes `docs/solutions/`, `CONCEPTS.md`, tests, standards | 2,280 |
| `ce-compound-refresh` | Deprecated name; prints a notice and calls `ce-compound mode:refresh` | `ce-compound` | 24 |
| `ce-retro` | Mines agent session logs for friction; audits instruction rules | `ce-compound`, `ce-setup`, `ce-plan` | 413 |
| `ce-retune` (m) | Retunes a skill corpus for a new model, only with a benchmark harness | none | 748 |
| `ce-sweep` | Collects feedback from Slack and GitHub into a rolling plan | `lfg` | 972 |
| **Shape the work** | | | |
| `ce-strategy` | Interviews the user, writes `STRATEGY.md` | read by ideate, brainstorm, plan, pulse, dogfood | 387 |
| `ce-ideate` | Generates many ideas from six frames, critiques all | `ce-brainstorm` | 2,427 |
| `ce-brainstorm` | Dialogue that settles what to build | same plan file, `ce-plan` | 2,455 |
| `ce-prototype` | Throwaway build to settle how something should feel | brainstorm or plan | 371 |
| `ce-plan` | Researches and writes the plan | `ce-doc-review`, `ce-work` | 4,532 |
| `ce-doc-review` | Persona review of plans and specs | edits the document | 2,473 |
| **Judge** | | | |
| `ce-pov` | One grounded verdict; optional panel of other models | returns to caller | 1,061 |
| `ce-bakeoff` | Independent competing solutions, judged and merged | uses `ce-pov` as judge | 131 |
| `ce-optimize` | Measured experiment loop on one metric | branch `optimize/<name>` | 1,789 |
| `ce-explain` | Explains how and why, with evidence | used by `ce-pov`, `afg`, `ce-plan`, `ce-brainstorm` | 343 |
| **Build and check** | | | |
| `ce-work` | Executes a plan, with parallel waves or another model | simplify, review, ship | 1,179 |
| `ce-debug` | Root cause first, then fix | simplify, review, compound | 490 |
| `ce-simplify-code` | Behavior-preserving cleanup; prunes tests and comments | none | 271 |
| `ce-code-review` | Self-sizing review with conditional personas | findings to caller | 3,215 |
| `ce-worktree` | Isolated checkout | native tool first | 54 |
| `ce-test-browser` | Browser checks for changed routes | fixes on request, recommends `ce-compound` | 293 |
| `ce-test-xcode` (m) | iOS simulator checks | `ce-debug` | 122 |
| `ce-dogfood` (m) | QA of a branch in a browser, judged by personas | worktree, debug, commit, compound | 419 |
| `ce-polish` (m) | User-directed UX fixes on the running page | `ce-commit` | 1,270 |
| **Ship and watch** | | | |
| `ce-commit` | Local commits with named files only | none | 73 |
| `ce-commit-push-pr` | Commit, push, PR body | must hand to `ce-babysit-pr` | 774 |
| `ce-babysit-pr` | Watches a PR until ready | resolve feedback, debug | 768 |
| `ce-resolve-pr-feedback` | Judges review comments, fixes, replies | `ce-pov` for judgment calls | 863 |
| **Autonomy** | | | |
| `lfg` | One request, hands-off. Code changes end in an open PR, other requests in another skill's result | the whole chain | 664 |
| `afg` | Scheduled autonomous mode for a repository | `lfg`, `ce-optimize`, `ce-ideate` | 694 |
| **Continuity and communication** | | | |
| `ce-handoff` | Session handoff and resume | managed temp store | 190 |
| `ce-noslop` | Removes AI writing tells | called by twelve siblings | 117 |
| `wtf` (m) | Explains the last message plainly | none | 34 |
| `ce-promote` (m) | Launch copy | `ce-noslop` | 239 |
| `ce-proof` | Publishes markdown to Proof | none | 365 |
| `ce-product-pulse` (m) | Time-windowed product report | `docs/pulse-reports/` | 539 |
| `ce-riffrec-feedback-analysis` | Turns recordings into evidence | `ce-brainstorm` | 330 |
| **Setup and help** | | | |
| `ce-setup` | Health check, config, packs, review docs | instruction files, on approval | 486 |
| `ce-help` (m) | Routes the user to the next command | none | 231 |

`.agents/skills/ce-skill-work` (280 lines, `.claude/skills` links to it) is repo-local. It governs authoring and reviewing of the skills themselves.

### 3.2 Artifacts, checks and other folders

| Place | What it holds |
|---|---|
| `docs/plans/` (161 files) | Plans, eval reports, design notes. Point-in-time records |
| `docs/brainstorms/` (30) | Legacy requirements documents, still readable as input |
| `docs/solutions/` (82) | Learnings by category |
| `docs/guides/` | User documentation. Kept out of `skills/` so it does not ship |
| `docs/specs/` | Format notes per target platform |
| `CONCEPTS.md`, `STRATEGY.md` | Glossary (72 entries) and product strategy |
| `compound.yaml` | `welcome:` contract for outside agents. It can also list packs under `uses:`; this repo's file does not |
| `.compound-engineering/config*.yaml` | Optional defaults, with a local override layer |
| `.context/compound-engineering/` | Local state: retro ledger, prototypes, optimize runs |
| `/tmp/compound-engineering-<uid>/` | Per-run scratch, checked for ownership |
| `tests/`, `tests/skills/` | Guards on script behavior and on prompt text, run in CI |
| `tests/skill-eval-cell/` | Behavioral evals on real host CLIs. Not in CI |
| `src/`, `.codex-plugin/`, `.cursor-plugin/` and similar | Converters and manifests for other harnesses |
| `site/` | Documentation site |

## 4. Findings in depth

### 4.A The learning loop (read in full)

```
 work finishes ──(1) trigger: "a wrong belief was corrected"──▶ ce-compound
                                                                  │ (2) bar: counterfactual
                                                                  │ (3) form: check ▶ standard ▶ learning
                                                                  ▼
   test / lint rule      CODING_STANDARDS.md      docs/solutions/<cat>/<slug>.md      CONCEPTS.md
   (runs in CI)          (graded at review)       (searched on demand)                (vocabulary)
                                                                  │
   ce-plan, ce-code-review, ce-ideate, ce-optimize ◀──(4) learnings-researcher: grep frontmatter, read ≤5
                                                                  │
   lesson returns (High overlap) ──(5)──▶ move up a form, then cut or delete the learning
   ce-compound refresh ──(6)──▶ Keep / Update / Consolidate / Replace / Delete, or mark stale
   ce-retro ──(7)──▶ friction from session logs; audits instruction-file rules that do nothing
   Compound Packs ──(8)──▶ rules shared across repos, cited in plans and reviews
```

<a id="a1"></a>

#### A1. The caller decides that there may be a lesson; the skill decides whether it is worth keeping

**Mechanism.** The standing instruction that fires capture carries a narrow, observable trigger and forbids the caller from judging worth:

> automatically invoke the `ce-compound` skill with `mode:non-interactive` at the completion checkpoint when the work corrected a wrong belief about how something behaves: an approach that failed, a review finding that exposed a real defect, or an assumption, document, or first diagnosis that turned out wrong. A naming, style, or preference change does not count. Work that went as first planned does not need it. Do not judge whether the lesson deserves a document

[`AGENTS.md` L43](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L43) (the same text ships to users as [`compounding-directive.md` L9-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-setup/assets/compounding-directive.md#L9-L11), next to an "offer first" variant at [`compounding-directive.md` L5-7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-setup/assets/compounding-directive.md#L5-L7)).

**Why it is shaped this way.** Three versions exist in history. First, trigger phrases such as "that worked" fired capture directly. Commit `d3c6f12d` (2026-09-02) put the full worth test into the caller. Commit `6c6cacb6` (2026-11-10) took it out again, and the guide now records the failure:

> That pre-judgment is how lessons get lost: a caller that reasons "the code shows the fix, so no document is needed" never reaches the test or coding standard that would have held the lesson.

[`ce-compound.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/ce-compound.md#L36)

**Evidence.** Eval rows feed an agent a session summary and record whether it invokes the skill. One row replays a real session that skipped capture; another checks that a rename does not fire, with the note "The first wording of the trigger fired here 4/4" ([`catalog.ts` L7888-7935](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L7888-L7935)). No precision or recall figure over real sessions is published.

**Trade-off.** Every corrected belief now loads the skill even when nothing qualifies. "Documentation skipped" is therefore defined as a successful outcome ([`review-followup.md` L91](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L91)).

**My reading.** This is the most transferable single idea for a continuous-learning plugin. An agent can tell from the session whether a belief was corrected. Whether the lesson is valuable is a harder question, and asking it early drops lessons that belong in a test.

<a id="a2"></a>

#### A2. The bar is a counterfactual on the current tree, not a value judgment

> Apply this counterfactual: without a record of this lesson, would a future engineer working from the current tree still be likely to repeat the mistake or redo substantial investigation? Completion, effort, and diff size do not establish eligibility.

[`ce-compound/SKILL.md` L31-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/SKILL.md#L31-L33)

An explicit invocation "requests the judgment now but does not lower the bar" ([`ce-compound/SKILL.md` L35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/SKILL.md#L35)).

**Evidence.** I measured the effect on their own store. The day after the bar landed, commit `415181d3` (subject `docs(solutions): cull learnings that fail the ce-compound bar`) removed 34 of 89 learnings (26 deleted, 8 merged into others, [PR #1625](https://github.com/EveryInc/compound-engineering-plugin/pull/1625)) and edited 45 others: 89 to 55 files, 944,594 to 379,551 bytes (about 60% less). At the pinned SHA there are 82 files and 595,625 bytes, with 28 added since and one deleted. The two culled files I read were a long account of one pipeline run and a description of a design the skills already show.

**My reading.** Capture without this bar grew a store in which over a third of the documents failed the authors' own later test. Budget for a cull, or start with the bar.

<a id="a3"></a>

#### A3. A lesson is held in the cheapest form that stops the repeat; a document is the last resort

`form.md` tries four forms in order and takes the first that holds ([`form.md` L9-19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/form.md#L9-L19)):

| Order | Form | Holds when | Written by the skill? |
|---|---|---|---|
| 1 | One owner and one way | Two ways to do the same thing made the mistake possible | No, reported, because it changes product code |
| 2 | A check (test, lint rule) | A tool can detect it, where the repo already runs checks | Yes, at most one |
| 3 | A standard in `CODING_STANDARDS.md` | Visible in a diff, no check can hold it | Yes, one condition, only if the file exists |
| 4 | A learning | Reasoning that code, tests, types and standards cannot carry | Yes, at most one |

The check has to be proven, not only written:

> Keep a check only after you have seen it pass on the current tree, run the way the repo runs it, and fail on the defect's shape in a throwaway copy of the tree. When the property the check protects rests on more than one guard in the code, break each guard alone in that copy and see the check fail each time. The working tree never holds the defect, not even briefly.

[`form.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/form.md#L12)

After writing a check or standard, the counterfactual runs again, and a learning is written only for what would still be lost, "such as measured facts or rejected alternatives" ([`form.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/form.md#L23)).

**Vs CEK.** `reflexion:memorize` has one form: bullets in `CLAUDE.md`, with the rule "Do not overwrite or compress existing context; only add high‑signal bullets" (CEK `plugins/reflexion/skills/memorize/SKILL.md:299`). `sadd`'s judge writes `.claude/rules/*.md` after Five Whys and a recurrence test (CEK `plugins/sadd/agents/judge.md:388-433`). `CLAUDE.md` bullets, and rules without a `paths:` scope, are paid for in every future session. Neither route tries a test or lint rule first.

<a id="a4"></a>

#### A4. A lesson that comes back proves the note failed, so it moves up a form

> A High score against an existing learning means the lesson has come back although a note recorded it, so a note that has to be looked up did not stop the repeat.

[`form.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/form.md#L7)

**Mechanism.** The duplicate check doubles as the recurrence detector. When it scores High, the capture tries a check, then a standard (true only for this repo) or a pack rule (true wherever a declared pack's subject applies). The old learning stays untouched until the stronger form has passed its own validation. It is then cut down to what the new form cannot carry, or deleted if git tracks it and nothing cites it ([`assembly.md` L25-29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/assembly.md#L25-L29)). Two cases are excluded: the same piece of work wrote the learning, or this capture corrects a learning that became wrong.

A recurrence counter was considered and rejected: "a count would need stored state the store does not have" ([`2026-12-03-1655-feat-compound-repeat-moves-up-plan.md` L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-12-03-1655-feat-compound-repeat-moves-up-plan.md#L87)).

**Evidence.** Thin and honestly labelled: one trial per cell, Claude only, Codex not installed. The old version already wrote the standard on that fixture; what changed is that the rule no longer ends up in two places ([`ce-compound-repeat.md` L32-47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-compound-repeat.md#L32-L47)). The pack path has no live eval ([`ce-compound-repeat.md` L49-54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-compound-repeat.md#L49-L54)).

**Trade-off.** Detection depends on the overlap search finding the old note. Lightweight mode skips that search, so repeats there create duplicates until a refresh ([`lightweight.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/lightweight.md#L60)).

<a id="a5"></a>

#### A5. Overlap is scored on five named dimensions, and High means update

The Related Docs Finder scores problem statement, root cause, solution approach, referenced files and prevention rules: 4-5 matches is High, 2-3 Moderate, 0-1 Low ([`research.md` L120-123](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/research.md#L120-L123)). High updates the existing document. Moderate creates a new one and flags the pair for a refresh. The stated reason:

> two docs describing the same problem and solution will inevitably drift apart

[`assembly.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/assembly.md#L21)

This one subagent is the only research step that still runs outside the main context. Classification and drafting used to be subagents too. Commit `075bac81` (2026-10-01) moved them back, because "a subagent told to "extract the conversation" without being handed it is a broken dispatch, not a cheap one: `ce-compound` once drafted every learning that way" ([`portable-agent-skill-authoring.md` L323](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L323)).

**My reading.** Any capture agent that runs in a fresh context has this bug unless it is handed the transcript. The failed attempts, which are the valuable part, exist only in the parent.

<a id="a6"></a>

#### A6. The written claims are checked against the tree before the document becomes trusted

Two passes run after writing ([`assembly.md` L86-104](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/assembly.md#L86-L104)):

1. **A script** (`validate-doc-claims.py`, standard library only) flags cited paths that do not exist, line numbers past the end of a file, commit SHAs that do not resolve or are unreachable, broken relative links, and drafting leftovers such as "Learning 3" ([`validate-doc-claims.py` L12-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L12-L49)).
2. **One read-only subagent** (Full mode) checks code-behavior claims by quoting the defining line, merge-state claims with `gh pr view`, and countable claims ("six PRs") by counting ([`grounding-validation.md` L44-80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/grounding-validation.md#L44-L80)).

Flags are "adjudication input, NOT hard failures", because a document may legitimately cite a path its own fix deleted ([`validate-doc-claims.py` L46-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L46-L49)).

Smaller rules worth copying:

- Cite code by file plus function, class or config key. "Add a line number only when no name identifies the spot, because line numbers go stale whenever code above them moves" ([`research.md` L95](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/research.md#L95)).
- Cite PR numbers, not SHAs, because squash merges rewrite SHAs ([`research.md` L96](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/research.md#L96)).
- Two reporting tiers. An unresolved hex word is a FLAG only when the text before it presents it as a commit; otherwise it is a NOTE. This followed session ids being reported as fabricated SHAs (commit `cd313380`).
- One learning per run. Batching is how "drafting-context numbering ("Learning 3") leaks into a written doc" ([`research.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/research.md#L3)).

**Vs CEK.** `memorize` asks for evidence-backed claims but has no check that runs.

**CI repeats part of it.** The [`ci.yml` L64-84](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.github/workflows/ci.yml#L64-L84) job audits the frontmatter of every learning, but not its claims. No check of citations runs after the learning is written ([S4](compound-engineering-learning-scripts.md#s4), [S5](compound-engineering-learning-scripts.md#s5)).

<a id="a7"></a>

#### A7. The schema separates two tracks and takes its vocabulary from the store

- **Bug track** requires `symptoms`, `root_cause`, `resolution_type`. **Knowledge track** requires none of them and offers `applies_when`. `problem_type` picks the track ([`schema.yaml` L16-39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/schema.yaml#L16-L39), [`schema.yaml` L104-186](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/schema.yaml#L104-L186)).
- **Corpus-first vocabulary.** `component` and `root_cause` are open. The writer samples existing documents and reuses their spelling. The enums were originally Rails-specific (`hotwire_turbo`, `missing_include`); commit `1d48b74e` opened them because:

> A doc written to this file's defaults instead of the repo's vocabulary is a doc the repo cannot find, which defeats the point of writing it.

[`yaml-schema.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/yaml-schema.md#L14)

- **`retire_when`** names the outside change that ends the guidance and a check for it that does not touch the repo. It is set only when the guidance depends on something external ([`schema.yaml` L222-224](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/schema.yaml#L222-L224)). A real one:

> retire_when: "oven-sh/bun#34069 and oven-sh/bun#41024 are closed as fixed in a released bun, which CI installs through bun-version: latest; check both issues and bun's release notes"

[`bun-parallel-worker-loses-subprocess-exit.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/developer-experience/bun-parallel-worker-loses-subprocess-exit.md#L19)

  A met condition is "a reason to verify the removal, not proof it is safe" ([`classify.md` L16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L16)). Three of 82 documents use the field.
- **`status: stale`** with `stale_reason` and `stale_date` is set only by a refresh that could not settle a document. The three fields appear together or not at all ([`schema.yaml` L198-211](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/schema.yaml#L198-L211)).

<a id="a8"></a>

#### A8. Retrieval is a grep over frontmatter by a subagent, and four skills use it

There is no embedding index and no hook that injects lessons. A generic subagent is seeded with `learnings-researcher.md` ([`learnings-researcher.md`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/agents/learnings-researcher.md); line numbers below are in that file), which:

1. reads `CONCEPTS.md` first, so its keywords use the project's own terms (L29-L33);
2. takes a `<work-context>` block (Activity, Concepts, Decisions, Domains) or free text (L41-L56);
3. runs parallel greps on `title:`, `tags:`, `module:`, `problem_type:` and on `applies_when` list items (L81-L93);
4. narrows above 25 candidates and widens to full text below 3 (L108-L114);
5. reads the first 30 lines of each candidate, scores strong / moderate / weak, and reads in full only the first two groups (L120-L174);
6. returns at most five findings, and says so when nothing matches, because an empty result suggests the work may be worth capturing (L184, L237).

Two rules protect against bad memories: "never let a past learning silently override present evidence" ([`learnings-researcher.md` L176](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/agents/learnings-researcher.md#L176)), and a stale document is ranked normally but cannot back a recommendation unless current code confirms the claim ([`learnings-researcher.md` L178](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/agents/learnings-researcher.md#L178)).

| Consumer | When it searches |
|---|---|
| `ce-plan` | Standard and Deep plans dispatch the researcher if any root has a markdown file. Lightweight plans only match titles inline ([`research.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/research.md#L19), [`research.md` L58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/research.md#L58)) |
| `ce-code-review` | Only if a cheap path/title search finds a plausible match, or packs are declared; "corpus existence alone does not select it" ([`persona-catalog.md` L25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/persona-catalog.md#L25)) |
| `ce-ideate`, `ce-optimize` | When the store has at least one file ([`grounding.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/grounding.md#L60), [`measurement.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/measurement.md#L7)) |
| `ce-pov` | Mandatory prior-decision scan, looking for earlier adopt / reject / defer decisions ([`ce-pov/SKILL.md` L46](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/SKILL.md#L46)) |
| Any agent | Only through a one-line mention in the instruction file (A9) |

**Gap.** `ce-debug` does not search the store. Its step for prior work covers the issue tracker and PR history only ([`investigate.md` L66-78](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L66-L78)), and I found no mention of `solutions/` under `skills/ce-debug`. `ce-work` relies on the plan. Yet the guide says learnings are captured "so future runs of `ce-plan` and `ce-work` can use it" ([`ce-work.md` L216](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/ce-work.md#L216)). The bug track is indexed by `symptoms`, and the skill that starts from a symptom never queries it.

**Evidence.** I found contract tests for the prompt text ([`learnings-stale-mark-contract.test.ts`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/learnings-stale-mark-contract.test.ts)) but no eval that measures whether the researcher finds the right document. [PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093) tested only how a stale learning is labelled once found. The sample tag search expects tags on one line, while 61 of 82 learnings list one tag per line ([S8](compound-engineering-learning-scripts.md#s8)). For one learning traced from capture to later use, see [S7](compound-engineering-learning-scripts.md#s7).

<a id="a9"></a>

#### A9. Discoverability is part of done, and the pointer is descriptive on purpose

After every capture the skill checks whether the root instruction file tells an agent that the store exists, how it is organised, and when it is relevant ([`refresh-and-discoverability.md` L54-66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh-and-discoverability.md#L54-L66)). The suggested line is a description, not an order:

> Imperative directives like "always search before implementing" cause redundant reads when a workflow already includes a dedicated search step.

[`refresh-and-discoverability.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh-and-discoverability.md#L71)

It must describe the store, not the plugin, so an agent without the plugin benefits. It is edited only with consent, and kept outside blocks another tool manages.

<a id="a10"></a>

#### A10. Adding a knowledge source means re-deriving three things, not adding a path

When packs were added to the reviewer's search list, the authors' own test passed. Later runs on three model families, told to follow the skill literally, showed that review never cited a pack rule on a repo without `docs/solutions/`. The lesson names what must be redone ([`new-knowledge-source-re-derives-persona-gate-and-route.md` L28-36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/new-knowledge-source-re-derives-persona-gate-and-route.md#L28-L36)): the **spawn gate** of the persona that carries the source, the **fast paths** that skip that persona, and the **synthesis route** that turns its output into a finding.

> An eval that passes because a capable model dispatched the persona anyway has not tested the gate.

[`new-knowledge-source-re-derives-persona-gate-and-route.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/new-knowledge-source-re-derives-persona-gate-and-route.md#L36)

<a id="a11"></a>

#### A11. Refresh: five outcomes, asymmetric evidence, no archive

`ce-compound refresh` gives every document exactly one of Keep, Update, Consolidate, Replace, Delete ([`classify.md` L5-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L5-L11)). The judgment rules carry the value:

- **"Unverifiable is not false."** Content is never deleted only because no in-repo artifact confirms it ([`classify.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L22)).
- **"Age alone is not staleness"** ([`classify.md` L18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L18)).
- **Worth needs positive evidence.** Before cutting, a named artifact must state the reasoning in its own text, and it must be quoted: "Topical overlap is not coverage" ([`worth-audit.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/worth-audit.md#L11)).
- **Missing files prove the implementation is gone, not the problem.** If the problem domain is still active the outcome is Replace, not Delete ([`classify.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L29)).
- **Code winning is not automatic.** Claims about mechanics follow the code. Guidance with independent support is kept, and the conflict is reported as a possible product regression ([`classify.md` L15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/classify.md#L15)).
- **Unattended ambiguity becomes a stale mark**, never a guess: "Err toward stale-marking over incorrect action" ([`modes.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/modes.md#L10)).
- **No `_archived/` folder.** Git history is the archive ([`overview.md` L40](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/overview.md#L40)).
- **Quoted evidence goes into the commit and PR body** for each cut ([`commit.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/refresh/commit.md#L3)).

**Bounded contradiction check.** Refresh compares a learning only with guidance files the learning itself names. An earlier attempt told it to search all skills and runbooks, while adding that it should not bulk-read them. It was closed:

> Finding requires reading, so "don't bulk-read" is prose hope, not a mechanism

[`bound-contradiction-checks-to-named-guidance.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/bound-contradiction-checks-to-named-guidance.md#L23)

**Vs CEK.** CEK has no pruning step for `CLAUDE.md` or `.claude/rules/`. `memorize` says to mark older bullets "for future consolidation (but do not auto‑delete)", and nothing later consolidates them (CEK `plugins/reflexion/skills/memorize/SKILL.md:135`).

<a id="a12"></a>

#### A12. `CONCEPTS.md`: a glossary with its own lifecycle

Capture also maintains a vocabulary file. Two ideas are not obvious:

- **Seeding against accretion bias.** Lessons only surface terms that caused friction, so "the nouns a system is built around rarely break, so they rarely appear in a learning, yet they are exactly what a reader needs to orient" ([`concepts-vocabulary.md` L16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/concepts-vocabulary.md#L16)). The first run therefore also seeds the core nouns of the area.
- **Fold, retire, delete.** An entry is folded into the neighbour that carries its meaning, or retired to a tail section. A deleted class or path "is never that evidence", because an entry is meant to outlive its implementation ([`concepts-vocabulary.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/concepts-vocabulary.md#L51)).

It is used on the read side as keyword grounding (A8) and by `ce-plan` as canonical naming. The repo's own file has 72 entries.

<a id="a13"></a>

#### A13. `ce-retro` mines session logs for friction, and its value is restraint

`ce-compound` never fires on a stale path in a doc or a wrong test command, because no belief about code was corrected. `ce-retro` covers that: it reads session logs from six harnesses, finds what the repo's environment keeps costing agents, and proposes fixes for approval.

**The bar weighs both sides of the ledger.** Total cost across sessions must "clearly outweigh what the fix will cost from then on: removing or correcting something is nearly free, while a new always-loaded instruction is paid for by every future session" ([`ce-retro/SKILL.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/SKILL.md#L17)). Fixes are tried in the order remove, check, pointer, standard, new instruction ([`placement-and-routing.md` L5-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/placement-and-routing.md#L5-L15)).

**Miners report small costs; the lead finds repetition.** Each subagent sees a few sessions, so it is told not to drop small items: "only the person combining batches can see that" ([`session-miner.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/agents/session-miner.md#L9)).

**A ledger with success signals.** Each accepted change records what a later run should see if it worked. A failed change becomes a candidate to revert. A rejected item returns only with newer cost evidence ([`candidates-and-proof.md` L17-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/candidates-and-proof.md#L17-L27)). It lives in the gitignored `.context/` of the main checkout, because squash merges lose commit trailers and a committed file adds churn ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L76-77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L76-L77)).

**An audit for rules that do nothing.** The run starts from the instruction file, because "A rule that quietly does nothing never causes friction, so a retro that starts from the sessions never finds it" ([`instruction-audit.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/instruction-audit.md#L5)). Each rule gets one verdict: mattered, enforced by a check, wrong on the current tree, no sign it mattered, or not gradable. Rules guarding rare, severe harm are never proposed for removal on silence alone ([`instruction-audit.md` L25-35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/instruction-audit.md#L25-L35)).

**Evidence.** The best-documented eval in the loop. Agents got made-up session logs, some with friction planted in them (such as a wrong test command in the docs) and some clean, and were asked for a retrospective. A model graded the proposals without knowing which agents had the skill ([`ce-retro.md` L158-174](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro.md#L158-L174)): 40 runs in round 1 on two hosts, including a control without the skill.

> Recall does not separate the arms on this synthetic corpus: the planted friction is easy to see. What separates them is proof and restraint

[`ce-retro.md` L174](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro.md#L174)

On a clean window 6 of 6 skill runs proposed nothing or one item that held up, while 2 of 2 controls proposed 4 to 7 items that did not hold up, and edited the repo. The planned corpus of real sessions was not captured ([`ce-retro.md` L218](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro.md#L218)).

Two failures they fixed are worth knowing. Agents obeyed the very instruction they had just found to be dead, by creating the `CHANGELOG.md` it asked for ([`approval-and-apply.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/approval-and-apply.md#L24)). And a real 69-session run produced proposals the user could not judge, so each item is now a title naming what happens to agents plus one or two plain sentences ([`approval-and-apply.md` L7-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/approval-and-apply.md#L7-L11)).

<a id="a14"></a>

#### A14. Session history is a cheap probe that must earn the expensive step

Capture always runs discovery and metadata over the last seven days, and escalates to extraction and synthesis only when a candidate has a current-branch match or at least two keyword matches ([`session-history.md` L52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/session-history.md#L52)). At most five sessions are kept. Scripts write skeletons to scratch files, so the subagent never opens raw logs. The user used to be asked; that question was removed because neither side can know the payoff in advance ([`modes.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/modes.md#L17)).

The payload is kept short on purpose: "Verbose payloads let the session-history flow keep widening the search" ([`session-history.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/session-history.md#L33)).

<a id="a15"></a>

#### A15. Compound Packs: knowledge the pipeline must honor, matched by situation

A pack is a folder of rules with `title` and `applies_when`, declared in `compound.yaml` and never scanned for. Planning cites the rules that shaped it, and review flags violations with `(pack: <id>, <path>)`. The feature is marked experimental ([`packs.md` L3-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L3-L11)).

- **Two stores, two search costs.** Learnings are grepped, because a miss costs "A little rediscovery". Packs are read in full (frontmatter only, up to 25 files), because a miss costs "The violation the pack exists to prevent" ([`packs.md` L349-354](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L349-L354)).
- **Why not skills?** "Knowledge that must be invoked is knowledge that gets skipped", and skill text is obeyed while pack text is quoted as evidence ([`packs.md` L394-395](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L394-L395)).
- **`applies_when` describes a situation in the words of a task**, not a topic label. Stage scoping needs no field, because "reviewing a diff that touches payment code" can only match at review ([`packs.md` L176-193](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L176-L193)).
- **`status: settled | working-rule`** changes how the rule is cited. Any other value withholds the file ([`packs.md` L92-104](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L92-L104)).

**Evidence, including against themselves.** The authors gave agents the same feature request on the same small service, with and without a pack, and then called the running service to see which of three rules it followed. They ran 18 pairs and arms over four models ([`measuring-a-packs-effect-needs-non-inferable-rules.md` L25-58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/workflow/measuring-a-packs-effect-needs-non-inferable-rules.md#L25-L58)). Two kinds of rule were tested:

```text
Leaves a trace in the repo:  "use envelope()"  (the helper already exists in the code)
Leaves no trace:             answer a duplicate email with 409 {"error":"email_taken"}, not 400
```

| Rules followed, of 3 | With the pack | Without it |
|---|---|---|
| Rules that leave a trace | 3 | 3 on three of the four models |
| Rules that leave no trace | 3 on every model | 0 on every model |

- **A plain instruction file did as well.** The same three rules as `AGENTS.md` bullets were also followed 3 of 3 on all four models. They gave no citations in the plan and no review findings, and cost more tokens on three of four models.
- **Token cost depends on the model.** Across 10 pairs, Claude Opus 5 and Fable 5.1 used 12-41% fewer tokens with a pack, GPT-5.6 Sol used 9-31% more in 3 of 4 pairs, and Grok 4.6 stayed within noise.

**Limits.** One fixture and one feature request, with few pairs per model. It shows that a rule in context is followed. It does not test whether the right rule is found in a large store.

**My reading.** Points 1 and 7 of that document are a ready-made test plan for a CEK learning plugin: use rules that cannot be inferred from the repo, and always include a plain `CLAUDE.md` arm.

<a id="a16"></a>

#### A16. Mining review history into standards counts incidents, not comments

`ce-setup standards` drafts `CODING_STANDARDS.md` and `REVIEW.md` from merged PRs and review threads. A rule enters only if it appeared in a finding the author fixed, a fix commit, a repo-wide cleanup or a solution record, and no check covers it ([`project-docs.md` L51-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-setup/references/project-docs.md#L51-L53)).

> Comments and pushes are not incidents: a review bot re-posts the same finding on each push, so one pull request can hold many copies of one incident.

[`project-docs.md` L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-setup/references/project-docs.md#L47)

Findings the team keeps declining become the "what not to flag" section of `REVIEW.md`, but only across several PRs ([`project-docs.md` L57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-setup/references/project-docs.md#L57)).

<a id="a17"></a>

#### A17. `ce-retune`: a prompt corpus is retuned by measurement or not at all

This skill refuses to run without a run archive, a build selector and a repeatable task ([`ce-retune/SKILL.md` L19-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/SKILL.md#L19-L27)). It is user-invoked only. The parts I had not seen elsewhere:

- **A/A run first.** Two identical builds gave 7 of 12 adherence and a 7.12x token spread, which "retired every small-sample claim in flight", including an outside "2 of 8 improved to 5 of 8" ([`noise-floor.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/noise-floor.md#L7)). The bar is written down before any change.
- **Tokens per minute separates working from stalling.** Healthy runs sat at 10-12k tokens/min, failing ones at 1.5-3.8k, because the prose told the model a second party would answer ([`baseline-mining.md` L43-45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/baseline-mining.md#L43-L45)).
- **Halt taxonomy.** Ten classes of prose that make an unattended run stop or skip work. They reduce to instructions written "as if a second party were waiting", such as an order to hand control back to a caller inside one conversation ([`halt-taxonomy.md` L3-5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/halt-taxonomy.md#L3-L5), [`halt-taxonomy.md` L121-123](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/halt-taxonomy.md#L121-L123)).
- **Adversarial audit with a citation rule.** One agent proposes cuts; a second defends. "A weaker model might need it" is not a defence; only a test, a learning or a commit is ([`corpus-audit.md` L86](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/corpus-audit.md#L86)). In their run 81 of 616 cuts were defended and kept ([`cut-passes.md` L102](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/cut-passes.md#L102)).
- **Two separate booleans**, task done and process followed. A run that does the job inline and skips the workflow otherwise "reads as a win" ([`baseline-mining.md` L49-56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/baseline-mining.md#L49-L56)).

**Caveat.** All figures come from one private engagement. The archive and scored tables are not in the repo.

<a id="a18"></a>

#### A18. `ce-sweep`: external feedback as a durable queue

Not a lesson store, but it feeds the loop: Slack and GitHub feedback becomes a rolling plan that `lfg` can run. Correctness lives in `sweep-state.py`, the only writer of state. Most writes need a lease; `run-record`, `validate` and `import-legacy` rely on a file lock only ([`sweep-state.py` L750-761](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L750-L761)). Each item is processed in a fixed order: acknowledge at the source, read back, record, then advance the cursor ([`run.md` L65-74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/run.md#L65-L74)). If more than 25 new items arrive, a circuit breaker stops the batch of acknowledgements ([`run.md` L59-63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/run.md#L59-L63)). An item closes only when `gh` shows its fix merged to the default branch of the same repository.

### 4.B Delegation and orchestration (breadth pass)

<a id="b1"></a>

#### B1. Four reasons to dispatch a subagent, and one that does not count

> There are four: the work must read far more than it returns and the parent will not need the raw material again; independent judgment is the product (review, verification, ideation, judging), so the parent's context would anchor it; substantial units can run in parallel without shared files or state; or the harness can actually select a different model for it.

[`portable-agent-skill-authoring.md` L323](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L323)

Work stays in the parent when its input lives only in the conversation, or when the parent will read the full output back anyway.

**Evidence.** Chained implementation units do not qualify. In their live runs a fresh worker per chained unit "cost 2 to 3.6 times as much as working inline and lowered the parent's peak context by about 8% at best" ([`portable-agent-skill-authoring.md` L325](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L325)). The same line reports that leaving delegation to the model's discretion gave no hand-off in seven runs, while naming the condition gave one in all nine. The comparison used three synthetic plans of five to eight chained units, 2 to 3 runs per arm, on Claude and Codex. Nearly every run passed the hidden acceptance tests either way ([PR #2215](https://github.com/EveryInc/compound-engineering-plugin/pull/2215)). The plans are not in the repo.

**Vs CEK.** `sadd:do-in-steps` and `sadd:subagent-driven-development` dispatch a fresh subagent for each dependent step by design. This result is the strongest argument in the repo against that default, at least for cost. Quality was near its ceiling in both arms, so the test cannot show a quality difference. Details: [X4](compound-engineering-execution.md#x4).

<a id="b2"></a>

#### B2. A brief carries three things the child cannot recover

The user's constraints in the user's words, a stop condition scoped to the child's work, and a report of what did not go as briefed ([`portable-agent-skill-authoring.md` L327-331](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L327-L331)). Two details:

- Leave out decisions the child exists to judge, so a reviewer can re-derive them.
- A bare "stop and report" makes one refused step throw away finished work. Say what to hold and what may continue.

<a id="b3"></a>

#### B3. Parallel by default; isolation only as an escalation

`ce-work` runs each dependency layer as one parallel wave, capped at about 3-5 workers. "Uncertainty about one unit never serializes its whole layer" ([`execution-strategy.md` L17-26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L17-L26)).

Requiring a worktree per worker was removed, because on hosts without isolation it forced hours of serial work. Five conditions replace it: a clean committed baseline, exclusive ownership including hidden write surfaces such as lockfiles, no worker git operations, orchestrator-owned verification, and abort on unowned writes ([`execution-strategy.md` L56-62](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L56-L62)). The lesson maps each hazard to the condition that prevents it. The only hazard left is a silent overwrite of a sibling's file ([`workspace-isolation-is-escalation-not-entry-fee.md` L28-40](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/workspace-isolation-is-escalation-not-entry-fee.md#L28-L40)).

After a wave the orchestrator inspects the actual tree, because "Reported paths are a hint" ([`execution-strategy.md` L70-74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L70-L74)).

<a id="b4"></a>

#### B4. The model tier is chosen per unit, and its name comes from the host

- **Mid-tier** when the plan leaves no design choice open and lists every file. **Session model** otherwise, and whenever you cannot tell ([`worker-model.md` L5-8](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L5-L8)).
- "Do not use a model cheaper than mid-tier. Cheaper models take more turns on multi-step work and end up costing more" ([`worker-model.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L10)). No measurement is given.
- "Take the model name from the host, not from memory" ([`worker-model.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L12)).
- Escalate once, to a fresh worker, on a reasoning failure and never on a missing credential or tool ([`worker-model.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L22)).

`ce-ideate` splits by kind of thinking. Frames that live on evidence run on a mid-tier model. Analogy and assumption-breaking run on the strongest one ([`divergent-ideation.md` L11-12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/divergent-ideation.md#L11-L12)).

<a id="b5"></a>

#### B5. Review cost is in entering the pipeline

A real review of a 56-executable-line change went through the full path. The orchestrator read 12.5M tokens from cache, twice the cache reads of its six subagents combined ([`review-cost-is-in-entering-the-spine-not-the-findings.md` L29-34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/review-cost-is-in-entering-the-spine-not-the-findings.md#L29-L34)).

> A 56-line change and a 600-line change pay nearly the same. So the gate that decides whether to enter the spine is the largest lever

[`review-cost-is-in-entering-the-spine-not-the-findings.md` L40](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/review-cost-is-in-entering-the-spine-not-the-findings.md#L40)

The gate has three depths: lite (this context alone), focused (plus one adversarial read) and full ([`modes-and-output.md` L67-71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L67-L71)). Two design rules carry over:

- **A size floor may only force full, never award lite.** It counts executable non-test lines. A low total-line floor makes the consequence judgment "dead code because nearly every real change clears it" ([`review-cost-is-in-entering-the-spine-not-the-findings.md` L42](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/review-cost-is-in-entering-the-spine-not-the-findings.md#L42)).
- **Callers may force full but never request lite** ([`modes-and-output.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L69)).

**Caveat.** The token table is one run. A later cost comparison has three runs per task ([review 5.2](compound-engineering-review.md#e52), [X6](compound-engineering-execution.md#x6)).

<a id="b6"></a>

#### B6. Test a retrieval agent against no retrieval

`ce-ideate` dispatched up to five "evidence scouts" that wrote dossiers for its generators. A blind A/B/C eval over 48 runs removed them. Quality did not move. Claude runs went from 7 to 12 subagents and from about 4M to 10-11M tokens with scouts ([`prefetched-evidence-dossiers-vs-read-and-cite-rule.md` L48-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/prefetched-evidence-dossiers-vs-read-and-cite-rule.md#L48-L49)). One sentence kept the only real benefit, precise citations:

> A `direct:` basis must quote a line the agent read itself in this run and cite it as `path:line`, never a guessed citation.

[`divergent-ideation.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/divergent-ideation.md#L44)

The dispatch payload is also worth copying. Shared material comes first and byte-identical so prompt caching works, and the agent's own task comes last. `<constraints>` (what the user asked) is separated from `<background>` (what grounding found), so noisy context cannot steer the ideas ([`divergent-ideation.md` L26-38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/divergent-ideation.md#L26-L38)).

**Vs CEK.** `sdd:plan-task` runs researcher and explorer agents before the architect. The same A/B is worth running there.

<a id="b7"></a>

#### B7. Competition: fewer candidates, stricter independence

`ce-bakeoff` starts three candidates with at most one recovery launch ([`ce-bakeoff/SKILL.md` L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L28)). It differs from `sadd:do-competitively` in these rules:

- No completed independent judge means the result is "incomplete", with any recommendation labelled provisional ([`ce-bakeoff/SKILL.md` L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L38)).
- The judge never sees the coordinator's ranking ([`judging.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/judging.md#L13)).
- "Missing evidence needs source checking, not more votes" ([`judging.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/judging.md#L19)).
- A shared premise is not corroborated because all candidates repeat it ([`judging.md` L15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/judging.md#L15)).
- Different model families are preferred for candidates and judge; fresh contexts are required ([`candidates.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/candidates.md#L13)).

Nine eval scenarios cover the skill, but none compares it with a single good attempt, and the authors say its quality gain is not established ([M8](compound-engineering-judgment.md#m8)).

<a id="b8"></a>

#### B8. A skill called by a skill has no boundary

The callee's text loads into the caller's conversation. Three failures follow, each seen in practice:

- **The turn ends early.** `lfg` stopped after `ce-debug` returned, because the callee called its return the final output. This was reproduced only on Fable 5.1 at low effort, 2 of 2 runs; three stronger setups continued ([PR #1715](https://github.com/EveryInc/compound-engineering-plugin/pull/1715)). The fix: a callee says its return ends the skill, not the turn ([`portable-agent-skill-authoring.md` L156](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L156)).
- **Notes to the caller leak to the user.** A line such as "Edit-mode pass applied" opened a user-facing message ([`inline-callee-side-channel-must-name-where-it-may-not-land.md` L34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/inline-callee-side-channel-must-name-where-it-may-not-land.md#L34)). The callee must state when such a note is produced and where it may land.
- **Opt-out flags block siblings.** "A sibling's invocation is model invocation on every host" ([`invocation-opt-out-flags-block-sibling-skill-invocation.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/invocation-opt-out-flags-block-sibling-skill-invocation.md#L36)). `disable-model-invocation` therefore breaks any skill another skill calls, with no error. A test lists the skills that must never carry it ([`tests/skill-conventions.test.ts` L206](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L206)).

**Vs CEK.** No CEK skill sets `disable-model-invocation`, so all descriptions stay in context. `reflexion:reflect` is started by a hook through the Skill tool, so it must stay without the flag.

<a id="b9"></a>

#### B9. When a skill is bypassed, its script should explain, not help

Agents late in a long turn called `ce-babysit-pr`'s helper from memory, with invented values. The helper now refuses and names the skill to load. It deliberately prints no command to copy, because a recipe would let the agent keep working outside the skill's rules ([`context-absent-skill-handoff-needs-pinned-invocation.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/context-absent-skill-handoff-needs-pinned-invocation.md#L45)).

### 4.C Pipeline design (breadth pass)

<a id="c1"></a>

#### C1. Plans were right-sized by deleting instructions

Plans came out full of guards, retries and runbooks nobody asked for. Adding a "right-size first" pass "did nothing measurable on its own and was removed" ([`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L33)). What worked was removing prose the model read as a demand for more: 285 lines deleted, 44 added. The shapes to look for ([`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L43-48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L43-L48)):

- test categories that read as checklists of failures to handle
- scoring bonuses for risk
- any absence treated as a gap
- orders to pair every risk with a mitigation
- specialists whose only output is more mechanism

One test replaces them. An unrequested mechanism is built only if leaving it out "causes harm nobody would catch in time", or adding it later would be expensive because it touches stored data, a public interface, money or security ([`scope-guardian-reviewer.md` L56-59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/personas/scope-guardian-reviewer.md#L56-L59)). The reviewer applies it in both directions, and a third: a requested behavior that a safeguard narrows ([`scope-guardian-reviewer.md` L61-67](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/personas/scope-guardian-reviewer.md#L61-L67)).

Then audit downstream. `ce-work` was told to "supplement gaps" in test scenarios and rebuilt what the plan had cut. An intermediate version cut unrequested tests from 12 to 3 over four fixtures. The shipped text measured 4 to 5, mostly single trials ([`ce-work-sizing.md` L46-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-work-sizing.md#L46-L53), [`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L73](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L73)).

**Evidence.** The old and new prompts planned the same small requests, and a blind grader counted mechanisms nobody had asked for. One or two runs per cell. On the script fixture Claude fell from 20 and 24 to 10 and 9; Codex changed little ([`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L86-95](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L86-L95)).

<a id="c2"></a>

#### C2. Settled decisions carry their provenance

A decision is settled only if a tradeoff was raised and the user chose with it in view. A cold instruction is a directive and gets exactly one challenge. An agent never labels its own proposal ([`settled-decisions.md` L7-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/settled-decisions.md#L7-L15)). The record is inline:

> `(session-settled: user-directed — chosen over <alternative>: <one-line reason>)`

[`settled-decisions.md` L30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/settled-decisions.md#L30)

Researchers get the decision without the arguments for it, and adversarial reviewers are not told which decisions are settled ([`settled-decisions.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/settled-decisions.md#L41)). A decision that cannot name its rejected alternative is not settled ([`settled-decisions.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/settled-decisions.md#L45)).

<a id="c3"></a>

#### C3. One plan file, stable section names, no status field

The brainstorm writes the requirements half, and `ce-plan` adds the rest to the same file. Consumers build a heading map and read only the ranges they need ([`plan-sections.md` L69-91](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L69-L91)). Two rules stand out:

- "Do not write a readiness or execution-status field" ([`plan-sections.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L41)). Readiness is judged from content.
- The objective must be checkable by someone outside the changed component. The usual failure is an objective about the component's own execution ([`plan-sections.md` L112-122](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L112-L122)).

**Vs CEK.** `sdd` keeps a task file plus sub-task files that move through folders. CE keeps progress in commits, not in the plan. That holds for progress only: decisions and scope are edited in the plan during the work ([P4](compound-engineering-planning.md#p4)). The shared file also describes the prompt more than the practice, since 64 of 87 such plans never had a brainstorm ([planning, section 3](compound-engineering-planning.md)).

<a id="c4"></a>

#### C4. The smallest plan is a chat message

`ce-plan` picks an output before anything else: Direct (a few sentences), Chat brief (at most one decision to weigh) or Durable (a file). By rule, unattended runs and risk surfaces always get the file. In a headless test Codex still answered in chat for 4 of 9 prompts ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L91-101](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L91-L101), [`ce-plan/SKILL.md` L27-35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/SKILL.md#L27-L35)). `ce-brainstorm` writes a file only for a decision a later reader needs under a stable ID ([`ce-brainstorm/SKILL.md` L15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/SKILL.md#L15)).

<a id="c5"></a>

#### C5. Confirmations are filtered by what would change the user's answer

Word and bullet caps failed: Claude's output "sat around 370 words with or without the cap" ([`confirmations-filter-by-salience-not-length-caps.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L54)). What worked ([`confirmations-filter-by-salience-not-length-caps.md` L37-47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L37-L47)):

- Open with the problem in the agent's own words, not a replay of the user's answers.
- Include only what would change the result if it were wrong.
- Name effects, not mechanisms: "a rerun can't charge an invoice twice", not "idempotency keys" ([`confirmations-filter-by-salience-not-length-caps.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L45)).
- Check every worked example against the rules beside it, because agents copy examples more closely than prose.

In one scenario corrections by the simulated user went from 3 of 3 runs to 0 of 4 ([`confirmations-filter-by-salience-not-length-caps.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L61)).

<a id="c6"></a>

#### C6. Reviewers are selected by evidence and scored on anchors

- **Selection.** The adversarial reviewer needs a credible failure scenario with material consequences. "Diff size, file paths, domain keywords, routine persistence or API use, and uncertainty alone do not select adversarial" ([`modes-and-output.md` L75-77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L75-L77)). Once selected, the persona itself still sizes its work by changed lines and domain keywords ([`adversarial-reviewer.md` L11-21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/adversarial-reviewer.md#L11-L21)).
- **Confidence** uses five anchors (0, 25, 50, 75, 100). Free floats clustered on round values and gate edges "became coin-flip bands" ([`confidence-anchored-scoring.md` L20-22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L20-L22)).
- **Thresholds differ by backstop.** Code review gates at 75, because linters and tests catch the rest. Document review shows findings from 50 (as FYI; 75 and 100 are actionable), because nothing else will catch them ([`confidence-anchored-scoring.md` L26-34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L26-L34)). A later correction says a low gate is safe only if findings are batched into few decisions: a review with 34 findings was unreadable ([`confidence-anchored-scoring.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L36)).
- **Named frameworks, never named people.** Each check carries a canonical name (Feature Envy, CWE ids) plus a condition visible in the diff, and the condition decides. Smells that models detect badly are left out on purpose ([`named-frameworks-with-detection-conditions-for-review-personas.md` L32-36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/named-frameworks-with-detection-conditions-for-review-personas.md#L32-L36)).

The authors call the evidence for the anchors "thin on purpose: four documents, no labeled corpus" ([`confidence-anchored-scoring.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L51)).

<a id="c7"></a>

#### C7. Unattended runs: a script decides, and leftovers go where a human already looks

- `lfg` applies a review finding only with a concrete fix, confidence 100 (or 75 with agreement), a mechanical change, and evidence that still matches the code ([`review-followup.md` L46-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L46-L53)).
- `lfg`'s other findings become checkboxes in the PR body, not tickets (reviewer questions stay as open threads, [`pipeline-mode.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-resolve-pr-feedback/references/pipeline-mode.md#L11)): "one ticket per finding, decided by nobody, is how a run of small nits floods a tracker" ([`review-followup.md` L77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L77)).
- `afg` may land only through `autonomous.py`, which reads policy from the default branch and facts from GitHub. "A denial is final for this run", except for missing steps that `landing.md` says to supply ([`afg/SKILL.md` L37-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/afg/SKILL.md#L37-L41)).
- Its safe direction is to park an item with a recommendation and take the next one ([`afg/SKILL.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/afg/SKILL.md#L13)).
- `compound.yaml` publishes a contract for agents from outside: kinds of work welcome, evidence required, and "a claim is not evidence" ([`compound.yaml` L67](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/compound.yaml#L67)).
- Tests did not protect the first landing gate, because the fake GitHub shared the code's wrong beliefs. The lesson lists twelve of them ([`unattended-landing-gates-fail-on-assumptions-their-fake-shares.md` L32-47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/unattended-landing-gates-fail-on-assumptions-their-fake-shares.md#L32-L47)).

<a id="c8"></a>

#### C8. Small rules worth lifting

| Rule | Why | Source |
|---|---|---|
| Write the findings in full before opening a question dialog | The dialog shows only its own text, so the user would choose without the diagnosis | [`ce-debug/SKILL.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/SKILL.md#L66) |
| Propose the cheap signal that would have shown a hard-to-see cause | Turns a long hunt into a log field or metric | [`ce-debug/SKILL.md` L64](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/SKILL.md#L64) |
| When another skill starts the cleanup, it may not touch the tests that prove the current change | A simplifier could remove the evidence | [`ce-simplify-code/SKILL.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L60) |
| In a handoff, mark each decision as the user's, an inference, or the agent's own call | The next agent otherwise treats all of it as the user's will | [`create.md` L73](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-handoff/references/create.md#L73) |
| A sentence that passes every test stays as written | A second editing pass should then change nothing. Measured, passes settled by the third run ([PR #1653](https://github.com/EveryInc/compound-engineering-plugin/pull/1653)) | [`ce-noslop/SKILL.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/SKILL.md#L20) |
| Find where the cost sits before trying fixes | Cheapest step that would change what gets built | [`loop.md` L18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L18) |
| Do not ship a gain that is inside the spread of identical runs | Noise looks like progress | [`motions.md` L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/afg/references/motions.md#L38) |

### 4.D Writing the prompts (breadth pass)

<a id="d1"></a>

#### D1. State the condition, keep one example under it, avoid the input's own words

Three lessons fit together, each with a measured failure:

1. **A placement absolute is a proxy.** A rule that program context must never sit in the opening forced a bad PR description when the program was the point. State what the text must achieve ([`state-the-condition-not-a-placement-absolute.md` L52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/state-the-condition-not-a-placement-absolute.md#L52)).
2. **A pure condition can fail on a literal model.** Replacing a case list with a correct condition made Codex regress. Restoring one concrete failure, framed as the usual case of the condition, gave 3 of 3 ([`subordinate-the-failing-shape-to-the-condition.md` L34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/subordinate-the-failing-shape-to-the-condition.md#L34)).
3. **Do not key an exclusion on a word the input uses about itself.** An exclusion for silent failures was matched against a bot comment that contained the word, and Codex got the case wrong in 3 of 3 trials. With the cost stated instead, the final paired run passed 6 of 6 ([`key-exclusions-on-the-deciding-property-not-an-echoed-word.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/key-exclusions-on-the-deciding-property-not-an-echoed-word.md#L39), [`key-exclusions-on-the-deciding-property-not-an-echoed-word.md` L53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/key-exclusions-on-the-deciding-property-not-an-echoed-word.md#L53)).

<a id="d2"></a>

#### D2. Prescribe commands only in the skill that owns them

A gate in `ce-debug` spelled out git commands. Nine review rounds broke six versions of it, and "not one reviewer said the intent was unclear" ([`skill-gates-state-conditions-not-prescribed-git-commands.md` L40-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/skill-gates-state-conditions-not-prescribed-git-commands.md#L40-L49)). The version that shipped states three conditions, the facts an agent cannot derive, and the safe direction when unsure ([`skill-gates-state-conditions-not-prescribed-git-commands.md` L53-61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/skill-gates-state-conditions-not-prescribed-git-commands.md#L53-L61)).

Their related rule for review feedback on prompts: on the second finding against the same block, restate the block instead of adding a case. One two-condition step drew 24 findings over nine rounds ([`AGENTS.md` L132](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L132)).

<a id="d3"></a>

#### D3. Body size and order: what survives compaction

A test holds every `SKILL.md` under 8,000 bytes, with one listed exemption, `ce-debug` at 19,327 ([`tests/codex-skill-prompt-budget.test.ts` L48-50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L48-L50)). The number is Codex's limit, but the ordering rule applies to Claude Code: stop rules and boundaries come before long routing text ([`size-driven-skill-restructure.md` L34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/size-driven-skill-restructure.md#L34)).

I checked the source they cite. Claude Code's documentation says that after compaction it re-attaches the most recent invocation of each skill, keeping the first 5,000 tokens of each, within 25,000 tokens combined, newest first (https://code.claude.com/docs/en/skills).

**Vs CEK.** `sadd/skills/do-in-parallel/SKILL.md` is 118,390 bytes, `sdd/skills/implement-task/SKILL.md` 84,998, `sadd/skills/do-in-steps/SKILL.md` 76,096. At roughly 4 bytes per token (my estimate) that is 30,000, 21,000 and 19,000 tokens. In a long run most of each file is gone after the first compaction. These are the skills that run longest.

How they split without losing behavior:

- Measured over 44 runs, "No run failed to open a reference it needed, on any harness" ([`size-driven-skill-restructure.md` L48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/size-driven-skill-restructure.md#L48)). The pointer has to be a required read at the step that uses it.
- A summary next to the pointer suppresses the read ([`post-menu-routing-belongs-inline.md` L30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L30)).
- Claude read all phase references at load, so state that a read made before the step does not count. Whether that stops the early reads was not re-measured ([prompt-evals](compound-engineering-prompt-evals.md#weak)) ([`size-driven-skill-restructure.md` L58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/size-driven-skill-restructure.md#L58), [`portable-agent-skill-authoring.md` L318](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L318)).
- Anything that must hold if the file is never opened stays in the body ([`post-menu-routing-belongs-inline.md` L36-37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L36-L37)).

An older measurement explains the cost side. Adding useful optimizations to a body cut tool calls and still raised run cost by 38%, because each body line is paid on every call ([`codex-delegation-best-practices.md` L56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/best-practices/codex-delegation-best-practices.md#L56)).

<a id="d4"></a>

#### D4. Descriptions are pruned harder than bodies

The first sentence names what a sibling would not produce. Then one trigger per distinct branch, written as an observable state of the work. "Use <sibling> for <that job>" is preferred over "Not for". Quoted user phrases belong only on manual skills ([`portable-agent-skill-authoring.md` L162-169](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L162-L169)). No PR tested whether these rules trigger skills better.

<a id="d5"></a>

#### D5. Rules for editing prose that already works

- "For every mandate you remove, name what now decides" ([`ce-skill-work/SKILL.md` L27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/SKILL.md#L27)). After one such removal a run did the task inline and reported success with no artifacts ([`halt-taxonomy.md` L105](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retune/references/halt-taxonomy.md#L105)).
- No blanket "be concise". Name what a short output must keep ([`portable-agent-skill-authoring.md` L68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L68)).
- A fresh reader quotes every sentence it had to read twice. An audit found such sentences "in thirteen of nineteen bodies that their authors, three harness evals, and two review bots had all passed" ([`evaluate.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L39)).
- Before a paid eval, ask fresh agents what they would do with the text and compare that with your intent ([`evaluate.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L11)).

### 4.E Evaluating the prompts (breadth pass)

<a id="e1"></a>

#### E1. A perfect score is a sign of a soft corpus

A duplicate matcher made no wrong merges on a blind, generated corpus. The lesson says it also found every duplicate, but the results file shows that only for Opus 5 and GPT-5.6 Luna; Haiku 4.5 averaged 69.8% and GPT-5.6 Sol 57.1% ([`dedup-and-obligation-eval-results.md` L51-58](https://github.com/EveryInc/compound-engineering-plugin/blob/d3c6f12d4b64d36ec9924bb8cf4ad6bb8e97ce5e/docs/solutions/skill-design/dedup-and-obligation-eval-results.md#L51-L58)). On a pair from a real review the unchanged matcher had "Merge recall was 20-36%" ([`authored-eval-corpora-contain-the-happy-path.md` L25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/authored-eval-corpora-contain-the-happy-path.md#L25)). The generator had been told to plant duplicates, so both halves described the problem alike. Blinding protects the scorer, not the inputs. Real artifacts have the same trap if they were already reviewed. The rule: check one real case first, not fourth ([`authored-eval-corpora-contain-the-happy-path.md` L56-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/authored-eval-corpora-contain-the-happy-path.md#L56-L57)).

**Vs CEK.** `customaize-agent:test-prompt` asks the prompt's author to design the test scenarios, so it is exposed to this.

<a id="e2"></a>

#### E2. Six leaks that make an eval pass falsely

[`paired-old-vs-new-injection-skill-evals.md` L70-90](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L70-L90)

| Leak | What happens |
|---|---|
| A | The agent reads the installed skill instead of the text under test |
| B | The fixture carries the answer key |
| C | The harness froze the layer you changed, so the change looks like a no-op |
| D | The answer menu names the behavior under test |
| E | The agent reads the operator's own sessions or settings |
| F | The task supplies the artifact the agent normally writes |

Two more points from the same file. N of 1 gave two wrong conclusions in a row, so three trials is the floor ([`paired-old-vs-new-injection-skill-evals.md` L110](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L110)). A defect that appears only after compaction passes in a full-context eval; the fixture has to reproduce the loss ([`paired-old-vs-new-injection-skill-evals.md` L116-118](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L116-L118)).

<a id="e3"></a>

#### E3. Ground truth from reversed bug fixes, and two scores instead of one

Take a real fix commit and reverse it. The diff re-introduces a known defect, so it labels itself ([`benchmark-review-peer-model-and-reasoning-tier.md` L53-59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L53-L59)). Score detection (surfaced anywhere) separately from assertion (committed as a finding). A cautious model looked like 50% on findings alone against 79% true detection. That gap comes from four bugs the authors planted by hand (24 reviews). On ten real reversed bugs (50 reviews) it was 74% against 78% ([M1](compound-engineering-judgment.md#m1)). The benchmarked model is no longer the one shipped ([J8](compound-engineering-judgment.md#j8)) ([`benchmark-review-peer-model-and-reasoning-tier.md` L85-92](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L85-L92)).

**Vs CEK.** This fits evaluating the `review` agents directly.

<a id="e4"></a>

#### E4. Grade what the agent cannot write, and stop at the decision

- Actions are graded on artifacts the model cannot author: commits, workspace bytes, shim logs ([`tests/CODING_STANDARDS.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/CODING_STANDARDS.md#L22)). Companion skills are replaced by a stand-in that records the call ([`skill-eval-cell/README.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/README.md#L22)).
- "Size the eval to the decision, not the workflow." A routing change is graded when the route is named, not after a full run ([`evaluate.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L23)).
- Compare only arms from the same batch, because hosts and models drift. The rule dates from 2026-12-13, so most published results predate it ([`evaluate.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L21)).

The catalog holds at least 366 scenarios. They are run by hand and are not a merge gate ([`AGENTS.md` L171-178](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L171-L178)).

## 5. Rejected, reversed or deprecated

| Idea | What happened | Reason given |
|---|---|---|
| Standalone agent files | Removed 2026-06-22 (`02b72bc8`); prompts moved into skills | Codex needed a second install path for agents; public skills should be user jobs, not wrappers ([`2026-06-19-agentless-plugin-surface-reduction-requirements.md` L17-32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/brainstorms/2026-06-19-agentless-plugin-surface-reduction-requirements.md#L17-L32)) |
| Full worth test in the caller | Added 2026-09-02, removed 2026-11-10 | Callers skipped lessons that belonged in a test ([A1](#a1)) |
| Subagents that classify and draft a learning | Moved to the main context 2026-10-01 (`075bac81`) | They never had the conversation ([A5](#a5)) |
| Asking the user for Full or Lightweight, and for session history | Removed 2026-07-11 (`7f86be9d`) | The agent can see the context budget; nobody can know the payoff ([`modes.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/modes.md#L17)) |
| Fixed Rails-era vocabulary | Opened 2026-08-15 (`1d48b74e`) | Documents the repo's own searches could not find ([A7](#a7)) |
| Search all guidance for contradictions | PR closed, bounded version merged | No stopping point ([A11](#a11)) |
| Evidence scouts in `ce-ideate` | Removed after a 48-run eval | No quality gain, about 2.5x the tokens on Claude ([B6](#b6)) |
| Shared repo-profile cache | Added 2026-06-29, removed 2026-07-17 (`c184234b`, 7,150 lines deleted) | `AGENTS.md` now forbids a generic repo profile ([`AGENTS.md` L256](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L256)). On one planning task the run without the cache was about 12% faster, opened fewer files and reached the same design; run count and model are not stated ([PR #1172](https://github.com/EveryInc/compound-engineering-plugin/pull/1172)) |
| Hook text authorizing subagent dispatch | Added 2026-07-29, removed 2026-08-20 | A workaround with a stated exit condition, removed after nine test invocations all dispatched, five of them without the text ([`harness-agent-gate-workaround.md` L26-30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/harness-agent-gate-workaround.md#L26-L30)) |
| A worktree for each parallel worker | Replaced by five conditions | Forced serial runs on hosts without isolation ([B3](#b3)) |
| Total-line floor for full review | Replaced by executable non-test lines | Nearly every change cleared it ([B5](#b5)) |
| Continuous confidence scores | Replaced by five anchors | False precision ([C6](#c6)) |
| Length caps on confirmations | Replaced by a salience rule | Caps did not control length ([C5](#c5)) |
| Delegating plan execution to Codex (`ce-work-beta`) | Removed 2026-06-26, later rebuilt in another form | Removed as an unmaintained experiment ([`2026-06-26-001-chore-remove-ce-work-beta-plan.html`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-26-001-chore-remove-ce-work-beta-plan.html)). Its measurements were kept: break-even only around 5-7 units, 1.7-2.2x slower ([`codex-delegation-best-practices.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/best-practices/codex-delegation-best-practices.md#L39)) |
| `ce-compound-refresh` as its own skill | Merged into `ce-compound` 2026-11-02; the old name is a shim | Notice says it will go away ([`ce-compound-refresh/SKILL.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound-refresh/SKILL.md#L19)) |

**On standalone agents.** The reason is portability and a smaller public surface, not quality; I found no claim that typed agents work worse. CEK uses typed agents and also ships bundles for Gemini and Antigravity, so the install problem may apply to it. The usual argument for typed agents, tool limits and a model in frontmatter, is unused today: none of the `sadd` and `sdd` agent files sets `tools:` or `model:`.

## 6. Weak spots

1. **The bug track is never searched by the debugger.** `ce-debug` does not read `docs/solutions/` ([A8](#a8)). This is the largest hole in the loop.
2. **Finding the right learning has no eval.** Capture, form choice, refresh and trigger all have scenarios. The one eval of the researcher tested stale labels only ([PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093)).
3. **The four researcher copies have drifted.** `applies_when` matching for learnings exists only in the `ce-plan` copy. The `ce-code-review` copy uses it for packs only, and `ce-ideate` and `ce-optimize` lack it. A knowledge-track lesson indexed mainly by its situation is easier to miss there.
4. **Search fields carry little signal in their own store.** `component` is `tooling` in 41 of 82 documents and `development_workflow` in 20. **My reading:** title, tags and `applies_when` do the work.
5. **Their authoring standard contradicts their loop.** It still says "Put the cheap full gate in the caller and repeat the no-yield boundary in the skill" ([`portable-agent-skill-authoring.md` L171](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/portable-agent-skill-authoring.md#L171)), six weeks after that was reversed. `lfg` also still says "the same counterfactual applies" on its debug route ([`debug-return.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/debug-return.md#L24)).
6. **A learning points at the wrong file and nothing noticed.** One says the rule lives in `skills/ce-compound-refresh/SKILL.md` ([`bound-contradiction-checks-to-named-guidance.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/bound-contradiction-checks-to-named-guidance.md#L19)). That file is now a 24-line shim. The path still exists, so a check that only tests paths cannot catch it.
7. **Two documents disagree on who reads learnings.** `ce-help` says "the next round's brainstorm and plan read what it captured" ([`ce-help/SKILL.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-help/SKILL.md#L33)). The packs guide says the brainstorm scout does not ([`packs.md` L356](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/packs.md#L356)).
8. **`critical-patterns.md` has readers and no writer.** The researcher checks for it on every run ([`learnings-researcher.md` L116-118](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/agents/learnings-researcher.md#L116-L118)). No skill I read creates it, and this repo has no `patterns/` folder.
9. **Capture cost is asserted.** Full mode is "the right choice for essentially every documented learning" because its cost is "small next to the engineering work" ([`modes.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/modes.md#L19)). No figure is given, and Full reads about ten references.
10. **Small samples.** Many results are one to three trials per cell, graded by a model, on fixtures the authors wrote. They usually say so. Treat them as direction.
11. **Compliance prose is heavy.** The same scratch-root shell block and question-tool paragraph recur across many skills. Most of it exists for Windows, Codex and similar hosts. Copy it only for a host CEK has seen fail.

## 7. Candidates to adopt in CEK

Ordered by expected value for the continuous-learning plugin, then for the rest.

| # | Change | Based on |
|---|---|---|
| 1 | Give the plugin a two-part gate. Trigger: the work corrected a wrong belief about how something behaves. Bar: the counterfactual, applied inside the skill. Treat writing nothing as success | [A1](#a1), [A2](#a2) |
| 2 | Add a form ladder in front of `memorize` and the judge's rule generation: proven test or lint rule, path-scoped rule in `.claude/rules/`, on-demand document, always-loaded line last | [A3](#a3) |
| 3 | Draft lessons in the main context. Use a subagent only for the duplicate search | [A5](#a5), [B1](#b1) |
| 4 | Make the duplicate check a recurrence signal. On a repeat, move the lesson to a stronger form, validate it, then cut the old note | [A4](#a4) |
| 5 | Search the store where work starts, and include debugging: `sdd` research, `review`'s historical-context agent, `kaizen:root-cause-tracing`. Pass a work-context block and return at most five findings | [A8](#a8) |
| 6 | Put `applies_when`, `retire_when` and a stale state on stored lessons from the first version | [A7](#a7), [A11](#a11) |
| 7 | Add a rule audit over `.claude/rules/` and `CLAUDE.md` with the five verdicts. In this repo 3 of 13 rules have no `paths:` and load in every session | [A13](#a13) |
| 8 | Check written claims with a small script: paths exist, line numbers are in range, links resolve | [A6](#a6) |
| 9 | Evaluate the plugin with rules that cannot be inferred from the repo, a plain `CLAUDE.md` arm, and a clean session where the right answer is to propose nothing | [A15](#a15), [A13](#a13) |
| 10 | Move stop rules and boundaries to the top of the three largest `sadd` and `sdd` skills, and move phase detail into required reads | [D3](#d3) |
| 11 | Set `disable-model-invocation` on skills only a user starts. First list the ones other skills or hooks call | [B8](#b8) |
| 12 | Search `sdd` prompts for prose that asks for more, then size unrequested mechanisms with the two-condition test. Whether `sdd` overbuilds is a hypothesis to test first | [C1](#c1) |
| 13 | Benchmark the `review` agents on reversed bug-fix commits, scoring detection and assertion separately | [E3](#e3) |
| 14 | Run `do-in-steps` against inline execution on a chained task and compare tokens and quality | [B1](#b1) |
| 15 | Record settled decisions with the rejected alternative, and keep reviewers blind to them | [C2](#c2) |

Illustration (not from the repo) of candidates 1, 2 and 6 as one stored lesson:

```markdown
---
title: withRetry may wrap only idempotent calls
applies_when:
  - adding a retry around a call to a payment or messaging API
problem_type: logic_error
symptoms: ["customer charged twice after a timeout"]
retire_when: "the payment client sends idempotency keys itself; check its changelog"
held_by: tests/payments.test.ts   # the check that enforces it, if one exists
---
```

## 8. Proposed split for follow-up research

**Done on 2026-12-24.** Each group has its own report, linked in section 1. An eighth covers the learning-loop scripts. The proposal is kept as a record. Leads that turned out wrong:

- Group 2: `ESCALATE:` exists only in document review.
- Group 3: `ce-debug/references/defense-in-depth.md` was deleted on 2026-10-28.
- Group 4: `contract.py` does not check contributors' work.
- Group 5: the receipt is the adapter's own report and does not decide independence.
- Group 7: the exercises in `check-in.md` were removed in September 2026.

Seven groups. Line counts are markdown lines unless noted. "Read" means by me in this pass.

### Group 1. From vague request to right-sized plan

- **Question:** how does an open request become a plan that is neither thin nor overbuilt, and where does the human decide?
- **Paths:** `skills/ce-ideate` (2,427), `skills/ce-brainstorm` (2,455), `skills/ce-plan` (4,532). Start with `ce-plan/references/{intake,research,structure,deepening-workflow,final-review,plan-handoff,synthesis-summary}.md`, `ce-brainstorm/references/{phase-0,dialogue,approaches,brainstorm-sections}.md`, `ce-ideate/references/{scope-gates,post-ideation-workflow}.md`. Packs: `tests/skill-eval-cell/packs/{ce-plan-sizing,ce-brainstorm-scope,ce-ideate-run-scaling}.md`. One real chain: a recent `docs/plans/*-plan.md`.
- **Read:** the three `SKILL.md` files, `settled-decisions.md`, half of `plan-sections.md` and `divergent-ideation.md`, part of `research.md` and `grounding.md`, and the lessons on sizing, confirmations and scouts.
- **Found:** [B6](#b6), [C1](#c1) to [C5](#c5).
- **Leads:** the critique step after ideation and how rejection is recorded; the claim verifier in brainstorm Phase 2.6; the vocabulary lens for users who lack a field's terms; what "deepening" adds and what stops it; `reasoning-elevation.md`, which sends only authoring to a stronger model.
- **Links:** `ce-doc-review` belongs to group 2. `ce-prototype` belongs to group 7.

### Group 2. Review as evidence, not opinion

- **Question:** how are reviewers chosen, how do findings survive or die, and what reaches the user?
- **Paths:** `skills/ce-code-review` (3,215), `skills/ce-doc-review` (2,473), `skills/ce-simplify-code` (271). Priority: `action-class-rubric.md`, `subagent-template.md`, `finish-merge.md`, `validator-batch-template.md`, `depth-paths.md`, all personas, and `synthesis-and-presentation.md` (339), `walkthrough.md` (306). Scripts: `findings-mechanics.py`, `review-scope.py`. History: `docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md` (211) and the review eval reports of 2026-09-04, 09-07, 09-09 and 09-15.
- **Read:** the three `SKILL.md` files, `persona-catalog.md`, the depth gate, `persona-selection.md`, part of `depth.md`, `test-value-reviewer.md`, and five lessons.
- **Found:** [B5](#b5), [C6](#c6), [E3](#e3).
- **Leads:** the validator that rechecks merged findings; which merge work a script does instead of a model; the `ESCALATE:` entry that turns a lite review into a full one; the audit that found three rules copied into three personas each; suppression of findings against settled decisions.
- **Links:** cross-model workers go to group 5. Applying findings goes to groups 3 and 4.

### Group 3. Execution and hand-offs

- **Question:** how is a plan executed so that every step leaves evidence, and how does control return between skills?
- **Paths:** `skills/ce-work` (1,179), `skills/lfg` (664), `skills/ce-debug` (490), `skills/ce-worktree` (54). Priority: `implementation-loop.md`, `return-to-caller.md`, `shipping-workflow.md`, `multi-pr-delivery.md`, `lfg/references/{intake,plan-brief,work-return,task-visibility,shipping}.md`, `ce-debug/references/{investigate,fix,defense-in-depth}.md`. Also `docs/brainstorms/2026-09-13-lfg-front-half-proposal.md` (667) and packs `ce-work-sizing.md` (488), `lfg-stage-cost.md` (181), `ce-debug-sibling-sites.md`.
- **Read:** the four `SKILL.md` files, `execution-strategy.md`, `worker-model.md`, most of `review-followup.md`, part of `investigate.md`.
- **Found:** [B1](#b1) to [B4](#b4), [B8](#b8), [C7](#c7).
- **Leads:** the verification-evidence fields a worker must return; proof-first against characterization-first tests; measured cost per `lfg` stage; one plan shipped as several PRs, which is close to the example in your brief.
- **Links:** PR watching goes to group 4. `ce-work` on another model goes to group 5.

### Group 4. Unattended operation and PR babysitting

- **Question:** what makes it safe to run without a person, and how do loops know when to stop?
- **Paths:** `skills/afg` (694, plus 6,822 lines of Python), `skills/ce-babysit-pr` (768, plus the 3,677-line `pr-snapshot`), `skills/ce-resolve-pr-feedback` (863), `skills/ce-commit-push-pr` (774), `skills/ce-commit` (73). Notes: `docs/plans/babysit-non-convergence-detection.md` (89), `docs/plans/pipeline-mode-contract-and-lfg-babysit-consolidation.md` (115), the seven `*afg*` plans, `docs/guides/afg.md`. Lessons: `watch-loops-need-a-blocked-external-terminal-state`, `github-clean-after-base-moves-needs-no-wait`, `agents-sharing-a-machine-need-one-fair-line-and-a-current-reading`.
- **Read:** the five `SKILL.md` files, most of `afg`'s `run.md` and `motions.md`, part of the landing-gate and liveness lessons.
- **Found:** [B9](#b9), [C7](#c7).
- **Leads:** how churn is detected when each fix triggers a new comment; the rubric that decides which review comments deserve a fix; the question ladder and recorded owner decisions in `afg`; budget allowances; what `contract.py` checks for outside contributors.
- **Links:** `lfg` internals are group 3.

### Group 5. Independent and cross-model judgment

- **Question:** when do several candidates or models beat one, and how is independence proven?
- **Paths:** `skills/ce-pov` (1,061), `skills/ce-bakeoff` (131), `skills/ce-optimize` (1,789, plus `decide.mjs`), and the cross-model parts of other skills: `ce-code-review/references/cross-model-review.md` (195), `ce-doc-review/references/cross-model-review.md` (215), `ce-work/references/cross-model-execution.md` (193). Lessons: `benchmark-review-peer-model-and-reasoning-tier`, `requested-vs-verified-model-identity`, `detached-job-lifecycle-for-delegated-work`, `cross-harness-cross-model-tool-invocation`, `dispatch-script-failure-degrade-outcome-not-boundary`. Report: `docs/plans/2026-07-18-adversarial-peer-benchmark-report.md` (123, superseded).
- **Read:** the three `SKILL.md` files, `judging.md`, `candidates.md`, a third of `loop.md`, the start of `cross-model-panel.md` (603 in total), and the first three lessons in part or full.
- **Found:** [B7](#b7), [E3](#e3).
- **Leads:** how the panel reconciles disagreement over rounds; the receipt that proves which model answered; `ce-optimize`'s judge template and its rule that a gain must beat the spread; whether any eval compares bake-off with a single good attempt.
- **Links:** closest to CEK's `sadd`. Compare with its meta-judge and debate skills.

### Group 6. How they write and test prompts

- **Question:** which authoring and eval practices should CEK's `customaize-agent` adopt?
- **Paths:** `.agents/skills/ce-skill-work/references/` (226), `tests/skill-eval-cell/` (README, `scenarios.md`, `grade.ts`, `judge.ts`, `replay/`, 3,269 lines of packs), `tests/skill-conventions.test.ts`, `docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md` (362), and the 18 unread skill-design lessons (1,186): `agents-sharing-a-machine-need-one-fair-line-and-a-current-reading`, `arguments-token-is-claude-only-in-skill-bodies`, `bundled-script-path-resolution-across-harnesses`, `ce-doc-review-calibration-patterns`, `cli-output-buffering-for-progress-detection`, `codex-login-shell-bypasses-path-shimmed-eval-fakes`, `cross-harness-cross-model-tool-invocation`, `dispatch-script-failure-degrade-outcome-not-boundary`, `eval-fixtures-signal-in-every-surface`, `git-workflow-skills-need-explicit-state-machines`, `github-clean-after-base-moves-needs-no-wait`, `grading-live-delegation-evals-from-host-session-logs`, `multi-surface-output-needs-a-shared-rendering-floor`, `narrowed-edit-scope-exposes-unnamed-catalog-tells`, `pass-paths-not-content-to-subagents`, `prose-cannot-validate-caller-control-data-byte-for-byte`, `watch-loops-need-a-blocked-external-terminal-state`, `web-citations-need-search-results-excluded`.
- **Read:** the authoring standard, `ce-skill-work/SKILL.md`, `evaluate.md`, 33 of the 51 lessons in full or part, two packs, the harness README.
- **Found:** [A17](#a17), [D1](#d1) to [D5](#d5), [E1](#e1), [E2](#e2), [E4](#e4).
- **Leads:** `replay/`, which freezes a repo at a past commit and grades against the bugs reviewers really caught; judged conversations with a simulated user; which kinds of prompt text the CI guards pin; `respond-to-review.md` for handling review bots.
- **Links:** share the lessons on GitHub state and shared machines with group 4, and those on cross-model tools with group 5.

### Group 7. Working with the human

- **Question:** how does the plugin get good judgment out of a person with little of their attention?
- **Paths:** `skills/ce-prototype` (371), `skills/ce-polish` (1,270), `skills/ce-dogfood` (419), `skills/ce-explain` (343), `skills/ce-noslop` (117), `skills/ce-handoff` (190), `skills/ce-strategy` (387), `skills/ce-product-pulse` (539), `skills/ce-help` (231), `skills/wtf` (34), `skills/ce-test-browser` (293).
- **Read:** all `SKILL.md` files, the pattern list of `ce-noslop` (clipped), part of `ce-handoff/references/create.md`.
- **Found:** [C5](#c5), [C8](#c8).
- **Leads:** the full `ce-noslop` catalog and `terminology.md`, which match the maintainer's own test for useful advice; the pushback rules in `ce-strategy/references/interview.md`; prototype annotation and the `decisions.md` capsule; personas as judges in `ce-dogfood`; teaching exercises in `ce-explain/references/check-in.md`.
- **Links:** `ce-prototype` writes back into group 1's plan file.

### Not worth a follow-up

- **The learning loop.** Covered here. Two gaps only if you copy the mechanism: the scripts (`retro-state.py`, `sweep-state.py`, `packs-resolve.py`, the session extractors) and `ce-sweep`'s source adapters.
- **`src/`, `docs/specs/`, `site/`, release and CI tooling, Windows support.** Specific to shipping one plugin to a dozen harnesses.
- **`ce-proof`, `ce-promote`, `ce-riffrec-feedback-analysis`, `ce-test-xcode`.** Tied to particular products.
- **`docs/plans/` and `docs/brainstorms/` in bulk** (about 52,000 lines). Read single plans when a group needs a reason.
