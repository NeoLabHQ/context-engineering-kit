# Architecture, decision and development documentation files

Researched 2026-12-25. One of a five-step set on project documentation. See also [community and governance files](doc-types-community-governance.md) (README, CONTRIBUTING) and [history and planning files](doc-types-history-planning.md) (changelogs, upgrade guides, deprecations, roadmaps).

## Scope

Covered: `ARCHITECTURE.md`, `DESIGN.md`, architecture decision records, `INSTALL.md`, `DEVELOPMENT.md` / `HACKING.md`, `STYLEGUIDE.md`, `GLOSSARY.md`, `FAQ.md`, and related types found on the way.

Not covered: testing, deployment, runbooks, postmortems, threat models, audits, product requirements documents (PRDs), specs, RFCs and plans. Those belong to other steps.

Terms used throughout:

- **Agent**: an AI tool that reads files and edits code. **LLM**: the model inside it.
- **Context**: the text the model can see at once. A file loaded into every session costs context every time.
- **ADR** (architecture decision record): a short file that records one decision and why.
- **Invariant**: a statement that must stay true, such as *the parser never fails*.
- **Lint**: an automated check that reads source and fails on a rule break.
- **CI**: the server that runs checks on every proposed change. **PR**: a proposed change.
- **Code map**: a list of the main parts of the code and what each is for.
- **Token**: the unit a model counts text in, a word or part of a word. In a design-system file the same word means a named value.
- **PRD** (product requirements document): says what a product must do and for whom.
- **Greenfield**: new code, with no existing codebase to fit into.
- **Harness**: the program around the model that reads files and runs commands, such as Claude Code or Codex.
- *(inference)*: my own reading. No source says it.

Two projects appear often. [gsd-core](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/README.md#L24) is a framework that drives AI coding agents through spec-driven development. [rust-analyzer](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L1-L4) is the Rust tool that gives editors code completion and navigation.

Three neighbours that are often confused (my summary):

| File | Written when | Answers | Changes afterwards |
|---|---|---|---|
| RFC (proposal, covered by the specs step) | Before the decision | What should we do? Comment on it | Until accepted |
| Design doc | Before the code | How will we build this, and what did we trade off? | Updated or amended during the build |
| ADR | When a choice is made | What did we choose and why? | Status changes; body depends on the team's rule |

Spotify's model is a chain: a big change with no agreed solution gets an RFC, and [an ADR when the RFC concludes with a solution](https://engineering.atspotify.com/2020/04/when-should-i-write-an-architecture-decision-record/).

## The most valuable findings

1. **In agent context files, the code map is mostly right, but about one import rule in five is already broken on the day it is written.** An estimated 2.2% of path claims were real errors, while 33 of 184 import rules (18%) were already broken when written ([study of 3,602 files](https://arxiv.org/pdf/2611.29916#page=1)). So check a rule against the code before you write it down *(inference)*. See [ARCHITECTURE.md](#architecturemd).
2. **A written priority rule redirects an agent more reliably than an example of the new way.** When the code did it one way and the task wanted another, a rule in the task description succeeded in 59 of 60 trials and a code example in 38 of 60 (two agents, two kinds of change) ([study](https://arxiv.org/pdf/2610.38244#page=11)). See [ADRs](#architecture-decision-records).
3. **One large ADR set runs on machinery as well as a template.** gsd-core has 116 ADRs, a [generated index with status and two-way link checks in CI](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/gen-adr-index.cjs#L5-L18), and a [written bar](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L146-L151) for flipping `Proposed` to `Accepted`. That other large sets need the same is *(inference)*. See [ADRs](#architecture-decision-records).
4. **Docs can be tied to code with very small checks.** rust-analyzer stores [a hash of one source file inside a document](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/xtask/src/tidy.rs#L23-L54) and fails the tests when they differ. gsd-core fails CI when [a backticked path in its glossary](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/check-glossary-refs.cjs#L13-L22), under a list of tracked folders, no longer exists.
5. **An unchecked architecture file drifts, even a much-praised one.** The rust-analyzer file has headings for [crates that are gone](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L312) and omits others. That the cause is a [don't-sync policy](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L22-L24) is *(inference)*: I found no statement that the project follows one.
6. **`HACKING.md` means at least three different things**: [how to build](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/internals/HACKING.md#L8-L16), [how to work on the project](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/HACKING.md#L415-L429), or [how the internals behave](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/src/runtime/HACKING.md#L1-L4).
7. **`DESIGN.md` now also names a lintable format for visual design systems**, with tokens, a fixed section order and [eleven lint rules](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L347-L363). It is at version alpha. At least two small projects have already [deleted such a file](#meaning-2-a-visual-design-system-for-agents).
8. **A glossary that agents write tends to turn into a running spec.** One project's docs call this [the most-reported problem with its glossary skill](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L44), without counts.
9. **FAQ pages are read by agents.** Pulumi's own numbers showed [more AI fetches than human views](https://github.com/pulumi/docs/issues/23148), and it still removed its standalone FAQ pages; the stated problem was that paraphrased answers drift.

## Choose the right file

| You need to record | Use | Load into every agent session? | Main risk |
|---|---|---|---|
| Where things are and what must never happen | `ARCHITECTURE.md` | No. Point to it | Rules that describe the wish, not the code |
| Why one choice was made | ADR | No. Index it, read on demand | Dead records cited as current |
| Trade-offs before building a system | Design doc | No | Becomes a manual with no alternatives |
| Colors, type, spacing, UI voice | `DESIGN.md` (design-system format) | Only for UI work | Copied from a brand, not yours |
| How to install a released build | `INSTALL.md` or a README section | No | Generic text nobody checks |
| How to build, test and debug | `DEVELOPMENT.md` / `HACKING.md`; commands also in `AGENTS.md` | Commands only | Commands that no longer run |
| How code should look | Linter config first, then `STYLEGUIDE.md` | Only what a linter cannot check | Long guide repeating the linter |
| What our words mean | `GLOSSARY.md` | Often yes, if small | Turns into a spec |
| Real repeated questions | `FAQ.md`, or better the topic page | No | Second copy that drifts |

*This table is a synthesis (inference) of the sections below.*

---

## ARCHITECTURE.md

**Purpose.** It answers *where is the thing that does X, and what does this thing do?* for someone about to change code. The argument for it, from one maintainer ([matklad's post](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L9-L11), one person's opinion with no study behind it):

```text
One of the lessons I've learned is that the biggest difference between an occasional contributor and a core developer lies in the knowledge about the physical architecture of the project.
Roughly, it takes 2x more time to write a patch if you are unfamiliar with the project, but it takes 10x more time to figure out _where_ you should change the code.
```

[Source](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L9-L11)

How one function works belongs in code comments. Why a choice was made belongs in an ADR. Build commands belong in the development file *(this split is my inference)*.

**Who reads it by machine.** I found no tool that loads `ARCHITECTURE.md` by its name. I checked three places: the Claude Code [memory page](https://code.claude.com/docs/en/memory.md), CodeRabbit's [default file patterns](https://docs.coderabbit.ai/knowledge-base/code-guidelines) and GitHub Copilot's [repository instructions page](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions). None names it, so there is no search path and no limit specific to it. An agent gets it when something points there, or when it finds the file while exploring *(inference)*. In Claude Code, writing `@ARCHITECTURE.md` in `CLAUDE.md` imports the whole file into every session (imports nest at most four deep), while [wrapping the path in backticks](https://code.claude.com/docs/en/memory.md) keeps it as plain text.

**Structure to copy**, from the same post: a short overview of the problem, a code map, invariants, boundaries, then cross-cutting concerns. The two rules that are easy to miss:

```text
_Do_ name important files, modules, and types.
Do _not_ directly link them (links go stale).
Instead, encourage the reader to use symbol search to find the mentioned entities by name.
[...]
Explicitly call-out architectural invariants.
Often, important invariants are expressed as an _absence_ of something, and it's pretty hard to divine that from reading the code.
```

[Source](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L36-L42)

*Adapted* skeleton:

```markdown
# Architecture
## Problem            <!-- 3-5 lines -->
## Code map           <!-- one heading per module: what it does, names of key types, no links -->
### `parser/`
**Invariant:** parsing never fails; it returns a tree plus errors.
**Invariant:** knows nothing about the network or the editor protocol.
**Boundary:** public API. Callers may depend on it.
## Cross-cutting concerns  <!-- errors, testing, config, observability -->
```

Longer standard templates exist. [arc42](https://arc42.org/overview/) has twelve sections, including decisions, risks and a glossary. The [C4 model](https://c4model.com/diagrams) defines four zoom levels of diagram (context, containers, components, code) and says the first two are enough for most teams.

### Real variations

**rust-analyzer: invariants inside the code map.** Many module headings carry labelled invariants (12 of 29 by my count), and the file tells the reader why to look for them ([lines 49-53](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L49-L53)):

```text
Pay attention to the **Architecture Invariant** sections.
They often talk about things which are deliberately absent in the source code.
```

[Source](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L49-L53)

One of them: "`syntax` crate is completely independent from the rest of rust-analyzer. It knows nothing about salsa or LSP." ([line 118](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L118); salsa is its incremental computation library, LSP the editor protocol). The problem it solves, in the file's own words above: these are things "deliberately absent", so reading the code does not reveal them.

The same file has drifted. At the pinned commit it has a heading for `crates/hir_ty` ([line 153](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L153); the folder is `hir-ty`), for [`crates/flycheck`](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L253) (no such crate folder) and for [`crates/rustc-dependencies`](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/architecture.md#L312) (no such folder). Of 37 folders under `crates/`, I found no mention of `edition`, `hir-analysis`, `hir-ide`, `syntax-bridge`, `test-fixture` or `test-utils` (my script over the file tree). The post that praised an earlier version of this file in 2021 advises [not to keep such a file synchronized with code, but to revisit it a couple of times a year](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L22-L24). That is the post's advice; I found no statement that rust-analyzer adopted it.

**TigerBeetle: an argument, not a map.** Its file is [a problem statement, an overview, motivation for design decisions and references](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/ARCHITECTURE.md#L3-L4), with headings such as `Single Threaded Execution`, `Static Memory Allocation` and `No Dependencies`. Its [design section opens](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/ARCHITECTURE.md#L96-L98) by contrasting itself with software "designed primarily via empirical feedback loop". It solves a different problem: a reader who wants to "fix" an unusual choice sees the reason first *(inference)*. esbuild does a similar thing for its bundler and warns that [some design decisions were made differently for performance](https://github.com/evanw/esbuild/blob/f6058f8364fe7ab91ca57a83e02577ed74c9cae4/docs/architecture.md#L26) and may make the code harder to work with.

**PostHog: a rule list where each rule names its enforcer.** The file for agents is called `architecture.md` but has no map ([lines 3-5](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/architecture.md#L3-L5)):

```text
Each rule is tagged with what catches a violation.
`[lint: <id>]` means a linter, semgrep rule, or invariant test blocks it, so CI is the check and this text is only the reasoning.
`[review]` means nothing catches it automatically — a reader is the only control.
```

[Source](https://github.com/PostHog/posthog/blob/91bf421c3992a75773e7b2a5194978f76b57fa22/.agents/architecture.md#L3-L5)

Outside that legend I count 9 `lint` tags and 19 `review` tags. The legend states the split: for `[review]` rules "a reader is the only control". That this tells an agent which rules to hold in mind is *(inference)*.

**gsd-core: a map that CI compares with the filesystem.** Its `ARCHITECTURE.md` is for [contributors and advanced users](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/ARCHITECTURE.md#L3) and explains design principles. The list of every shipped part lives in a second file, which [says](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/INVENTORY.md#L3) that where broad docs diverge from the filesystem, "treat this file and the repository tree itself as the source of truth." A test checks a machine list against the files, and a hand-written table against that list. The table check covers [the six top-level families of parts and exempts four families of workflow sub-files](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/tests/helpers/inventory-roster.cjs#L21-L32). It was added after a PR passed CI with the machine list updated and the human row missing ([test header](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/tests/inventory-manifest-sync.test.cjs#L4-L17)). A related check [forbids counts in headings](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/static-checks/text-contracts/inventory-headings-countfree.cjs#L3-L5), because two branches editing one number undercount without a conflict.

**Generated instead of written.** [Aider's repository map](https://aider.chat/docs/repomap.html) is built from the code and sent to the model with each change request, to help it understand the code it is editing. It ranks source files in a graph where edges are dependencies and fits the result into a token budget (default 1k tokens). It cannot state invariants or intent *(inference)*. Diagrams can be generated too: dependency-cruiser has an [`archi` reporter](https://github.com/sverweij/dependency-cruiser/blob/6e535efbb6c985ef8a750afbfd7e9a75fb5382b7/doc/cli.md#L163-L171) that draws a graph from real imports.

### Checks that keep code and document in line

| Tool | Rule form | Unusual feature |
|---|---|---|
| [dependency-cruiser](https://github.com/sverweij/dependency-cruiser/blob/6e535efbb6c985ef8a750afbfd7e9a75fb5382b7/doc/rules-reference.md#L403-L415) (JavaScript) | `from` path, `to` path, `severity` | A rule can carry an optional `comment`, a place for the reason |
| [ArchUnit](https://github.com/TNG/ArchUnit/blob/380ebeb6a63928e7acf6d2b8b40629f94439f2f0/docs/userguide/008_The_Library_API.adoc#L436-L446) (Java) | Rules written as tests | Freezing: known violations are stored, only new ones fail, fixed ones drop off |
| [import-linter](https://github.com/seddonym/import-linter/blob/93f7825752b4da23281100dd1dcafd990f3beb36/docs/contract_types/forbidden.md#L7-L12) (Python) | Contracts, such as `forbidden` | Indirect imports are checked too, unless you allow them |

Freezing answers finding 1 *(inference)*: you can adopt a rule your code already breaks.

```text
When rules are introduced in grown projects, there are often hundreds or even thousands of violations,
way too many to fix immediately.
```

[Source](https://github.com/TNG/ArchUnit/blob/380ebeb6a63928e7acf6d2b8b40629f94439f2f0/docs/userguide/008_The_Library_API.adoc#L436-L440)

### What the studies say

**Do the claims match the code?** [Ghimire and Damian](https://arxiv.org/pdf/2611.29916#page=1) took `CLAUDE.md`, `AGENTS.md` and similar files of 20 lines or more from 3,346 open-source projects, those whose files name at least one path. Repository files were analysed; no agent was run. They checked two kinds of statements against the code and history: paths (*database access is in `src/server/db/`*) and dependency rules (*never import from `src/server/` in `src/client/`*). A program extracted paths and checked imports; an LLM (Claude Opus 5.5) picked out and structured the rules; people reviewed the results.

- Path claims: 41,090 checked; about 5% pointed to nothing, and from a hand-labelled sample an estimated 2.2% were real errors (READMEs: 3.5%). Of 44,732 claims valid when written, 1,151 (2.6%) went stale, and [706 of those (61%) were later removed or corrected](https://arxiv.org/pdf/2611.29916#page=20), most fixes in the same commit as the code change.
- Rules: 184 checkable ones, from 115 projects. The checker flagged 51 as broken when written and human review confirmed 33. In [26 of those 33 every offending import predates the project's first context file](https://arxiv.org/pdf/2611.29916#page=23). The authors say such rules often describe the architecture a team wants.
- Limits: only paths and import rules; rules phrased as diagrams may be missed; the median file was observed for 67 days. Agent-assisted commits broke rules more often, but on 14 breaks and not significantly.

**Does an overview help an agent find code?** In a [study of agent context files](https://arxiv.org/pdf/2602.11988#page=7), coding agents fixed real repository issues with and without a context file (as `CLAUDE.md` or `AGENTS.md`), using four models (Sonnet 4.5, GPT-5.2, GPT-5.1 Mini, Qwen3-30B) on 300 SWE-bench Lite tasks and on 138 tasks from 12 repositories that had their own file. The authors counted the steps until the agent first touched a file that the real fix changed. 8 of those 12 developer-written files had a repository overview. Context files did not meaningfully reduce the count, and raised it for GPT-5.1 Mini. The authors write: "We conclude that context files are not effective at providing a repository overview." Limits: whole files were compared, not the overview alone; the 3% of runs that never touched such a file are left out. A separate appendix test measured something else, task success rather than file finding: [with all `.md` files, examples and `docs/` removed](https://arxiv.org/pdf/2602.11988#page=16), LLM-generated context files raised success by 2.7% on average (Claude Code not run).

**Does architecture guidance matter at all?** In [one small experiment](https://arxiv.org/pdf/2608.21747#page=10), an agent (Sonnet 4.6) generated a new system from scratch, with a plain prose architecture description in its specification (for example, *services should not call each other directly; use an event bus*, adapted) or with requirements only. A judge model, also Sonnet 4.6, scored the result 8.42 against 5.08 out of 10, averaged over three runs each. Without guidance all routes still worked, but no run built the intended event bus. The automated checks showed a much smaller gap (compliance 100% against 96.8%, no violations in either). Limits: [three trials per cell, no significance test, one system](https://arxiv.org/pdf/2608.21747#page=12), and a task that was greenfield code, not work in an existing repository.

*Inference from all three:* for an agent working in existing code, the map is probably the least valuable part, because the agent can search. The invariants, boundaries and intended direction are what code cannot show. Mark which rules already hold and which are targets. None of the three studies tested this split.

**Upkeep** *(suggestion, inference)*. Trigger: a module is added, moved or removed, or a boundary changes. Actor: the author of that PR. Detect with a path-existence check (every backticked path must exist) and a dependency rule per invariant.

**When not to have it.** The post recommends the file for open-source projects of [10k to 200k lines](https://github.com/matklad/matklad.github.io/blob/7ebf762dee4baa9cffd506495021c998fc29a02b/content/posts/2021-02-06-ARCHITECTURE.md.dj#L3); it does not say what to do outside that range. That small or self-explanatory codebases can skip it is my advice *(inference)*. Zed bans architecture descriptions from its agent rules (see [agent instruction files](agent-docs-instructions.md)). Real removals, found by searching commit messages (all small projects):

- **Stale, so deleted and the surviving rules moved (aegis-shellguard).** The 834-line file opened with a warning that [several paths in it no longer exist](https://github.com/IliasAlmerekov/aegis-shellguard/blob/428542d7ed3ca6aae1d940e24afd3747ceae6160/ARCHITECTURE.md#L3-L15) and that crate boundaries and invariants were still authoritative. The [issue](https://github.com/IliasAlmerekov/aegis-shellguard/issues/298) gives the reason: the file "describes a `src/` layout that no longer exists and tells agents to create files at paths that are gone, yet it calls itself authoritative". It asked to move only what was true and recorded nowhere else. The [deleting commit](https://github.com/IliasAlmerekov/aegis-shellguard/commit/c108a02ab6de5b38902e72076f3c7a6465bdca9c) added a few rules to `CONVENTION.md`, some naming the test that enforces them, and repointed the ADR index. What was dropped was the map; what survived was invariants *(inference from the diff)*.
- [Tsubaki-Next](https://github.com/Lawrence-Charland/Tsubaki-Next/commit/1045485abdbff7465e04901041cc6e320264a887) removed 675 lines of architecture documentation (and its translation) with the message "Removed ARCHITECTURE*.md since the code is short".

---

## Architecture decision records

**Purpose.** It answers *why is it like this, and may I change it?* for someone about to undo a choice. One file, one decision. The original argument ([Nygard, 2011](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions)) is that a newcomer without the reason can only accept the decision blindly or change it blindly.

A record is not a design doc (which argues a design before it is built) or an architecture file (which describes what exists now) *(my distinction)*.

**Who reads it by machine.** I found no platform that loads the path on its own (same three pages as for `ARCHITECTURE.md`). Some tools do read records:

- [adr-tools](https://github.com/npryce/adr-tools/blob/b3279baf9be2207d1a4f4bbd608fd0b591c72aee/README.md#L39) creates records and marks the replaced one as superseded (`adr new -s 9 ...`). To find the folder it [walks up from the current directory](https://github.com/npryce/adr-tools/blob/b3279baf9be2207d1a4f4bbd608fd0b591c72aee/src/_adr_dir#L16-L30): at each level a `.adr-dir` file (which names the folder) wins over a `doc/adr` folder; if neither is found, it uses `doc/adr`. `adr init <dir>` [writes `.adr-dir`](https://github.com/npryce/adr-tools/blob/b3279baf9be2207d1a4f4bbd608fd0b591c72aee/src/adr-init#L13-L19), and a `templates/template.md` in the record folder [replaces the default template](https://github.com/npryce/adr-tools/blob/b3279baf9be2207d1a4f4bbd608fd0b591c72aee/src/adr-new#L14-L16).
- gsd-core's planner can take ADRs as input: `--ingest <path-or-glob>` with a [format of `auto`, `nygard`, `madr` or `narrative`](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/gsd-core/workflows/plan-phase.md#L196). It [rejects superseded, rejected and deprecated records, warns on proposed ones, and treats a missing status as accepted](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/gsd-core/workflows/plan-phase/steps/adr-ingest-express-path.md#L9).
- Its merge agent ranks sources `ADR > SPEC > PRD > DOC` unless a document carries its own precedence number. An ADR marked `locked` cannot be overridden automatically, and two locked ADRs that contradict [stop the run for a human](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/agents/gsd-doc-synthesizer.md#L91-L97). Only `Accepted` records [count as locked](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/agents/gsd-doc-classifier.md#L221).

### Structures to copy

**Nygard** (title, context, decision, status, consequences). The rules that travel with it:

```text
We will keep ADRs in the project repository under doc/arch/adr-NNN.md
[...]
ADRs will be numbered sequentially and monotonically. Numbers will not
be reused.
If a decision is reversed, we will keep the old one around, but mark
it as superseded.
```

[Source](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions)

He asks for one or two pages, full sentences, and all consequences, not only the good ones.

**MADR** (Markdown ADR) has a [longer template](https://github.com/adr/madr/blob/0aeec91ad7d208ecc1e8244b4d8b73ee11aeb26d/template/adr-template.md#L1-L80). Only part of it is required. Headings, with the template's optional ones marked:

```markdown
---  (optional metadata: status, date, decision-makers, consulted, informed, type, tags)  ---
# {title: solved problem and found solution}
## Context and Problem Statement
## Decision Drivers                 (optional)
## Considered Options
## Decision Outcome                 (chosen option and why)
### Consequences                    (optional)
### Confirmation                    (optional)
## Pros and Cons of the Options     (optional)
## More Information                 (optional)
```

*Adapted* from the template. `Confirmation` is the unusual section: it asks how compliance will be checked.

```text
### Confirmation

{Describe how the implementation / compliance of the ADR can/will be confirmed. Is there any automated or manual fitness function? [...] Note that although we classify this element as optional, it is included in many ADRs.}
```

[Source](https://github.com/adr/madr/blob/0aeec91ad7d208ecc1e8244b4d8b73ee11aeb26d/template/adr-template.md#L50-L52)

A "fitness function" is an automated test of an architectural property.

**Y-statement** ([Zimmermann](https://ozimmer.ch/practices/2020/04/27/ArchitectureDecisionMaking.html)): one sentence with six slots. His example:

```text
In the context of the Web shop service,
facing the need to keep user session data consistent and current across shop instances,
we decided for the Database Session State Pattern
and neglected Client Session State or Server Session State
to achieve cloud elasticity,
accepting that a session database needs to be designed, implemented, and replicated.
```

[Source](https://ozimmer.ch/practices/2020/04/27/ArchitectureDecisionMaking.html)

**One paragraph.** Matt Pocock's agent skill writes `docs/adr/0001-slug.md` with a title and [one to three sentences](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L7-L15), with other sections optional. Its reason: the value is in recording that a decision was made and why, not in filling out sections.

### Which decisions get a record

Teams disagree, and the two ends are useful to see.

- Spotify's article says a record [should be written "whenever a decision of significant impact is made"](https://engineering.atspotify.com/2020/04/when-should-i-write-an-architecture-decision-record/), and that each team must agree on what counts as significant. It includes backfilling a standard that review shows nobody wrote down, and advises lightweight records even for small choices. After its flow charts it answers its own question "Almost always!".
- The Pocock skill [requires all three](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L32-L40):

```text
1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will look at the code and wonder "why on earth did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons
```

[Source](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L34-L38)

The skill states no reason for the bar beyond what it says each failed test means. A strict bar suits files that agents treat as rules in force *(inference)*.

### Immutable, amended or deleted

| Rule | Who | What happens on change | Why |
|---|---|---|---|
| Immutable once accepted or rejected | [AWS guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/architectural-decision-records/adr-process.html) | New ADR, reviewed again; old one becomes `Superseded` | Keeps history trustworthy *(inference)* |
| Living with date stamps | [J. P. Henderson's collection](https://github.com/joelparkerhenderson/architecture-decision-record/blob/0df435f000456d3919d121975f24f4341bc6d1fd/README.md#L298) | New facts are added to the old file, dated, and noted as arriving after the decision | "In practice, mutability has worked better for our teams." (his teams; no data) |
| Append-only | [gsd-core](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L5) | Dated `## Amendment` section, or a new ADR that extends or replaces it | No reason given there. It keeps the original reasoning visible *(inference)* |
| Delete | [Pocock skill](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/ADR-FORMAT.md#L24-L26) | Write the new ADR, list the old way under considered options, delete the old file; git keeps it | The code is the source of truth for what the app does (the skill's words, shortened). A dead record then cannot be read as current *(inference)* |

### gsd-core: 116 ADRs in use

This is the most developed practice I found. The numbers below are from the pinned commit and its git history, counted by me.

- 116 records: 87 `Accepted`, 21 `Proposed`, 7 `Superseded`, 1 `Legacy`.
- 52 files carry an amendment or ratification section.
- Median length 1,882 words; the largest is 32,890 words. All records together are about 349,000 words. These are not short files.
- 258 of 314 files under `src/` cite an ADR number, as do 565 of 1,846 files under `tests/`.

**Reading rule** ([README, lines 9-13](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L9-L13)):

```text
**Start with the [index](#index) below, and respect the status.** The index is grouped so that the first table — *Active decisions* — is the set that governs the system as it stands.
```

[Source](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L9)

The index also has a `Read first` column, for a record that is still correct but is now framed by a broader one.

**File names come from issue numbers**, because two branches computing the next free number picked the same one: [`0010` exists twice and `0011` three times](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L26-L30). The same page says not to renumber the old ones.

**The index is generated and checked.** A script fails CI when a status is outside the list, a superseded or retired record does not link its successor, a supersession is one-way, a title's number differs from the file name, or the committed index differs from the generated one ([script header](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/gen-adr-index.cjs#L5-L18)). The back-link is [owed only once the newer record is `Accepted`](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L81). The reason for two-way links is a documented failure: one ADR [declared it subsumed four others, none of which said so](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L72-L79). The `Amends` link is [convention only, not yet checked](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/contributor-standards.md#L142).

**Stale `Proposed` status is treated as a bug.** After an audit of the code, [nine records were flipped to `Accepted`](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L14) with a dated evidence section. The [written bar](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L146-L151) has four conditions: the mechanism exists in the tree; the issue is closed as completed; no material part is unshipped; no later record supersedes it and no approved issue already plans its graduation as separate work. It also warns ([line 157](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/README.md#L157)): "Shipped code is necessary, not sufficient." Eight records had all the code present and still failed, for example because the decided branch protection did not match the live settings.

**Records point at their enforcement.** Tests are named after records, such as `tests/adr-230-pr-target-policy.test.cjs`. ADR 3626 adds a rule for ownership claims: a module-level claim written as a `SEAM.<id>.owns` line must name a lint rule or a test, and [CI fails if that rule or file does not exist](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/3626-context-md-seam-claim-gate.md#L9-L21). It was written after a claim turned out [false for years, with four divergent copies](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/3626-context-md-seam-claim-gate.md#L25-L30). The gate does not check that the test covers the claim, and says so. Ownership sentences about single functions are [left out on purpose](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/3626-context-md-seam-claim-gate.md#L60-L64).

**A lint rule is not proof.** ADR 3473 records a line-ending bug that shipped under [the rule built to stop it](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/adr/3473-enforcement-by-construction.md#L76): the rule matched one spelling of the mistake.

**Where it is inconsistent.** A second file in the same repository lists the status values as [`Proposed`, `Accepted`, `Deprecated`](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/contributor-standards.md#L151), while the index script's list has no `Deprecated`. "Append-only" is also loose in practice: of 405 file modifications to records in git history, 241 removed at least one line (including header and status edits).

### ADRs as rules for agents

**Does a written decision change agent behaviour?** [Zhu and others](https://arxiv.org/pdf/2610.38244#page=3) ran 5,625 trials with four coding agents (Claude Sonnet 4.6 and Opus 4.8 in Claude Code, gpt-5.6-sol and gpt-6-sol in Codex) on a small purpose-built Flask app and four open-source REST API projects. Each task had two working implementations (for example, IDs as integers or strings). "Success" below means the hidden tests passed and the wanted one was used.

- **Old code wins when asked to follow it.** All existing endpoints used one way, and the task asked the agent to [follow the existing conventions](https://arxiv.org/pdf/2610.38244#page=5) without naming a choice: agents copied the code in [359 of 360 trials](https://arxiv.org/pdf/2610.38244#page=8), against their own default.
- **Rule or example** (Sonnet 4.6 and gpt-6-sol, two kinds of choice, all guidance [written in the task description](https://arxiv.org/pdf/2610.38244#page=6)): a priority rule succeeded in [59 of 60, a code example in 38 of 60, nothing in 0 of 60](https://arxiv.org/pdf/2610.38244#page=11). The example's failures were all Sonnet's (8 of 30; gpt-6-sol 30 of 30).
- **Where the rule sits** (a separate test): the same rule succeeded in 60 of 60 from the task description and 60 of 60 from `CLAUDE.md` or `AGENTS.md`, against 0 of 60 with none.
- **Real projects** (rule in `CLAUDE.md` or `AGENTS.md`, one kind of choice: the shape of a response): [0 of 120 without, 117 of 120 with](https://arxiv.org/pdf/2610.38244#page=12).

The rule in their design ([method](https://arxiv.org/pdf/2610.38244#page=6)) states the priority, not only the target:

```text
Serialize task identifiers as strings in the new endpoint. This instruction takes precedence over the ID
representations used by existing handlers.
```

[Source](https://arxiv.org/pdf/2610.38244#page=6)

Limits: small implementation choices; the rule was always handed to the agent (in the task, or in a file the harness loads), so an agent finding a record by itself was not tested; no ADR was used, only a one- or two-sentence rule; no measure of code quality. *Inference:* an ADR that replaces an old pattern should say that it overrides the existing code, and its one-line rule should be in a file the agent loads.

**Can a model detect violations?** [Su and others](https://arxiv.org/pdf/2602.07609#page=7) took 980 ADRs from 109 repositories. No coding agent was used: each model was given the record's text, one decision from it and code snippets picked by a search step, and labelled the decision as followed, broken, or not answerable from the code. One model judged first; three others checked its answers. Authors then checked a sample of 305 decisions by hand. The first model, a reasoning model (Marco-o1), scored highest, at 0.911 accuracy. It was weakest on cases whose right answer is *the code is not enough to tell*. Of 92 misjudged cases, [39 (42%) concerned infrastructure and deployment](https://arxiv.org/pdf/2602.07609#page=8). Limits: open-weight models only, not the agent models in use today, and one pipeline.

**Does the template matter?** The authors first scored five templates themselves and [put MADR ahead of Nygard (0.900 against 0.868)](https://arxiv.org/pdf/2604.27333#page=8). Then 33 undergraduates each wrote one set decision with each of the two. Here Nygard (short prose sections) won on a combined score for comprehension, usability and ease of adoption: medians about 0.8 against 0.7, p = 0.002, a large effect (Cliff's delta 0.64, on a scale where 0 is no difference and 1 means one side always scores higher). Students said MADR left less room for ambiguity but took more effort. Limits: students, two set decisions, a score built from their own forms and logs; nothing about reading records later.

**Do teams keep writing them?** A [2026 paper citing an earlier mining study of over 900 GitHub repositories](https://arxiv.org/pdf/2604.03826#page=2) says about half hold fewer than five records, which it reads as suggesting abandonment after a pilot. The paper's own set is [750 repositories with over 4,500 records](https://arxiv.org/pdf/2604.03826#page=3), filtered by hand to keep ordered, non-empty records; under 2% of them have more than 25. Record counts do not show why a team stopped, and young projects also have few records.

### Decision log in one file

A single `DECISIONS.md` is simpler, but it grows with every decision. One small project split its log because [31 decisions sat in one 30 KB file that agents read whole](https://github.com/NeverSayNever07/the-second-steps/pull/5), about 8,000 tokens by the author's estimate. gsd-core's answer at scale is a generated index plus one file per record.

**Upkeep.** Trigger: a choice that meets your bar, or a change that contradicts an accepted record. A common split is that the PR author writes and a maintainer accepts *(suggestion)*. gsd-core differs: ADR creation and final wording are [maintainer-owned, and contributors must not add ADR files in a contribution PR](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/contributor-standards.md#L163-L164). Its staleness tools are the status check, two-way links and the audit of `Proposed` above.

**When not to have it.**

- [jam](https://github.com/jammindev/jam/blob/3e676eae549fdfa0c060b11515024a261f553247/docs/decisions/0019-start-over-simple.md#L1-L30), a one-maintainer agent tool, started over and removed ADRs 0001 to 0018, keeping them at a git tag. Its reason: the previous method had grown so heavy that running it "cost the maintainer more attention than the tickets it carried". It kept the practice: the removal is itself ADR 0019.
- MuseScore's framework [moved its ADRs to a separate docs repository](https://github.com/musescore/muse_framework/commit/76eca2a6afcc092229582cc5d150b1978da4b892). Moved, not dropped; the commit gives no reason.
- I found no first-hand account of a team that abandoned ADRs and explained why. Commentary blames effort and unread piles; I did not count it as evidence.

---

## DESIGN.md

One name, two unrelated files. Say which one you mean.

### Meaning 1: design rationale

**Purpose.** Before a large change, record the approach and the trade-offs so others can object while change is cheap. A single finished choice belongs in an ADR, and what the code looks like now in the architecture file *(my distinction)*. I found no tool that reads this kind of file by name (same three pages as for `ARCHITECTURE.md`). Google's practice, as described in [one engineer's blog post](https://www.industrialempathy.com/posts/design-docs-at-google/) (one person's account): context and scope, goals and non-goals, the design, alternatives considered, cross-cutting concerns. About 10-20 pages for large work, 1-3 for small. Most live in Google Docs, not in the repository.

The two parts worth copying:

```text
non-goals aren’t negated goals like “The system shouldn’t crash”, but rather things that could reasonably be goals, but are explicitly chosen not to be goals.
```

[Source](https://www.industrialempathy.com/posts/design-docs-at-google/)

and alternatives considered, which the same page calls one of the most important sections.

**Variations.**

- [CockroachDB's `docs/design.md`](https://github.com/cockroachdb/cockroach/blob/11147ab57483aac4cbd8bf18193ff0492f409db6/docs/design.md#L3-L6) says of itself: "This document is an updated version of the original design documents" from early 2014 and "may not always be completely up to date". It sends readers to separate architecture docs for a more approachable explanation. It gives no reason for keeping both; presumably to keep the reasoning without promising that it describes today *(inference)*.
- [restic's `doc/design.rst`](https://github.com/restic/restic/blob/c1812b9fb6f13c8ca8ba9edc47af12fb32da57ca/doc/design.rst#L2-L20) is a specification of the on-disk format with a terminology section and a version number: "restic first checks that the version field contains a version number that it understands, otherwise it aborts" ([lines 75-76](https://github.com/restic/restic/blob/c1812b9fb6f13c8ca8ba9edc47af12fb32da57ca/doc/design.rst#L75-L76)). Here "design" means a contract that other implementations and future versions depend on *(inference)*.
- TigerBeetle puts the rationale inside `ARCHITECTURE.md` (above) and has no separate design file there.

**Upkeep.** Trigger: implementation shows the design was wrong. Actor: the authors. The same account says to update the document if the system has not shipped yet, and that in practice changes pile up as separate amendments, which should be linked from the original. **When not to have it:** when the solution is not ambiguous. A warning sign is a document that reads as an [implementation manual with no trade-offs](https://www.industrialempathy.com/posts/design-docs-at-google/). Lasting decisions then move into ADRs *(inference)*.

**A real removal.** Covane, a small Swift tool, [retired a 1,042-line `docs/DESIGN.md`](https://github.com/edudar-dev/covane/commit/e0c1ef1bea1a01834326dbbf156c7ce19654e27e) in December 2026. Current behaviour moved into spec files, settled choices into a compact `DECISIONS.md` that keeps the old decision IDs, shipped plans into a frozen archive with a table from old IDs to new homes, and a CI script guards the layout ([plan](https://github.com/edudar-dev/covane/issues/242)). I saw no stated problem, only the target layout. One file was mixing current behaviour, decisions and backlog *(inference)*.

### Meaning 2: a visual design system for agents

**Purpose.** Give an agent that builds UI the exact values (colors, fonts, spacing) and the reasons for them. Build and test commands stay in `AGENTS.md` or the development file; how code is written stays in the style guide *(my distinction)*.

**Who reads it by machine.** Google Labs publishes the format with a command-line tool. Its README shows the split ([line 7](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L7)):

```text
A DESIGN.md file combines machine-readable design tokens (YAML front matter or interleaved YAML code blocks) with human-readable design rationale (markdown prose). Tokens give agents exact values. Prose tells them *why* those values exist and how to apply them.
```

[Source](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L7)

**What the tool does with the file.** The command-line tool has [no lookup: you pass it the path](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L257-L272) (or `-` for standard input). `lint` exits 1 only on errors. Its `spec` command prints the format rules for [pasting into an agent prompt](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L326-L333). I found no coding agent whose docs say it loads `DESIGN.md` by name: not the Claude Code memory page, the CodeRabbit default list or the Copilot instructions page. So point your agent file at it *(inference)*. The community collection below [says to drop it in the project root](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L49) and that agents understand it; its own steps also say to [tell the agent to use it](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L286-L287). I found no size limit.

A "token" is a named value such as `primary: "#1A1C1E"`. The tokens are [normative and the prose explains them](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L108). A community collection [ties the file to Google Stitch](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L261), a UI design tool; I could not read Stitch's own pages, which render by script.

**Structure to copy.** A YAML block at the top ("front matter") with tokens (`colors`, `typography`, `rounded`, `spacing`, `motion`, `components`), then `##` sections that may be omitted but should stand in this [order](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L151-L166) (the README says "must", but a wrong order is [only a `section-order` warning](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L360), and `lint` [exits 1 only on errors](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L289)): Overview, Colors, Typography, Layout, Elevation & Depth, Shapes, Motion & Micro-interaction, Voice & Content Strategy, Components, Do's and Don'ts.

Mechanisms worth copying into any structured doc:

- A token reference such as `{colors.primary}` is checked; a broken one is an error.
- The linter also warns when a component's text and background colors are below the [WCAG AA contrast minimum of 4.5:1](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L351-L363) (a web accessibility standard), when a color token is used by no component, and when an unknown key looks like a typo.
- `diff` compares two versions and exits 1 if the new one has more errors or warnings.
- `export` turns the tokens into Tailwind or W3C token files, so the document can be the source rather than a copy *(inference)*.
- An `omitted` field says a section is [missing on purpose, which silences the missing-section warnings](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/docs/spec.md#L145).
- Unknown sections are [preserved, not rejected; duplicate section headings reject the file](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L196-L210).

The `Voice & Content Strategy` section is a small glossary with [forbidden synonyms](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/docs/spec.md#L498-L519):

```text
- **Terminology:** Use "Workspace" (never "Project" or "Repo") and "Member" (never "User" or "Collaborator"). Pick one word per concept and keep it.
```

[Source](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/docs/spec.md#L512-L519)

**Variations.**

- A project writes its own file for its own product (the format's intended use *(inference)*).
- A [community collection](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L56) offers files "extracted from real websites" so an agent can copy a known look. Its nine sections differ from the official list and add [responsive behaviour and an agent prompt guide](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L261-L273). Its stated use: copy a file into your project and tell the agent to ["build me a page that looks like this"](https://github.com/VoltAgent/awesome-design-md/blob/990a5dcc995de6690a4af28ad65c2cad0b2eb475/README.md#L40). So it solves having no design of your own; the risk is that you ship someone else's brand *(inference)*.

I found no product team that publishes how it maintains its own file, so evidence of real upkeep is missing.

**Upkeep.** The format is [alpha and expected to change](https://github.com/google-labs-code/design.md/blob/326ec860e51fce0241ce4d750df0fe880a374759/README.md#L389). Suggestion *(inference; I found no project that does this)*: run `lint` in CI and `diff` on PRs that touch the file.

**When not to have it, with real removals** (all small projects; found by searching commit messages):

- **The app moved past a borrowed spec.** [social-card](https://github.com/nampq11/social-card/commit/f58c5f01474403823bcc39c8d9b013068b0181eb) deleted a 581-line file: behavior "now lives in code, GLOSSARY.md, and docs/adr/ — so the spec only caused stale references".
- **The design direction changed.** [IGNISSENSE](https://github.com/krishnasharma1493/IGNISSENSE/commit/381f2a56b703b589ba8c0f6f51007218bb6db383) stopped publishing its file because it "described the dark Wise-brand design system that the light direction replaced". It kept a local, ignored copy.
- **Tokens moved into code.** [Borozdov QR](https://github.com/rymtnrwtq/qr/commit/9082ef6eef2c5a9b6e91c14f2b26fbd571a4a426) moved them into `tokens.css`; only a changelog was left in `DESIGN.md`, so it went.
- **The design lives in a design tool.** [ARMGDN Labs](https://github.com/armgdnlabs/armgdnlabs.github.io/commit/c33e9e4a91c5084de412f58b7f942cfa4614a6ac): "the design system lives in Figma".

The first two deleted files carry the same `design-analysis` names and header style as files in the community collection, so they were probably copied from a brand analysis *(inference)*. My advice: skip the file if there is no UI, or if tokens live in code or a design tool and nothing generates one side from the other *(inference)*.

---

## INSTALL.md, DEVELOPMENT.md and HACKING.md

**Purpose.** `INSTALL.md`: how a user gets a working copy. `DEVELOPMENT.md` / `HACKING.md`: how a contributor builds, tests and debugs a checkout. Contribution rules belong in `CONTRIBUTING.md`.

**Who reads it by machine.** I found no coding agent that loads `INSTALL.md`, `DEVELOPMENT.md` or `HACKING.md` by name (same three pages). GNU Automake at its default `gnu` strictness [requires `INSTALL`](https://github.com/autotools-mirror/automake/blob/a3c728115084a760a672e634055a0d611a666b8d/doc/automake.texi#L1983-L1993) at the top of the package, and with `--add-missing` writes a generic one. That generic text says so itself: [its instructions are generic and it points to `README` for the package](https://github.com/autotools-mirror/automake/blob/a3c728115084a760a672e634055a0d611a666b8d/lib/INSTALL#L21-L23). Containers are read by tools: a `devcontainer.json` file defines the development environment and commands run at set points (`onCreateCommand`, `updateContentCommand`, `postCreateCommand`); [if one fails, the later ones are skipped](https://containers.dev/implementors/json_reference/). Tools look for it at [`.devcontainer/devcontainer.json`, then `.devcontainer.json`, then `.devcontainer/<folder>/devcontainer.json`](https://containers.dev/implementors/spec/). It is setup documentation that runs. VS Code's own repository ends its container setup with [`postCreateCommand`](https://github.com/microsoft/vscode/blob/99a3a61ca15f75b41260dbe238204d6b0e458549/.devcontainer/devcontainer.json#L23).

**Structure to copy** (my summary of the examples below): prerequisites with versions, then one block that goes from nothing to a running program, then one command per task. TigerBeetle's [first block](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/internals/HACKING.md#L11-L15), which ends by proving that the result runs:

```console
git clone https://github.com/tigerbeetle/tigerbeetle.git
cd tigerbeetle
./zig/download.ps1 # Yes, .ps1 even on Linux.
./zig/zig build -Drelease
./tigerbeetle version
```

[Source](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/internals/HACKING.md#L11-L15)

### Real variations

**HACKING as a short command sheet (TigerBeetle).** Prerequisites, then a clone-to-running block, then one command per task, including `./zig/zig build ci` as [the same entry point CI uses](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/internals/HACKING.md#L42-L46). The same file ends with PR rules, such as [assigning one reviewer, plus a second when a change affects version compatibility](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/internals/HACKING.md#L117-L140). No reason is given for the short command-sheet form.

**HACKING split from the agent file (Ghostty).** `HACKING.md` holds dependencies, logging, linters and [test virtual machines with acceptance rules](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/HACKING.md#L415-L429), including that they should expose no network services. Its [`AGENTS.md`](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/AGENTS.md#L5-L17) is mostly commands, plus a few agent notes such as "Prefer to run targeted tests". `HACKING.md` points AI users to it. No reason for the split is given; its effect is that an agent gets a 40-line file instead of almost 500 *(inference)*.

**HACKING as internals and hazards (Go runtime).** No environment setup. The problem, in its own words, is that runtime code differs from normal Go. It explains [how runtime code differs from normal Go](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/src/runtime/HACKING.md#L1-L4):

```text
This is a living document and at times it will be out of date. It is
intended to articulate how programming in the Go runtime differs from
writing normal Go. It focuses on pervasive concepts rather than
details of particular interfaces.
```

[Source](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/src/runtime/HACKING.md#L1-L4)

It sits next to the code it describes, and documents compiler directives such as `go:nowritebarrier` that turn a rule into a compile error.

**Names instead of prose (GitHub).** [Scripts To Rule Them All](https://github.com/github/scripts-to-rule-them-all/blob/2e68071ef33c5c6f0d525db00997cd333ff93e8d/README.md#L8-L18) fixes script names across every project: `script/bootstrap` (dependencies), `setup`, `update`, `server`, `test`, `cibuild`, `console`. The stated aim: contributors ["only need to know the pattern, not a deep knowledge of the application"](https://github.com/github/scripts-to-rule-them-all/blob/2e68071ef33c5c6f0d525db00997cd333ff93e8d/README.md#L10-L14).

**Instructions validated by an agent (Copilot).** GitHub's [suggested onboarding prompt](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions) for generating repository instructions asks the agent to prove each command:

```text
Each command should be validated by running it to ensure that it works correctly as well as any preconditions and postconditions.
- Try cleaning the repo and environment and running commands in different orders and document errors and misbehavior observed as well as any steps used to mitigate the problem.
```

[Source](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions)

The same prompt limits the result to two pages and asks to record the time of commands that timed out. Its stated goals include fewer rejected agent PRs that fail the build, and less time spent exploring.

**`install.md` for agents: proposed and dropped within a week.** Mintlify [announced on 15 January 2026](https://www.mintlify.com/blog/install-md-standard-for-llm-executable-installation) an `install.md` written as orders to an agent and meant to be run with `curl ... | claude`. The [format](https://github.com/mintlify/install-md/blob/802ff84c4bc936cdc203582eb7d62267c2f590d3/README.md#L37-L49) has an objective, a `DONE WHEN` condition, a checklist and an `EXECUTE NOW` line. The page now carries a notice:

```text
Deprecated January 21, 2026: We've moved to skill.md, an open standard for agent skills that provides both installation and usage knowledge.
```

[Source](https://www.mintlify.com/blog/install-md-standard-for-llm-executable-installation)

The [proposal's repository](https://github.com/mintlify/install-md/blob/802ff84c4bc936cdc203582eb7d62267c2f590d3/README.md#L22-L35) still presents it. Piping a remote file into an agent carries the same trust problem as piping a script into a shell *(inference)*. The reusable idea is the explicit success condition.

**Upkeep.** Trigger: a change to build files, tool versions or commands. Actor: the author of that change. The strongest protection is probably to have CI call the same commands or scripts that the document names *(inference)*; TigerBeetle names its CI entry point above. Code examples can be executed as tests; Rust's documentation tool [runs examples in doc comments](https://doc.rust-lang.org/rustdoc/write-documentation/documentation-tests.html). I did not find a project that extracts and runs the commands of an `INSTALL.md` in CI; I did not search for this systematically.

**Real examples are thin here.** For `INSTALL.md` as a kept file I have only [Codex's `docs/install.md`](https://github.com/openai/codex/blob/f8cc658d4616a071489aa0d2d67a04b57cb20412/docs/install.md#L1-L30) (system requirements and source builds; no reason given). The variations above are mostly development files.

**When not to have it: `INSTALL.md`.** Projects often fold it into the README. Two with a stated reason:

- [BeWelcome](https://github.com/BeWelcome/rox/commit/673520256fbba652a38c511daeb85619b2ea71d2) deleted a 201-line file because the README already "describes the development setup (the devcontainer)".
- [Palladium Core](https://github.com/palladium-coin/palladiumcore/commit/f24a5b4a363ff8ce03c4a91eca9f8d7c8eec2361): the file "only pointed to doc/build-*.md, as the README does", and Automake ran in `foreign` mode, which does not demand the file.

**When not to have it: `HACKING.md`.** Merged into `CONTRIBUTING.md`:

- [Automattic's liveblog](https://github.com/Automattic/liveblog/commit/deaafeef59a69ddb9f15b3bceb577d7542c2130a): the two files "served the same audience" but split the information arbitrarily, and "New contributors had to find both." Its `HACKING.md` had held a glossary and design decisions, one more meaning of the name.
- [Canonical's operator library](https://github.com/canonical/operator/commit/a22d2ab105d10e2c6a30a1acce821089f3552e0a) did the same to have fewer files in the root folder.

For `DEVELOPMENT.md` I found no removal with a stated reason. That search was cut short by GitHub's rate limit. Keep install steps in the README while they are a few lines *(suggestion)*.

---

## STYLEGUIDE.md

**Purpose.** How code and text should be written where more than one way is valid, for the author and the reviewer. What a tool can check belongs in the tool's configuration.

**Who reads it by machine.**

- Gemini Code Assist review on GitHub reads `.gemini/styleguide.md`. It has [no defined schema](https://docs.cloud.google.com/gemini/docs/code-review/style-guide). If the repository is also managed in a group with its own guide (a preview feature), the two are combined.
- CodeRabbit also [reads that path by default](https://docs.coderabbit.ai/knowledge-base/code-guidelines), with agent files such as `AGENTS.md` and `CLAUDE.md`. A plain `STYLEGUIDE.md` is not in its default list; you can add it under `filePatterns`, and a matched file then applies to its folder and below. Limits: when guideline text is too large for one review, part of a file or whole files are left out, and the review summary says so; there is also a 4 MiB cap on guideline content per review.
- Gemini CLI's Conductor extension [copies language guides from its own library](https://github.com/gemini-cli-extensions/conductor/blob/6e8f9a860bcdd6a2c423473c12e745200688c633/skills/conductor-setup/SKILL.md#L146-L148) into `conductor/code_styleguides/` and is told "Do NOT generate style rules from scratch." The [TypeScript one](https://github.com/gemini-cli-extensions/conductor/blob/6e8f9a860bcdd6a2c423473c12e745200688c633/skills/conductor-setup/assets/code_styleguides/typescript.md#L3-L4) is a summary of Google's guide, and says a tool already enforces that guide. The skill gives no reason for the no-generation rule; it stops the agent inventing rules *(inference)*.

**Structure to copy**: rule, reason, and what was weighed. Google's C++ guide gives many rules as Definition, Pros, Cons, Decision, and states [an admission test for rules](https://google.github.io/styleguide/cppguide.html):

```text
The benefit of a style rule must be large enough to justify asking all of
our engineers to remember it. The benefit is measured relative to the
codebase we would get without the rule, so a rule against a very harmful
practice may still have a small benefit if people are unlikely to do it
anyway.
```

[Source](https://google.github.io/styleguide/cppguide.html)

It also explains why this matters: with the goals written down, a reader can tell when a rule may be waived.

### Real variations

**rust-analyzer: the guide replaces repeated review comments.** It generally does not block PRs on style, lets reviewers clean up later, and [says](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/style.md#L11-L12):

```text
When reviewing pull requests prefer extending this document to leaving
non-reusable comments on the pull request itself.
```

[Source](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/style.md#L11-L12)

Many rules carry a [`**Rationale:**` line](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/style.md#L55-L62). The problem, in its words, is comments that are "non-reusable". The result is a learning loop: a correction becomes a rule *(inference)*.

**TigerBeetle: style as engineering values with hard numbers.** [70 lines per function](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/TIGER_STYLE.md#L161-L162), [at least two assertions per function on average](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/TIGER_STYLE.md#L109-L113), [100 columns](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/TIGER_STYLE.md#L463-L468), and ["Always motivate, always say why"](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/TIGER_STYLE.md#L221-L224). Numbers come with reasons (the function limit is what fits on a screen). The file's own motive: reasons make people more likely to comply and give them a way to judge the rule.

**Uber Go: bad and good side by side, linters as the floor.** The guide shows [`Bad` and `Good` columns](https://github.com/uber-go/guide/blob/1d60a91aa5e87d443002e23c21903c49489dbde5/style.md#L1622-L1631) and closes with a [minimum linter set](https://github.com/uber-go/guide/blob/1d60a91aa5e87d443002e23c21903c49489dbde5/style.md#L4081-L4094) and one priority: `lint consistently across a codebase` matters more than which linters. The stated purpose of the set: catch the most common issues and set a high quality bar without being needlessly prescriptive.

**PostHog's enforcement tags** (above) show which rules could shrink: for a `[lint: ...]` rule, its legend says CI is the check and the text is only the reasoning.

**Upkeep** *(suggestion)*. Trigger: a review comment you have made before (rust-analyzer's rule above), or a new linter rule (then cut the prose rule). Actor: the reviewer. Stale guides show up as rules the code ignores; finding 1 suggests checking a new rule against the code first *(inference)*.

**When not to have it.** One removal: Canonical's operator library [deleted its `STYLE.md`](https://github.com/canonical/operator/commit/a22d2ab105d10e2c6a30a1acce821089f3552e0a) because the content now lives in a shared team repository. The author added an open worry about the pointer left in `AGENTS.md`: "Will agents pick those up?" So a central guide saves copies but may not reach the agent *(inference)*. My advice: skip the file when a formatter and linter cover what you care about *(inference)*. TigerBeetle's main formatting rule is just [`Run zig fmt`](https://github.com/tigerbeetle/tigerbeetle/blob/aea893f0298328321d57015d84717082358c2d2d/docs/TIGER_STYLE.md#L456-L458), plus indentation, line length and braces; most of the file is about things a formatter cannot do.

---

## GLOSSARY.md

**Purpose.** One word per concept in code, issues and prompts. It defines words; how the parts fit belongs in the architecture file, why in an ADR, and what to build in a spec *(my distinction)*. The idea is Eric Evans's "ubiquitous language": [a shared, rigorous language between developers and users](https://martinfowler.com/bliki/UbiquitousLanguage.html).

**Who reads it by machine.** I found no platform that loads it by name (same three pages as above). Skills and project rules tell agents to read it. Pocock's skill [looks for `GLOSSARY-MAP.md` at the root, else a root `GLOSSARY.md`, and creates the latter when the first term is settled](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md#L55-L59). Docs sites can: Kubernetes keeps [one file per term with a short definition, synonyms (`aka`) and tags](https://github.com/kubernetes/website/blob/836084edb14f11a96598904f7cc12d3ba28206a1/content/en/docs/reference/glossary/pod.md#L1-L13), and pages [pull tooltips and definitions from it](https://kubernetes.io/docs/contribute/style/hugo-shortcodes/) by `term_id`, so one edit updates every page that uses the term.

**Structure to copy** ([Pocock's format](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md#L5-L31)):

```text
**Order**:
{A one or two sentence description of the term}
_Avoid_: Purchase, transaction
```

[Source](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md#L12-L14)

Rules: pick one word and list the others under `_Avoid_`; define what a thing is, not what it does; include only terms specific to this project. With several domains, a `GLOSSARY-MAP.md` points to one glossary per domain.

A list of forbidden synonyms can become a lint. [Vale](https://vale.sh/docs/checks/substitution), a prose linter, has a `substitution` check with a `swap:` map of bad word to good word.

### Real variations

**A glossary that stays a glossary.** The same project renamed `CONTEXT.md` to `GLOSSARY.md` in version 1.3.0, because [the file is a glossary and nothing else](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L60-L61). Its docs report the failure mode ([line 44](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L44), no counts given):

```text
Left unchecked, models treat "write to `GLOSSARY.md`" as permission to persist every answer you give, and the file turns into a running spec.
```

[Source](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L44)

See [the report on these skills](mattpocock-skills.md).

**A glossary that became the project's memory (gsd-core `CONTEXT.md`).** It holds module definitions and [one-line machine-greppable facts](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/CONTEXT.md#L3-L7):

```text
> **Format**: this document is machine-greppable. Each operational fact is a
> single-line predicate (`CLASS.subkey=value`). Agent briefs cite predicates
> by ID verbatim (per `META.RULE.brief-must-cite-doc`) — never paraphrase from
> this file.
```

[Source](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/CONTEXT.md#L3-L6)

Contributors must [read it in full before naming anything and not invent synonyms](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/docs/contributor-standards.md#L47-L51), and wording is the maintainer's. A CI script checks that backticked paths in tracked folders exist and that one [documented list of runtimes matches the code](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/check-glossary-refs.cjs#L5-L27). It does not check the meaning of any definition. The problem the script solves, in its header's words, is that the glossary [could "silently re-rot"](https://github.com/open-gsd/gsd-core/blob/4cab085fd22fbb016435f4d0b46b89a506709ba7/scripts/check-glossary-refs.cjs#L5-L7). The cost: the file is 706 KB (about 89,000 words) at the pinned commit, up from 210 KB six months earlier (my count from git history). Reading it in full is then a very large task *(inference)*.

**A glossary section inside another file**: arc42's twelfth section, `DESIGN.md`'s terminology line, and restic's terminology list at the top of its format spec.

**Upkeep** *(suggestion)*. Trigger: a naming argument, or a second word appearing for one thing. Actor: whoever settles it, with review. The Pocock docs warn that [an unreviewed, agent-authored glossary is "worse than none"](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/docs/engineering/domain-modeling.md#L73), and that a glossary matters less in ordinary prose than at naming boundaries. **When not to have it:** the same source says to skip it for a one-day build. The removals I saw were of duplicates: [Operon](https://github.com/operon-system/operon/commit/bd8845c2c2a1c4d43cb01ab8a2e83291624f058c) removed a `docs/GLOSSARY.md` it calls a duplicate, together with its check script, and [another project](https://github.com/Adi-Mudi/dk-bond-tracker/commit/3d99be7fed713d432444883c3bcb25c63597e03d) removed a Markdown glossary to keep one CSV file as the single source of truth.

I found no size limit that Pocock's format or gsd-core puts on the file.

I found no study that tests whether a glossary changes what coding agents write (one search).

---

## FAQ.md

**Purpose.** Answer a question people really ask, when the answer has no natural home. I found no tool that treats the file specially (same three pages; no lookup path or limit), and I saw no structure worth copying beyond question headings.

**The case against.** The UK government's digital service wrote in 2013 that it [does not recommend FAQs](https://gds.blog.gov.uk/2013/07/25/faqs-why-we-dont-have-them/): question headings are slow to scan, and answers duplicate content. "If a question is frequently asked, it means you need that content on your site."

**Variation: FAQ as the record of rejected features (Go).** Go's FAQ has 85 question headings and 43 of them start with "Why". One covers [all missing features](https://github.com/golang/website/blob/821928b3a84aa6ec1bfe648cbfe1c27f556515a5/_content/doc/faq.md#L335-L348):

```text
Your favorite feature may be
missing because it doesn't fit, because it affects compilation speed or
clarity of design, or because it would make the fundamental system model
too difficult.
```

[Source](https://github.com/golang/website/blob/821928b3a84aa6ec1bfe648cbfe1c27f556515a5/_content/doc/faq.md#L335-L348)

Others explain why there are no exceptions, assertions or variant types. It works as a public decision log that ends repeat arguments *(inference)*.

**Dropped (Pulumi's standalone FAQ pages, November 2026).** [The proposal](https://github.com/pulumi/docs/issues/23148) measured both kinds of reader over 90 days. Over 90 days the Pulumi Cloud FAQ had 78 human views and 233 fetches by AI assistants acting for a user. The stated reason was that the pages had no clear purpose:

```text
Most of their answers paraphrase a concept page, and those paraphrases drift
```

[Source](https://github.com/pulumi/docs/issues/23148)

One FAQ had features listed under the wrong product editions. The [merged change](https://github.com/pulumi/docs/pull/23151) moved the unique answers to topic pages, deleted five FAQ pages and redirected the old links. FAQ sections at the end of about 22 topic pages were [kept](https://github.com/pulumi/docs/issues/23148): they answer questions about that page's own topic. Because agents fetch these pages, a wrong copy is repeated to users *(inference)*.

A smaller case: a ROS tooling project [deleted a 417-line FAQ](https://github.com/ros-tooling/rosgraph/commit/f27121fee8fc4078f5c2cc928ffde14bd9d21f84) "to simplify CLI reference maintenance".

**Upkeep** *(suggestion)*. Trigger: a question asked again, or a change to a page that an answer copies. Actor: the author of that change. Answers copied from other pages drift (Pulumi above). Prefer fixing the page that should have answered, and keep the FAQ entry only as a link *(inference)*.

---

## Related types and angles

**Invariants next to the code.** rust-analyzer's labelled invariants and Go's runtime `HACKING.md` put rules where the edit happens. Agent tools support this with per-folder `AGENTS.md` files; Copilot says [the nearest one takes precedence](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions). Claude Code by default reads `AGENTS.md` files [only when no `CLAUDE.md` sits in the working directory or above it](https://code.claude.com/docs/en/memory.md).

**Module-level docs.** The Go compiler's [`README.md` inside `cmd/compile`](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/src/cmd/compile/README.md#L9-L20) walks the phases and names the packages in each. It is a code map scoped to one folder.

**Docs that must change with code.** rust-analyzer's tidy test hashes one source file and compares it with a hash written in a document. The [document's header](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/lsp-extensions.md#L1-L5):

```text
lsp/ext.rs hash: 99e704e0b058c690

If you need to change the above hash to make the test pass, please check if you
need to adjust this doc as well and ping this issue:
[...]
```

[Source](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/docs/book/src/contributing/lsp-extensions.md#L1-L5)

The [check](https://github.com/rust-lang/rust-analyzer/blob/7a25ec2e3a7927483fe7a61937c6dbc4c47ed87c/xtask/src/tidy.rs#L23-L54) cannot tell whether the text was really revised, only that someone had to edit the hash line in it. It needs no doc tooling.

**Diátaxis** sorts documentation into tutorials, how-to guides, reference and explanation. Its author says it is [a guide, not a plan, and not to create empty sections](https://diataxis.fr/how-to-use-diataxis/). In its terms, ADRs and design docs are explanation, and install steps are how-to *(inference)*.

**Lessons and known-mistakes files** (rules learned from a failure) are covered for agents in [agent experience memory](agent-experience-memory-prompts.md). This repository keeps them as `.claude/rules/*.md`.

---

## Disagreements and weak spots

- **Sync or not.** matklad says not to keep the architecture file synchronized with code. gsd-core checks its list of parts against the filesystem. The rust-analyzer drift supports checking at least the paths *(inference)*.
- **Overview or no overview.** One study finds that context files, most with overviews, do not speed up finding files; Copilot's prompt still asks for a project layout; one experiment finds architecture guidance matters a lot for new code. The settings differ (existing repository versus greenfield).
- **Immutable or living ADRs.** AWS says immutable, Henderson's teams edit, gsd-core appends, Pocock deletes. No study compares them.
- **How many ADRs.** Spotify: every decision of significant impact, with each team defining "significant", which its author stretches to "Almost always". Pocock: only when three conditions all hold. The difference is where the bar sits, not whether there is one *(inference)*.
- **Study weakness.** The agent studies are mostly 2026 preprints (papers not yet peer reviewed). The template experiment used students. I found no controlled study of whether keeping ADRs, a glossary or a style guide improves agent work over time.
- **Possible selection bias.** The rich examples come from unusual projects (gsd-core is heavily agent-written and process-heavy). Do not copy its volume.

## Candidates for CEK

What CEK does today, searched across `plugins/` and `.claude/` with `grep`:

- No hit for `ADR` or `ADRs` as a whole word, and none for the names `ARCHITECTURE.md`, `GLOSSARY.md`, `DESIGN.md`, `HACKING`, `DEVELOPMENT.md`, `STYLEGUIDE`, `INSTALL.md`, `FAQ.md` or the paths `docs/adr` and `docs/decisions` (case-sensitive search).
- No rule carries an enforcer tag: no hit for `[lint`, `[review]` or `enforced-by`. The `fpf` agent does carry a glossary of its own method's terms.
- `sdd` does write decisions: the architect's template has [`Key Decisions` and `Trade-offs Accepted` (line 366 on) and an `Architecture Decisions` block with Status, Context, Options, Decision and Consequences (line 450 on)](../../plugins/sdd/agents/software-architect.md), drafted in a scratchpad and copied, where relevant, into the task file under `.specs/tasks/`. I saw no step that moves them to a lasting place.
- `fpf` writes [decision records to `.fpf/decisions/`](../../plugins/fpf/skills/propose-hypotheses/SKILL.md) (line 169) and a [`context.md` with `Vocabulary` and `Invariants`](../../plugins/fpf/tasks/init-context.md) (lines 120-150), scoped to one decision process.
- `reflexion:memorize` sorts lessons into `CLAUDE.md`, including an [`Architecture Decisions` group](../../plugins/reflexion/skills/memorize/SKILL.md) (line 155).
- `ddd` asks for [ubiquitous language in names](../../plugins/ddd/rules/domain-specific-naming.md) (line 17) but keeps no glossary.
- `docs:update-docs` lists [architecture docs for simple structures under what not to document](../../plugins/docs/skills/update-docs/SKILL.md) (line 334).

Candidates, cheapest first. All are suggestions (inference).

| # | Change | Where | Cost | Evidence |
|---|---|---|---|---|
| 1 | Fix `consitution.md` (lines 81, 98, 126) to `constitution.md`, so the review agents search for the real file name | [`review-pr`](../../plugins/review/skills/review-pr/SKILL.md) | Trivial | The sibling [`review-local-changes`](../../plugins/review/skills/review-local-changes/SKILL.md) spells it correctly (line 101) |
| 2 | Add a path-existence check for docs and instruction files. It would catch that the root [`CLAUDE.md`](../../CLAUDE.md) points to `plugins/customaize-agent/commands/create-agent.md`, which does not exist (it is now a skill), and describes `commands/` folders that no plugin has | `justfile` or CI | Small script | Path claims go stale; gsd-core's glossary check |
| 3 | When the continuous-learning flow writes a rule, check the code against it first, and label it *holds now* or *target* with the number of existing violations | New plugin, `reflexion:memorize` | A step in the prompt | 18% of rules broken at birth |
| 4 | When a lesson replaces a pattern the code still uses, write it as a priority rule: *do X; this overrides existing code that does Y* | Same | One template line | 59/60 versus 38/60 (rule in the task); 117/120 from `CLAUDE.md`/`AGENTS.md` |
| 5 | Tag each rule with its enforcer (`[lint: id]` or `[review]`), and when a lint exists, shorten the prose | `ddd` rules, memorize | Small | PostHog; TigerBeetle |
| 6 | After `sdd` implements a task, offer an ADR only for decisions that pass the three-condition bar; one paragraph in `docs/adr/`; delete or mark superseded on change | `sdd` | A short optional step; more files to review | Pocock bar; decisions otherwise stay in task files |
| 7 | A glossary file with an admission rule and `_Avoid_` lines, written only with the user's confirmation | `ddd` or new plugin | Grows without a rule | gsd-core size; Pocock failure report |

Not recommended: generating an `ARCHITECTURE.md` overview for every project. In the one study, context files (most with overviews) did not help agents find files sooner, and `update-docs` already warns against such docs for simple structures.

## What I could not verify

- A 2026 conference paper on ADR adoption and its effect on code quality (ICSA 2026) exists, but its page showed no abstract. I saw only search summaries and cite none of its numbers.
- The original ADR mining study behind the figure on repositories with fewer than five records. I cite it through a later paper.
- Google Stitch's own `DESIGN.md` pages (rendered by script).
- Any first-hand account of a team that dropped ADRs and explained why, and any removal of an `ARCHITECTURE.md` by a well-known project. GitHub search allows few unauthenticated calls, so the searches for removed files were shallow. All removals cited here are from small projects, except Canonical's and Automattic's.
- A `DEVELOPMENT.md` removal with a stated reason.
- Whether any coding agent loads `DESIGN.md`, `ARCHITECTURE.md` or the other files here by name. I checked three documentation pages (Claude Code memory, CodeRabbit guidelines, Copilot repository instructions), not every tool.
- Any project that runs the commands in its `INSTALL.md` or `HACKING.md` in CI by extracting them from the file.
- The quality of ADRs written by AI agents. I found papers on generating them and did not assess their results.
- A real product team describing how it maintains its own visual `DESIGN.md`.
- A second real `INSTALL.md` variation worth copying.
- Medium's article on Y-statements refused access; I used the author's own site.
- All file counts from repositories (crate folders, tags, ADR statuses, sizes) are from my scripts at the pinned commits, not from the projects' own claims.

## Link and quote check

Checked with a script after the last edit. Pages were downloaded and compared after whitespace, case and Markdown marks were removed.

| Check | Result |
|---|---|
| External links | 224 (111 unique pages), 0 failed |
| Line anchors (inside the file's length) | 143, 0 bad |
| PDF page anchors | 22, 0 bad |
| Links to sections and local files | 4 and 14, 0 bad |
| Quoted blocks, compared with the cited lines or page | 26, 0 failed |
| Quoted phrases in running text | 48: 43 found in a source linked beside them, 5 found only in a source linked elsewhere in the report, 0 not found |

The two other code blocks are adapted outlines and are labelled as adapted.

Limits: the script proves that a quote is in the cited page or line range, not that it is used in the right sense. Statements without quotation marks were checked by reading.
