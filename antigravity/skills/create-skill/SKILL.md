---
name: create-skill
description: Guide for creating effective skills. This command should be used when users want to create a new skill (or update an existing skill) that extends Claude's capabilities with specialized knowledge, workflows, or tool integrations. Use when creating new skills, editing existing skills, or verifying skills work before deployment - applies TDD to process documentation by testing with subagents before writing, iterating until bulletproof against rationalization

---

# Create Skill Command

This command provides guidance for creating effective skills.

## Overview

**Writing skills IS Test-Driven Development applied to process documentation.**

**Personal skills live in agent-specific directories (`~/.claude/skills` for Claude Code, `~/.codex/skills` for Codex)**

You write test cases (pressure scenarios with subagents), watch them fail (baseline behavior), write the skill (documentation), watch tests pass (agents comply), and refactor (close loopholes).

**Core principle:** If you didn't watch an agent fail without the skill, you don't know if the skill teaches the right thing.

**REQUIRED BACKGROUND:** You MUST understand Test-Driven Development before using this skill. That skill defines the fundamental RED-GREEN-REFACTOR cycle. This skill adapts TDD to documentation.

**Official guidance:** The Anthropic's official skill authoring best practices provided at the `/apply-anthropic-skill-best-practices` command, they enhance  `prompt-engineering` skill. Use skill and the document, as they not copy but add to each other. These document provides additional patterns and guidelines that complement the TDD-focused approach in this skill.

## About Skills

Each skill is one folder. The file `SKILL.md` in that folder holds the instructions. The folder
can also hold scripts, reference files and templates that the instructions use.

## What is a Skill?

A **skill** is a set of instructions that an agent carries out, with the facts and examples needed for them. Write the skill as orders for that agent, not as background reading for a human.

**Skills are:** Reusable instructions for a technique, a pattern or a tool

**Skills are NOT:** Narratives about how you solved a problem once

### What Skills Provide

1. Specialized workflows - Multi-step procedures for specific domains
2. Tool integrations - Instructions for working with specific file formats or APIs
3. Domain expertise - Company-specific knowledge, schemas, business logic
4. Bundled resources - Scripts, references, and assets for complex and repetitive tasks

## TDD Mapping for Skills

| TDD Concept | Skill Creation |
|-------------|----------------|
| **Test case** | Pressure scenario with subagent |
| **Production code** | Skill document (SKILL.md) |
| **Test fails (RED)** | Agent violates rule without skill (baseline) |
| **Test passes (GREEN)** | Agent complies with skill present |
| **Refactor** | Close loopholes while maintaining compliance |
| **Write test first** | Run baseline scenario BEFORE writing skill |
| **Watch it fail** | Document exact rationalizations agent uses |
| **Minimal code** | Write skill addressing those specific violations |
| **Watch it pass** | Verify agent now complies |
| **Refactor cycle** | Find new rationalizations → plug → re-verify |

The entire skill creation process follows RED-GREEN-REFACTOR.

## When to Create a Skill

**Create when:**

- Technique wasn't intuitively obvious to you
- You'd reference this again across projects
- Pattern applies broadly (not project-specific)
- Others would benefit

**Don't create for:**

- One-off solutions
- Standard practices well-documented elsewhere
- Project-specific conventions (put in CLAUDE.md)

## Skill Types

### Technique

Concrete method with steps to follow (condition-based-waiting, root-cause-tracing)

### Pattern

Way of thinking about problems (flatten-with-flags, test-invariants)

### Reference

API docs, syntax guides, tool documentation (office docs)

## Directory Structure

```
skills/
  skill-name/
    SKILL.md              # Main instructions (required)
    supporting-file.*     # Only if needed
```

**Flat namespace** - all skills in one searchable namespace

**Separate files for:**

1. **Heavy reference** (100+ lines) - API docs, comprehensive syntax
2. **Reusable tools** - Scripts, utilities, templates

**Keep inline:**

- Principles and concepts
- Code patterns (< 50 lines)
- Everything else

## Anatomy of a Skill

Every skill consists of a required SKILL.md file and optional bundled resources:

```
skill-name/
├── SKILL.md (required)
│   ├── YAML frontmatter metadata (required)
│   │   ├── name: (required)
│   │   └── description: (required)
│   └── Markdown instructions (required)
└── Bundled Resources (optional)
    ├── scripts/          - Executable code (Python/Bash/etc.)
    ├── references/       - Documentation intended to be loaded into context as needed
    └── assets/           - Files used in output (templates, icons, fonts, etc.)
```

## SKILL.md (required)

**Metadata Quality:** The `name` and `description` in YAML frontmatter determine when Claude will use the skill. Write the description by every rule under [Rich Description Field](#1-rich-description-field).

### SKILL.md Structure

**Frontmatter (YAML):**

- Only two fields supported: `name` and `description`
- Max 1024 characters total
- `name`: Use letters, numbers, and hyphens only (no parentheses, special chars)
- `description`: Follow [Rich Description Field](#1-rich-description-field)

```markdown
---
name: Skill-Name-With-Hyphens
description: Use when [specific triggering conditions and symptoms] - [what the skill does, written in third person]
---

# Skill Name

## What to Do
[1-2 direct orders in normal letter case, such as "Write the rollback script before the migration". Then the check that shows that the task is done.]

## When to Use
[Small inline flowchart for a decision that is easy to get wrong]

Bullet list with symptoms and use cases
Cases where the skill does not apply

## Core Pattern (for techniques/patterns)
Before/after code comparison

## Quick Reference
Table or bullets for scanning common operations

## Implementation
Inline code for simple patterns
Link to file for heavy reference or reusable tools

## Common Mistakes
What goes wrong + fixes
```

#### Bundled Resources (optional)

##### Scripts (`scripts/`)

Executable code (Python/Bash/etc.) for tasks that require deterministic reliability or are repeatedly rewritten.

- **When to include**: When the same code is being rewritten repeatedly or deterministic reliability is needed
- **Example**: `scripts/rotate_pdf.py` for PDF rotation tasks
- **Benefits**: Token efficient, deterministic, may be executed without loading into context
- **Note**: Scripts may still need to be read by Claude for patching or environment-specific adjustments

##### References (`references/`)

Documentation and reference material intended to be loaded as needed into context to inform Claude's process and thinking.

- **When to include**: For documentation that Claude should reference while working
- **Examples**: `references/finance.md` for financial schemas, `references/mnda.md` for company NDA template, `references/policies.md` for company policies, `references/api_docs.md` for API specifications
- **Use cases**: Database schemas, API documentation, domain knowledge, company policies, detailed workflow guides
- **Benefits**: Keeps SKILL.md lean, loaded only when Claude determines it's needed
- **Best practice**: If files are large (>10k words), include grep search patterns in SKILL.md
- **Avoid duplication**: Information should live in either SKILL.md or references files, not both. Prefer references files for detailed information unless it's truly core to the skill—this keeps SKILL.md lean while making information discoverable without hogging the context window. Keep only essential procedural instructions and workflow guidance in SKILL.md; move detailed reference material, schemas, and examples to references files.

##### Assets (`assets/`)

Files not intended to be loaded into context, but rather used within the output Claude produces.

- **When to include**: When the skill needs files that will be used in the final output
- **Examples**: `assets/logo.png` for brand assets, `assets/slides.pptx` for PowerPoint templates, `assets/frontend-template/` for HTML/React boilerplate, `assets/font.ttf` for typography
- **Use cases**: Templates, images, icons, boilerplate code, fonts, sample documents that get copied or modified
- **Benefits**: Separates output resources from documentation, enables Claude to use files without loading them into context

### Progressive Disclosure Design Principle

Skills use a three-level loading system to manage context efficiently:

1. **Metadata (name + description)** - Always in context (~100 words)
2. **SKILL.md body** - When skill triggers (<5k words)
3. **Bundled resources** - As needed by Claude (Unlimited*)

*Unlimited because scripts can be executed without reading into context window.

## Claude Search Optimization (CSO)

**Critical for discovery:** Future Claude needs to FIND your skill

### 1. Rich Description Field

**Purpose:** Claude reads description to decide which skills to load for a given task. Make it answer: "Should I read this skill right now?"

**Format:** Includes BOTH what it does AND when to use it. Be specific about both. Start with "Use when..." to focus on triggering conditions, then explain what it does. Keep under 500 characters if possible

**Content:**

- Use concrete triggers, symptoms, situations, and contexts that signal this skill applies
- Describe the *problem* (race conditions, inconsistent behavior) not *language-specific symptoms* (setTimeout, sleep)
- Keep triggers technology-agnostic unless the skill itself is technology-specific
- If skill is technology-specific, make that explicit in the trigger
- Write in third person (injected into system prompt), such as "replaces arbitrary timeouts" instead of "I can help you replace timeouts"

```yaml
# ❌ BAD: Too abstract, vague, doesn't include when to use
description: For async testing

# ❌ BAD: First person
description: I can help you with async tests when they're flaky

# ❌ BAD: Mentions technology but skill isn't specific to it
description: Use when tests use setTimeout/sleep and are flaky

# ✅ GOOD: Starts with "Use when", describes problem, then what it does
description: Use when tests have race conditions, timing dependencies, or pass/fail inconsistently - replaces arbitrary timeouts with condition polling for reliable async tests

# ✅ GOOD: Technology-specific skill with explicit trigger
description: Use when using React Router and handling authentication redirects - provides patterns for protected routes and auth state management
```

### 2. Keyword Coverage

Use words Claude would search for:

- Error messages: "Hook timed out", "ENOTEMPTY", "race condition"
- Symptoms: "flaky", "hanging", "zombie", "pollution"
- Synonyms: "timeout/hang/freeze", "cleanup/teardown/afterEach". Put them only in the description, because the body uses one name for each thing
- Tools: Actual commands, library names, file types

### 3. Descriptive Naming

**Use active voice, verb-first:**

- ✅ `creating-skills` not `skill-creation`
- ✅ `testing-skills-with-subagents` not `subagent-skill-testing`

### 4. Token Efficiency (Critical)

**Problem:** getting-started and frequently-referenced skills load into EVERY conversation. Every token counts.

**Target word counts:**

- getting-started workflows: <150 words each
- Frequently-loaded skills: <200 words total
- Other skills: <500 words (still be concise)

**Techniques:**

**Move details to tool help:**

```bash
# ❌ BAD: Document all flags in SKILL.md
search-conversations supports --text, --both, --after DATE, --before DATE, --limit N

# ✅ GOOD: Reference --help
search-conversations supports multiple modes and filters. Run --help for details.
```

**Use cross-references:**

```markdown
# ❌ BAD: Repeat workflow details
When searching, dispatch subagent with template...
[20 lines of repeated instructions]

# ✅ GOOD: Reference other skill
Send every search to a subagent. Follow [other-skill-name] for the steps.
```

**Compress examples:**

```markdown
# ❌ BAD: Verbose example (42 words)
your human partner: "How did we handle authentication errors in React Router before?"
You: I'll search past conversations for React Router authentication patterns.
[Dispatch subagent with search query: "React Router authentication error handling 401"]

# ✅ GOOD: Minimal example (20 words)
Partner: "How did we handle auth errors in React Router?"
You: Searching...
[Dispatch subagent → synthesis]
```

**Eliminate redundancy:**

- Don't repeat what's in cross-referenced skills
- Don't explain what's obvious from command
- Don't include multiple examples of same pattern

**Verification:**

```bash
wc -w skills/path/SKILL.md
# getting-started workflows: aim for <150 each
# Other frequently-loaded: aim for <200 total
```

**Name by what you DO or core insight:**

- ✅ `condition-based-waiting` > `async-test-helpers`
- ✅ `using-skills` not `skill-usage`
- ✅ `flatten-with-flags` > `data-structure-refactoring`
- ✅ `root-cause-tracing` > `debugging-techniques`

**Gerunds (-ing) work well for processes:**

- `creating-skills`, `testing-skills`, `debugging-with-logs`
- Active, describes the action you're taking

### 4. Cross-Referencing Other Skills

**When writing documentation that references other skills:**

Write the reference as a direct order. Use only the name of the skill. Say when to use that skill:

- ✅ Good: `Follow superpowers:test-driven-development for every code change.`
- ✅ Good: `Load superpowers:systematic-debugging before you look for the cause of a bug.`
- ❌ Bad: `See skills/testing/test-driven-development` (unclear if required)
- ❌ Bad: `@skills/testing/test-driven-development/SKILL.md` (force-loads, burns context)

**Why no @ links:** `@` syntax force-loads files immediately, consuming 200k+ context before you need them.

## Flowchart Usage

```dot
digraph when_flowchart {
    "Need to show information?" [shape=diamond];
    "Decision where I might go wrong?" [shape=diamond];
    "Use markdown" [shape=box];
    "Small inline flowchart" [shape=box];

    "Need to show information?" -> "Decision where I might go wrong?" [label="yes"];
    "Decision where I might go wrong?" -> "Small inline flowchart" [label="yes"];
    "Decision where I might go wrong?" -> "Use markdown" [label="no"];
}
```

**Use flowcharts ONLY for:**

- Non-obvious decision points
- Process loops where you might stop too early
- "When to use A vs B" decisions

**Never use flowcharts for:**

- Reference material → Tables, lists
- Code examples → Markdown blocks
- Linear instructions → Numbered lists
- Labels without semantic meaning (step1, helper2)

See [graphviz-conventions.dot](https://github.com/obra/superpowers/blob/main/skills/writing-skills/graphviz-conventions.dot) for graphviz style rules.

## Code Examples

**One excellent example beats many mediocre ones**

Choose most relevant language:

- Testing techniques → TypeScript/JavaScript
- System debugging → Shell/Python
- Data processing → Python

**Good example:**

- Complete and runnable
- Well-commented explaining WHY
- From real scenario
- Shows pattern clearly
- Ready to adapt (not generic template)

**Don't:**

- Implement in 5+ languages
- Create fill-in-the-blank templates
- Write contrived examples

You're good at porting - one great example is enough.

## File Organization

### Self-Contained Skill

```
defense-in-depth/
  SKILL.md    # Everything inline
```

When: All content fits, no heavy reference needed

### Skill with Reusable Tool

```
condition-based-waiting/
  SKILL.md    # Orders + patterns
  example.ts  # Working helpers to adapt
```

When: Tool is reusable code, not just narrative

### Skill with Heavy Reference

```
pptx/
  SKILL.md       # Orders + workflows
  pptxgenjs.md   # 600 lines API reference
  ooxml.md       # 500 lines XML structure
  scripts/       # Executable tools
```

When: Reference material too large for inline

## The Iron Law (Same as TDD)

## Testing All Skill Types

Different skill types need different test approaches:

### Discipline-Enforcing Skills (rules/requirements)

**Examples:** TDD, verification-before-completion, designing-before-coding

**Test with:**

- Academic questions: Do they understand the rules?
- Pressure scenarios: Do they comply under stress?
- Multiple pressures combined: time + sunk cost + exhaustion
- Identify rationalizations and add explicit counters

**Success criteria:** Agent follows rule under maximum pressure

### Technique Skills (how-to guides)

**Examples:** condition-based-waiting, root-cause-tracing, defensive-programming

**Test with:**

- Application scenarios: Can they apply the technique correctly?
- Variation scenarios: Do they handle edge cases?
- Missing information tests: Do instructions have gaps?

**Success criteria:** Agent successfully applies technique to new scenario

### Pattern Skills (mental models)

**Examples:** reducing-complexity, information-hiding concepts

**Test with:**

- Recognition scenarios: Do they recognize when pattern applies?
- Application scenarios: Can they use the mental model?
- Counter-examples: Do they know when NOT to apply?

**Success criteria:** Agent correctly identifies when/how to apply pattern

### Reference Skills (documentation/APIs)

**Examples:** API documentation, command references, library guides

**Test with:**

- Retrieval scenarios: Can they find the right information?
- Application scenarios: Can they use what they found correctly?
- Gap testing: Are common use cases covered?

**Success criteria:** Agent finds and correctly applies reference information

## Bulletproofing Skills Against Rationalization

Skills that enforce discipline (like TDD) need to resist rationalization. Agents are smart and will find loopholes when under pressure.

### Close Every Loophole Explicitly

Don't just state the rule - forbid specific workarounds:

<Bad>
```markdown
Write code before test? Delete it.
```
</Bad>

<Good>
```markdown
Write the test before the code. Delete code that you wrote before its test. Start again with the test.

- Do not keep the deleted code as "reference", because you will copy that code instead of writing what the test asks for.
- Do not "adapt" the deleted code while you write the test, because the test will then repeat what that code does.
- Do not look at the deleted code, because the old design will then shape the test.

```
</Good>

### Address "Spirit vs Letter" Arguments

Add foundational principle early:

```markdown
Follow each rule as it is written, also where another way seems to reach the same goal.
```

This cuts off entire class of "I'm following the spirit" rationalizations.

### Build Rationalization Table

Capture rationalizations from baseline testing (see [RED: Write Failing Test](#red-write-failing-test-baseline)). Every excuse agents make goes in the table:

```markdown
| Excuse | What to do |
|--------|------------|
| "Too simple to test" | Write the test. Simple code breaks too. |
| "I'll test after" | Write the test first. A test that passes at once may be a test that cannot fail. |
| "Tests after achieve same goals" | Write the test first. A test written first checks what the code should do. A test written later checks what the code already does. |
```

### Create Red Flags List

Make it easy for agents to self-check when rationalizing:

```markdown
## Red flags

Delete the code at the first of these signs. Start again with a failing test.

- Code before test
- "I already manually tested it"
- "Tests after achieve the same purpose"
- "It's about spirit not ritual"
- "This is different because..."
```

### Update CSO for Violation Symptoms

Add to description: symptoms of when you're ABOUT to violate the rule:

```yaml
description: use when implementing any feature or bugfix, before writing implementation code
```

## RED-GREEN-REFACTOR for Skills

Follow the TDD cycle:

### RED: Write Failing Test (Baseline)

Run pressure scenario with subagent WITHOUT the skill. Document exact behavior:

- What choices did they make?
- What rationalizations did they use (verbatim)?
- Which pressures triggered violations?

This is "watch the test fail" - you must see what agents naturally do before writing the skill.

### GREEN: Write Minimal Skill

Write skill that addresses those specific rationalizations. Don't add extra content for hypothetical cases.

Run same scenarios WITH skill. Agent should now comply.

### REFACTOR: Close Loopholes

Agent found new rationalization? Add explicit counter. Re-test until bulletproof.

**REQUIRED SUB-SKILL:** Use superpowers:testing-skills-with-subagents for the complete testing methodology:

- How to write pressure scenarios
- Pressure types (time, sunk cost, authority, exhaustion)
- Plugging holes systematically
- Meta-testing techniques

## Anti-Patterns

### ❌ Narrative Example

"In session 2025-10-03, we found empty projectDir caused..."
**Why bad:** Too specific, not reusable

### ❌ Multi-Language Dilution

example-js.js, example-py.py, example-go.go
**Why bad:** Mediocre quality, maintenance burden

### ❌ Code in Flowcharts

```dot
step1 [label="import fs"];
step2 [label="read file"];
```

**Why bad:** Can't copy-paste, hard to read

### ❌ Generic Labels

helper1, helper2, step3, pattern4
**Why bad:** Labels should have semantic meaning

## STOP: Before Moving to Next Skill

**After writing ANY skill, you MUST STOP and complete the deployment process.**

**Do NOT:**

- Create multiple skills in batch without testing each
- Move to next skill before current one is verified
- Skip testing because "batching is more efficient"

**The deployment checklist below is MANDATORY for EACH skill.**

Deploying untested skills = deploying untested code. It's a violation of quality standards.

## Skill Creation Checklist (TDD Adapted)

**IMPORTANT: Use TodoWrite to create todos for EACH checklist item below.**

**RED Phase - Write Failing Test:**

- [ ] Create pressure scenarios (3+ combined pressures for discipline skills)
- [ ] Run scenarios WITHOUT skill - document baseline behavior verbatim
- [ ] Identify patterns in rationalizations/failures

**GREEN Phase - Write Minimal Skill:**

- [ ] Name uses only letters, numbers, hyphens (no parentheses/special chars)
- [ ] YAML frontmatter with only name and description (max 1024 chars)
- [ ] Description follows every rule under [Rich Description Field](#1-rich-description-field)
- [ ] Keywords throughout for search (errors, symptoms, tools). Synonyms only in the description, and one name for each thing in the body
- [ ] The first section says what the agent has to do
- [ ] The text follows every rule under "Writing style" in Step 4
- [ ] Address specific baseline failures identified in RED
- [ ] Code inline OR link to separate file
- [ ] One excellent code example, in one language
- [ ] Run scenarios WITH skill - verify agents now comply

**REFACTOR Phase - Close Loopholes:**

- [ ] Identify NEW rationalizations from testing
- [ ] Add explicit counters (if discipline skill)
- [ ] Build rationalization table from all test iterations
- [ ] Create red flags list
- [ ] Re-test until bulletproof

**Quality Checks:**

- [ ] Small flowchart only if decision non-obvious
- [ ] Quick reference table
- [ ] Common mistakes section
- [ ] No narrative storytelling
- [ ] Supporting files only for tools or heavy reference

**Deployment:**

- [ ] Commit skill to git and push to your fork (if configured)
- [ ] Consider contributing back via PR (if broadly useful)

## Discovery Workflow

How future Claude finds your skill:

1. **Encounters problem** ("tests are flaky")
3. **Finds SKILL** (description matches)
4. **Reads what to do** (is this relevant?)
5. **Reads patterns** (quick reference table)
6. **Loads example** (only when implementing)

**Optimize for this flow** - put searchable terms early and often.

## The Bottom Line

**Creating skills IS TDD for process documentation.**

Same Iron Law: No skill without failing test first.
Same cycle: RED (baseline) → GREEN (write skill) → REFACTOR (close loopholes).
Same benefits: Better quality, fewer surprises, bulletproof results.

If you follow TDD for code, follow it for skills. It's the same discipline applied to documentation.

## Skill Creation Process

To create a skill, follow the "Skill Creation Process" in order, skipping steps only if there is a clear reason why they are not applicable.

### Step 1: Understanding the Skill with Concrete Examples

Skip this step only when the skill's usage patterns are already clearly understood. It remains valuable even when working with an existing skill.

To create an effective skill, clearly understand concrete examples of how the skill will be used. This understanding can come from either direct user examples or generated examples that are validated with user feedback.

For example, when building an image-editor skill, relevant questions include:

- "What functionality should the image-editor skill support? Editing, rotating, anything else?"
- "Can you give some examples of how this skill would be used?"
- "I can imagine users asking for things like 'Remove the red-eye from this image' or 'Rotate this image'. Are there other ways you imagine this skill being used?"
- "What would a user say that should trigger this skill?"

To avoid overwhelming users, avoid asking too many questions in a single message. Start with the most important questions and follow up as needed for better effectiveness.

Conclude this step when there is a clear sense of the functionality the skill should support.

### Step 2: Planning the Reusable Skill Contents

To turn concrete examples into an effective skill, analyze each example by:

1. Considering how to execute on the example from scratch
2. Identifying what scripts, references, and assets would be helpful when executing these workflows repeatedly

Example: When building a `pdf-editor` skill to handle queries like "Help me rotate this PDF," the analysis shows:

1. Rotating a PDF requires re-writing the same code each time
2. A `scripts/rotate_pdf.py` script would be helpful to store in the skill

Example: When designing a `frontend-webapp-builder` skill for queries like "Build me a todo app" or "Build me a dashboard to track my steps," the analysis shows:

1. Writing a frontend webapp requires the same boilerplate HTML/React each time
2. An `assets/hello-world/` template containing the boilerplate HTML/React project files would be helpful to store in the skill

Example: When building a `big-query` skill to handle queries like "How many users have logged in today?" the analysis shows:

1. Querying BigQuery requires re-discovering the table schemas and relationships each time
2. A `references/schema.md` file documenting the table schemas would be helpful to store in the skill

To establish the skill's contents, analyze each concrete example to create a list of the reusable resources to include: scripts, references, and assets.

### Step 3: Creating the Skill Directory

Skip this step if the skill already exists and only needs iteration.

Create the skill directory and required files:

1. Create the skill folder: `mkdir -p skills/<skill-name>`
2. Create `SKILL.md` with YAML frontmatter:

```markdown
---
name: skill-name
description: Use when [triggering conditions] - [what the skill does]
---

# Skill Name

## What to Do
[1-2 direct orders in normal letter case, such as "Write the rollback script before the migration". Then the check that shows that the task is done.]

## Steps
[Numbered steps in the order of the work, with one order in each step]

## Guide
[Facts and patterns that the steps need]

## Examples
[A Good/Bad example for each rule that matters most, with the input and the output of the agent]

## Troubleshooting
[Common mistakes and how to avoid them]

## Resources
[Scripts, references, assets]
```

3. Add resource subdirectories only if needed:
   - `scripts/` — reusable executable code
   - `references/` — documentation loaded on demand
   - `assets/` — files used in output (templates, images)

### Step 4: Edit the Skill

When editing the (newly-generated or existing) skill, remember that the skill is being created for another instance of Claude to use. Focus on including information that would be beneficial and non-obvious to Claude. Consider what procedural knowledge, domain-specific details, or reusable assets would help another Claude instance execute these tasks more effectively.

#### Start with Reusable Skill Contents

To begin implementation, start with the reusable resources identified above: `scripts/`, `references/`, and `assets/` files. Note that this step may require user input. For example, when implementing a `brand-guidelines` skill, the user may need to provide brand assets or templates to store in `assets/`, or documentation to store in `references/`.

Remove any resource subdirectories not needed for the skill. Most skills need only SKILL.md.

#### Update SKILL.md

**Writing style.** The reader is an agent that has to do the task now. It does not read the skill to learn about the topic. Check the skill against every rule from here to the credits: the checklists, the tables, the limits, the examples and the rules on terms.

**What to put in**

- [ ] Every line is an order, a fact needed to carry out an order, or an example.
- [ ] For each instruction, ask one question: could the model already know this? Keep what only you know: the audience and product, environment facts, the quality bar, tool contracts and mechanics, genuinely hard judgment calls, and the *reasons* behind constraints.
- [ ] Hunt **no-ops** sentence by sentence, such as "be accurate and helpful". The test: does the sentence change behaviour versus the default? When a sentence fails, delete the whole sentence rather than trim words from it. When you are not sure, run a task with and without the sentence, because the default differs between models.
- [ ] Leave out what the agent finds by opening one file or running one command, such as the list of folders. Write down what the agent cannot find by looking: the unwritten convention, the reason behind a choice, the trap that no config file shows. A command that a step needs stays in the step.
- [ ] List facts where training data is stale, such as "There is no `--no-turbopack` flag."
- [ ] Write for an agent that has not seen this chat, your notes or the files you read. Define jargon immediately and tie it to concrete files or commands.
- [ ] Name key files by full path, starting at the root of the project. For the skill's own files, start at the folder of the skill.
- [ ] For each file that the agent may have to open, say what the file holds and when to read it: "`docs/migrations.md`: lock-safe column changes. Read before editing any file in `db/migrate/`."
- [ ] Put into `SKILL.md` what every case needs. Move long reference text that only some cases need into `references/`.
- [ ] Where only one command works, give the exact command, its working directory and the tools that have to be installed. Put the duration beside any slow command, with the fast alternative.
- [ ] Put the facts that the agent needs into the skill or its `references/` folder. A link to a website is not enough, because the agent may not be able to open it.
- [ ] Check every path, command, flag and version in the text against the project, because the text goes stale when the project changes.
- [ ] Background, history and the value of the skill go into the human docs. Write as if current rules are the only rules that ever existed: "Use `jose`", not "We now use `jose` instead of `jsonwebtoken`".

**Compare orders with background**

Bad, background for a human: "Database migrations are a critical part of every release. This skill explains the main concepts and why a rollback plan matters."

Good, orders for an agent: "Write the rollback script before the migration. Run both on a copy of the database. Report the row counts before the migration and after the rollback. The task is done when both counts are the same."

Good, human docs for the same skill: "Use this skill before you change the database schema. The skill writes a script that can undo the change. The skill then tests the change and the script on a copy of the database. At the end, the skill shows you the row counts, so you can see whether data was lost."

Bad, for an agent that already knows the project: "Apply the migrations as usual, and check that everything works."

Good, for an agent that knows nothing about it: "Run `npm run migrate` in the folder `api/`. The command applies the migrations, the SQL files in `api/db/migrations/`. The last line says `3 migrations applied`. If the command stops with an error, run it again, because it skips the files that are already applied."

The good example adds the folder, the command, the meaning of "migrations", the expected output and what to do after an error.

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
| `Think step by step.` | *(delete)* |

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

Prefer these limits in the text of the skill. They are not hard limits: a longer sentence is fine when splitting it would hide how its ideas connect.

| What | Preferred maximum |
|---|---|
| Sentence in an instruction | 20 words |
| Sentence in a description | 25 words |
| Paragraph | 6 sentences |
| Nouns in a row | 3 |

Count a command, a path, a quoted text or a number with its unit as one word.

Bad, too long: "After making sure that the backup `backups/shop.sql` created in the previous step exists and is not empty, run the migration script `scripts/migrate.sh`, and if it fails, restore the backup with `scripts/restore.sh` and report the error message."

Good, split: "Check that the backup `backups/shop.sql` from the previous step exists and is not empty. Then run the migration script `scripts/migrate.sh`. If the script fails, restore the backup with `scripts/restore.sh`. Then report the error message."

Bad, choppy: "Change the tables in `app/models.py`. Do not edit `db/schema.sql`. A script generates the file. The script overwrites changes."

Good, connected: "Change the tables in `app/models.py`. Do not edit `db/schema.sql`, because a script generates this file and overwrites your changes."

Bad, a long group of nouns and missing words: "Set `scripts/migrate.sh` migration script lock timeout value 60 seconds if over 5 minutes."

Good: "If the migration takes longer than 5 minutes, set the time that `scripts/migrate.sh` waits for a lock to 60 seconds."

**How to show and check the result**

- [ ] The rules that matter most have a Good/Bad example. Every Good example obeys all the rules in the file.
- [ ] Say which part of an example the agent has to copy, such as the format, and which part only illustrates. The agent matches the length, tone, and structure of an example.
- [ ] Name the check that shows that the task is done, such as a command and its expected output. Word it as behavior that the agent can observe: "the page shows the new price", not "the price module is changed".
- [ ] Make the check cover every item: "every modified model accounted for", not "produce a change list". Say what does not count, such as a syntax-only check, or a check command that failed to start.
- [ ] Where code can enforce a rule, such as a hook, a linter or a schema, tell the user to add it, because code is more reliable than text.
- [ ] Make every check that you write print the fix when it fails, because the agent then reads the rule at the moment it matters: `README.md:14 says "12 skills"; found 13 in plugins/*/skills. Update the count. Then commit again.`
- [ ] For each risky step, say how to retry or roll back safely. Ensure steps can be rerun without harm.

**How to keep the rules together**

- [ ] Keep a concept's definition, rules, and caveats under one heading rather than scattered, so reading one part brings its neighbours with it.
- [ ] Keep each meaning in a **single source of truth**: one authoritative place, so changing the behaviour is a one-place edit.
- [ ] Delete the old rule that a new rule replaces, so that no two rules contradict each other.
- [ ] Read the texts that can load together as one text, such as this skill, `CLAUDE.md` and other skills. A line in one can contradict a line in another. The agent then often settles on the more cautious rule, whether or not it is the one meant.
- [ ] When the table of special cases gets a new row for each incident, replace these rows by one rule. Name in it what causes the mistake, and a concrete way to check the work.

**How to test the rules**

- [ ] Ask of each rule: "when the model quotes it at an ambiguous decision point, is its advice always right?" For example, "Do what was asked, and nothing more" can make the agent refuse a step that the task needs. "Do what was asked" cannot.
- [ ] Before keeping a rule, ask: would this have helped most recent sessions, or just the one that wrote it? Test the rule on a second case of the same mistake.
- [ ] Before you add a rule, run a control without it. Give a task that tempts the failure. Put the wording inside the real text, not alone. Run 5 or more fresh samples with the wording and 5 or more without it. If the samples without it do not fail, stop. There is nothing to fix.
- [ ] Read every flagged output yourself. Quoted counter-examples look like hits. If five samples behave five ways, the wording is not binding. Change its form before you add words.
- [ ] Tune the text on the model that will run it, because a rule can help one model and hurt another. On an upgrade, remove one rule at a time and measure.

**Define the terms of the skill**

When the skill uses several terms of one project, define them once, in a list under one heading. Use only these names in the rest of the skill. Take the names from the `GLOSSARY.md` file of the project, if there is one.

- **Be opinionated.** When multiple words exist for the same concept, pick the best one and list the others under `_Avoid_`.
- **Keep definitions tight.** One or two sentences max. Define what it IS, not what it does.
- **Bold other glossary terms inside a definition.** When a definition mentions another term, write it as `**Order**`, and let the sentence around it say how the two relate.
- **Only include terms specific to this project's context.** General programming concepts (timeouts, error types, utility patterns) don't belong even if the project uses them extensively. Before adding a term, ask: is this a concept unique to this context, or a general programming concept? Only the former belongs.
- **Group terms under subheadings** when natural clusters emerge. If all terms belong to a single cohesive area, a flat list is fine.

Bad: "**Invoice**: Asks the client to pay for a purchase after delivery. Also called a bill or a payment request."

Good: "**Invoice**: A request for payment for an **Order**, sent to its **Customer** after delivery. _Avoid_: Bill, payment request"

The good example says what an invoice is. It uses the defined names **Order** and **Customer**, and tells the agent which words to avoid.

Some rules, tables and examples in this section come, with changes, from [`writing-for-agents`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md) and the [glossary format](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md) by Matt Pocock (MIT, Copyright (c) 2026 Matt Pocock), Anthropic's [prompt audit](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md) and [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md) (Apache 2.0, Copyright 2026 Anthropic, PBC), [Superpowers](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md) (MIT, Copyright (c) 2025 Jesse Vincent) and [Kimi Code](https://github.com/MoonshotAI/kimi-code/pull/3894) (MIT, Copyright (c) 2026 Moonshot AI).

To complete SKILL.md, answer the following questions:

1. What does the agent have to do, and what shows that it is done?
2. When should the skill be used?
3. In practice, how should Claude use the skill? All reusable skill contents developed above should be referenced so that Claude knows how to use them.

### Step 5: Validating the Skill

Before deploying, verify the skill meets requirements:

1. **Frontmatter** — YAML contains only `name` and `description` (max 1024 chars total)
2. **Name** — uses only letters, numbers, and hyphens
3. **Description** — follows every rule under [Rich Description Field](#1-rich-description-field)
4. **Structure** — `SKILL.md` exists at `skills/<skill-name>/SKILL.md`
5. **Resources** — any referenced scripts, references, or assets exist at their declared paths
6. **Text** — follows every rule under "Writing style" in Step 4

### Step 6: Iterate

After testing the skill, users may request improvements. Often this happens right after using the skill, with fresh context of how the skill performed.

**Iteration workflow:**

1. Use the skill on real tasks
2. Notice struggles or inefficiencies
3. Identify how SKILL.md or bundled resources should be updated
4. Implement changes and test again
