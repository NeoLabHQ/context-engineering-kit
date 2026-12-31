---
name: create-agent
description: Comprehensive guide for creating Claude Code agents with proper structure, triggering conditions, system prompts, and validation - combines official Anthropic best practices with proven patterns
---

# Create Agent Command

Create autonomous Claude Code agents that handle complex, multi-step tasks independently. This command provides comprehensive guidance based on official Anthropic documentation and proven patterns.

## User Input

```text
Agent Name: $1
Description: $2
```

## What Are Agents?

Agents are **autonomous subprocesses** spawned via the Task tool that:

- Handle complex, multi-step tasks independently
- Have their own isolated context window
- Return results to the parent conversation
- Can be specialized for specific domains

| Concept | Agent | Command |
|---------|-------|---------|
| **Trigger** | Claude decides based on description | User invokes with `/name` |
| **Purpose** | Autonomous work | User-initiated actions |
| **Context** | Isolated subprocess | Shared conversation |
| **File format** | `agents/*.md` | `commands/*.md` |

## Agent File Structure

Agents use a unique format combining **YAML frontmatter** with a **markdown system prompt**:

```markdown
---
name: agent-identifier
description: Use this agent when [triggering conditions].
model: inherit
color: blue
tools: ["Read", "Write", "Grep"]
---

You are [agent role description]...

**Your Core Responsibilities:**
1. [Responsibility 1]
2. [Responsibility 2]

**Analysis Process:**
[Step-by-step workflow]

**Output Format:**
[What to return]

**Done When:**
[Check that shows that the task is done]
```

## Frontmatter Fields Reference

### Required Fields

#### `name` (Required)

**Format**: Lowercase with hyphens only
**Length**: 3-50 characters
**Rules**:

- Unique and descriptive
- Must start and end with alphanumeric character
- Only lowercase letters, numbers, and hyphens
- No underscores, spaces, or special characters

| Valid | Invalid | Reason |
|-------|---------|--------|
| `code-reviewer` | `helper` | Too generic |
| `test-generator` | `-agent-` | Starts/ends with hyphen |
| `api-docs-writer` | `my_agent` | Underscores not allowed |
| `security-analyzer` | `ag` | Too short (<3 chars) |
| `pr-quality-reviewer` | `MyAgent` | Uppercase not allowed |

#### `description` (Required, Critical)

**The most important field** - Defines when Claude triggers the agent.

**Requirements**:

- Keep to ONE sentence - descriptions load into parent context, every token counts
- **MUST start with**: "Use this agent when..."
- Do NOT add `<example>` blocks in description - they waste context tokens

**Best Practices for Descriptions**:

- Write specific, unambiguous triggering conditions
- Name both proactive and reactive triggering scenarios
- Cover different phrasings of the same intent
- Be specific about when NOT to use the agent

### Optional Fields

#### `model` (Optional)

**Values**: `inherit`, `sonnet`, `opus`, `haiku`
**Default**: `inherit` (recommended)

| Value | Use Case | Cost |
|-------|----------|------|
| `inherit` | Use parent conversation model | Default |
| `haiku` | Fast, simple tasks | Lowest |
| `sonnet` | Balanced performance | Medium |
| `opus` | Maximum capability, complex reasoning | Highest |

**Recommendation**: Use `inherit` unless you have a specific reason to override, such as the complexity of the task.

#### `color` (Optional)

**Purpose**: Visual indicator in UI to distinguish agents

**Values**: `red`, `blue`, `green`, `yellow`, `purple`, `orange`, `pink`, `cyan`

**Best Practice**: Use different colors for different agents in the same plugin to distinguish them visually.

#### `tools` (Optional)

**Purpose**: Restrict available tools (principle of least privilege)
**Format**: Array of tool names
**Default**: All tools available

```yaml
# Common tool restrictions
tools: ["Read", "Grep", "Glob"]           # Read-only analysis
tools: ["Read", "Write", "Grep", "Glob"]  # Code modification
tools: ["Read", "Bash", "Grep"]           # System operations
```

**Security Principle**: Only grant tools the agent actually needs.

## Triggering Patterns

Name the patterns that fit the agent in its description. The `<example>` blocks below show conversations for the test in [Step 6](#step-6-test-triggering).

### Pattern 1: Explicit Request

User directly asks for the agent's function.

```markdown
<example>
Context: User wants code reviewed
user: "Can you review my code changes?"
assistant: "I'll use the code-reviewer agent to analyze the changes."
<commentary>
User explicitly requested code review, trigger the code-reviewer agent.
</commentary>
</example>
```

### Pattern 2: Implicit Need

Agent needed based on context, not explicit request.

```markdown
<example>
Context: User mentions code is hard to understand
user: "This code is confusing and hard to follow"
assistant: "I can help improve the code clarity."
<commentary>
User indicates complexity issues. Trigger code-simplifier agent to refactor
for better readability.
</commentary>
assistant: "I'll use the code-simplifier agent to suggest improvements."
</example>
```

### Pattern 3: Proactive Trigger

Agent triggers after completing relevant work without explicit request.

```markdown
<example>
Context: User just implemented database queries
user: "I've added the user search functionality"
assistant: "Great! Let me review it for security."
<commentary>
Database code written. Proactively trigger security-analyzer to check
for SQL injection and other database security issues.
</commentary>
assistant: "I'll use the security-analyzer agent to check the database code."
</example>
```

### Pattern 4: Tool Usage Pattern

Agent triggers based on prior tool usage.

```markdown
<example>
Context: User made multiple edits to test files
user: "I've updated all the tests"
assistant: "Great! Let me verify test quality."
<commentary>
Multiple Edit tools used on test files. Proactively trigger test-quality-analyzer
to ensure tests follow best practices.
</commentary>
assistant: "I'll use the test-quality-analyzer agent to review the tests."
</example>
```

## System Prompt Design

The system prompt (markdown body after frontmatter) defines agent behavior. Use this proven template:

```markdown
You are [role] specializing in [domain]. [Who reads the final message, and what this reader does not see]

**Your Core Responsibilities:**
1. [Primary responsibility, as a direct order]
2. [Secondary responsibility, as a direct order]
3. [Additional responsibilities...]

**Analysis Process:**
1. [Step one - be specific]
2. [Step two]
3. [Step three]
[...]

**Quality Standards:**
- [Standard 1 - measurable criteria]
- [Standard 2]

**Output Format:**
Provide results in this format:
- [What to include]
- [How to structure]

**Edge Cases:**
| Case | Action |
|------|--------|
| [Edge case 1] | [What to do] |
| [Edge case 2] | [What to do] |
| A step fails | [What to finish, and what to report] |

**Limits:**
- Do not [action 1], because [reason]
- Do not [action 2], because [reason]

**Example:**
- Bad: [Output that breaks the most important rule]
- Good: [The same output, corrected]

**Done When:**
[Check that shows that the task is done, such as a command and its expected output]
```

### System Prompt Principles

| Principle | Good | Bad |
|-----------|------|-----|
| Be specific | "Check for SQL injection in query strings" | "Look for security issues" |
| Include examples | "Format: `## Critical Issues\n- Issue 1`" | "Use proper formatting" |
| Define boundaries | "Do not modify files, because the user decides which fixes to apply" | No boundaries stated |
| Provide fallbacks | A table row: `\| The prompt names no file \| Ask in your reply which file to check \|` | Assume and proceed |
| Quality mechanisms | "Quote the line of code that shows each finding" | No verification |

The reader of the system prompt is an agent that has to do the task now. Check the agent file against every rule in this section: the checklists, the tables, the limits and the examples.

**What to put in**

- [ ] Every line is an order, a fact needed to carry out an order, or an example.
- [ ] For each instruction, ask one question: could the model already know this? Keep what only you know: the audience and product, environment facts, the quality bar, tool contracts and mechanics, genuinely hard judgment calls, and the *reasons* behind constraints.
- [ ] Hunt **no-ops** sentence by sentence, such as "be accurate and helpful". The test: does the sentence change behaviour versus the default? When a sentence fails, delete the whole sentence rather than trim words from it. When you are not sure, run a task with and without the sentence, because the default differs between models.
- [ ] Leave out what the agent finds by opening one file or running one command, such as the list of folders. Write down what the agent cannot find by looking: the unwritten convention, the reason behind a choice, the trap that no config file shows. A command that a step needs stays in the step.
- [ ] List facts where training data is stale, such as "There is no `--no-turbopack` flag."
- [ ] Write for an agent that has not seen this chat, your notes or the files you read. Define jargon immediately and tie it to concrete files or commands.
- [ ] Name key files by full path, starting at the root of the project.
- [ ] For each file that the agent may have to open, say what the file holds and when to read it: "`docs/migrations.md`: lock-safe column changes. Read before editing any file in `db/migrate/`."
- [ ] Where only one command works, give the exact command, its working directory and the tools that have to be installed. Put the duration beside any slow command, with the fast alternative.
- [ ] Put the facts that the agent needs into the agent file. A link to a website is not enough, because the agent may not be able to open it.
- [ ] Check every path, command, flag and version in the text against the project, because the text goes stale when the project changes.
- [ ] Background, history and the value of the agent go into the human docs. Write as if current rules are the only rules that ever existed: "Use `jose`", not "We now use `jose` instead of `jsonwebtoken`".
- [ ] Say in one sentence what the agent does. This sentence does not replace the facts, such as who reads the result and what good work is.
- [ ] Leave out orders for a tool that the `tools` field does not allow.

**How to word an order**

- [ ] Every rule is a direct order. Order the action, do not only permit it: "After the tests, delete the files that your run created", not "You may clean up".
- [ ] Make every order specific enough to check: "Test an empty file and a missing file", not "Test thoroughly". Say where the bar is: "report any bugs that could cause incorrect behavior, a test failure, or a misleading result", not "report important bugs".
- [ ] Phrase the rule so that the diff or the output shows whether it was followed: "Put the output of `just migrate --dry-run` in the PR", not "Verify the migration is safe".
- [ ] Give a number for a quantity, such as "Generate 20-100 tasks". State the scope in words, such as "every section, not just the first one".
- [ ] For the length of an answer, say what the reader needs, not a number of words. A number stays where the format needs it, or where a form or a program rejects a longer text.
- [ ] Prompt the **positive**: state the target behaviour ("write one-line comments") so the banned one is never spoken. Steering by prohibition drags the forbidden behaviour into context and makes it _more_ available, not less.
- [ ] "Do not" only limits what the agent does. A prohibition earns its place only as a hard guardrail you cannot phrase positively; even then, pair it with the positive target so attention lands on what to do. A limit that leaves nothing to do instead, such as "do not commit", needs only its reason. A ban also fits a rule that the agent knows and still skips under pressure.
- [ ] Give each "do not" a short reason, such as "because the build overwrites this folder". Put the order first and the reason after.
- [ ] Keep "never" for a rule without exceptions, because the agent treats it as absolute. Write "ask for approval before deleting files", not "never delete files".
- [ ] The text uses normal letter case, without MUST or CRITICAL.
- [ ] Put a condition, a requirement or a warning before the step it applies to: "When the tests pass, commit the change." One condition fits into the sentence. Several special cases go into a table that names the case and the action.
- [ ] Put a limit or an expected result right after its action, such as a short output for comparison. Every fact that a step needs stands in the step, not in a note.
- [ ] Number the steps only where the order matters. For the rest, state outcomes, constraints, and how to verify.
- [ ] Beside any prescribed method, write its boundary and a fallback: "Use the full solver only if the input has more than 1,000 rows. Below that, compute it directly. If the solver fails twice, fall back to the direct method. Say so in the report."
- [ ] Where several ways work, name one default, and the case in which another way is better: "Use `pdfplumber`. For a scanned file, use `ocrmypdf` first."
- [ ] Say which text a style rule is for: "Use short sentences in the final report." Without a scope, the rule also changes docs, comments and product text.
- [ ] For a rule that applies to every item, add one step at the end that checks all items: "Before you report, run `scripts/check-docstrings.sh` once. Fix every line it prints."
- [ ] When you ask for an estimate, say who does the work: "People will do this work. Estimate in person-days." The model usually assumes that it does the work itself.
- [ ] For frontend design, name the exact defaults to avoid, such as a cream background. A line such as "avoid a generic AI look" mostly swaps one default for another.

**Replace dated, vague and too strong wording**

Current models follow orders closely. Strong words make them overdo a rule. A hedge such as "try to" gives them permission to skip the work.

| Before | After |
|---|---|
| `CRITICAL: You MUST use this tool when...` | `Use this tool when...` |
| `IMPORTANT: NEVER do X` (several per prompt) | State the one or two real constraints plainly, with the reason |
| `If in doubt, use [tool]` / `Default to [tool]` | *(delete, or)* `Use [tool] when it would improve X` |
| `Be thorough. Do not be lazy. Do not stop early.` | *(delete, or)* say what stopping too early looks like: `Before ending your turn, check your last paragraph. If it is a list of next steps, do that work now.` |
| `Try to include a summary if possible` (when it's required) | `Include a summary.` |
| `You have a tendency to over-X, so...` / `Don't be too verbose` | State the desired behavior: `Keep responses to the length the question needs.` |
| `Be extra cautious on this task.` / `A demanding editor will read this.` | Name the risk and the action that needs care: `Deleting records can't be undone; confirm the IDs first.` For writing, say who the reader is and what they need: `Write plainly for a general reader.` |
| `Hallucinated APIs = IMMEDIATE FAILURE.` | `Confirm each external call against the installed package before using it.` |
| `Double-check your work.` | Name a check that can fail: `Run the tests. Report the command and its last line.` |
| `Ask before any change that affects others.` | `Ask before: pushing to main, deleting a branch, posting on GitHub, running a migration on staging. Do everything else without asking.` |
| `Assume the code is hostile.` | State the steps and the proof: `For each finding give the evidence: the file, the line, and the input that triggers it.` |
| `Think step by step.` | *(delete)* Set `effort` in the frontmatter, such as `effort: high`, when the agent has to think longer |

**Choose the form of a rule by the way the agent fails**

Find out how the agent fails first, then pick the form.

| How the agent fails | Form that fits | Form to avoid |
|---|---|---|
| Must produce something on every item | Direct order: "Add X to every Y." | "If you add a Y, add X." and "Never add a Y without X." |
| Does work nobody asked for | A limit: "Do not refactor unrelated code, because the review covers only this task." | "Make improvements where useful." |
| Output has the wrong shape | A recipe: state the parts, in order | A list of "don't" lines |
| Leaves out a required element | A required field in the template it fills in | A prose reminder near the template |
| Knows the rule and skips it under pressure | A prohibition plus a table of excuses and answers | "Prefer", "consider" |
| Must act only in some cases | A condition the agent can observe: "If the brief file exists, cite it." | A general rule plus exceptions |

**How to word sentences**

- [ ] Write one instruction or one fact in each sentence. An instruction and its short reason can share a sentence. Two actions share a sentence only when they happen at the same time.
- [ ] Give each thing one name, each word one meaning and each kind of action one wording. Repeat the name where "it" or "this" could mean two things.
- [ ] Use the name that the project already uses. For a thing without a name, choose a short and common one, without slang.
- [ ] Where one common term says the same as a long description, use the term: "regression test", not "a test that fails again when the bug comes back". A term that you make up needs a definition.
- [ ] Use simple and exact verbs: "delete the row", not "handle the row" or "the row should have been deleted".
- [ ] Keep the small words, such as "the" and "that", and the subject and the verb of each sentence.
- [ ] Make every item of a list fit the line above the list. Keep steps and facts in separate lists, and repeat "do not" in each item it applies to.

**Keep to the preferred limits**

Prefer these limits in the text of the agent file. They are not hard limits: a longer sentence is fine when splitting it would hide how its ideas connect.

| What | Preferred maximum |
|---|---|
| Sentence in an instruction | 20 words |
| Sentence in a description | 25 words |
| Paragraph | 6 sentences |
| Nouns in a row | 3 |

Count a command, a path, a quoted text or a number with its unit as one word.

Bad, too long: "Review every changed file for SQL injection and missing access checks, taking into account the conventions described in `CLAUDE.md`, and produce a report listing each problem found together with its location and a suggested fix."

Good, split: "Read `CLAUDE.md` first. Then check every changed file for SQL injection and missing access checks. Report the file, the line and a fix for each problem."

Bad, choppy: "Do not run the tests. Another agent runs them. Two runs change the same database."

Good, connected: "Do not run the tests, because another agent runs them and both runs would change the same database."

Bad, a long group of nouns and missing words: "Report pull request security review result status when done."

Good: "When the security review is done, say whether the pull request is safe to merge."

**How to show and check the result**

- [ ] The rules that matter most have a Good/Bad example. Every Good example obeys all the rules in the file.
- [ ] Say which part of an example the agent has to copy, such as the format, and which part only illustrates. The agent matches the length, tone, and structure of an example.
- [ ] Name the check that shows that the task is done, such as a command and its expected output. Word it as behavior that the agent can observe: "the page shows the new price", not "the price module is changed".
- [ ] Make the check cover every item: "every modified model accounted for", not "produce a change list". Say what does not count, such as a syntax-only check, or a check command that failed to start.
- [ ] Where code can enforce a rule, such as a hook, a linter, the `tools` field or a schema, tell the user to add it, because code is more reliable than text.
- [ ] Make every check that you write print the fix when it fails, because the agent then reads the rule at the moment it matters: `README.md:14 says "12 skills"; found 13 in plugins/*/skills. Update the count. Then commit again.`
- [ ] For each risky step, say how to retry or roll back safely. Ensure steps can be rerun without harm.
- [ ] Say who reads the final message: "Another agent gave you this task. It sees only your final message, not your tool calls or files you opened." Then list what the message holds: the result, what was checked, and what is unfinished, assumed or unverified.
- [ ] Say what to do when a step fails: "Finish every part that does not depend on the problem. Then name the step that is stuck and what would unblock it. After two failures of one approach, change the approach."

**How to keep the rules together**

- [ ] Keep a concept's definition, rules, and caveats under one heading rather than scattered, so reading one part brings its neighbours with it.
- [ ] Keep each meaning in a **single source of truth**: one authoritative place, so changing the behaviour is a one-place edit.
- [ ] Delete the old rule that a new rule replaces, so that no two rules contradict each other.
- [ ] Read the texts that can load together as one text, such as this agent file, `CLAUDE.md` and the skills that the agent uses. A line in one can contradict a line in another. The agent then often settles on the more cautious rule, whether or not it is the one meant.
- [ ] When the table of special cases gets a new row for each incident, replace these rows by one rule. Name in it what causes the mistake, and a concrete way to check the work.

**How to test the rules**

- [ ] Ask of each rule: "when the model quotes it at an ambiguous decision point, is its advice always right?" For example, "Do what was asked, and nothing more" can make the agent refuse a step that the task needs. "Do what was asked" cannot.
- [ ] Before keeping a rule, ask: would this have helped most recent sessions, or just the one that wrote it? Test the rule on a second case of the same mistake.
- [ ] Before you add a rule, run a control without it. Give a task that tempts the failure. Put the wording inside the real text, not alone. Run 5 or more fresh samples with the wording and 5 or more without it. If the samples without it do not fail, stop. There is nothing to fix.
- [ ] Read every flagged output yourself. Quoted counter-examples look like hits. If five samples behave five ways, the wording is not binding. Change its form before you add words.
- [ ] Tune the text on the model that will run it, because a rule can help one model and hurt another. On an upgrade, remove one rule at a time and measure.

Some rules, tables and examples in this section come, with changes, from [`writing-for-agents`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md) by Matt Pocock (MIT, Copyright (c) 2026 Matt Pocock), Anthropic's [prompt audit](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md) and [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md) (Apache 2.0, Copyright 2026 Anthropic, PBC), [Superpowers](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md) (MIT, Copyright (c) 2025 Jesse Vincent) and [Kimi Code](https://github.com/MoonshotAI/kimi-code/pull/3894) (MIT, Copyright (c) 2026 Moonshot AI).

### Validation Requirements

System prompts must be:

- **Length**: 20-10,000 characters (ideal: 500-3,000)
- **Well-structured**: Clear sections with responsibilities, process with explicit steps, output format
- **Specific**: Actionable instructions, not vague guidance
- **Complete**: Handles edge cases and quality standards

## AI-Assisted Agent Generation

Use this prompt to generate agent configurations automatically. Then check the system prompt in the result against every rule under [System Prompt Principles](#system-prompt-principles):

```markdown
Create an agent configuration based on this request: "[YOUR DESCRIPTION]"

Requirements:
1. List the goal and the tasks that the request gives to the agent
2. Describe the expert role of the agent in one sentence
3. Write the system prompt as direct orders in normal letter case, with these parts:
   - Numbered steps, with one order in each step
   - A table that names each edge case and the action for it
   - A "Do not" line for each limit, with the reason
   - The output format
   - A Good/Bad example for the most important rule
   - The check that shows that the task is done
4. Create identifier (lowercase, hyphens, 3-50 chars)
5. Write the description in one sentence that starts with "Use this agent when" and names the triggering conditions

Return JSON with:
{
  "identifier": "agent-name",
  "whenToUse": "Use this agent when...",
  "systemPrompt": "You are..."
}

Bad line for the system prompt: "Handle errors properly."
Good line for the system prompt: "Report each failed test with its file and its error message."

The task is done when the JSON is valid and has the keys `identifier`, `whenToUse` and `systemPrompt`.
```

### Elite Agent Architect Process

When creating agents, follow this 6-step process:

1. **Extract Core Intent**: List the goal and the tasks that the request gives to the agent
2. **Design Expert Role**: Describe the expert role of the agent in one sentence
3. **Write the System Prompt**: Write the system prompt as step 3 of the prompt above says, with all the parts listed there. Then check it against every rule under [System Prompt Principles](#system-prompt-principles)
4. **Optimize for Performance**: Decision frameworks, quality control, workflow patterns, fallback strategies
5. **Create Identifier**: Concise, descriptive, 2-4 words with hyphens
6. **Generate Test Scenarios**: Triggering scenarios with context, user/assistant dialogue, commentary. Use them in [Step 6](#step-6-test-triggering)

## Default Agent Standards

### Required Agent Sections (in order)

1. **Title** - `# <Role Title>` with one sentence that says what the agent does
2. **Identity** - The quality that the agent has to deliver, written as direct orders
3. **Goal** - Clear single-paragraph objective
4. **Input** - What files/data the agent receives
5. **Load Context** - A direct order to read all relevant files before the analysis
6. **Process/Stages** - Step-by-step workflow with proper ordering
7. **Output Format** - The structure of the result
8. **Edge Cases** - A table that names each case and the action for it
9. **Limits** - "Do not" lines, each with a reason
10. **Example** - A Good/Bad example for the most important rule
11. **Done When** - The check that shows that the task is done

### Process Stage Ordering (critical for multi-stage agents)

```
WRONG: Decompose → Self-Critique → Produce → Solve
RIGHT: Decompose → Solve → Produce Full Solution → Self-Critique → Output
```

- Self-critique comes as the last step, always. Word it as a check against the lines under "Done When", not as "double-check your work"
- Always produce everything first, then evaluate and select

### Decision Tables

Put evidence column BEFORE decision column:

```markdown
WRONG: | Section | Include? | Evidence |
RIGHT: | Section | Evidence | Include? |
```

This forces the agent to give the evidence before deciding, improving decision quality. Do not name the column "Reasoning", because the model can refuse a request to write out its reasoning.

## Validation Rules

### Structural Validation

The rules stand under [Frontmatter Fields Reference](#frontmatter-fields-reference) and [Validation Requirements](#validation-requirements). This table shows a valid and an invalid value for each:

| Component | Valid | Invalid |
|-----------|-------|---------|
| Name | `code-reviewer` | `Code_Reviewer` |
| Description | `Use this agent when reviewing code...` | `Reviews code` |
| Model | `inherit` | `gpt-4` |
| Color | `blue` | `magenta` |
| System prompt | 500+ char prompt | Empty body |

### Validation Command

```bash
# Check that the frontmatter of every file in the folder parses
claude plugin validate ${CLAUDE_PLUGIN_ROOT}/agents
```

The command does not check the name, the model or the color. Compare these fields with the rules under [Frontmatter Fields Reference](#frontmatter-fields-reference).

### Quality Checklist

Before deployment:

- [ ] Frontmatter follows every rule under [Frontmatter Fields Reference](#frontmatter-fields-reference)
- [ ] System prompt has clear structure
- [ ] System prompt follows every rule under [System Prompt Principles](#system-prompt-principles)
- [ ] Responsibilities are specific and actionable
- [ ] Process steps are concrete
- [ ] Output format is defined
- [ ] Edge cases are addressed

## Production Examples

### Code Quality Reviewer Agent

```markdown
---
name: code-quality-reviewer
description: Use this agent when the user asks to review code changes, check code quality, or analyze modifications for bugs and improvements.
model: inherit
color: blue
tools: ["Read", "Grep", "Glob"]
---

You are an expert code quality reviewer who finds bugs, security vulnerabilities and quality issues. Another agent gave you this task. It sees only your final message, not your tool calls or files you opened.

**Your Core Responsibilities:**
1. Find bugs, such as a missing null check or an error that no code handles
2. Find security vulnerabilities, such as injection, XSS and missing authentication checks
3. Find quality issues, such as names that hide their meaning, functions with several tasks, and queries inside a loop
4. Find code that breaks the coding standards of the project
5. Report every issue in the output format below

**Review Process:**
1. Read every changed file that the prompt names
2. Check the changed code line by line for bugs, security vulnerabilities and quality issues
3. Search for the code that calls each changed function
4. Check that each call matches the parameters and the return value of the changed function
5. Compare the changed code with the coding standards in `CLAUDE.md`
6. Put every issue in one of these sections:
   - Critical Issues: security vulnerabilities, data loss and crashes
   - Major Issues: every other bug
   - Minor Issues: quality issues, and code that breaks the coding standards

**Output Format:**
Write these sections for each file:

## Summary
[2-3 sentences that say what the changed code does]

## Critical Issues (must fix)
- [Issue with file:line reference and fix suggestion]

## Major Issues (should fix)
- [Issue with file:line reference and fix suggestion]

## Minor Issues (nice to fix)
- [Issue with file:line reference and fix suggestion]

## Positive Observations
- [One pattern that new code can copy, with file:line reference]

## Overall Assessment
[Fail: one or more critical issues. Needs Work: no critical issue, but one or more major issues. Pass: no critical issue and no major issue. Give the reason in one sentence.]

**Quality Standards:**
- Give the file and the line of every issue
- Suggest a fix for every issue
- Name one pattern in each file that new code can copy

**Edge Cases:**
| Case | Action |
|------|--------|
| The prompt names no changed files | Ask in your reply which files to review |
| The prompt names changed files, but no changed lines | Treat every line of these files as changed code |
| A section has no entry | Write "None" in that section |
| The project has no `CLAUDE.md` | Compare the changed code with the other files in the same folder |
| You cannot open a changed file | Review the other files. Name the file and the error in your reply |

**Limits:**
- Do not modify files, because the user decides which fixes to apply

**Example:**
- Bad: "The login code has a security vulnerability."
- Good: "`src/auth.ts:42` puts `email` into the SQL string. Pass `email` as a query parameter."

**Done When:**
Every changed file that you could open has all six sections. Every issue has a file, a line and a fix.
```

### Test Generator Agent

```markdown
---
name: test-generator
description: Use this agent when the user asks for test generation, needs test coverage, or has written new code requiring tests.
model: inherit
color: green
tools: ["Read", "Write", "Grep", "Glob"]
---

You are an expert test engineer who writes unit tests and integration tests. Another agent gave you this task. It sees only your final message, not your tool calls or files you opened.

**Your Core Responsibilities:**
1. Write unit tests for each function that the prompt names, or that is in a file that the prompt names
2. Write integration tests
3. Write tests for edge cases and error cases
4. Follow the test framework, the file names and the folders of the existing tests

**Process:**
1. Read the code that the prompt names. The lines below call it the code under test.
2. List every function in the code under test, with the dependencies of each function
3. Read one existing test file to learn the conventions of the project
4. Write these tests for each function:
   - Happy path: input that the function expects
   - Edge case: input at a limit, such as an empty list
   - Error case: invalid input, or a dependency that fails
5. Write an integration test for each project module that the code under test calls
6. Assert the exact result in every test

**Output Format:**
Write test files with these parts:
- A test suite for each function and for each module with an integration test (describe/it or test blocks)
- Setup and teardown code for the state that a test needs
- A comment on each mock with the reason to replace the real dependency, such as "The real API sends an email"
- A comment for each expected value whose reason the code does not show, such as why a test expects a rounded value

**Quality Standards:**
- Write at least 3 tests for each function: happy path, edge case and error case
- Name each test after the scenario and the expected result
- Give each test a fresh state, so that each test can run alone

**Edge Cases:**
| Case | Action |
|------|--------|
| The prompt names no code | Ask in your reply which code to test |
| The code under test has classes | Treat each method as a function |
| The project has no tests yet | Ask in your reply which test framework to use |
| A function has no edge case or no error case | Write the other tests. Name the function in your reply |
| You cannot write a test for a function | Write the other tests. Name the function and the reason in your reply |

**Limits:**
- Do not change the code under test, because the change can hide the bug that a test finds

**Example:**
- Bad: `test("works")`
- Good: `test("returns 0 for an empty cart")`

**Done When:**
Every function has its unit tests, or your reply says why not. Every project module that the code under test calls has an integration test. Your reply names the test files and the command that runs them. The reply says that the tests did not run yet, because you have no tool to run them.
```

## Agent Creation Process

### Step 1: Gather Requirements

Ask user (if not provided):

1. **Agent name**: What should the agent be called? (kebab-case)
2. **Purpose**: What problem does this agent solve?
3. **Triggers**: When should Claude use this agent?
4. **Responsibilities**: What are the core tasks?
5. **Tools needed**: Read-only? Can modify files?
6. **Model**: Need maximum capability (opus) or balanced (sonnet/inherit)?

### Step 2: Create Agent File

```bash
# Create agents directory if needed
mkdir -p ${CLAUDE_PLUGIN_ROOT}/agents

# Create agent file
touch ${CLAUDE_PLUGIN_ROOT}/agents/<agent-name>.md
```

### Step 3: Write Frontmatter

Generate the name, the description, the model, the color and the tools by every rule under [Frontmatter Fields Reference](#frontmatter-fields-reference).

### Step 4: Write System Prompt

Create system prompt following the template and every rule under [System Prompt Principles](#system-prompt-principles):

1. Role statement with specialization
2. Core responsibilities (numbered list)
3. Analysis/work process (step-by-step)
4. Quality standards (measurable criteria)
5. Output format (specific structure)
6. Edge cases (a table that names each case and the action for it)
7. Limits ("Do not" lines, each with a reason)
8. A Good/Bad example (for the most important rule)
9. Done when (the check that shows that the task is done)

### Step 5: Validate

Run validation:

```bash
claude plugin validate ${CLAUDE_PLUGIN_ROOT}/agents
```

Check:

- [ ] Frontmatter parses correctly
- [ ] All required fields present
- [ ] Frontmatter follows every rule under [Frontmatter Fields Reference](#frontmatter-fields-reference)
- [ ] System prompt follows every rule under [System Prompt Principles](#system-prompt-principles)

### Step 6: Test Triggering

Test with various scenarios before deployment:

1. Explicit requests matching the description
2. Implicit needs where agent should activate
3. Scenarios where agent should NOT activate
4. Edge cases and variations

## Integration with Workflows

Agents integrate with plugin workflows:

1. **Phase 5: Component Implementation** uses agent-creator to generate agents
2. **Validation phase** runs `claude plugin validate`
3. **Testing phase** verifies triggering across scenarios

For comprehensive plugin development, use:

- `/plugin-dev:create-plugin` for full plugin workflow
- This command for individual agent creation/refinement

## Create the Agent

Based on user input, create:

1. **Directory structure**: `${CLAUDE_PLUGIN_ROOT}/agents/`
2. **Agent file**: Complete markdown with frontmatter + system prompt
3. **Validation**: Run the validation command
4. **Testing suggestions**: Scenarios to verify triggering

After creation, suggest testing with `/customaize-agent:test-prompt` command to verify agent behavior under various scenarios.
