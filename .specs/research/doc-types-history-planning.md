# History and planning documentation files

Researched 2026-12-25. Step two of a five-step set on project documentation.

## Scope

Covered: `CHANGELOG.md` / `HISTORY.md` and release notes, `RELEASING.md` and release checklists, `UPGRADING.md` / `MIGRATION.md`, `ROADMAP.md`, `TODO.md`, and related types found on the way (deprecation lists, support-window tables, known-bugs files, news fragments, news for people who already installed you).

Not covered: README, CONTRIBUTING, SECURITY, GOVERNANCE and MAINTAINERS are in [the community and governance report](doc-types-community-governance.md). Plan files that an agent keeps during one task are in [planning-with-files](planning-with-files.md) and [gsd-core-workflow](gsd-core-workflow.md). Architecture, decision records, operations and postmortems, and specs (PRD, RFC, plans) belong to the later steps.

Terms used throughout:

- **Release**: a published version. **Upgrade**: moving your project to a newer release of something you depend on.
- **PR** (pull request): a proposed change waiting for review. **CI**: the checks a server runs on every PR.
- **Breaking change**: a change that makes working user code or setups stop working.
- **Deprecation**: a warning that a feature still works but will be removed or should not be used.
- **SemVer**: version numbers `major.minor.patch`; breaking changes raise `major`.
- **Fragment**: a small file holding one changelog entry, added by the PR that makes the change.
- **Codemod**: a script that rewrites source code automatically.
- **Agent**: an AI tool that reads files and edits code. **Skill**: a folder of instructions an agent loads for one kind of task.
- **Front matter**: a short settings block between `---` lines at the top of a file. **ChatOps**: running automation by typing commands in comments.
- **CVE**: a public ID number for one security flaw.
- **LTS** (long-term support): a release that gets fixes for longer than usual.

The "Solves:" lines are our reading of the problem, unless the source states it.

## Most valuable findings, ranked

1. **Update tools find your changelog by its filename, and they disagree on which names count.** Dependabot (GitHub's bot that opens pull requests to update your dependencies) looks for names that start with [`changelog`, `news`, `changes`, `history`, `release`, `whatsnew`, `releases`](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L35). Renovate (another such bot) uses a [filename pattern](https://unpkg.com/changelog-filename-regex@2.0.1/index.js) that accepts `CHANGELOG`, `CHANGES`, `HISTORY`, `RELEASES` and `RELEASE_NOTES` but, on our test of the pattern, not `NEWS.md`, `WHATSNEW.md` or `UPGRADING.md`. For upgrade guides, Dependabot looks only for a file named [`upgrade.md` (any case), on major version bumps](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L299-L307). `UPGRADING.md` and `MIGRATION.md` do not match, so a break written only there may never reach the upgrade PR (inference). There is one way around the changelog names: if the package registry gives Dependabot a changelog URL that opens on GitHub, it [uses that file first, whatever its name](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L113-L116). This does not apply to upgrade guides.
2. **Keep a Changelog, the usual template, had a [major revision in June 2026](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/CHANGELOG.md?plain=1#L16-L19).** Version 2.0.0 [recommends ordering the sections by urgency, `Security` first and `Added` last](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L48-L59), adds a `**Breaking:**` marker, gives a brief for coding agents, and advises [against making a changelog edit a required CI check on every change](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L219). Version 1.1.0 [listed `Added` first](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/1.1.0/index.html.haml#L58-L77).
3. **Teams disagree on whether every PR needs an entry.** Kubernetes [labels a PR `do-not-merge` until it has a note or says `NONE`](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/release-notes.md?plain=1#L87-L103). Apache Airflow tells authors of its fragments: ["Do not add one by default."](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L489-L490). Ordinary changes still reach its release notes, which are [built from commit titles](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L445-L448). Our reading: an explicit way to say "nothing for users" serves both sides.
4. **Upgrade guides are now shipped as agent instructions.** [Next.js has an experimental command](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/docs/01-app/02-guides/upgrading/agent-upgrade.mdx?plain=1#L66-L72) that hands the matching guides to a coding agent, [Laravel serves the upgrade as a prompt](https://github.com/laravel/boost/blob/3085c83c34016723b1e4a520bdc4b8cad9e0730c/src/Mcp/Prompts/UpgradeLaravelv13/upgrade-laravel-v13.blade.php#L1-L13), and [the AI SDK publishes a migration skill](https://github.com/vercel/ai/blob/731e76e439cce73d988f1bfee2e9ceea47f5e802/skills/migrate-ai-sdk-v6-to-v7/SKILL.md?plain=1#L1-L18). In one benchmark, the most frequent failure label for agents upgrading a dependency was [an unfinished migration](https://arxiv.org/pdf/2608.30300#page=2).
5. **A good release document turns into a program.** CPython's release steps are mostly run by a script that [remembers which tasks are done](https://github.com/python/release-tools/blob/d106d94860d4302c0c8887bb26ba3eb1017dc4d4/run_release.py#L214-L225), so a stopped release resumes. Kueue's checklist is [an issue template with many steps run as chat commands](https://github.com/kubernetes-sigs/kueue/blob/48134195f871750f3274c47794605e682c3b5000/.github/ISSUE_TEMPLATE/NEW_RELEASE.md?plain=1#L23-L40).
6. **Say how likely a breaking change is to affect the reader.** Laravel tags each upgrade item with [`Likelihood Of Impact`](https://github.com/laravel/docs/blob/e53aa7b71f4c66be6412ee2f7c64c09819a607b6/upgrade.md?plain=1#L93-L99). GitLab's deprecation files have a `check_impact` field for a [link with concrete steps to check whether you are affected](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/data/deprecations/templates/example.yml#L34). Its sources conflict on whether to fill it: the template lists the field under `REQUIRED FIELDS`, the [guidelines mark it as not required](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/deprecation_guidelines/_index.md#L148).
7. **Some projects deleted the changelog or refused the roadmap, and wrote down why.** The reasons repeat: a second copy that drifts, and extra upkeep. containerd keeps a `ROADMAP.md` that points to the tracker and says [such files "quickly become out of date"](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/ROADMAP.md?plain=1#L3-L5).
8. **A `TODO` can be made to fail the build.** Rust [rejects `TODO` in merged code and asks for `FIXME` for notes that stay (a file can opt out)](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/tools/tidy/src/style.rs#L530-L545). A lint rule can make a TODO [expire on a date (an option that is off by default) or a package version](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L24-L31).

## Which file answers which question

The last column is our judgement.

| File | Reader and moment | Question | Often confused with | Have it when |
|---|---|---|---|---|
| `CHANGELOG.md` / `HISTORY.md` | User or upgrade tool, before upgrading | What changed in each version? | Git log, release announcement | Others install your software by version |
| Release notes | User, when one release appears | What matters in this release? | The changelog | Releases are announced |
| `RELEASING.md` / checklist | The person releasing | What do I do, in what order? | CI release config | Any step is manual |
| `UPGRADING.md` / `MIGRATION.md` | User, while upgrading | What must I change in my own code? | The changelog | A release can break callers |
| `ROADMAP.md` | Adopter or contributor, before committing effort | Where is this going, what will not happen? | Issue tracker, milestones | Someone will keep it true |
| `TODO.md` / TODO comments | Contributor or agent, while working | What is left to do here? | Issue tracker, task plans | Work is local and short-lived, or there is no tracker |

## CHANGELOG, HISTORY and release notes

### Purpose

Keep a Changelog defines a changelog as ["a curated, chronologically ordered list of the notable changes for each version of a project"](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L15). Its line between the two forms: the changelog is [the complete, ongoing record; release notes are an announcement for one release](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L177), written from it. A short upgrade note can sit in the entry; [longer steps belong in a migration guide or the release notes](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L100). Known bugs are not a type of change, because [they are discovered, not changed: note them on the affected version or in the issue tracker](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L88).

`HISTORY.md`, `NEWS` and `RELEASES.md` are [other names for the same file](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L156). We found no project that gives `HISTORY.md` a different job.

### Who reads it by machine

| Tool | Behaviour |
|---|---|
| Dependabot | First uses the [changelog URL from the package registry](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L138-L152), if there is one and it opens on GitHub. Otherwise tries its name list in order; a file matches when its name starts with the word. With several matches for one name it [prefers the file that mentions the old or new version, else the largest](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L196-L213). It [skips `.sh` and `.json` files and files under 100 bytes or over 1,000,000](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L182-L191). It looks in the root, in the package's own folder in a multi-package repository, and on GitHub [inside root folders whose name contains `doc`](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L329-L344). The pull request quotes [only the first 50 lines](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/pull_request_creator/message_builder/metadata_presenter.rb#L294-L300) of the relevant part, then `(truncated)`. |
| Renovate | Reads [hosted releases and changelog files and puts the matching versions in the PR body](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/docs/usage/key-concepts/changelogs.md?plain=1#L10-L17). On GitHub it looks [in the package's source folder first, else in the root](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/lib/workers/repository/update/pr/changelog/github/source.ts#L129-L143), and prefers [`.md`, then `.txt`](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/lib/workers/repository/update/pr/changelog/common.ts#L11-L16) over files such as `CHANGELOG.json`. A version is found when [its heading contains it, or, in a monorepo (many packages in one repository), when a line in the section holds both the package name and the version](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/docs/usage/key-concepts/changelogs.md?plain=1#L74-L75) (the code also [wants a date in that heading](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/lib/workers/repository/update/pr/changelog/release-notes.ts#L465-L482)). Once the fetched text reaches the platform's size limit for a PR body ([50,000 characters on GitHub](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/lib/modules/platform/github/index.ts#L168)), [older versions get only a compare link](https://github.com/renovatebot/renovate/blob/99f69fb2c2c534ee34e1691f4f1630a1368edb7c/lib/workers/repository/update/pr/changelog/release-notes.ts#L571-L619). |
| Python package metadata (project links shown on PyPI, the package index) | The labels `changelog` and `releasenotes` mean [different things: the comprehensive log and the curated notes](https://github.com/pypa/packaging.python.org/blob/df6a126d329939bde65b3b4049d3fcdd4fd150ea/source/specifications/well-known-project-urls.rst?plain=1#L117-L122). |
| npm | The [always-included files are `package.json`, README, LICENSE and the entry files](https://github.com/npm/documentation/blob/c8e4e53da08b6b95f1d660b89ceaa7e2f182e1f2/content/cli/v11/configuring-npm/package-json.mdx?plain=1#L259-L265). A changelog is not on that list, so a `files` allow-list can drop it from the package (inference). |
| GitHub | Can [generate notes from merged PRs](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/releasing-projects-on-github/automatically-generated-release-notes.md?plain=1#L19), grouped by labels set in [`.github/release.yml`](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/releasing-projects-on-github/automatically-generated-release-notes.md?plain=1#L45-L50). |
| Claude Code | Its [`/changelog` command browses its own release notes](https://code.claude.com/docs/en/commands.md). We found no mention of a changelog in the [plugin manifest reference](https://code.claude.com/docs/en/plugins-reference.md). |
| CLOMonitor (a repository checker run for CNCF, the Cloud Native Computing Foundation) | Passes on a `changelog*` file (any letter case), a changelog heading or link in the README, or [the last GitHub release body containing "changelog" or "changes"](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L121-L144). The file pattern is [joined to the repository root](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/clomonitor-core/src/linter/checks/util/helpers.rs#L26-L31). |

### Structure to copy

The fixed preamble and version headings from [Keep a Changelog 2.0.0](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L162-L169):

```
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
```

[Source](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L163-L168)

Below it, *adapted* from the rules in the same page:

```text
## [Unreleased]

## [2.0.0] - 2026-06-07
One or two optional sentences on the theme of the release.

### Security
- CVE-YYYY-NNNNN: short summary; link to the advisory.
### Removed
- **Breaking:** <what stops working, and the one-line replacement>
### Changed
### Deprecated
- <feature>, to be removed in <version>.
### Fixed
### Added

[Unreleased]: https://host/project/compare/v2.0.0...HEAD
[2.0.0]: https://host/project/compare/v1.4.0...v2.0.0
```

Rules worth copying, all from 2.0.0:

- [Compare links sit at the bottom](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L130-L140), so each version links to its exact diff.
- To choose between `Fixed` and `Changed`, [ask whether the old behaviour was a bug](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L63-L67).
- [Dependency updates are not a type](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L87): describe the effect on users, or leave them out.
- Say [which interface a break refers to](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L98): command line, library API, file format, configuration.
- A pulled release [stays listed with `[YANKED]`](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L225-L229).

Python's guide for writing one `NEWS` entry (one or two sentences) is the sharpest style rule we found. Entries are [read mainly by users scanning whether an upgrade affects them](https://github.com/python/devguide/blob/bf45ec87b97da082b8c04de0f0fd6fe71a114240/getting-started/pull-request-lifecycle.rst?plain=1#L290-L295):

```rst
* Start with a verb in the imperative mood that says what kind of change
  it is: *Fix*, *Add*, *Remove*, *Deprecate*, *Allow*, *Raise*.
* Name what changed, using :ref:`inline markup <rest-inline-markup>`
  such as ``:func:``, ``:class:`` or ``:mod:``,
  so readers can jump to the documentation.
* Say what a user will notice, and under what conditions.
* Stop.
```

[Source](https://github.com/python/devguide/blob/bf45ec87b97da082b8c04de0f0fd6fe71a114240/getting-started/pull-request-lifecycle.rst?plain=1#L302-L308)

It then lists what to [leave out, including root cause, how the bug was found, tests added, and "this PR"](https://github.com/python/devguide/blob/bf45ec87b97da082b8c04de0f0fd6fe71a114240/getting-started/pull-request-lifecycle.rst?plain=1#L310-L319). Teams differ on tense: Kubernetes [wants past tense](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/release-notes.md?plain=1#L62-L63).

### Variations: who writes the entry, and where

**1. A block in the PR description (Kubernetes).** The template asks a question, not for a file:

````markdown
#### Does this PR introduce a user-facing change?
<!--
If no, just write "NONE" in the release-note block below.
If yes, a release note is required:
Enter your extended release note in the block below. If the PR requires additional action from users switching to the new release, include the string "action required".

For more information on release notes see: https://git.k8s.io/community/contributors/guide/release-notes.md
-->
```release-note

```
````

[Source](https://github.com/kubernetes/kubernetes/blob/d699581abc147214438abca70a5b5f06bd57bdd1/.github/PULL_REQUEST_TEMPLATE.md?plain=1#L51-L61)

No note is needed for [tests, build infrastructure and fixes for unreleased bugs](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/guide/release-notes.md?plain=1#L39-L43). Solves: no file to conflict on, and "action required" is a string a script can pull out (inference).

**2. One fragment file per change.** The shared idea: the PR adds its own file, and the release step merges and deletes them.

| Project | Fragment | "Nothing to report" | Unusual |
|---|---|---|---|
| pip, the Python installer, using towncrier (a [tool that builds the news file from fragments](https://github.com/twisted/towncrier/blob/45614dc351dbb3a0eaeddd7a9fcf614f0c9988a3/docs/cli.rst?plain=1#L148-L155)) | `news/<issue>.<type>.rst` | Add an [empty `.trivial.rst` file, or a maintainer's `skip news` label](https://github.com/pypa/pip/blob/4a58567566995695d5b3ca5c7699316cc92a30c0/docs/html/development/contributing.rst?plain=1#L122-L131) | Entry [should complete "This change will ...", preferably in under 80 characters](https://github.com/pypa/pip/blob/4a58567566995695d5b3ca5c7699316cc92a30c0/docs/html/development/contributing.rst?plain=1#L108-L111). The tool's `towncrier check` fails a branch without a fragment, but [skips itself when the branch edits the news file](https://github.com/twisted/towncrier/blob/45614dc351dbb3a0eaeddd7a9fcf614f0c9988a3/docs/cli.rst?plain=1#L155), which marks a release branch |
| CPython, the main Python interpreter, using blurb ([its fragment tool](https://github.com/python/blurb/blob/2825d8f878aefb11dce191a4ee8fa569ae7059b2/README.md?plain=1#L12-L25)) | `Misc/NEWS.d/next/<area>/<date>.gh-issue-N.<nonce>.rst` | [Docs, tests, and internal changes with no user-visible effect](https://github.com/python/devguide/blob/bf45ec87b97da082b8c04de0f0fd6fe71a114240/getting-started/pull-request-lifecycle.rst?plain=1#L215-L223) need none | A [nonce (a few random characters) in the name keeps it unique across branches](https://github.com/python/devguide/blob/bf45ec87b97da082b8c04de0f0fd6fe71a114240/getting-started/pull-request-lifecycle.rst?plain=1#L277-L280). Solves: [conflicts in one shared news file](https://github.com/python/blurb/blob/2825d8f878aefb11dce191a4ee8fa569ae7059b2/README.md?plain=1#L10-L11) |
| Changesets (a JavaScript versioning and release tool) | `.changeset/*.md` with the [package and `major`/`minor`/`patch` in front matter](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/faq.md?plain=1#L7-L18) | [`changeset --empty`](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/guide/automating.md?plain=1#L73) | The file also decides the version number. Its docs [do not recommend blocking PRs without one](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/guide/automating.md?plain=1#L53), and show the check for teams that want it anyway |
| Go | [files in `doc/next/`, added or edited by the change](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/doc/README.md?plain=1#L5-L15) | Not described | A new API line [requires a matching note file](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/doc/README.md?plain=1#L17-L28), which may hold a `TODO`, ideally naming who will finish it. The release team [lists unfinished notes with `relnote todo`](https://github.com/golang/go/blob/9affd0ffedd88def8409d99a04ac54a53fec1dc1/doc/README.md?plain=1#L55-L62). No reason is stated; inference: a new API cannot ship with its note silently missing |

A changesets file looks like this:

```md
---
"pkg-a": minor
"pkg-b": patch
---

Summary of the change
```

[Source](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/faq.md?plain=1#L11-L18)

Its guidance for the text is [what changed, why if it matters to the user, and how to update their code](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/guide/writing-changesets.md?plain=1#L5-L9).

**3. Fragments only for what readers must act on (Airflow).** In Airflow's core (its provider packages never use fragments), ordinary notes are [built from commit titles](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L445-L448). A fragment (`<PR>.significant.rst`) is for [a behaviour change, a removal, a new default, or migration steps](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L492-L496). Its agent file repeats this rule and says ["When unsure, leave it out"](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/AGENTS.md?plain=1#L160). The guide's reason: most PRs need none, because the notes for ordinary fixes, features and doc changes [come from the commit title](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L445-L448). Our reading: it also keeps out entries nobody needs, which matters more when agents add a file for every change.

**4. Generated from commits.** Solves: no second writing step to forget, and the version number follows from the commits (inference). Conventional Commits, a naming scheme for commit messages, puts the type in the commit message (`fix:`, `feat:`) and marks breaks with [`!` or a `BREAKING CHANGE:` footer](https://github.com/conventional-commits/conventionalcommits.org/blob/7d293dc59e88abc8ce6c6698344d4da518ff3f27/content/v1.0.0/index.md?plain=1#L33-L36). release-please, Google's release bot, keeps a [release PR that updates the changelog as work lands](https://github.com/googleapis/release-please/blob/709df69c70609f7125b44a868e6a0298f512f054/README.md?plain=1#L18-L33). Its useful escape: a wrong entry is fixed after merge by editing the merged PR's body. This [does not work with plain merge commits, and the docs recommend squash merges](https://github.com/googleapis/release-please/blob/709df69c70609f7125b44a868e6a0298f512f054/README.md?plain=1#L122-L140):

```
BEGIN_COMMIT_OVERRIDE
feat: add ability to override merged commit message

fix: another message
chore: a third message
END_COMMIT_OVERRIDE
```

[Source](https://github.com/googleapis/release-please/blob/709df69c70609f7125b44a868e6a0298f512f054/README.md?plain=1#L127-L133)

GitLab is a variant: a commit is listed only if it carries a [`Changelog:` trailer](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/changelog.md#L8-13) (a `Key: value` line at the end of the message), so entries are opted in. Its [inclusion rules](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/changelog.md#L131-151) are worth reading: any database migration needs an entry even behind a disabled feature flag; a regression introduced and fixed within the same release should get none.

**5. A tracking issue per notable change (Rust).** Labelling a PR `relnotes` makes a bot [open an issue where the responsible team or the PR author proposes the note text](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/release/release-notes.md?plain=1#L20-L26). A tool assembles the issues, and the [issue, not the generated file, is the source of truth](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/release/release-notes.md?plain=1#L114-L118). The sweep for missed PRs is mostly about ["catching obvious things", not completeness](https://github.com/rust-lang/rust-forge/blob/b54d5230c94a4c8e8898af182963570d6ec37993/src/release/release-notes.md?plain=1#L78-L80). Solves (our reading): the note can be discussed without blocking the code.

**6. Two levels: complete log and edited story (CPython).** Solves (our reading): completeness and readability stop competing in one file. `Misc/NEWS` is the complete one. "What's New" is edited, and its header [tells contributors not to polish their text](https://github.com/python/cpython/blob/5bcc594ac8bf2f2a025378c432ac0d6024d3b31d/Doc/whatsnew/3.15.rst?plain=1#L9-L24):

```rst
   * This is not a complete list of every single change; completeness
   is the purpose of Misc/NEWS.
```

[Source](https://github.com/python/cpython/blob/5bcc594ac8bf2f2a025378c432ac0d6024d3b31d/Doc/whatsnew/3.15.rst?plain=1#L18-L19)

It also allows a rough marker: add `XXX Describe ...` and [the maintainer researches and writes it](https://github.com/python/cpython/blob/5bcc594ac8bf2f2a025378c432ac0d6024d3b31d/Doc/whatsnew/3.15.rst?plain=1#L26-L33).

**7. News shown only to people already affected.** Debian packages may ship `NEWS.Debian`, which tools [show before the changelogs](https://www.debian.org/doc/manuals/developers-reference/best-pkging-practices.en.html#supplementing-changelogs-with-news-debian-files); it is updated only for important news. Gentoo's news items carry headers such as [`Display-If-Installed`, so only users with that package see them](https://www.gentoo.org/glep/glep-0042.html), are only for important changes that may cause serious upgrade or compatibility problems, and are normally posted for review at least 72 hours before they go live. Solves: a warning nobody reads because it sits among hundreds of routine lines.

**Release notes built from labels.** For projects that only need the announcement, GitHub's generator takes this file ([source](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/releasing-projects-on-github/automatically-generated-release-notes.md?plain=1#L58-L79), shortened):

```yaml
# .github/release.yml

changelog:
  exclude:
    labels:
      - ignore-for-release
[...]
  categories:
    - title: Breaking Changes 🛠
      labels:
        - Semver-Major
        - breaking-change
[...]
    - title: Other Changes
      labels:
        - "*"
```

[Source](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content/repositories/releasing-projects-on-github/automatically-generated-release-notes.md?plain=1#L58-L79)

**Smaller ideas.** Neither project states a reason for these; the problems are our inference. So that a user can tell whether their version has a bug, Claude Code's changelog names the version that introduced a bug, as in [`(regression in 2.1.353)`](https://github.com/anthropics/claude-code/blob/9ec81ab821ef357344c499f9bdaa9d5b55e0950d/CHANGELOG.md?plain=1#L45). The same file has releases whose only line is [`Bug fixes and reliability improvements`](https://github.com/anthropics/claude-code/blob/9ec81ab821ef357344c499f9bdaa9d5b55e0950d/CHANGELOG.md?plain=1#L9-L11) (18 of 470 version sections, our count at the pinned commit). To keep one huge file from growing further (inference), Node.js keeps [one changelog file per major line and forbids adding entries to the root file](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/contributing/releases.md?plain=1#L473-L481), which is [only an index](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/CHANGELOG.md?plain=1#L1-L8).

### Studies

**What goes wrong with release notes** ([Wu et al., 2022](https://arxiv.org/pdf/2203.15592#page=3)). Researchers collected 1,731 GitHub issues with "release note" in the title, active in early 2021, and kept 909 real problem reports from 722 repositories. The category counts add to 980, more than the 909 issues, so the shares are of labels, not issues. The paper [counts change logs used as release notes too](https://arxiv.org/pdf/2203.15592#page=1).

| Problem area | Labels | Share |
|---|---|---|
| Production (automating, planning, rules) | 475 | 48.47% |
| Content | 251 | 25.61% |
| Accessibility (finding the notes) | 173 | 17.65% |
| Presentation | 81 | 8.27% |

Inside Content, [missing information was 133 of 251](https://arxiv.org/pdf/2203.15592#page=4), and missing breaking changes (31) was the largest named gap. Inside Accessibility, [115 of 173 were about finding the notes or wanting them in more places](https://arxiv.org/pdf/2203.15592#page=6), for instance complaints about odd filenames or deep folders. Two authors filtered the issues by hand, and [two labellers and an arbitrator built the categories](https://arxiv.org/pdf/2203.15592#page=10). Limits: [GitHub only, and only titles containing "release note"](https://arxiv.org/pdf/2203.15592#page=10); issues show complaints, not how often notes are fine (our inference).

**How often a break is written down** ([Venturini et al.](https://arxiv.org/pdf/2301.04563#page=7)). The authors ran the tests of 384 randomly sampled npm packages (JavaScript libraries) across their releases. A "manifesting breaking change" is a dependency update that made those tests fail. They found 64. For each, [the first author checked by hand](https://arxiv.org/pdf/2301.04563#page=9) whether any issue report, PR or changelog mentions it. [50 of 64 (78.1%) were mentioned in at least one of the three, 14 (21.9%) in none](https://arxiv.org/pdf/2301.04563#page=17) (the counts are our arithmetic from the percentages). A mention in an issue counts, so 78.1% does not measure changelog completeness. Limits: [npm packages on GitHub only](https://arxiv.org/pdf/2301.04563#page=24), and a break [the tests did not exercise was not seen](https://arxiv.org/pdf/2301.04563#page=24).

### Upkeep

| Trigger | Who | How teams keep it true | How it goes stale |
|---|---|---|---|
| A PR with a user-visible change | Author writes; reviewer checks | PR label gate, `towncrier check`, a bot comment | Lines added only to pass a gate |
| Release | Release manager or script | Move `Unreleased`, or build from fragments | Forgotten entries: Rails' release guide says [commits are often made without one](https://github.com/rails/rails/blob/24b33779f469e9271d594c8460f24876a6f910c1/RELEASING_RAILS.md?plain=1#L31-L35) and has the releaser fill gaps from `git log` |
| Merge conflicts | Contributors | A [`merge=union` setting, then fragment files](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L243-L245) | Rebase fights; [GitLab's stated reason](https://about.gitlab.com/blog/solving-gitlabs-changelog-conflict-crisis/) for moving to one file per entry in 2018 |

Release checks can be narrow and cheap. Prometheus [fails a release-branch PR unless the newest heading names the version in `VERSION` and has a date](https://github.com/prometheus/prometheus/blob/e35825187246efe0da4728c9b1819c4392affcdc/RELEASE.md?plain=1#L155-L158).

For a tool that drafts entries, Keep a Changelog's brief is: [summarize notable user-facing changes, no git log, one of the six types, explain the reason, mark breaks, remove what is not worth reading](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L207-L212), and a human reads it before publishing. If the project uses coding agents, it suggests putting that brief in `AGENTS.md` or `CLAUDE.md`.

### When not to have it

- **Hosted releases already hold the notes.** Three projects removed or froze the file in late 2026. kube-state-metrics: entries had stopped, and [the stale file was "just confusing contributors"](https://github.com/kubernetes/kube-state-metrics/pull/3238). EarthBuild: the file [duplicated the release notes, needed its own lint and drifted](https://github.com/EarthBuild/earthbuild/pull/1175). valkey-glide-php: notes are now drafted from PR titles; the file is [frozen with a pointer, and the agent instructions say not to update it](https://github.com/valkey-io/valkey-glide-php/pull/510).
- **Releases are fully automated.** semantic-release is a tool that picks the version and publishes from commit messages. Its FAQ says committing a changelog [brings the same complexity as committing the version number, and the notes are likely redundant if hosted releases are also configured, which they are by default](https://semantic-release.org/support/faq/). It names exceptions to its no-commit advice, such as packages installed straight from the repository.
- **The counter-argument**: hosted notes [live in the host's database and do not move with the code](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L181). Tools that read files, and agents working offline, lose them too (inference).

## RELEASING.md and release checklists

### Purpose

The answer to "I am releasing today, what do I do?", for the person with the rights to publish. What users should read goes in the changelog; the support policy (which versions get fixes) is a separate page, though one file may hold both. We found no tool that reads `RELEASING.md`: it matches neither Dependabot's name list nor Renovate's pattern (our test), and CLOMonitor's check list has no check for a release procedure. The name matters, though. `RELEASE.md` and `RELEASE-PROCEDURE.md` start with `release`, so [Dependabot can take them for the changelog](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L196-L213) when no earlier name in its list matches (inference from the code).

### Structure to copy

curl's procedure is short and groups steps by place. The first part ([source](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/RELEASE-PROCEDURE.md?plain=1#L9-L21), shortened):

```markdown
## in the source code repo

- edit `RELEASE-NOTES` to be accurate

- update `docs/THANKS`

- update the "past releases" section in `docs/VERSIONS.md`

- make sure all relevant changes are committed on the master branch

[...]
```

[Source](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/RELEASE-PROCEDURE.md?plain=1#L9-L17)

Then `in the curl-www repo`, `on GitHub`, `inform` and `celebrate`. The same file fixes the calendar, which may be moved or interrupted by an extra release: [normally every 8 weeks, with 10 days of bug fixes only, 21 days for features, then 25 days of freeze](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/RELEASE-PROCEDURE.md?plain=1#L64-L82), and lists [coming dates](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/RELEASE-PROCEDURE.md?plain=1#L124-L134).

### Variations

**A named person per release line (Prometheus).** `RELEASE.md` holds a [table of release series, first pre-release date and "release shepherd"](https://github.com/prometheus/prometheus/blob/e35825187246efe0da4728c9b1819c4392affcdc/RELEASE.md?plain=1#L10-L33). The shepherd [owns every pre-release and patch of that minor version](https://github.com/prometheus/prometheus/blob/e35825187246efe0da4728c9b1819c4392affcdc/RELEASE.md?plain=1#L37). An open slot reads `volunteer welcome`, and if nobody is listed for the next release, the last step is to [find a volunteer](https://github.com/prometheus/prometheus/blob/e35825187246efe0da4728c9b1819c4392affcdc/RELEASE.md?plain=1#L212). Solves: "who does the next one?" is answered in the file.

**A team with apprentices (Kubernetes).** Roles have handbooks, and a role lead may pick ["shadows" who should be ready to lead later](https://github.com/kubernetes/sig-release/blob/63bdcf7fa59169abf67e9998ec8ee138ca72334e/release-team/README.md?plain=1#L109-L114). The team lead [must have served two or more cycles, at least one of them as a lead or as the team lead's shadow](https://github.com/kubernetes/sig-release/blob/63bdcf7fa59169abf67e9998ec8ee138ca72334e/release-team/release-team-selection.md?plain=1#L52). The stated aim is to [fill future staffing needs and grow the community](https://github.com/kubernetes/sig-release/blob/63bdcf7fa59169abf67e9998ec8ee138ca72334e/release-team/README.md?plain=1#L111-L113).

**The checklist is an issue (Kueue).** Each release opens an issue from a template. It says [do not remove items](https://github.com/kubernetes-sigs/kueue/blob/48134195f871750f3274c47794605e682c3b5000/.github/ISSUE_TEMPLATE/NEW_RELEASE.md?plain=1#L10-L14), carries hidden step IDs, and the changelog itself lives in the issue body, from which [commands tag and publish](https://github.com/kubernetes-sigs/kueue/blob/48134195f871750f3274c47794605e682c3b5000/.github/ISSUE_TEMPLATE/NEW_RELEASE.md?plain=1#L23-L36):

```markdown
- [ ] Run ChatOps command `/tag-release` on this issue. This will: <!-- step:tag-release -->
  - Extract the changelog from the issue description.
  - Create the release tag at the tip of the release branch.
  - Push the tag upstream (triggers Prow to build and publish staging container image: `us-central1-docker.pkg.dev/k8s-staging-images/kueue/kueue:$VERSION`).
```

[Source](https://github.com/kubernetes-sigs/kueue/blob/48134195f871750f3274c47794605e682c3b5000/.github/ISSUE_TEMPLATE/NEW_RELEASE.md?plain=1#L23-L26)

Prow is the automation that runs Kubernetes CI and chat commands.

Solves: state, evidence and links of one release stay in one place, and a half-done release is visible.

**The checklist is generated (Django).** The how-to explains each step, but releasers [generate the checklist for their exact releases in an admin app](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/howto-release-django.txt#L63-L72), which [also fills announcement and security boilerplate and lets other releasers check the security entries](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/howto-release-django.txt#L67-L71). Our reading: it also avoids misreading one long document that covers alpha, final, patch and security releases.

**The document is mostly a script (CPython).** The release manager's guide says the process is [automated and guided by `run_release.py` as much as possible](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0101.rst?plain=1#L153-L156). The script is a [list of named tasks](https://github.com/python/release-tools/blob/d106d94860d4302c0c8887bb26ba3eb1017dc4d4/run_release.py#L1468-L1486), with progress saved per release tag.

### Release steps are where other docs get updated

This is the most copyable idea: give each doc that goes stale at release time an explicit step.

| Project | Step |
|---|---|
| Node.js | [Replace every `REPLACEME` placeholder in API docs with the version](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/contributing/releases.md?plain=1#L566-L580), written by feature PRs that could not know it; also check deprecation codes |
| Django | [Delete "version added" and "version changed" notes from two releases ago and older](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/howto-release-django.txt#L344-L346); [create the next release-notes file, keeping only headings or a stub](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/howto-release-django.txt#L339-L342) |
| CPython | For a new branch, [open a PR for the supported-releases table](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0101.rst?plain=1#L658-L672) on the download page |
| curl | [Update "past releases" in `docs/VERSIONS.md`](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/RELEASE-PROCEDURE.md?plain=1#L15) |
| Kueue | [A script snapshots the docs for the new version and prunes old snapshots](https://github.com/kubernetes-sigs/kueue/blob/48134195f871750f3274c47794605e682c3b5000/.github/ISSUE_TEMPLATE/NEW_RELEASE.md?plain=1#L47-L52) |

Django also marks text for later deletion inside its docs with a searchable comment, [`RemovedInDjango2028Warning: Remove A.B sections`](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/release-process.txt#L38-L40).

### Upkeep and when not to have it

Trigger: each release. Actor: the releaser. Django states the upkeep rule in the file itself: [whoever changes the process updates the document](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/howto-release-django.txt#L7-L9). Hand-kept dates such as curl's list of coming releases have to be extended by someone (inference). Our reading: the projects above fight drift by generating the checklist (Django), running it as code (CPython) or making it a fresh issue each time (Kueue).

Inference: automation can replace much of it. With release-please, [merging the release PR updates the changelog, tags and creates the release](https://github.com/googleapis/release-please/blob/709df69c70609f7125b44a868e6a0298f512f054/README.md?plain=1#L29-L33), but it [does not publish to package managers](https://github.com/googleapis/release-please/blob/709df69c70609f7125b44a868e6a0298f512f054/README.md?plain=1#L15-L16). We searched for projects that removed the file and found only small repositories, for example [one that replaced it with a one-line description of its release workflow](https://github.com/KerpetenSH/kerpeten/pull/45), with no reason beyond the owner's request. We found no large project that removed the file and gave a reason.

## UPGRADING.md and MIGRATION.md

### Purpose

"I am on version N and want N+1: what must I edit?" The reader is a user with their own code, in the middle of the work. The changelog says what changed; this file says what to do. It is often missing: of 101 Java libraries known to have made breaking changes, [93 had release notes and only 28 also had a migration guide](https://arxiv.org/pdf/2604.24072#page=3) (the study counts a guide only when it is separate from release notes). The libraries come from a published set of 571 breaking changes; the authors [looked through each library's repository and website](https://arxiv.org/pdf/2604.24072#page=2). Limits: Java only, and the count says nothing about how good the guides are (inference).

### Who reads it by machine

Dependabot picks up a file named [`upgrade.md`, in any letter case, under 1 MB, when the major version goes up](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/metadata_finders/base/changelog_finder.rb#L295-L308); with several it takes the largest, and it puts [the first 50 lines](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/pull_request_creator/message_builder/metadata_presenter.rb#L294-L300) in the PR body under [an "Upgrade guide" fold](https://github.com/dependabot/dependabot-core/blob/b6ba589ca30383994116ac28643e89a5012f81f6/common/lib/dependabot/pull_request_creator/message_builder/metadata_presenter.rb#L132-L144). It searches the same folders as for the changelog. It does not match `UPGRADING.md` or `MIGRATION.md`, and neither does Renovate's changelog pattern. So name the file `UPGRADE.md` if you want Dependabot users to see it, or link the guide from the changelog entry.

### Structures to copy

**Rated items (Laravel).** A list of High, Medium and Low impact changes on top, an estimated time, then one block per change. Solves: the guide says [only a portion of the changes may affect your application](https://github.com/laravel/docs/blob/e53aa7b71f4c66be6412ee2f7c64c09819a607b6/upgrade.md?plain=1#L54), so the reader needs to know which to check first. One [real block](https://github.com/laravel/docs/blob/e53aa7b71f4c66be6412ee2f7c64c09819a607b6/upgrade.md?plain=1#L95-L101), shortened:

```markdown
#### Cache Prefixes and Session Cookie Names

**Likelihood Of Impact: Low**

Laravel's default cache and Redis key prefixes now use hyphenated suffixes.
```

[Source](https://github.com/laravel/docs/blob/e53aa7b71f4c66be6412ee2f7c64c09819a607b6/upgrade.md?plain=1#L95-L99)

The block goes on to say who is affected, shows old and new code, and how to keep the old behaviour. At the pinned commit the 13.0 guide has 29 ratings: 2 High, 2 Medium, 14 Low, 11 Very Low (our count).

**Per component (Symfony).** One file per minor version, so a user reads only the hops they make (inference). `UPGRADE-8.0.md` lists, under each component, [one line per change, naming the replacement where there is one](https://github.com/symfony/symfony/blob/8acd3be956c0a662446e0813f3f7080db20b173e/UPGRADE-8.0.md?plain=1#L14-L27). Minor releases should have no significant breaks, and prefix the minor ones [with `[BC BREAK]`](https://github.com/symfony/symfony/blob/8acd3be956c0a662446e0813f3f7080db20b173e/UPGRADE-8.1.md?plain=1#L4-L6). Warnings come first and removal comes at the major version: [8.0 has the features of 7.4 without the deprecated ones](https://github.com/symfony/symfony/blob/8acd3be956c0a662446e0813f3f7080db20b173e/UPGRADE-8.0.md?plain=1#L4-L7), so the advice is to clear all warnings first.

**A check command beside the change (Rails).** The guide adds one section per version pair on top. A good entry names the command that finds affected code, here templates that would newly fail to compile ([source](https://github.com/rails/rails/blob/24b33779f469e9271d594c8460f24876a6f910c1/guides/source/upgrading_ruby_on_rails.md?plain=1#L88-L90)):

```markdown
Run `bin/rails herb:check` to find the templates that fail to compile through Herb. When it reports none, the application is ready for the new default.
```

[Source](https://github.com/rails/rails/blob/24b33779f469e9271d594c8460f24876a6f910c1/guides/source/upgrading_ruby_on_rails.md?plain=1#L90)

Rails also writes a file of [new defaults that you switch on one at a time over several deployments](https://github.com/rails/rails/blob/24b33779f469e9271d594c8460f24876a6f910c1/guides/source/upgrading_ruby_on_rails.md?plain=1#L77-L79), and that you delete at the end.

**Dated operator notes (FreeBSD).** Solves (our reading): people who update weekly find only what is new since last time. `UPDATING` is a list of [`YYYYMMDD:` entries, newest first](https://github.com/freebsd/freebsd-src/blob/be01a00bc38a357db66d71d47e9a8c2d68856bd1/UPDATING#L30-L39), with [a `COMMON ITEMS` section of repeated procedures at the end](https://github.com/freebsd/freebsd-src/blob/be01a00bc38a357db66d71d47e9a8c2d68856bd1/UPDATING#L5-L7). It fits users who follow the main branch and have no version numbers.

### Guides for coding agents

| Project | What ships | Notable rule |
|---|---|---|
| Next.js | `next upgrade --agent`: copies [the relevant guides (for a major upgrade, one per major version crossed) and skills into a temporary folder](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/docs/01-app/02-guides/upgrading/agent-upgrade.mdx?plain=1#L70) and writes a task | The task asks to check for duplicate work, run checks and verify. Page is marked experimental |
| Laravel | A prompt served by the Laravel Boost server, [offered only when the project is on 12.x](https://github.com/laravel/boost/blob/3085c83c34016723b1e4a520bdc4b8cad9e0730c/src/Mcp/Prompts/UpgradeLaravelv13/UpgradeLaravelV13.php#L24-L27) | [Before code changes: a dedicated branch and a baseline test run](https://github.com/laravel/boost/blob/3085c83c34016723b1e4a520bdc4b8cad9e0730c/src/Mcp/Prompts/UpgradeLaravelv13/upgrade-laravel-v13.blade.php#L29-L33), then searches ranked by priority |
| AI SDK | A skill [installed with one command](https://github.com/vercel/ai/blob/731e76e439cce73d988f1bfee2e9ceea47f5e802/content/docs/08-migration-guides/23-migration-guide-7-0.mdx?plain=1#L8-L12), beside [codemods for mechanical changes](https://github.com/vercel/ai/blob/731e76e439cce73d988f1bfee2e9ceea47f5e802/content/docs/08-migration-guides/23-migration-guide-7-0.mdx?plain=1#L34-L41) | The [full guide is the source of truth, the skill is the checklist](https://github.com/vercel/ai/blob/731e76e439cce73d988f1bfee2e9ceea47f5e802/skills/migrate-ai-sdk-v6-to-v7/SKILL.md?plain=1#L8) |

**Codemods run by an agent take defaults nobody chose.** Next.js's codemod command, when [run by an agent or in CI, asks nothing and accepts every default](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/docs/01-app/02-guides/upgrading/codemods.mdx?plain=1#L70), which [includes upgrading React past 18 and turning on Turbopack](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/docs/01-app/02-guides/upgrading/codemods.mdx?plain=1#L41). Flags such as [`--skip-react-upgrade`](https://github.com/vercel/next.js/blob/217d3f3687a4137794e0b8e67ba0c5ac536ad9b3/docs/01-app/02-guides/upgrading/codemods.mdx?plain=1#L39-L40) turn parts off. Inference: a guide for agents should list the choices the person must make first.

The core of the AI SDK skill is worth copying:

```markdown
5. Search for the v6 patterns below, migrate only the code that exists, then run typecheck and targeted tests.

Prefer behavior-preserving changes. [...]
```

[Source](https://github.com/vercel/ai/blob/731e76e439cce73d988f1bfee2e9ceea47f5e802/skills/migrate-ai-sdk-v6-to-v7/SKILL.md?plain=1#L16-L18)

Solves (our reading): a human guide explains options and new features; an agent needs search patterns, a limit on scope (change only what the code uses) and a finish test.

**Evidence** ([DepBench](https://arxiv.org/pdf/2608.30300#page=2), a preprint). The authors took 203 real pull requests where a bot's version bump broke the build or the tests and a person had to repair the code. Ten agent setups repeated each repair, [one run per task, 60 minutes at most](https://arxiv.org/pdf/2608.30300#page=5). The best solved [100 of 203](https://arxiv.org/pdf/2608.30300#page=5). The most frequent failure label was incomplete migration: [460 of 1,262 failed runs (36.5%)](https://arxiv.org/pdf/2608.30300#page=8), several labels allowed per run. The labels came from models, not people: [two LLMs labelled each run (agreement kappa 0.524, where 1 is full agreement) and a third decided disagreements](https://arxiv.org/pdf/2608.30300#page=7). One [example](https://arxiv.org/pdf/2608.30300#page=9): a client library changed its ID type from `int` to `int64`; two agents updated the wrapper but left a helper still returning `int` (shortened from the paper):

```go
expected: []int64([]int64{1})
actual : []int([]int{1})
```

[Source](https://arxiv.org/pdf/2608.30300#page=9)

The authors added a short skill (confirm the version, find migration evidence, search all affected sites, validate): Copilot CLI went from [100 to 115 of 203 and Codex from 99 to 105](https://arxiv.org/pdf/2608.30300#page=10), both on GPT-5.5 (compared with the earlier baseline run). Limits: the skill bundles several things, so the gain cannot be credited to reading migration docs; we found no run comparing "guide given" with "no guide"; and the authors warn that [the model labels may be biased or wrong](https://arxiv.org/pdf/2608.30300#page=11).

### Deprecation lists and support windows

These are the forward-looking half of upgrading. They give users time before the guide is needed.

**Policies differ in the clock they use.**

| Project | Rule |
|---|---|
| pip | Warn for [at least 6 months; 3 months if two pip team members are in favour and no maintainer is opposed](https://github.com/pypa/pip/blob/4a58567566995695d5b3ca5c7699316cc92a30c0/docs/html/development/release-process.rst?plain=1#L51-L57). Undocumented behaviour [can change without warning](https://github.com/pypa/pip/blob/4a58567566995695d5b3ca5c7699316cc92a30c0/docs/html/development/release-process.rst?plain=1#L65-L67) |
| Python | The warning must appear in [at least two minor versions of the same major, or one minor version in an older major; 5 years is preferred](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0387.rst?plain=1#L176-L182). The steering council can grant exceptions |
| Django (6.x numbering) | [Removed in the next major version, or one feature release after that for features deprecated in the last minor](https://github.com/django/django/blob/bb4be85f88aa6535bcebf2cf2f7ea5661d8b45b5/docs/internals/release-process.txt#L96-L102); the annual scheme from Django 2028 has its own rule |

Python also names a **soft deprecation**: [do not use in new code, no warning, no planned removal](https://github.com/python/peps/blob/e003f7d714e00bf9432f4caffe9b7f8e3a69282d/peps/pep-0387.rst?plain=1#L122-L135).

**The list as structured data.** Node.js gives every deprecation a permanent code, [`DEP0001` and up](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/api/deprecations.md?plain=1#L52-L72), with a YAML history of versions and PRs and a type out of [four levels](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/api/deprecations.md?plain=1#L13-L18). The ID [stays even if the deprecation is reversed](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/api/deprecations.md?plain=1#L44-L48). Two checks keep it true: one [fails if a code used in source is missing from the document](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/tools/eslint-rules/documented-deprecation-codes.js#L23-L33), one [fails on codes out of order or entries without history or type](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/tools/doc/deprecationCodes.mjs#L65-L91).

GitLab writes one YAML file per deprecation and [generates the documentation page from them](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/deprecation_guidelines/_index.md#L55-59). The fields force decisions ([source](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/data/deprecations/templates/example.yml#L23-40), shortened):

```yaml
- title: "Feature A is deprecated"
  # The milestones for the deprecation announcement, and the removal.
  removal_milestone: "XX.YY"
  announcement_milestone: "XX.YY"
  # Change breaking_change to false if needed.
  breaking_change: true
  [...]
  impact:  # Can be one of: [critical, high, medium, low]
```

[Source](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/data/deprecations/templates/example.yml#L23-35)

The template asks to announce [at least three releases before removal, and to break only in a major release](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/data/deprecations/templates/example.yml#L1-3). Above that sits a stronger rule: [no breaking change without explicit approval](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/deprecation_guidelines/_index.md#L27-29), requested [at least six months before the removal](https://gitlab.com/gitlab-org/gitlab/-/blob/d747123f4a6c49300fd3e86cc8506f42d61abfab/doc/development/deprecation_guidelines/_index.md#L37).

**Support windows.** containerd defines states from [Future and Active to Extended, LTS and End of Life](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/RELEASES.md?plain=1#L74-L86), and [generates the table of releases from a data file](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/RELEASES.md?plain=1#L126-L130). Its deprecation table has columns for [component, deprecated in, removal target, and what to use instead](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/RELEASES.md?plain=1#L590-L595). curl's `DEPRECATE.md` adds a request: [tell the list why the removal is a problem](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/DEPRECATE.md?plain=1#L9-L12), with a removal month and a history of past removals.

### Upkeep and when not to have it

**Trigger and check.** A release is the natural moment to notice a missing step. One project, quack, failed (until it [deleted the guide and the check](https://github.com/smoketurner/quack/pull/539)) any release whose tag had no section in the guide ([script](https://github.com/smoketurner/quack/blob/81d0a5d1ace1f4ea2cf4e8a546e71a2033d36a56/scripts/upgrading-section.sh#L8-L15)):

```bash
section=$(awk -v tag="$tag" '
  /^## / { if (found) exit; found = ($2 == tag) }
  found { print }
' "$page")
```

[Source](https://github.com/smoketurner/quack/blob/81d0a5d1ace1f4ea2cf4e8a546e71a2033d36a56/scripts/upgrading-section.sh#L8-L11)

The same section [led the release notes](https://github.com/smoketurner/quack/blob/81d0a5d1ace1f4ea2cf4e8a546e71a2033d36a56/docs/upgrading.md?plain=1#L3-L7). The check proves a section exists, not that it is right (inference). Elsewhere the author of the breaking change writes the step in the same PR: Airflow asks for [migration steps in the fragment](https://github.com/apache/airflow/blob/e4607408404ce99b46fd17b99c3185b72bb264ad/contributing-docs/18_contribution_workflow.rst?plain=1#L492-L496). Developers also use guides outside the upgrade itself: of 64 PRs that linked the Log4j (a Java logging library) guide, 40 were kept for hand analysis by two authors, and [17 of those 40 did not update the version](https://arxiv.org/pdf/2604.24072#page=5), so do not delete old guides (our advice). That study covers one library.

**Dropped or replaced.** We found four merged removals:

| Project | What happened | Problem it solved |
|---|---|---|
| Apache Accumulo, 2017 | [`UPGRADING.md` deleted; upgrade steps go in the release notes](https://github.com/apache/accumulo/pull/216) | No reason given |
| JuMP (Julia), 2019 | [The upgrade page deleted; users sent to `NEWS.md`](https://github.com/jump-dev/JuMP.jl/pull/1760) | The page was still an [empty draft](https://github.com/jump-dev/JuMP.jl/issues/1489) |
| quince, 2026 | [`upgrading.md` deleted](https://github.com/novkostya/quince/pull/1302) | All three migrations predated the first release, so it was "addressed to a reader who cannot exist" |
| quack, 2026 | [Guide, release check and `CHANGELOG.md` deleted](https://github.com/smoketurner/quack/pull/539); notes are now generated from commits | No reason given |

We found no project that wrote down why it refused to start such a file; we searched pull request titles and text for removals, not issue discussions.

Our advice: do without a separate file when breaks are rare and fit in one line with the replacement; Keep a Changelog [allows that inside the entry](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L100).

## ROADMAP.md

### Purpose

"Where is this going, can I rely on it, and is my idea welcome?" for an adopter or a would-be contributor. Designs belong in proposals or specs; individual work items belong in the tracker.

### Who reads it by machine

CLOMonitor passes on [a `roadmap*` file, or a README heading or link with that word](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L275-L300). The pattern is checked at the [repository root](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/clomonitor-core/src/linter/checks/util/helpers.rs#L26-L31), and the documented rule does not read the content. The check is part of the [`community` set](https://github.com/cncf/clomonitor/blob/917c078842e3512f00a82439d0370c1b6b91cd16/docs/checks.md?plain=1#L53-L60).

### Structures and variations

**Capacity-bound table (etcd).** Per release: title linked to an issue, priority, status, note. The first lines limit the promise ([source](https://github.com/etcd-io/etcd/blob/f85a0b355cd1fc7a80dd6bc58e0ecde7e41262c1/Documentation/contributor-guide/roadmap.md?plain=1#L3-L5)):

```markdown
etcd uses GitHub milestones to track all tasks in each major or minor release. The `roadmap.md` file only records the
most important tasks for each release. The list is based on the current maintainer capacity that may shift over time.
Proposed milestones are what we think we can deliver with the people we have.
```

[Source](https://github.com/etcd-io/etcd/blob/f85a0b355cd1fc7a80dd6bc58e0ecde7e41262c1/Documentation/contributor-guide/roadmap.md?plain=1#L3-L5)

The [table under each release](https://github.com/etcd-io/etcd/blob/f85a0b355cd1fc7a80dd6bc58e0ecde7e41262c1/Documentation/contributor-guide/roadmap.md?plain=1#L15-L17) starts like this (column padding removed, so it is adapted):

```markdown
| Title | Priority | Status | Note |
| [Support downgrade](https://github.com/etcd-io/etcd/issues/11716) | priority/important-soon | Completed | etcd will support downgrade [...] |
```

Solves: the list reads as [what current maintainer capacity can deliver](https://github.com/etcd-io/etcd/blob/f85a0b355cd1fc7a80dd6bc58e0ecde7e41262c1/Documentation/contributor-guide/roadmap.md?plain=1#L4-L5), not as a promise.

**A board with stages, not dates (GitHub's own).** Each item is an issue. Columns are [Up Next, Exploring, Shipped, Paused](https://github.com/github/roadmap/blob/2900e14443e5c20f9967ec47f6f7496e09158b30/README.md?plain=1#L27-L34); "Up Next" points to a quarter field and "Exploring" has no timeframe, shipped items link to the changelog, and a [disclaimer says it is no commitment](https://github.com/github/roadmap/blob/2900e14443e5c20f9967ec47f6f7496e09158b30/README.md?plain=1#L60-L62). The "now / next / later" format is common advice, but none of the projects we opened uses that three-part naming.

**"Not listed" is defined (Moby).** The file says a missing feature [does not mean a patch will be refused, only that review may take longer](https://github.com/moby/moby/blob/1736a76a2db37450de383e19955b723b1fcccdaa/ROADMAP.md?plain=1#L10-L13). Solves: contributors reading the list as a whitelist.

**Priorities with a review date (Node.js).** `technical-priorities.md` states that it [is reviewed every 6 months](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/contributing/technical-priorities.md?plain=1#L14-L15), shows ["Last reviewed: July 2026"](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/contributing/technical-priorities.md?plain=1#L20), and marks some priorities with a [`Present in:` year](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/doc/contributing/technical-priorities.md?plain=1#L22-L24) (6 of its 12 sections at this commit, our count). No reason is stated for the marker. Our reading: it shows how long an item has waited, and the review date shows freshness.

**Goals need a named contact (Rust).** A goal is proposed by PR from a [template with a single contact and a status, `Proposed` or `Accepted`](https://github.com/rust-lang/rust-project-goals/blob/cdf6e1e6f4bad39d76262bc2f73bcf0715307847/src/TEMPLATE.md?plain=1#L18-L27), and opening one means [you are willing to put up the resources, at least if the teams give the support you ask for](https://github.com/rust-lang/rust-project-goals/blob/cdf6e1e6f4bad39d76262bc2f73bcf0715307847/src/how_to/propose_a_goal.md?plain=1#L14-L16).

**The "we will not do this" statement.** In our view this is the most useful part where it exists, because it closes requests. htmx, which says it is increasingly inclined to refuse core features so that users feel no pressure to upgrade: ["No New Features as a Feature"](https://github.com/bigskysoftware/htmx/blob/51c3e67bcedc5568b2a968b079888f13aedf4eb7/www/content/essays/future.md?plain=1#L62-L75), with new ideas sent to extensions, but new browser features may still be adopted in core. Prettier, a code formatter, after finding that demand for options was hard to measure and that some options caused long team arguments: [no new options](https://github.com/prettier/prettier/blob/7daf52eaa21350924c6ad5a72c614cc887edd34e/docs/option-philosophy.md?plain=1#L40-L42):

```markdown
Please note that as option requests are out of scope for Prettier, they will be closed without discussion.
```

[Source](https://github.com/prettier/prettier/blob/7daf52eaa21350924c6ad5a72c614cc887edd34e/docs/option-philosophy.md?plain=1#L42)

Prettier allows that an option may be unavoidable for technical reasons such as compatibility. Neither document is called a roadmap; put such a section where people look (inference).

### Upkeep and when not to have it

Trigger and actor differ: Node.js reviews on a six-month clock, etcd adds a section per release, Rust [pings each goal's contact once a month for a status update](https://github.com/rust-lang/rust-project-goals/blob/cdf6e1e6f4bad39d76262bc2f73bcf0715307847/src/how_to/report_status.md?plain=1#L77), and curl's author edits when he chooses.

Two files we checked show signs of decay (our reading). curl's `ROADMAP.md` is titled ["the next few years - perhaps"](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/ROADMAP.md?plain=1#L7-L15), is one person's list, and held a single item; the [last commit that changed the list](https://github.com/curl/curl/commit/c03556fb18c3ab3710ad940d0252befdcca9f89b) is from April 2024 (a later commit was a whitespace cleanup). Moby's still [calls the roadmap process new](https://github.com/moby/moby/blob/1736a76a2db37450de383e19955b723b1fcccdaa/ROADMAP.md?plain=1#L24-L28), and since 2019 its history shows only [a typo fix](https://github.com/moby/moby/commit/974294600fcbe3d3030a1edbbbf2b927d902e42e) and [a link update](https://github.com/moby/moby/commit/c98e5cb60b78dbcd1a51fbfb82210b45e655a913).

- **Refused**: containerd keeps the filename and points to the tracker ([source](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/ROADMAP.md?plain=1#L3-L5)):

```markdown
containerd uses the issues and milestones to define its roadmap.
`ROADMAP.md` files are common in open source projects, but we find they quickly become out of date.
```

[Source](https://github.com/containerd/containerd/blob/bc4f664957bbc2de75bffbf226003862c2894d4d/ROADMAP.md?plain=1#L3-L4)

- **Never written**: asked why Helix has none, a maintainer answered that [volunteers build what they want next, a strict plan would add burnout, and a list would be one more thing to keep current](https://github.com/helix-editor/helix/issues/15866#issuecomment-4677376970). The answer says Helix keeps milestones instead; others in the thread said those had not been used for a long time. Some users in the same thread said what they wanted was a sign that the project is alive.
- **Removed**: in one small project the file [showed finished themes as not started, because the job that rebuilt it was refused by branch rules and was often cancelled by newer runs](https://github.com/GemTalk/Jasper/pull/1010) (of its last 1,000 runs, none succeeded). Milestones replaced it. Inference: generation alone does not keep a file fresh if nobody sees the job fail.

If a checker asks for the file, a short pointer to the tracker, as in containerd, passes CLOMonitor's filename check.

## TODO.md and TODO comments

### Purpose

A list of known unfinished work, close to the code. Per-task plans that agents write are a different thing: see [planning-with-files](planning-with-files.md).

The one study we read on the choice between a code comment and a tracker issue [emailed developers who had written both](https://arxiv.org/pdf/2408.15109#page=4) for technical debt, meaning shortcuts to fix later. It got 59 answers, 7 of them from people the question was passed on to. One author [grouped the free-text answers into themes and a second checked them](https://arxiv.org/pdf/2408.15109#page=5); one answer could name several. The top reason for a comment was that it [gives context to the person reading that code (34 of 59)](https://arxiv.org/pdf/2408.15109#page=6). For an issue, the top reasons were that the work [requires discussion (18), then needs to be tracked (16)](https://arxiv.org/pdf/2408.15109#page=6). 14 answers advised [using both: an issue, and a comment that points to it](https://arxiv.org/pdf/2408.15109#page=9). Limits (ours): self-reported advice from a small group on GitHub, not a measure of what gets fixed.

### Who reads it by machine

| Tool | Behaviour |
|---|---|
| Ruff (a Python linter, a tool that checks code) with its `flake8-todos` rules | Seven rules; they include [an author](https://github.com/astral-sh/ruff/blob/5efba1af6cdd71c36d41e42216def2e31cf73592/crates/ruff_linter/src/rules/flake8_todos/rules/todos.rs#L49-L55) and [a link to an issue](https://github.com/astral-sh/ruff/blob/5efba1af6cdd71c36d41e42216def2e31cf73592/crates/ruff_linter/src/rules/flake8_todos/rules/todos.rs#L77-L83) |
| `unicorn/expiring-todo-comments`, a rule for ESLint (a JavaScript linter) | Reports a TODO [when its condition is met](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L18-L20). Plain TODOs are ignored by default, and [date checks are off unless `checkDates` is set](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L39) |
| todo-to-issue Action (runs in GitHub's CI) | [Creates, updates and closes issues from committed TODO comments](https://github.com/alstr/todo-to-issue-action/blob/aa2737e98e51dbaaca50e70e680d174e2a23907c/README.md?plain=1#L9). Closing on removal is [off by default](https://github.com/alstr/todo-to-issue-action/blob/aa2737e98e51dbaaca50e70e680d174e2a23907c/README.md?plain=1#L353-L358) |

The expiry syntax ([source](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L57-L61)):

```js
// TODO [>=1.0.0]: I should work around this when we reach v1.
// TODO (@lubien) [>0]: For now this is fine but for a stable version we must refactor.
// FIXME [>10]: This feature is deprecated and should be removed from the next major version.
```

[Source](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L58-L60)

### Rules teams use

**Name a source of context, not a person.** Google's Python guide asks for `TODO(link): text`, with a bug link preferred. It calls the older `# TODO: link - text` form discouraged, and [says to avoid naming a person or team](https://github.com/google/styleguide/blob/c0dac57f2c52b7ddd228d5ffdf4040436f4d8880/pyguide.md?plain=1#L2900-L2927). A future-dated TODO needs [a very specific date or event](https://github.com/google/styleguide/blob/c0dac57f2c52b7ddd228d5ffdf4040436f4d8880/pyguide.md?plain=1#L2930-L2933). Google's C++ guide [still accepts a username](https://google.github.io/styleguide/cppguide.html#TODO_Comments), so even one company is not uniform.

**Two words, two lifetimes.** In the Rust repository (the compiler and standard library) `TODO` marks work to finish before the PR merges, and CI fails on it; `FIXME` may stay ([source](https://github.com/rust-lang/rust/blob/6b2028aea0a8744a83796366b8582a1eeb50b5aa/src/tools/tidy/src/style.rs#L543)). The `todo` check can be switched off per file with an ignore directive.

We found no tool that reads a `TODO.md` file. We checked Dependabot's name list, Renovate's pattern, CLOMonitor's check list and the three tools above; the tools above read comments in code.

### TODO files that work

**curl `docs/TODO.md`** says up front what an entry is worth ([source](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/TODO.md?plain=1#L12-L17)):

```markdown
Be aware that these are things that we could do, or have once been considered
things we could do. If you want to work on any of these areas, please consider
bringing it up for discussions first on the mailing list so that we all agree
it is still a good idea for the project.
```

[Source](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/TODO.md?plain=1#L12-L15)

Its sibling `KNOWN_BUGS.md` lists [problems known at the time of the release](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/KNOWN_BUGS.md?plain=1#L9-L11). At this commit, 38 of its 46 entries carry an issue or bug reference (our count).

**Linux graphics `todo.rst`** is an on-ramp (the file calls its tasks [useful as newbie projects](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/gpu/todo.rst?plain=1#L6-L8)): each task has a [difficulty level from Starter to Expert](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/gpu/todo.rst?plain=1#L13-L27), and most have a [contact](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/gpu/todo.rst?plain=1#L40-L42). Of 41 entries at this commit, all have a level and 36 a contact (our count). Solves (our reading): newcomers cannot tell which open work is safe to try. A full entry is a heading, a short how-to, then two fields ([source](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/gpu/todo.rst?plain=1#L32-L42), shortened):

```rst
Remove custom dumb_map_offset implementations
---------------------------------------------

All GEM based drivers should be using drm_gem_create_mmap_offset() instead.
[...]

Contact: Simona Vetter, respective driver maintainers

Level: Intermediate
```

[Source](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/gpu/todo.rst?plain=1#L32-L42)

**Task files for agents.** Backlog.md stores [plain Markdown files in git](https://github.com/MrLesk/Backlog.md/blob/2d30543357c8299d5cdb5130fe85c69174f48c45/README.md?plain=1#L44), one per task. The problem it states: agents write [more code than a person can review, so attention is the bottleneck](https://github.com/MrLesk/Backlog.md/blob/2d30543357c8299d5cdb5130fe85c69174f48c45/README.md?plain=1#L59). Hence three human checkpoints: [review the spec, the plan, then the code](https://github.com/MrLesk/Backlog.md/blob/2d30543357c8299d5cdb5130fe85c69174f48c45/README.md?plain=1#L61-L67). Its own agent file requires [a task for every PR](https://github.com/MrLesk/Backlog.md/blob/2d30543357c8299d5cdb5130fe85c69174f48c45/AGENTS.md?plain=1#L181). This is a tracker stored in git more than a TODO list. CEK's `.specs/tasks/` folders work the same way.

### Studies

**Quality and fate of TODO comments** ([Wang et al.](https://arxiv.org/pdf/2503.15277#page=7)). The authors took 2,863 TODOs added over the history of 53 popular Java repositories. [Two authors labelled each by hand and a third settled disagreements](https://arxiv.org/pdf/2503.15277#page=10). "Low quality" means vague or without the information to act: [46.94%](https://arxiv.org/pdf/2503.15277#page=16) (about 1,344 of 2,863, our arithmetic). "Resolved" means the TODO was removed because the work was done. Among resolved ones, this took [on average 99 days for high-quality and 235 for low-quality TODOs](https://arxiv.org/pdf/2503.15277#page=20), a [significant difference](https://arxiv.org/pdf/2503.15277#page=21). Overall 14.5% were resolved, and the gap in that share between the groups was [not statistically significant](https://arxiv.org/pdf/2503.15277#page=21). What did differ: the share removed without doing the work, [29.2% for low-quality against 5.9% for high-quality](https://arxiv.org/pdf/2503.15277#page=20). The paper gives no raw counts for these percentages. The authors count a TODO that holds [only an issue link as low quality](https://arxiv.org/pdf/2503.15277#page=10), because the linked page may be deleted or moved; their advice is to write the task and add the link. Limits: [Java only](https://arxiv.org/pdf/2503.15277#page=25), main branch only, and whether a TODO was resolved was judged by hand.

### Upkeep and when not to have it

Comments can be checked by machine: [an expiry condition](https://github.com/sindresorhus/eslint-plugin-unicorn/blob/7757e30b03691a48562f3612ca111c1ad44a54d8/docs/rules/expiring-todo-comments.md?plain=1#L24-L31) reports the comment when it comes due, and the todo-to-issue Action can close the matching issue when the comment goes, [if switched on](https://github.com/alstr/todo-to-issue-action/blob/aa2737e98e51dbaaca50e70e680d174e2a23907c/README.md?plain=1#L353-L358). We found nothing that does either for a `TODO.md` file; our inference is that this is why such files go stale.

Three small projects removed theirs in late 2026, and each did it differently:

- One [filed the live items as issues, dropped finished ones and repointed code comments](https://github.com/mutablelogic/picofuse/pull/126); an AI reviewer then noted roadmap entries that had been lost without an issue.
- One said both list files [had only gone stale since being reconciled with the tracker](https://github.com/eamon-b/trail-maps/pull/215).
- One [deleted 43 open and 51 done items without filing them](https://github.com/EricJamesCrow/smartpockets/pull/299) and noted that `CLAUDE.md` on the main branch still told agents to update the file. A companion PR, [#297](https://github.com/EricJamesCrow/smartpockets/pull/297), removes those lines; #299 said to merge it first or together, and #297 was merged first.

Lesson (inference): removing the file means removing, in the same step, the instruction that points agents at it, as that pair of PRs did.

## Related types left to other reports

- **Lessons logs** that feed an agent's later work are a memory design question; see [agent experience memory](agent-experience-memory-prompts.md). The nearest thing here is the upgrade note or known-bugs entry: written once, read by the next person who hits the same thing.
- **Postmortems** belong to the technical-docs step (operations).

## Disagreements and weak spots

| Question | One side | Other side |
|---|---|---|
| Require an entry on every PR? | Kubernetes: yes, or `NONE` | Keep a Changelog: do not make it a required check; Changesets docs: not recommended; Airflow: rare by default |
| Generate from commits? | release-please, semantic-release | Keep a Changelog: [a commit and an entry are for different readers](https://github.com/olivierlacan/keep-a-changelog/blob/08d0df5a7e93b71d902def8be0f0d40025b56289/source/en/2.0.0/index.html.md?plain=1#L215-L217); Changesets [writes intent files instead](https://github.com/changesets/changesets/blob/808bb6e477f7c5f0da7022d42d6b1a404d6f998a/docs/guide/technical-decisions.md?plain=1#L38-L42) |
| Keep the file at all? | It travels with the code | Hosted notes are the only copy that stays current |
| Where should open work live? | Tracker (containerd) | In-repo files that agents and newcomers can read (curl, Linux DRM, Backlog.md) |
| Name a person in a TODO? | Ruff can require an author | Google Python: link context instead |

Weak spots: there is little measurement. We found no study that compares projects with and without a changelog, roadmap or release checklist, and none that tests whether an agent upgrades better when given a guide. Most "we removed it" evidence comes from small repositories.

## Candidates for CEK

CEK facts below were checked in the worktree, with filename and text searches across `plugins/`, `.claude/`, `.github/`, `CONTRIBUTING.md` and `justfile`. CEK has no root changelog, `RELEASING.md`, `UPGRADING.md`, roadmap or `TODO.md` file: a search of `git ls-files` for those names found `.specs/tasks/roadmap.md` and otherwise only unrelated matches (agent and skill names, two draft tasks about migration). Its [GitHub releases](https://github.com/NeoLabHQ/context-engineering-kit/releases) carry generated "What's Changed" notes (we read the latest five).

| # | Change | What CEK does today | Cost | Evidence |
|---|---|---|---|---|
| 1 | Replace the "News" lists in `README.md` and `docs/README.md` with a link to Releases, or make updating them a release step | Both stop at v3.1.0 (`README.md:36`, `docs/README.md:97`); the marketplace is at 3.10.2 (`.claude-plugin/marketplace.json:4`) | Small | Release steps that update other docs |
| 2 | Add the release steps to `.claude/commands/bump-plugin.md`: tag format, create release, News, note any breaking change | The command bumps versions only; no tag or release step. `git tag` shows `3.3.1` and `v.3.5.0` beside `vX.Y.Z` | About 10 lines | Prometheus heading check, Kueue checklist |
| 3 | `git:commit`: put the type first (`feat: ✨ ...`) or say the format is not strict Conventional Commits; add the `!` and `BREAKING CHANGE:` rules | `plugins/git/skills/commit/SKILL.md` builds messages as `✨ feat: ...` and marks breaks with `💥 feat` (line 89). The spec says a commit [MUST be prefixed with a type](https://github.com/conventional-commits/conventionalcommits.org/blob/7d293dc59e88abc8ce6c6698344d4da518ff3f27/content/v1.0.0/index.md?plain=1#L100). That release tools then skip these commits is our inference, not tested | Small | Conventional Commits |
| 4 | `git:commit` and `git:create-pr`: detect the target repo's convention (`changelog.d/`, `news/`, `newsfragments/`, `.changeset/`, a `release-note` block, `CHANGELOG.md`) and follow it, including its "none" form; add nothing where the rules say not to | A search of `plugins/git` for "changelog" and "release note" found nothing | About 10 lines per skill | Variations 1 to 4 |
| 5 | `docs:update-docs`: add `HISTORY`, `NEWS`, `CHANGES`, `UPGRADING`, `MIGRATION`, `ROADMAP`, `TODO` to discovery, and the Keep a Changelog writing brief; skip files that are generated | Discovery matches `README`, `CHANGELOG`, `CONTRIBUTING`, `docs/` (lines 65, 363); line 335 lists "Changelogs that duplicate git history" as debt and gives no positive rule. `plugins/sdd/agents/tech-writer.md` repeats both (lines 652, 680) | Small, in two places | Finding 1; Keep a Changelog |
| 6 | Continuous-learning plugin: route a learning by type. "We must do X later" goes to the tracker or `.specs/tasks/`, not to `CLAUDE.md`; an upgrade lesson goes to the migration guide; give temporary rules an expiry condition | `plugins/reflexion/skills/memorize/SKILL.md` writes insights to `CLAUDE.md` | A routing table in the new prompt | Expiring TODOs; soft deprecation; SmartPockets removing the file and its instruction together |
| 7 | Retire or refresh `.specs/tasks/roadmap.md` | Titled "Roadmap for V2 release", last committed 2026-02-16, with open items written as bare `[]`, not Markdown list items | Small; maintainers decide | containerd, curl, Moby |
| 8 | If CEK plugins ever break users (renamed skill, changed folder layout), ship the upgrade as a skill with search patterns and a finish test | `plugins/sdd` has a task-folder layout that users' repos depend on; no upgrade file exists | Only when needed | AI SDK skill, DepBench |

CEK already has two history-like habits: the `researcher` agent writes a `## Changelog` table into the skill files it generates (`plugins/sdd/agents/researcher.md:559`), and `fpf:decay` writes deprecation records for decisions (`plugins/fpf/skills/decay/SKILL.md:95`).

Already covered: `plugins/sdd/agents/code-reviewer.md` flags TODOs for finished work (line 1136) and its example asks to link a TODO to an issue (line 1282).

## What could not be verified

- Whether any coding agent loads these files on its own. We found no official statement for any of the five.
- Why GitLab moved from YAML fragment files to commit trailers. Only the 2018 move to fragments is explained in what we opened.
- Whether emoji-first commit messages break release-please or semantic-release in practice. Not tested.
- Dependabot and Renovate behaviour comes from source and docs at one commit; we ran neither. The filename results in finding 1 are our test of the pattern, version 2.0.1, which Renovate's `package.json` pins.
- Large projects that removed a roadmap, `RELEASING.md` or `TODO.md` and explained why: searched, found only small repositories.
- curl's and Moby's roadmap histories were read from GitHub's commit list and patches on 2026-12-25.
- Removal pull requests were read from their descriptions; only the four upgrade-guide removals were also checked against their diffs. The semantic-release FAQ was read as a web page, so it is not pinned to a commit.
- Two earlier studies often cited on release notes (Bi et al.) and on TODO removal (Zampetti et al.) were not opened.
- A real `HISTORY.md` that differs in role from a changelog: none found.
- A project that wrote down why it refused to start an upgrade guide: none found.

## Link and quote check

Script run on 2026-12-25 against this file, with an empty cache.

| Check | Checked | Failed |
|---|---|---|
| External links (125 unique pages fetched) | 297 | 0 |
| GitHub and GitLab line anchors inside the file's length | 228 | 0 |
| PDF page anchors inside the page count | 38 | 0 |
| Other page anchors (HTML ids, issue comment) | 3 | 0 |
| Links to neighbouring reports | 5 | 0 |
| Verbatim blocks found inside their cited lines, whitespace and Markdown marks ignored | 21 | 0 |

Two blocks (the changelog skeleton and the etcd table) are labelled adapted and were not matched by the script. Inline quotes: 50 appear in a source linked beside them; for 2 of these the words sit outside the cited lines in that source (a string quoted from the block above it, and a document's title). The other quoted phrases are our own wording, names of things, or text from CEK files checked by hand. The script checks that text exists, not that our reading of it is right. Claims about projects' pull requests and the semantic-release FAQ, and the roadmap commit histories, come from web pages that are not pinned to a commit.
