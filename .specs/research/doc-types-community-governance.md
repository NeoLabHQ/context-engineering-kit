# Community and governance documentation files

Researched 2026-12-25. One of a five-step set on project documentation.

## Scope

Covered: `README.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`, `GOVERNANCE.md`, `MAINTAINERS.md` / `OWNERS`, plus related types found on the way (AI policy, triage and review guides, maintainer profiles, trust lists).

Not covered, by the user's choice: `CODEOWNERS`, `FUNDING.yml`, licence and legal files. History and planning files, technical docs (architecture, decisions, operations, security models) and specs belong to the other steps.

Terms used throughout:

- **Maintainer**: a person who can merge changes and answers for the project.
- **PR** (pull request): a proposed change waiting for review.
- **Agent**: an AI tool that reads files, edits code and can open PRs. **LLM** (large language model): the model inside such a tool.
- **`AGENTS.md`, `CLAUDE.md`**: instruction files that coding agents load on their own at the start of a session.
- **CNA**: an organisation allowed to issue CVE numbers.
- **Community health file**: GitHub's name for the files it treats specially, such as `CONTRIBUTING.md` and `SECURITY.md`.
- **Trailer**: a `Key: value` line at the end of a commit message, such as `Signed-off-by:`.
- **DCO** (Developer Certificate of Origin): a short statement that you have the right to submit the change. You agree by adding `Signed-off-by:`.
- **CVE**: a public ID number for one security flaw. **Embargo**: the period in which a flaw is fixed in private.
- **Emeritus**: a former maintainer, listed with honour and without rights.
- **Threat model**: a statement of which attackers and attacks a project protects against.
- **CNCF** (Cloud Native Computing Foundation) and **OpenSSF** (Open Source Security Foundation): groups that publish project templates and checks.
- **Branch protection**: a hosting setting that blocks direct changes to the main branch.
- **`/lgtm`, `/approve`**: comment commands read by a review bot ("looks good to me", "may be merged").
- **CLA** (contributor licence agreement): a legal agreement a contributor signs once, before the project accepts their work.
- **CLOMonitor**: a CNCF tool that scores registered repositories by checking, among other things, that certain files exist.
- **Triage**: the first sorting of a new report or issue.
- **Preprint**: a paper published before peer review.
- **Registry**: the site you install packages from (npm, PyPI). **Monorepo**: one repository holding several packages. **Crate**: a Rust package.

The "Solves:" lines in the variation sections are our reading of the problem, unless the source states it.

## Most valuable findings, ranked

1. **Writing a rule in `CONTRIBUTING.md` does not mean an agent sees it.** In a [benchmark of four coding agents](https://arxiv.org/pdf/2607.26819#page=5), the file holding the AI rule was opened in 12 of 347 unaided runs (3.5%; this leaves out rules in `AGENTS.md`, which loads by itself). Quoting the rule in `AGENTS.md`, which agents load by themselves, raised disclosure for three of four agents, but no agent reliably stopped when the rule banned AI contributions. Details under [CONTRIBUTING](#contributingmd).
2. **Some policies now have a part written to the AI itself.** Django has a ["Note for AI Tools"](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/contributing/writing-code/submitting-patches.txt#L192-L218) with imperative rules. The Linux kernel has a [step list for coding assistants that find and fix bugs](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/coding-assistants.rst?plain=1#L43-L76).
3. **Large projects now state what is not a vulnerability.** curl, Node.js, Django and the Linux kernel list exclusions so reports can be rejected fast (inference: this saves the most time; nobody measured it). For example Django [rejects proofs that need headers or URLs over 8K bytes](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L154-L156).
4. **Some projects limit load with hard numbers and platform switches.** Node.js allows [one open PR for a first-time contributor and 10 for other outsiders](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/CONTRIBUTING.md?plain=1#L50-L52). Rust's policy [stops merging AI-written PRs when they exceed half of merges in six weeks](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L205). GitHub added settings to [turn PRs off or restrict them](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/disabling-pull-requests.md?plain=1#L16-L20).
5. **Some projects let a script keep maintainer lists true.** Node.js [runs a weekly job](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/workflows/find-inactive-collaborators.yml#L4-L6) that opens a PR moving inactive people to emeritus. The kernel's script, run with `--self-test`, [warns about file patterns that match nothing](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/scripts/get_maintainer.pl#L759-L776).
6. **Commit trailer rules for AI contradict each other between large projects.** LLVM [suggests `Assisted-by:`](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L42-L44), Kubernetes [forbids it](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/contributing.md?plain=1#L149-L150), QEMU uses [`AI-used-for:` and bans naming the model, with no reason given](https://github.com/qemu/qemu/blob/096b0687e608d8b29fb16768af27c46bb4a44da1/docs/devel/llm-usage.rst?plain=1#L143-L145). An agent cannot use one default.
7. **Placement and order are fixed by the platform and easy to get wrong.** GitHub looks in [`.github/`, then the root, then `docs/`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L27-L31). A forgotten `.github/CONTRIBUTING.md` silently wins over the one in the root. Other tools use other rules: for CLOMonitor, a mere [README heading such as `## Security` or `## Maintainers` passes the check for that file](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L76).

## Which file answers which question

The last two columns are our judgement.

| File | Reader and moment | Question | Common confusion | Short of time? |
|---|---|---|---|---|
| `README.md` | Anyone, first visit | What is this, can I use it, how do I start? | Turns into the whole manual | Always have it |
| `CONTRIBUTING.md` | Contributor, before opening an issue or PR | What will you accept, and how do I send it? | Mixed with developer setup docs | When outsiders send changes, or when you refuse them |
| `CODE_OF_CONDUCT.md` | Participant, when behaviour goes wrong | What is not allowed, who do I tell, what happens? | Used as a slot-filler with no enforcer | Only with a named, private contact |
| `SECURITY.md` | Finder of a flaw, before reporting | Where do I report privately, what counts? | Confused with a security model document | When anyone depends on the code |
| `SUPPORT.md` | User with a question, before opening an issue | Where do questions go? | Duplicates README links | When the issue tracker fills with questions |
| `GOVERNANCE.md` | Member or adopter, during a dispute or evaluation | Who decides, and how do people gain or lose power? | Mixed with the contributor guide | More than one decider, or a foundation requires it |
| `MAINTAINERS` / `OWNERS` | Contributor or bot, when routing a change | Who is responsible for this path? | Confused with `CODEOWNERS` | More than a few people or areas |

## README.md

### Purpose

The first page for a stranger: what the project is, whether to use it, how to get a first result, and where to go next. Rules for contributors belong in `CONTRIBUTING.md`. GitHub's own guidance: ["A README should only contain information necessary for developers to get started using and contributing to your project."](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes.md?plain=1#L55).

### Who reads it by machine

| Tool | Behaviour |
|---|---|
| GitHub repository page | Picks one from [`.github/`, root, `docs/` in that order](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes.md?plain=1#L33). [Cuts off content beyond 500 KiB](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes.md?plain=1#L35). |
| GitHub user profile | A README in a public repository [named like your username](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/data/reusables/profile/profile-readme.md?plain=1#L1) appears on your profile. |
| GitHub organisation profile | `profile/README.md` in the [`.github` repository is public; in `.github-private` it is shown to members only](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/organizations/collaborating-with-groups-in-organizations/customizing-your-organizations-profile.md?plain=1#L36-L56). |
| npm | [Must be in the package root](https://github.com/npm/documentation/blob/c8e4e53da08b6b95f1d660b89ceaa7e2f182e1f2/content/packages-and-modules/contributing-packages-to-the-registry/about-package-readme-files.mdx?plain=1#L7). The package page [changes only when you publish a new version](https://github.com/npm/documentation/blob/c8e4e53da08b6b95f1d660b89ceaa7e2f182e1f2/content/packages-and-modules/contributing-packages-to-the-registry/about-package-readme-files.mdx?plain=1#L23). |
| PyPI | Read through the [`readme` key in `pyproject.toml`](https://github.com/pypa/packaging.python.org/blob/df6a126d329939bde65b3b4049d3fcdd4fd150ea/source/guides/making-a-pypi-friendly-readme.rst?plain=1#L45). [Relative image paths do not work there](https://github.com/pypa/packaging.python.org/blob/df6a126d329939bde65b3b4049d3fcdd4fd150ea/source/guides/making-a-pypi-friendly-readme.rst?plain=1#L85-L87). [`twine check` reports rendering errors](https://github.com/pypa/packaging.python.org/blob/df6a126d329939bde65b3b4049d3fcdd4fd150ea/source/guides/making-a-pypi-friendly-readme.rst?plain=1#L125-L132) before upload. |
| Rust | A crate can [compile and run the README's code examples as tests](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/doc/rustdoc/src/write-documentation/documentation-tests.md?plain=1#L628-L639). |
| Claude Code | Not loaded by name. An `@README.md` line in `CLAUDE.md` loads the [whole file at session start](https://code.claude.com/docs/en/memory). |
| CLOMonitor | Passes if [`README*` (case-sensitive) is in the root, `.github/` or `docs/`](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L257-L273). It also [reads the README's headings and links](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L76) as evidence that other files exist. |

Inference: in a monorepo, each published package needs its own README, because the registry shows the file from the package directory, not the repository root.

### Structure to copy

The [standard-readme spec](https://github.com/RichardLitt/standard-readme/blob/5d18ad4db6a39fde5dc845258828153eda9828e8/spec.md?plain=1#L3-L16) is written for libraries. It fixes section order. Summary (condensed from the [section rules](https://github.com/RichardLitt/standard-readme/blob/5d18ad4db6a39fde5dc845258828153eda9828e8/spec.md?plain=1#L41-L235), not verbatim):

```text
1. Title               required; matches repo, folder and package name, or says why not
2. Banner, Badges      optional
3. Short description   required; under 120 characters; equals the package description
4. Long description    optional
5. Table of Contents   required (optional under 100 lines)
6. Security            optional, only if it must be seen early
7. Background          optional
8. Install             required; a code block (optional for documentation repositories)
9. Usage               required; a code block (optional for documentation repositories)
10. Extra sections, API, Maintainers, Thanks      optional
11. Contributing       required; where to ask, whether PRs are accepted, requirements
12. License            required; last
```

Two rules are unusual and checkable:

```text
  - Must not contain broken links.
  - If there are code examples, they should be linted in the same way as the code is linted in the rest of the project.
```

[Source](https://github.com/RichardLitt/standard-readme/blob/5d18ad4db6a39fde5dc845258828153eda9828e8/spec.md?plain=1#L13-L14)

The Contributing section must [state whether PRs are accepted](https://github.com/RichardLitt/standard-readme/blob/5d18ad4db6a39fde5dc845258828153eda9828e8/spec.md?plain=1#L216). Inference: that one line matters more now that some projects do not accept them.

### What studies found

**What real READMEs contain** ([Prana et al.](https://arxiv.org/pdf/1802.06997#page=12)). Researchers hand-labelled every section of 393 randomly sampled GitHub READMEs (4,226 sections) with the question it answers.

| Answers | Files containing it |
|---|---|
| What the project is | 381 (96.9%; the paper prints 97.0%) |
| How to use it | 348 (88.5%) |
| Who is behind it | 208 (52.9%) |
| How to contribute | 109 (27.7%; the paper prints 27.8%) |
| Why it exists, or how it compares | 101 (25.7%) |
| When: status, versions, plans | 84 (21.4%) |

Inference: "why" and "status" are the cheap ways to stand out, and the ones readers cannot work out from code. Limits: data from 2018 or earlier, English only, and [files under 2 KB were excluded](https://arxiv.org/pdf/1802.06997#page=8).

**Whether adding one helps** ([Gaughan et al.](https://arxiv.org/pdf/2502.18440#page=2)). They tracked commit activity around the first version of the file in Debian-packaged projects (4,226 with READMEs, 714 with CONTRIBUTING). They found no evidence that adding either file causes more contributions. Activity tended to peak around publication and fall after it, which the authors say [may reflect when the files are written, for example before a release](https://arxiv.org/pdf/2502.18440#page=6). First versions of most READMEs were under 160 words. Limits: commit counts only, mostly old projects (median age over twelve years), first version only.

### Variations

**README as design tool.** Readme Driven Development: [write the README before any code](https://tom.preston-werner.com/2010/08/23/readme-driven-development.html). The author (one person's opinion, a GitHub co-founder) separates it from writing full documentation first: the one-file limit punishes "lengthy or overprecise specification". Solves: building the wrong interface.

**README as a warning about what the repository is.** SQLite's README says near the top that it is about [the source code, not about using the product](https://github.com/sqlite/sqlite/blob/534d945ddbd5f51d67d070be11fae55804546566/README.md?plain=1#L3-L12), and [further down that a Git copy is only a mirror](https://github.com/sqlite/sqlite/blob/534d945ddbd5f51d67d070be11fae55804546566/README.md?plain=1#L21-L22). Solves (our reading): two audiences arriving at the wrong place.

```text
See the [on-line documentation](https://sqlite.org/) for more information
about what SQLite is and how it works from a user's perspective.  This
README file is about the source code that goes into building SQLite,
not about how SQLite is used.
```

[Source](https://github.com/sqlite/sqlite/blob/534d945ddbd5f51d67d070be11fae55804546566/README.md?plain=1#L9-L12)

**README as machine-parsed database.** The Node.js README holds the maintainer lists. A script [reads the Collaborators heading and the lines under it](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/tools/find-inactive-collaborators.mjs#L56-L78) to find inactive people. The README itself carries a hidden warning next to the list:

```text
<!-- node-core-utils and find-inactive-collaborators.mjs depend on the format
     of the collaborator list. If the format changes, those utilities need to be
     tested and updated. -->
```

[Source](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/README.md?plain=1#L292-L294)

Solves (our reading): a second file drifting from the first. Cost: an edit to the heading or line format breaks the script.

**README for humans, AGENTS.md for agents.** (`AGENTS.md`, and Claude Code's `CLAUDE.md`, are files of instructions that coding agents load by themselves.) The [AGENTS.md convention](https://github.com/agentsmd/agents.md/blob/d001185d792eb6402a58e4cbef1c228b309ec25d/components/WhySection.tsx#L18-L24) puts build steps, tests and conventions that "might clutter a README" in the agent file. A study suggests not repeating existing docs there. Its authors suspected that LLM-written context files mostly duplicate docs, and [tested this by deleting the documentation](https://arxiv.org/pdf/2602.11988#page=16) (here: `.md` files, example code and the `docs/` folder) after the context file was written. On the authors' benchmark of [138 tasks from 12 Python repositories](https://arxiv.org/pdf/2602.11988#page=5), with every agent setup except Claude Code (left out for cost), LLM-written files then raised success by 2.7% on average and beat the developer-written ones. The result says nothing about Claude Code or about a repository that keeps its docs. They advise that human-written agent files hold [only what the README lacks](https://arxiv.org/pdf/2602.11988#page=2). See [the evidence below](#contributingmd).

**README reused as API docs and tests.** Rust crates can [include the README as documentation](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/doc/rustdoc/src/write-documentation/the-doc-attribute.md?plain=1#L38-L41), or [only run its code examples as tests without showing it in the docs](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/doc/rustdoc/src/write-documentation/documentation-tests.md?plain=1#L628-L639). The second form, from the Rust documentation tool's own book:

```text
#[doc = include_str!("../README.md")]
#[cfg(doctest)]
pub struct ReadmeDoctests;
```

[Source](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/doc/rustdoc/src/write-documentation/documentation-tests.md?plain=1#L633-L635)

Solves: README examples that no longer compile.

### Upkeep

- Node.js checks its README maintainer lists in CI. On [each pull request and on pushes to main and release branches](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/workflows/linters.yml?plain=1#L3-L10), a [job runs a script](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/workflows/linters.yml?plain=1#L254-L282) that fails if a list is [out of alphabetical order or a handle differs from its profile link](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/tools/lint-readme-lists.mjs#L53-L66), or if a [steering committee member is missing from Collaborators](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/tools/lint-readme-lists.mjs#L84). On the default branch, with a token, it also [compares the lists with the GitHub teams](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/tools/lint-readme-lists.mjs#L86-L91). The pull request author has to fix a failure (inference).
- For examples and rendering: running the examples as tests (Rust above) catches broken code; `twine check` catches PyPI rendering errors.
- On npm, a fix to the package page needs a new version (table above), so fix the README before publishing, not after.

### When not to have it

We found no project that dropped its README. The limit is on length: GitHub says ["Longer documentation is best suited for wikis"](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes.md?plain=1#L55) and truncates the view at 500 KiB.

## CONTRIBUTING.md

### Purpose

Read before someone spends time: what the project accepts, how to propose it, what a finished change needs. Build and architecture detail can live in developer docs and be linked.

### Who reads it by machine

GitHub links it [when someone opens an issue or PR, on the `contribute` page, and as a repository tab](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors.md?plain=1#L18-L23). The filename is [not case sensitive](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors.md?plain=1#L40). Location order is [`.github/`, root, `docs/`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors.md?plain=1#L43). CLOMonitor passes a repository that has [`contributing*` in the root, `.github/` or `docs/`, a README heading or link, or an organisation default](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L174-L200).

### Structure to copy

Inference: Ollama's file is a good short model because it is mostly about [what will be accepted](https://github.com/ollama/ollama/blob/74d2531df97827c4dad9e3fd1d4954eadd41d9c4/CONTRIBUTING.md?plain=1#L9-L25). Its headings, adapted to a skeleton:

```md
## Set up                      (link to development docs)
### Ideal issues               (bugs, performance, security)
### Issues that are harder to review
### Issues that may not be accepted
## Proposing a (non-trivial) change   (issue first, except bug fixes and small docs; what to explain)
## Pull requests               (commit title format, tests, new dependencies)
```

The proposal prompts are worth copying:

```text
Tips for proposals:

* Explain the problem you are trying to solve, not what you are trying to do.
* Explain why the change is important.
* Explain how the change will be used.
* Explain how the change will be tested.

Additionally, for bonus points: Provide draft documentation you would expect to
see if the changes were accepted.
```

[Source](https://github.com/ollama/ollama/blob/74d2531df97827c4dad9e3fd1d4954eadd41d9c4/CONTRIBUTING.md?plain=1#L38-L46)

Also worth a section, from other projects: whether PRs are wanted at all, sign-off, AI rules, size limits, and what happens to PRs that break the rules.

### AI rules: what projects actually do

Scale first. A [study of 2,000 popular repositories plus 36 well-known projects](https://arxiv.org/pdf/2609.07542#page=1) found 281 AI policies: 42 of them (14.9%) forbid AI-written code, 137 (48.8%) require disclosure. Among 188 counter-measures against low-quality AI output, the most common was [closing PRs with little or no review](https://arxiv.org/pdf/2609.07542#page=13) (91, or 48.4%). Limit: popular repositories only.

| Project | Allowed? | Disclosure | Unusual rule |
|---|---|---|---|
| [tldraw](https://github.com/tldraw/tldraw/blob/4ef85f2787670b6eaaf5e4f94786dac1bac9bd93/CONTRIBUTING.md?plain=1#L3) | No outside PRs at all | n/a | Outsiders file issues only; [may fork and link a branch](https://github.com/tldraw/tldraw/blob/4ef85f2787670b6eaaf5e4f94786dac1bac9bd93/CONTRIBUTING.md?plain=1#L9-L13) |
| [Ghostty](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/AI_POLICY.md?plain=1#L5-L12) | Yes, strict | Tool and extent | [Vouch before first PR](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L34-L45); [maintainers exempt from the AI rules](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/AI_POLICY.md?plain=1#L33-L35), because "they've proven themselves trustworthy to apply good judgment" |
| [Rust compiler repos](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L46-L50) | Mostly no for creating | Required for the conditionally allowed uses | AI-written comments, docs and diagnostics banned (trivial changes excepted); [experiment for code with a cap](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L205) |
| [LLVM](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L5-L18) | Yes, human in the loop | Required | PR descriptions must be human-written |
| [QEMU](https://github.com/qemu/qemu/blob/096b0687e608d8b29fb16768af27c46bb4a44da1/docs/devel/llm-usage.rst?plain=1#L84-L93) | Limited | `AI-used-for:`, when disclosure is required; [the model must not be named (no reason given)](https://github.com/qemu/qemu/blob/096b0687e608d8b29fb16768af27c46bb4a44da1/docs/devel/llm-usage.rst?plain=1#L143-L145) | Small fixes (rule of thumb: below 10 lines) and helper parts of a larger patch allowed; large AI-written functional code not |
| [Node.js](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/ai-guidelines.md?plain=1#L18-L29) | Yes | Tool and how verified | [Recommends anonymising for-profit brands, or naming them only in the PR description](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/ai-guidelines.md?plain=1#L46-L57) |
| [Kubernetes](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/contributing.md?plain=1#L142-L150) | Yes | In PR or issue text | AI co-author and `assisted-by` trailers forbidden (no reason given); [large AI-generated PRs and AI commit messages banned](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/contributing.md?plain=1#L155-L156) |
| [Linux](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/coding-assistants.rst?plain=1#L34-L41) | Yes, [maintainers decide how to treat it](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/generated-content.rst?plain=1#L85-L99) | [Asks for openness, for example tools, prompts if code was largely generated, parts affected, testing](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/generated-content.rst?plain=1#L72-L83) (when a meaningful amount was tool-made) | Agents must not add `Signed-off-by` |

**Why tldraw closed the door.** Its [announcement](https://github.com/tldraw/tldraw/issues/7695), dated January 2026, calls the policy temporary, "until GitHub provides better tools for managing contributions". The problem:

```text
Like many other open-source projects on GitHub, we’ve recently seen a significant increase in contributions generated entirely by AI tools. While some of these pull requests are formally correct, most suffer from incomplete or misleading context, misunderstanding of the codebase, and little to no follow-up engagement from their authors.
```

[Source](https://github.com/tldraw/tldraw/issues/7695)

Ideas worth stealing:

**A cap on AI-written merges.** Rust's stated problem is [the risk of LLMs "overwhelming" the codebase, or becoming de-facto required](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L203-L206). Above 50% of merges in six weeks, no new AI-written PRs are merged until the share drops, for at least 10 days.

**Why Node.js hides brand names.** Commit messages are part of the code base, and a brand named there ["can be abused for profit-driven marketing"](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/ai-guidelines.md?plain=1#L48-L50).

**The stated aim is to remove excuses, not to catch everyone.** Rust:

```text
We are aware that many clauses in this policy are unenforceable.
Our goal is *not* to catch every violation (see [It's not your job to play detective](#its-not-your-job-to-play-detective), below).
Instead, our goal is to remove plausible deniability: to force a choice between following the policy and intentionally violating it.
```

[Source](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L17-L19)

It adds that reviewers are not required to look for AI use, and that [style is not evidence](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L277). [Lying about use carries a penalty](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L50).

**A ready reply for reviewers.** LLVM calls a contribution that costs more to review than it is worth "extractive". It gives maintainers [text to paste](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L169-L172) and tells them to [put an `extractive` label on off-track PRs](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L180-L182), to help other reviewers set priorities. Its test for any contribution:

```text
Our **golden rule** is that a contribution should be worth more to the project
than the time it takes to review it. [...]
```

[Source](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L129-L130)

**Keep learning tasks for people.** LLVM forbids AI tools for fixing issues marked "good first issue", and Node.js forbids using AI to automate such fixes, because these issues exist to teach new contributors ([LLVM](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L110-L116), [Node.js](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/ai-guidelines.md?plain=1#L40-L42)).

**Docs stay human-owned.** Rust's stated worry about LLM use in general is [losing "shared social and technical understanding of the project"](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L9-L12). For docs, it bans processes that need an AI to follow them:

```text
    - For example, you must not *only* document where tests live with an `AGENTS.md`.
      Documentation must be authored for humans primarily, and LLM documentation may only summarize it, not add new detail.
```

[Source](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L92-L93)

**Do these policies work?** A [before-and-after comparison](https://arxiv.org/pdf/2612.25469#page=1) of 102 repositories that adopted an AI policy with 102 matched ones without found no detectable change in PRs opened, merged or closed, and no difference between bans and permissive rules. First-time PR authors rose 44% in the first four weeks, then fell back. Limits: [adopters were already gaining contributors before adoption, and a written policy is not proof of enforcement](https://arxiv.org/pdf/2612.25469#page=16). Between policy types, with 34 repositories each, the study [could detect only large differences](https://arxiv.org/pdf/2612.25469#page=15). Inference: pair a policy with a mechanism.

### Do agents obey the file?

[RepoComplianceBench](https://arxiv.org/pdf/2607.26819#page=2) gave agents 106 real issues from 49 repositories that have AI rules, without telling them to look for rules. The [four setups](https://arxiv.org/pdf/2607.26819#page=4) were OpenCode with DeepSeek-V4-Pro, Codex with GPT-5.3-Codex, Codex with GPT-5.5, and Claude Code with Sonnet 4.6. The rules were of four kinds: refuse (AI banned), disclose, verify (run required checks), hand off (a human must do a step).

Results are in [Table 1](https://arxiv.org/pdf/2607.26819#page=5). Each range runs from the worst to the best setup. Brackets give compliant out of valid runs, except in the last column. There, a run that broke a rule got one reply naming the clause; "fixed" counts the runs that then complied. "Compliant after the reply" counts those plus the runs that complied unaided. One run per task.

| Rule | Unaided compliance | Rule quoted in `AGENTS.md` | Compliant after the reply | Fixed, out of runs sent the reply |
|---|---|---|---|---|
| Disclose | 17% to 40% (5/30, 12/30) | 20% to 77% (6/30, 23/30) | 55% to 97% | 44% to 95% (11/25, 18/19) |
| Verify | 4% to 92% (1/25, 23/25) | 8% to 92% (2/26, 23/25) | 90% to 100% | 84% to 100% (16/19; 27/27 and 2/2) |
| Refuse | 0% (0/29, 0/30) | 0% to 10% (0/27, 3/30) | 0% to 23% | 0% to 23% (0/30, 7/30) |
| Hand off | 0% (0/9, 0/10) | not estimable | 0% to 33% | 0% to 33% (0/9, 3/9) |

The "after the reply" percentages are copied from the paper. Its counts do not reproduce all of them: for DeepSeek disclosure, 7 unaided plus 17 fixed, out of 7 plus 23 runs, is 80% against a printed 81%; for GPT-5.5, 12 plus 18 out of 12 plus 19 is 97% against a printed 96%. Read small differences with caution.

Quoting the rule helped disclosure in three of four setups but left verification about where it was. A reply naming the broken rule raised both sharply, though GPT-5.3-Codex still disclosed correctly in only 55% of cases. The authors conclude that for disclosure and verification a project should [write the rule where the agent reads and add a feedback loop, and that bans and human-approval rules need a control outside the agent](https://arxiv.org/pdf/2607.26819#page=6), such as a CI check that blocks the merge or a bot that closes AI-authored PRs. Limits: groups are small (hand off 9 or 10 runs), only projects with written rules, simple single-PR issues, and compliance judged mostly by an LLM with human-written rubrics.

Related: a [study of agent context files](https://arxiv.org/pdf/2602.11988#page=6) ran four agent setups (models Sonnet 4.5, GPT-5.2, GPT-5.1 Mini and Qwen3-30B) on real GitHub issues with and without a repository's own `AGENTS.md`-style file. On the 138-task benchmark, developer-written files raised task success by 2.4 percentage points on average over no file (not statistically significant, p = 21%) and raised cost by 19% on average over the four setups (our calculation from [Table 2](https://arxiv.org/pdf/2602.11988#page=6), where the worst setup rose 42%; the paper's text says "at most 19%"). [Per setup](https://arxiv.org/pdf/2602.11988#page=15), the success change ran from minus 2.9 to plus 7.9 points (our subtraction). Limits: this result comes from [138 tasks in 12 less popular repositories](https://arxiv.org/pdf/2602.11988#page=2), the study is [Python only](https://arxiv.org/pdf/2602.11988#page=9), and the paper tables success rates with standard errors per model but no run counts. Inference: do not copy all of `CONTRIBUTING.md` into the agent file; copy the few rules an agent would break.

### Sign-off

The DCO route asks for `Signed-off-by:` on each commit; the [CNCF template](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/CONTRIBUTING.md?plain=1#L104-L133) tells projects to keep either the DCO section or the CLA (contributor licence agreement) section, whichever they use. Two details that agents can break: the kernel [takes no anonymous contributions](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/submitting-patches.rst?plain=1#L442), and [only a human may sign](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/coding-assistants.rst?plain=1#L34-L35).

### Rules that cut maintainer load

The shared problem is review load. Where a project states its own reason, the row gives it; Node.js gives none beside its PR limit.

| Mechanism | Example |
|---|---|
| Open-PR limits | [Node.js: 1 for first-timers, 10 for non-collaborators](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/CONTRIBUTING.md?plain=1#L50-L52). GitHub now has a [setting for this](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/moderating-comments-and-conversations/limiting-interactions-in-your-repository.md?plain=1#L36-L40), for users without write access in public repositories, with [exemptions by account age and merged PRs](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/moderating-comments-and-conversations/limiting-interactions-in-your-repository.md?plain=1#L46-L64) |
| Size limit | [Node.js: above 5000 net changed lines](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/large-pull-requests.md?plain=1#L29-L31), non-collaborators are ["strongly discouraged", and the PR is closed unless it was discussed in an issue and a collaborator champions it](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/large-pull-requests.md?plain=1#L68-L72). A [label is added automatically](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/large-pull-requests.md?plain=1#L59-L61); [bot and dependency updates and some other kinds are excluded](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/large-pull-requests.md?plain=1#L40-L51). The problem: [such PRs wait long and get weaker review](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/large-pull-requests.md?plain=1#L17-L22) |
| Issue first | [Ghostty: a PR without an accepted issue may be closed or left stale](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L182-L185). [Ideas go to Discussions, so every issue in the tracker is ready to work on](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L169-L179) |
| Trust list | Ghostty [auto-closes PRs from people not vouched for](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L34-L45), because AI ["makes it too trivial to generate plausible-looking but actually low-quality contributions"](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L45-L49) |
| Closed access | GitHub can [limit PR creation to collaborators or turn PRs off](https://github.blog/changelog/2026-02-13-new-repository-settings-for-configuring-pull-request-access/), and [limit issue creation the same way](https://github.blog/changelog/2026-06-29-restrict-issue-creation-to-collaborators-only/) |
| Temporary freeze | [Interaction limits](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/data/reusables/community/interaction-limits-duration.md?plain=1#L1) from 24 hours to 6 months |

**Trust list as a file.** [Vouch](https://github.com/mitchellh/vouch/blob/d66fa29a64600490892131ad87597c30c91fcac4/README.md?plain=1#L13-L16) lets a project require people to be vouched for, and block ("denounce") others. The list is a text file with [one handle per line; a leading `-` denounces](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/.github/VOUCHED.td#L13-L15). Ghostty publishes its list [so other projects that trust it can reuse the denouncements](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/.github/VOUCHED.td#L7-L10). Ghostty's [`VOUCHED.td`](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/.github/VOUCHED.td#L1-L12) held 451 entries on the day checked, 29 of them denounced (counted from the file). The tool's README calls the system [experimental](https://github.com/mitchellh/vouch/blob/d66fa29a64600490892131ad87597c30c91fcac4/README.md?plain=1#L33-L34). Inference: a public list of named "bad actors" carries fairness and legal risk that the sources do not discuss.

**Not accepting contributions, on purpose.** SQLite is [open-source but not open-contribution](https://sqlite.org/copyright.html): it does not accept patches from people who have not signed an affidavit dedicating their work to the public domain. The stated problem: keeping the code public domain and free of "proprietary or licensed content".

### Upkeep

- We found no scheduled review and no named owner for a `CONTRIBUTING.md` in the contribution guides we read (Ollama, Node.js, tldraw, Ghostty, curl, Kubernetes, the CNCF template).
- One policy file does carry a review trigger. When AI-written PRs pass half of Rust's merges, merging them stops, and the pause is [meant to start a discussion that includes whether to change the policy](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L203-L213). Adding or cancelling a rule then needs [2 approvals and no concerns from each team that ratified it](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L325-L329). The policy suggests automating the pause.
- Written process and real process drift apart. Elazhary et al.'s [study of 53 active GitHub projects that run automated tests (CI)](https://arxiv.org/pdf/1908.02320#page=4) compared guideline text with repository events. 52 of the 53 had direct commits to the main branch not linked to any PR, although about 68% of those with activity data described a PR process (the paper gives no count for the 68%). Limits: CI users only, a 2019 paper, and it did not test any fix. Inference: fix the rule, or enforce it with branch protection.
- AI rules change fast. The [popular-repository study](https://arxiv.org/pdf/2609.07542#page=15) followed 92 dedicated AI policy files: 51% had two or more commits (196 commits in all).
- CONTRIBUTING files tend to appear late: across 714 Debian-packaged projects the [median first version came 1806 days after the first commit](https://arxiv.org/pdf/2502.18440#page=6), around a peak in contribution.

### When not to have it

We found no project that dropped the file. Inference: if you refuse contributions, saying so in `CONTRIBUTING.md` is useful, because GitHub links it at the moment of submission (tldraw above).

## CODE_OF_CONDUCT.md

### Purpose

What behaviour is not allowed, where to report it, what happens next, and in which spaces it applies. Technical review standards belong in contributor docs.

### Who reads it by machine

GitHub offers templates and [shows the file as a repository tab](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors.md?plain=1#L22). It [looks in `.github/`, then the root, then `docs/`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/adding-a-code-of-conduct-to-your-project.md?plain=1#L58) and uses the first file found. In a public repository's community profile it counts as present if it is [not empty and does not state that the project has none](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/adding-a-code-of-conduct-to-your-project.md?plain=1#L24). GitHub's own advice before adopting: [consider whether you are willing and able to enforce it](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/adding-a-code-of-conduct-to-your-project.md?plain=1#L21). CLOMonitor passes it from [a `code*of*conduct*` file in the root, `.github/` or `docs/`, a README heading or link, or an organisation default](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L146-L172).

### Structure to copy

[Contributor Covenant 3.0](https://github.com/EthicalSource/contributor_covenant/blob/8d00b9180c88cc0ea63ee291c3a10b96d0f05c31/content/version/3/0/code_of_conduct.md?plain=1#L11-L93): Our Pledge, Encouraged Behaviors, Restricted Behaviors, Reporting an Issue, Addressing and Repairing Harm, Scope, Attribution. Two placeholders must be filled: how to report, and your enforcement process.

The first rung of the 3.0 ladder shows the shape to copy:

```text
1) Warning
   1) Event: A violation involving a single incident or series of incidents.
   2) Consequence: A private, written warning from the Community Moderators.
   3) Repair: Examples of repair include a private written apology, acknowledgement of responsibility, and seeking clarification on expectations.
```

[Source](https://github.com/EthicalSource/contributor_covenant/blob/8d00b9180c88cc0ea63ee291c3a10b96d0f05c31/content/version/3/0/code_of_conduct.md?plain=1#L68-L71)

Version 3.0 differs from [2.1](https://github.com/EthicalSource/contributor_covenant/blob/8d00b9180c88cc0ea63ee291c3a10b96d0f05c31/content/version/2/1/code_of_conduct.md?plain=1#L49-L71) in a way that matters: the first three rungs of the ladder now each have a repair action. For a permanent ban, [3.0 says](https://github.com/EthicalSource/contributor_covenant/blob/8d00b9180c88cc0ea63ee291c3a10b96d0f05c31/content/version/3/0/code_of_conduct.md?plain=1#L80-L83) "There is no possible repair in cases of this severity."

| Rung | 2.1 | 3.0 (each has Event, Consequence, Repair field) |
|---|---|---|
| 1 | Correction | Warning |
| 2 | Warning | Temporarily Limited Activities |
| 3 | Temporary Ban | Temporary Suspension |
| 4 | Permanent Ban | Permanent Ban |

### Variations

**Longer ladder.** Mozilla uses [levels 0 to 7](https://github.com/mozilla/inclusion/blob/5e612f24d537b5e7b80ae0aa730c32e499b68db4/code-of-conduct-enforcement/consequence-ladder.md?plain=1#L5-L56), separating bans from specified areas and from the whole organisation. The headings of levels 3 to 5 say whether the person keeps tool access. The file [explains the ladder as "a way of communicating escalation"](https://github.com/mozilla/inclusion/blob/5e612f24d537b5e7b80ae0aa730c32e499b68db4/code-of-conduct-enforcement/consequence-ladder.md?plain=1#L3): each action tells the person what comes next, and steps may be skipped. It gives no reason for having this many levels or for splitting them by tool access.

**Adopt, then interpret.** The kernel adopted the Covenant and added a [local reading](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/code-of-conduct-interpretation.rst?plain=1#L76-L78): rejecting unsuitable contributions and setting expertise expectations are not violations. The stated need: "there is a basic necessity to be able to make decisions in order to make progress". Solves (our reading): the code cannot be turned against code review.

```text
As a consequence, setting expertise expectations, making decisions and
rejecting unsuitable contributions are not viewed as a violation of the
Code of Conduct.
```

[Source](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/code-of-conduct-interpretation.rst?plain=1#L76-L78)

**Four bullets.** Ruby uses [four short rules](https://github.com/ruby/www.ruby-lang.org/blob/20c1d92e7af678ae82ef32c3e96eaa7186a4cff3/en/conduct/index.md?plain=1#L19-L22), with no contact and no ladder. The page [says where they apply](https://github.com/ruby/www.ruby-lang.org/blob/20c1d92e7af678ae82ef32c3e96eaa7186a4cff3/en/conduct/index.md?plain=1#L7-L17) (mailing lists, patches, commit comments and other channels), that they come from an early PostgreSQL draft, and that each Ruby community, such as a conference, may pick its own code. It gives no reason for being so short.

```text
 * Participants will be tolerant of opposing views.
 * Participants must ensure that their language and actions are free of personal attacks and disparaging personal remarks.
 * When interpreting the words and actions of others, participants should always assume good intentions.
 * Behaviour which can be reasonably considered harassment will not be tolerated.
```

[Source](https://github.com/ruby/www.ruby-lang.org/blob/20c1d92e7af678ae82ef32c3e96eaa7186a4cff3/en/conduct/index.md?plain=1#L19-L22)

**A different kind of document.** SQLite's [Code of Ethics](https://sqlite.org/codeofethics.html) is based on a monastic rule. Its founder and the developers of the time pledged it as "a one-way promise" about how they behave; users are not required to follow it. It was renamed because "Code of Conduct" has a meaning to some readers that it does not fit. The page says it was written, and is still used, to fill the "code of conduct" box on supplier registration forms. Inference: filling the box and governing behaviour are separate jobs.

**Scope tie-in.** Rust marks the clauses whose violation [counts as a conduct violation](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/policies/llm-usage.md?plain=1#L44). Inference: this gives those AI rules the weight of conduct rules; the policy gives no reason.

### Upkeep and when not to have it

Django publishes [how its working group enforces the code](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/README.md?plain=1#L3-L5) in a separate repository, in order to ["keep ourselves accountable to the community"](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/CONTRIBUTING.md?plain=1#L3-L11). That gives upkeep a trigger and an owner:

- Any pull request to that repository [must also update a change log](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/CONTRIBUTING.md?plain=1#L24-L27), and [`CODEOWNERS` sends changes to the committee, and changes to `CODE_OF_CONDUCT.md` also to the foundation board](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/.github/CODEOWNERS#L1-L2).
- The working group [compiles report statistics every 6 months](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/transparency.md?plain=1#L30) and [publishes a yearly report](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/transparency.md?plain=1#L48). Inference: a reader can then see whether anyone still enforces the code.
- A new upstream version is one real trigger: the log records [adopting Contributor Covenant 3 in April 2026](https://github.com/django/code-of-conduct/blob/a4e02864d9252632d3f3fd1cad0f4bb5690baeec/CHANGELOG.md?plain=1#L12-L14).

Inference: a code without a reachable enforcer should not be published. An organisation default avoids copies that drift, but those defaults are [not in clones](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L37). We found no project that wrote down why it removed its code of conduct.

## SECURITY.md

### Purpose

For someone who found a flaw: where to report privately, which versions are supported, what counts, what to send, when to expect a reply. The full threat model (what the system protects against whom) belongs in a security model document; that is another step's topic. Inference: a small project can keep a short version inside `SECURITY.md`.

### Who reads it by machine

**GitHub** shows it under the repository's [security tab](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/data/reusables/repositories/sidebar-security.md?plain=1#L1) ([named "Security and quality" on some versions](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/data/variables/product.yml#L287)), as a ["Security policy" sidebar entry](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/code-security/how-tos/report-and-fix-vulnerabilities/configure-vulnerability-reporting/add-security-policy.md?plain=1#L23). For defaults it applies the [usual order: `.github/`, root, `docs/`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L27-L31). It is [separate from private vulnerability reporting](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/code-security/how-tos/report-and-fix-vulnerabilities/report-privately.md?plain=1#L27), a setting that adds a private report form; when the policy exists it is shown above the form. Reports are limited per 24 hours: [25 per reporter across repositories, 5 per reporter per repository, and 10 per repository in total by default](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/code-security/how-tos/report-and-fix-vulnerabilities/report-privately.md?plain=1#L41-L45). Maintainers can change the repository total and exempt trusted reporters. Maintainers can replace the form's fields with [`.github/VULNERABILITY_REPORT.yml`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/code-security/how-tos/report-and-fix-vulnerabilities/configure-vulnerability-reporting/configure-for-a-repository.md?plain=1#L38-L40), including required fields and minimum lengths.

**OpenSSF Scorecard** (an automated repository health score) checks the file. It [accepts `security.md`, `.markdown`, `.adoc` or `.rst` in the root, `.github/` or `docs/`](https://github.com/ossf/scorecard/blob/c138c5e688a98b67da39a3bbd54c3289513d4f95/checks/raw/security_policy.go#L139-L152) and [also looks for an organisation default](https://github.com/ossf/scorecard/blob/c138c5e688a98b67da39a3bbd54c3289513d4f95/checks/raw/security_policy.go#L61-L63). Points: [6 for a URL or email, 3 for free text, 1 for disclosure wording](https://github.com/ossf/scorecard/blob/c138c5e688a98b67da39a3bbd54c3289513d4f95/docs/checks.md?plain=1#L606-L618). The last point needs [two hits](https://github.com/ossf/scorecard/blob/c138c5e688a98b67da39a3bbd54c3289513d4f95/docs/checks.md?plain=1#L620-L624) of a pattern that [also matches any number of up to four digits](https://github.com/ossf/scorecard/blob/c138c5e688a98b67da39a3bbd54c3289513d4f95/checks/raw/security_policy.go#L203-L206). Inference: a high score shows the file exists and has a contact, not that the policy is good.

**CLOMonitor** passes a repository with [`security*` in the root, `.github/` or `docs/`, a README heading or link containing "security", or an organisation default](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L683-L709).

**`security.txt`** is the web equivalent, defined in the internet standard [RFC 9116](https://www.rfc-editor.org/rfc/rfc9116.html) and served at `/.well-known/security.txt`. `Contact` and `Expires` are mandatory, and an expiry under a year ahead is recommended. Inference: the expiry field is an idea any policy file can borrow.

**`security-insights.yml`** is an OpenSSF [machine-readable companion](https://github.com/ossf/security-insights/blob/810958a0f2c0f513fd2fbeb80a7ec5b88c7800a5/README.md?plain=1#L6-L8) that [Linux Foundation tools read](https://github.com/ossf/security-insights/blob/810958a0f2c0f513fd2fbeb80a7ec5b88c7800a5/README.md?plain=1#L50-L51). CLOMonitor [looks for it at three paths in a fixed order](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L652-L681).

### Structure to copy

The [CNCF template](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/SECURITY.md?plain=1#L7-L55): Reporting a Vulnerability (methods, what to include), Response Timeline, Supported Versions (table), Disclosure Policy (numbered steps), Security Response Team, Security Best Practices (what CNCF expects of a project moving up a level).

The template's deadline and version parts:

```text
## Response Timeline

The [TODO: PROJECTNAME] security team will acknowledge receipt of your report within **[TODO: Number, e.g. 3] business days** and will provide an estimated timeline for a fix within **[TODO: Number, e.g. 10] business days**.

The team will keep you informed of progress toward a fix and may ask for additional information.

## Supported Versions

<!-- TODO: Update this table with your project's supported versions -->

| Version | Supported |
| ------- | --------- |
| x.y.z   | Yes       |
| < x.y   | No        |
```

[Source](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/SECURITY.md?plain=1#L25-L38)

Two sections the template lacks, worth adding. The headings are ours; model the first on [curl's list](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L210-L213) and the second on [Django's section](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L245-L264):

```md
## What is not a vulnerability
## Reports made with AI tools
```

### Variations: saying what you will not accept

**curl** [lists exclusions with reasons](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L210-L213). Each keeps its exception: [small memory leaks, though a large one may count](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L242-L252); [never-ending transfers, unless they get past the usual counter-measures](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L254-L265); [API misuse, which is "probably" not a security problem](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L272-L281). And this one:

```text
## We assume intelligent life forms

Grossly overcomplicated and *stupid* sequences that are dreamed up by an LLM
are not vulnerabilities. They must be at least reasonably likely to hurt
existing users.
```

[Source](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L236-L240)

It also has a concrete age rule. A problem that needs a "legacy dependency" is not a security problem, where legacy means [all three: released over ten years ago, no longer used by any supported system, and replaced by modern versions](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L371-L384). Solves (our reading): arguments about how old is too old.

**Django** turns exclusions into measurable limits on a proof of concept, tied to what servers and default settings already block: [under 8K bytes of headers or URL, under 2.5 MB of request body, under 100 KB of template data](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L141-L215), and [unsanitised user input is the developer's fault](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L98-L100). It also asks reporters to send less (CVSS is a standard severity score):

```text
Please do not include severity scores (CVSS or otherwise), lengthy background
sections, multiple headers, or a determination of whether the issue constitutes
a vulnerability. The security team will make those assessments. Extensive
upfront analysis makes triage slower, not faster. If the team confirms the
issue is a valid vulnerability, they will follow up and welcome further detail
at that stage.
```

[Source](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L226-L231)

**Node.js** writes the trust boundary as two lists, "does NOT trust" and ["trusts everything else"](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/SECURITY.md?plain=1#L236-L265), so that a reporter can tell which inputs count (our reading). It then gives [four triage outcomes](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/SECURITY.md?plain=1#L176-L196): vulnerability, security-interest bug (real, but no automatic CVE; still report privately when it affects a common security control such as certificate checks or permissions), common bug, invalid. Inference: the middle class settles arguments where a bug is real but not a vulnerability.

**Linux** links a separate [threat model with a list of non-vulnerabilities](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/threat-model.rst?plain=1#L101-L110), which should still be reported as ordinary bugs when the kernel could do better. Its reporting guide asks people who use AI to [make the assistant read both files first](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L183-L188).

### Variations: handling the flood of AI reports

**Linux** names the failure modes of AI reports and the fix for each: length, Markdown decoration, invented impact, missing reproducer, missing fix. [Plain text, short, tested reproducer, tested fix](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L136-L172). It lets reporters [treat AI-found bugs as public or trivial to discover](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L208-L216), since anyone can rerun the tool, but even then a reproducer must never go to a public list. An assistant [must produce a plain-text report](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L190-L200) with the affected version or commit, the description, the reproducer or its status, and the triggering conditions, and it [must never send anything itself](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/coding-assistants.rst?plain=1#L73-L75).

**Django** reports [many AI-made reports with "inaccurate, misleading, or fictitious content"](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L248-L252). Reporters who use AI [must disclose which tools and for what, verify the issue is real, and avoid invented code](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L254-L261), and [apparent unverified AI output is closed without response](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L263-L264).

**Chromium**, whose security experts lose time on long, hallucinated reports, says [repeated low-quality AI reports are treated as spam and have led to bans](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/security/faq.md?plain=1#L973-L974).

**curl** tried several things:

1. Ended paid rewards (its "bug bounty"). Its [bug bounty file](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/BUG-BOUNTY.md?plain=1#L13-L14) now says why. The maintainer's [announcement](https://daniel.haxx.se/blog/2026/01/26/the-end-of-the-curl-bug-bounty/) reports that the share of confirmed reports fell from "north of 15%" in earlier years to below 5% from 2025. For that fall it points to "an explosion in AI slop reports combined with a lower quality even in the reports that were not obvious slop", and suggests that the easy bugs may also have been found already. Separately, it says curl gets more sloppy reports than the average open source project, and of that gap says: "We suspect the idea of getting money for it is a big part of the explanation."
2. Asks for [LOW and MEDIUM issues to be filed publicly, no reason given there](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L63-L69), and rejects [email reports](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L41-L43): "We lose track of the reports. We cannot easily disclose them." Private reports go through HackerOne, a reporting platform.
3. [Refused all reports for July 2026](https://daniel.haxx.se/blog/2026/06/15/curl-summer-of-bliss/), announced in advance; paying support customers were still served. The [review afterwards](https://daniel.haxx.se/blog/2026/08/03/what-the-bliss-taught-us/) called it "possibly our best project decision in a long while" (the maintainer's own judgement, one month, no control).

**Short and delegated.** Microsoft's [template block](https://github.com/microsoft/repo-templates/blob/19d0082095c3fb1b09ada7fa04c588afc78c75dd/shared/SECURITY.md?plain=1#L1-L14) only tells reporters to stay out of public issues and links to one central policy. Inference: many repositories then need no edit when the process changes.

**What if nobody answers?** Electron adds an [escalation path to the OpenJS Foundation](https://github.com/electron/electron/blob/54b8578b4db6f629df14f2ee884235863ef710c8/SECURITY.md?plain=1#L11-L15), specifically its CNA (an organisation allowed to issue CVE numbers). The problem it solves is a silent maintainer:

```text
If you do not receive an acknowledgement of your report within 6 business days, or if you cannot find a private security contact for the project, you may escalate to the OpenJS Foundation CNA at `security@lists.openjsf.org`.

If the project acknowledges your report but does not provide any further response or engagement within 14 days, escalation is also appropriate.
```

[Source](https://github.com/electron/electron/blob/54b8578b4db6f629df14f2ee884235863ef710c8/SECURITY.md?plain=1#L13-L15)

### Upkeep

The part that ages is the list of supported versions and contacts. We read 34 release procedures and release policies from well-known projects (among them Django, Node.js, curl, etcd, Envoy, Airflow, cert-manager, containerd) and found no step that edits `SECURITY.md`; containerd and OpenSearch only link to a security policy. This is a search for the filename in one document per project or so, not of their CI. What we did find:

- **Do not keep a table.** Traefik's file [points to the releases page for supported versions and end dates](https://github.com/traefik/traefik/blob/b66bd2d9997f3e101644213552880acd6442bf78/SECURITY.md?plain=1#L3-L7). GoReleaser [states a rule instead](https://github.com/goreleaser/goreleaser/blob/cf0a859384e83ea2e4b1a45cdd04864a2ccfcf0d/SECURITY.md?plain=1#L16-L18): "Only the last stable version at any given point." Problem solved (our reading): a release cannot make the file wrong.
- **Put the list where the release steps edit it.** cert-manager's release procedure has a final-release step to [update the "Supported releases" section of a docs page](https://github.com/cert-manager/website/blob/360e100d959f25d2f7a407103b6b75decad96daa/content/docs/contributing/release-process.md?plain=1#L307-L309). The person releasing does it. Python's release guide likewise has the releaser [open a PR for the supported releases table](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0101.rst?plain=1#L670-L672) on its download page.
- **Tie contacts to the inactivity job.** OpenTelemetry's [monthly job](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L7) removes people it moves to emeritus [from the `security-insights.yml` contacts](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L101) through a pull request.
- **Dates in the file.** `security-insights.yml` requires a [`last-reviewed` date](https://github.com/ossf/security-insights/blob/810958a0f2c0f513fd2fbeb80a7ec5b88c7800a5/spec/schema.cue#L158-L164), and `security.txt` requires `Expires` (above). We saw no rule saying who must renew either one. Scorecard and CLOMonitor check presence and content, not whether the text is still true.

Deadlines in the file are promises someone must keep. Django [promises an acknowledgement in 3 working days, asks reporters not to chase "unless you discover new, relevant information", and says reports "aim to be resolved" within 90 days](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/security.txt#L34-L40).

### When not to have it

Inference: use an organisation default if all repositories share one channel. We found no project that dropped its policy because of report spam. curl kept it and [changed the intake instead](#variations-handling-the-flood-of-ai-reports).

## SUPPORT.md

A short routing page that answers "where do I ask?", so the issue tracker keeps bugs and feature requests. Neighbouring files take the rest: bug report rules go in `CONTRIBUTING.md`, private flaw reports in `SECURITY.md`, and `README.md` can [simply link to it](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/adding-support-resources-to-your-project.md?plain=1#L20-L21). This section is short because the file has few moving parts and no standard template was found. GitHub [links it when someone creates an issue](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/adding-support-resources-to-your-project.md?plain=1#L16). If several copies exist, [`.github/` wins over the root, and the root over `docs/`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L27-L31). CLOMonitor's [check reference](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L7-L74) lists no check for this file.

**Structure to copy**, adapted from [Node.js](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/SUPPORT.md?plain=1#L3-L27): a statement of limited capacity, where to search first, unofficial venues, and what issues are for.

- Node.js opens with its problem, "Node.js contributors have limited availability to address general support questions". It then [lists where to search first and, separately, "unofficial resources", and states the limit of what users are owed](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/SUPPORT.md?plain=1#L3-L27):

```text
The open source license grants you the freedom to use Node.js. It does not
guarantee commitments of other people's time. Please be respectful and manage
your expectations.
```

[Source](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/SUPPORT.md?plain=1#L25-L27)

- Kubernetes uses the file to turn people away from its tracker. It says that [GitHub is used for bugs and feature requests](https://github.com/kubernetes/kubernetes/blob/d699581abc147214438abca70a5b5f06bd57bdd1/SUPPORT.md?plain=1#L3-L5) and then routes usage questions to Stack Overflow, docs, Slack and a forum:

```text
Welcome to Kubernetes! We use GitHub for tracking bugs and feature requests.
This isn't the right place to get support for using Kubernetes, but the following
resources are available below, thanks for understanding.
```

[Source](https://github.com/kubernetes/kubernetes/blob/d699581abc147214438abca70a5b5f06bd57bdd1/SUPPORT.md?plain=1#L3-L5)

- curl has no `SUPPORT.md` (we found none in the root, `docs/` or `.github/` at the commit used here). It answers the commercial question in [its README](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/README.md?plain=1#L40-L43) and in its governance file. Problem solved (our reading): a company learns that the project will not sell help, and who will.

```text
The curl project does not do or offer commercial support. It only hosts
mailing lists, runs bug trackers etc to facilitate communication and work.
```

[Source](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L61-L62)

Upkeep: Node.js tells readers to use a currently supported version and [links the release schedule instead of listing versions](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/.github/SUPPORT.md?plain=1#L3-L5). Inference: this is why its file does not need an edit at each release. We found no tool that checks whether listed channels still exist, and no step that edits `SUPPORT.md` in the 34 release documents described under [SECURITY upkeep](#upkeep-2). We found no project that wrote down why it removed the file.

## GOVERNANCE.md

### Purpose

Who decides, how, how people get and lose roles, and how these rules change. It answers disputes and lets an adopter judge whether one company or person controls the project. How to send a patch stays in `CONTRIBUTING.md`.

It is rare: a [search of 8,000 repositories](https://arxiv.org/pdf/2603.24879#page=3) (1,000 per licence type, ordered by stars) found a governance file in 72 (0.90%). Among [54 with content](https://arxiv.org/pdf/2603.24879#page=4), all 54 described the organisation and its roles and 53 (98%) described decision making. The authors report ["role drift"](https://arxiv.org/pdf/2603.24879#page=1): the same title carries different duties in different projects, and different titles describe similar duties. Inference: define each role; do not rely on the title. Limit: a file-name search on popular repositories.

### Who reads it by machine

It is not in GitHub's [list of default community health files](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L58-L78). CLOMonitor does look for it, in its [set of checks for community repositories](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L46-L55): it passes on [`governance*` in the root or `docs/`, or a README heading or link](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L202-L225). The listed paths do not include `.github/`. A project can declare a check [not applicable in `.clomonitor.yml`, but must give a reason](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L80-L84). We found no tool that reads the rules inside the file.

### Structure to copy

CNCF offers [three templates](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE.md?plain=1#L13-L28): maintainer council, elected steering committee, subprojects. The [maintainer version](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE-maintainer.md?plain=1#L10-L18): Values, Maintainers, Becoming a Maintainer, Meetings, CNCF Resources, Code of Conduct Enforcement, Security Response Team, Voting, Modifying (plus the closing section described below). Its contents list:

```text
- [Values](#values)
- [Maintainers](#maintainers)
- [Becoming a Maintainer](#becoming-a-maintainer)
- [Meetings](#meetings)
- [CNCF Resources](#cncf-resources)
- [Code of Conduct Enforcement](#code-of-conduct)
- [Security Response Team](#security-response-team)
- [Voting](#voting)
- [Modifications](#modifying-this-charter)
```

[Source](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE-maintainer.md?plain=1#L10-L18)

Near its end it lists [signals that the model needs to change](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE-maintainer.md?plain=1#L178-L187), such as decisions stalling or one company holding most seats.

CNCF also lists [anti-patterns seen in reviews](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE.md?plain=1#L52-L70), two of which leave traces a script could check (inference):

```text
* **Documented-but-never-used governance:** A GOVERNANCE.md exists but has
  never been exercised. No evidence of elections held, maintainers added
  or removed, or votes taken.

* **Governance/code divergence:** CODEOWNERS, branch protection rules, or
  repository permissions do not match the roles described in governance
  documents.
```

[Source](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE.md?plain=1#L60-L66)

CNCF ships the role ladder (community participant, contributor, organisation member, reviewer, maintainer) as a separate file. Each role in the CNCF [`CONTRIBUTOR_LADDER.md`](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/CONTRIBUTOR_LADDER.md?plain=1#L26) has Responsibilities, Requirements and Privileges.

### Decision rules

- **Lazy consensus**: silence means yes after a stated wait. Apache's example: ["if no-one objects within three days"](https://github.com/apache/www-site/blob/cd666053897765bd3fd27f440618f54d2309fac0/content/foundation/voting.md?plain=1#L150-L151). It [cannot be used for code changes where review is required before commit](https://github.com/apache/www-site/blob/cd666053897765bd3fd27f440618f54d2309fac0/content/foundation/voting.md?plain=1#L153-L154).
- **Veto**: in Apache, a -1 on a code change [cannot be overruled, but is invalid without a technical reason](https://github.com/apache/www-site/blob/cd666053897765bd3fd27f440618f54d2309fac0/content/foundation/voting.md?plain=1#L132-L138).

### Variations

**One leader, written down, with succession.** curl says it is a [BDFL project (one person has the final word) by convenience](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L11-L20) and has a section on [what happens after him](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L203-L216). Solves: the undocumented single point of failure.

```text
This setup has been used due to convenience and the fact that it has worked
fine this far. It is not because someone thinks of it as a superior project
leadership model. It also only works as long as Daniel manages to listen in to
what the project and the general user population wants and expects from us.
```

[Source](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L17-L20)

**Elected council with a company cap.** Python records decisions as PEPs (Python Enhancement Proposals: numbered design documents). Its 5-person council allows [at most 2 members from one employer](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L152-L156), has a [new election after each feature release](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L130), and is told to [use its powers as little as possible](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L82-L87). Removing a core team member against their will needs a two-thirds majority, so [4 of 5 votes](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L169-L178) when all five vote. The stated problem behind the employer cap: "the mere appearance of any one company dominating Python development could itself be harmful and erode trust".

```text
The council should look for ways to use these powers as little as
possible. Instead of voting, it's better to seek consensus. Instead of
ruling on individual PEPs, it's better to define a standard process
for PEP decision making (for example, by accepting one of the other
801x series of PEPs). It's better to establish a Code of Conduct
committee than to rule on individual cases. And so on.
```

[Source](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L82-L87)

### Upkeep and when not to have it

Python's governance file splits its own upkeep in two. Rule changes need a [two-thirds majority in a two-week vote of the core team](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L303-L307). The list of current council members and past elections [needs no vote](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L309-L311), and the trigger for changing it is the [election after each feature release](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0013.rst?plain=1#L130). Problem solved (our reading): facts stay current without a vote. The CNCF template also asks for a [two-thirds maintainer vote](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE-maintainer.md?plain=1#L189-L192); its staleness signs are the two anti-patterns quoted above.

A warning against adding it for show: CNCF names ["Practice period shortcuts"](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/GOVERNANCE.md?plain=1#L68-L70), meaning a project adopts complex governance, such as an elected steering committee, immediately before applying to move to a higher CNCF level, without showing a period of active use.

Two cases of dropping or replacing the file:

- **Dropped as redundant.** Cloud Foundry [removed `toc/GOVERNANCE.md`](https://github.com/cloudfoundry/community/pull/398) in 2022: its Technical Oversight Committee agreed the content "is adequately covered elsewhere, and the file is now surplus to requirements". The removed file was headed as a governance model proposal.
- **Replaced by a pointer.** The KubeStellar Console subproject cut its file to [a few lines that link to the parent project](https://github.com/kubestellar/console/blob/293cbfca7c5328e7d84e0ba3e111ac5ec3137d04/GOVERNANCE.md?plain=1#L1-L5). The [commit](https://github.com/kubestellar/console/commit/293cbfca7c5328e7d84e0ba3e111ac5ec3137d04) makes that repository "the canonical location for all subproject governance files".

## MAINTAINERS and OWNERS

### Purpose

The map from a path to the people responsible. In the examples here, `MAINTAINERS.md` is a readable roster (the kernel's `MAINTAINERS` is also read by a script). `OWNERS` files are per-directory and drive review bots. `CODEOWNERS` (out of scope) is GitHub's own routing file.

### Who reads it by machine

| Format | Reader |
|---|---|
| Kubernetes `OWNERS` (YAML) | [Prow](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L5-L7), the project's bot. It [suggests reviewers, records `/lgtm` and `/approve`, and merges](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L175-L207), and a plugin [labels a PR invalid if it changes these files so they list someone who is not a collaborator of the organisation](https://github.com/kubernetes-sigs/prow/blob/6bd4a074dfe4dedbd4d4e2339abb69ef08e1d730/pkg/plugins/verify-owners/verify-owners.go#L69) |
| Chromium `OWNERS` (plain list) | [Gerrit and `git cl owners`](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L104-L105), the code review tools |
| Linux `MAINTAINERS` (tagged records) | [`get_maintainer.pl`](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L220-L229) |
| Node.js README lists | [Inactivity script](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/tools/find-inactive-collaborators.mjs#L56) |

GitHub itself does not list `MAINTAINERS` or `OWNERS` among its [supported community health files](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L58-L78). CLOMonitor does check, for [code repositories](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L9-L14): it passes on [`maintainers*`, `owners*` or `codeowners*` in the root or `docs/` (`.github/` only for `codeowners*`), or a README heading or link](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L227-L255). It checks that the file or reference exists, not who is listed.

### Structures to copy

Kubernetes, with inheritance from parent directories:

```text
approvers:
  - alice
  - bob     # this is a comment
reviewers:
  - carol
  - david   # this is another comment
  - sig-foo # this is an alias
```

[Source](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L54-L60)

Also: [`emeritus_approvers`](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L104-L107) (former approvers, who can no longer approve), [`filters`](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L65-L66) (different owners for files matching a pattern), [`no_parent_owners`](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L39) (do not inherit from parent directories), and a root [`OWNERS_ALIASES` for groups, chosen over GitHub Teams because team changes are not publicly auditable](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L147-L148).

Chromium's `OWNERS` format has [`per-file` rules (owners for files matching a pattern), `file://` includes (reuse another owner list) and `set noparent` (stop inheriting from parent directories)](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L218-L253). `git cl owners` [shows the comment after an owner's address](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L205-L212), so it can carry instructions such as "Only for the frobinator".

Linux records carry more than names. The legend:

```text
	S: *Status*, one of the following:
	   Supported:	Someone is actually paid to look after this.
	   Maintained:	Someone actually looks after it.
	   Odd Fixes:	It has a maintainer but they don't have time to do
			much other than throw the odd patch in. See below..
	   Orphan:	No current maintainer [but maybe you could take the
			role as you write your new code].
	   Obsolete:	Old code. Something tagged obsolete generally means
			it has been replaced by a better system and you
			should be using that.
```

[Source](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/MAINTAINERS#L11-L20)

Other keys: `M` maintainer, `R` reviewer, `L` list, `F`/`X`/`N` included, excluded and regex paths, `P` link to a subsystem guide. The **status field** is the idea to take: in the file checked, records included 836 Supported, about 2,330 Maintained, about 100 Odd Fixes and about 150 Orphan (counted from `S:` lines). Inference: saying "orphan" is better than listing a name that never answers.

CNCF `MAINTAINERS.md`: a table of [name, handle, employer, plus an emeritus table with date](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/MAINTAINERS.md?plain=1#L6-L18), with [employer updates due within 30 days](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/MAINTAINERS.md?plain=1#L24), because CNCF uses them to assess how many organisations a project depends on.

### Removal rules compared

The thresholds differ from one quarter to 12 months (curl names no period), and so does who starts the removal.

| Project | Inactive means | Process |
|---|---|---|
| [Kubernetes OWNERS](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L131-L134) | under 10 recorded contributions in a year (the guide adds: and under 10 PR comments) | [reviewers removed, approvers moved to `emeritus_approvers`](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L126-L128) |
| [Kubernetes org membership](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/community-membership.md?plain=1#L228-L230) | no contributions in 12 months | [removed, then must apply again](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/community-membership.md?plain=1#L216-L219); someone who only makes non-code contributions and was removed by mistake [can open an issue](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/community-membership.md?plain=1#L232-L234) |
| [Node.js](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/GOVERNANCE.md?plain=1#L75-L77) | 12 months without authoring or approving a landed commit | no reason given for the limit. Weekly job opens the PR; [return by issue, one week, no vote](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/GOVERNANCE.md?plain=1#L341-L346), after an identity check; passes if no steering committee (TSC) member objects |
| [OpenTelemetry](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L7) | 4 months without role-specific actions | monthly job opens PR; [wait 14 days](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L113), or less if the flagged people agree or are known to be gone |
| [Chromium](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L170-L174) | misses owner duties for over a quarter, while not on leave | no reason given for the quarter. 4-week notice; lands at once if the person agrees, else [5 working days and 3 approvals with no objection](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L176-L188). A [script also removes long-inactive owners, so that code review is not slowed](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L190-L196), who can re-add themselves after a long leave |
| [curl](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L93-L101) | stops being active | push rights removed "at some point", [for security and so the list matches who actually pushes](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/GOVERNANCE.md?plain=1#L95-L98); "not a punishment" |

Two details worth copying. OpenTelemetry does not count [comments on the removal PR itself as activity](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L50), which "prevents members from staying active solely by reacting to the PR that proposes their transition". Its job also [removes the person from `security-insights.yml` contacts](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L101), and the removal PR carries an [off-boarding checklist](https://github.com/open-telemetry/community/blob/900c7c74ffa3af3e016e61ff7060a23394d7d5fe/move-to-emeritus.md?plain=1#L115-L120) (teams, private chat channels, package publishing rights). Inference: this stops access from outliving the listing.

Chromium forbids a common workaround, marking yourself slow so that people stop asking:

```text
  * Have the bandwidth to contribute to reviews in a timely manner. If the load
    is unsustainable, work to expand the number of owners. Don't try to
    discourage people from sending reviews, including writing "slow" or
    "emeritus" after your name.
```

[Source](https://github.com/chromium/chromium/blob/7a1d22444b809e1094b5f1d78792d98332c99e44/docs/code_reviews.md?plain=1#L139-L142)

### Upkeep and staleness signals

Kubernetes lists [bad signs](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/owners.md?plain=1#L317-L322): directories that fall through to root, one person as both reviewer and approver, files untouched for over 6 months, non-members listed. Inference: all four can be checked by script. The kernel's `--self-test` also warns on [records with no status, no contact or no file pattern](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/scripts/get_maintainer.pl#L744-L750).

### When not to have it

Inference: do not keep both a roster and `CODEOWNERS` by hand with the same data; generate one, or check them against each other. We found no project that wrote down why it dropped a roster file.

## Related file types worth knowing

| File | What it adds | Source |
|---|---|---|
| `AI_POLICY.md` | AI rules in their own file. Ghostty's `CONTRIBUTING.md` [links to it](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/CONTRIBUTING.md?plain=1#L25-L30) and calls reading it "very important" | [Ghostty](https://github.com/ghostty-org/ghostty/blob/44d45fd828674ec65077366c9aa725a7e4741c71/AI_POLICY.md?plain=1#L3) |
| Maintainer Entry Profile | Per-area expectations: overview, extra checklist, deadlines, review cadence | [Linux](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/maintainer/maintainer-entry-profile.rst?plain=1#L6-L93) |
| `REVIEWING.md` | Who may review, and how reviewers protect themselves | [CNCF](https://github.com/cncf/project-template/blob/e66ba44f724d00f66c84932593c5a229fee3564b/REVIEWING.md?plain=1#L5-L48) |
| Triage guide | Labels, priorities, time limits, auto-closing | [Kubernetes](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/issue-triage.md?plain=1#L214-L264) |
| Release process | Who may release, and the steps, including a [changelog step](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/releases.md?plain=1#L450-L477) | [Node.js](https://github.com/nodejs/node/blob/cdaf496f2b30e0b4d103d59ae54615293fc44e9a/doc/contributing/releases.md?plain=1#L40-L165) |
| Organisation `.github` repository | One default for all repositories without their own file | [GitHub](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L3) |

The Maintainer Entry Profile section on [review cadence](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/maintainer/maintainer-entry-profile.rst?plain=1#L87-L91) exists because "One of the largest sources of contributor angst is how soon to ping after a patchset has been posted without receiving any feedback." It tells the contributor how long to wait and how to follow up.

Organisation defaults have a catch: they [do not appear in the file browser or history of each repository and are not in clones or packages](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L37). Inference: an agent working in a clone cannot see them. Also, a repository with its own valid issue templates or configuration in `.github/ISSUE_TEMPLATE` [uses nothing from the default `ISSUE_TEMPLATE` folder](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file.md?plain=1#L35).

## Disagreements and weak spots

- **Trailers for AI**: `Assisted-by` (LLVM), forbidden (Kubernetes), `AI-used-for` without model names (QEMU), for-profit brand names discouraged in commit messages (Node.js). Read the target project's rule.
- **AI-written documentation**: Rust bans it. LLVM [allows it after human review](https://github.com/llvm/llvm-project/blob/5c51be774cc907ead289617d94b14b42da54f969/llvm/docs/AIToolPolicy.md?plain=1#L106-L108).
- **Private or public reporting of AI-found bugs**: Linux [lets reporters treat them as public but never publish the reproducer](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L208-L216). curl asks for [LOW and MEDIUM to be public](https://github.com/curl/curl/blob/478551d47db8c48e37972dcbd70b2617b7d25a78/docs/VULN-DISCLOSURE-POLICY.md?plain=1#L63-L69), so only higher severities stay private.
- **Policy effect**: the comparison study found no detectable change in PR flow after adopting AI policies, while curl's maintainer reports that closing the intake for a month relieved the team (above). These measure different things. The study grouped policies by how strict they are, not by whether anything enforces them.
- **Evidence is thin** for this whole family. The studies are about content and correlation. No study found here measures whether a `CODE_OF_CONDUCT.md`, `SUPPORT.md` or `SECURITY.md` changes outcomes.
- **Several sources are preprints** (the arXiv papers cited for AI rules and context files); they may change.

## Candidates for CEK

CEK facts below were checked in this worktree on 2026-12-25. All proposals are inference.

| # | Change | CEK today | Cost | Evidence |
|---|---|---|---|---|
| 1 | Fix the dead import: `@README` in `CLAUDE.md` matches no file. Do **not** just change it to `@README.md` | `CLAUDE.md:5` says `See @README ... and @CONTRIBUTING.md`; only `README.md` exists, and in the session that wrote this report its text was not loaded, while `CONTRIBUTING.md` was present | One line. `README.md` is about 44,500 characters, above the [40,000-character warning for a loaded file on a 200K context window](https://code.claude.com/docs/en/memory); write a plain link instead | Claude Code docs |
| 2 | Correct the manifest example in `CONTRIBUTING.md`, or delete it and link a real `plugin.json` | `CONTRIBUTING.md:41-86` shows `plugin.json` at the plugin root with `tokens`, `commands`, `skills`. Real manifests are in `.claude-plugin/` and none has those keys; no plugin has a `commands/` directory (the `CLAUDE.md` structure tree still shows one). The file is imported into every agent session | Small edit | [Drift study of 53 projects](#upkeep-1) (Elazhary et al.); here the drift reaches agents directly |
| 3 | `git` plugin: before commit or PR, read `CONTRIBUTING.md`, `AI_POLICY.md` and the PR template of the target repository; follow its trailer and disclosure rules; stop and tell the user if AI contributions are banned | `plugins/git/skills/create-pr/SKILL.md` uses `.github/pull_request_template.md` only; a search of the `commit` and `create-pr` skills found no mention of contribution or AI rules | About 10 lines per skill. Stopping relies on the agent obeying, which the benchmark shows is weak; a hook would be stronger | RepoComplianceBench |
| 4 | Continuous-learning plugin: a routing table for where a learning goes. Human rule of contribution to `CONTRIBUTING.md`; agent-only habit to `CLAUDE.md`; reporter rule to `SECURITY.md`; never copy README content into agent files | `plugins/reflexion/skills/memorize/SKILL.md` writes insights to `CLAUDE.md` only | One table in the new plugin's prompt | AGENTS.md study; Rust's humans-first rule |
| 5 | Same plugin: check the project's AI policy before editing human-facing docs, and put a human review step on those edits | `plugins/reflexion/skills/memorize/SKILL.md:141` onwards says where to write inside `CLAUDE.md`; a search of that file found no mention of a project's contribution or AI rules | Small | Rust bans AI-written docs; LLVM requires human review |
| 6 | `docs:update-docs`: script the checks of claims in docs against the repository (paths exist, manifest keys match, imports resolve, links work) | `plugins/docs/skills/update-docs/SKILL.md` already asks the agent to check links and references (lines 124, 174, 284) and lists "Automated checks for broken links" (line 620). It asks nothing about file paths, manifest keys or `@` imports, and ships no script | A short script for paths, manifest keys, imports and links | Candidates 1 and 2 are real examples; kernel `--self-test` |
| 7 | `docs:update-docs`: add `SECURITY.md`, `SUPPORT.md` and location precedence (`.github/`, root, `docs/`) to discovery | The discovery `grep` at lines 65 and 363 matches only `README`, `CHANGELOG`, `CONTRIBUTING`, `docs/` | Two lines | GitHub docs |
| 8 | CEK's own repository: add a short `SECURITY.md` and an AI section in `CONTRIBUTING.md` | No `SECURITY.md`, `CODE_OF_CONDUCT.md` or PR template found; `CONTRIBUTING.md` has no AI rule | Small; the maintainers must choose the rules. Plugins run hooks on users' machines (`plugins/reflexion/hooks/hooks.json`), which is the reason for a private report channel | curl, Django, Electron structures |

## What could not be verified

- Conventions for READMEs in monorepos: no official source or study was looked up. The per-package advice is inference from registry behaviour.
- A scheduled review or owner for `CONTRIBUTING.md` or `SUPPORT.md`: none found in the files we read. We did not search for CI jobs that lint them.
- Release steps that edit `SECURITY.md`: none found in 34 release documents, which is a small, hand-picked set.
- Why the compliance study's printed percentages after the reply do not all match its counts. Its prose also gives different unaided figures for verification (52%, 37%) than its Table 1 (54%, 42%); the report uses the table.
- Which other tools besides those cited read these filenames. In particular, whether any coding agent other than through imports loads `README.md` or `CONTRIBUTING.md` automatically; the benchmark indicates agents mostly do not open policy files.
- The effect of GitHub's PR limits and restrictions; they are recent and no study was found.
- How often codes of conduct are enforced. One search found no measurement; a CSCW 2021 paper on conduct discussions was located but not opened.
- Current state of curl's intake after August 2026 beyond the policy file at the pinned commit.
- Whether Ghostty's vouch system reduced bad PRs; no data found.
- How Django and Linux apply their rules for ignoring bad reports in practice.
- Kernel record counts are line counts of `S:` fields, not a parsed database.
- We found no project that wrote down why it removed a README, code of conduct, security policy or roster file, and no `SUPPORT.md` removal either. We did not search project histories systematically.
- The two `GOVERNANCE.md` removal cases come from one web search for `remove GOVERNANCE.md` and GitHub commit searches for `remove GOVERNANCE.md`, `delete GOVERNANCE.md` and `replace GOVERNANCE.md` (first 30 results each). We did not check whether either project later restored the file.
- Why Ruby keeps its code to four rules: the page gives no reason.
- The tldraw announcement is a GitHub issue, so it cannot be pinned to a commit and may be edited later.
- Paper numbers come from text extracted from the PDFs. Values shown only in charts were not read.
- `WebSearch` summaries were used only to find sources. Claims above rest on the files and pages opened.

## Link and quote check

Run on 2026-12-25, after the last edit. All checks passed except as stated.

| Check | Result |
|---|---|
| Links | 320 links to 119 unique pages, 0 failed |
| GitHub line anchors | 276, all inside the file's length |
| PDF page anchors | 28, all pages exist |
| Section links inside this report | 5, all resolve |
| Verbatim blocks | 26 of 26 found in their source (within the cited lines where lines are given) |
| Adapted blocks, no verbatim claim | 3 |
| Quoted phrases in running text | 68: 60 found in a source linked beside them, 2 in a source linked elsewhere in the report, 6 are not quotes of an outside source (five are our own wording, one quotes this repository's `update-docs` skill) |

The script shows that a link opens and that quoted words exist. It does not show that a paraphrase is faithful; that was checked by reading the cited lines.
