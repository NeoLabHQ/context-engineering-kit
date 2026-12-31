# Files and workflows of spec-driven work with AI agents

Researched 2026-12-25. Project files were read at the commit in each link.

## Scope and terms

**Spec-driven development (SDD)** means an agent gets the intent from files written before the code, not only from chat. This report covers those files: what each is for, who writes it, where a person approves, what a script checks, and what happens to it after the work.

- Spec documents written for people (PRD, SPEC, RFC, plans): [doc-types-specs-requirements.md](doc-types-specs-requirements.md).
- Memory and persona files: [agent-docs-memory-persona.md](agent-docs-memory-persona.md).
- GSD Core, a large SDD system with requirement IDs and code gates: [gsd-core-workflow.md](gsd-core-workflow.md) and [gsd-core-prompts.md](gsd-core-prompts.md).
- One plugin's three planning files that carry a task across context loss, with hooks that re-inject them: [planning-with-files.md](planning-with-files.md).
- How one plugin turns a vague request into a plan of the right size, and what it asks the person to confirm: [compound-engineering-planning.md](compound-engineering-planning.md).
- A design-review workflow that reviews the design with agents that did not see the chat: [elephant-goldfish-model.md](elephant-goldfish-model.md).

### Versions described

Three of these tools had a major release in late 2026. Older names appear below only where marked **legacy**.

| Tool | Version and date read | Source read |
|---|---|---|
| Spec Kit | 1.5.1 (2026-12-15) | A later commit (2026-12-22, 1.5.2.dev0); the tagged release differs in `analyze.md`, `tasks-template.md` and two script or workflow-step files |
| OpenSpec | 2.4.2 (2026-12-21) | Skills, changelog and `docs-lab/` at the tag; schema and source code at a commit of 2026-12-25 |
| Kiro | Docs pages dated up to 2026-12-15 | [kiro.dev](https://kiro.dev/docs/specs/); closed product |
| BMAD Method | 7.3.0 (2026-12-22) | Commit of 2026-12-22 (differs from the tag only in one test) |
| cc-sdd | 3.1.0 | Commit of 2026-09-23 |

Loop and handoff tools have no release numbers that matter here. Commit dates read: `how-to-ralph-wiggum` 2026-01-10, snarktank/ralph 2026-02-01, RepoMirror 2025-08-25, marc0der/ralph and Anthropic's quickstart 2026-12-17, the `ralph-loop` plugin 2026-12-18, claude-code-handoff 2026-10-13. Every GitHub link is pinned to its commit.

| Term | Meaning here |
|---|---|
| Change | One unit of work (a feature or a fix) |
| Living spec | A spec that is kept current and describes the system as it is now |
| Delta spec | A file that lists only what a change adds, modifies, removes or renames |
| Constitution | A file of rules that every change must respect |
| Gate | A point where work stops until a check passes or a person says yes |
| Drift | Code and spec no longer say the same thing |
| Context rot | Worse model output as the context window fills with text |
| Compaction | The automatic summary that replaces a long chat |
| Skill | A folder with a `SKILL.md` prompt that a coding tool loads on demand or by name |
| Subagent | A helper agent with its own empty context, started by the main agent |
| EARS | A fixed sentence pattern for requirements: `WHEN <trigger>, THE <system> SHALL <response>` |
| Property test | A test that states a general rule and tries it on many random inputs |
| Acceptance criterion | A statement that can be checked to decide whether a requirement is met |
| Frontmatter | The `---` block of fields at the top of a Markdown file |

Three labels say how strong a rule is. They are the same as in the GSD Core reports.

- **Code**: a program enforces it.
- **Script if run**: a script blocks or reports, but only if the model or a person runs it.
- **Asked**: it is only a sentence in a prompt.

## 1. Most useful findings

1. **Delete a finished spec or keep it: real projects do both, and say why.** nornir deleted the Spec Kit files of shipped features because they ["described the plans, not the code"](https://github.com/nornir-automation/nornir/commit/372b1125745ec76330ade2afd6ce4e6f92b23a10). Meshtastic-Android dropped Spec Kit ["as too much overhead"](https://github.com/meshtastic/Meshtastic-Android/pull/8746) but kept the constitution. dotCMS [commits `spec.md` and ignores `plan.md` and `tasks.md`](https://github.com/dotCMS/core/blob/e9c70c9389945cd9b1043147f7c69a2c9d78186f/.gitignore#L227-L233). OpenSpec merges each change into a living spec and archives the change.
2. **Living specs still decay, measurably.** In 257 OpenSpec repositories, models judged that a later test edit contradicted the spec in 10.1% of 2,258 scenario-test pairs whose test was edited (Python and TypeScript), and a person confirmed 61% of the sampled reports. 148 of 212 followed contradictions were [still unchanged at the data cutoff](https://arxiv.org/pdf/2612.40537). ([8.1](#81-studies))
3. **Teams bend the tools with a few written rules.** One OpenSpec project [deletes the delta and the task list when it archives a change to one large area](https://github.com/epam/ai-dial-admin-frontend/blob/302c2434566faae0939adb3a64ad3596b4354989/openspec/config.yaml#L105), because the archived copy is a duplicate that an agent must read. Another runs a script that [fails when a spec cites a file that no longer exists](https://github.com/epam/ai-dial-chat/blob/ef2e065974802389ad04c158d37673901b6c1444/.claude/rules/docs.md#L138-L159) and forbids line numbers in specs. ([4.6](#46-real-projects))
4. **OpenSpec's merge into the living spec has two paths, and the one the agent uses is not code.** `openspec archive` (terminal) validates and merges in code. The `openspec-archive-change` skill has [the model merge](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-archive-change/SKILL.md#L168) and then [moves the folder with `mv`](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-archive-change/SKILL.md#L201-L204). The code merge is now [in maintenance mode](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/CHANGELOG.md#L65). ([4](#4-openspec))
5. **In most autonomous loops, the script does not read the task file to decide "done".** Most loops read here stop on a text the model prints, on an iteration count, or never. One, marc0der/ralph, has the script [count the open checkboxes](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/ralph#L1041-L1043), but the model still ticks them. ([6](#6-promptmd-and-autonomous-loops))
6. **One large project's specs got shorter after it wrote down a line cap.** Monica caps `spec.md` at 120 lines in its constitution. In my count, specs added after the cap have a median of 120 lines (240 files, 58 over), against 225 before (14 files, 13 over). This is not proof of cause. ([3.6](#36-real-projects-upkeep-and-dropping))
7. **Delete a handoff file when its work is done.** Wolverine removed one because its central claim had turned out wrong and the file ["now actively misleads"](https://github.com/JasperFx/wolverine/commit/cdff037c3759d050e93d2a7c886abb62d8682d02). A later Wolverine handoff, on other work, [says at the top to delete it](https://github.com/JasperFx/wolverine/blob/806bd0415d1fa1623ace34c378b9f73c2d38068d/src/Testing/ActorTests/Specs/HANDOFF.md?plain=1#L3-L4).
8. **A status or checkbox that nothing enforces lies.** Spec Kit's template writes `**Status**: Draft`, and I found no core Spec Kit command or script that changes it; a nornir spec still said `Draft` when it was [deleted after shipping](https://github.com/nornir-automation/nornir/commit/372b1125745ec76330ade2afd6ce4e6f92b23a10). In one BMAD project, 13 of 116 story files marked done have [every task box still empty](https://github.com/redhat-cop/vault-config-operator/blob/3f9b8d367a78cd4d3e6d5c1bb4b46e6b56df80ed/_bmad-output/implementation-artifacts/17-3-rotation-policy-crd.md?plain=1#L1-L30) (my count).
9. **The measured benefit is real but narrow and costly.** Machine-written specs raised the test pass rate on single Python functions from 78.2% to 87.4% at a median 28 times the tokens. A study of 88,052 pull requests found no defect reduction, but its "specs" were mostly issue links, not SDD files. ([8](#8-does-it-help))
10. **The most complete learning loop found turns a finished run into a check first and a rule second.** BMAD's retrospective ranks [automated checks first](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/learn/finish-an-epic.md?plain=1#L20), proposes deleting stale lines, and changes nothing without approval. ([9](#9-what-a-learning-system-can-take))
11. **CEK's `sdd` skills lose their own main loop after compaction.** After auto-compaction Claude Code re-attaches [the first 5,000 tokens of each invoked skill](https://code.claude.com/docs/en/skills.md), within 25,000 tokens for all skills. By my estimate `implement-task` is about 20,000 tokens and its phase loop starts near token 8,600. ([10](#10-cek-today-and-candidates))

## 2. The files side by side

In the workflow diagrams below, the model writes every file unless a step says otherwise.

| File | Question it answers | Written by | Read by | When the work ends |
|---|---|---|---|---|
| `constitution.md` | What must every change respect? | Model, from a person's input | Spec Kit commands | Kept and versioned |
| `spec.md` / `requirements.md` | What must be true when done? | Model; person corrects | Planner, implementer, checker | Team choice |
| `plan.md` / `design.md` | How will we build it? | Model | Task writer, implementer | Team choice; dotCMS does not commit it |
| `tasks.md` | What is left to do? | Model; boxes ticked during work | Implementer, tool UI | Archived or deleted |
| Delta spec | What changes against the living spec? | Model | Merge step | Merged, then archived |
| `story-<slug>-result.md` (BMAD) | What was built, and what proves it? | Developer agent | Person, retrospective | Kept |
| Task file (CEK, one run) | All of the above for one change | Model in stages | Orchestrator and agents | Moved to a `done/` folder |
| ExecPlan (`PLANS.md` format) | Can a stranger finish this from one file? | Agent, updated while working | Same or next agent | Often never committed |
| `PROMPT.md` | What does every loop iteration do? | Person | The agent, each iteration | Kept and tuned |
| `IMPLEMENTATION_PLAN.md`, `prd.json`, `feature_list.json` | What is next? | Agent | Agent, each iteration | Thrown away or archived |
| `HANDOFF.md` | Where did the last session stop? | Outgoing agent | Next session | Delete |
| Checklist, verification report | What was checked, with what result? | Model or reviewer | Person, gates | Usually kept with the change |

A constitution is not an instruction file such as `CLAUDE.md` or `AGENTS.md`. The instruction file is loaded into every session and says how to work in the repository; the constitution is read by the spec commands and judges plans against it ([agent-docs-instructions.md](agent-docs-instructions.md)).

### Where the check of the code ends

A check between two documents does not show that the code meets a requirement. This is the last thing each approach does with the code itself.

| Approach | Last check of the code | Strength | Where the chain breaks |
|---|---|---|---|
| Spec Kit | `converge`: the model compares code with spec, plan and tasks, and adds tasks for gaps | Asked | Tests exist only if requested; nothing forces `converge` |
| OpenSpec | `openspec-verify-change`: the model searches the code per requirement | Asked | Optional skill, report only; `openspec validate` checks file format, not code |
| Kiro | Property tests linked to requirements; or you [ask in chat with `#spec`](https://kiro.dev/docs/specs/best-practices/) whether the code meets the criteria | Tests run when you choose; the question is Asked | Property tests are IDE only and optional by default; no check is required |
| BMAD | A proof table per acceptance criterion in the result file | Asked | The same agent writes the code and the proof; `tickets.py trace` checks tickets, not code |
| Loops | A `passes` flag or a checkbox the model sets | Asked | See [6.3](#63-state-files-and-stop-conditions) |

### How to choose (my inference, from the sections below)

| Situation | Lightest thing that fits |
|---|---|
| Unclear feature, one session of work | Interview, then `SPEC.md`, then a fresh session ([Claude Code docs](https://code.claude.com/docs/en/best-practices.md)) |
| Bug with a risk of regression | Current / expected / unchanged behaviour, plus a test that fails before the fix |
| Change to a system whose behaviour must stay documented | Delta spec merged into a living spec |
| Work longer than one context window | A plan or feature-list file that each session reads and updates |
| Stopping mid-task | Handoff file with an expiry instruction |

## 3. GitHub Spec Kit

A command-line tool (`specify`) that installs templates and agent commands into a repository for many coding agents. The current docs spell the commands [`/speckit-specify`, `/speckit-plan` and so on](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/docs/quickstart.md?plain=1#L35-L53); the workflow file names the same steps with a dot (`speckit.specify`).

### 3.1 Workflow

<!-- diagram -->
```text
step              reads (required | if present)      writes                                  person
----------------  ---------------------------------  --------------------------------------  -------------------------
constitution      your words, repo                   .specify/memory/constitution.md         reviews the change report
specify           your words | constitution          specs/NNN-name/spec.md                  answers <= 3 questions;
                                                                                             gate in workflow run
                                                     specs/NNN-name/checklists/requirements.md
                                                     .specify/feature.json (current feature)
clarify (opt.)    spec.md                            spec.md (## Clarifications)             answers <= 5 questions
plan              spec.md | constitution             plan.md, research.md, data-model.md,    review (gate only in
                                                     contracts/, quickstart.md               `specify workflow run`)
checklist (opt.)  spec.md | plan.md                  checklists/<domain>.md                  ticks the boxes
tasks             plan.md, spec.md | data-model.md,  tasks.md                                no gate
                  contracts/, research.md,
                  quickstart.md, constitution
analyze (opt.)    spec, plan, tasks                  nothing (report in chat)                approves any fix
implement         tasks.md, plan.md | data-model.md, code; ticks tasks.md                    "proceed anyway?" if a
                  contracts/, research.md,                                                   checklist is open
                  constitution, quickstart.md
converge          spec, plan, tasks, code            appends tasks to tasks.md, or nothing   reviews, repeats implement
```

Inputs for `tasks` and `implement` are as their commands list them ([`tasks.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/tasks.md?plain=1#L65-L69), [`implement.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/implement.md?plain=1#L90-L97)). The [shorter path](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/docs/quickstart.md?plain=1#L35-L53) for small features is specify, plan, tasks, implement, converge. The full path adds clarify, checklist and analyze "as quality gates". The person chooses. Nothing picks the path for you.

### 3.2 Templates

`spec.md` ([template](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/spec-template.md?plain=1#L1-L131), cut):

<!-- q: spec-kit/templates/spec-template.md -->
```markdown
# Feature Specification: [FEATURE NAME]

**Feature Branch**: `[###-feature-name]`

**Created**: [DATE]

**Status**: Draft

**Input**: User description: "$ARGUMENTS"

## User Scenarios & Testing *(mandatory)*
[...]
### User Story 1 - [Brief Title] (Priority: P1)

[Describe this user journey in plain language]

**Why this priority**: [Explain the value and why it has this priority level]

**Independent Test**: [Describe how this can be tested independently - e.g., "Can be fully tested by [specific action] and delivers [specific value]"]

**Acceptance Scenarios**:

1. **Given** [initial state], **When** [action], **Then** [expected outcome]
[...]
### Edge Cases
[...]
## Requirements *(mandatory)*
[...]
### Functional Requirements

- **FR-001**: System MUST [specific capability, e.g., "allow users to create accounts"]
[...]
- **FR-006**: System MUST authenticate users via [NEEDS CLARIFICATION: auth method not specified - email/password, SSO, OAuth?]
[...]
### Key Entities *(include if feature involves data)*
[...]
## Success Criteria *(mandatory)*
[...]
### Measurable Outcomes

- **SC-001**: [Measurable metric, e.g., "Users can complete account creation in under 2 minutes"]
[...]
## Assumptions
[...]
```

The unusual part is the priority rule. Each story must be a slice that still gives a usable product if it is the only one built. Tasks are later grouped by story, so work can stop after P1.

`constitution.md` ([template](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/constitution-template.md?plain=1#L1-L50), cut):

<!-- q: spec-kit/templates/constitution-template.md -->
```markdown
# [PROJECT_NAME] Constitution
[...]
## Core Principles

### [PRINCIPLE_1_NAME]
<!-- Example: I. Library-First -->
[PRINCIPLE_1_DESCRIPTION]
[...]
## Governance
<!-- Example: Constitution supersedes all other practices; Amendments require documentation, approval, migration plan -->

[GOVERNANCE_RULES]
[...]
**Version**: [CONSTITUTION_VERSION] | **Ratified**: [RATIFICATION_DATE] | **Last Amended**: [LAST_AMENDED_DATE]
[...]
```

- The version follows semantic versioning: MAJOR for removed or redefined principles, MINOR for added ones, PATCH for wording ([command](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/constitution.md?plain=1#L100-L104)).
- Each amendment writes a "Sync Impact Report" as an HTML comment at the top. It is [review material to be removed before commit](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/constitution.md?plain=1#L112-L119). The constitutions of [Monica](https://github.com/monicahq/monica/blob/f8fb62b812c42d9c1dc3e5e99f5948df2f00ddee/.specify/memory/constitution.md?plain=1#L1-L13), [nornir](https://github.com/nornir-automation/nornir/blob/372b1125745ec76330ade2afd6ce4e6f92b23a10/.specify/memory/constitution.md?plain=1#L1-L24) and [Meshtastic-Android](https://github.com/meshtastic/Meshtastic-Android/blob/a93dffc43589301d61e62f411ad48840f148b2a2/.specify/memory/constitution.md?plain=1#L1-L17) read here still carry it.

`plan.md` ([template](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/plan-template.md?plain=1#L1-L111)) has Summary, Technical Context (each unknown written as `NEEDS CLARIFICATION`), Constitution Check, Project Structure and Complexity Tracking. The last two tie the plan to the constitution:

<!-- q: spec-kit/templates/plan-template.md -->
```markdown
[...]
## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*
[...]
## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
[...]
```

The other plan outputs: `research.md` holds [Decision, Rationale, Alternatives considered](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/plan.md?plain=1#L130-L135) per unknown; `data-model.md` holds entities and validation rules; `contracts/` holds interfaces; `quickstart.md` is [a run guide that proves the feature works](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/plan.md?plain=1#L152-L157), with no implementation code.

`tasks.md` line format ([command](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/tasks.md?plain=1#L150-L176)):

<!-- q: spec-kit/templates/commands/tasks.md -->
```text
[...]
- [ ] [TaskID] [P?] [Story?] Description with file path
[...]
```

<!-- q: spec-kit/templates/commands/tasks.md -->
```markdown
[...]
- [ ] T012 [P] [US1] Create User model in src/models/user.py
[...]
```

`[P]` means it can run in parallel. Phases are Setup, Foundational (blocks all stories), one per user story, then Polish. [Test tasks are optional](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/tasks.md?plain=1#L148) unless the spec or the user asks.

### 3.3 Key prompts

On guessing versus asking ([`specify.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/specify.md?plain=1#L126-L133)):

<!-- q: spec-kit/templates/commands/specify.md -->
```text
[...]
   - Make informed guesses based on context and industry standards
   - Only mark with [NEEDS CLARIFICATION: specific question] if:
     - The choice significantly impacts feature scope or user experience
[...]
   - **LIMIT: Maximum 3 [NEEDS CLARIFICATION] markers total**
[...]
```

My reading: the cap forces the model to choose which open questions deserve a person's time. Guesses go to `## Assumptions`, where they can be reviewed.

Checklists test the writing, not the code ([`checklist.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/checklist.md?plain=1#L9-L15)):

<!-- q: spec-kit/templates/commands/checklist.md -->
```text
[...]
**CRITICAL CONCEPT**: Checklists are **UNIT TESTS FOR REQUIREMENTS WRITING** - they validate the quality, clarity, and completeness of requirements in a given domain.
[...]
```

An example item is "Is 'prominent display' quantified with specific sizing/positioning?". The command that writes items [must not tick them](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/checklist.md?plain=1#L35).

After implementation, `converge` checks the code against the files ([prompt](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/converge.md?plain=1#L147-L153)):

<!-- q: spec-kit/templates/commands/converge.md -->
```text
[...]
Include every existing task in the intent inventory, regardless of checkbox state or
Convergence phase: completion claims are not evidence. [...]
```

It reports gaps as `missing`, `partial`, `contradicts` or `unrequested` (code nobody asked for). Its only write is a new `## Phase N: Convergence` section, and with no gaps the file must stay [byte-for-byte unchanged](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/converge.md?plain=1#L73-L88).

### 3.4 What is enforced

| Rule | Label | Evidence |
|---|---|---|
| Earlier files exist (`plan.md` non-empty; `spec.md`, `tasks.md` when required) | Script if run | [`check-prerequisites.sh`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/scripts/bash/check-prerequisites.sh#L138-L169) |
| Review gates after spec and after plan | Code, only in `specify workflow run` | [`workflow.yml`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/workflows/speckit/workflow.yml#L50-L68); the gate [pauses when there is no terminal](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/src/specify_cli/workflows/step/gate/__init__.py#L179-L182) unless a verdict was passed in as an input; [reject ends the run](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/workflows/speckit/workflow.yml#L50-L55) |
| `analyze` never edits; constitution conflicts are CRITICAL | Asked | [`analyze.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/analyze.md?plain=1#L56-L60) |
| Open checklist items stop implementation until the person says yes | Asked | [`implement.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/implement.md?plain=1#L56-L84) |
| Tasks ticked, tests pass | Asked | same file, steps 8 and 9 |

**Tracing a requirement.** IDs run from `FR-###` and `SC-###` and user stories in `spec.md`, to `[US1]` labels in `tasks.md`, to source references in convergence tasks (`per FR-008`). `analyze` builds a requirement-to-task table, but the mapping is [inferred by keyword or ID](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/templates/commands/analyze.md?plain=1#L118) by the model.

### 3.5 Bug path and after delivery

For bugs, the bundled, opt-in `bug` extension is a separate process: [assess, fix, test](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/extensions/bug/README.md?plain=1#L5-L23), one folder per bug in `.specify/bugs/<slug>/`. Its report template is a good small evidence file ([`speckit.bug.test.md`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/extensions/bug/commands/speckit.bug.test.md?plain=1#L107-L144), cut):

<!-- q: spec-kit/extensions/bug/commands/speckit.bug.test.md -->
```markdown
[...]
# Bug Verification: <short title>

- **Slug**: <BUG_SLUG>
- **Tested**: <ISO 8601 date>
- **Assessment**: ./assessment.md
- **Fix**: ./fix.md
- **Result**: verified | partial | failed
[...]
## Checks Performed

| Check | Command / Action | Result | Notes |
|-------|------------------|--------|-------|
| Reproduction (post-fix) | <command or manual steps> | pass / fail / skipped / not-run | <short note> |
[...]
## Residual Risks
[...]
```

A reproduction that was not performed [must be reported as `partial` or `not-run`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/extensions/bug/README.md?plain=1#L72-L76), never `verified`.

After delivery, Spec Kit [sets no default](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/docs/how-to/persisting-specs.md?plain=1#L7-L8). It names four models:

| Model | Rule after delivery | Risk its docs name |
|---|---|---|
| Flow-back | Discoveries may edit any of the files; reconcile them | Silent drift |
| Flow-forward | Finished files are frozen; new requirements get a new folder | Duplicate context |
| Living spec | Edit `spec.md` first; regenerate plan and tasks | Lost rationale |
| Constitution-only | Keep only the constitution | Lost requirements |

Spec Kit's own repository uses the last one: it [tracks the constitution and ignores `specs/`](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/docs/how-to/persisting-specs.md?plain=1#L129-L134).

### 3.6 Real projects, upkeep and dropping

**Monica: hard caps.** Problem solved: long, repeating artifacts, which its rationale says go stale first. From its [constitution](https://github.com/monicahq/monica/blob/f8fb62b812c42d9c1dc3e5e99f5948df2f00ddee/.specify/memory/constitution.md?plain=1#L215-L242):

<!-- q: h-monica:.specify/memory/constitution.md -->
```markdown
[...]
### XI. The Written Record Is Short

Every artifact under `specs/` MUST be as short as it can be and still decide what it decides. A fact
MUST appear in exactly one of them; the others link to it rather than restate it.

| Artifact | Cap |
| --- | --- |
| `spec.md` | 120 lines |
| `plan.md` | 100 lines |
| `research.md` | 80 lines |
[...]
A cap MAY be exceeded, and the pull request MUST then say which one and why.

Rationale: a specification nobody finishes reading governs nothing, and the duplicated passages are
the ones that go stale first, so length costs accuracy as well as attention.
[...]
```

My count: I took every `specs/*/spec.md` at that commit, split by the date the file was added against the cap commit ([2026-09-01](https://github.com/monicahq/monica/commit/5a8da1fa7a89406875806fe3c5057f7de1c607fd)). Added before: 14 files, 13 over 120 lines, median 225, longest 603. Added after: 240 files, 58 over, median 120, longest 570. Limits: the older group is small, I measured current versions, models and habits also changed, and I did not check whether the 58 pull requests explain the excess. I found no script that enforces the caps.

**dotCMS: split what is committed.** Problem solved, from the rule below: only files that are still useful after the merge reach the repository. [`.gitignore`](https://github.com/dotCMS/core/blob/e9c70c9389945cd9b1043147f7c69a2c9d78186f/.gitignore#L227-L233):

<!-- q: h-core:.gitignore -->
```text
[...]
# Spec-Kit working artifacts — process-only, kept local (see .specify/CUSTOMIZATIONS.md).
# spec.md (and data-model.md / contracts/ when they carry verified contracts) stay tracked.
specs/*/plan.md
specs/*/research.md
specs/*/tasks.md
specs/*/quickstart.md
specs/*/checklists/
[...]
```

Their customization notes give the rule as one test, [durable reference or process artifact](https://github.com/dotCMS/core/blob/e9c70c9389945cd9b1043147f7c69a2c9d78186f/.specify/CUSTOMIZATIONS.md?plain=1#L58-L77): a file is committed if it is useful after the merge without re-reading the code, and `data-model.md` and `contracts/` only when they carry checked contracts. They tried committing the plan so a design pull request would have something to review, then [reverted](https://github.com/dotCMS/core/commit/c829fec9a2683482780ab154153fa86e8fcf6de5) by putting spec and design in one pull request. `.specify/feature.json` is ignored because it is a per-developer pointer.

**nornir: delete after shipping.** The [commit](https://github.com/nornir-automation/nornir/commit/372b1125745ec76330ade2afd6ce4e6f92b23a10) removed 43 files:

<!-- q: commitmsg:h-nornir:372b112 -->
```text
[...]
The specs for the asyncio runner, async inventory, streaming and
cancellation, and typed Operations described the plans, not the code:
later pull requests changed the behaviour they recorded. What they held
that is still true moves to the documentation and the module docstrings
in the following commits.
[...]
```

**Meshtastic-Android: dropped the tool.** The [pull request](https://github.com/meshtastic/Meshtastic-Android/pull/8746) says: "We tried the Spec Kit lifecycle and dropped it as too much overhead, but its commands, prompts and skill still show up in every agent session." It removed 16 finished specs and everything under `.specify/` except the constitution. The cost named here is easy to miss: an unused tool still fills every session.

**Uno Platform: clean the folder before shipping.** A `specs/webgpu-parity` folder had collected an 1858-line scratchpad, a 2630-line prompt dump and a handoff note. The [commit](https://github.com/unoplatform/uno/commit/53f1225c7762388cd657ffe406046dca36c54675) kept the analysis and removed the rest: "scaffolding written for the agent's own benefit" should not ship.

I found no project that gave a reason for dropping a constitution itself.

**Upkeep.** A changed requirement or a discovery during work triggers it. Core Spec Kit has [no command that reconciles spec, plan and tasks](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/docs/how-to/evolving-specs.md?plain=1#L38-L43): `analyze` only reports, `converge` only appends tasks, and a person or a community extension edits the rest.

## 4. OpenSpec

Built for changing existing systems. It keeps a **living spec** per capability in `openspec/specs/<capability>/spec.md` and each **change** in its own folder.

**Version 2.4.2.** Since 2.0.0 (2026-11-11) OpenSpec [installs skills only](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/help/upgrade-to-2.md?plain=1#L12-L19). You call `/openspec-propose` (in Codex `$openspec-propose`) or ask in plain words. **Legacy (1.x):** `/opsx:propose`, `/opsx:apply`, `/opsx:archive` and the other [command files](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/help/upgrade-to-2.md?plain=1#L52-L71); `openspec update` removes them unless you edited them. The 2.4.2 skills still list `opsx ...` as a trigger phrase in their descriptions. The repository's `docs/` folder is the old documentation; the current pages are in `docs-lab/`, and several of them are still only headings.

### 4.1 Workflow

<!-- diagram -->
```text
skill (2.4.2)                reads                    writes (under openspec/)                 person
---------------------------  -----------------------  ---------------------------------------  ----------------------------
openspec-explore             code, specs/             nothing unless you say yes               talks it through
openspec-propose             your words, specs/,      changes/<name>/proposal.md               answers if unclear; then
                             config.yaml (context)    changes/<name>/specs/<cap>/spec.md       reads; must ask for apply
                                                      changes/<name>/design.md (if needed)
                                                      changes/<name>/tasks.md
openspec-apply-change        proposal, deltas,        code; ticks tasks.md                     answers when it pauses
                             design, tasks
openspec-update-change       change folder            change folder                            confirms each edit
openspec-verify-change (not  artifacts, specs/, code  report in chat                           decides what to fix
in the default set)
openspec-sync-specs          delta specs, specs/      specs/<cap>/spec.md (model edits),       asks for it
                                                      then runs `openspec validate --specs`
openspec-archive-change      tasks, deltas            optionally syncs specs/, then `mv` to    "sync now?"; "proceed?" on
                                                      changes/archive/YYYY-MM-DD-<name>/       open tasks or artifacts
openspec archive (terminal)  same                     specs/ (code merge), moves folder        confirms; --yes skips
openspec (router)            project state            nothing; hands over to a skill above     as the skill above
```

- The [default set](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/customize/profiles.md?plain=1#L7-L22) is explore, propose, apply, update, sync, archive, plus the router skill `openspec`. [Verify and five others](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/customize/profiles.md?plain=1#L24-L43) must be added with `openspec config profile`.
- **No approval is enforced between planning and code.** The propose skill tells the model to [stop after planning and wait for a new request](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-propose/SKILL.md?plain=1#L14) (Asked).
- The quickstart gives a [review order](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/start/quickstart.md?plain=1#L90-L101): proposal (right problem?), then delta specs ("Would you accept these requirements as done?"), then tasks. To fix something you edit the file or tell the agent. It also says to [start a fresh chat before apply](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/start/quickstart.md?plain=1#L103-L105).

### 4.2 Templates

`proposal.md` ([template](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/templates/proposal.md?plain=1#L1-L34), comments cut):

<!-- q: OpenSpec/schemas/spec-driven/templates/proposal.md -->
```markdown
# Proposal

## Why
[...]
## What Changes
[...]
## Capabilities

### New Capabilities
[...]
### Modified Capabilities
[...]
## Impact
[...]
```

The delta spec, `changes/<name>/specs/<cap>/spec.md` ([template](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/templates/spec.md?plain=1#L1-L13)):

<!-- q: OpenSpec/schemas/spec-driven/templates/spec.md -->
```markdown
# Spec Delta

## Purpose
<!-- New capabilities only: one or two sentences (50+ characters) on what this capability is for. Delete this section for an existing capability. -->

## ADDED Requirements

### Requirement: <!-- requirement name -->
<!-- requirement text -->

#### Scenario: <!-- scenario name -->
- **WHEN** <!-- condition -->
- **THEN** <!-- expected outcome -->
```

[`design.md`](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/templates/design.md?plain=1#L1-L21) has these headings, and the instructions add Migration Plan and Open Questions:

<!-- q: OpenSpec/schemas/spec-driven/templates/design.md -->
```markdown
[...]
## Context
[...]
## Goals / Non-Goals
[...]
## Decisions
[...]
## Risks / Trade-offs
[...]
```

`tasks.md` ([template](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/templates/tasks.md?plain=1#L1-L11)):

<!-- q: OpenSpec/schemas/spec-driven/templates/tasks.md -->
```markdown
# Tasks

## 1. <!-- Task Group Name -->

- [ ] 1.1 <!-- Task description -->
- [ ] 1.2 <!-- Task description -->
[...]
```

### 4.3 Rules in the artifact instructions

From [`schema.yaml`](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/schema.yaml?plain=1#L36-L237):

- **What belongs in a spec** (L71-L72): "if the implementation can change without changing externally visible behavior, it likely does not belong in the spec."
- **Four operations** (L96-L100): `ADDED`, `MODIFIED` (full updated requirement), `REMOVED` (with **Reason** and **Migration**), `RENAMED` (`FROM:`/`TO:`).
- **A silent trap** (L106): scenarios need exactly four `#`; "Using 3 hashtags or bullets will fail silently."
- **Open questions** (L186-L188): only unknowns that can wait without changing specs, approach or tasks. Anything else must be asked now.
- **Task order** (L231-L237): each task group lands its own tests and docs; no final testing group.
- **Light path** (L39-L42): a refactor, tooling or docs change sets `skip_specs: true`. "Do not invent a requirement just to satisfy validation."
- **Design is conditional** (L171-L175): only for cross-cutting changes, new dependencies, data model changes, security or migration complexity, or ambiguity.

### 4.4 What is enforced

| Rule | Label | Evidence |
|---|---|---|
| A requirement has SHALL or MUST and at least one scenario; a change has a delta or `skip_specs` | Script if run (`openspec validate`) | [constants](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/src/core/validation/constants.ts#L25-L35) |
| Requirement text of 500 characters or less | Warning; fails only with `--strict` | [`schema.yaml` L109](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/schemas/spec-driven/schema.yaml?plain=1#L109) |
| Delta headers match the living spec, no conflicting operations | Code, on the terminal archive | [`specs-apply.ts`](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/src/core/specs-apply.ts#L280-L382) |
| Terminal archive validates first | Code; `--no-validate` skips it after a confirmation, which `--yes` answers | [`archive.ts`](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/src/core/archive.ts#L1586-L1605) |
| Open tasks block archive | No: a warning and a question; `--yes` continues (terminal), the skill asks | [`archive.ts`](https://github.com/Fission-AI/OpenSpec/blob/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/src/core/archive.ts#L1629-L1659), [skill](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-archive-change/SKILL.md?plain=1#L110-L116) |
| Verify or tests before archive | No: ["Archiving does not enforce these checks."](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/guides/review-the-plan.md?plain=1#L35-L36) | |
| Do not narrow the spec while implementing | Asked: ask before you "drop, narrow, defer" behaviour | [apply skill](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-apply-change/SKILL.md?plain=1#L129) |

The verify prompt has one idea worth copying: for a `REMOVED` requirement it [inverts the check](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-verify-change/SKILL.md?plain=1#L107-L112), reads the old requirement from the living spec, and looks for code that still does it. It also forbids counting a removal it could not search for as passing.

**Tracing.** Requirements have names, not numbers. The link to code is found by the verify model searching the code. The templates store no link from a scenario to its test.

### 4.5 After the change, upkeep, dropping

The change folder moves to `changes/archive/YYYY-MM-DD-<name>/`. The deltas become part of the living spec only if they are synced: the skill offers ["Sync now", "Archive without syncing" or "Cancel"](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-archive-change/SKILL.md?plain=1#L143-L150). Removing the last requirement deletes a capability spec only if the change declares [`retire_capabilities: true`](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/skills/openspec-archive-change/SKILL.md?plain=1#L237). Archived changes are [never pruned automatically](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/start/quickstart.md?plain=1#L181-L192); the docs allow deleting the delta folder or the whole archived change once Git holds it.

**When the spec falls behind.** Code that someone changes without an OpenSpec change leaves `specs/` as it was. I found no mechanism in OpenSpec's current docs or skills that watches for this; its community page lists a [third-party plugin](https://github.com/Fission-AI/OpenSpec/blob/4f28a56a994ddbcdd647c1639036ab8c8b6d62a6/docs-lab/community/index.md?plain=1#L36) that says it detects spec drift in CI. A real case: an EPAM project made a commit titled [`chore: sync specs with code and fix drift-audit bugs (spec drift round 2)`](https://github.com/epam/ai-dial-chat/commit/292b31811eaa390040d4c40704247da7f33f41e3). The decay study in [8.1](#81-studies) measures the same thing.

**Dropped by:**

- [One developer](https://dfrojas.com/software/why-i-stopped-using-openspec.html) (one person's account): direct prompts and manual edits changed code but not specs. CI checks, skills and sync commands could find or edit documents, but none decided "whether the code was wrong or the spec had fallen behind." Replaced by ADRs (architecture decision records), which keep the reason for a decision and do not describe current behaviour.
- [Talk Think Do](https://talkthinkdo.com/ai-velocity-report/moving-away-from-openspec/) (a consultancy): specs in the repository could not show analysts, managers and clients how scope and cost had moved. Planning moved to Azure DevOps work items; acceptance criteria and test links stayed.

### 4.6 Real projects

OpenSpec builds itself this way: its repository had 113 archived changes and 48 capability specs at [this commit](https://github.com/Fission-AI/OpenSpec/tree/4f1cfc7be541eb04ecb11f4356d2642bdf6c9d17/openspec). In the [practice study](https://arxiv.org/pdf/2608.25202), 165 repository adoptions held 19,067 archived-change files and 6,644 capability-spec files. Three other projects add their own rules.

**EPAM AI DIAL Admin: prune the archive where it hurts.** 258 main specs and 616 archived changes at the commit read (my count). Problem solved, in its words: the archived delta is ["a duplicate an agent must read past"](https://github.com/epam/ai-dial-admin-frontend/blob/302c2434566faae0939adb3a64ad3596b4354989/openspec/config.yaml#L105). The rule sits under `rules:` in `openspec/config.yaml`, which OpenSpec feeds to the model when it writes artifacts. The quote is the middle of one long line:

<!-- q: os-adminfe:openspec/config.yaml -->
```yaml
[...]
    - "Analytics archive retention: when archiving a change whose deltas touch the analytics capability, keep proposal.md and design.md and DELETE tasks.md and the specs/ delta folder. [...]
```

The same line demands a check before deleting, and records that one delta had never been merged. The file also tells the model to [ask before it adds a browser verification task](https://github.com/epam/ai-dial-admin-frontend/blob/302c2434566faae0939adb3a64ad3596b4354989/openspec/config.yaml#L107), never to add one silently and never to skip the question.

**EPAM AI DIAL Chat: check the specs like code.** Problem solved: specs that cite files that are gone. Its [docs rule](https://github.com/epam/ai-dial-chat/blob/ef2e065974802389ad04c158d37673901b6c1444/.claude/rules/docs.md#L138-L159):

<!-- q: os-chat:.claude/rules/docs.md -->
```markdown
[...]
`openspec/specs/*/spec.md` is checked by two scripts
(`openspec/changes/**` is historical and never scanned). Neither runs as a PR
workflow step, so run `validate:specs` locally before opening a PR:
[...]
```

A second script lists specs whose cited files changed while the spec did not. It never fails by itself, but a review agent reads its output and [fails the review when the diff breaks a requirement without a delta spec](https://github.com/epam/ai-dial-chat/blob/ef2e065974802389ad04c158d37673901b6c1444/.claude/rules/docs.md#L173-L184). I found no such check in OpenSpec's own docs.

**Tsukuyomi: say which work needs a spec.** Its [`AGENTS.md`](https://github.com/rozx/Tsukuyomi/blob/30f5827f5d2899f6ff0473c979314d4d34cfb137/AGENTS.md?plain=1#L9), in Chinese, requires OpenSpec for new features, changed behaviour, public interfaces, data structures, and large architecture or performance work, and exempts three kinds:

<!-- q: os-tsuku:AGENTS.md -->
```markdown
[...]
新增功能、改变既有行为、调整公共接口或数据结构、重大架构及性能改动，必须先用 OpenSpec 定义预期行为，再按下文的 TDD 流程实现。恢复现有规格所描述行为的修复、纯文案改动和不改变行为的重构可直接处理。已有变更涉及的需求或验收场景有调整时，同步更新该变更。
[...]
```

In English: a fix that restores behaviour the spec already describes, a text-only change and a refactor that changes no behaviour go straight to code. The file gives no reason; the effect is that nobody has to guess (inference).

## 5. Kiro specs, BMAD and two smaller tools

### 5.1 Kiro

Kiro is AWS's agent product: a desktop IDE, a command line (CLI), a web app and a mobile app. Each spec is a folder in `.kiro/specs/<name>/` ([docs](https://kiro.dev/docs/specs/)). Not every feature exists everywhere:

| Feature | IDE | CLI | Web | Mobile |
|---|---|---|---|---|
| Feature, Bugfix and Quick specs | yes | yes | yes | yes |
| Analyze Requirements | yes | yes | no | no |
| Property tests ("Correctness") | yes | no | no | no |

Source: the [docs table](https://kiro.dev/docs/specs/). On the web, specs are edited in the browser and you [download them](https://kiro.dev/docs/specs/) to keep them.

<!-- diagram -->
```text
step                    reads                      writes (.kiro/specs/<name>/)       person
----------------------  -------------------------  ---------------------------------  ----------------------------------
Requirements-First
 1 requirements         your words, repo           requirements.md                    reviews, comments, approves
   (opt.) analyze       requirements.md            edits requirements.md              answers or dismisses questions
 2 design               requirements.md, repo      design.md                          reviews, approves
 3 tasks                requirements, design       tasks.md                           starts execution
Design-First            as above, but design.md, then requirements.md, then tasks.md
Bugfix                  bug report, repo           bugfix.md -> design.md -> tasks.md approves bugfix.md and design.md
Quick Spec              answers to questions       all three files at once            answers first; no approval between
run tasks               the three files            code; task status in tasks.md      picks tasks or "run all"
Sync Files (in tasks)   the three files, code      new tasks; marks finished ones     presses the button
```

- **Approvals** are the product's own flow: the [feature diagrams](https://kiro.dev/docs/specs/feature-specs/) loop on "Happy?" after the first two files. [Quick Spec](https://kiro.dev/docs/specs/quick-spec/) has "no approval gates between phases".
- **The order is fixed** when the spec is created. To switch, [make a new spec](https://kiro.dev/docs/specs/best-practices/).
- **Upkeep:** you edit `requirements.md` or ask Kiro, then ask it to update `design.md`, then press Sync Files, which [creates tasks for new requirements and can mark tasks already done](https://kiro.dev/docs/specs/best-practices/). The docs describe nothing that notices a change made only in code.
- **Parallel work:** "run all" [groups independent tasks into waves](https://kiro.dev/docs/specs/) from their dependencies.
- **Analyze Requirements** (optional, takes minutes) looks across all requirements for contradictions and gaps and [asks questions that edit the file](https://kiro.dev/docs/specs/analyze-requirements/). It applies to feature specs, not bugfix specs.
- **Correctness properties** turn requirements into property tests. The docs say this gives [evidence, not proof](https://kiro.dev/docs/specs/correctness/), and the tests are optional by default.
- **Steering files** (`.kiro/steering/`, standing instructions such as `product.md`, `tech.md`, `structure.md`) apply to all work; a spec applies to one feature. In chat, `#spec:name` pulls a spec's files in. Steering is covered in [agent-docs-instructions.md](agent-docs-instructions.md).

**Structure to copy.** `bugfix.md` ([docs](https://kiro.dev/docs/specs/bugfix-specs/)):

<!-- q: web:kiro_bugfix.md -->
```markdown
[...]
**Current Behavior (Defect)**

- WHEN [condition] THEN the system [incorrect behavior]

**Expected Behavior (Correct)**

- WHEN [condition] THEN the system SHALL [correct behavior]

**Unchanged Behavior (Regression Prevention)**

- WHEN [condition] THEN the system SHALL CONTINUE TO [existing behavior]
[...]
```

A spec in Kiro's own repository ([requirements](https://github.com/kirodotdev/Kiro/blob/efac9e3a1e15f48b347d83bf6e8d1488e6808520/.kiro/specs/github-issue-automation/requirements.md?plain=1#L1-L30), cut):

<!-- q: Kiro/.kiro/specs/github-issue-automation/requirements.md -->
```markdown
# Requirements Document

## Introduction
[...]
## Glossary

- **Issue_Manager**: The automated system that processes GitHub issues (implemented in TypeScript)
[...]
## Requirements

### Requirement 1: Automatic Label Assignment

**User Story:** As a repository maintainer, I want issues to be automatically labeled when created, so that I can quickly identify and prioritize issues without manual categorization.

#### Acceptance Criteria

1. WHEN a new issue is created, THE Issue_Manager SHALL analyze the issue title and body using Bedrock_Classifier
[...]
```

Its [design file](https://github.com/kirodotdev/Kiro/blob/efac9e3a1e15f48b347d83bf6e8d1488e6808520/.kiro/specs/github-issue-automation/design.md?plain=1#L360-L364) carries the trace from requirement to test:

<!-- q: Kiro/.kiro/specs/github-issue-automation/design.md -->
```markdown
[...]
### Property 1: Bedrock API Invocation

*For any* new issue, when the Issue_Manager processes it, the Bedrock_Classifier should be called with the issue title, body, and complete label taxonomy.

**Validates: Requirements 1.1, 5.5**
[...]
```

Its [task file](https://github.com/kirodotdev/Kiro/blob/efac9e3a1e15f48b347d83bf6e8d1488e6808520/.kiro/specs/github-issue-automation/tasks.md?plain=1#L1-L30) puts `_Requirements: 5.1, 5.2_` under each task and marks optional tests `[ ]*`. It also shows parent tasks left unticked above ticked sub-tasks. Kiro's docs now say finishing the last required sub-task [completes the parent](https://kiro.dev/docs/specs/); this spec may predate that (inference).

#### Real projects

**RustConn: archive finished specs, and keep the bugfix idea without the files.** It moved old specs to `.kiro/specs/_archive/` (28 folders there, 3 specs outside it, my count; it gives no reason) and then [removed code comments that pointed at them](https://github.com/totoshko88/RustConn/blob/74340efbd99cb7ce54a0310a05d4aad73d78fe5c/docs/CHANGELOG-archive-0.1.0-to-0.22.15.md?plain=1#L2885). Its [steering file for bug fixes](https://github.com/totoshko88/RustConn/blob/74340efbd99cb7ce54a0310a05d4aad73d78fe5c/.kiro/steering/bugfix-workflow.md?plain=1#L24-L32) makes "unchanged behaviour" a step of every fix, spec or not. Problem solved, in its words: fixes that broke the path next door.

<!-- q: kiro-rustconn:.kiro/steering/bugfix-workflow.md -->
```markdown
[...]
3. **Name the unchanged behaviour** — before writing the fix, write down what must
   keep working, as `WHEN {condition} THEN the system SHALL CONTINUE TO {behaviour}`.
   Grep every caller of the function you are about to touch and list the siblings
   here. This is the step that stops a fix from breaking an adjacent path: 0.20.0
   shipped three consecutive focus fixes, each repairing the previous one's
   incompleteness (recorded in `quality-gate.md`). Skipping this step is how that
   happens.
[...]
```

**aws2tf (an AWS samples repository): a bug condition in pseudocode.** Its [`bugfix.md`](https://github.com/aws-samples/aws2tf/blob/0592fc501ba1a60d77c74409e2799414bbe15011/.kiro/specs/stage6-plan-error-selfheal/bugfix.md?plain=1#L69-L79) has the three lists above and then states which inputs are the bug, so that "fixed" and "unchanged" become two loops over inputs. It gives no reason:

<!-- q: kiro-aws2tf:.kiro/specs/stage6-plan-error-selfheal/bugfix.md -->
```pascal
[...]
// Property: Fix Checking - Unrecoverable errors are detected and self-healed
FOR ALL X WHERE isBugCondition(X) DO
  result ← tfplan1'(X)
  ASSERT error_detected(result) = true
[...]
```

**BabylonJS-CharacterController: a test that must fail first.** The [task file of one bugfix](https://github.com/ssatguru/BabylonJS-CharacterController/blob/17e913482fe41c515520686d28830f83d5b26b07/.kiro/specs/springback-ellipsoid-clearance/tasks.md?plain=1#L9-L13) starts with a property test on the unfixed code, and gives the reason on the line:

<!-- q: kiro-babylon:.kiro/specs/springback-ellipsoid-clearance/tasks.md -->
```markdown
[...]
  - **CRITICAL**: This test MUST FAIL on unfixed code - failure confirms the bug exists
[...]
```

Two smaller observations. [Open-Fiesta](https://github.com/NiladriHazra/Open-Fiesta/blob/dcf5fb13bbc77c46ba88ea87b32551e866cd155f/.kiro/specs/chat-sharing/tasks.md?plain=1#L1-L81) has a fully ticked spec with one commit: a record of the change, not a maintained document. [routa](https://github.com/phodal/routa/tree/9dc7b7be8fa92b760f6ebf0ac7f8b44db1b4dc34/.kiro/specs) has four spec folders, two with only `requirements.md`, so those specs may have stopped after the first phase (inference). Neither states a reason. I found no Kiro team that wrote about dropping specs.

**Lighter paths.** A [quick fix in chat is fine](https://kiro.dev/docs/specs/best-practices/) for typos, simple logic errors and well-understood one-line changes. [Plan mode](https://kiro.dev/docs/specs/plan/) (IDE and CLI) explores the code read-only, writes no spec files, and hands an approved plan to execution.

**Outside Kiro.** [cc-sdd](https://github.com/gotalab/cc-sdd) reimplements this layout as skills for other agents and records approvals in `spec.json` ([template](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/shared/settings/templates/specs/init.json#L1-L22)):

<!-- q: cc-sdd/tools/cc-sdd/templates/shared/settings/templates/specs/init.json -->
```json
{
  "feature_name": "{{FEATURE_NAME}}",
  "created_at": "{{TIMESTAMP}}",
  "updated_at": "{{TIMESTAMP}}",
  "language": "{{LANG_CODE}}",
  "phase": "initialized",
  "approvals": {
    "requirements": {
      "generated": false,
      "approved": false
    },
    "design": {
      "generated": false,
      "approved": false
    },
    "tasks": {
      "generated": false,
      "approved": false
    }
  },
  "ready_for_implementation": false
}
```

Approval here is Asked, not checked by code. The design step stops on unapproved requirements unless it gets `-y`, and then [records `requirements.approved: true` itself](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/agents/claude-code-skills/skills/kiro-spec-design/SKILL.md?plain=1#L36-L38). The `-y` flag skips the person but [not the internal review gates](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/agents/claude-code-skills/skills/kiro-spec-tasks/SKILL.md?plain=1#L105). Its discovery skill is also the clearest **automatic router** found: [five paths](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/agents/claude-code-skills/skills/kiro-discovery/SKILL.md?plain=1#L34-L53) (extend a spec, no spec needed, new spec, several specs, mixed).

### 5.2 BMAD Method

A set of agent roles with a tree of tickets. **Version 7.3.0.** Sofia (`bmad-agent-po`) plans tickets and Amelia (`bmad-agent-dev`) builds. **Legacy:** version 6 used `epics.md` and `sprint-status.yaml`, which [7.0.0 replaced with the ticket tree](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/CHANGELOG.md?plain=1#L150); 7.0 to 7.2 built with `bmad-build` / `bmad-build-auto`, which wrote a `*-plan.md` and are [deprecated aliases since 7.3](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-a-change.md?plain=1#L10-L12).

<!-- diagram -->
```text
step                  reads                        writes (under _bmad-output/)            person
--------------------  ---------------------------  --------------------------------------  ------------------------------
tiny edit             -                            code                                    asks the coding tool directly
plain request         your words, code             spec-<slug>.md                          chooses: refine / new session /
(bmad-agent-dev)                                                                           build now
epic planning         epic, initiative, PRD,       tickets/tickets.toml                    approves the breakdown
(bmad-agent-po)       design docs, code            tickets/story-<slug>.md                 approves (-> refined: true)
build                 story or spec, TESTING.md,   code, commit,                           asked if code contradicts the
(bmad-agent-dev)      repo guides                  story-<slug>-result.md (in-progress     spec, a question is open, or
                                                   -> built, or blocked)                   the branch is main
accept (tickets)      result file                  status done                             you say "mark story done"
epic end              result files                 diffs to checks and rule files,         approves each diff
(bmad-retrospective)                               epic-<slug>-retrospective.md
```

Sources: [build inputs and outputs](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-a-change.md?plain=1#L50-L60), [planning approvals](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/plan/plan-an-epics-stories.md?plain=1#L41-L47).

**Status** lives in the result file, not in the story ([table](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-and-verify.md?plain=1#L42-L51)): `ready-for-dev`, `in-progress`, `built`, `blocked`. `draft`, `in-review` and `*-plan.md` are legacy. [A build never marks its own story done](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-and-verify.md?plain=1#L61).

**What skips the person.** All of these are Asked, not code:

- A story, ticket or spec that is supplied goes [straight to code without a code plan](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-a-change.md?plain=1#L54-L58).
- `auto` mode asks nothing. It builds a clear prompt at once (a commit and a summary, no result file), and reports `blocked` on an ambiguous one.
- In `auto` mode two flags restore a stop: [`plan_checkpoint`](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/reference/autonomous-loop-contract.md?plain=1#L21-L23) (halts at `ready-for-dev`, only for a story not yet `refined` and with no checkpoint file yet) and `done_checkpoint` (stops at `built` and flags it for sign-off). The words `Halt after planning.` in the request also stop it.
- A ticket marked `hitl: true` (a person does part of the work) is [skipped by unattended orchestrators](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/build/build-and-verify.md?plain=1#L101).

The story file ([template](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-agent-po/assets/story-template.md?plain=1#L1-L44), cut):

<!-- q: BMAD-METHOD/skills/method/bmad-agent-po/assets/story-template.md -->
```markdown
---
tracker_id: ""   # with remote (url): set by `tickets.py mirror`; cut on the repo store
id: 0   # tickets.toml entry id, or the folder's next_id if none
type: story
title: "[What works when done]"
[...]
covers: []   # parent epic E0X-REQ-xx / REQ-NN IDs, initiative CAP-N IDs when no epics exist, or legacy R<n>; cut on standalone backlog/ story
[...]
refined: false   # true once the user approves Requirements and Verification
hitl: false   # true when a person executes part of the work
risk: [low|medium|high]
---
[...]
## Requirements
[...]
- **E01-REQ-01 — [Short handle]:** WHEN [trigger], [the system] shall [observable response].
[...]
## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
[...]
```

The result file that the developer agent writes beside it ([`finalize.md`](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-agent-dev/references/finalize.md?plain=1#L7-L23), template lines for the interactive flag cut):

<!-- q: BMAD-METHOD/skills/method/bmad-agent-dev/references/finalize.md -->
```yaml
[...]
    ---
    title: "<short title>"
    ticket: "<exact id, backlog stem, or empty>"
    source: "<input spec/intent path or URL; omit when ticketed>"
    status: built # or blocked (with blocked_reason)
[...]
    review: "<executed level>"
    review_model: "<reviewer target if used; omit otherwise>"
    baseline_revision: "<full HEAD SHA or NO_VCS>"
    ---
[...]
```

Its body has a proof table, [`ID | Implementation (file:line) | Executed Test / Command | Observed Result`](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-agent-dev/references/finalize.md?plain=1#L26), one row per requirement, with unrun items marked `NOT VERIFIED`, and a `## Review` record with rejected findings and reasons.

- **Intent is frozen.** The agent keeps ticket and spec files unchanged; if the code proves a spec wrong, it [stops instead of editing the spec](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-agent-dev/references/build.md?plain=1#L42-L47) (Asked).
- **Traceability script.** `tickets.py trace` lists declared requirement IDs that [no active story covers](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmod-method/scripts/tickets.py#L2322-L2329). It skips this only when the epic or initiative is unrefined **and** has no active tickets. It reports; [a successful run exits 0 even with gaps](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmod-method/scripts/tickets.py#L4105-L4114), and the prompts ask the agent to [run it at approval](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-agent-po/references/ticket.md?plain=1#L68-L73). It checks tickets against requirements, not code against requirements.
- **Change after code exists:** you tell Sofia; [finished stories are never silently rewritten](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/learn/learn-and-adjust.md?plain=1#L54-L62), a new story carries the change, and unwanted work is marked `dropped` with a reason. **The stale case:** code changed outside a build. I found no check for it in the build and learning docs; `tickets.py status` flags [drift between a story file and its `tickets.toml` entry](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/reference/ticket-tree.md?plain=1#L133), not between story and code.

**Legacy plan file.** The deprecated `bmad-build-auto` still wrote one, and two of its ideas are worth copying ([template](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/skills/method/bmad-build-auto/plan-template.md?plain=1#L6-L22)):

<!-- q: BMAD-METHOD/skills/method/bmad-build-auto/plan-template.md -->
```markdown
[...]
status: draft # draft | ready-for-dev | in-progress | in-review | built | done | blocked | dropped
baseline_revision: '' # the commit the work starts from, set before any code change
[...]
<!-- Target: 900–1300 tokens (less if route is oneshot). Above 1600 = high risk of context rot;
     add `oversized` to frontmatter `warnings` and continue.
[...]
```

The second idea is an `<intent-contract>` block with the problem, approach and boundaries: review loops may amend the rest, but [never its content](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/reference/autonomous-loop-contract.md?plain=1#L124-L126).

#### Real projects

I found **no public project that uses the version 7 files**. I searched public code (Sourcegraph) for result files with the proof table heading, for `tickets/story-*.md` with `refined: true`, and for `status: built` with `baseline_revision`: nothing outside BMAD itself. The two projects below show the version 6 layout.

**vault-config-operator (Red Hat community): retrospectives find the drift.** It keeps story files, `sprint-status.yaml` and a retrospective per epic. The task boxes are not reliable: 13 of 116 files marked done have every box empty (my count, [example](https://github.com/redhat-cop/vault-config-operator/blob/3f9b8d367a78cd4d3e6d5c1bb4b46e6b56df80ed/_bmad-output/implementation-artifacts/17-3-rotation-policy-crd.md?plain=1#L1-L30)). One [retrospective](https://github.com/redhat-cop/vault-config-operator/blob/3f9b8d367a78cd4d3e6d5c1bb4b46e6b56df80ed/_bmad-output/implementation-artifacts/epic-18-retro-2026-11-03.md?plain=1#L79) turns a stale list in a story into a planning rule:

<!-- q: bmad-vco:_bmad-output/implementation-artifacts/epic-18-retro-2026-11-03.md -->
```markdown
[...]
**Planning inventory must be re-verified at documentation time.** Story 18.6's source story still listed UserpassAuthEngineUser as a residual mutator after 18.3 deleted it. Story 18.5 caught this against the filesystem; future migration epics should treat residual inventories as verify-against-tree, not copy-from-prior-story.
[...]
```

One of its plan files also marks the intent as [`<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">`](https://github.com/redhat-cop/vault-config-operator/blob/3f9b8d367a78cd4d3e6d5c1bb4b46e6b56df80ed/_bmad-output/vap-migration/plan-18-1-vap-infrastructure-and-universal-immutability-policies.md?plain=1#L19).

**SayIt: dropped the BMAD build loop.** A desktop and mobile app with one maintainer. Its [process document](https://github.com/chenjackle45/SayIt/blob/1063cf8a8c99ca76419275282aebbf11967eff67/docs/development-process.md?plain=1#L215) lists what it deliberately does not do:

<!-- q: bmad-sayit:docs/development-process.md -->
```markdown
[...]
- **BMad Build 與 sprint-status**：v0.11 起自然停用，一頁計畫檔夠用
[...]
```

In English: BMad Build and sprint-status fell out of use from v0.11 (probably the app's version); a one-page plan file is enough. The replacement is [one plan file per high-risk change](https://github.com/chenjackle45/SayIt/blob/1063cf8a8c99ca76419275282aebbf11967eff67/docs/development-process.md?plain=1#L203-L206), kept after delivery with its status changed to shipped.

### 5.3 Two smaller data points

- **Agent OS 3.0 cut its own spec machinery back.** It [retired implementation and orchestration phases](https://github.com/buildermethods/agent-os/blob/e892e61d322759165e7d9173e92c1010406c9f4d/CHANGELOG.md?plain=1#L17-L41) and defers spec writing to the agent's plan mode, keeping the job of "establishing standards".
- **VS Code's `sweeper-plan` skill** writes one plan file, lets the maintainer edit it, and stops. A second skill implements it. The file is [excluded from git](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/sweeper-plan/SKILL.md?plain=1#L105), and [each answered question records whose it was](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.github/skills/sweeper-plan/SKILL.md?plain=1#L57-L83):

<!-- q: vsc/.github/skills/sweeper-plan/SKILL.md -->
```markdown
[...]
## Decisions
<one numbered entry per decision — the record's open decisions plus any you added:
**<the question>** <the answer> *(maintainer: accepted recommendation | own answer)*>
[...]
```

Its other sections are Behavior (numbered, testable, independent of implementation), Approach, and Validation (one check per Behavior statement). The skill says to keep the file out of Git and gives no reason.

## 6. PROMPT.md and autonomous loops

A **Ralph loop** (named by Geoffrey Huntley) restarts an agent with the same prompt again and again, each time with an empty context. Memory lives in files. No tool reads `PROMPT.md` by its name; a shell command pipes it in.

<!-- q: how-to-ralph-wiggum/README.md -->
```bash
[...]
while :; do cat PROMPT.md | claude ; done
[...]
```

([playbook](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/README.md?plain=1#L213-L219))

### 6.1 Workflow

<!-- diagram -->
```text
once, with a person:   conversation -> specs/<topic>.md (one per topic)
planning loop:         PROMPT_plan.md + AGENTS.md + specs/ + src/  -> IMPLEMENTATION_PLAN.md
building loop:         PROMPT_build.md + AGENTS.md + plan  -> one task, tests, commit,
                                                              plan updated, AGENTS.md learnings
                       (exit; fresh context; repeat)
person:                watches, edits the prompts, throws the plan away, stops the loop
                       (no approval step inside the loop; optional maximum of rounds)
```

The playbook is the guide repository `how-to-ralph-wiggum`. Its test for one spec file: you can [describe the topic in one sentence without "and"](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/README.md?plain=1#L117-L122). The repository sits under Huntley's account, but its README is another writer's study of his method (it links to Clayton Farr's guide).

### 6.2 The building prompt

[`PROMPT_build.md`](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/files/PROMPT_build.md?plain=1#L1-L20) (cut):

<!-- q: how-to-ralph-wiggum/files/PROMPT_build.md -->
```text
0a. Study `specs/*` with up to 500 parallel Sonnet subagents to learn the application specifications.
0b. Study @IMPLEMENTATION_PLAN.md.
[...]
1. Your task is to implement functionality per the specifications using parallel subagents. Follow @IMPLEMENTATION_PLAN.md and choose the most important item to address. Before making changes, search the codebase (don't assume not implemented) using Sonnet subagents. [...]
[...]
999999999999. Implement functionality completely. Placeholders and stubs waste efforts and time redoing the same work.
9999999999999. When @IMPLEMENTATION_PLAN.md becomes large periodically clean out the items that are completed from the file using a subagent.
99999999999999. If you find inconsistencies in the specs/* then use an Opus 4.5 subagent with 'ultrathink' requested to update the specs.
999999999999999. IMPORTANT: Keep @AGENTS.md operational only — status updates and progress notes belong in `IMPLEMENTATION_PLAN.md`. A bloated AGENTS.md pollutes every future loop's context.
```

In the playbook, a [longer row of nines marks a more critical guardrail](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/README.md?plain=1#L391). The reasons behind the two most copied lines, from [Huntley's post](https://ghuntley.com/ralph/): text search can miss existing code, so the agent builds it twice ("don't assume not implemented"); and Claude tends toward minimal and placeholder code.

Huntley also says he ["deleted the TODO list multiple times"](https://ghuntley.com/ralph/) and regenerated it with a planning loop, and, on limits: "There's no way in heck would I use Ralph in an existing code base".

### 6.3 State files and stop conditions

| Project | State file | Stop rule | Who checks "done" |
|---|---|---|---|
| Huntley's bare `while` loop | `IMPLEMENTATION_PLAN.md` (`fix_plan.md` in his post) | None | The person |
| The playbook's [`loop.sh`](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/files/loop.sh#L43-L47) | `IMPLEMENTATION_PLAN.md` | Optional maximum (`./loop.sh 20`); unlimited by default | The person |
| [snarktank/ralph](https://github.com/snarktank/ralph/blob/6c53cb0b831ebe8739c6a003e22af14902d8b0b5/ralph.sh#L84-L113) | `prd.json`, `progress.txt` | Output contains `<promise>COMPLETE</promise>`, or 10 iterations by default | The model, after setting `passes` |
| Claude Code [`ralph-loop` plugin](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/ralph-loop/README.md?plain=1#L13-L62) | `.claude/ralph-loop.local.md` (iteration, limit, promise) | Exact promise text, or `--max-iterations` (default unlimited) | The model |
| Anthropic [autonomous-coding quickstart](https://github.com/anthropics/claude-quickstarts/tree/9089c6a3c9cee90dcc882aacad5a7b79589d890d/autonomous-coding) | `feature_list.json`, `claude-progress.txt` | Only [`--max-iterations`](https://github.com/anthropics/claude-quickstarts/blob/9089c6a3c9cee90dcc882aacad5a7b79589d890d/autonomous-coding/agent.py#L149-L152); without it the loop does not end | The model flips `passes` |
| [marc0der/ralph](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/README.md?plain=1#L51) | `IMPLEMENTATION_PLAN.md`, `PROGRESS.md` | Script: build stops with no open checkbox, at a computed maximum, or after 2 rounds (default) with no commit and no resolved item (`-n` turns the last off); planning stops when a round changes nothing | The model ticks; a later review round checks |

The plugin differs from a shell loop: a Stop hook (a script Claude Code runs when the agent tries to finish) [blocks the exit](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/ralph-loop/hooks/stop-hook.sh#L179-L190) and feeds the prompt back into the same session, so context is not fresh.

`prd.json` in snarktank/ralph ([example](https://github.com/snarktank/ralph/blob/6c53cb0b831ebe8739c6a003e22af14902d8b0b5/prd.json.example#L1-L18), cut):

<!-- q: ralph/prd.json.example -->
```json
{
  "project": "MyApp",
  "branchName": "ralph/task-priority",
  "description": "Task Priority System - Add priority levels to tasks",
  "userStories": [
    {
      "id": "US-001",
      "title": "Add priority field to database",
      "description": "As a developer, I need to store task priority so it persists across sessions.",
      "acceptanceCriteria": [
        "Add priority column to tasks table: 'high' | 'medium' | 'low' (default 'medium')",
        "Generate and run migration successfully",
        "Typecheck passes"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    },
[...]
```

When the branch name changes, the script [copies `prd.json` and `progress.txt` to `archive/YYYY-MM-DD-<feature>/`](https://github.com/snarktank/ralph/blob/6c53cb0b831ebe8739c6a003e22af14902d8b0b5/ralph.sh#L42-L65). `progress.txt` is append-only, with [general lessons promoted to a `## Codebase Patterns` section at the top](https://github.com/snarktank/ralph/blob/6c53cb0b831ebe8739c6a003e22af14902d8b0b5/CLAUDE.md?plain=1#L34-L47).

Anthropic's harness ([post](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)) targets two failures: doing too much at once, and a later session seeing progress and declaring the job done. A first session writes [200 or more end-to-end features](https://github.com/anthropics/claude-quickstarts/blob/9089c6a3c9cee90dcc882aacad5a7b79589d890d/autonomous-coding/prompts/initializer_prompt.md?plain=1#L14-L45), all failing ([format](https://github.com/anthropics/claude-quickstarts/blob/9089c6a3c9cee90dcc882aacad5a7b79589d890d/autonomous-coding/prompts/initializer_prompt.md?plain=1#L22-L30)):

<!-- q: quick:autonomous-coding/prompts/initializer_prompt.md -->
```json
[...]
  {
    "category": "functional",
    "description": "Brief description of the feature and what this test verifies",
    "steps": [
      "Step 1: Navigate to relevant page",
      "Step 2: Perform action",
      "Step 3: Verify expected result"
    ],
    "passes": false
  },
[...]
```

Later sessions may change only `passes`. The team chose JSON because "the model is less likely to inappropriately change or overwrite JSON files compared to Markdown files". The coding prompt also [re-tests one or two passing features first](https://github.com/anthropics/claude-quickstarts/blob/9089c6a3c9cee90dcc882aacad5a7b79589d890d/autonomous-coding/prompts/coding_prompt.md?plain=1#L46-L58) and flips them back to `false` if broken.

#### Real projects

**RepoMirror: a shorter prompt, and two prompts for two jobs.** A hackathon team ran loops overnight to port codebases. Its [report](https://github.com/repomirrorhq/repomirror/blob/e160c79740fc4815861e1834216a5c4d0f97b762/repomirror.md?plain=1#L112-L114):

<!-- q: repomirror:repomirror.md -->
```markdown
[...]
At one point we tried “improving” the prompt with Claude’s help. It ballooned to 1,500 words. The agent immediately got slower and dumber. We went back to 103 words and it was back on track. 
[...]
```

The repository's [build prompt](https://github.com/repomirrorhq/repomirror/blob/e160c79740fc4815861e1834216a5c4d0f97b762/prompt.md?plain=1#L1-L8) ends with a rule for conflicts, and a [second prompt](https://github.com/repomirrorhq/repomirror/blob/e160c79740fc4815861e1834216a5c4d0f97b762/prompt-validate.md?plain=1#L1-L5) only tests the result and sharpens the specs:

<!-- q: repomirror:prompt.md -->
```text
[...]
if there is a discrepancy in the IMPLEMENTATION_PLAN.md and the spec, always update the IMPLEMENTATION_PLAN.md to match the spec.
```

The same report says the headless agent [did not always deliver working code](https://github.com/repomirrorhq/repomirror/blob/e160c79740fc4815861e1834216a5c4d0f97b762/repomirror.md?plain=1#L116-L120); people finished the last 10% interactively.

**marc0der/ralph: the plan is a queue with a fixed item format.** A strong model plans and a cheaper one builds. Problem solved, in the prompt's words: ["A less capable model executes your plan literally"](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/prompts/plan.md?plain=1#L5). Each item has six fields ([format](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/prompts/plan.md?plain=1#L60-L69)):

<!-- q: marc0der:prompts/plan.md -->
```text
[...]
- [ ] **Short imperative title**
  Spec: `specs/file.md` item N
  Scope: What is included. What is excluded.
  Files: `path/to/file`, `path/to/other`
  Steps:
  1. Imperative technical instruction.
  2. Imperative technical instruction.
  Done when: Criterion the agent can check without a human.
[...]
```

The build prompt makes the items [immutable except for the checkbox](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/prompts/build.md?plain=1#L69-L76), and a `retro` round keeps a short list of lessons ([9](#9-what-a-learning-system-can-take)). Its full-cycle command `ralph auto` [refuses to run outside a container](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/README.md?plain=1#L80) unless forced.

Huntley also reports building a programming language with his loop ([post](https://ghuntley.com/ralph/)).

**Upkeep:** the person tunes prompts after watching failures; the agent maintains the state files. **When not to use:** the plugin's README lists [design judgement, one-shot work, unclear success criteria and production debugging](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/ralph-loop/README.md?plain=1#L153-L165). I looked and found no first-hand account of a team abandoning a loop. Loops need a sandbox, because they run with [permission checks off](https://github.com/ghuntley/how-to-ralph-wiggum/blob/88d488a148af97e4a3f22b11b4c3598c79d6a577/README.md?plain=1#L172-L181).

## 7. Task files, execution plans, handoffs and evidence

### 7.1 ExecPlan and `PLANS.md`

OpenAI's [recipe](https://github.com/openai/openai-cookbook/blob/c57984af4a98bdca7fc46ac461f32e184ee98ad9/articles/codex_exec_plans.md?plain=1#L1-L20) ([marked archived](https://github.com/openai/openai-cookbook/blob/c57984af4a98bdca7fc46ac461f32e184ee98ad9/registry.yaml#L649-L653)) puts the plan **format** in `PLANS.md`, and two lines in `AGENTS.md` say when to use it. Each plan is an "ExecPlan". No tool is described as reading either name by itself; the `AGENTS.md` pointer does the work.

The bar: "a single, stateless agent -- or a human novice -- can read your ExecPlan from top to bottom and produce a working, observable result." Skeleton section headings, verbatim lines only ([source](https://github.com/openai/openai-cookbook/blob/c57984af4a98bdca7fc46ac461f32e184ee98ad9/articles/codex_exec_plans.md?plain=1#L98-L171), cut):

<!-- q: web:plans_src.md -->
```text
[...]
    # <Short, action-oriented description>

    This ExecPlan is a living document. The sections `Progress`, `Surprises & Discoveries`, `Decision Log`, and `Outcomes & Retrospective` must be kept up to date as work proceeds.
[...]
    ## Purpose / Big Picture
[...]
    ## Progress
[...]
    ## Surprises & Discoveries
[...]
    ## Decision Log
[...]
    ## Outcomes & Retrospective
[...]
    ## Context and Orientation
[...]
    ## Plan of Work
[...]
    ## Concrete Steps
[...]
    ## Validation and Acceptance
[...]
    ## Idempotence and Recovery
[...]
    ## Artifacts and Notes
[...]
    ## Interfaces and Dependencies
[...]
```

Progress is the only place a checklist is allowed; the rest is prose. `Surprises`, `Decision Log` and `Retrospective` make the file a record a later learning step can read. Everything here is Asked.

**Two real uses that differ from a committed spec:**

- [OpenAI Agents SDK](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/AGENTS.md?plain=1#L8): required for work "likely to exceed an hour"; an omission must be explained. Its kickoff skill treats the plan as [operational-only, not shipped](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/.agents/skills/implementation-kickoff/SKILL.md?plain=1#L19), and a script checks the Git state of the [final handoff](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/.agents/skills/implementation-kickoff/scripts/validate_handoff.py#L150-L175).
- [Eclipse RDF4J](https://github.com/eclipse-rdf4j/rdf4j/blob/35f0512fcef25d54019c278c6bc27c5abfef256a/AGENTS.md?plain=1#L122-L125): "Keep ExecPlans local. Never stage or commit new or updated ExecPlans."

Both solve the need for a long task to survive a restart, without adding a document to maintain (inference). Dropping: I found no project that removed the format.

### 7.2 Handoff files

**Purpose:** what a fresh session cannot learn from code and git: state, what is unverified, owner decisions, traps. No tool I checked reads `HANDOFF.md` by name. GSD's `.continue-here.md` is in [gsd-core-workflow.md](gsd-core-workflow.md); a stronger design with a permission boundary (`ce-handoff`) is in [compound-engineering-human.md](compound-engineering-human.md); Matt Pocock's dated version is in [mattpocock-skills.md](mattpocock-skills.md).

Three real files and one generator, four styles:

**Wolverine: short life, stated on top** ([file](https://github.com/JasperFx/wolverine/blob/806bd0415d1fa1623ace34c378b9f73c2d38068d/src/Testing/ActorTests/Specs/HANDOFF.md?plain=1#L1-L30)). Problem solved *(inference)*: notes that outlive their work.

<!-- q: h-wolverine:src/Testing/ActorTests/Specs/HANDOFF.md -->
```markdown
# Actor specifications: handoff

Written 2026-12-25 at the end of a cloud session, for whoever picks this up next. Delete this file when the work
it describes is done.
[...]
## Standing instructions from Jeremy
[...]
```

Its sections continue with what is merged, the last test run with counts, and unblocked work with experiment results that were "thrown away, not committed".

**Webiny: decisions and traps** ([file](https://github.com/webiny/webiny-js/blob/f876ffbd99e72ba211685b06e87de2c444e4116b/plans/workflows-review/HANDOFF.md?plain=1#L1-L72)). Problem solved *(inference)*: a new agent repeating settled questions or falling into known traps. Headings: `Where things are`, `Next steps`, `Owner decisions (2026-12-14)`, `How work was done (keep doing it)`, `Gotchas`. One gotcha:

<!-- q: h-webiny-js:plans/workflows-review/HANDOFF.md -->
```markdown
[...]
- **Subagents**: architect agents are read-only and cannot write plan files (save their output yourself). Tell
  implementers to run tests in the foreground only and leave nothing running.
[...]
```

**physical-ai: an append-and-qualify log** ([file](https://github.com/autonomous-ai/physical-ai/blob/6db92402014eda5c0d35b8a047b1baf1cab3188d/os/HANDOFF.md?plain=1#L1-L32)): 647 lines at this commit. New checkpoints sit on top, and the file has to say that [restrictions in an older part no longer hold](https://github.com/autonomous-ai/physical-ai/blob/6db92402014eda5c0d35b8a047b1baf1cab3188d/os/HANDOFF.md?plain=1#L64-L67). This is what happens without deletion (inference).

**claude-code-handoff: the developer's words, quoted.** A plugin whose `/handoff` command [only the user can run](https://github.com/Kayvan-Zahiri/claude-code-handoff/blob/393f3a238ff09a58ba85e9d798fc04c927e1ccb7/skills/handoff/SKILL.md?plain=1#L1-L15) (`disable-model-invocation: true`). Problem solved, in its words: the next agent [cannot see the conversation](https://github.com/Kayvan-Zahiri/claude-code-handoff/blob/393f3a238ff09a58ba85e9d798fc04c927e1ccb7/skills/handoff/SKILL.md?plain=1#L17). The unusual rule is that the request is quoted character for character, never summarised ([template](https://github.com/Kayvan-Zahiri/claude-code-handoff/blob/393f3a238ff09a58ba85e9d798fc04c927e1ccb7/skills/handoff/SKILL.md?plain=1#L63-L111), cut):

<!-- q: handoff-plugin:skills/handoff/SKILL.md -->
```markdown
[...]
Next agent: read this whole file before you do anything else, then start at "Next step". This is a temporary note: do not commit it.

# Handoff: <the task in a few words>
[...]
## The developer's request, in their own words
[...]
## Decisions made

- <decision>. Why: <reason>. Decided by: <the developer, or the agent without the developer's confirmation>.
- Tried and dropped: <approach>. Why: <reason>.
[...]
## How to check the work
[...]
```

It will not overwrite a `HANDOFF.md` that it did not write, and it stays [under about 120 lines](https://github.com/Kayvan-Zahiri/claude-code-handoff/blob/393f3a238ff09a58ba85e9d798fc04c927e1ccb7/skills/handoff/SKILL.md?plain=1#L45-L61).

A skeleton **adapted** from the first two:

<!-- adapted -->
```markdown
# <work>: handoff
Written <date> at commit <sha>, for the next session. Delete when the work is done.

## Where things stand          (merged / committed / not pushed; last test run with counts)
## Not verified
## Decisions, and whose        (owner said / I chose)
## Next: unblocked
## Traps
```

**Dropping, with reasons:** Wolverine's earlier handoff was [deleted](https://github.com/JasperFx/wolverine/commit/cdff037c3759d050e93d2a7c886abb62d8682d02) once the issue tracker carried the corrected account:

<!-- q: commitmsg:h-wolverine:cdff037 -->
```text
[...]
The handoff landed in #3727 to carry evidence between sessions, and that work is done. Leaving
it at the repo root now actively misleads:

* its headline item — the exclusive-listener failover test — is fixed in #3728, and its central
  claim that the listener "kept flapping" was wrong. The failover always worked; only the agent's
  reported status was stuck.
* its Bug_1594 section describes a deterministic failure that does not exist. That test uses
  Servers.SqlServerConnectionString, and the three failing modes were a missing SQL Server
  container, not a product defect.
[...]
```

Uno removed its handoff note along with other agent scaffolding ([3.6](#36-real-projects-upkeep-and-dropping)).

### 7.3 Evidence and review reports

- **Verification report:** Spec Kit's bug report ([3.5](#35-bug-path-and-after-delivery)); BMAD writes a `-result.md` with proof per acceptance criterion and unrun checks marked `NOT VERIFIED` ([5.2](#52-bmad-method)). GSD makes a report expire when the code changes ([gsd-core-workflow.md](gsd-core-workflow.md)).
- **Proof that a fix works, by script:** T3 Code's `scenarios:prove` runs a scenario against base and head and [exits 0 only when it fails on base and passes on head](https://github.com/pingdotgg/t3code/blob/6faf9697963119ea31590330e9ed2c3d343dad91/docs/internals/15_testing.md?plain=1#L72). The proof need not become a [permanent test](https://github.com/pingdotgg/t3code/blob/6faf9697963119ea31590330e9ed2c3d343dad91/AGENTS.md?plain=1#L84). This is the cheapest strong evidence found (inference).
- **Fresh evidence rule:** cc-sdd's completion check says to ["Reject claims that are broader than the evidence."](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/agents/claude-code-skills/skills/kiro-verify-completion/SKILL.md?plain=1#L63)
- **Upkeep and dropping:** these reports are written once per run; I looked and found no project that stated why it stopped writing them.
- **Review against the spec:** reviewing "standards" and "spec" separately, and reading the code before the author's description, are covered in [agent-docs-code-review.md](agent-docs-code-review.md).

## 8. Does it help

### 8.1 Studies

**Spec versus single prompt** ([Sacouto et al., ISCAP 2026](https://iscap.us/proceedings/2026/pdf/6729.pdf)). Single Python functions from the BigCodeBench benchmark. Baseline: the task text in one prompt. Treatment: a model first wrote a Spec Kit-style spec, plan and task list from the same task text, with no person involved, then solved from those. Models: Claude Haiku and Sonnet, GPT-5.4 and 5.4-mini (the GPT models on hard tasks only).

What the two arms received, as an illustration (*adapted*, not from the paper):

<!-- adapted -->
```text
baseline:  "Write a function that ... [the benchmark task text]"            -> code
treatment: task text -> generated spec -> plan -> task list -> all three -> code
```

| Result (296 matched pairs) | Value |
|---|---|
| Weighted test pass rate | 78.2% to 87.4% |
| Tasks better / worse / tied | 80 / 48 / 168 |
| Median cost | 28.0x tokens, 14.9x time |
| GPT-5.4-mini tasks passing every test | 44% to 36% (worse) |

Limits: one benchmark, single functions, one Spec Kit-like pipeline, no human specs, and the published PDF still contains an editor's comment about how a metric was computed. It says nothing about repositories or maintenance. The authors call the gain a floor; that is their argument, not a measurement.

**Specs and defects in pull requests** ([Hill, ESEM 2026](https://drops.dagstuhl.de/storage/00lipics/lipics-vol394-esem2026/LIPIcs.ESEM.2026.84/LIPIcs.ESEM.2026.84.pdf)). 88,052 merged pull requests in 119 open-source repositories. After matching on risk, pull requests with and without a "specification artifact" did not differ in defects (-0.6 points, p = 0.133). Rework was 1.2 points higher with specs within the same author (p = 0.001), and not significantly different after matching (+0.5, p = 0.146). Specs went with harder tasks. **Limit that changes the reading:** the artifacts were mostly issue references (*adapted* example: a pull request that says `Fixes #123` counts as having a spec), and no repository committed SDD tool output. It does not test Spec Kit or Kiro.

**How people practise it** ([Agarwal et al.](https://arxiv.org/pdf/2608.25202)). 21 interviews with SDD users (8 made SDD tools), 99 relevant Reddit records, and 266 repositories, mostly OpenSpec and Spec Kit.

- 77.6% of judged specs also say how to build it, although tool makers advise keeping that out (an LLM judged a sample of 1,000 files).
- 81.5% of spec files have one recorded commit. In 63% of repositories only one person ever touched a spec. 68.5% of 1,731 inline review comments on specs came from bots.
- Participants keep living specs, or an accumulating record, or delete specs after use.
- Most said agents work more reliably with specs, but could not separate that from better models. One Reddit team reported "two to three times as many tokens" and about twice the time, and "We couldn't prove it improved the code".

Limits: volunteers who use SDD; repository numbers cannot show whether anyone read a file elsewhere; commit counts miss renames.

**Decay** ([Mehboob and Noller](https://arxiv.org/pdf/2612.40537)). For 257 OpenSpec repositories, three language models voted to link each scenario to a test from the same change, then judged later edits. Example: a scenario said output is a JSON array; a later commit wrapped it in `{ items, pagination }`, updated the test, and left the spec.

| Measure | Count | Precision on manual check |
|---|---|---|
| Later test edit contradicts the scenario | 228 of 2,258 pairs (10.1%, Python and TypeScript; 0 of 66 in Java) | 61% |
| Code contradicts the scenario at cutoff | 76 of 981 (7.7%) | 53% |
| Contradicted scenarios never updated | 148 of 212 (69.8%) | |
| Of the 64 updated | 36 deleted, 28 rewritten | |

For 45 of 47 scenarios contradicted by a code change, that commit also edited the test but not the spec. So the moment to update the spec is visible: a changed assertion in a linked test. Limits: only scenarios whose tests were later edited; only OpenSpec; public repositories with [at least 10 stars](https://arxiv.org/pdf/2612.40537) that are not forks or archived; the judges were three open-weight models.

**A gated workflow's own logs** ([Abdo and Brom](https://arxiv.org/pdf/2611.05094)). The workflow runs decision, spec, plan, tasks, execute and archive stages for Claude Code; a person approves each, and a reviewer checks each file against a fixed list such as "subjective acceptance criterion" (*adapted* example: `the page loads fast`). 9 features in 7 projects, all the authors' own, 5 of them not software; no control. A reviewer subagent with a closed defect list reported a blocking finding in the first review of 15 of 20 files (the four projects with reviewer reports). It was not always independent: 39 of 81 recorded reviewer prompts carried text from the orchestrating agent. Most common: technical claims with no proof (15 citations), subjective acceptance criteria (11), checks that cannot be run as written (9). Unrequested re-reviews were expensive: in three of the projects, 30 came after a report with no blocking finding and used 49.8% of reviewer tokens, and 6 of them still found something. Findings were not checked for truth.

### 8.2 Reported costs and criticism

- **One timed trial** ([Eberhardt](https://blog.scottlogic.com/2025/11/26/putting-spec-kit-through-its-paces-radical-idea-or-reinvented-waterfall.html), one person, GitHub Copilot with Sonnet 4.5, a feature of a hobby app that he had removed and rebuilt):

| | Spec Kit, first increment | His usual small prompts |
|---|---|---|
| Agent time | 33.5 min | 8 min |
| Markdown | 2,577 lines | none |
| Code | 689 lines | about 1,000 lines |
| Human time | about 3.5 h review | 15 min review, 9 min test and fixes |

  The Spec Kit run still had a simple bug (a variable never filled). The second approach was not blind: he knew the feature.
- **Too much for small bugs.** Birgitta Böckeler, trying Kiro in 2025, got [4 user stories and 16 acceptance criteria for a small bug](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html) and wrote: "I'd rather review code than all these markdown files." One person, an early version; Kiro's docs now describe a separate bugfix spec.
- **Spec-guided duplication.** In the same article, while she was trying Spec Kit, the agent read research notes about existing classes as a new specification and wrote them again.
- **Assumptions look like decisions.** A daily OpenSpec user [reports](https://www.oscargallegoruiz.com/en/blog/spec-driven-development-openspec-friction/) that gaps get filled with assumptions "written down with the same confidence as the things you actually decided" (his observation, not counted). He still uses it, and suggests turning each scenario into a test.

## 9. What a learning system can take

How the sources turn a finished spec, a failed check or a correction into something durable:

| Source | Trigger | Writes to | Gate |
|---|---|---|---|
| BMAD retrospective ([docs](https://github.com/bmad-code-org/BMAD-METHOD/blob/2047f07bc848a1f92fa28790237092cf3d260427/docs/learn/finish-an-epic.md?plain=1#L14-L30)) | Session, branch or epic ends; same mistake twice | Lint, test, hook or CI first; then `REVIEW.md`, `CONTRIBUTING.md`, `TESTING.md`, `GLOSSARY.md`, `AGENTS.md`; also deletes | Each diff approved; every proposal cites a source |
| cc-sdd `kiro-impl` ([skill](https://github.com/gotalab/cc-sdd/blob/e2a0c671aef37a482404905b409ab5c27092b25b/tools/cc-sdd/templates/agents/claude-code-skills/skills/kiro-impl/SKILL.md?plain=1#L144-L145)) | A task reveals something cross-cutting | One line in `## Implementation Notes` of `tasks.md`, passed to later implementers | None; scoped to one feature |
| Ralph ([prompt](https://github.com/snarktank/ralph/blob/6c53cb0b831ebe8739c6a003e22af14902d8b0b5/CLAUDE.md?plain=1#L34-L66)) | Each iteration | `progress.txt` patterns, then nearby `CLAUDE.md`, "general and reusable" only | None |
| marc0der/ralph `retro` ([prompt](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/prompts/retro.md?plain=1#L27-L45)) | End of a cycle | `.ralph/learnings.md`, at most 10 lines; a lesson must save a round, be written nowhere else, and outlive the goal | A script checks the format and [restores the old file](https://github.com/marc0der/ralph/blob/10d5049ef6cb5bd7175127a04b66231800faa6bb/README.md?plain=1#L126) if it fails |
| Spec Kit community [retrospective](https://github.com/emi-dm/spec-kit-retrospective/blob/2209af4f2c0c5f4cca507f5b34656ea7761de0c9/commands/retrospective.md?plain=1#L31-L38) | Implementation done | `retrospective.md` with an adherence score; proposes spec and constitution changes | Spec edits need an explicit yes; default is no |
| Spec Kit community [archive](https://github.com/stn1slv/spec-kit-archive/blob/b9233a18a9d3f1f45b28fe3c066cfcd405a239e9/commands/archive.md?plain=1#L10-L12) | Feature merged | Project-level spec, plan, changelog and agent file | One feature per run |
| Spec Kit `agent-context` ([README](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/extensions/agent-context/README.md?plain=1#L5-L7), opt-in) | After specify and plan | Only a marked block in `CLAUDE.md` or `AGENTS.md` | Markers bound what can change |

Spec Kit's community extensions are [not reviewed or audited by the maintainers](https://github.com/github/spec-kit/blob/571736d35db0f0611f2faf90bc0703f2eb632670/extensions/README.md?plain=1#L28).

Lessons for CEK's planned plugin (inference):

1. **Route by kind.** Mechanical mistake: a check. Judgement call: a review rule. Run command: the agent file. Feature-only fact: the plan's notes, which die with the feature.
2. **Use the structured records as input**: decision logs, "Surprises", rejected review findings, `NOT VERIFIED` rows, converge findings by gap type (`missing`, `partial`, `contradicts`, `unrequested`). Repeated `unrequested` points to scope discipline; repeated `missing` to weak task breakdown.
3. **Watch the diff, not the clock.** A changed assertion in a test linked to a requirement is a concrete trigger to ask whether the spec or a rule is stale.
4. **Delete as well as add**, and record whose decision each rule came from.

## 10. CEK today and candidates

CEK's `sdd` plugin: `/sdd:add-task` writes a draft, `/sdd:plan-task` turns it into a planned task, `/sdd:implement-task` builds it.

<!-- diagram -->
```text
step            reads                      writes                                            person
--------------  -------------------------  ------------------------------------------------  ----------------------------
add-task        your words                 .specs/tasks/draft/<name>.<type>.md               asked only if unclear
plan-task       draft, repo                .claude/skills/<name>/SKILL.md (research),        only with --human-in-the-loop
                                           .specs/analysis/, the task file (Description,     or on an agent failure
                                           Acceptance Criteria, Architecture,
                                           Implementation Process), .specs/sub-tasks/<name>/
                                           NN-*.md; task moves draft/ -> todo/
implement-task  task file; each agent      code; [DONE] and [REVIEWED] marks; task moves     only with --human-in-the-loop
                reads its sub-task file    todo/ -> in-progress/ -> done/; reviewer may      or on a step failure
                                           write .claude/rules/
```

Every score is a model's judgment (Asked), and both loops go on when they run out of rounds: after three failed rounds by default, `plan-task` [moves to the next stage](../../plugins/sdd/skills/plan-task/SKILL.md) (L337) and `implement-task` [moves to the next phase with a warning](../../plugins/sdd/skills/implement-task/SKILL.md) (L840-L843). The Definition of Done loop at the end has [no round limit](../../plugins/sdd/skills/implement-task/SKILL.md) (L961-L963).

Already in place: scored review per phase, tests tied to checklist IDs, resume and refine modes, and rule writing from root-cause analysis with a recurrence test ([reviewer](../../plugins/sdd/agents/code-reviewer.md), Stage 11). Flags `--fast`, `--one-shot`, `--skip` and `--skip-reviews` are the light paths; the user picks them.

Known and confirmed defects:

- `plan-task --continue` looks for completion markers that planning never writes ([SKILL.md](../../plugins/sdd/skills/plan-task/SKILL.md) L111).
- `implement-task` gives two times to mark a step `[DONE]` ([SKILL.md](../../plugins/sdd/skills/implement-task/SKILL.md): L291 and L845-L848 say after the phase passes review, L1556 says after the step's agent reports).

Found during this research:

| # | Candidate | CEK today | Cost | Evidence |
|---|---|---|---|---|
| 1 | Make the main loop survive compaction: move the phase loop, step dispatch and the reviewer contract into the first 5,000 tokens, or tell the skill to re-read itself | `implement-task` is about 20,000 tokens. The resume rules (about token 1,100), refine rules (1,700) and the list of inputs for each subagent (3,300) are inside the first 5,000. Outside are the discretion rule (5,300), the phase loop (8,600), step dispatch (8,900), the reviewer contract (9,300) and failure handling (9,900). `plan-task` is about 17,000; `## Workflow Execution` starts near 7,200 | Medium | [Claude Code skills docs](https://code.claude.com/docs/en/skills.md). Counted as characters / 4, frontmatter excluded from the positions; a rough estimate, not a tokenizer count. Size also noted in [agent-docs-capabilities.md](agent-docs-capabilities.md) |
| 2 | Fix the draft path | [`add-task`](../../plugins/sdd/skills/add-task/SKILL.md) L106 says to write to `todo/`; L15 and L126 say `draft/` only, and `plan-task` expects `draft/` | Tiny | Direct reading |
| 3 | Settle which marks go in the task file | `implement-task` L306 says "only [DONE] mark ever"; L849 writes `[REVIEWED]`, and `--continue` depends on it | Tiny | Direct reading |
| 4 | Stop losing planning files | [`create-folders.sh`](../../plugins/sdd/scripts/create-folders.sh) L15 git-ignores `.specs/analysis/*.md`, reports and scratchpads; `plan-task` L1085 then says to stage the analysis and scratchpads, and `git add` of an ignored file exits with an error and skips it (tried). The task file's links to the analysis break for everyone else | Small | dotCMS shows the same split chosen [on purpose](#36-real-projects-upkeep-and-dropping), with the facts copied inline |
| 5 | Add a script for the mechanical checks: every `CK-n` appears in a phase and a test group, every step row has a file, markers are consistent | Judges check "no orphans" in prompts. `plugins/sdd/scripts/` holds only folder and scratchpad creation | Medium | BMAD `tickets.py trace`, OpenSpec `validate`, the [spec reference check](#46-real-projects) at EPAM |
| 6 | Let rules be proposed, not written | The reviewer writes `.claude/rules/` files during a review; I found no approval step in `code-reviewer.md` and no mention of those rules in `implement-task` | Small | BMAD retrospective gate; prefer a lint or hook when one can catch it |
| 7 | Say what happens to a `done/` task | It stays in `done/`. I searched `plugins/` and `.claude/` for living, main and delta specs and found none. In this repository the 5 files in `.specs/tasks/done/` hold only the prompt and a description, no planning sections | Docs: tiny | Decay study: do not add a living spec without a way to check it. Keep `done/` as a frozen record, and move lasting facts to docs, tests and rules (inference) |
| 8 | Say when to skip planning | [`plan-task`](../../plugins/sdd/skills/plan-task/SKILL.md) L46-L47 offers `--fast` and `--one-shot`; nothing suggests them, or no task file at all, from the size of the request | Small | cc-sdd's five paths, BMAD's direct build, Tsukuyomi's exemption list |
| 9 | Handoff with expiry, for stops inside a phase | `--continue` resumes from `[DONE]` and `[REVIEWED]` marks, which hold no reasons or traps. I searched `plugins/` and `.claude/` for `HANDOFF.md`; the only hits on handoff files are general advice in `plugins/sadd/skills/multi-agent-patterns/SKILL.md` L244. See also [compound-engineering-human.md](compound-engineering-human.md) | Small | Wolverine, claude-code-handoff |

## 11. Disagreements and weak spots

- **Keep or delete.** OpenSpec keeps living specs and every archived change by default; Kiro's docs expect specs to be kept current; Spec Kit leaves it open; nornir, Meshtastic and several interviewees delete; EPAM prunes part of its archive and RustConn moves finished specs aside. I found no study that compares the outcomes.
- **What goes in a spec.** Tool makers say behaviour only. Most real specs also hold implementation detail, which may help the agent and decays faster ([practice study](https://arxiv.org/pdf/2608.25202), an association).
- **Gates.** Kiro's standard flow asks for approval; Spec Kit enforces gates only in its workflow runner; OpenSpec and BMAD ask the model to stop. I found no evidence that says which gate pays.
- **More text is not always better.** In the one controlled comparison, one of four models (GPT-5.4-mini) passed fewer whole tasks with the added documents (44% to 36%).
- **The evidence is thin.** Positive: one benchmark study on single-function tasks. Negative: a null on a proxy for specs, one timed trial, personal accounts. Vendor docs make up most of the "how".
- Most tool behaviour here is from documents and source code. I ran none of the tools.

## 12. What I could not verify

- Whether Kiro really updates parent tasks, or what "Sync Files" does beyond the docs. Kiro is closed source.
- A public project that uses BMAD 7's ticket and result files. Version 7 was four weeks old, and my code search was not exhaustive.
- A first-hand account of a team dropping Kiro specs or an autonomous loop. My searches were limited.
- Whether Monica's caps caused the shorter specs.
- How carefully agents merge deltas when the OpenSpec archive skill runs, compared with the terminal command. No measurement found.
- Whether the rules quoted from real projects are followed. A rule in a file shows intent, not behaviour.
- Sharing Kiro specs across teams with submodules is documented advice; I saw no real case.

## 13. Link and quote check

Run on the final file, 2026-12-25. A link passes if the request returned HTTP 200 (each page fetched once and cached; GitHub links with line numbers must also name a file at that commit with enough lines). A quote passes if it is found in the downloaded source after whitespace is normalised.

| Check | Count | Failed |
|---|---|---|
| Web links (unique) | 198 | 0 |
| Relative links (unique) | 17 | 0 |
| Heading anchors | 16 | 0 |
| GitHub line ranges (unique) | 165 | 0 |
| Fenced blocks quoted from a source | 44 | 0 |
| Fenced blocks that are diagrams or adapted, not checked | 8 | - |
| Quoted sentences in the text | 36 | 0 |

Every quoted block was also checked for an unmarked cut at its first and last line; cuts are shown as `[...]`. The 101 line-numbered links added in the last revision were printed and compared with their claims; long ranges were compared by their start and end only. The quote check for sentences searches all downloaded sources together, so it shows a sentence exists, not that it sits behind the link beside it.
