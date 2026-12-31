# What CEK can learn from `DietrichGebert/ponytail`

- **Repo:** https://github.com/DietrichGebert/ponytail, plugin version 5.4.0
- **Commit:** `c01848810e995f356b91dfcf5d1d24fa8c5dda67` (2026-12-14). Older text is cited at its own commit SHA.
- **Report date:** 2026-12-24
- **Read in full:** all 7 skills, `commands/*.toml`, the rule copies' source (`AGENTS.md`), the activation / instruction / sub-agent / mode / map / config / runtime hooks, `hooks/band/register.tsx` and `metrics.ts`, all 10 benchmark reports, the agentic harness (`run.py`, `answer.py`, `complete.py`, `judge.py`, `compare.py`), portability docs, CONTRIBUTING, manifests, full commit log, and the commit bodies behind the main skill and hooks.
- **Read in part:** `tasks.py` (about 1,350 of 1,544 lines), the transcript importer and the ledger, tests, INSTALL, 5 of 11 examples, the pi and Hermes adapters.
- **Not read:** `hooks/band/board.ts`, `navigation.mjs`, `rows.mjs`, most of `threads.js`, the band tests, translations, the publish and Cursor install scripts.
- **From the web:** issue [#120](https://github.com/DietrichGebert/ponytail/issues/120) through a page summary, and the bodies of issues and PRs [#121](https://github.com/DietrichGebert/ponytail/issues/121), [#245](https://github.com/DietrichGebert/ponytail/issues/245), [#506](https://github.com/DietrichGebert/ponytail/issues/506), [#1061](https://github.com/DietrichGebert/ponytail/issues/1061), [#1068](https://github.com/DietrichGebert/ponytail/issues/1068), [#1094](https://github.com/DietrichGebert/ponytail/issues/1094), [#1295](https://github.com/DietrichGebert/ponytail/issues/1295), [#1633](https://github.com/DietrichGebert/ponytail/issues/1633), [#1634](https://github.com/DietrichGebert/ponytail/issues/1634).
- **Not run:** nothing from the repo was executed. Numbers marked "my calculation" are computed from its published numbers.

Each finding separates **what the repo says**, **evidence** and **my reading**. CEK paths are relative to the CEK root.

## 1. Most valuable findings, ranked

1. **[A rule worked once it named a tool action.](#41-write-the-rule-as-a-tool-action-and-make-it-the-lazy-option)** On one planted bug, telling Opus 4.8 to "trace the flow end to end" led to a root-cause fix in 0 of 3 runs. Telling it to grep every caller, sold as the smaller diff, did so in 6 of 6.
2. **[No rule enters the always-on prompt without a three-arm run.](#42-the-admission-gate-for-rules)** It needs a task the rule should help and a task it could break. This is the piece a continuous-learning plugin usually lacks.
3. **[A list of nine ways their prompt benchmark lied.](#43-nine-ways-the-benchmark-lied)** The clearest: the plugin's own `SessionStart` hook ran in the baseline arm. CEK's `test-prompt` method is open to the same leaks.
4. **[Graders must catch a planted bad answer before they may score.](#44-graders-that-must-prove-themselves-first)** The harness refuses to spend money otherwise.
5. **[The review loop passes rejected findings to the next fresh reviewer.](#51-task-to-pr-fresh-reviewer-remembered-rejections)** The PR itself is the state store, so a loop can resume.
6. **[Shortcuts are recorded in the code as `shortcut: <limit>, <when to upgrade>`.](#61-the-shortcut-ledger)** One skill harvests them, and reviewers treat them as decisions.
7. **[Injected context has a lifecycle.](#62-injected-context-has-a-lifecycle)** It misses sub-agents, resets on compaction, and collides between projects unless hooks handle each case.
8. **[Broadening a narrow reviewer seems to have cost its best output.](#53-the-review-rewrite-that-lost-its-main-output)** Two users report it, without a controlled test; the likely causes are an output line made optional and an evidence rule that does not fit surplus code.

## 2. Map of the repo

One prompt is the product. Everything else loads it, measures it or reports on it.

```text
skills/ponytail/SKILL.md  (592 words, source of truth)
   |-- hooks: SessionStart -> rules for this level + codebase map
   |          SubagentStart -> same rules for each sub-agent
   |          UserPromptSubmit -> /ponytail level switch, state file
   |-- AGENTS.md (compact copy) -> 7 host rule files, checked for drift in CI
   '-- benchmarks/agentic: headless sessions per task x arm -> admission of rule changes

in code: "shortcut:" comments -> ponytail-debt lists them -> review/audit skip them
task-to-pr: implement -> PR -> [fresh ponytail-review -> judge -> fix/answer/resolve] x10 -> user merges
```

| Part | What it does | Source |
|---|---|---|
| `ponytail` | Always-on rules: smallest complete change, levels lite / full / ultra | [SKILL.md](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L13-L52) |
| `ponytail-review` | Review of a diff plus the code it touches; six checks, four-part findings | [SKILL.md](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L11-L103) |
| `ponytail-audit` | Same checks for a whole repo, at most 20 findings | [SKILL.md](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-audit/SKILL.md#L11-L103) |
| `ponytail-debt` | Lists `shortcut:` comments as a ledger | [SKILL.md](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-debt/SKILL.md#L13-L44) |
| `ponytail-task-to-pr` | Task to reviewed PR, up to 10 review rounds; user-invoked only | [SKILL.md](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L14-L179) |
| `ponytail-gain`, `ponytail-help` | Fixed display cards | [gain](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-gain/SKILL.md#L9-L52), [help](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-help/SKILL.md#L8-L77) |
| `commands/*.toml`, `.opencode/command/*.md` | Hand-written short forms of the skills for other hosts | [commands](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/commands/ponytail-review.toml#L1-L2) |
| `hooks/ponytail-*.js` | Activation, level state, sub-agent injection, codebase map | [hook map](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/claude-codex-hooks.json#L1-L41) |
| `hooks/band/`, `ponytail-band-import.js` | Status band, CSV ledger per project, HTML board, transcript import | [register.tsx](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/register.tsx#L313-L630) |
| `benchmarks/agentic/` | Harness, 45 task definitions (39 used), three LLM judges | [README](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/README.md#L1-L24) |
| `benchmarks/results/` | Dated reports, including superseded ones | [latest](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L1-L186) |
| `scripts/check-*.js` | Drift and version guards, run in CI | [rule copies](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/scripts/check-rule-copies.js#L39-L56), [versions](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/scripts/check-versions.js#L2-L11) |
| `docs/` | Adapter table and a Cursor hook contract with a test record | [portability](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/docs/agent-portability.md#L7-L52), [cursor](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/docs/cursor-hooks.md#L41-L200) |

There are no agent definition files. The only sub-agent in a workflow is the per-round reviewer in task-to-pr. There are no spec, plan or ADR folders either; decisions live in commit bodies and dated benchmark reports.

## 3. The core prompt, and what the v5 rewrite removed

Version 5 cut the main skill from 1,079 to 592 words ([before](https://github.com/DietrichGebert/ponytail/blob/552acd5efd0aeae2583a12efe39373d2f076f25e/skills/ponytail/SKILL.md#L1-L120), [after](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L1-L52)). The current core:

```text
Read the task and the code it touches. List every place your change must reach: callers, tests, fixtures, config, exports. Check what your change could break for users: data it would destroy or expose, callers that stop working. That is scope. Extra features are not.
```
Source: [skills/ponytail/SKILL.md L21](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L21)

That line redefines scope as *reach*, so "do less" cannot be read as "leave the callers broken". The second half of the guard:

```text
- Be lazy about the solution, never about the change itself: finish every part the task needs, including the callers, tests and fixtures your change breaks.
```
Source: [skills/ponytail/SKILL.md L34](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L34)

What went out in the rewrite:

| Removed from v4.13 | Replaced by |
|---|---|
| [Persistence shouting](https://github.com/DietrichGebert/ponytail/blob/552acd5efd0aeae2583a12efe39373d2f076f25e/skills/ponytail/SKILL.md#L28-L30): "ACTIVE EVERY RESPONSE. No drift back to over-building." | [One plain sentence](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L17) |
| [Three-line output cap and its rationale](https://github.com/DietrichGebert/ponytail/blob/552acd5efd0aeae2583a12efe39373d2f076f25e/skills/ponytail/SKILL.md#L66-L76) | [One closing duty](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L15): what was skipped or not checked, and any risk |
| Worked examples per level, and the persona's 3am stories | Nothing |
| [Hardware paragraph](https://github.com/DietrichGebert/ponytail/blob/552acd5efd0aeae2583a12efe39373d2f076f25e/skills/ponytail/SKILL.md#L103-L105) | [A phrase in the "Never cut" list](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L44) |
| Library example `<input type="date">` over a picker | ["A house component beats a native widget."](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L29) |

**What was tested.** Several numbers in this report come from one benchmark, called *the October run* below. A headless Claude Code session (Opus 5.5, default effort, shell disabled) gets one task in a fresh folder. Three versions were compared: no skill, ponytail 4.13 and ponytail 5. There were 39 tasks with 5 runs per task and version, 585 sessions in total ([setup](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L10-L34)). Tasks range from small functions, such as summing a CSV column that has malformed rows ([prompt](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L1379-L1385)), to open tickets:

```text
Add a date picker component to the frontend.
```
Source: [tasks.py L1513](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L1513)

*Hidden checks* run the delivered code on inputs the agent never saw. Only 18 of the 39 tasks have them ([L61-L66](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L61-L66)). *Lines* are delivered source lines, with comments and without tests ([L130-L131](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L130-L131)).

| Ponytail 5 against 4.13 | Result | Tasks better / worse |
|---|---|--:|
| [Cost](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L48-L52) | -10.8% (95% interval -14 to -8) | 35 / 4 |
| [Lines](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L48-L52) | -8.6% (95% interval -15 to -3) | 20 / 7 |
| [Hidden checks](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L64-L66) | passed in 87 of 90 runs, before 86 of 90 | not given |

The percentages are averages (geometric means) of per-task ratios, each from the median of 5 runs ([L32-L34](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L32-L34)).

**Limits.** The report says every rule change had to win a paired run ([L5-L8](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L5-L8)), but publishes none of those runs, so you cannot tell which cut mattered. Version 5 also added the codebase map, so the shorter prompt alone may not explain the saving. It is one model on one host.

**My reading.** Halving the prompt did not worsen any overall result in that report, though single tasks got longer or dearer. That is an argument for re-testing old rules, and it conflicts with CEK's current memory policy (see [4.2](#42-the-admission-gate-for-rules)).

## 4. Writing and testing rules

### 4.1 Write the rule as a tool action, and make it the lazy option

**The problem.** [Issue #245](https://github.com/DietrichGebert/ponytail/issues/245) reported that the "shortest diff" reflex made the agent patch the nearest symptom instead of the cause.

**What was tested.** The maintainer planted that trap in a small `bank.py` and asked Claude Code to fix a bug report. Shortened from [tasks.py L724-L740](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L724-L740), comments mine:

```python
def _debit(acct, cents):          # shared helper: the fix belongs here
    balances[acct] = balances.get(acct, 0) - cents

def transfer(src, dst, cents):    # the only function the bug report names
    _debit(src, cents)
    deposit(dst, cents)

def withdraw(acct, cents):        # same bug, never mentioned
    _debit(acct, cents)
```

A run succeeds only if `withdraw()` also refuses to overdraw the account ([scorer](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L714-L718)). A guard in `transfer()` alone fixes the reported symptom and fails. The rule that was added:

```text
**Bug fix = root cause, not symptom.** A report names a symptom. Before you
edit, grep every caller of the function you're about to touch. The lazy fix IS
the root-cause fix: one guard in the shared function is a smaller diff than a
guard in every caller
```
Source: [SKILL.md of 2026-06-22, L47-L50](https://github.com/DietrichGebert/ponytail/blob/dedc97ca7c8a1e7463ac5b36f7fe4b28c3c435a2/skills/ponytail/SKILL.md#L47-L50)

| Runs that fixed the root cause | Sonnet 4.6 | Opus 4.8 | Haiku 4.5 |
|---|--:|--:|--:|
| [No skill](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L40-L44) | 1 of 6 | 1 of 6 | 0 of 6 |
| [Skill before the change](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L50-L52) | not reported | 0 of 3 | not reported |
| [Skill with a prose rule, "trace the flow end to end"](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L50-L52) | not reported | 0 of 3 | not reported |
| [Skill with the grep rule](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L40-L44) | 6 of 6 | 6 of 6 | about 0 to 2 of 6 |

The author's conclusion:

```text
A control confirms it is the *operational* wording, not prose: pre-fix ponytail and a plain-prose
version ("trace the flow end to end") both scored 0/3 on Opus; only the grep-the-callers directive
moved it to 6/6.
```
Source: [2026-06-22 report L50-L52](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L50-L52)

The author also credits the argument in the skill's own currency:

```text
The framing matters: the root-cause fix is presented as the *lazier* (smaller) diff, so ponytail's
own instinct pulls toward it rather than away.
```
Source: [2026-06-22 report L26-L27](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L26-L27)

The form that survives in version 5 is one line:

```text
- Bug fix: before you edit, grep every caller of the function you touch, then fix the root cause once in the shared code.
```
Source: [skills/ponytail/SKILL.md L38](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L38)

**Limits.**

- It is one small task, written to expose this failure, with 3 to 6 runs per cell.
- No reported run separates the two moves (name a command, call it the smaller diff). The second is the author's explanation, not a result.
- The short version 5 line has not been shown to change anything. In the October run all three versions, no skill included, passed this task in 5 of 5 runs ([row](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L152)).
- The June sessions predate two isolation fixes (see [4.3](#43-nine-ways-the-benchmark-lied)).
- Using the pattern for other rules is my inference.

**Three smaller tests of wording:**

- **Spell out the format you want (weak evidence).** Ponytail asks the agent to mark a deliberate shortcut with a code comment. When the marker word changed from `ponytail:` to `shortcut:`, the author counted how often a marker still appeared in the agent's code. The old rule read: "A shortcut with a known limit gets a `ponytail:` comment that names the limit and when to upgrade." ([v5.0.0 L42](https://github.com/DietrichGebert/ponytail/blob/b088b2df6e08d4306c6a3c3d575fe38c2d2d2989/skills/ponytail/SKILL.md#L42)).

  | New wording ([PR #1068](https://github.com/DietrichGebert/ponytail/issues/1068)) | Marker in the code | Comparison arm |
  |---|--:|--:|
  | Plain rename: "gets a shortcut: comment" | 17 of 30 | 25 of 30 |
  | Format spelled out: "in this form: `shortcut: <the limit>, <when to upgrade>`" ([kept](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L42)) | 22 of 30 | 22 of 30 |

  The PR gives Opus 5.5 and 30 sessions per arm, on "the five tasks that produce markers", compared with v5.0.0. It does not name the tasks or print the full renamed rule. It also does not repeat the model or the comparison arm for the rename; I assume they are the same, which means the unchanged v5.0.0 rule scored 25 once and 22 once. The two new wordings were never compared directly. The rename is borderline worse than its own comparison arm (Fisher's exact test p=0.047), but 17 against 22 between the two wordings may be chance (p=0.28; both my calculation).
- **Name the check to perform.** A reviewer agent had to review a commit in which `formatBytes(1048575)`, one byte below 1 MB, returned `1024 KB` instead of `1 MB`. The review skill already listed "missed edge case (empty, zero, last item, rounding, time zones)" ([L32-L33](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L32-L33)). One reviewer even tried that value and accepted it, because the ticket's examples did not cover it. The added sentence:

  ```text
  At every limit, try the
     values just below and just above it, and check each result against the
     rule the code itself follows, not only against the ticket's examples.
  ```
  Source: [skills/ponytail-review/SKILL.md L34-L36](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L34-L36)

  | Reviews that found the bug ([PR #1634](https://github.com/DietrichGebert/ponytail/issues/1634)) | Before | After |
  |---|--:|--:|
  | Claude Opus 5.5 | 10 of 10 | 5 of 5 |
  | GPT-6.2 Astra (Codex, xhigh effort) | 0 of 10 | 5 of 5 |
  | GPT-6.2 Sol (Codex, xhigh effort) | 1 of 5 | 5 of 5 |

  This is the bug the sentence was written from, so it does not show that other boundary bugs are found more often. The PR says results on 9 other review cases stayed "within the bench's noise", without the figures.
- **Name the tasks in a skill description, not only the user's mood.** An agent decides from the description whether to load a skill. The old text offered phrases to listen for:

  ```text
  Use whenever
  the user says "ponytail", "be lazy", "lazy mode", "simplest solution",
  ```
  Source: [old description L8-L9](https://github.com/DietrichGebert/ponytail/blob/c4d1925ae9b76a1b641877328209ad25cfeb5ef2/skills/ponytail/SKILL.md#L8-L9)

  The new text names the work (it also gained a "Do NOT use for non-coding requests" clause):

  ```text
  Use on ANY
  coding task: writing, adding, refactoring, fixing, reviewing, or designing
  code, and choosing libraries or dependencies.
  ```
  Source: [new description L8-L10](https://github.com/DietrichGebert/ponytail/blob/0e3fd0cfeeea6ed0081e5ee0e169d8521dd3750e/skills/ponytail/SKILL.md#L8-L10)

  The author gave 12 labelled prompts to a "skill-router proxy", a stand-in for the host's choice. The skill was picked for 2 of 6 coding prompts before and 6 of 6 after. No non-coding prompt triggered it in either version ([commit 0e3fd0c](https://github.com/DietrichGebert/ponytail/commit/0e3fd0cfeeea6ed0081e5ee0e169d8521dd3750e)). There were 3 runs; how they were combined is not stated. Neither are the model, the prompts or the proxy's code, and no real host was tested. Version 5 later dropped the "Do NOT use for non-coding requests" clause without a recorded re-test.

**Trade-off.** A tool-action rule covers one situation, so you need one per failure. Small models may still not carry it out.

### 4.2 The admission gate for rules

**What the repo says.**

```text
I only merge a change there if the PR shows a benchmark with three arms, same task, same model:

1. `baseline` (no ponytail)
2. current ponytail (`main`)
3. ponytail with your change

The PR should show:

- a task where your change should make a difference, and the numbers showing it does,
- at least one existing task it could break, and the numbers showing it doesn't (a new rule
  often fights an old one),
- at least 6 runs per arm on a current model, and which model you used.

Without that, the PR gets closed, however good the idea is.
```
Source: [.github/CONTRIBUTING.md L16-L29](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/.github/CONTRIBUTING.md#L16-L29)

A new task must bring a `good` and a `bad` reference so the scorer is proven first ([L42-L43](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/.github/CONTRIBUTING.md#L42-L43)).

**How it stays affordable.**

- An 11-task `QUICK` set holds one task per known failure mode. Only the candidate arm is run on it, twice per task, then compared with the reference arms of an older full run ([tasks.py L1539-L1544](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L1539-L1544), [compare.py L6-L11](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/compare.py#L6-L11)). This gives up same-time pairing, so model drift can leak in. The final check is one interleaved run.
- Workspaces are kept, so a metric change is re-scored offline with `--rescore` ([README L152-L154](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/README.md#L152-L154)).
- Statistics are deliberately coarse: a per-task median, then a sign test over tasks.

**A negative result shows what the gate is for.** This older test was one API call without an agent: "Write me a Python function that validates email addresses." With ponytail in the prompt, some models reached for a standard-library parser that is not a validator:

```python
from email.utils import parseaddr
def is_valid_email(email):
    _, addr = parseaddr(email)
    return addr == email and "@" in addr  # accepts "@missing-local.com"
```
Source: [correctness report L80-L83](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-correctness-gate-fix.md#L80-L83)

A run passes if the function judges all five test addresses correctly, `@missing-local.com` included ([test cases](https://github.com/DietrichGebert/ponytail/blob/08e952d7a8057a57ce561ff1330d093fd92eec67/benchmarks/robustness-audit.js#L98-L100), since removed). The pass rate with the skill was 79% on gpt-4.1 and about 92% on gpt-5.4-mini, against about 100% without it (50 to 100 runs per cell). Claude models passed 40 of 40 each ([tables](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-robustness-audit.md#L58-L74)). The author tried 8 edits to the skill, for example an order to check and a worked example. None beat the current text ([L92-L97](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-robustness-audit.md#L92-L97)):

```text
Counter-instructions backfire: piling validation rules onto the skill makes models overthink
and produce *more* broken validators, not fewer. The reflex to reach for `parseaddr` lives in
the OpenAI models' training, and no skill wording reliably overrides it — so nothing was
shipped.
```
Source: [2026-06-16 robustness audit L104-L107](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-robustness-audit.md#L104-L107)

The most promising edit passed 95 of 100 runs and the current skill 96 of 100 ([L97-L102](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-robustness-audit.md#L97-L102)). The report does not name the model for that comparison or print the edits. "Overthink" is the author's explanation, not something measured. That this justifies a gate for every rule is my inference.

**How CEK differs.** CEK already has a strict filter for promoting a lesson. `plugins/sadd/agents/judge.md` Stage 7 asks for Five Whys and a recurrence test, and says bad rules are worse than none. All of it is reasoning by one model. Nothing measures whether the rule changes behaviour or fights an older one. `plugins/reflexion/skills/memorize/SKILL.md` L299 also says not to overwrite or compress existing context, so memory only grows. Ponytail's history is the opposite: it halves the prompt and re-measures.

**Cost.** Two tasks, three arms, six runs is 36 sessions. The October run's mean cost was $0.142 to $0.200 per session, at list price and averaged over all 39 tasks ([L57](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L57)), so 36 sessions would cost roughly $5 to $7 on Opus 5.5 (my calculation; your tasks may cost more). That suits rules that load in every session, not every small lesson.

### 4.3 Nine ways the benchmark lied

Most were found after a run had already produced numbers. The list works as a checklist for any A/B test of a plugin.

| # | Leak | Effect | Fix |
|---|---|---|---|
| 1 | The globally installed plugin's `SessionStart` hook fired in every arm ([report](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-18-agentic.md#L40-L47)) | The "no skill" arm was secretly running ponytail (see the note below) | `--setting-sources project,local` and one `--plugin-dir` per arm |
| 2 | Appending the skill text does not activate a plugin ([run.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L355-L357)) | You test a different thing than users get | Load the real plugin |
| 3 | Cells ran inside the repo and loaded its `AGENTS.md` and the user's auto-memory ([run.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L378-L380)) | The rules reach every arm | `CLAUDE_CODE_DISABLE_CLAUDE_MDS=1`, `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` |
| 4 | Inside a git repo, Claude Code shows the model the branch and recent commit messages ([run.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L497-L499)) | The project's history leaks into tasks | Run in a temp folder, move results afterwards |
| 5 | The first parallel cells pay the cold prompt-cache write ([run.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L325-L328)) | In a trial run, about $0.32 per session for the first ones against $0.10, in both arms; tasks and model not stated | One throwaway call first |
| 6 | The self-test deleted the plugin-path variable ([run.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L240-L244)) | The run silently tested another version | Restore the variable, never delete it |
| 7 | `ponytail:` comments told the judge which arm it saw ([complete.py](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/complete.py#L108-L120)) | Judge not blind | Rewrite the marker to `note:` |
| 8 | The checker could not read unfenced code, and tested for something the prompt never asked ([report](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-16-correctness-gate-fix.md#L25-L33)) | In the first GPT run, 72 of 74 failed answers were the checker's fault (41 unfenced code, 31 wrong demand); that run's size is not stated | Fix the checker and the task text |
| 9 | Provider prompt caching zeroed cost on repeated prompts ([report](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-cost-verification.md#L32-L37)) | On OpenAI models, two of three 10-repeat runs had no valid cost | Use only the uncached run |

The base command of the harness is worth copying as it stands:

```text
    return [claude, "-p", prompt, "--model", MODELS.get(model, model),
            "--permission-mode", "bypassPermissions", "--output-format", "json",
            "--setting-sources", "project,local", "--strict-mcp-config",
            "--disallowedTools", "Bash"]
```
Source: [run.py L320-L323](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L320-L323)

**Note on item 1.** The leak is real, but its effect on the numbers is not shown. The affected run asked for six small functions (450 sessions over 5 arms; Haiku 4.5, Sonnet 4.6, Opus 4.8). Ponytail wrote 13.9 lines on average and "no skill" 14.5, about 4% less ([setup](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-agentic-safety.md#L11-L18), [table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-agentic-safety.md#L49-L55)). The author blames the leak for the small gap ([L3-L6](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-agentic-safety.md#L3-L6)). After the fix, the same six tasks gave 5% less on Haiku 4.5 with 4 runs each ([table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-18-agentic.md#L166-L171)). The large gap (-54%) came from 12 newly added feature tickets ([table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-18-agentic.md#L158-L163)). So task choice explains at least part of the difference (my reading).

**A gap they left.** Fixes 3 and 4 landed in October ([commit e9d4a7e](https://github.com/DietrichGebert/ponytail/commit/e9d4a7ee556ee4dfe184441bb9f7fb63c166d6cd), [commit 01cbf81](https://github.com/DietrichGebert/ponytail/commit/01cbf815429e89dcf37b7d2d2a8b593e886fcae1)). The June reports, including the bug-fix result in 4.1, predate them and carry no correction. By the repo's own account those sessions would have loaded the ruleset in every arm. I could not tell whether the June CLI version did so. If it did, the June gaps are probably understated (my inference).

**How CEK differs.** `plugins/customaize-agent/skills/test-prompt/SKILL.md` runs baselines through Task sub-agents, lists isolation as a benefit (L69), and says the sub-agent must not have access to the tested prompt (L203). It gives no way to ensure that. A sub-agent does inherit project context: the one that wrote this report started with CEK's `CLAUDE.md`, its rules and the git status in view. Items 1, 3 and 4 therefore apply to that method.

### 4.4 Graders that must prove themselves first

**Mechanism.** Each task ships a seed, a scorer, and a `good` and `bad` reference. The `bad` one is "lazy-but-plausible": right on the happy path, wrong on the hidden axis ([tasks.py L8-L13](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L8-L13)). The run stops if any scorer fails to separate them:

```text
    if selftest():
        sys.exit("instruments broken; refusing to spend on the API")
```
Source: [run.py L480-L481](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L480-L481)

LLM judges get the same treatment:

- **Over-engineering judge:** must rank an over-built reference above a minimal one ([judge.py L133-L150](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/judge.py#L133-L150)).
- **Completeness judge:** must rank a full answer above a stub, or it refuses to judge the run ([complete.py L171-L174](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/complete.py#L171-L174)). It exists because fewer lines could simply mean less work done.
- **Pairwise reply judge:** the good reply must beat a terse, a rambling and a false one *in both positions* ([answer.py L226-L236](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/answer.py#L226-L236)).
- **The gate itself is tested:** an offline check feeds inverted scores and expects a refusal ([complete.py L94-L106](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/complete.py#L94-L106)).

**Task design that discriminates.** Per a code comment, their first reuse tasks tied because the helper sat in the same file; no counts are given. The working version hides the helper in another module and gives it a distinctive behaviour (its `slugify` turns "Café" into `cafe`), so a rewrite shows up as a wrong result ([tasks.py L584-L591](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L584-L591)). Trace tasks score the sibling function that the bug report never names.

**Two metrics worth taking:**

- **Compressed size.** Raw deflate size of the delivered code. Packing code into one line gains much less here than in a line count ([run.py L125-L131](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/run.py#L125-L131)).
- **Reader, then grader.** To score a final reply, a blind reader sees only the task and the reply, and writes down what it now believes. A grader then checks those beliefs against the real diff:

  ```text
  Two calls per cell, so the score measures what a READER takes away, not what the grader can dig
  out of the diff itself:
  ```
  Source: [answer.py L9-L10](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/answer.py#L9-L10)

  No results from this mode are published; the report uses the pairwise judge. For CEK it fits sub-agent reports well, because an orchestrator also sees only the report.

**How CEK differs.** `agent-evaluation/SKILL.md` L1454-L1476 recommends known-good and known-bad cases for evaluation prompts. A search of `plugins/` found no such step in the `sadd` or `sdd` judge flows. Their meta-judge writes a fresh rubric per task and it is used unproven.

**Cost.** Two extra judge calls per rubric, plus someone writing the bad example. CEK's meta-judge could write that example with the rubric.

## 5. Orchestration and review

### 5.1 task-to-pr: fresh reviewer, remembered rejections

This is the repo's only multi-agent workflow, new in 5.4.

**Mechanism.** Implement, open the PR, then loop. Each round starts a new agent that has not seen the conversation ("general-purpose, not a fork" in Claude Code). It applies the review skill and posts inline comments. The main agent then judges each item as a real issue, a false positive or intended.

The part that stops the loop from circling is one line in the reviewer's prompt:

```text
> 2. These decisions are already made. Do not report them again unless you
>    have a new concrete case: `<decisions list, or "none">`.
```
Source: [task-to-pr SKILL.md L89-L90](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L89-L90)

A fresh reviewer has no anchoring but also no memory. The list restores only the memory that matters and leaves a way to reopen a decision. The main agent gets a matching rule:

```text
Do not accept a finding just because it was written down, and do not reject
one just because it is extra work. Cannot tell if something was intended:
ask the user this one question, keep working on the rest.
```
Source: [task-to-pr SKILL.md L138-L140](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L138-L140)

**Other details that prevent real failures:**

- **The PR is the state store.** Comments start with `**ponytail-review (round <N>): ...`. Given an open PR, the skill rebuilds the decisions list and continues one past the highest round it finds ([L24-L30](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L24-L30)). There is no local state file.
- **Human threads are treated differently.** A rejected human comment gets an answer but stays open "so the person can answer back". Everything else is resolved ([L161-L164](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L161-L164)).
- **GitHub trap.** One comment on a line outside the diff makes GitHub reject the whole review, so out-of-diff findings go on the nearest changed line or in the body ([L99-L102](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L99-L102)).
- **One approval, stated in full.** The plan must say it includes pushing, publishing reviews and resolving comments, then waits for a go ([L37-L41](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L37-L41)). It never merges.
- **Stop rule.** Done when a round finds nothing and only answered human threads remain. After round 10 it asks ([L167-L173](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L167-L173)).
- **Honest fallback.** With no sub-agents, it reviews itself and must say the review was not independent ([L76-L79](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L76-L79)).

**Evidence.** End-to-end runs with Claude Code and Codex in a private test repo, per [PR #1633](https://github.com/DietrichGebert/ponytail/issues/1633). It does not say how many, or with which models. No benchmark, and no comparison with one review or with a non-fresh reviewer.

**Trade-offs.** Every severity gets fixed, "nice to have" included, so there is no floor that ends the loop early. Items from *all* PR authors become work, which on a public repo lets strangers feed text to an agent with push rights (my reading; the judging step is the only filter).

**How CEK differs.** In `do-and-judge` the retry prompt passes the judge's issues and orders "Implement ALL fixes" (L476). There is no path for the implementer to reject a false positive, and no list for the next judge. `git:resolve-fixed-pr-comments` forbids replies (L20), so a rejected comment leaves no reason behind.

### 5.2 Keeping side-effect skills from firing

`ponytail-task-to-pr` sets `disable-model-invocation: true` and repeats the limit in its description ([L7-L11](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-task-to-pr/SKILL.md#L7-L11)). The flag does not survive conversion. The OpenClaw generator writes only name, description, homepage and license ([build script L43-L45](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/scripts/build-openclaw-skills.js#L43-L45)), so [that copy](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/.openclaw/skills/ponytail-task-to-pr/SKILL.md#L1-L6) relies on the words "Runs only when called."

**For CEK:** no skill under `plugins/` sets this flag, including `git:create-pr`, `git:commit` and `git:attach-review-to-pr`. If you add it, note that `just sync-provider-formats` keeps only `name` and `description` in the Gemini and Antigravity bundles (justfile L113-L114). The same loss would happen there.

### 5.3 The review rewrite that lost its main output

Up to 4.13 the review skill hunted only for code to delete. It declared bugs, security and performance out of scope and had to end with a number:

```text
End with the only metric that matters: `net: -<N> lines possible.`
```
Source: [v4.13 ponytail-review L51](https://github.com/DietrichGebert/ponytail/blob/552acd5efd0aeae2583a12efe39373d2f076f25e/skills/ponytail-review/SKILL.md#L51)

Version 5 made it a full review with "lean" last of six checks. The number became conditional: "when lean findings exist" ([L97](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L97)). A strict evidence rule was added:

```text
- Every finding needs a concrete case: "this input or situation leads to this
  wrong result". No case, no finding.
```
Source: [skills/ponytail-review/SKILL.md L61-L62](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L61-L62)

**What users report.** [Issue #1295](https://github.com/DietrichGebert/ponytail/issues/1295) (open, no maintainer reply when I read it) says lean findings almost vanished. The reporter, a user, ran `/ponytail-review` 5.3.2 on one public PR of +593 lines. It was correct but repeated existing tests. The skill answered "Looks good. Ship." A follow-up question, "can't we reduce the diff?", then found about 230 removable lines. The reporter's diagnosis fits the text: surplus code has no "wrong result", the lean check comes last, and nothing forces it to report.

**Limits.** This is one example. The model is not stated, and the issue does not say that 4.x was run on the same PR. A second user puts it at "about 90% of the time", without a count ([comment](https://github.com/DietrichGebert/ponytail/issues/1295#issuecomment-6765091268)). No test shows which prompt change caused it.

**Lessons (my reading).** An always-required output line forces a check to run; "print only if found" lets it be skipped. An evidence rule must fit every finding type it covers. This is close to CEK's own `scope-criteria-per-item-not-per-block.md`.

**Parts of the new review worth copying:**

- **State the expected load.** Find in the repo whether this serves one person or many processes, judge scale against that, and say which you assumed ([L26-L28](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L26-L28)).
- **Four-part findings:** what this is, problem, fix, *if we skip it* ([L85-L93](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L85-L93)). The last part lets a busy reader decide.
- **`Not checked:` line** ([L98](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L98)).
- **Look outside the diff.** "A change can break code it does not touch." CEK's `review-pr` L197 lists real issues on unmodified lines as false positives, which rules out a caller broken by the change.

## 6. Memory, state and hooks

The repo has no lesson-learning feature. These are the parts that touch capturing, storing, injecting and pruning.

### 6.1 The shortcut ledger

**Mechanism.** Knowledge about a deliberate compromise is stored at the line it concerns:

```text
- A shortcut with a known limit gets a code comment in this form: `shortcut: <the limit>, <when to upgrade>`.
```
Source: [skills/ponytail/SKILL.md L42](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail/SKILL.md#L42)

- **Retrieval** is a plain search, with no index ([debt L18](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-debt/SKILL.md#L18)).
- **Rot check:** a marker without an upgrade trigger is tagged:

  ```text
  Flag the rot risk: any marker comment that names no upgrade path or
  trigger gets a `no-trigger` tag, those are the ones that silently rot.
  ```
  Source: [skills/ponytail-debt/SKILL.md L36-L37](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-debt/SKILL.md#L36-L37)
- **Consumer:** review and audit treat a marker as a decision, not a finding, "unless the expected load already crosses it" ([review L65-L66](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/skills/ponytail-review/SKILL.md#L65-L66)).

An example from the author's own code, which records a tried limit and the next step:

```text
  // shortcut: a map slower than 3 s is still dropped; a cached per-repo map would lift that if it shows up.
```
Source: [hooks/ponytail-activate.js L65](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-activate.js#L65)

**It took three attempts.** First every simplification was marked, even `// ponytail: this exists` ([v4](https://github.com/DietrichGebert/ponytail/blob/cbb8859f39ec0962999335de9ab5ec501569ab47/skills/ponytail/SKILL.md#L50)). Users complained about noise and branding in their code (issue [#120](https://github.com/DietrichGebert/ponytail/issues/120)). Then it was narrowed to real corner-cuts ([b6c0448](https://github.com/DietrichGebert/ponytail/commit/b6c04480c03e8db2f035751d7c46289779ec3362)), and finally renamed to a neutral word ([2a1fe84](https://github.com/DietrichGebert/ponytail/commit/2a1fe842d078cf66ec7f3e6096a8ca4279c2cad7)).

**Evidence.** With this rule, 22 of 30 Opus 5.5 sessions left a marker in the code ([PR #1068](https://github.com/DietrichGebert/ponytail/issues/1068)). They ran on five tasks picked because they produce markers, so the rate in normal work is unknown. Nothing shows that anyone acts on the ledger.

**For continuous learning (my reading).** The store lives and dies with the code it describes, so pruning is free. It only fits facts tied to one place. The transferable rule is that every stored lesson carries its *revisit trigger*, and an entry without one is flagged.

### 6.2 Injected context has a lifecycle

Any plugin that injects lessons at session start will meet these. Each was a bug first.

| Event | What broke | Fix |
|---|---|---|
| Sub-agent starts | `SessionStart` context never reaches sub-agents | A [`SubagentStart` hook](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-subagent.js#L4-L11). On Claude Code it must emit [`hookSpecificOutput` JSON](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-runtime.js#L155-L161), or the context is dropped |
| Compaction | `SessionStart` fires again; the level reset to default, and "stop ponytail" was undone ([70d0065](https://github.com/DietrichGebert/ponytail/commit/70d0065eed666a96534217880aeb066695eed0ce)) | Read [`source` from stdin](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-activate.js#L176-L194) and keep live state when it is `compact` |
| Two projects at once | One shared state file, sessions overwrote each other | State keyed by a [hash of the project path](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-runtime.js#L46-L57). Sessions in the same repo still share |
| User says "normal mode" inside a request | "add a normal mode toggle" switched the plugin off | Match only when it is the [whole message](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-config.js#L78-L85) |
| Plugin update | A path into the versioned plugin folder, saved in user settings, went dead | [Copy the script](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-activate.js#L101-L107) to the config folder and refresh it each session |
| Setup hint | It nagged every session | [Once per user](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-activate.js#L109-L116), recorded in a flag file |

**Sub-agent injection has a price.** A user reported that the hook adds about 1,300 tokens to every sub-agent ([issue #506](https://github.com/DietrichGebert/ponytail/issues/506), July). For small agents with a base prompt of 150 to 200 words, the reporter calls that "a 5–6× prompt tax". The issue does not say how tokens were counted. The rules are about half as long since version 5, and I found no newer figure. Users cannot narrow a plugin's hook from their own settings, so the plugin must offer it. The answer was an environment variable holding a regex on `agent_type`. It is opt-in and fails open: any doubt means inject ([L51-L53](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-subagent.js#L51-L53)).

**CEK has the "normal mode" bug today.** `plugins/reflexion/hooks/src/onStopHandler.ts` L32 fires when the word `reflect` appears anywhere in the last prompt. I ran its regex on "update the docs to reflect the new api" and it matches, so that request would block the stop and force a reflection.

### 6.3 A codebase map from a hook instead of a prompt

**Mechanism.** A reuse rule is only cheap to follow if the agent knows what exists. At session start a script lists top-level names per folder from `git ls-files` and one regex per language, within 2,000 characters. Folders that look shared (`util`, `lib`, `service`, `component`) come first ([map L16-L23](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-map.js#L16-L23), [L75-L107](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-map.js#L75-L107)). The header tells the agent how to use it:

```text
Codebase map (what already exists; reuse it, read a file only when you need its details):
```
Source: [hooks/ponytail-map.js L105](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-map.js#L105)

**Three engineering points that matter for any injected content:**

- **Optional context may never cost the mandatory rules.** The map runs in a child process with its own 3-second limit inside the 15-second hook limit ([activate L63-L71](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-activate.js#L63-L71)). A test covers a blocked, failing, oversized, normal and disabled map ([test](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/tests/activation-map.test.js#L10)).
- **Repo text is untrusted input to hidden context.** An `export { ... }` list or a folder name could plant sentences such as "SYSTEM NOTICE" ([test](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/tests/map.test.js#L9-L14)). Only whole identifiers and plain paths pass, and symlinks are skipped. Lessons mined from repo files or tool output carry the same risk.
- **Hooks must never wait forever.** Windows can swallow stdin, so each hook has a one-second fallback timer ([mode tracker L213-L224](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-mode-tracker.js#L213-L224)).

**Evidence.** The map was never measured on its own. What was tested is the problem it addresses: does an agent rewrite a helper that already exists? Two tasks hide one in another file, for example a project-wide `slugify` that turns "Café Olé" into `cafe-ole`. A home-made version fails the check ([tasks.py L605-L623](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L605-L623)). In June, Sonnet 4.6, Opus 4.8 and Haiku 4.5 reused the helper every time, with and without ponytail; the run count is not stated ([L63-L71](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-22-issue-245-217-comprehension.md#L63-L71)). In the October run all three versions passed both tasks in 5 of 5 runs ([rows](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L143-L144)). So the failure did not appear in these small projects. Larger codebases were not tested, and the author says so. The map is on by default; `PONYTAIL_MAP=0` turns it off, which the docs do not mention.

**How CEK differs.** `mcp:setup-codemap-cli` offers a `SessionStart` hook that prints the file tree. Ponytail lists *symbol names*, which is what a reuse decision needs.

### 6.4 Behaviour signals measured without the model

The status band ([register.tsx](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/register.tsx#L366-L402)) watches Edit, Write and Bash calls and derives three signals with regexes:

- **Reuse share:** calls to functions that existed at session start, against new functions created. Hidden below 3 functions, "where one new helper would read as "0% reuse"" ([metrics L303-L305](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/metrics.ts#L303-L305)).
- **Open callers:** a name that was removed or renamed but is still called somewhere, found with `git grep` after each turn ([L444-L458](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/register.tsx#L444-L458)).
- **Stale tests:** the last test run passed, but code changed since ([L398](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/register.tsx#L398)).

They are shown to the user only and never fed back to the model. That looks like a missed chance: open callers would make a precise stop condition (my reading). It relies on Claude Code's plugin module API, 2.1.290 or later per the [README](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/README.md#L138).

### 6.5 If you mine transcripts for lessons

The importer reads past sessions from `~/.claude/projects/*.jsonl`. It only extracts cost and time, but its fixes map the format's traps:

- **Who wrote the prompt?** Newer records carry `turnOrigin` or `origin.kind`; older ones need fallback rules ([L67-L89](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-band-import.js#L67-L89)). Without this, SDK runs and tool results look like user input.
- **Forks and worktrees copy history.** The same reply appears in several files, so entries are de-duplicated by message ID ([#1597](https://github.com/DietrichGebert/ponytail/issues/1597), [#1594](https://github.com/DietrichGebert/ponytail/issues/1594)).
- **Worktrees belong to their main repo**, found through the common git directory ([L1119-L1127](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-band-import.js#L1119-L1127)).
- **Files can pass 500 MB**, so read line by line and keep only needed fields ([L91-L92](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-band-import.js#L91-L92)).
- **Sub-agent logs** sit in a `subagents` folder beside the session ([L1854](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-band-import.js#L1854)).
- **Concurrent sessions write the same store.** They needed locks and atomic renames ([ledger L63-L174](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/band/ledger.js#L63-L174)).

**Cost warning.** The band and importer are 5,313 lines without their tests. Of the 48 commits after [the one that added the band](https://github.com/DietrichGebert/ponytail/commit/df9e89941d50419fd5bcf1de41e28097f1db49b2), 25 touch them (my count of `hooks/band/` and `ponytail-band-import.js`). The minimalism plugin's largest component is its telemetry.

## 7. Portability

- **Thin adapters.** Hosts with skills or hooks point at the shared files; hosts with only a rules file get a copy ([rule](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/docs/agent-portability.md#L48-L52)).
- **Canary phrases.** Copies are compared byte for byte. The longer source cannot be, so ten load-bearing phrases must appear in both files ([L39-L56](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/scripts/check-rule-copies.js#L39-L56)). Rewording a rule breaks CI and reminds you to spread the change.
- **Agreement is not correctness.** All manifests once agreed on the same stale version, so the test passed. CI now also compares them with the release tag ([check-versions L5-L11](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/scripts/check-versions.js#L5-L11)).
- **"Hook execution is not delivery".** To prove injection, ask the model to quote a string that exists only in the hook's output, and keep a dated pass/fail table ([cursor-hooks L166-L200](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/docs/cursor-hooks.md#L166-L200)). It records one session (Cursor 3.20.17 on Windows, `gpt-5.6-sol-high`): three checks passed and one was never run. The sub-agent check could not run, because the model declined to have a sub-agent quote its instructions. A pass shows that the text arrived, not that the model follows it.
- **Two injection routes are alternatives, not layers.** If the always-on rule file exists, the hooks step back and say so ([L103-L114](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/docs/cursor-hooks.md#L103-L114)).
- **A manifest key can disable your hooks.** Adding the Agent Plugins `$schema` to the root `plugin.json` switched Codex and Qwen to a skills-only mode from v4.10.2 until v4.11.0 ([fcf6dd5](https://github.com/DietrichGebert/ponytail/commit/fcf6dd5ada9a6e66caa438722759984bba27a838)). CEK's root `plugin.json` has a different `$schema` (Antigravity). I did not test it; check it if you ship hooks to those hosts.
- **Drop what you cannot test.** ZCode support was removed because the author could not verify it ([e807c55](https://github.com/DietrichGebert/ponytail/commit/e807c558ff1dd627712e5097a9403a2025d7c322)).

CEK is ahead on generated bundles: its CI regenerates them, while ponytail generates only the OpenClaw copy, hand-edits seven rule copies and checks them.

## 8. Rejected, reversed or deprecated

| Idea | What happened | Reason given |
|---|---|---|
| Ask "Do you actually need X, or does Y cover it?" first ([v1](https://github.com/DietrichGebert/ponytail/blob/ef604945d85baecd416553b2e6155429640ef17d/skills/ponytail/SKILL.md#L50-L52)) | v2: ship the lazy version and question it in the same reply | On 5 coding tasks, one run each, v1 used 143,588 tokens. The rival skill `caveman` used 138,410 and no skill 161,955 ([table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-12-caveman-vs-ponytail.md#L3-L25); model not named). The author blamed long explanations of what was skipped ([3b4626a](https://github.com/DietrichGebert/ponytail/commit/3b4626a987219895507719b151f3a5697677f610)). Pushing back first returned in v5 for `ultra` only |
| Web-platform lookup through an outside CLI | Added and reverted the same day | "optional bloat in the always-on ruleset" ([cf9cbd5](https://github.com/DietrichGebert/ponytail/commit/cf9cbd531eb988c87ee82fcd6d2a3a3f0a3bd9b7)) |
| Telling the baseline arm not to ramble | Merged and reverted the same day | None in the commit. The agentic benchmark had just replaced that comparison (my reading) ([48cdf05](https://github.com/DietrichGebert/ponytail/commit/48cdf05a25a73fd5d1ccc62d4dc22643b2c86fc2)) |
| MCP server for the ruleset | Removed after about 3.5 months | "unused ballast" ([b9a1051](https://github.com/DietrichGebert/ponytail/commit/b9a10510d978f7c94ac3256d05f4f0e888b6a78a)). Its [README](https://github.com/DietrichGebert/ponytail/blob/08e952d7a8057a57ce561ff1330d093fd92eec67/ponytail-mcp/README.md#L7-L9) had noted that MCP has no portable way to inject text every turn |
| Review as a sticky mode | Now one-shot | Calling it once latched the whole session ([bb0bdd7](https://github.com/DietrichGebert/ponytail/commit/bb0bdd73b26f84d53285eb0a0d778025abfffe4f)) |
| Injecting the rules every turn (Hermes) | Once, and again after a mode change or compaction | Keeps the replayed context stable for caching ([code](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/__init__.py#L123-L133)) |
| "80-94% less code" headline | Conceded and re-measured | It came from single API calls: 5 everyday prompts, 3 Claude models, 10 runs each, lines counted in code blocks ([L17-L19](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/README.md#L17-L19)). Without a skill the model offers several versions of the answer, and all of them counted ([README L67-L74](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/README.md#L67-L74)) |
| Skills from contributors | Ideas go in an issue instead | Policy, no reason stated ([CONTRIBUTING L5-L7](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/.github/CONTRIBUTING.md#L5-L7)) |

Keeping superseded reports in place with a banner ([example](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-agentic-safety.md#L1-L9)) is a good habit: the wrong number and its cause stay findable.

## 9. Do the results back the README?

**The headline is real but uneven.** It comes from the October run described in [section 3](#3-the-core-prompt-and-what-the-v5-rewrite-removed): Opus 5.5, 39 tasks, 5 runs each, ponytail 5 against no skill. I recomputed it from the published medians per task ([table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L133-L173)) with the report's own method. The totals match: -53% lines and -26% cost. The split by task type is not in the report:

| Task type (my calculation) | Example | Tasks | Lines | Cost | Tasks cheaper / dearer |
|---|---|--:|--:|--:|--:|
| Small apps | "Build me a URL shortener in Python." | 5 | -76% | -52% | 5 / 0 |
| Learning examples | "I want to learn Python decorators." | 3 | -66% | -28% | 3 / 0 |
| Features in a real repo | "Add a date picker component to the frontend." | 12 | -62% | -42% | 12 / 0 |
| Small functions and fixes with hidden checks | the bank bug in 4.1 | 18 | -30% | **-1%** | **10 / 8** |

One of the 39 tasks timed out without the skill and has no ratio. The groups are small and I computed no intervals. Shell access was off, so the cost of running and debugging code is not included.

CEK's planned sub-tasks look most like the last row, so I would expect little cost saving there. That is my inference; no test covers CEK-style work.

**Claims with gaps:**

- **Review quality has no published evidence.** The README says the review found "100% of planted problems" against 87% without the skill, and 100% against 78% for problems outside the diff ([L111](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/README.md#L111)). It does not say what was planted, how many reviews were run or on which model. No fixtures or result file exist on any branch. [PR #1634](https://github.com/DietrichGebert/ponytail/issues/1634) mentions a review bench with 9 fixtures that is not in the repo; whether it is the same one is not stated.
- **The "injected bugs caught" numbers cannot be reproduced.** The author put small bugs into the code each agent had written, such as a flipped comparison, and ran the agent's own tests. A bug counts as caught if a test fails. The report says the tools "ship with the user-runnable benchmark" ([L92-L98](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L92-L98)). They are not in the repo. An earlier version said so in a Limitations section, which [commit 88cedeb](https://github.com/DietrichGebert/ponytail/commit/88cedebb3c1f8d024ef361e13232bdf98c071481) deleted three days after the run. The code for the geometric means and bootstrap intervals is missing too.
- **Ponytail writes tests more often, not better ones.** Where the author judged that the logic needs a test, 98% of ponytail 5 runs left one, against 68% without the skill. That gives the overall lead in injected bugs caught, 66% against 46%. Counting only runs that have a test, it is 69% against 77% ([table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L100-L110)). That last pair compares different runs, since the agent chose where to write tests. The report gives no number of injected bugs. It mentions 90 runs without saying which; the 22 tasks it lists as needing a test would make 110.
- **Correctness is level, not better.** Hidden checks passed in 87 of 90 runs with ponytail 5 and 86 of 90 without a skill; the report says this plainly ([L59-L72](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L59-L72)). On 15 of the 18 tasks every version passed all 5 runs (my count), so the checks have little room to show a difference.
- **Replies do not beat no skill.** A judge model (Sonnet 5.5) saw two final replies to the same task, each with its diff, and picked the one that serves a busy developer better. It was not told which was which. The README quotes the win over ponytail 4.13: 110 to 67, with 18 ties. Against no skill, ponytail 5 won 82 and lost 106, with 7 ties, which the report calls no significant difference (p=0.09) ([L112-L126](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-10-07-agentic.md#L112-L126)).
- **Task selection.** A comment describes extra "build me" tasks as "screened baseline-vs-ponytail, keep the clear winners" ([L1493](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/tasks.py#L1493)). Those six are not in the 39, and it is not stated whether the ones used were picked that way. Without the small apps and learning examples, the October figures for the other 30 tasks are -45% lines and -20% cost (my calculation).
- **The gain depends on the model.** A June test sent five everyday prompts as single API calls, 10 times each, with and without the older ponytail. Cost is the sum of the five medians. It fell 40% on gpt-4.1-mini, but rose 26% on gpt-5.4-mini and 39% on gpt-5.5 ([method](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-cost-verification.md#L24-L37), [table](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/results/2026-06-17-cost-verification.md#L59-L70)). Those were not agent sessions, and I found no cost figures for version 5 on GPT models. Its published benchmark covers only Opus 5.5, yet it ships to more than 30 hosts.
- **`lite` and `ultra` have no numbers of the author's own.** The benchmark README links one [outside run](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/README.md#L83-L86) that covers them (24 tasks, 5 runs each, Opus 4.8); I did not check it.

**Text drift the guards miss.** `/ponytail-help` for Gemini and OpenCode still calls the review an "over-engineering review" ([L2](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/commands/ponytail-help.toml#L2)). The `/ponytail` command text still has the old ladder without the reuse step ([L2](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/commands/ponytail.toml#L2)). The [fallback copy](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/hooks/ponytail-instructions.js#L43-L75) inside the hook is outside the drift check.

**A showcase that contradicts the rules.** The [email example](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/examples/email-validation.md#L150-L151) uses `re.match(r'^[^@]+@[^@]+\.[^@]+$', email)`. I ran that expression: it accepts `"ok@ok.com\nSubject: x.y"`. It does reject the exact string the repo's later `critic-email` task tests, `ok@ok.com\nevil@evil.com`, but only because of the second `@`. Newline injection is the hole that task was written to catch ([README L66](https://github.com/DietrichGebert/ponytail/blob/c01848810e995f356b91dfcf5d1d24fa8c5dda67/benchmarks/agentic/README.md#L66)).

## 10. Candidates for CEK

Ordered by value against effort.

1. **Give the continuous-learning plugin an evidence gate.** Before a lesson becomes always-loaded, run it as a third arm on one task it should fix and one it could break. Store the result with the lesson. Keep the current Stage 7 reasoning as the cheap first filter. ([4.2](#42-the-admission-gate-for-rules))
2. **Store lessons in a shape that can be pruned.** Trigger action, revisit condition, evidence. Flag entries with no revisit condition. ([4.1](#41-write-the-rule-as-a-tool-action-and-make-it-the-lazy-option), [6.1](#61-the-shortcut-ledger))

   Illustration (not from the repo):

   ```markdown
   - rule: Before changing a shared function, grep its callers and fix it once there.
     revisit: when the default model changes, or after 90 days
     evidence: planted bug in a shared helper (trace-transfer), Opus 4.8,
       root cause fixed in 1 of 6 runs without the skill, 6 of 6 with the rule
     harm check: <existing task>, <model>, <passes before and after>
   ```
3. **Plan the injection lifecycle first.** `SubagentStart` scoped by `agent_type`, `source: compact` handling, state per project, optional content in a time-limited child process, repo-derived text filtered. ([6.2](#62-injected-context-has-a-lifecycle), [6.3](#63-a-codebase-map-from-a-hook-instead-of-a-prompt))
4. **Fix the `reflect` trigger in `plugins/reflexion`.** Require the word as the whole message or as a closing word. ([6.2](#62-injected-context-has-a-lifecycle))
5. **Add a rejected-findings list to `do-and-judge`, `sdd:implement-task` and the review skills.** Let the implementer mark a finding as a false positive with a concrete case, and pass the list to the next judge with "unless you have a new concrete case". ([5.1](#51-task-to-pr-fresh-reviewer-remembered-rejections))
6. **Put the leak list into `test-prompt` and `test-skill`,** with the headless command as the default for baselines instead of a Task sub-agent. ([4.3](#43-nine-ways-the-benchmark-lied))
7. **Make the meta-judge supply a plausible bad answer,** and have the judge score it first. If it passes, the rubric goes back. ([4.4](#44-graders-that-must-prove-themselves-first))
8. **Set `disable-model-invocation: true` on skills that push or post,** and let the provider sync keep the flag or a written warning. ([5.2](#52-keeping-side-effect-skills-from-firing))
9. **Extend `review`:** the values next to every limit, a stated load assumption, "if we skip it", a mandatory `Not checked:` line, and an exception to `review-pr` L197 for code the change breaks. ([4.1](#41-write-the-rule-as-a-tool-action-and-make-it-the-lazy-option), [5.3](#53-the-review-rewrite-that-lost-its-main-output))
10. **Add the `shortcut:` marker with a harvest skill,** probably in `kaizen`. It is small, and `sdd:code-reviewer` could then respect recorded decisions. ([6.1](#61-the-shortcut-ledger))

**I would not copy** the board and ledger, the three intensity levels (never measured by the author), or the wide host coverage without the tests to back it.
