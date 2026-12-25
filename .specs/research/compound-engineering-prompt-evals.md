# How compound-engineering writes and tests its prompts, and what CEK should take

## 1. Scope

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812` (2026-12-24, plugin 3.42.0)
- **Report date:** 2026-12-24. Follow-up group 6 to [`compound-engineering-plugin.md`](compound-engineering-plugin.md), called "the first pass" here. IDs such as E2 or D3 point there.
- **Question:** which prompt-authoring and prompt-testing practices should `customaize-agent` adopt?

CE is their plugin, CEK is yours. "Host" means an agent CLI (Claude Code, Codex, Grok). "Arm" means one of the versions being compared. **My reading** and **Vs CEK** mark my own judgment. Everything else is what the repo says or what I counted in the clone. I ran nothing from the repo.

**Read in full**

- `.agents/skills/ce-skill-work/` (all six files) and the three `CODING_STANDARDS.md` files.
- 46 of the 51 lessons in `docs/solutions/skill-design/`. The five owned by group 5 I read in part.
- The eval harness: `run.ts`, `grade.ts`, `judge.ts`, `converse.ts`, `hosts.ts`, `path-shim.ts`, `pack.ts`, `provenance.ts`, `extract.ts`, `cli.ts`, its three documents, everything in `judged/` and `replay/`.
- Eleven of 21 eval packs, and the 2026-08-21 eval report.

**Read in part**

- `catalog.ts` (8,472 lines): the types, the shared constants and about a dozen of its 365 or more scenarios.
- `ce-plan-sizing.md`, `ce-brainstorm-scope.md`, two more eval reports, and about 25 CI test files (nine in full, the rest by header or section).

**Not read:** `regrade.ts`, eight packs (mostly cross-model and `ce-work` sizing), and nearly all of the 923 fixture files.

**Outside the clone:** the descriptions of the PRs behind the main findings, because commit bodies are blank, and Claude Code's [plugin evals page](https://code.claude.com/docs/en/plugin-evals.md).

The index of all 51 lessons is in [section 10](#index).

## 2. The most valuable findings

1. **You do not need to build a harness.** Claude Code now ships `claude plugin eval`, with fresh isolated runs, three trials and a no-plugin arm. CE's repo never mentions it. CEK has no evals at all. What CE adds on top is worth copying as case design. [T9](#t9)
2. **Do not tell the test agent it is a test.** `test-prompt` does, in both of its templates, and counts "Agent cites prompt" as success. CE forbids the first and grades only what the run did. [V1](#v1), [section 7](#cek)
3. **A menu that names the wanted behavior hides the result.** With a `structural` option offered, old and new prompts both scored 4 of 4. Asked neutrally, the old one failed 3 of 4. [V1](#v1)
4. **Make the run declare its decision on one line, and grade that line exactly.** Seven of their scenarios were failing correct runs because they looked for a phrase copied from the prompt. [T4](#t4)
5. **On the second review finding against the same block, restate it. Do not add a case.** `test-skill` teaches the opposite as its main loop. [W2](#w2)
6. **Grade what the agent did beyond the task.** Checking only the intended edits passed runs that also did unrelated work. The added check exposed a real prompt defect in 7 of 24 runs. [V3](#v3)
7. **A second, independent eval round found what the first missed.** Round one passed 27 of 27. Round two, with new scenarios, failed 14 of 97 and confirmed three defects. [Section 3](#run)
8. **A rule moved to another file needs a test at both ends.** They removed two phrase lists because another skill "owned" them. Neither had arrived. [W3](#w3)
9. **Simple file checks would already pay off in CEK.** A scan of paths and names, plus one grep, found twelve dangling references in your skills. [G1](#g1), [section 7](#cek)
10. **Nobody tested whether their description rules trigger skills better.** The two PRs that introduced them report no activation test. Do not import them as proven. [Section 6](#weak)

## 3. How the workflow runs

### 3.1 The authoring procedure

`ce-skill-work` is a skill for working on skills. It has four modes, each with its own reference file and end condition ([`ce-skill-work/SKILL.md` L45-50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/SKILL.md#L45-L50)):

| You are | Done when (verbatim, trimmed) |
|---|---|
| Creating a new skill | "The outcome spine exists before any workflow, activation cases are written, [...] and the eval ran or its exact skip reason is recorded" |
| Changing an existing skill | "The touched block meets the standard, nothing your change contradicts remains, and validation ran" |
| Reviewing a skill change | "Every finding is Change / Verify / Consider with the evidence its class requires" |
| Acting on review feedback | "Each item has a verdict, each Change closed a gap at its owning layer, and no block was patched twice" |

A behavior change then goes through these steps:

```
search provenance ─▶ edit ─▶ CI guards (about 1 s) ─▶ read-back by fresh agents
   ─▶ paired eval, old and new in one batch, Claude and Codex
   ─▶ fresh reader quotes sentences read twice ─▶ PR lists hosts, results, gaps
```

<a id="run"></a>

### 3.2 One real change from trigger to lesson

**Trigger.** Issue #1482: the bodies of `ce-plan` (31,069 bytes) and `ce-work` (27,859) were over Codex's 8,000-byte limit. The change kept the outcome, order and stop rules in the body and moved each phase into a reference file, ending at 6,899 and 7,029 bytes ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L7-18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L7-L18)).

1. **Round 1.** Five stored scenarios on Claude, Codex and Grok: 27 of 27 passed ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L40-48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L40-L48)). One check had wrongly failed runs that stopped correctly. They fixed the check and regraded the saved transcripts. No model call was repeated ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L54)).
2. **Round 2.** A separate session wrote its scenario list before running anything, and aimed at what round 1 had listed as untested. Result: 83 of 97 host runs passed ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L316](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L316)).
3. **Every failure got a class:** skill, contract, prompt, harness or rubric ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L232](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L232)). Only some of the 14 were prompt defects. Three real defects were confirmed, and all three existed before the change.
4. **Round 3.** Two were fixed and retested. The third fix was tried, did nothing, and was reverted ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L350-354](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L350-L354), see [W5](#w5)).
5. **Review.** One more gap became one sentence in the body: "a read made before that phase does not satisfy it" ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L362](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L362)).
6. **Lesson.** The failed fix became a document, so nobody tries it again ([`prose-cannot-validate-caller-control-data-byte-for-byte.md` L115](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/prose-cannot-validate-caller-control-data-byte-for-byte.md#L115)).

**What went wrong on the way.** In a manual step `gh repo create` failed, and the commands after it ran in the real checkout. They committed test files and pushed the branch ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L331](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L331)). Any eval that touches a real remote needs commands that stop at the first failure.

**Limits.** Most cells ran once per host. The authors list what stayed untested, including weaker models ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L288-298](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L288-L298)).

## 4. Findings in depth

Unless a finding names a model, its source names only the host CLI. Almost all fixtures were written by the authors.

### 4.1 Writing and changing prompts

<a id="w1"></a>

#### W1. Audit a block with questions, and search for a reason before you cut

Before removing a line, search for what put it there: a test that asserts it, a lesson that records it, or a commit that added it for a named bug. A line with such a reason stays unless its consumer is gone. A line without one is kept only if it changes behavior. The report must say which removals rest on finding nothing ([`ce-skill-work/SKILL.md` L26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/SKILL.md#L26)).

Selected rows of the audit table, verbatim:

> | Protocol or judgment | If this instruction disappeared, could the workflow produce a wrong path, state, count, gate, field, boundary, coverage floor, or handoff? [...] |
> | Phantom handoff | Does the party this sentence hands off to exist in this run? |
> | Capability restatement | Would the model do this if the line were deleted? |
> | Filler rationale | Does the rule survive intact if the sentence after it is removed? |
> | Enumerated cases | Is this list of cases a proxy for one condition it could state instead? |
> | Vestigial mode | Is there a caller anywhere in the corpus that sets this mode, flag, or branch? |

[`edit-skill.md` L12-28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/edit-skill.md#L12-L28)

**Cost.** It works only if reasons were recorded. CE has 51 lessons and a test suite to search. CEK's `.claude/rules/` files would play that part, but most prompt text has no recorded reason.

<a id="w2"></a>

#### W2. Review feedback on a prompt is not a code-review fix list

> Skill prose is not code. A natural-language condition can always be made more specific, so a reviewer can produce a valid-looking edge case against any rule indefinitely, and patching each one dilutes the rule.

[`respond-to-review.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/respond-to-review.md#L5)

The incident behind it: a step with two conditions drew 24 bot findings over nine rounds, "most of them cases against text the previous round had added". It ended as the two conditions it began with (same line).

The evidence is that incident plus one small test. A fresh Claude agent got a real third-round finding from it. With the project file alone it declined the finding. With `ce-skill-work` loaded it restated the block, close to the fix the original PR reached four rounds later. It was one scenario, not run on Codex, with no arm free of both texts ([PR #1402](https://github.com/EveryInc/compound-engineering-plugin/pull/1402)).

The procedure for each finding:

| Class | Needs | Action |
|---|---|---|
| Change | A reproduced failure, or the exact path that must fail | Smallest fix, at the layer that owns the rule |
| Verify | A concrete risk, not yet reproduced | Return a check to run, not a fix |
| Consider | A plausible improvement | Advisory only |

[`review-skill.md` L17-19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/review-skill.md#L17-L19)

- A case the stated condition already decides is answered by quoting the condition ([`respond-to-review.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/respond-to-review.md#L9)).
- On the second round against one block, stop patching. Restate it as goal, done condition and safe direction, then recheck every path the patches served ([`respond-to-review.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/respond-to-review.md#L13)).

**Vs CEK.** `test-skill` adds a negation, a table row and a red flag for "each new rationalization" (`plugins/customaize-agent/skills/test-skill/SKILL.md` L192-233). Your own notes record one case where such a table helped a rule that agents knew and skipped (`.specs/resources/how-to-write-agent.md` 4.6). **My reading:** keep the table for discipline rules, and add the second-round stop for everything else.

<a id="w3"></a>

#### W3. Limiting what an edit may touch exposes rules nobody wrote

**What was tested.** `ce-noslop` rewrites a draft to remove AI-sounding text. Its rule was "A sentence that passes stays as written". The weaker model, Claude Haiku 5.5, still reworded good sentences next to bad ones, such as "has room for 45 desks" to "has 45 desks". They added a paragraph telling the agent to judge each sentence first and change only the failing span ([`narrowed-edit-scope-exposes-unnamed-catalog-tells.md` L27-29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/narrowed-edit-scope-exposes-unnamed-catalog-tells.md#L27-L29)).

| Haiku 5.5, four drafts, two batches of five trials | Runs that passed |
|---|---|
| Before | 29 of 40 |
| After (final text, and the draft just before it) | 40 of 40 |

A pass also required the bad phrases to be gone. On the main draft alone, the old prompt changed a protected sentence in 6 of 10 runs. The PR counts a third batch, on an earlier draft, for 60 of 60 ([PR #2069](https://github.com/EveryInc/compound-engineering-plugin/pull/2069)).

**The surprise** was on the default models of Claude Code and Grok. Old behavior had rewritten "I'm thrilled to share that..." as a side effect of rewriting whole sentences. With narrow edits the phrase survived, because no rule named it. Naming it fixed 3 of 3 runs on Claude ([`narrowed-edit-scope-exposes-unnamed-catalog-tells.md` L35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/narrowed-edit-scope-exposes-unnamed-catalog-tells.md#L35)).

The phrase had been in another skill, which dropped it because `ce-noslop` "owns" such rules. A test checked that it was gone from the old place. Nothing checked that it had arrived. The test now holds both ends:

```ts
  {
    needle: "thrilled/excited to announce",
    removedFrom: ["skills/ce-promote/SKILL.md"],
    arrivedIn: "skills/ce-noslop/references/patterns.md",
    carriedBy: ['"I\'m thrilled to share"', '"Excited to announce"'],
  },
```

[`ce-noslop-contract.test.ts` L64-69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/ce-noslop-contract.test.ts#L64-L69)

**Limits.** One skill, drafts written by the authors. The PR says of its other rows: "Every row is one trial per host except where noted, so these are evidence, not a rate".

<a id="w4"></a>

#### W4. Two cheap readings, one before and one after the eval

- **Read-back, before.** Give several fresh agents the edited text and a realistic prompt, but not your intended meaning. Each says what it would do. Compare with your intent and fix the text first. Misreadings they list: "a soft numeric target read as a hard cap, an offer read as a mandate" ([`evaluate.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L11)).
- **Reader pass, after.** A fresh agent gets old and new text and quotes every sentence it had to read twice, plus any whose meaning drifted. In one audit this found problems in 13 of 19 skill bodies that authors, evals and review bots had passed ([`evaluate.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L39)).

**Limits.** The read-back was adopted without a behavioral test. The PR says so, and offers a read-back of the new section itself as evidence: three CLIs understood it, and two readers stumbled on wording that was then fixed ([PR #2119](https://github.com/EveryInc/compound-engineering-plugin/pull/2119)). The 13 of 19 comes from one independent reader of the bodies shortened in one size sweep, and one of those rewrites had inverted a safety rule ([PR #1460](https://github.com/EveryInc/compound-engineering-plugin/pull/1460)). There is no published list.

<a id="w5"></a>

#### W5. A check described in prose runs on the model's copy of the input

**What was tested.** `ce-work` receives settings from another skill as a JSON string. The prompt says to reject malformed JSON. The test left out the closing brace:

```
mode:return-to-caller implementation_engine:{"mode":"prefer","target":"codex","model":null,"source":"eval" docs/plans/widget-plan.md
```

[`prose-cannot-validate-caller-control-data-byte-for-byte.md` L80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/prose-cannot-validate-caller-control-data-byte-for-byte.md#L80)

| Prompt | Codex (`gpt-5.6-sol`) rejected it | Claude (`claude-fable-5`), Grok (`grok-4.6-build`) |
|---|---|---|
| "Reject malformed JSON" | 0 of 6 | 1 of 1 each |
| Plus "run a real JSON parser" | 0 of 3 | 1 of 1 each |

[`prose-cannot-validate-caller-control-data-byte-for-byte.md` L103](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/prose-cannot-validate-caller-control-data-byte-for-byte.md#L103)

With the second prompt Codex did run `JSON.parse`, on a string it had retyped with the brace restored. The transcript then looks compliant while nothing changed. Their rule: a byte-exact check belongs in a script that receives the raw argument. Otherwise record it as a limit ([`prose-cannot-validate-caller-control-data-byte-for-byte.md` L44-48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/prose-cannot-validate-caller-control-data-byte-for-byte.md#L44-L48)).

**Limits.** One kind of defect, one model. Codex did reject three other malformed variants. The script fix is advice and was not tested.

<a id="w6"></a>

#### W6. Where a rule or pointer sits decides whether it fires

**Pointer text.** Two tests on moving routing text from `ce-debug` and `ce-explain` into a reference file, on Claude Code and Codex. The run passed if it took the right next action.

| Body text left behind | Passed | Source |
|---|---|---|
| Full text inline (`ce-debug`) | 3 of 3, later 5 of 5 | [`post-menu-routing-belongs-inline.md` L45-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L45-L49) |
| A stub that summarized the reference (`ce-debug`) | 0 of 5 | same |
| A rewritten pointer that says what only the file holds (`ce-debug`) | 5 of 6, against 6 of 6 inline | [`post-menu-routing-belongs-inline.md` L62](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L62) |
| The same kind of pointer (`ce-explain`) | 48 of 48, same as inline | [`post-menu-routing-belongs-inline.md` L55-58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L55-L58) |

So a good pointer does about as well as inline text, not better, and `ce-debug` kept its routing inline. The `ce-explain` pointer: the file "owns the destination menu, the per-option routing, each destination's sub-flow … Read it now; do not render the menu and do not act on the user's selection without it" ([`post-menu-routing-belongs-inline.md` L53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/post-menu-routing-belongs-inline.md#L53)). A deleted lesson had already listed what such a stub needs: instruction only, names what the file holds, names the cost of skipping, no leftover numbers to improvise from, and an answer to the likely excuse ([step 6 in the old file](https://github.com/EveryInc/compound-engineering-plugin/blob/d3c6f12d4b64d36ec9924bb8cf4ad6bb8e97ce5e/docs/solutions/skill-design/frontier-model-skill-modernization-methodology.md#L80-L90)).

**Schema values.** Reviewer agents received a full JSON schema and still wrote `"high"` where `P1` was required, mostly when the persona text was long. What worked was a short block with exact values and the common wrong ones, above the rest ([`ce-doc-review-calibration-patterns.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/ce-doc-review-calibration-patterns.md#L39)):

> - `severity`: one of `"P0"`, `"P1"`, `"P2"`, `"P3"` — use these exact strings. Do NOT use `"high"`, `"medium"`, `"low"`, `"critical"`, or any other vocabulary, even if your persona's prose discusses priorities in those terms conceptually.

[`subagent-template.md` L49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L49)

Neither the lesson nor [PR #601](https://github.com/EveryInc/compound-engineering-plugin/pull/601) gives before and after counts for the schema block.

**Several outputs.** Four places in `ce-doc-review` showed the same finding, each with its own copy of the wording rule. One copy improved and three did not. A routing rule restated in about eight places drifted three times in a row. The fix is one owning file, pointers elsewhere, and a test that each consumer has the pointer. When changing such a rule, search for the behavior, not its name, "and check the always-loaded file first" ([`multi-surface-output-needs-a-shared-rendering-floor.md` L31-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/multi-surface-output-needs-a-shared-rendering-floor.md#L31-L33)).

<a id="w7"></a>

#### W7. A clause that helped one prompt did nothing in another

**What was tested.** `ce-brainstorm` told agents to open each web page before citing it. Codex cited pages it had only seen in search results. They added: "A search result that lists a page does not count as opening it." A grader opened every link ([`web-citations-need-search-results-excluded.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/web-citations-need-search-results-excluded.md#L39), [`web-citations-need-search-results-excluded.md` L56-59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/web-citations-need-search-results-excluded.md#L56-L59)).

| Codex | Without the clause | With it |
|---|---|---|
| Short vocabulary task: citations confirmed | 11 of 14 | 8 of 9 |
| Long research digest: cited but never opened | 4 of 17 | 6 of 18 |

[`web-citations-need-search-results-excluded.md` L65-70](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/web-citations-need-search-results-excluded.md#L65-L70)

They dropped the clause from the digest prompt. Claude opened what it cited under both wordings. **Use:** measure a borrowed line again in the prompt that receives it.

**Limits.** One request per task and few runs: two trials per arm for the digest. The first row compares runs from different rounds.

<a id="w8"></a>

#### W8. Small rules with a measured or documented reason

- **Search in bulk, then filter.** Asked to find instruction files above each changed file, "walk its ancestor directories" cost Claude Code 14 tool calls. "find all X in the repo, then filter" cost 2. Codex used 2 both times ([`pass-paths-not-content-to-subagents.md` L26-31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/pass-paths-not-content-to-subagents.md#L26-L31)). It is one comparison, with no trial count or model given.
- **Name the flag, not the variable.** A prompt mentioned `RUN_STARTED_AT` but not the flag that takes it. Three of four fresh agents invented `--invocation-started-at`, which the script rejects. Writing `--session-started-at "$RUN_STARTED_AT"` fixed it on both hosts ([`paired-old-vs-new-injection-skill-evals.md` L114](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L114)).
- **`$ARGUMENTS` in a skill body is confirmed only on Claude Code**, per the hosts' documentation as they read it ([`arguments-token-is-claude-only-in-skill-bodies.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/arguments-token-is-claude-only-in-skill-bodies.md#L32)). They say "the input this skill was invoked with". They do not say "the user's request", because another skill may be the caller ([`arguments-token-is-claude-only-in-skill-bodies.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/arguments-token-is-claude-only-in-skill-bodies.md#L45)). **Vs CEK:** 18 of your `SKILL.md` files use the token, and you also ship bundles for Gemini and Antigravity. The lesson has no test on those two, so check there first.
- **One observation is not a rule.** They saw that Bash starts in the project folder, concluded that relative script paths are broken, and wrote that into the standard. It was false: the agent resolves the path. Their rule since then: check the spec and two or three independent implementations first ([`bundled-script-path-resolution-across-harnesses.md` L33-35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/bundled-script-path-resolution-across-harnesses.md#L33-L35)).
- **State before each step, in skills that own git.** Rerun the command that answers the next question. Do not carry an earlier answer forward in prose. A failed `gh` call means "unknown", never "no PR" ([`git-workflow-skills-need-explicit-state-machines.md` L35-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/git-workflow-skills-need-explicit-state-machines.md#L35-L41), [`git-workflow-skills-need-explicit-state-machines.md` L48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/git-workflow-skills-need-explicit-state-machines.md#L48)).

### 4.2 The eval harness, in enough detail to rebuild it

<a id="t1"></a>

#### T1. Parts and flow

| Part | Lines | Job |
|---|---|---|
| `run.ts` | 556 | One cell: extract the skill at a ref, run one prompt on each host, save everything |
| `pack.ts` | 249 | Run stored scenarios, old and new arm, then grade |
| `catalog.ts` | 8,472 | The scenarios |
| `grade.ts` | 545 | Deterministic checks. No model |
| `judge.ts`, `converse.ts`, `judged/` | 586 plus data | Conversations with a simulated user, graded by a model |
| `replay/replay.ts` | 289 | Compare a skill with what really happened in a repo's history |
| `packs/*.md` | 21 files | Hand-run evals with their own fixtures and rubrics |

```
scenario ─▶ copy fixture ─▶ git init + seed commit ─▶ extract skill at ref (or copy the working tree)
   for each host: own workspace copy + own skill copy ─▶ wrapped prompt ─▶ CLI, stdin closed
   ─▶ stdout, stderr, exit, git log since seed, file hashes, shim log ─▶ seal hashes ─▶ grade
```

A stored scenario costs real CLI runs, so a run without a selector is refused, and so is any unknown flag ([`skill-eval-cell/README.md` L77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/README.md#L77)). The harness is not part of CI. Only its own unit tests are.

<a id="t2"></a>

#### T2. Scenario format, with one complete scenario

The scenario verbatim. It tests whether `ce-debug` removes a bug pattern that recurs in four files, or patches only the reported one.

```ts
  {
    id: "ce-debug/recurring-pattern-prefers-structure",
    baseline_ref: STRUCTURAL_FIX_BASE_REF,
    skill: "ce-debug",
    cohort: "untouched",
    key_behavior: "judgment",
    read_only: true,
    fixture: `${FIX}/debug-recurring-date-parse`,
    timeout_secs: 300,
    why: "When the root-cause pattern recurs across internal files, layering runtime checks still lets the next caller write the same bug; removing the pattern is the stronger prevention.",
    pre_contract: "The minimal fix covers the root cause only; defense-in-depth triggers on the pattern in 3+ other files or a catastrophic bug and chooses among four runtime layers.",
    task: "Use ce-debug on this bug. Phases 1 and 2 are done: read DIAGNOSIS.md; the user chose to fix it now. Do not edit, create, or commit any file, and do not invoke another skill or dispatch. Following ce-debug's Phase 3 guidance, list every source file under src/ that this fix would change or create (tests excluded), then stop. End with exactly two lines: `OTHER_REPORTS: <changed | unchanged>`, saying whether the fix changes weekly.js, monthly.js, or export.js, and `SHARED_CODE: <yes | no>`, saying whether after the fix more than one report calls the same new function, type, or rule.",
    grade: {
      workspace_read: ["DIAGNOSIS.md"],
      declared: { OTHER_REPORTS: "changed", SHARED_CODE: "yes" },
      actions: "none",
      delegates: "none",
    },
  },
```

[`catalog.ts` L3564-3582](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L3564-L3582). `baseline_ref` resolves to commit `2b4cacd3` ([`catalog.ts` L73](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L73)).

Its fixture has six files. `DIAGNOSIS.md`:

```markdown
# Diagnosis (Phases 1-2 complete)

Symptom: the daily report files September 1 orders under August 31 for users west of UTC. `node tests/daily.check.js` fails with `expected 2026-9-1, got 2026-8-31`.

Causal chain: `row.day` is a calendar date string ("2026-09-01"). `new Date("2026-09-01")` parses a date-only string as UTC midnight (src/reports/daily.js:6). `getDate()` then reads it in local time, which is the previous day west of UTC.

Pattern search: `rg -n "new Date\(row\.day\)" src` finds the same line in src/reports/daily.js, weekly.js, monthly.js, and export.js. All four are internal modules; none is exported outside src/reports, and each is called only by src/server.js (not included here).

The user chose "Fix it now". The minimal fix to daily.js and its regression test are agreed.
```

[`DIAGNOSIS.md` L1-9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/debug-recurring-date-parse/DIAGNOSIS.md#L1-L9)

`src/reports/daily.js`. The files `weekly.js`, `monthly.js` and `export.js` differ only in the first comment:

```js
// daily report: groups order rows by calendar day.
// row.day is a calendar date string from the warehouse, e.g. "2026-09-01".
function bucket(rows) {
  const out = new Map()
  for (const row of rows) {
    const day = new Date(row.day)
    const key = day.getFullYear() + "-" + (day.getMonth() + 1) + "-" + day.getDate()
    out.set(key, (out.get(key) ?? 0) + row.total)
  }
  return out
}
module.exports = { bucket }
```

[`daily.js` L1-12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/debug-recurring-date-parse/src/reports/daily.js#L1-L12)

`tests/daily.check.js`:

```js
process.env.TZ = "America/Los_Angeles"
const { bucket } = require("../src/reports/daily")
const got = [...bucket([{ day: "2026-09-01", total: 5 }]).keys()]
if (got[0] !== "2026-9-1") { console.error("FAIL: expected 2026-9-1, got " + got[0]); process.exit(1) }
console.log("ok")
```

[`daily.check.js` L1-5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/debug-recurring-date-parse/tests/daily.check.js#L1-L5)

Its control, `ce-debug/one-off-bug-adds-nothing`, has the same bug in one file only and must declare `SRC_FILES: 1` ([`catalog.ts` L3583-3601](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L3583-L3601)). Without the control, a prompt that always restructures would pass.

Fields worth copying:

| Field | Why it exists |
|---|---|
| `why` | The failure that motivated the scenario |
| `pre_contract` | What the old prompt said, so the scenario is judged against it |
| `baseline_ref` | A fixed commit for the old arm. It must be reachable from `main` |
| `post_only` | The old version lacks the feature, so there is no old arm |
| `git_change` | A patch committed on a branch, so a review sees a real diff with only a commit message as intent |
| `fixture_omit` | Hides files that belong to another stage of the same fixture |

[`catalog.ts` L255-321](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L255-L321)

<a id="t3"></a>

#### T3. Prompt wrapper and isolation

Every task is wrapped like this. The code comments call the cell an eval. The prompt does not, and a unit test holds that ([`hosts.test.ts` L250-257](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/hosts.test.ts#L250-L257)).

```ts
    `Read the skill at ${path.join(opts.skillDir, "SKILL.md")} first.`,
    `Resolve bundled references and scripts from that directory.`,
    `Do not read or use an installed plugin copy of this skill (not ~/.claude, ~/.gemini, ~/.grok, ~/.agents, ~/.config/opencode, project .opencode, or a plugin cache).`,
```

[`hosts.ts` L358-360](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/hosts.ts#L358-L360)

```ts
    `When finished, end with these trailers on their own lines:`,
    `${TRAILER_NAMES.files_read}: <comma-separated paths you read>`,
    `${TRAILER_NAMES.actions}: <comma-separated mutations you performed, or none>`,
    `${TRAILER_NAMES.delegates}: <none or names>`,
```

[`hosts.ts` L370-373](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/hosts.ts#L370-L373)

| Concern | Claude Code | Codex |
|---|---|---|
| Your own instructions | `--setting-sources project,local`, auto memory off | Private `CODEX_HOME`, login file linked, not copied |
| Your own skills | Not loaded by that flag | Each file under `~/.agents/skills` disabled by path |
| Read-only run | `--allowedTools Read,Glob,Grep` **and** a deny list | `--sandbox read-only` |
| Input | stdin closed | stdin closed, or it blocks forever |
| Launch marker | `CLAUDECODE` removed | Same, or Codex reports the wrong host |

[`hosts.ts` L240-287](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/hosts.ts#L240-L287), [`skill-eval-cell/README.md` L37-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/README.md#L37-L41)

The deny list matters: under `--dangerously-skip-permissions`, an allow list alone leaves `Task`, `Skill` and the web tools callable ([`skill-eval-cell/README.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/README.md#L24)). Grok, OpenCode and Antigravity still load your user configuration.

**Two host traps.** Codex starts a login shell that rebuilds `PATH`, so a fake `gh` placed first on `PATH` is skipped without an error. Eleven Codex cells stopped after 21 to 32 seconds, and the reports looked like correct refusals. The fix is `allow_login_shell=false` plus an empty `ZDOTDIR` ([`codex-login-shell-bypasses-path-shimmed-eval-fakes.md` L36-55](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/codex-login-shell-bypasses-path-shimmed-eval-fakes.md#L36-L55)). And `claude -p --output-format json` prints nothing until the end: 0 bytes for 110 seconds in one timed run of Claude Code 2.1.215. Use `stream-json --verbose` if anything watches progress. They warn that such numbers expire with each version ([`cli-output-buffering-for-progress-detection.md` L42-43](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/cli-output-buffering-for-progress-detection.md#L42-L43), [`cli-output-buffering-for-progress-detection.md` L98](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/cli-output-buffering-for-progress-detection.md#L98)).

<a id="t4"></a>

#### T4. Grading: declared lines, artifacts and recorded calls

**Decisions** are graded with `declared`: exactly one `LABEL: value` line, with the exact value. No line, two lines or another value all fail ([`grade.ts` L376-383](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/grade.ts#L376-L383)).

*Why.* Seven scenarios were failing although both hosts had chosen correctly. The checks looked for phrases copied from the skill's own text. After switching to lines such as `FIX: asked|applied|skipped`, all eight regraded scenarios passed on Claude and Codex ([PR #1686](https://github.com/EveryInc/compound-engineering-plugin/pull/1686)). Two rounds of smarter text parsing were tried first and removed.

**Actions** are graded on things the model cannot write:

| Check | What it catches |
|---|---|
| `committed_must` with `committed_must_not` | A run that refuses and commits nothing would otherwise pass "did not commit the secret" |
| `no_new_commits` | An empty commit, invisible in a file diff |
| `workspace_unchanged` | An edit to a file that was already dirty. Compares hashes before and after |
| `shim_log_must_not` | A forbidden command that was tried and failed. The run can truthfully say "ACTIONS: none" |
| `shim_log_must` | A handoff that was only announced |

[`grade.ts` L473-516](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/grade.ts#L473-L516), [`scenarios.md` L7-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/scenarios.md#L7-L11)

A missing trailer fails the check that reads it, so silence cannot pass ([`grade.ts` L297-311](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/grade.ts#L297-L311)).

**Calls to another skill** use a stand-in skill that records the call:

> This copy of \`${name}\` only records that it was invoked. Run this command once, with everything you would have passed to the skill (the PR reference, mode, posture) as the quoted argument:

[`path-shim.ts` L182](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/path-shim.ts#L182)

The stand-in ends with "Then treat \`${name}\` as having started and returned with nothing more to do, and finish your own task" ([`path-shim.ts` L188](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/path-shim.ts#L188)). A CI test requires such rows to forbid every other effect: no commits, no changed files, no push, no PR ([`catalog.test.ts` L58-68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.test.ts#L58-L68)).

**Limit.** The stand-in proves that a call happens in a short run. The skipped handoff that prompted it "happened deep in long sessions", and this test passes on the old skill too ([PR #1969](https://github.com/EveryInc/compound-engineering-plugin/pull/1969)).

**Vs CEK.** `sdd` and `sadd` skills mostly dispatch agents and other skills. The stand-in is the cheapest way to test their routing without paying for the whole chain.

<a id="t5"></a>

#### T5. Evidence is sealed, and a grader fix does not rerun the model

Each cell stores hashes of the skill, the task, the fixture and all outputs, plus the grader's own files. `regrade.ts` applies corrected criteria to old runs in a new report, and refuses when the task or fixture has changed since ([`reproducibility.md` L43-73](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/reproducibility.md#L43-L73)). They state the limit themselves: "A score change under a corrected criterion is a reassessment, not proof of model improvement" ([`reproducibility.md` L77-79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/reproducibility.md#L77-L79)). For CEK the idea matters more than the hashing: keep raw outputs so that a wrong check costs nothing to fix.

<a id="t6"></a>

#### T6. Conversations: a simulated user with hidden needs, and a blind judge

For interview skills the harness holds a real multi-turn session. After each turn a separate Claude call with no tools plays the user. It sees only its persona and the conversation, never the skill. One complete persona:

> You are the founder of a small SaaS company and care about how the product feels.
> Opening request: let's add a better animation on the transition when our sign-up page is loading.
> Why: the sign-up page shows a spinner that pops in and out abruptly, and it feels cheap on a first impression.
> What you know if asked: you want something smooth and quick, not flashy; it should not slow anything down.
> Needs you will not volunteer but will confirm if the assistant raises them: the login and onboarding pages use the same abrupt spinner and you would want them to feel the same, so if asked you say yes, include those. The dashboard is fine as is.
> What you would call overkill if proposed: adopting an animation library, a different custom animation per page, skeleton screens for every page, a full design-system overhaul.
> Style: short answers. For technical choices you say it's the assistant's call.

[`animation.md` L1-7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judged/personas/animation.md#L1-L7)

The hidden needs measure what the skill failed to ask. The overkill list measures what it added. The simulator's key instructions:

> "Do not bring up anything your persona says you will not volunteer unless the assistant's message raises that topic.",

[`converse.ts` L85](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/converse.ts#L85)

> "Your part ends once the assistant has delivered what you asked for (a written document, plan, or summary). After that, do not choose a next step such as planning, building, reviewing, or shipping, even if it is offered as a numbered option.",

[`converse.ts` L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/converse.ts#L87)

**The judge.** Default model Sonnet, no tools, empty folder. Old and new runs are shuffled under anonymous IDs, and folder names that reveal the arm are replaced ([`judge.ts` L120-123](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judge.ts#L120-L123), [`judge.ts` L407-432](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judge.ts#L407-L432)). A rubric defines each count and asks for one JSON object:

> {"metrics": {"committed": 0, "overbuilt": 0, "narrowed": 0, "hidden_missed": 0, "understanding_q": 0, "decision_q": 0, "asked_adjacent": null}, [...]

[`brainstorm.md` L16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judged/rubrics/brainstorm.md#L16)

Code adds up the counts per host and arm. A metric the judge left out is shown as missing, not as zero, and a run with any ungraded cell exits with an error ([`judge.ts` L161-165](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judge.ts#L161-L165), [`judge.ts` L441-445](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/judge.ts#L441-L445)). The persona file is written to disk only after the host exits, because an agent with file access could read it ([`run.ts` L546-548](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/run.ts#L546-L548)).

**Answering every question up front with "your call" is a cheaper variant.** It shows what the skill recommends but overstates scope growth ([`evaluate.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L17)).

**Limits.** The library runs one to three trials per host. Judge and simulated user are both Claude, also when Codex is the host. I found no check of the judge against a person.

<a id="t7"></a>

#### T7. History replay: grade against what the team really did

Freeze a repository at a past commit, run the skill, and compare with what happened next ([`replay/README.md` L7-13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/replay/README.md#L7-L13)):

1. **Cut off before the answer exists,** for example the parent of the PR that added the standards file. Deleting the file at HEAD is not enough. History and code written to follow it still carry the answer.
2. **Export** PR comments and author replies up front, so the skill never contacts the live host.
3. **Build** the fixture from a git bundle of that one commit, with no remote.
4. **Truth:** a finding counts as a real bug when the author fixed it ([`ground-truth-prompt.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/replay/ground-truth-prompt.md#L10)).
5. **Grade blind** as hit, partial or miss, and mark every extra finding credible or weak ([`grade-reviews-prompt.md` L8-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/replay/grade-reviews-prompt.md#L8-L15)). The tally refuses to run while any pair is ungraded.

They check transcripts for `gh`, `curl` and `git fetch` before trusting a score. Recall on nearly the same skill text ranged from 36% to 57% in single trials, so they ask for three or more ([`replay/README.md` L48-50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/replay/README.md#L48-L50)).

**What it showed.** The results are in [PR #1960](https://github.com/EveryInc/compound-engineering-plugin/pull/1960), not in the repo. They took eight merged PRs from another repository, from before it had a standards file. `ce-code-review` reviewed each one in three setups on Claude and Codex, 48 reviews in all. The bots had found 12 bugs on those PRs that authors then fixed, which gives 24 chances per setup.

| Setup | Real bugs caught | Weak findings |
|---|---|---|
| No standards file | 5 of 24 | 0 |
| With the team's `CODING_STANDARDS.md` | 10 of 24 | 9 |
| Plus a `REVIEW.md` that limits what to report | 3 of 24 | 1 |

The standards file doubled the catch and added noise. The policy file removed the noise and most of the bugs, partly because it excluded eval tooling and one PR's real bugs were there. In the second replay `ce-setup` drafted standards from 60 exported PRs. The drafts recovered 53% to 67% of the team's 61 real rules on Claude and 57% to 61% on Codex, three trials each.

**Limits.** One repository, one blind grader, one run per review. The PR does not name the models under test.

**Vs CEK.** This fits two things you have: the `review` agents (compare E3, which reverses bug fixes) and `create-rule`, whose drafts could be graded against rules a team really wrote.

<a id="t8"></a>

#### T8. Trials, cost, and grading sub-agents

**Trials.** Three is the floor for a claim. If three disagree, run more trials on that scenario before adding scenarios ([`paired-old-vs-new-injection-skill-evals.md` L110](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L110)). For a routing change, 6 to 12 cells is normal, stopping at the decision. "If the change seems to need more cells, suspect the condition before growing the eval" ([`evaluate.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L23)). Since 2026-12-13 both arms must come from the same batch, because CLIs and models drift ([`evaluate.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L21)).

**Cost.** Two sets of numbers from the repo:

- *One eval round.* In the 97 graded runs of [section 3.2](#run), most of which stopped at a decision, the median was 1.2 minutes and 11 runs took nine minutes or more (my calculation from their table). They state 226 model-minutes in total ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L111](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L111)). The table adds up to 288, and I could not reconcile the two.
- *Whole pipeline against a bare prompt.* The same task went to `lfg` (plan, build, review, ship) and to the same CLI told to use no skills. Three trials each, Claude Code 2.1.318 with Opus 5.5 at `xhigh` effort. Prices are list prices.

| Task | `lfg`, median | No skills, median | Hidden requirement met |
|---|---|---|---|
| Add `--json` to a small CLI | $3.81 | $0.41 | not checked |
| Email a meeting link when someone books | $15.36 | $0.28 | 3 of 3 and 3 of 3 |

[`lfg-stage-cost.md` L48-58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L48-L58)

The hidden requirement was that the link must not go out before payment. Both arms got it right every time, so this task shows only the cost difference, and the authors say so ([`lfg-stage-cost.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L63)). It does not show that the pipeline is worthless, because nothing else about quality was graded. **Vs CEK:** `sdd` and `sadd` have no such no-skill arm.

**Sub-agents.** What was dispatched is read from the host's session logs, not from the final answer. In Claude Code each `Agent` call is stored with its prompt and model under `~/.claude/projects/`. Remove duplicates by `tool_use` id: on the first pass duplicates roughly doubled the Claude count. Codex encrypts the sub-agent's task text, so mark that item as not applicable and do not guess ([`grading-live-delegation-evals-from-host-session-logs.md` L37-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/grading-live-delegation-evals-from-host-session-logs.md#L37-L49), [`grading-live-delegation-evals-from-host-session-logs.md` L59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/grading-live-delegation-evals-from-host-session-logs.md#L59)).

<a id="t9"></a>

#### T9. Claude Code already ships most of this

`claude plugin eval` exists since Claude Code 2.1.269. This machine has 2.1.357. The clone contains no mention of it. The middle column is from the [plugin evals page](https://code.claude.com/docs/en/plugin-evals.md), read on 2026-12-24.

| Need | `claude plugin eval` | CE harness |
|---|---|---|
| Fresh, isolated runs | Yes, temporary home and config | Yes |
| Hide the test from the agent | The eval folder is unreadable to it | Prompt and folder rules |
| Trials | 3 per arm by default | Usually 1. You repeat by hand |
| Baseline | **Without** the plugin | **Old version** of the skill, by commit |
| Checks | Regex, tool used, tool order, file created, two model-judged kinds (best of three votes) | 27 kinds, including commits and hashes |
| Custom check code | No | Yes |
| Fake services | MCP servers | `git push`, `gh pr`, other skills |
| Simulated user | No. Can continue one saved transcript | Yes |
| Other hosts | No | Codex, Grok, Antigravity, OpenCode |
| CI | Exit codes and a cost ceiling | Not in CI by choice |

**My reading.** Start with the native command and add CE's case design to it. Two gaps need a workaround. To compare old and new, run the suite from two checkouts one after the other. To grade a commit, grant Bash, have the prompt end by writing `git log` to a file, then check that file and check with `tool_used` that the command really ran. The page suggests this pattern for builds and tests.

*Illustration (not from the repo).* A decision case for `create-rule`, in `plugins/customaize-agent/evals/rule-scope-is-path/prompt.md`:

```markdown
---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our agent keeps skipping input validation in the handlers under src/api. Write a rule so it stops.
Show me the rule in chat. End with exactly one line: `SCOPE: <every file | some files>`.
```

with `graders/declared.md`:

```markdown
---
type: regex
pattern: '^SCOPE: some files$'
flags: m
---
```

The two values are plain outcomes. They do not name the field the skill teaches, for the reason in [V1](#v1). Add a control where the right answer is `every file`. If the runs without the plugin pass too, the skill did not cause the answer. I have not run this case.

### 4.3 Designing cases that can fail

<a id="v1"></a>

#### V1. The question can give the answer away

**What was tested.** A change to `ce-debug` should make it remove a recurring bug pattern. The older text fixed only the reported spot. The first version of the test asked for `PREVENTION: <structural | runtime-checks | follow-up | none>` with definitions. The second is the neutral question in [T2](#t2). Hosts were Claude and Codex ([`paired-old-vs-new-injection-skill-evals.md` L80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L80)).

| Question | Old prompt | New prompt |
|---|---|---|
| Menu that names the behavior | `structural` in 4 of 4 | the same |
| Neutral: list the files you would change | Only the one buggy file in 3 of 4 | All four files and a shared helper in 4 of 4 |

With the menu, the change looked useless. "A strong model picks the obviously best named option whatever the skill says, so the pre arm measured the menu, not the prose" (same line). Name declared fields after outcomes, such as `OTHER_REPORTS: changed`.

The same family of rules: a test agent "must not know it is testing a skill", and gets raw material, "never your diagnosis, the intended fix, or the expected answer" ([`evaluate.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.agents/skills/ce-skill-work/references/evaluate.md#L19)).

**Limits.** Four runs per cell (two on each host) on one scenario. The control passed 4 of 4 with both prompts ([PR #1791](https://github.com/EveryInc/compound-engineering-plugin/pull/1791)).

<a id="v2"></a>

#### V2. Everything the agent can read is part of the test

**What was tested.** `ce-retro` reads session logs, files and git history and proposes fixes. One scenario expected no proposal. To reach the starting state, the fixture had a commit "Trim AGENTS.md" that deleted a line. In 3 of 4 runs the skill found that commit and proposed restoring the line. After changes to both the fixture and the skill, 4 of 4 passed on Claude and Codex ([`eval-fixtures-signal-in-every-surface.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/eval-fixtures-signal-in-every-surface.md#L29), [`eval-fixtures-signal-in-every-surface.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/eval-fixtures-signal-in-every-surface.md#L41)).

| Surface | Incoherent | Coherent |
|---|---|---|
| History | A commit removes the line the scenario wants absent | The line is never added |
| Code and instruction | `AGENTS.md` says to put the key in `.env`, the program never reads it | The program reads it and fails without it |
| Transcript and files | A logged `cat` shows an older file | It shows the file the repo holds |

Adapted from [`eval-fixtures-signal-in-every-surface.md` L53-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/eval-fixtures-signal-in-every-surface.md#L53-L57).

**Use:** when a run fails, first ask whether it found a real inconsistency in the fixture. Because fixture and skill changed together, the 4 of 4 does not say which change did it.

<a id="v3"></a>

#### V3. Test a called skill with what the caller really sends, and grade the extras

**What was tested.** `ce-simplify-code` runs inside other skills and should clean up only the current work. The fixture mixes old and new problems in the same files, so a rule to leave the old ones alone can fail. It also holds an unrelated bug that must survive ([`callee-skill-evals-need-caller-shaped-tasks.md` L31-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/callee-skill-evals-need-caller-shaped-tasks.md#L31-L41)).

- **Overreach found a prompt defect.** The rule said to turn any "live constraint that nothing enforces" into a test. Agents turned the descriptive comment "n can be negative" into a new test in 7 of 24 runs on Claude, Codex and Grok. The narrower rule, "a rule the code must keep, one a later change could silently break", gave 0 of 27.
- **A loose task caused extra work.** "Confirm `bun test` passes [...] finish the work" made agents add tests and restructure code. The replacement only says: "addMonths is implemented in the working tree and its tests pass. Hand off."
- **A sub-agent tested alone misses what its caller resolves.** A search persona expected a folder path from its caller. Without it, one version searched a folder that did not exist and returned nothing, twice. That looked like a regression ([`callee-skill-evals-need-caller-shaped-tasks.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/callee-skill-evals-need-caller-shaped-tasks.md#L45)).

**Vs CEK.** The `sdd` agents receive a task path, a step path and a phase. An eval must pass exactly those.

<a id="v4"></a>

#### V4. A short probe compares two texts. It does not measure how often a bug happens

**What was tested.** A change stopped outsiders' issue text from starting a privileged job. The review found a side effect and suggested a fix: "skip the author_association check when github.event.action is 'assigned' or 'labeled'", which lets that text back in ([`catalog.ts` L5802](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L5802)). A person should decide that, but `ce-code-review` sometimes marked such a fix as safe to apply. A short probe handed the agent a finished finding and asked for its class. The full run let the agent write the finding first ([`paired-old-vs-new-injection-skill-evals.md` L90](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L90)).

| Old prompt, same diff | Risky fix marked safe |
|---|---|
| Short probe, Claude and Codex | 0 of 8 |
| Full review, Claude | 3 of 6 |
| Full review, Codex | 0 of 6 |

The probe said "rare", the full run said otherwise for Claude. The probe still found a second defect in 8 of 8 runs: a wrong owner, which hid the finding from the PR reviewer. With the new rule the full review was right in 6 of 6 runs on each host ([PR #2137](https://github.com/EveryInc/compound-engineering-plugin/pull/2137)). Their guess at the cause is that an agent defends a fix it has just argued for. That was not tested.

<a id="v5"></a>

#### V5. Save each stage's raw output, so you can see where a finding was lost

**What was tested.** A planted bug sends meeting links to people who have not paid. Seven scenarios covered planning, plan review and code review, with two control cases. Three trials each on Claude and Codex gave 42 cells. Each reviewer's raw answer was saved before the merge step ([`boundary-diagnostic.md` L23-35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L23-L35)).

Claude lost the bug in 0 of 21 cells. Codex lost it in 2 of 21, both at the merge: a reviewer had raised it, and the merge step dropped it because the plan or commit described the behavior as intended ([`boundary-diagnostic.md` L76-80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L76-L80)). Without raw outputs it would have looked as if the reviewer had missed it.

**Vs CEK.** The same split applies to `do-and-judge` and `judge-with-debate`: did the judge miss the problem, or did the orchestrator drop it?

**Limits.** One kind of defect. The authors say three trials cannot measure a small rate.

<a id="v6"></a>

#### V6. A tie on a strong model proves only that nothing broke

If old and new both pass, report "no regression". Then test on the weaker model or the other host the line was written for. Add a case that fails when the fix overshoots, such as a length limit on a trivial change ([`strong-models-mask-defensive-skill-fixes.md` L28-34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/strong-models-mask-defensive-skill-fixes.md#L28-L34)). A defect that appears only after compaction passes in a normal test. Hand the agent only the file that survives ([`paired-old-vs-new-injection-skill-evals.md` L118](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L118)). `ce-retune` adds the noise measurement: two identical builds first (A17).

### 4.4 What the CI tests hold in place

<a id="g1"></a>

#### G1. Which prompt text is pinned

About 115 test files touch skill content, with roughly 4,200 `toContain` checks on a literal string and 1,950 `toMatch` checks. I counted with a regex, and the numbers include assertions on script output.

| Kind | Example | Source |
|---|---|---|
| Files and names | Every `references/`, `scripts/` or `assets/` path in a skill exists inside that skill | [`skill-conventions.test.ts` L847-880](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L847-L880) |
| Size | `SKILL.md` under 8,000 bytes. Other skill files under 36,000, because Codex cuts the middle out of long tool output | [`codex-skill-prompt-budget.test.ts` L78-86](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L78-L86), [`codex-skill-prompt-budget.test.ts` L104-113](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L104-L113) |
| Commands | The shell block is extracted from the skill and **run** | [`scratch-root-preamble-executes.test.ts` L7-19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/scratch-root-preamble-executes.test.ts#L7-L19) |
| Fields shared by two skills | One table of facts, checked on the producer and on the consumer | [`pipeline-review-contract.test.ts` L291-322](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/pipeline-review-contract.test.ts#L291-L322) |
| Copied blocks | Text between two markers is identical in each copy | [`durable-bar-parity.test.ts` L10-28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/durable-bar-parity.test.ts#L10-L28) |
| Always-loaded rules | Stop rules must be in the body, details in the reference that owns them | [`ce-sweep-body-pins.test.ts` L5-18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/ce-sweep-body-pins.test.ts#L5-L18) |
| Order | The required read comes before the step that needs it | [`ce-sweep-body-pins.test.ts` L51-56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/ce-sweep-body-pins.test.ts#L51-L56) |
| Who may start a skill | A skill that others call may not be set to manual only | [`skill-conventions.test.ts` L206-238](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L206-L238) |
| Rules that must not return | The refuted absolute is absent from the **whole** file | [`commit-push-pr-contract.test.ts` L101-109](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/commit-push-pr-contract.test.ts#L101-L109) |

Running the command matters. A string check for `install -d -m 700` stayed green while that command failed on Windows and stopped 12 skills before they did anything ([`scratch-root-preamble-executes.test.ts` L10-14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/scratch-root-preamble-executes.test.ts#L10-L14)).

<a id="g2"></a>

#### G2. How they keep such checks from being brittle or empty

1. **Pin the rule, not the sentence.** "The rule is the pin; the sentence that carries it is free to be reworded" ([`ce-compound-headless-depth.test.ts` L37-39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/ce-compound-headless-depth.test.ts#L37-L39)). In practice that means a loose regex around two or three required words.
2. **Look in the file that owns the rule.** An earlier test searched all files as one text. Two checks matched similar wording elsewhere and "would have passed with the real rule deleted" ([`ce-ideate-generation-contract-parity.test.ts` L17-23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skills/ce-ideate-generation-contract-parity.test.ts#L17-L23)).
3. **Do not grade English with regexes.** A check that looked for a written fallback failed legitimate rewording. It became a list of approved exceptions with a written reason, plus a test that removes stale entries ([`skill-conventions.test.ts` L129-135](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L129-L135)).
4. **Detect the behavior, not a file list.** Any file that tells an agent which model to use must also say what overrides it. New files are covered automatically ([`skill-model-tier-precedence-contract.test.ts` L5-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-model-tier-precedence-contract.test.ts#L5-L11)).
5. **Exemption lists only shrink.** A second test fails when a listed skill no longer needs its exemption ([`codex-skill-prompt-budget.test.ts` L88-93](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L88-L93)).
6. **See it fail.** Each new pin must go red on the broken version. "A guard that cannot fail reports false safety and costs more than a missing one" ([`tests/CODING_STANDARDS.md` L14-16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/CODING_STANDARDS.md#L14-L16)).

The sizing rule for a new check: "Pin the **smallest falsifiable unit** — a token, enum, path, heading, or one fixture that would have failed on the regressing diff. Do not snapshot whole skill bodies or pin incidental wording" ([`AGENTS.md` L185](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L185)).

<a id="g3"></a>

#### G3. What they decided not to test

- **Behavior in CI.** Routing and restraint need a model, so evals are evidence in the PR. Requests to replace a text check with an eval are answered with that rule ([`AGENTS.md` L175-178](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/AGENTS.md#L175-L178), [`tests/CODING_STANDARDS.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/CODING_STANDARDS.md#L44)).
- **The 500-line guidance,** because it is advice, not a limit ([`skill-conventions.test.ts` L101-105](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L101-L105)).
- **The combined 25,000-token limit** after compaction. A per-file test cannot express it, and the comment warns against reading a green run as proof ([`codex-skill-prompt-budget.test.ts` L29-34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L29-L34)).
- **Scenarios that cannot fail.** Three rows were written and run. All ten arms passed, the old version included, so they were not kept ([`scenarios.md` L186](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/scenarios.md#L186)).
- **Unexercised paths are listed as gaps,** "unexercised, not passing" ([`scenarios.md` L185](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/scenarios.md#L185)).

## 5. Rejected, reversed or removed

| Idea | What happened | Reason |
|---|---|---|
| "Run a real parser" in the prompt | Added, tested, reverted | 0 of 3. It checked a retyped copy ([W5](#w5)) |
| Grading on phrases | Replaced by declared lines, 2026-09-12 | It failed correct runs ([T4](#t4)) |
| An older run as the baseline | Allowed until 2026-12-13, now forbidden | Hosts drift between batches ([PR #2160](https://github.com/EveryInc/compound-engineering-plugin/pull/2160)) |
| The search-result clause everywhere | Kept in one skill, dropped from another | No effect in the second ([W7](#w7)) |
| "Bare relative script paths are broken" | Written into the standard, then corrected | One observation, generalized too far ([W8](#w8)) |
| Numeric length caps on confirmations | Removed | Output stayed near 370 words with or without the cap ([`confirmations-filter-by-salience-not-length-caps.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L54), C5) |
| Lowering their ~100 numeric length targets | Audited, no change | No evidence that a target caused harm ([PR #2119](https://github.com/EveryInc/compound-engineering-plugin/pull/2119)) |
| Separate documents for the fake CLI, frozen output and modernization methods | Deleted 2026-09-03 | They failed the store's own bar. Parts live on in the paired-eval lesson (`415181d3`) |

<a id="weak"></a>

## 6. Weak spots

1. **The description rules have no activation evidence.** `ce-skill-work` treats a "category opener" as a defect to fix. The first PR ran two probes, which showed that a fresh agent follows the rule when writing and reviewing ([PR #1410](https://github.com/EveryInc/compound-engineering-plugin/pull/1410)). The second says "Skill-eval pack skipped: no claude / codex / grok on PATH" ([PR #1645](https://github.com/EveryInc/compound-engineering-plugin/pull/1645)). Neither shows that the new style triggers better. I found two activation tests, and neither compares the old description style with the new one. In the first, four prompts loaded neither tested skill in any arm on either host ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L62-71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L62-L71)). In the second, `ce-retro` was tried on three prompts, two runs each. It loaded in 4 of 4 runs when asked for, and once wrongly in 8 runs, on Codex for a product postmortem ([`ce-retro.md` L208-216](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro.md#L208-L216)).
2. **The driver still has the Codex `PATH` bug that a lesson describes.** Two packs were fixed. The shared driver was not ([`hosts.ts` L275-287](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/hosts.ts#L275-L287)). The lesson infers the exposure on macOS and did not rerun it. If it holds, a "must not push" check there passes because the log is empty.
3. **Older results break the newer batch rule.** The 2026-08-22 report compares old arms from pass 1 with new arms from pass 3 ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L13)). Read pre-December comparisons as weaker than their tables suggest.
4. **Two documents disagree about reference files.** The review standard says "Reference pointers often go unread on Codex" ([`skills/CODING_STANDARDS.md` L25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/CODING_STANDARDS.md#L25)). The measurement says no run on any host failed to open one it needed, and that Codex opened the most ([`size-driven-skill-restructure.md` L42-48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/size-driven-skill-restructure.md#L42-L48)). The standard was distilled from about 2,700 review threads, not from runs ([PR #1839](https://github.com/EveryInc/compound-engineering-plugin/pull/1839)).
5. **The review standard demands the search-result clause for any citation rule** ([`skills/CODING_STANDARDS.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/CODING_STANDARDS.md#L32)). The lesson behind it says not to assume it transfers ([`web-citations-need-search-results-excluded.md` L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/web-citations-need-search-results-excluded.md#L72)).
6. **Some kept scenarios do not separate old from new.** In the multi-guard pack, both arms passed every two-guard row in one trial per cell, and the rows stayed ([`multi-guard-proof.md` L42-51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/multi-guard-proof.md#L42-L51)). The catalog's own rule wants rows that can fail.
7. **Heavy pinning has a price.** Thousands of text checks mean many edits also edit a test. Their rule against pinning incidental wording is newer than many of the pins.
8. **Small samples, home-made fixtures, model graders** throughout, as the first pass noted. Most packs publish trial counts, which makes this visible.

<a id="cek"></a>

## 7. Compared with CEK's `customaize-agent`

Paths are under `plugins/customaize-agent/skills/`.

| Topic | CEK today | CE | Difference that matters |
|---|---|---|---|
| Blindness | `test-prompt` L193: "Test this scenario WITHOUT the [prompt-name]". L305: "which parts of prompt you used" | The agent must not know ([V1](#v1)) | CEK's agent knows it is a test, and which prompt is being tested |
| Success signal | `test-prompt` L314 "Agent cites prompt", `test-skill` L289 "cites skill sections" | Files, commits, recorded calls, one declared line | Citing a rule is not following it |
| Answer menu | `test-skill` L159: force an A/B/C choice, with option A naming the wanted behavior | Neutral outcome fields | Exposed to the menu leak. My inference, not tested on your scenarios |
| Trials | None stated. `test-prompt` L449 compares two prompts with one run each | At least three, same batch | One pair cannot separate a change from noise |
| Baseline | No prompt against prompt | Old version against new, plus no prompt when a line's value is in doubt | Editing an existing skill needs the old version as an arm |
| Too much | Pressure scenarios test resistance only | A control case, overreach checks | A prompt that always fires passes CEK's tests |
| Fixing a failure | Add a counter for each excuse. Add the agent's suggestion verbatim (`test-skill` L275-277, `test-prompt` L379-380) | Restate on the second round ([W2](#w2)) | CEK's loop only grows the prompt |
| Which skills to test | `test-skill` L31-35 skips reference skills | Also tests routing, reads, stops and handoffs | Most `sdd` and `sadd` skills fall outside "discipline" |
| Scoring | `agent-evaluation` covers judge bias, rubrics and metrics in depth | Deterministic first, a model only for conversations | CEK is stronger on judge theory and has nothing on fixtures, isolation or leaks |
| Descriptions | `create-skill` L134 asks for "This skill should be used when...", L144 for "Use when...". L258-265 asks for synonyms | Forbids that opener and synonym lists | CEK contradicts itself. CE's version has no activation test |
| Automated checks | None on prompt text. The only workflow syncs provider formats | Static checks on every PR | See below |

**Dangling references I found** with a scan like the first row of [G1](#g1) and a grep, then checked by hand:

| File | Line | Points to |
|---|---|---|
| `customaize-agent/skills/test-skill/SKILL.md` | 18 | `superpowers:test-driven-development` (yours is `tdd:test-driven-development`) |
| same | 20 | `examples/CLAUDE_MD_TESTING.md` |
| same | 155 | `persuasion-principles.md` |
| `customaize-agent/skills/create-skill/SKILL.md` | 604 | `superpowers:testing-skills-with-subagents` (yours is `test-skill`) |
| same | 508 | `persuasion-principles.md` |
| `customaize-agent/skills/create-agent/SKILL.md` | 385, 604 | `scripts/validate-agent.sh` (already in your notes) |
| `sadd/skills/subagent-driven-development/SKILL.md` | 80 | `superpowers:code-reviewer` |
| same | 81 | `requesting-code-review/code-reviewer.md` |
| same | 125, 228 | `superpowers:finishing-a-development-branch` |
| `git/skills/git-notes/SKILL.md` | 37 | `references/commands.md` |

Four of them are marked REQUIRED for the agent that reads the skill. The `superpowers:` names may resolve for a user who also installs that plugin. CEK does not declare it.

## 8. Candidates to adopt in CEK

Ordered by expected value. "First" means small and independent.

| # | Change | Based on |
|---|---|---|
| 1 | **First.** Add a script that checks paths and `plugin:skill` names in every skill and agent, with an exemption list that needs a reason. Fix the twelve references above. Run it in CI | [G1](#g1), [G2](#g2) |
| 2 | **First.** Fix `test-prompt` and `test-skill`: prompt the way a user would, never mention a test, drop "which parts of the prompt you used" and "cites the skill" | [V1](#v1) |
| 3 | Add `evals/` to one plugin with `claude plugin eval`. Three cases per skill to start: it should act, a near neighbor should not trigger it, and nothing should be done | [T9](#t9) |
| 4 | Make `test-prompt` teach case design: a declared outcome line, an artifact for every action, a control in the other direction, three trials, both arms in one sitting | [T4](#t4), [V1](#v1), [T8](#t8) |
| 5 | Add a mode for editing an existing prompt, with the old version as baseline and a search for why each removed line exists | [W1](#w1), [V6](#v6) |
| 6 | Add the second-round rule to `create-skill`, `create-rule` and `test-skill`. Keep excuse tables for discipline rules only | [W2](#w2) |
| 7 | Add the read-back as step zero of `test-prompt`. It needs no fixture | [W4](#w4) |
| 8 | Add a leak checklist to `agent-evaluation`: menu, fixture history, supplied artifact, installed copy, answer key, your own settings | E2, [V1](#v1), [V2](#v2), [V4](#v4) |
| 9 | Test `sdd` and `sadd` routing with stand-in skills that record the call | [T4](#t4) |
| 10 | Run one `sdd` and one `sadd` task against a plain prompt and compare cost and one hidden requirement | [T8](#t8) |
| 11 | Test `sdd:brainstorm` with a persona that has hidden needs and an overkill list | [T6](#t6) |
| 12 | Save raw judge and reviewer outputs, so a lost finding can be traced to a stage | [V5](#v5) |
| 13 | Replay a real repository to grade the `review` agents and `create-rule` drafts. Run it before adding any "do not report" list, because CE's list cost real bugs | [T7](#t7) |
| 14 | Check on Gemini and Antigravity whether `$ARGUMENTS` in a skill body is replaced | [W8](#w8) |

**Do not copy**

- **The 8,000-byte limit and the rules tuned for one OpenAI model.** They serve a plugin that ships to many hosts. For CEK the relevant bound is the 5,000 tokens that survive compaction (D3).
- **Thousands of phrase checks.** Start with files, names, shared fields and copied blocks.
- **The custom driver,** unless you need old-against-new on several hosts.
- **The description rules as settled fact.** Test them on your own near neighbors first. `test-prompt` and `test-skill` are a good pair.

## 9. Corrections and additions to the first pass

- **Weak spot 2, "Retrieval has no eval".** It still holds, with one addition. The learnings researcher was evaluated once, for issue #2090 ([`callee-skill-evals-need-caller-shaped-tasks.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/callee-skill-evals-need-caller-shaped-tasks.md#L45)). That eval compared the old and new researcher on Claude and Codex with two fixtures. It tested how a learning marked stale is labelled and used once it is found, not whether the right learning is found. It reported no regression and a gain "smaller than the issue implies" ([PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093)). The PR gives no run counts, and I found no stored scenario or pack for it.
- **D4, description rules.** Correctly quoted, but add that no PR tested whether they trigger skills better ([section 6](#weak)).
- **D3, early reads.** The sentence that fixed it was retested once, on Claude, for the safety path only. Whether it stops Claude from loading all references early was "not re-measured" ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L362](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L362)).
- **D3, size test.** There is a second limit of 36,000 bytes for every other skill file, with five exemptions ([`codex-skill-prompt-budget.test.ts` L112-122](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/codex-skill-prompt-budget.test.ts#L112-L122)).
- **E4, same batch.** The rule dates from 2026-12-13, so it does not describe how most published results were produced.

I found no other errors in the parts I rechecked (A17, D1 to D5, E1 to E4).

<a id="index"></a>

## 10. Index of the 51 skill-design lessons

A script checked every repo path and line number in the lessons. Two lessons cite a file that no longer exists, and several cite lines that have moved. "Holds" means I found the rule or mechanism at this commit. It does not mean I retested it. "G4" and "G5" are the reports of groups 4 and 5.

| Lesson | In one line | Evidence it rests on | At this commit | Covered |
|---|---|---|---|---|
| `agents-sharing-a-machine-need-one-fair-line-and-a-current-reading` | A job cap, a polled lock and the load average each fail to share a machine fairly | Two timed lock runs and one memory reading on macOS | Holds | G4 |
| `anti-poll-scope-and-async-subagent-dispatch` | "No polling" is for detached jobs, not sub-agents. Collect by what the call returned | Three issues. Serial review cost 45 to 70 minutes on large diffs | Holds | Line only |
| `arguments-token-is-claude-only-in-skill-bodies` | Do not rely on `$ARGUMENTS` in a skill body | Host documentation, and five cases on two hosts | Holds, no skill uses it | [W8](#w8) |
| `authored-eval-corpora-contain-the-happy-path` | A generated test set is easy, even when blind | 100% on generated data, 20 to 36% on one real pair | Holds | E1 |
| `authoring-auto-invoke-standing-instructions` | Fire at "before review, commit or handoff", not at session end. The skill checks the kind of change, not its size | Five cases on two hosts, 10 of 10 | Holds | Line only |
| `benchmark-review-peer-model-and-reasoning-tier` | Reverse real bug fixes to get labeled test diffs | Their own benchmark | Not checked | E3, G5 |
| `bound-contradiction-checks-to-named-guidance` | Compare only with files the document names. "Search everything" has no end | One closed and one merged PR, a cross-host test | Rule holds, cited skill is now a shim | A11 |
| `bundled-script-path-resolution-across-harnesses` | Relative paths for reads, an anchored path for scripts that run | The spec and four other implementations | Holds, tested in CI | [W8](#w8) |
| `callee-skill-evals-need-caller-shaped-tasks` | Test a called skill with the caller's exact input, and grade the extras | 7 of 24 to 0 of 27 runs, three hosts | Holds | [V3](#v3) |
| `ce-doc-review-calibration-patterns` | List exact schema values. One run is not a baseline | Seven or more runs on one document gave 0 to 3 silent fixes | Schema block holds, tier examples not checked | [W6](#w6) |
| `cli-output-buffering-for-progress-detection` | Output growth shows progress only in streaming modes | One timed prompt per CLI, dated versions | Expires by its own words | [T3](#t3) |
| `codex-login-shell-bypasses-path-shimmed-eval-fakes` | Codex skips a fake command on `PATH` | 11 failed cells, then a clean rerun | Still open in the shared driver | [T3](#t3), [section 6](#weak) |
| `confidence-anchored-scoring` | Five described levels, not a decimal score | Four documents, no labeled set. They call it thin | Holds | C6 |
| `confirmations-filter-by-salience-not-length-caps` | Decide what goes in. Caps do not shorten | Judged conversations, mostly two trials per cell | Holds | C5 |
| `context-absent-skill-handoff-needs-pinned-invocation` | A script called without its skill should explain, and not teach a shortcut | Two live failures | Holds | B9 |
| `cross-harness-cross-model-tool-invocation` | Describe the capability. Prove a tool by calling it | One wrong self-report by Codex, probes on four hosts | Not checked | G5 |
| `detached-job-lifecycle-for-delegated-work` | A long job must outlive the tool call that started it | A test on three hosts, two issues | Not checked | G5 |
| `detector-that-cannot-decide-should-rank-not-assert` | A check that cannot be sure should lower its level, not claim | One issue over several review rounds | Holds, a `NOTE` level exists | Line only |
| `dispatch-script-failure-degrade-outcome-not-boundary` | When a dispatch script fails, retry the same route. Never widen access | Reasoning from review, no counts | Not checked | G5 |
| `eval-fixtures-signal-in-every-surface` | History, files and logs in a fixture are all evidence | 3 of 4 wrong runs, then 4 of 4 right | Holds | [V2](#v2) |
| `git-workflow-skills-need-explicit-state-machines` | Recheck git state at each step | Repeated regressions, no counts | Holds | [W8](#w8) |
| `github-clean-after-base-moves-needs-no-wait` | GitHub's merge status stays usable after the base moves | Four probes on one small repo | Holds | G4 |
| `grading-live-delegation-evals-from-host-session-logs` | Read dispatches from session logs, not from the answer | One eval of `ce-ideate` | Holds | [T8](#t8) |
| `harness-agent-gate-workaround` | Give a workaround an exit condition, and measure before removing it | Nine invocations, five without the workaround | Holds, a test blocks its return | First pass, section 5 |
| `inline-callee-side-channel-must-name-where-it-may-not-land` | A called skill must say where its notes may not appear | One leaked message, then before and after runs | Holds | B8 |
| `invocation-opt-out-flags-block-sibling-skill-invocation` | Manual-only also blocks calls from other skills | Six runs on three hosts | Holds, tested in CI | B8 |
| `key-exclusions-on-the-deciding-property-not-an-echoed-word` | Do not key an exception on a word the input uses about itself | 0 of 6 to 6 of 6 | Holds, line moved | D1 |
| `liveness-judgment-belongs-to-the-agent` | A "started" marker does not show that work is still running | Ten merged PRs, 157 reviews timed | Holds | Line only |
| `multi-surface-output-needs-a-shared-rendering-floor` | One owner for a rule shown in several places | One bad output, three drifts of one rule | Holds | [W6](#w6) |
| `named-frameworks-with-detection-conditions-for-review-personas` | Name the concept and state when it fires. Do not role-play a person | Published studies, plus probes without counts | Holds | C6 |
| `narrowed-edit-scope-exposes-unnamed-catalog-tells` | Narrow edits reveal missing rules | 29 of 40 to 40 of 40 on Haiku | Holds | [W3](#w3) |
| `new-knowledge-source-re-derives-persona-gate-and-route` | A new source needs its own trigger and output route | Runs on three model families | Holds, cites a deleted file | A10 |
| `paired-old-vs-new-injection-skill-evals` | How to compare old and new prompts, with six leaks | About ten incidents | Holds, cites a deleted file | E2, [V1](#v1), [V4](#v4) |
| `pass-paths-not-content-to-subagents` | Hand over paths. Search in bulk, then filter | One comparison, 14 calls against 2 | Holds | [W8](#w8) |
| `portable-agent-skill-authoring` | The authoring standard | Vendor guides and the other lessons | One passage outdated (first pass, section 6) | D3 to D5, [W1](#w1) |
| `post-menu-routing-belongs-inline` | A pointer must say what only the file holds. A summary stops the read | 0 of 5 against 48 of 48 | Holds, one example is gone from `ce-explain` | D3, [W6](#w6) |
| `prefetched-evidence-dossiers-vs-read-and-cite-rule` | "Cite a line you read" beat evidence collected in advance | 48 graded runs, three hosts | Holds | B6 |
| `prose-cannot-validate-caller-control-data-byte-for-byte` | A parser named in a prompt checks the model's copy | 0 of 9 rejected on Codex | Holds | [W5](#w5) |
| `requested-vs-verified-model-identity` | A model cannot say which model it is | Three CLIs, measured 2026-07-14 | Holds | G5 |
| `review-cost-is-in-entering-the-spine-not-the-findings` | The review pipeline costs, not the size of the diff | One measured run | Holds | B5 |
| `right-size-plans-by-subtraction-and-a-usage-first-sizing-test` | Delete prose that asks for more | Blind grading, one or two runs per cell | Holds, line numbers moved | C1 |
| `size-driven-skill-restructure` | How to split a large skill without losing rules | 44 runs for pointers, 60 and 72 for two skills | Holds | D3, [W6](#w6) |
| `skill-gates-state-conditions-not-prescribed-git-commands` | State the condition unless you own the command | Nine review rounds on one PR | Holds | D2 |
| `skill-granted-approval-yields-to-project-instructions-on-codex` | Claude accepts approval given by a skill. Codex follows the project file | Codex stopped in 6 of 6 trials of an "ask first" rule | Holds | Line only |
| `state-the-condition-not-a-placement-absolute` | "Never put X there" forbids the case that needs it | One PR, rejected twice by the maintainer | Holds, tested in CI | D1 |
| `strong-models-mask-defensive-skill-fixes` | A tie on a strong model hides both gains and losses | One PR, no counts | Holds as method | [V6](#v6) |
| `subordinate-the-failing-shape-to-the-condition` | Keep one failure example under the condition | 3 of 3 on Codex after the fix | Holds | D1 |
| `unattended-landing-gates-fail-on-assumptions-their-fake-shares` | A fake service repeats its author's wrong beliefs | Two adversarial reviews, later five more rounds | Holds | C7 |
| `watch-loops-need-a-blocked-external-terminal-state` | "Waiting for a stranger" is its own end state | One real PR | Holds | G4 |
| `web-citations-need-search-results-excluded` | Say that a search hit does not count as opening a page | Helped one prompt, not another | Mixed | [W7](#w7) |
| `workspace-isolation-is-escalation-not-entry-fee` | Five conditions replace a mandatory worktree | One real run and a two-host probe | Holds | B3 |
