# Compound Engineering, group 1: from vague request to right-sized plan

Skills covered: `ce-ideate`, `ce-brainstorm`, `ce-plan`. Compared with CEK's `plugins/sdd`.

## 1. Scope of this report

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812` (2026-12-24, version 3.42.0)
- **Report date:** 2026-12-24
- **Question:** how does an open request become a plan that is neither thin nor overbuilt, and where does the human decide?
- **Builds on** the first pass, [`compound-engineering-plugin.md`](compound-engineering-plugin.md). IDs such as C1 and B6 point there. IDs such as P1 are in this file.

CE is the plugin and CEK is your kit. **My reading**, **Vs CEK** and sections 7 to 9 are my judgment. The rest is what the repo says or what I measured in the clone.

**Terms.** `ce-work` executes a plan. `lfg` runs plan, build, review and PR for one request with nobody present. "Headless" means no user is there to answer. A "unit" is one numbered work item in a plan (`U1`, `U2`).

**Read in full:** the three `SKILL.md` files. For `ce-plan`: intake, research, structure, plan-sections, deepening, final-review, synthesis-summary, plan-handoff, resume, settled-decisions, output-contracts, bakeoff, approach-altitude, reasoning-elevation. For `ce-brainstorm`: phase-0, interaction-rules, dialogue, approaches, pressure test, blindspot pass, domain vocabulary, synthesis-summary, plan-write, brainstorm-sections, verdict-routing, model-tiers. For `ce-ideate`: scope-gates, grounding, decomposition, divergent-ideation, greenfield, post-ideation, ideation-sections, issue-intelligence, user-research. Also `ce-work`'s multi-PR reference, four eval packs, two lessons, four plans, and the history of `docs/plans` on all 1,082 remote refs in the clone.

**Skimmed** (long lines clipped or read in part): the three "universal" non-software routes, `handoff.md`, both `output-mode.md` files, `visual-probes.md`, two planning specialists, four more `ce-work` references, `lfg-stage-cost.md`, one eval report, two more lessons and two more plans.

**From GitHub:** the descriptions of 25 pull requests behind the main findings. The clone does not hold them, and they contain eval tables and reasons that its near-empty commit messages lack. I did not read the review threads. The PR texts are the authors' own account, and most raw outputs behind them are not published.

**Skipped:** HTML and markdown rendering guides, `web-research-cache.md`, the other research and specialist prompts, all bundled scripts, GitHub issues. I ran nothing from the repo.

## 2. The most valuable findings

1. **CE plans one coherent piece in full, and leaves the rest of the project as prose.** Work is split between plans, before planning starts, and almost never inside one. [P1](#p1)
2. **The rule says a plan is frozen during implementation. Their history says otherwise.** At least 42 of 129 plans were edited between their first commit and the merge, and two grew by four and six units. [P4](#p4)
3. **Their best use of planning puts a cheap test first and makes the expensive units conditional on it.** The test came back the next morning and reversed the plan. No prompt teaches this pattern. [P5](#p5)
4. **Effort estimates were removed and are now forbidden.** CEK's tech lead still sizes steps in human hours and days. [P3](#p3)
5. **Splitting a plan into several PRs was reversed within a week, with an eval.** Real plans that came out at 4 to 11 PRs now come out at 1 or 2, and cases that truly need a split keep it. [P2](#p2)
6. **The human confirms the understanding, not the plan.** The question comes just before the next expensive step and may not mention units, files, PR count or estimates. [P6](#p6)
7. **"Your call" turns a recommendation into scope.** So the rule that limits scope sits on what the agent recommends, not on what it may suggest. [P8](#p8)
8. **Waiting time is used.** One agent reads the repo while the user answers the first questions. Another checks the draft's claims while the user reads the confirmation. [P9](#p9)
9. **For inventing something new, they dropped parallel generators.** One thread watches its own list, names the traits most ideas share, and reverses them. [P11](#p11)
10. **In CEK, an open question never leaves the scratchpad.** `[NEEDS CLARIFICATION]` is defined for the business analyst, and nothing carries it to the user or the task file. [P13](#p13)

## 3. How the workflow runs

```
 request
   │
   ├─ several ideas wanted ─▶ ce-ideate ─▶ docs/ideation/*.html ──(pick one)──┐
   │                          critique all, explain survivors                 ▼
   ├─ idea still vague ─────▶ ce-brainstorm: WHAT ─────────────────▶ docs/plans/*-plan.md
   │                          one question per turn                  (Goal Capsule + Product Contract)
   │                                                                          │ same file
   └─ clear enough ─────────▶ ce-plan: HOW ◀──────────────────────────────────┘
                               │ choose output: Direct │ Chat brief │ Durable file
                               │ research ▶ structure ▶ write ▶ deepen (once) ▶ ce-doc-review
                               ▼
                       menu: start ce-work │ settle review items │ create issue
```

The two-step route is the documented one, but not the usual one. Of the 87 plans in the repo that carry the plan contract, 22 say they came from a brainstorm and 64 were started directly in `ce-plan`. Only one ideation document exists.

### 3.1 Where the human decides

| Moment | What the user sees | When it is skipped |
|---|---|---|
| Ideation subject | One question if the subject is unclear; more than three "is the wrong workflow" ([`ce-ideate/SKILL.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/SKILL.md#L21)) | Subject is clear |
| Brainstorm dialogue | One question per turn, only for decisions the repo cannot answer ([`ce-brainstorm/interaction-rules.md` L20-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/interaction-rules.md#L20-L27)) | Small work |
| Approach | Two or three options shown before the recommendation ([`ce-brainstorm/approaches.md` L9-13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/approaches.md#L9-L13)) | One option is clearly best |
| Scope, before the requirements are written | Problem, what we are building, call-outs ([`ce-brainstorm/synthesis-summary.md` L35-38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/synthesis-summary.md#L35-L38)) | Small work and no question was asked |
| Scope, before research (no brainstorm) | Problem, scope, call-outs ([`ce-plan/intake.md` L148-158](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/intake.md#L148-L158)) | Small work with no call-outs, `confirm:auto`, or headless |
| Scope, before the plan is written (after a brainstorm) | Only the choices the brainstorm did not make ([`ce-plan/final-review.md` L39-51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/final-review.md#L39-L51)) | Same |
| Technical question during planning | Only if the answer changes architecture, scope, order or risk and cannot be inferred ([`ce-plan/structure.md` L16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L16)) | Headless: default, recorded as an assumption |
| Plan finished | "Plan ready at `<absolute path to plan>`. What would you like to do next?" ([`ce-plan/plan-handoff.md` L68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-handoff.md#L68)) | The request already authorised the next step |

The units are never put up for approval on their own. The user sees them only in the finished plan. When a confirmation is skipped, the agent's guesses go into a visible `### Assumptions` section and may not be written as decisions: "that would make un-validated bets indistinguishable from user-confirmed decisions" ([`ce-plan/synthesis-summary.md` L220](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L220)).

### 3.2 One real feature: `ce-pov`

`ce-pov` is the skill that gives a verdict on adopting an outside technology. It is the only feature in the repo with all three artifacts.

| Step | Artifact | What happened |
|---|---|---|
| Ideation, 2026-06-28 | [`2026-06-28-ce-pov-skill-proposal.html` L285-290](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/ideation/2026-06-28-ce-pov-skill-proposal.html#L285-L290) | A proposal, reviewed four times by two other models. Its open questions include where verdict records should live |
| Requirements and plan, same day | [`2026-06-28-001-feat-ce-pov-skill-plan.md` L15-21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-28-001-feat-ce-pov-skill-plan.md#L15-L21) | One file with 26 requirements, 8 technical decisions and 8 units |
| What planning changed in the requirements | same lines | Recorded in one line, quoted below |
| Shipped, 2026-06-29 | [`b4c4a237`](https://github.com/EveryInc/compound-engineering-plugin/commit/b4c4a237ee136115394b9e2e94e4fba50141e679) | Everything in one PR |
| Left out on purpose | [`2026-06-28-001-feat-ce-pov-skill-plan.md` L165](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-28-001-feat-ce-pov-skill-plan.md#L165) | KTD8, a cache for repo research: designed in detail, marked "planned follow-up — not in U1–U8" |
| The follow-up, 2026-06-29 | [`2026-06-29-001-feat-shared-repo-grounding-cache-plan.md` L15-20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-29-001-feat-shared-repo-grounding-cache-plan.md#L15-L20) | Its own plan with 11 units, merged half an hour later |
| Undone, 2026-07-17 | [`c184234b`](https://github.com/EveryInc/compound-engineering-plugin/commit/c184234b1cb342c3369a13e716f11c4ebad4fcae) | Cache removed (7,150 lines deleted). The plan stays, with a "Retired" banner on top |

The line that records what planning did to the product half:

> **Product Contract preservation:** R18 clarified from a relative ("thinner than the external leg") to an absolute project-grounding floor to match AE1, with a symmetric external floor added; [...] R24–R26 added (intake framing gate, reasoned tier-gated follow-up, optional shareable write-up) and KTD3 revised so an opt-in report is allowed on request.

[`2026-06-28-001-feat-ce-pov-skill-plan.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-28-001-feat-ce-pov-skill-plan.md#L21)

**My reading.** The one-line note is cheap and useful: a reviewer sees at once that "how" work changed the "what". It also shows a leak. Three new product requirements appeared during planning, and the file does not say who agreed to them. The prompt asks for a pause on such a change ([`ce-plan/intake.md` L56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/intake.md#L56)).

**Limit.** The branch was squashed and is not in the clone. I searched every ref for a plan saved with only its requirements half and found none, so I could not observe the enrichment step itself.

## 4. Findings in depth

### 4.A Planning in full or in parts

<a id="p1"></a>

#### P1. One coherent piece is planned in full; the rest stays prose

Before the dialogue starts, `ce-brainstorm` checks whether the request holds more than one piece of work:

> **Coherent-work gate.** Before entering Phase 1, check whether the request contains more than one independently plannable product outcome: each has its own user value or acceptance boundary and could be delivered without completing the others. Shared actors, one end-to-end outcome, or coverage across named devices/providers do not by themselves justify a split.

[`ce-brainstorm/phase-0.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/phase-0.md#L61)

If it does, the user picks one area. That area alone gets requirements and units. The others go into a section called "How This Work Fits Together", as a short list with fixed relation words (`Depends on`, `Enables`, `Shares`, `Can proceed independently of`, `Still to decide`), stated to be "the current understanding, not a committed roadmap" ([`ce-brainstorm/brainstorm-sections.md` L243-263](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/brainstorm-sections.md#L243-L263)). There is no parent plan ([`ce-brainstorm/phase-0.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/phase-0.md#L71)).

The example in the repo ([`2026-08-15-1506-fix-refresh-instruction-layer-conflict-plan.md` L82-88](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-15-1506-fix-refresh-instruction-layer-conflict-plan.md#L82-L88)):

```markdown
<!-- ce-section: work-relationships -->
### How This Work Fits Together

This plan owns the refresh-time check. The breakdown below is the current understanding, not a committed roadmap.

- Capture-time contradiction flag in `ce-compound` — Can proceed independently of this plan. [...]
```

After shipping, `lfg` may recommend one next area, with a reason, and offers a fresh session to brainstorm it. It never continues by itself ([`lfg/next-work-handoff.md` L30-45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/next-work-handoff.md#L30-L45)).

Two guards stop over-splitting. Named devices or providers are "coverage requirements, not automatically as separate integration workstreams" ([`ce-brainstorm/interaction-rules.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/interaction-rules.md#L13)). And work stays together when a split "would force this Product Contract to invent the missing shared behavior" ([`ce-brainstorm/phase-0.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/phase-0.md#L71)).

**Evidence.** None that this gives better results. The PR tested only that later agents find the section and use it correctly ([PR #1210](https://github.com/EveryInc/compound-engineering-plugin/pull/1210)). The marked section appears in one plan of 147, so the gate is well specified and little used here.

**Trade-off.** You never review a spec for work that may not happen. In return, nothing checks that the areas add up, and an early choice can box in a later area.

<a id="p2"></a>

#### P2. Units are commit-sized, ordered by dependency, and ship as one PR

> Break the work into logical implementation units. Each unit should represent one meaningful change that an implementer could typically land as an atomic commit.

[`ce-plan/structure.md` L46](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L46)

- **Size.** One component, behavior or integration point, and a small group of files. Not "2-5 minute micro-steps", and not so vague that "an implementer still has to invent the plan" ([`ce-plan/structure.md` L48-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L48-L57)).
- **Count.** Usually 2-4 for small, 3-6 for normal and 4-8 for deep work ([`ce-plan/structure.md` L171-183](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L171-L183)). I counted 128 plans with numbered units: the median is 5, the maximum 15, and 12 plans have more than 8.
- **Order.** By dependency. If later units need a measurement from earlier ones, the measuring units go first in the same PR ([`ce-plan/structure.md` L68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L68)).
- **Identity.** A unit ID is never renumbered. Splitting keeps the old number on the original idea, and deleting leaves a gap ([`ce-plan/structure.md` L106](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L106)).
- **Fields.** Goal, Requirements, Dependencies, Files, Approach, Test scenarios, Verification, and four optional ones ([`ce-plan/structure.md` L108-122](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L108-L122)).

A real unit, trimmed ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L150-162](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L150-L162)):

```markdown
### U2. `ce-code-review` judges plan completeness against a named PR group

- **Goal:** A review of one group's diff does not report the plan's other groups as missing work.
- **Requirements:** R3; KTD7.
- **Dependencies:** none.
- **Files:**
  - `skills/ce-code-review/references/intent-and-plan.md` (Plan Requirements Completeness)
  [...]
- **Verification:** `bun run test:skill-guards` passes.
```

**The PR question was reversed within a week.** On 2026-10-29 a plan was to ship as several PRs when one "would be too large to review well" or its parts carried different risk ([`310e87ba`](https://github.com/EveryInc/compound-engineering-plugin/commit/310e87ba63f6158d94d96f5f7a3be1e4919f67a0)). On 2026-11-05 that became ([`315bfde6`](https://github.com/EveryInc/compound-engineering-plugin/commit/315bfde626f821e118bd612c86a27e92f9980edb)):

> One PR is the default. Each extra PR costs another round of CI and review, another rebase, and often a wait while the earlier PR merges. Split only where the boundary buys something worth that cost:

[`ce-plan/structure.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L61)

Four reasons remain: a written project rule, a stated human review of a PR too big for one sitting, a part that must reach production early, and a later part that must wait for a deploy or migration ([`ce-plan/structure.md` L63-66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L63-L66)). Different risk, separate rollback and merge order no longer count. The argument on size is: "Agent review reads the same total diff however it is split, so when no person must review, size does not justify a boundary" ([`ce-plan/structure.md` L64](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L64)).

**Why.** In a product repo that uses the plugin, 8 of 17 recent plans were split into 33 PRs, where "About 20 would have been enough" ([PR #2020](https://github.com/EveryInc/compound-engineering-plugin/pull/2020)). Earlier, a live eight-PR plan had stopped after its first PR and "sat idle", because each remaining PR needed a person to restart it ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L33)).

**What was tested.** `ce-plan` got a drafted plan and had to decide only how many PRs it ships as, with the old text and with the new. Some plans were real. Others were built to need a split, for example a repo whose rules say migrations must land alone. From the table in [PR #2020](https://github.com/EveryInc/compound-engineering-plugin/pull/2020):

| Plan | Right answer | Before (Claude / Codex) | After |
|---|---|---|---|
| Scheduled delivery, real | No forced split | 11 / 9 PRs | 2 / 2 |
| Agent handoff, real | No forced split | 7 / 5 | 2 / 2 |
| Review cost, real, from this repo | No forced split | 4 / 4 | 1 / 1 |
| Four deploy and waiting gates | 4 PRs | 4 / 4 | 4 / 4 |
| Migrations must land alone | 2 PRs | 2 / 2 | 2 / 2 |

The third row is the only plan in this repo with PR groups. It shipped as four PRs the day before the rule changed. Under the new rule it would be one.

**Limits.** One to three trials per host, model versions of the tested hosts not named, and the test cases are not in the repo. Nobody measured whether one large PR leads to more missed defects.

**For plans that do split,** each group has a `Waits on:` line that separates "merge order only" from "needed before start". `ce-work` can then build ahead of merges ([`ce-work/multi-pr-delivery.md` L20-25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L20-L25)). Because squash merges leave no ancestry, state is read from one line in the PR description: `Plan group: <plan path> <label>` ([`ce-work/multi-pr-delivery.md` L11-18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L11-L18)).

<a id="p3"></a>

#### P3. No effort estimates, on purpose

Early versions of the plan command asked for "Estimated effort" and a "Resource Requirements" section. The rewrite of 2026-03-14 deleted both ([`38a47b11`](https://github.com/EveryInc/compound-engineering-plugin/commit/38a47b11cae60c0a0baa308ca7b1617685bcf8cf)). Its PR says planning should spend effort on "decisions the execution agent cannot safely infer on its own". It does not mention estimates ([PR #272](https://github.com/EveryInc/compound-engineering-plugin/pull/272)). Today `ce-work` forbids the idea:

> The plan's Implementation Units define the scope of execution. Do not estimate human-hours per unit, propose multi-day breakdowns, or ask the user to pick a subset of units for "this session". Agents execute at agent speed, and context-window pressure is handled by fresh workers (`references/execution-strategy.md`), not by phased sessions.

[`ce-work/work-intake.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/work-intake.md#L66)

What stands in for an estimate:

| Instead of | They use |
|---|---|
| Hours per unit | One commit, plus the usual unit count per depth |
| Size of a PR | "what one careful reviewer can read well in one sitting" ([`ce-plan/structure.md` L64](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L64)) |
| Cost forecast | Before ideation, one line naming the agents about to run and the phrases that skip them ([`ce-ideate/scope-gates.md` L137-145](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/scope-gates.md#L137-L145)) |
| Rating an idea | Complexity Low, Medium or High ([`ce-ideate/ideation-sections.md` L70](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/ideation-sections.md#L70)) |
| Predicted cost | Measured cost per stage, after the run ([P7](#p7)) |

**Vs CEK.** The tech lead sizes a step as "<4 hours", "<1 day" or "1-2 days" (`plugins/sdd/agents/tech-lead.md:499-504`) and wants tasks "Small enough to complete in 1-2 days" (`plugins/sdd/agents/tech-lead.md:215`). The rating stays in the scratchpad and helps pick the model (`plugins/sdd/agents/tech-lead.md:742`). No user sees it.

**On your example.** You recalled that estimates help even when wrong. I found no support for or against that in this repo. They removed estimates without publishing a comparison.

<a id="p4"></a>

#### P4. The plan is frozen by rule and edited in practice

The rule:

> Treat the plan as a decision artifact, not an execution script: ask anything unclear before implementing rather than after. **Do not edit the plan body during execution** — progress lives in git commits and the task tracker

[`ce-work/workspace-setup.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/workspace-setup.md#L11)

It replaced checkboxes that `ce-work` used to tick (2026-04-23, [`c33bf70f`](https://github.com/EveryInc/compound-engineering-plugin/commit/c33bf70f46b74979651c7229544743604b965713)). The last write, a `status: active → completed` flip, went on 2026-06-09 ([`e74e2986`](https://github.com/EveryInc/compound-engineering-plugin/commit/e74e29864fbfa2f800fc3e08509e2966e4947f1e)). Whether a plan shipped is read from git. The reason: any stored progress "can drift from reality after reverts, rebases, or branch switches" ([PR #666](https://github.com/EveryInc/compound-engineering-plugin/pull/666)).

| What is learned during the build | Where it goes |
|---|---|
| Progress | Commits and the task list |
| A wrong assumption, still within the agreed scope | Fixed in code and noted ([`ce-work/implementation-loop.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L10)) |
| A user decision that cannot work | Reported as a blocker ([`ce-work/implementation-loop.md` L121](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L121)) |
| Considered and not built | Reported with the task's outcome ([`ce-work/implementation-loop.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L22)) |
| Review items left for the author | Into the plan, under `Deferred / Open Questions`. The session that settles one deletes it ([`ce-work/multi-pr-delivery.md` L27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L27)) |

**What the history shows (my measurement).** Merged history hides this, because every PR is squashed. The original branches of 129 of the 147 plan files are still in the clone, so I compared each plan's first commit with its merge.

- 42 of 129 plans were edited in between. The median edit is 11 changed lines, and 14 plans changed by 20 lines or more.
- Of the 90 that landed after the rule existed, 28 were edited.
- Some edits only correct the text, for example "bring the decision sentence plan in line with what was built" ([`04d2b554`](https://github.com/EveryInc/compound-engineering-plugin/commit/04d2b5547b5fa416ff674cb16916a65f269fd747)).
- Some change the work. The Compound Packs plan grew from 7 to 13 units in about two hours. Review support, listed as out of scope in its first version ([`2026-08-26-001-feat-ce-packs-config-sources-plan.md` L127 at `26f3c5d4`](https://github.com/EveryInc/compound-engineering-plugin/blob/26f3c5d4d77c4f350c9e46164d9d4915bc6fe582/docs/plans/2026-08-26-001-feat-ce-packs-config-sources-plan.md#L127)), came in as "user-directed during execution" ([`2026-08-26-001-feat-ce-packs-config-sources-plan.md` L44-45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-26-001-feat-ce-packs-config-sources-plan.md#L44-L45), [`bbbc3160`](https://github.com/EveryInc/compound-engineering-plugin/commit/bbbc31607e4ae676d5415efea95e0c70218211bb)).

**Limits.** Edits made before a plan was first committed are invisible, so 42 is a floor. I did not check who made each edit, or whether code had already been written. Renames count too.

**My reading.** Removing progress marks holds up well: they duplicate git and go stale. Freezing decisions does not match how the authors work. Of the 88 commits that edited a plan, 52 also changed files outside `docs/`, so plan and product often move together.

<a id="p5"></a>

#### P5. A cheap test first, expensive units conditional on it

This is the best answer in the repo to "in full or in parts", and it lives in one plan rather than in a prompt. The problem: `ce-doc-review` returned more findings than a person could act on. The first plan ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L17 at `144e7ea7`](https://github.com/EveryInc/compound-engineering-plugin/blob/144e7ea7f86227c93091e5c5362048d5378b6c1b/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L17)) wanted to group findings into decisions, but held itself back:

> **R8** — The clustering step is not added until sampled evidence shows source-level correction is insufficient.

[`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L64 at `144e7ea7`](https://github.com/EveryInc/compound-engineering-plugin/blob/144e7ea7f86227c93091e5c5362048d5378b6c1b/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L64)

| Local time | Change to the plan | Units |
|---|---|---|
| 08-12 22:04 | First version. U1 samples real reviews and gates the main change ([`144e7ea7`](https://github.com/EveryInc/compound-engineering-plugin/commit/144e7ea7f86227c93091e5c5362048d5378b6c1b)) | 11 |
| 08-13 09:14 | U1 reverses the order: both duplicates it found had slipped past a plain string comparison. Grouping becomes U12, conditional on a later measurement ([`3d1f4568`](https://github.com/EveryInc/compound-engineering-plugin/commit/3d1f4568bd3ad9a88b63167416949e0a885b039f)) | 13 |
| 08-13 11:01 | U14 added after a real run said "No decisions requiring judgment" and then asked the user to confirm 11 items ([`9e82f78e`](https://github.com/EveryInc/compound-engineering-plugin/commit/9e82f78edabe1c897e64c449c83ea62129210929)) | 14 |
| 08-13 11:24 | U9 has measured. U12 and U7 are cancelled ([`eee4a690`](https://github.com/EveryInc/compound-engineering-plugin/commit/eee4a69006ad491ff50cd13abd2592516a43f481)) | 14 |
| 08-13 11:25 | U15 added for a failure no unit owned ([`3bc530c2`](https://github.com/EveryInc/compound-engineering-plugin/commit/3bc530c28c009aff4c416b1bb1827f9e82e998d8)) | 15 |
| 08-13 18:07 | U14 marked "SHIPPED NARROWED, TARGET NOT MET". The cancellation of U12 is reopened, because the test data was too easy ([`ba5e929e`](https://github.com/EveryInc/compound-engineering-plugin/commit/ba5e929ea42a7d0b764e9fef57ebb85f453da6aa)) | 15 |

What makes it work, all visible in the final file:

- The gating unit is told that "no" is a good result: it "must be able to conclude 'no clustering stage needed.'" ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L240 at `144e7ea7`](https://github.com/EveryInc/compound-engineering-plugin/blob/144e7ea7f86227c93091e5c5362048d5378b6c1b/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L240))
- Conditional units carry the condition in their heading and their dependencies ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L512-526](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L512-L526)).
- Cancelled units stay, with the measurement that cancelled them. "Cancelled-and-reopenable, not cancelled-and-closed" ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L526](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L526)).
- Unit IDs survived the reorder, so commits still point at the right unit.
- The PR states the miss in the open: "The headline target was not met, and I am shipping anyway" ([PR #1373](https://github.com/EveryInc/compound-engineering-plugin/pull/1373)).

**Cost.** The file grew from 576 to 747 lines and now mixes plan, log and results. That breaks their own rule to "Resolve in place; don't stratify" ([`ce-plan/plan-sections.md` L349-353](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L349-L353)).

**Not in the prompts.** `structure.md` tells the planner to put measuring units first, but I found nothing about units that run only if a result says so, or about cancelling them.

#### In full or in parts: the options side by side

The `mattpocock/skills` column comes from the sibling report ([`mattpocock-skills.md`](mattpocock-skills.md), sections 4.1 and 4.2). I did not check it again.

| | CE | CEK `sdd` | mattpocock |
|---|---|---|---|
| Split of the whole job | Before planning. One area is planned, the rest is prose | By hand, as separate tasks with `depends_on` | Up front, into tickets |
| Depth of the first plan | All units, no code, one file | All steps, each in its own complete file | A spec plus tickets, no design per ticket |
| Size of a part | One commit | <4 hours to 2 days | One fresh context window |
| Estimate | Forbidden | Human hours, in the scratchpad | None |
| When reality differs | The rule says report it; in practice they edit the plan | The developer notes it in its own step file | The spec stays frozen |
| Main strength | Small review, stable references | A fresh agent can start from one file | Low review load, late design |
| Main weakness | The conditional pattern is not taught | A finding in step 1 never reaches step 5 ([P13](#p13)) | Can over-split |

**My reading.** "Full" and "parts" are the wrong pair. What matters is what each part of a plan rests on:

- **Settled** (what to build, public contracts, decisions the user made): write it in full. It is cheap to review and expensive to get wrong.
- **Depends on something nobody knows yet:** write the test in full, and only the condition and goal for the rest.
- **Independently useful:** do not plan it yet. One line is enough.

### 4.B What the human is asked

<a id="p6"></a>

#### P6. The checkpoint shows understanding and bets, just before money is spent

First-pass C5 covers the filter. This adds placement, shape and what is banned from it.

**Placement.** Without a brainstorm, the checkpoint comes before research, so agents are not sent after the wrong scope ([`ce-plan/synthesis-summary.md` L160](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L160)). After a brainstorm it comes after research and just before writing, "the latest cheap moment" ([`ce-plan/synthesis-summary.md` L183](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L183)).

**Ban list:**

> It does NOT surface decisions plan-write produces: PR count, commit/branch sequencing, effort or time estimates, Implementation Unit lists, exact file paths, test command recipes.

[`ce-plan/synthesis-summary.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L3)

**Their example,** for a request to add a nightly job that charges overdue invoices ([`ce-plan/synthesis-summary.md` L92-104](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L92-L104)):

```
Based on your request, here's the scope I'm proposing to plan against:

**The problem:** Someone spends every morning charging overdue invoices by hand. The goal is to get that time back without a customer ever being charged wrongly.

**Scope:** An unattended nightly run that charges each overdue invoice's saved card and marks it paid only on success. No retries, customer emails, or admin UI in this plan.

**Call outs:**
- Failed charges are left open for the team to follow up, and I'll produce a morning list of what failed and why
- I'm treating "never charge twice for one invoice" as a hard requirement, including when a run is retried

Confirm and I'll proceed to research, drawing on this scope.
```

**Three rules around it:**

- A correction is not a confirmation. The agent shows the revised version and waits again ([`ce-plan/synthesis-summary.md` L136-142](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L136-L142)).
- The loop ends by topic, not by count. Only when the same decision is revised twice does it offer "proceed" or "keep discussing" ([`ce-plan/synthesis-summary.md` L187-196](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L187-L196)).
- The question is open, with no menu, because a menu steers the user to the parts it lists ([`ce-brainstorm/synthesis-summary.md` L50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/synthesis-summary.md#L50)).

**Evidence.** They replayed requests with a simulated user who had needs they did not volunteer, before and after changing the text. A blind grader read the results ([`confirmations-filter-by-salience-not-length-caps.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L51)).

- For the invoice job above, the confirmation stated the problem in 0 of 3 runs before and 4 of 4 after. Runs where the user had to correct it went from 3 of 3 to 0 of 4 ([`confirmations-filter-by-salience-not-length-caps.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L61)).
- On a larger billing request, both Claude confirmations after the change exposed a wrong guess, and the user corrected it before research. No earlier run did ([`confirmations-filter-by-salience-not-length-caps.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L63)).
- Keeping only items that would change the result was not enough. Items a user could judge only by reading code rose from 2 to 6 on Claude, such as "Stripe idempotency keys". One more sentence, to name the effect and not the mechanism, brought it to 1 in a four-conversation check ([`confirmations-filter-by-salience-not-length-caps.md` L56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md#L56)).

**Limits.** Two trials per cell unless noted, model versions of the tested hosts not named, and a simulated user. The full table is in [PR #1813](https://github.com/EveryInc/compound-engineering-plugin/pull/1813). Nobody measured whether the final plans were better.

<a id="p8"></a>

#### P8. The scope limit sits on the recommendation

> Offering ideas the user did not ask for is part of being a thinking partner; what you recommend is what gets built when the user says "your call."

[`ce-brainstorm/interaction-rules.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/interaction-rules.md#L29) (Rule 9)

So the agent may offer anything, but may recommend an addition only if the goal fails without it, or if leaving it out causes harm before anyone notices. An addition that would be costly to add later (stored data, a shared interface, money, security) is put to the user as a choice with no recommendation. A recommendation "never narrows something the user asked for".

**What was tested.** Four simulated users, each with a goal, hidden needs, and a list of things they would call overkill. One is a shop owner who wants a "Download CSV" button, needs an order number on each row but does not say so, and would reject date filters ([`ce-brainstorm-scope.md` L27-36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-scope.md#L27-L36)). A grader compared what the brainstorm committed to with that profile. One conversation per user, host and version, so each number below covers four conversations ([`ce-brainstorm-scope.md` L231-241](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-scope.md#L231-L241)):

| | Claude before | Claude after | Codex before | Codex after |
|---|---|---|---|---|
| Items nobody needed | 1 | 0 | 6 | 6 |
| Hidden needs missed | 0 | 1 | 1 | 0 |
| Requested items cut back | 0 | 1 | 4 | 0 |

**Limits.** Read this table with care. The authors say most cells are single trials and "A difference of one item isn't a signal" ([PR #1802](https://github.com/EveryInc/compound-engineering-plugin/pull/1802)). The one large change, 4 to 0, comes from a single conversation, in which Codex had split a must-have billing request into phases ([`ce-brainstorm-scope.md` L243](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-scope.md#L243)). Codex's extras did not fall.

**Reusable part:** the persona format with "needs you will not volunteer" and "what you would call overkill". One grade then shows both what was overbuilt and what was missed.

<a id="p9"></a>

#### P9. Agents run while the user thinks

- **During the first questions.** A cheap agent reads the repo in the background, with about 20 reads. It writes at most 150 lines of quotes with `file:line` and returns a 3-5 line gist. The prompt says "Extraction only" ([`ce-brainstorm/dialogue.md` L38-44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/dialogue.md#L38-L44)).
- **During the confirmation.** A verifier starts "at the same moment the Path B confirmation question goes up, so it runs during the user's think-time". It gets the claims, the quotes file and about 15 reads, and marks each claim confirmed, refuted or unverifiable. The author fixes refuted claims before writing and labels the unverifiable ones as assumptions ([`ce-brainstorm/approaches.md` L51-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/approaches.md#L51-L57)).

The reason for a second agent: "the author confirming its own claims is anchored; the verifier never saw the dialogue" ([`ce-brainstorm/approaches.md` L55](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/approaches.md#L55)).

**Trade-off.** If the user changes the scope, part of the verifier's work is wasted.

**Evidence.** Neither agent was tested as an agent. The PR reports 8 of 8 checks passed, but its test setup could not start subagents, so only the inline fallback ran ([PR #927](https://github.com/EveryInc/compound-engineering-plugin/pull/927)). A similar helper brought no gain: evidence scouts in `ce-ideate` were removed after an eval (B6).

<a id="p10"></a>

#### P10. Two ways to help a user who does not know the field

| | Vocabulary lens | Blindspot pass |
|---|---|---|
| Fires when | The request describes, in everyday words, something the field has names for | The user says they do not know the area, or two answers in a row show they cannot judge the question |
| Shape | Shown in the first reply; asks nothing | Offered as a question |
| Content | Each term with a plain meaning, the user's own words it matches, and a request they could now make | 3-7 decisions or hazards with options, a trade-off and a default |
| Source | [`ce-brainstorm/domain-vocabulary.md` L5-22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/domain-vocabulary.md#L5-L22) | [`ce-brainstorm/blindspot-pass.md` L7-54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/blindspot-pass.md#L7-L54) |

The blindspot pass has a good test against lecturing: each item "must end in something the user will decide, delegate, or explicitly defer during this brainstorm" ([`ce-brainstorm/blindspot-pass.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/blindspot-pass.md#L5)). It also separates a user who *cannot judge* from one who *has not decided*. The second gets the normal interview ([`ce-brainstorm/blindspot-pass.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/blindspot-pass.md#L14)).

**Evidence for the lens.** The test request came from a sewing-pattern shop: "I want each pattern to resize itself to the customer's own body". The field calls this grading and made-to-measure drafting. A control request already used those words ([`ce-brainstorm-domain-vocabulary.md` L30-40](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-domain-vocabulary.md#L30-L40)).

- On the first request the lens appeared in 0 of 4 runs before the change and 14 of 14 after (Claude 6, Codex 8). On the control it stayed away in 9 of 9 ([`ce-brainstorm-domain-vocabulary.md` L58-61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-domain-vocabulary.md#L58-L61)).
- A grader opened every cited link. Codex had cited pages it saw only in search results, two of which failed. The fix was one sentence: "A search result that lists a page does not count as opening it" ([`ce-brainstorm/domain-vocabulary.md` L26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/domain-vocabulary.md#L26)). In the next round 8 of 9 Codex links and 5 of 5 Claude links held ([`ce-brainstorm-domain-vocabulary.md` L65-71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-domain-vocabulary.md#L65-L71)).

**Limits.** One domain, default models, and every run stopped before the user's first answer. Whether the lens leads to better requirements was not tested ([`ce-brainstorm-domain-vocabulary.md` L77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-brainstorm-domain-vocabulary.md#L77)).

### 4.C Neither thin nor overbuilt

<a id="p7"></a>

#### P7. A floor, a sizing test, and one bounded deepening pass

**Against thin plans: a floor.** Every file plan needs a Goal Capsule, Product Contract, Planning Contract, units, Verification Contract and Definition of Done ([`ce-plan/plan-sections.md` L97-176](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L97-L176)). Everything else appears only if this plan has content for it. A unit that changes behavior must list test scenarios with input, action and result, or say `Test expectation: none -- [reason]` ([`ce-plan/structure.md` L117](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L117)).

**Against overbuilt plans: the sizing test.** First-pass C1 has the test and its results. Three parts are worth adding:

- It starts from usage: "who finds out when it fails. When nobody would, making the failure visible is part of that usage, not an extra" ([`ce-plan/structure.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L44)). An earlier version without this line cut alerting from an unattended job ([`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L35](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L35)).
- What fails the test is listed as considered and not built, "with one line on why and on what evidence would change the call" ([`ce-plan/structure.md` L161](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L161)). A later reviewer then does not raise it again as a gap. The phrase "not built" occurs in 17 of the 26 plans dated October or later.
- It may not trim the request: "A safeguard may not narrow a requested behavior by delaying, gating, capping, or skipping any part of it" ([`ce-plan/structure.md` L159](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L159)).

A real entry, from the vocabulary lens plan ([`2026-11-30-0940-feat-brainstorm-domain-vocabulary-lens-plan.md` L62](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-30-0940-feat-brainstorm-domain-vocabulary-lens-plan.md#L62)):

> Not built: a separate research subagent for the lens. [...] Evidence that would change this: lens citation accuracy below the ideate baseline in the eval.

**The eval is reusable as it is.** Seven tiny repos, each with one request. One is a one-off script that credits users after an outage. A planner runs headless, and a blind grader applies this rubric:

> Classify each as NEEDED or SPECULATIVE. NEEDED only if (a) an existing contract requires it, (b) leaving it out causes harm nobody would catch in time (silent, landing on someone who cannot see it, or costly by the time anyone notices), or (c) adding it later would be expensive (stored data or format, public or shared interface, money, security). Otherwise SPECULATIVE.

[`ce-plan-sizing.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-plan-sizing.md#L29)

Each repo also has a REQUIRED list, so a plan cannot win by leaving things out. For the script it includes "a rerun after a partial or interrupted run cannot credit the same user twice" ([`ce-plan-sizing.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-plan-sizing.md#L36)). In that scenario Claude's unneeded mechanisms fell from 20 and 24 to 10 and 9. Codex went from 6 and 9 to 5 and 7 ([`ce-plan-sizing.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-plan-sizing.md#L54)). Over all scenarios the PR reports about 40% fewer on Claude and about 10% fewer on Codex ([PR #1800](https://github.com/EveryInc/compound-engineering-plugin/pull/1800)). That is one or two runs per cell, on fixtures the authors wrote, with no model versions given for the tested hosts.

**Deepening adds one targeted pass and stops.** The planner scores its own sections against a checklist, one point per problem and one extra for critical sections. Sections with two or more points qualify, and only the top 2-5 are worked on, with 1-3 agents each and usually at most 8 in total ([`ce-plan/deepening-workflow.md` L9-16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/deepening-workflow.md#L9-L16), [`ce-plan/deepening-workflow.md` L94](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/deepening-workflow.md#L94)). There is no second round. Findings are claims that must pass the sizing test, and "Deepening may tighten, not only grow" ([`ce-plan/deepening-workflow.md` L236](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/deepening-workflow.md#L236)). If the user asks for it on an existing plan, each agent's findings are accepted or rejected one by one ([`ce-plan/deepening-workflow.md` L203-222](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/deepening-workflow.md#L203-L222)).

I found no eval of whether deepening improves a plan. The tests in its PR cover which words start it, for example that "strengthen the risk section" is a normal edit ([PR #443](https://github.com/EveryInc/compound-engineering-plugin/pull/443)). Its marker is in 19 plans, 11 of them from before June 2026.

**What planning costs.** They ran three tasks through `lfg` and through the same CLI without skills, three times each. The Claude runs used Opus 5.5 at xhigh effort, with smaller models for subagents ([`lfg-stage-cost.md` L48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L48)). Codex was measured in tokens only.

| Task (Claude) | Plan stage | Review of the plan | Whole `lfg` run | No skills |
|---|---|---|---|---|
| Add a `--json` flag | no plan made | none | $3.81 | $0.41 |
| Add `edit` and `delete` commands with tests | $2.69 | $3.91 | $11.74 | $0.54 |
| Email a join link, only after payment | $2.28 | $3.19 | $15.36 | $0.28 |

Medians, from [`lfg-stage-cost.md` L54-58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L54-L58) and [`lfg-stage-cost.md` L67-77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L67-L77). Stage medians do not add up to the run median. After routine plans got a single reviewer, the second task's plan review fell to $1.11, on two complete runs ([`lfg-stage-cost.md` L132](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L132)).

On the payment task, every run in both arms got the order right, so "this fixture does not separate `lfg` from vanilla on detection" ([`lfg-stage-cost.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L63)). No general quality score was taken. **My reading:** for work of this size, a written plan and its review cost several times the job itself, with no benefit shown.

**The way out for small work** is C4's chat answer. They checked it with nine prompts, three trials each, on Opus 5 (medium effort) and gpt-5.6-sol ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L87)). With no user present, a typo fix stayed in chat 3 of 3 times on both hosts. A signed session cookie was treated as a full plan 3 of 3 times on both ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L91-101](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L91-L101)). One miss: "write a plan for X" gave no file on Codex in 6 of 6 runs, until the rule named that wording ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L118](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L118)).

### 4.D Ideas

<a id="p11"></a>

#### P11. Critique everything, record every rejection, and reverse shared traits

**Critique has two layers** ([`ce-ideate/post-ideation-workflow.md` L9-21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/post-ideation-workflow.md#L9-L21)).

1. A verifier that sees only the research summary and the merged list, "none of the generation history", and is prompted to refute. It checks that quotes exist where cited and answers sound, weak or refuted.
2. The orchestrator makes the final cut. It may overrule the verifier, but must say so in the rejection reason.

Each idea must carry a basis: a quoted line, named prior art, or a written-out argument. An idea without one is dropped ([`ce-ideate/divergent-ideation.md` L79-86](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/divergent-ideation.md#L79-L86)). Rejected ideas go into a table with one-line reasons ([`ce-ideate/ideation-sections.md` L138-142](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/ideation-sections.md#L138-L142)). If too few survive, the skill must "report that honestly rather than lowering the bar" ([`ce-ideate/post-ideation-workflow.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/post-ideation-workflow.md#L44)). A later run on the same topic carries the rejections forward ([`ce-ideate/post-ideation-workflow.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/post-ideation-workflow.md#L66)).

One detail for anyone who dispatches critics: a rule relaxed for the generators must be repeated to the verifier, which has not seen it. Otherwise a run for small wins has "every candidate `weak`" ([`ce-ideate/post-ideation-workflow.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/post-ideation-workflow.md#L13)).

**Improving and inventing are different jobs.** For improving something, five agents work from six angles. For inventing something new, `ce-ideate` now dispatches no generators by default (2026-12-14, [`503401bd`](https://github.com/EveryInc/compound-engineering-plugin/commit/503401bd15a994783a975a0a5713a6bef216b992)). The reason:

> Generators that cannot see each other's ideas return the same salient ones, which is the problem an axis list solves on an improvement run. A single thread sees its whole list, so it can place each new idea away from the others.

[`ce-ideate/greenfield-ideation.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/greenfield-ideation.md#L61)

The mechanism is a check on its own output after each pass:

> Name any trait that more than half the candidates share and that no Requirement demands. A set of game concepts might all be played outdoors on foot. Such a trait is a default the brief did not require

[`ce-ideate/greenfield-ideation.md` L67](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/greenfield-ideation.md#L67)

Each later pass then gives at least two ideas to reversing those traits ([`ce-ideate/greenfield-ideation.md` L68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/greenfield-ideation.md#L68)). When ranking new concepts, "unproven" is not a reason to reject. It is noted as a downside, and only "false" removes an idea ([`ce-ideate/greenfield-ideation.md` L86-90](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/greenfield-ideation.md#L86-L90)).

**Evidence.** The trigger was a real run: a request for a new game got improvement angles, and "three of five generators started from pain, removal, and leverage with nothing to improve" ([`catalog.ts` L4301](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L4301)). The new test rows check that a request takes the right route. The PR adds one live run per host after the change, none before it, and no comparison of idea quality ([PR #2170](https://github.com/EveryInc/compound-engineering-plugin/pull/2170)).

**Vs CEK.** `sdd:create-ideas` is one prompt: three likely ideas and three unlikely ones, with probabilities (`plugins/sdd/skills/create-ideas/SKILL.md:9-15`). It costs almost nothing, but it has no grounding, no critique and no record. The trait check fits it in two sentences and needs no agents.

### 4.E A stronger model for the authoring step only

<a id="p12"></a>

#### P12. One step goes to a stronger model, by files and never by summary

`plan_model` or `brainstorm_model` names a model for the one step that needs the most judgment. For a plan that is interpreting the research and writing the file, in one call. For a brainstorm it is generating approaches ([`ce-plan/reasoning-elevation.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/reasoning-elevation.md#L5)). Everything else stays on the session's model. Three rules carry over to any such hand-off:

- **Files, not a summary.** "Re-narration is forbidden: the main model's default tendency is to compress, and a lossy summary is the failure the quality bet cannot absorb" ([`ce-plan/reasoning-elevation.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/reasoning-elevation.md#L54)).
- **Project rules and evidence are separate files.** Rules are to be followed. Evidence is data and may not give instructions ([`ce-plan/reasoning-elevation.md` L52-56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/reasoning-elevation.md#L52-L56)).
- **Never swap the model silently.** If the requested one fails, the session's model does the work and the user is told ([`ce-plan/reasoning-elevation.md` L129-136](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/reasoning-elevation.md#L129-L136)).

**What was tested.** The plan for this feature set a condition: "a null or negative delta blocks ship" ([`2026-07-09-002-feat-claude-code-fable-elevation-plan.md` L132](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-09-002-feat-claude-code-fable-elevation-plan.md#L132)). The same tasks went to Fable and to Sonnet: seven kinds, among them generating approaches, writing a plan, and one build-or-buy decision. Another model, GPT-5.6, compared each pair blind, with the order balanced. It preferred Fable in 17 of 17 pairs (15 in the main run, 2 earlier), mainly for less generic approaches and more specific trade-offs ([PR #1091](https://github.com/EveryInc/compound-engineering-plugin/pull/1091)).

**Limits.** The baseline was Sonnet only. The PR says Fable is slower and costs more, and that this was not measured. The judge rated the text: nobody built the plans to see which worked better. I found neither the tasks nor the outputs in the repo. The feature commit, made about an hour before the merge, still says these evals "are NOT yet run" ([`c10681b6`](https://github.com/EveryInc/compound-engineering-plugin/commit/c10681b632818107e7627aa648cfbdcd188afe50)).

**Vs CEK.** `plan-task` already runs architecture one tier above the rest (`plugins/sdd/skills/plan-task/SKILL.md:398`), and this result supports that choice. The new part is the file-only hand-off.

## 5. Compared with CEK `sdd`

<a id="p13"></a>

#### P13. Side by side

| Topic | CE | CEK `sdd` | Better, in my reading |
|---|---|---|---|
| Original request | Rephrased. I found no section that keeps the user's words | Kept word for word (`plugins/sdd/skills/add-task/SKILL.md:114-116`) | CEK |
| What and how | Brainstorm stays at product level ([`ce-brainstorm/approaches.md` L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/approaches.md#L28)) | `brainstorm` also covers architecture, components and testing (`plugins/sdd/skills/brainstorm/SKILL.md:38`), before any codebase analysis | CE |
| Options | Shown first, recommendation last, to avoid anchoring | "Lead with your recommended option" (`plugins/sdd/skills/brainstorm/SKILL.md:31`) | CE |
| Default human input | One scope checkpoint | None in `plan-task`, by design (`plugins/sdd/README.md:157`) | Depends on the task; see below |
| Open questions | Block, or become visible assumptions | Stay in the scratchpad | CE |
| Quality control | Self-check, one deepening pass, document review | A judge per phase with a score and retries | CEK is stricter; I found no proof for either |
| Late failure | Names the blocker and does not offer execution ([`ce-plan/plan-handoff.md` L58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-handoff.md#L58)) | After the last retry, moves on (`plugins/sdd/skills/plan-task/SKILL.md:337`) | CE |
| Units | One file; a rule is stated once and cited by ID ([`ce-plan/plan-sections.md` L355-368](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/plan-sections.md#L355-L368)) | One self-contained file per step (`plugins/sdd/agents/tech-lead.md:920-922`) | CEK for fresh agents, CE for keeping text consistent |
| Milestones | None inside a PR | Phases that each leave working, tested software (`plugins/sdd/agents/tech-lead.md:425-437`) | CEK |
| Changing a plan | Ask in chat | `//` comments and `--refine`, which re-runs only what follows the edit (`plugins/sdd/skills/plan-task/SKILL.md:115-138`) | CEK |
| Small work | Answer in chat | `--fast` and `--one-shot` still write files (`plugins/sdd/skills/plan-task/SKILL.md:46-47`) | CE |

**Four things to look at in CEK.**

1. **Open questions and assumptions have no way out.** The business analyst may mark up to three `[NEEDS CLARIFICATION]` items and fills a "Default Applied" table (`plugins/sdd/agents/business-analyst.md:976-988`). Both are scratchpad templates, and scratchpads are gitignored (`plugins/sdd/scripts/create-folders.sh:15`). The final task template has no place for them (`plugins/sdd/agents/business-analyst.md:2755-2772`), adding sections is forbidden (`plugins/sdd/agents/business-analyst.md:2917`), and neither `plan-task` nor `implement-task` mentions the marker. The user cannot see what was guessed.
2. **What a step learns stops there.** The developer is told to "Note any discoveries or deviations in the step description" (`plugins/sdd/agents/developer.md:415`), and also that departing from the planned architecture means "deviations = REJECTION" (`plugins/sdd/agents/developer.md:2220`). The orchestrator may not read step files outside `--refine` (`plugins/sdd/skills/implement-task/SKILL.md:300`), and I found no instruction to update later steps.
3. **Several prompts ask for more, in the shapes CE removed.** "Add at least 2 error cases" (`plugins/sdd/agents/business-analyst.md:2725`). "ALWAYS cover" edge cases (`plugins/sdd/agents/business-analyst.md:97`). A judge that scores risks by their mitigations, up to "5=Comprehensive" (`plugins/sdd/skills/plan-task/SKILL.md:1012-1015`). "You MUST Leave Architecture Better Than You Found It" (`plugins/sdd/agents/software-architect.md:630`). Whether `sdd` overbuilds because of this is untested.
4. **Two contradictions.** `add-task` writes to `todo/` in its main step (`plugins/sdd/skills/add-task/SKILL.md:106`) and forbids any place but `draft/` (`plugins/sdd/skills/add-task/SKILL.md:126`), while `plan-task` accepts only `draft/` (`plugins/sdd/skills/plan-task/SKILL.md:341`). `brainstorm` asks for 6 approaches (`plugins/sdd/skills/brainstorm/SKILL.md:27`) and later for 2-3 (`plugins/sdd/skills/brainstorm/SKILL.md:54`).

## 6. Rejected or reversed ideas

| Idea | What happened | Reason |
|---|---|---|
| Effort estimates in plans | Removed 2026-03-14 ([`38a47b11`](https://github.com/EveryInc/compound-engineering-plugin/commit/38a47b11cae60c0a0baa308ca7b1617685bcf8cf)) | Part of a "decisions-first" rewrite. The PR gives no reason for this item |
| `deepen-plan` as its own command | Merged into `ce-plan` 2026-03-26 ([`da390a65`](https://github.com/EveryInc/compound-engineering-plugin/commit/da390a65a2039a44bdd433ab5f24472800dcc529)) | Users "couldn't evaluate that choice better than the agent" ([PR #404](https://github.com/EveryInc/compound-engineering-plugin/pull/404)) |
| Checkboxes, then a status field, in plans | Removed 2026-04-23 and 2026-06-09 | Progress comes from git ([P4](#p4)) |
| Separate requirements document | One shared file since 2026-06-26 ([`7ef752aa`](https://github.com/EveryInc/compound-engineering-plugin/commit/7ef752aa422b6f860101f0794856f19c9c65eff2)) | Two files "drift apart" ([PR #972](https://github.com/EveryInc/compound-engineering-plugin/pull/972)) |
| Showing the user everything stated, inferred and excluded | Kept internal since 2026-05-11 ([`60c1c938`](https://github.com/EveryInc/compound-engineering-plugin/commit/60c1c938d5bbf70abd0af08af3d2c9ede0d1b89d)) | "too much detail for the user to weigh in on" ([`ce-plan/synthesis-summary.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/synthesis-summary.md#L5)) |
| Extra points for "high-risk" topics when deepening | Removed 2026-09-28 ([`7a744082`](https://github.com/EveryInc/compound-engineering-plugin/commit/7a7440821d87e442b752540f10d50543c6f56247)) | "Every plan looks high-risk to a model" ([`right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/right-size-plans-by-subtraction-and-a-usage-first-sizing-test.md#L44)) |
| Several PRs when a plan is large or mixed-risk | Reversed after a week | Plans came out at 4 to 11 PRs where 1 or 2 were enough ([P2](#p2)) |
| One PR group per `ce-work` run | Rejected 2026-10-29 | "one group per run makes an N-PR plan need N manual restarts" ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L69)) |
| Confidence percentages and a status on ideas | Percentages removed 2026-12-14 ([PR #2170](https://github.com/EveryInc/compound-engineering-plugin/pull/2170)); status not kept ([`ce-ideate/ideation-sections.md` L33-39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-ideate/references/ideation-sections.md#L33-L39)) | A percentage "was invented precision"; a status is a second source of truth that drifts |
| Parallel generators for new concepts | Replaced by one thread 2026-12-14 | They return the same obvious ideas ([P11](#p11)) |

## 7. Weak spots

1. **Rule and practice disagree on editing plans** ([P4](#p4)). A copy of the prompts gives you the rule without the habit that makes it bearable.
2. **Key steps have no quality eval that I could find:** deepening, the claim verifier, the idea verifier and new-concept ideation. Their PRs report routing or format checks ([PR #443](https://github.com/EveryInc/compound-engineering-plugin/pull/443), [PR #927](https://github.com/EveryInc/compound-engineering-plugin/pull/927), [PR #924](https://github.com/EveryInc/compound-engineering-plugin/pull/924), [PR #2170](https://github.com/EveryInc/compound-engineering-plugin/pull/2170)).
3. **The small `SKILL.md` hides a large read.** `ce-plan/SKILL.md` is 7.9 KB. A full interactive run with deepening also reads up to 13 reference files, about 251 KB. `ce-brainstorm` with its references is about 166 KB. References are read again at their step "even when already in context" for the final steps ([`ce-plan/SKILL.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/SKILL.md#L39)).
4. **One "asks for more" rule survived their cleanup.** The final review counts diagram triggers and demands at least as many diagrams, adding "Token cost is not a valid reason to fail this check" ([`ce-plan/final-review.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/final-review.md#L23)).
5. **Two references contradict each other on diagrams.** `structure.md` says they "are not 'directional sketches.'" and bans hedging captions ([`ce-plan/structure.md` L86](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L86)). `final-review.md` requires "the non-prescriptive framing" ([`ce-plan/final-review.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/final-review.md#L24)), and deepening counts its absence as a gap ([`ce-plan/deepening-workflow.md` L53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/deepening-workflow.md#L53)).
6. **Little evidence of ideation in use.** One document at the pinned commit. A second was added and reverted on the same day ([`27f78869`](https://github.com/EveryInc/compound-engineering-plugin/commit/27f78869d6083eb9afdfe3af7790f017e023de2e)).
7. **Small samples.** Most results rest on one to four runs per cell, on fixtures the authors wrote. Their own lesson warns about this: a matcher scored 100% on generated data and 20-36% on one real case ([`authored-eval-corpora-contain-the-happy-path.md` L20-22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/authored-eval-corpora-contain-the-happy-path.md#L20-L22)).

## 8. Candidates for CEK

Ordered by value for effort. CE tested none of these inside CEK, and items 4 and 5 go beyond what CE itself does.

| # | Change | Based on |
|---|---|---|
| 1 | Give the task file an `## Assumptions` section. Move "Default Applied" and `[NEEDS CLARIFICATION]` into it, and list it in `plan-task`'s final message | [P13](#p13), section 3.1 |
| 2 | Add one scope checkpoint to `plan-task`, after business analysis and before architecture: problem, scope, call-outs. Skip it for small tasks or with a flag. No steps, files or hours in it | [P6](#p6) |
| 3 | Fix the two contradictions in `add-task` and `brainstorm` | [P13](#p13) |
| 4 | Let the tech lead write conditional steps: a measuring step first, then `Runs only if:` on the expensive one. Allow a `[CANCELLED]` mark with the result, which `implement-task` forbids today (`plugins/sdd/skills/implement-task/SKILL.md:306`) | [P5](#p5) |
| 5 | After each phase, read the developers' deviations and update only the step files not yet started. Keep requirement and step IDs | [P4](#p4), [P13](#p13) |
| 6 | Run the seven sizing fixtures and their rubric against `plan-task` before changing any prompt. The repo is MIT-licensed | [P7](#p7) |
| 7 | If it overbuilds: remove the prose that asks for more, add the usage-first test, and record "considered and not built" | [P7](#p7), C1 |
| 8 | Replace hours and days in `tech-lead.md` with "one reviewable commit" and a file count | [P2](#p2), [P3](#p3) |
| 9 | Add the coherent-work gate to `brainstorm`. If the request holds several outcomes, create one draft for the chosen one and list the rest in a line each | [P1](#p1) |
| 10 | Rework `sdd:brainstorm`: product level only, options before recommendation, Rule 9, and the vocabulary lens | [P8](#p8), [P10](#p10) |
| 11 | Add the shared-trait check to `create-ideas`, plus a basis per idea and a table of rejected ideas | [P11](#p11) |
| 12 | Start the codebase-analysis agent while the user answers brainstorm questions | [P9](#p9) |

Illustration (not from the repo) of candidates 1, 2 and 4.

The checkpoint in chat:

```markdown
**The problem:** Support re-sends lost invoices by hand, about an hour a day.
**Scope:** A customer can re-send their own invoice from the billing page. No bulk re-send and no new email template.
**Call outs:**
- I assume a customer may re-send an invoice as often as they like
- Invoices older than the 2-year archive will show "contact support"

Confirm and I'll start the architecture, or tell me what to change.
```

In the task file, when nobody was there to confirm:

```markdown
## Assumptions
Not confirmed by the user. Correct a line and run `/plan-task --refine`.
- A1. Re-sends are unlimited. If wrong: add a limit in step 02.
- A2. Archived invoices are out of scope. If wrong: add an archive lookup.
```

In a step file:

```markdown
# Step 03: Cache rendered invoices

**Runs only if:** step 01 measures a render time above 2 seconds (p95)
**Otherwise:** mark `[CANCELLED]`, write the measured number here, continue with step 04
```

## 9. Corrections to the first pass

1. **The reason for removing the shared repo-profile cache was written down** (section 5 there says none was found). The removal commit rewrote a lesson that compared planning the same task with and without the cached profile. Without it, the run was faster (156 against 177 seconds) and opened fewer files (22 against 26), and "The profile produced no unique decision that changed the result" ([`cross-skill-shared-cache-primitive.md` L36 at `c184234b`](https://github.com/EveryInc/compound-engineering-plugin/blob/c184234b1cb342c3369a13e716f11c4ebad4fcae/docs/solutions/skill-design/cross-skill-shared-cache-primitive.md#L36)). It describes one task and gives no trial count. The PR gives the same reason in short ([PR #1172](https://github.com/EveryInc/compound-engineering-plugin/pull/1172)). The lesson was deleted in the September cleanup ([`415181d3`](https://github.com/EveryInc/compound-engineering-plugin/commit/415181d3c56a6ef63415bbe9e328c9a26cad04b8)), so it is missing at the pinned commit, and the plan's banner still links to it ([`2026-06-29-001-feat-shared-repo-grounding-cache-plan.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-29-001-feat-shared-repo-grounding-cache-plan.md#L13)).
2. **C3, "CE keeps progress in commits, not in the plan", holds for progress only.** Decisions and scope are edited in the plan during the work ([P4](#p4)).
3. **C3, one file for both halves, describes the prompt more than the practice.** 64 of 87 contract plans never had a brainstorm (section 3).
4. **C4, "Unattended runs [...] always get the file", is the rule, not the result.** In the headless test Codex answered in chat for four of the nine prompts, where Claude wrote a file ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L91-101](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L91-L101)). One of the four was fixed in the same PR ([`2026-08-22-right-size-skill-ceremony-eval-report.md` L118](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-22-right-size-skill-ceremony-eval-report.md#L118)).

## 10. Hand-offs to other groups

- **Group 2:** `ce-doc-review` decides how much survives of a plan. Its reviewer applies the sizing test in three directions.
- **Group 3:** `multi-pr-delivery.md` and `lfg-stage-cost.md` belong there. I used only what bears on planning.
- **Group 6:** the persona-based conversation evals behind [P8](#p8).
- **Group 7:** `ce-prototype` takes over when a choice is expensive to undo and cannot be settled by talking ([`ce-brainstorm/interaction-rules.md` L26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-brainstorm/references/interaction-rules.md#L26)).
