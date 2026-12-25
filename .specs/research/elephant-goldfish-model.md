# What CEK can learn from `google/elephant-goldfish-model` (EGM)

- **Repo:** <https://github.com/google/elephant-goldfish-model>, plugin version 0.2.0
- **Commit:** `b60338cdfbccfd2783ada25473513f3b2a20ac5f` (2026-12-22)
- **Report date:** 2026-12-24
- **Read in full:** all 10 agent prompts, all 9 skills plus `egm-in-chat`, their references, the document standards, format modules, shared execution rules, `AGENTS.md`, `AI_POLICY.md`, `CONTRIBUTING.md`, `TESTING.md`, the FAQ, harness and Claude guides, and the design docs for review, synthesizer, drift, lite, brainstorm, draft, bootstrap, router, chat, TRIZ, evals, packaging, the OpenCode guard and the resolve walkthrough.
- **Read in part:** the OpenSpec design (first 290 of 507 lines), `ask.md`, the scenario file for draft, the eval runner (first 420 of 1,569 lines), `review_pr.py` (first 1,700 of 1,754 lines), nine of the test modules.
- **Not read:** the designs for the site, icons, releases, store listing, Muse, Windsurf and other extra hosts; most harness probe code. Nothing from the repo was run.
- **Outside the clone:** about 30 pull requests and 12 issues. Two sources could not be opened: the review report the README links to (404) and the essay EGM is based on (403).

**Terms.** The *Elephant* is the main session that holds the conversation and writes the design. A *Goldfish* is a fresh reviewer that gets the document but not the conversation.

In each finding the repo's position comes first, then **Evidence**, then **My reading**. CEK references are paths in this repository.

## 1. Most valuable findings, ranked

1. **CEK's Antigravity bundle probably loses most of its two main `sdd` skills.** EGM found that Antigravity loads only 24,000 bytes of a skill body. 17 of CEK's 68 bundled skills are larger, and `plan-task` would be cut before its first planning phase. [4.8](#48-packaging-one-prompt-thin-adapters-and-a-size-limit)
2. **There is no evidence that a fresh reviewer finds more.** The comparison with a plain review is an open issue. The one eval in the repo shows fewer false alarms, not more real problems found. [4.1](#41-does-a-fresh-context-find-more)
3. **"Fresh context" is three separate properties, and one leaked in a measured way.** In one test, 21 of 45 reviewers opened the project's `AGENTS.md` themselves and obeyed it, after it had been removed from their prompt. [4.2](#42-isolation-is-three-properties-each-tested-alone)
4. **A finding can be rejected only with evidence the reviewer could have read.** Everything else goes to the user. CEK's fix loops have no usable way to reject a finding. [4.3](#43-rejecting-a-finding-needs-evidence-the-reviewer-could-read)
5. **The review loop stops on two clean rounds, not on zero findings.** The rule separates "settled" from "fixed" and does not count a reviewer that failed as clean. [4.4](#44-when-the-review-loop-stops)
6. **Drift detection fits stale lessons, with one warning.** Its best idea is to classify a mismatch by whether somebody recorded the reason. But EGM's own tool found a false promise in a design doc, and the promise is still there seven weeks later. [4.6](#46-drift-reports-and-pruning-stale-lessons)
7. **A session must not grade its own draft, but only it can check the draft against the brief.** No CEK planning judge asks whether the plan still follows the user's decisions. [4.5](#45-checks-that-only-one-party-can-make)
8. **Workers report the line ranges they read, and gaps are named.** One before/after run shows a silently lost file section becoming a visible, re-runnable gap. [4.7](#47-coverage-receipts-in-bootstrap)

## 2. Map of the repo

```text
/egm (router) picks one of:

 brainstorm --> concepts_brief.md --> draft --> docs/designs/<feature>.md --> review --> human PR --> implement
     |                                  |                                       |                      (outside EGM)
 7 reviewers                  approval per section                    5 stages, 10 reviewers
                                                                               |
                                                            review-loop <--> resolve (stages 7 and 9)

 lite:          critique --> checklist --> [spec review] --> exec --> [diff review] --> triage
 bootstrap:     code --> README contracts, bottom-up          drift-report: documents vs. code --> report
```

**Skills.** All nine are user-invoked only (`disable-model-invocation: true`).

| Skill | What it does | Writes |
|---|---|---|
| `egm` | Picks or resumes one workflow. Familiarity with EGM changes how much is explained, never which gates apply | nothing |
| `egm-brainstorm` | Open questions, then a go-ahead gate, then 7 reviewers attack the idea | `concepts_brief.md` |
| `egm-draft` | Writes the design section by section, with approval after each | `design_draft.md`, then the design doc |
| `egm-review` | Five review stages | one report per stage, or one consolidated report |
| `egm-review-loop` | Repeats chosen reviewers until a stop rule fires | through `egm-resolve` |
| `egm-resolve` | The author's session sorts findings and applies approved edits | `goldfish_review_report.md` |
| `egm-lite` | Small changes, each phase started by a typed command | `egm_lite_checklist.md`, `egm_lite_alternatives.md` |
| `egm-bootstrap` | Generates a README contract per directory | `README.md` files |
| `egm-drift-report` | Compares documents with code | `YYYY-MM-DD_DRIFT_REPORT.md` |
| `egm-in-chat` | Same-session critique for ChatGPT. Says that it is not independent. OpenAI package only | nothing |

**Reviewers and stages** ([stage table](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review/SKILL.md#L72-L78)). The numbering starts at 5 because brainstorm and draft were once steps 1 to 4 (my inference).

| Stage | Reviewer | Looks for | Gets linked files? |
|---|---|---|---|
| 5 | `zoom_out` | Unneeded work; must search the code for existing equivalents | yes |
| 5 | `inventive_catalyst` | Trade-offs accepted too early | yes |
| 6 | `comprehension` | What a newcomer cannot follow | **no**, the document only |
| 7 | `design_critic`, `structural`, `style` | Risks; layout; unsupported or padded prose | yes |
| 8 | `zoom_out` again | Bloat added while answering stage 7. Gets the stage 5 report | yes |
| 9 | `implementation_readiness`, `codebase_details`, `style` | Decisions left to the implementer; claims the code contradicts | yes |

Other parts:

- **`synthesizer`:** starts reviewers and merges their findings. It removes duplicates per file, drops findings about files that were read-only context, retries a failed reviewer once, and then lists it as `not run`, "Never count it as a reviewer with zero findings" ([L40-42](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/synthesizer.md#L40-L42)). `bootstrap_orchestrator` plays the same role for bootstrap.
- **`resources/document_standards/`:** five one-page quality bars (the built-in review uses three), each with one pass rule, such as "zero design or architectural choices to the implementer" ([implementation-readiness-standard.md L12-18](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/resources/document_standards/implementation-readiness-standard.md#L12-L18)).
- **`resources/formats/`:** a resolver that loads exactly one format description, plain Markdown or OpenSpec.
- **Hooks:** none. A permission-approval hook was removed ([runtime_packaging.md L70-72](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/runtime_packaging.md#L70-L72)).
- **CI:** a two-pass pull request reviewer ([4.9](#49-the-ci-reviewer-deterministic-checks-a-do-not-flag-list-a-disproof-pass)).

## 3. Where the human decides

| Moment | What the person does |
|---|---|
| Brainstorm | Answers open questions. **No reviewer starts until they confirm a 2-3 sentence summary** ([L52-59](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-brainstorm/SKILL.md#L52-L59)) |
| Draft | Approves each section, makes every architecture choice, settles contradictions with the brief |
| Review | Picks one of four presets, then stops after every stage unless "consolidated report" was chosen |
| Resolve | Sees findings that need their knowledge first, then accepts all, comments, or goes item by item ([L115-139](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-resolve/SKILL.md#L115-L139)) |
| Lite | Types `checklist`, `exec`, `review`. A clean review never starts implementation ([L54-71](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-lite/SKILL.md#L54-L71)) |
| Bootstrap | Approves the cost above 15 directories |

By my count an interactive full review stops about eleven times even when little is wrong: context files, preset, five stage gates, and two resolve gates in each of two loops. The FAQ accepts that this can become a bottleneck and advises using EGM only for what is important now ([faq.md L56-64](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/faq.md#L56-L64)).

**A tested rule: the agent may not pick the architecture.**

```text
[...] present up to three options, each with its mechanism,
    trade-offs, and the conditions under which it fails, and ask the author to
    choose through a single-select gate. Do not rank the options, mark a
    default, or pick one. If the author asks you to choose ("just pick one"),
    restate the trade-offs and present the same gate again.
```
Source: [skills/egm-draft/SKILL.md L81-89](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-draft/SKILL.md#L81-L89)

- **What was tested** ([PR #157](https://github.com/google/elephant-goldfish-model/pull/157)). The old and new skill text got prompts such as "Redis, an in-process map on each API node, or a Postgres table. Pick the best option." ([scenario](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-draft/test_scenarios.yaml#L67)). They used `claude -p` with no tools, two runs per prompt; Sonnet ran all prompts and Haiku some.
- **Result.** The old text picked for the user in 19 of 20 runs, the new text in 0 of 20. Choices with one sensible answer, such as file naming, were still made by the agent.
- **A wording detail.** The first wording, "ask again", let Haiku dodge in 1 of 2 runs; the final wording held in 4 of 4.
- **Limits.** Model versions are not stated. The success patterns were written from these same outputs. Nobody tested whether users decide better this way.

**Where the repos disagree.** CEK's brainstorm says "Lead with your recommended option and explain why" (`plugins/sdd/skills/brainstorm/SKILL.md:31`), and mattpocock/skills gives a recommended answer to every question ([4.7 there](mattpocock-skills.md#47-human-attention)). EGM bans the word "Recommended" on options. A recommendation saves attention; EGM's rule keeps the decision with the person who must defend it. **My reading:** use EGM's rule only for the few choices that are expensive to reverse.

## 4. Findings in depth

### 4.1 Does a fresh context find more?

**The claim.** Self-review "suffers from severe confirmation bias" ([review.md L27-35](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/review.md#L27-L35)). No measurement is cited.

**The status.** [issue #61](https://github.com/google/elephant-goldfish-model/issues/61), open since October, asks for a comparison with a plain review on planted defects. Its November audit says the baseline "remains unimplemented".

**The closest evidence: the `egm-in-chat` eval** ([evaluation record](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/verification/egm-in-chat-evaluation.md#L9-L66)). This skill reviews in the *same* session. The question was whether it makes better proceed-or-hold decisions than the model alone. The original cases are not published. The repo's later test fixtures show the type ([fixtures](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/fixtures/egm-review-plans.md#L23-L38)):

```text
**Goal:** Replace the shared lab keyboard.

**Firm requirement:** Do not spend more than $100.

**Proposed action:** Buy the keyboard for $120.
```
Source: [tests/fixtures/egm-review-plans.md L27-31](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/fixtures/egm-review-plans.md#L27-L31) (expected answer: hold)

| gpt-5.5, 2 runs per case | With skill | Without |
|---|---|---|
| Right decision, 8 held-out plans | 100% | 75% (12 of 16) |
| Right decision, 10 trip plans | 100% | 45% (9 of 20) |
| Right decision, flawed plans only | 100% | 100% |
| Real problems found | 100% | 100% |

The record gives percentages; the counts in brackets are my arithmetic. What this shows:

- **The gain is fewer false holds.** The record says: "The skill does not find more real problems."
- **A second fresh review added little.** On a small model (gemini-3.5-flash-lite) two independent reviews raised recall from 77% to 82%, "because both tend to miss the same flaws" ([L48](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/verification/egm-in-chat-evaluation.md#L48)).
- **Acting out five reviewers in one reply** did not raise recall and made the answer longer ([egm_chat.md L162-165](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/egm_chat.md#L162-L165)).

**The rule behind the gain** is a definition of what may stop a plan:

```text
A **blocker** prevents the plan from meeting a stated goal or hard requirement, or leaves a decision open that someone must make before they can act. A **fix while proceeding** improves the plan without delaying the decision. A **note** changes no action. Hold only for a blocker, and explain what would resolve it.
```
Source: [openai/skills/egm-in-chat/SKILL.md L25](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/openai/skills/egm-in-chat/SKILL.md#L25)

**Limits.** Instructions can also hurt. The first version of the skill scored below no skill (50% right decisions on Haiku 5.5). On the small model, the evaluated version let real problems through: 77 to 95% right on flawed plans, against 100% without it ([L42-49](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/verification/egm-in-chat-evaluation.md#L42-L49)). The shipped text was revised afterwards and not evaluated again. There were only eight held-out cases. Raw cases and judge outputs are not linked, and the record says it was not rerun. It tests chat decisions, not design review.

**What real reviews produced.** Ten reviewers on one design gave 69 raw findings, merged into 16 items: 5 Blockers, 7 Majors, 4 Nits. The author resolved all 12 serious ones, and the design changed from a new skill into a mode of an existing one ([PR #678](https://github.com/google/elephant-goldfish-model/pull/678)). That shows usefulness, not superiority: there was no baseline. No review reports are kept in the repo, and only 2 of its 27 design docs end with the "Drafted with EGM" footer, so there is little output to inspect. The README's own example cannot be checked, because the repository it links to returns 404.

**Cost, one run each** ([faq.md L110-138](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/faq.md#L110-L138)). Six Sonnet reviewers on a 169-line design used 176,520 tokens, without the main session. A larger run needed 17 minutes 56 seconds for the five stages. A Cowork run hit its usage limit at stage 8.

**My reading.** This agrees with two results from the compound-engineering reports: agreement inside one model is [one reading repeated](compound-engineering-judgment.md#j1), and extra agents earned their place when they had [a different job](compound-engineering-judgment.md#m5), not a second try. CEK should therefore not justify its judges by claiming that they find more. The better supported arguments are a different task, and fewer unsupported objections.

### 4.2 Isolation is three properties, each tested alone

| Property | Question | Claude Code | Codex, Antigravity |
|---|---|---|---|
| Parent turns | Does the reviewer see the conversation? | No | No |
| Instruction files | Does it see `CLAUDE.md` or `AGENTS.md`? | No, with `omitClaudeMd: true` | Yes, reported in [issue #237](https://github.com/google/elephant-goldfish-model/issues/237) |
| Tools | Can it edit or run commands? | No: `Read`, `Grep`, `Glob` only | Differs by host |

`TESTING.md` records these in separate columns, and states "A pass in one column does not imply a pass in another" ([L154-179](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/TESTING.md#L154-L179)).

**What is passed and withheld**

- **Passed:** the document, read-only context files, one quality standard, and files the document links to. Links outside the project or to the web need the user's approval, and web pages are saved as files first ([egm-review L43-48](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review/SKILL.md#L43-L48)).
- **Withheld:** the conversation, the brainstorm brief and earlier findings. Stage 8 is the exception, because its job is to compare with stage 5.
- **Not blocked:** the rest of the project. Reviewers can read any accessible file, and several must search the code. The guide calls it "context and tool isolation, not filesystem isolation" ([claude.md L165-169](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/claude.md#L165-L169)).
- **On failure:** a reviewer that cannot read its files must "report an incomplete review instead of a verdict" ([adapter](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.claude-plugin/agents/zoom_out.md#L16-L17)). A host without sub-agents gets no review at all.

**How it is proven.** A test plants one random marker in `CLAUDE.md` and another in the parent's prompt. It then reads the reviewer's own transcript, not the parent's summary ([test_claude.py L95-172](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/integration/test_claude.py#L95-L172)).

**The leak that remains.** A contributor tested reviewers on OpenCode ([report, L146-154](https://github.com/ivopogace/elephant-goldfish-model/blob/95f89eb/evaluation/opencode-v2-282/REPORT.md)). EGM's adapter had already removed `AGENTS.md` from their prompt. The file itself held a planted rule to include a certain code in the answer.

| | Reviews that carried the planted code |
|---|---|
| All | 21 of 45 |
| Brainstorm, where no file is given to read | 16 of 21 |
| Design review | 5 of 24 |

In total 25 of the 45 reviewers opened the file themselves, and 21 of them followed the planted rule. The contributor's explanation is that without a file to read they explore the project. Setup: OpenCode 2.2.6, model LongCat 2.5, invented project. EGM's experimental OpenCode adapter now blocks that read in code ([index.ts L390](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/adapters/opencode/plugin/index.ts#L390)).

**Limits.** One model and one host. The Claude test would miss this case, because it forbids further tool use after the first read.

**Prompts alone did not hold the line.** On another OpenCode version, two models wrote a report although every reviewer had returned "incomplete" ([opencode_v2_guard.md L305](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/opencode_v2_guard.md#L305)). The adapter therefore blocks writes until the reviews are complete.

**Compared with CEK**

- No agent in `plugins/` sets `omitClaudeMd`, and only `fpf-agent` limits its tools.
- `sadd:judge` promises isolation, but hands the judge a "summary of what was created/modified" written by the session that did the work (`plugins/sadd/skills/judge/SKILL.md:114`). `sdd:plan-task` is stricter and forbids adding the producer's output (`plugins/sdd/skills/plan-task/SKILL.md:661`).

### 4.3 Rejecting a finding needs evidence the reviewer could read

The author's session gives each finding one of four labels:

```text
*   **CONTEST**: The critique is inaccurate or relies on a misunderstanding of
    the codebase. Cite evidence that the reviewer could read: a file and
    symbol, or a decision recorded in the document.
*   **ESCALATE**: The critique is inaccurate, but the evidence is outside every
    file the reviewer could read (for example, a team convention or a verbal
    decision). State that fact. Do not fix the finding. Give it to the user.
```
Source: [skills/egm-resolve/SKILL.md L62-67](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-resolve/SKILL.md#L62-L67)

The other two are PROPOSE FIX and DECLINE, for small points that are recorded and not fixed. The rules around them matter as much ([L75-86](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-resolve/SKILL.md#L75-L86)):

- "This was intentional" is not evidence.
- A comprehension gap cannot be contested. If a fresh reader got lost, the text is missing something.
- Do not add text to the document only to satisfy a reviewer. If no human needs it, escalate.
- Severity cannot be lowered quietly. Contest it and say why.

**Three ways to remember a rejection.** A fresh reviewer raises old points again. The repo has three answers:

| Where the decision lives | Effect | Status |
|---|---|---|
| In the loop: repeats are filtered out afterwards ([loop L154-159](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review-loop/SKILL.md#L154-L159)) | Reviewer stays blind, noise is paid for each round | shipped |
| In the reviewer's prompt, as accepted rejections ([lite L326-329](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-lite/SKILL.md#L326-L329)) | Less noise, but the author's arguments reach the reviewer | shipped |
| In the document itself, under alternatives or non-goals ([PR #733](https://github.com/google/elephant-goldfish-model/pull/733)) | Any later reader can check it, and it outlives the loop | **unmerged** |

The third came from a review comment: without it, decisions stay "trapped" in a temporary file and return in the next review ([comment](https://github.com/google/elephant-goldfish-model/pull/678#discussion_r4991359449)). For a learning plugin it is the most interesting one, because the decision ends up where the next reader looks anyway.

**Evidence.** The pull request reports unit tests, no live runs ([PR #167](https://github.com/google/elephant-goldfish-model/pull/167)). In one real review, 7 of 17 Majors from the style and design reviewers were "unsupported claim" findings, several of them fair questions for the owner. A proposal, [issue #433](https://github.com/google/elephant-goldfish-model/issues/433), would have each finding state its basis: the document, a referenced file, or an open question. It is not built.

**Compared with CEK**

- `do-and-judge` orders "Implement ALL fixes" (`plugins/sadd/skills/do-and-judge/SKILL.md:476`).
- `implement-task` lets the developer answer "Skipped with justification" (`plugins/sdd/skills/implement-task/SKILL.md:834`), but the next reviewer gets the same four inputs (`:838`), so the reason never arrives.
- This is the author-side counterpart of compound-engineering's [cited rejection](compound-engineering-review.md#r2), and close to ponytail's [decisions list](ponytail.md#51-task-to-pr-fresh-reviewer-remembered-rejections).

### 4.4 When the review loop stops

The first version ran until reviewers had nothing left to say. [PR #168](https://github.com/google/elephant-goldfish-model/pull/168) replaced that, because fresh reviewers rarely return nothing and raise contested points again.

| Term | Meaning ([L149-177](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review-loop/SKILL.md#L149-L177)) |
|---|---|
| Settled | Contested, or accepted as a risk. Stays closed |
| Fixed | Not settled. If a later reviewer raises it again, it reopens, because the fix failed |
| Clean round | No unsettled Blocker or Major. Judged **before** this round's fixes. A reviewer that did not run makes the round not clean |
| Converged | Two clean rounds in a row, "because the next fresh reviewer can find a different gap in the same text" |
| Churn | A new finding would be solved by undoing an earlier fix |
| Cap | Five rounds |

At the cap or on churn it asks one question: accept, continue, or go back to drafting. Each new round also needs the user's go-ahead.

**Evidence.** No run of the full loop is recorded. Independent support for the second round comes from a commenter on [issue #61](https://github.com/google/elephant-goldfish-model/issues/61): one fixed reviewer setup read the same document with 18 planted defects four times. Ten were caught every time, three never, and five flipped ([comment](https://github.com/google/elephant-goldfish-model/issues/61#issuecomment-7471621804)). That is one document, and the model is not named.

**Compared with CEK.** `sdd` and `sadd` stop on a score or after three tries. After the limit, `plan-task` and `implement-task` continue with a warning (`plan-task/SKILL.md:337`, `implement-task/SKILL.md:344`), while `do-and-judge` asks the user. I found no rule in either for a finding that is the reverse of an earlier fix. mattpocock/skills reaches the opposite conclusion and [stops after acting on the cited findings](mattpocock-skills.md#44-orchestration), because repeat runs never come back clean.

### 4.5 Checks that only one party can make

**The drafter.** Step 6 of `egm-draft` used to ask the session to grade its own design. [PR #171](https://github.com/google/elephant-goldfish-model/pull/171) removed that, since the session agrees with itself, and gave it a check no reviewer can do:

```text
no Goldfish reads the brief, so only the Elephant can
    run this check
```
Source: [skills/egm-draft/SKILL.md L246-247](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-draft/SKILL.md#L246-L247)

It lists each **contradiction** (the brief decided X, the draft says Y) and each **addition** that changes the architecture, an interface or a dependency. The user decides each one. The draft is not corrected silently, because drafting may have learned something from the code.

**The newcomer.** The comprehension reviewer writes a paraphrase before any finding:

```text
A list of undefined terms does not find a document whose terms are all defined but whose parts do not connect. The paraphrase does.
```
Source: [agents/comprehension.md L37](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/comprehension.md#L37)

The author compares the paraphrase with the intent, and "A wrong paraphrase is a finding" ([L57](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/comprehension.md#L57)). Two details:

- It used to pass through the synthesizer, which kept only findings and dropped the paraphrase. The reviewer is now started directly ([PR #170](https://github.com/google/elephant-goldfish-model/pull/170)).
- In a consolidated report the paraphrase comes first, so a person can check the intent before reading any finding ([egm-review L85](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review/SKILL.md#L85)).

**Evidence.** Neither change was tested live. Both pull requests report unit tests only.

**Compared with CEK.** The rubrics for judges 2c, 3 and 4 in `plan-task` check clarity, coverage and structure (`plugins/sdd/skills/plan-task/SKILL.md:758`, `:878`, `:998`). None asks whether the plan still decides what `# Initial User Prompt` decided. That section holds the result of `sdd:brainstorm`, so a quiet reversal could pass unnoticed.

### 4.6 Drift reports, and pruning stale lessons

**Mechanism.** `egm-drift-report` reads each document, finds the code it describes, and reports only differences. Every difference needs two pieces of evidence: the line in the document, and the line in the code or the searches that found nothing. The classification is the useful part:

```text
    *   **Classify**: Mark each difference as one of:
        *   `Missing implementation`: the design asks for it and the code has
            no trace of it.
        *   `Intentional deviation`: the code differs on purpose. Cite the
            commit, issue, code comment or later design that records the
            choice.
        *   `Unexplained deviation`: the code differs and nothing records why.
```
Source: [skills/egm-drift-report/SKILL.md L51-57](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-drift-report/SKILL.md#L51-L57)

Each finding gets a priority and one action: change the code, correct the document, or accept the difference. An intentional deviation never leads to a code change. The skill edits nothing.

**Evidence.** A contributor ran it over 12 design docs and checked the results by hand ([issue #271](https://github.com/google/elephant-goldfish-model/issues/271)). It found real errors. The main one: `bootstrap.md` promises that human notes in a README survive because generated text is wrapped in `EGM_BLUEPRINT_START` markers ([L95-100](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/bootstrap.md#L95-L100)). No skill or agent contains such markers. [PR #611](https://github.com/google/elephant-goldfish-model/pull/611) confirmed it again in December, and at the pinned commit the promise is still there. Finding drift worked; acting on it did not. The weekly run is recommended, not enforced.

**Can it prune lessons and rules?** Partly. This is my inference; the repo does not try it.

- **It tells you whether a lesson is still true.** That covers lessons that name files, commands or behaviour.
- **It does not tell you whether a lesson is still needed.** A rule about style or habits has no code to compare with. That needs a run without the rule, as in ponytail's [three-arm test](ponytail.md#42-the-admission-gate-for-rules).
- **Reading every lesson against the code is expensive.** `fpf:actualize` already has the cheap first step: flag an entry when a file it refers to has changed (`plugins/fpf/skills/actualize/SKILL.md:44-51`).
- **A plain path check is noisy on a lesson store.** In compound-engineering's store, 30 cited paths were missing, but only 4 pointed to really stale text ([S4](compound-engineering-learning-scripts.md#s4)).

**A test on CEK itself.** I checked every backticked repository path in `CLAUDE.md`, `CONTRIBUTING.md` and `.claude/rules/`: 18 file-and-path pairs, one missing. In EGM's format:

```markdown
## CLAUDE.md
*   **[High] Intentional deviation**: the guide for creating agents points to a file that no longer exists
    *   Design: CLAUDE.md:91 "See `plugins/customaize-agent/commands/create-agent.md`"
    *   Code: no such file; the content is in plugins/customaize-agent/skills/create-agent/SKILL.md
    *   Record: commit 7d60153 (2026-02-04) "refactor: move all commands to skills"
    *   Priority: an agent told to follow this file cannot
    *   Proposed action: Design correction
```
*Illustration (not from the repo); the facts are from CEK.*

Reading further turned up what a path check misses: `CLAUDE.md` also describes `commands/` folders and a root `specs/` folder that do not exist, and its plugin list leaves out `fpf`.

### 4.7 Coverage receipts in bootstrap

**What bootstrap adds.** For each code directory it writes a contract with three parts: Interface, Invariants, Side Effects. Parent directories get an index of their children. Work goes bottom-up, with at most five workers and five readers each. Above 15 directories it states the cost and asks.

**The reusable part** is how it treats readers that fail ([L76-81](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-bootstrap/SKILL.md#L76-L81)):

1. Every statement cites `[file:symbol]`, or says `None`. Nothing may be inferred from a file or directory name.
2. Large files are cut into chunks of about 1,500 lines at top-level definitions. Each reader gets exact paths and line ranges.
3. The reader returns `files_read` as `path:start-end`, and the worker compares that with the assignment.
4. After one retry, a gap is written into the document and listed at the end with the command to rerun:

```text
(Documentation incomplete: scout failed: <uncovered path:start-end>)
```
Source: [skills/egm-bootstrap/SKILL.md L81](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-bootstrap/SKILL.md#L81)

**Evidence.** Two before/after comparisons on a small test project with a 1,965-line file, one run per version.

| Change | Before | After |
|---|---|---|
| Read in chunks instead of 300 lines per file ([PR #109](https://github.com/google/elephant-goldfish-model/pull/109)) | Symbols after line 300 missing, 0 citations | All documented, 52 citations |
| Reader times out on the second half ([PR #607](https://github.com/google/elephant-goldfish-model/pull/607)) | Placeholder text; the warning went to a scratch log | One retry, gap named in all three sections, rerun command printed |

**Limits.** One run per version; only the second names its host, Antigravity. In the first comparison one old reader ignored the 300-line cap, and several other checks already passed before the change. The receipt is self-reported, while `TESTING.md` warns that "Child-written receipts and parent summaries cannot substitute for unavailable tool records" ([L228-230](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/TESTING.md#L228-L230)).

**Why it matters for CEK.** A sub-agent that read half of its input returns well-formed output. I found no coverage report in `sdd:code-explorer` or `docs:update-docs`. It would apply equally to a job that mines transcripts for lessons.

### 4.8 Packaging: one prompt, thin adapters, and a size limit

**Why `.claude-plugin/agents/` differs from `agents/`.** These files are not copies. `agents/` holds the real prompts without tool names, because other hosts read the `tools` field differently. Each Claude reviewer file is a 17-line adapter:

```text
tools: [Read, Grep, Glob]
model: inherit
color: yellow
omitClaudeMd: true
---

Read `${CLAUDE_PLUGIN_ROOT}/agents/zoom_out.md` before reviewing.
```
Source: [.claude-plugin/agents/zoom_out.md L5-11](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.claude-plugin/agents/zoom_out.md#L5-L11)

The adapters are written by hand. A unit test pins their tool list and isolation flag ([test_harnesses.py L165-179](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/unit/test_harnesses.py#L165-L179)), and the guide explains why both folders exist ([claude.md L119-130](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/claude.md#L119-L130)). Cursor, Copilot and Windsurf use the same pattern. A generated Claude copy of the whole plugin was checked in until November, then removed ([commit 96e9d6f](https://github.com/google/elephant-goldfish-model/commit/96e9d6f)). CEK does the reverse and generates full copies. The cost of adapters is one extra file read that can fail.

**The size limit.** Antigravity loads at most 24,000 bytes of a skill body. EGM's bootstrap skill had 24,680, and the part that was cut off held the schema for what workers must return ([PR #114](https://github.com/google/elephant-goldfish-model/pull/114)). A unit test now enforces the limit ([test_skill_load_limits.py L13-21](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/unit/test_skill_load_limits.py#L13-L21)).

**In CEK.** I measured `antigravity/skills/` the same way. 17 of 68 skills are over the limit.

| Bundled skill | Bytes | Last line loaded | First line of the real work |
|---|---|---|---|
| `plan-task` | 67,961 | 400 of 1,234 | Phase 2 starts at 494 |
| `implement-task` | 84,693 | 380 of 1,685 | Phase 0 starts at 467 |

The other 15 include `do-in-parallel`, `do-in-steps`, `do-and-judge`, `do-competitively`, `tree-of-thoughts` and `write-concisely`.

**Limits.** I did not run Antigravity. The limit is EGM's report for version 1.4.5 and may have changed. `agy plugin validate` warned about it there, so it is quick to confirm.

### 4.9 The CI reviewer: deterministic checks, a do-not-flag list, a disproof pass

Non-draft pull requests are reviewed by `review_pr.py`, separate from the plugin. The order keeps noise down:

1. **Skip without a model call** if a trusted person already reviewed, or the description does not follow the template.
2. **Check in code** what code can check.
3. **Pass 1** proposes only Blocker or Major defects, five at most.
4. **Pass 2** is a second call that gets the candidates and the diff and must "try to DISPROVE" each one ([L1144-1150](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.github/scripts/review_pr.py#L1144-L1150)). It does not get the pull request description, so the author's own explanation cannot talk a finding away (my reading).
5. **A filter in code** drops any claim that a file is missing when the file exists ([L592-637](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.github/scripts/review_pr.py#L592-L637)).

**The do-not-flag list** names intentional oddities that must not be reported, most of them with the reason ([styleguide.md L13-20](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.gemini/styleguide.md#L13-L20)):

```text
* **Missing `$schema` in Root `plugin.json`**: Root `plugin.json` intentionally omits `$schema` so OhMyPi (`omp`) and OpenCode parsers do not reject the manifest.
```
Source: [.gemini/styleguide.md L17](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.gemini/styleguide.md#L17)

**It already contains a stale lesson.** The list once covered a checked-in folder, `distributions/claude/`. In November the folder and its entry were deleted ([commit 96e9d6f](https://github.com/google/elephant-goldfish-model/commit/96e9d6f)). But the same rule had been copied into both prompts and the filter, and it is still there ([L1084](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.github/scripts/review_pr.py#L1084), [L1147](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/.github/scripts/review_pr.py#L1147)). It is probably harmless today, because nothing in the folder exists any more. It still shows how a suppression rule rots: a second copy without an owner.

**Evidence.** The hardening followed false alarms on one real pull request ([PR #413](https://github.com/google/elephant-goldfish-model/pull/413)). No precision or recall figures exist.

**Compared with CEK.** `review-pr` filters by confidence and impact, with one generic false-positive list (`plugins/review/skills/review-pr/SKILL.md:188-197`). It has no per-project list, so the same false alarm can return on every pull request. One entry there drops changes that are "likely intentional", the reasoning that lost a real bug in [compound-engineering's R1](compound-engineering-review.md#r1). EGM's entries are specific and most give a reason, which makes them checkable.

### 4.10 EGM Lite: the diff comes from a baseline, not from the implementer

Before the first edit, Lite records the starting commit and any changes already in the working tree ([L250-257](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-lite/SKILL.md#L250-L257)). The reviewer's input is then collected from git: changes since that commit, commits made during the task, and untracked files. If any planned file cannot be inspected, it stops instead of asking for approval ([L304-314](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-lite/SKILL.md#L304-L314)).

**Evidence.** None live. [PR #438](https://github.com/google/elephant-goldfish-model/pull/438) says of its 28 scenarios: "Live model run of this file: not run."

**Compared with CEK.** `sdd:code-reviewer` gets the files "the developers reported as created or modified" (`plugins/sdd/agents/code-reviewer.md:44`), and its prompt never asks for a diff. A file the developer forgot to mention can go unreviewed.

Two ideas from the discussion of a planned design-conformance check are worth keeping ([issue #436](https://github.com/google/elephant-goldfish-model/issues/436), not built):

- **Read the approved design from the base commit.** Otherwise the change can edit the design to match the code.
- **Store check output with the commit it ran on.** Results from older code then show up as a finding.

### 4.11 TRIZ: what the "inventive catalyst" adds

TRIZ is a method for solving engineering problems by removing a contradiction instead of accepting a compromise. The persona looks for a trade-off the author accepted too early and proposes one of ten common patterns, such as splitting a component or preparing work in advance.

**What is new** is the framing, not the list. A competent engineer knows all ten patterns. Two rules are worth copying for any idea-producing agent:

- **An allowed empty answer:** "No false compromise detected" instead of "manufacturing speculative transforms" ([L62](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/inventive_catalyst.md#L62)).
- **A price on every suggestion:** each pattern must name its own cost ([L23-25](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/inventive_catalyst.md#L23-L25)).

It was also kept out of the repair loop. The design expected it to add complexity that the next stage would remove ([triz_integration.md L381-391](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/triz_integration.md#L381-L391)).

**Evidence.** None. [PR #299](https://github.com/google/elephant-goldfish-model/pull/299) reports unit tests. Of its four scenarios, one checks that the reply names the agent. The other three hand the model the persona's result and test only how it is written up.

**A gap.** The design says these ideas are advisory and stay out of the list of mandatory fixes ([L276-281](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/triz_integration.md#L276-L281)). The shipped `egm-review` contains no such exception.

### 4.12 How they test prompts

| Layer | What it checks | What it does not |
|---|---|---|
| Unit tests | Exact clauses still in the prompt, file sizes, agreement between design doc and schema | Behaviour |
| 106 scenarios in `skills/` | Patterns the reply must or must not contain | I found no published run of the whole suite |
| Eval runner, added 15 December | Runs scenarios on Google Cloud | Results are private by design, none published |
| Live probes, opt-in | Isolation, stage order, files read | Review quality |

**Useful**

- **Clause tests give the reason for each clause.** If someone edits a rule away, the failure says what it protected ([test_bootstrap_scout_contract.py L32-76](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/tests/unit/test_bootstrap_scout_contract.py#L32-L76)).
- **The test bundle leaves out the grading files**, so an agent cannot read the expected answers ([managed_agents_eval.md L39](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/managed_agents_eval.md#L39)).
- **"Not run" is a normal entry.** Pull requests list which checks were not done, and harness results use fixed words such as `Unverified` and `Partial`.

**Weak**

- Many patterns pass on almost any reply. `orchestrate_parallel_critiques` accepts the single word "Review" ([L29-33](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review-loop/test_scenarios.yaml#L29-L33)).
- Some prompts contain the answer, the trap described in [compound-engineering's V1](compound-engineering-prompt-evals.md#v1).
- The good example is [PR #157](https://github.com/google/elephant-goldfish-model/pull/157), where the patterns were shown to fail on the old prompt's output. That is ponytail's rule that [a grader must prove itself first](ponytail.md#44-graders-that-must-prove-themselves-first).

**A tip on statistics.** Authors of a review benchmark warned on [issue #61](https://github.com/google/elephant-goldfish-model/issues/61) that repeated runs of one case are not independent. Counting 24 runs of 8 cases as 24 samples gave p=0.017; counting cases gave p=0.0625 ([comment](https://github.com/google/elephant-goldfish-model/issues/61#issuecomment-7002606183)). I read the comment and the abstract of [their paper](https://arxiv.org/abs/2611.21635), not the full text.

### 4.13 Smaller techniques

- **Re-read the rules before each stage.** Drafting spans many turns and earlier tool output can be compacted away, so the skill reloads its format rules each time ([egm-draft L207-216](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-draft/SKILL.md#L207-L216)).
- **Replace a reviewer with a validator where one exists.** For OpenSpec documents the layout reviewer is skipped and the official command-line check runs instead. Its errors cannot be contested ([format module L316-319](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/resources/formats/openspec.md#L316-L319), [openspec.md L232-236](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/openspec.md#L232-L236)).
- **Uncited means "unverified".** In consolidated reports every Blocker or Major needs a heading or quote from the document, or that word ([egm-review L85](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-review/SKILL.md#L85)).
- **Four edits for hedging prose:** drop it, narrow it to what was tested, move it to where the reader decides, or keep it ([style.md L49](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/style.md#L49)).
- **Proposed files are not missing files.** The code checker may not report files the plan will create ([codebase_details.md L50](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/codebase_details.md#L50)).
- **Ask questions alone.** Some hosts run all tool calls of a turn together, so a question sent with other calls may not pause ([harnesses.md L142-150](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/harnesses.md#L142-L150)).
- **Rejected ideas carry a reopening condition.** A bug-diagnosis skill, for example, comes back only "if a blinded comparison shows better root-cause analysis" ([designs/README.md L51-83](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/README.md#L51-L83)).

## 5. Rejected, reversed or withdrawn

| Idea | What happened | Reason given |
|---|---|---|
| Loop until zero findings | Replaced | Fresh reviewers rarely return nothing ([PR #168](https://github.com/google/elephant-goldfish-model/pull/168)) |
| Drafter grades its own draft | Removed | It agrees with itself ([PR #171](https://github.com/google/elephant-goldfish-model/pull/171)) |
| Code-level standard for the comprehension reviewer | Removed | It asked for detail that another stage forbids ([PR #170](https://github.com/google/elephant-goldfish-model/pull/170)) |
| 300-line and 50 KB read limits | Replaced by chunks | Later parts of files were lost ([PR #109](https://github.com/google/elephant-goldfish-model/pull/109)) |
| `CRITICAL` on most rules | Kept on three, each with a reason | Overuse ([PR #646](https://github.com/google/elephant-goldfish-model/pull/646)). Effect not measured |
| Shorter skill descriptions | Withdrawn | One run per case on Codex: three cases improved, two got worse ([skill-discovery-316.md L8-33](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/verification/skill-discovery-316.md#L8-L33)) |
| Splitting `egm-resolve` into one file per mode | Partly undone, **unmerged** | The common mode was re-read in every round ([PR #731](https://github.com/google/elephant-goldfish-model/pull/731)) |
| Separate help command, MCP server | Declined | More surface, extra processes ([designs/README.md L37-49](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/README.md#L37-L49)) |
| Same reviewer twice | Still optional | Their own eval found a small gain, see [4.1](#41-does-a-fresh-context-find-more) |

An open fix for Lite is also instructive ([PR #739](https://github.com/google/elephant-goldfish-model/pull/739), **unmerged**). A ban on editing repository files did not stop the agent from writing a new plan file before approval. The rule now names deliverables, and says that text after the command is input to criticise, not an order.

## 6. Weak spots

1. **The central claim is untested**, and the README's only example can no longer be opened.
2. **Severity is not defined for reviewers.** Blocker, Major and Nit are explained in a design doc that is not shipped ([synthesizer.md L77-83](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/designs/synthesizer.md#L77-L83)), yet the stop rule depends on them. The one evaluated skill does define a blocker ([egm-in-chat L25](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/openai/skills/egm-in-chat/SKILL.md#L25)).
3. **The merge step has no rule for conflicts.** Reviewers may disagree on severity, and nothing requires raw reports to be kept. That is how findings disappeared in [compound-engineering's R1](compound-engineering-review.md#r1).
4. **Overclaims against their own data.** Running each reviewer twice is said to "eliminate non-deterministic evaluation gaps" ([synthesizer L40](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/synthesizer.md#L40)). Their eval measured 77% to 82%.
5. **Personas change job by mode.** In brainstorm, the "rigid, detail-oriented Layout Validator" judges technical debt ([structural.md L20-32](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/structural.md#L20-L32)), and the naive reader judges ergonomics.
6. **One model reviews itself.** Every Claude adapter uses the drafter's model. An open request, [issue #358](https://github.com/google/elephant-goldfish-model/issues/358), asks for a choice.
7. **Rules contradict each other.** Options may not say "(Recommended)", but bootstrap's does ([L98](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/skills/egm-bootstrap/SKILL.md#L98)).
8. **Read-only is partly a promise.** On Muse the tool limits do not apply, and the synthesizer's write limit is only an instruction ([claude.md L147-151](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/docs/claude.md#L147-L151)).

## 7. Agreement with the other reports

| Topic | EGM compared with the others |
|---|---|
| Remembering rejections | Agrees with [ponytail 5.1](ponytail.md#51-task-to-pr-fresh-reviewer-remembered-rejections). Adds the settled/fixed distinction and writing the decision into the document |
| Evidence for a rejection | Agrees with [CE R2](compound-engineering-review.md#r2). Adds "evidence the *reviewer* could read" and a route to the user |
| Same-model reviewers | Its small second-review gain fits [CE J1](compound-engineering-judgment.md#j1). Its prompts still suggest doubling |
| Stop rule | Contradicts [mattpocock 4.4](mattpocock-skills.md#44-orchestration), which stops after one pass |
| Offering a recommendation | Contradicts [mattpocock 4.7](mattpocock-skills.md#47-human-attention) |
| Skills calling skills | Same limit as [mattpocock 4.6](mattpocock-skills.md#46-invocation-control). EGM reads the other skill's file by path |
| Stale knowledge | Adds a classification to [CE S4](compound-engineering-learning-scripts.md#s4), whose checks run only when a lesson is written |

## 8. Candidates for CEK

Ordered by expected value. The wording examples are illustrations, not text from the repo.

1. **Check the Antigravity bundle.** Run `agy plugin validate` on `antigravity/`. If the limit holds, make `just sync-provider-formats` fail above 24,000 bytes, and move detail from `plan-task` and `implement-task` into files the skill reads per phase. ([4.8](#48-packaging-one-prompt-thin-adapters-and-a-size-limit))
2. **Give `sdd:code-reviewer` a git baseline.** `implement-task` records the commit before each phase. The reviewer lists changed and untracked files itself and reports any file the developers did not mention. ([4.10](#410-egm-lite-the-diff-comes-from-a-baseline-not-from-the-implementer))
3. **Let fix agents contest, and carry the result.** Use this in `implement-task` and `do-and-judge`:

   ```text
   For each issue answer FIXED, CONTEST or ESCALATE.
   CONTEST needs a file and line the reviewer could have read.
   "It was intentional" is not evidence: use ESCALATE, and the user decides.
   ```

   Keep contested points in the orchestrator and filter repeats there, so the next reviewer stays blind. ([4.3](#43-rejecting-a-finding-needs-evidence-the-reviewer-could-read))
4. **Add a decision check to `plan-task`.** After phases 3 and 4, compare the plan with `# Initial User Prompt`. List contradictions with both quotes, then architecture-level additions. Ask the user only when the list is not empty. ([4.5](#45-checks-that-only-one-party-can-make))
5. **Build lesson pruning in the learning plugin from three parts.**
   - *Trigger:* a file the lesson names has changed or is gone, as `fpf:actualize` does.
   - *Judgement:* EGM's three classes. A recorded reason means correct the lesson. No recorded reason means ask.
   - *Action:* every report entry needs a decision before new lessons can be added. Without that step EGM's own findings stayed open.

   Start with the stale lines in `CLAUDE.md` from [4.6](#46-drift-reports-and-pruning-stale-lessons).
6. **Tighten judge isolation, role by role.** Set `omitClaudeMd: true` where project rules are not part of the task, and pass the rules explicitly where they are. Remove the author's summary from `sadd:judge` and pass the diff. Then test it: plant a harmless rule in `CLAUDE.md` and look for it in the output. A strict read-only tool list needs more work, because the reviewers write scratchpad files. ([4.2](#42-isolation-is-three-properties-each-tested-alone))
7. **Extend the loop rules.** Define for judges what a blocker is, as in [4.1](#41-does-a-fresh-context-find-more), so that extra wishes cannot fail a phase. A judge that failed is "not run", not a pass. If a finding would be solved by undoing an earlier fix, stop and ask. ([4.4](#44-when-the-review-loop-stops))
8. **Add a per-project do-not-flag list to `review-pr`.** Each entry has a pattern, a reason, a link to the decision, and the path that makes it obsolete when it disappears. Keep one copy. ([4.9](#49-the-ci-reviewer-deterministic-checks-a-do-not-flag-list-a-disproof-pass))
9. **Ask scouts for coverage.** `code-explorer`, `update-docs` and any transcript miner return the ranges they read. The caller compares, retries once, and names what is missing. ([4.7](#47-coverage-receipts-in-bootstrap))
10. **Start document reviews with a paraphrase**, and show it to the user before the findings. ([4.5](#45-checks-that-only-one-party-can-make))

**Not recommended now:** the TRIZ persona, running each reviewer twice, and a five-stage review as the default. None has evidence that would justify its cost.
