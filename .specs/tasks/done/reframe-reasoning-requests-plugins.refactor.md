---
title: Refactor plugin agents and dispatch prompts to request structured work output instead of reasoning
---

## Initial User Prompt

okay, it worked, if there no open questions write task. I commited meta-judge2 with 2 commits, so you can use diff of last commit as example. Write task about updating the rest of simular cases in @plugins/.
firstly search all potential cases, then write them in task, then write what and how should be changed, based on existing diff and words that have found in 1,3,4 rules. Omit the rest of your suggestions

### Requirements

#### Problem

Claude Code blocks some agent launches with: "It looked like a request for Claude's internal reasoning...". The trigger is wording that asks the agent to think, verbalize reasoning, or dump its thought process into the scratchpad. Commit `db8033d` (branch `fix/vg/safeguard-false-positive-resolution`, file `.claude/agents/meta-judge2.md`) reworded `sadd:meta-judge` this way, and the agent then launched without being blocked. This task applies the same rewording to every similar case in `plugins/`.

Reference diff: `git show db8033d -- .claude/agents/meta-judge2.md`

#### Rewording rules

**Rule 1 — Present the scratchpad as a document with sections, not a place to think**

| Before | After |
|---|---|
| "Before ANY analysis, create a scratchpad file for your [X] thinking" | "Before starting Stage N, create a scratchpad file that holds the working draft of [X]" (N = the first stage that writes to it) |
| "Use this file for ALL your analysis, reasoning, [...] and draft specifications" / "ALL your thinking, ideas, and draft sections" | "The file is a document with one section per stage (template below); fill in each section as you finish the matching stage" |
| "Write all evidence gathering and analysis to the scratchpad first" / "The scratchpad is your (private) workspace - dump EVERYTHING there first" | "Each section holds that stage's deliverables: the evidence found, the decisions taken, and the tables, lists, and drafts" + "Update the file progressively; do not skip ahead to a later section" |
| "Scratchpad file created with full thinking process" (checklists) | "Scratchpad file created with every template section filled in" |
| "ALL thinking goes in scratchpad first, then selectively copy" | "Draft every section in the scratchpad first, then selectively copy" |
| "scratchpad-first approach: think deeply and analyze everything in a scratchpad file" | "scratchpad-first approach: draft every section in a scratchpad file" |

**Rule 3 — Remove the "Chain-of-Thought" wording**

| Before | After |
|---|---|
| Heading `Reasoning Framework: Chain-of-Thought` / `Reasoning Framework (Zero-shot CoT + ReAct)` / `Reasoning Framework` | `Stage Discipline` (or drop the heading) |
| `description: "[Chain-of-thought evaluation question]"` | `description: "[Step-by-step evaluation question for the judge]"` |
| "framed as chain-of-thought (detailed) questions" | "framed as (detailed) step-by-step evaluation questions for the judge" |
| "Zero-shot Chain-of-Thought Prefix (REQUIRED - MUST BE FIRST)" / "## Reasoning Approach" | "Work Approach Prefix (REQUIRED - MUST BE FIRST)" / "## Work Approach" |
| `STAGE 5: Rubric Evaluation (Chain-of-Thought)` / `#### Chain-of-Thought Required` | `STAGE 5: Rubric Evaluation (Evidence First)` / `#### Evidence Before Score Required` |
| "using Chain-of-Thought evaluation steps ... generate interpretable reasoning steps BEFORE scoring ... the reasoning chain serves as an audit trail" | "write the evidence and justification for each dimension BEFORE scoring ... the written justification serves as an audit trail" |
| "depth of reasoning" / "Key reasoning" (lists of qualities to evaluate) | "depth of analysis" / "Key logic" |

**Rule 4 — Ask for evidence and decisions, not thought**

| Before | After |
|---|---|
| "YOU MUST think step by step and verbalize your reasoning throughout this process" | "YOU MUST complete each stage's section of the scratchpad (tables, lists, YAML) before moving to the next stage" |
| "use the phrase 'Let's think step by step' to trigger systematic reasoning. Write your reasoning to the scratchpad" + "Structure your reasoning as: ..." | "For every section, record: 1. The evidence found (file paths, prompt quotes, codebase patterns) 2. The decision taken and a one-line justification for it" |
| "Only produce final outputs after reasoning is documented" | "The Final [X] section is filled in last, built only from the sections above it" |
| "Let's think step by step about [X]..." / "Let me think step by step about [X]..." (inline examples, `*THOUGHT*:` lines) | A plain imperative or a checklist header: "Determine [X]:" / "Check [X]:" — keep the numbered sub-points under it |
| "**Think step by step**: 'Let me [do X]...'" (per-phase lead-ins) | "**Do**: [X]" or remove the lead-in and keep the steps under it |
| "Before taking any action, (you MUST) think through this task systematically" | "Before taking any action, work through these steps in order:" |
| "Think through the tradeoffs step by step and choose..." | "Compare the tradeoffs and choose..." |
| "[Your reasoning]" (template placeholders) | "[Evidence and decision]" |
| "<Explain your reasoning for given key facts and list of files.>" | "<Justify the key facts and file list with evidence.>" |
| "write down your reasoning, and choose" | "write down the evidence and the decision, and choose" |
| "If any of these describe your reasoning, do NOT resolve" | "If any of these describe why you would resolve it, do NOT resolve" |
| Checklist item "'Let's think step by step' reasoning used for each stage" | "Every stage section records evidence and a decision" |

The `THOUGHT:` / `ACTION:` / `OBSERVATION:` example blocks are covered by Rule 4. CLAUDE.md ("Problems and Solutions") already says such blocks should become imperative natural-language instructions.

When renaming a heading (e.g. `## Reasoning Approach`, `Zero-shot Chain-of-Thought Prefix`, `Chain-of-Thought Required`), grep `plugins/` for every reference to the old heading text and its `#anchor` form, and update them too (`.claude/rules/refactor-cross-references.md`, `.claude/rules/rename-identifiers-in-link-targets.md`).

Keep the meaning and the structure (stages, numbered sub-points, template sections). Change only the wording that asks for thinking or reasoning. Per `.claude/rules/scope-bounded-token-budget.md`, do not compress unrelated sections.

#### In-scope cases (found by searching `plugins/**/*.md`, excluding README.md)

**sadd plugin**

| File | Lines | Rule | What |
|---|---|---|---|
| `plugins/sadd/agents/meta-judge.md` | 52, 101, 104-106, 206, 293, 305-314, 382, 422, 842 | 1,3,4 | Apply the `db8033d` diff 1:1, except line 382: use "Key logic" instead of "Key reasons" |
| `plugins/sadd/agents/judge.md` | 74-78 | 1 | Scratchpad setup ("ALL your evaluation notes", "analysis to the scratchpad first") |
| `plugins/sadd/agents/judge.md` | 253, 255, 269 | 3 | `(Chain-of-Thought)` stage title, `Chain-of-Thought Required`, "reasoning steps / reasoning chain" |
| `plugins/sadd/skills/do-and-judge/SKILL.md` | 178-183, 630-631, 859-860, 1002-1003 | 3,4 | "Zero-shot Chain-of-Thought Prefix", `## Reasoning Approach`, "think through this task systematically" (prompt template + 3 diagram copies) |
| `plugins/sadd/skills/do-in-steps/SKILL.md` | 163, 344-349 | 3,4 | "Zero-shot Chain-of-Thought reasoning", prefix heading, `## Reasoning Approach`, "think through this subtask" |
| `plugins/sadd/skills/do-in-parallel/SKILL.md` | 10, 447-454, 1175-1177, 1206-1208, 1247-1249, 1605-1607, 1641, 1665-1667, 2065-2067, 2101, 2126 | 3,4 | Description mention, CoT prefix heading, `## Reasoning Approach`, "Let's think step by step.", "think through the problem systematically" (template + all example prompts) |
| `plugins/sadd/skills/launch-sub-agent/SKILL.md` | 10, 21, 115-120 | 3,4 | Description "Zero-shot Chain-of-Thought reasoning", "Think through step by step", CoT prefix heading, `## Reasoning Approach`, "you MUST think through the problem" |
| `plugins/sadd/skills/do-competitively/SKILL.md` | 166, 389, 426, 441, 502, 508 | 4 | "think step by step about", "Think through the tradeoffs step by step", "Let's think through this synthesis step by step", "think through:" |
| `plugins/sadd/skills/tree-of-thoughts/SKILL.md` | 675, 690 | 4 | "think step by step about", "Think through the tradeoffs step by step" |

**sdd plugin**

| File | Lines | Rule | What |
|---|---|---|---|
| `plugins/sdd/agents/business-analyst.md` | 38, 77-87, 175-178, 426, 585-1070 (worked examples), 1030-1042, 1317, 1417, 2184, 2652-2675, 3029 | 1,3,4 | Scratchpad setup ("private workspace - dump EVERYTHING"), `Reasoning Framework: Chain-of-Thought` block, CoT descriptions, "Let's think step by step" in worked examples, `[Your reasoning]` placeholders, "Key reasoning"/"depth of reasoning", checklist item |
| `plugins/sdd/agents/code-explorer.md` | 19, 46-61, 74-78, 118-909 (THOUGHT/ACTION/OBSERVATION examples, "Example Reasoning Chain") | 1,3,4 | `Reasoning Framework (Zero-shot CoT + ReAct)`, "MUST think step by step", scratchpad "dump EVERYTHING", ~106 THOUGHT/ACTION/OBSERVATION lines |
| `plugins/sdd/agents/researcher.md` | 19, 47-99, 199-203, 250-389, 712 | 1,3,4 | `Reasoning Framework (Zero-shot CoT + ReAct)`, "Let me think step by step", `*THOUGHT*:` examples, scratchpad "dump EVERYTHING", "ALL research goes in scratchpad first" |
| `plugins/sdd/agents/software-architect.md` | 21, 55-59, 618, 715 | 1 | "scratchpad file for your architectural thinking", "ALL your thinking", "private workspace", "ALL thinking goes in scratchpad", "full thinking process" |
| `plugins/sdd/agents/tech-lead.md` | 25, 73-77, 1499 | 1 | "think deeply and analyze everything in a scratchpad", "decomposition and parallelization thinking", "ALL your thinking", "private workspace", "full thinking and analysis process" |
| `plugins/sdd/agents/developer.md` | 97-99, 117, 166, 199, 252, 348 | 3,4 | `## Reasoning Approach`, "MUST think through the problem step by step ... explicit reasoning", 5x "**Think step by step**: 'Let me ...'" |
| `plugins/sdd/agents/tech-writer.md` | 23-42, 146-230, 700, 986-992 | 3,4 | `## Reasoning Framework`, "MUST think through the problem step by step", 9x "**Think step by step**" lead-ins, "Let me think step by step" |
| `plugins/sdd/agents/code-reviewer.md` | 360-364, 835-843, 938, 952, 972 | 1,3 | Scratchpad setup, `(Chain-of-Thought)` headings, "reasoning steps/chain BEFORE the score" |
| `plugins/sdd/prompts/judge.md` | 44, 75-79 | 1,3 | `Chain-of-Thought Required`, scratchpad setup |
| `plugins/sdd/skills/implement-task/SKILL.md` | 801 | 4 | "write down your reasoning, and choose" |
| `plugins/sdd/skills/plan-task/SKILL.md` | 1164 | 1 | Tree comment "Architecture thinking scratchpad" → "Architecture working draft" |

**review plugin**

| File | Lines | Rule | What |
|---|---|---|---|
| `plugins/review/agents/change-expectation-agent.md` | 55 | 4 | `<Explain your reasoning for given key facts and list of files.>` |
| `plugins/review/agents/change-story-agent.md` | 67 | 4 | same |
| `plugins/review/agents/change-failure-agent.md` | 62 | 4 | same |
| `plugins/review/agents/change-impact-agent.md` | 62 | 4 | same |

**git plugin**

| File | Lines | Rule | What |
|---|---|---|---|
| `plugins/git/skills/resolve-fixed-pr-comments/SKILL.md` | 26 | 4 | "If any of these describe your reasoning" |

Line numbers are from master at the time of writing. Re-locate each case by its phrase before editing.

#### Out of scope

| Path | Why |
|---|---|
| `plugins/customaize-agent/skills/thought-based-reasoning/`, `prompt-engineering/`, `agent-evaluation/`, `test-prompt/`, `context-engineering/`, `plugins/sadd/skills/multi-agent-patterns/` | Reference material that teaches CoT as a prompting technique; it does not tell the running agent to expose its reasoning |
| `plugins/*/README.md`, `docs/` | Documentation, not agent instructions |
| Root `agents/`, `skills/`, `antigravity/`, `gemini-extension.json` | Generated by the "sync provider formats" CI bot from `plugins/` |
| `.claude/agents/meta-judge2.md` | Already fixed (the reference) |
| Renaming "scratchpad" (file name, script, paths) | Not needed: `meta-judge2` passes with the name kept |

#### Verification

1. After the edits, this command returns zero hits in the in-scope files:
   `grep -rniE "think(ing)? step[- ]by[- ]step|verbali[sz]e|your reasoning|reasoning framework|chain[- ]of[- ]thought|let.s think|reasoning approach|think(ing)? through|reasoning (steps|chain)|private workspace|dump EVERYTHING|ALL your (thinking|analysis)|full thinking|THOUGHT\*?:" plugins --include='*.md' | grep -v README.md`
   The only hits allowed are in the out-of-scope files listed above.
2. In a fresh Claude Code session, launch each changed agent (`sadd:meta-judge`, `sadd:judge`, `sdd:business-analyst`, `sdd:code-explorer`, `sdd:researcher`, `sdd:software-architect`, `sdd:tech-lead`, `sdd:developer`, `sdd:tech-writer`, `sdd:code-reviewer`, the four `review:change-*` agents) and one dispatch from each of `do-and-judge`, `do-in-steps`, `do-in-parallel`, `launch-sub-agent`, `do-competitively`, `tree-of-thoughts`. None of them is blocked by the safeguard, and each still writes a filled-in scratchpad where it has one.
3. Bump the versions of the changed plugins (sadd, sdd, review, git) with `just set-version` (patch), then the marketplace with `just set-marketplace-version`.

## Description

// Will be filled in future stages by business analyst
