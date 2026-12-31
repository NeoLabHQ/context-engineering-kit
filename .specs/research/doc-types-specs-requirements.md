# Specification and requirements documents

Researched 2026-12-25. Step five of a five-step set on project documentation.

## Scope

Covered: `PRD.md`, `SPEC.md` / `REQUIREMENTS.md`, RFCs and similar proposal processes, and `PLAN.md` / `TASKS.md` as project documents, plus related types found on the way.

Not covered, by the user's choice: `openapi.yaml`, `asyncapi.yaml`. Spec-driven development tools for AI agents get only a [short pointer](#spec-driven-development-tools-pointer-only).

Terms used throughout:

- **Requirement**: one statement of what a product must do, that someone can check.
- **Acceptance criteria**: the checks that decide whether the work is done.
- **Non-goal** or **no-go**: something that could be in scope but is left out on purpose.
- **Normative**: text that an implementation must be checked against. Informative text only explains.
- **Conformance suite**: tests that any implementation of a spec can run.
- **Traceability**: a recorded link from a requirement to the design, code and tests that serve it.
- **Requirement smell**: a wording habit that often signals a defect, such as a vague word or a pronoun with two possible targets.
- **FCP** (final comment period): a fixed window for last objections before a decision.
- **ADR** (architecture decision record): a short record of one decision and why it was taken.
- **PEP**, **KEP**, **RFD**: the proposal documents of Python, Kubernetes and Oxide. **IETF**: the body that publishes internet standards, also named RFCs. **IESG**: the IETF's steering group, which approves them.
- **PR/FAQ**: a press release plus questions and answers, written before the product exists.
- **ExecPlan**: OpenAI's name for a plan file that an agent can follow from start to finish on its own.
- **gsd-core**: an open-source set of prompts and tools for [spec-driven work with coding agents](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/README.md#L9), covered in [its own report](gsd-core-workflow.md).
- **CEK**: the Context Engineering Kit, the plugin repository this report was written for. **sdd** (spec-driven development) and **fpf** (First Principles Framework) are two of its plugins.
- **LLM** (large language model) and **agent**: the model, and the tool around it that reads and edits files.

### Six documents that get confused

| Document | Question it answers | Written | Who says yes | After the work |
|---|---|---|---|---|
| PRD | What problem, for whom, and how will we know it worked? | Before design | Product owner and stakeholders | Often left as is |
| Spec / requirements | What exactly must the system do? | Before and during the build | Whoever accepts the result | Kept current, or frozen by version |
| RFC (proposal) | Should we change this, this way? | Before the decision | A named team or person | A record, not the manual |
| Design doc | How will we build it, and what did we trade off? | Before the code | Reviewers | Amended or left |
| ADR | What did we choose and why? | When the choice is made | Depends on team rule | Status changes |
| Plan / tasks | In what order do we do the work, and what is left? | Just before and during the work | Usually nobody, or a lead | Delete, archive or leave (see [plans](#planmd-and-tasksmd)) |

*This table is a synthesis (inference) of this report and its neighbour.* ADRs, design docs and glossaries are covered in [architecture and development docs](doc-types-architecture-development.md). Roadmaps and `TODO.md` are in [history and planning docs](doc-types-history-planning.md). Test plans and threat models are in [operations and security docs](doc-types-operations-security.md).

## Most valuable findings, ranked

1. **Accepting a proposal does not schedule it.** Rust says an accepted RFC [implies nothing about priority or about anyone being assigned](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/README.md#L171-L177). Ember added stages partly to fight the ["common myth" that a merged RFC ships in the next release](https://github.com/emberjs/rfcs/blob/c7841718cbd87f4f28d62cd0690cd0be3609bed0/text/0617-rfc-stages.md#L35). Python has two states for this: an accepted PEP [becomes `Final` only when its reference implementation is complete and merged](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L417-L419). Track "accepted" and "built" as two different states.
2. **Tests can be a normative part of the spec, and requirements can be cut from the docs.** [whenwords](https://github.com/dbreunig/whenwords) ships a spec and a YAML test file and no code. CommonMark's spec examples run as its tests. SQLite turns every testable statement in its documentation into a numbered requirement.
3. **Requirement numbers can detect change.** SQLite's number is a hash of the sentence, so an edited sentence gets a new number. OpenFastTrace puts a revision in the ID and reports a link to the old revision as `Outdated`. Doorstop stores a fingerprint of each item at its last review. See [traceability](#ids-and-tracing-to-tests).
4. **A proposal can block a release on its operations answers.** In Kubernetes, approval of the proposal's rollout and rollback answers is [required for the change to be part of a release](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/sig-architecture/production-readiness.md#L19-L21). The questions and the reviewing team are described in [operations and security docs](doc-types-operations-security.md#deploymentmd).
5. **A finished plan can be a hazard for agents.** One project [removed all 64 executed plan files and stopped committing new ones](https://github.com/bwilczynski/twydo/pull/233), because they "read like open instructions and contradict the current docs". In a study of 85 committed plan files, [78 appeared in a single commit](https://arxiv.org/pdf/2608.04661#page=6); the authors read them as task records rather than maintained documents (one repository supplied 66 of them).
6. **Claude Code's plan-mode files are outside the repo and expire.** By default they go to [`~/.claude/plans`](https://code.claude.com/docs/en/settings-reference.md), which is [cleaned after 30 days by default](https://code.claude.com/docs/en/claude-directory.md). A plan you want to keep needs another home.
7. **Vague wording costs something, but the evidence is modest.** In one experiment (GPT-4o and DeepSeek-V3 writing four small games), unit test pass rates tended to fall as smelly requirements were added, but [no correlation survived statistical correction](https://arxiv.org/pdf/2609.29208#page=15). In a larger benchmark (1,304 single-function tasks, six models) with injected ambiguity, [pass rates fell by 7.22 points on average](https://arxiv.org/pdf/2604.21505#page=7).
8. **Declining by default is a rule you can write down.** Go declines when it [cannot find consensus and the default of not accepting fits](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L229-L237), and holds new proposals in a queue so [new work does not stop old work finishing](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L204-L209).
9. **A team that "stopped writing PRDs" still writes one, higher up.** Appcues no longer writes them per feature; it says PRDs are still there, [written once at strategy level after months of research](https://www.appcues.com/blog/we-stopped-writing-prds).
10. **When documents disagree, someone has to rank them.** gsd-core's importer uses [`ADR > SPEC > PRD > DOC`](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/agents/gsd-doc-synthesizer.md#L89-L99) by default (a document can override its rank) and stops if two locked ADRs contradict each other. A locked ADR is one with status `Accepted`.

## Which document when

| Situation | Use | Skip it when | Main risk |
|---|---|---|---|
| You do not yet agree on the problem | PRD or pitch, 1-2 pages | The problem is already well understood | It becomes a feature checklist |
| You need to announce the result before building it | PR/FAQ | The work is internal plumbing | Persuasive text hides open problems |
| Several implementations must behave the same | `SPEC.md` plus tests | One implementation, and the code and tests say enough | Spec and code drift apart |
| One product, many requirements, someone audits coverage | `REQUIREMENTS.md` with IDs | Nobody will read the trace | IDs that nothing checks |
| A change affects people who were not in the room | RFC | A small or easily reversed change | Endless comments, no decision |
| A risky change across teams or in production | RFC with operations questions (KEP style) | Nothing to roll back | Form filling |
| Work longer than one sitting, or an agent will do it | Plan file | The change fits in one commit | Old plan read as current |
| Tracking many small items | Issue tracker | You have no tracker | A second list that drifts |

*This table is a synthesis (inference) of the sections below.*

---

## PRD.md

### Purpose

A product requirements document (PRD) states the problem, who has it, what is in and out, and how success will be measured. It is for the people who fund the work and the people who build it, at the moment before design starts.

It should not hold the design (design doc or RFC), the exact behaviour of each call (spec) or the task list (plan).

### Who reads it by machine

I know of no hosting platform that treats `PRD.md` specially (I did not search platform docs for this). Two agent tools treat it by name or path:

- **Task Master**, a task manager for coding agents, turns a PRD into a task list with `task-master parse-prd [file]`. Its guide says to [put PRDs in `.taskmaster/docs`](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/apps/docs/getting-started/quick-start/prd-quick.mdx#L77-L84), several per project if needed. Without a file argument, the command line tool [looks in `.taskmaster/docs/`, then `scripts/`, then the project root](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/src/task-master.js#L310-L329). In each folder it tries `PRD.md`, `prd.md`, `PRD.txt`, `prd.txt`, and takes the first file that exists. If there is none, or the file you name does not exist, [it stops with an error](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/src/task-master.js#L187-L211).
- **gsd-core**'s document importer guesses the type from the path: a folder named `prd` or a name like `PRD-*.md` is a [strong PRD signal](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/agents/gsd-doc-classifier.md#L173-L176). A bare `PRD.md` matches neither pattern, so it is judged by its content.

### Structure to copy

The most compact verified structure is the **pitch** from Shape Up, Basecamp's method. It has [five ingredients](https://basecamp.com/shapeup/1.5-chapter-06). *Adapted* into a file:

```markdown
## Problem        one specific story showing why today's way fails
## Appetite       the time this is worth (for example 2 or 6 weeks), which limits the solution
## Solution       the core elements, rough enough to leave design choices open
## Rabbit holes   details that could eat the time, settled in advance
## No-gos         what we deliberately will not do
```

"Appetite" turns the usual estimate around. The time is fixed first and the solution must fit it. If the team does not finish, [by default the project gets no extension](https://basecamp.com/shapeup/2.2-chapter-08). The method calls this a circuit breaker.

For a longer form, HashiCorp published its PRD template. The live page refused my requests, so this is *adapted* from an [archived copy of January 2025](http://web.archive.org/web/20250121013737/https://www.hashicorp.com/how-hashicorp-works/articles/prd-template):

```markdown
# [PRD] <problem, not solution>
Summary: / Created: / Status: WIP | In Review | Approved | Obsolete
Owner: / RFC: <link when created> / Contributors:

(introduction: what this document is for. Write it last)

## Background
## Problem             each statement maps to user research and a persona
## Personas
## Requirements and Phases
### <Phase 1: objective, naming the persona>
#### <Requirement 1>
Acceptance Criteria    written like test cases
Considerations         questions for the RFC writer, almost never suggestions
## User Research       one entry per customer: notes link, workflow today, takeaways
## Approvals           named people; each marks approval
```

Rules in that template that are easy to miss:

- Phases are ordered by value, so requirements carry [no priority field](http://web.archive.org/web/20250121013737/https://www.hashicorp.com/how-hashicorp-works/articles/prd-template). A requirement that is less important moves to a later phase.
- "Considerations" keep design out of the PRD while still handing concerns to the RFC.
- `Obsolete` is a status, so a dead PRD can say it is dead (inference).

### Variations

**Amazon PR/FAQ: write the launch announcement first.** A one-page press release for the customer, then questions and answers. Two former Amazon employees describe it on [their site](https://workingbackwards.com/resources/working-backwards-pr-faq/) (they sell a course on it). Press release parts: heading, subheading naming the customer, summary with a launch date, problem, solution, a company quote and a customer quote. The FAQ splits into customer questions and internal questions. Review is silent reading for 15-20 minutes, then discussion. A test from the same page:

```text
If your PR doesn’t require you and your team to solve at least one complex problem with a new and innovative approach, you should return to the drawing board and keep iterating on the PR until it does.
```

[Source](https://workingbackwards.com/resources/working-backwards-pr-faq/)

Solves, in the authors' words: market-size research and profit forecasts did not make them [think deeply enough about customer needs](https://workingbackwards.com/resources/working-backwards-pr-faq/). The page also says the most successful products took months of work on the PR/FAQ, while a first draft takes hours.

**Shape Up: no backlog of PRDs.** A pitch that is not chosen is dropped. Anyone who still wants it [keeps their own note and argues for it again](https://basecamp.com/shapeup/2.1-chapter-07). Solves: a growing pile that everyone must keep reviewing.

**A PRD in the repository, with rules and an approval date.** One small example, weeks old: a student club's study-resource catalogue keeps [`PRD.md` at the root](https://github.com/MicroClub-USTHB/usthb-library/blob/b2a337d8509abdf33c5b2ba03e40fca82ea88adf/PRD.md#L1-L24). What is unusual: three "hard rules" at the top (no accounts, no backend, links only), features with IDs `F1`...`F23` and priorities, open questions, and success metrics that fit a product with no analytics. The file states the rules without a reason; they likely keep a volunteer project from growing a server to maintain (inference). The metrics solve a stated problem, having no analytics:

```markdown
## 14. Success metrics

Without analytics, metrics come from the pipeline and public signals:

| Metric | Target, end of first semester after launch |
|---|---|
| Modules with at least 1 resource | ≥ 70 % of current modules |
| Approved resources | ≥ 500 |
| Median moderation delay (submission → published) | ≤ 48 h |
| Open broken-link reports older than 7 days | 0 |
| Lighthouse (mobile) | ≥ 95 in all four categories |
| Page weight (home, first load, gzip) | ≤ 150 KB JS, ≤ 300 KB total |
```

[Source](https://github.com/MicroClub-USTHB/usthb-library/blob/b2a337d8509abdf33c5b2ba03e40fca82ea88adf/PRD.md#L247-L258)

It has one quirk worth avoiding: the header still says [`Draft v1 — awaiting validation`](https://github.com/MicroClub-USTHB/usthb-library/blob/b2a337d8509abdf33c5b2ba03e40fca82ea88adf/PRD.md#L5) while the delivery section says [approved](https://github.com/MicroClub-USTHB/usthb-library/blob/b2a337d8509abdf33c5b2ba03e40fca82ea88adf/PRD.md#L285). Two places for one status disagree.

**A PRD written to be cut into tasks.** Task Master's [example](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/assets/example_prd.txt#L1-L47) splits context from a `<PRD>` block and replaces schedule with order:

```text
# Development Roadmap  
[Break down the development process into phases:
- MVP requirements
- Future enhancements
- Do not think about timelines whatsoever -- all that matters is scope and detailing exactly what needs to be build in each phase so it can later be cut up into tasks]

# Logical Dependency Chain
[Define the logical order of development:
- Which features need to be built first (foundation)
- Getting as quickly as possible to something usable/visible front end that works
- Properly pacing and scoping each feature so it is atomic but can also be built upon and improved as development approaches]
```

[Source](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/assets/example_prd.txt#L25-L35)

The full list after the context block is: technical architecture, development roadmap, logical dependency chain, risks, appendix. This mixes design into the PRD, which HashiCorp's template avoids. It suits a tool whose only next step is task splitting (inference).

**A prompt that writes the PRD by asking first.** [`ai-dev-tasks`](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/create-prd.md#L10-L29) makes the agent ask only the 3-5 most important questions, with lettered options so you can answer "1A, 2C". The stated point is that answering is [simple for the user](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/create-prd.md#L25-L29). The output has nine sections, including `Non-Goals` and `Open Questions`, and assumes the reader is a [junior developer, so requirements must be explicit](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/create-prd.md#L67-L69).

**GitLab: the lightest artefact that fits.** Its handbook uses an "opportunity canvas" for unclear problems and says it is [not required where the problem is already well understood](https://handbook.gitlab.com/handbook/product/product-processes/#opportunity-canvas). Its feature proposal issue template separates business outcomes from working software. It gives no reason; the split stops a feature that works but helps nobody from counting as a success (inference):

```markdown
### What does success look like, and how can we measure that?

<!--
Define both the success metrics and acceptance criteria. Note that success metrics indicate the desired business outcomes, while acceptance criteria indicate when the solution is working correctly. If there is no way to measure success, link to an issue that will implement a way to measure this.

For a guide, see https://docs.gitlab.com/development/internal_analytics/internal_event_instrumentation/quick_start/
-->
```

[Source](https://github.com/gitlabhq/gitlabhq/blob/d7b9a6176ab4e279465ba3ee09922cde2b74de47/.gitlab/issue_templates/Feature%20proposal%20-%20detailed.md#L103-L109)

The same handbook still says its product managers [define the product through prototypes and PRDs](https://handbook.gitlab.com/handbook/product/product-processes/).

### Upkeep

- **Trigger and actor.** In HashiCorp's template the trigger is approval: [each representative stakeholder must approve before kick-off and RFC writing](http://web.archive.org/web/20250121013737/https://www.hashicorp.com/how-hashicorp-works/articles/prd-template), and approved names are ticked. It does not say who moves the `Status` field. PR/FAQ authors take notes on comments at each review and address them.
- **How it goes stale.** Once design starts, detail moves to the RFC, spec and tickets, and nothing sends changes back (inference). I found no tool that checks a PRD against the product.
- **A cheap check** (inference): keep the status in one place only, and have the change that ships the feature set it to `Obsolete` or delete the file.

### When not to have it

- **Appcues** (a small product team, three product managers) stopped writing per-feature PRDs: engineers now get a spoken summary or a quick prototype. PRDs did not go away. In the post's words, ["PRDs are technically still there, but they look very different"](https://www.appcues.com/blog/we-stopped-writing-prds): everything was written once at strategy level. The condition matters: before that they spent months on customer research and a written strategy. In their words, [if the strategy is not clear enough to build without a spec, AI "will only help you build the wrong thing faster"](https://www.appcues.com/blog/we-stopped-writing-prds). One company's account.
- **Figma** says prototypes [have started to replace PRDs](https://www.figma.com/blog/prototypes-are-the-new-prds/) among its own product managers, and that the spec handed to engineering is often a prototype file plus designs. Figma sells the prototyping tool.
- **Linear** drops user stories, which is narrower than dropping PRDs: it writes [short plain issues](https://linear.app/method/write-issues-not-user-stories), and the project owner still writes a project spec and gathers feedback before code.

---

## SPEC.md and REQUIREMENTS.md

### Purpose

A spec says what the system must do precisely enough that someone who did not write it can build or check it. A requirements file is the same thing cut into numbered items, so each can be traced and ticked.

It should not explain why the change is wanted (PRD), why this design won (RFC, ADR) or how the work is ordered (plan).

### Who reads it by machine

I know of no hosting platform that treats these names specially (not searched). Readers are tools you set up:

- gsd-core guesses [`spec/`, `specs/` and `rfc/` folders and `SPEC-*.md` or `RFC-*.md` files](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/agents/gsd-doc-classifier.md#L173-L176) as specs (a bare `SPEC.md` matches neither file pattern), and its planner and verifier read its own per-phase [`SPEC.md`](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/gsd-core/templates/spec.md#L9-L12).
- Test runners read executable specs. Cucumber's JavaScript runner [looks by default for `features/**/*.{feature,feature.md}`](https://github.com/cucumber/cucumber-js/blob/7fff9fbbba5be19ec9f4cf4a01e10caed0dca221/docs/configuration.md#L122-L131), in the [Gherkin](https://cucumber.io/docs/gherkin/reference/) format. CommonMark's test script reads [`spec.txt` unless you pass `--spec`](https://github.com/commonmark/commonmark-spec/blob/8a5f7646e9f67c3004f023d262b3e6b596afc2ed/test/spec_tests.py#L16-L17).
- Trace tools read IDs: [OpenFastTrace](https://github.com/itsallcode/openfasttrace/blob/6534a03736f4643436cc849fd70ee9e24b1e82a9/doc/spec/system_requirements.md#L530-L551), [Doorstop](https://github.com/doorstop-dev/doorstop/blob/4d435cb1e4521b1e533bb71c8fb241c3cef05575/docs/reference/item.md#L175-L189).

### Structure to copy

**1. Define the strength words first.** RFC 2119 defines `MUST`, `SHOULD`, `MAY` and related words. `SHOULD` is not optional: it may be ignored only after [weighing the full implications](https://www.rfc-editor.org/rfc/rfc2119.txt). RFC 8174 adds that the words count [only in capitals](https://www.rfc-editor.org/rfc/rfc8174.txt), and that normative text does not need them. Its boilerplate:

```text
      The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL
      NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "NOT RECOMMENDED",
      "MAY", and "OPTIONAL" in this document are to be interpreted as
      described in BCP 14 [RFC2119] [RFC8174] when, and only when, they
      appear in all capitals, as shown here.
```

[Source](https://www.rfc-editor.org/rfc/rfc8174.txt)

RFC 2119 also says to use them [sparingly, and not to impose a method that interoperability does not need](https://www.rfc-editor.org/rfc/rfc2119.txt).

**2. Give each requirement one sentence shape.** EARS (Easy Approach to Requirements Syntax), from Rolls-Royce work on jet engine rules, fixes the clause order ([official guide](https://alistairmavin.com/ears/)):

```text
While <optional pre-condition>, when <optional trigger>, the <system name> shall <system response>
```

[Source](https://alistairmavin.com/ears/)

| Pattern | Keyword | Use for |
|---|---|---|
| Ubiquitous | none | Always true |
| State driven | `While` | True during a state |
| Event driven | `When` | Response to a trigger |
| Optional feature | `Where` | Only where a feature is included |
| Unwanted behaviour | `If ... then` | Failures and bad input |

The `If ... then` pattern is the useful one in practice: it makes you write the error cases (inference).

**3. Say what exists today, what should exist, and how to check.** gsd-core's per-phase spec is a good copyable block:

```markdown
## Requirements

1. **[Short label]**: [Specific, testable statement.]
   - Current: [what exists or does NOT exist today]
   - Target: [what it should become after this phase]
   - Acceptance: [concrete pass/fail check — how a verifier confirms this was met]

2. **[Short label]**: [Specific, testable statement.]
   - Current: [what exists or does NOT exist today]
   - Target: [what it should become after this phase]
   - Acceptance: [concrete pass/fail check]

[Continue for all requirements. Each must have Current/Target/Acceptance.]

## Boundaries

**In scope:**
- [Explicit list of what this phase produces]
- [Each item is a concrete deliverable or behavior]

**Out of scope:**
- [Explicit list of what this phase does NOT do] — [brief reason why it's excluded]
- [Adjacent problems excluded from this phase] — [brief reason]
```

[Source](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/gsd-core/templates/spec.md#L33-L55)

The same template adds two sections that none of the other structures in this report has (inference): a table of edge cases, each marked covered, dismissed, backstop (a test note that the plan must carry) or `UNRESOLVED`, and a list of [prohibitions (`MUST NOT`)](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/gsd-core/templates/spec.md#L83-L95). An unresolved row is to be [treated as an assumption](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/gsd-core/templates/spec.md#L79-L81). It also scores its own ambiguity and sets a gate of 0.20; I found no evidence for that number.

For a project-level `REQUIREMENTS.md`, gsd-core's other template (checkbox items with IDs, deferred and out-of-scope lists, a traceability table) is quoted in [gsd-core](gsd-core-workflow.md#35-how-a-requirement-is-traced).

**4. Or write examples.** Given-When-Then (Gherkin) states a starting state, an action and an observable result. Cucumber recommends [3-5 steps per example](https://cucumber.io/docs/gherkin/reference/). Its creator warns that it is [a collaboration tool, and that scenarios written after the software lose the point](https://cucumber.io/blog/collaboration/the-worlds-most-misunderstood-collaboration-tool/).

### Variations

**Spec as the product, code as one option.** OpenAI's Symphony publishes a [2,000+ line `SPEC.md`](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/SPEC.md#L1-L14). Its README gives [two options: have a coding agent build it in any language, or use the project's experimental Elixir implementation](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/README.md#L21-L35). The spec is labelled `Draft v1`. The README gives no reason for leading with the spec. Two things to copy: a term for choices the spec leaves open but that must be written down,

```markdown
`Implementation-defined` means the behavior is part of the implementation contract, but this
specification does not prescribe one universal policy. Implementations MUST document the selected
behavior.
```

[Source](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/SPEC.md#L12-L14)

and a [test matrix split by profile](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/SPEC.md#L2049-L2063) (core, optional extensions, real integration) followed by a [definition of done](https://github.com/openai/symphony/blob/be10a1b79df723d6d7612b5651c8522704dafb2e/SPEC.md#L2204).

**Spec plus tests, no code.** [whenwords](https://github.com/dbreunig/whenwords/blob/14553fe91d1c5b124e017ee33189030c6baa92a2/README.md#L19-L39), a small time-formatting library, ships `SPEC.md`, `tests.yaml` (input and expected output pairs) and a short install prompt. The instruction is to implement in the target language until all cases pass. Solves, in the author's words: many libraries do this job, [but none of them is language agnostic](https://github.com/dbreunig/whenwords/blob/14553fe91d1c5b124e017ee33189030c6baa92a2/README.md#L13). It is a small pure-function library with exact outputs, which is the easy case (inference).

**Examples inside the prose are the tests.** CommonMark, a Markdown standard:

```markdown
[The spec] contains over 500 embedded examples which serve as conformance
tests. To run the tests using an executable `$PROG`:

    python3 test/spec_tests.py --program $PROG
```

[Source](https://github.com/commonmark/commonmark-spec/blob/8a5f7646e9f67c3004f023d262b3e6b596afc2ed/README.md#L30-L33)

The test script extracts them, so an example that no longer matches the program under test shows up as a failure (inference). I counted 655 example blocks at this commit.

**Requirements extracted from documentation.** SQLite does not write requirements first:

```text
What are called "requirements" in SQLite are better described as
"testable statements of truth about the behavior of the system".
```

[Source](https://sqlite.org/requirements.html)

Sentences are marked in the documentation, scripts extract them, and tests cite them. It drops "shall" on purpose: the documentation is read by application programmers, and ["shall" language would get in their way](https://sqlite.org/requirements.html).

**Living standard.** WHATWG (the HTML standard) updates continuously and publishes [a frozen snapshot per change](https://whatwg.org/faq). A normative change [should have tests, needs implementer support, and needs bugs filed against browsers that fail](https://whatwg.org/working-mode); it calls keeping spec and implementations aligned the "don't write fiction" rule. A new feature needs support from at least two implementers. The point is that software must keep up with changing platforms: standards that are [published once and never change](https://whatwg.org/faq) do not. ("Normative" means it changes what implementations must do.)

**Frozen meaning.** IETF takes the opposite line, so that the meaning of a cited number stays put (inference). The 2022 rule said [published RFCs are not changed](https://www.rfc-editor.org/rfc/rfc9280.txt). A 2025 update allows an RFC to be [reissued, with its meaning preserved as far as possible](https://www.rfc-editor.org/rfc/rfc9720.txt). To change the meaning, a newer RFC [says which ones it updates or obsoletes](https://www.rfc-editor.org/rfc/rfc7322.txt).

**Formal spec for the hard part only.** Amazon Web Services engineers wrote TLA+ (a language for stating system behaviour that a model checker can explore) for [10 large systems by 2014](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf#page=3). For DynamoDB replication and membership, a [939-line spec found 3 bugs, some needing traces of 35 steps](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf#page=3). The first bug found in the replication algorithm had [passed design reviews, code reviews and testing](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf#page=7). They report engineers getting useful results in 2-3 weeks. Limit they state: they use it for logic errors, and [do not know how to find sustained slowdowns with it](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf#page=5). This is their own report, not a controlled study.

**A feature list the agent may only tick.** Anthropic's long-running agent harness has a first agent write the [full feature list to a JSON file, over 200 features in their example of a claude.ai clone](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), each with verification steps and `"passes": false`. This solves agents doing everything at once or declaring the project done too early. Coding agents are told to change only that field. The authors say they chose JSON because the model was less likely to overwrite it than Markdown (their observation, no numbers).

### IDs and tracing to tests

| Method | ID looks like | What happens when the text changes | Source |
|---|---|---|---|
| gsd-core | `AUTH-01` | Nothing automatic for the ID; a table maps it to a phase and status | [template](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/gsd-core/templates/requirements.md#L53-L62) |
| SQLite | `R-53670-03373` (hash of the sentence) | The number changes, so old test citations no longer match | [rules](https://sqlite.org/requirements.html) |
| OpenFastTrace | `feat~requirement-tracing~1` | Author raises the revision; old links show as `Outdated` | [statuses](https://github.com/itsallcode/openfasttrace/blob/6534a03736f4643436cc849fd70ee9e24b1e82a9/doc/spec/system_requirements.md#L543-L549) |
| Doorstop | one file per item | Stored fingerprint differs from current: item is unreviewed | [`reviewed`](https://github.com/doorstop-dev/doorstop/blob/4d435cb1e4521b1e533bb71c8fb241c3cef05575/docs/reference/item.md#L175-L189) |

SQLite's test file shows the trace in the test itself:

```text
# EVIDENCE-OF: R-53670-03373 The unary operator + is a no-op.
```

[Source](https://github.com/sqlite/sqlite/blob/534d945ddbd5f51d67d070be11fae55804546566/test/e_expr.test#L194)

OpenFastTrace also reports `Orphaned` (link to nothing) and `Unwanted` (coverage of a type the requirement did not ask for). Those two checks find dead tests and misplaced ones, which a hand-kept matrix does not (inference).

For agent workflows that trace by ID, including what is enforced by code and what only by prompt, see [gsd-core](gsd-core-workflow.md#35-how-a-requirement-is-traced).

### Requirement quality: checklists and studies

NASA's systems engineering handbook has a [checklist for writing requirements](https://www.nasa.gov/reference/appendix-c-how-to-write-a-good-requirement/). The parts that are more than common sense:

- `Shall` = requirement, `will` = fact or purpose, `should` = goal.
- Prefer "to be resolved" over "to be determined": give your best value, why, what closes it, who, and by when.
- Each requirement carries its reason and assumptions.
- Avoid unverifiable words. Its list:

```text
[...] unverifiable terms (e.g., flexible, easy, sufficient, safe, ad hoc, adequate, accommodate, user-friendly, usable, when required, if required, appropriate, fast, portable, light-weight, small, large, maximize, minimize, sufficient, robust, quickly, easily, clearly, other “ly” words, other “ize” words) [...]
```

[Source](https://www.nasa.gov/reference/appendix-c-how-to-write-a-good-requirement/)

What studies measured:

- **Passive voice against ambiguous pronouns** ([Frattini and others](https://arxiv.org/pdf/2401.01154#page=1)). 25 people from industry and university drew domain models from four requirements with planted defects. The [paper's example](https://arxiv.org/pdf/2401.01154#page=5) of the pronoun defect: "The data processing unit stores telemetric data for scientific evaluation; therefore, it needs to comply [...]", where "it" could be the unit, the data or the evaluation. Ambiguous pronouns strongly increased wrong links between model elements. Passive voice had only a minor effect, although guidelines commonly forbid it. Limits: tiny sample of requirements, one activity (domain modelling). I report direction only, not the model's effect sizes.
- **Smells and tracing** ([Vogelsang and others](https://arxiv.org/pdf/2501.04810#page=3)). GPT-4o and Llama 3.1 (70B) judged whether a requirement was implemented in code, and on which lines, for five small games: 94 requirements, 70 implemented, 72 with a smelly variant (one smell each, such as the subjective word "user-friendly"). Each extra 10% of smelly requirements lowered yes/no accuracy by 0.01 (p < 0.001). Finding the exact lines showed no significant effect (p = 0.055). Limit: games only.
- **Smells and code generation** ([Villamizar and others](https://arxiv.org/pdf/2609.29208#page=10)). GPT-4o and DeepSeek-V3 wrote Java for four games from 74 requirements, five runs each, checked by unit tests. [One planted smell](https://arxiv.org/pdf/2609.29208#page=6) turned "If a player's points get above 11" into "If a player's points are sufficient to win". More smells generally went with lower pass rates, but [none of the correlations stayed significant after correction](https://arxiv.org/pdf/2609.29208#page=15). No smell category was consistently worse. Clean requirements also failed some tests. Limits: four games; the authors say their statistical power was low.
- **Ambiguity and code generation** ([Orchid benchmark](https://arxiv.org/pdf/2604.21505#page=7)). 1,304 function-level Python tasks, each rewritten into ambiguous variants by an LLM and then checked; six models. The [paper's example](https://arxiv.org/pdf/2604.21505#page=4): "Filter an input list of strings only for ones that contain given pattern." One reading treats `pattern` as plain text, another as a regular expression, and for `"a*"` they return different lists. Average Pass@1 (share of first attempts that pass all tests) fell by 7.22 points; the worst case fell by 32.35. Models mostly did not locate the ambiguity: [localisation rarely exceeded 23%](https://arxiv.org/pdf/2604.21505#page=9). Limits: ambiguity was injected, and tasks are single functions.

What follows (inference): fix words that have two readings before polishing grammar, and do not expect the model to ask.

### Upkeep

| Approach | Trigger | Actor | How drift is found |
|---|---|---|---|
| Living standard (WHATWG) | An issue about behaviour | Editor, with implementers | Shared tests; bugs against failing browsers |
| Versioned spec with changelog (CommonMark) | A release | Editors | Examples run against implementations; [`changelog.txt`](https://github.com/commonmark/commonmark-spec/blob/8a5f7646e9f67c3004f023d262b3e6b596afc2ed/changelog.txt#L1-L12) records changes |
| Frozen plus replacement (IETF) | A new document | Authors | `Updates` / `Obsoletes` headers |
| Items with IDs | A requirement or test edit | Author and reviewer | `Outdated`, `Orphaned`, unreviewed fingerprint |

### When not to have it

- **SQLite** shows one alternative: documentation first, requirements extracted from it.
- **WHATWG** chose one continuously updated text with snapshots over versions that are [published once and never change](https://whatwg.org/faq).
- **Python** treats a resolved PEP as [history, not a living spec](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L478-L483), and documents the behaviour in the language and library references. One exception: changes made to a Standards Track PEP while it is Provisional or (with Council approval) Accepted [are noted in it, so that it is accurate when marked `Final`](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L485-L488).
- **npm** said its RFCs were [not meant to be followed like a spec](https://blog.npmjs.org/post/153881413635/some-notes-on-rfcs.html).
- I found no project that wrote a `SPEC.md` for its own code and later announced removing it. I looked less hard for this than for dropped PRDs and RFCs.

---

## RFCs and proposal processes

### Purpose

An RFC ("request for comments") proposes a change in writing, collects objections and ends in a recorded yes, no or later. It is for people affected by the change who were not in the room.

It is not the manual for the result: that belongs in the spec or reference documentation. It also differs from a design doc: a design doc is about how to build, an RFC asks whether to do it and ends in a decision (inference; see [the neighbour comparison](doc-types-architecture-development.md#choose-the-right-file)). In the IETF, the word means a publication series, and [not every RFC is a standard](https://www.rfc-editor.org/rfc/rfc1796.txt).

### Who reads it by machine

- **Kubernetes** keeps a `kep.yaml` beside each enhancement proposal (KEP) so that tools can [check that operations answers exist](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/sig-architecture/production-readiness.md#L29-L31).
- **Rust** compiler proposals take bot commands such as [`@rustbot second` and `@rustbot concern <name>`](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/compiler/proposals-and-stabilization.md#L90-L113).
- **Oxide** (a computer company) runs a bot that [moves a document to `discussion` when a pull request is opened](https://oxide.computer/blog/rfd-1-requests-for-discussion) and builds an index of states.
- **Python** publishes all PEP statuses as [JSON](https://peps.python.org/api/peps.json).
- **gsd-core**'s document importer treats [an `rfc/` folder or an `RFC-*.md` name as a spec](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/agents/gsd-doc-classifier.md#L173-L176), not as an open proposal.

### Structures to copy

**Rust RFC** ([template](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/0000-template.md#L1-L103)). It starts with this header:

```markdown
- Feature Name: (fill me in with a unique ident, `my_awesome_feature`)
- Start Date: (fill me in with today's date, YYYY-MM-DD)
- RFC PR: [rust-lang/rfcs#0000](https://github.com/rust-lang/rfcs/pull/0000)
- Rust Issue: [rust-lang/rust#0000](https://github.com/rust-lang/rust/issues/0000)
```

[Source](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/0000-template.md#L1-L4)

Then, *adapted* to one line each:

```markdown
## Summary                      one paragraph
## Motivation                   problem and concrete use cases
## Guide-level explanation      teach it as if it already existed, with examples and error messages
## Reference-level explanation  exact design, interactions, corner cases
## Drawbacks                    why should we not do this?
## Rationale and alternatives   including: what if we do nothing?
## Prior art                    who did this elsewhere, and how it went
## Unresolved questions         split: settle before merge / during implementation / out of scope
## Future possibilities         ideas only; not a reason to accept
```

"Guide-level explanation" is the unusual one. The template gives no reason for it; writing the user lesson first likely exposes designs that are hard to explain (inference). Python asks for the same in [`How to Teach This`](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L546-L553).

**Go design doc** (only written when the issue discussion asks for it), complete:

```markdown
# Proposal: [Title]

Author(s): [Author Name, Co-Author Name]

Last updated: [Date]

Discussion at https://go.dev/issue/NNNNN.

## Abstract

[A short summary of the proposal.]

## Background

[An introduction of the necessary background and the problem being solved by the proposed change.]

## Proposal

[A precise statement of the proposed change.]

## Rationale

[A discussion of alternate approaches and the trade offs, advantages, and disadvantages of the specified approach.]

## Compatibility

[A discussion of the change with regard to the
[compatibility guidelines](https://go.dev/doc/go1compat).]

## Implementation

[A description of the steps in the implementation, who will do them, and when.
This should include a discussion of how the work fits into [Go's release cycle](https://go.dev/wiki/Go-Release-Cycle).]

## Open issues (if applicable)

[A discussion of issues relating to this proposal for which the author does not
know the solution. This section may be omitted if there are none.]
```

[Source](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/design/TEMPLATE.md#L3-L40)

**PEP sections** ([list](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L500-L605)): preamble, abstract, motivation, specification, rationale, backwards compatibility, security, how to teach, reference implementation, rejected ideas, open issues, and more. Two to copy: **Rejected ideas**, to stop the same idea returning, and a specification detailed enough for competing implementations.

**Kubernetes KEP** ([template](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md#L120-L198)). Beyond the usual summary, goals and non-goals, it has a test plan, graduation criteria (what moves a feature from alpha to beta to stable), upgrade and version-skew strategy, and an operations questionnaire. For its rollback questions and the outside team that reviews them, see [operations and security docs](doc-types-operations-security.md#deploymentmd).

It also offers a marker for text still being argued, so a proposal can merge early:

```text
<<[UNRESOLVED optional short context or usernames ]>>
Stuff that is being argued.
<<[/UNRESOLVED]>>
```

[Source](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md#L45-L47)

### Variations: who decides, and how it ends

| Process | Who decides | Statuses | What is unusual, and the problem it solves |
|---|---|---|---|
| [Rust RFC](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/README.md#L135-L160) | The owning sub-team | merge, close, postpone | All team members sign off before a 10-day FCP, which gives stakeholders [time to push back on a premature decision](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/README.md#L139-L157) |
| [Python PEP](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L347-L352) | Steering Council, or a volunteer delegate it approves | Draft, Accepted, Provisional, Final, Deferred, Rejected, Withdrawn, Superseded, Active | An accepted PEP can still be [withdrawn or rejected](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L462-L469), but only if implementing it reveals fundamental design flaws and it has not been released |
| [Kubernetes KEP](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/kep.yaml#L9) | Named approvers; a separate team for production readiness | provisional, implementable, implemented, deferred, rejected, withdrawn, replaced | Merged early as `provisional`, to [get the goals agreed quickly instead of stalling on details](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md#L34-L38) |
| [Go](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L162-L194) | A review group meeting about weekly | Incoming, Active, Likely Accept / Decline, Accepted, Declined, Hold | [Starts as a short issue](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L26-L29), so no design doc is written before it is needed; a week as "Likely" is the [last chance to change the verdict](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L221-L226) |
| [Oxide RFD](https://oxide.computer/blog/rfd-1-requests-for-discussion) | Authors merge after discussion | prediscussion, ideation, discussion, published, committed, abandoned | `ideation` parks a topic nobody is working on, [as a scratchpad that any team member may pick up](https://oxide.computer/blog/rfd-1-requests-for-discussion); `committed` means built |
| [TC39](https://tc39.es/process-document/) (JavaScript) | Committee consensus per stage | Six stages | The last stage needs two implementations passing the shared tests: the process is meant to end with [acceptance tests and multiple implementations](https://tc39.es/process-document/), not only text |
| [IETF](https://www.rfc-editor.org/rfc/rfc6410.txt) | Rough consensus, IESG approval | Proposed Standard, Internet Standard | The higher status needs, among other things, two independent interoperating implementations with widespread deployment. Three levels were cut to two because [few documents ever advanced](https://www.rfc-editor.org/rfc/rfc6410.txt) |
| [Ember](https://github.com/emberjs/rfcs) | Core teams | Proposed, Exploring, Accepted, Ready for Release, Released, Recommended, plus Discontinued and Closed | Stages continue after merge, against the [myth that a merged RFC ships in the next release](https://github.com/emberjs/rfcs/blob/c7841718cbd87f4f28d62cd0690cd0be3609bed0/text/0617-rfc-stages.md#L28-L35) |

Details worth copying:

- **Python, sponsor first.** A proposal by an outsider needs a [sponsor](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L160-L178) before it can be submitted; the sponsor guides the author through the process.
- **Go, default no.** So that the process ends in a timely manner, when consensus cannot be found [the usual result is decline](https://github.com/golang/proposal/blob/83ee2aaf9fdcc1a1cf4bb4d20216fc979635cf04/README.md#L319-L327); if the review group finds neither consensus nor a next step, the decision passes to the Go architects. Declines have named kinds: duplicate, infeasible, retracted, obsolete.
- **IETF, rough consensus is not a vote.** It is reached when [all issues are addressed, though not necessarily accommodated](https://www.rfc-editor.org/rfc/rfc7282.txt).
- **IETF drafts can carry an "Implementation Status" section** listing who has built it and how much; authors are asked to have it [removed before publication, because it dates](https://www.rfc-editor.org/rfc/rfc7942.txt).
- **Squarespace, "yes, if".** The template [names approvers](https://engineering.squarespace.com/blog/2019/the-power-of-yes-if), who answer "yes" or "not yet". It suggests no "no", because "it's better to be clear on what it would take to approve it". Reviewers can still say no. Naming approvers shows where the decision lies. The status field is free text, so the author can say what kind of review is wanted.
- **PostHog, comments not approval.** Its handbook says the aim is [not to get one person to mark it approved](https://posthog.com/handbook/company/communication), and asks authors to fold the discussion back into the file before merging, because "humans and agents" read the file, not the thread. A decision is still made and written into the pull request, by a decision maker who need not reach full agreement. It asks that RFCs be largely hand-written, above all the problem and solution sections, because AI writes content that is average, hard to read and wrongly weighted.
- **npm, four sections.** [Problem statement, background, possible solutions, specific proposal](https://blog.npmjs.org/post/153881413635/some-notes-on-rfcs.html), more than one engineer's private one-pager because a wider audience reads it.

### Lighter paths

- **Rust compiler Major Change Proposal**: an issue, not a document. It is meant as a medium weight between a pull request and an RFC. It needs [one seconder from the compiler team who is not the author, then a 10-day FCP](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/compiler/proposals-and-stabilization.md#L57-L68). The FCP may be skipped if the change is easily reversed and/or further objections are unlikely. Any open concern blocks it. Triage may [close it after about three months of silence](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/compiler/proposals-and-stabilization.md#L120-L128), and it can be reopened.
- **Python**: most enhancements and fixes [need no PEP and go to the issue tracker](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L126-L128). The lead that PEP 13 defines a lighter process was wrong: [PEP 13](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst#L82-L87) is about governance.
- **Rust library additions** that are minor need only a [change proposal in the library team's own process](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/README.md#L47-L56).

### What stops a proposal

**Go** ([Kondo and others](https://arxiv.org/pdf/2510.06984#page=5), preprint). 1,091 proposals (the paper's section 3 also says 1,095); 448 were declined. Manual coding of reasons:

| Reason | Count | Share |
|---|---|---|
| Poor feasibility (too costly or too many side effects) | 102 | 22.8% |
| Obsolete or about a deprecated feature | 81 | 18.1% |
| Limited use cases | 59 | 13.2% |
| Breaks Go's principles | 51 | 11.4% |
| An alternative exists | 46 | 10.3% |
| Misunderstanding or lack of knowledge | 42 | 9.4% |
| Duplicate | 39 | 8.7% |
| No consensus | 26 | 5.8% |
| License problem | 2 | 0.4% |

Only [66 of the 448 declined ones were later referenced by a new submission](https://arxiv.org/pdf/2510.06984#page=5). Limit: one project; the labels are the authors' reading.

**Rust** ([Adejumo and others](https://arxiv.org/pdf/2612.34876#page=4), preprint). 1,469 RFCs from 2014-2026: 609 accepted, 758 rejected, 102 postponed. Median time to decision was 54.7 days for accepted, 49.5 for rejected and 135.3 for postponed. Accepted ones drew more participants (median 11 against 8 for rejected). Postponed ones drew as many as accepted ones but showed the most confusion in comments. In the [first 30 days](https://arxiv.org/pdf/2612.34876#page=6) they were already more confused than later-accepted ones, but not clearly more than later-rejected ones. Limits: correlation only; tone was scored by general-purpose models. So a crowded thread does not by itself mean a proposal is winning (inference). The authors call stuck proposals "governance debt".

**Zig** closes the door at the start: a language proposal must be [filed by a core team member who chooses to champion it](https://ziglang.org/code-of-conduct/), because the project is not interested in "drive-by" suggestions.

**React** tells contributors that [most community RFCs are not merged](https://github.com/reactjs/rfcs/blob/c15bc9df5afa8fd1dca6e5fd1c2ed073f7a9bd79/README.md#L62-L77), usually for design gaps, poor fit with other features or being out of scope, and that team RFCs look easy to pass only because most ideas were dropped before being written.

### Accepted, then not built

- Python: of 590 Standards Track PEPs listed in the [API](https://peps.python.org/api/peps.json) on 2026-12-25, 309 were Final, 116 Rejected, 55 Withdrawn, 33 Deferred, 16 Superseded and 11 still `Accepted` (the rest draft or provisional). The oldest `Accepted` one was [created in 2013](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0458.rst#L13-L16). `Accepted` alone does not say whether it was built, partly built or forgotten.
- Rust has formally taken back an approval: the placement syntax RFC says it was [approved and later withdrawn](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/text/0809-box-and-in-for-stdlib.md#L6-L10). That feature had existed as [unstable code, removed separately](https://github.com/rust-lang/rust/pull/48333). A ["de-RFC"](https://github.com/rust-lang/rfcs/pull/3829) to retract another was still open when checked.
- Ember lets an accepted RFC become [`Discontinued`](https://github.com/emberjs/rfcs/blob/c7841718cbd87f4f28d62cd0690cd0be3609bed0/text/0617-rfc-stages.md#L60-L63) when it conflicts with how the framework has since evolved, or another RFC supersedes it.

### Upkeep

- Rust: after acceptance, in general [only very minor amendments; larger changes are new RFCs, with a note on the old one](https://github.com/rust-lang/rfcs/blob/8d5464536b47165c6ddc2d51e5667a482b5c164a/README.md#L179-L189). Each sub-team defines "minor".
- Python: changes found during implementation [should be noted in the PEP while it is Provisional or (with Council approval) Accepted](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0001.rst#L485-L488), so it is accurate when marked Final. After that the reference docs take over.
- Kubernetes: one KEP [follows the feature through all its stages](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md#L54-L57); after `implemented`, major changes get new KEPs.
- Oxide: a published document [may still be corrected](https://oxide.computer/blog/rfd-1-requests-for-discussion). Whoever wants the change opens a pull request, which gets the same discussion and merge process; a non-author tags the original authors for approval. The state moves to `committed` once the idea is implemented.
- Ember: [every stage change is a pull request](https://github.com/emberjs/rfcs/blob/c7841718cbd87f4f28d62cd0690cd0be3609bed0/text/0617-rfc-stages.md#L49). On acceptance, a new one is opened to move the RFC to `Ready for Release`, and [tracks the implementation](https://github.com/emberjs/rfcs/blob/c7841718cbd87f4f28d62cd0690cd0be3609bed0/text/0617-rfc-stages.md#L106-L108).

### When not to have it: dropped and reformed

- **ProseMirror** (a rich text editor library) [dropped the process](https://github.com/ProseMirror/rfcs/blob/efbf8b45c7fc3fc123ecec1da04df20221bc6b75/README.md#L1):

```markdown
**ProseMirror no longer uses the RFC process. Discussing proposed changes in issues and forum threads, without the friction of a formal RFC process, turned out to be a better fit for this project.**
```

[Source](https://github.com/ProseMirror/rfcs/blob/efbf8b45c7fc3fc123ecec1da04df20221bc6b75/README.md#L1)

- **A team account on LeadDev**: comments could not be resolved in their tool, authors had to answer every alternative, acceptance [did not secure time to build](https://leaddev.com/hiring-onboarding-retention/how-stop-shrinkage-engineering-teams), and newer engineers largely gave up on RFCs. The team reset with a one-day workshop and working groups that wrote proposals. The post does not say whether the RFC process itself was kept.
- **One person's opinion** (Jacob Kaplan-Moss): if a company adopts RFCs [without adding an explicit decision step, the process breaks down and the default outcome is "no"](https://jacobian.org/2023/dec/1/against-rfcs/). His fix is "document, discuss, and then decide".
- **PostHog** says an RFC is a poor first step for changes that hit other teams, because long threads [feel antagonistic and a call is faster](https://posthog.com/handbook/company/communication); write the notes down afterwards.
- I found no company engineering post announcing that it abolished RFCs altogether (one search, plus the posts above).

---

## PLAN.md and TASKS.md

### Purpose

A plan says in what order the work will be done, how each part is proved, and what is left. Its reader is whoever continues the work: often you tomorrow, or an agent with an empty context.

It should not be the only home of requirements or decisions, because plans get deleted: put requirements in the spec and decisions in an ADR or the commit message.

A **task list** is the narrower file: the items and their state, without the reasoning. A plan such as the ExecPlan below says what to change and why, and holds its progress list as one section (inference from the two formats shown here).

`TASKS.md` has no fixed name or format in what I read. [`ai-dev-tasks` saves `tasks/tasks-[feature-name].md`](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/generate-tasks.md#L7-L11), Task Master keeps tasks [as JSON in `.taskmaster/tasks/tasks.json`, or the older `tasks/tasks.json`](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/src/constants/paths.js#L32-L33), and Spec Kit writes a `tasks.md` per feature (see the [spec-driven report](agent-docs-spec-driven.md)).

### Who reads it by machine

- **Claude Code plan mode** writes plan files to `~/.claude/plans`; the [`plansDirectory` setting](https://code.claude.com/docs/en/settings-reference.md) moves them inside the project. Files under the default path are [removed after `cleanupPeriodDays`, 30 by default](https://code.claude.com/docs/en/claude-directory.md), as long as Claude Code can determine the retention period safely.
- **`PLANS.md`:** I found no tool that loads it by name. The OpenAI guide makes Codex use it by [describing in `AGENTS.md` when to use it](https://cookbook.openai.com/articles/codex_exec_plans), and says "ExecPlan" is a made-up term the model was not trained on.
- Hooks can re-inject a plan file into every turn; see [planning-with-files](planning-with-files.md).
- **Task lists:** Task Master looks for its JSON file in the [two places above, in that order](https://github.com/eyaltoledano/claude-task-master/blob/c0c98d367c55296bfe69e65680625b6db437af02/src/task-master.js#L300-L307). I found no tool that loads a root `TASKS.md` or `PLAN.md` by name. I checked the two Claude Code documentation pages linked above and gsd-core's [path rules](https://github.com/open-gsd/gsd-core/blob/a6e9f258976271979422c18c1f156a4772a87dc0/agents/gsd-doc-classifier.md#L173-L176), and did not search further.

### Structure to copy: the ExecPlan

An "execution plan" is a design document an agent can follow from start to finish. The OpenAI Agents SDK for Python keeps the rules in [`PLANS.md`](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/PLANS.md#L1-L45) and this skeleton:

```markdown
# <Short, action-oriented description>

This ExecPlan is a living document. The sections Progress, Surprises & Discoveries, Decision Log, and Outcomes & Retrospective must stay up to date as work proceeds.

If PLANS.md is present in the repo, maintain this document in accordance with it and link back to it by path.

## Purpose / Big Picture
Explain the user-visible behavior gained after this change and how to observe it.

## Progress
- [x] (2025-10-01 13:00Z) Example completed step.
- [ ] Example incomplete step.
- [ ] Example partially completed step (completed: X; remaining: Y).

## Surprises & Discoveries
- Observation: …
  Evidence: …

## Decision Log
- Decision: …
  Rationale: …
  Date/Author: …

## Outcomes & Retrospective
Summarize outcomes, gaps, and lessons learned; compare to the original purpose.

## Context and Orientation
Describe the current state relevant to this task as if the reader knows nothing. Name key files and modules by full path; define any non-obvious terms.

## Plan of Work
Prose description of the sequence of edits and additions. For each edit, name the file and location and what to change.

## Concrete Steps
Exact commands to run (with working directory). Include short expected outputs for comparison.

## Validation and Acceptance
Behavioral acceptance criteria plus test commands and expected results.

## Idempotence and Recovery
How to retry or roll back safely; ensure steps can be rerun without harm.

## Artifacts and Notes
Concise transcripts, diffs, or snippets as indented examples.

## Interfaces and Dependencies
Prescribe libraries, modules, and function signatures that must exist at the end. Use stable names and paths.
```

[Source](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/PLANS.md#L50-L95)

The rules that make it work, from the [guide](https://cookbook.openai.com/articles/codex_exec_plans):

- The reader has only the working tree and this one file. Define every term, and do not point to outside docs.
- Checklists only in `Progress`; prose is preferred elsewhere.
- Acceptance is something a person can observe (a command and its output), not an internal change such as a newly added type.
- When the plan changes, update all sections and note why at the bottom.
- While implementing, the agent is told not to ask for next steps and to resolve ambiguities itself. That fits long unattended runs, and conflicts with any rule to stop and ask (inference).

The guide says a very similar plan [has let Codex work more than seven hours from one prompt](https://cookbook.openai.com/articles/codex_exec_plans). That is a vendor's anecdote.

### Variations

**A size threshold in `AGENTS.md`.** The Agents SDK requires a plan for multi-file work or anything expected to take [more than about an hour, and, if one is skipped for a substantial task, a stated reason](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/PLANS.md#L5-L7); its [`AGENTS.md`](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/AGENTS.md#L8) repeats the one-hour rule. It gives no reason for the threshold; it likely keeps planning overhead off small fixes (inference).

**Folders for state.** An OpenAI team that reports building with agent-written code keeps [`exec-plans/active/`, `exec-plans/completed/` and a tech-debt tracker](https://openai.com/index/harness-engineering/); small changes get short throwaway plans. Linters and CI jobs check the knowledge base, and a recurring agent opens fixes for stale docs. Solves, in the post's terms: agents can work without relying on context outside the repository.

**Two-step task list.** [`ai-dev-tasks`](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/generate-tasks.md#L17-L19) writes about five parent tasks, then stops until you answer "Go", then writes sub-tasks. The stated reason is that the high-level plan should [match what the user expects before the details](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/generate-tasks.md#L64-L66). Format:

```markdown
- [ ] 0.0 Create feature branch
  - [ ] 0.1 Create and checkout a new branch for this feature (e.g., `git checkout -b feature/[feature-name]`)
- [ ] 1.0 Parent Task Title
  - [ ] 1.1 [Sub-task description 1.1]
  - [ ] 1.2 [Sub-task description 1.2]
- [ ] 2.0 Parent Task Title
  - [ ] 2.1 [Sub-task description 2.1]
- [ ] 3.0 Parent Task Title (may not require sub-tasks if purely structural or configuration)
```

[Source](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/generate-tasks.md#L54-L61)

The agent is told to [tick after each sub-task](https://github.com/snarktank/ai-dev-tasks/blob/efbffaac10e68c94e14aaa587c79b7d5015b5ebd/generate-tasks.md#L45-L50), to track progress and not skip steps.

**Checkboxes as state.** A ticked box is the model's claim, not proof. gsd-core unticks requirements when a later check fails, and three-file planning keeps separate progress logs; both are described in [gsd-core](gsd-core-workflow.md) and [planning-with-files](planning-with-files.md).

### Upkeep

Trigger: every stopping point. Actor: whoever did the step. The ExecPlan rule is that `Progress` [must always show the real state](https://cookbook.openai.com/articles/codex_exec_plans), splitting a half-done item into done and remaining. In one sample most committed plan files were not revised (below), so do not rely on the rule without a check (inference).

### After the work: delete, archive or leave

| Choice | Example | Why |
|---|---|---|
| Delete before merging to main | [common-media-library](https://github.com/streaming-video-technology-alliance/common-media-library/pull/517): `plans/` may exist on a branch, never on `main`; unfinished work becomes issues; decisions that adopters need go to the package docs; a pre-PR check lists plan files. 12 older plan files were left on `main` for a follow-up, and were still there on 2026-12-25 | Plans are working material |
| Delete the old ones, stop committing new ones | [twydo](https://github.com/bwilczynski/twydo/pull/233): all 64 plan files removed (they stay in git history) and the plans folder gitignored, so new plans are local only; specs kept, with status lines updated; decisions go into the spec or commit message | "Executed plans read like open instructions and contradict the current docs" |
| Never commit the task list | [dotCMS](https://github.com/dotCMS/core/blob/e9c70c9389945cd9b1043147f7c69a2c9d78186f/.gitignore#L227-L233): commits `spec.md`, gitignores `plan.md`, `tasks.md` and other generated files | "process-only, kept local" |
| Move to a `completed/` folder | [OpenAI harness post](https://openai.com/index/harness-engineering/) | Agents can read past decisions |
| Keep in place with a retrospective | ExecPlan `Outcomes & Retrospective` | The record explains itself (inference) |

**The study** ([Abubakar and others](https://arxiv.org/pdf/2608.04661#page=6)). It screened 36,710 repositories for Markdown files in `.claude/plans`, `.cursor/plans` and `.gemini/plans` and found 85 files in 10 repositories. 78 appeared in one commit; 7 were revised later. Limits: 66 of the 85 came from one repository, deleted plans are invisible, and root-level `PLAN.md` files were not searched.

Before deleting a plan, save what is still needed (inference from the two deletion cases, which do it differently). common-media-library turns unfinished work into GitHub issues and puts decisions that adopters need in the package docs. twydo folds decisions worth keeping into the spec or the commit message.

---

## Related types worth knowing

- **Open questions list.** Appears in the Rust, Go and PEP templates and in the `ai-dev-tasks` and catalogue PRDs above. NASA's version adds an owner and a date for each.
- **Assumptions log.** gsd-core's research file tags unverified claims `[ASSUMED]` and lists each with its section and the risk if wrong (template quoted in [gsd-core](gsd-core-workflow.md)). The catalogue PRD above marks each data entry [`confirmed | inferred | unknown`](https://github.com/MicroClub-USTHB/usthb-library/blob/b2a337d8509abdf33c5b2ba03e40fca82ea88adf/PRD.md#L262-L274). I did not find a spec format that writes open questions as proposed answers.
- **Conformance suite** as a file of cases (`tests.yaml`, Test262 for JavaScript): see [variations](#variations-1).
- **Decision memos** and a separate requirements glossary: not researched here. Glossaries are in [architecture and development docs](doc-types-architecture-development.md#glossarymd).
- **Traceability matrix.** Prefer generating it from IDs in code and tests over keeping it by hand (inference).
- **Spec changelog.** [CommonMark](https://github.com/commonmark/commonmark-spec/blob/8a5f7646e9f67c3004f023d262b3e6b596afc2ed/changelog.txt#L1-L12) keeps one for the spec itself.
- **Withdrawal record** ("de-RFC"): a document whose only job is to take an approval back. The [one I found](https://github.com/rust-lang/rfcs/pull/3829) is still a proposal.
- **Pre-mortem**: before starting, the team assumes the project has already failed and lists why (Gary Klein, [HBR 2007](https://hbr.org/2007/09/performing-a-project-premortem)). I could open only the summary. Its place in these files is a `Risks` section (inference).

## Spec-driven development tools (pointer only)

GitHub Spec Kit (with `constitution.md`), Kiro specs, OpenSpec, BMAD and similar turn these documents into agent workflows. They belong to a separate report. Nearest existing notes: [gsd-core](gsd-core-workflow.md), [planning-with-files](planning-with-files.md).

## Disagreements and weak spots

| Question | One side | Other side |
|---|---|---|
| Should the spec change after approval? | WHATWG, ExecPlan: keep it current | IETF, Python, Rust: freeze the meaning and supersede |
| Is an RFC an approval? | Go, Rust, Squarespace: a named decider signs off | PostHog: it asks for comments, not one person's approval, though a decision is recorded |
| Spec before code? | Gherkin, ExecPlan: yes | SQLite: requirements come from the documentation; order does not matter |
| Write the design in the PRD? | Task Master example: yes | HashiCorp: only questions for the RFC writer |
| Keep finished plans? | OpenAI harness: in `completed/` | twydo, common-media-library: remove |
| Does a prototype replace the PRD? | Figma: it has started to. Appcues: for single features | Appcues: a strategy-level PRD stays. GitLab: its product managers still use prototypes and PRDs |

Weak spots in the evidence:

- Much of the "stopped writing PRDs" material comes from vendors of prototype tools or single leaders.
- The requirement-smell studies use small programs or single functions and injected defects.
- I found no study measuring whether PRDs, RFCs or plan files improve outcomes.
- The plan study's text is inconsistent about how many plan commits referenced issues, so I left that figure out.

## Candidates for CEK

CEK's `sdd` plugin already has much of this:

- A task file with a description, scope (included and excluded), a checklist with IDs `CK-n`, test cases grouped by those IDs and a definition of done ([business analyst, templates](../../plugins/sdd/agents/business-analyst.md#L2753-L2894)).
- State by folder, from `draft/` to `done/`, and a `--refine` run of `plan-task` that [propagates your edits downwards through the task file](../../plugins/sdd/skills/plan-task/SKILL.md#L1181).
- Given/When/Then checks for its [draft business criteria](../../plugins/sdd/agents/business-analyst.md#L914-L917) and [test case descriptions](../../plugins/sdd/agents/business-analyst.md#L1768).
- A code reviewer that already [treats a due checklist item with no passing test as a critical finding](../../plugins/sdd/agents/code-reviewer.md#L815-L821).

The `fpf` plugin records [invariants](../../plugins/fpf/tasks/init-context.md#L88) and in/out of scope in [`.fpf/context.md`](../../plugins/fpf/tasks/init-context.md#L151-L157).

I read `business-analyst.md`, `developer.md`, `code-reviewer.md`, and the `plan-task`, `implement-task` and `add-task` skills for this section. Absence claims also rest on word searches over `plugins/` and `.claude/`.

| Change | What CEK does today | Cost | Evidence, and its strength |
|---|---|---|---|
| Copy the analyst's ambiguity table into the task file, with each open question and the default chosen | The analyst already writes an [`Ambiguity Resolution` table with a `Default Applied` column](../../plugins/sdd/agents/business-analyst.md#L969-L983), but only in the scratchpad. It may emit up to [3 `NEEDS CLARIFICATION` markers](../../plugins/sdd/agents/business-analyst.md#L987-L988) and must list [`Open Questions`](../../plugins/sdd/agents/business-analyst.md#L1007) in its draft. The [task-file templates](../../plugins/sdd/agents/business-analyst.md#L2753-L2894) have no slot for any of the three, and `scratchpad/*.md` is [gitignored](../../plugins/sdd/scripts/create-folders.sh#L15) | A few template lines, plus an exception to the [rule against adding other sections](../../plugins/sdd/agents/business-analyst.md#L2917) if it gets its own heading | Rust, Go, PEP and NASA templates all carry open questions; models rarely locate ambiguity (Orchid). No direct measurement |
| Ask tests to name the `CK-n` they cover, and add a script that lists due IDs with no test | The check exists and is done by reading: the developer must leave [no orphaned checklist items](../../plugins/sdd/agents/developer.md#L1148-L1149), and the reviewer must find each due item's test [at a `file:line`](../../plugins/sdd/agents/code-reviewer.md#L819). `coverage_map` stays in the scratchpad. I found no instruction to put the ID in the test itself | One rule plus a short script; it would automate an existing manual check, and must count only the items due at that phase | SQLite and OpenFastTrace practice. No measured effect on agents |
| Mark finished task files as records, not instructions | `implement-task` [moves the file to `.specs/tasks/done/`](../../plugins/sdd/skills/implement-task/SKILL.md#L977-L986) and leaves `.specs/sub-tasks/<name>/` in place. A finished file already shows state: [`[DONE]` and `[REVIEWED]`](../../plugins/sdd/skills/implement-task/SKILL.md#L847-L849) marks and [`[X]` on Definition of Done items](../../plugins/sdd/skills/implement-task/SKILL.md#L910). I found no text telling agents not to follow these files | One line in project instructions. A line in the task file itself would also need a change to the rule that [only `[DONE]` may be added](../../plugins/sdd/skills/implement-task/SKILL.md#L306) | twydo and common-media-library; no study |
| Extend the vague-word check with NASA's list, plus pronouns with two referents | The analyst's failure table already flags ["quickly", "properly", "correctly"](../../plugins/sdd/agents/business-analyst.md#L2724) without metrics | A few words; a long list costs tokens in an already large agent | Frattini (pronouns), NASA checklist; modest |
| For the continuous-learning plugin: when a learning contradicts a spec or ADR, stop and report instead of editing either | There is no such plugin under `plugins/` | One rule | gsd-core's precedence and hard stop (inference for this use) |

Not recommended: adding EARS wording or full Gherkin files to `sdd`. It already uses checkable yes/no questions and Given/When/Then, and I found no evidence that either format improves agent results.

## What I could not verify

- The live HashiCorp PRD and RFC template pages (rate limited). The PRD structure comes from a 2025 archive copy.
- Success metrics with a kill condition as a PRD practice: I saw it only in search excerpts of vendor and personal templates, did not open them, and found it in none of the primary templates above. Shape Up's circuit breaker is the nearest verified rule, and it is about time, not metrics.
- ISO/IEC/IEEE 29148 (the requirements engineering standard) is paywalled and was not read. The original EARS paper was not opened.
- Public PRDs from Figma, Linear or Basecamp: not found. I verified their method pages and, for Basecamp, pitch descriptions.
- How many accepted Rust RFCs or KEPs were never implemented: no study found (one search each).
- Whether the files in a project-level `plansDirectory` are also cleaned up: the docs I read list the default path.
- Real filled-in `SPEC.md` upkeep over time in a small project: not studied.
- Decision memos and requirements glossaries as separate types: not researched.
- The GitLab product development flow page returned 404; I used the product processes page.
- GitHub API limits stopped me reading some pull request metadata; I used the web pages instead.
- A tool that loads a root `TASKS.md` or `PLAN.md` by name: I found none, in the places listed under [PLAN.md and TASKS.md](#planmd-and-tasksmd) only.
- Whether the LeadDev author's team kept writing RFCs after the reset: the post does not say.

## Link and quote check

Run on 2026-12-25, after a review and one round of fixes, with a script over this file (this section excluded).

| Check | Result |
|---|---|
| Web links | 200 links to 97 distinct pages: all returned HTTP 200. Two placeholder links inside the quoted Rust template header (`.../0000`) are not counted: they are meant to be filled in |
| GitHub line ranges | 99 checked: none beyond the end of its file |
| PDF page links | 21 checked: all within the document |
| Links to local files and headings | 1 web anchor resolves. 37 links to local files point at files that exist, 20 of them with line ranges and 6 with a heading anchor that resolves. 5 in-page links resolve; the script flags `#variations-1` only because it does not model GitHub's suffix for a repeated heading |
| Verbatim blocks | 18 of 18 found in the cited lines or page. 3 blocks are labelled adapted and not checked. The first and last lines of the 18 were also compared with their sources |
| Short inline quotes | 52 checked: 41 in a source linked beside them, 10 only elsewhere in the cited sources (several are single words used as words), 1 flagged because it contains `[...]`; it and the other quotes from PDFs were found on their cited pages |

The script checks that text exists where cited, not that it supports the claim. I checked that by rereading the cited passages.
