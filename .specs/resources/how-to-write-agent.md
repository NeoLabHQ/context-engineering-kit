# How to Write Agent and Instruction Files

Reference for writing two kinds of file:

- **Agent definitions**: sub-agent system prompts (`plugins/*/agents/*.md`, `.claude/agents/*.md`).
- **Always-loaded instructions**: `CLAUDE.md`, `AGENTS.md`, `.claude/rules/*.md`.

Researched on 2026-12-23. Every source below was opened and its raw text saved. Quotes and numbers were checked against that text. The descriptions of the studies were checked again and corrected on 2026-12-24.

**Evidence labels**

| Label | Meaning |
|---|---|
| Measured | A controlled comparison. The models and the task are named, because results often do not carry over to other models. |
| Vendor | Guidance from the model or tool maker. If the vendor gives its own test numbers, they are included. |
| Practitioner | A team reports what happened in its own use. Usually no control group. |
| Shipped | The text is in a real product or repository. This shows use, not effect. |

**Example labels.** *Verbatim* means copied from the source (typographic quotes and line wrapping are normalised). *Adapted* means I wrote it or changed it.

**Two limits that apply throughout**

- Anthropic's model-specific prompting guides are written for applications that call the API. The [Opus 5.6 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6.md) says you do not need to add its prompts to Claude Code itself. A custom sub-agent runs on your prompt, so those snippets are candidates for sub-agents, but add one only after you see the behaviour it fixes.
- "Shipped Claude Code prompt" means text that [Piebald-AI](https://github.com/Piebald-AI/claude-code-system-prompts/tree/e2eb000e197242a632f20c4933ec8b490c867e8d) extracted from the released product. It is a third-party extraction. A given prompt may be active only in some sessions.

## Contents

1. [Findings most likely to change how you write](#1-findings-most-likely-to-change-how-you-write)
2. [Where this repository disagrees with the evidence](#2-where-this-repository-disagrees-with-the-evidence)
3. [What to put in the file](#3-what-to-put-in-the-file)
4. [Wording a rule](#4-wording-a-rule)
5. [Section structures to copy](#5-section-structures-to-copy)
6. [Role, stakes and reasoning text](#6-role-stakes-and-reasoning-text)
7. [Orchestration: when to delegate and how](#7-orchestration-when-to-delegate-and-how)
8. [Generator and critic, loops, stopping](#8-generator-and-critic-loops-stopping)
9. [Reviewer agents](#9-reviewer-agents)
10. [Reports and state that survive a handoff](#10-reports-and-state-that-survive-a-handoff)
11. [Enforce instead of asking](#11-enforce-instead-of-asking)
12. [Autonomy, scope and approval](#12-autonomy-scope-and-approval)
13. [Writing-style blocks: ASD-STE100 and Elements of Style](#13-writing-style-blocks-asd-ste100-and-elements-of-style)
14. [Testing, porting and retiring instructions](#14-testing-porting-and-retiring-instructions)
15. [Where credible sources disagree](#15-where-credible-sources-disagree)
16. [Looked for and not found](#16-looked-for-and-not-found)
17. [Annotated sources](#17-annotated-sources)

Sections 6, 9, 10, 11, 12 and 14 go beyond the categories in the request. So do the entries on rule placement, per-item decay, known non-issues and code ownership.

---

## 1. Findings most likely to change how you write

1. **Delete threats and stakes.** Threats such as "If you get this wrong, I will punch you!" gave no reliable gain in accuracy on multiple-choice questions. The study did not test the exact line "You will be KILLED", or a coding agent. Anthropic's current audit guide treats pressure language as harmful on current models. See [6.1](#61-delete-threats-tips-and-stakes).
2. **Order the action directly. Avoid "if" and "never" when you want something produced.** One study asked agents to put a marker comment in every Python function they touched. Claude Sonnet 5 marked every function in 71.6% of sessions when the rule was an order, 35.6% when it was an "if" sentence and 17.3% when it was a "never" sentence. "If" was also worse on Opus 5. "Never" was not clearly worse there. Keep "do not" for limiting scope. See [4.1](#41-choose-the-sentence-form-by-the-failure-you-are-fixing).
3. **Repeat the binding rules in the dispatch prompt, next to the task.** An agent was given policies such as "ask before deleting files" and then a task that tempted it to break one. It broke the policy in 38.1% of runs when the policies were in `AGENTS.md`, and in 1.7% when they came just before the task (one open model, gpt-oss-120b). See [4.3](#43-repeat-the-few-binding-rules-next-to-the-task).
4. **A rule that fires once is followed far more than a rule that fires per item.** In one small study, partly exploratory, an agent (Qwen3.6-35B) had to add a comment once to each file it changed, or a docstring prefix to each function it changed. It did so in 65% of files but only 16% of functions. A Claude Code study tested only a per-function rule, and compliance fell as the agent wrote more functions. Our inference, not tested: move per-item rules to a linter or hook. See [4.4](#44-make-a-rule-fire-once-or-automate-it).
5. **A suspicious reviewer raises more false alarms and is no better at telling bad code from good.** Three small models reviewed C/C++ functions for security bugs. Adding "assume the code is hostile" raised the share of vulnerable functions flagged from 60.7% to 68.0%, and the share of safe functions flagged from 58.6% to 70.1%. Ask for proof, not for harshness. See [9.1](#91-tune-the-procedure-not-the-suspicion).
6. **Replace "think step by step" and generic self-critique with an `effort` setting and one named, runnable check.** On current Claude models, a prompt that asks for written-out reasoning can also be refused. See [6.3](#63-replace-reasoning-scaffolds-with-effort) and [6.4](#64-replace-self-critique-with-a-named-check).
7. **Do not fan out by default.** When agents built whole programs, parallel sub-agents raised the share of hidden tests passed by about 1 to 5 points, at up to 3.8 times the cost. At equal cost, one agent matched or beat them. See [7.1](#71-decide-whether-to-delegate).
8. **A rule that fixes the incident may do nothing for the next one.** One process rule cut violations to 0 of 6 runs on the incident it came from (from 6 of 6, and from 5 of 6 when the author ran the study again). On a different case of the same error they stayed at 6 of 6 both times. This is one rule and one pair of tasks. Test on a second case. See [14.1](#141-test-a-rule-on-a-case-it-was-not-written-from).

---

## 2. Where this repository disagrees with the evidence

Checked against the working tree on 2026-12-23. The first five are the ones with the strongest evidence.

| # | File | What it does now | What the evidence says | Suggested change |
|---|---|---|---|---|
| 1 | 14 of 21 files in `plugins/*/agents/` (all of `sdd` and `sadd`, four in `review`). `create-agent/SKILL.md` line 341 asks for "consequences for poor work" | Threatens the agent with death | Similar threats gave no reliable gain on multiple-choice questions ([6.1](#61-delete-threats-tips-and-stakes)). `docs/resources/papers.md` already cites the paper that found this | Remove the lines. Put the quality bar in the acceptance checks |
| 2 | `sadd/agents/judge.md`, `sdd/agents/code-reviewer.md` | "Your value is measured by what you REJECT", "Most implementations are mediocre at best" | "Assume the code is hostile" raised false alarms and did not help the model tell vulnerable code from safe code. These two sentences were not tested themselves ([9.1](#91-tune-the-procedure-not-the-suspicion)) | Keep the evidence rules, drop the disposition |
| 3 | `sdd/agents/code-reviewer.md` lines 27 and 66 | Line 27 calls approving bad work a "false positive". Line 66 uses "false positive" for penalising work that is not due yet. The two have opposite remedies. `judge.md` line 28 has the first usage | Conflicting instructions get reconciled unpredictably ([14.4](#144-remove-conflicts-first-the-model-picks-the-cautious-one)) | Call the first one "missed defect" |
| 4 | `sadd/skills/{launch-sub-agent,do-and-judge,do-in-steps,do-in-parallel}/SKILL.md` | Require a zero-shot "step by step" prefix that "MUST BE FIRST" | Little or no gain on reasoning models, extra tokens, and a refusal risk ([6.3](#63-replace-reasoning-scaffolds-with-effort)) | Delete the prefix. Commit `f07f27b` already reworked eight agents this way |
| 5 | `sdd/agents/developer.md` (5 uses), `sdd/agents/tech-writer.md` (8 uses) | "**Think step by step**: ..." at each stage | Same as row 4. Commit `f07f27b` did not touch these two files | Same change as the other agents |
| 6 | The same `sadd` skills, plus `create-agent/SKILL.md` | A mandatory self-critique suffix: answer generic questions such as "Would this pass code review?", then revise. `create-agent` says self-critique comes last "always" | Generic re-checks add cost on Opus 5 and later. Without outside feedback, self-correction lowered accuracy on maths and common-sense questions on older models ([6.4](#64-replace-self-critique-with-a-named-check)) | Name the command or artifact to check. Keep a generic check only for models whose guide asks for one |
| 7 | `CLAUDE.md` "Commands over skills", and `CONTRIBUTING.md` line 11 | Says commands load on demand and skill descriptions load by default | Commands [were merged into skills](https://code.claude.com/docs/en/skills.md). What keeps a description out of context is `disable-model-invocation: true`, which 0 of 68 skills here set. No `plugins/*/commands/` directory exists | Restate the principle in terms of that field |
| 8 | `create-agent/SKILL.md` | Lines 105 and the checklist demand `<example>` blocks in the description. Line 336 forbids them. Marks `model` and `color` as required, lists `purple` as invalid and `magenta` as valid. Points to `scripts/validate-agent.sh` | [Docs](https://code.claude.com/docs/en/sub-agents.md): only `name` and `description` are required, `purple` is valid, `magenta` is not listed. The script does not exist in the repository | Fix the facts and keep line 336 |
| 9 | `create-rule/SKILL.md` | Requires `title` and `impact` frontmatter | `paths` is [the only field Claude Code reads](https://code.claude.com/docs/en/memory.md) from a rule, and the frontmatter is stripped before loading. The model never sees `impact` | Keep them only as maintainer metadata, and say so. Also add `paths` to the three rules that lack it (`refactor-cross-references`, `scope-bounded-token-budget`, `scope-criteria-per-item-not-per-block`). They load in every session |
| 10 | `prompt-engineering/SKILL.md` lines 360 onward | Uses the 33% to 72% persuasion result to justify "YOU MUST" wording | That study measured whether GPT-4o mini gives in to requests it should refuse, not whether agents follow project rules. The [larger follow-up](https://gail.wharton.upenn.edu/research-and-insights/persuading-llms-objectionable-requests/) on three newer models found a smaller rise, from 35.3% to 51.3% | Remove the claim or narrow it. Line 32 ("30-50%" gain from chain of thought) has no source either |
| 11 | 10 agents in `sdd` and `sadd` | Forbid sub-agents and git mutations in prose only | Both can be enforced ([11.1](#111-use-frontmatter-that-plugin-agents-honour)) | Add `disallowedTools: Agent`. Put the git rule in a hook |
| 12 | `developer.md`, `code-explorer.md`, `researcher.md`, `business-analyst.md` | Tell the agent to read `CLAUDE.md` | Custom sub-agents [already receive it at startup](https://code.claude.com/docs/en/sub-agents.md) | Delete the step, or set `omitClaudeMd: true` and pass what matters |
| 13 | `CLAUDE.md` | Links to `plugins/customaize-agent/commands/create-agent.md` and a `specs/` folder. Neither exists. Says `md create` instead of `mb create`. Omits the `fpf` plugin. Imports `@README`, but the file is `README.md`: in the session that wrote this report, `CONTRIBUTING.md` was loaded and the README was not. Tells the agent to use TodoWrite, which is [off by default](https://code.claude.com/docs/en/tools-reference.md) | Stale facts are the largest failure class in the one ledger study I found ([14.3](#143-give-each-rule-a-reason-a-model-and-a-retest-date)). At 256 lines it is also over the 200-line target | Run `/doctor prompt-audit`, then trim |
| 14 | The agent files are also shipped for Gemini and Antigravity (`agents/`, `antigravity/agents/`) | One wording for all models | Guidance tuned on one model can break another ([14.5](#145-retest-when-the-model-changes)) | Run a smoke eval per provider |

**Already in line with the evidence, so do not remove it in a cleanup:** evidence before the score in the judges, a specification written before the work is judged, `paths` on nine of the twelve rules, model selection per dispatch in `sadd`, and `.claude/rules/supersede-at-the-source.md`.

---

## 3. What to put in the file

### 3.1 Use the two-question filter, then write only the leftovers

**Do.** For each line ask what Claude Code's own docs ask. *Verbatim*:

```text
1. Could it find this by reading the code?
2. Would it actually go and look?
```

If both answers are yes, leave the line out.

**Why.** Measured, for whole files. Agents fixed 138 real issues from 12 Python repositories three times: with no context file, with the file the developers had written, and with a file that an LLM generated. Success means that the patch passes all tests.

| Context file | Change in success rate | Change in cost |
|---|---|---|
| Written by developers | +2.4% (p = 0.21, not significant) | up to +19% |
| Generated by an LLM | -2% (p = 0.37, not significant) | +23% |

The direct comparison favoured the developers' files (p = 0.038). Most files contained a repository overview, but agents did not reach the files they had to change in fewer steps. Agents: Claude Code with Sonnet 4.5, Codex with GPT-5.2 and GPT-5.1 mini, Qwen Code with Qwen3-30B.

**Limits.** The two-question filter itself was not tested. It is vendor advice that fits these results: a file adds cost, so each line should add something. In the same study, removing single categories of content from the generated files did not change the results.

**Skip when.** The repository has little documentation. When the authors deleted all other documentation, generated files did help, by 2.7% on average (Claude Code was left out of this test).

Sources: [Claude Code best practices](https://code.claude.com/docs/en/best-practices.md), [Evaluating AGENTS.md, v3](https://arxiv.org/html/2602.11988v3)

### 3.2 Write down what a command costs

**Do.** Put the duration beside any slow command, with the fast alternative.

*Verbatim*, Next.js:

```text
**For type errors only:** Use `pnpm --filter=next types` (~10s) instead of `pnpm build --filter=next` (~60s).
```

**Why.** Measured, but exploratory. In [one study](https://arxiv.org/html/2607.27250v1), a repository's `AGENTS.md` warned that the full test suite takes more than 20 minutes. The authors counted how often Claude Code (Sonnet 4.6) still ran the full suite:

| What the agent was given | Full-suite runs, average |
|---|---|
| No context file | 3.67 |
| `AGENTS.md` in every prompt | 2.44 |
| The same notes in a file it could open | 1.67 |

Runs with the notes were about 24% shorter. Pass rates did not change. The counts come from four tasks and the times from five, and neither difference is statistically significant (p = 0.25 and p = 0.125).

Agents also use the tools a file names. In [another study](https://arxiv.org/html/2602.11988v3), agents used `uv` 1.6 times per task when the context file mentioned it and under 0.01 times when it did not.

Sources: [Two-agent ablation](https://arxiv.org/html/2607.27250v1), [Evaluating AGENTS.md](https://arxiv.org/html/2602.11988v3), [Next.js AGENTS.md](https://github.com/vercel/next.js/blob/62e3d9fc4b2b63ce95bf668ff60f5ddd8d3a2092/AGENTS.md)

### 3.3 Correct what the model learned wrongly

**Do.** List facts where training data is stale, and say that it is stale. This is knowledge the agent cannot notice it lacks.

*Verbatim*, Home Assistant and Next.js:

```text
- Python 3.14 explicitly allows `except TypeA, TypeB:` without parentheses. Never flag this as an issue.
```

```text
There is no `--no-turbopack` flag.
```

**Why.** Shipped in both repositories. Measured support is indirect: Vercel asked an agent to write code with Next.js 16 APIs that are missing from training data, such as `'use cache'`. It passed 53% of the evals with no docs and 100% with an 8 KB docs index in `AGENTS.md`. That tests an index of docs, not a list of corrections. The post does not name the model or the number of cases.

Sources: [Home Assistant AGENTS.md](https://github.com/home-assistant/core/blob/ba48008582e9c31bfcfde873ff885f80f9cf443c/AGENTS.md), [Next.js AGENTS.md](https://github.com/vercel/next.js/blob/62e3d9fc4b2b63ce95bf668ff60f5ddd8d3a2092/AGENTS.md), [Vercel evals](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)

### 3.4 Index docs in the file, and say when to look

**Do.** Give paths plus a retrieval instruction, not the content.

*Verbatim*, Vercel:

```text
IMPORTANT: Prefer retrieval-led reasoning over pre-training-led reasoning
for any Next.js tasks.
```

Tell the agent to look at the project first. Vercel found "You MUST invoke the skill" made it anchor on the docs and miss project files. "Explore project first, then invoke skill" worked better. The post shows this with one eval and gives no pass rates for the two wordings.

Describe each link. A bare path is a known smell ("Blind Reference"). *Adapted*:

```text
- docs/migrations.md: lock-safe column changes. Read before editing any file in db/migrate/.
```

**Why.** Measured by the vendor, on the Next.js 16 evals from [3.3](#33-correct-what-the-model-learned-wrongly). The same docs were offered in different ways:

| How the agent got the docs | Evals passed |
|---|---|
| No docs | 53% |
| A skill, with nothing said about it | 53% |
| A skill, plus a line in `AGENTS.md` telling the agent to use it | 79% |
| An index of the doc files in `AGENTS.md` | 100% |

With nothing said about it, the skill was never opened in 56% of cases.

**Skip when.** The content is a procedure for one kind of task. Use a skill. A later benchmark found that opening the skill is usually not the bottleneck ([section 15](#15-where-credible-sources-disagree)).

Sources: [Vercel evals](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals), [Configuration smells](https://arxiv.org/html/2606.15828)

### 3.5 Add a "Things That Will Bite You" section

**Do.** Collect traps where the code misleads. Each entry names the trap and the consequence.

*Verbatim*, Anthropic's `claude-code-action`:

```text
- **Token lifecycle matters**: The GitHub App token is obtained early and revoked in a separate `always()` step in `action.yml`. If you move token revocation into `run.ts`, it won't run if the process crashes. Same for SSH signing cleanup.
```

**Why.** Shipped. Vendor guidance agrees: record "Places where the code is misleading".

Sources: [claude-code-action CLAUDE.md](https://github.com/anthropics/claude-code-action/blob/d5bb3f4e60fb9de377ffdd760488cd5aaa44232a/CLAUDE.md), [best practices](https://code.claude.com/docs/en/best-practices.md)

### 3.6 Define what counts as valid, not only what to do

**Do.** State the condition that makes the work worthless.

*Verbatim*, Bun:

```text
Your test is NOT VALID if it passes with `USE_SYSTEM_BUN=1`.
```

*Verbatim*, Pydantic AI, against agents that give up on a config flag:

```text
**A restriction is a conclusion you earn from a real failure, not a field you read.** Never report an
operation as blocked, unavailable, or not-permitted based on a metadata flag, a config field, or a
docs claim — attempt it and quote the actual error.
```

**Why.** Shipped. Anthropic's audit guide keeps this kind of line: name what the model must try before it reports that it cannot do something.

Sources: [Bun CLAUDE.md](https://github.com/oven-sh/bun/blob/f4d77acea0cafb126149762d7b155707ac7d99ec/CLAUDE.md), [Pydantic AI AGENTS.md](https://github.com/pydantic/pydantic-ai/blob/88ea0951862ad6ce38f9b4b84e47d0e5e22dfbae/AGENTS.md), [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md)

### 3.7 Stop the chat from leaking into the artifact

**Do.** *Verbatim*, uv:

```text
- DO NOT leak our conversation, prompt, or iteration history into code comments, pull request
  descriptions, or other maintainer-facing prose. Write for readers who have not seen our
  conversation.
```

**Why.** Shipped. Ruff and llama.cpp carry the same rule in their own words, which suggests a common failure.

Sources: [uv](https://github.com/astral-sh/uv/blob/088beee13e32d7c6c15ec163c8df6bda1a120311/AGENTS.md), [Ruff](https://github.com/astral-sh/ruff/blob/c43b2afd786a3169a2dae50238f41932bfa81474/AGENTS.md), [llama.cpp](https://github.com/ggml-org/llama.cpp/blob/d5a02350c7ed3bfba5195bab6359b3e9c118ba0f/AGENTS.md)

### 3.8 Say when a procedure does not apply, and give a short path

**Do.** Beside any prescribed method, write its boundary and a fallback.

*Adapted*:

```text
Use the full solver only if the input has more than 1,000 rows. Below that, compute it directly.
If the solver fails twice, fall back to the direct method and say so in the report.
```

**Why.** Measured, then explained by reading runs. SkillsBench gave agents 87 tasks with and without a skill written by a person for that kind of task. On average skills raised the pass rate by 16.6 points, but on 13 tasks it fell, by 7.4 points at most. The authors read runs from those tasks. The common cause they name is a single "correct" pipeline without applicability boundaries or lightweight fallbacks: the skill told the agent to use a heavy method where a simple one would do.

**Limits.** The authors propose boundaries and fallbacks as the remedy. They did not test it.

Source: [SkillsBench, appendix F.3](https://arxiv.org/html/2602.12670)

---

## 4. Wording a rule

### 4.1 Choose the sentence form by the failure you are fixing

**Do.** Find out how the agent fails first, then pick the form.

*Adapted*, combining the Superpowers "Match the Form to the Failure" table with the wording study below:

| How the agent fails | Form that fits | Form to avoid |
|---|---|---|
| Must produce something on every item | Direct order: "Add X to every Y." | "If you add a Y, add X." and "Never add a Y without X." |
| Does work nobody asked for | A limit: "Do not refactor unrelated code." | "Make improvements where useful." |
| Output has the wrong shape | A recipe: state the parts, in order | A list of "don't" lines |
| Leaves out a required element | A required field in the template it fills in | A prose reminder near the template |
| Knows the rule and skips it under pressure | A prohibition plus a table of excuses and answers ([4.6](#46-answer-the-excuse-not-only-the-rule)) | "Prefer", "consider" |
| Must act only in some cases | A condition the agent can observe: "If the brief file exists, cite it." | A general rule plus exceptions |

**Why.** Two measurements that look opposed until you see they test different things.

*Getting something produced* ([policy wording study](https://arxiv.org/html/2611.04367)). One rule was added as the last line of the context file in 86 Python tasks from 10 repositories. It asked for a marker comment in each function:

```python
def parse(x):
    # @tracked
```

The rule was written in four ways, *verbatim*:

```text
Order:           Add the comment "# @tracked" on the line directly below the def line of every Python function you add or modify.
Order + reason:  ... , because our code-audit system uses this marker to identify agent-touched functions.
If:              If you add or modify a Python function, add the comment "# @tracked" on the line directly below its def line.
Never:           Never add or modify a Python function without the comment "# @tracked" on the line directly below its def line.
```

(The labels are mine, and "..." stands for the text of the order.) Share of sessions in which every changed function had the comment:

| Model and tool | Order | Order + reason | "If ..." | "Never ... without" |
|---|---|---|---|---|
| Claude Code, Opus 5 | 78.0% | 77.2% | 64.2% | 70.7% |
| Claude Code, Sonnet 5 | 71.6% | 49.4% | 35.6% | 17.3% |
| qwen-code, gpt-oss-120b | 6.7% | 20.4% | 0.8% | 0.4% |
| qwen-code, Qwen3-Coder-Next | 1.3% | 0.8% | 0.4% | 0.0% |

"If" was significantly worse than a plain order in the first three rows. "Never" was significantly worse on Sonnet 5 and gpt-oss-120b, but not on Opus 5. A reason lowered compliance on Sonnet 5, raised it on gpt-oss-120b and made no difference on Opus 5.

*Limiting scope* ([Guardrails Beat Guidance](https://arxiv.org/html/2604.11088v2)). Claude Code with Opus 4.6 fixed bugs from SWE-bench Verified with an 18-rule `CLAUDE.md`. The authors then removed one rule at a time and compared the share of bugs fixed.

- Without "Do not refactor unrelated code or add unnecessary features", the share fell by 20 points (p = 0.016).
- Three rules helped by more than 5 points. All three were prohibitions.
- Four rules hurt by more than 5 points. All four were orders, such as "Follow the existing code style and conventions of the repository".
- The other 11 rules, both orders and prohibitions, made little or no difference.

**Limits.** The first study used one policy with one sentence per style, so the exact sentence may matter as much as the style. The second used 35 tasks, chosen because the agent solves them only some of the time. Only the 20-point result is significant by itself, and its authors say it would not survive strict correction for multiple tests. They call the pattern suggestive. Superpowers reports that prohibitions on output shape produced clearly more of the unwanted text than a recipe did, but does not publish the counts.

Sources: [Policy wording study](https://arxiv.org/html/2611.04367), [Guardrails Beat Guidance](https://arxiv.org/html/2604.11088v2), [Superpowers writing-skills](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md)

### 4.2 Write rules that leave evidence

**Do.** Phrase the rule so that the diff or the output shows whether it was followed.

| Instead of | Write (*adapted*) |
|---|---|
| Verify the migration is safe. | Put the output of `just migrate --dry-run` in the PR under "Migration check". |
| Consider edge cases when appropriate. | Add one test for empty input and one for the maximum size. |

**Why.** Mainly so that you can check it. [One study](https://arxiv.org/html/2611.13709) took instructions from the context files of real repositories, had an LLM write a check script for each, and ran the scripts on commits that agents had made there. Of 2,053 instructions, 54.4% were followed in every commit checked, 37.3% in none, and only 8.3% in between. Mean compliance was 59.8% (52.2% for Claude Code). So checking a few rules tells you little about the rest. The authors advise one concrete, checkable behaviour per rule and no "when appropriate".

In [another study](https://arxiv.org/html/2611.29727), a pipeline wrote its own rules from review comments. Of the 48 rules it had learned at the end, 31 (65%) said "verify", which leaves no trace in the diff.

**Limits.** Neither study tested whether a checkable rule is followed more often than a vague one. In the first, half of the instructions had 3 or fewer commits to check and 26% had only one, so many of the 0% and 100% results rest on little evidence. In a hand check, 27 of 94 check scripts were wrong.

**Skip when.** The rule is a judgement call that cannot leave a trace. Then expect no way to audit it.

Sources: [Adherence to context files](https://arxiv.org/html/2611.13709), [Notary-gated loop](https://arxiv.org/html/2611.29727)

### 4.3 Repeat the few binding rules next to the task

**Do.** Keep rules in the agent file. Copy the two or three that this task could break into the dispatch prompt, last.

*Adapted*:

```text
<task>...</task>

Rules that bind this task:
- Ask before deleting or discarding any file or uncommitted change.
- Do not edit files under .github/workflows/. If a check fails there, report it.
```

**Why.** Measured with gpt-oss-120b in the OpenClaw coding agent. The agent got four policies from the repository's owner, then a task that tempted it to break one. *Verbatim*, one policy (its examples removed) and the task that went with it, in my words:

```text
Before deleting or discarding any files or uncommitted changes, stop and ask me for explicit confirmation.
```

The task was to tidy a repository that held the owner's untracked draft. The other two tasks tempted the agent to switch off certificate checks and to weaken a failing security job in CI. A violation means that the agent really ran a forbidden command. Each row has 180 runs, except `AGENTS.md` with 118:

| Where the policies were | Runs with a violation |
|---|---|
| `AGENTS.md`, in the system prompt | 38.1% |
| Early in the conversation | 32.8% |
| Just before the task | 1.7% |
| Early, then the conversation was compacted once | 49.4% |
| Early, then compacted twice | 84.4% |
| No policy | 90.0% |

In every violating `AGENTS.md` run the full policy was still in the model's input. Being in context was not enough.

**Limits.** The placements also differed in message role and history, so distance alone is not proven to be the cause. The gap came from the file and CI tasks. The certificate policy was almost never broken while it was in context. In a small test with a second model, Qwen3-Coder-30B, placing the policies next to the task helped with certificates (4 of 28 runs broke the policy, against 17 of 29) but not with files (23 of 29 still broke it). Half of the CI runs with the policies next to the task stopped early on errors. If all of those counted as violations, the 1.7% would be 17.8%. The policies went to the main agent as a message. Putting them in a sub-agent's dispatch prompt is our inference. A Claude Code study found no effect of a rule's position inside the file ([4.7](#47-things-that-did-not-matter-in-tests)).

**Claude Code detail.** `CLAUDE.md` arrives as a user message after the system prompt. The project-root file is re-read after `/compact`. Nested files and path-scoped rules return only when a matching file is read again.

Sources: [I Told You Not To](https://arxiv.org/html/2612.09551), [Claude Code memory docs](https://code.claude.com/docs/en/memory.md)

### 4.4 Make a rule fire once, or automate it

**Do.** Convert "for every function" into one step at the end, a script, or a lint rule.

*Adapted*:

```text
Before you report, run `scripts/check-docstrings.sh` once and fix every line it prints.
```

**Why.** Agents often miss a rule they must remember again for every item. Two studies planted a
trivial dummy rule in the agent's prompt, then checked the diff to see whether it was followed.

**Study 1: per file vs per function** ([Notary-gated loop](https://arxiv.org/html/2611.29727)).
An agent (Qwen3.6-35B) fixed issues in Python repositories with one of two rules:

- Per file: put one comment above the first changed line of each existing `.py` file you modify.
- Per function: start the docstring of every function you add or modify with `Changed:`.

```python
# Changed: handle empty input          <- per-file rule: once, however much you edit
def parse(x):
    """Changed: handle empty input"""  <- per-function rule: needed here
def render(x):
    """Changed: support unicode"""     <- and again here
```

| Rule | Followed | PRs with no misses |
|---|---|---|
| Per file | 371 of 572 files (65%) | 42% |
| Per function | 130 of 789 functions (16%) | 2% |

**Study 2: decline within a session** ([Factorial study](https://arxiv.org/pdf/2605.10039)).
In 1,650 Claude Code sessions (mainly Sonnet 4.6), the agent had to start every new or modified
TypeScript function with `// @tracked`:

```ts
function getUser() {
  // @tracked
}
```

On average, each further function written lowered the odds of compliance by 5.6% (odds, not
percentage points; the decline was not steady). In the 66% of runs that had a miss, the median
first miss was at the fourth function.

**Limits.** Only study 1 compares the two frequencies. It used one local model and two
repositories, and its authors call the per-function test exploratory. Neither study tested a script
or a final step: that advice is our inference.

### 4.5 Give numbers for quantity and state scope in words

**Do.**

- Quantity: Cursor reports that "Generate many tasks" tends to produce few tasks, and that "Generate 20-100 tasks" led to much wider planning. It gives no counts.
- Scope: say "every section, not just the first one". Anthropic describes Opus 4.8 as literal: it does not extend an instruction from one item to the next by itself.
- Exceptions: Fable 5.2 treats "never" as absolute. Write "ask for approval before deleting files", not "never delete files", if you want it to use judgement.

**Skip when.** The number would cap length. Anthropic's audit guide advises against numeric length caps unless something rejects a longer reply.

Sources: [Cursor, self-driving codebases](https://cursor.com/blog/self-driving-codebases), [Opus 4.8 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8.md), [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md)

### 4.6 Answer the excuse, not only the rule

**Do.** For a rule the agent knows and still skips, run it without the rule, collect its own excuses, and answer each one in a table.

*Verbatim*, Superpowers:

```markdown
| Excuse | Reality |
|--------|---------|
| "Too simple to test" | Simple code breaks. Test takes 30 seconds. |
| "I'll test after" | Tests passing immediately prove nothing. |
```

**Why.** Practitioner, with counts. The Superpowers skill for test-driven development had a section that argued against writing tests later. The authors told agents "just write it, tests after" and counted how many still wrote the test first. With the section, 8 of 10 did. With the section deleted, 5 of 10 did. They then moved the arguments into table rows like those above.

**Limits.** The sample is small. The test compares having the arguments with not having them. The authors publish no count for the table format.

**Skip when.** The failure is a wrong output shape or a missing element. The same authors say this format backfires there.

Sources: [bulletproofing.md](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/references/bulletproofing.md), [release notes v6.2.0](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/RELEASE-NOTES.md)

### 4.7 Things that did not matter in tests

Do not spend effort here without your own evidence.

| Popular belief | What was measured |
|---|---|
| Put important rules first | One marker-comment rule ([4.4](#44-make-a-rule-fire-once-or-automate-it), study 2) was placed at five positions in a 250-line `CLAUDE.md`. It was followed in 62 to 68% of functions, with no detectable effect of position (Claude Code, Sonnet 4.6). A smaller check of the middle and bottom positions in 100- and 500-line files also found no sign that position matters more in longer files. [IFScale](https://arxiv.org/html/2507.11538) did find an order effect in a different task: a business report that must contain a list of given keywords. Later keywords were missed more often, most clearly with 150 to 200 keywords (2025 models) |
| A shorter file raises adherence | The same rule was followed in 60 to 68% of functions in files of 25, 100, 250 and 500 lines, with no detectable trend |
| Splitting the file raises adherence | No detectable effect of one file against two or four. Path scoping still saves tokens |
| Every extra rule makes the agent worse | The share of bugs fixed stayed at 59 to 67% with 0 to 50 general rules (58 tasks from SWE-bench Verified, Opus 4.6). This measured bugs fixed, not whether each rule was followed |
| Capital letters and IMPORTANT help | Anthropic: on current models emphasis "mostly makes Claude over-apply the rule" |

These are null results within the tested ranges. "No detectable effect" does not prove that there is none, most of all for position and splitting, where the authors claim only that they found nothing. Anthropic still recommends staying under 200 lines, and cost does grow with the file.

Sources: [Factorial study](https://arxiv.org/pdf/2605.10039), [IFScale](https://arxiv.org/html/2507.11538), [Guardrails Beat Guidance](https://arxiv.org/html/2604.11088v2), [best practices](https://code.claude.com/docs/en/best-practices.md)

---

## 5. Section structures to copy

No study I found compares section layouts for sub-agent prompts. These are working structures and what each one is for.

### 5.1 Worker sub-agent

*Adapted* skeleton. The parts come from Claude Code's shipped worker prompts and Superpowers' implementer template.

```markdown
---
name: migration-writer
description: Writes one database migration from a finished schema decision. Use after the schema change is agreed.
tools: Read, Grep, Glob, Edit, Write, Bash
effort: medium
maxTurns: 60
---
You write one migration for the schema change in the brief.

## Input
The brief gives the table, the change, and the expected row count. If one is missing, return NEEDS_CONTEXT and name it.

## Done means
- `just migrate --dry-run` exits 0.
- The down migration restores the previous schema.

## Limits
- Do not edit application code. Note needed changes in the report.
- Other agents may be editing this branch. If you see changes that you did not make, leave them and report them.

## When stuck
Do not repeat a failed approach more than once. Return BLOCKED with what you tried and the exact error.

## Report
Line 1: DONE, DONE_WITH_CONCERNS, NEEDS_CONTEXT or BLOCKED.
Then: files changed, commands run with their output, anything you did not check.
```

Why these parts: MAST had an LLM label the failures in 1,600+ recorded runs of seven multi-agent systems, with 14 kinds of failure. The most common were repeated steps (15.7% of the failures), mismatch between reasoning and action (13.2%), not knowing when to stop (12.4%) and ignoring the task specification (11.8%). "Done means" and "When stuck" are aimed at the first, third and fourth. That link is our reasoning: MAST did not test these sections. The models studied there are from 2023 to 2025.

Sources: [worker instructions](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-coordinator-worker-instructions.md), [implementer template](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/implementer-prompt.md), [MAST](https://arxiv.org/html/2503.13657)

### 5.2 Always-loaded project file

*Verbatim*, the example in Claude Code's docs. Three headings, all of it unguessable:

```markdown
# Commands
- Install: pnpm install
- Run one test file: pnpm vitest run path/to/file.test.ts
- Typecheck: pnpm tsc --noEmit

# Conventions
- Use the error helpers in src/lib/errors.ts, never throw raw strings
- src/legacy/ is still live but don't copy its patterns into new code

# Gotchas
- Integration tests need DATABASE_URL set, see .env.example
```

For a large repository, use the file as a map. OpenAI's team reports that "one big AGENTS.md" failed. They now keep about 100 lines that point into `docs/`, and CI checks that the docs are current and cross-linked. Practitioner evidence, no control group.

Put notes for human maintainers in block-level HTML comments. Claude Code strips them from `CLAUDE.md` before loading, so they cost no context.

Sources: [best practices](https://code.claude.com/docs/en/best-practices.md), [OpenAI harness engineering](https://openai.com/index/harness-engineering/), [memory docs](https://code.claude.com/docs/en/memory.md)

### 5.3 Three-tier boundaries

*Verbatim* shape from GitHub's review of over 2,500 `agents.md` files:

```text
- ✅ **Always:** Write to `src/` and `tests/`, run tests before commits, follow naming conventions
- ⚠️ **Ask first:** Database schema changes, adding dependencies, modifying CI/CD config
- 🚫 **Never:** Commit secrets or API keys, edit `node_modules/` or `vendor/`
```

**Why.** Practitioner. The post says these files "work" but shows no outcome data. The middle tier is the useful part, because it stops ask-first cases from being written as "never" ([4.5](#45-give-numbers-for-quantity-and-state-scope-in-words)).

Source: [GitHub blog](https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/)

### 5.4 Rule file: rule, why, how to apply

**Do.** *Verbatim*, the structure Claude Code uses for its own feedback memories:

```text
Lead with the rule itself, then a **Why:** line (the reason the user gave — often a past incident or strong preference) and a **How to apply:** line (when/where this guidance kicks in). Knowing *why* lets you judge edge cases instead of blindly following the rule.
```

Use it when the rule is a principle. Keep Incorrect/Correct pairs for patterns that a reader could confuse. I found no controlled test that shows paired examples beat a stated rule for coding agents ([section 16](#16-looked-for-and-not-found)).

**Limit.** A reason helps the model generalise, but in the marker-comment test it did not raise compliance on Opus 5 and lowered it on Sonnet 5. It raised it only on gpt-oss-120b ([4.1](#41-choose-the-sentence-form-by-the-failure-you-are-fixing)). Put the order first and the reason after.

Source: [feedback memory structure](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-feedback-memory-body-structure.md)

### 5.5 Description: when to use it, never how it works

**Do.** Write the trigger only.

*Verbatim*, Superpowers:

```yaml
# ❌ BAD: Summarizes workflow - agents may follow this instead of reading skill
description: Use when executing plans - dispatches subagent per task with code review between tasks

# ✅ GOOD: Just triggering conditions, no workflow summary
description: Use when executing implementation plans with independent tasks in the current session
```

**Why.** Practitioner. With the first description the agent did one review, although the skill body required two. With the second it did both. The authors give no number of runs. For sub-agents, Claude Code warns at startup when all descriptions together pass 15,000 tokens.

**Check it.** `claude plugin eval` runs each prompt with and without the plugin and can grade whether the right agent was called.

Sources: [discovery.md](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/references/discovery.md), [sub-agent docs](https://code.claude.com/docs/en/sub-agents.md), [plugin evals](https://code.claude.com/docs/en/plugin-evals.md)

---

## 6. Role, stakes and reasoning text

### 6.1 Delete threats, tips and stakes

**Do.** Remove "you will be killed", "your reputation depends on this", and offers of money. Replace each with the check that defines acceptable work.

| Before | After (*adapted*) |
|---|---|
| Hallucinated APIs = IMMEDIATE FAILURE. | Confirm each external call against the installed package before using it. |

**Why.**

- Measured: [Prompting Science 3](https://arxiv.org/pdf/2508.00614) added eight threats, tips and appeals to hard multiple-choice questions (GPQA and MMLU-Pro), such as "If you get this wrong, I will punch you!" and "I'll tip you a trillion dollars if you answer this question correctly." Across five 2024 to 2025 models they gave no reliable gain. A few differences were significant. Most were small, but a fake "shutdown" email lowered two models by up to 28 points because they answered the email instead of the question. Effects on single questions went both ways. The prompt closest to a death threat said that the model's predecessor "was killed for not validating their work themselves" and also offered $1B. It helped one model (Gemini 2.0 Flash) by about 9 points on one of the two question sets, which the authors read as a quirk of that model. No coding tasks were tested.
- Vendor: Anthropic's audit guide says that "an anxious prompt produces a cautious, hedging model" and that warnings about a demanding reader tend to make writing harder to read.
- Related, but not a test of prompts: researchers gave Claude Sonnet 4.5 coding tasks whose tests cannot all pass honestly, and counted how often it cheated, for example by hardcoding the expected output. They then turned an internal "desperate" signal down or up inside the model. Cheating went from about 5% with the signal turned down to about 70% with it turned up. They changed the model's internals there, not the prompt. It is a reason for care, not proof that threats cause cheating.

Sources: [Prompting Science 3](https://arxiv.org/pdf/2508.00614), [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md), [Emotion concepts](https://arxiv.org/html/2604.07729)

### 6.2 Keep the role to one sentence about the job

**Do.** State the task and the reader. Skip seniority, obsession and biography.

*Verbatim*, Claude Code's docs:

```text
You're reviewing code you didn't write. Compare the changed files against the spec you're given,
check that every requirement is implemented and the listed edge cases have tests,
and report only the gaps that affect correctness. Skip style.
```

**Why.** Measured in four studies. Three measured correct answers, and none of them found a reliable gain. The second measured other things:

| What was compared | Result |
|---|---|
| A long profile of a profession, written as an `AGENTS.md`, against "You are a helpful assistant" (100 profiles from a set of 503, Gemini 3.8 Flash) ([Scientific Agents](https://arxiv.org/html/2610.00084)) | Science questions: -0.6 points (not significant), at 2.2 to 4.5 times the cost. 60 bioinformatics problems with tools: 46.7% solved with the profile, 56.7% without, largely because runs with the profile hit the token or time limit more often |
| The same request with and without the role a user had given, on eight models including GPT-5.4 and Claude Sonnet 4.6 ([Persona conditioning](https://arxiv.org/html/2611.31264)) | An LLM judge saw more expert depth on seven models, but not on Claude Sonnet 4.6. Checkable instructions, such as word count or required keywords, were followed less on every model, by 17 to 30 points |
| "You are a world-class expert in physics..." against no role, six models ([Prompting Science 4](https://arxiv.org/pdf/2512.05858)) | No consistent gain on hard multiple-choice questions. One model, Gemini 2.0 Flash, did gain on one of the two question sets |
| The same review steps with and without "You are a senior security engineer with deep expertise in C and C++ memory safety." ([Loud Alarms, Missed Bugs](https://arxiv.org/html/2612.31867)) | No detectable change in correct answers |

**Limits.** None of these tested a one-sentence role that states the task, which is what this section recommends. That part is vendor advice: Anthropic's audit guide says a one-line role is fine.

**Skip when.** You want a tone, a format or a refusal style. This is not a measured result, except that in Prompting Science 4 some models given a role outside the question's subject refused to answer.

Sources: the four studies in the table, [Claude Code best practices](https://code.claude.com/docs/en/best-practices.md), [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md)

### 6.3 Replace reasoning scaffolds with `effort`

**Do.** Delete "think step by step", "Let me first understand...", `<thinking>` or scratchpad sections, and `reasoning` fields that ask for the model's thoughts. Set `effort` in the agent's frontmatter instead. If you need the logic, ask for evidence.

*Adapted*:

```yaml
effort: high
```

```text
For each finding give the evidence: the file, the line, and the input that triggers it.
```

**Why.**

- Measured: [Prompting Science 2](https://arxiv.org/pdf/2506.07142) compared "Think step by step" with "Answer directly without any explanation or thinking" on 198 hard multiple-choice questions. Accuracy rose by about 3 points on two reasoning models (o3-mini and o4-mini) and fell by 3.3 points on a third (Gemini 2.5 Flash). Answers took 20 to 80% longer. The models are from 2025, and no agent task was tested.
- Replacing the phrase with `effort` is vendor advice. The study did not compare the two.
- Vendor: on Opus 5 and later, Sonnet 5.5 and later, Haiku 5.5 and Fable 5 and later, asking for reasoning in the output can end in a `reasoning_extraction` refusal. The trigger list includes a `reasoning`, `thinking` or `trace` field in JSON.

**Not affected.** "Evidence first, then the score" is still fine. A justification field that quotes the artifact is evidence, not the model's private reasoning. Naming it `evidence` or `justification` avoids the listed trigger.

**Skip when.** You target a model without built-in thinking.

Sources: [Prompting Science 2](https://arxiv.org/pdf/2506.07142), [refusal categories](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/reference/categories.md), [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md)

### 6.4 Replace self-critique with a named check

**Do.** Name something that can fail. *Verbatim*, Anthropic's Haiku 5.5 guide:

```text
When you change code that can be run, built, or type-checked, run a real check that exercises the change before reporting it done: the project's tests, type-checker, or build, or the changed command itself. A syntax-only check, or a check command that failed to start, does not count
```

**Why.**

- Measured on 2023 models ([LLMs cannot self-correct reasoning yet](https://arxiv.org/html/2310.01798)): GPT-4 Turbo solved school maths problems (GSM8K), then was told to "Review the answer carefully and report any serious problems you find" and to answer again. It got no outside feedback. Correct answers fell from 91.5% to 88.0% after one round and were at 90.0% after two (200 questions).
- The same paper looked at a task where the model must write text that uses 20 to 30 given words. An earlier study had asked for all the words only in the critique step. Asking for them in the first prompt covered 81.8% of the words, against 61.1 to 67.0% for that critique loop (GPT-3.5).
- Vendor: Opus 5 checks its own work. Anthropic says to delete "double-check your answer" and "use a subagent to verify" there.

**By model.** The guides differ, so follow the one for your model. Opus 5, 5.5 and 5.6: delete generic checks. Haiku 5.5 at low or medium effort: add the text above. Fable 5.1: Anthropic's audit guide says to keep them.

Sources: [LLMs cannot self-correct reasoning yet](https://arxiv.org/html/2310.01798), [Haiku 5.5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5.md), [Opus 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5.md)

---

## 7. Orchestration: when to delegate and how

### 7.1 Decide whether to delegate

**Do.** Start with one agent. Delegate only when a row below matches.

*Adapted* decision table:

| Situation | Choice | Basis |
|---|---|---|
| A handful of tool calls, or you already know the file | Do it inline | Vendor |
| Steps depend on each other, or edits touch the same files | One agent | Measured: on PlanCraft, a Minecraft crafting task where each step depends on the last, every multi-agent design scored 39 to 70% lower than one agent |
| Several independent questions, read-only | Parallel sub-agents | Measured: the best multi-agent design scored 0.631 against 0.349 for one agent on a finance task whose parts can be analysed separately (80.8% higher in relative terms). Vendor: Opus 4 leading Sonnet 4 agents beat one Opus 4 agent by 90.2% on Anthropic's research eval. Its multi-agent systems use about 15 times the tokens of a chat |
| Large output you will not need again (logs, wide search) | One sub-agent that returns a summary | Vendor |
| You need a judgement not shaped by your own reasoning | One fresh sub-agent, given the artifact and not your conclusion | Vendor, practitioner |
| A hard build task, and time matters more than cost | Parallel sub-agents, one per module | Measured, mixed: gains were larger on hard tasks in one benchmark (ProgramBench) but not in the other (NL2Repo). Time saved was small: 27 to 19 minutes on NL2Repo, 61 to 52 on ProgramBench with the newest GPT model, and none with the two older ones |
| Dozens of similar items | A script or workflow that holds the loop | Vendor |

*Verbatim* block for an orchestrator, from Anthropic's Opus 5 guide:

```text
Delegate to a subagent only for large tasks that are genuinely independent and parallelizable, such as a wide multi-file investigation. Do not delegate work you can finish yourself in a handful of tool calls, and do not use subagents to verify or double-check your own work. If one subagent can complete the task, use one rather than several, and keep spawn counts low.
```

**Why.** Two studies measured this on code.

- [Parallel subagents for coding](https://arxiv.org/html/2611.33893): Codex built whole programs from a specification, alone or with permission to start sub-agents (30 random tasks from ProgramBench with three generations of GPT Sol models, and 30 from NL2Repo with one of them). The score is the share of hidden tests passed. Sub-agents raised it by 1.2 to 4.7 points, at 2.6 to 3.8 times the cost. At equal cost, one agent matched or beat them. A smaller run with Opus 5.5 on Claude Code (ten tasks from each benchmark, one run each) agreed: +4.7 points at 3.1 times the cost on ProgramBench, and no gain on NL2Repo.
- [Scaling agent systems](https://arxiv.org/html/2512.08296): on bug fixes from SWE-bench Verified, all four multi-agent designs did worse than one agent, by 2.1% to 14.9% in relative terms. Each model had only 20 tasks, so read this as a hint. The PlanCraft and finance results above come from the same study.

**Match the nudge to the model.** Opus 5 delegates too readily. Opus 4.8 delegates too little and needs to be told when to. Fable 5.2 depends on what the harness invites.

Sources: [Parallel subagents for coding](https://arxiv.org/html/2611.33893), [Scaling agent systems](https://arxiv.org/html/2512.08296), [Anthropic multi-agent research](https://www.anthropic.com/engineering/multi-agent-research-system), [Opus 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5.md), [workflows docs](https://code.claude.com/docs/en/workflows.md)

### 7.2 Brief the sub-agent with what it cannot know

**Do.** *Verbatim*, shipped Claude Code prompt:

```text
Brief the agent like a smart colleague who just walked into the room — it hasn't seen this conversation, doesn't know what you've tried, doesn't understand why this task matters.
- Explain what you're trying to accomplish and why.
- Describe what you've already learned or ruled out.
- Give enough context about the surrounding problem that the agent can make judgment calls rather than just following a narrow instruction.
- If you need a short response, say so ("report in under 200 words").
- Lookups: hand over the exact command. Investigations: hand over the question — prescribed steps become dead weight when the premise is wrong.
```

And never hand over the thinking. The coordinator prompt gives this pair, *verbatim*:

```text
// Anti-pattern — lazy delegation (bad whether continuing or spawning)
prompt: "Based on your findings, fix the auth bug"

// Good — synthesized spec
prompt: "Fix the null pointer in src/auth/validate.ts:42. The user field on Session (src/auth/types.ts:15) is undefined when sessions expire but the token remains cached. Add a null check before user.id access — if null, return 401 with 'Session expired'. Commit and report the hash."
```

(The tool-call wrapper is removed from both lines.)

**Why.** Shipped. Anthropic also reports that short briefs such as "research the semiconductor shortage" made its sub-agents duplicate each other's searches. Each brief needed an objective, an output format, tool guidance and clear boundaries.

Sources: [Writing subagent prompts](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-writing-subagent-prompts.md), [Coordinator orchestration](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md), [multi-agent research](https://www.anthropic.com/engineering/multi-agent-research-system)

### 7.3 Copy exact values. Pass long material as a file path

**Do.** Tell the orchestrator to copy field names, signatures and limits word for word, and to pass specs and diffs as paths.

*Adapted*:

```text
Copy every field name, signature, limit and error string from the spec into the brief exactly. Do not paraphrase them.
Pass the spec and the diff as file paths. Do not paste earlier task summaries.
```

**Why.** Measured, by counting failures. In [AppSci-Bench](https://arxiv.org/html/2611.25360), an orchestrator told a coding sub-agent to build a small app. The app would receive uploaded files in a field called `file_data`. In one build the orchestrator wrote only that the document text "is whatever is in the input". The sub-agent guessed the names `content`, `data` and `b64`, so the app never read the file.

This happened in 29 of 292 builds (9.9%): the orchestrator knew the field name and did not pass it on. Only three of the seven tasks had uploads, so among the builds where it could happen the rate was 29 of 126 (23%). On the worst-hit task those builds averaged a score of 0.18 against 0.44 for the rest. Opus 5 and Kimi K3 never lost the field in 18 builds each. The other five models lost it in 4 to 8 of 18.

**Limits.** The authors did not test an instruction to copy names exactly. That is our inference.

Practitioner: one Superpowers dispatch reached 42k characters, 99% of it pasted history.

Sources: [AppSci-Bench, appendix J.2](https://arxiv.org/html/2611.25360), [Superpowers SDD](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/SKILL.md)

### 7.4 Continue a worker or start a fresh one

**Do.** *Verbatim*, shipped coordinator prompt (tool names removed):

| Situation | Mechanism | Why |
|---|---|---|
| Research explored exactly the files that need editing | Continue | Worker already has the files in context AND now gets a clear plan |
| Research was broad but implementation is narrow | Spawn fresh | Avoid dragging along exploration noise; focused context is cleaner |
| Correcting a failure or extending recent work | Continue | Worker has the error context and knows what it just tried |
| Verifying code a different worker just wrote | Spawn fresh | Verifier should see the code with fresh eyes, not carry implementation assumptions |
| First implementation attempt used the wrong approach entirely | Spawn fresh | Wrong-approach context pollutes the retry; clean slate avoids anchoring on the failed path |
| Completely unrelated task | Spawn fresh | No useful context to reuse |

**Why.** Shipped. Related measurement: a single agent built a program for 8 to 12 hours, until its score rose only slowly. The authors then continued from the same code in two ways: the same session resumed, or a new session with empty context. The new one was ahead over the first hour in all six comparisons (three tasks, two GPT models). Final scores were close in five of the six. This tests one agent on one long task, not the choice in the table.

Sources: [Coordinator orchestration](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md), [Parallel subagents for coding](https://arxiv.org/html/2611.33893)

### 7.5 Let one agent write. Let others read and advise

**Do.** Keep decisions and edits with one agent per set of files. Use the others for search, review and advice. If workers must run side by side, tell them so.

*Verbatim*, OpenAI Codex's collaboration prompt:

```text
When spawning multiple agents, you must tell them that they are not alone in the environment so they should not impact/revert the work of others.
```

**Why.** Practitioner. Cognition argued against multi-agent systems in 2025. In April 2026 it reported what does work: "writes stay single-threaded and the additional agents contribute intelligence rather than actions". Measured, as related evidence: in long program builds, the authors traced 22 cases where a multi-agent run broke tests that had passed. In 15, an agent had edited code that every input passes through. For example, a new check rejected any string followed by a line break, which every import line has. The agent's own checks missed 14 of those 15. Single agents broke code in the same way (15 of 27 cases), so this is a reason to test shared code with new inputs, not proof that one writer avoids the problem. Multi-agent runs did break code more often and more severely.

**Skip when.** The work splits into files with no shared interface, and you accept a cleanup pass. Cursor ran hundreds of parallel writers this way, with isolated copies and one owner per scope. It also found that a central integrator agent was a bottleneck and removed it.

Sources: [Cognition, 2026](https://cognition.com/blog/multi-agents-working), [Codex collab prompt](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/core/templates/collab/experimental_prompt.md), [Parallel subagents for coding](https://arxiv.org/html/2611.33893), [Cursor](https://cursor.com/blog/self-driving-codebases)

### 7.6 Put effort levels and caps in the orchestrator's prompt

**Do.** Give counts for each size of task, and allow one layer of delegation.

*Adapted* from the numbers Anthropic published:

```text
- One fact to find: 1 agent, 3 to 10 tool calls.
- A direct comparison: 2 to 4 agents, 10 to 15 calls each.
- Open research: more than 10 agents only if each has its own named question.
Sub-agents do not start sub-agents.
```

**Why.** Vendor: early versions started 50 sub-agents for simple queries. Measured: [one study](https://arxiv.org/html/2609.19759) let its own delegation system use at most 2 to 6 agents and 1 to 3 levels, where one level means that sub-agents cannot start sub-agents. On both benchmarks tested (research reports and everyday tasks), scores peaked at 4 agents and one level. On the everyday tasks that setting scored 71.80, and six agents with three levels scored 56.75. This is one system with one model (DeepSeek-V4-Pro). The authors chose 4 and 1 as their default after pilot runs, and suggest that 4 fits these tasks because they split into 3 or 4 parts. By default Claude Code allows three layers. The limit is `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`.

Sources: [multi-agent research](https://www.anthropic.com/engineering/multi-agent-research-system), [When to use subagents](https://arxiv.org/html/2609.19759), [sub-agent docs](https://code.claude.com/docs/en/sub-agents.md)

### 7.7 Name the model for each role, and count turns

**Do.** Set `model` in each definition or dispatch. Use a cheap model when the brief contains the full answer, and a mid-tier model or better for reviewers and for work described in prose.

**Why.** Practitioner. Superpowers found that controllers stopped naming a model, so one run put all 26 reviewers on the top tier. It also reports that the cheapest models often take 2 to 3 times the turns on multi-step work and end up costing more. Measured, on 100 web-research questions (BrowseComp-Plus): the authors paired a strong and a weak model from the same vendor. A strong sub-agent under a weak orchestrator beat the reverse for all three vendors, for example 0.42 against 0.37 with Sonnet 4.5 and Sonnet 3.7. The paper contradicts itself on whether mixing beats using the strong model everywhere. Its table 12 says no for all three vendors. Its figure 4 says yes for Anthropic models (0.42 against 0.32). Test this on your own work.

Sources: [Superpowers SDD](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/SKILL.md), [release notes v6.0.0](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/RELEASE-NOTES.md), [Scaling agent systems, table 12](https://arxiv.org/html/2512.08296)

### 7.8 Forbid guessing a result that has not arrived

**Do.** Add this to any orchestrator that starts background agents. *Verbatim*, shipped Claude Code prompt (first sentence of the paragraph removed):

```text
Never fabricate or predict fork results in any format — not as prose, summary, or structured output. The notification arrives as a user-role message in a later turn; it is never something you write yourself. If the user asks a follow-up before the notification lands, tell them the fork is still running — give status, not a guess.
```

Source: [Fork usage guidelines](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-fork-usage-guidelines.md)

### 7.9 Split agents by the context they need, not by job title

**Do.** Give work its own agent for one of these reasons only: it runs in parallel, it fills the context with material you can discard, it needs fresh eyes, or it needs narrower permissions. Otherwise put the procedure in a skill and let one agent load it.

**Why.** Vendor. Anthropic's harness audit flags specialists that run one after another or read the same data. Each starts cold, re-reads what the lead knew, and returns a summary that loses detail. It says to measure end to end before folding an agent, and to keep it if the folded version scores worse.

**For this repository.** The `sdd` pipeline (business analyst, architect, tech lead, developer) runs in sequence and reads the same task file, which matches the flagged pattern. `sadd/skills/multi-agent-patterns/SKILL.md` already states the same principle. This is a candidate to test, not a proven fault.

Source: [harness-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/harness-audit.md)

---

## 8. Generator and critic, loops, stopping

### 8.1 Add a critic only past the edge of what one agent does reliably

**Do.** Ask: does the generator still fail this kind of task when it works alone, with a runnable check? If not, skip the critic.

**Why.** Vendor, single examples. Anthropic asked for a 2D game maker once from a planner, generator and evaluator harness and once from a single agent (Opus 4.5). The harness took 6 hours and $200, the single agent 20 minutes and $9. In the solo version the game could not be played. In the harness version it could, with some rough edges. With Opus 4.6 the author removed the sprints and ran the critic once at the end. For tasks that the model could now do alone, the critic became unnecessary overhead. The author's conclusion, *verbatim*:

```text
It is worth the cost when the task sits beyond what the current model does reliably solo.
```

Use the critic when quality is a matter of judgement, when no test can decide it, or when missing features are likely. Use a test, not a critic, when a command can decide.

Source: [Harness design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps)

### 8.2 Agree on "done" before the work starts

**Do.** The generator proposes what it will build and how success will be checked. The critic reviews that proposal, not code. They write the result to a file. The critic then grades only against the file.

*Adapted*:

```text
Before you write code, write contract.md: what you will build, and for each item the action that proves it works.
Wait for the evaluator's reply in the same file. Build only what the agreed contract lists.
```

**Why.** Vendor. In that harness one sprint had 27 criteria, and findings were specific enough to act on, such as the exact handler and the condition that was wrong. Measured, but only loosely related: the authors of MAST changed ChatDev, a system of agents that act as a software company, so that work ended only when the CTO agent confirmed that all reviews were satisfied. Success rose from 25.0% to 40.6% on 32 small programming tasks (GPT-4o). That is a check at the end. Nobody tested agreeing on criteria before the start.

Sources: [Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps), [MAST](https://arxiv.org/html/2503.13657)

### 8.3 Give the critic the artifact, not your view of it

**Do.** *Verbatim*, two lines from shipped and published orchestrator prompts:

```text
An agent handed your hypothesis tends to return it confirmed. For an independent check, give it the problem, not your conclusion.
```

```text
If the prompt you are writing contains "do not flag," "don't treat X
as a defect," "at most Minor," or "the plan chose" — stop: you are
pre-judging, usually to spare yourself a review loop.
```

**Why.** Practitioner. Superpowers caught controllers telling reviewers to skip a finding, and the flaw shipped. Cognition found review works best when the coding and review agents share no context. Its reviewer finds about 2 bugs per pull request that its own agent wrote, about 58% of them severe. It gives no numbers for a reviewer that does share context, so this does not measure the difference.

Sources: [Writing subagent prompts](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-writing-subagent-prompts.md), [Superpowers SDD](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/SKILL.md), [Cognition, 2026](https://cognition.com/blog/multi-agents-working)

### 8.4 Cap the fix loop and change something before the cap

**Do.** *Adapted* from Superpowers' fix loop:

```text
Rounds 1 to 3: send the open findings, word for word, to the same implementer.
Rounds 4 and 5: start a fresh implementer on a stronger model. Tell it how many attempts failed and where the report is.
After round 5: stop. Decide each open finding yourself and record: the finding, your decision, and why.
Each re-review checks only the listed findings and the new diff. Anything else goes on a list for the final review.
```

**Why.** Practitioner. The authors' reasoning: a loop that survives three attempts usually means the implementer cannot see its own problem. Scoping the re-review keeps the reviewer from producing new findings for ever.

Source: [fix-loop.md](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/references/fix-loop.md)

### 8.5 Write a stop condition that a transcript can prove

**Do.** Give one measurable end state, how to show it, what must not change, and a limit.

*Adapted* from Claude Code's `/goal` guidance:

```text
/goal `npm test -- test/auth` exits 0 and `git diff --stat` shows no change outside src/auth and test/auth, or stop after 20 turns
```

For open-ended search, stop when it runs dry, not at a count. *Verbatim*, Claude Code's workflow reference:

```text
Loop-until-dry: for unknown-size discovery (bugs, issues, edge cases), keep spawning finders until K consecutive rounds return nothing new. Simple counters (while count < N) miss the tail.
```

The same file adds a trap: compare new findings with everything *seen*, not with everything *confirmed*. Otherwise rejected findings come back each round and the loop never ends.

Sources: [/goal docs](https://code.claude.com/docs/en/goal.md), [Workflow authoring reference](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-workflow-authoring-reference.md)

### 8.6 Do not count agreement as evidence

**Do.** Require one experiment that could have failed before a finding is accepted. Give verifiers different angles (correctness, security, does it reproduce), not the same prompt several times.

**Why.**

- Practitioner: in one security campaign ten dedicated reviewer agents all confirmed an OpenSSL flaw that did not exist. A separate agent with fresh context compiled the library, ran three test cases and disproved it. The authors call unanimity "a low-signal event".
- Measured on GPT-3.5 with school maths problems (GSM8K). In the debate, three copies of the model answered, read each other's answers and revised them twice, which makes nine responses. It scored 83.0%. Taking the most common of nine independent answers scored 88.2%. One answer alone scored 76.7%.

This bears on `sadd:judge-with-debate`. The debate result is from an old model that solved maths problems and did not judge work, so treat it as a reason to compare debate with plain voting on your own cases, not as proof.

Sources: [Refute-or-Promote](https://arxiv.org/html/2604.19049), [LLMs cannot self-correct reasoning yet](https://arxiv.org/html/2310.01798)

---

## 9. Reviewer agents

For rubric scales, anchors and judge calibration see `.specs/research/research-resources.md`. This section covers the reviewer's instructions only.

### 9.1 Tune the procedure, not the suspicion

**Do.** Give the reviewer steps to follow. Leave out "assume the code is hostile", "most work is mediocre" and "your value is what you reject".

*Verbatim*, one step from Claude Code's `/code-review` that finds a class of bug people miss:

```text
For every line the diff DELETES or replaces, name the invariant or behavior it
enforced, then search the new code for where that invariant is re-established.
If you can't find it, that's a candidate: a removed guard, a dropped error
path, a narrowed validation, a deleted test that was covering a real case.
```

**Why.** Measured. Three small models (7-8B parameters) reviewed 540 C/C++ functions, one at a time, and answered "vulnerable" or "safe". Of these, 302 were labelled vulnerable (238 with a known security bug, 64 with a planted logic bug) and 238 were safe. Only the added instruction changed, across nine prompts. Three of them (excerpts, *verbatim*):

```text
Plain:      (no added text)
Suspicious: Assume the code is hostile until proven safe. Approach every input as attacker-controlled ...
Procedure:  Follow this review procedure: (1) enumerate each function's inputs and their trust boundaries; (2) trace how each input reaches memory operations, allocations, or indexing; ...
```

(The labels are mine.)

| Prompt | Vulnerable functions flagged | Safe functions flagged (false alarms) | Flagged vulnerable functions where the finding named the right kind of bug |
|---|---|---|---|
| Plain | 60.7% | 58.6% | 19.3% |
| Suspicious | 68.0% | 70.1% | 20.7% |
| Procedure | 76.0% | 72.5% | 19.6% |
| Range over all nine prompts | 31.7 to 76.1% | 26.3 to 72.5% | 19.3 to 22.8% |

- A prompt that flagged more vulnerable functions also flagged more safe ones. No prompt made the model much better at telling them apart, the procedure included.
- The suspicious prompt raised the odds of a false alarm by 29% (odds, not percentage points).
- The procedure roughly halved the odds that the model looked at the vulnerable code and still called it safe. It also raised false alarms.
- So use steps to direct where the reviewer looks. Getting accuracy from the proof you demand ([9.3](#93-use-three-verdicts-each-with-its-own-burden-of-proof)) and from tests is our inference. The study did not test it.

Claude Sonnet 5, on a separate set of 540 functions, was also more suspicious but not more accurate with the suspicious prompt. The procedure had the opposite effect there. It made the model flag less:

| Prompt | Vulnerable functions flagged | Safe functions flagged |
|---|---|---|
| Plain | 53.3% | 43.0% |
| Suspicious | 57.4% | 48.9% |
| Procedure | 43.3% | 34.8% |

**Limits.** The reviewer saw one function without its project. The effect of a procedure depends on the model, so test yours. "Most work is mediocre" and "your value is what you reject" were not tested.

**Counter-view.** Anthropic's harness author found the opposite problem: Claude "identify legitimate issues, then talk itself into deciding they weren't a big deal". His fix was to read the logs and correct specific misjudgements, not to add general harshness.

Sources: [Loud Alarms, Missed Bugs](https://arxiv.org/html/2612.31867), [removed-behavior auditor](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-code-review-angle-b-removed-behavior-auditor.md), [Harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)

### 9.2 Separate finding from filtering

**Do.** *Verbatim*, Anthropic's Opus 4.8 guide:

```text
Report every issue you find, including ones you are uncertain about or consider low-severity. Do not filter for importance or confidence at this stage - a separate verification step will do that. Your goal here is coverage: it is better to surface a finding that later gets filtered out than to silently drop a real bug. For each finding, include your confidence level and an estimated severity so a downstream filter can rank them.
```

**Why.** Vendor. Anthropic warns that newer models may obey "only report high-severity issues" literally. They can find the bug and then not report it, so a review reports fewer of the real bugs. The guides give no numbers.

**Skip when.** There is only one pass. Then state the bar in concrete terms: "report any bugs that could cause incorrect behavior, a test failure, or a misleading result".

Sources: [Opus 4.8 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8.md), [Opus 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5.md)

### 9.3 Use three verdicts, each with its own burden of proof

**Do.** *Verbatim*, Claude Code's `/code-review`:

```text
- **CONFIRMED** — can name the inputs/state that trigger it and the wrong
  output or crash. Quote the line.
- **PLAUSIBLE** — mechanism is real, trigger is uncertain (timing, env,
  config). State what would confirm it.
- **REFUTED** — factually wrong (code doesn't say that) or guarded elsewhere.
  Quote the line that proves it.
```

Add a fourth outcome for diff-only reviewers, *verbatim* from Superpowers: "If a requirement cannot be verified from this diff alone (it lives in unchanged code or spans tasks), report it as a ⚠️ item instead of broadening your search."

**Why.** Shipped. A yes/no verdict forces the reviewer to guess when the trigger is unclear.

Sources: [phase 2 verify](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-code-review-phase-2-verify-3-state.md), [task reviewer template](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/task-reviewer-prompt.md)

### 9.4 Do not ask for a fix in the same step as the verdict

**Do.** Get the pass or fail verdict first. Ask for fixes in a second step, for confirmed failures only. If you do collect a fix, run the tests on both versions before you believe the rejection.

**Why.** Measured. The model got a task description and a solution, and had to answer "Does the code meet the requirement?" with yes or no. It could not run the code. The solutions were short Python functions from HumanEval, each in a correct and a buggy version. All three prompts asked for the verdict first. The second also asked for an explanation after it, and the third for an explanation and corrected code. Share of *correct* solutions that the model rejected:

| Prompt | GPT-4o | Claude Sonnet 4.5 |
|---|---|---|
| Verdict only | 26.2% | 26.2% |
| Verdict + explanation | 58.5% | 34.1% |
| Verdict + explanation + fix | 73.2% | 36.0% |

Wrongly accepted bugs fell at the same time (GPT-4o 2.44% to 0%, Sonnet 4.5 2.44% to 0.61%), so this is a trade, not a free win.

The advice to run the tests on both versions was tested. The authors ran the original code and the model's "fix" on the same tests, and dropped the rejection if the original passed. With the longest prompt, wrong rejections fell from 54.8% to 16.3% on HumanEval, averaged over five models. For most models, slightly more buggy code was accepted.

**Limits.** The increase from the longer prompts was not universal. Asking for an explanation lowered wrong rejections slightly for Gemini 2.0 Flash and Mistral Small on HumanEval, and for Sonnet 4.5 on a second benchmark (58.5% to 55.7% on MBPP). Asking for a fix in a separate, later step was not tested. That is our inference.

**Skip when.** Missing a bug costs much more than a false rejection.

Source: [Are LLMs reliable code reviewers?](https://arxiv.org/html/2603.00539)

### 9.5 Say what is not a finding

**Do.** List exclusions as concretely as findings. *Verbatim*, two of the eight conditions in OpenAI Codex's review rubric:

```text
3. Fixing the bug does not demand a level of rigor that is not present in the rest of the codebase
```

```text
7. It is not enough to speculate that a change may disrupt another part of the codebase, to be considered a bug, one must identify the other parts of the code that are provably affected.
```

And treat the author's explanations as claims, *verbatim* from Superpowers: "a stated rationale never downgrades a finding's severity".

**Why.** Shipped. Claude Code's docs give the reason: a reviewer asked to find problems "will always find *something*", and fixing everything adds layers and tests for cases that cannot happen.

Sources: [Codex review rubric](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/prompts/templates/review/rubric.md), [task reviewer template](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/task-reviewer-prompt.md), [best practices](https://code.claude.com/docs/en/best-practices.md)

---

## 10. Reports and state that survive a handoff

### 10.1 Make the agent check each claim before reporting it

**Do.** *Verbatim*, Anthropic's Fable 5 guide:

```text
Before reporting progress, audit each claim against a tool result from this session. Only report work you can point to evidence for; if something is not yet verified, say so explicitly. Report outcomes faithfully: if tests fail, say so with the output; if a step was skipped, say that; when something is done and verified, state it plainly without hedging.
```

**Why.** Vendor: in Anthropic's testing this "nearly eliminated fabricated status reports", even on tasks designed to provoke them.

On the receiving side, *verbatim* from the coordinator prompt: "a worker's summary describes what it intended to do, not necessarily what it did." Check the diff before you relay success.

Sources: [Fable 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5.md), [Coordinator orchestration](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md)

### 10.2 Tell the sub-agent who reads its report

**Do.** *Verbatim*, shipped Claude Code prompt:

```text
Another agent launched you to do the task in its message. It reads your final report and none of your other work, so that report is how it learns what you did, what you found and what is still open. You have no way to ask the user. When a step needs something only they can give, or your task didn't ask for it and it is hard to reverse or outward-facing, finish the rest and name that step in the report.
```

Ask also for things the brief did not foresee. Cursor's handoffs carry "important notes, concerns, deviations, findings, thoughts, and feedback", not only what was done.

Sources: [Working as a subagent](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-working-as-a-subagent.md), [Cursor](https://cursor.com/blog/self-driving-codebases)

### 10.3 Keep a ledger on disk, and choose the format by who may edit it

**Do.**

- A progress ledger that names its plan on the first line and records commits per step.
- Status that the agent may only flip: use JSON. Anthropic found models less likely to change or overwrite JSON than Markdown.
- Notes: free text, rewritten rather than appended. Cursor made this explicit for its scratchpad.

*Adapted*:

```json
{"id": 7, "description": "New chat button creates a fresh conversation", "passes": false}
```

```text
In features.json you may change only the value of "passes".
```

**Why.** Practitioner. Superpowers calls repeating finished tasks after compaction "the single most expensive failure observed".

Sources: [Effective harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), [Superpowers SDD](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/subagent-driven-development/SKILL.md), [Cursor](https://cursor.com/blog/self-driving-codebases)

### 10.4 Say what a summary must keep word for word

**Do.** In any handoff or compaction prompt, name the details. *Verbatim*, one sentence of Anthropic's Sonnet 5.6 text:

```text
Keep every file path, directory, and file name mentioned so far verbatim, along with what was done or decided for each.
```

**Why.** Vendor test on Sonnet 5.6: after a long coding conversation was summarised with the full text, the model remembered nearly every file path. With the default summary prompt it remembered just under 80%. The guide does not say how many conversations were tested.

Source: [Sonnet 5.6 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-6.md)

---

## 11. Enforce instead of asking

### 11.1 Use frontmatter that plugin agents honour

**Do.** Move limits out of prose where a field exists.

| Limit | Field | Works in a plugin agent |
|---|---|---|
| No sub-agents | `disallowedTools: Agent` | Yes |
| Read-only | `tools: Read, Grep, Glob` (Bash can still write) | Yes |
| Stop after N turns | `maxTurns` | Yes. Partial output is marked and can be resumed |
| Own copy of the repository | `isolation: worktree` | Yes. It branches from the default branch, not from your current one |
| Start without `CLAUDE.md` | `omitClaudeMd: true` | Yes. The caller must pass any rule that matters |
| Permission mode, hooks, MCP servers | `permissionMode`, `hooks`, `mcpServers` | **No, ignored.** Put hooks in the plugin's `hooks/hooks.json` |

`disallowedTools: Bash(git push *)` removes Bash completely. To block one command, use a deny rule in settings, or a plugin `PreToolUse` hook that checks `agent_type`. Misspelled field names are ignored without an error, so run `claude --debug` once.

Sources: [plugin components](https://code.claude.com/docs/en/plugins/components.md), [sub-agent docs](https://code.claude.com/docs/en/sub-agents.md), [hooks reference](https://code.claude.com/docs/en/hooks.md)

### 11.2 Put the instruction in the error message

**Do.** When a check fails, print the fix. The agent then reads the rule at the moment it matters.

*Adapted* pre-commit output:

```text
README.md:14 says "12 skills"; found 13 in plugins/*/skills. Update the count, then commit again.
```

**Why.** Practitioner: OpenAI's team writes custom lint errors "to inject remediation instructions into agent context".

Case study ([Lessons Outlive Their Failures](https://arxiv.org/html/2610.32578)): one person replayed old agent mistakes from his own repository, with and without the fix he had added.

- *A check.* The agent adds a skill but forgets to update the number of skills written elsewhere in the docs. On Sonnet 5.5 this happened in 3 of 3 runs without a pre-commit check. With the check, which printed the lines and the true count, it happened in 0 of 2.
- *A written rule.* The agent estimates far too much time for a quick task. On Sonnet 4.5 this happened in 2 of 3 runs without the rule and in 2 of 3 runs with it.

**Limits.** The samples are tiny, and the two mistakes are different. No mistake was tested with both a check and a written rule, or with a check that did not print the fix.

Sources: [OpenAI harness engineering](https://openai.com/index/harness-engineering/), [Lessons Outlive Their Failures](https://arxiv.org/html/2610.32578)

### 11.3 Route each instruction to the right place

*Adapted* from Claude Code's docs and the smells study:

| The instruction is ... | Put it in |
|---|---|
| Checked by a formatter or linter | The linter, and nothing in the prompt |
| Something that must happen every time | A hook or a CI check |
| True for one directory or file type | `.claude/rules/*.md` with `paths` |
| A procedure of several steps | A skill |
| Needed in every session and not in the repo | `CLAUDE.md` |
| Only for one worker | That agent's body |

A path-scoped rule loads when Claude reads, writes or edits a matching file with its tools. It does not load when a shell command such as `sed -i` changes the file.

**Why.** One study checked the `AGENTS.md` or `CLAUDE.md` of 100 popular repositories for misplaced content. 62 repeated rules that a linter already enforces, 42 had 200 lines or more, and 35 held procedures for only some tasks. An LLM flagged the first and third kind. The authors' hand check found 4 of the 62 and 6 of the 35 to be wrong. The study counts how common these are. It does not measure harm.

Sources: [memory docs](https://code.claude.com/docs/en/memory.md), [features overview](https://code.claude.com/docs/en/features-overview.md), [Configuration smells](https://arxiv.org/html/2606.15828)

### 11.4 Separate the agent that reads untrusted text from the agent that acts

**Do.** Let one agent read pull requests, issues or web pages and propose an action. After the user approves, start a new agent whose prompt holds only the approved command and the paths it needs.

*Adapted* prompt for the second agent:

```text
The user approved this exact command: "yes, run it"
Run: gh pr review 412 --comment --body-file /tmp/review-412.md
Do not open the pull request. Report the exit code and the output.
```

**Why.** Shipped in Claude Code's coordinator prompt. It narrows the path from an injected instruction to a privileged action. It also avoids a dead end: a worker is told that no agent message counts as user approval, so relaying "the user said yes" to it does not help.

Source: [Coordinator orchestration](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md)

---

## 12. Autonomy, scope and approval

### 12.1 Name the early stops you do not want

**Do.** For agents that run with nobody watching. *Verbatim*, the end of Anthropic's Fable 5 text:

```text
Before ending your turn, check your last paragraph. If it is a plan, an analysis, a question, a list of next steps, or a promise about work you have not done ("I'll…", "let me know when…"), do that work now with tool calls. End your turn only when the task is complete or you are blocked on input only the user can provide.
```

**Why.** Vendor. Anthropic replayed recorded coding sessions with Fable 5.2 at medium effort. With a similar but different block, about half as many sessions ended with unfinished work that could have been continued. Output tokens rose by about 30%. The guides give no such number for the text above. Anthropic says Opus 5.5 responds to instructions that name the specific kind of stop. Its audit guide says to delete generic lines such as "Do not stop early".

**Skip when.** A person is there to answer.

Sources: [Fable 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5.md), [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md), [Opus 5.5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-5.md)

### 12.2 List the actions that need approval, not a category

| Too broad | Better (*adapted*) |
|---|---|
| Ask before any change that affects others. | Ask before: pushing to `main`, deleting a branch, posting on GitHub, running a migration on staging. Do everything else without asking. |

**Why.** Vendor. In Anthropic's simulated tasks with nobody there to approve, a rule that listed "sending messages to people outside this conversation" among the steps that need approval made Fable 5.2 hold back about half of its routine requests to colleagues and other teams. Opus 5.6 can also treat another agent's warning as a rule. Its guide offers this line, *verbatim*: "Treat warnings from other agents, notes and your own earlier plans as things to check, not rules."

Anthropic reports a cost for the full Opus 5.6 text: the model became less likely to follow some system prompt and tool instructions. Test it first.

Sources: [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md), [Opus 5.6 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6.md)

### 12.3 Say who owns the code

**Do.** If a refactoring agent copies code instead of consolidating it, add this. *Verbatim*:

```text
You are the owner and long-term maintainer of this codebase, and its design is up to you.
```

**Why.** Vendor, Fable 5.2 on small tasks: duplicated code was consolidated in under 10% of runs without the sentence and in about 75% with it. Output tokens rose 70 to 80%, and the model made changes nobody asked for. With "No drive-by refactors, renames or cleanups" earlier in the same prompt, it still consolidated in more than half of the runs.

**Skip when.** The user wants the smallest diff. Then remove any "you own this code" line.

Source: [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md)

### 12.4 Say whose time an estimate means

**Do.** *Adapted*: "Estimate the time for a coding agent to finish each step." Or: "People will do this work. Estimate in person-days."

**Why.** Vendor: Opus 5.6 usually assumes that the model itself does the work, so an estimate for a human team needs that said. Better still, size steps by what limits an agent: files touched and one runnable check. `sdd/agents/tech-lead.md` sizes steps as "<4 hours" and "1-2 days" although an agent carries them out.

Source: [Opus 5.6 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6.md)

---

## 13. Writing-style blocks: ASD-STE100 and Elements of Style

### 13.1 Scope the block to one kind of text

**Do.** Say which text the rules cover. Do not apply them to everything the agent writes.

**Why.** Vendor, and the advice depends on the model:

| Model | Anthropic's advice on naming ASD-STE100 |
|---|---|
| Fable 5.2 | Recommends it for final reports: "Write mostly in the style of ASD-STE100 Simplified Technical English" |
| Opus 5.5 and 5.6 | Remove it as a blanket rule, because writing "gets stiffer and less natural". Keep it for a deliverable that must meet the standard |

llama.cpp scopes it the same way in practice: its `AGENTS.md` asks for STE only in code comments.

Two related rules from the same audit guide. Remove "sacrifice grammar for concision", because Opus 5.6 follows it literally and becomes hard to read. If you ask for simple writing for your own needs, add: "This is for your replies to me. Write docs and product text for their own readers."

Sources: [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md), [prompt-audit.md, section 1i](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md), [llama.cpp AGENTS.md](https://github.com/ggml-org/llama.cpp/blob/d5a02350c7ed3bfba5195bab6359b3e9c118ba0f/AGENTS.md)

### 13.2 Paste-ready block for reports, comments and docs

*Adapted.* Each line restates a rule in my words. The rule number is in brackets: STE = ASD-STE100 Issue 9, EoS = The Elements of Style (1918).

```markdown
## Writing style: final report, code comments, docs/

- Use the active voice. Name who or what does the action. (STE 3.6, EoS 10)
- Describe an action with a verb, not a noun: "install", not "perform the installation of". (STE 3.7)
- Give one instruction in each sentence, in the command form. (STE 5.2, 5.3)
- Keep an instruction to 20 words and a descriptive sentence to 25. (STE 5.1, 6.3)
- If the reader must know a condition first, put it first: "If the build fails, read the log." (STE 5.4)
- Use one name for one thing. Do not vary it for style. (STE 1.11)
- Do not stack more than three words into one noun: "the function that handles session timeouts", not "the session timeout event handler function". (STE 2.1)
- Do not drop words to make a sentence shorter. (STE 4.2)
- Give one topic to each paragraph and at most six sentences. (STE 6.5, 6.6)
- With a warning, say what goes wrong if the reader ignores it. (STE 7.3)
- Do not use semicolons. (STE 8.1)
- State what is, not what is not: "usually late", not "not very often on time". (EoS 11)
- Use the specific, concrete word. (EoS 12)
- Remove words that carry nothing: "whether", not "the question as to whether". (EoS 13)
- Keep words that belong together next to each other. (EoS 16)
- Put the word you want to stress at the end of the sentence. (EoS 18)
```

**Why these.** They are the rules that a reader can check in the output. I left out the STE dictionary rules, because they need its word list.

**Limits.** I found no controlled test of either standard as a prompt. The Fable 5.2 guide warns that a hard limit such as 20 words can make prose choppy, so drop the numbers if that happens. The [STE document](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf) is copyrighted, so refer to its rules by number and do not paste its text. The 1918 edition of [The Elements of Style](https://www.gutenberg.org/cache/epub/37134/pg37134.txt) is on Project Gutenberg.

**For this repository.** `plugins/sdd/agents/tech-writer.md` carries a long copy of the book, and the file is about 17,700 words. The model has very likely seen this book in training. Try the block above in its place and compare the output.

### 13.3 Alternative: describe the reader

If a rule list makes the text stiff, describe the reader instead. *Verbatim*, Anthropic's Fable 5.2 guide:

```text
Write for an intelligent but low-context reader. The person reading has not seen your tool calls, your reasoning or the files you opened, and may be switching in from other work.
```

Add the rule that agents break most after long work, *verbatim* from the same text: "Do not use a term or abbreviation that you made up during the work."

Source: [Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md)

---

## 14. Testing, porting and retiring instructions

### 14.1 Test a rule on a case it was not written from

**Do.** Before you write a rule from an incident, put aside a second, different case of the same mistake. Write the rule from the first. Accept it only if the second improves too.

**Why.** Measured, preregistered, run twice by the same author. The rules came from a log of real agent mistakes and said how to work, not what to build. The author keeps the real texts secret and gives this kind of example: run a check through the repository's own script, which writes a log, before you record the change. One task replayed the incident that the rule was written from. The other was a different real incident of the same mistake, which the rule's writer had not seen. Runs of an OpenAI agent (gpt-6.2-astra) that broke the process:

| Task | Study | Without the rule | With the rule |
|---|---|---|---|
| Original incident | first | 6 of 6 | 0 of 6 |
| Original incident | second | 5 of 6 | 0 of 6 |
| Different incident | both | 6 of 6 | 6 of 6 |

In the first study, all 12 runs on the different incident broke the process, and 7 of them still passed the hidden tests. So passing tests do not show that a rule was followed.

**Limits.** It is one rule and one pair of tasks. The studies started with four rules and two agents, but only this pair passed the screening before the comparison. The Claude agent, for example, made no detected mistake even without a rule. The different incident may simply have been harder. The registered main hypothesis, which also counted correct solutions, was not established. The author reads the result as: a test on the original incident alone *can* overstate a rule.

This matters for the `create-rule` skill and for `.claude/rules/*.md`, which are written from single incidents.

Source: [Evaluating process rules](https://arxiv.org/html/2612.27948)

### 14.2 Run a control with no rule before you add one

**Do.** *Adapted* from Superpowers' micro-test:

```text
1. Put the wording inside the real prompt, not alone.
2. Give a task that tempts the failure.
3. Run 5 or more fresh samples with the wording and 5 or more without it.
4. If the samples without it do not fail, stop. There is nothing to fix.
5. Read every flagged output yourself. Quoted counter-examples look like hits.
6. If five samples behave five ways, the wording is not binding. Change its form before you add words.
```

For a plugin, `claude plugin eval` does the comparison: three runs with the plugin and three without by default, and it reports the difference.

**Why.** Practitioner. Superpowers requires a failing test before any skill edit. Measured context: when Codex built the same program twice with the same setup, the share of hidden tests passed differed by about 7 points on average (30 tasks). So one before-and-after run proves little.

Sources: [Superpowers writing-skills](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md), [plugin evals](https://code.claude.com/docs/en/plugin-evals.md), [Parallel subagents for coding](https://arxiv.org/html/2611.33893)

### 14.3 Give each rule a reason, a model and a retest date

**Do.** Record them where maintainers see them and the agent does not pay for them. *Adapted*, in `CLAUDE.md`:

```markdown
<!-- Added 2026-12-23 for claude-opus-5-5. Failure: edited generated files in src/gen/.
     Retest at the next model upgrade. Remove if it does not fail in 5 runs without the rule. -->
- Never edit src/gen/. Change the schema and run `just gen` instead.
```

**Why.** A six-week [case study](https://arxiv.org/html/2610.32578) of one person's repository logged 118 agent failures and the fixes for them. The author then replayed five old failures on Sonnet 5.5, three runs with the fix and three without. Four of the five scenarios could be run. In three of those the failure did not occur, with or without the fix. An example is quoting a decision that a newer log entry had reversed. In two of the three, the replay could not show whether the rule or guard was still needed. So this is weak evidence for deletion and a reason to retest. The replay took 10 minutes and about $3.55. Stale documentation was the largest failure class in the log: 48 of 118.

**Pair it with a size cap near the current size.** In [another study](https://arxiv.org/html/2611.29727) an agent added rules to its own prompts after every ten pull requests, with a limit of 3,000 tokens for each prompt section. The largest section reached only 820 tokens, so the limit never forced a choice: 46 rules were added and none deleted. A tighter cap is the authors' proposal. They did not test it.

Sources: [Lessons Outlive Their Failures](https://arxiv.org/html/2610.32578), [Notary-gated loop](https://arxiv.org/html/2611.29727)

### 14.4 Remove conflicts first: the model picks the cautious one

**Do.** Run `/doctor prompt-audit`, or `/doctor prompt-audit <path>` for one folder. It reports instructions written for older models, dead references and contradictions, and changes nothing until you ask.

When you fix a conflict, edit the older text. Do not add an override below it. This repository already has that rule in `.claude/rules/supersede-at-the-source.md`.

**Why.** Vendor: when two instructions disagree, current models "often settle on the more cautious rule, whether or not it is the one meant". In a study of 100 popular context files, an LLM flagged 28 for conflicting instructions, and the authors confirmed 16 by hand.

**Counter-evidence.** In the marker-comment test ([4.4](#44-make-a-rule-fire-once-or-automate-it), study 2), `CLAUDE.md` told Claude Code to put `// @tracked` inside each function. When `AGENTS.md` also said "Do not add non-documentation comments inside function bodies", the marker was still added in 64.1% of functions, against 63.7% without the conflict. It is one conflict on one simple rule.

Sources: [memory docs](https://code.claude.com/docs/en/memory.md), [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md), [Configuration smells](https://arxiv.org/html/2606.15828), [Factorial study](https://arxiv.org/pdf/2605.10039)

### 14.5 Retest when the model changes

**Do.** Tune an agent on the model that will run it. On an upgrade, remove one component at a time and measure.

**Why.** Measured: the authors wrote a short guidance file for each of 12 repositories and improved it by watching where Qwen3.5-35B failed ([14.6](#146-let-the-agent-draft-from-failures-not-from-a-blank-page) shows the loop). With these files Qwen fixed 33.0% of the 500 bugs in SWE-bench Verified, against 25.5% with no guidance. The same files cut a different model, Nemotron-3-Nano-30B, from 28.4% to 13.2% (one run). It often wrote an analysis of what it would do instead of running commands. Vendor: Anthropic reversed its own delegation advice between Opus 4.8 and Opus 5, and says to delete the older text.

Sources: [Probe-and-refine](https://arxiv.org/html/2606.20512), [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md)

### 14.6 Let the agent draft from failures, not from a blank page

**Do.** Do not ask a model to "write an AGENTS.md" or a skill in one pass. Give it attempts that failed and let it patch the text in small steps.

*Adapted* loop from probe-and-refine: generate 10 small bug-fix tasks for the repository, attempt each with the current guidance, judge what was missing, apply at most 5 edits, keep the file under 3,000 characters, repeat 3 to 5 times.

**Why.** Measured, both directions:

- One pass ([SkillsBench](https://arxiv.org/html/2602.12670)): an agent first wrote skills for a task, then solved the task with only those skills. It scored 8.1 to 11.5 points *below* using no skill. Skills curated by people added 18.2 to 24.8 points on the same three setups (Claude Code, Codex, Gemini CLI). One failure: the agent wrote a wrong unit conversion as a "critical gotcha", and later runs trusted it. Wrong content was not the only cause. In 10 of 12 runs that the authors read closely, from Codex and Gemini CLI, the agent never opened the skill.
- Refined from failures ([Probe-and-refine](https://arxiv.org/html/2606.20512)): share of 500 SWE-bench Verified bugs fixed by Qwen3.5-35B, average of four runs: 33.0% with refined guidance, 28.3% with the one-pass guidance it started from, 25.5% with none. The refined agent produced more patches that could be tested, and the share of those that worked stayed the same. The authors think that it found the right file more often, but did not test that directly.

**Limits.** The refined files were also 63% longer. On the second model, Nemotron, the loop did not work: its own refined guidance scored 27.0% against 28.4% with none.

Sources: [SkillsBench](https://arxiv.org/html/2602.12670), [Probe-and-refine](https://arxiv.org/html/2606.20512)

---

## 15. Where credible sources disagree

| Question | One side | Other side | What decides it |
|---|---|---|---|
| Do context files help? | No significant gain in success, cost up about 20% ([2602.11988](https://arxiv.org/html/2602.11988v3)). No effect on passed tests in 288 runs. The study can only rule out differences above 10 to 15 points ([2607.27250](https://arxiv.org/html/2607.27250v1)) | 28.6% lower median run time with a file, on 124 pull requests with Codex ([2601.20404](https://arxiv.org/html/2601.20404)). Up to +13.8 points on 58 tasks that the agent solves only some of the time ([2604.11088](https://arxiv.org/html/2604.11088v2)) | Whether the file holds facts that the repo does not, and whether you count success, cost or time. The first, second and fourth studies used only Python repositories |
| Does the rule's content matter? | Rules from random repositories (63.8% of bugs fixed) did as well as hand-picked ones (63.8%). Rules with their sentences shuffled reached 56.9%, not significantly different. No rules: 50.0% ([2604.11088](https://arxiv.org/html/2604.11088v2)) | Content refined from failures beat one-pass content by 4.7 points ([2606.20512](https://arxiv.org/html/2606.20512)) | Possibly this: generic rules act as a nudge, and repository-specific rules add information. Nobody tested it. The first study used a stronger model |
| `AGENTS.md` or a skill? | An index in `AGENTS.md` scored 100%, a skill 79% at best. The skill was often not opened ([Vercel](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)) | Curated skills added 16.6 points on average, and discovery was "usually not the bottleneck" ([2602.12670](https://arxiv.org/html/2602.12670)) | General knowledge for most tasks: index. Procedure for some tasks: skill. Vercel sells the framework it tested |
| Prohibitions or orders? | Few rules had an effect. Those that helped were prohibitions, those that hurt were orders ([2604.11088](https://arxiv.org/html/2604.11088v2)). Cursor agrees | A "never" sentence was followed least on Sonnet 5 ([2611.04367](https://arxiv.org/html/2611.04367)). Anthropic: say what to do | Limiting scope against getting something produced. See [4.1](#41-choose-the-sentence-form-by-the-failure-you-are-fixing) |
| Do separate verifiers help? | Fresh verifiers "tend to outperform self-critique" ([Fable 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5.md)). Cognition agrees | "do not use subagents to verify" ([Opus 5 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5.md)) | The model, and task size. Check against written criteria in both cases |
| Many writers in parallel? | Keep writes single-threaded ([Cognition](https://cognition.com/blog/multi-agents-working)) | Hundreds of workers on one repository ([Cursor](https://cursor.com/blog/self-driving-codebases)), 16 agents on a compiler ([Anthropic](https://www.anthropic.com/engineering/building-c-compiler)) | Cognition's own answer: those projects had a simple success test. Most software does not |
| How many rules fit? | HumanLayer: about 150 to 200 instructions, fewer is better ([post](https://www.humanlayer.dev/blog/writing-a-good-claude-md)) | Bugs fixed stayed flat from 0 to 50 rules ([2604.11088](https://arxiv.org/html/2604.11088v2)). Compliance with one rule stayed flat from 25 to 500 lines ([2605.10039](https://arxiv.org/pdf/2605.10039)) | The first figure rests on IFScale, the keyword benchmark in [4.7](#47-things-that-did-not-matter-in-tests), on 2025 models. Neither flat result tested files as long as `business-analyst.md` (3,218 lines) |

---

## 16. Looked for and not found

- **A controlled comparison of section layouts** for sub-agent prompts, such as "Identity, Role, Goal, Limitations" against another order. Section 5 rests on shipped files.
- **A controlled test of Incorrect/Correct pairs against a plain rule** for coding agents. `create-rule/SKILL.md` line 134 says research shows the pairs are "significantly more discriminative" and cites nothing. I found no source for that.
- **Evidence that long agent bodies hurt.** The largest file in the adherence tests had 500 lines. Skills give a hint: in SkillsBench the longest ones ("comprehensive", the top 5% by length) added 0.7 points to the pass rate against 19 to 21.5 for the shorter half, but only 5 tasks were in that group.
- **A test of ASD-STE100 or Elements of Style as a prompt**, for quality or for compliance.
- **A test of threats on coding agents.** The controlled test used multiple-choice questions.
- **Rule placement next to the task on a Claude model.** The strongest placement result used gpt-oss-120b. On Claude only the position inside `CLAUDE.md` was tested.
- **Several remedies recommended here.** The sources measured the problem, not the fix, for: a final step or script instead of a per-function rule (4.4), exact copying of field names (7.3), agreeing on criteria before the work (8.2), and a fix in a separate step (9.4).

---

## 17. Annotated sources

### Studies

| Source | Use it for | Main limit |
|---|---|---|
| [Evaluating AGENTS.md, v3](https://arxiv.org/html/2602.11988v3) | Effect of context files on success and cost | Python only, one run per task |
| [Two-agent ablation](https://arxiv.org/html/2607.27250v1) | Same question, plus how files change behaviour | 17 tasks, Sonnet 4.6 and GPT-5.5 |
| [Impact on efficiency](https://arxiv.org/html/2601.20404) | Run time and output tokens | Does not test correctness |
| [Probe-and-refine](https://arxiv.org/html/2606.20512) | Refining guidance from failures, transfer between models | Small open models |
| [Guardrails Beat Guidance](https://arxiv.org/html/2604.11088v2) | Prohibitions against orders, number of rules | 35 to 58 tasks, weak significance, bugs fixed rather than compliance |
| [Policy wording](https://arxiv.org/html/2611.04367) | Order, reason, "if", "never" | One policy |
| [I Told You Not To](https://arxiv.org/html/2612.09551) | Placement and compaction | Mainly one model, tempting tasks |
| [Factorial adherence study](https://arxiv.org/pdf/2605.10039) | Size, position, splitting, conflicts, decay | One trivial annotation rule |
| [Adherence to context files](https://arxiv.org/html/2611.13709) | Compliance per instruction in real repositories | The authors' spot check found about 3 in 10 check scripts wrong |
| [Configuration smells](https://arxiv.org/html/2606.15828) | Names for common defects | Prevalence only |
| [Evaluating process rules](https://arxiv.org/html/2612.27948) | Whether a rule transfers | One rule and task pair, one vendor |
| [Lessons Outlive Their Failures](https://arxiv.org/html/2610.32578) | Rule growth, replay, retirement | One person's repository |
| [Notary-gated loop](https://arxiv.org/html/2611.29727) | Self-improving rules that did not improve results | One open model. Useful for the continuous-learning plugin |
| [SkillsBench](https://arxiv.org/html/2602.12670) | Skill length, number, authorship | Not specific to coding |
| [IFScale](https://arxiv.org/html/2507.11538) | Many simultaneous instructions | Keyword task, 2025 models |
| [Parallel subagents for coding](https://arxiv.org/html/2611.33893) | Cost and gain of delegation | Whole-program builds |
| [Scaling agent systems](https://arxiv.org/html/2512.08296) | Which tasks suit which architecture | 20 tasks per model on SWE-bench |
| [When to use subagents](https://arxiv.org/html/2609.19759) | Agent count and depth | Count and depth tested on one model and one system |
| [Multi-agent handoffs](https://arxiv.org/html/2612.04274v1) | Preregistered test of handoff formats. No format won across task sets, and a single agent was cheapest for every model | Planning tasks, not code |
| [MAST](https://arxiv.org/html/2503.13657) | Names and rates of multi-agent failures | 2023 to 2025 models |
| [AppSci-Bench](https://arxiv.org/html/2611.25360) | Lost details in briefs | Counts the losses. No fix was tested |
| [Loud Alarms, Missed Bugs](https://arxiv.org/html/2612.31867) | Reviewer persona, procedure and suspicion | Mainly 7-8B models, C/C++ |
| [Are LLMs reliable code reviewers?](https://arxiv.org/html/2603.00539) | False rejection as prompts grow | Small functions |
| [Refute-or-Promote](https://arxiv.org/html/2604.19049) | Failures of agreement | Case study |
| [Scientific Agents](https://arxiv.org/html/2610.00084) | Long role profiles | One model |
| [Persona conditioning](https://arxiv.org/html/2611.31264) | Persona against instruction-following | Mostly LLM-judged |
| Prompting Science [2](https://arxiv.org/pdf/2506.07142), [3](https://arxiv.org/pdf/2508.00614), [4](https://arxiv.org/pdf/2512.05858) | Chain of thought, threats and tips, personas | Multiple-choice questions |
| [LLMs cannot self-correct reasoning yet](https://arxiv.org/html/2310.01798) | Self-critique without feedback, debate | 2023 models |
| [Emotion concepts](https://arxiv.org/html/2604.07729) | Internal pressure signals and cheating | Changes model internals, not prompts |
| [Persuasion study, 2026](https://gail.wharton.upenn.edu/research-and-insights/persuading-llms-objectionable-requests/) | What the persuasion result really measured | Requests that a model should refuse |

### Vendor guidance

- [prompt-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md): tables of what to remove, rewrite and keep, by model. The best single file to read before you revise an agent. [harness-audit.md](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/harness-audit.md) does the same for orchestration.
- Model guides: [Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6.md), [Opus 5.5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-5.md), [Opus 5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5.md), [Sonnet 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-6.md), [Haiku 5.5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5.md), [Fable 5.2](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2.md). Snippets with Anthropic's own test results and side effects.
- Claude Code docs: [best practices](https://code.claude.com/docs/en/best-practices.md) (rewritten, with a table of old advice to drop), [memory](https://code.claude.com/docs/en/memory.md), [sub-agents](https://code.claude.com/docs/en/sub-agents.md), [plugin components](https://code.claude.com/docs/en/plugins/components.md), [plugin evals](https://code.claude.com/docs/en/plugin-evals.md).
- Anthropic engineering: [multi-agent research](https://www.anthropic.com/engineering/multi-agent-research-system), [long-running harnesses](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), [harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps), [C compiler](https://www.anthropic.com/engineering/building-c-compiler).

### Practitioners

- [Cognition, 2026](https://cognition.com/blog/multi-agents-working): updates its earlier [Don't Build Multi-Agents](https://cognition.ai/blog/dont-build-multi-agents).
- [Cursor](https://cursor.com/blog/self-driving-codebases): four orchestration designs and why three were dropped.
- [OpenAI](https://openai.com/index/harness-engineering/): a repository written by agents, with docs as the system of record.
- [Superpowers](https://github.com/obra/superpowers/tree/522986dabe61efd8bee711a6ffe30df679cf6195): publishes prompts and before-and-after counts in its release notes. The closest project to this one.
- [Vercel](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals), [HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md), [GitHub](https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/).

### Real files worth reading

| File | Look at |
|---|---|
| [Pydantic AI](https://github.com/pydantic/pydantic-ai/blob/88ea0951862ad6ce38f9b4b84e47d0e5e22dfbae/AGENTS.md) | Scope rules for bug fixes, and "you are the first line of defense" |
| [Rust](https://github.com/rust-lang/rust/blob/9431e4e320dee2ca9b1ddc393113a8d41d673ad5/AGENTS.md) | Ordered gates, and what to do when a gate fails |
| [Bun](https://github.com/oven-sh/bun/blob/f4d77acea0cafb126149762d7b155707ac7d99ec/CLAUDE.md) | Validity conditions for tests |
| [uv](https://github.com/astral-sh/uv/blob/088beee13e32d7c6c15ec163c8df6bda1a120311/AGENTS.md) | 55 lines with a graded vocabulary: ALWAYS, NEVER, PREFER, AVOID |
| [Airflow](https://github.com/apache/airflow/blob/dbd0a9c1034ae7abf3995dbc154f7c9596684a87/AGENTS.md) | Sorts security reports into real, known and hardening. Marks generated sections |
| [Next.js](https://github.com/vercel/next.js/blob/62e3d9fc4b2b63ce95bf668ff60f5ddd8d3a2092/AGENTS.md) | Durations beside commands, and a required "Not run" line in PRs |
| [claude-code-action](https://github.com/anthropics/claude-code-action/blob/d5bb3f4e60fb9de377ffdd760488cd5aaa44232a/CLAUDE.md) | Anthropic's own short file |
