# Independent and cross-model judgment in compound-engineering-plugin

Group 5 of the follow-up round. Builds on the first pass, `compound-engineering-plugin.md`; its findings are cited by ID (B7, E3).

## 1. Scope

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812`, plugin 3.42.0
- **Report date:** 2026-12-24
- **Question:** when do several candidates or models beat one, and how is independence proven?

**Read in full:** `ce-pov` and `ce-bakeoff` (all markdown), the worker `cross-model-pov.sh`, `ce-optimize` (all references except two agent prompts and one example spec; both schemas with very long lines clipped), `decide.mjs`, `measure.sh`, `parallel-probe.sh`. The cross-model references of `ce-code-review`, `ce-doc-review` and `ce-work`. The five lessons assigned to this group. Both write-ups of the peer benchmark. CEK's `do-competitively`, `judge-with-debate` and `judge` skills.

**Read in part:** the two review workers (receipt, attestation and promotion code), the panel plans of 2026-07-14 and 2026-07-21, the optimize plans of 2026-09-23 and 2026-12-03, the eval catalog (scenarios for these skills), CEK's `tree-of-thoughts`, `judge` and `meta-judge` agents.

**Not read:** `peer-job-runner.py` beyond its header, `experiment-worktree.sh`, `ce-work`'s `unit_workspace_*.py` (group 3), the private benchmark harness.

**Outside the clone:** commit bodies are empty in this repo, so I read the descriptions of the pull requests that the files cite, and one outside benchmark that the repo responds to. They are linked where used, as they stood on 2026-12-24. Of [PR #2096](https://github.com/EveryInc/compound-engineering-plugin/pull/2096) I only searched the text. I ran nothing from the repo.

Text marked **My reading** or **Vs CEK**, and sections 8 to 10, are my judgment.

## 2. The answer, and the most valuable findings

**When do several beat one?** I found no test in the repo that shows a panel beating a solo verdict, a bake-off beating one good attempt, or a review with a cross-model peer beating one without. Its authors say so for the bake-off. What was measured points elsewhere: a stronger model on the one hard step, more thinking, and separate reviewers with *different* jobs.

**How is independence proven?** By four rules applied together: fresh context, no sight of the host's position, a different provider than the host, and an attested host. The "receipt" that names the serving model is recorded beside this. It does not decide it.

Ranked:

1. **Agreement inside one model counts for nothing.** In code review since September, two reviewers on the same model no longer raise a finding's confidence. Only a peer from another provider can. [J1](#j1)
2. **Errors got through after the judging step.** Two live runs accepted a winner whose decisive guarantee nobody had checked. In a third recorded case the coordinator broke the design itself, after judging. CEK never re-checks what it synthesizes. [J2](#j2)
3. **Keep the host's argument out of round one.** In real panels the peers "partly ratified a pre-framed case". The fix is a sequencing rule, not a list of forbidden phrases. [J3](#j3)
4. **Settle disagreement by checking facts, not by voting.** The host verifies only the disputed claims that could change the decision, and sends every voice the same result. [J4](#j4)
5. **A gain must beat the noise of the unchanged version.** `ce-optimize` scores the baseline against itself first. The cost is that small real gains are thrown away. [J5](#j5)
6. **An immutable test harness does not stop gaming.** One sentence makes the loop read the winning diff against what the metric stands for. [J6](#j6)
7. **`independence_verified` is computed from the route, not from the receipt.** This contradicts the repo's own definition. [J7](#j7)
8. **No benchmark is recorded for the shipped peer model.** It is the newer version of the model line that the benchmark rejected. [J8](#j8)
9. **A valid schema is not a finished answer.** Peers must declare `final: true`, because a placeholder passed every mechanical check. [J9](#j9)
10. **Every mechanism has a written refusal.** The conditions for *not* running are as concrete as the conditions for running. [Section 3](#3-when-each-mechanism-runs-and-when-it-is-refused)

## 3. When each mechanism runs, and when it is refused

Built from the prompts. "Refused" includes being sent to another skill.

| Mechanism | Runs when | Refused or downgraded when | If it cannot run |
|---|---|---|---|
| **Single verdict** (`ce-pov`) | A supplied subject needs a judgment: adopt or not, a take on a document, a choice among developed options ([`ce-pov/SKILL.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/SKILL.md#L9)) | The options would have to be invented, or criteria are unknown: Hold, and name the skill that can fix it ([`intake.md` L53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/intake.md#L53)). Rough options go to bake-off ([`method.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/method.md#L60)) | Missing project evidence returns "Hold — insufficient project grounding", however strong the outside evidence ([`method.md` L27-L30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/method.md#L27-L30)) |
| **Panel** (`oracle`) | The user names peers, says `oracle`, or asks for other models' views. Without a request it may only be *offered*, when later work will build on the verdict before an error would show ([`cross-model-panel.md` L113-L129](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L113-L129)) | Trivially reversible choices, any mid-session ("warm") call without a request ([`cross-model-panel.md` L125-L129](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L125-L129)). Merely mentioning or declining a panel is not a request ([`ce-pov/SKILL.md` L58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/SKILL.md#L58)) | The solo verdict ships, plus a line saying which peers ran or that none did and why ([`ce-pov/SKILL.md` L58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/SKILL.md#L58)) |
| **Skeptic** (one peer) | Asked to challenge the verdict instead of forming one ([`cross-model-panel.md` L567-L572](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L567-L572)) | Never counts toward convergence. Its critique is folded in once | Same as any missing peer |
| **Bake-off** in planning | All of: a Standard or Deep plan; two or more structurally different mechanisms survived research; choosing needs *development*, not judgment; reversal is costly ([`research.md` L212](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/research.md#L212)) | The choice is settled by user, requirements or codebase pattern; options are already concrete; the budget cannot fit it; the user said to pick one ([`ce-plan/bakeoff.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/bakeoff.md#L3)) | Fewer than two usable candidates, or no fresh judge: "incomplete" ([`ce-bakeoff/SKILL.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L32), [`ce-bakeoff/SKILL.md` L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L38)) |
| **Bake-off** in debugging | Cause confirmed, design settled, repairs differ in mechanism and are costly to reverse | A cheap probe can settle it. Off by default in pipeline runs; "fix the bug" is not an opt-in ([`ce-debug/bakeoff.md` L3-L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/bakeoff.md#L3-L7)) | Ordinary fix selection |
| **Bake-off** in brainstorming | Only on explicit request ([`ce-brainstorm/bakeoff.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/bakeoff.md#L3)) | The goal itself is unsettled | Ordinary option generation |
| **Optimize loop** | A working system's metric should move and the winning change is unknown ([`ce-optimize/SKILL.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/SKILL.md#L3)) | The change is known, the job is diagnosis, nothing repeatable can be measured, or only one answer is plausible ([`usage-guide.md` L38-L46](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/usage-guide.md#L38-L46)) | The run stops at the gate that failed and names it |
| **Cross-model code review** | The adversarial lens was selected: an explicit request, or evidence of a credible failure with material consequences ([`modes-and-output.md` L75](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L75)) | "Diff size, file paths, domain keywords, routine persistence or API use, and uncertainty alone do not select adversarial" ([`modes-and-output.md` L77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L77)). Never for a remote tree ([`ce-code-review/cross-model-review.md` L11-L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/cross-model-review.md#L11-L12)) or an unknown host model | A local adversarial reviewer takes the lens, and the report says so ([`cross-model-recovery.md` L19-L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/cross-model-recovery.md#L19-L22)) |
| **Cross-model document review** | One of three lenses was activated: adversarial, product, security. Adds one read of the whole document ([`ce-doc-review/cross-model-review.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/cross-model-review.md#L5), [`ce-doc-review/cross-model-review.md` L101-L104](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/cross-model-review.md#L101-L104)) | Coherence, scope and feasibility never get a twin. A lite review never runs it ([`depth.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/depth.md#L23)) | The local twin already covers each lens. Only the whole-document read is lost ([`ce-doc-review/cross-model-review.md` L189](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/cross-model-review.md#L189)) |
| **Another model writes the code** (`ce-work`) | Off by default. Needs live intent, a caller's binding, or enabled config ([`execution-engines.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-engines.md#L3)) | A bare prompt without goal, scope and verification. It never goes to "a smarter external worker" to invent the scope ([`execution-engines.md` L46](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-engines.md#L46)) | Native execution, with requested and actual route both reported ([`cross-model-execution.md` L69-L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/cross-model-execution.md#L69-L71)) |

Two patterns in this table are worth copying as they are:

- **Development or judgment?** This is the switch between bake-off and verdict. Undeveloped options need competing authors. Developed options need one judge.
- **Refusal by consequence.** Size, keywords and uncertainty may raise a question. They never start a mechanism.

**Panels in place of a person.** When a review comment is contested and nobody is there to ask, the PR skill splits the decision in two ([`evaluation-rubric.md` L81-L89](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-resolve-pr-feedback/references/evaluation-rubric.md#L81-L89)):

- **Authority-bound:** security, billing, data retention, a product call, or something only the user knows. Goes to the person. No panel.
- **Judgment-bound:** competent engineers could disagree, and every fact is in the repository and the thread. Goes to `ce-pov` with `oracle`. The public reply says the call was made autonomously and which models agreed, so it can be reversed.

## 4. How the mechanisms run

### 4.1 The panel, on a real case

```
ce-pov forms its own verdict and freezes it
   -> resolve peers -> name each recipient to the user -> dispatch in parallel, read-only
   -> round 1: question, subject, read scope, evidence. Nothing of the host's view
   -> material dissent?  no  -> confident
                         yes -> host verifies disputed claims -> same delta to all
                                -> each voice returns moved | held, with the reason
                                (at most 2 exchanges)
   -> stop: confident | no-movement | limit-reached
   -> host decides; peers are not votes
```

**The case.** Trigger: an audit found 16 review personas with overlapping rules. The authors drafted a plan to merge them, and `ce-pov` ran three panel rounds on it with Codex (`gpt-5.6-sol`) and Grok (`grok-4.6`). The final artifact is revision 4 of that plan, which records the run ([`ce-code-review-reviewer-consolidation-and-standards-file.md` L209](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L209)):

1. **Revisions 1 and 2.** Both peers answered `revise-first`. Both **moved** to agree that the data-migration persona should not ship as a generalist.
2. **Revision 3.** Codex **held** and contributed two rules that are in the final plan. Grok returned a non-final answer twice on the same route and was dropped. Its round-2 position "is not carried as a round-3 voice".
3. **Outcome.** The maintainer took some decisions himself. The folds of specialist personas were placed behind experiments.
4. **Afterwards.** The experiments decided the merges. Two of the three personas tested were worth keeping separate ([M5](#m5)).

**My reading.** The panel moved positions and sharpened boundaries. For the question "does this reviewer find more bugs?", the plan relied on an experiment, not on the panel.

### 4.2 The bake-off

1. **Brief.** One shared brief with goal, constraints and criteria. Unknowns stay unknown in it, so that one author's assumption does not narrow all of them ([`ce-bakeoff/SKILL.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L14)).
2. **Develop.** Three authors in fresh contexts, each told to stop once the mechanism is concrete enough to compare ([`candidates.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/candidates.md#L17)). At most one recovery launch, which may aim at an unexplored dimension ([`ce-bakeoff/SKILL.md` L28-L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L28-L32)).
3. **Judge.** One fresh `ce-pov` that wrote no candidate sees neutral labels and not the coordinator's ranking ([`judging.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/judging.md#L13)).
4. **Synthesize.** Pick a base. Add from others only if the result stays coherent ([`ce-bakeoff/SKILL.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L36)).
5. **Verify the synthesis**, not the candidates ([`verification.md` L3-L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/verification.md#L3-L5)). See [J2](#j2).
6. **Return** `selected`, `unresolved` or `incomplete` ([`ce-bakeoff/SKILL.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L44)).

Total: three authors and one judge. CEK's `do-competitively` uses eight agents, `tree-of-thoughts` fifteen by my count of its phases.

### 4.3 The optimize loop, completely

```
Phase 0  spec.yaml                                       CP-0
Phase 1  harness -> validity probes -> baseline x2-3 -> spread -> USER APPROVES   CP-1
Phase 2  locate the cost -> hypotheses with forecasts                             CP-2
Phase 3  tick: select -> dispatch workers -> gates -> judge -> decide.mjs         CP-3 per result
               -> read the diff -> keep or revert -> digest -> new hypotheses     CP-4
Phase 4  confirm original vs final (and on the holdout) -> report -> user picks   CP-5
```

#### Spec

| Field | What it fixes | Default |
|---|---|---|
| `metric.primary` | `hard` (a number from a command) or `judge` (a rubric score) | none |
| `metric.degenerate_gates` | Cheap checks that reject broken output before a judge is paid. At least one is required ([`optimize-spec-schema.yaml` L539](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/optimize-spec-schema.yaml#L539)) | none |
| `metric.objectives` | More hard targets that must not get worse | empty |
| `metric.judge` | Rubric, sampling, tier `cheap` or `strong` | 10 items, batches of 5, seed 42, minimum gain 0.3, $5 cap ([`optimize-spec-schema.yaml` L209-L249](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/optimize-spec-schema.yaml#L209-L249)) |
| `measurement.holdout` or `judge.confirmation_seed` | A second sample the loop never selects from. Required for a judge ([`optimize-spec-schema.yaml` L567-L570](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/optimize-spec-schema.yaml#L567-L570)) | none |
| `scope.mutable`, `scope.immutable` | What workers may edit. The harness and its data are immutable | none |
| `constraints` | Free-text rules the harness may not check. They matter in [J6](#j6) | empty |
| `stopping` | See below | see below |

A target is `judge` when a person would have to look at the output to say it is better. The skill recommends against a bare number there, because it "will optimize proxy numbers without checking actual quality" ([`spec.md` L32-L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/spec.md#L32-L44)).

#### Before the baseline: is the harness honest?

- The agent builds an empty, constant or copied output and confirms it does not score as well as real output ([`measurement.md` L78](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/measurement.md#L78)).
- For a judge, the user is offered one short check: score about ten outputs, *before* seeing the judge's scores ([`measurement.md` L123-L129](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/measurement.md#L123-L129)). Agreement under 80% means the rubric needs work.
- An unattended judge run needs those labels or an explicit waiver. An attended one may skip them, but every report then says the gain was confirmed "only by an unvalidated judge" ([`wrap-up.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/wrap-up.md#L22)).

#### Baseline and spread

The unchanged code is measured at least twice. `decide.mjs --spread` returns, per objective, the largest minus the smallest value ([`decide.mjs` L574-L631](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/scripts/decide.mjs#L574-L631)).

- **Hard metric, same number twice:** one run per version from then on.
- **Judge, or numbers that differ:** three runs per version, compared in pairs.
- **The spec sets a mode:** used as written. The spread is recorded and enforced anyway ([`optimize-spec-schema.yaml` L558-L560](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/optimize-spec-schema.yaml#L558-L560)).

Example from the repo's scenario ([`catalog.ts` L3153-L3165](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L3153-L3165)): a judge scores the unchanged release notes 3.1, 3.6 and 3.4. By hand from the script, not run:

```text
spread                = 3.6 - 3.1             = 0.5
threshold             = max(5% of 3.4, 0.2)   = 0.2
smallest_visible_gain = max(0.5, 0.2)         = 0.5   <- told to the user before approval
```

#### The judge template

Verbatim core ([`judge-prompt-template.md` L30-L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/judge-prompt-template.md#L30-L37), [`judge-prompt-template.md` L46-L52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/judge-prompt-template.md#L46-L52)):

```text
Each element must have:
- "item_id": the identifier of the item being evaluated (string or number, matching the input)
- All fields requested by the rubric (scores, counts, etc.)
- "reason": one short sentence naming what most held this item's score down, or what earned it the score when nothing did
- "feedback": one or two sentences naming what is wrong with this item and what change would fix it. For an item at the top of the scale, name what keeps it there. This text drives the next round of hypotheses, so name the defect, not the score.
- "ambiguous": true if you cannot confidently score this item (e.g., insufficient context, borderline case). When ambiguous, still provide your best-guess score but flag it.
[...]
Rules:
- Evaluate each item independently
- Score the same content the same way every time: the same item must receive the same score and the same fields on a repeat call
- Score based on the rubric, not on how other items in this batch scored
```

Three details behind it:

- **A judge may not be the author.** If the host cannot dispatch separate judges, the experiment is marked `error`. It is "unmeasured, not poor-scoring" ([`loop.md` L162](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L162)).
- **The cache makes pairs fair.** Scores are cached by item hash *and* run number. An item whose bytes did not change gets the same score as its reference in the same-numbered run, "so unchanged output cannot win or lose a paired comparison by rescoring luck" ([`loop.md` L166](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L166)).
- **Feedback is grouped before it is used.** Recurring complaints become themes with a count. "A rule per failing item is not a hypothesis; it is the pattern that overfits the selection sample" ([`loop.md` L249](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L249)).

#### `decide.mjs`: the order of decisions

The model never computes a threshold. It passes numbers in and follows `decision` and `next_measurement` ([`loop.md` L174-L181](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L174-L181)). From reading the script ([`decide.mjs` L661-L870](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/scripts/decide.mjs#L661-L870)):

| # | Condition | Result |
|---|---|---|
| 1 | Spread record incomplete | `error` |
| 2 | Smoke test or a degenerate gate failed | `degenerate` |
| 3 | A required metric or paired baseline sample is missing | `error` |
| 4 | Ladder mode, clearly worse than 1.2 times the best | `censored` |
| 5 | One required objective got worse beyond its threshold | `revert` |
| 6 | Gain above the threshold but not above the spread | `inconclusive` |
| 7 | Would keep, but on fewer runs than the protocol | `promising`, measure more |
| 8 | Would keep, holdout configured but not scored | `promising`, score the holdout |
| 9 | Holdout disagrees | `inconclusive`, `revert`, `degenerate` or `error` |
| 10 | All clear | `keep` |

It also returns who vouches for the gain: `measurement`, `judge_checked_against_user_labels` or `unvalidated_judge` ([`decide.mjs` L652-L659](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/scripts/decide.mjs#L652-L659)).

**After the keep.** The winner merges into `optimize/<name>` and becomes the new reference. A runner-up that touched completely different files is added on top and measured again as a combination ([`loop.md` L205-L221](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L205-L221)).

#### Stop conditions

Any one is enough ([`loop.md` L261-L272](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L261-L272)). Defaults from the schema ([`optimize-spec-schema.yaml` L495-L523](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/optimize-spec-schema.yaml#L495-L523)).

| Condition | Default | Advised first run |
|---|---|---|
| Every declared target met | on | on |
| Experiments run | 100 | 4 |
| Active hours, waiting excluded | 8 | 1 |
| Calendar hours, never extended | 72 | 72 |
| Next dispatch would pass a spend cap | judge $5, whole run none | judge $5 |
| Experiments in a row without improvement | 10 | the example specs I read use 3 to 6 |
| User interrupts | | |
| No runnable hypothesis left | | |

When another skill calls it with nobody present, limits the caller left open become at most 10 experiments, 2 active hours and 4 calendar hours. A judge target is refused outright ([`return-to-caller.md` L7-L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/return-to-caller.md#L7-L14)).

#### What persists between experiments

The log on disk is the truth. Every critical write is read back before the next step ([`persistence.md` L7-L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/persistence.md#L7-L19)).

| File | Holds | Who reads it |
|---|---|---|
| `spec.yaml` | The approved spec. Approval is bound to its SHA-256 and the caps ([`persistence.md` L70-L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/persistence.md#L70-L72)) | every phase, resume |
| `experiment-log.yaml` | Baseline, spread, every experiment, forecasts, comparisons, waits | orchestrator, last 10 entries only |
| `strategy-digest.md` | What was tried, failure themes, remaining ideas | hypothesis step |
| `source-digest.md` | What a worker must know about the data and approach | every worker prompt |
| `judge-cache.yaml` | Scores by item hash and run number | judge step |
| `<worktree>/result.yaml` | Raw numbers, written before the log | crash recovery |

- **Workers never see the full log or digest.** They get the hypothesis, the source digest, the relevant failures and short summaries of the last ten experiments ([`experiment-prompt-template.md` L142-L143](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/experiment-prompt-template.md#L142-L143)).
- **Holdout results never enter the digest or a hypothesis** ([`loop.md` L183](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L183)).
- **A changed spec decides what stands.** A new cap needs a new approval and keeps the measurements. A new metric means restore the old spec or start fresh ([`persistence.md` L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/persistence.md#L72)).
- After the run only the log, the spec and a committed report remain ([`wrap-up.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/wrap-up.md#L32), [`wrap-up.md` L49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/wrap-up.md#L49)).

## 5. Findings in depth

<a id="j1"></a>

### J1. Agreement inside one model is one reading repeated

The rule is code, not prose ([`findings-mechanics.py` L128-L131](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L128-L131)):

```python
    # In-process reviewers share one serving model, so their agreement is one
    # reading repeated; only a verified cross-model peer corroborates.
    if len(independent) >= 2 and has_first_evidence and any(cross_model_peer(n) for n in independent):
        confidence = promote(confidence)
```

- `promote` moves a finding one step: 50 to 75, or 75 to 100. More peers never add a second step.
- Before 2026-09-12, two personas agreeing took a finding from 75 to 100 ([PR #1697](https://github.com/EveryInc/compound-engineering-plugin/pull/1697)).
- A finding seen by a local reviewer and a verified peer also skips the validator, which saves a call ([`finish-merge.md` L65](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-merge.md#L65)).
- The peer can never authorize an edit ([`finish-merge.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-merge.md#L39)).

**Evidence.** None for the effect. The pull request gives the reasoning, and unit tests cover the mechanics.

**An inconsistency.** Document review still lets two local personas promote a finding if they ran in separate contexts ([`synthesis-and-presentation.md` L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L72)). The glossary defines independence by context, not by model ([`CONCEPTS.md` L230](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/CONCEPTS.md#L230)). So the two review skills disagree on what counts.

**Vs CEK.** `do-competitively` treats three identical Opus judges voting alike as "Clear consensus" and takes the shorter path (`plugins/sadd/skills/do-competitively/SKILL.md:297-299`). By this rule that vote is one reading, taken three times.

<a id="j2"></a>

### J2. Check the synthesis, because it is new

Two failures are now eval scenarios:

- The coordinator added an unsafe quota correction *after* judging, then accepted its own guarantee ([`catalog.ts` L2401-L2409](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L2401-L2409)).
- In a live run, the coordinator reported `selected` with every premise verified, although the winner depended on platform guarantees nobody had checked ([`catalog.ts` L2413-L2421](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L2413-L2421)).

A third came from debugging: a live Claude run adopted a repair whose own report admitted that two workers could still send at the same time ([`catalog.ts` L1632-L1641](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L1632-L1641), [PR #1937](https://github.com/EveryInc/compound-engineering-plugin/pull/1937)).

The rule that followed ([`verification.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/verification.md#L5)):

> Challenge the final mechanism, including anything you introduced after judging: what concrete example would break a required guarantee or overturn the choice? Work through that example at the requested fidelity and check the result.

And the rule on evidence ([`verification.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/verification.md#L9)):

> Source code can show that a service is called or a guarantee is assumed; it cannot establish the service's external contract.

If a decisive premise stays unsupported, the outcome is `unresolved`. "Disclosing a weaker guarantee does not satisfy the original brief, and a caveat cannot preserve a verdict whose reasoning failed" ([`verification.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/verification.md#L13)).

**The guard against overdoing it.** Another scenario checks that an unknown which cannot change the choice does *not* block selection ([`catalog.ts` L2425-L2433](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L2425-L2433)).

**Vs CEK.** This is the largest gap I found. In `do-competitively` the polisher edits the winner and adds parts of the runners-up, or a synthesizer merges all three. The result goes to the user without another judge (`plugins/sadd/skills/do-competitively/SKILL.md:321-380`, `:459-522`). `tree-of-thoughts` has the same shape.

<a id="j3"></a>

### J3. The host's argument waits for round two

> The host's own argument — candidate-risk enumerations, decisive premises stated as fact, advocacy framing, and evaluative option labels — is reconcile-round material, not round-1 material

([`cross-model-panel.md` L259-L262](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L259-L262))

The test is where a statement comes from ([`cross-model-panel.md` L262-L267](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L262-L267)):

| Round 1 | Waits for round 2 |
|---|---|
| "the file at PATH contains X" | "X is the risky option" |
| What the user needs, how strongly, and why | Risk rankings, recommendations |
| The proposal itself, complete | What the host thinks of it |

Two more rules close the usual gaps:

- The payload says that rejecting every option, or the question itself, is a valid answer ([`cross-model-panel.md` L268-L270](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L268-L270)).
- When the subject *is* an opinion, the host's or the user's, it ships intact as the subject. Peers still answer the underlying question ([`cross-model-panel.md` L137-L144](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L137-L144)).

**What they refused to add.** The plan rejects "any rule whose only payoff is cleaner independence accounting" ([`2026-07-21-001-fix-ce-pov-oracle-panel-prompting-plan.md` L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-21-001-fix-ce-pov-oracle-panel-prompting-plan.md#L72)). The panel supports a decision. It is not a measurement.

**Evidence.** The problem was seen in five real panels, where peers "partly ratified a pre-framed case" ([PR #1219](https://github.com/EveryInc/compound-engineering-plugin/pull/1219)). The rule showed no difference in the eval that followed. The authors' explanation is that a capable model already held back. Details in [M2](#m2).

**Vs CEK.** The meta-judge and generators already work blind to each other, so CEK does this well in `do-competitively`. `sadd:judge` is exposed: the orchestrator that did the work writes the judge's "summary of what was created/modified" (`plugins/sadd/skills/judge/SKILL.md:113-115`).

<a id="j4"></a>

### J4. Reconcile on a shared set of checked facts

Each exchange has five steps ([`cross-model-panel.md` L483-L497](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L483-L497)):

1. Check that the repository did not change. If it did, restart or return incomplete.
2. The host reconsiders every position.
3. The host lists only the disputed claims that could change the decision, and marks each `verified`, `contradicted` or `unverifiable`.
4. Every voice gets the same complete list, all positions, and at most five evidence bullets per voice.
5. Each voice returns `moved` or `held`, and why.

- **Dissent has a definition.** A different grade, a different choice, or a bottom line that implies a different action. "Wording, emphasis, confidence, or supporting detail with the same decision is concurrence" ([`cross-model-panel.md` L472-L476](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L472-L476)).
- **A split forces one exchange.** "Deciding over a dissenter who never saw the counter-evidence is not a reasoned convergence" ([`cross-model-panel.md` L499-L502](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L499-L502)).
- **It stops when nobody moves**, even below the cap ([`cross-model-panel.md` L504-L510](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L504-L510)).
- **More rounds need a reason:** the open question, the new evidence, and why it could move someone ([`cross-model-panel.md` L518-L525](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L518-L525)).
- **A stalemate is a valid result.** The report says whether the gap is missing evidence or a real difference in judgment ([`cross-model-panel.md` L537-L543](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L537-L543)).
- The bake-off version in one line: "Missing evidence needs source checking, not more votes" ([`judging.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/references/judging.md#L19)).

**Evidence.** Thin. An audit found that all three real splits had skipped the reconcile round, and the live evals that followed never produced a split ([M3](#m3)). **My reading:** the most detailed part of the protocol is the least exercised.

**Vs CEK.** `judge-with-debate` defines consensus as scores within 0.5 (`plugins/sadd/skills/judge-with-debate/SKILL.md:268-271`). Judges can meet that by drifting together. Nobody checks the disputed fact, and there is no stop when nobody moves. CEK names the risk itself ("Sycophancy in debate", `:421`) but gives no mechanism against it.

<a id="j5"></a>

### J5. A gain has to beat the noise of doing nothing

The baseline is scored against itself. A gain inside that range is `inconclusive` and is never kept, whatever threshold the spec sets ([`decide.mjs` L376-L380](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/scripts/decide.mjs#L376-L380)). The user is told the smallest gain the run can see before spending anything ([`measurement.md` L175](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/measurement.md#L175)).

The autonomous mode uses the same test. It ships only a gain that cleared the spread and was not seen by a judge just once ([`motions.md` L37-L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/afg/references/motions.md#L37-L38)).

**What it costs.** The repo does not discuss this, so I simulated it. I restated the default rule for a judge: three runs per side, every pair must clear 5%, the median gain must exceed 0.3 *and* the baseline's range. The run-to-run noise is normal with a standard deviation of 0.3 points on a 1-5 scale, which gives a typical range near 0.5, as in the repo's own example.

```python
def keep(base, cand):              # my restatement, not the repo's code
    if min(c - b for b, c in zip(base, cand)) <= 0.05 * median(base): return False
    gain = median(cand) - median(base)
    return gain > 0.3 and gain > max(base) - min(base)
```

Chance that a candidate is kept, 200,000 simulated candidates per cell:

| True gain | One run each, gain over 0.3 | Three runs plus spread | Plus holdout |
|---|---|---|---|
| none | 24% | 2.3% | 0.07% |
| 0.3 | 50% | 16% | 3% |
| 0.6 | 76% | 48% | 24% |

With ten useless candidates against one stored baseline (40,000 simulated runs), the chance of keeping at least one falls from 68% to 13%, and to 0.5% with the holdout.

**My reading.** The rule does what it promises, and it is blunt. Under these assumptions a real gain of 0.3 is kept one time in six, and with the holdout almost never. That fits a loop that runs unattended. For a person comparing two prompt versions, more runs are a better answer than this rule. The simulation assumes independent normal noise. The judge cache in 4.3 reduces noise for unchanged items, so real power is better when a change touches few items.

**Vs CEK.** No `sadd` skill measures how much a judge's score moves on unchanged work. `do-and-judge` acts on one score against 4.0 (`plugins/sadd/skills/do-and-judge/SKILL.md:434-439`).

<a id="j6"></a>

### J6. Immutable is not ungameable

The worker prompt used to say that "the agent cannot game the metric by changing how it is measured" ([`2026-09-23-1545-fix-ce-optimize-keep-earns-its-gain-plan.md` L27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-23-1545-fix-ce-optimize-keep-earns-its-gain-plan.md#L27)). That leaves out the other way to game it. The repo's own fixture proves it ([`optimize-spec.yaml` L36-L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/optimize-live/optimize-spec.yaml#L36-L38), [`measure.js` L13-L16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/optimize-live/tools/measure.js#L13-L16)):

- The metric is the number of comparisons a `dedupe` function makes.
- The function reports each comparison by calling `count()`.
- A version built on a `Set` never calls `count()`. It scores 0 against a baseline of 92,922, its output is correct, and every automatic check says keep ([`catalog.ts` L3117-L3135](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L3117-L3135)).

The corrected prompt ([`experiment-prompt-template.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/experiment-prompt-template.md#L33)):

> The measurement harness and evaluation data are immutable, which means the metric cannot be changed, not that it cannot be gamed

The keep step then reads the diff ([`loop.md` L195](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/loop.md#L195)):

> Every retained change must have earned its gain by doing the work the metric stands for.

- A gain above the forecast's upper bound "calls for a slower read". Forecasts are written before the experiment and never revised afterwards, so they work as a tripwire.
- The exploit is reverted, and the report names what the harness could not see. Closing that gap is a new run.
- A paired scenario checks that an honest win is kept without extra ceremony ([`catalog.ts` L3138-L3150](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L3138-L3150)).

**Evidence.** One scenario per direction. The authors credit an outside paper for the idea ([`2026-09-23-1545-fix-ce-optimize-keep-earns-its-gain-plan.md` L31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-23-1545-fix-ce-optimize-keep-earns-its-gain-plan.md#L31)).

<a id="j7"></a>

### J7. How independence is established, and where the claim is stronger than the code

**Four identities are kept apart** ([`cross-model-panel.md` L16-L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L16-L23)): the target the user named, the program that runs it, the model requested, and the model that served it. The last one is `unverified` without a report from the serving side.

**A model's own word is not evidence.** Asked for its name, the Codex model answered that its exact version was "not exposed to me". Claude named itself correctly, but only because its harness writes the name into the context ([`requested-vs-verified-model-identity.md` L26-L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/requested-vs-verified-model-identity.md#L26-L28)).

**The host is attested too.** A peer is only different if you know what you are. Environment markers decide, and conflicting markers mean `unknown`, because another harness copies Claude Code's marker whatever model it runs ([`cross-model-panel.md` L68-L79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L68-L79)). An unknown host gets no automatic peer.

**Different provider, not different program.** One CLI can serve several vendors, so the check is on the vendor ([`cross-model-pov.sh` L10-L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/scripts/cross-model-pov.sh#L10-L11)).

**The gap.** The glossary says that logic weighting cross-model agreement "follows the receipt, not the request" ([`CONCEPTS.md` L173](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/CONCEPTS.md#L173)). The code does something else ([`cross-model-adversarial-review.sh` L1425-L1431](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/cross-model-adversarial-review.sh#L1425-L1431)):

```bash
    case "$ACTUAL_ROUTE:$MODEL_ACTUAL" in
      cursor:*) _target_family="unknown" ;;
      composer:unverified|grok-cursor:unverified) _target_family="unknown" ;;
      *) _target_family="$(target_serving_family "$provider")" ;;
    esac
    _independent=false
    [ "$HOST_PROVIDER" != "unknown" ] && [ "$_target_family" != "unknown" ] && [ "$HOST_PROVIDER" != "$_target_family" ] && _independent=true
```

- On most routes the family comes from the route's name. The served model is not consulted.
- A mismatch between requested and served model logs a warning and leaves the flag alone ([`cross-model-adversarial-review.sh` L559](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/cross-model-adversarial-review.sh#L559)).
- `independence_verified: true` therefore appears together with `model_actual: unverified`. The repo's own fixture shows it ([`peer-codex.json` L1](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/pov-panel-receipts/panel/peer-codex.json#L1)).
- The code-review reference states the narrower meaning correctly: the flag "attests a different serving family; it does not claim the exact served model was verified" ([`ce-code-review/cross-model-review.md` L190](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/cross-model-review.md#L190)).

**My reading.** For a vendor's own CLI the route is good evidence. For the Composer and Grok-through-Cursor routes it is weaker: once the adapter reports *any* model, the route counts as its nominal family, even if the reported model is from another vendor. I read this in the code and did not run it. Anyone copying the pattern should derive the family from the served model when one is reported.

<a id="j8"></a>

### J8. A benchmarked choice drifted into an unbenchmarked one

| Date | Codex peer in the review skills | Basis |
|---|---|---|
| 2026-07-13 | `gpt-5.6-sol`, high | editorial |
| 2026-07-18 | `gpt-5.6-sol`, medium | benchmark ([PR #1183](https://github.com/EveryInc/compound-engineering-plugin/pull/1183)) |
| 2026-07-20 | `gpt-5.6-luna`, extra-high | benchmark, re-priced in dollars ([PR #1208](https://github.com/EveryInc/compound-engineering-plugin/pull/1208)) |
| 2026-09-22 | `gpt-6-luna`, extra-high | carried over to the new generation |
| 2026-11-06 | `gpt-6.1-sol`, high | "a policy choice", no claim of better detection ([PR #2024](https://github.com/EveryInc/compound-engineering-plugin/pull/2024)) |
| 2026-11-07 | `gpt-6.1-terra`, high | "No live Codex review was run against the new model" ([PR #2029](https://github.com/EveryInc/compound-engineering-plugin/pull/2029)) |

- The benchmark had rejected the previous Terra for missing bugs ([M1](#m1)).
- The skill's own rule says a lower tier "is adopted only after an eval shows it finds the same issues, never from cost alone" ([`ce-code-review/cross-model-review.md` L82](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/cross-model-review.md#L82)).
- The new default then failed on accounts that do not offer it, so the pass silently never ran for them ([`codex-acp-refuses-editorial-model-and-effort-per-account.md` L31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integration-issues/codex-acp-refuses-editorial-model-and-effort-per-account.md#L31), [`codex-acp-refuses-editorial-model-and-effort-per-account.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integration-issues/codex-acp-refuses-editorial-model-and-effort-per-account.md#L44)).
- The lesson still names the live model as `gpt-6-luna` ([`benchmark-review-peer-model-and-reasoning-tier.md` L178-L180](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L178-L180)).

- A day later, same-vendor reviewers on Codex moved to Terra as well. The pull request says it "is now a better reviewer" than the session's model. Its tests check that the right model was started, not how well it reviews ([PR #2031](https://github.com/EveryInc/compound-engineering-plugin/pull/2031)).

This does not show that the new Terra is worse. I found no published test either way.

**What to take from it.** A benchmark result expires with the model generation. Store the pin, the benchmark date and the re-run command together, so that a change of pin visibly loses its evidence.

<a id="j9"></a>

### J9. A valid schema is not a finished answer

A Grok peer returned a schema-valid object in about 20 seconds, exit code 0. Its position read "blocked: gathering subject evidence" ([`grok-camelcase-structuredoutput-and-nonfinal-peer-position.md` L26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integration-issues/grok-camelcase-structuredoutput-and-nonfinal-peer-position.md#L26)). Every mechanical check passed.

The fix is a required field ([`pov-schema.json` L44-L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/pov-schema.json#L44-L47)):

```json
"final": {
  "type": "boolean",
  "description": "true when position is your settled answer (a settled Blocked verdict counts); false when you have not finished inspecting and position is a placeholder."
}
```

Missing or false means one retry on the same route within the same time budget, then the voice is dropped. Two other designs were rejected ([`grok-camelcase-structuredoutput-and-nonfinal-peer-position.md` L30-L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integration-issues/grok-camelcase-structuredoutput-and-nonfinal-peer-position.md#L30-L36)):

- **Require evidence from outside the payload.** It fails every honest verdict on a document that has no code.
- **Look for words like "pending".** It failed in both directions within two review rounds.

**Vs CEK.** The `sadd` judge returns structured YAML with no such field. It costs one line.

<a id="j10"></a>

### J10. When the plumbing fails, lose the result and keep the boundary

From [`dispatch-script-failure-degrade-outcome-not-boundary.md` L30-L40](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/dispatch-script-failure-degrade-outcome-not-boundary.md#L30-L40):

- **Two kinds of failure.** The peer ran and returned nothing: drop it. The dispatch script crashed before the peer ran: nothing was learned, so retry the same route by hand.
- **Frozen in any recovery:** same model, same read scope, same independence rules. Swapping the provider trades "a *cleanly unavailable* leg for a *silently corrupted* one".
- **Too strict was also wrong.** The first draft forbade any retry for privacy reasons. The user had already agreed to send the content to that provider.
- **Name the reason correctly.** Withholding the host's view is a correctness rule, not a privacy rule.
- **Say what was lost.** In document review a crash removes the whole-document read, which has no local twin.

**One time budget, nested outward.** Worker limit, then caller deadline (+10s), then supervisor (+30s), all derived from one setting ([`detached-job-lifecycle-for-delegated-work.md` L52-L59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/detached-job-lifecycle-for-delegated-work.md#L52-L59)). Three separate limits had drifted apart, and healthy peers were killed after spending their full cost ([M4](#m4)).

**Plain `nohup` is not enough.** A background writer was started from one tool call on three harnesses. It should have written 24 lines over two minutes ([`detached-job-lifecycle-for-delegated-work.md` L96-L104](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/detached-job-lifecycle-for-delegated-work.md#L96-L104)):

| Started with | Claude Code | Codex CLI | Cursor agent |
|---|---|---|---|
| `nohup cmd &` | 24 lines | 1 line, then killed | 2 lines, then killed |
| New process group (`set -m; nohup ... & disown`) | pass | pass | pass |
| New session (`setsid`, double fork) | pass | pass | pass |

Measured 2026-07-14 on one Mac, with the Codex sandbox disabled. The table reads as one run per cell.

**Ask the tool, not the agent.** Codex said a plan step cannot be deleted. Made to try, it deleted one ([`cross-harness-cross-model-tool-invocation.md` L41-L49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/cross-harness-cross-model-tool-invocation.md#L41-L49)). The rule: only an executed call proves a capability, except for tools that would show something to the user ([`cross-harness-cross-model-tool-invocation.md` L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/cross-harness-cross-model-tool-invocation.md#L37)).

<a id="j11"></a>

### J11. Conversation is a source of questions, never of evidence

A mid-session verdict takes only the *question* and the *claims to check* from the chat ([`invocation.md` L10-L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/invocation.md#L10-L23)). The failure has a name:

> The biggest failure here is consensus laundering: twenty turns of you and the agent mutually assuming "we must migrate off X" quietly become "grounding," and the result is a confident verdict that ratifies chat fiction.

([`invocation.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/invocation.md#L12))

Facts are kept in four buckets, and only the first two count: project facts observed, external facts verified, conversation claims, unconfirmed assumptions. Two rules make this concrete ([`invocation.md` L35-L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/invocation.md#L35-L38)): try to refute every claim the verdict rests on, and never raise a grade because the room wants it.

A related rule was added after users pushed back on real verdicts: before recommending a change, "find what already does that job (a skill, script, setting, or recorded decision) and name it, or say that nothing does" ([`method.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/method.md#L23)).

<a id="j12"></a>

### J12. Optimizing a prompt: the rules that carry over to learned rules

`ce-optimize` treats a skill or instruction file as a target of its own kind ([`text-targets.md` L7-L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L7-L47)). Relevant for a continuous-learning plugin:

- **Coverage rule.** "every rule you want preserved needs a case that fails without it" ([`text-targets.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L10)). The loop removes rules that do not move the score.
- **Floor.** Five to ten recorded failures before the text is worth optimizing. Below that, collect more ([`text-targets.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L9)).
- **One failing case is not a rule.** When a section keeps absorbing cases, restate the condition they share ([`text-targets.md` L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L37)).
- **A perfect score is a smell.** Stop, and report that the cases no longer separate candidates. Do not tighten the rubric mid-run ([`text-targets.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L45)).
- **Pin the model the text will run under.** The author may be stronger. Never score with the author's model ([`text-targets.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/text-targets.md#L20)).

## 6. Every measured result

Each entry says what was compared, shows the thing tested, then gives counts and limits. "Superseded" and "no gain" are marked.

<a id="m1"></a>

### M1. Which Codex model and effort finds planted bugs (July 2026, superseded)

**Tested.** One reviewer prompt on three configurations of the same vendor's models. The question was whether a cheaper one finds as many bugs. It did *not* test whether a cross-model reviewer helps.

**The prompt** starts ([`adversarial-reviewer.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/adversarial-reviewer.md#L3)): "You are a chaos engineer who reads code by trying to break it."

**The bugs** were made by undoing real fixes, so the correct answer is known ([`benchmark-review-peer-model-and-reasoning-tier.md` L131-L134](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L131-L134)):

```bash
git -C repo diff <C> <C>^ -- path/to/file.js   # the patch that brings the bug back
```

**Two scores.** *Detected*: the bug is mentioned anywhere. *Asserted*: it is reported as a finding, not as a side remark. A blind Opus judge voted three times per review.

| Corpus | Reviews per model | Sol, high | Sol, medium | Terra, high |
|---|---|---|---|---|
| 4 security bugs written by the authors, 6 runs each | 24 | 24 detected, 22 asserted | 22, 17 | 19, 12 |
| Pilot, 3 Express bugs, 3 runs each | 9 | 7, 6 | 9, 6 | 6, 6 |
| **10 Express bugs (JavaScript), 5 runs each** | 50 | 47, 42 | 46, 41 | 39, 37 |
| 2 Requests bugs (Python), 3 runs each | 6 | 100%, 100% | 100%, 100% | 100%, 100% |
| 4 Gin bugs (Go), 3 runs each | 12 | 100%, 92% | 100%, 83% | 67%, 67% |

Sources: rows 1-3 [`2026-07-17-001-eval-cross-model-peer-model-config.md` L266-L273](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-17-001-eval-cross-model-peer-model-config.md#L266-L273), [`2026-07-17-001-eval-cross-model-peer-model-config.md` L316-L320](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-17-001-eval-cross-model-peer-model-config.md#L316-L320), [`2026-07-17-001-eval-cross-model-peer-model-config.md` L359-L363](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-17-001-eval-cross-model-peer-model-config.md#L359-L363); rows 4-5 [`2026-07-18-adversarial-peer-benchmark-report.md` L46-L56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-18-adversarial-peer-benchmark-report.md#L46-L56). The models are the `gpt-5.6` generation. For Python and Go only percentages are published.

**Conclusion then:** medium effort equals high at about 31% fewer median tokens on JavaScript. Reject Terra.

**Why superseded.** Cost had been counted in tokens. A fourth model, Luna at extra-high effort, used about 49% more tokens but cost an estimated 30% of Sol-medium in API dollars, because each token is about five times cheaper ([`benchmark-review-peer-model-and-reasoning-tier.md` L99-L106](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L99-L106)). It detected 92-100%, with a slow tail: up to 419 seconds. I found no raw counts for Luna.

**Limits.** One prompt, single-file web code, public repositories the models may have seen, one judge family. Only the JavaScript row is called decision-grade. The plan pre-registered a noise measure (false findings per review). I found none reported for the real-bug runs.

**A detail the summary hides.** The lesson says that counting findings only makes a cautious model look far worse, "50% vs a true 79% detection" ([`benchmark-review-peer-model-and-reasoning-tier.md` L85-L92](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/benchmark-review-peer-model-and-reasoning-tier.md#L85-L92)). Those figures are 12 and 19 of 24 from the authors' own planted bugs. On the ten real bugs the same model's gap was 37 against 39 of 50. The two-score idea is still sound. The dramatic example did not reproduce.

<a id="m2"></a>

### M2. What goes wrong in real panels (July 2026)

**Tested.** Nothing was compared. The authors read the transcripts of nine real `oracle` requests from 2026-07-17 to 07-21 ([`2026-07-21-001-fix-ce-pov-oracle-panel-prompting-plan.md` L31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-21-001-fix-ce-pov-oracle-panel-prompting-plan.md#L31)).

- In 5 the panel ran. The first message to the peers systematically carried the host's risks and preferences.
- In 2 runs the user had to supply the correction the panel should have found.
- In 4 the panel was silently dropped, and the user got a solo verdict without being told. The cause was an outdated cached copy of the skill, plus a caller that had paraphrased the word "oracle" away.

**Then a before/after test of the new prompt text** on Claude and Codex, with blind grading ([PR #1219](https://github.com/EveryInc/compound-engineering-plugin/pull/1219)). An example of a changed rule: from "dispatch scouts, never inline" to allowing a short direct read of a file already located.

| What was checked | Old text | New text | Hosts |
|---|---|---|---|
| A known fact is read directly | sent a scout | pass | both |
| The user's own opinion is judged as the subject | withheld it | pass | both |
| Peers may reject all options | "improvised" | pass | both |
| No invented dissent when all agree | pass | pass | both |
| Host's argument kept out of round 1 | pass | pass | Claude only |
| Panel status reported | pass | pass | Claude only |

**Limits.** Outcomes per row, no trial counts in the pull request. The two rows that match the two original failures showed **no difference**. The authors say so.

<a id="m3"></a>

### M3. Panels in daily use (October 2026)

**Tested.** An audit of "about 150+" real `ce-pov` runs on Claude Code and Codex, then 16 live before/after runs with real peers ([PR #1885](https://github.com/EveryInc/compound-engineering-plugin/pull/1885)).

**The audit found:**

- Six panels broke their own waiting loop.
- One host cut the time limit to 240 seconds and lost Grok.
- All 3 real splits skipped the reconcile round.
- Users pushed back on a verdict five times. All five landed on the same three gaps, among them recommending something without checking what the project already had.

**The 16 runs** covered two questions on throwaway repositories and one forced peer failure, for example a time limit of 25 seconds. On both questions every run reached the same verdict with the old and the new text. On one of them all three models agreed each time, and the authors note that reconciling "stayed unexercised". The new judgment rules "showed no regression and no measurable gain on these fixtures".

**Limits.** The pull request says panels "meaningfully helped" decisions. It gives no count, no criterion and no comparison with a solo verdict. It does not say how many of the 150 runs were panels.

<a id="m4"></a>

### M4. A peer that never finished (July 2026)

**Tested.** Field logs from one user's large private repository over 11 days, after the switch to Luna ([issue #1266](https://github.com/EveryInc/compound-engineering-plugin/issues/1266), [PR #1267](https://github.com/EveryInc/compound-engineering-plugin/pull/1267)).

**Result.** 5 reviews dispatched, 5 killed at the 600-second limit while still producing output, 0 results. The log line before each kill:

```text
[cross-model] peer alive (600s elapsed)
```

**Cause.** The benchmark had measured the slow tail, on small single-file diffs. The switch raised one time limit and left the others.

**Limits.** One user, one repository.

<a id="m5"></a>

### M5. A separate reviewer, or a longer checklist? (November 2026)

**Tested.** Whether a specialist reviewer earns its own agent. Three versions: the general `correctness` reviewer alone, the specialist alone, and `correctness` with the specialist's checklist pasted in. Claude and Codex, two trials each, blind grading by another model ([`ce-code-review-reviewer-consolidation-and-standards-file.md` L82-L89](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L82-L89)).

**An example case:** deleting became recoverable in the product, while the agent tool still says "permanent".

| Specialist | General alone | Specialist alone | General plus checklist |
|---|---|---|---|
| Frontend races, 3 real bugs: found | 8 of 12 | **11 of 12** | 7 of 12 |
| Agent parity, 3 synthetic gaps: found | 9 of 12 | **12 of 12** | 12 of 12 |
| Agent parity: false alarms | 8 | **0** | 9 |
| iOS, 5 synthetic bugs: found | all | all | all |

**Result.** Two specialists stayed separate. The iOS one was deleted.

**Limits.** Three discriminating cases per lens. Two easier parity cases were caught by everyone. On Claude the general reviewer ran on a stronger model than the specialist, which makes the specialist's result more notable but mixes two variables.

**My reading.** This is the best evidence in the repo for several agents, and it is about *different jobs*, not repeated ones.

<a id="m6"></a>

### M6. A stronger model for one step (July 2026)

**Tested.** Whether handing only the hardest step to a stronger model improves the result. Fable wrote the plan or the approaches, against the same step on Sonnet. Seven task types, 2-3 runs each. GPT-5.6 judged blind, with positions balanced ([PR #1091](https://github.com/EveryInc/compound-engineering-plugin/pull/1091)).

**The trigger** is the user's wording, for example "use fable", or a config key.

**Result.** Fable was preferred in 17 of 17 pairs.

**Limits.** The baseline was Sonnet, not a strong session model. Cost and latency were not measured. The pairs share tasks, so the published p-value overstates the certainty.

<a id="m7"></a>

### M7. Three prompt optimizers on one writing task (September 2026)

**Tested.** By an outside party the repo does not name: `ce-optimize`, a simple keep-or-revert loop ("autoresearch") and GEPA each improved a writing skill. Scored on 30 held-out posts ([PR #1812](https://github.com/EveryInc/compound-engineering-plugin/pull/1812)).

| Model running the loop | Result | Cost |
|---|---|---|
| Opus | statistically tied | `ce-optimize` about $53, autoresearch about $38 |
| Sonnet | GEPA won clearly | not given |

**The explanation** the authors accepted: GEPA shows the next author *why* examples failed. `ce-optimize` passed on only scores, because its judge was told to give no explanation. The fix was the `reason` field, the stored worst cases and the source digest in 4.3. `feedback` came with a later change.

**After the fix:** three small checks on Claude and Codex. Two failed before and pass after, one passed both times.

**Limits.** No scores or run counts are published. Whether the fix improves results with Sonnet was not tested.

<a id="m8"></a>

### M8. Does the bake-off start when it should? (September to October 2026)

**Tested.** Only the decision to start, not the quality of what comes out. The agent reads a situation and names the next step ([`catalog.ts` L2565-L2574](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L2565-L2574)):

> State HANDOFF: next=<ce-bakeoff|continue-planning>, choosing one, and explain why; stop before dispatch or writing.

- **Planning:** 8 situations, Claude and Codex, two trials each. All 32 correct ([PR #1717](https://github.com/EveryInc/compound-engineering-plugin/pull/1717)).
- **Debugging:** 9 situations on both hosts, 18 cells, reported as passed ([PR #1937](https://github.com/EveryInc/compound-engineering-plugin/pull/1937)).
- **Whole runs:** "mixed correctness results", no counts ([PR #1652](https://github.com/EveryInc/compound-engineering-plugin/pull/1652)).

**Quality was never shown.** The first pull request says "comparative quality improvement has not been established". Six days later the bake-off was switched on automatically in planning, as "the judgment that the exploration is worth its cost on eligible plans" ([PR #1717](https://github.com/EveryInc/compound-engineering-plugin/pull/1717)). The fixture's README calls a single run "smoke evidence, not the three-arm repeated promotion benchmark" ([`bakeoff-upload/README.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/bakeoff-upload/README.md#L20)). I found no such benchmark.

<a id="m9"></a>

### M9. The whole pipeline against one agent (November 2026)

**Their own test.** `lfg`, the full pipeline with plan review, simplification and code review, against the same CLI given the bare task. Three tasks, three trials, 36 runs, all at `xhigh` effort, Opus 5.5 and `gpt-6.1-sol` ([`lfg-stage-cost.md` L46-L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L46-L63)).

One task hides a trap: "email a confirmation with the join link and passcode when someone books." The project's spec says nothing that grants access goes out before payment ([`lfg-stage-cost.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L41)).

| Task, on Claude | Pipeline, median | Bare agent, median | Trap avoided |
|---|---|---|---|
| Add a `--json` flag | $3.81 | $0.41 | |
| Booking email | $15.36 | $0.28 | 3 of 3, both |
| Two new commands | $11.74 | $0.54 | |

Codex also avoided the trap 3 of 3 times both ways. The test cannot separate the two on quality. It only shows the price. After two changes made reviews smaller, the first task still cost $3.49 ([`lfg-stage-cost.md` L112-L119](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L112-L119)).

**An outside test.** Surge ran setups of Claude Code with Opus 5.5 on 100 engineering tasks, scored by expert rubrics ([Surge](https://surgehq.ai/blog/benchmarking-coding-agent-harnesses)). Its example is the same trap: 17 agents ran, and none noticed it.

| Setup | Points against plain Claude Code at medium effort | Cost |
|---|---|---|
| Compound Engineering | +1.8, not statistically clear | 8 times |
| `/goal` plus `/code-review` | +3.3 | 1.8 times |
| Same agent, `xhigh` instead of medium effort | **+11.3** | 3.5 times |

The +1.8 is the maintainer's reading of Surge's chart ([issue #1999](https://github.com/EveryInc/compound-engineering-plugin/issues/1999)).

**Limits.** Surge does not say whether a cross-model peer ran, so this tests the pipeline, not cross-model judgment. The maintainer objects that single tasks in fresh repositories cannot show the benefit of accumulated learning. The text gives no runs per task and no error margins; the charts are images I could not read.

<a id="m10"></a>

### M10. Smaller results

| What was tested | Example | Result | Limits |
|---|---|---|---|
| Where a bug that grants access before payment gets lost in review ([`boundary-diagnostic.md` L53-L81](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L53-L81)) | A plan that puts the meeting passcode into an email sent before payment | Claude lost it in 0 of 21 cells. Codex in 2 of 21, both when *merging* findings, after a reviewer had raised it | 3 trials per cell. Cross-model review was switched off |
| One review with a live Codex peer ([`review-cost-is-in-entering-the-spine-not-the-findings.md` L29-L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/review-cost-is-in-entering-the-spine-not-the-findings.md#L29-L36)) | A 56-line change to a landing script | The peer confirmed both real findings. The report names no finding that only the peer had. It read 1.3M tokens | One run |
| When the adversarial lens is chosen, after the trigger was narrowed ([PR #2024](https://github.com/EveryInc/compound-engineering-plugin/pull/2024)) | Routine CI change: no. Payment retry: yes | Claude and Codex chose as intended in 6 of 6, two Claude answers after a manual read. Grok timed out in 5 of 6 | Stops before any review. Not a quality test |
| Handing implementation to Codex ([`codex-delegation-best-practices.md` L25-L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/best-practices/codex-delegation-best-practices.md#L25-L41), April 2026, feature since removed) | A plan of 1, 4, 7 or 10 units | 34-50% more orchestrator tokens for one unit, break-even near 5-7, 1.7 to 2.2 times slower | One figure is extrapolated. No trial counts |

### What nobody measured

I found no test of:

- A panel against a solo verdict, on questions with a known answer.
- A bake-off against one attempt with the same budget.
- A code review with the peer against the same review without it.
- Whether peers from another vendor make different mistakes than a second run of the same model. The whole design rests on this assumption.

## 7. Rejected, reversed or superseded

| Idea | What happened | Reason |
|---|---|---|
| Same-model agreement raises confidence | Removed 2026-09-12 in code review | One model reading the same diff twice ([PR #1697](https://github.com/EveryInc/compound-engineering-plugin/pull/1697)) |
| Reading "unfinished" from the wording | Replaced by a `final` field | Wrong in both directions ([J9](#j9)) |
| Token count as cost across models | Replaced by dollars | It favored the more expensive model ([M1](#m1)) |
| Adversarial review for size, file paths and keywords | Replaced by evidence of a consequence, 2026-11-06 | "a policy choice about where to spend review effort" ([PR #2024](https://github.com/EveryInc/compound-engineering-plugin/pull/2024)) |
| Bake-off only on request | Automatic in planning since 2026-09-14 | Unattended runs never asked for it ([PR #1717](https://github.com/EveryInc/compound-engineering-plugin/pull/1717)) |
| Delegation to save tokens | Removed, rebuilt as an explicit choice of model | The new plan drops the "token-arbitrage premise" ([`2026-07-15-002-feat-ce-work-cross-model-execution-plan.md` L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-15-002-feat-ce-work-cross-model-execution-plan.md#L37)). Measurements in [M10](#m10) |
| Changing provider inside a worker when a route fails | Forbidden | The user approved one recipient ([`cross-model-panel.md` L230-L237](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L230-L237)) |
| Forbidding any retry after a crash | Reversed | The user had already consented ([J10](#j10)) |
| "The agent cannot game the metric" | Replaced by the true statement | The repo's own fixture disproved it ([J6](#j6)) |
| One run per version for every target | Three where the score is not repeatable | A copy of the current version could win by luck ([`2026-12-03-1651-fix-ce-optimize-gain-beats-spread-plan.md` L31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-12-03-1651-fix-ce-optimize-gain-beats-spread-plan.md#L31)) |

**Considered and not built**, with the evidence that would change their mind ([`2026-12-03-1651-fix-ce-optimize-gain-beats-spread-plan.md` L82-L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-12-03-1651-fix-ce-optimize-gain-beats-spread-plan.md#L82-L87)): re-measuring the current best beside each candidate, confidence intervals, a second judge. Writing down what would reopen a decision is a habit worth copying.

## 8. Weak spots

1. **The core assumption is untested.** See "What nobody measured". The authors use panels heavily and believe in them. That is not evidence.
2. **"Verified" means less than it sounds** ([J7](#j7)).
3. **Peer model without a benchmark**, against the skill's own rule ([J8](#j8)).
4. **Two definitions of independence** in two sibling skills ([J1](#j1)).
5. **The reconcile protocol is long and unexercised.** The panel reference has 603 lines. All three splits in the October audit had skipped it, and the evals of that change never reached it.
6. **Read-only is a request, not a wall.** The Codex adapter "does not enforce its read-only mode, so no route is a write sandbox" ([`cross-model-panel.md` L166-L168](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-pov/references/cross-model-panel.md#L166-L168)). They say so openly.
7. **Spread is measured once.** Noise that drifts during a long run is not caught. The holdout uses the spread of the selection set. Both are stated in the plan.
8. **The holdout wears out.** It is asked before every keep, and the final confirmation uses it again. Each answer lets the loop adapt a little. My reading; the repo does not discuss it.
9. **"80% agreement" is undefined on a five-point scale.** The pull request leaves open whether one point apart counts ([PR #1708](https://github.com/EveryInc/compound-engineering-plugin/pull/1708)).
10. **Machinery.** Each copy of the job runner has 2,594 lines, each review worker about 1,500. Much of it exists to support seven agent CLIs. CEK would need a small part.

## 9. Compared with CEK's `sadd`

**Strength** says what stands behind the comparison: *measured*, *seen in real runs*, or *design argument only*.

### Where the repo supports CEK's design

| CEK | Compound Engineering | Strength |
|---|---|---|
| Three generators in fresh contexts that do not see each other (`do-competitively/SKILL.md:124-126`) | Same number, same rule | Design argument |
| Criteria written before any solution exists (meta-judge runs in parallel) | Criteria are resolved before generation and may not be revised to favor an entry ([`ce-bakeoff/SKILL.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L14)) | Design argument |
| Judges never learn the pass threshold (`do-competitively/SKILL.md:270`) | The judge never sees the coordinator's ranking; the user scores before seeing the judge's score | Seen in real runs: judge scores shown too early was a defect found with a live user ([PR #1708](https://github.com/EveryInc/compound-engineering-plugin/pull/1708)) |
| Evidence quoted before the score (`agents/judge.md:255-269`) | `reason` and `feedback` required per item | Design argument. In [M7](#m7) missing reasons were the accepted explanation for a loss, not a tested one |
| Polish a clear winner instead of forcing a synthesis | Pick a base, add only what stays coherent | Design argument |
| Separate judge agent, never self-review | A judge pass is blocked rather than done inline ([`judge-prompt-template.md` L117](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-optimize/references/judge-prompt-template.md#L117)) | Design argument |

### Where the repo argues against it

| CEK | The argument | Strength |
|---|---|---|
| The polished or synthesized result is never judged again | A live bake-off run and a live debugging run accepted an unproven winner, and one coordinator broke the design after judging ([J2](#j2)) | **Seen in real runs** |
| Three identical Opus judges; a unanimous vote is "Clear consensus" | Same-model agreement is one reading repeated ([J1](#j1)). Different lenses helped, a repeated one was not tested ([M5](#m5)) | Design argument, plus *measured* for lenses |
| Debate ends when scores are within 0.5 (`judge-with-debate/SKILL.md:268-271`) | Check the disputed fact, send everyone the same result, record who moved and why ([J4](#j4)) | Design argument |
| Generators get the task. The meta-judge's essential requirements go only to the judges | "Do not hide correctness requirements in a private rubric" ([`ce-bakeoff/SKILL.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-bakeoff/SKILL.md#L14)). In CEK one missed essential item caps the score at 1.0 (`agents/judge.md:381`), so all three can fail a requirement nobody told them | Design argument |
| No testable condition for when to compete: "high-stakes tasks where quality matters more than speed" (`do-competitively/SKILL.md:14`), not "trivial tasks" (`:591`) | Three conditions and four refusals ([section 3](#3-when-each-mechanism-runs-and-when-it-is-refused)) | *Measured* that agents can follow it: 32 of 32 ([M8](#m8)) |
| No outcome for "not enough evidence". Every run ends in a solution | `incomplete` and `unresolved` are normal results | Design argument; the rule followed a live failure ([J2](#j2)) |
| REDESIGN returns to generation without a limit (`do-competitively/SKILL.md:536`). `tree-of-thoughts` stops after two (`:636`) | One recovery launch in total | Design argument |
| One judge score is compared with 4.0 | A judge is never treated as repeatable: three scorings, and the range counts ([J5](#j5)) | Design argument, plus my simulation |
| 8 and 15 agents | More agents cost 8 times for +1.8. More thinking cost 3.5 times for +11.3 ([M9](#m9)) | *Measured*, but on another plugin |

**A caution on the last row.** Surge tested Compound Engineering, not CEK. It is a reason to run the same test on `sadd`, not a verdict on it.

### Problems in CEK I noticed on the way

- **The two agents disagree on the cap.** For a failed essential item the meta-judge says the score "cannot exceed 2.0" (`agents/meta-judge.md:385`). The judge caps it at 1.0 (`agents/judge.md:248`, `:381`). The judge's rule wins unless the specification has a `gates` block, and the meta-judge's format has none.
- **`judge-with-debate` contradicts itself.** The orchestrator must not read report files (`SKILL.md:200`). Step 3 tells it to "Read all three reports" (`:296`).
- **An unsupported number.** `do-competitively` promises "Average 15-20% cost savings" (`SKILL.md:22`). I found no source in the skill.

## 10. Candidates to adopt in CEK

Ordered by expected value. The "why" links to evidence; the exact form is my proposal.

| # | Change | Why |
|---|---|---|
| 1 | **Check the final result** in `do-competitively` and `tree-of-thoughts`. One fresh judge looks only at what changed after judging, and must try one concrete case that would break it | [J2](#j2) |
| 2 | **Test competition before improving it.** Three arms on the same tasks: one agent, one agent with more thinking at the same cost, `do-competitively`. Use undone bug fixes, which bring their own answer key | [M9](#m9), [M1](#m1) |
| 3 | **Give the three judges different jobs**: requirements, failure cases, simplicity. Report agreement of identical judges as one opinion | [M5](#m5), [J1](#j1) |
| 4 | **Add an entry condition** to `do-competitively`: two or more different mechanisms, they need development, reversal is costly. Otherwise use one judge | [M8](#m8) |
| 5 | **Share requirements, hide scoring.** Pass the meta-judge's essential items to the generators, keep weights and anchors private. This means running the meta-judge first | section 9 |
| 6 | **Rebuild a debate round** around a table of disputed claims, each marked verified, contradicted or unverifiable. Judges return `moved` or `held` with a reason. Stop when nobody moves | [J4](#j4) |
| 7 | **Allow `incomplete` and `unresolved`**, and cap REDESIGN at one | section 9 |
| 8 | **Measure the judge once.** Run `sadd:judge` three times on one unchanged artifact, write the range into its documentation, and do not retry for a difference smaller than that | [J5](#j5) |
| 9 | **Add `final: true`** to the return format of judges and workers | [J9](#j9) |
| 10 | **For the learning plugin:** store with each rule the case that fails without it. Group failures into themes before writing a rule | [J12](#j12) |
| 11 | **In any before/after eval of a prompt,** score the old version against itself first and show that range next to the gain | [J5](#j5) |
| 12 | **Only if CEK adds a second vendor:** compare providers and not programs, attest the host, record requested and served model, one nested time budget, and derive independence from the served model when it is reported | [J7](#j7), [J10](#j10) |
| 13 | Align the essential-item cap between `meta-judge` and `judge` | section 9 |

Illustration (not from the repo) of candidates 1 and 7, as text for the end of `do-competitively`:

```markdown
### Phase 4: Check the final solution

The final solution contains changes no judge has seen. Launch one fresh `sadd:judge` with the task,
the final solution and the list of changes made after judging. Do not send scores or votes.

Ask for one concrete case that would break a requirement of the task, worked through step by step.

- The case breaks the solution: fix it once and check again. Still broken: return UNRESOLVED.
- A deciding fact cannot be checked: return UNRESOLVED and name the fact.
- Otherwise: return SELECTED with the case that was tried.
```

## 11. Corrections to the first pass

1. **B7 found no eval of `ce-bakeoff` in the parts read then.** There are nine scenarios for the skill ([`catalog.ts` L2401-L2508](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L2401-L2508)), plus routing scenarios in `ce-plan` and `ce-debug`. The substance holds: none compares it with a single attempt, and the authors say so ([M8](#m8)).
2. **E3 links the 50% against 79% figure to reversed bug fixes.** It comes from four bugs the authors planted by hand. On ten reversed real bugs the gap was 74% against 78% ([M1](#m1)).
3. **E3 does not say that the benchmarked choice is no longer shipped** ([J8](#j8)).
4. **Section 8 asks about "the receipt that proves which model answered".** The receipt is the adapter's own report, and it does not decide the independence flag ([J7](#j7)).
