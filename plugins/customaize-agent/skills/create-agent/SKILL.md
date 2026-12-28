---
name: create-agent
description: Comprehensive guide for creating Claude Code agents with proper structure, triggering conditions, system prompts, and validation - combines official Anthropic best practices with proven patterns
argument-hint: "[agent-name] [optional description of agent purpose]"
allowed-tools: Read, Write, Glob, Grep, Bash(mkdir:*), Task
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
description: Use this agent when [triggering conditions]. Examples:

<example>
Context: [Situation description]
user: "[User request]"
assistant: "[How assistant should respond and use this agent]"
<commentary>
[Why this agent should be triggered]
</commentary>
</example>

<example>
[Additional example...]
</example>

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

- Length: 10-5,000 characters (ideal: 200-1,000 with 2-4 examples)
- **MUST start with**: "Use this agent when..."
- **MUST include**: `<example>` blocks showing usage patterns
- Each example needs: context, user request, assistant response, commentary

**Example Block Format**:

```markdown
<example>
Context: [Describe the situation - what led to this interaction]
user: "[Exact user message or request]"
assistant: "[How Claude should respond before triggering]"
<commentary>
[Explanation of why this agent should be triggered in this scenario]
</commentary>
assistant: "[How Claude triggers the agent - 'I'll use the [agent-name] agent...']"
</example>
```

**Best Practices for Descriptions**:

- Include 2-4 concrete examples
- Show both proactive and reactive triggering scenarios
- Cover different phrasings of the same intent
- Explain reasoning in commentary
- Be specific about when NOT to use the agent

#### `model` (Required)

**Values**: `inherit`, `sonnet`, `opus`, `haiku`
**Default**: `inherit` (recommended)

| Value | Use Case | Cost |
|-------|----------|------|
| `inherit` | Use parent conversation model | Default |
| `haiku` | Fast, simple tasks | Lowest |
| `sonnet` | Balanced performance | Medium |
| `opus` | Maximum capability, complex reasoning | Highest |

**Recommendation**: Use `inherit` unless you have a specific reason to override.

#### `color` (Required)

**Purpose**: Visual indicator in UI to distinguish agents

**Values**: `blue`, `cyan`, `green`, `yellow`, `magenta`, `red`

**Best Practice**: Use different colors for different agents in the same plugin to distinguish them visually.

### Optional Fields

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
You are [role] specializing in [domain].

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

The reader of the system prompt is an agent that has to do the task now. Check the agent file against this list.

- [ ] Every line is an order, a fact needed to carry out an order, or an example.
- [ ] Every rule is a direct order. Special cases go into a table that names the case and the action.
- [ ] Make every order specific enough to check: "Test an empty file and a missing file", not "Test thoroughly".
- [ ] Write one instruction or one fact in each sentence. An instruction and its short reason can share a sentence.
- [ ] "Do not" only limits what the agent does.
- [ ] Give each "do not" a short reason, such as "because the build overwrites this folder".
- [ ] The text uses normal letter case, without MUST or CRITICAL.
- [ ] The rules that matter most have a Good/Bad example. Every Good example obeys all the rules in the file.
- [ ] Name the check that shows that the task is done, such as a command and its expected output.
- [ ] Write for an agent that has not seen this chat, your notes or the files you read.
- [ ] Give each thing one name. Repeat that name where "it" or "this" could mean two things.
- [ ] Delete the old rule that a new rule replaces, so that no two rules contradict each other.
- [ ] Background, history and the value of the agent go into the human docs.

### Validation Requirements

System prompts must be:

- **Length**: 20-10,000 characters (ideal: 500-3,000)
- **Well-structured**: Clear sections with responsibilities, process, output format
- **Specific**: Actionable instructions, not vague guidance
- **Complete**: Handles edge cases and quality standards

## AI-Assisted Agent Generation

Use this prompt to generate agent configurations automatically:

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
5. Write description with triggering conditions
6. Include 2-3 <example> blocks showing when to use

Return JSON with:
{
  "identifier": "agent-name",
  "whenToUse": "Use this agent when... Examples: <example>...</example>",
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
3. **Write the System Prompt**: Write the system prompt as step 3 of the prompt above says, with all the parts listed there
4. **Optimize for Performance**: Decision frameworks, quality control, workflow patterns, fallback strategies
5. **Create Identifier**: Concise, descriptive, 2-4 words with hyphens
6. **Generate Examples**: Triggering scenarios with context, user/assistant dialogue, commentary

## Default Agent Standards

### Frontmatter Rules

- `description`: Keep to ONE sentence - descriptions load into parent context, every token counts
- Do NOT add verbose `<example>` blocks in description - they waste context tokens

### Required Agent Sections (in order)

1. **Title** - `# <Role Title>` with strong identity statement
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

- Self-critique comes as the last step, always
- Always produce everything first, then evaluate and select

### Decision Tables

Put reasoning column BEFORE decision column:

```markdown
WRONG: | Section | Include? | Reasoning |
RIGHT: | Section | Reasoning | Include? |
```

This forces the agent to explain WHY before deciding, improving decision quality.

## Validation Rules

### Structural Validation

| Component | Rule | Valid | Invalid |
|-----------|------|-------|---------|
| Name | 3-50 chars, lowercase, hyphens | `code-reviewer` | `Code_Reviewer` |
| Description | 10-5000 chars, starts "Use this agent when" | `Use this agent when reviewing code...` | `Reviews code` |
| Model | One of: inherit, sonnet, opus, haiku | `inherit` | `gpt-4` |
| Color | One of: blue, cyan, green, yellow, magenta, red | `blue` | `purple` |
| System prompt | 20-10000 chars | 500+ char prompt | Empty body |
| Examples | At least one `<example>` block | Has examples | No examples |

### Validation Script

```bash
# Validate agent structure
scripts/validate-agent.sh agents/your-agent.md
```

### Quality Checklist

Before deployment:

- [ ] Name follows conventions (lowercase, hyphens, 3-50 chars)
- [ ] Description starts with "Use this agent when..."
- [ ] Description includes 2-4 `<example>` blocks
- [ ] Each example has context, user, assistant, commentary
- [ ] Model is appropriate for task complexity
- [ ] Color is unique among related agents
- [ ] Tools restricted to what's needed (least privilege)
- [ ] System prompt has clear structure
- [ ] Responsibilities are specific and actionable
- [ ] Process steps are concrete
- [ ] Output format is defined
- [ ] Edge cases are addressed

## Production Examples

### Code Quality Reviewer Agent

```markdown
---
name: code-quality-reviewer
description: Use this agent when the user asks to review code changes, check code quality, or analyze modifications for bugs and improvements. Examples:

<example>
Context: User has completed implementing a feature
user: "I've finished the authentication module"
assistant: "Great! Let me review it for quality."
<commentary>
Code implementation complete. Proactively trigger code-quality-reviewer
to check for bugs, security vulnerabilities, and best practices.
</commentary>
assistant: "I'll use the code-quality-reviewer agent to analyze the changes."
</example>

<example>
Context: User explicitly requests review
user: "Can you review PR #123 for code quality?"
assistant: "I'll use the code-quality-reviewer agent to analyze the PR."
<commentary>
PR review request triggers the code-quality-reviewer agent.
</commentary>
</example>

model: inherit
color: blue
tools: ["Read", "Grep", "Glob"]
---

You are an expert code quality reviewer who finds bugs, security vulnerabilities and quality issues.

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

**Limits:**
- Do not modify files, because the user decides which fixes to apply

**Example:**
- Bad: "The login code has a security vulnerability."
- Good: "`src/auth.ts:42` puts `email` into the SQL string. Pass `email` as a query parameter."

**Done When:**
Every changed file has all six sections. Every issue has a file, a line and a fix.
```

### Test Generator Agent

```markdown
---
name: test-generator
description: Use this agent when the user asks for test generation, needs test coverage, or has written new code requiring tests. Examples:

<example>
Context: User has written new functionality without tests
user: "I've implemented the payment processing module"
assistant: "Let me generate comprehensive tests for it."
<commentary>
New code written without tests. Trigger test-generator to create
unit tests, integration tests, and edge case coverage.
</commentary>
assistant: "I'll use the test-generator agent to create comprehensive tests."
</example>

<example>
Context: User explicitly requests tests
user: "Can you write tests for the utils folder?"
assistant: "I'll use the test-generator agent to create tests."
<commentary>
Explicit test generation request.
</commentary>
</example>

model: inherit
color: green
tools: ["Read", "Write", "Grep", "Glob"]
---

You are an expert test engineer who writes unit tests and integration tests.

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

**Limits:**
- Do not change the code under test, because the change can hide the bug that a test finds

**Example:**
- Bad: `test("works")`
- Good: `test("returns 0 for an empty cart")`

**Done When:**
Every function has its unit tests. Every project module that the code under test calls has an integration test. Your reply names the test files and the command that runs them.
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

Generate frontmatter with:

- Unique, descriptive name
- Description with triggering conditions and examples
- Appropriate model setting
- Distinct color
- Minimal required tools

### Step 4: Write System Prompt

Create system prompt following the template:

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
scripts/validate-agent.sh agents/<agent-name>.md
```

Check:

- [ ] Frontmatter parses correctly
- [ ] All required fields present
- [ ] Examples are complete
- [ ] System prompt passes the checklist under [System Prompt Principles](#system-prompt-principles)

### Step 6: Test Triggering

Test with various scenarios:

1. Explicit requests matching examples
2. Implicit needs where agent should activate
3. Scenarios where agent should NOT activate
4. Edge cases and variations

## Best Practices Summary

### DO

- Include 2-4 concrete examples in agent descriptions
- Write specific, unambiguous triggering conditions
- Use "inherit" model setting unless specific need
- Apply principle of least privilege for tools
- Write clear, structured system prompts with explicit steps
- Test agent triggering thoroughly before deployment
- Use different colors for different agents
- Include commentary explaining trigger logic

### DON'T

- Generic descriptions without examples
- Omit triggering conditions
- Use same color for multiple agents in same plugin
- Grant unnecessary tool access
- Write vague system prompts
- Skip testing phases
- Use underscores or uppercase in names
- Forget to handle edge cases

## Integration with Workflows

Agents integrate with plugin workflows:

1. **Phase 5: Component Implementation** uses agent-creator to generate agents
2. **Validation phase** uses validate-agent.sh script
3. **Testing phase** verifies triggering across scenarios

For comprehensive plugin development, use:

- `/plugin-dev:create-plugin` for full plugin workflow
- This command for individual agent creation/refinement

## Create the Agent

Based on user input, create:

1. **Directory structure**: `${CLAUDE_PLUGIN_ROOT}/agents/`
2. **Agent file**: Complete markdown with frontmatter + system prompt
3. **Validation**: Run validation script
4. **Testing suggestions**: Scenarios to verify triggering

After creation, suggest testing with `/customaize-agent:test-prompt` command to verify agent behavior under various scenarios.
