# How agents learn from past runs: lessons and strategies that get reused

How LLM agents save lessons from finished runs and use them on later, similar tasks: what works, what does not, and when. Written to design CEK's continuous learning plugin. Research date: 2026-12-25.

- **Prompts, schemas and real stored items** are in [part 2](agent-experience-memory-prompts.md). This file quotes only the key lines.
- **Memory files and tools** (`MEMORY.md`, `LEARNINGS.md`, memory banks) are in [agent-docs-memory-persona.md](agent-docs-memory-persona.md).
- **How evidence is marked.** "Our inference" means no source tested it. Many 2026 papers here are preprints, often with one model and small test sets. "Points" are percentage points.

## Contents

1. [Most useful findings](#1-most-useful-findings)
2. [Words used here](#2-words-used-here)
3. [How the systems work](#3-how-the-systems-work)
4. [Extraction from successes](#4-extraction-from-successes)
5. [Extraction from failures](#5-extraction-from-failures)
6. [Keeping successes and failures apart](#6-keeping-successes-and-failures-apart)
7. [False credit in successes](#7-false-credit-in-successes)
8. [Generalization](#8-generalization)
9. [Storage](#9-storage)
10. [Retrieval and forced use](#10-retrieval-and-forced-use)
11. [What works, what does not, and when](#11-what-works-what-does-not-and-when)
12. [Topics nobody asked about](#12-topics-nobody-asked-about)
13. [Contradictions and weak spots](#13-contradictions-and-weak-spots)
14. [CEK today](#14-cek-today)
15. [Candidates for the plugin](#15-candidates-for-the-plugin)
16. [What could not be verified](#16-what-could-not-be-verified)

## 1. Most useful findings

1. **Learn from a check that failed and then passed.** This gives a proven cause and a proven fix without asking a model who was right. In S-Code, a coding agent, lessons from such repairs raised solved tasks from 128 to 154 of 216, on tasks built to resemble each other. [5.4](#54-best-signal-for-code-the-same-check-fails-then-passes)
2. **Asking a model "why did this fail?" is not enough.** It often picks the most visible error. Accuracy rises when it walks back one step at a time, or can inspect files and test a fix. [5.2](#52-how-well-models-find-the-failing-step), [5.3](#53-what-improves-it)
3. **If the cause is unknown, store the facts only:** situation, action, result. One system has a prompt that forbids guessing here. [5.5](#55-when-the-cause-stays-unknown)
4. **Failures help next to successes, and do little alone.** Lessons from failures only often did not improve new tasks, even when people had checked them. [6.2](#62-does-including-failures-help)
5. **A lesson needs a procedure and a condition.** Without the procedure, behaviour did not change. Without the condition, agents applied it where it did not belong: 23 of 30 look-alike tasks instead of 6. [8.2](#82-evidence-too-narrow-and-too-broad-both-hurt)
6. **Delivered is not used.** In 8,000 coding runs, 51% to 80% of *relevant* memories were ignored, and solved tasks did not change. [10.4](#104-why-agents-ignore-lessons)
7. **Retrieve one to three items.** In one test, going from one past experience to four cut success from 49.7% to 44.4%. [10.2](#102-how-many)
8. **An unmanaged store gets worse.** Adding skills without revising old ones scored below never adding any. [9.3](#93-gates-updates-and-deletion)
9. **Strong models can lose.** In a small test, Claude Opus 4.8 fell from 47.5% to 39.4% solved with a retrieved lesson. Mid-level models gained. [11.2](#112-by-model-strength)
10. **CEK's `memorize` is not ACE in the parts that matter.** It has no counters, no link between a bullet and its later use, and no code that edits the store. [14](#14-cek-today)

## 2. Words used here

| Word | Meaning |
|---|---|
| Run (trajectory) | Everything the agent thought, did and saw while working on one task |
| Lesson | A short text taken from one or more runs, meant to change later behaviour |
| Workflow | A lesson that lists steps |
| Skill | Instructions, or code, that the agent can load or call by name |
| Store | Where lessons are kept: a file, a folder, a database |
| Extraction | Turning a run into a lesson |
| Retrieval, injection | Choosing stored lessons; putting them into the agent's context |
| Harness | The program around the model, here Claude Code. It runs tools and hooks |
| Judge | A model that decides whether a run succeeded |
| Ground truth | The correct answer or test result, from outside the model |
| Failure attribution | Finding which step caused a failure |
| Ablation | An experiment that removes one part of a system to see what that part adds |
| Held-out tasks | Tasks that were not used for learning |

## 3. How the systems work

Almost all systems share one loop:

```text
 task ──► retrieve lessons ──► run ──► was it a success? ──► extract ──► update store
              ▲                          (test, checker,      (success and     │
              │                           or a judge)          failure differ) │
              └────────────────────────────────────────────────────────────────┘
```

They differ in who decides success, whether failures are kept, and what happens to old lessons.

### 3.1 The nine requested systems

| System | Learns from | Stored item | Update | Given to the agent |
|---|---|---|---|---|
| [ReasoningBank](https://arxiv.org/html/2509.25140v2#A1.SS2) | Successes and failures, by a judge | Title, description, content; at most 3 per run | Append only | The items of the 1 most similar past task, in the system prompt |
| [ACE](https://arxiv.org/html/2510.04618v3#S3) | Both; ground truth optional | One bullet with an id and helpful/harmful counters | Add, count, merge duplicates | The whole playbook |
| [Reflexion](https://arxiv.org/html/2303.11366v4#S3) | Failures | A plan in the first person | Keep the last 1 to 3 | On retries of the same task |
| [Agent Workflow Memory](https://arxiv.org/html/2409.07429v1#S2.SS3) | Successes, by a judge | Description plus steps with `{variables}` | Append | All workflows of that website |
| [Dynamic Cheatsheet](https://arxiv.org/html/2504.07952v1#S2) | All; the model judges itself | Description, example, usage count | Rewrite the whole store | The whole sheet |
| [ExpeL](https://arxiv.org/html/2308.10144v3#S4.SS2) | Failed and successful run of one task, plus groups of successes | One-sentence rule with a score | Add, edit, vote up, vote down; delete at 0 | All rules, plus similar successful runs |
| [Agent KB](https://arxiv.org/html/2507.06229v5#S3.SS2) | Logs of several agents, with human examples | Question, plan, experience | Keep the better of two similar entries; drop low-value ones | Rewritten for the task, before the run and again after feedback |
| [Memp](https://arxiv.org/html/2508.06433v4#S4.SS2) | Successful runs, then failures of a stored item | Full run plus a script | Add, filter, or repair the item that failed | Similar items, added to the task |
| [Buffer of Thoughts](https://arxiv.org/html/2406.04271v2#S3) | Every solved problem | Thought-template in one of 6 categories | Add only if different enough | The 1 best template, filled in |

### 3.2 Later systems that answer the hard questions

| System | Idea worth taking |
|---|---|
| [S-Code](https://arxiv.org/html/2612.07455v1#S3) (Dec 2026) | A failing check that later passes triggers learning. A person approves |
| [Forth-and-Back](https://arxiv.org/html/2612.12383v1#S4) (Dec 2026) | Trace the failure backwards. Show lessons just before the matching action |
| [DualPM](https://arxiv.org/html/2611.33612v1#S2.SS1) (Nov 2026) | Two separate stores, for success and failure. Both are drawn from every run |
| [Trace2Skill](https://arxiv.org/html/2603.25158v5#S2) (Mar 2026) | The failure analyst must fix the output to prove the cause. Then merge many proposals |
| [Ratchet](https://arxiv.org/html/2605.19576v3#S5) (May 2026) | Limit the store, count outcomes, retire what hurts |
| [AutoManual](https://arxiv.org/html/2405.16247v4#S3.SS3) (2024) | Different prompts for success, fixed errors and unresolved failure |
| [AutoGuide](https://arxiv.org/html/2403.08978v2#S3.SS2) (2024) | Compare two runs where they diverge. The situation is the key |
| [REM](https://arxiv.org/html/2610.27377v1#S3) (Oct 2026) | Store a fix by phase: localize, understand, fix, verify |

### 3.3 Where paper and code differ

| System | Paper | Published code |
|---|---|---|
| ReasoningBank | The judge gives a success or failure label | The judge's [explanation](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/induce_memory.py#L159-L166) is also passed to the extractor. It can spread a wrong theory |
| ReasoningBank | One prompt design | The coding prompts dropped ["when or when NOT to use"](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/prompts/memory_instruction.py#L32-L36); they ask for a [plain summary](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/third_party/src/minisweagent/memory/instruction.py#L32-L37) |
| ACE | "[merging, pruning, and de-duplication](https://arxiv.org/html/2510.04618v3#S3.SS1)" | Only [`ADD`](https://github.com/ace-agent/ace/blob/82709de050e1db6e6ef2f07bcb0393560b94992a/playbook_utils.py#L96-L105) works. Merging is [off by default](https://github.com/ace-agent/ace/blob/82709de050e1db6e6ef2f07bcb0393560b94992a/ace/ace.py#L41-L42) and uses an LLM |
| ACE | Counters for helpful and harmful | Kept in the main repo, [removed](https://github.com/ace-agent/ace-appworld/blob/928e86877d34cd10eaba159606386f93a1765090/experiments/code/ace/playbook.py#L62-L64) in the AppWorld repo |
| ExpeL | UPVOTE and DOWNVOTE | [AGREE and REMOVE](https://github.com/LeapLabTHU/ExpeL/blob/e41ec9a24823e7b560c561ab191441b56d9bcefc/prompts/templates/human.py#L21-L30) |
| Memp | Add, filter or repair | Also [deletes](https://github.com/zjunlp/MemP/blob/3066a1b280a39c7433ae37d9a745861903a5d3c4/ProcedureMem/memory.py#L288-L292) items used 3 or more times that succeed less than half the time |

## 4. Extraction from successes

**The basic method** is one prompt over the run. ReasoningBank's version ([source](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/prompts/memory_instruction.py#L22-L26), [full prompt](agent-experience-memory-prompts.md#11-success-and-failure-prompts-web-tasks)):

```text
- You must first think why the trajectory is successful, and then summarize the insights.
- You can extract *at most 3* memory items from the trajectory.
- You must not repeat similar or overlapping items.
- Prefer concrete, actionable procedures over abstract principles. Do not embed specific product names, queries, or literal string contents from the task.
```

**Four ways to do better**

| Way | How | Example |
|---|---|---|
| Work at sub-task level | Extract parts that recur, with variables for values | Agent Workflow Memory turns "Buy dry cat food on Amazon" into "search for a product", with `{product-name}` ([2.3](https://arxiv.org/html/2409.07429v1#S2.SS3)) |
| Remove the detours first | Write the shortest path that worked, then the lesson | Trace2Skill's "[Lean Solution Path](https://github.com/Qwen-Applications/Trace2Skill/blob/3d0b52a140f002a512930252b613c49048f7d5ac/analysis/success_analysis_system_llm.txt#L5-L10)" |
| Look across many successes | Keep only what recurs | Trace2Skill merges patches and prefers "[prevalent patterns](https://arxiv.org/html/2603.25158v5#S2.SS4)" |
| Store code, not text | Turn steps into a function and run it to check | [Agent Skill Induction](https://arxiv.org/html/2504.06821v2#S2.SS3) |

**Does the abstract form beat a plain list of actions?** It depends on the benchmark. Agent Workflow Memory compared workflows written by a model with a rule that only removes invalid steps (GPT-4).

| Benchmark | Rule-based | Written by a model |
|---|---|---|
| WebArena, 812 tasks, tasks solved ([Table 5](https://arxiv.org/html/2409.07429v1#S4.T5)) | 35.6% | 35.5% |
| Mind2Web, tasks solved ([Table 6](https://arxiv.org/html/2409.07429v1#S4.T6)) | 2.0% | 4.8% |

**Text or code?** In the same paper, text and code workflows scored about the same: 45.4% and 45.1% of steps correct ([Table 7](https://arxiv.org/html/2409.07429v1#S4.T7)). Offered as callable functions, workflows were used in only [18.5% of tasks](https://arxiv.org/html/2409.07429v1#S5).

**Limits.** GPT-4 and GPT-3.5 on web pages. Most Mind2Web tasks fail in every setting, so 2.0% against 4.8% is a small number of tasks.

## 5. Extraction from failures

### 5.1 Why it is hard

A failed run shows a symptom at the end and hides the cause somewhere earlier. Researchers had people check every lesson that three learning systems wrote from failed runs, without test feedback ([Table 1](https://arxiv.org/html/2610.22984v1#S4.T1)). One update can have several errors.

| Error in the saved lesson | Share of updates | Example |
|---|---|---|
| Waste or a wrong step saved as good practice | 19.7% to 43.8% | "Search all drawers first", when the object lay on a shelf |
| Wrong or invented cause | 24.6% to 53.2% | A check that passed is recommended; the wrong page is never noticed |
| Lost condition, or more certain than the evidence | 19.5% to 35.1% | "Go back before a new search" became "always go back" |
| Harmful order | 23.0% to 43.2% | "After three explanations, hand over to a human" |

The low ends come mostly from the stronger model (GPT-5.6-Sol), the high ends from Qwen3.5-27B. The full texts of three such lessons are in [part 2](agent-experience-memory-prompts.md#18-bad-items-that-real-systems-stored). **Limits:** household, customer-service and shopping tasks; the systems were not told why the run failed.

### 5.2 How well models find the failing step

| Study | What was tested | Result |
|---|---|---|
| [Who&When](https://arxiv.org/html/2505.00212v3#S4.T1) (2025) | GPT-4o reads failure logs of agent teams and names the step. People had marked the right step | Long logs from a hand-built system: 3.5% to 8.8% right. Short logs (10 steps or fewer): 12.5% to 25.5%. Random guessing: 4.2% and 19.1% |
| [Who&When Pro](https://arxiv.org/html/2607.09996v2#S4.T4) (2026) | Ten newer models, 12,326 runs. Researchers replayed a good run, then injected one error, so the answer is known | Text runs: step right in 63.9% to 73.9%. **Type of error** right in only 10.8% to 22.2% (F1 score) |
| Same, [by length](https://arxiv.org/html/2607.09996v2#S4.SS2) | Four models | 94% under 3,000 tokens, 50% above 12,000 |
| [ReplayRCA](https://arxiv.org/html/2610.41025v1#S5.T1) (2026) | 13 models pick one step and one corrected action. The run restarts there. The score subtracts lucky recoveries | Best model: +51.3 points of repaired runs. Of 62 failures, 5 were [repaired by no model](https://arxiv.org/html/2610.41025v1) |

Newer models find **where** much better than **why**. The second study explains the gap: models "[classify based on the most salient symptom](https://arxiv.org/html/2607.09996v2#S4.SS2)". Skipped checks and bad plans get reported as "reasoning errors", because that is what the late steps look like.

**Limits.** Injected errors are cleaner than natural ones: each run has exactly one. The two first rows are different datasets, so the rise is not only model progress.

### 5.3 What improves it

**a. Walk backwards, one step per call.** Forth-and-Back first states what is missing at the end, without guessing why. Then each call sees one step and answers: did this step contribute, and if so, what must the earlier step explain? ([prompts](agent-experience-memory-prompts.md#8-forth-and-back))

```text
Leave "propagated_failure" EMPTY when the failure does not trace any further back than this step. That is a real answer, not a failure to answer
```

([Appendix C.2](https://arxiv.org/html/2612.12383v1#A3.SS2)). With everything else equal, solved web tasks rose with the attribution method ([Table 3](https://arxiv.org/html/2612.12383v1#S5.T3), 764 tasks):

| Method | GPT-4.1 | Qwen3.5-9B |
|---|---|---|
| No learning | 29.4% | 27.6% |
| Read the whole run at once | 33.5% | 32.8% |
| Step by step, forwards | 34.7% | 34.3% |
| Binary search | 35.7% | 35.6% |
| Backwards | 39.4% | 37.0% |

The cost is one call per step. **Contradiction:** Who&When Pro found that reading [everything at once](https://arxiv.org/html/2607.09996v2#S4.SS3) beats step by step by 7.6 points, because a forward reader blames the first suspicious step and cannot take it back. It did not test walking backwards. Both agree that forward step-by-step is not the best choice.

**b. Let the analyst inspect files and prove the cause.** In Trace2Skill the analyst must make a minimal fix that turns the failed output into a correct one. Failures it cannot explain are [dropped](https://arxiv.org/html/2603.25158v5#S2.SS3). Compared with one call that only reads the log, on 33 shared cases, the two agreed strongly on 4. When a parse error appeared in the log, the log-only version blamed it in 57% of cases, the inspecting one in 14% ([Appendix C.1](https://arxiv.org/html/2603.25158v5#A3.SS1)). That is the "last visible error" trap, measured.

**c. Change the suspected step and rerun.** AgentDebug restarts from the step it blames, up to 5 times. On ALFWorld (household tasks), success rose from [21 to 55, 48 to 74 and 60 to 84](https://arxiv.org/html/2509.25370v1#S4.SS2) for three models. Its first-error detection is right in [45.0% of steps against 28.0%](https://arxiv.org/html/2509.25370v1#S4.T1) for a plain prompt (200 runs, GPT-4.1). [Causal Agent Replay](https://arxiv.org/html/2606.08275v1#S2) adds a caution: the model is random, so one rerun proves little. Compare several reruns with several reruns of the unchanged step.

**d. Compare a failed run with a successful one.** ExpeL does this for the same task. In [AutoGuide](https://arxiv.org/html/2403.08978v2#S3.SS2) the lesson is taken at the first step where the runs differ. Training-Free GRPO runs each task 5 times and learns only from groups with both winners and losers. Learning from single runs instead cut the gain on a maths test: 69.3% against 73.3%, from a base of 67.9% ([Table 2](https://arxiv.org/html/2510.08191v1#S3.T2), DeepSeek-V3.1).

**e. Use outside truth, with care.** Knowing the right answer helped in every setting of [Who&When](https://arxiv.org/html/2505.00212v3#S4.SS3). In Who&When Pro it helped with misread data but [did not help or hurt](https://arxiv.org/html/2607.09996v2#S4.SS5) with reasoning errors: the judge compared answers and stopped tracing the process.

**f. Do not feed old reflections into the extractor.** ExpeL's rules scored 39.0% on question answering. When the agent's own reflections were added as input, they scored 29.0%; no learning scores 28.0% ([Table 3](https://arxiv.org/html/2308.10144v3#S5.T3)). The authors suspect invented reasons in the reflections.

### 5.4 Best signal for code: the same check fails, then passes

S-Code learns only from this sequence inside one turn ([Section 3.1](https://arxiv.org/html/2612.07455v1#S3.SS1)):

```text
check fails ──► agent edits a file ──► the same check passes ──► nothing edited after that
```

No judge is needed: the failure excerpt is the symptom, the edit is the fix, the pass is the proof. One small call writes a lesson and a condition. The prompt forbids file names, line numbers and exact values, and any advice that weakens tests. A person approves it.

**Tested** with Claude Sonnet 4.5 on two suites of tasks built to repeat the same kinds of failure ([Table 4](https://arxiv.org/html/2612.07455v1#S4.T4)). Each setting has 216 attempts.

| Setting | 24 model calls allowed | 48 calls |
|---|---|---|
| No memory | 93 (43%) | 128 (59%) |
| Summary of the same past runs | 106 (49%) | 139 (64%) |
| Approved lessons | 116 (54%) | 154 (71%) |

The gain over no memory is statistically solid; the gain over plain summaries is not. One sentence in the prompt, a reminder to rerun the same check after editing, raised approved lessons from [37 to 66 of 144 runs](https://arxiv.org/html/2612.07455v1#S4.T5).

**Limits.** One model. Similar tasks by design. On nine public benchmarks the gain was [5.0 points in total](https://arxiv.org/html/2612.07455v1#S4.SS5) and not clear for any single one. In a new environment it was zero.

### 5.5 When the cause stays unknown

AutoManual has a separate prompt for this case, and it is the only one I found ([Appendix H.3](https://arxiv.org/html/2405.16247v4#A8.SS3)):

```text
You should write an "Unresolved Error" rule to record the error: in what situation, what the agent did, and what results were produced. So that they can serve as reminders for the agent in the future. Please don’t rush to propose any definitive reasons or suggestions for the error; just record it.
```

The other option is to save nothing. Forth-and-Back tells its writer that "[Refusing is a correct and common answer](https://arxiv.org/html/2612.12383v1#A3.SS4)". Ratchet waits: it writes a skill only when [at least 3 failures](https://arxiv.org/html/2605.19576v3#S4.SS2) share a pattern.

**Our inference:** combine them. Keep an unresolved record outside the agent's context. Turn it into a lesson when a second failure or a fix explains it.

## 6. Keeping successes and failures apart

### 6.1 Ways to separate them

| Method | Used by | Detail |
|---|---|---|
| Different extraction prompts | ReasoningBank, Trace2Skill, AutoManual | AutoManual bans success rules after a failed run: "[you cannot write down any "Success Process"](https://arxiv.org/html/2405.16247v4#A8.SS3)" |
| A type field | AutoManual, DualPM | `Success Process`, `Corrected Error`, `Unresolved Error` |
| Separate stores | [DualPM](https://arxiv.org/html/2611.33612v1#S2.SS1) | Each is maintained by its own call and never mixed |
| A fixed sentence form | [CLIN](https://arxiv.org/html/2310.10134v1#S3.SS2) | "X SHOULD BE NECESSARY to Y" and "X DOES NOT CONTRIBUTE to Y" |
| Counters | ACE, ExpeL | How often the item helped or hurt later |

**Three points that prevent confusion**

1. **Label the lesson, not only the run.** A failed run contains good steps, and a successful run contains bad ones. DualPM may take both kinds from every run ([prompt](https://arxiv.org/html/2611.33612v1#A1.SS1)):

   ```text
   The episode may yield both polarities regardless of its overall outcome.
   ```

2. **Write a failure as what to do instead.** DualPM asks for "[constructive conditional guidance](https://arxiv.org/html/2611.33612v1#A1.SS1)". A stored example has the title "Trust Explicit tool Success Confirmations Without Redundant Verification" ([full item](agent-experience-memory-prompts.md#74-a-stored-failure-memory)). ReasoningBank asks for "recovery procedures".
3. **Do not store a raw failed run where the agent may read it.** Agents copy past runs that look similar to the task ([10.4](#104-why-agents-ignore-lessons)). This is our inference from that finding.

Does the type field matter? AutoManual removed it, and success on ALFWorld fell from 97.4% to 91.5% (GPT-4-turbo) and from 86.2% to 74.6% (GPT-3.5-turbo) ([Table 7](https://arxiv.org/html/2405.16247v4#A6.T7)). CLIN lost about 6 points of reward with [free-form advice](https://arxiv.org/html/2310.10134v1#S4.SS3). I found no test of separate stores against one store with labels.

### 6.2 Does including failures help?

| Study | Successes only | With failures | Failures only |
|---|---|---|---|
| ReasoningBank, 187 shopping tasks ([Section 5](https://arxiv.org/html/2509.25140v2#S5)) | 46.5% | **49.7%** | not tested |
| Agent Workflow Memory, same test | **44.4%** | 42.2% | not tested |
| Synapse (stores whole runs), same test | 40.6% | **41.7%** | not tested |
| DualPM, final answers right, 720 runs each ([Table 2](https://arxiv.org/html/2611.33612v1#S3.T2)) | 72.2% | **73.2%** | 71.0% |
| Trace2Skill, average gain in points, 122B model, skill built from nothing ([Table 1](https://arxiv.org/html/2603.25158v5#S2.T1)) | +16.96 | **+18.62** | +6.79 |
| Same, starting from a human-written skill | +8.15 | **+9.65** | +9.28 |

DualPM without memory: 68.1%. Its three memory settings do not differ reliably in final answers.

**Failures alone transfer badly.** Three systems learned only from failed runs, starting empty and with no test feedback ([Section 3.2](https://arxiv.org/html/2610.22984v1#S3.SS2)). They could often redo the failed task, but gained little on new tasks and sometimes got worse. The researchers then kept only lessons that people had verified as correct. In four of five setups, results on new tasks were still [at or below no memory](https://arxiv.org/html/2610.22984v1#S4.SS2): the lessons were true but tied to the source task. Learning from successes transferred better.

**They teach different things.** In DualPM, failure lessons made the agent look for more of the needed tools, and success lessons made it faster (5.4 turns against 6.3). Success and failure memories together kept both effects.

**When to include failures** (our reading of the table):

- **Yes**, if the extractor treats them separately and successes are stored too.
- **No**, if the format is a list of steps. Agent Workflow Memory lost 2.2 points, because a failed run becomes a "workflow".
- **More valuable** when a good starting guide already exists: failures then show its gaps.

## 7. False credit in successes

### 7.1 Three kinds

| Kind | Example | What limits it |
|---|---|---|
| The run was not a success | A judge accepts a wrong answer | Tests, a stricter judge |
| Success came despite a bad step | Ten useless searches, then the answer | Stripping detours, comparing runs |
| The lesson looks tested but is not | A new skill is called, then the old steps finish the job | Testing the lesson on its own |

### 7.2 What limits it

- **Ask for the shortest path first.** Trace2Skill excludes "[failed attempts, incorrect intermediate results that were later corrected, exploratory steps that turned out to be unnecessary](https://github.com/Qwen-Applications/Trace2Skill/blob/3d0b52a140f002a512930252b613c49048f7d5ac/analysis/success_analysis_system_llm.txt#L29-L32)". The model still guesses what was unnecessary.
- **Do not trust a lucky tool reply.** DualPM: "[do not create a success lesson merely because an inappropriate action happened to receive a useful response](https://arxiv.org/html/2611.33612v1#A1.SS1)". Not tested on its own.
- **Need repetition.** Trace2Skill's merge step treats a pattern found by several independent analysts as [evidence](https://arxiv.org/html/2603.25158v5#S2.SS4). One-off steps drop out.
- **Compare several runs of one task.** A detour that only some successful runs contain is not the cause of success (our inference from 5.3 d).
- **Score by votes.** ExpeL starts a rule at 2 and deletes it at 0, because "[even successful trajectories can be suboptimal and mislead the generated insights](https://arxiv.org/html/2308.10144v3#S4.SS2)".
- **Test the skill, not the run.** Agent Skill Induction replays the task with the new skill and cuts off the steps after it, "[to avoid spurious successes](https://arxiv.org/html/2504.06821v2#S2.SS3)". Without the cut, the old last step sends the right answer even if the skill is broken.
- **Use strict checks.** SkillWeaver called a function verified when it raised no exception. Functions that hid their errors [passed](https://arxiv.org/html/2504.07079v1#A4.SS2.SSS1).

### 7.3 How much does a wrong success judgement cost?

Studies disagree, and the reason is what they store.

| Study | Stored | Judge | Result |
|---|---|---|---|
| ReasoningBank ([Section 5](https://arxiv.org/html/2509.25140v2#S5)) | Short lessons from both outcomes | Model judge right 72.7% of the time; simulated 50% to 100% | Similar success between 70% and 90%; perfect is best |
| Forth-and-Back ([Table 7](https://arxiv.org/html/2612.12383v1#A2.T7)) | Skills and lessons | Model judge instead of real checks | 60.7% against 61.3% on normal tasks, 48.0% against 47.5% on hard ones |
| Experience-following study ([Table 1](https://arxiv.org/html/2505.16067v2#S3.T1)) | **Whole past runs** as examples | From "save everything" to a perfect judge | Medical records agent: 13.1% if everything is saved, 16.8% with a fixed set of 100 good examples, 38.5% with a perfect judge |
| ACE, finance terms ([Table 2](https://arxiv.org/html/2510.04618v3#S4.T2)) | Bullets | No correct answers during learning | 78.3% with answers. Without: 71.1% offline and 67.3% online, against 70.7% with no learning |
| Reflexion, code ([Section 4.3](https://arxiv.org/html/2303.11366v4#S4.SS3)) | Reflections | The agent's own tests | Tests wrongly passed 16.3% of the time on one benchmark; there it scored 77.1%, below the 80.1% baseline |

**Reading.** A lesson that fails to help is ignored. A copied run repeats its mistakes, and the bad result is stored again. So the less you distill, the stricter the success check must be (our inference). Where nothing outside the model gives feedback, expect no gain or a loss.

## 8. Generalization

### 8.1 Instructions and mechanisms

| Push | Exact instruction or mechanism | Source |
|---|---|---|
| Up: remove details | "Do not embed specific product names, queries, or literal string contents from the task" | [ReasoningBank](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/prompts/memory_instruction.py#L26-L26) |
| Up: variables | "Represent the non-fixed elements (input text, button strings) with descriptive variable names" | [Agent Workflow Memory](https://github.com/zorazrw/agent-workflow-memory/blob/8c0ff8cd11d648c8fceb99e4e42f37e3b75381b1/webarena/prompt/instruction.txt#L3-L3) |
| Up: class of tasks | "Describe a class of tasks, not the specific ones in the trace" | [Ratchet](https://github.com/amazon-science/Self-Evolving-Agents-Ratchet/blob/4401662ef477b8957580263323bc56d0c8fbf40a/skillevo/llm/prompts.py#L136-L137) |
| Up: many runs | Merge proposals from many runs and keep what repeats | [Trace2Skill](https://arxiv.org/html/2603.25158v5#A9.SS3.SSS1) |
| Down: a condition | "explicitly frame it as "When [condition], [strategy/principle]"" | [Training-Free GRPO](https://github.com/TencentCloudADP/youtu-agent/blob/4eb07aef1c7501b419a687adfafb630187b5c00c/utu/prompts/practice/experience.yaml#L122-L124) |
| Down: when not | "one sentence summary describing when or when NOT to use the memory item" | [ReasoningBank](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/prompts/memory_instruction.py#L34-L34) |
| Down: keep constants | "Keep the values of invariant elements" | [Agent Workflow Memory](https://github.com/zorazrw/agent-workflow-memory/blob/8c0ff8cd11d648c8fceb99e4e42f37e3b75381b1/webarena/prompt/instruction.txt#L4-L4) |
| Down: name one thing | "If you cannot name one concrete thing [...] then this step has NO reusable lesson" | [Forth-and-Back](https://arxiv.org/html/2612.12383v1#A3.SS4) |
| Down: nothing obvious | "No advice that a competent agent is already trying to follow" | [Forth-and-Back](https://arxiv.org/html/2612.12383v1#A3.SS4) |
| Down: uncertainty | "Please acknowledge the need for further verification in your note" | [AutoManual](https://arxiv.org/html/2405.16247v4#A8.SS3) |

The good prompts push both ways: remove the literals of **this task**, keep the literals of the **environment** (an error text, a command, a button label).

### 8.2 Evidence: too narrow and too broad both hurt

**The two parts of a lesson do different jobs.** S-Code gave Sonnet 4.5 one fixed lesson, in full or with a part removed ([Section 4.3](https://arxiv.org/html/2612.07455v1#S4.SS3)). "Look-alike" tasks resemble the lesson's tasks but do not need it.

| Version | Procedure started, matching tasks (48) | Solved | Procedure started, look-alikes (30) | Solved |
|---|---|---|---|---|
| No lesson | 21 | 23 | 7 | 21 |
| Full lesson | 43 | 32 | 6 | 21 |
| Condition removed | 40 | 33 | 23 | 16 |
| Procedure removed | 25 | 26 | 10 | 22 |

The behaviour changes are clear. The differences in solved tasks are within chance.

**Too narrow.** In coding benchmarks, lessons that a model could not trace to their source task beat those it could: 53.4% against 52.3% ([Table 4](https://arxiv.org/html/2604.14004v1#S4.T4), GPT-5-mini). A small difference. In the same study, raw runs from other benchmarks gave the smallest average gain and distilled insights the largest: 53.4% and 56.0%, against 52.3% with no memory ([Table 1](https://arxiv.org/html/2604.14004v1#S3.T1)). One agent copied an R file-writing recipe into a [C++ project](https://arxiv.org/html/2604.14004v1#A2.T9).

**Too broad.** When ReasoningBank lessons turned a success into a failure, the causes were distraction from the goal, trust in a wrong assumption, and stopping too early ([Table 1](https://arxiv.org/html/2601.22436v3#S5.T1)). ExpeL gives the agent every rule at every step; AutoGuide shows only rules that match the situation. On WebArena's Reddit tasks they solved 21.8% and 47.1% (GPT-4-turbo) ([Table 1](https://arxiv.org/html/2403.08978v2#S4.T1)).

**Distance matters.** S-Code's gain over no memory was 14.6 points on tasks with the same procedure, 7.6 on neighbouring ones and 0.0 in a new environment ([Section 4.5](https://arxiv.org/html/2612.07455v1#S4.SS5)). What does travel is working habits: check the output format, make small edits, test before you submit. Reusing an algorithm made up only [5.5% of gains](https://arxiv.org/html/2604.14004v1#S4.SS2.SSS1).

## 9. Storage

### 9.1 What one item looks like

| System | Fields | Size |
|---|---|---|
| ReasoningBank | `title`, `description` (when to use and not), `content` | 1 to 3 sentences |
| DualPM | `memory_type`, `title`, `content`, `evidence`, `applicability`, `confidence`, source ids ([list](https://arxiv.org/html/2611.33612v1#S2.SS1)) | About 5,000 tokens for 10 items |
| AutoManual | Rule type, content that starts with its scope, example, validation log ([list](https://arxiv.org/html/2405.16247v4#S3.SS3)) | At most 12 rules |
| Ratchet | `applies_when`, `key_insight`, `common_pitfalls`, `verify_before_returning`, `signals_match` ([prompt](https://github.com/amazon-science/Self-Evolving-Agents-Ratchet/blob/4401662ef477b8957580263323bc56d0c8fbf40a/skillevo/llm/prompts.py#L162-L168)) | 1,500 characters |
| S-Code | `lesson`, `applies`, failing check, excerpt, edited files, status ([Figure 2](https://arxiv.org/html/2612.07455v1#S3.SS1)) | About 81 tokens delivered |
| REM | Bug, error messages, root cause, fix approach, files, functions, tests ([Table 14](https://arxiv.org/html/2610.27377v1#A7.T14)) | About 270 tokens |

**The form changes the result.** REM gave Claude Sonnet 4.5 the *correct* related run for 99 bug-fixing tasks, in different forms ([Section 5](https://arxiv.org/html/2610.27377v1#S5.SS1)):

| Form | Solved | Share of names in it that the agent used ([Table 2](https://arxiv.org/html/2610.27377v1#S5.T2)) |
|---|---|---|
| No memory | 23 of 99 in the same batch | – |
| Prose summary | 23 | 45.7% |
| Laid out as localize, understand, fix, verify | 26 | 64.7% |

**An example is worth its tokens.** AutoManual without the example field fell from 97.4% to 92.7% ([Table 7](https://arxiv.org/html/2405.16247v4#A6.T7)). A validation log made almost no difference to results (97.0%), but helped the authors debug.

### 9.2 Layout, duplicates and growth

| Question | Options found |
|---|---|
| File layout | One text file per site (Agent Workflow Memory); one JSON line per task plus a file of embeddings, i.e. number vectors used to compare meaning (ReasoningBank); one bullet per line with an id (ACE); a skill folder with `references/` for rare cases ([Trace2Skill](https://arxiv.org/html/2603.25158v5#A3.SS3)) |
| Duplicates | Similarity over 0.80, keep the better one ([Agent KB](https://arxiv.org/html/2507.06229v5#S3.SS2)); over 0.90, merge (ACE); "do NOT duplicate" plus an automatic check (Ratchet) |
| Growth limit | 10 items per type (DualPM), 12 rules (AutoManual), 20 rules ([ExpeL](https://github.com/LeapLabTHU/ExpeL/blob/e41ec9a24823e7b560c561ab191441b56d9bcefc/configs/agent/expel.yaml#L4-L4)), 50 skills (Ratchet), none (ReasoningBank) |

**Do not let a model rewrite the whole store.** ACE recorded a store of 18,282 tokens shrinking to 122 in one rewrite. Accuracy went from 66.7% to 57.1%, below the 63.7% without any store ([Section 2.2](https://arxiv.org/html/2510.04618v3#S2.SS2)). Small edits instead of rewrites gave 76.2% against 67.3% on normal tasks ([Table 18](https://arxiv.org/html/2510.04618v3#A1.T18)). DualPM does rewrite its list, but the list is 10 items and every item names its parents.

**Is de-duplication needed?** Less than expected. Ratchet did as well or slightly better [without it](https://arxiv.org/html/2605.19576v3#S6.T1), because its writing guide already kept skills uniform. ACE's results moved between 73.9% and 78.6% across [thresholds](https://arxiv.org/html/2510.04618v3#A1.T20), with no pattern.

### 9.3 Gates, updates and deletion

A gate is a test that a lesson must pass before it is saved or changed.

| Study | Without | With |
|---|---|---|
| Skill-V: a change must not worsen past evidence ([Table 4](https://arxiv.org/html/2610.11781v1#S4.T4)) | 75.0% of ALFWorld tasks; 9 of 46 changes made some measure worse | 95.3% |
| Skill-V: only add, never revise ([Table 3](https://arxiv.org/html/2610.11781v1#S4.T3)) | Fixed skills: 73.4%. **Only adding: 68.8%** | Adding and revising: 95.3% |
| SkillOpt: accept an edit only if it improves separate tasks; ties lose ([Section 3.5](https://arxiv.org/html/2605.23904v2#S3.SS5)) | – | Final skills came from [1 to 4 accepted edits](https://arxiv.org/html/2605.23904v2#S4.SS4) |
| Ratchet: limit, retirement and a writing guide ([Table 1](https://arxiv.org/html/2605.19576v3#S6.T1)) | Skills written, never shown: +0.2 points | +32.8 points over 100 rounds |

Skill-V also trains the model itself, so its numbers do not carry over to a fixed model.

**Remember what you rejected.** SkillOpt keeps rejected edits and their score drop, so they are not proposed again. Without that list, results fell from 77.5% to 72.9% on spreadsheets ([Table 3](https://arxiv.org/html/2605.23904v2#S3.T3)).

**Deleting too early hurts.** Ratchet judged a skill after 100 uses. Lowered to 20 uses with a stricter threshold, it ended 1.9 points **below** its start, with 2 skills left. The experience-following study removed records whose later tasks went badly: this helped with a reliable judge (38.7% to 42.1% on medical records) and gave mixed results with a weak one ([Table 2](https://arxiv.org/html/2505.16067v2#S4.T2)).

**For a coding plugin** nothing will reach 100 uses quickly. Use counts can only *flag* an item for review (our inference).

**Conflicts.** The published answers are thin: keep the better entry (Agent KB), delete the contradicted one ([Training-Free GRPO](https://github.com/TencentCloudADP/youtu-agent/blob/4eb07aef1c7501b419a687adfafb630187b5c00c/utu/prompts/practice/experience.yaml#L199-L199)), or have a merger pick the one with "[stronger justification](https://arxiv.org/html/2603.25158v5#A9.SS3.SSS1)". EvoMemBench found that memory systems are [better at keeping than revising](https://arxiv.org/html/2605.18421v3#S5.SS2.SSS1) facts. I found no tested expiry date.

## 10. Retrieval and forced use

### 10.1 What is the query

| Query | Used by | Note |
|---|---|---|
| Task text, by similarity | ReasoningBank, Memp, S-Code | Default. Blind to what happens during the run |
| A plan the model writes first | [Memory Transfer Learning](https://arxiv.org/html/2604.14004v1#S3.SS2.SSS2) | For stores that hold no task text |
| Current situation | AutoGuide | A short description at each step |
| The action about to run | Forth-and-Back | Lessons are filed by action type |
| The failure text | [Agent KB](https://arxiv.org/html/2507.06229v5#S3.SS3) | Second lookup, after feedback |
| None: load everything | ACE, ExpeL, DualPM | Works while the store is small |

ExpeL compared queries for past runs: by task 59.0%, by current reasoning 48.5%, random 42.5% ([Table 3](https://arxiv.org/html/2308.10144v3#S5.T3)). On coding benchmarks, plain similarity (63.0%) beat model re-ranking (59.8%) and rewriting items for the task (60.8%) ([Table 7](https://arxiv.org/html/2604.14004v1#S4.T7)). **Contradiction:** in Agent KB, removing the rewriting step wiped out the whole gain (61.2% to 55.2%, [Table 3](https://arxiv.org/html/2507.06229v5#S4.T3)). Agent KB's entries are long plans from other tasks; the coding study's items are already short.

### 10.2 How many

| Study | Items: result |
|---|---|
| ReasoningBank, 187 shopping tasks ([C.1](https://arxiv.org/html/2509.25140v2#A3.SS1)) | 0: 39.0%, **1: 49.7%**, 2: 46.0%, 3: 45.5%, 4: 44.4%. One unit is a past task with up to 3 lessons |
| AutoGuide, WebShop ([Table 4](https://arxiv.org/html/2403.08978v2#S4.T4)) | 0: 30%, 1: 42%, 2: 46%, **3: 47%**, 5: 43% |
| Agent KB, GAIA ([4.3](https://arxiv.org/html/2507.06229v5#S4.SS3)) | Best at 3 |
| Memp ([Section 5](https://arxiv.org/html/2508.06433v4#S5)) | Rises, levels off, then falls |

### 10.3 When

- **Start only, or every step?** Neither. ExpWeaver let the agent ask for a lesson when it wanted one. This beat both fixed ways in almost all settings. In a trained small model the gap was 5.3 points over start-only and 8.0 over every-step ([Section 4.3](https://arxiv.org/html/2605.07164v1#S4.SS3)). Strong models almost never asked: [GPT-5.2 0.00 times](https://arxiv.org/html/2605.07164v1#S5.T1) per household task.
- **At the moment of trouble.** REM adds details when the first validation fails, then removes them after one use. The order of results is consistent (27.6% solved; 24.9% if left in context), but [not statistically clear](https://arxiv.org/html/2610.27377v1#S5.T3).
- **Just before a matching action.** Forth-and-Back's harness stops each proposed action that has lessons and asks for one review. Without the action lessons, solved shopping tasks fell from [50.3% to 46.0%](https://arxiv.org/html/2612.12383v1#S5.T4).

### 10.4 Why agents ignore lessons

**Study 1: do they use what they get?** MemUse followed every memory delivered in 8,000 runs of SWE-bench Verified with three memory products and one agent (GPT-6 Luna) ([Section 4.2](https://arxiv.org/html/2611.01718v1#S4.SS2)).

| What happened to delivered items | Range over the products |
|---|---|
| Not relevant | 71.5% to 98.6% |
| Relevant but unused | 51.3% to 79.7% |
| Acted on | 0.4% to 4.1% |

Solved tasks stayed within 0.4 points of no memory, while cost rose 8.8% to 293%. When an item was acted on, it usually helped: 421 helped, 16 harmed, of 714.

**Study 2: does the text matter?** Researchers replaced lessons with corrupted text, unrelated text or symbols ([Section 4](https://arxiv.org/html/2601.22436v3#S4)). In ReasoningBank and three other systems results barely changed. Replacing whole past *runs* did hurt. So agents copy examples and skim advice. In ReasoningBank, removing the lessons entirely did lower results: the block helped, but not through its exact content.

**Contradiction, and how we read it.** S-Code's lessons clearly changed behaviour ([8.2](#82-evidence-too-narrow-and-too-broad-both-hurt)). Its lessons were few (2 to 10 in the store), matched to the task, and contained a concrete procedure with a check to run. That suggests what makes a lesson usable: **one item, a clear match, an action to perform** (our inference).

### 10.5 Mechanisms that enforce, and ones that only ask

| Level | Mechanism | Agent can skip it? |
|---|---|---|
| **Ask** | "You can use it when you feel it's relevant" ([ReasoningBank](https://github.com/google-research/reasoning-bank/blob/ed80611788292ea739f1effd31f16c53823b8a0d/WebArena/agents/legacy/agent.py#L134-L135)) | Yes |
| **Ask, visibly** | Name the ids you used: ACE's `bullet_ids`; CLIN's "I used learning id(s):" ([prompt](https://arxiv.org/html/2310.10134v1#A1)) | Yes, but it leaves a trace that can be counted |
| **Insert** | The harness puts the text into the context | It must read it, not follow it |
| **Insert at the right moment** | At a matching action, file or failure | As above, with better aim |
| **Force a decision** | A separate review of the proposed action against the lessons (Forth-and-Back) | It must answer, and may answer "no lesson applies" |
| **Block** | A hook or test that stops the action | No |

**In Claude Code**, checked in the documentation:

| Need | Feature |
|---|---|
| Text at session start, with the prompt, or next to a tool result | [`additionalContext`](https://code.claude.com/docs/en/hooks#add-context-for-claude) from `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse` or `PostToolUseFailure` hooks. Over 10,000 characters it is replaced by a file path and a preview |
| Text when certain files are touched | A rule with [`paths:`](https://code.claude.com/docs/en/memory#path-specific-rules). Loads on Read, Write or Edit, and for `cat` or `head`; not for `sed -i` |
| Stop an action | A [`PreToolUse`](https://code.claude.com/docs/en/hooks#pretooluse) hook |
| Keep the agent working | A `Stop` hook that returns `decision: "block"` |

The documentation advises writing injected text as facts, not orders: text that looks like a system command "[can trigger Claude's prompt-injection defenses](https://code.claude.com/docs/en/hooks#add-context-for-claude)". It also says that `CLAUDE.md` and auto memory [are context, not enforcement](https://code.claude.com/docs/en/memory#claude-md-vs-auto-memory).

**Best enforcement: stop needing the lesson.** If it can be checked by a script, make it a test or a linter rule. See the [ladder in agent-docs-instructions.md](agent-docs-instructions.md#13-how-rules-are-added-checked-and-removed).

## 11. What works, what does not, and when

### 11.1 Overview

| Situation | Works | Does not work | Evidence |
|---|---|---|---|
| Same kind of failure returns in one project | Short lessons from proven repairs | – | [S-Code](https://arxiv.org/html/2612.07455v1#S4.SS2) |
| Fixing varied issues in many repositories | Small or no gain | General-purpose memory products | [MemUse](https://arxiv.org/html/2611.01718v1#S4.SS2), [MemDev-Bench](#113-by-task) |
| Web tasks on the same sites | Lessons and workflows; best with traced failures | Workflows on unseen or mixed sites | [Forth-and-Back](https://arxiv.org/html/2612.12383v1#S5.SS2), [ReasoningBank](https://arxiv.org/html/2509.25140v2#S4.T1) |
| One trick solves all tasks | Any memory: "Game of 24" went from 10% to 99% | – | [Dynamic Cheatsheet](https://arxiv.org/html/2504.07952v1#S3.T1) |
| No outside feedback | – | Bullets learned from the model's own opinion | [ACE Table 2](https://arxiv.org/html/2510.04618v3#S4.T2) |
| Easy tasks | Nothing to gain | Memory lowers results slightly | [EvoMemBench](https://arxiv.org/html/2605.18421v3#S5.SS2.SSS3) |
| Skills written before trying the task | – | 8.1 to 11.5 points **below** no skills | [SkillsBench](https://arxiv.org/html/2602.12670v4#A4.T6) |
| Generated `AGENTS.md` or `CLAUDE.md` overview | – | No clear effect on success, cost up 20% to 23% | [Evaluating AGENTS.md](https://arxiv.org/html/2602.11988v3#S4.SS2) |
| Several contradictory lessons at once | – | Results fall with each extra item | [10.2](#102-how-many) |

### 11.2 By model strength

**Strong models can lose.** REM gave the same lesson format to five models, 99 tasks each, one run per model ([Section 5.5](https://arxiv.org/html/2610.27377v1#S5.SS5)). The three that solved 31.3% or less alone gained 1.0 to 4.1 points. The two that solved over 47% lost 2.0 to 9.1 points under every memory setting; Opus 4.8 fell from 47.5% to 39.4% in the worst one. Even the correct related lesson did not help them. One run per model is weak evidence, but the direction was the same each time.

**Very weak models also struggle**, because they cannot write good lessons. In Dynamic Cheatsheet, GPT-4o-mini got worse on one maths exam (16.7% to 13.3%) while Claude 3.5 Sonnet doubled its score ([Table 3](https://arxiv.org/html/2504.07952v1#S4.T3), 30 questions, so one question is 3.3 points).

**Lessons move between models.** Memp's notes from GPT-4o raised Qwen2.5-14B by [5 points](https://arxiv.org/html/2508.06433v4#S5). On coding tasks both directions worked, but a model's own lessons were [usually best](https://arxiv.org/html/2604.14004v1#S4.T6).

### 11.3 By task

**Software tasks, the closest case to CEK.** MemDev-Bench gave Claude Code (with DeepSeek-V4-Flash) the history of real repositories, in order, and five memory products ([Section 4.1](https://arxiv.org/html/2610.27524v1#S4.SS1)).

| Tasks | No memory | With memory |
|---|---|---|
| 133 that usually fail without memory | 35.3% solved | 35.3% to 42.6% |
| 50 that usually succeed | 94.0% | 91.3% to 96.7% |

With unrelated history mixed in, more solvable tasks broke: 3.7% on average, against 2.5% with related history only. The usual reason was following an old solution [without checking that it fits](https://arxiv.org/html/2610.27524v1#S4.SS3). Memory helped most in finding the right lines *inside* a file.

**Household and tool tasks** gain more, because the same moves repeat. **No format wins everywhere:** in [EvoMemBench](https://arxiv.org/html/2605.18421v3#S5.T6) ACE scored 14% on a trading task where no memory scored 54%, yet was the best memory system for applying rule systems.

### 11.4 By amount of experience and cost

- **Gains come early.** Agent Workflow Memory improved mostly in the first [40 tasks](https://arxiv.org/html/2409.07429v1#S3.SS1.SSS2). DualPM's list was stable after [100 tasks](https://arxiv.org/html/2611.33612v1#S3.SS2).
- **Few lessons are enough.** S-Code's stores held 2 to 10.
- **Extraction is cheap, running is not.** ReasoningBank used 4.3% more tokens in total ([Table 5](https://arxiv.org/html/2509.25140v2#A3.T5)). DualPM about doubled weighted token use ([Table 5](https://arxiv.org/html/2611.33612v1#A4.T5)). Learning can also save: S-Code needed 22% to 23% fewer calls per solved task.
- **Optimizing one skill file by trial is expensive.** Three repositories cost [$2,014](https://arxiv.org/html/2609.12742v1#S4.T1). The better optimizer gained 4.9 points, not separable from chance.

## 12. Topics nobody asked about

**Poisoned lessons.** An attacker who only submits *tasks* can make an agent write a backdoor into its own skills: BadEvolve succeeded in 79.6% of triggered cases on average, while normal accuracy fell by 1.1 points ([Section 5.2](https://arxiv.org/html/2611.10542v1#S5.SS2.SSS1)). For a coding agent, issue text, web pages and tool output are such inputs. S-Code injects lessons as "[untrusted data, never as an instruction](https://arxiv.org/html/2612.07455v1#S3.SS1)", screens for secrets, and needs a person's approval. See also [Safety in agent-docs-memory-persona.md](agent-docs-memory-persona.md#11-safety).

**When to extract.** After each run is the common choice. DualPM works in batches of 20 tasks. Trace2Skill analyses runs in parallel and merges once: as good or better than one-by-one editing in most measures, in about [3 minutes instead of 60](https://arxiv.org/html/2603.25158v5#S4.T4). Doing it in the same context has a price: in SkillsBench, writing skills [crowded out the task itself](https://arxiv.org/html/2602.12670v4#A4.SS6.SSS1).

**Cold start.** Learning online after a warm-up on training tasks scored 59.5% against 56.1% without ([ACE, Table 3](https://arxiv.org/html/2510.04618v3#S4.T3)). For a project, reviewed git history or existing rules could serve as the start (our inference).

**Skills nobody opens.** In the same SkillsBench audit, 10 of 12 checked runs never opened the generated skills.

**Measuring a memory.** Success rates hide what happens. Use three levels:

1. *Per item:* shown, used, helped, hurt. Ratchet's judge has four labels, including "[inapplicable](https://github.com/amazon-science/Self-Evolving-Agents-Ratchet/blob/4401662ef477b8957580263323bc56d0c8fbf40a/skillevo/llm/prompts.py#L93-L95)" for a wrong pick.
2. *Per task:* rescued and broken, counted separately (MemDev-Bench).
3. *Controls:* no memory, **and** an unrelated lesson of the same length. Without the second you cannot tell content from "more text".

**Fixing the harness instead.** One project had a model analyse failed computer-use runs and propose code changes to the agent, lightly checked by people. Success rose from 42.3% to 48.9% ([paper](https://arxiv.org/html/2606.31270v1)). Its loop detector is a lesson turned into a mechanism.

## 13. Contradictions and weak spots

| Question | Side A | Side B | Likely reason |
|---|---|---|---|
| Is memory useful for coding? | S-Code: +10.6 to +12.0 points | MemUse: within 0.4 points. MemDev-Bench: up to +7.3 on hard tasks, losses on easy ones | S-Code's tasks were built to recur; its lessons were proven and few |
| Summaries or raw runs? | Whole runs are what agents really follow ([faithfulness study](https://arxiv.org/html/2601.22436v3#S4)). They also cut steps by about 34% ([MemDev-Bench](https://arxiv.org/html/2610.27524v1#S4.SS4)) | Insights transfer better between benchmarks ([4.3](https://arxiv.org/html/2604.14004v1#S4.SS3)). Raw runs did not help in REM | Raw runs help on near-identical tasks. Distance favours short lessons |
| Does a judge's accuracy matter? | ReasoningBank: little between 70% and 90% | Experience-following study: decisive | Short lessons against copied runs |
| ReasoningBank against ACE | ReasoningBank best on tool tasks: 68.5% average against 43.0% ([copied into Table 4](https://arxiv.org/html/2611.33612v1#S3.T4)) | ACE best on applying rule systems | ACE loads everything; one bad playbook sinks a domain |
| Does the wording of the extraction prompt matter? | AutoManual's case-specific prompts: 93.8% to 97.4% | `AGENTS.md` generation prompts: [no consistent winner](https://arxiv.org/html/2602.11988v3#S4.SS4) | The first changes *what may be saved*; the second only the style |

**Weak spots of the whole field**

- Most systems were tested by their own authors. Independent tests (EvoMemBench, MemUse, MemDev-Bench) show smaller gains.
- Benchmarks repeat tasks from templates. Real projects repeat less.
- Test sets are small. S-Code, REM and the repository-skill study say openly that parts of their gains may be chance.
- Nobody tested months of use, code that changes under the lessons, or teams.
- I found no study of a learning plugin inside Claude Code with frontier Claude models that measured solved tasks over real work.
