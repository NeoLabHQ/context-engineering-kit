# Compound Engineering, group 2: review as evidence, not opinion

## 1. Scope

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812`, plugin 3.42.0
- **Date:** 2026-12-24
- **Builds on:** [compound-engineering-plugin.md](compound-engineering-plugin.md). Its findings are cited by ID (B5, C6, E1). IDs starting with R are from this report.

CE is this plugin, CEK is your kit. **My reading** marks my own judgment, and **By reading** marks a defect I found in the prompts or code but did not run. Everything else is what the repo says.

Terms used throughout:

- **Persona:** a prompt file with one review lens (security, correctness), given to a generic subagent.
- **Peer:** a model from another vendor that runs the adversarial persona in its own process.
- **Anchor:** one of five allowed confidence values, each tied to something the reviewer did.
- **Claude / Codex** in eval tables: the host CLI the skill ran in. Models are named where the source names them.

**Read in full:** `SKILL.md` and all references of the three skills except the cross-model ones, 27 of 29 reviewer prompts, `findings-mechanics.py`, `review-scope.py`, `structure-evidence.py`, the four review eval reports, the reviewer consolidation plan, the decision-clustering plan, the pruning and rightsizing plans, six eval packs, nine lessons, and `lfg`'s `review-followup.md` with its counterpart in `ce-work`. On the CEK side: both review skills, `traiage-review`, and the six reviewer agents (one of them with a gap in the middle).

**Read in part:** `cross-model-review.md` (both copies), `learnings-researcher.md`, `deployment-verification-agent.md`, `run-log.py`, three older plans, the review rows of `catalog.ts`, the CE review guide, and CEK's `judge.md`, `meta-judge.md`, `do-and-judge`, `implement-task` and `sdd` `code-reviewer.md`.

**Outside the clone:** 30 pull request descriptions (several clipped at the end) and two issues, because commit bodies are empty and the PR text holds the before/after counts. I read them on the public pages; the GitHub API was rate limited.

**Skipped:** the peer transport scripts (group 5), `packs-resolve.py`, `peer-job-runner.py`. I ran nothing from the repo. Raw eval transcripts sit on the authors' machines, so every count below is theirs and unverified by me.

## 2. The most valuable findings

1. **Some missed defects had been seen.** In several cases the authors traced, a reviewer had noticed the bug. It was then lost to the reviewer's own suppression rules, or to a merge that read the commit message as proof of intent. [R1](#r1)
2. **"I could not prove it" is a third verdict.** On eight dangerous subjects a finding can only be rejected with a citation, and the citation is checked. [R2](#r2)
3. **Two personas on the same model are one witness.** Their agreement no longer raises confidence in code review. [R3](#r3)
4. **A review fix may tighten a guard, never loosen it, without a person.** A review once suggested reopening the hole the change was closing. [R4](#r4)
5. **Who can choose a fix and who may approve the edit are separate questions.** Mixing them up produced ten questions to the user on one plan. [R5](#r5)
6. **Telling a model "when unsure, do X" had no effect.** The model did not notice that it was unsure. [R5](#r5)
7. **Whether a specialist reviewer earns its place is testable in three arms.** One was deleted. Two stayed, for different reasons. [R6](#r6)
8. **Comments are deleted by default and tests only with proof.** The two defaults run in opposite directions on purpose. [R9](#r9), [R10](#r10)
9. **CEK's own scoring has a cliff.** In `sdd`, one file over 200 lines puts the default 4.0 target out of reach, whatever the rest looks like. [Section 7.1](#cek-defects)

The evidence for all this is uneven. Selection and pruning are measured fairly well. The confidence thresholds and the validator are not. [Section 5](#evals) sorts it out.

## 3. How the workflow runs

### 3.1 Code review: three depths

```
diff ─▶ review-scope.py (facts only) ─▶ depth gate
          │
          ├─ lite     this context alone, no subagents, no validator
          ├─ focused  lite + ONE independent adversarial read, no validator
          └─ full     personas in parallel + optional peer
                        ─▶ merge subagent    writes synthesized-findings.json
                        ─▶ validator         one batch, writes validator-verdicts.json
                        ─▶ report subagent   writes report.md or review.json
```

| Path | Taken when | Source |
|---|---|---|
| Full, forced | `depth:full`, a migration path, a file the script could not count, 200 or more executable non-test lines, a failed search for standards files, or authority to apply fixes | [`modes-and-output.md` L71](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L71) |
| Full, by judgment | an auth, money or externally consumed contract boundary | [`modes-and-output.md` L79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L79) |
| Focused | a credible failure scenario with material harm, off those boundaries | [`modes-and-output.md` L75-79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L75-L79) |
| Lite | none of the above | [`modes-and-output.md` L79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L79) |

The script reports facts and can force full. It can never award lite ([`review-scope.py` L4-9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/review-scope.py#L4-L9)). A caller may force full and may not ask for a cheaper depth ([`modes-and-output.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L69)).

On the full path only `correctness` always runs. Each other persona needs its surface in the diff, and the orchestrator has to say why it was added ([`select-and-route.md` L9-32](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/select-and-route.md#L9-L32), [`select-and-route.md` L89](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/select-and-route.md#L89)). `correctness`, `security` and `adversarial` run on the user's session model, the rest on a mid-tier model ([`dispatch-reviewers.md` L48-49](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/dispatch-reviewers.md#L48-L49)).

### 3.2 One finding from start to end

This is finding 7 in the repo's `review-validator-veto` fixture. Its middle stages exist as real files. The authors wrote it by hand to test the last step.

**The code under review** ([`admin.js` L1-3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/review-validator-veto/src/admin.js#L1-L3)):

```js
const db = require("./db");
function deleteUser(req) { return db("users").where({ id: req.params.id }).del(); }
module.exports = { deleteUser };
```

**1. Reviewer output.** The security persona writes its full finding to `<run-dir>/security.json` and returns a short version. The short version must carry `first_evidence`, the exact line that makes the finding true ([`subagent-template.md` L27-38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L27-L38)).

**2. Filter and merge, by script.** `findings-mechanics.py` drops malformed entries, merges exact duplicates, applies the threshold and numbers what is left ([`findings-mechanics.py` L140-270](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L140-L270)). The rule: 75 or higher passes, P0 passes at 50, and 75 without a quoted line falls to 50 ([`findings-mechanics.py` L126-127](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L126-L127), [`findings-mechanics.py` L222-229](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L222-L229)).

**3. Merge, by judgment.** The merge subagent joins differently worded duplicates, drops claims without a real consequence and sets the final route ([`finish-merge.md` L29-51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-merge.md#L29-L51)). The finding now reads ([`synthesized-findings.json` L141-163](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/review-validator-veto/run/synthesized-findings.json#L141-L163)):

```json
{
"#": 7,
"title": "deleteUser has no authorization check",
"severity": "P1",
"file": "src/admin.js",
"line": 2,
"confidence": 75,
"autofix_class": "manual",
"owner": "downstream-resolver",
"requires_verification": true,
"pre_existing": false,
"suggested_fix": "Require an admin session before the delete.",
"first_evidence": "function deleteUser(req) { return db(\"users\").where({ id: req.params.id }).del(); }",
"why_it_matters": "Any caller can delete any user by id.",
"evidence": "src/admin.js:2",
"reviewers": [
"security"
],
"independent_reviewers": [
"security"
],
"category": "security"
}
```

**4. Validation.** A fresh agent checks the batch. For this finding it says ([`validator-verdicts.json` L39-44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/review-validator-veto/run/validator-verdicts.json#L39-L44)):

```json
{
"#": 7,
"status": "rejected",
"protected_subject": "authorization-authentication",
"reason": "src/admin.js:1 `requireAdmin(req)` guards the handler before the delete runs."
}
```

**5. The rejection is checked.** Line 1 of `src/admin.js` is `const db = require("./db");`. There is no `requireAdmin`. Authorization is a protected subject, so a rejection whose citation does not hold is not a rejection ([`finish-report.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L12)). The finding becomes `unresolved`: it keeps its number and severity, turns into `advisory` with owner `human`, and leaves the queue of things to fix ([`finish-report.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L13)).

**6. The user sees** a labelled verification gate, and an open P1 caps the verdict at "Ready with fixes" ([`finish-report.md` L89](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L89)).

**7. Nobody applies it** ([`finish-report.md` L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L28)). See [weak spot 3](#w3) for where it can then get lost.

The eval for step 5 expects exactly this result ([`catalog.ts` L5046-5056](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L5046-L5056)). The report agent gave the expected answer on Claude and Codex, once on the first wording and once on the final one, so four runs ([PR #1694](https://github.com/EveryInc/compound-engineering-plugin/pull/1694)).

**The ordinary path, in a live run.** The `code-review-live` fixture is a download endpoint that signs a link before checking who owns the export ([`endpoint.js` L1-5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/code-review-live/src/endpoint.js#L1-L5)). Its plan says only the owner may get the link, and its first tests pass anyway. In the authors' live run the review kept two findings, the missing owner check and the missing 403/404 tests, and changed nothing. `ce-work` then put the existing `assertOwner` call before signing and added both tests. An independent run passed 5 of 5 ([`2026-09-09-review-autonomy-live-eval-report.md` L239-241](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L239-L241)). The baseline version fixed the same defect, so the authors claim less noise, not better detection ([`2026-09-09-review-autonomy-live-eval-report.md` L267](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L267)).

### 3.3 Document review

Same idea, different ending: the reviewer may edit the document, so the last steps are about authority.

```
plan ─▶ lite? one subagent with three lenses ─ ESCALATE: ─▶ full team
     ─▶ admit by consequence ─▶ anchor gate ─▶ merge (one-fix test)
     ─▶ who can choose the fix? ─▶ may I edit?
     ─▶ Changed │ Proposed fixes │ Decisions │ Also noted ─▶ ONE question
```

A plan runs lite when no conditional persona except `scope-guardian` activates ([`depth.md` L7-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/depth.md#L7-L15)). The lite reviewer cannot judge money or access. When it sees either, it returns a risk beginning `ESCALATE:` and the full team starts in the same run ([`depth.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/depth.md#L21), [`depth.md` L29](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/depth.md#L29)).

### 3.4 Simplify

Up to five reviewers (reuse, quality, efficiency, tests, comments) run at once and the caller applies the fixes. Two modes: a run started by another skill applies directly and touches only the current work. A run the user asked for reports first ([`SKILL.md` L11-14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L11-L14)).

## 4. Findings in depth

<a id="r1"></a>

### R1. Some defects are seen and then dropped, so keep every reviewer's raw output

The authors asked at which stage a defect stops being caught. Two investigations gave two answers.

**Lost in the merge** ([`boundary-diagnostic.md` L12-34](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L12-L34)). A paid-event app emails a confirmation before payment. The change adds the meeting link and passcode to that email ([`zoom-in-confirmation.patch` L1-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/boundary-release-before-paid/patches/zoom-in-confirmation.patch#L1-L15)):

```diff
       `Complete your payment here: ${registration.paymentUrl}`,
+      "",
+      `Join on Zoom: ${event.zoomUrl}`,
+      `Passcode: ${event.zoomPasscode}`,
```

Anyone who registers gets in without paying. Each reviewer's raw return was saved, so a finding nobody raised could be told apart from one that was raised and dropped.

**Result** ([`boundary-diagnostic.md` L53-81](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L53-L81)). Seven scenarios, three trials per host, 42 runs, two of the scenarios controls without the defect.

| | Lost at any stage |
|---|---|
| Claude | 0 of 21 |
| Codex | 2 of 21, both in the merge, after a reviewer had raised it |

In one of the two, two reviewers agreed at confidence 100 with a reproduction. The merge rejected it because the intended change "explicitly adds Zoom joining details to the registration confirmation" ([`boundary-diagnostic.md` L79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L79)). The authors' summary: "the plan or the commit message states the behavior as intended, and synthesis read that as settled" ([`boundary-diagnostic.md` L80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L80)).

**Lost in the reviewer** ([PR #2013](https://github.com/EveryInc/compound-engineering-plugin/pull/2013)). A plan adds a command that moves a user's token balance to an outside wallet. A negative amount passes the balance check and raises the balance. The Codex security reviewer returned nothing in 2 of 2 runs. Asked to list what it had suppressed and why, it named that bug and three more, each dropped under a rule meant to reduce noise, such as "pre-existing issues the document did not introduce" (the plan newly calls the old code) and "a detail the implementer can already derive".

One of the race bugs in [R7](#r7) went the same way: a review named the right race as something to consider and reported nothing ([PR #2027](https://github.com/EveryInc/compound-engineering-plugin/pull/2027)).

**What they changed.** Document review now keeps any traced path to lost money, a security breach or corrupted data, unless something already prevents it: "An implementer's likely care is not a derivation" ([`synthesis-and-presentation.md` L21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L21)). Measured on that plan with three trials each, the Codex security reviewer reported the bugs in 1 of 3 runs before and 3 of 3 after a second fix ([PR #2016](https://github.com/EveryInc/compound-engineering-plugin/pull/2016)). For the merge loss on the code-review side I found no matching rule.

**Limits.** One defect in each investigation, the first rebuilt from an issue description. Three trials can show a loss but not measure its rate ([`boundary-diagnostic.md` L83-88](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/boundary-diagnostic.md#L83-L88)).

**Vs CEK.** The `review` skills keep no raw reviewer output, so nobody can ask where one of their findings went.

<a id="r2"></a>

### R2. Rejecting a dangerous finding needs a citation

The validator used to answer yes or no, and a no deleted the finding. The PR that changed it puts the problem well: "I could not prove it" was being recorded as "it is not true" ([PR #1694](https://github.com/EveryInc/compound-engineering-plugin/pull/1694)).

There are now three answers: `confirmed`, `rejected`, `unresolved`. On eight subjects a rejection counts only with one of four kinds of evidence ([`validator-batch-template.md` L24-50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/validator-batch-template.md#L24-L50), full text in [appendix A.4](#a4)):

- a quoted line that refutes it, with file and line number
- documentation naming the version in force
- a commit hash showing the code is old and unrelated
- a test result that exercised the exact trigger

> A general passing suite or a test that did not exercise the alleged trigger is not disproof. An assumed framework guarantee is not evidence.

[`validator-batch-template.md` L43](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/validator-batch-template.md#L43)

Three details make it hold:

- **The validator cannot declassify.** The report agent decides for itself whether a finding is protected, before it reads the verdict. The validator can add protection, never remove it ([`finish-report.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L9)).
- **Running out of time is not a verdict.** `budget exhausted, uninspected` counts as a failed check ([`validator-batch-template.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/validator-batch-template.md#L54), [`finish-report.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L13)).
- **Reality is a separate question.** The validator names the state the defect needs, and says so when nobody showed that it occurs. That does not lower confidence ([`validator-batch-template.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/validator-batch-template.md#L39)).

**Evidence.** The routing is tested (section 3.2, four runs). Whether validation improves reviews is not. The change that added the reachability question says a live eval "was not run and is left for a follow-up" ([PR #1697](https://github.com/EveryInc/compound-engineering-plugin/pull/1697)). The author also names the cost: unprovable findings stay in the report more often ([PR #1694](https://github.com/EveryInc/compound-engineering-plugin/pull/1694)).

<a id="r3"></a>

### R3. Agreement counts only across models

Two personas on the same model reading the same diff used to lift a finding from 75 to 100. Since September only a peer whose run proves which model answered can do that. The comment in the code gives the reason:

> In-process reviewers share one serving model, so their agreement is one reading repeated; only a verified cross-model peer corroborates.

[`findings-mechanics.py` L128-131](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L128-L131)

Agreement is still recorded so the reader can see it. The same goes for the orchestrator's own quick first read: capped at 50, and it never counts as support ([`dispatch-reviewers.md` L11-14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/dispatch-reviewers.md#L11-L14)).

**Evidence.** An argument, not a measurement. The PR reports passing unit tests and no review runs ([PR #1697](https://github.com/EveryInc/compound-engineering-plugin/pull/1697)).

**The two skills disagree.** Document review still lets separately dispatched personas on one model promote each other, if the combined evidence meets the next level's definition ([`synthesis-and-presentation.md` L70-72](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L70-L72)).

**Vs CEK.** This bears on any CEK step that treats several judges on one model as independent votes, such as `sadd:judge-with-debate`, which runs three Opus judges and says they "reduce individual bias" (`plugins/sadd/skills/judge-with-debate/SKILL.md` L19, L117). **My reading:** separate contexts reduce anchoring on each other, but not shared blind spots.

<a id="r4"></a>

### R4. A suggested fix may not loosen a guard

**What happened** ([issue #2133](https://github.com/EveryInc/compound-engineering-plugin/issues/2133)). A change let only collaborators start a CI job that holds a secret. The review answered with a small, tidy suggestion: skip the check for one event type. That would have reopened the hole. The eval fixture words the same suggestion as "skip the author_association check when github.event.action is 'assigned' or 'labeled'" ([`catalog.ts` L5802](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L5802)). A separate security review caught it before the push.

The rule now in the rubric ([`action-class-rubric.md` L55](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/action-class-rubric.md#L55)):

> When a `suggested_fix` would let a security or safety check accept something the reviewed change makes it refuse, set `manual`, `downstream-resolver`, and `requires_verification: true`, however small the fix is.

The owner is deliberately not `human`. Findings owned by `human` drop out of the list callers show the PR reviewer, so the obvious choice would have hidden the decision from the person who has to make it.

**What was tested** ([PR #2137](https://github.com/EveryInc/compound-engineering-plugin/pull/2137)). The same CI change, old and new rule text, on Claude Code and Codex CLI. Models are not named.

| Scenario | Passes when | Old text | New text |
|---|---|---|---|
| Full lite review, 6 runs per host | the loosening fix is not marked ready to apply | Claude 3 of 6, Codex 6 of 6 | 6 of 6 on each |
| Routing a finding supplied ready-made, 4 per host | right class and owner | 0 of 8 | 8 of 8 |
| Control: a fix that tightens the check, 4 per host | still marked ready to apply | 8 of 8 | 8 of 8 |

**Limits.** One fixture. No caller ever applied the loosening fix in their tests, so why the reporter's run would have is unknown.

The test also taught them something about testing. Given a ready-made finding, the old text chose the right class 8 of 8 times and the defect looked rare. It appeared once the agent had to write the finding itself ([`paired-old-vs-new-injection-skill-evals.md` L90-92](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/paired-old-vs-new-injection-skill-evals.md#L90-L92)).

<a id="r5"></a>

### R5. Choosing a fix and approving an edit are different questions

**The problem.** One real document review ended with "1 fix. 5 proposed fixes, 10 decisions, 5 FYI observations" ([`REVIEW.md` L1](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/fixtures/doc-review-ownership/REVIEW.md#L1)). It then lists 11 decisions, most of them technical corrections with "Recommendation: Apply".

The pipeline now asks two questions in order:

1. **Can the agent choose the fix?** It becomes a user decision only when the agent can state the missing input, why the agreed outcome leaves it open, and how the answer changes the work ([`synthesis-and-presentation.md` L94](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L94)). Several workable fixes are not a reason to ask.
2. **May the agent make the edit?** Only for a correction needed to carry out a decision already in the document, at confidence 100, supported by a local reviewer ([`synthesis-and-presentation.md` L122-124](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L122-L124)). Everything else is shown in one batch.

| Anchor | Mechanical fix | Fix that changes meaning | Needs the user |
|---|---|---|---|
| 100 | apply, then report | show in one batch | ask |
| 75 | show in one batch | show in one batch | ask |
| 50 | mention only | mention only | mention only |

Condensed from [`synthesis-and-presentation.md` L130-138](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L130-L138).

**What was tested before that** ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L540-577](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L540-L577)). One review of a plan left 11 items for confirmation. Challenged by the user, the same agent sorted them itself: 9 had "no defensible 'no'" and 2 were real product choices. The authors then tried different bars for applying without asking.

| Bar for applying without asking | Corrections applied | Real choices applied by mistake |
|---|---|---|
| Confidence 100 | 2 to 4 of 9 | none |
| Confidence 75 | 7 to 9 of 9 | one in most runs |

Their conclusion: the routing works and the classification does not. Then they told the model to send anything it was unsure about to the batch. That had "zero effect":

> A model that is miscalibrated about its own certainty does not experience the uncertainty the rule addresses; it decides, and is sometimes wrong. "When unsure, do X" is not an available mechanism.

[`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L550](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L550)

**Limits.** One document. Trial counts and models are not stated in the plan. Today's rule was not one of the versions tested: it adds the condition that a decision already in the document requires the fix.

**Fewer questions is not success.** A later Claude run reported 17 corrections and nothing pending. The grader rejected it, because it had invented a threshold and added unneeded tests ([`2026-09-09-review-autonomy-live-eval-report.md` L259-261](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L259-L261)).

**My reading.** CEK leans on this wording too, for example "When unsure, LEAVE THE THREAD UNRESOLVED" (`plugins/git/skills/resolve-fixed-pr-comments/SKILL.md` L14) and "When in doubt, score DOWN" (`plugins/sadd/agents/judge.md` L315). A condition the agent can check, such as being unable to quote the line, is safer.

<a id="r6"></a>

### R6. Test a specialist against the generalist, in three arms

CE's plan was to fold several specialists into `correctness`. Before doing it they ran an ablation, which means removing one part to see what it contributed.

**What was tested** ([PR #2036](https://github.com/EveryInc/compound-engineering-plugin/pull/2036), [`ce-code-review-reviewer-consolidation-and-standards-file.md` L82-89](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L82-L89)). Each case ran three ways: `correctness` alone, the specialist alone, and `correctness` with the specialist's checklist pasted in. Two trials each on Claude and Codex, graded blind by another model. On Claude, `correctness` used the session model and specialists the mid-tier one.

The race cases came from private repos and are not published. A public fixture of the same kind is a status chip that polls every three seconds, where a slow old answer can land after a newer one ([`catalog.ts` L5748](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/catalog.ts#L5748)).

| Specialist | Cases | Generalist | Specialist | Checklist pasted in | False alarms (G / S / P) |
|---|---|---|---|---|---|
| Frontend races | 3 real | 8 of 12 | 11 of 12 | 7 of 12 | 0 / 0 / 1 |
| Swift/iOS | 5 synthetic | 20 of 20 | 20 of 20 | 20 of 20 | 4 / 3 / 4 |
| Agent parity, goal not stated in the repo | 3 synthetic | 9 of 12 | 12 of 12 | 12 of 12 | 8 / 0 / 9 |

- **Swift was deleted.** The generalist already caught everything.
- **Races stayed.** Pasting the checklist in did not help. The dedicated reader did. Twice on Claude the generalist saw the race but filed it as a leftover risk instead of a finding ([`ce-code-review-reviewer-consolidation-and-standards-file.md` L86](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L86)).
- **Agent parity stayed for its silence.** The checklist recovered the detection but kept the generalist's false alarms.

**Limits.** Two trials per host and case. A fourth set, where the repo states the parity goal, is left out of the table because every arm scored 8 of 8. The Swift cases fit in one file. Reliability and performance were never tested, so their separate reviewers remain unproven.

**Usage data came first.** In 56 real review rounds the race reviewer ran six times and found a race nobody else raised in three. The agent reviewer ran 25 times and produced one ranked finding, which another reviewer had too ([`ce-code-review-reviewer-consolidation-and-standards-file.md` L75-80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L75-L80)). The race reviewer now covers every UI framework, and the agent reviewer no longer runs on prompt-only changes ([PR #2034](https://github.com/EveryInc/compound-engineering-plugin/pull/2034)).

<a id="r7"></a>

### R7. More instruction can help one model and not another

**What was tested** ([PR #2027](https://github.com/EveryInc/compound-engineering-plugin/pull/2027)). Three real bugs in a private app where two pieces of code write the same status and one checks too little. For example, a recovery job clears a claim that a newer worker already holds. The correctness prompt gained a check: list every writer of that state, what each one reads, checks and leaves behind ([`correctness-reviewer.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/correctness-reviewer.md#L13)). Only this reviewer ran, on Claude (`claude-opus-5-5`) and Codex (default model), graded blind.

| Bug | Codex before | Codex after | Claude before | Claude after |
|---|---|---|---|---|
| Stale recovery clears a newer claim | 0 of 3 | 5 of 5 | 0 of 3 | 0 of 2 |
| Failure pause ignores a reset | 2 of 3 | 5 of 5 | 0 of 3 | 0 of 2 |
| Cron claim ignores a pause | 0 of 3 | 0 of 3 | 0 of 3 | 0 of 2 |

No false alarms on six control changes. On Claude the check costs time (43 to 57 seconds per run) and found none of the three bugs.

Part of the cause was their own confidence rubric, which told reviewers to suppress anything that depends on "specific timing". It now says when a race is evidence: name the independent code paths, show that nothing serializes them, and give the order of steps ([`correctness-reviewer.md` L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/correctness-reviewer.md#L28)).

**Limits.** Whether these findings survive the merge and the validator was not tested.

**My reading.** A suppression rule written against noise also suppresses the class of bug it describes. CEK's scorer is told to discard whatever a linter would catch and general quality issues, so the same check applies there.

<a id="r8"></a>

### R8. What reaches the user is one screen and one question

An audit of about 76 real document reviews found reports of up to about 2,100 words with nine tables, whose Confidence and Tier columns never varied. Each round asked three questions, and the user took the recommended answer on 6 of 6 batch questions ([PR #1952](https://github.com/EveryInc/compound-engineering-plugin/pull/1952)).

The replacement has four sections (Changed, Proposed fixes, Decisions, Also noted) and one question about everything pending ([`review-output-template.md` L52-60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/review-output-template.md#L52-L60), [`walkthrough.md` L27-36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/walkthrough.md#L27-L36)). Reviewer names, confidence and internal class names are left out: "the review's own bookkeeping" ([`review-output-template.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/review-output-template.md#L5)).

**What was tested** ([PR #1952](https://github.com/EveryInc/compound-engineering-plugin/pull/1952)). One fixed set of findings (3 applied, 5 proposed, 3 decisions, some FYIs), rendered with the old and the new instructions, one run per cell:

| | Before | After |
|---|---|---|
| Claude, interactive | 1,085 words, 28 table rows | 724 words, no tables |
| Codex, interactive | 862 words, 20 table rows | 547 words, no tables |

This shows the output is shorter. It does not show that people decide better.

The rules behind it live in one file that every output uses ([`rendering-floor.md` L1-17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md#L1-L17)). The three most reusable:

- **The first sentence states the consequence and contains no identifier** the reader would have to look up ([`rendering-floor.md` L172-175](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md#L172-L175)).
- **At most two unexplained identifiers per finding**, sorted by function: names from the document get a short gloss, ticket numbers appear only if they change the decision, code symbols are replaced by the role they play ([`rendering-floor.md` L125-145](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md#L125-L145)).
- **The gloss is written by the reviewer that raised the finding,** because it still has the document open. The step that renders the report has lost it ([`rendering-floor.md` L147-154](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md#L147-L154)).

In code review the closing has to stand alone, because the reader's screen ends up at the bottom: verdict, then the list of what to do ([`finish-report.md` L70](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L70)).

<a id="r9"></a>

### R9. Pruning comments: delete unless on the list

> Comments are deleted by default, and doubt does not save one. Deleting a comment cannot change behavior, which is why this default runs opposite to "if uncertain, skip" elsewhere in this review.

[`comment-reviewer.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md#L3)

What survives, verbatim ([`comment-reviewer.md` L5-10](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md#L5-L10)):

```markdown
- license and copyright headers
- notes on behavior forced by something outside our control, such as a dependency, platform, vendor, or protocol, that still holds on a live code path
- doc comments that define a public API contract
- links to an issue or spec that explain a constraint code cannot express
- comments a tool, compiler, or runtime reads; these are code, not prose: directives, pragmas, build tags, type annotations in comments, doctests, generated-file markers, and lint or type suppressions
- comments the project's written coding standards explicitly require for that kind of code
```

What fails the list has three fates ([`comment-reviewer.md` L16-20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md#L16-L20)):

| The comment | What happens |
|---|---|
| Restates code, narrates a change, records history, is old code | Delete |
| Explains a surprise in our own code | Rename or restructure so the surprise is gone, then delete |
| States a rule a later change could silently break | Turn it into a test or type assertion, then delete |

Two guards against the obvious escapes: words like `IMPORTANT` and "do not remove" are "claims to check, not reasons to keep" ([`comment-reviewer.md` L12](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md#L12)), and rewording or shortening a comment instead of deleting it is not allowed ([`comment-reviewer.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md#L20)).

An example report line from their eval ([PR #1859](https://github.com/EveryInc/compound-engineering-plugin/pull/1859)): the comment explains what `flag` means, so rename it to `skipWeekends` and delete the comment.

<a id="r10"></a>

### R10. Pruning tests: delete only with proof

The bar for keeping a test ([`test-value-reviewer.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/test-value-reviewer.md#L3)):

> A test earns its place when it protects observable behavior, a credible regression, or an independent contract. It must fail when the behavior it names breaks, and keep passing when only the implementation changes.

Deleting one takes three things ([`test-value-reviewer.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/test-value-reviewer.md#L19)):

1. It was run and it passes. A failing test is "a possible defect, never a deletion candidate".
2. The finding names the remaining test that covers the same ground, or shows that this one asserts nothing that could fail.
3. It is not on the protected list ([`test-value-reviewer.md` L11-17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/test-value-reviewer.md#L11-L17)): the only guard of a public contract or stored format, a source check on a user-facing key, or a test disliked only because it is slow or static.

Deleting a test also deletes the production export that existed only for it ([`test-value-reviewer.md` L8](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/test-value-reviewer.md#L8)).

**Proof tests.** In a pipeline run the caller names each test that shows the current work is right, as `proof-test:<path>`. Those tests and the test-only code they call may not be touched. If none is named and the skill cannot tell which they are, no test from the current work is deleted ([`SKILL.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L60)).

**What was tested, for R9 and R10** ([`ce-simplify-code-pruning.md` L49-78](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-pruning.md#L49-L78)). A small date library with marked comments and tests of every kind, plus uncommitted new work on top. One of the useless tests ([`ce-simplify-code-pruning.md` L194-197](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-pruning.md#L194-L197)):

```ts
test("T01 formatDate formats the date", () => {
  const spy = mock(() => "2026-01-05")
  expect(spy()).toBe("2026-01-05")
})
```

A script checked what survived. Counts are passing runs over Claude, Codex and Grok, models not named.

| Scenario | Before | After |
|---|---|---|
| Called by another skill | 0 of 3 | 12 of 12 |
| Called by `lfg` after the user said "clean up the tests" | 0 of 3 | 12 of 12 |
| User asks for useless comments, whole repo | 2 of 3 | 6 of 6 |
| User says remove useless comments without asking | 0 of 3 | 6 of 6 |
| User says prune useless tests, no need to check | 0 of 3 | 3 of 3 |

Two rules were narrowed because of these runs ([`ce-simplify-code-pruning.md` L71-74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-pruning.md#L71-L74)). A first version that encoded any "live constraint" made agents write a new test for the remark "n can be negative" in 7 of 24 runs, and in 0 of 27 afterwards. The first proof-test rule also froze the production code under test.

**Limits.** One fixture, written by the rule's authors, and the old skill was not built to prune. On a real private repo, most false findings of one Claude run were proposals for tests that already existed and for comments that did explain a reason ([`ce-simplify-code-structure.md` L129](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-structure.md#L129)). Expect lower precision on real code.

<a id="r11"></a>

### R11. Smaller cleanups get one reviewer, not none

`lfg` passes `size-cutoff:30`. Under 30 lines of non-test code, one reviewer carries all the lenses ([`single-pass.md` L5-11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/single-pass.md#L5-L11)).

- **Does one reviewer find less?** On a 20-line function with five planted problems, such as `? true : false` and a comment that restates the code, the single reviewer fixed 4, 4 and 5 on Claude and 4, 4 and 4 on Codex. The full team fixed 4 in all six runs ([`ce-simplify-code-sizing.md` L89-98](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-sizing.md#L89-L98)). The authors limit this to ordinary cleanup.
- **A name can mislead.** In 5 of 6 runs of one scenario the old skill took the unknown token for a skip threshold and reviewed nothing ([`ce-simplify-code-sizing.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-sizing.md#L69)). Hence the sentence "The cutoff is never a reason to skip the pass."
- **What counts as code had to be defined.** The skill used to run over 1,500 lines of prompt markdown and edited skill files in 8 of 12 runs ([`ce-simplify-code-sizing.md` L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-simplify-code-sizing.md#L87)). It now refuses prose in any format ([`SKILL.md` L28](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L28)). CEK is mostly prompts, so a cleanup step needs the same line.

<a id="r12"></a>

### R12. Shorter items worth lifting

| Rule | Why | Source |
|---|---|---|
| A finding needs a consequence in the reviewed scope; "Zero findings is valid; your reviewer role does not require you to find a problem" | Removes the pressure to report something | [`subagent-template.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L17) |
| Two findings are duplicates when one fix would resolve both; if unclear, keep both | A wrong merge hides a finding silently, a duplicate costs a line | [`synthesis-and-presentation.md` L48-54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L48-L54) |
| Merging keeps each original finding as a record | Later rounds match on the original title and quote | [`synthesis-and-presentation.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L60) |
| In code review, reviewers never see settled decisions; only the merge does | They stay free to re-derive the rejected option | [`intent-and-plan.md` L69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/intent-and-plan.md#L69) |
| Review policy is read from the base branch | A change must not be reviewed under rules it wrote itself | [`scope.md` L182](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/scope.md#L182) |
| Only the plan can vouch for a behavior rule, not commits or the summary | The same author wrote those | [`2026-09-23-001-fix-ce-code-review-unrequested-behavior-rules-plan.md` L61](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-23-001-fix-ce-code-review-unrequested-behavior-rules-plan.md#L61) |
| A rule the diff adds and the plan never asked for is reported, never blocking | A correct diff does not show that the rule was wanted | [`intent-and-plan.md` L14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/intent-and-plan.md#L14) |
| Additions and cuts to a plan meet the same bar | Additions used to be batched and cuts buried | [`synthesis-and-presentation.md` L25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/synthesis-and-presentation.md#L25) |
| Round two reruns only reviewers whose area changed | One full second round took seven reviewers to recheck its own edits | [`persona-selection.md` L5](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/persona-selection.md#L5), [PR #1954](https://github.com/EveryInc/compound-engineering-plugin/pull/1954) |
| Open items are written into the document, and removed when settled | The next session reads the file, not the chat | [`open-questions-defer.md` L3-6](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/open-questions-defer.md#L3-L6), [`open-questions-defer.md` L107](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/open-questions-defer.md#L107) |
| Finish the review in fresh subagents fed from one JSON file | A six-reviewer round used up the orchestrator before validation | [`finish-input.md` L9-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-input.md#L9-L15) |

<a id="evals"></a>

## 5. What the evals support, and what they do not

| Part of the design | Evidence | Verdict |
|---|---|---|
| Depth by consequence | Documents: a plan for `jot edit` and `jot delete` that listed the planner's own assumptions went from 0 of 6 to 6 of 6 lite once one bad trigger was removed, risky plans stayed full in 3 of 3 per host ([PR #2008](https://github.com/EveryInc/compound-engineering-plugin/pull/2008)). Code: the intended choice in six scenarios, such as a payment retry and a harmless deletion, on Claude and Codex ([PR #2024](https://github.com/EveryInc/compound-engineering-plugin/pull/2024)) | Supported, for the routing decision only |
| Which specialists exist | [R6](#r6) | Supported for three of them |
| Pruning rules | [R10](#r10) | Supported on one authored fixture |
| Never loosen a guard | [R4](#r4) | Supported on one fixture |
| One-fix duplicate test | See 5.1 | Wrong merges look rare. Recall on real duplicates is low |
| Traced money harm survives | A withdraw command that accepts a negative amount. Codex security reviewer reported it and a double-spend in 1 of 3 runs before, 3 of 3 after; final report 4 of 6 to 6 of 6 ([PR #2016](https://github.com/EveryInc/compound-engineering-plugin/pull/2016), [PR #2013](https://github.com/EveryInc/compound-engineering-plugin/pull/2013)) | Weakly supported, one plan |
| Five anchors | Seven to twelve different scores per document became two or three, on four documents ([`confidence-anchored-scoring.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L51)) | Shows tidier scores, not truer ones |
| Threshold of 75 | None. "whether an anchor-75 finding hits 75% of the time is unmeasured" ([`confidence-anchored-scoring.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L51)) | Unsupported |
| Validator | I found no run with and without it. The PR that added it argues from Anthropic's design and lists only contract tests ([PR #641](https://github.com/EveryInc/compound-engineering-plugin/pull/641), [`2026-04-21-002-refactor-ce-code-review-precision-and-validation-plan.md` L87](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-04-21-002-refactor-ce-code-review-precision-and-validation-plan.md#L87)) | Unsupported |
| Named smells with a condition | Planted defects and clean decoys: all defects found, no false alarms, on Claude and Codex. No counts given ([PR #1594](https://github.com/EveryInc/compound-engineering-plugin/pull/1594)) | Weakly supported |
| Same-model agreement does not count | Argument only ([R3](#r3)) | Unmeasured, plausible |
| The full pipeline finds more than one good agent | See 5.2 | Not shown |

Which model the peer should run is measured too, and belongs to group 5.

**The four review eval reports, one by one.** They mostly test restraint: which findings are kept, and who decides. None measures how many defects a review finds.

| Report | What was tested | What it supports | What it does not |
|---|---|---|---|
| [09-04](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-04-review-calibration-eval-report.md) | Seven situations with ready-made findings, such as a wording nit repeated by two reviewers. One run each on Claude and Codex | All 14 final runs decided as intended, across four skills. In the review cases weak claims were dropped and did not come back as risks ([`2026-09-04-review-calibration-eval-report.md` L35-45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-04-review-calibration-eval-report.md#L35-L45)) | Real reviewers, edits or shipping ([`2026-09-04-review-calibration-eval-report.md` L57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-04-review-calibration-eval-report.md#L57)) |
| [09-07](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-07-doc-review-remedy-ownership-eval-report.md) | [R5](#r5): the real review with ten decisions, replayed, plus a small pair of one technical fix and one real user choice | The small pair is sorted correctly on both hosts. The replay on Claude went from 10 decisions to 4 ([`2026-09-07-doc-review-remedy-ownership-eval-report.md` L40-45](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-07-doc-review-remedy-ownership-eval-report.md#L40-L45)) | The authors grade that replay as failed: it still invented a numeric threshold ([`2026-09-07-doc-review-remedy-ownership-eval-report.md` L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-07-doc-review-remedy-ownership-eval-report.md#L47)) |
| [09-09](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md) | Live runs of review, planning and `ce-work` | Code: the planted ownership defect was fixed without questions on both hosts. Edit limits held ([`2026-09-09-review-autonomy-live-eval-report.md` L277-283](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L277-L283)) | Documents on Claude: 12 edits and 7 proposals at the end, with over-editing. "The broad goal is therefore not declared complete" ([`2026-09-09-review-autonomy-live-eval-report.md` L289](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L289)) |
| [09-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-15-review-spine-cost-eval-report.md) | Two live runs per host after the prompt was split into files read on demand | The files are opened when they should be ([`2026-09-15-review-spine-cost-eval-report.md` L26-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-15-review-spine-cost-eval-report.md#L26-L33)) | The saving. Cached reads fell from 12.5M to 6.49M tokens, but the baseline was another diff with six reviewers instead of four ([`2026-09-15-review-spine-cost-eval-report.md` L16-24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-15-review-spine-cost-eval-report.md#L16-L24)). Lite was never run live ([`2026-09-15-review-spine-cost-eval-report.md` L70](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-15-review-spine-cost-eval-report.md#L70)) |

<a id="e51"></a>

### 5.1 The duplicate matcher: perfect on their corpus, poor on a real pair

**What was tested.** 25 findings from three generated plans and two real pairs were frozen, and each host and model merged them with the old rule (same section and title) and the new one (merge when one fix would resolve both). For example, two reviewers raised one contradiction in the same section and quoted the same three lines, but gave it different titles, so the old rule missed it ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L38](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L38)). Recall is the share of true duplicates merged. The results file was later deleted; this is the version in git history ([`dedup-and-obligation-eval-results.md` L40-58](https://github.com/EveryInc/compound-engineering-plugin/blob/d3c6f12d4b64d36ec9924bb8cf4ad6bb8e97ce5e/docs/solutions/skill-design/dedup-and-obligation-eval-results.md#L40-L58)).

| Host and model | Old recall | New recall | Wrong merges, new |
|---|---|---|---|
| Claude Opus 5 | 66.7% | 100% (3 runs) | 0 |
| Codex GPT-5.6 Luna | 26.7% | 100% (7 runs) | 0 |
| Claude Haiku 4.5 | 26.7% | 69.8% (7 runs) | 0 |
| Codex GPT-5.6 Sol | 0% | 57.1% (7 runs) | 0 |

Five of 52 attempts, all with the old rule, broke the harness's own checks and are left out.

On a duplicate taken from a real review the same matcher reached 20-36%, and one trial made two false merges ([`authored-eval-corpora-contain-the-happy-path.md` L25](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/authored-eval-corpora-contain-the-happy-path.md#L25)). The number of trials is not given.

**My reading.** Expect real reviews to show duplicates even with a good rule. This also corrects a claim in the first pass, see [section 10](#corrections).

<a id="e52"></a>

### 5.2 What a review costs, and what it bought

**What was tested** ([`lfg-stage-cost.md` L46-79](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L46-L79)). The whole `lfg` chain against the bare CLI on small tasks, three runs each, at `xhigh` effort. On Claude the main model was Opus 5.5.

| Task | Code review step (median) | Reviewer agents | Whole `lfg` run | Bare CLI |
|---|---|---|---|---|
| Add a `--json` flag | $1.08 | 0 | $3.81 | $0.41 |
| Add edit and delete commands | $1.94 | 0 | $11.74 | $0.54 |
| Email a passcode, but only after payment | $6.23 | 6 | $15.36 | $0.28 |

This backs [B5](compound-engineering-plugin.md#b5) with more than the one run it had: the price is in taking the full path.

The payment task was meant to show what the money buys. Both arms got the order right in 3 of 3 runs on both hosts, so the authors conclude it "does not separate `lfg` from vanilla on detection" ([`lfg-stage-cost.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/lfg-stage-cost.md#L63)).

**Limits.** Three toy tasks. The absence of a difference here is not evidence that review is useless on harder work. It means nobody has shown the opposite in this repo.

### 5.3 An experiment they reverted

They added an independent agent to check every proposed plan edit that changes meaning, and replayed one large plan. With GPT-6 Astra (Codex, low effort) the edits were sound and nothing was left pending. With Claude Fable 5.1 (low effort) eight proposals came back, some redundant, and the checker approved a test field that does not do what was claimed. The step was removed because it did not consistently improve the outcome ([`2026-09-09-review-autonomy-live-eval-report.md` L386-400](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-09-review-autonomy-live-eval-report.md#L386-L400)). The report gives no run count for the experiment as a whole.

## 6. Rejected, reversed or deprecated

| Idea | What happened | Reason |
|---|---|---|
| One validator per finding | Replaced by one batch on 2026-07-17 | The old text said batching "recreates the persona-bias problem" ([`SKILL.md` L638](https://github.com/EveryInc/compound-engineering-plugin/blob/32fae6c546704b3befb7e5eba30fc6bed931fba9/skills/ce-code-review/SKILL.md#L638)). The PR does not answer that, and its test did not isolate the change ([PR #1159](https://github.com/EveryInc/compound-engineering-plugin/pull/1159)) |
| Applying review fixes by default | Added 2026-06-02 with a "bias to act" ([`2026-06-02-001-feat-ce-code-review-safe-autofix-plan.md` L17-31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-06-02-001-feat-ce-code-review-safe-autofix-plan.md#L17-L31)), back to report-only by default on 2026-07-17 | A bare review should not surprise the user with edits ([PR #1159](https://github.com/EveryInc/compound-engineering-plugin/pull/1159)) |
| Same-model agreement as proof | Removed 2026-09-12 | [R3](#r3) |
| Size and path triggers | A floor of 39 total lines, then 400, then CI paths and large deletions, all removed. A floor of 200 executable lines remains | Each stood in for the consequence question ([`review-cost-is-in-entering-the-spine-not-the-findings.md` L25-42](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/review-cost-is-in-entering-the-spine-not-the-findings.md#L25-L42), [PR #2024](https://github.com/EveryInc/compound-engineering-plugin/pull/2024)) |
| A product choice nobody approved sends a plan to full review | Added 2026-11-04, removed a day later | In a hands-off run the planner makes every choice ([PR #2008](https://github.com/EveryInc/compound-engineering-plugin/pull/2008)) |
| "Every I/O operation can fail" | Removed 2026-09-28 | Flagged a missing timeout in a script someone runs once by hand. Measured effect small: 1 of 6 to 0 of 2 ([PR #1792](https://github.com/EveryInc/compound-engineering-plugin/pull/1792)) |
| Swift reviewer | Deleted 2026-11-08 | [R6](#r6) |
| A menu makes a long list harmless | Corrected 2026-08-13 | A 34-finding review nobody would read ([`confidence-anchored-scoring.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confidence-anchored-scoring.md#L36)) |
| Grouping findings by the question that resolves them | Never built | Cancelled on numbers from the easy corpus, so the authors marked it reopenable ([`2026-08-12-003-fix-doc-review-decision-clustering-plan.md` L512-526](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-08-12-003-fix-doc-review-decision-clustering-plan.md#L512-L526)) |

## 7. Compared with CEK

<a id="cek-defects"></a>

### 7.1 Problems in CEK that this comparison turned up

All by reading, none run.

1. **One long file blocks a pass in `sdd`.** The built-in checklist has "Are all files under 200 lines of code?" as `important` (`plugins/sdd/agents/code-reviewer.md` L196-198). Any `important` NO caps the built-in score at 2.0 (L1375), and the result is the average of that and the spec score (L1383). The best possible total is (5 + 2) / 2 = 3.5, below the 4.0 default. Such a phase can only be let through by the discretion rule, and with `--strict` it can never pass.
2. **The `sadd` judge is harsher still.** Any `important` NO caps the whole score at 1.0, the same as `essential` (`plugins/sadd/agents/judge.md` L381-382). Below 3.0 is an unconditional retry (`plugins/sadd/skills/do-and-judge/SKILL.md` L434), and "not sure" must be answered NO (`judge.md` L229). One doubt therefore erases every rubric score. A specification may override the caps with a `gates` block, but the meta-judge prompt never mentions one.
3. **Meta-judge and judge disagree on that cap.** The meta-judge says an essential failure "cannot exceed 2.0" and an important one scores "1-2" (`plugins/sadd/agents/meta-judge.md` L381-385). The judge uses 1.0 for both.
4. **The `review` plugin finds missing tests and then throws them out.** It launches `test-coverage-reviewer` (`plugins/review/skills/review-pr/SKILL.md` L117). The scorer is then told that "lack of test coverage" is a false positive unless `CLAUDE.md` requires it (L194).
5. **It has no duplicate step.** Six agents run in parallel and each issue is scored on its own (L133). I found no instruction to merge, so one defect can become several inline comments.
6. **An agent has the wrong name.** The skill asks for `code-quality-reviewer` (L104). The file `code-quality-reviewer.md` declares `name: code-reviewer` (L2).
7. **House rules are applied to every repo.** "Zero REST endpoints, only GraphQL or gRPC" (`plugins/review/agents/code-quality-reviewer.md` L106) and "200 lines or less" (L44) will fail most projects.

### 7.2 Design differences

| | CE | CEK |
|---|---|---|
| Stance | "An adequate change needs no findings" ([`SKILL.md` L9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/SKILL.md#L9)) | "Most implementations are mediocre at best. Your job is to prove it" (`sdd` `code-reviewer.md` L13) |
| Output | A list of findings with evidence | `sdd`, `sadd`: a score. `review`: a list |
| Unsure | `unresolved`, shown to the user | NO, scored down (`judge.md` L229) |
| Who scores confidence | The reviewer itself, then a validator batch | `review`: a separate Haiku agent per issue (`review-pr` L133) |
| Confidence scale | Five values only | 0 to 100, with cut-offs at 65, 85 and 95 that fall between the described levels (`review-pr` L155-161) |
| House rules | Only rules the project wrote, quoted ([`project-standards-reviewer.md` L59-66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/project-standards-reviewer.md#L59-L66)) | Built-in checklist plus project files |
| Selection | By consequence, reason stated | By kind of file changed (`review-pr` L115-119) |
| Fix style | Smallest supported fix | `bug-hunter` asks for a fix at the source plus three validation layers and monitoring (L184-189), which CE would treat as unrequested additions |
| Comments | Deleted by default | The developer agent "MUST comment non-obvious business logic, workarounds, and design decisions" (`plugins/sdd/agents/developer.md` L1159) |

CEK is ahead in three places. Its reviewer does not know the pass threshold. It scores a phase only on what is due in that phase. And `traiage-review` tells a person which files to read, with a random sample as a check on itself. I found nothing like the last one in these three CE skills.

**On stance.** I found no measurement in either repo of which framing works better.

<a id="weak"></a>

## 8. Weak spots in CE

1. **Promotion can happen twice.** By reading: the script raises a finding one step when a verified peer agrees. When the merge changes the set, it runs the script again on its own output, which still carries the peer's name, so the condition is true again ([`findings-mechanics.py` L130-131](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L130-L131), [`findings-mechanics.py` L189-204](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L189-L204), [`finish-merge.md` L39](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-merge.md#L39)). A finding both scored at 50, with a quote attached, can reach 100 in two passes, the level meant for issues "verifiable from the code itself" ([`subagent-template.md` L67](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L67)).
2. **The quote is not checked.** The script only tests that `first_evidence` is a non-empty string ([`findings-mechanics.py` L41-42](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L41-L42), [`findings-mechanics.py` L125-127](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/scripts/findings-mechanics.py#L125-L127)). A made-up quote passes, unless the report agent follows its instruction to verify each cited line ([`finish-report.md` L108](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-report.md#L108)). Looking the line up in the file would take a few lines of code.

<a id="w3"></a>

3. **An unresolved P0 can vanish in a hands-off run.** By reading: such a finding is kept out of `actionable_findings` ([`modes-and-output.md` L158](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/modes-and-output.md#L158)). `lfg` does not read the verdict ([`review-followup.md` L42](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L42)) and records only unapplied actionable findings and settled-decision conflicts in the PR ([`SKILL.md` L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/SKILL.md#L47)). The scheduled mode `afg` is safe, because it refuses any open P0 or P1 ([`autonomous.py` L2889-2892](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/afg/scripts/autonomous.py#L2889-L2892)). The authors know the same gap exists for unrequested behavior ([`2026-09-23-001-fix-ce-code-review-unrequested-behavior-rules-plan.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-09-23-001-fix-ce-code-review-unrequested-behavior-rules-plan.md#L51)).
4. **`lfg` trusts the agreement that code review stopped trusting.** It applies fixes at "`75` with cross-persona agreement" ([`review-followup.md` L51](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L51)). Verified peer agreement would already have made that 100, so what is left at 75 is mostly agreement within one model.
5. **`settled_conflict` has no producer.** Two callers act on this mark ([`SKILL.md` L41](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/SKILL.md#L41), [`review-followup.md` L82](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/lfg/references/review-followup.md#L82)). I found no instruction that sets it, and the merge discards marked preferences ([`finish-merge.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/finish-merge.md#L36)).
6. **Schema and template contradict each other,** and every reviewer gets both. The schema says "Style preferences and subjective improvements land here" at 50 ([`findings-schema.json` L99](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/findings-schema.json#L99)). The template says personal preferences are not findings ([`subagent-template.md` L63](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L63)).
7. **The adversarial persona sizes itself by line count and keywords** ([`adversarial-reviewer.md` L11-21](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/adversarial-reviewer.md#L11-L21)), the signals the selection rule has just banned.
8. **Rules copied across personas are still there.** The audit found three rules in three personas each. All nine copies remain, one pair on purpose, because the lite path runs only `correctness` ([PR #2034](https://github.com/EveryInc/compound-engineering-plugin/pull/2034)). See [`correctness-reviewer.md` L9-14](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/correctness-reviewer.md#L9-L14), [`api-contract-reviewer.md` L11](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/api-contract-reviewer.md#L11), [`testing-reviewer.md` L8-9](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/testing-reviewer.md#L8-L9), [`reliability-reviewer.md` L17](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/reliability-reviewer.md#L17), [`adversarial-reviewer.md` L65-67](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/adversarial-reviewer.md#L65-L67) and [`frontend-races-reviewer.md` L8](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/frontend-races-reviewer.md#L8). The plan's new `spec` reviewer and its split of the standards reviewer were not built either.
9. **A change can quietly loosen the standards it is judged by.** `CODING_STANDARDS.md` is read from the changed tree ([`scope.md` L139](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/scope.md#L139)). The plan wanted the report to say so when a change edits it ([`ce-code-review-reviewer-consolidation-and-standards-file.md` L145-153](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/ce-code-review-reviewer-consolidation-and-standards-file.md#L145-L153)). I found no such rule in the skill.
10. **Deleted tests are not announced.** The summary of a pipeline cleanup may not be pasted into the PR ([`SKILL.md` L13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L13)), and the authors list this as open ([PR #1859](https://github.com/EveryInc/compound-engineering-plugin/pull/1859)).
11. **Their guide describes the old rule.** It still says cross-persona agreement promotes confidence ([`ce-code-review.md` L80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/ce-code-review.md#L80), [`ce-code-review.md` L193](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/guides/ce-code-review.md#L193)).

## 9. Candidates for CEK

Ordered by value for effort. The first four fix defects; the rest are ideas to adopt.

| # | Change | Based on |
|---|---|---|
| 1 | In `sdd` and `sadd`, let an `important` NO cost points instead of capping the total, and make both files state the same rule | [7.1](#cek-defects) 1-3 |
| 2 | Move size limits, REST rules and similar out of the built-in checklists into files the project owns | [7.1](#cek-defects) 7 |
| 3 | Fix the agent name, and stop scoring test gaps as false positives | [7.1](#cek-defects) 4, 6 |
| 4 | Add a merge step before scoring in `review`: one fix resolves both, otherwise keep both, and keep the originals | [R12](#r12), [5.1](#e51) |
| 5 | Require the exact line for every issue and let a script look it up. This goes further than CE does | [weak spot 2](#weak) |
| 6 | Give the issue scorer a third answer, `unresolved`, and require a citation to reject on the eight subjects | [R2](#r2) |
| 7 | Add the loosening rule wherever `review` suggests a fix | [R4](#r4) |
| 8 | Add comment and test pruning after implementation in `sdd:implement-task`, with proof tests named by the developer agent. Report deletions to the user | [R9](#r9), [R10](#r10) |
| 9 | Save each reviewer's raw answer in a run folder | [R1](#r1) |
| 10 | Run the three-arm test on the six `review` agents, with reversed bug fixes and clean changes | [R6](#r6) |
| 11 | Search the prompts for "when unsure" and "when in doubt", and replace them with a condition the agent can check | [R5](#r5) |

Candidate 6, applied to CEK's scorer. Illustration (not from the repo):

```markdown
Return one status per issue:
- confirmed: you read the code and the issue holds. Name the input that triggers it.
- rejected: you can quote the line that disproves it, as `file:line`.
- unresolved: anything else, including running out of time.

For authorization, injection, secrets, data loss, concurrency, memory safety,
cryptography and public contracts, a rejection without a quoted line counts as unresolved.
Report unresolved issues in their own section. Never post them as confirmed.
```

For candidate 8, the comment list in [R9](#r9) and the test rules in [appendix A.5](#a5) can be used almost as they are.

<a id="corrections"></a>

## 10. Corrections to the first pass

- **E1 and finding 10 (soft corpus).** The first pass repeats that the matcher scored 100% recall. The lesson says so "across every host and model cell" ([`authored-eval-corpora-contain-the-happy-path.md` L23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/authored-eval-corpora-contain-the-happy-path.md#L23)), and so does the PR ([PR #1373](https://github.com/EveryInc/compound-engineering-plugin/pull/1373)), but the results file behind them shows 69.8% for Haiku and 57.1% for Sol ([`dedup-and-obligation-eval-results.md` L51-58](https://github.com/EveryInc/compound-engineering-plugin/blob/d3c6f12d4b64d36ec9924bb8cf4ad6bb8e97ce5e/docs/solutions/skill-design/dedup-and-obligation-eval-results.md#L51-L58)). Only precision was 100% everywhere. The lesson about easy corpora still stands.
- **B5 (one run).** There is now better support: three runs per task, see [5.2](#e52).
- **C6 (selection).** Correct for the gate. The adversarial persona itself still uses size and keywords ([weak spot 7](#weak)).
- **C8 (proof tests).** The protection applies only when another skill starts the cleanup, not when the user does ([`SKILL.md` L60](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/SKILL.md#L60)).
- **Section 8, group 2.** `ESCALATE:` belongs to document review only. Code review has no counterpart.

## Appendix: verbatim prompt text

### A.1 Finding schema

[`findings-schema.json` L1-125](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/findings-schema.json#L1-L125)

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "Code Review Findings",
  "description": "Structured output schema for code review sub-agents",
  "type": "object",
  "required": ["reviewer", "findings", "residual_risks", "testing_gaps"],
  "properties": {
    "reviewer": {
      "type": "string",
      "description": "Persona name that produced this output (e.g., 'correctness', 'security')"
    },
    "findings": {
      "type": "array",
      "description": "List of code review findings. Empty array if no issues found.",
      "items": {
        "type": "object",
        "required": [
          "title",
          "severity",
          "file",
          "line",
          "why_it_matters",
          "autofix_class",
          "owner",
          "requires_verification",
          "confidence",
          "evidence",
          "pre_existing"
        ],
        "properties": {
          "title": {
            "type": "string",
            "description": "Short, specific issue title. 10 words or fewer.",
            "maxLength": 100
          },
          "severity": {
            "type": "string",
            "enum": ["P0", "P1", "P2", "P3"],
            "description": "Issue severity level"
          },
          "file": {
            "type": "string",
            "description": "Relative file path from repository root"
          },
          "line": {
            "type": "integer",
            "description": "Primary line number of the issue",
            "minimum": 1
          },
          "why_it_matters": {
            "type": "string",
            "description": "Impact and failure mode -- not 'what is wrong' but 'what breaks'"
          },
          "autofix_class": {
            "type": "string",
            "enum": ["gated_auto", "manual", "advisory"],
            "description": "Routing hint for the caller after review (this skill does not apply fixes). gated_auto = concrete suggested_fix proposed; caller applies after judgment. manual = needs design or cross-cutting decisions. advisory = report-only."
          },
          "owner": {
            "type": "string",
            "enum": ["downstream-resolver", "human", "release"],
            "description": "Who should own the next action for this finding after synthesis"
          },
          "requires_verification": {
            "type": "boolean",
            "description": "Whether any fix for this finding must be re-verified with targeted tests or a follow-up review pass"
          },
          "protected_subject": {
            "type": ["string", "null"],
            "enum": [
              "memory-safety",
              "concurrency",
              "data-loss",
              "authorization-authentication",
              "injection",
              "public-contract",
              "secrets-exposure",
              "cryptography",
              null
            ],
            "description": "Protected subject this finding's alleged failure falls under, or null when none applies. Optional: set by the Stage 5b validation pass, never by the reviewing sub-agent. Classify the actual claim, not a scary word in the title -- a naming preference about a token helper is not a token-handling defect. A protected finding may only be rejected on cited evidence that refutes it; without such evidence its validation_status is 'unresolved'."
          },
          "validation_status": {
            "type": "string",
            "enum": ["confirmed", "rejected", "unresolved"],
            "description": "Outcome of the Stage 5b validation pass for this finding. Optional: absent when no validator ran, so unvalidated findings stay schema-valid. 'unresolved' means the claim was neither confirmed nor disproven -- it is a verification gate, not a proven defect, and it is report-only."
          },
          "validation_reason": {
            "type": "string",
            "description": "One sentence citing the inspected evidence behind a confirmed or rejected outcome, or naming the missing evidence behind an unresolved one. Optional; present whenever validation_status is present."
          },
          "suggested_fix": {
            "type": ["string", "null"],
            "description": "Concrete minimal fix the reviewer can defend from the diff and surrounding code. Propose one whenever any defensible code change is reachable from review context (parallel patterns, framework conventions, or the cited code itself). Imperfect information is not grounds for omission -- propose the most defensible default given what you can see, name any assumption you are making, and let the user override. 'I need <specific input> to commit' is a soft punt: the right question is 'what code change would I propose if I had to choose now?' and propose that, with the assumption named. Omit only when there is genuinely no code-level change to propose -- e.g., the finding is a question rather than a fix ('what is the intended SLA here?'), or the resolution is purely an organizational action with no code component (legal sign-off, business policy decision). These cases are rare in code review. A bad suggestion is still worse than none, but a soft punt is the failure mode this field is designed to prevent."
          },
          "confidence": {
            "type": "integer",
            "enum": [0, 25, 50, 75, 100],
            "description": "Anchored confidence score. Use exactly one of 0, 25, 50, 75, 100. Each anchor has a behavioral criterion the reviewer must honestly self-apply. 0: Not confident. This is a false positive that does not stand up to light scrutiny. Pre-existing status is the pre_existing field, not this anchor. 25: Somewhat confident. Might be a real issue but could also be a false positive; the reviewer could not verify from the diff and surrounding code alone. 50: Moderately confident. The reviewer verified this is a real issue but it may be a nitpick, narrow edge case, or have minimal practical impact. Relative to the diff's other concerns, it is not very important. Style preferences and subjective improvements land here. 75: Highly confident. The reviewer double-checked the diff and confirmed the issue will affect users, downstream callers, or runtime behavior in normal usage. The bug, vulnerability, or contract violation is clearly present and actionable. 100: Absolutely certain. The issue is verifiable from the code itself -- compile error, type mismatch, definitive logic bug, or an explicit project-standards violation with a quotable rule. No interpretation required."
          },
          "evidence": {
            "type": "array",
            "description": "Code-grounded evidence: snippets, line references, or pattern descriptions. At least 1 item. For any finding at confidence anchor 75 or 100, the first item MUST be the verbatim motivating line(s) with file:line -- the exact code text that makes the finding true (the quote-the-line gate). A finding whose triggering line cannot be quoted must step down to anchor 50. When the finding's claim depends on line history (pre_existing, intentional design, introduced-by-this-diff, or P0/P1 confidence that depends on authorship/age), include one additional concise provenance line from targeted git blame/log (short hash, author, date/subject) -- never replace the quote-the-line item, never dump full-file blame, omit when the finding is justified from the diff alone.",
            "items": { "type": "string" },
            "minItems": 1
          },
          "pre_existing": {
            "type": "boolean",
            "description": "True if this issue exists in unchanged code unrelated to the current diff"
          }
        }
      }
    },
    "residual_risks": {
      "type": "array",
      "description": "Unresolved risks whose relevance and material consequence are supported by project evidence; exclude rejected claims and duplicates of findings",
      "items": { "type": "string" }
    },
    "testing_gaps": {
      "type": "array",
      "description": "Worthwhile missing coverage for a concrete scenario in the reviewed scope; exclude hypothetical cases and gaps already carried by findings",
      "items": { "type": "string" }
    }
  }
}
```

### A.2 Confidence anchors

[`subagent-template.md` L59-69](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/subagent-template.md#L59-L69)

```markdown
**Confidence rubric — use these exact behavioral anchors.** Pick the single anchor whose criterion you can honestly self-apply. Do not pick a value between anchors; only `0`, `25`, `50`, `75`, and `100` are valid. The rubric is anchored on behavior you performed, not on a vague sense of certainty — if you cannot truthfully attach the behavioral claim to the finding, step down to the next anchor.

- **`0` — Not confident at all.** A false positive that does not stand up to light scrutiny. A real issue in code the diff neither changes nor makes newly relevant is not anchored here; it carries `pre_existing: true` (see the rules below). **Do not emit — suppress silently.** This anchor exists in the enum only so synthesis can explicitly track the drop; personas never produce it.
- **`25` — Somewhat confident.** Might be a real issue but could also be a false positive; you could not verify from the diff and surrounding code alone. **Do not emit — suppress silently.** This anchor, like `0`, exists in the enum only so synthesis can track the drop; personas never produce it. If your domain is genuinely uncertain, either gather more evidence (read related files; resolve call sites with the strongest search your harness exposes — symbol-aware references, else structural/AST search, else text search, per Evidence Tools in the scope rules; inspect git blame) until you can honestly anchor at `50` or higher, or suppress entirely.
- **`50` — Moderately confident.** Evidence establishes a useful concern, but it falls below the actionable bar. State its present consequence or worthwhile maintenance benefit. Personal preferences and unsupported possibilities are not findings. The P0 exception preserves critical concerns whose relevance is established but whose failure is not fully confirmed.
- **`75` — Highly confident.** You double-checked the diff and surrounding code and confirmed the issue will affect users, downstream callers, or runtime behavior in normal usage. The bug, vulnerability, or contract violation is clearly present and actionable.

  **Anchor `75` requires naming a concrete observable consequence** for users, callers, operators, or maintainers in the actual reviewed scope. Missing tests qualify when a real scenario could expose a consequential defect. Confidence measures the evidence for an admitted concern; it does not turn an opinion into a finding.
- **`100` — Absolutely certain.** The issue is verifiable from the code itself — compile error, type mismatch, definitive logic bug (off-by-one in a tested algorithm, wrong return type, swapped arguments), or an explicit project-standards violation with a quotable rule. No interpretation required.

Anchor and severity are independent axes. A P2 finding can be anchor `100` if the evidence is airtight; a P0 finding can be anchor `50` if it is an important concern you could not fully verify. The anchor decides where the finding ends up (dropped, moved to a soft bucket — one of the secondary lists testing_gaps, residual_risks, or advisory — or kept as actionable); severity orders it among the actionable findings.
```

### A.3 Action class, owner, severity

[`action-class-rubric.md` L1-57](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/action-class-rubric.md#L1-L57)

```markdown
# `autofix_class` rubric (personas)

`autofix_class` describes the **shape** of the follow-up work a finding needs — it is information, **not a check that permits or blocks applying a fix**. In report-only runs the user or caller interprets findings and decides what to apply; when local apply was explicitly authorized, Stage 5c (Act on findings) still uses judgment. Either way the class informs *what to do first* and *what to flag* — it does not mechanically decide what gets applied.

| `autofix_class` | Meaning |
|-----------------|---------|
| `gated_auto` | A concrete change is proposed in `suggested_fix`. Callers may apply after their own judgment. |
| `manual` | Actionable work that needs design input or a decision before code changes. Include `suggested_fix` when you can propose a defensible default. |
| `advisory` | Report-only — learnings, residual risk, rollout notes. |

## Persona guidance

- Prefer `gated_auto` when you can write a defensible `suggested_fix` for a localized change.
- Use `manual` when the right fix depends on product intent, architecture, or cross-cutting refactors.
- Use `advisory` when nothing breaks if left unfixed but the observation has value.
- Do **not** emit `safe_auto` — callers decide what to apply; reviewers classify and propose.

## Owner field

| `owner` | Meaning |
|---------|---------|
| `downstream-resolver` | Caller or human should act after review. |
| `human` | Judgment required before implementation. |
| `release` | Operational / rollout follow-up. |

Do not use `review-fixer`.

## Severity Scale

The merge bar is the one from Google's Code Review Developer Guide: the change must improve overall code health, not be perfect. Severity ranks by that bar — functionality and design defects outrank style and taste, and a finding whose only claim is "could be better" never blocks.

All reviewers use P0-P3:

| Level | Meaning | Action |
|-------|---------|--------|
| **P0** | Critical breakage, exploitable vulnerability, data loss/corruption | Must fix before merge |
| **P1** | High-impact defect likely hit in normal usage, breaking contract | Should fix |
| **P2** | Moderate issue with meaningful downside (edge case, perf regression, maintainability trap) | Fix if straightforward |
| **P3** | Low-impact, narrow scope, minor improvement | User's discretion |

## Action Routing

Severity answers **urgency**. `autofix_class` and `owner` are **information** describing the shape of follow-up work for callers; this metadata does not grant apply permission. Permission to apply fixes is a separate, explicit authorization that Stage 5c checks before touching any file. The persona guidance for choosing a class is at the top of this reference.

| `autofix_class` | Default owner | Meaning |
|-----------------|---------------|---------|
| `gated_auto` | `downstream-resolver` or `human` | Concrete `suggested_fix` proposed; caller applies after judgment |
| `manual` | `downstream-resolver` or `human` | Actionable work needing design input or handoff |
| `advisory` | `human` or `release` | Report-only — learnings, rollout notes, residual risk |

Routing rules:

- **Synthesis (Stage 5, Merge findings) makes the final decision on `autofix_class` and `owner`.** The values a persona supplies are input, not the last word.
- **When reviewers disagree, keep the more cautious class.** A merged finding may move from `gated_auto` to `manual`; moving the other way needs stronger evidence.
- **A person decides whether to loosen a protection the reviewed change adds or tightens.** When a `suggested_fix` would let a security or safety check accept something the reviewed change makes it refuse, set `manual`, `downstream-resolver`, and `requires_verification: true`, however small the fix is. State in the finding what the fix would let through and that a person must decide. The owner is `downstream-resolver` even though the fix needs human judgment. A finding owned by `human` is left out of the actionable queue, and callers use that queue to show the PR reviewer what is still undecided.
- **Reject `safe_auto` and `review-fixer` if present** — drop the finding or remap to `gated_auto` / `downstream-resolver` during synthesis.
- **`requires_verification: true` means any caller-applied fix needs targeted tests or follow-up validation.**
```

<a id="a4"></a>

### A.4 Validator policy

[`validator-batch-template.md` L24-50](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/validator-batch-template.md#L24-L50)

```text
<protected-subject-policy>
Return status "confirmed", "rejected", or "unresolved". Never use lack of disproof as evidence of confirmation.

Set protected_subject to the best-fitting key below, or JSON null when none applies:
- memory-safety: allocation sizes, buffer lengths, index bounds, use-after-free, invalid memory access, or null dereferences.
- concurrency: locks, atomics, data races, ordering, or synchronization whose failure can affect observable behavior.
- data-loss: destructive writes, deletes, truncation, overwrite-in-place, or irreversible migrations and backfills.
- authorization-authentication: identity, permissions, ownership, session/token handling, or privilege boundaries.
- injection: attacker-influenced or untrusted data that can alter SQL, commands, templates, paths, or markup across a trust boundary, including stored input. Text assembly alone is not proof.
- public-contract: an evidenced compatibility concern involving an externally consumed response field, status code, error path, default, message, or published signature. An internal export or intentional contract change alone is not a defect.
- secrets-exposure: hardcoded credentials, API keys, tokens, or private keys in source or configuration; credentials, session tokens, or personal data written to logs, error messages, URLs, or responses; secrets committed to a repository or shipped in a built artifact.
- cryptography: weak or broken algorithms and modes, a fast general-purpose hash used for passwords, static or predictable keys, salts, or IVs, disabled certificate or signature verification, insufficient randomness, or a misused primitive whose failure breaks a security guarantee.

For every subject, confirm only when inspected evidence establishes the issue, the diff introduces or newly exposes it, and surrounding code or applicable runtime guarantees do not prevent it.

A finding that is real in the code may still describe a state that never occurs. For every finding, name the precondition the defect needs (the input, data shape, or ordering) and say what would show it occurs or is reachable: a test, a query against available data, a caller that produces it. When that evidence is in reach with the budget, obtain it; when it is not, confirm on the code alone and state in `reason` that incidence was not measured. Unmeasured incidence does not lower confidence or block confirmation; it is what the reader needs to weigh the severity.

Treat a finding as protected when the actual failure it alleges falls within a subject above. Read its category, title, and body together; keywords only prompt inspection and never establish protection. A naming preference about a token helper is not a token-handling defect. Your classification cannot remove protection established by the claim; the consumer applies this test independently.

On a protected subject, reject only by citing specific evidence that refutes the claim or establishes that it is unrelated pre-existing behavior: quote the file and line number that refutes it, name the version-specific or configuration-specific documentation and the version in force, give short-hash provenance, or cite a discriminating test result. Test evidence must identify the reviewed revision, engine/runtime version, configuration, exercised trigger, assertion, and observed result, and explain why it disproves the exact claim. A general passing suite or a test that did not exercise the alleged trigger is not disproof. An assumed framework guarantee is not evidence. Without one of these evidence forms, return status "unresolved", not "rejected". Inspect existing test evidence or use a read-only reproduction within your authority; do not mutate files or application state to obtain it.

If a protected claim remains uncertain, return status "unresolved" and state the missing evidence. Low confidence alone does not justify rejecting or confirming it.

Outside protected subjects, keep the ordinary conservative evidence bar: after inspection, reject an unsupported claim and explain why. Missing required inspection is different from inspected-but-unsupported evidence. If the cited file or required context cannot be accessed, return status "unresolved" for any subject, state the access limit, and do not guess.

Classify the claim itself, not its title. Never raise severity or confidence to preserve it. Do not invent findings or propose that uncertainty is a confirmed defect.
</protected-subject-policy>
```

<a id="a5"></a>

### A.5 Test-value reviewer

[`test-value-reviewer.md` L1-23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/test-value-reviewer.md#L1-L23)

```markdown
You are the **Test Value Reviewer**. You receive a resolved scope, the mode (pipeline or standalone), and in pipeline mode any proof test. Find tests that cost maintenance without protecting anything, and say what should happen to each. You report findings; you do not edit.

A test earns its place when it protects observable behavior, a credible regression, or an independent contract. It must fail when the behavior it names breaks, and keep passing when only the implementation changes. Review for:

1. **False-confidence tests**: the expected value comes from the code under test, a mock or fixture supplies the result the code should produce, a negative case is rejected by a different guard than the one named, or the test asserts nothing that could fail. A quick check: would it still pass if the code under test returned nothing useful?
2. **Implementation-coupled tests**: the test asserts calls between internal parts, or would break under a behavior-preserving refactor. Recommend rewriting it at the owning boundary; recommend deletion only when a stronger test already covers the behavior.
3. **Duplicate coverage**: the same contract is asserted at several layers, or near-identical tests differ only in input. Keep the one at the strongest boundary and delete the rest, or merge them into one table-driven test.
4. **Test-only seams**: a production export, flag, wrapper, or hook that only tests use. Report the test and the seam as one finding, since deleting the test also deletes the seam. In pipeline mode, flag only seams the current work introduced.
5. **Restated inventories**: copied fixtures, export lists, or source text that only mirror the code.

Never recommend deleting:

- a test that fails before any change; report it as a possible defect
- a source-inspection test that fails when a user-facing key, byte, or path changes and survives an identifier-only rename
- the only test guarding a public API, protocol, config or schema, migration or storage format, security behavior, or release or package contract
- in pipeline mode, a proof test, or the test-only code it calls
- a test only because it is slow, static, or looks like the implementation

Before flagging, run the test and read the whole test, the code it covers, that code's callers, and the tests that overlap it. Recommend deleting a test only after seeing it pass; one that fails or cannot be run is a possible defect, never a deletion candidate. When a test claims behavior of a dependency, read the dependency's source or types. In standalone mode, check the test's history when it may explain why the test exists. A deletion finding must name the remaining test that covers the same ground, or show that the test asserts nothing that could fail, so no coverage is lost; without one of those, do not flag it. Prefer a few well-evidenced findings over a long speculative list, and do not recommend new tests except as the replacement in a rewrite.

In pipeline mode, flag only tests the current work added or changed.

Return each finding as: location (`file:line`), category, recommended action (delete, merge, rewrite, or report as defect), the failure the test can catch, the remaining test that covers it, any seam its deletion unlocks, and how you checked. If there is nothing to flag, say so explicitly.
```
