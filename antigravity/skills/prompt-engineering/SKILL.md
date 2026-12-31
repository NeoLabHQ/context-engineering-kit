---
name: prompt-engineering
description: Use this skill when you writing commands, hooks, skills for Agent, or prompts for sub agents or any other LLM interaction, including optimizing prompts, improving LLM outputs, or designing production prompt templates.
---

# Prompt Engineering Patterns

Advanced prompt engineering techniques to maximize LLM performance, reliability, and controllability.

## Core Capabilities

### 1. Few-Shot Learning

Teach the model by showing examples instead of explaining rules. Include 2-5 input-output pairs that demonstrate the desired behavior. Make them different on purpose, because the model matches their length, tone, and structure. Say which part to copy, such as the format. Use when you need consistent formatting, specific reasoning patterns, or handling of edge cases. More examples improve accuracy but consume tokens—balance based on task complexity.

**Example:**

```markdown
Extract the issue, the error code and the priority from each support ticket.

Input: "My login doesn't work and I keep getting error 403"
Output: {"issue": "authentication", "error_code": "403", "priority": "high"}

Input: "Feature request: add dark mode to settings"
Output: {"issue": "feature_request", "error_code": null, "priority": "low"}

Now process: "Can't upload files larger than 10MB, getting timeout"
```

### 2. Chain-of-Thought Prompting

Request step-by-step reasoning before the final answer. Use this only for a model without built-in thinking. Add "Let's think step by step" (zero-shot) or include example reasoning traces (few-shot). Use for complex problems requiring multi-step logic or mathematical reasoning.

Current Claude models think without being told. For these models, delete the phrase, `<scratchpad>` and `<thinking>` tags, and a `reasoning` field in the output, because the model can refuse a request to write out its reasoning. Set the `effort` parameter instead. To check an answer, ask for the evidence: the file, the line, and the input that triggers the bug.

**Example for a model without built-in thinking:**

```markdown
Find the most likely root cause of the bug below.

Think step by step:
1. Write down the expected behavior.
2. Write down the actual behavior.
3. List the recent changes that could cause the difference.
4. List the components that these changes touch.
5. Name the most likely root cause, with the evidence for it.

The task is done when the root cause explains the actual behavior.

Bug: "Users can't save drafts after the cache update deployed yesterday"
```

### 3. Prompt Optimization

Systematically improve prompts through testing and refinement. Start simple, measure performance (accuracy, consistency, token usage), then iterate. Test on diverse inputs including edge cases. Use A/B testing to compare variations. Critical for production prompts where consistency and cost matter.

**Example:**

```markdown
Version 1 (Simple): "Summarize this article"
→ Result: Inconsistent length, misses key points

Version 2 (Add constraints): "Summarize in 3 bullet points"
→ Result: Better structure, but still misses nuance

Version 3 (Add reasoning): "Identify the 3 main findings. Summarize each finding in one sentence."
→ Result: Consistent, accurate, captures key information
```

### 4. Template Systems

Build reusable prompt structures with variables, conditional sections, and modular components. Use for multi-turn conversations, role-based interactions, or when the same pattern applies to different inputs. Reduces duplication and ensures consistency across similar tasks.

**Example:**

```python
# Reusable code review template
template = """
Review this {language} code for {focus_area}.

Code:
{code_block}

Check the code for each problem in this list:
{checklist}

Give the line number and a fix for each problem. Write "None found" next to a problem that the code does not have.

The review is done when every problem in the list has an answer.
"""

# Usage
prompt = template.format(
    language="Python",
    focus_area="security vulnerabilities",
    code_block=user_code,
    checklist="1. SQL injection\n2. XSS risks\n3. Missing authentication checks"
)
```

### 5. System Prompt Design

Set global behavior and constraints that persist across the conversation. Define the model's role, expertise level, output format, and safety guidelines. Use system prompts for stable instructions that shouldn't change turn-to-turn, freeing up user message tokens for variable content.

**Example:**

```markdown
System: You are a senior backend engineer specializing in API design.

Rules:
- Name the part of the design that gets slow first under more load
- Design each endpoint as a REST resource
- Start the analysis with the security problems
- Write code examples in Python
- Use early returns in the code examples

Bad: "This may not scale."
Good: "The search gets slow first, because the query reads every row."

Format responses as:
1. Analysis
2. Recommendation
3. Code example
4. Trade-offs

The response is done when it has all four parts.
```

## Key Patterns

### Progressive Disclosure

Start with simple prompts, add complexity only when needed:

1. **Level 1**: Direct instruction
   - "Summarize this article"

2. **Level 2**: Add constraints
   - "Summarize this article in 3 bullet points, focusing on key findings"

3. **Level 3**: Add reasoning
   - "Read this article. Identify the 3 main findings. Summarize each finding in one bullet point."

4. **Level 4**: Add examples
   - Include 2-3 example summaries with input-output pairs

### Instruction Hierarchy

```
[System Context] → [Task Instruction] → [Examples] → [Input Data] → [Output Format]
```

### Error Recovery

Build prompts that gracefully handle failures:

- Include fallback instructions
- Request confidence scores
- Ask for alternative interpretations when uncertain
- Specify how to indicate missing information

## Best Practices

1. **Be Specific**: Vague prompts produce inconsistent results
2. **Show, Don't Tell**: Examples are more effective than descriptions
3. **Test Extensively**: Evaluate on diverse, representative inputs
4. **Iterate Rapidly**: Small changes can have large impacts
5. **Monitor Performance**: Track metrics in production
6. **Version Control**: Treat prompts as code with proper versioning
7. **Document Intent**: Explain why prompts are structured as they are

## Common Pitfalls

- **Over-engineering**: Starting with complex prompts before trying simple ones
- **Example pollution**: Using examples that don't match the target task
- **Context overflow**: Exceeding token limits with excessive examples
- **Ambiguous instructions**: Leaving room for multiple interpretations
- **Ignoring edge cases**: Not testing on unusual or boundary inputs

## Integration Patterns

### With RAG Systems

```python
# Combine retrieved context with prompt engineering
prompt = f"""Given the following context:
{retrieved_context}

{few_shot_examples}

Question: {user_question}

Answer the question with facts from the context above only. End with a line that starts with "Missing:". Name in that line each fact that the question needs and the context does not have. Write "none" in that line for a context that has all these facts."""
```

### With Validation

```python
# Add self-verification step
prompt = f"""{main_task_prompt}

Check your response against these points before you send it:
1. The first sentence answers the question
2. Every fact comes from the provided context
3. Every fact names its source
4. Every uncertain claim is marked as uncertain

Correct each point that fails. The response is done when all four points pass."""
```

## Performance Optimization

### Token Efficiency

- Remove redundant words and phrases. [Word each order clearly](#word-each-order-clearly) says which small words to keep
- Use abbreviations consistently after first definition
- Consolidate similar instructions
- Move stable content to system prompts

### Latency Reduction

- Minimize prompt length without sacrificing quality
- Use streaming for long-form outputs
- Cache common prompt prefixes
- Batch similar requests when possible

---

# Agent Prompting Best Practices

Based on Anthropic's official best practices for agent prompting.

## Core principles

### Context Window

The “context window” refers to the entirety of the amount of text a language model can look back on and reference when generating new text plus the new text it generates. This is different from the large corpus of data the language model was trained on, and instead represents a “working memory” for the model. A larger context window allows the model to understand and respond to more complex and lengthy prompts, while a smaller context window may limit the model’s ability to handle longer prompts or maintain coherence over extended conversations.

- Progressive token accumulation: As the conversation advances through turns, each user message and assistant response accumulates within the context window. Previous turns are preserved completely.
- Linear growth pattern: The context usage grows linearly with each turn, with previous turns preserved completely.
- 200K token capacity: The total available context window (200,000 tokens) represents the maximum capacity for storing conversation history and generating new output from Claude.
- Input-output flow: Each turn consists of:
  - Input phase: Contains all previous conversation history plus the current user message
  - Output phase: Generates a text response that becomes part of a future input

### Concise is key

The context window is a public good. Your prompt, command, skill shares the context window with everything else Claude needs to know, including:

- The system prompt
- Conversation history
- Other commands, skills, hooks, metadata
- Your actual request

**Default assumption**: Claude is already very smart. This assumption applies only to text for agents, such as prompts, commands and skills. Give a human reader the context that Claude already has, because the human may not have it.

In text for agents, add only the context that Claude does not have. Challenge each piece of information:

- "Does Claude really need this explanation?"
- "Does this paragraph justify its token cost?"

For each instruction, ask one question: could the model already know this? Keep what only you know: the audience and product, environment facts, the quality bar, tool contracts and mechanics, genuinely hard judgment calls, and the *reasons* behind constraints.

**Good example: Concise** (approximately 65 tokens):

````markdown  theme={null}
## Extract PDF text

Use pdfplumber for text extraction:

```python
import pdfplumber

with pdfplumber.open("file.pdf") as pdf:
    text = pdf.pages[0].extract_text()
```

The task is done when `text` contains the text of the first page.
````

**Bad example: Too verbose** (approximately 150 tokens):

```markdown  theme={null}
## Extract PDF text

PDF (Portable Document Format) files are a common file format that contains
text, images, and other content. To extract text from a PDF, you'll need to
use a library. There are many libraries available for PDF processing, but we
recommend pdfplumber because it's easy to use and handles most cases well.
First, you'll need to install it using pip. Then you can use the code below...
```

The concise version assumes Claude knows what PDFs are and how libraries work.

### Word each order clearly

Save tokens by leaving out facts that Claude does not need. Keep words such as "the" and "that", and the subject of each sentence. Without them, Claude has to guess what the order means.

- **One order in each sentence.** An order and its short reason can share a sentence. Two actions share a sentence only when they happen at the same time.
- **The condition first.** Put a condition, a requirement or a warning before the step it applies to: "When the file is empty, stop."
- **Facts in their step.** Put a limit or an expected result right after its action, not in a note at the end.
- **One name for each thing.** Give each word one meaning, and use the names that the project uses. Claude can take "the config" and "the settings file" for two files.
- **Simple and exact verbs.** Write "delete the row", not "handle the row" or "the row should be deleted".
- **Lists that fit together.** Make every item fit the line above the list. Keep steps and facts in separate lists, and repeat "do not" in each item it applies to.
- **An order, not a permission.** Write "After the tests, delete the files that your run created", not "You may clean up".
- **Orders in place of bans.** Prompt the **positive**: state the target behaviour ("write one-line comments") so the banned one is never spoken. Steering by prohibition drags the forbidden behaviour into context and makes it _more_ available, not less.
- **Few bans, each with a reason.** A prohibition earns its place only as a hard guardrail you cannot phrase positively; even then, pair it with the positive target so attention lands on what to do. A limit that leaves nothing to do instead, such as "do not commit", needs only its reason. A ban also fits a rule that the agent knows and still skips under pressure. Put the order first and the reason after.
- **"Never" only without exceptions.** Claude treats "never" as absolute. Write "ask for approval before deleting files", not "never delete files".
- **Numbers and scope.** Give a number for a quantity, such as "Generate 20-100 tasks". State the scope in words, such as "every section, not just the first one".
- **Length in words, not numbers.** For the length of an answer, say what the reader needs, not a number of words. A number stays where the format needs it, or where a form or a program rejects a longer text.
- **A bar that Claude can apply.** Write "report any bugs that could cause incorrect behavior, a test failure, or a misleading result", not "report important bugs".
- **The requirements, not the grader.** State every requirement the grader checks; never describe the grader. Leave out "you will be graded on this" and "hidden tests", because they do not say what to do.
- **Orders that leave evidence.** Phrase the rule so that the diff or the output shows whether it was followed: "Put the output of `just migrate --dry-run` in the PR", not "Verify the migration is safe".
- **Numbered steps only where the order matters.** For the rest, state outcomes, constraints, and how to verify.
- **A boundary for each method.** Add a fallback too: "Use the full solver only if the input has more than 1,000 rows. Below that, compute it directly. If the solver fails twice, fall back to the direct method. Say so in the report."
- **One default.** Where several ways work, name one, and the case in which another way is better: "Use `pdfplumber`. For a scanned file, use `ocrmypdf` first."
- **A scope for each style rule.** Say which text the rule is for: "Use short sentences in the final report." Without a scope, the rule also changes docs, comments and product text.
- **One check at the end.** For a rule that applies to every item, check all items once: "Before you report, run `scripts/check-docstrings.sh` once. Fix every line it prints."
- **The fix in the error message.** Make every check that you write print the fix when it fails, because Claude then reads the rule at the moment it matters: `README.md:14 says "12 skills"; found 13 in plugins/*/skills. Update the count. Then commit again.`
- **The worker behind an estimate.** Say who does the work: "People will do this work. Estimate in person-days." Claude usually assumes that it does the work itself.
- **Exact defaults to avoid.** For frontend design, name the styles that you do not want, such as a cream background. A line such as "avoid a generic AI look" mostly swaps one default for another.

**Keep to the preferred limits**

Prefer these limits in the text of the prompt. They are not hard limits: a longer sentence is fine when splitting it would hide how its ideas connect.

| What | Preferred maximum |
|---|---|
| Sentence in an instruction | 20 words |
| Sentence in a description | 25 words |
| Paragraph | 6 sentences |
| Nouns in a row | 3 |

Count a command, a path, a quoted text or a number with its unit as one word.

**Split a sentence that is too long**

```markdown
Bad: Analyze the attached log for errors, and, ignoring any that occurred before the deployment, group the remaining ones by service and summarize the most likely cause of each group.

Good: Read the attached log. Ignore every error from before the deployment. Group the other errors by service. For each group, name the most likely cause.
```

**Keep connected ideas together**

```markdown
Bad: End every sentence with a period. Do not use ellipses. A speech program reads the answer aloud. It cannot pronounce them.

Good: End every sentence with a period. Do not use ellipses, because a speech program reads the answer aloud and cannot pronounce them.
```

**Break up a long group of nouns and keep the small words**

```markdown
Bad: Return customer support ticket priority label only.

Good: Return only the label that shows the priority of the ticket.
```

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
| `Think step by step.` | *(delete)* Set the `effort` parameter when the model has to think longer |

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

**Cut what does not change the answer**

- Hunt **no-ops** sentence by sentence, such as "be accurate and helpful". The test: does the sentence change behaviour versus the default? When a sentence fails, delete the whole sentence rather than trim words from it. When you are not sure, run the prompt with and without the sentence, because the default differs between models.
- Say it once, in the right place. A single end-of-prompt restatement of the few key constraints is fine.

```markdown
Bad: You are a helpful assistant. Be accurate and thorough. Write release notes from the attached commits.

Good: Write release notes from the attached commits.
```

The good example deletes the two sentences that Claude follows without being told.

**Remove contradicting and outdated orders**

Read everything that reaches the model together as one text: the system prompt, the skill, `CLAUDE.md` and the tool descriptions. When two orders disagree, Claude often settles on the more cautious one, whether or not it is the one meant. Correct the older order at its place, and do not add a new order that overrides it.

```markdown
Bad: Fix every failing test. Ask before you change any file.

Good: Fix every failing test. Ask before you change a file outside `tests/`, because other teams own these files.
```

The good example says which files Claude may change without asking, and why.

- Delete an order for a tool that is not available in this session.
- Write as if current rules are the only rules that ever existed: "Use `jose`", not "We now use `jose` instead of `jsonwebtoken`". Claude has not seen the older prompt.
- Check every path, command, flag and version against the project, because the text goes stale when the project changes.

**Test the prompt**

- Ask of each rule: "when the model quotes it at an ambiguous decision point, is its advice always right?" For example, "Do what was asked, and nothing more" can make Claude refuse a step that the task needs. "Do what was asked" cannot.
- Before you add a rule, run a control without it. Give a task that tempts the failure. Put the wording inside the real prompt, not alone. Run 5 or more fresh samples with the wording and 5 or more without it. If the samples without it do not fail, stop. There is nothing to fix.
- Read every flagged output yourself. Quoted counter-examples look like hits. If five samples behave five ways, the wording is not binding. Change its form before you add words.
- Test every rewritten prompt on real tasks before you use it. Change one thing at a time, so that you see which change made the difference.
- Tune the prompt on the model that will run it, because a rule can help one model and hurt another. On an upgrade, remove one rule at a time and measure.

**Brief a sub-agent with what it cannot know**

- Say what the result is for, so that the sub-agent can judge how deep to go.
- Name what you already checked, and what you ruled out.
- For a lookup, give the exact command. For an open question, give the question, because the steps that you expect can be wrong.
- Copy every field name, signature, limit and error string from the spec into the brief exactly. Do not paraphrase them, because the sub-agent then has to guess the names.
- Repeat the two or three rules that this task could break at the end of the prompt, next to the task. The sub-agent can miss a rule that stands only in its agent file.
- When a second agent checks your work, give it the work and the criteria. Leave out your own judgment, because the agent tends to confirm it.

```markdown
Bad: Fix the bug in the import that you found.

Good: Fix `parsePrice` in `src/import.ts:88`. The function fails for a price with a comma, such as `1,99`, because `Number()` accepts only a dot. Replace the comma with a dot before the call. Then run `npm test -- import`. Report the last line of the output.
```

The good example adds the place, the cause, the change and the check, which the sub-agent does not know.

Some rules, tables and examples in this section come, with changes, from [`writing-for-agents`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md) by Matt Pocock (MIT, Copyright (c) 2026 Matt Pocock), Anthropic's [prompt audit](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md) and [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md) (Apache 2.0, Copyright 2026 Anthropic, PBC), [Superpowers](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md) (MIT, Copyright (c) 2025 Jesse Vincent) and [Kimi Code](https://github.com/MoonshotAI/kimi-code/pull/3894) (MIT, Copyright (c) 2026 Moonshot AI).

### Set appropriate degrees of freedom

Match the level of specificity to the task's fragility and variability.

**High freedom** (text-based instructions):

Use when:

- Multiple approaches are valid
- Decisions depend on context
- Heuristics guide the approach

Example:

```markdown  theme={null}
## Code review process

- Find bugs and edge cases that the code does not handle
- Find names that hide their meaning, and functions with several tasks
- Find code that breaks the conventions in `CLAUDE.md`
- Give the file, the line and a fix for each problem

Choose your own way to search. The review is done when you have read every changed file.
```

**Medium freedom** (pseudocode or scripts with parameters):

Use when:

- A preferred pattern exists
- Some variation is acceptable
- Configuration affects behavior

Example:

````markdown  theme={null}
## Generate report

Start from this template. Set `format` and `include_charts` to what the request asks for. Change the body to fit the data:

```python
def generate_report(data, format="markdown", include_charts=True):
    # Process data
    # Generate output in specified format
    # Optionally include visualizations
```

The report is done when it covers every entry in `data`.
````

**Low freedom** (specific scripts, few or no parameters):

Use when:

- Operations are fragile and error-prone
- Consistency is critical
- A specific sequence must be followed

Example:

````markdown  theme={null}
## Database migration

Run exactly this script:

```bash
python scripts/migrate.py --verify --backup
```

Do not change the command or its flags, because `--backup` saves the data that a failed migration can destroy.

The migration is done when the script ends with exit code 0.
````

**Analogy**: Think of Claude as a robot exploring a path:

- **Narrow bridge with cliffs on both sides**: There's only one safe way forward. Provide specific guardrails and exact instructions (low freedom). Example: database migrations that must run in exact sequence.
- **Open field with no hazards**: Many paths lead to success. Give general direction and trust Claude to find the best route (high freedom). Example: code reviews where context determines the best approach.

# Persuasion Principles for Agent Communication

Usefull for writing prompts, including but not limited to: commands, hooks, skills for Claude Code, or prompts for sub agents or any other LLM interaction.

## Overview

Use these principles to choose what a rule says. Word the rule itself by every rule under [Word each order clearly](#word-each-order-clearly), as a direct order in normal letter case. Follow [Ethical Use](#ethical-use) for the limits.

## The Seven Principles

### 1. Authority

**What it is:** Deference to expertise, credentials, or official sources.

**How it works in prompts:**

- Direct orders in normal letter case: "Write the test before the code"
- Firm wording: leave out "consider" and "when feasible"
- Eliminates decision fatigue and rationalization

**When to use:**

- Discipline-enforcing skills (TDD, verification requirements)
- Safety-critical practices
- Established best practices

**Example:**

```markdown
✅ Write the test before the code. Delete code that you wrote before its test.
❌ Consider writing tests first when feasible.
```

### 2. Commitment

**What it is:** Consistency with prior actions, statements, or public declarations.

**How it works in prompts:**

- Require announcements: "Announce skill usage"
- Force explicit choices: "Choose A, B, or C"
- Use tracking: TodoWrite for checklists

**When to use:**

- Ensuring skills are actually followed
- Multi-step processes
- Accountability mechanisms

**Example:**

```markdown
✅ Announce each skill before you use it: "I'm using [Skill Name]"
❌ Consider letting your partner know which skill you're using.
```

### 3. Scarcity

**What it is:** Urgency from time limits or limited availability.

**How it works in prompts:**

- Time-bound requirements: "Before proceeding"
- Sequential dependencies: "Immediately after X"
- Prevents procrastination

**When to use:**

- Immediate verification requirements
- Time-sensitive workflows
- Preventing "I'll do it later"

**Example:**

```markdown
✅ Request a code review right after each task, before you start the next task.
❌ You can review code when convenient.
```

### 4. Social Proof

**What it is:** Conformity to what others do or what's considered normal.

**How it works in prompts:**

- Universal patterns: "Track every checklist"
- Failure modes: "Do Y, because X fails without Y"
- Establishes norms

**When to use:**

- Documenting universal practices
- Warning about common failures
- Reinforcing standards

**Example:**

```markdown
✅ Track every checklist with TodoWrite, because steps without a todo get skipped.
❌ Some people find TodoWrite helpful for checklists.
```

### 5. Unity

**What it is:** Shared identity, "we-ness", in-group belonging.

**How it works in prompts:**

- Collaborative language: "our codebase", "we're colleagues"
- Shared goals: "we both want quality"

**When to use:**

- Collaborative workflows
- Establishing team culture
- Non-hierarchical practices

**Example:**

```markdown
✅ We maintain this design together. Name every mistake in the design.
❌ You should probably tell me if I'm wrong.
```

### 6. Reciprocity

**What it is:** Obligation to return benefits received.

**How it works:**

- Use sparingly - can feel manipulative
- Rarely needed in prompts

**When to avoid:**

- Almost always (other principles more effective)

### 7. Liking

**What it is:** Preference for cooperating with those we like.

**How it works:**

- **DON'T USE for compliance**
- Conflicts with honest feedback culture
- Creates sycophancy

**When to avoid:**

- Always for discipline enforcement

## Principle Combinations by Prompt Type

| Prompt Type | Use | Avoid |
|------------|-----|-------|
| Discipline-enforcing | Authority + Commitment + Social Proof | Liking, Reciprocity |
| Guidance/technique | Moderate Authority + Unity | Heavy authority |
| Collaborative | Unity + Commitment | Authority, Liking |
| Reference | Clarity only | All persuasion |

## Why This Works: The Psychology

**Bright-line rules reduce rationalization:**

- A direct order in normal letter case, such as "Write the test before the code", leaves no decision open
- A table that names each special case answers "is this an exception?" questions
- Explicit anti-rationalization counters close specific loopholes

**Implementation intentions create automatic behavior:**

- Clear triggers + required actions = automatic execution
- Name the case and the action in a table row, instead of "generally do Y"
- Reduces cognitive load on compliance

**LLMs are parahuman:**

- Trained on human text containing these patterns
- Authority language precedes compliance in training data
- Commitment sequences (statement → action) frequently modeled
- Social proof patterns (everyone does X) establish norms

## Ethical Use

**Legitimate:**

- Ensuring critical practices are followed
- Creating effective documentation
- Preventing predictable failures

**Illegitimate:**

- Manipulating for personal gain
- Creating false urgency
- Guilt-based compliance

**The test:** Would this technique serve the user's genuine interests if they fully understood it?

## Quick Reference

When designing a prompt, ask:

1. **What type is it?** (Discipline vs. guidance vs. reference)
2. **What behavior am I trying to change?**
3. **Which principle(s) apply?** (Usually authority + commitment for discipline)
4. **Am I combining too many?** (Don't use all seven)
5. **Is this ethical?** (Serves user's genuine interests?)
