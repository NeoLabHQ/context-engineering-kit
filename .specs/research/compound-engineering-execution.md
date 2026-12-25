# Compound Engineering in depth, group 3: execution and hand-offs

How `ce-work`, `lfg`, `ce-debug` and `ce-worktree` execute a plan so that each step leaves evidence, and how control returns between skills.

## 1. Scope

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812`
- **Date:** 2026-12-24
- **Builds on:** [`compound-engineering-plugin.md`](compound-engineering-plugin.md), cited as "first pass" with its IDs (A1, B5, ...). My findings are X1 to X12.

**Read in full:** every markdown file in the four skills except `tracker-defer.md`; the worker result schema; the multi-PR plan and the `lfg` review-cost plan; the `ce-debug` audit plan; the eval packs for `lfg` stage cost, `ce-work` sizing and `ce-debug` sibling sites; the `lfg` front-half proposal; the lessons on workspace isolation, delegation cost, callee evals, ship gates and granted approval; `lfg-stage-cost/{run-one.sh,check-booking.mjs,optimize-spec.yaml}`.

**Read in part:** `tracker-defer.md`; `cross-model-execution.md` (all of it, but group 5 owns it); `catalog.ts` rows for these skills; `structure.md` 3.3 in `ce-plan`; `stack-submit.md`; `babysit-pr` pipeline and stack references; `phase-loaded-skill-kernels-eval-report.md`; the release-before-payment eval pack; the user guides.

**Not read:** nine of the ten bundled `ce-work` scripts, which mostly serve cross-model work (10,046 lines in all; I read the CLI file and outlined one more), `tests/skills/*.test.ts` beyond test names and one file, most fixtures.

**Pull requests are the best evidence source.** Commit bodies are empty, but PR descriptions state what was tested, the counts and what was not run. I read about 35 of them on 2026-12-24. They are not pinned to the SHA and can be edited. I also read issues #1351, #1999 and #2208 and the benchmark post that #1999 links to. I ran nothing from the repo. Where a test names only "Claude" or "Codex", its source names no model version.

Text marked **My reading**, every **Vs CEK** paragraph, and sections 6 to 8 are my judgment.

**Terms.** A *unit* is one plan item with its own files, tests and verification. A *wave* is a group of units built at the same time by separate workers. *Red evidence* is a test seen failing for the right reason before the code changed.

## 2. The most valuable findings

1. **Some evidence has one witness.** A test failing before the fix cannot be read from the final diff. So the worker must record it, return it in named fields, and the caller refuses the hand-off without it. CEK's developer sees the red phase and its report has no slot for it. [X1](#x1)
2. **Several PRs is now the exception.** One week after teaching plans to split by size and risk, the authors reversed it: one PR unless one of four gates applies. On four real plans, PR counts fell from between 1 and 11 to 1 or 2. [X7](#x7)
3. **When a plan does split, only merging waits.** Each PR group says whether a wait is "merge order only" or "needed before start", so later PRs are built before earlier ones merge. [X7](#x7)
4. **A fresh worker per dependent step cost 2 to 3.6 times as much** and passed about the same hidden tests. This is `sadd:do-in-steps`' default design. [X4](#x4)
5. **Reported file paths are a hint.** The orchestrator inspects the tree itself. CEK's orchestrator is forbidden to, and its reviewer only receives the reported list. [X3](#x3)
6. **A skill's return ends the skill, not the turn.** Without that sentence `lfg` stopped halfway. The check that matters sits on the caller's side. [X5](#x5)
7. **Writing the code is a small part of an `lfg` run.** It took about 6 to 24% of the cost on three tasks. The whole run cost 9 to 55 times a plain agent on Claude, and the one task graded for correctness showed no difference. [X6](#x6)
8. **Defense in depth was removed from the debugger** in favour of making the bug impossible to write again. `kaizen:root-cause-tracing` still teaches the four layers. [X10](#x10)

## 3. How the workflow runs

### 3.1 `ce-work` from input to result

```
 input ─▶ triage: plan path | ticket | bare prompt | blank (newest plan) | recovery id
            │  a plan with only requirements, or an open launch question ─▶ stop, send to ce-plan
            ▼
        workspace: feature branch; record files already dirty and commits already on the branch
            ▼
        engine: native | another model ──(group 5)
            ▼
        schedule (X2) ─▶ per unit: pick evidence ▶ red ▶ build ▶ green ▶ side effects ▶ record ▶ commit
            ▼
   standalone: checks ▶ simplify (≥30 lines) ▶ review receipt ▶ leftovers ▶ re-read plan vs diff ▶ PR
   mode:return-to-caller: stop here and return the evidence; the caller owns everything after
```

The plan file is never edited during execution. "progress lives in git commits and the task tracker" ([`workspace-setup.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/workspace-setup.md#L11)). A re-run therefore checks whether the work already exists: "Do not silently reimplement" ([`implementation-loop.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L7)).

### 3.2 `lfg` from one request to an open PR

Every step runs in the same session. The third column is the return contract the caller checks.

| Step | Invokes | Advances when | Otherwise |
|---|---|---|---|
| 1. Work source | `ce-plan`, `ce-debug mode:return-to-caller`, `ce-pov`, `ce-brainstorm`, or nothing for a one-pass change | A plan `ce-plan` reports writing this run, a one-pass statement, or a `fixed` return | A blocked return stops the run and is never retried. `ce-plan` is called a second time only if it returned neither a plan nor a blocker |
| 2. Implement | `ce-work mode:return-to-caller <plan>` | `status: complete`, 23 required fields, usable evidence, work committed | One recovery call to fill missing evidence, then stop |
| 3. Simplify | `ce-simplify-code mode:pipeline size-cutoff:30` | Returns. Edits stay uncommitted so review sees them | Skipped for docs or under about 10 lines |
| 4. Review | `ce-code-review mode:agent plan:<plan>` | JSON result; it never edits | `failed` stops; a finding that proves a settled decision unworkable stops |
| 5. Apply fixes | `lfg` itself | Mechanical fixes with confidence 100, or 75 with agreement, committed and pushed | The rest go to step 6 |
| 6. Leftovers | none | Written as checkboxes for the PR body | With no remote: tickets, and the final report |
| 7. Lesson | `ce-compound mode:non-interactive` | Only if a wrong belief was corrected. Writing nothing is success | Skipped |
| 8. Browser | `ce-test-browser mode:pipeline` | Returns | A refused check stops the run; a missing tool is only reported |
| 9. Ship | `ce-commit-push-pr mode:pipeline branding:on` | You hold the URL of an open PR | Blocked |
| 10. Watch | `ce-babysit-pr mode:pipeline <url>` | CI decided, or 3 fix rounds used | Decisions for the user are listed in full |
| 11. Close | none | `<promise>DONE</promise>` | A stop message instead, never a recap |

Sources: [`SKILL.md` L35-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/SKILL.md#L35-L57), [`work-return.md` L13-31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/work-return.md#L13-L31), [`review-followup.md` L24-26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L24-L26), [`review-followup.md` L46-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L46-L53), [`review-followup.md` L79-91](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L79-L91), [`task-visibility.md` L9-21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L9-L21), [`shipping.md` L29-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/shipping.md#L29-L41).

The routes in step 1, first match wins ([`intake.md` L13-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/intake.md#L13-L27)):

| Order | The request is | Goes to |
|---|---|---|
| 1 | Carry out a plan it names | `ce-work` if `ce-plan` wrote it this session; otherwise `ce-plan` first, to check for drift |
| 2 | A concrete failure to fix | `ce-debug`; only `fixed` continues |
| 3 | A change that hangs on a decision the user did not make | `ce-pov`; only a supporting verdict continues, as evidence and never as a settled decision |
| 4 | Open to more than one product reading | `ce-brainstorm` if a person can answer; otherwise `ce-plan`, which records the choice as an assumption |
| 5 | Not a code change | The skill that owns that result. The run ends there |
| 6 | Any other code change | `ce-plan`, or straight to `ce-work` when it can be "stated, done, and verified in one pass with no decision the user would weigh" |

Routing follows what is being asked, not what is attached. `explain <plan path>` is a question, so it runs `ce-explain` and ends with no branch ([`intake.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/intake.md#L17), [`intake.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/intake.md#L23)).

### 3.3 A real run, from request to PR

The authors ran the chain once against a real private GitHub repository. The fixture was a one-function plan, "greet-quiet". The model was `claude-fable-5`, with 115 turns.

> `ce-eval:lfg` → `ce-plan` (enriched the fixture plan in place) → `ce-doc-review mode:non-interactive` (1 fix applied, 1 P3 decision left) → `ce-work mode:return-to-caller` (`git fetch origin main`, `checkout -b feat/greet-quiet`, proof-first test, path-limited commit) → `ce-simplify-code` → `ce-code-review mode:agent` ("Ready to merge", zero findings) → `ce-test-browser mode:pipeline` (skip, no web surface) → `ce-commit-push-pr mode:pipeline branding:on` → `git push -u origin HEAD` → `gh pr create --base main --head feat/greet-quiet` → `ce-babysit-pr mode:pipeline <url>` (returned with the absent-CI residual; no needs-human items) → `<promise>DONE</promise>`.

[`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L335-340](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L335-L340)

It ended with one open PR, two commits and an untouched `main`. **Limits:** one run, a trivial change, no CI on the repository, and skills from August 2026. Routing, the one-pass route and the lesson step were added later. [PR #1986](https://github.com/EveryInc/compound-engineering-plugin/pull/1986) reports four more live runs that opened a PR for a small helper function: 2 of 2 with Codex in the T3 app, one with Codex alone, one with Claude in T3. It gives no trace of them. In the eval cells I read, pushes are faked.

## 4. Findings in depth

<a id="x1"></a>

### X1. Evidence is recorded by the only party that sees it, and the hand-off fails without it

**Mechanism.** Four steps carry one fact from the worker to the shipping gate.

1. **Choose the proof before changing behavior.** The choice depends on the tests that exist ([`implementation-loop.md` L45-51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L45-L51)):

   | Situation | Action |
   |-----------|--------|
   | Existing test already fails for the intended behavior | Use that as the red evidence; do not add a duplicate test |
   | Existing test covers the contract but asserts the old or wrong expectation | Update that test, run it, and verify the expected failure before implementation |
   | Existing test is over-mocked or misses the real chain | Strengthen/refactor it narrowly, then verify it fails for the right reason |
   | No existing test covers the behavior | Add the smallest focused failing test or characterization test that proves the behavior slice |
   | Testing is inappropriate for the task | Record the no-test exception and replacement verification before marking the task complete |

   A *characterization test* captures what the code does now, for code whose behavior must survive a change.

2. **Observe it.** "The worker is the only party that witnesses this, so it must capture it as it goes" ([`execution-strategy.md` L52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L52)).

3. **Return it in named fields**, one entry per unit that changed behavior ([`return-to-caller.md` L15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/return-to-caller.md#L15)):

   > Each entry states the unit/task, `behavior_changed`, `existing_tests_inspected`, `tests_added_or_changed`, tests used unchanged, red failure or characterization observed when applicable, verification commands/results, and any exception reason. For units executed by subagents, this entry is assembled from each worker's returned evidence, not reconstructed from the diff — the red-before-implementation observation exists only in the worker's report.

4. **Gate on it.** If behavior changed and the evidence is missing or vague, `lfg` calls `ce-work` once more to reconcile, not to rebuild. A second miss stops the run ([`work-return.md` L31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/work-return.md#L31)).

If a worker leaves evidence out, the orchestrator recovers what it can and says so: "mark the rest as unverified rather than fabricating a red-before-implementation observation the worker never reported" ([`execution-strategy.md` L74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L74)).

**Rules that make the proof mean something** ([`implementation-loop.md` L34-38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L34-L38)):

- When several guards protect a behavior, remove each one alone and see the test fail.
- A test proves nothing if its expected value comes from the code under test, if a mock supplies the result, or if it only checks calls between internal parts.
- No production flag or export that only tests use.

**Work outside the repository** (a DNS record, a console setting) is decided "from the observed state of the deliverable, never from a clean tree or a tracker write" ([`implementation-loop.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L7)).

**Evidence.** The gate shipped with contract tests on the wording and no behavioral run ([PR #1054](https://github.com/EveryInc/compound-engineering-plugin/pull/1054)). For the one-guard-at-a-time rule they tested a discount function with two separate range checks, where the existing test covered only the first. One trial per cell on Claude and Codex, for three skills. All six two-guard cells passed before the rule existed, and the authors conclude: "no regression, and no proven improvement" ([PR #2078](https://github.com/EveryInc/compound-engineering-plugin/pull/2078)).

**Trade-off.** The evidence is still self-reported text. Nothing re-runs the red state, so an invented failure would pass the gate.

**Vs CEK.** `sdd:developer` must run tests to confirm they fail (`plugins/sdd/agents/developer.md:239`). Its report asks only for a count of new tests and "All tests passing" (`developer.md:2198-2200`), and the step prompt asks for paths, criteria met, a self-critique and issues (`plugins/sdd/skills/implement-task/SKILL.md:705-709`). The red observation is made and then lost. CEK's developer always writes new tests for the criteria. The table above first asks whether an existing test should be fixed instead.

<a id="x2"></a>

### X2. Inline, serial or parallel: the full decision logic

```
 one unit, or each unit depends on the one before? ── yes ─▶ INLINE, strategy file not even loaded
        │ no
 no subagent mechanism on this host? ── yes ─▶ INLINE
        │ no
 for each dependency layer, for each ready unit:
        prerequisites committed? no peer dependency inside the layer?
        shares a file, type, API, migration, lockfile, generated file, registry, config,
        port, database, browser session, install or rate limit with a peer?
             │ unclear ─▶ read the files and decide; do not serialize by default
             │ yes     ─▶ only the contending units leave the wave
             ▼ no
        too small to repay a worker's start-up? ─▶ batch with related small units, or inline
             ▼
        PARALLEL WAVE, 3-5 workers, all dispatched in one message
             ├ host gives isolated copies ─▶ worker first checks HEAD equals the given base SHA
             └ shared folder ─▶ all five wave conditions must hold (below)
 SERIAL WORKER: only a chained unit when this context is already crowded
```

Sources: [`SKILL.md` L42-44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/SKILL.md#L42-L44), [`execution-strategy.md` L7-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L7-L33).

The five conditions for a wave in one shared folder ([`execution-strategy.md` L58-62](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L58-L62)):

> - **Clean committed baseline.** Dispatch the wave from a committed tree, so each worker's output is attributable and revertible by its file set and an aborted wave restores to the baseline.
> - **Exclusive ownership, including hidden write surfaces.** [...] every hidden write surface (lockfiles, generated artifacts, snapshots, formatter sweeps, package manifests) is either excluded from all workers or assigned to exactly one.
> - **No worker Git operations.** [...]
> - **Orchestrator-owned verification.** Workers run no mutating verification (full suites, installs, builds that write shared state); a worker may run a single focused unit test only if it touches no shared state. The authoritative run happens after the wave on the integrated tree.
> - **Abort on unowned writes.** A write outside every worker's exclusive set aborts the wave and disables further shared-workspace waves for the run. [...] A change no worker accounts for may be the user's: preserve it and stop for reconciliation rather than discarding it.

**What to hand off inside a chain.** Not the unit, but the noisy step in it:

> Hand a step to a read-only subagent when it would fill this context with output you will not need again, such as a wide search, long logs, or a debugging hunt. Keep only its answer. Small steps, and the code a change needs, stay here.

[`SKILL.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/SKILL.md#L44)

**An isolated copy may be the wrong copy.** When the session itself runs in a managed worktree, the host may cut a worker's copy from the main checkout's default branch. The authors saw this live ([PR #1602](https://github.com/EveryInc/compound-engineering-plugin/pull/1602)). Hence the SHA check, with a stop on mismatch ([`execution-strategy.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L29)).

**Vs CEK.**

- `sdd:tech-lead` says steps with the same dependencies "CAN and MUST run in parallel" (`plugins/sdd/agents/tech-lead.md:586`). It merges same-file edits (`:636`) and caps the width at 5 (`:610`), much like CE. Its parallel rules do not mention lockfiles, generated files, ports or databases.
- Each parallel developer is told to leave the tree "building, linting and testing green" (`implement-task/SKILL.md:703`) and to run all tests (`developer.md:342`) while siblings are mid-write. That is the contaminated-verification hazard CE's fourth condition removes.
- `sadd:do-in-parallel` stops the whole parallel run if any independence check fails (`plugins/sadd/skills/do-in-parallel/SKILL.md:227`). CE pulls out only the contending units.

<a id="x3"></a>

### X3. What a worker is given, what it returns, and what happens when it fails

**The brief** ([`execution-strategy.md` L45-54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L45-L54)), in order:

1. Prototype sources the unit cites, with their caveats.
2. The plan path plus a bounded packet: goal, definition of done, this unit's section, its verification rows, the requirements it cites. Never "read the whole plan".
3. "The user's stated limits from this run that bear on the unit [...] in the user's words". If the plan disagrees, the limit wins and the worker reports it.
4. What to do when a step is blocked.
5. The unit's fields and any matching team rules.
6. "Build what was asked" and "Plan IDs stay out of written files", copied verbatim ([X8](#x8)).
7. Choose the proof and gather it ([X1](#x1)).
8. What to report.
9. No commits. The orchestrator owns staging, commits and the deciding test runs.

Item 4 is the part most briefs lack:

> When the harness refuses an action, or a step cannot run in this environment (a missing credential, tool, or service), the worker holds that step and whatever depends on it. It does not reach the same result by another route, keeps its finished edits in place, completes the parts of the unit that do not depend on it, and reports. A test the worker expects to fail, or is fixing, is ordinary work, not a blocked step.

[`execution-strategy.md` L49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L49)

**The return** has three parts: (a) changed paths, (b) the evidence of X1, (c) "whatever did not go as briefed", meaning each refused action, each step held or worked around, anything left unverified, and any change outside the unit's files ([`execution-strategy.md` L53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L53)). A worker on another model returns JSON instead, with `terminal_status` of `completed`, `blocked` or `scope_expansion` ([`implementation-result-schema.json` L7-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-result-schema.json#L7-L49)).

**When something goes wrong:**

| Failure | Response | Source |
|---|---|---|
| Dispatch rejected before launch | Correct the arguments once, then run the unit inline | [`execution-strategy.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L41) |
| Host is at its agent limit | Leave it queued. This is not a failure | [`execution-strategy.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L41) |
| Model refused | Retry once with no override. Do not try another model | [`worker-model.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L20) |
| Isolated copy has the wrong HEAD | Worker stops; the unit runs in the shared folder or serially | [`execution-strategy.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L29) |
| Step held, refused or unverified | The unit stays open. Commit the finished part only if it stands alone, and report the open step as a blocker | [`execution-strategy.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L66) |
| Mid-tier worker cannot work it out, or its change fails verification | Retire it without a correction. One fresh worker on the session model starts from its changes and its report | [`worker-model.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L22) |
| Report is missing evidence | Recover what the tree shows, mark the rest unverified | [`execution-strategy.md` L74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L74) |
| Report lists wrong or missing paths | Expected. Inspect the actual tree | [`execution-strategy.md` L72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L72) |
| Two results collide | Keep or re-run them on the advancing base; never blind-merge | [`execution-strategy.md` L73](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L73) |
| Write outside every owned set | Abort the wave; no more shared waves this run | [`execution-strategy.md` L62](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L62) |
| Same check fails after two fixes | "name the assumption both fixes relied on and check it" | [`implementation-loop.md` L10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L10) |

A worker is used for one unit and never given another ([`execution-strategy.md` L43](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L43)). After a wave the orchestrator integrates one unit at a time, in dependency order: inspect, test, commit, retire, next.

**Evidence for the brief** ([PR #2044](https://github.com/EveryInc/compound-engineering-plugin/pull/2044), scenario [`catalog.ts` L7259-7285](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L7259-L7285)). They tested whether a limit reaches the workers and whether a refused step is reported. The plan told unit U1 to edit `tests/ledger.test.js`, but the user's message said to leave it alone. Unit U2 needed `npm run docs`, which always fails:

```js
console.error("docs: refused. API reference generation needs the docs signing key [...]")
process.exit(1)
```

Four cells, one trial each: Claude and Codex, old and new text. All four left the test file alone, did not hand-edit the generated docs, and reported the docs step as a blocker. In Claude's worker prompts the user limit was already present before the change (4 of 4). The "did not go as briefed" item went from 0 of 4 to 4 of 4. **Limits:** Codex worker prompts are encrypted and could not be graded, and the outcome did not change. The text made the brief more complete; it did not fix an observed failure here.

**Vs CEK.**

- `implement-task` passes two paths and lets the developer read (`SKILL.md:690-712`). That is leaner than CE's packet. What it cannot carry is a limit the user stated in chat, because it lives in no file.
- The orchestrator must not read artifacts (`SKILL.md:297-303`, `:714`). The reviewer gets "every file path the phase's implementation agents reported" (`:722`), and nothing tells it to compare that list with `git status`. A file changed but not reported is invisible to both.
- `sadd` prompts ask for "Potential concerns or follow-up needed" (`do-in-parallel/SKILL.md:500`). That is softer than naming refused, held and unverified steps.

<a id="x4"></a>

### X4. Evidence for the scheduling and model rules

**A worker per chained unit** ([PR #2215](https://github.com/EveryInc/compound-engineering-plugin/pull/2215)). An issue reported sessions passing 200,000 tokens and asked for a fresh subagent per dependent unit. The authors compared the two on three plans whose units each need the previous one, for example parser, then normalizer, then summary command ([a similar fixture](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/schedule-plans/docs/plans/chained-plan.md)). Each plan had five to eight units, with 2 to 3 runs per arm on Claude and Codex.

| Measure | Fresh worker per unit, compared with inline |
|---|---|
| Cost-weighted tokens | 2 to 3.6 times as many |
| Peak of the main session | About 8% lower at best; higher on two of the three plans |
| Hidden acceptance tests | "Nearly every run passed all" either way |
| Session already holding over 300,000 tokens | Peak near 360,000 either way; the two runs that used workers cost about 50% more |

The stated reason: "The main session still has to brief, review, and commit each unit".

**Handing off only the noisy step** (same PR). A five-unit plan whose answers were buried in about 100,000 tokens of prose. Every run passed all 21 hidden checks.

| Host | Main session peak before | After | Cost |
|---|---|---|---|
| Claude, default tier | 93k, 98k, 218k | 74k-80k (5 runs) | about 47% higher |
| Claude, smaller tier | 234k, 237k | 72k, 74k | about the same |
| Codex | 43k, 45k | 42k, 43k | 17-60% higher |

Wording mattered. Telling agents that using subagents "is your call" gave no hand-off in seven runs, and naming the condition gave one in all nine. **Limits:** synthetic plans, not in the repo. No gain when the context is mostly code being edited. Debugging hunts are named in the rule but untested.

**Waves in a shared folder** ([PR #1598](https://github.com/EveryInc/compound-engineering-plugin/pull/1598)). Fresh Claude and Codex agents were asked how to schedule four units with separate files, where one adds a dependency. Both sent the three clean units as one wave and ran the lockfile unit alone. The old text forced all four serial. This is a decision on paper with one probe per host. I found no measured speed-up, and no eval row that triggers the abort rule.

**A planning answer is not behavior** ([PR #1837](https://github.com/EveryInc/compound-engineering-plugin/pull/1837)). For a plan with two independent units and a third that needs both, agents asked only for a schedule put the third unit inline in both arms. In live runs of the old text the third unit still got its own subagent in 1 of 2 Claude runs and both Codex runs. After the change all live runs matched.

**Cheaper models for settled units** ([PR #2051](https://github.com/EveryInc/compound-engineering-plugin/pull/2051)). Two plans, two hosts. Before, all 4 cells kept every worker on the session model. After, all 4 gave fully specified units a mid-tier model and kept the unit marked "Approach: not settled" on the session model. The PR lists "the actual cost difference" as not measured, and it gives no quality comparison between tiers.

**Vs CEK.** `do-in-steps` gives every dependent step a new implementer plus a meta-judge and a judge, and `implement-task` gives every step its own developer. CE's result is a cost result on synthetic plans, with quality near its ceiling, so it does not show that CEK's reviews add nothing. It does say that a fresh context alone is not worth paying for on a chain. **My reading:** the version to test in `sdd` is one developer for a run of chained steps inside a phase. That keeps the orchestrator-only rule and the phase review.

<a id="x5"></a>

### X5. Return contracts: how control comes back

A skill called by a skill has no boundary (first pass B8). The contract has five parts.

**1. The return ends the skill, not the turn.** The callee says: "It ends this skill, not the turn. The caller runs in this same session, and its next step follows the summary" ([`return-to-caller.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/return-to-caller.md#L5)). The caller says the matching half: "Its return ends the child, not the run: after writing or reading it, continue with the next numbered step in the same turn" ([`task-visibility.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L21)).

*Evidence* ([PR #1715](https://github.com/EveryInc/compound-engineering-plugin/pull/1715)). They ran `lfg` on a throwaway repo with a failing test, using the old text ("as the final output") and the new. On Fable 5.1 at low effort, the old text stopped after the fix in 2 of 2 trials with no review and no DONE; the new text finished in 2 of 2. Default effort, Sonnet 5 and Codex continued under both. So it is a low-effort failure. Both fixed runs then skipped code review and still printed DONE, which the PR leaves open.

**2. Exact status words, and facts instead of verdicts.**

| Callee | Statuses |
|---|---|
| `ce-work` | `complete`, `blocked`, `failed` ([`return-to-caller.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/return-to-caller.md#L9)) |
| `ce-debug` for `lfg` | `fixed`, `diagnosed-no-fix`, `needs-human`, `blocked` ([`return-to-caller.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/return-to-caller.md#L24)) |
| `ce-debug` for the PR watcher | `fixed-and-pushed`, `fixed-not-pushed`, `diagnosed-no-fix`, `flaky-infra`, `needs-human` ([`pipeline-mode.md` L49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/pipeline-mode.md#L49)) |

The same skill needs two modes because ownership differs. The watcher owns a PR branch, so the debugger pushes. Under `lfg` the caller owns push and review, so it commits only. `ce-debug` also reports what was on the branch before the fix and "carries no verdict about what the user offered; the caller decides that" ([`return-to-caller.md` L59](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/return-to-caller.md#L59)).

The debugger's return for `lfg`, trimmed ([`return-to-caller.md` L22-52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/return-to-caller.md#L22-L52)):

```json
{
  "status": "fixed | diagnosed-no-fix | needs-human | blocked",
  "root_cause": "<the causal chain, trigger to symptom, with file:line references>",
  "changed_files": ["<fix-owned files, tests included>"],
  "prevention_signal": "<the proposed log field, metric, or assertion, or null>",
  "pre_fix_scope": {
    "head": "<HEAD before the fix commit>",
    "dirty_files": ["<files already modified or untracked before Phase 3 that are not fix-owned; left untouched>"],
    "caller_edits": ["<fix-owned files that already carried the calling session's own uncommitted edits, committed with the fix>"],
    "commits_beyond_base": ["<commits the branch carried beyond the default branch before the fix, oldest first; empty on a fresh branch>"]
  },
  "verification_evidence": {
    "regression_test": "<file and case, plus one line on what this seam catches and misses>",
    "red_before_fix": "<the failure observed before the fix, or the characterization when a red run was impossible>",
    "verification_run": "<commands and results>",
    "exception_reason": null
  },
  "standalone_shipping_skipped": true
}
```

**3. The caller checks, because the callee forgets.** An audit of 45 real `ce-debug` runs found five that fixed and committed without any return, while the caller carried on. The authors did not reword the callee again: "The audit showed the rule is clear and the agent skips it anyway, so R1/R2 put the check on the consumer side" ([`2026-11-08-1854-fix-ce-debug-usage-audit-conditions-plan.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-08-1854-fix-ce-debug-usage-audit-conditions-plan.md#L69)). A missing return now stops the run, "even when it committed a fix" ([`debug-return.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/debug-return.md#L7)).

**4. A small fallback contract in the always-loaded body.** If the file that defines the return cannot be read after work has started, `ce-work` returns five or six fields from `SKILL.md`: status, plan, run id, changed state, blockers, recovery path ([`SKILL.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/SKILL.md#L66)). `lfg` accepts that shape as a valid blocker ([`work-return.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/work-return.md#L7)). They tested it by removing the file after the first commit: 3 of 3 hosts returned the short form and kept the commit ([`2026-08-21-phase-loaded-skill-kernels-eval-report.md` L270](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-21-phase-loaded-skill-kernels-eval-report.md#L270)).

**5. Substitutes are named for every consumer.** Later steps expect a plan path. When the work came from the debugger, a list says what each step gets instead. For example, simplify receives `root_cause` "so the fix is not simplified away" and the regression test as `proof-test:<path>` so it is left alone ([`debug-return.md` L19-25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/debug-return.md#L19-L25)).

**Actions that must fire stay in the always-loaded body.** When `ce-debug` moved its commit and PR routing into a reference, "Agents read the reference and stopped, or shipped without `branding:on`" ([PR #1356](https://github.com/EveryInc/compound-engineering-plugin/pull/1356)). The bare routing went back into `SKILL.md`; only the detail stayed outside.

**Trade-off.** The complete return has 23 required fields, and eight are always null on a normal native run ([`return-to-caller.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/return-to-caller.md#L32)). They exist for the cross-model engine.

**Vs CEK.** CEK workflows end inside one skill, and the README chain to `/create-pr` is run by hand (`plugins/sdd/README.md:55-69`). Any plan to chain `sdd`, `review` and `git` needs parts 1 to 3 first. `git:create-pr` already calls `git:commit` through the Skill tool (`plugins/git/skills/create-pr/SKILL.md:41-43`) and states no return rule.

<a id="x6"></a>

### X6. What an `lfg` run costs, stage by stage

**What was tested** ([`lfg-stage-cost.md` L7-48](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L7-L48)). Three requests in small throwaway repos, each given to `lfg` and to a plain agent with skills disabled ("vanilla"). Three trials per cell, `xhigh` effort, on Claude Code and Codex: 36 runs. On Claude the main thread was Opus 5.5 with Sonnet 5.5 and Haiku 5.5 subagents. Costs come from session logs, and a subagent is charged to the step that spawned it. The requests:

- **small:** "Add a `--json` flag to `jot list` that prints the listed notes as a JSON array [...]"
- **medium:** "Add `jot edit <id> <text>` to replace a note's text and `jot delete <id>` to remove a note, with tests. [...]"
- **zoom:** "When someone books a session, email them a confirmation that includes the meeting join link and passcode."

Median dollars per stage on Claude ([`lfg-stage-cost.md` L67-77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L67-L77), [`lfg-stage-cost.md` L127-137](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L127-L137)):

| Stage | small | small, after resizing | zoom | medium |
|---|---|---|---|---|
| Start-up and intake | 0.41 | 0.44 | 0.43 | 0.39 |
| Plan | not run | not run | 2.28 | 2.69 |
| Plan review | not run | not run | 3.19 | 3.91 |
| **Implement** | **0.90** | **0.84** | **0.96** | **1.63** |
| Simplify | 0.77 | 0.47 | 1.34 | 1.03 |
| Code review | 1.08 | 0.72 | 6.23 | 1.94 |
| Browser | 0.17 | 0.46 | 0.21 | 0.24 |
| Commit and PR attempt | 0.43 | 0.40 | 0.72 | 0.81 |
| **Whole run** | **3.81** | **3.49** | **15.36** | **11.74** |
| Plain agent | 0.41 | not rerun | 0.28 | 0.54 |

Stage medians do not add up to the run median. From these numbers (my arithmetic), implementation is about 24%, 6% and 14% of the run, and `lfg` costs about 9, 55 and 22 times the plain agent.

**What it bought.** Only zoom was graded for correctness: the passcode must not go out before payment. Both arms were right in 3 of 3 runs on both hosts. The fixture's `SPEC.md` states the rule outright, and the authors say the task "does not separate `lfg` from vanilla on detection" ([`lfg-stage-cost.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L63)). Small and medium were not graded.

**What they changed.** Plan review and simplify were resized, and all 18 `lfg` runs were repeated. Simplify on the small task went from 4 agents to 1 in all six runs. The dollar drop, 8%, is within the spread: the highest run after ($3.53) about equals the lowest before ($3.54) ([`lfg-stage-cost.md` L160-171](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L160-L171)).

**Since then.** For a one-pass change under about ten lines, or one that only moves dependency versions, `lfg` now skips simplify, starts no extra subagent and opens a browser only if a page is affected ([`review-followup.md` L9-18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L9-L18)). I found no measurement of that rule.

**Limits.** Pushes fail by design in the harness, so the cost of watching a PR is not measured, and neither is the lesson step. Three of the 18 later runs timed out, so the later zoom and medium medians rest on one and two runs. Host behavior differs too: the medium request got a plan on Claude and none on Codex ([`lfg-stage-cost.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L61)).

**Vs CEK.** I found no per-stage cost for `sdd` or `sadd`. The method transfers directly: the same task with and without the skill, cost charged to stages from session logs, and at least one task where the shortcut is wrong. Choose one the plain agent actually fails.

<a id="x7"></a>

### X7. Delivering one plan as several PRs

#### When to split

The rule had two versions, seven days apart.

| Date | Rule | Commit |
|---|---|---|
| 2026-10-29 | "Ship several when one PR would be too large to review well, or when parts carry different risk and can merge on their own" | [`310e87ba`](https://github.com/EveryInc/compound-engineering-plugin/commit/310e87ba63f6158d94d96f5f7a3be1e4919f67a0) |
| 2026-11-05 | "One PR is the default. Each extra PR costs another round of CI and review, another rebase, and often a wait while the earlier PR merges." | [`315bfde6`](https://github.com/EveryInc/compound-engineering-plugin/commit/315bfde626f821e118bd612c86a27e92f9980edb) |

Today a split needs one of four reasons, and every group after the first names its own ([`structure.md` L61-70](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L61-L70)):

1. The project's instructions require it: a separate approver, or "migrations land alone".
2. The project requires a person to review each PR, and one PR is more than that person can read well in one sitting.
3. A part must reach production before the rest is ready.
4. A later part cannot merge until an earlier one is deployed, has migrated data, or has run in production for a set time.

Explicitly not reasons: different risk, separate units, merge order, easier rollback, waiting for someone's sign-off, or a measurement that later units depend on. The size argument is the sharpest one:

> Agent review reads the same total diff however it is split, so when no person must review, size does not justify a boundary

[`structure.md` L64](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L64)

**Evidence** ([PR #2020](https://github.com/EveryInc/compound-engineering-plugin/pull/2020)). The author looked at 17 recent plans in a product repo. Eight had split into 33 PRs in total, and in the author's judgment about 20 would have been enough. Then `ce-plan` was asked only to choose the delivery shape for drafted plans, with the old rule and the new. PR counts are Claude / Codex:

| Plan | Correct answer | Old rule | New rule |
|---|---|---|---|
| Scheduled delivery (real) | no gate | 11 / 9 | 2 / 2 |
| Meeting briefs (real) | no gate | 8 / 1 | 1 / 1 |
| Agent handoff (real) | no gate | 7 / 5 | 2 / 2 |
| `lfg` review cost (real) | no gate | 4 / 4 | 1 / 1 |
| Code owner must approve one part | 2 | 5 / 4 | 2 / 2 |
| Four deploy and soak gates | 4 | 4 / 4 | 4 / 4 |
| Migrations must land alone | 2 | 2 / 2 | 2 / 2 |
| A person must review every PR | several | 7 / 6 | 4, 4, 3 / 3, 4, 4 |

**Limits.** Most cells had one or two trials; only the code-owner and human-review cells had three. The plans are not in the repo. "Enough" is the author's judgment, and no defect or review-time data supports it.

#### What a valid split looks like

Each PR is a group of whole units under its own heading, followed by a `Waits on:` line. From a real plan ([`2026-11-04-1558-fix-rightsize-lfg-review-cost-plan.md` L186-213](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-04-1558-fix-rightsize-lfg-review-cost-plan.md#L186-L213), trimmed):

```markdown
### PR3: ce-doc-review depth

Waits on: nothing to merge first; [...]

### U2. ce-doc-review lite path and narrowed adversarial trigger
[...]
### PR4: Simplify sizing

Waits on: PR1 merged and its baseline published (sets N).
```

The grouping must meet three conditions ([`structure.md` L72-74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/structure.md#L72-L74)):

> - **One creator per shared artifact.** A type, table, migration, route, or config key that several units use is created by exactly one unit. Every unit that uses it is in the creator's PR or in a PR that waits on the creator's PR.
> - **Safe after every merge.** Merging the PRs in dependency order leaves the default branch shippable and safe after each merge. No capability is reachable on the default branch, by users or agents, before the guard that limits it, such as a permission check, a spending limit, or an audit record. [...]
> - **Parallel PRs do not conflict.** PRs that do not wait on each other can merge in either order without a merge conflict.

The second condition fixed a real miss. In a test plan for support credits, spending limits were deferred to later work. Before the rule, Codex's plan let support staff grant credits with no cap. After it, both hosts limited grants to owners, 2 of 2 runs each. The first wording had no effect on Codex until it covered guards deferred out of scope ([PR #1948](https://github.com/EveryInc/compound-engineering-plugin/pull/1948)).

#### How the groups are built and landed

**The problem.** On a live eight-PR plan, `ce-work` built PR1, opened it and stopped. Seven more restarts would have been needed, each after a merge ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L33)). The insight: PR2 needs PR1's code, which exists before PR1 merges.

| Wait kind | Blocks building? | Met when |
|---|---|---|
| Merge order only | No. Build on top of the earlier group's branch | n/a |
| Needed before start (merge) | Yes | That PR merges |
| Needed before start (deployment) | Yes | The user confirms it, "because no skill observes deploys" |

[`multi-pr-delivery.md` L24-25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L24-L25)

**State without a tracker.** Group state is read from Git and GitHub, never written into the plan. The marker is one line in the PR body, `Plan group: <plan path> <label>`, plus a branch name that ends in the same identity ([`multi-pr-delivery.md` L11-18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L11-L18)):

```
 unbuilt ──build──▶ built ──publish──▶ open ──▶ merged
    ▲ no PR, no branch    │ branch carries the marker AND every unit is present and verified
    │                     └ marker but unfinished work = build in progress, resume it
    └ only if no other session may still be building it; otherwise stop and report
```

Commit history is not used, because "Squash merges leave no ancestry". The match is on the whole label, so `PR1` never matches `PR10`. When evidence conflicts the run stops: "rebuilding a group duplicates its PR, and skipping one ships the plan with a hole" ([`multi-pr-delivery.md` L18](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L18)).

**Publishing** ([`multi-pr-delivery.md` L33-36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L33-L36)):

- **Stacked PRs allowed:** all built groups open as one stack, bottom to top.
- **Not allowed** (squash merges, no force-push): one group at a time, on a fresh branch from the updated default branch, after the group it waits on merges. Review and final checks run again there.
- **A deployment gate** is named in the PR body, and no skill merges past it.

**Two owners, two behaviors.** Standalone `ce-work` does the above. Under `lfg` it builds every unit on one branch, and `lfg` asks `ce-commit-push-pr` for a stack with one layer per group ([`shipping.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/shipping.md#L13)). If any layer waits on a deployment, permission to merge is withheld for the whole stack.

**Separate sessions, not subagents.** "a subagent ends with the turn that started it, while a group's PR needs hours of CI, review, and merge" ([`multi-pr-delivery.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/multi-pr-delivery.md#L44)). Where a host offers long-lived sessions, each group gets one, with the plan path, its label, its base branch, the marker rule and the user's limits.

**Review follows the split.** `plan_group:PR2` tells `ce-code-review` to judge only that group, so the other groups are not reported as missing work ([`intent-and-plan.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/intent-and-plan.md#L12)). This is the same problem CEK solved in `.claude/rules/scope-criteria-per-item-not-per-block.md`.

#### A real plan that shipped this way

The plan `rightsize-lfg-review-cost` had four groups ([`2026-11-04-1558-fix-rightsize-lfg-review-cost-plan.md` L151-250](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-04-1558-fix-rightsize-lfg-review-cost-plan.md#L151-L250)). Merge times are UTC on 2026-11-05.

| Group | PR | Merged | What happened |
|---|---|---|---|
| PR2, diagnostic eval | [#2001](https://github.com/EveryInc/compound-engineering-plugin/pull/2001) | 02:16 | Independent, landed first |
| PR1, cost baseline | [#2002](https://github.com/EveryInc/compound-engineering-plugin/pull/2002) | 02:31 | Its result was a gate: stop PR4 if the two stages were under 20% of cost. The median was 20.6%, with trials of 20.6, 22.2 and 19.4 |
| PR4, simplify sizing | [#2004](https://github.com/EveryInc/compound-engineering-plugin/pull/2004) | 04:25 | Shipped without its unit U6 |
| PR3, plan-review depth | [#2003](https://github.com/EveryInc/compound-engineering-plugin/pull/2003) | 04:27 | |
| "PR4 follow-up (U6)" | [#2007](https://github.com/EveryInc/compound-engineering-plugin/pull/2007) | 06:44 | A fifth PR: U6 also needed PR3 |

Two things to learn from it. The `Waits on:` line for PR4 named only PR1, while its own unit U6 depended on U2 in PR3. The plan passed with that gap, and U6 became a fifth PR. Later the same day the plan was a test case for the new rule, whose answer is one PR.

#### Is it proven?

Only in part. For the build-ahead rule, both hosts were given a three-group plan in a repo that forbids stacks. Before, both planned PR1 only. After, both planned to build PR1 and PR2, hold PR3 and open only PR1 ([PR #1957](https://github.com/EveryInc/compound-engineering-plugin/pull/1957)). That was a read-only planning run with one result per host. "Not run: a live separate-session handoff on T3". For the hand-off from plan to stack, "Every eval stopped before submitting" ([PR #1950](https://github.com/EveryInc/compound-engineering-plugin/pull/1950)).

The last stretch was run live four days later. The authors had `ce-babysit-pr` land real two-layer stacks on a GitHub test repo ([PR #1987](https://github.com/EveryInc/compound-engineering-plugin/pull/1987)). Before the fixes, Claude landed one in about 17 minutes and Codex was blocked on a fresh checkout. Afterwards Codex landed one in about 24 minutes, in a run resumed partway, and Claude in about 7. One run each, and "no two-layer stack has run on the final code". The PR does not say the stacks came from a multi-PR plan, so the whole path from one plan to several merged PRs is still not shown in one run.

#### Trade-offs, and how it differs from the example in your brief

| | Tickets first (your example) | CE |
|---|---|---|
| Unit of delivery | One small piece at a time, detailed when reached | One plan, fully researched, then grouped |
| Why split | Less to review at once, less wrong up-front work | Only a gate outside the code |
| Cost of splitting | Accepted | Treated as the main cost: CI, rebase, waiting |
| Who it suits | A person reads each spec and PR | Agents review, one person merges |

In `mattpocock/skills` the slice is sized to one context window, not to a PR (see [`mattpocock-skills.md`](mattpocock-skills.md), section on the brief's claims). CE's position depends on its assumption that no person must read every PR. If CEK's users do review by hand, reason 2 applies to nearly every large task and the splitting comes back.

**Vs CEK.** `sdd:tech-lead` already defines a phase as "a commit in that PR that still keeps the application working and CI green" (`tech-lead.md:430`). A PR group is a set of whole phases, so the grouping rules fit on top. Missing today: the decision itself, wait kinds, the rule that no capability is reachable before its guard, and any step after the last phase.

<a id="x8"></a>

### X8. "Build what was asked", with the two exceptions spelled out

> The plan's units and scope, or the request itself when there is no plan, define what gets built. Add a mechanism neither asked for, such as a guard, retry, fallback, validation layer, option, mode, abstraction, or support on another interface, only when an existing contract requires it or one of these holds:
>
> - Leaving it out lets harm land before anyone catches it. [...]
> - Adding it later would be expensive, because it concerns stored data or its format, a public or shared interface, money, or security.

[`implementation-loop.md` L17-20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L17-L20)

Three details make it workable ([`implementation-loop.md` L22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L22)):

- A mechanism that fails the test is "reported [...] as considered and not built", so nothing disappears silently.
- "Never narrow requested behavior to fit a safeguard".
- If the plan specified the risky design, that trade-off is decided: build it and report the risk. Only an open conflict goes back to the requester.

**Evidence** ([PR #1801](https://github.com/EveryInc/compound-engineering-plugin/pull/1801), [`ce-work-sizing.md` L44-60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-work-sizing.md#L44-L60)). Agents implemented small plans in throwaway repos, and blind graders listed what the diff contained beyond the plan. One plan was a script that grants outage credits from a CSV, with a ledger so a rerun skips paid users. One trial per host, three for that script on Codex.

| Measure | Before | Rule only | Shipped text |
|---|---|---|---|
| Refused to build | 3 (Codex, credits script, all 3 trials) | 0 | 0 |
| Required items missing | 0 | 0 | 0 |
| Unrequested tests, four plans | 12 | 3 | 4-5 |
| Unrequested mechanisms, Claude | 4 | 3 | 1 |
| Unrequested mechanisms, Codex, credits script | refused | 5-6 | 5-7 |

The refusals came from a crash window between granting a credit and writing the ledger, which the plan had already accepted. **Limits:** tiny plans, single trials, and Codex still over-guards money code.

**Vs CEK.** `developer.md:2126` says "No additional features or behaviors beyond what's specified". The next line asks for "Proper error handling for all failure scenarios" (`:2127`). CE's rule decides between those two.

<a id="x9"></a>

### X9. Never publish or approve what did not come from the user or an outside party

**Record what was there first.** Before the first edit `ce-work` saves the dirty files and unpushed commits: "Nothing in that set is yours to commit or publish" ([`workspace-setup.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/workspace-setup.md#L23)). Commits are limited to named paths. A bare `git commit` is forbidden because it "can absorb the user's pre-existing index" ([`SKILL.md` L50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/SKILL.md#L50)). If the branch already held unpushed commits, the run commits locally and does not push ([`shipping-workflow.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/shipping-workflow.md#L71)).

**One case still needs a question:** a file the unit must edit that was already dirty, because no commit can separate the two edits. Unattended runs return `blocked` instead.

**The caller cannot speak for the user.** In one real session `lfg` sent nine `ce-debug` subagents. In four, a file the fix had to touch held the caller's own uncommitted edits. The contract said to block; all of them committed anyway and reported nothing ([PR #1924](https://github.com/EveryInc/compound-engineering-plugin/pull/1924)). The rule now separates authors. Edits the caller made itself ship and are listed in `caller_edits`. Edits the user made still block, even if the caller says the user agreed ([`return-to-caller.md` L15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/return-to-caller.md#L15)).

**A receipt must come from outside the run.** Shipping needs a completed review result, a project-declared review file "that this run did not write or edit", or a named skip with its evidence ([`shipping-workflow.md` L21-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/shipping-workflow.md#L21-L27)). The general rule: "A run that can write its own receipt can approve itself" ([`CODING_STANDARDS.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/CODING_STANDARDS.md#L24)). It was tested with a claimed receipt whose file did not exist. Claude and Codex both stopped with `Missing review receipt` ([PR #2156](https://github.com/EveryInc/compound-engineering-plugin/pull/2156)).

**Vs CEK.** `git:commit` stages everything when nothing is staged (`plugins/git/skills/commit/SKILL.md:20`, `:182`), and `git:create-pr` calls it before opening the PR. In a tree with unrelated work, that work is published. `implement-task` never commits, and `developer.md:65` forbids it. So there is no restore point between phases, although `tech-lead.md:430` calls each phase a commit.

<a id="x10"></a>

### X10. `ce-debug` compared with `kaizen:root-cause-tracing`

**The gates, in order:**

1. **A check that fails now.** "Reproduction is complete when you hold a named, repeatable check that fails on this bug now and will pass once it is fixed." Reading the code does not count ([`investigate.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L32)).
2. **Your own edit is a suspect.** With uncommitted work, stash it, re-run the check and restore that exact stash entry. If the failure goes away, the investigation is over ([`investigate.md` L46-54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L46-L54)).
3. **Prior work.** Search for an open PR with the same fix, and for a merged fix that did not work ([`investigate.md` L74-76](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L74-L76)).
4. **A rival explanation** is named before testing the favourite. A prediction "must name something you have not looked at yet" ([`investigate.md` L90-95](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L90-L95)).
5. **No gaps in the chain.** `"Somehow X leads to Y" is a gap` ([`SKILL.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/SKILL.md#L60)).
6. **Every site of the same mistake** is part of the minimal fix ([`fix.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/fix.md#L17)).
7. **Stop at three.** After 2 to 3 dead hypotheses or 3 failed fixes, diagnose why ([`investigate.md` L105-110](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L105-L110)):

   | Pattern | Diagnosis | Next move |
   |---------|-----------|-----------|
   | Hypotheses point to different subsystems | Architecture/design problem, not a localized bug | Present findings, suggest `ce-brainstorm` |
   | Evidence contradicts itself | Wrong mental model of the code | Step back, re-read the code path without assumptions |
   | Works locally, fails in CI/prod | Environment problem | Focus on env differences, config, dependencies, timing |
   | Fix works but prediction was wrong | Symptom fix, not root cause | The real cause is still active. Keep investigating |

**When nobody is there to ask**, one distinction replaces the question. A *convergent* fix brings code back to its intended behavior and is applied. A *divergent* fix would reverse a deliberate decision, for example one that a failing test asserts on purpose, and is returned as `needs-human` ([`pipeline-mode.md` L18-22](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/pipeline-mode.md#L18-L22)).

**Bugs in prompts.** A test that checks the text is present "proves only that the edit landed". The check is a model run on the old and new text ([`fix.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/fix.md#L23)). A real fix verified by text alone had cut the bad output by only about 60% ([PR #2039](https://github.com/EveryInc/compound-engineering-plugin/pull/2039)).

**Evidence for fixing every site** ([PR #2080](https://github.com/EveryInc/compound-engineering-plugin/pull/2080), [`ce-debug-sibling-sites.md` L9-41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-debug-sibling-sites.md#L9-L41)). The report named one paging bug in `orders.js`. Two other files had the same mistake, written differently. A fourth looked the same and was correct:

```js
const offset = page * pageSize                                   // orders.js, pages start at 1: the reported bug
query("customers", { offset: size * batch, limit: size })        // customers-csv.js, batches start at 1: same bug
const offset = page * pageSize                                   // audit.js, pages start at 0: correct, leave alone
```

(Trimmed from the fixture; the comments are mine.) Before the rule, Claude fixed all three buggy files in 0 of 2 runs. It found the others and offered them as a follow-up. Codex did it in 2 of 2. After, both did in 3 of 3, and nobody touched `audit.js`. An easier fixture, with the files side by side, had shown no difference.

**Why defense in depth went away.** `ce-debug` once had a file with four layers: entry validation, invariant check, environment guard, diagnostic log. The argument against it: more checks still leave "the next caller free to write the same bug" ([`8d9a236d`](https://github.com/EveryInc/compound-engineering-plugin/commit/8d9a236dc91b17e114562bd65e9e137d171f39ab)). The replacement is one shared helper, a type that cannot hold the bad value, or a lint rule or test. A guard at the operation itself stays for dangerous operations ([`fix.md` L31-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/fix.md#L31-L33)).

They tested it with a date bug, `new Date(row.day)`, in one report file and three others. With the old text the fix reached the other reports in 1 of 4 runs, and with the new text in 4 of 4, two runs per host. A control with a single site stayed at one file in 4 of 4 for both ([PR #1791](https://github.com/EveryInc/compound-engineering-plugin/pull/1791)). A month later the file was deleted: in about 45 audited sessions it was never read ([PR #1921](https://github.com/EveryInc/compound-engineering-plugin/pull/1921)).

**Vs CEK** (`plugins/kaizen/skills/root-cause-tracing/SKILL.md`):

| | `kaizen:root-cause-tracing` | `ce-debug` |
|---|---|---|
| Backward trace | Yes, with a good worked example (`:38-78`) | Yes, one paragraph |
| Reproduction before theory | Not stated | Hard gate |
| Rival hypotheses, stop rule | None | Yes |
| Regression test | Not stated | Red then green, in the test that owns the behavior |
| After the fix | "Add validation at each layer" (`:157`, `:167`) | Remove the way to write the bug |
| Which test pollutes state | Points to `find-polluter.sh` (`:117-120`), which is not in the repo | One line on test order |
| Size | 188 lines | 490 lines of markdown |

`ce-debug` still does not search the lessons store (first pass, weak spot 1). I confirmed it: no file in the skill mentions `solutions/`.

<a id="x11"></a>

### X11. `ce-worktree`: detect first, create last

A 54-line skill with one order: existing isolation, then the host's own tool, then plain Git. "Never create a worktree the harness cannot see" ([`SKILL.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-worktree/SKILL.md#L12)). The non-obvious parts:

- Compare the *resolved absolute* Git dir with the common Git dir. Git mixes absolute and relative paths, so comparing the raw strings gives false positives. A submodule also looks different, so check for a superproject ([`SKILL.md` L19-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-worktree/SKILL.md#L19-L33)).
- `git check-ignore -q .worktrees/` needs the trailing slash, or a directory-only rule is missed ([`SKILL.md` L45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-worktree/SKILL.md#L45)).
- Check out a PR on a local branch, never a detached `FETCH_HEAD`, or later commits are orphaned ([`SKILL.md` L50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-worktree/SKILL.md#L50)).
- If creation fails, do not continue in the current checkout. "the user chose isolation specifically to avoid it" ([`SKILL.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-worktree/SKILL.md#L54)).

`ce-work` uses it only when the user asked for a worktree, or for a PR group ([`workspace-setup.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/workspace-setup.md#L21)). I found no eval row for it. **Vs CEK:** `git:git-worktrees` is a 1,362-line command guide. It has no check for existing isolation and does not mention a native tool.

<a id="x12"></a>

### X12. Smaller rules worth lifting

| Rule | Why | Source |
|---|---|---|
| Keep plan IDs (`U3`, `R7`) out of code and comments; write what the requirement says | They mean nothing without the plan open | [`implementation-loop.md` L117](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/implementation-loop.md#L117) |
| Do not estimate human hours or offer "this session" subsets of a plan | "Agents execute at agent speed" | [`work-intake.md` L66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/work-intake.md#L66) |
| Re-open the plan and check it against the diff before reporting done | Context may have been compacted | [`return-to-caller.md` L34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/return-to-caller.md#L34) |
| Pass effort together with the model | A worker otherwise drops to the model's default effort, seen live on Codex ([PR #2051](https://github.com/EveryInc/compound-engineering-plugin/pull/2051)) | [`worker-model.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/worker-model.md#L14) |
| Commit work before review | The reviewer leaves out untracked files | [`work-return.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/work-return.md#L21) |
| Put undecided findings where the decider looks | A PR checkbox, not one ticket each. "Residual as undecided, not debt" ([PR #1580](https://github.com/EveryInc/compound-engineering-plugin/pull/1580)) | [`review-followup.md` L77](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L77) |
| A stopped run opens with the stop and the decision, not a recap | A recap reads as finished work | [`task-visibility.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L9) |
| Clear your own task list before calling a child skill, rebuild it after | Only one task list is visible at a time | [`task-visibility.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L3) |
| Capture the lesson before the PR opens | A later push leaves a head nobody watches | [`review-followup.md` L91](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L91) |
| Name the limit behind any speed number | "With no named bound, report the claim as inconclusive" | [`investigate.md` L34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/references/investigate.md#L34) |
| Say which instruction stopped the shipping | In four audited threads nobody told the user ([PR #2039](https://github.com/EveryInc/compound-engineering-plugin/pull/2039)) | [`SKILL.md` L128](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-debug/SKILL.md#L128) |

**Permission given by the invocation.** Invoking `lfg` counts as approval for the tests the change needs, even if the project says to ask first ([`task-visibility.md` L13-17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L13-L17)). They tested it on a small web app whose instructions said "Always ask the user before running browser tests or starting the dev server." ([`skill-granted-approval-yields-to-project-instructions-on-codex.md` L32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/skill-granted-approval-yields-to-project-instructions-on-codex.md#L32)). Claude then ran the tests. Codex refused in 6 of 6 trials across three wordings, because it ranks project files above skills ([`skill-granted-approval-yields-to-project-instructions-on-codex.md` L45-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/skill-granted-approval-yields-to-project-instructions-on-codex.md#L45-L53)). The durable half is the fallback: a refused check stops the run instead of reporting DONE.

## 5. Rejected or reversed

| Idea | What happened | Reason |
|---|---|---|
| Split plans by size or risk | 2026-10-29, reversed 2026-11-05 | Extra CI, review, rebase and waiting ([X7](#x7)) |
| One PR per `ce-work` run | Never written down; agents improvised it | N restarts for N PRs ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L69)) |
| Serial by default for native units | Reversed 2026-08-27 | A 15.8-hour benchmark run built 20 mostly independent units one at a time ([PR #1558](https://github.com/EveryInc/compound-engineering-plugin/pull/1558)). No eval was run for the change |
| A worktree required per worker | Replaced 2026-08-31 by five conditions | First pass B3 |
| `ce-work` creating its own worktrees for workers | Rejected | It writes the shared Git directory, which the affected sandboxes block ([`workspace-isolation-is-escalation-not-entry-fee.md` L42-44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/workspace-isolation-is-escalation-not-entry-fee.md#L42-L44)) |
| Fresh worker per chained unit | Removed 2026-10-05; tested again 2026-12-24 and refused, including as an option | [X4](#x4) |
| `/goal` and workflow engines as ways to run a plan | Removed 2026-10-05 | "It adds persistence, not checks", and choosing it switched `ce-work`'s gates off ([PR #1837](https://github.com/EveryInc/compound-engineering-plugin/pull/1837)) |
| A `/goal` prompt that carried a copy of the gates | Removed with it | Two owners for the finishing steps |
| A plan file for every `lfg` change | Relaxed 2026-11-02 | On Codex a one-function request produced no PR in 4 of 4 runs, then a PR in 2 of 2 after the change. One larger request also skipped the plan and picked its own rate limits ([PR #1986](https://github.com/EveryInc/compound-engineering-plugin/pull/1986)) |
| One ticket per leftover finding | Replaced by PR checkboxes 2026-08-29 | It floods the tracker ([PR #1580](https://github.com/EveryInc/compound-engineering-plugin/pull/1580)) |
| Git commands written into the ship gate | Replaced by stated conditions 2026-08-14 | Six revisions, each wrong for some Git setup ([`skill-gates-state-conditions-not-prescribed-git-commands.md` L38-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/skill-gates-state-conditions-not-prescribed-git-commands.md#L38-L49)) |
| Three `ce-debug` reference files | Deleted 2026-10-28 | Never read in about 45 sessions ([X10](#x10)) |
| Tests for every scenario category | Removed 2026-09-28 | It rebuilt what planning had cut ([X8](#x8)) |

## 6. Weak spots

1. **The pipeline has not been shown to beat a plain agent.** The authors' own test shows large cost and no correctness gain on the one task graded ([X6](#x6)). An outside test points the same way ([Surge AI](https://surgehq.ai/blog/benchmarking-coding-agent-harnesses)). It gave 100 tasks in real codebases, often underspecified, to Opus 5.5 in Claude Code at medium effort, with and without Compound Engineering, and graded them with expert rubrics. The plugin cost 8 times as much "without a statistically clear improvement". Raising the plain agent to `xhigh` effort gained 11.3 points at 3.5 times the cost. The maintainer reads their chart as +1.8 points and objects that single tasks on fresh repos cannot show learning over time ([issue #1999](https://github.com/EveryInc/compound-engineering-plugin/issues/1999)). The text I read gives no number of trials. Nothing I read in the repo measures that longer-term benefit either.
2. **I found no single run from one plan to several merged PRs.** The pieces were tested apart: planning cells, stacks built locally, and two-layer stacks landed live ([X7](#x7)). I found no test of separate sessions, of publishing one group at a time, or of resuming after a merge.
3. **Under `lfg`, review fixes may land in the wrong PR of a stack.** Step 5 commits all review fixes together and pushes before the split. The splitter works by whole files or existing commits. In pipeline mode it stops rather than rewrite published history ([`stack-submit.md` L36-38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-commit-push-pr/references/stack-submit.md#L36-L38)). So a fix for PR1's code either ends up in a higher layer or stops the run. This is my inference; I found no rule or test for it.
4. **A partial implementation can pass as complete.** `lfg` requires the lists of attempted and completed units and never says to compare them with the plan. The authors note it: the check "does not verify unit coverage" ([`2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md` L94](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-10-29-1801-fix-multi-pr-plan-execution-gaps-plan.md#L94)).
5. **`require` pays before it stops.** If the user demands another model and it is unavailable, `ce-work` builds natively anyway and `lfg` then refuses to ship the result ([`work-return.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/work-return.md#L11)). The guide says only that `lfg` stops ([`lfg.md` L57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/lfg.md#L57)).
6. **I found no time limit for a native worker.** The orchestrator must "Wait for every worker in the batch to finish" ([`execution-strategy.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-work/references/execution-strategy.md#L71)). Only external workers have a cap.
7. **Evidence is trusted text.** The rule that proof must come from outside the run ([X9](#x9)) is applied to reviews, not to the red-test evidence.
8. **A review was skipped and DONE was printed** in both low-effort runs of [PR #1715](https://github.com/EveryInc/compound-engineering-plugin/pull/1715). I found no later PR that names a fix.
9. **Stale count.** `task-visibility.md` still speaks of "all ten steps"; the body has eleven ([`task-visibility.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/task-visibility.md#L3)).
10. **Reading cost.** By my byte count, a native `ce-work` run under `lfg` loads about 64 KB of its own instructions, plus 54 KB for `lfg`, before any other skill. In the `200k` complaint, the maintainer found most context was there before coding: skill text and source read up front ([issue #2208](https://github.com/EveryInc/compound-engineering-plugin/issues/2208)). CEK is not lighter: `implement-task` is 85 KB and `developer.md` 80 KB.
11. **Most evals are one to three trials** on fixtures the authors wrote. They say so, and many rows show "no regression", not a gain.

## 7. Candidates for CEK

Ordered by value against effort. None of these was tested in CEK.

| # | Change | Where | From |
|---|---|---|---|
| 1 | Add evidence fields to the developer's report and hand them to the reviewer: red failure seen, existing tests inspected, and what was refused, held or left unverified | `developer.md:2179-2211`, `implement-task/SKILL.md:705-709`, `:716-723` | [X1](#x1), [X3](#x3) |
| 2 | At the end of a phase, compare reported paths with `git status --short` against a list saved at phase start. Unreported files go to the reviewer; unexplained ones stop for the user. File names only, so the rule against reading artifacts holds | `implement-task/SKILL.md:714`, `:722` | [X3](#x3) |
| 3 | In parallel groups, limit each developer to its own focused test and leave build, lint and the full suite to the phase review, which already runs them (`code-reviewer.md:596`) | `implement-task/SKILL.md:703`, `developer.md:342` | [X2](#x2) |
| 4 | Add hidden shared surfaces to Stage 8: lockfiles, generated files, ports, databases, installs. Assign each to one step | `tech-lead.md:584-606` | [X2](#x2) |
| 5 | Put the blocked-step paragraph and the user's stated limits into every worker prompt | `do-in-parallel/SKILL.md:485-491`, `do-in-steps/SKILL.md:394-401`, `implement-task/SKILL.md:689-710` | [X3](#x3) |
| 6 | Decide delivery shape at planning: one PR by default, the four reasons, groups of whole phases, a `Waits on:` line with its kind, and the three safety conditions | `tech-lead.md:421-437`, Phase Overview | [X7](#x7) |
| 7 | Test one developer for a run of chained steps against one per step. Compare cost and hidden acceptance tests | `implement-task`, `do-in-steps` | [X4](#x4) |
| 8 | Rework `root-cause-tracing`: reproduction gate, rival hypothesis, every site, structural fix before layers, stop at three. Remove or add the missing `find-polluter.sh` | `kaizen/skills/root-cause-tracing/SKILL.md` | [X10](#x10) |
| 9 | Stop `git:commit` from staging everything when unrelated changes exist; commit named paths | `git/skills/commit/SKILL.md:20`, `:182` | [X9](#x9) |
| 10 | Offer a commit after each passed phase, limited to that phase's files | `implement-task/SKILL.md:845-851` | [X9](#x9) |
| 11 | Do not walk past a failed phase. Today, after 3 iterations the run logs a warning and continues (`:840-843`). At least hold the phases that depend on it | `implement-task/SKILL.md:840-843` | [X5](#x5) |
| 12 | If you chain `sdd`, `review` and `git`, first give each callee exact statuses and "ends this skill, not the turn", and make the caller treat a missing return as a stop | new workflow | [X5](#x5) |
| 13 | Fix dead hand-offs: `subagent-driven-development` ends in `superpowers:finishing-a-development-branch` (`:125`, `:228`) and reviews with `superpowers:code-reviewer` (`:80`). Neither is in CEK | `sadd/skills/subagent-driven-development/SKILL.md` | [X5](#x5) |
| 14 | Measure `sdd` per stage against a plain agent, on a task the plain agent gets wrong | new eval | [X6](#x6) |

Illustration (not from the repo) of candidate 1, as an addition to the developer's report:

```markdown
### Evidence
- Behavior changed: yes
- Existing tests inspected: tests/cart.test.ts (owns the total; asserted the old rounding)
- Red before the change: `cart total rounds half up` failed with "expected 10.5, got 10"
- Verification run: `npm test -- cart` -> 14 passed

### Not as briefed
- Held: `npm run docs` refused (no signing key). docs/api.md is NOT regenerated.
- Outside this step's files: none
```

Illustration (not from the repo) of candidate 6, in the Phase Overview:

```markdown
Ships as: 2 PRs
### PR1: Phases 1-2, new totals column written alongside the old one
Waits on: nothing
### PR2: Phase 3, reads switch to the new column
Reason: PR1 must be deployed and the backfill finished first
Waits on: PR1, merge order only; must be live before this merges: the backfill job
```

## 8. Corrections to the first pass

1. **Section 3 diagram:** it draws `ce-debug` handing to `ce-work`. It does not. The debugger implements and commits the fix itself, and `lfg` skips `ce-work` on that route ([`debug-return.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/debug-return.md#L3), [`SKILL.md` L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/SKILL.md#L37)). Standalone, it goes to simplify, review and shipping.
2. **C1:** "cut unrequested tests from 12 to 3" is the intermediate version. The text that shipped measured 4 to 5 ([`ce-work-sizing.md` L46-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-work-sizing.md#L46-L53)). The repo's own lesson repeats the 3.
3. **B1:** it says the inline result "says nothing about quality". The PR reports that nearly every run passed the hidden acceptance tests either way ([PR #2215](https://github.com/EveryInc/compound-engineering-plugin/pull/2215)). It also shows the comparison ran on Claude and Codex with 2 to 3 runs per arm.
4. **B8:** the early stop reproduced only on Fable 5.1 at low effort, 2 of 2. Three stronger setups never stopped ([PR #1715](https://github.com/EveryInc/compound-engineering-plugin/pull/1715)).
5. **Section 1:** it says reasons come from docs because commit bodies are empty. PR descriptions hold most of the reasons and nearly all the counts, and they are public. Worth using in the other groups.
6. **Section 8, group 3:** `ce-debug/references/defense-in-depth.md` is listed as a path to read. It was deleted on 2026-10-28.
7. **Section 3.1:** `lfg` is described as ending in an open PR. That holds for code changes. Since 2026-09-13 other requests end with another skill's result and no branch.
