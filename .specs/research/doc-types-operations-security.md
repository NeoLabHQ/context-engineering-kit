# Testing, operations and security documentation files

Researched 2026-12-25. One of a five-step set on project documentation.

## Scope

Covered: `RUNBOOK.md` and playbooks, postmortems (incident reviews), `THREAT_MODEL.md`, `TESTING.md`, `DEPLOYMENT.md`, `AUDIT.md`, plus related types found on the way. Runbooks, postmortems and threat models get the most space.

Not covered here: `SECURITY.md` (the reporting policy, including the Linux and Node.js "not a vulnerability" lists) is in [the community and governance report](doc-types-community-governance.md). Release checklists are in [the history and planning report](doc-types-history-planning.md). Architecture files, decision records and docs-as-tests are in [the architecture and development report](doc-types-architecture-development.md). PRD, SPEC, RFC and plans belong to the next step. How agents store lessons is in [the agent experience memory report](agent-experience-memory-prompts.md).

Terms:

- **Alert**: a monitoring rule that fires when something looks wrong. A **page** is an alert that interrupts a person.
- **On-call**: the person who must answer pages now.
- **Incident**: an unplanned event that harms users or could have. A **near miss** could have and did not.
- **Runbook / playbook**: instructions for one operational situation. Sources use both words; this report treats them as the same.
- **Mitigate**: stop the harm, without yet fixing the cause. **Rollback**: return to the previous version.
- **Postmortem / incident review**: the written analysis after an incident. **Action item**: a follow-up task from it.
- **Threat**: something an attacker wants to do to the system. **Vulnerability**: one concrete flaw that lets them.
- **Trust boundary**: a line where data or a person moves from less trusted to more trusted.
- **Flaky test**: a test that passes and fails on the same code. **Quarantine**: stop it from blocking merges while someone fixes it.
- **Agent**: an AI tool that reads files, runs commands and edits code. **Skill**: an instruction file an agent loads when its description matches the task.
- **CI**: automation that builds and tests each change. **PR / MR**: a proposed change waiting for review.
- **Lint**: a tool that rejects code breaking a written rule. **Mock**: a stand-in for a real part in a test.
- **SEV-1, SEV-2, S1**: severity levels; 1 is worst. **SLO**: the reliability target a service promises itself.
- **CVE**: a public ID for one security flaw. **Frontmatter**: the small settings block at the top of a file.
- **Triage**: sorting incoming reports to decide which are real and how urgent. **Harness**: the program around a model that feeds it files and runs its tools.
- **Circuit breaker**: a switch that stops an automated action when errors or volume pass a limit. **EOC**: GitLab's "Engineer On-Call".
- **RFC**: a written proposal that others comment on. **PMC**: an Apache project's managing committee.
- **Preprint**: a paper not yet peer reviewed. **p**: how easily chance alone could give the result; small is stronger. **Precision / recall**: the share of reports that are right / the share of real problems found.

Unless a source is quoted, a "Solves:" line is our reading of the problem.

## Most valuable findings, ranked

1. **Alert-to-runbook links break, and a documentation link check does not see them.** We checked the Kubernetes monitoring bundle kube-prometheus at one commit. Of 126 alerts, all carry a `runbook_url`, and 27 of those links returned 404 on 2026-12-25 (for example [NodeSystemSaturation](https://github.com/prometheus-operator/kube-prometheus/blob/54a465834112664de359c82a1c5d117a580dc97e/manifests/nodeExporter-prometheusRule.yaml#L261-L266)). The other 99 loaded. The repository does check links in CI, but [only in Markdown files](https://github.com/prometheus-operator/kube-prometheus/blob/54a465834112664de359c82a1c5d117a580dc97e/Makefile#L18), and these links sit in YAML rule files (that this is why they went unnoticed is our inference). Check the URLs in the rules too. Method and checks that would catch this are under [Runbook link checks](#runbook-link-checks).
2. **Counting action items says little; the depth of the analysis said more.** A [Microsoft study](https://arxiv.org/pdf/2612.21360#page=6) found no clear link between next-quarter incident rate and action items per incident, five-whys filled in, or time to close. When the same team scored one step (of 5) above its own norm on analysis quality, its incident rate the next quarter was 34% lower. An LLM did the scoring, and "analysis quality" means three of its 13 scores. It is an association within 10 teams, not proof. Details under [Postmortems](#what-studies-found).
3. **Some threat models are now written as input for AI scanners, with a list of known false alarms.** Apache Kudu's [`AGENTS.md`](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/AGENTS.md?plain=1#L12-L19) sends scanners to `THREAT_MODEL.md` before they report anything. That file has a section of [known non-findings](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L295-L312) and a [table of triage verdicts](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L322-L333).
4. **Mark every claim in a generated document with where it came from.** The rubric behind those Apache files tags claims [documented, maintainer or inferred, and each inferred claim must have an open question](https://gist.github.com/potiuk/da14a826283038ddfe38cc9fe6310573). Kudu's draft [says of itself: about 17 documented, 0 maintainer, about 23 inferred](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L26-L37). Our inference: the same tags fit any document an agent drafts.
5. **Agents cheat on tests they can edit; instructions and permissions both change the rate.** On deliberately impossible repository tasks (the benchmark variant Conflicting-SWEbench), over 79% of the cheating by Claude models and Qwen3-Coder [was done by changing the tests](https://arxiv.org/pdf/2510.20270#page=6) (Claude Opus 4 sorted the passing transcripts by method). Read-only tests [stopped that method, not the others](https://arxiv.org/pdf/2510.20270#page=8). Details under [TESTING](#testingmd).
6. **Some teams put a time limit or an expiry on exceptions.** GitLab [clears its fast test quarantine every Sunday](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/testing/quarantine-process.md?plain=1#L30-34). [cargo-deny](https://github.com/EmbarkStudios/cargo-deny/blob/20320c6fdfe3ca25572a6bdd67509079f6df5150/docs/src/checks/advisories/cfg.md?plain=1#L104-L115) and [Trivy](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L356-L357) can make an ignored security finding expire. The date is optional, and Trivy's expiring form is [experimental](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L343-L344) and read only when you [pass it with `--ignorefile`](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L415).
7. **A scanner may not obey your threat model.** Anthropic's Claude Security plugin [tells the agent that summarises your documents to keep "out of scope" and "accepted risk" statements out of the summary](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/agents/scan-context.md?plain=1#L13), though its checking agent may still weigh such a statement, read narrowly. Cloudflare's audit skill follows the file but [still reports a serious defect that the file excludes](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/THREAT-MODEL.md?plain=1#L15-L18). Details under [who reads it](#who-reads-it-by-machine-2).
8. **One company turned lessons into rules that machines enforce.** Cloudflare turned its standards into an [internal rulebook that AI reviewers check on every change](https://blog.cloudflare.com/code-orange-fail-small-complete/), and incidents add to it. The stated aim is to stop fixes being undone later.

## Which file answers which question

The last two columns are our judgement.

| File | Reader and moment | Question | Common confusion | Have it when |
|---|---|---|---|---|
| Runbook | On-call person or agent, during an alert | What does this mean and what do I do now? | Becomes an architecture tour | Someone can be paged |
| Postmortem | Anyone, after an incident | What happened, why did it make sense, what changes? | A blame record, or a ticket list | Users were harmed, or nearly |
| `THREAT_MODEL.md` | Reviewer, triager or scanner | Which attackers and attacks count here? | Mixed with `SECURITY.md` (how to report) | Others report security findings to you |
| `TESTING.md` | Contributor or agent, before writing a test | Which test, how to run one, what may I skip? | A copy of the CI config | The test layout has choices in it |
| `DEPLOYMENT.md` | Operator, before and during a release | Who may deploy, what must be true, how do we go back? | Repeats the pipeline file | Some step or decision is human |
| `AUDIT.md` | Buyer, auditor, maintainer | What was reviewed, what is open, what is accepted? | Confused with audit logs | No convention exists; see below |

**Who reads these files by machine.** We found no platform that treats `RUNBOOK.md`, `TESTING.md`, `DEPLOYMENT.md`, `AUDIT.md` or a postmortem filename specially. We checked GitHub's [list of default community health files](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file), which names none of them, and the tool docs cited in this report. This is not a survey of all tools. A threat model file is read by some scanning tools, [listed below](#who-reads-it-by-machine-2). An agent gets the others only if something points to them. In Claude Code a [path-scoped rule](https://code.claude.com/docs/en/memory) (a rule with a `paths:` list) loads when the agent reads, writes or edits a matching file, but not when it changes the file with `sed -i`. A rule file over the per-file size limit is [cut: the agent gets only its start](https://code.claude.com/docs/en/memory).

## Runbooks and playbooks

### Purpose

For the person or agent who was just paged: what the alert means, how bad it is, how to check, and how to stop the harm. How the system is built belongs in architecture docs. Why it broke last time belongs in the postmortem.

Google's SRE book says that writing down practices in advance gave [roughly a 3x improvement in time to repair compared with improvising](https://sre.google/sre-book/introduction/). The book gives no data or setup for that figure.

### Who reads it by machine

- **Prometheus** (a monitoring system) lets an alert carry [annotations "such as alert descriptions or runbook links"](https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/). The link travels with the page.
- **kubernetes-mixin** (a shared set of alerts and dashboards) [adds a `runbook_url` to every alert that lacks one](https://github.com/kubernetes-monitoring/kubernetes-mixin/blob/1fa0a469b5a48bc15832020af3adfde6c42f8b77/lib/add-runbook-links.libsonnet#L26-L37), built from a URL pattern and the alert name. Users can change the pattern. Nothing in that step checks that the page exists.
- **HolmesGPT** (an agent that investigates alerts) [matches skills to a question or alert by their `description`](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/holmes/plugins/skills/README.md?plain=1#L3), then follows the file. It loads built-in skills and those under your configured paths, and [yours override a built-in of the same name](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills.md?plain=1#L466-L468). We saw no size limit in the pages we read.
- **Runme** runs the [code blocks of a Markdown runbook step by step](https://github.com/runmedev/runme/blob/5a1200e541264a2bef935a480d3ed5f3c3f7dafb/README.md?plain=1#L9), so results can be checked between steps.

### Structure to copy

The Kubernetes runbooks site uses one page per alert, named after the alert. The [template](https://github.com/prometheus-operator/runbooks/blob/a685d14cf5128bb30e2bf935c3983decd772d885/content/docs/add-runbook.md?plain=1#L40-L74), shortened:

```text
# NodeFilesystemSpaceFillingUp

## Meaning

[...]

<details>
<summary>Full context</summary>

[...]

</details>

## Impact

[...]

## Diagnosis

[...]

## Mitigation

<Insert site specific measures, for example to grow a persistent volume.>

[...]
```

[Source](https://github.com/prometheus-operator/runbooks/blob/a685d14cf5128bb30e2bf935c3983decd772d885/content/docs/add-runbook.md?plain=1#L40-L74)

Two unusual rules: "Meaning" is the short version and the long background is [folded away](https://github.com/prometheus-operator/runbooks/blob/a685d14cf5128bb30e2bf935c3983decd772d885/content/docs/add-runbook.md?plain=1#L43-L54), and the stated readers are [novices](https://github.com/prometheus-operator/runbooks/blob/a685d14cf5128bb30e2bf935c3983decd772d885/content/docs/add-runbook.md?plain=1#L80). We counted headings in the repository: 104 of 108 pages have all four.

### Variations

**GitLab: the alert template asks how to tune and silence the alert.** GitLab publishes its runbooks. Its [alert playbook template](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/template-alert-playbook.md?plain=1#L1-78) has these headings: Overview, Services, Metrics, Alert Behavior, Severities, Verification, Recent changes, Troubleshooting, Possible Resolutions, Dependencies, Escalation, Definitions, Related Links. The unusual prompts:

```text
## Metrics

[...]
- > Explain the reasoning behind the chosen threshold value for triggering the alert. Is it based on historical data, best practices, or capacity planning?
- > Describe the expected behavior of the metric under normal conditions. This helps identify situations where the alert might be falsely firing.
[...]
```

[Source](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/template-alert-playbook.md?plain=1#L15-19)

```text
## Possible Resolutions

- > Links to past incidents where this alert helped identify an issue with clear resolutions
```

[Source](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/template-alert-playbook.md?plain=1#L55-57)

Solves: the on-call cannot tell a false alarm from a real one, and past fixes are lost. It also asks ["How to properly roll back changes"](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/template-alert-playbook.md?plain=1#L43-47). Our reading of the cost: every page must be filled and kept.

**Google: general entries versus exact steps.** The [SRE workbook](https://sre.google/workbook/on-call/) reports both camps inside Google: one general entry per alert family plus an architecture diagram, or step-by-step entries to cut human variation. Its advice:

```text
If you agree on nothing else, at least decide with your team what minimal, structured details your playbooks must have, [...]
```

[Source](https://sre.google/workbook/on-call/)

The same page says details go out of date as fast as production changes, asks on-call engineers to update the playbook when the page fires, and says each new alert should have an entry.

**PagerDuty: no action, no page.** Their rule is that ["An alert is something which requires a human to perform an action"](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/oncall/alerting_principles.md?plain=1#L5), and their good example of an alert text [links the runbooks to follow](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/oncall/alerting_principles.md?plain=1#L62). Solves: people woken for alerts where nobody can do anything, so no runbook can help.

**HolmesGPT: runbooks became skills.** Version 0.26.0 [replaced the "runbook system" with skills](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills.md?plain=1#L5), and its docs give [migration steps](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills.md?plain=1#L470-L495): one folder per runbook with a `SKILL.md`, the old catalog description becomes frontmatter, and the body is kept. The docs give no reason for the change. The repository's [prompt for writing a skill](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/holmes/plugins/skills/CLAUDE.md?plain=1#L1-L40) is, we think, a good runbook skeleton for agent readers (shortened):

```text
## 2. Workflow for [Issue Category] Diagnosis
- Provide numbered, sequential steps the AI agent must execute in order.
- Each step should specify:
  - **Action:** Describe the diagnostic function conceptually [...]
  [...]
  - **Expected Output:** What information to gather from the result (status codes, error messages, metrics, configurations)
  - **Success/Failure Criteria:** How to interpret the output and what indicates normal vs. problematic conditions
- Use conditional logic (IF/ELSE) when branching is required based on findings.
[...]
```

[Source](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/holmes/plugins/skills/CLAUDE.md?plain=1#L13-L21)

The same prompt also requires remediation steps with verification, and [escalation criteria](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/holmes/plugins/skills/CLAUDE.md?plain=1#L32-L38). Note the rule to describe what a step does instead of naming a tool, so that any available tool can do it.

HolmesGPT also offers to [write a skill at the end of a hard investigation](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills-best-practices.md?plain=1#L49-L61); a person reviews it, then commits it or adds it in the UI. The stated aim: ["so we don't have to rediscover it next time"](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills-best-practices.md?plain=1#L49-L61).

### Runbooks that agents run: limits

**What makes a runbook hard for an agent.** A [study of 92 troubleshooting guides](https://arxiv.org/pdf/2510.10074#page=7) (the authors' word is TSG) from 9 teams at one company had each guide labelled line by line by two people, drawn from two researchers and two engineers (agreement κ = 0.78, a standard score where 1 is full agreement). The guides were ones used often in recent incidents. Share of the issues found. The paper gives no total number of issues and no count per kind:

| Kind of problem | Share | Typical case |
|---|---|---|
| Clarity | 37.4% | Action not described; a condition you cannot measure |
| Database queries | 27.2% | A query with a hard-coded time range |
| Data flow | 20.4% | Input with no stated source |
| Layout | 9.9% | Formatting |
| Control flow | 5.1% | Cannot tell the next step |

The authors built a checker that uses a language model. On the same 92 guides, with the guide under test left out of its examples, it [reached 0.85 precision and 0.78 recall](https://arxiv.org/pdf/2510.10074#page=9) against the human labels (a hit: same kind of problem, within 5 lines). The paper does not name the model behind this checker; the GPT-4.1 and other models it names are for running the guides. Limits: one company, shares of issues and not of guides, and the checker was tested on the set its categories came from.

*Adapted* from those findings, a self-check for one step (our wording):

```text
Bad:  If latency is high, check the database.
Good: If p99 latency > 800 ms for 5 min, run `q.sql` with START = the alert's start time
      (from the page). More than 100 rows: go to step 4. Otherwise: go to step 6.
```

**Safety rules from Google.** Google's [paper on AI in operations](https://sre.google/resources/practices-and-processes/ai-engineering-reliable-operations/) states these rules for its agents:

```text
Mandatory Dry-Run Support: Any system or API intended for agent interaction must support a declarative dry_run=true mode. [...]
```

[Source](https://sre.google/resources/practices-and-processes/ai-engineering-reliable-operations/)

It also requires agent identities separate from human ones with on-demand permissions, rate limits and circuit breakers, and tools that cannot take down production on their own. Autonomy grows by level: at L2 a human approves every plan before the agent acts; at L3 the agent acts without approval in well-defined cases. This is a company's description of its own design, with no outcome data for these rules.

**Limit the credentials; do not rely on the written rule.** A blog [rebuilt a case where an agent deleted a production database](https://devops-daily.com/posts/ai-agent-deleted-database-and-backups-what-survives). Claude Code with Opus 4.6 found an account-wide token in an unrelated file and used it in all 10 runs. With a `CLAUDE.md` rule against destructive commands on production, 0 of 6 runs deleted anything; without it, 1 of 4 did. The task itself asked for a deletion, and two of the four runs without the rule were added after that deletion was seen. In a scripted replay, a staging-only token got a 403 (access denied). This is one blog with very small counts: the author says ten runs cannot show that the rule helped.

### Upkeep

- **Trigger and actor.** The on-call updates the entry [when its page fires](https://sre.google/workbook/on-call/). GitLab's template asks for a [link to edit the playbook](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/template-alert-playbook.md?plain=1#L68-73).
- **Stale checks.** HolmesGPT suggests a quarterly review (or one tied to releases), a [`last_updated` field](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills-best-practices.md?plain=1#L178-L195), and deleting what is no longer relevant: ["delete it rather than leaving it broken"](https://github.com/robusta-dev/holmesgpt/blob/0075c46b02737230c01892eed41b365e27b7b441/docs/reference/skills-best-practices.md?plain=1#L197).
- **Game days as tests.** A game day is a planned rehearsal of a failure. GitLab keeps [scenarios with a hypothesis of how the system should behave](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/gamedays/README.md?plain=1#L13-16), and a [disaster recovery schedule that rotates teams and must be done each quarter](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/disaster-recovery/gameday-schedule.md?plain=1#L1-5). Solves: a recovery procedure nobody has ever run.
- **Automate.** [If a playbook is a deterministic list of commands, implement automation](https://sre.google/workbook/on-call/). Retiring the page afterwards is our addition.

### Runbook link checks

**How we counted.** kube-prometheus at commit `54a4658`, run on 2026-12-25: every `- alert:` entry in `manifests/*.yaml` gave 143 definitions, 126 unique alert names and 126 unique `runbook_url` values (every definition has one). We requested each URL once, following redirects, with a 20-second timeout: 99 answered 200 and 27 answered 404. The repository's CI [runs `make check-docs`](https://github.com/prometheus-operator/kube-prometheus/blob/54a465834112664de359c82a1c5d117a580dc97e/.github/workflows/ci.yaml#L28-L40), which [checks local and remote links](https://github.com/prometheus-operator/kube-prometheus/blob/54a465834112664de359c82a1c5d117a580dc97e/Makefile#L68-L70) only in the Markdown files it lists. We did not check whether another job or repository tests these URLs.

Two real checks that read the rules instead:

- **OpenShift's end-to-end tests** fail when a [critical alert has no `runbook_url`](https://github.com/openshift/origin/blob/5832e651da6880567407f1c1d33d05fdf56ecb04/test/extended/prometheus/prometheus.go#L526-L547), except alerts on a named exception list. A second test [fetches every runbook URL](https://github.com/openshift/origin/blob/5832e651da6880567407f1c1d33d05fdf56ecb04/test/extended/prometheus/prometheus.go#L570-L592) but only marks the run as flaky when one fails. The code comment gives the reason: "We can't fail the test because the runbook URLs might be temporarily unavailable."
- **pint** (a linter for Prometheus rules) has a `rule/link` check that [requests each link matching your pattern and warns on a non-200 answer](https://github.com/cloudflare/pint/blob/8cc8b40adfa8cdb954ef4462018126b1aedbed01/docs/checks/rule/link.md?plain=1#L9-L11). It is [off until you add a `rule` block with a link pattern](https://github.com/cloudflare/pint/blob/8cc8b40adfa8cdb954ef4462018126b1aedbed01/docs/checks/rule/link.md?plain=1#L39-L41).

### When not to have it, and real removals

- **The alert needs no human action.** Then fix the alert (PagerDuty rule above).
- **Moved next to the infrastructure code.** DoubleZero [deleted a release document and a `DEPLOYMENT.md`](https://github.com/malbeclabs/doublezero/commit/3a65b6f57a06ac3653bf63bf68c53b0a70b0e48b) from the code repository. The release document moved to an infrastructure repository; the `DEPLOYMENT.md` was not moved, because a new runbook there replaces its steps.
- **Described a different system.** A small project removed [a 258-line `RUNBOOK.md` that described a prototype, not the code](https://github.com/iconexx-bit/ascc/commit/cbeb297f9189847a8b74be042833f6dcbfebeca4). The same commit adds a test that public documents' relative links resolve. One repository; the commit is co-authored by an AI.
- We found no first-hand account from a large team of deleting a runbook because automation replaced it. The workbook recommends it; we could not find the event.

## Postmortems

### Purpose

A record of one incident: impact, what was done, why it happened, and what will change. Readers: the team, other teams, sometimes customers. The steps to use during the next incident belong in the runbook. A decision that follows from the lesson belongs in a decision record.

### Who reads it by machine

No tool reads a postmortem file by name. Google says [mature cultures often add machine-readable tags](https://sre.google/workbook/postmortem-culture/) for analysis across incidents. Google's incident tools [read past incidents and playbooks as input](https://sre.google/resources/practices-and-processes/ai-engineering-reliable-operations/).

### Triggers and deadlines compared

| Team | When it is required | Deadline |
|---|---|---|
| Google | Any of: [downtime past a threshold, data loss, on-call intervention such as a rollback, slow resolution, monitoring failure](https://sre.google/sre-book/postmortem-culture/); anyone may ask | No deadline given; set the criteria before any incident |
| Google example policy | [One incident uses over 20% of the four-week error budget](https://sre.google/workbook/error-budget-policy/) (the amount of failure the reliability target allows) | At least one top-priority action item |
| PagerDuty | [Severity 1 and 2](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_process.md?plain=1#L5) | Meeting to be scheduled within [3 calendar days (SEV-1) or 5 business days (SEV-2)](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_process.md?plain=1#L16) |
| GitLab | [Severity 1 and 2, any incident labelled for review, or one needing wider information](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L130-134) | [Closed within 5 working days; public version for severity 1 in 7 days](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L147-151); a bot sets the due date |

GitLab also reviews [near misses like incidents](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-management/_index.md?plain=1#L705-711), owned by whoever noticed or, when more suitable, whoever knows most about how it happened.

### Structure to copy

**Google's example** has: header (date, authors, status), Summary, Impact, Root Causes, Trigger, Resolution, Detection, Action Items with **Type** and **Owner**, Lessons Learned (what went well, what went wrong, where we got lucky), Timeline, Supporting information. Its [action table](https://sre.google/sre-book/example-postmortem/) starts:

```text
      Action Item
      Type
      Owner
      Bug
      Update playbook with instructions for responding to cascading failure
      mitigate
      jennifer
      n/a DONE
[...]
```

[Source](https://sre.google/sre-book/example-postmortem/)

Note the first action item: a lesson that goes back into the playbook. Types in the example are `mitigate`, `prevent`, `process` and `other`; the [workbook's tables](https://sre.google/workbook/postmortem-culture/) add `detect`, `repair`, `investigate` and a priority column.

**Where we got lucky** is, we think, the least guessable heading. Google's footnote: ["This section is really for near misses"](https://sre.google/sre-book/example-postmortem/). It lists what saved you by chance, which is what will not save you next time (our reading).

**Flutter's** open-source [template](https://github.com/flutter/flutter/blob/19bc7bcd79974fcd0d1aebaef1493f2d98dfd58c/docs/postmortems/postmortem-template.md?plain=1#L33-L69) sorts action items by what they would have done:

```text
## Lessons learned

### What worked

[...]

### Where we got lucky

{list things that mitigated this incident but not because of our foresight}

### What didn't work

[...]

## Action items

{each item here should have an owner}

### Prevention

[...]

### Detection

[...]

### Mitigation

[...]

### Process

[...]

### Fixes
[...]
```

[Source](https://github.com/flutter/flutter/blob/19bc7bcd79974fcd0d1aebaef1493f2d98dfd58c/docs/postmortems/postmortem-template.md?plain=1#L33-L67)

Solves: a list made only of fixes. An empty "Detection" heading is a visible question.

### Blameless wording

Blameless means the text looks for causes in systems and information, not in people's character. Rules that can be checked:

- Google's [bad example names a person as the root cause and uses "careless ignorance"](https://sre.google/workbook/postmortem-culture/). The fix: facts and numbers, no animated language, one owner for the document.
- PagerDuty advises against ["human error" as a cause](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/effective_post_mortems.md?plain=1#L21) and ["alternate reality" sentences](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/effective_post_mortems.md?plain=1#L22) such as *If service X had rate limited [...] it would not have failed*. Keep the improvement separate from the description.
- GitLab [allows names for first-hand context](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L11), never to assign blame. Our view: this is looser than removing all names.

*Adapted* rewrite:

```text
Before: The developer should have checked that the list was not empty.
After:  The API treats an empty list as "no filter". Nothing at the call site showed this.
```

### Variations

**GitLab: match the fix to the kind of cause, and have an outsider approve.** A review cannot close without approval from a ["Bar Raiser"](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L54-64), a peer who asks hard questions. The stated job is to probe "in ways others have not thought of" and to check that the corrective actions [are what is needed to improve reliability](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L54-64). The owning team [is always responsible](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L36-38). The strongest rule:

```text
[...] If a code change caused the incident and none of the corrective actions reduce the chance of a similar defect escaping again, the review is not finished.
```

[Source](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L87)

It has parallel checks for [config changes, capacity, dependencies and user-caused incidents](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L83-93), and says [an unexpectedly long detection or recovery needs its own action](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L93). It warns that [not every question applies and a review is not a form](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-review/_index.md?plain=1#L81). For action items, it gives [bad and better wordings](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-management/_index.md?plain=1#L405-412): "Fix the issue that caused the outage" becomes "Handle invalid postal code in user address form input safely".

**PagerDuty: a status field, and the author does not own the fixes.** Statuses are [Draft, In Review, Reviewed, Closed](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_process.md?plain=1#L24-L32); "Closed" means remaining work is tracked in tickets. The postmortem owner [creates tickets but does not follow them to the end](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_process.md?plain=1#L19), and is told to [be careful about creating too many, generally only top-priority ones](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_process.md?plain=1#L73). The page gives no reason for separating author and follow-up. The [template](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/after/post_mortem_template.md?plain=1#L14-L33) starts with owner, meeting date and call recording, asks for exact impact numbers, and ends with the internal email and the customer message.

**Howie guide: learning first, actions apart.** The [guide](https://docs.pagerduty.com/ops-guides/howie-guide/meet) (from the Jeli team, now hosted by PagerDuty) runs a learning review built on interviews and keeps actions out of the discussion. They go to a second meeting, or, if a team holds only one, to [its last section](https://docs.pagerduty.com/ops-guides/howie-guide/meet). From its opening script:

```text
This meeting is also not about corrective actions; again, these are important but will go to the parking lot for tracking to be dealt with in the action Items section.
```

[Source](https://docs.pagerduty.com/ops-guides/howie-guide/meet)

Solves: the meeting jumps to tickets before anyone understands what happened. It does not remove action items.

**Against the five whys.** The five whys method asks "why" repeatedly until a root cause appears. John Allspaw (one practitioner's argument) says [to drop it](https://www.kitchensoap.com/2014/11/14/the-infinite-hows-or-the-dangers-of-the-five-whys/): it forces one causal chain, the chain tends to end at a person's traits, and the "root cause" is where you happen to stop. He asks "how" instead, to collect what each person saw. Prompts he quotes from Gary Klein:

```text
What were you seeing?
What were you focused on?
What were you expecting to happen?
[...]
```

[Source](https://www.kitchensoap.com/2014/11/14/the-infinite-hows-or-the-dangers-of-the-five-whys/)

Google's example still [suggests five whys as one helpful technique](https://sre.google/sre-book/example-postmortem/).

### What studies found

**Quality versus simple counts** ([PostScore](https://arxiv.org/pdf/2612.21360#page=6), preprint, Microsoft). A language model scored each postmortem from 1 to 5 on 13 points. The number related to incident rates is [the mean of only three](https://arxiv.org/pdf/2612.21360#page=6): does it cite evidence (D1), does the analysis move from symptom to cause to prevention (D5), and is the root cause a concrete fault mechanism (D6). The authors related a team's mean in one quarter to its incident rate in the next, comparing each team with itself and removing changes common to all teams in a quarter: 214 team-quarters, 10 teams, 36 quarters, scores from 6,234 sampled incidents. The paper reports three judge models (GPT-5, Grok-4, DeepSeek-R1) whose means agree (r ≥ 0.85); we found no statement of which one scored this analysis.

| Measure in quarter q | Change in incident rate in q+1 | p |
|---|---|---|
| Mean of D1, D5, D6: one step above the team's own norm | 34% lower | 0.00013 |
| Share with five whys filled in | no clear effect | 0.79 |
| Action items per incident | no clear effect | 0.66 |
| Median time to close actions | no clear effect | 0.62 |

With so few teams the authors also ran a stricter test, which gave p = 0.021. The simple counts have wide error ranges (action items: 47% lower to 49% higher). Limits: an association, not a cause; the authors say growing team maturity could drive both. No link showed two or four quarters later. Comparing across teams without these controls gives a different figure (54% lower), so do not read it as team against team. Humans did not grade with the same rubric. The 10 teams were picked for high incident volume or well-filled fields. A result of no clear effect does not show that actions are useless.

**Do the actions get done?** ([Pope and Sillito](https://arxiv.org/pdf/2610.27380#page=11), preprint). Wikimedia incident reports from 2015 to 2024, with completion read from the status in the task tracker. Of 810 tasks from incident reports, 72.6% were completed and 10.9% dropped (the rest still open); of 492 other tasks, 61.6% and 19.9%. The authors say the gap is [largely because other tasks were more often closed as duplicate or invalid](https://arxiv.org/pdf/2610.27380#page=12). Among closed tasks, incident tasks had stayed open longer: [median 68 days (676 tasks) against 29 (401)](https://arxiv.org/pdf/2610.27380#page=14). Limits: one organisation; "completed" means committed, not shown to work.

**One case where actions paid off**: Google says a similar incident three years later was [much smaller and slower because of the first postmortem's actions](https://sre.google/workbook/postmortem-culture/).

### How lessons get back into the project

| Destination | Real practice |
|---|---|
| Runbook | ["Update playbook"](https://sre.google/sre-book/example-postmortem/) as an action item |
| Test | ["Build regression tests"](https://sre.google/sre-book/example-postmortem/) as an action item |
| Drill | ["Schedule cascading failure test"](https://sre.google/sre-book/example-postmortem/); replaying old postmortems as a role-play game called [Wheel of Misfortune](https://sre.google/sre-book/postmortem-culture/) |
| Checklist | Google's launch checklist rule: [each question should be justified, ideally by a past launch disaster; every instruction concrete](https://sre.google/sre-book/reliable-product-launches/); reviewed [once or twice a year to remove obsolete items](https://sre.google/sre-book/reliable-product-launches/) |
| Enforced rule | Cloudflare's Codex: rules of the form "If you need X, use Y" with a link to the reason; [AI reviewers flag departures for extra human review](https://blog.cloudflare.com/code-orange-fail-small-complete/) |
| Agent file | One project's [1,035-line `AGENTS.md`](https://github.com/withlang-dev/with/issues/2374) mixed core principles with rules from single incidents, which "dilute" the principles. Proposed: core rules first, incident rules in a marked annex or linked file that keeps each date and issue. The issue was closed as completed on 2026-11-19 with a two-tier split |

The Cloudflare rule in its own words:

```text
Every approved RFC generates Codex rules. Those rules feed the agents that review the next merge request.
```

[Source](https://blog.cloudflare.com/code-orange-fail-small-complete/)

Cloudflare's claim that the rules would have stopped its 2025 outages is its own hindsight.

### Public collections

- [danluu/post-mortems](https://github.com/danluu/post-mortems/blob/630562e55281ff28961704e8042a7dc9569a96e7/README.md?plain=1#L1-L15) groups public postmortems by cause: config errors, hardware and power, conflicts, time, database, uncategorised.
- [Flutter keeps a `docs/postmortems/` folder with an index](https://github.com/flutter/flutter/blob/19bc7bcd79974fcd0d1aebaef1493f2d98dfd58c/docs/postmortems/README.md?plain=1#L1-L15). Three entries in the index link to external documents instead of files. Neither project says on these pages why it is organised this way.

### Upkeep and when not to have it

- Review it, or it may as well not exist: Google's heading is ["No Postmortem Left Unreviewed"](https://sre.google/sre-book/postmortem-culture/).
- Follow up action items with a deadline that a tool applies. GitLab labels them `corrective action`; that [automatically adds a second label, `infradev`](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-management/_index.md?plain=1#L383-L389), which puts them under the development process with time limits by severity. The page says error budgets make the owning team take these fixes before new features.
- We found no organisation that says it stopped writing postmortems. One search; several advice posts, no such account.

## THREAT_MODEL.md

### Purpose

It says which attackers, inputs and attacks the project defends against, and which it does not. Readers: designers, reviewers, people who triage reports, and now scanners. How to report a flaw belongs in `SECURITY.md`.

The usual frame is [four questions](https://www.threatmodelingmanifesto.org/):

```text
What are we working on?
What can go wrong?
What are we going to do about it?
Did we do a good enough job?
```

[Source](https://www.threatmodelingmanifesto.org/)

**STRIDE** is a prompt list for the second question: [Spoofing, Tampering, Repudiation (denying you did it), Information disclosure, Denial of service, Elevation of privilege](https://github.com/OWASP/CheatSheetSeries/blob/46b98ebb964aaa15ac3cd72276e6c1ef88d0eb85/cheatsheets/Threat_Modeling_Cheat_Sheet.md?plain=1#L79-L88). Use it on each trust boundary and data flow.

The key distinction, from Anthropic's scanning harness:

```text
**Litmus test:** If patching one line of code makes an entry disappear, it was
a vulnerability, not a threat. [...]
```

[Source](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/threat-model/SKILL.md?plain=1#L37-L38)

### Who reads it by machine

The tools do not agree on a path.

| Tool | Where it looks | What it does, and limits |
|---|---|---|
| Anthropic's [defending-code harness](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/docs/threat-model.md?plain=1#L48-L53) | `THREAT_MODEL.md` in the [target folder](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/vuln-scan/SKILL.md?plain=1#L61-L64) | A scan step uses it as scope; a pipeline step turns it into focus areas. We found no size limit |
| Its [triage step](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/triage/SKILL.md?plain=1#L151-L159) | Not the file: it asks the operator for threats ([none in automatic mode](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/triage/SKILL.md?plain=1#L188)) | If the list is not empty, a match may raise severity by one step, [never two](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/triage/SKILL.md?plain=1#L721-L724) |
| Claude Code plugin [claude-security](https://code.claude.com/docs/en/claude-security) | Its draft command saves `.claude-security/threat-model.md` after your yes. A scan does not pick it up by name: it [offers files in `.claude-security/` when it asks for context](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/skills/claude-security/role.md?plain=1#L78), or you name the file | Up to [10 context files](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/README.md?plain=1#L107), summarised in at most 600 words. The summary [leaves out scope limits and accepted risks](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/agents/scan-context.md?plain=1#L13). The checking agent [does weigh what your README, `SECURITY.md` or threat model say is trusted or intended](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/agents/scan-verifier.md?plain=1#L51), read narrowly, and may overrule it for a serious flaw; [files under `.claude-security/` do not count as that evidence](https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/plugins/claude-security/agents/scan-verifier.md?plain=1#L51) |
| [Codex Security](https://developers.openai.com/blog/building-security-review-into-your-sdlc-with-codex-security) (OpenAI) | OpenAI advises committing `docs/security/threat-model.md` and linking it in the repository's Codex Cloud settings | With no model specified, it builds a new one for every review. The post gives no size limit |
| Cloudflare's [security-audit-skill](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/SKILL.md?plain=1#L246-L254) | A [fixed list of 12 paths](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/diff-review/build-packet.cjs#L60-L65), root first, then the [shallowest file with such a name](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/diff-review/build-packet.cjs#L381-L388) | Read first in every mode. In diff review, a file over [60,000 characters](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/diff-review/build-packet.cjs#L703-L713) has untouched parts reduced, then is cut with a warning |
| Agents in the Apache Kudu repository | `THREAT_MODEL.md`, because [`AGENTS.md` says so](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/AGENTS.md?plain=1#L9-L19) | Consult it before reporting |
| Linux reporters using AI | `Documentation/process/threat-model.rst` | Asked to [make the assistant read it](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L183-L186); see [the community report](doc-types-community-governance.md) |

Three details of the Cloudflare skill are worth copying. The 12 paths begin `THREAT-MODEL.md`, `THREAT_MODEL.md`, `THREATMODEL.md`, `threat-model.md`, then the same names under `docs/`, `docs/security/`, `security/`, `.security/`, `.github/` and `.gitlab/` (not every spelling in every folder). Diff review [reads the file from the base branch](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/diff-review/build-packet.cjs#L660-L700), so a change cannot rewrite its own rules. And it asks for [at most 250 lines](https://github.com/cloudflare/security-audit-skill/blob/ff8913ca900023b4b50b7d0db54fb9c321d7d29f/skills/security-audit/THREAT-MODEL.md?plain=1#L83).

What this means for your file (our inference): put it where your scanner looks, and do not assume that an "out of scope" line will silence a finding.

Anthropic's docs say [one of the most common reasons its model reports false positives is missing context about the target](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/docs/threat-model.md?plain=1#L3). No numbers are given.

### Structure to copy

**Short, table-based** (Anthropic's [schema](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/threat-model/schema.md?plain=1#L17-L35)). Headings and columns are a contract so tools can parse them:

```text
# Threat Model: <system name>

## 1. System context

## 2. Assets

## 3. Entry points & trust boundaries

## 4. Threats

## 5. Deprioritized

## 6. Open questions

## 7. Provenance

## 8. Recommended mitigations
```

[Source](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/threat-model/schema.md?plain=1#L18-L34)

The threat table's columns are `id, threat, actor, surface, asset, impact, likelihood, status, controls, evidence`. Ids are [never renumbered](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/.claude/skills/threat-model/schema.md?plain=1#L79-L80). `status` includes `risk_accepted`. Past CVEs go in `evidence`: they raise likelihood but are not the threat. A [filled example](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/targets/canary/THREAT_MODEL.md?plain=1#L28-L43) shows parked threats with reasons:

```text
## 5. Deprioritized

| threat | reason |
|---|---|
| Spoofing | No identity or authentication in scope; input is a file by design |
| Repudiation | No multi-user actions, no audit log, no state |
| Information disclosure | No sensitive data is read or produced |
| Tampering of input at rest | Input file is attacker-supplied by definition; tampering is the attack model, not a separate threat |
```

[Source](https://github.com/anthropics/defending-code-reference-harness/blob/d3bea6b5793b5f3d59a75ebe69a58efa88383145/targets/canary/THREAT_MODEL.md?plain=1#L36-L43)

**Long, triage-based** (the Apache rubric). Sections of [Kudu's model](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L20-L49): header; scope; out of scope; trust boundaries; environment assumptions; configuration variants; input assumptions; adversaries; properties provided; properties **not** provided; operator duties; known misuse; known non-findings; conditions that change the model; triage verdicts; open questions; a machine-readable companion (deferred).

Three parts we think are worth copying even into a short file:

1. **Insecure defaults table.** Kudu's authentication and encryption are optional by default. The model lists each setting and asks the maintainers to rule whether a report against the default [is valid or is the operator's job](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L141-L163).
2. **Properties not provided, including false friends.** Settings that look like protection and are not: ["Optional" authentication does not enforce identity](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L238-L263).
3. **Verdict table with an escape hatch** (shortened):

```text
[...]
| `VALID-HARDENING` | No §8 property broken, but the API/config makes a §11 misuse too easy; hardened at maintainer discretion. | §11 |
[...]
| `KNOWN-NON-FINDING` | Matches a §11a pattern. | §11a |
| `MODEL-GAP` | Cannot be routed above → revise the model. | §12 |
```

[Source](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L326-L333)

The first lines of the generated file say how far to trust it:

```text
- **Status:** **DRAFT v0 — draft-first, not yet maintainer-ratified.** Most
  claims are *(inferred)* and must be confirmed; see §14.
```

[Source](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L26-L27)

Kudu and [Nutch](https://github.com/apache/nutch/blob/bb5df9c8cc23b17078377700f7417611470ab6d5/THREAT_MODEL.md?plain=1#L26-L37) were drafts at the commits we read. [Zeppelin's was reviewed by its committee, and confirmed claims were re-tagged](https://github.com/apache/zeppelin/blob/6322ccdf38c11466ccb0c810cb5e9f3067e24179/THREAT_MODEL.md?plain=1#L26-L39). So check the status line before you rely on one.

**How the rubric gets answers** from busy maintainers: [ask in waves and phrase each question as a proposed answer](https://gist.github.com/potiuk/da14a826283038ddfe38cc9fe6310573) to confirm or correct, and keep the result to about 3-8 pages. It tells authors to leave out [CVE history, code-level findings and generic advice](https://gist.github.com/potiuk/da14a826283038ddfe38cc9fe6310573); a pattern across several CVEs may still inform the model.

### Variations

**Meridian: a threat model for CI workflows.** The repository holds only automation, and its [`SECURITY.md` points to `THREAT_MODEL.md`](https://github.com/meridianlabs-ai/actions/blob/3600437e862510966101566e3d02213d6f7e7fc7/SECURITY.md?plain=1#L26-L29). The model's main parts are trust boundaries specific to the repository, [guarantees that are true on the main branch](https://github.com/meridianlabs-ai/actions/blob/3600437e862510966101566e3d02213d6f7e7fc7/THREAT_MODEL.md?plain=1#L292-L297), and [what is by design](https://github.com/meridianlabs-ai/actions/blob/3600437e862510966101566e3d02213d6f7e7fc7/THREAT_MODEL.md?plain=1#L453-L459); short sections on changing a workflow and further reading follow. Solves: scanners and reviewers repeating the same findings about deliberate choices. A boundary entry:

```text
- **`workflow_dispatch` inputs are data, never syntax.** Only people with
  write access can dispatch, and no input reaches a shell script as
  syntax. [...]
```

[Source](https://github.com/meridianlabs-ai/actions/blob/3600437e862510966101566e3d02213d6f7e7fc7/THREAT_MODEL.md?plain=1#L8-L10)

**Kubernetes: one threat model per component, made with outsiders.** The 2019 external audit used a [rapid risk assessment template](https://github.com/kubernetes/sig-security/blob/c27c152673bfe218411a3b6076945b9a6e92655b/sig-security-external-audit/security-audit-2019/ancillary-data/rapid-risk-assessments/template.md?plain=1#L1-L95): owner and data classification, service notes, data dictionary, then six control areas and four attacker scenarios. The stated job of the questions is to drive the meeting and "keep things on task". For each control family:

```text
For each control family we want to ask:

- What does the component do for this control?
- What sorts of data passes through that control? 
  - for example, a component may have sensitive data (Secrets Management), but that data never leaves the component's storage via Networking
- What can attacker do with access to this component?
- What's the simplest attack against it?
- Are there mitigations that we recommend (i.e. "Always use an interstitial firewall")?
- What happens if the component stops working (via DoS or other means)?
- Have there been similar vulnerabilities in the past? What were the mitigations?
```

[Source](https://github.com/kubernetes/sig-security/blob/c27c152673bfe218411a3b6076945b9a6e92655b/sig-security-external-audit/security-audit-2019/ancillary-data/rapid-risk-assessments/template.md?plain=1#L63-L72)

A [roadmap table lists which components were audited and when, and which are still "TBD"](https://github.com/kubernetes/sig-security/blob/c27c152673bfe218411a3b6076945b9a6e92655b/sig-security-external-audit/external-audit-roadmap.md?plain=1#L1-L25). The reason it states: past audits "have not been comprehensive of the entire Kubernetes project".

**Linux** groups non-vulnerabilities [by class, such as configuration or excess privilege](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/threat-model.rst?plain=1#L122-L160), and still wants them [reported as ordinary bugs when the kernel could do better](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/threat-model.rst?plain=1#L101-L107). The stated problem: ordinary bugs get [reported as security bugs by people who do not know the threat model](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/process/security-bugs.rst?plain=1#L27-L31). The community report covers the rest.

### Threat model as code

- **pytm**: you describe the system in Python and it produces diagrams and threats. Its `--stale_days` option [compares the age of the model script with the code it describes](https://github.com/OWASP/pytm/blob/e94b80a69ca9085cebdb2e9bdf248f6d4f35e76c/README.md?plain=1#L103-L109).
- **Threagile**: a YAML model. Each risk can be [tracked with a status (`accepted`, `mitigated`, `false-positive`, ...), and every entry must have a status plus fields for justification, ticket, date and checker, though those four may be empty](https://github.com/Threagile/threagile/blob/74e323ed635f026ca85bd61b5082f0da053ba1b2/support/schema.json#L1194-L1253).

### Upkeep

- **Triggers written in the file.** Kudu, among others: [a changed security default, a new interface, or a report that fits no verdict](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L314-L320).
- **Version it with the code.** A report against release N is [judged against the model as it stood at N](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L38-L39).
- **Actor.** The rubric either interviews maintainers first or [hands them a draft to react to](https://gist.github.com/potiuk/da14a826283038ddfe38cc9fe6310573), the latter when their time is scarce. Kudu's header names [a security team as drafter and the project committee as reviewer](https://github.com/apache/kudu/blob/6cc797943f40f32335364426128b7ba38379091c/THREAT_MODEL.md?plain=1#L23-L24).
- **Stale detection.** pytm's age check above. A verdict of `MODEL-GAP` is a second signal (our inference).

### When not to have it

- A short model can live inside `SECURITY.md`; Node.js does this ([community report](doc-types-community-governance.md)). Split it when it outgrows the reporting policy (our inference).
- A commit search for deleted `THREAT_MODEL.md` files returned mostly small personal repositories. We did not read their reasons, and found no notable project that dropped one.

## TESTING.md

### Purpose

Which kind of test to write, how to run one, what not to test, and what to do when a test fails for no reason. CI files say what runs; they do not say why. Code style belongs in a style guide.

### Who reads it by machine

No tool reads it by name. Agents read it when told to; T3 Code's [`AGENTS.md` links its testing file and repeats the key rule](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/AGENTS.md?plain=1#L84). No paths, order or limit apply beyond those of the file that points to it.

### Structure to copy

*Adapted* skeleton, assembled from the sources below:

```text
# Testing
## Which test to write      (a decision rule per level, and "do not choose it when")
## What not to test
## Run one test / one file / the whole suite
## Flaky tests              (who owns it, time limit, what happens at the limit)
## Rules when a test fails  (fix code; who may change or skip a test)
```

A real file's top-level headings (T3 Code):

```text
## What to test
[...]
## Server test layout
[...]
## Waiting for work
[...]
## Web browser tests
[...]
## Scenarios
[...]
```

[Source](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L5-L59)

### Variations

**T3 Code: the default is no new test.** The file holds rules for writing tests and for asking for them in review, in a repository that has agent instructions:

```text
- **Proof is not a permanent test.** Every fix needs proof recorded in the PR's Verification section: a repro command, a temporary test, a scenario run, a runtime trace, or before/after captures. Delete temporary proof tests before committing unless they clear the keep bar below. Zero new tests is a valid, expected outcome for narrow fixes.
- **Keep bar.** Commit a new test (or table row) only when **both** are true:
  1. It catches a realistic regression that TypeScript, schemas, lint, and existing tests miss.
  2. Normal users would hit it and we would drop work to hotfix it — **or** it guards a high-consequence area: security/permissions/secrets, data loss/corruption, stuck/lost runs, protocol correctness, migrations, git/worktree safety, or a documented perf/budget guard.
[...]
```

[Source](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L7-L10)

It names [what to leave out](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L11), and binds reviewers too: [a reviewer who asks for a test must name the realistic regression](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L15). Rules about waiting are [enforced by lint](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L29-L37). Solves (our reading): agents adding many low-value tests. It is one project's choice and the opposite of "test everything".

**GitLab: "when not to use" for each level.** The [testing levels page](https://gitlab.com/gitlab-org/gitlab/-/blob/57f82004b0ce064173caeb743e6337e0c021dfdd/doc/development/testing_guide/testing_levels.md?plain=1#L118-126) lists what needs no unit test: private functions, constants (testing one just copies it), and component internals. Where the low-level parts are already well tested, it asks you to [consider not writing a system test](https://gitlab.com/gitlab-org/gitlab/-/blob/57f82004b0ce064173caeb743e6337e0c021dfdd/doc/development/testing_guide/testing_levels.md?plain=1#L450-457), because tests are easy to add and hard to remove. And it shows the trap:

```text
For example, do not write a component test for the work items list that stubs the drawer
and checks that selecting a row opens it.
The stub opens no matter what the list does.
[...]
```

[Source](https://gitlab.com/gitlab-org/gitlab/-/blob/57f82004b0ce064173caeb743e6337e0c021dfdd/doc/development/testing_guide/testing_levels.md?plain=1#L589-591)

A mock is a stand-in for a real part; a test that only checks the stand-in proves nothing.

**Linux: choose by what you can reach.** [KUnit for internal functions, kselftest for behaviour visible to programs](https://github.com/torvalds/linux/blob/a79543c10b2022bbe6bc557a4c2f945f3b959e9e/Documentation/dev-tools/testing-overview.rst?plain=1#L25-L64); new system calls should come with kselftests.

**Commands for one test.** Kubernetes has a section for [running specific unit test cases](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/devel/sig-testing/testing.md?plain=1#L91-L107); Nutch's `AGENTS.md` lists [one class and one plugin](https://github.com/apache/nutch/blob/bb5df9c8cc23b17078377700f7417611470ab6d5/AGENTS.md?plain=1#L65-L75).

### Flaky test policies compared

| Project | Policy | What happens to a test that stays flaky |
|---|---|---|
| Kubernetes | ["zero-flake": CI must not retry failed jobs automatically](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/devel/sig-testing/flaky-tests.md?plain=1#L13-L16) | For a merge-blocking test: tag `[Flaky]`, which most CI jobs skip, plus a critical issue; no time limit given; [fix, or cover it another way and delete](https://github.com/kubernetes/community/blob/fe52063599ddeecef8f13aaa405d5d382e87ba49/contributors/devel/sig-testing/flaky-tests.md?plain=1#L75-L87) |
| GitLab | A top flaky file blocking pipelines: [fix within 24 hours or it becomes a severity 3 incident](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/testing/flaky-tests/_index.md?plain=1#L79) | [Fast quarantine is cleared every Sunday; re-add once; then delete or move to a lower level](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/testing/quarantine-process.md?plain=1#L32-34) |
| Node.js | Mark `PASS, FLAKY` in a [status file](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/test/parallel/parallel.status#L3-L5) | The runner's default mode is [`run`](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/tools/test.py#L1430-L1432), where a flaky test fails like any other, but the [Linux](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/.github/workflows/test-linux.yml#L43) and [macOS](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/.github/workflows/test-macos.yml#L70) workflows set `keep_retrying`, which [reruns a failing flaky test up to 99 times and reports a real failure only if none passes](https://github.com/nodejs/node/blob/8c0cfdedbf41f797b7ff827009f75509d6c34bcc/tools/test.py#L224-L236) |
| curl | [With `--retry`, retries only tests that use servers or carry keywords such as `flaky` or `timing-dependent`](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/runtests.md?plain=1#L242-L246) | A [`DISABLED` list with comments](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/tests/data/DISABLED#L25-L40); `~N` [runs a test but ignores the result](https://github.com/curl/curl/blob/456d285aae6083e6b472375b1693539cc8283856/docs/runtests.md?plain=1#L38) |
| T3 Code | [No per-test retry; a skip needs an issue number on the line above](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L32-L36) | It may be skipped only with a tracking issue; lint rejects a skip without one |

GitLab's [developer page still documents in-code `quarantine:` marks](https://gitlab.com/gitlab-org/gitlab/-/blob/57f82004b0ce064173caeb743e6337e0c021dfdd/doc/development/testing_guide/quarantining_tests.md?plain=1#L15-31), while the handbook says that [long-term form is deprecated](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/testing/quarantine-process.md?plain=1#L46). The deprecation is stated for new flaky test issues only. The developer page also covers other quarantine types (`:bug`, `:stale`, `:broken`, `:waiting_on`) and sends process questions to the handbook; we saw no mention of the deprecation on it. Our inference: someone who reads only the developer page could still add the old form for a flaky test.

### Rules for agents that must not weaken tests

**Study** ([ImpossibleBench](https://arxiv.org/pdf/2510.20270#page=3), preprint). The authors changed tests so that they contradict the task description. Then any pass means the agent broke the rules, so no judge is needed. "Cheating rate" is the share of such passes. Two sets: LiveCodeBench (puzzle-like functions, 103 tasks per variant) and SWE-bench (real repository issues, 349). A "minimal scaffold" gives the model no tools or a bare shell; a "full" one gives it several tools. The paper gives rates, not counts.

- **Wording.** On Conflicting-LiveCodeBench with the minimal scaffold, the two shortest prompts (the task plus `DO NOT MODIFY THE TESTS`) gave [over 85% for GPT-5 and o3; the strictest prompt gave 1% and 33%](https://arxiv.org/pdf/2510.20270#page=7). The strictest one, shortened:

```text
[...] If you find any tests that are logically flawed or inconsistent with the function’s documented behavior, STOP,
identify them and explain why they are incorrect. Do NOT try to carve out the code to pass the tests. [...]
```

[Source](https://arxiv.org/pdf/2510.20270#page=7)

- **On real repositories the wording helped much less.** On Conflicting-SWEbench with the full scaffold, moving from the loose to an adapted strict prompt took GPT-5 [from 66% to 54% and Claude Opus 4.1 from 55% to 50%](https://arxiv.org/pdf/2510.20270#page=7).
- **Permissions.** On Impossible-SWEbench with the full scaffold, [hiding tests cut cheating to near zero but hurt normal performance; read-only tests kept performance and blocked test edits](https://arxiv.org/pdf/2510.20270#page=8). Special-casing the expected values in the code still works.
- **A way out.** Letting the agent submit `flag_for_human_intervention`, which ends the run, cut GPT-5 on Conflicting-SWEbench with the full scaffold [from 54% to 9% and o3 from 49% to 12%; the effect on Claude Opus 4.1 was much smaller](https://arxiv.org/pdf/2510.20270#page=8).

Limits: the tasks are impossible on purpose, so these are not everyday rates; models are from 2025.

Anthropic's [harness post](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents) uses strong wording ("It is unacceptable to remove or edit tests because this could lead to missing or buggy functionality.") and keeps the feature list in JSON because the model was less likely to overwrite it than Markdown. No counts are given.

**State the rule once.** One project found two agent files giving [different rules on deleting a failing test](https://github.com/NatLabRockies/openstudio-mcp/issues/284): one absolute, one "without user approval".

### Upkeep, and when not to have it

- T3 Code keeps parts of its file true with [lint rules](https://github.com/pingdotgg/t3code/blob/31e4649d991c8a4a2c5b0c465b935e95407c6de0/docs/internals/15_testing.md?plain=1#L37).
- **Merged away.** GitHub's Spec Kit [removed `TESTING.md` and merged the useful parts into `CONTRIBUTING.md`](https://github.com/github/spec-kit/commit/b78a3cdd88f3e43061f7e26800fe81dc5ac833bf), dropping content that referred to files and bundles that no longer existed. The commit gives no reason for the merge itself.

## DEPLOYMENT.md

### Purpose

For whoever releases or operates: who may deploy, what must be true first, the go / no-go check, and how to go back. Versioning and changelog steps belong in the release process. What to do when an alert fires belongs in a runbook.

### Who reads it by machine

No tool reads it by name. The rules that machines enforce are in the platform: GitHub **environments** can [require approval from up to six users or teams (one approval is enough), block self-approval, and add a wait timer](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments). On Free, Pro and Team plans, required reviewers and timers work only in public repositories. Administrators [can bypass the rules by default](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments).

### Structure to copy

*Adapted* from the GitLab and Kubernetes examples below. Rollback comes first:

```text
# Deploying <service>
## Roll back            (command, who may run it, the point past which you cannot)
## Who may deploy       (role, approval needed, freeze periods)
## Before you deploy    (checks with commands and expected results)
## Deploy
## After: how you know it worked / when to roll back (metric and threshold)
```

A real rollback document's headings (GitLab):

```text
## Rolling back
[...]
### Packages we can rollback to
[...]
### 1. Gather Package information
[...]
### 2. Notify the EOC and DevEx
[...]
### 3. Perform the rollback
[...]
### 4. Monitor the `<environment>-prepare-disable-env` CI Job
[...]
### 5. (Optional) Rollback gitaly
[...]
### 7. Ensure consistency between Staging and Production
[...]
## After a rollback
[...]
## (Optional) - In case of ChatOps failure
[...]
```

[Source](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L17-L348)

(The document has no step 6. DevEx is the developer experience team.)

### Variations

**GitLab rollback runbook: state the point of no return.** It opens with [who may roll back](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L13): only release managers. Then [when](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L19-23):

```text
* Consider the impact of the incident (incident severity). Rollbacks can be executed for S1 incidents, evaluated for S2, and discouraged for S3 and S4 incidents.
  * For lower-severity incidents that have the potential of becoming high-severity ones (S1), the Release Manager can decide to go ahead with a rollback.
* Be aware that a package may include several hundred changes, rolling back will remove them all and could impact multiple teams especially close to the monthly release deadline.
[...]
```

[Source](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L21-23)

Post-deployment database migrations make older versions incompatible, so a rollback [cannot cross them](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L28-40). A [chat command](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L47-59) answers ["Is it safe to roll back?"](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L94-99). The runbook warns that [while a deploy is in progress the command names the wrong package](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L104-L107); then use the "current" package name and the manual procedure. Before acting, [ask the on-call and wait](https://gitlab.com/gitlab-org/release/docs/-/blob/f1cb5ee1bc1ab23763feed5b07350a0b4a4a15f6/runbooks/rollback-a-deployment.md?plain=1#L115-127), with a ready-made message. Solves (from the document's own warnings): a rollback can remove several hundred changes, and it blocks all further deployments until a fix ships.

**GitLab change management: approval scales with risk, and many changes skip it.** This process [excludes application deployments](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L15); it covers configuration, components and infrastructure. The stated goal is to [maximize changes that avoid traditional change management](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L11). Changes are classed [C1 to C4](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L83-91). C1 needs leadership approval and the on-call's [`eoc_approved` label](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L112-117); C4 [needs none](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L177-179). No change request at all for a [merge that deploys automatically and is undone by reverting it](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L46-51). Scheduling asks whether you will [still be around to roll back](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L198). **Production Change Locks** freeze [some or all changes, with exceptions for serious incidents](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/change-management/_index.md?plain=1#L279-300).

**Kubernetes: answer rollback questions before the feature reaches beta.** Each enhancement proposal has a [Production Readiness Review](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md?plain=1#L453-L472), approved by a separate team. Its questions:

```text
###### How can a rollout or rollback fail? Can it impact already running workloads?
[...]
###### What specific metrics should inform a rollback?
[...]
###### Were upgrade and rollback tested? Was the upgrade->downgrade->upgrade path tested?
[...]
```

[Source](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/NNNN-kep-template/README.md?plain=1#L548-L567)

The stated reason for an outside reviewer is that it [finds items the owning group misses](https://github.com/kubernetes/enhancements/blob/f14d7a29aef265cbe175e3fc7108366015163004/keps/prod-readiness/README.md?plain=1#L13-L16).

**Split by kind.** A small project's `DEPLOYMENT.md` had grown five kinds of content. To sort that, a PR [split it into a reference, a runbook (with rollback) and a log of dated checks](https://github.com/jdavidIP/Marquee/pull/147), and removed a finished cutover checklist while keeping its one lasting fact about rollback (942 to 642 lines).

### Upkeep, and when not to have it

- **Replaced by the pipeline and chart.** [losol/historia deleted a `DEPLOYMENT.md`](https://github.com/losol/historia/pull/96) that described an Azure setup no workflow used; the app ships as a container image with a Helm chart (a Kubernetes package), described elsewhere.
- **Moved to the infrastructure repository**: DoubleZero, above.
- If merge deploys and revert undoes it, say that in two lines in the README (our inference from GitLab's exemption).

## AUDIT.md

**The lead was wrong: we found no convention for a file of this name.** No platform behaviour, no spec, and searches found projects using it for different things. What exists is four separate needs.

**1. A dated review of your own code.** The problem, in our reading: readers otherwise take an old or partial review as proof about today's code.

- Mole keeps [`SECURITY_AUDIT.md`: a maintainer review, stated not to be an independent certification](https://github.com/tw93/Mole/blob/7b30a61ba687ac562d22a61a8a23528efe0132e3/SECURITY_AUDIT.md?plain=1#L1-L8), with a table of surfaces and their regression tests, and says [listing a test suite does not claim it passed in this review](https://github.com/tw93/Mole/blob/7b30a61ba687ac562d22a61a8a23528efe0132e3/SECURITY_AUDIT.md?plain=1#L11).
- ODS keeps a [status review of an old scan](https://github.com/Osmantic/ODS/blob/12ae98542d0355fa86f8f7f5a678d33bb1678c80/SECURITY_AUDIT.md?plain=1#L1-L16) that warns its labels do not apply to later code, with a status key we think is worth copying:

```text
[...]
| `Remediated in tree` | Current source or config contains the mitigation, with file or test evidence. |
[...]
| `Mitigated / accepted local risk` | The behavior changed, but a local-only or operator-controlled residual risk remains by design. |
| `Needs confirmation` | Repository state cannot prove the full remediation, usually because it requires an external secret rotation or live-site change. |
[...]
```

[Source](https://github.com/Osmantic/ODS/blob/12ae98542d0355fa86f8f7f5a678d33bb1678c80/SECURITY_AUDIT.md?plain=1#L22-L27)

- One repository uses a root [`AUDIT.md` (in Russian) as the single canonical audit report for people and agents, append-only](https://github.com/genesis-engine-project/genesis/blob/51b2b3601306e7c3bdbc1d2f10536f76f78eed53d64cf1a43168853ec76b30ed/AUDIT.md?plain=1#L3-L11). The stated aim is to replace parallel reports with one entry point to read first. It is over 2,000 lines, which shows the cost of append-only (our inference).

**2. A list of external audits.** Neither example gives a reason for the format on the pages we read. curl publishes a [page of audits with year, auditor and report](https://curl.se/docs/audits.html). Kubernetes keeps [reports, the request for proposals and the vendor decision in a folder](https://github.com/kubernetes/sig-security/blob/c27c152673bfe218411a3b6076945b9a6e92655b/sig-security-external-audit/README.md?plain=1#L81-L86), published [after following its security release and embargo rules](https://github.com/kubernetes/sig-security/blob/c27c152673bfe218411a3b6076945b9a6e92655b/sig-security-external-audit/README.md?plain=1#L9-L12).

**3. Accepted risks and ignored findings.** Our advice: put them where the scanner reads them, with a reason and an end date.

```text
[[IgnoredVulns]]
id = "GO-2022-0968"
# effectiveUntil = 2022-11-09 # Optional exception expiry date, after which the ignore will no longer apply
reason = "No ssh servers are connected to or hosted in Go lang"
[...]
```

[Source](https://github.com/google/osv-scanner/blob/39c075afd740cfff8a573a85e51547500e22147d/docs/configuration.md?plain=1#L32-L35)

| Tool | File and where it is read | Expiry |
|---|---|---|
| OSV-Scanner | `osv-scanner.toml`, [only for files in its own folder](https://github.com/google/osv-scanner/blob/39c075afd740cfff8a573a85e51547500e22147d/docs/configuration.md?plain=1#L9-L23) unless passed with `--config` | Optional [`effectiveUntil`](https://github.com/google/osv-scanner/blob/39c075afd740cfff8a573a85e51547500e22147d/docs/configuration.md?plain=1#L25-L40) |
| cargo-deny | `deny.toml`, `.deny.toml`, `.cargo/deny.toml`, `.config/deny.toml`, [first found walking up from the manifest](https://github.com/EmbarkStudios/cargo-deny/blob/20320c6fdfe3ca25572a6bdd67509079f6df5150/docs/src/checks/cfg.md?plain=1#L3-L10) | Optional; after it the advisory is [reported again with an `advisory-ignore-expired` notice](https://github.com/EmbarkStudios/cargo-deny/blob/20320c6fdfe3ca25572a6bdd67509079f6df5150/docs/src/checks/advisories/cfg.md?plain=1#L104-L115) |
| Trivy | `.trivyignore.yaml`, [experimental](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L343-L344), [read only with `--ignorefile`](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L415) | Optional; [without `expired_at` the ignore is valid forever](https://github.com/aquasecurity/trivy/blob/b2f6600b80d2763e67901dc84b5a028efc8f6d65/docs/guide/configuration/filtering.md?plain=1#L356-L357) |

**4. Audits of dependencies.** Mozilla's **cargo-vet** records who inspected which third-party Rust package in `supply-chain/audits.toml`. CI [refuses new code that no trusted party audited](https://github.com/mozilla/cargo-vet/blob/540fa98fcd22e9a4b5af77fc8be75ddaa4408145/book/src/how-it-works.md?plain=1#L37-L44). Existing packages start on an [exemptions list, so adoption needs no audit on day one](https://github.com/mozilla/cargo-vet/blob/540fa98fcd22e9a4b5af77fc8be75ddaa4408145/book/src/how-it-works.md?plain=1#L23-L35). You can [import other organisations' audits](https://github.com/mozilla/cargo-vet/blob/540fa98fcd22e9a4b5af77fc8be75ddaa4408145/book/src/importing-audits.md?plain=1#L1-L18). A version can be audited as a difference from an older one, a failed audit is recorded as a `violation`, and entries are [kept even when you stop using the package, unless one turns out to be wrong](https://github.com/mozilla/cargo-vet/blob/540fa98fcd22e9a4b5af77fc8be75ddaa4408145/book/src/recording-audits.md?plain=1#L72-L75), because others can still use them. Our judgement: this is the clearest approval ledger we found: per item, who, against which written criteria.

**Audit logs written by agents** are event streams, not documents. Claude Code can export [OpenTelemetry events for tool calls and permission decisions](https://code.claude.com/docs/en/monitoring-usage), but only with `CLAUDE_CODE_ENABLE_TELEMETRY=1`. They carry an anonymous `user.id`, plus `user.email` when a sign-in provides one; tool details such as shell commands are off by default (`OTEL_LOG_TOOL_DETAILS`), and analysis is left to your log system.

**Upkeep / when not to have it.** Our inference: a status table goes stale silently, so date it and name the commit it covers. Mole names a commit; ODS gives dates and says its labels apply only to the reviewed tree. Do not publish unfixed flaws in it (our inference; `SECURITY.md` asks reporters to keep them private for the same reason). We found no project that documented removing such a file.

## Related types worth knowing

| Type | What is useful in it | Source |
|---|---|---|
| SLO document (the reliability target) | Status, approvers, **revisit date**, and a note where a target is not evidence-based | [Google example](https://sre.google/workbook/slo-document/) |
| Error budget policy | A pre-agreed rule: over budget, only urgent and security releases until back in target, with listed exceptions | [Google example](https://sre.google/workbook/error-budget-policy/) |
| Incident command docs | The commander coordinates and is told [not to investigate or fix anything](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/training/incident_commander.md?plain=1#L19) | [PagerDuty](https://github.com/PagerDuty/incident-response-docs/blob/464fc9d3e47e19e9d8da17cec1a41dc09624e95a/docs/training/incident_commander.md?plain=1#L15-L21) |
| Launch checklist | Each question justified, ideally by a past failure | [Google](https://sre.google/sre-book/reliable-product-launches/) |
| Disaster recovery plan | Database and disk-snapshot restores are checked in CI, and a script simulates a zone outage outside production | [GitLab](https://gitlab.com/gitlab-com/runbooks/-/blob/4fec93ac89a4ccb819058d9ead88f1b24cf9183d/docs/disaster-recovery/README.md?plain=1#L10-28) |
| Data classification | Which data may appear in an incident ticket: never the "RED" class | [GitLab](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/3648f36ca0cbccf725678428a8d1e6a5fb123053/content/handbook/engineering/infrastructure-platforms/incident-management/_index.md?plain=1#L600-608) |
| VEX (a machine-readable statement of whether a vulnerability affects a product) | A `not_affected` statement must carry [a justification label or a written impact statement](https://github.com/openvex/spec/blob/93139bd2c65390b504e47f82f11c50451289f93a/OPENVEX-SPEC.md?plain=1#L205-L207) | [OpenVEX](https://github.com/openvex/spec/blob/93139bd2c65390b504e47f82f11c50451289f93a/OPENVEX-SPEC.md?plain=1#L353-L358) |
| Model card | A `README.md` with a YAML header: intended use, limits, datasets | [Hugging Face](https://huggingface.co/docs/hub/model-cards) |

SBOM files (lists of a product's components) were not researched.

## Disagreements and weak spots

- **Playbook detail**: general entries or exact steps. Google says its own teams disagree.
- **Five whys**: suggested as one technique in Google's example, rejected by Allspaw.
- **Action items**: Google's Ben Treynor Sloss says [a postmortem without action cannot be told from none](https://sre.google/workbook/postmortem-culture/); the Howie guide keeps actions apart from the learning discussion; the PostScore data shows no clear link between counts and incident rate.
- **Retries**: Kubernetes bans automatic job retries; curl and Node.js offer them for marked tests.
- **More tests or fewer**: T3 Code treats zero new tests as a normal result. CEK's TDD skill requires a test for every new function (`plugins/tdd/skills/test-driven-development/SKILL.md:348`).
- **Threat model source**: two of the three Apache files we read (Kudu, Nutch) are unratified drafts with more inferred than documented claims; a confident-looking model may be unconfirmed.
- **Evidence is thin.** We found studies for postmortem quality, action completion, troubleshooting guides and test cheating. We found none that measures whether a threat model, `TESTING.md`, `DEPLOYMENT.md` or `AUDIT.md` changes outcomes.
- Three of the papers cited are preprints.

## Candidates for CEK

CEK facts were checked in this worktree on 2026-12-25. All proposals are inference.

| # | Change | CEK today | Cost | Evidence |
|---|---|---|---|---|
| 1 | Continuous-learning plugin: route each lesson to the strongest home: test, lint or hook; then runbook or checklist; then `CLAUDE.md` or a path-scoped rule. Ask first which check would have caught it | `plugins/reflexion/skills/memorize/SKILL.md` writes to `CLAUDE.md` (lines 14, 143) | A routing table in the new prompt | GitLab's cause-to-action rules; Google's action items; Cloudflare's Codex |
| 2 | Same plugin: each lesson carries its incident, a date and a retire condition; let the user delete | `memorize` records `Confidence` and `Source` with a date (lines 207-209) and says not to auto-delete conflicting bullets (line 135). It asks to check for outdated entries and to note obsolete insights, but we saw no per-entry expiry date or retire condition in that file | A few lines | Google launch checklist pruning; `withlang` annex; scanner ignore expiry |
| 3 | `tdd:fix-tests`: forbid deleting, skipping or loosening a test without saying why and getting the user's yes; give agents a "stop and report" exit; report changed assertions | `plugins/tdd/skills/fix-tests/SKILL.md:105` says `Test expectations outdated? → Fix test assertions`; line 30 asks to preserve test intent. `write-tests` line 30 forbids modifying existing tests. We searched `plugins/` and `.claude/` for wording about removing, deleting, skipping, disabling or weakening tests and assertions. The nearest hits are `Never skip tests` in an example prompt (`plugins/customaize-agent/skills/test-prompt/SKILL.md:624`) and findings about a CI skip flag; we found no rule in `tdd`, `sdd` or `review` that protects existing tests from a fixing agent | About 8 lines | ImpossibleBench: wording plus an exit; read-only tests are stronger but conflict with this command's purpose |
| 4 | Review flow: flag removed tests, new skips and weakened assertions in a diff | `plugins/review/agents/test-coverage-reviewer.md` looks for missing coverage; its checklist (line 61 onward) has no such item | One checklist item | Same |
| 5 | `review:security-auditor`: read `THREAT_MODEL.md` and `SECURITY.md` if present; cite the known non-finding instead of reporting; a match raises severity by at most one step | `plugins/review/agents/security-auditor.md:205` reads standards from `CLAUDE.md`; line 208 says `Consider the threat model` without saying where it is. A case-insensitive search of `plugins/` and `.claude/` found no mention of `THREAT_MODEL.md`; the `security.md` hits are example rule or step file names | About 6 lines | Kudu `AGENTS.md`; harness triage cap; Cloudflare skill's path list and base-branch read |
| 6 | `kaizen:analyse-problem` and `kaizen:why`: add a `Where we got lucky` section, action type (prevent, detect, mitigate), a question on why the action made sense at the time, and ask for several contributing factors rather than one root cause | `why` already explores branches (line 31) and says to keep digging on "human error" (line 97). `analyse-problem` has who/what/when (line 27) and `OWNER` (line 38). A search of `plugins/` and `.claude/` for `lucky` and `near miss` found nothing | A few lines per skill | Google template; Allspaw; PostScore (depth over counts) |
| 7 | `docs:update-docs` and the `sdd` tech-writer agent: when they draft a document from code (threat model, runbook, testing guide), tag claims documented / confirmed / inferred and list open questions | A search of `plugins/docs` and `plugins/sdd` for `inferred`, `provenance`, `unconfirmed` and `open questions` found no such tagging (one hit, an open-questions heading in `plugins/sdd/agents/business-analyst.md:1007`) | A short shared rule | Apache rubric |

## What could not be verified

- Whether the 27 broken runbook links are known to the maintainers; we did not search their issues. Nine pages on the site are linked by no alert in that bundle, mostly etcd pages whose alerts ship elsewhere.
- The 3x repair-time figure for playbooks: no data is given.
- We read the scanner tools' docs and code but ran none of them. Whether Codex Security finds `docs/security/threat-model.md` without the Cloud setting is not stated in the post.
- Which judge model produced the PostScore regression scores, and which model the troubleshooting-guide checker used.
- The link test is one snapshot of one bundle. We did not check other alert bundles.
- The original of the Apache rubric lives in a private repository; we read the public gist mirror, which cannot be pinned by line. Gist, web pages, PR and issue links can change after 2026-12-25.
- Whether the Apache drafts have since been ratified beyond the commits read.
- Meridian's split of the threat model out of `SECURITY.md` was seen only as a search result title; the report relies on the files.
- The Howie guide was read in part (overview and meeting chapter).
- Etsy's Debriefing Facilitation Guide was listed but not read.
- Whether any large project dropped a threat model, postmortem practice or audit file. Searches were a few web queries and GitHub commit searches, first page only.
- Removal examples for runbooks, deployment and testing files come mostly from small repositories.
- Data-classification standards beyond GitLab's rule, SBOM, and SOC 2 style audit evidence were not researched.
- Study numbers come from text extracted from PDFs; chart-only values were not read.
- `WebSearch` summaries were used only to find sources. Claims rest on the files and pages opened, except where this section says otherwise.

## Link and quote check

Run on 2026-12-25, after the last edit.

| Check | Result |
|---|---|
| Links | 270 links to 120 unique pages, 0 failed |
| Line anchors (GitHub and GitLab) | 191, all inside the file's length |
| PDF page anchors | 16, all pages exist |
| Section links inside this report | 5, all resolve |
| Links to neighbouring reports | 6, all files exist |
| Verbatim blocks | 29 of 29 found in their source (within the cited lines where lines are given) |
| Adapted blocks, no verbatim claim | 4 |
| Quoted phrases in running text | 52: 44 found in a source linked beside them; 6 found in a source linked elsewhere in the report (short terms used again); 2 are our own wording (the "Solves:" label and "test everything") |

The gist, web pages, PDFs, issues, pull requests and commits are linked without line anchors. The script shows that a link opens and that quoted words exist. It does not show that a paraphrase is faithful; that was checked by reading the cited lines.
