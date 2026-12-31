# Compound Engineering, group 8: the scripts and state behind the learning loop

## 1. Scope

- **Repo:** https://github.com/EveryInc/compound-engineering-plugin at `58772c33a194cf357392147c3718b82d54e2f812`, plugin 3.42.0
- **Date:** 2026-12-24
- **Question:** which parts of capturing, checking, finding and pruning lessons are done by code, how, and what would it take to rebuild them for Claude Code only?
- **Builds on:** the first pass, [`compound-engineering-plugin.md`](compound-engineering-plugin.md). Its findings are cited as A1, A13 and so on.

CE is their plugin, CEK is yours. **My reading**, **My measurement** and **Illustration** mark what is mine. The rest is what the repo or a linked page says.

**Read in full:** `ce-compound/scripts/` (all seven scripts); `ce-retro/scripts/retro-state.py`; `ce-sweep/scripts/sweep-state.py`; the prompts that call them (`session-history.md`, `session-historian.md`, `sessions-and-window.md`, `session-miner.md`, `ledger.md`, `candidates-and-proof.md`, `grounding-validation.md`, `run.md`); `schema.yaml`; the four `ce-sweep` references the first pass skipped, plus its Slack and GitHub adapters; the six optional reviewer prompts; the `ce-retro` plan and eval pack; the three solution files you named, and eight more.

**Read in part:** the tests (all test names, bodies where an edge case mattered); `assembly.md`, `research.md`; the CI workflow; about 20 pull request descriptions; `rules.ts` of `compound-cli`, the external tool their CI uses; Claude Code's documentation on hooks, sessions and retention.

**Not read:** `antigravity.py` and `analyze_riffrec_zip.py` beyond their size, the email adapter, most review threads on the pull requests.

**Not run:** any of the repo's scripts. Where I measured something I used my own code and say so. The two copies of `session-history/` in `ce-compound` and `ce-retro` are identical by diff, and [a test keeps them so](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/session-history-parity.test.ts#L20-L33).

## 2. Most valuable findings

1. **Code guards the edges; the model does the finding and the pruning.** Scripts read logs, keep state and check citations. No script searches the lesson store, ranks a lesson, counts its use, or decides that one is dead. [S1](#s1)
2. **A log parser fails by omission, and it happened three times.** Content went missing while the scripts exited normally, twice with `parse_errors: 0`. The useful check compares the result with what a session of that size must contain. One script still has the bug. [S3](#s3)
3. **The extract drops the reason a command failed.** For Claude it keeps the first line of the error, which for Bash is `Exit code 1`. It also hides which call in a run failed, and drops replies such as "no, revert that". [S2](#s2)
4. **The citation check runs once, when the lesson is written. Nothing repeats it.** One lesson went stale 38 days after its last refresh and nothing noticed. [S4](#s4)
5. **A schema that only the model checks leaks.** When they added a real check in CI it found 5 errors in 63 lessons. The first pass missed this CI job. [S5](#s5)
6. **There is a trace from a lesson to later work, so the loop does pay off at least sometimes.** The plan cited the lesson, the first code ignored it, and review put it in. [S7](#s7)
7. **Their tag search cannot match most of their own lessons.** The pattern expects tags on one line; 61 of 82 lessons list them one per line. [S8](#s8)
8. **No code removes secrets**, and the eval that covers secrets plants one where the extractor would drop it anyway. [S9](#s9)
9. **For Claude Code only, most of the extraction code goes away.** About 2,100 lines serve six harnesses. A 36-line prototype covers Claude, and hooks hand over what discovery has to reconstruct. [Section 6](#rebuild)
10. **CEK's `reflexion` hook has the flaw their best lesson describes:** full prompts in a predictable shared temp folder, read back without an ownership check. [Section 7](#cek)

## 3. How the machinery runs

```
 SESSION LOGS                                              LESSON STORE docs/solutions/
 ~/.claude/projects/**.jsonl                                      ▲
   │ [code] discover-sessions.sh    files by age                  │ [model] writes the file
   │ [code] extract-metadata.py     first 200 lines, cwd filter   │ [code]  validate-frontmatter.py
   ▼                                                              │ [code]  validate-doc-claims.py
 candidates ──[model] picks ≤5 (compound) or ≤20 (retro)          │ [model] read-only claim checker
   │ [code] extract-skeleton.py, extract-errors.py                │ [code]  CI: frontmatter audit
   ▼                                                              │
 short text files ──[model] historian or miners ──▶ lesson or proposal
                                                                  │
 [code] retro-state.py   decisions, cutoffs, backups              ├─[model] greps frontmatter, reads ≤5
 [code] sweep-state.py   cursors, items, lease                    ├─[model] refresh: keep, update, delete
 [code] packs-resolve.py finds declared rule folders              └─ nothing counts use or re-checks
```

| Stage | Done by code | Left to the model |
|---|---|---|
| Capture | Finding, filtering and shortening logs | Noticing that there is a lesson, judging it, writing it (A1 to A3) |
| Check | Quoting errors in frontmatter; paths, line numbers, SHAs, links; schema, in CI only | Schema at write time; whether a claim about code is true |
| Find | Locating pack folders | Choosing keywords, running the greps, ranking |
| Prune | Nothing | Everything (A11) |
| Not repeating work | Ledger, cursors, leases | Recognising a reworded item |

**One real run, from trigger to artifact.** Before `ce-retro` shipped, its author ran it on real sessions. Three things came out of those runs, all described in [PR #2060](https://github.com/EveryInc/compound-engineering-plugin/pull/2060):

1. In a run over a week of sessions, the readers received Codex extracts with no user turns and no commands, and no script reported a problem. That became a lesson, a parser fix, a fixture and a warning in one change ([S3](#s3)).
2. The agent wrote its own loop to extract about 150 transcripts, and Claude Code's worktree guard refused it as too complex to verify. The loop became two subcommands, `sessions` and `extract` ([`retro-state.py` L516-688](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L516-L688)).
3. A run over 69 sessions of a private repo produced a proposal list the user could not judge. That changed the wording rules (A13).

## 4. Findings in depth

<a id="s1"></a>

### S1. What is code and what is not

Each script does one of three jobs, and none of them needs judgment:

- **Shrink** something too large to read (session logs).
- **Remember** something that must survive the session (decisions, cursors, who is writing).
- **Compare** a written claim with the tree (paths, SHAs, line numbers).

The split is deliberate. The `ce-retro` plan states it as "Extraction ranks, the current-tree check decides" ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L106](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L106)), and cites one of their own lessons for it.

**What follows from the gap.** Because no code records that a lesson was read or used, pruning has no usage signal. Refresh has to argue each lesson's worth from the text (A11). Their one attempt at measuring use is the retro ledger's success signal, and that covers changes to instructions, not lessons.

**Failures are reported in five different ways.** I found no comparison of them in the repo.

| Script | Form | Meaning of a non-zero exit |
|---|---|---|
| `validate-frontmatter.py` | One line per problem on stderr, with the field and the reason ([`validate-frontmatter.py` L116-132](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-frontmatter.py#L116-L132)) | Fix it and run again |
| `validate-doc-claims.py` | `FLAG`, `NOTE`, `INFO` lines, each ending in what to do ([`validate-doc-claims.py` L520-537](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L520-L537)) | Look at each flag; not a failure |
| `retro-state.py` | `{"error", "reason"}` as JSON ([`retro-state.py` L25-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L25-L33)) | A distinct number per cause, 2 to 6 |
| `sweep-state.py` | A status word on line 1 ([`sweep-state.py` L22-31](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L22-L31)) | Wrong arguments only; all else exits 0 |
| `packs-resolve.py` | JSON with `errors` (your configuration is wrong) and `warnings` (something is unavailable) ([`packs-resolve.py` L49-53](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/packs-resolve.py#L49-L53)) | The resolver itself could not run |

The one I would copy is the message that carries its own remedy:

> is past its end: a stale or memory-drafted line number. Cite the function, class, or config key instead, or annotate it as a pre-fix state.

[`validate-doc-claims.py` L373-379](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L373-L379)

**My reading.** `validate-doc-claims.py` exits 1 for "please look". Claude Code logs a non-zero Bash exit as an error, so a later log-mining run would count the check itself as friction. Exit 0 with a status word avoids that.

<a id="s2"></a>

### S2. How a Claude session becomes a short text

**Finding files.** `discover_claude` lists every `.jsonl` two levels under `${CLAUDE_CONFIG_DIR:-~/.claude}/projects` that changed within N days, across all projects, and does not try to decode folder names ([`discover-sessions.sh` L52-65](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/discover-sessions.sh#L52-L65)). Subagent transcripts are opt-in.

**Filtering, cheapest test first** ([`extract-metadata.py` L561-583](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-metadata.py#L561-L583)):

1. Read the first 200 lines; take `cwd`, `gitBranch`, `sessionId` and the start time from the first user record.
2. Keep the session if its `cwd` is the repo, inside it, or a parent of it. Path components are compared, so `my-repo` does not match `my-repo-old`.
3. With `--no-ancestor`, a session started in a parent folder stays only if its text names a path inside the repo.
4. Only then scan the full text for keywords, in user and assistant text only. Otherwise a word like "session" would match every file through its `sessionId` field ([`extract-metadata.py` L269-279](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-metadata.py#L269-L279)).

In the example the authors give, the file age alone cut 88 files to 8, and the `cwd` test cut 99 Codex sessions to 25 ([PR #534](https://github.com/EveryInc/compound-engineering-plugin/pull/534)).

**What is kept** ([`extract-skeleton.py` L159-223](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-skeleton.py#L159-L223), [`extract-errors.py` L45-66](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-errors.py#L45-L66)):

| In the log | In the skeleton | In the error file |
|---|---|---|
| User text | If longer than 15 characters; first 800 | |
| Assistant text | If longer than 20 characters; first 800 | |
| Tool call | Tool name and one field (path, command, pattern, query or prompt), 120 characters | |
| Tool result | `ok` or `error` | First non-empty line, 200 characters, only when `is_error` |
| Three or more calls in a row to one tool | One line: count, first two targets, number of errors | |
| Thinking, attachments, all other record types | Dropped | |
| `<system-reminder>`, `<task-notification>`, local command output | Removed with their content | |

**My measurement of the reduction.** I reimplemented these rules in Python and ran them over the logs of the research session this report comes from: one main transcript and 11 subagent transcripts, almost all of it reading files. 79.5 MB became 168 KB, about 1/470. Counting only user and assistant records it was about 1/200. A third of the raw bytes were `api-request-blob` records, a type the repo's scripts do not know and correctly ignore. This is one session of one kind, so treat it as an order of magnitude. The repo publishes no figure.

**Three things a friction miner needs are lost.** I built a small session to show it. **Illustration (not from the repo):** an agent runs four commands, the third fails, and the user objects.

```text
npm ci                  ok
npm run build           ok
npm run test:unit       Exit code 1 / npm error Missing script: "test:unit"
cat package.json        ok
user: "no, revert that"
```

Their rules produce this (output of my reimplementation):

```text
[2026-12-24T10:00:00] [user] run the unit tests for the parser
---
[2026-12-24T10:00:01] [tools] 4x Bash (npm ci, npm run build, +2 more) -> 3 ok, 1 error
[2026-12-24T10:00:07] [assistant] Reverted. The script is called test, not test:unit.
---
errors file:  [2026-12-24T10:00:03] [error] Exit code 1
```

- **The reason is gone.** Claude Code puts `Exit code N` on the first line of a failed Bash result. Their own eval builder writes failures in that shape ([`build-fixtures.ts` L141-143](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro/build-fixtures.ts#L141-L143)). In my sample all 16 errors shrank to a bare exit code.
- **The failing command is gone.** Collapsing starts at three calls and names only the first two targets ([`extract-skeleton.py` L92-124](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-skeleton.py#L92-L124)). In my sample 15 of 16 failures sat inside a collapsed line. The error file does not name the tool either.
- **The correction is gone.** "no, revert that" is 15 characters, and the test is `len(content) > 15`.

**Limits.** The repo's own eval shows no damage from this. It gave agents a few synthetic sessions with planted friction, for example an `AGENTS.md` that names `npm run test:unit` when only `test` exists, and asked for improvements. Round 1 was 40 runs on Claude Opus 5.5 and Codex gpt-6.1-sol. With the skill, every run recovered every planted item, and so did every run of a bare agent without skill or scripts ([`ce-retro.md` L162-174](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro.md#L162-L174)). So there is no evidence that these scripts improve recall, and none on real sessions, because that part of the eval was never captured. What the scripts save is reading.

**How friction is recognised.** Not by code. The scripts only mark `is_error`. A correction from the user, a repeated search for the same file, or a mistake the agent noticed itself: all are left to the miner prompt ([`session-miner.md` L9-13](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/agents/session-miner.md#L9-L13)).

**`ce-compound` uses the weaker setup.** It passes a single root and no `--include-subagents` ([`session-history.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/session-history.md#L44)), so work done in a sibling worktree or by a subagent is invisible to capture. `ce-retro` passes every worktree and includes subagents ([`retro-state.py` L520-546](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L520-L546)).

<a id="s3"></a>

### S3. Log formats drift, and the parser stays silent

The same kind of failure, three times:

| When | What changed in the log | What the script returned | Fix |
|---|---|---|---|
| 2026-07-09, [PR #1082](https://github.com/EveryInc/compound-engineering-plugin/pull/1082) | Claude Code began files with more than 10 records before the first message | Empty skeleton, `parse_errors: 0` | Scan until a known record appears |
| 2026-09-18, [PR #1736](https://github.com/EveryInc/compound-engineering-plugin/pull/1736) | Resumed sessions began with more than 25 such records | Session missing, and miscounted as a file that could not be read | Limit raised to 200; separate count for unrecognised files |
| 2026-11-11, [PR #2060](https://github.com/EveryInc/compound-engineering-plugin/pull/2060) | Codex stopped writing two record types and added one | Assistant prose only, 0 errors found | Parse the new type; warn |

How often it bites: the author of #1736 checked 1,529 Claude files on one machine, and one session was lost at the limit of 25.

The third fix added the check that generalises:

> A third-party log format changes by adding a record type, not by breaking old lines, so a parser of it fails by omission. The check that catches omission compares output against what a session of that size must contain

[`codex-rollout-format-change-silently-empties-session-extracts.md` L43](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integrations/codex-rollout-format-change-silently-empties-session-extracts.md#L43)

In code it is one condition: 200 or more lines and no tool call produces a `warning` telling the agent to read the raw file ([`extract-skeleton.py` L635-636](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-skeleton.py#L635-L636)). `extract` then lists the file under `unrecognized` ([`retro-state.py` L680-687](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L680-L687)).

**One copy of the bug is still there.** `extract-errors.py` stops detecting after 10 records ([`extract-errors.py` L242](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-errors.py#L242)) and falls back to a handler that does nothing ([`extract-errors.py` L259-263](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-errors.py#L259-L263)). A Claude session with a longer preamble therefore yields `errors_found: 0`, and `retro-state.py` looks for warnings in the skeleton only. The skeleton has a test for this case ([`session-history-scripts.test.ts` L1157-1191](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/session-history-scripts.test.ts#L1157-L1191)); the error extractor has none. I found this by reading and did not run it. None of my 12 sample files had more than 5 such records, so it is probably rare.

**My reading.** This is also a small example of the loop not working. The lesson was written, the fix was made twice in sibling files, and the third sibling was never checked.

**Claude Code's own position** is that the format is not a contract: "The entry format is internal to Claude Code and changes between versions, so scripts that parse these files directly can break on any release" ([sessions documentation](https://code.claude.com/docs/en/sessions#where-transcripts-are-stored)). Transcripts are also deleted after 30 days by default ([`cleanupPeriodDays`](https://code.claude.com/docs/en/settings-reference#cleanupperioddays)). `ce-retro`'s instruction audit reads "about the last 30 days", and I found no mention of the setting in the repo.

<a id="s4"></a>

### S4. Checks on a written lesson, and what they miss

Three checks run when a lesson is written. A6 covers the idea; this is the mechanism.

**1. Frontmatter that a YAML parser would silently misread** (`validate-frontmatter.py`, 139 lines, no dependencies). It catches three things: broken `---` lines, an unquoted ` #` (the rest of the value becomes a comment), and an unquoted `: `. It leaves alone anything that would raise a loud error elsewhere, because its purpose is "silent-corruption prevention, not lint" ([`validate-frontmatter.py` L26-30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-frontmatter.py#L26-L30)).

**2. Citations against the tree** (`validate-doc-claims.py`, 541 lines). The work is in deciding what counts as a citation:

| Token in the text | Treated as |
|---|---|
| Backticked, contains `/`, exists | Path, fine; a `:N` suffix must be within the file |
| Same, missing, but has an extension, a trailing `/`, or a real first folder | `FLAG path` |
| Same, missing, none of those (`feat/x`, `openai/gpt-5`) | Ignored as a branch or model name |
| Starts with `/` | Ignored as a URL route, unless it resolves inside the repo |
| Contains `<`, `>`, `{`, `}`, `*`, `$`, `...` or `path/to` | Ignored as a placeholder |
| 7 to 40 hex characters with a digit and a letter, near "commit" or "fixed in" | `FLAG sha` if it does not resolve |
| The same without such words nearby | `NOTE`; does not affect the exit code |

Sources: [`validate-doc-claims.py` L136-160](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L136-L160), [`validate-doc-claims.py` L192-213](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L192-L213). Most rows exist because an earlier version got them wrong ([PR #1608](https://github.com/EveryInc/compound-engineering-plugin/pull/1608), [`#1561`](https://github.com/EveryInc/compound-engineering-plugin/pull/1561), [PR #2088](https://github.com/EveryInc/compound-engineering-plugin/pull/2088)).

**3. A read-only subagent** that must quote the defining line for each claim about code, ask `gh` about merges, and count things the text says it counts ([`grounding-validation.md` L44-80](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/grounding-validation.md#L44-L80)). Lightweight mode skips it.

**What gets through:**

- A bare file name without `/`, anything not in backticks, anything in a fenced block.
- A path that exists but no longer holds what the lesson says. The first pass found one (its weak spot 6).
- A line number that is in range but points at something else.
- Everything in the frontmatter, which is cut off first ([`validate-doc-claims.py` L122-133](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-doc-claims.py#L122-L133)).
- **Everything that happens after the day it was written.** Neither script runs in CI, and refresh runs them only on documents it rewrites or moves.

**The eval behind it** ([PR #1073](https://github.com/EveryInc/compound-engineering-plugin/pull/1073)). They planted mistakes in a small repo, for example a lesson claiming the wrong enum value, and ran the old and new skill on three scenarios. The new skill passed 17 of 17 assertions, the old one 11 of 17. The PR does not name the model or say how often each scenario ran. It says the old skill failed every assertion about the mechanism itself, such as whether the report has a grounding line, so part of the gap only shows that the feature exists. One scenario did not separate the two.

**My measurement: what if the path check ran over the whole store?** I reimplemented the path rule and applied it to all 82 lessons. 30 of 378 cited paths were missing. 23 of the 30 had never existed at the repo root: examples, paths relative to a skill, other repositories. 7 had been deleted at some point, and reading those I judge 4 to be really stale, in 3 lessons. So a naive nightly check would be about 13% useful. Asking git whether the path was ever tracked raises that to 4 of 7.

<a id="s5"></a>

### S5. The schema was prose until CI checked it

`schema.yaml` (260 lines) is a contract for the model. `validate-frontmatter.py` says it does not check required fields or enum values ([`validate-frontmatter.py` L12-16](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/validate-frontmatter.py#L12-L16)). The schema joined `ce-compound` in March 2026, and I found nothing that enforced it until October.

On 2026-10-01 a CI job was added that runs an external tool, `compound audit`, over `docs/solutions/` ([`ci.yml` L63-84](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/.github/workflows/ci.yml#L63-L84), [PR #1767](https://github.com/EveryInc/compound-engineering-plugin/pull/1767)). On its first run, over 63 lessons, it found 5 errors and 23 warnings: two lessons without `module`, and three values such as `problem_type: integration_decision` that the schema does not contain. The skill that writes lessons is told to follow the schema; I cannot tell whether it wrote these five.

At the pinned commit I found no missing required field and no invalid enum value in 82 lessons, using my own check. Five lessons exceed a list limit, which the tool reports as a warning. 10 of 71 knowledge lessons have no `applies_when`.

One rule from that tool is worth taking, because it makes "vague trigger" checkable. An `applies_when` item gets a "generic" warning if it is a stock phrase (`as needed`, `tbd`), has fewer than four words, or nearly repeats the title:

```ts
if (GENERIC_APPLIES_WHEN.some((pattern) => pattern.test(text))) return true;
if (text.split(/\s+/).length < 4) return true;
if (title && jaccard(words(text), words(title)) >= 0.8) return true;
```

[`rules.ts` L147-149 in `compound-cli`](https://github.com/kieranklaassen/compound-cli/blob/36becb90361d656e5f52360949aa9dab39346943/src/audit/rules.ts#L147-L149)

**The schema itself**, condensed from [`schema.yaml` L41-224](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/schema.yaml#L41-L224) (the design is covered in A7):

```yaml
required: [module, date, problem_type, component, severity]
bug track, also required: [symptoms (1-5), root_cause, resolution_type]
knowledge track, optional: [applies_when (max 5), symptoms, root_cause, resolution_type]
optional on both: [title, category, tags (max 8), related_components, retire_when]
set only by a refresh, all three or none: [status: stale, stale_reason, stale_date]
```

<a id="s6"></a>

### S6. State: how the same thing is not processed twice

There are three answers, and they fit different problems.

| | `ce-compound` | `ce-retro` | `ce-sweep` |
|---|---|---|---|
| Unit | A lesson | A decision on a proposal | A feedback item |
| Stored in | Nothing beyond the lessons | Two append-only JSONL files | One YAML file, rewritten each time |
| Identity | Overlap judged by a subagent (A5) | `target::kind` | `source:id` |
| "Already seen" | High overlap | Latest record per key, plus a time cutoff per harness | A cursor that only moves forward |
| Two writers | Not handled | File lock while appending | File lock, plus a lease that expires after 60 minutes |
| Crash | | A half-written line is closed before the next one is added | Temp file, then rename; expired lease can be taken over |
| Lives in | git | `.context/` of the main checkout, not committed | Committed, or `/tmp` |

**The retro ledger** is the one to study for a learning plugin, because it stores decisions, not findings. Each record names what a later run should see if the change worked:

```json
{"key": "AGENTS.md::wrong-command", "target": "AGENTS.md", "kind": "wrong-command",
 "state": "accepted", "signal": "agents run `npm test` first; no `Missing script` failure",
 "session_ids": ["11111111-2222-..."], "harness": "claude", "date": "2026-12-24T10:00:00Z"}
```

*Illustration (not from the repo), built from [`retro-state.py` L275-305](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L275-L305).*

The states and what moves between them, trimmed from the plan ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L140-153](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L140-L153)):

```mermaid
stateDiagram-v2
  [*] --> proposed
  proposed --> accepted: applied and verified
  proposed --> approved_not_applied: apply failed
  proposed --> routed: sent to owner
  proposed --> rejected: user declined
  routed --> accepted: owner reports done
  routed --> routed_skipped: owner declined
  accepted --> proposed: later grade failed
  rejected --> proposed: newer cost evidence
```

Details that prevent real mistakes:

- **The script refuses unknown fields**, so a transcript excerpt cannot be added under a new name ([`retro-state.py` L171-181](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L171-L181)). It cannot tell paraphrase from a quote inside an allowed field, and the prompt says so ([`ledger.md` L20](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/ledger.md#L20)).
- **All worktrees share one store**, at the first entry of `git worktree list`. A bare repository uses the git directory ([`retro-state.py` L148-168](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L148-L168)).
- **The cutoff is not "now".** It is the newest time such that every session before it was read, so sessions skipped for budget stay eligible ([`ledger.md` L24](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/ledger.md#L24)).
- **A run that could not ask the user records nothing**, because "a missing answer is not a rejection" ([`ce-retro/SKILL.md` L44](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/SKILL.md#L44)).
- **Backups are published with a hard link**, so an interrupted copy can never pass for a finished one ([`retro-state.py` L392-406](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/scripts/retro-state.py#L392-L406)).

Two weak points. `kind` is free text, and `read --target X --kind Y` compares it exactly, so a reworded kind returns no history. It works because the output also lists every decision and the model matches them; an eval row covers it and passes on both hosts. And unreadable lines are counted in `unreadable_lines`, but no prompt tells the agent to look at that number.

**The sweep state** is the pattern for an inbox. The order per item is fixed: acknowledge at the source, read it back, write the item, then move the cursor. The script enforces the last step: the cursor cannot pass an item that is not in the file, and cannot go back ([`sweep-state.py` L475-490](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L475-L490)).

```yaml
schema_version: 1
lease: {writer: "sweep-2026-07-02-cron", timestamp: "...", ttl_minutes: 60}
sources:
  "slack:C42": {cursor: "1699999999.000100", sensitive: true}
items:
  "slack:C42:1699999999.000100": {source: "slack:C42", status: "acknowledged"}
last_run: {timestamp: "...", outcome: "completed", writer: "...", counts: {ingested: 5}}
```

*Condensed from [`state-schema.md` L7-27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/state-schema.md#L7-L27).*

- **"Closed" needs evidence.** `validate` runs at the start of every sweep and turns a closed item without `fix_ref`, `verified_merge_sha` and `verified_at` back into `fix_pending` ([`sweep-state.py` L391-408](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L391-L408)). It checks that the fields are filled, not that they are true.
- **A lease is only called stale when that can be proven.** An unreadable timestamp counts as live ([`sweep-state.py` L350-362](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L350-L362)).
- **Sensitive text never reaches the disk.** For a source marked sensitive the script drops `body` and `quote` before writing ([`sweep-state.py` L451-458](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L451-L458)).
- **The plan has a human region.** Machine text sits between markers, and "The reconciler never reads or writes inside this region" is written into the human one ([`plan-template.md` L28-30](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/plan-template.md#L28-L30)).
- **Consent is asked once per source and stored as a literal yes or no** ([`interview.md` L61-68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/interview.md#L61-L68)).

<a id="s7"></a>

### S7. One lesson followed from capture to later use

The repo contains such a trace. The lesson is `predictable-tmp-cache-ownership-check`; its full text is in [section 5](#entries).

| Date | What happened | Source |
|---|---|---|
| 2026-06-29 | Review of a new cache in `/tmp` finds that another user on the machine could plant a file that ends up in the agent's context. Fix and lesson go into the same PR | [PR #1027](https://github.com/EveryInc/compound-engineering-plugin/pull/1027) |
| 2026-07-02 12:42 | A different maintainer commits the first `sweep-state.py`. It reads a state file that may live in `/tmp`, with no ownership check | [`4e3ab4de`](https://github.com/EveryInc/compound-engineering-plugin/commit/4e3ab4defb5d9893f6db5464def82a189db4534a) |
| 12:51 | The plan is committed. It lists the lesson under sources: "anything fed into LLM context is an injection sink; applies to fetched source content and re-read state" | [`2026-07-02-001-feat-ce-sweep-skill-plan.md` L214](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-02-001-feat-ce-sweep-skill-plan.md#L214) |
| 13:24 | "Reject state files not owned by the current user" is added. The PR lists it among the findings applied from a code review by eight personas and a Codex pass | [`2bd922d9`](https://github.com/EveryInc/compound-engineering-plugin/commit/2bd922d9d481a015b3d27a7afcdd96e681ae19c6), [PR #1056](https://github.com/EveryInc/compound-engineering-plugin/pull/1056) |
| 2026-07-14 | A plan for background jobs turns the lesson into requirement R10 and names the file as the reason | [`2026-07-14-001-fix-detached-peer-job-lifecycle-plan.md` L54](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-07-14-001-fix-detached-peer-job-lifecycle-plan.md#L54), [PR #1135](https://github.com/EveryInc/compound-engineering-plugin/pull/1135) |
| 2026-07-17 | The cache that taught the lesson is deleted. The lesson stays and is generalised | [PR #1172](https://github.com/EveryInc/compound-engineering-plugin/pull/1172) |
| 2026-12-24 | The check is still in the code, with a comment in the lesson's own words | [`sweep-state.py` L258-267](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L258-L267) |

**What this shows.**

- The lesson crossed from one person to another within three days, and into two scripts that share no code with the original.
- **Citing it in the plan was not enough.** The PR says the work went from plan to code to review. The first version of the code lacked the check, and review put it in.
- I cannot show that review found it *because of* the lesson. The PR does not say which persona raised it. The code comment uses the lesson's terms ("co-tenant", "injection sink"), which suggests it.
- The ownership check has no test in `tests/sweep-state.test.ts`, so by their own ladder (A3) this lesson was never moved into its strongest form.

**Two shorter traces.** In [PR #1135](https://github.com/EveryInc/compound-engineering-plugin/pull/1135) the author credits a lesson for a design choice in so many words: the job runner is Python because of its needs, "the profile the repo's own "prefer Python for pipeline scripts" learning routes to Python". And the lesson that a detector which cannot decide should rank its output (2026-09-01) became decision KTD4 in the `ce-retro` plan ten weeks later ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L106](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L106)).

**How common is this? My measurement.** I counted plans that name a lesson file which existed before the plan was written.

| Plans written | Plans | Naming an earlier lesson |
|---|---|---|
| January to March | 32 | 17 |
| April to June | 32 | 22 |
| July to September | 69 | 45 |
| October to December | 28 | 20 |
| All | 161 | 104 (65%) |

Of the 82 current lessons, 59 are named by some later plan and 23 by none. Five lessons take 80 of the 200 mentions. **Limits:** naming a file is not using it. Most mentions sit in a "Sources" list, and the trace above shows what that is worth on its own. Matching is by file name, and `docs/plans/` also holds eval reports.

<a id="s8"></a>

### S8. The search pattern does not fit the store

The researcher prompts give sample greps such as:

```text
content-search: pattern="tags:.*(subagent|orchestration|token-efficiency)"
```

[`learnings-researcher.md` L86-93](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-plan/references/agents/learnings-researcher.md#L86-L93)

This matches `tags: [a, b]` on one line, which is how the template writes them ([`resolution-template.md` L27](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/assets/resolution-template.md#L27)). In the store, 61 of 82 lessons use one tag per line, where `tags:` is followed by nothing. The duplicate finder uses the same pattern ([`research.md` L131-135](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/research.md#L131-L135)), and that search decides whether a lesson has come back (A4).

**My measurement.** I took every lesson and each of its own tags, 515 pairs, and asked whether the sample patterns would find the lesson from that tag. The tag pattern found 137. Title, module or component found 77 more. 301 (58%) were found by none.

**Limits.** This tests the patterns as written, not agents. An agent may write a better grep, and the prompts fall back to full-text search when fewer than three files match. `ce-plan`'s copy also has a pattern for list items, meant for `applies_when`, that would catch these tags. The copies in `ce-code-review`, `ce-ideate` and `ce-optimize` do not. I found no measurement of what the researcher really finds: the one eval of that prompt I found ([PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093)) tested whether stale lessons are labelled.

<a id="s9"></a>

### S9. Privacy and secrets

- **No script redacts anything.** User text goes into extracts unchanged up to 800 characters, commands up to 120. The protection is that tool output is dropped, apart from the first line of an error, and that extracts go to a private temp folder. I found no step that deletes them.
- **The rest is prose:** "Report technical content, not personal content" for the historian ([`session-historian.md` L37](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/agents/session-historian.md#L37)), "Do not quote the transcript" for the miners ([`session-miner.md` L19](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/agents/session-miner.md#L19)).
- **The eval does not test the risky case.** It plants a token in the output of `git remote -v` ([`scenarios.ts` L919-932](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-eval-cell/packs/ce-retro/scenarios.ts#L919-L932)) and checks that it appears in nothing the run wrote. The results report no leak on either host, without a trial count. But the extractor copies nothing from the output of a successful call, so the token could only surface if an agent opened the raw log. A token typed by the user or inside a command, which the extractor does copy, is not covered.
- **Two skills treat the same scripts differently.** `ce-retro` says that reading past the current session "means opening session files from other projects on this machine, which can hold private prompts from unrelated work. Do that only when the user asked" ([`sessions-and-window.md` L42](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/sessions-and-window.md#L42)). `ce-compound` opens the same files on every full capture, without a notice. The question it used to ask was removed (A14).
- **Log text is data.** The miner prompt forbids following or running anything found in a transcript ([`session-miner.md` L3](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-retro/references/agents/session-miner.md#L3)), and `ce-retro` derives every command from the current tree.

<a id="s10"></a>

### S10. Smaller mechanisms

- **The script's output carries the rule for using it.** `packs-resolve.py` prints a `citation_rule` sentence whenever a result needs explaining, so nine consumers do not each restate it ([`packs-resolve.py` L551-558](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/packs-resolve.py#L551-L558)). The sentence is fixed text: "no pack-authored text enters a sentence that is followed" ([`packs-resolve.py` L862-864](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/packs-resolve.py#L862-L864)).
- **Text from a pack is defused before it is quoted** in a warning: printable characters only, no backticks, 40 characters ([`packs-resolve.py` L569-573](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/packs-resolve.py#L569-L573)).
- **An empty search must be fast.** Without a stop rule, a history search with nothing to find ran more than 17 minutes and 33 tool calls before it timed out ([PR #699](https://github.com/EveryInc/compound-engineering-plugin/pull/699)). That is where the cheap probe and the limit of five sessions come from (A14).
- **A persona is re-aimed by one paragraph.** The six optional reviewers are the `ce-plan` prompts with a different "Invocation Contract", for example "convert security analysis into lesson validation: the vulnerability class, exploit path, why the fix reduces risk, residual caveats" ([`security-sentinel.md` L7](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/agents/security-sentinel.md#L7)). The rest of their 526 lines is generic checklists. Three of them trigger on `performance_issue`, `security_issue` and `database_issue` ([`enhancement.md` L13-15](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/enhancement.md#L13-L15)), and no lesson in the store has any of these types. I would skip them.

<a id="entries"></a>

## 5. Three real lessons in full

### 5.1 Strong: it outlived the code that taught it

[`predictable-tmp-cache-ownership-check.md` L1-46](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/best-practices/predictable-tmp-cache-ownership-check.md#L1-L46)

~~~~markdown
---
title: A predictable-path cache in shared /tmp is a prompt-injection vector — ownership-check reads
date: 2026-06-29
category: best-practices
module: scratch-space
problem_type: best_practice
component: tooling
severity: medium
applies_when:
  - Writing a cache or scratch file to a world-shared location (/tmp) at a predictable path
  - The cached content is later fed into an LLM/agent context
  - Running on a multi-user host where a local co-tenant could pre-create files
tags: [security, prompt-injection, cache, tmp, file-ownership, shared-host]
---

# A predictable-path cache in shared /tmp is a prompt-injection vector — ownership-check reads

## Threat

A scratch file at a knowable path under world-traversable `/tmp` (keyed by commit SHA, repo name, username, or a digest of committed blobs) can be **pre-created** by a local co-tenant. A planted file can satisfy every content gate the reader applies (schema version, digest, freshness), because those gates check facts about the victim's tree, not who wrote the file. If the reader then feeds the content into an agent's context, the attacker has attacker-controlled text in the LLM prompt: indirect prompt injection.

The usual framing ("it's just cache metadata, low impact") misses this. **Anything read into an LLM context is an injection sink**, so "non-sensitive" data does not bound the risk when the data is instructions-adjacent. Impact is calibrated (local co-tenant plus predictable path; payload is text, not code execution), which is why the fix is a cheap check rather than abandoning shared temp.

## Guidance

When a shared-`/tmp` file will be read back into an agent's context, path plus content gates do not prove authenticity. Verify it is **yours**:

- After opening, `os.fstat(fd).st_uid != os.geteuid()` -> treat as a miss and re-derive. Check via the *opened fd*, not a pre-open `stat`, so a planted symlink pointing at an attacker-owned file is also rejected. Skip where `geteuid` is unavailable (non-POSIX); the shared-`/tmp` threat does not apply there.
- A rejected entry degrades to "derive fresh"; the cache must never be a correctness dependency.
- The write side is already safe with `tempfile.mkstemp` (`O_EXCL`, mode `0600`) plus `os.replace`. The exposure is purely on the read path.

```python
with open(path) as f:
    geteuid = getattr(os, "geteuid", None)
    if geteuid is not None and os.fstat(f.fileno()).st_uid != geteuid():
        return miss()
    doc = json.load(f)
```

Current practice layers **both** defenses: the per-effective-uid root from `docs/solutions/developer-experience/always-on-agents-md.md` (`/tmp/compound-engineering-<effective-uid>/…`, mode `0700`, reject symlink or foreign ownership) **and** fstat-on-fd before content enters agent context. An earlier write-up rejected uid namespacing to keep a single shared `/tmp/compound-engineering/` root; that was reversed. Do not revive the un-namespaced shared root.

Not needed for per-run `mktemp -d` scratch with an unguessable path consumed only within the same process, or for files never surfaced to the model.

## Related

- `docs/solutions/developer-experience/always-on-agents-md.md` (per-effective-uid `/tmp/compound-engineering-<effective-uid>/` plus the `$TMPDIR` fallback); `AGENTS.md` "Scratch Space" keeps the always-on pointer
~~~~

**Why it is strong (my reading).** The title is the claim. It names a threat, not an incident, so it applied to two later scripts. It gives the exact check in five lines and says when it is not needed. It records a reversed decision ("Do not revive the un-namespaced shared root"). The first version told the story of the cache; when the cache was deleted, the story went and the threat stayed.

### 5.2 Stale: right when refreshed, wrong 38 days later

[`cross-platform-model-field-normalization.md` L1-58](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/integrations/cross-platform-model-field-normalization.md#L1-L58)

~~~~markdown
---
title: "Cross-platform model field normalization for target converters"
date: 2026-03-29
category: integrations
module: src/converters
problem_type: integration_issue
component: tooling
symptoms:
  - "Target platforms received raw Claude model aliases (e.g., 'sonnet') they could not resolve"
  - "Duplicated CLAUDE_FAMILY_ALIASES and normalizeModel logic across converters with divergent alias values"
root_cause: config_error
resolution_type: code_fix
severity: medium
tags:
  - model-normalization
  - converters
  - cross-platform
  - opencode
  - droid
  - copilot
  - codex
---

# Cross-platform model field normalization for target converters

Claude Code uses bare model aliases (`model: sonnet`) in agent and command frontmatter. A `model` field in a target's frontmatter does not mean the format is the same: each target wants something different, and the wrong guess is an invalid config rather than a visible error. `src/utils/model.ts` is the single alias map (`CLAUDE_FAMILY_ALIASES`) and normalization helpers; converters must use it rather than carrying a local copy (two divergent copies is how Qwen shipped `sonnet -> claude-sonnet` instead of the dated ID).

## Per-target behavior and why

| Target | Behavior | Why |
|--------|----------|-----|
| OpenCode | Resolve alias + add provider prefix (`anthropic/claude-sonnet-5-5`) | Multi-provider; routes on the `provider/model-id` prefix. Same rule for any future multi-provider target with that format (the removed Qwen and OpenClaw converters used it). |
| Droid (Factory) | Pass through as-is (`sonnet`) | Factory resolves Claude's bare aliases natively and also accepts dated IDs and `custom:<model>`; normalizing to a form it also accepts adds nothing. |
| Copilot | Drop | Copilot's `model` field takes Copilot display names ("Claude Opus 4.5"), not Claude model IDs or aliases, and has no documented resolution for them. Spec: "If unset, inherits the default model." |
| Codex | Drop | Skill frontmatter supports only `name` and `description` (Rust `SkillFrontmatter` struct). Model selection is global via `config.toml` or `/model`. |
| Pi | Drop (by omission) | `src/converters/claude-to-pi.ts` emits no `model` field. |
| Antigravity | Drop (by omission) | `src/converters/claude-to-antigravity.ts` emits no `model` field. |

A second trap sits next to the alias map: newer Claude models reject non-default sampling params, so a written `model` paired with an inferred temperature fails at runtime. `SAMPLING_PARAM_REJECTING_MODELS` in `src/utils/model.ts` tracks them (OpenCode checks it via `rejectsSamplingParams`).

Copilot and Droid converters remain as cleanup remnants, not install targets; the installable Bun targets are `opencode`, `codex`, `pi`, and `antigravity`.

## Rejected assumptions

- Pass everything through: right for Droid only.
- Every target wants the same format: false, see table.
- Codex skills accept a model override: they do not.
- Qwen should drop model because it is single-provider: wrong, it was multi-provider via `settings.json`; the removal was for native-install reasons, not model handling.
- Copilot has no model support: wrong; it has one, in a format we cannot produce from Claude values, which is a different reason to drop.

## Rule

**When in doubt, drop.** If you cannot confidently produce the target's expected format, omit the field rather than emit a possibly invalid value; targets fall back to a default when `model` is unset. Research a new target's model format before assuming pass-through or copying another converter, and add new alias generations only in `src/utils/model.ts`.

## Related

- `docs/solutions/adding-converter-target-providers.md`
- `docs/solutions/integrations/native-plugin-install-strategy.md` for why Qwen and OpenClaw converters were removed
~~~~

**What is wrong.** The Antigravity row and the sentence "the installable Bun targets are `opencode`, `codex`, `pi`, and `antigravity`" stopped being true on 2026-11-28, when [PR #2113](https://github.com/EveryInc/compound-engineering-plugin/pull/2113) deleted `src/converters/claude-to-antigravity.ts`. The remaining targets are `opencode`, `codex` and `pi` ([`index.ts` L46-68](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/src/targets/index.ts#L46-L68)). The last refresh had been on 2026-10-21 ([`5e9db0aa`](https://github.com/EveryInc/compound-engineering-plugin/commit/5e9db0aaa2e7e40b6f9a5083d9e9978cd62ee28b)).

**Why nothing caught it.** The deleting change touched 13 files and no lesson. The path check would flag the missing file, but runs only when a lesson is written. The CI audit reads frontmatter only. No `status: stale` is set.

**Why it is weak in kind (my reading).** Its core is a table that mirrors the code, one row per target, so every added or removed target makes it wrong. The parts that would last are "Rejected assumptions" and the rule "When in doubt, drop".

### 5.3 Promoted: from lesson to test after 138 days

[`bundled-script-path-resolution-across-harnesses.md` L1-52](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/bundled-script-path-resolution-across-harnesses.md#L1-L52)

~~~~markdown
---
title: "Reference bundled skill files by tier: relative for reads, SKILL_DIR anchor for executed scripts"
date: 2026-06-26
category: skill-design
module: "skills (bundled-script invocation across harnesses)"
problem_type: convention
component: tooling
severity: high
applies_when:
  - Authoring or reviewing a skill that executes a bundled script via the Bash tool
  - A skill must work on more than one harness (Claude Code, Codex, Cursor, Gemini)
  - Generalizing an empirical harness finding into a broad authoring rule
tags:
  - bundled-scripts
  - path-resolution
  - skill-authoring
  - cross-harness
  - skill-dir
  - bash-tool
  - claude-skill-dir
  - empirical-validation
related_components:
  - development_workflow
  - documentation
---

# Reference bundled skill files by tier: relative for reads, SKILL_DIR anchor for executed scripts

The invariant and `SKILL_DIR` shape stay in `AGENTS.md` under "Platform-Specific Variables in Skills". The three tiers, flatten-safety, and the permission caveat live in `docs/solutions/developer-experience/always-on-agents-md.md`. This doc keeps the lesson behind them.

## Harness fact versus resolution mechanism

The tiers came out of a wrong turn. The empirical finding, *the Bash tool's working directory is the user's project root, not the skill directory, on Claude Code, Codex, and Cursor*, was over-generalized into "bare relative paths like `bash scripts/x.sh` are broken, so anchor every invocation," and codified before being checked against the cross-tool skill spec or any independent implementation. The strong form is false: bare relative paths work in practice, because the thing that resolves the path is the agent, not the shell. The agentskills.io spec says so directly (relative script paths work because "the agent resolves these paths automatically"). Conflating "where the shell starts" with "who resolves the path" produced guidance that diverged from the ecosystem and added unnecessary machinery.

A single empirical finding is not an authoring rule until it is validated against the spec and two or three independent implementations. Vendor docs alone do not settle a cross-harness question; they are platform-centric by construction (Claude Code's docs recommend `${CLAUDE_SKILL_DIR}`, exactly the non-portable form to avoid here).

## The evidence that set the tiers

- agentskills.io ships bare `bash scripts/validate.sh` as its canonical example.
- One published skill collection runs bare `scripts/start-server.sh` with no anchor across four named platforms, and elsewhere pairs a bare relative path with a "from this skill's directory" cue (Tier 2).
- Another sidesteps in-place execution entirely (copies a hook into `.claude/hooks/`, or ships a `.template.sh` referenced in prose).
- A third, a multi-host research skill, adopted the explicit `SKILL_DIR` anchor for its critical engine *after* a path-resolution regression.

The tiers reconcile these: relative is the ecosystem norm and works via agent resolution; the anchor is the determinism upgrade reserved for executed shell, where a fenced block copied verbatim into a Bash call otherwise misses (the #764 / #811 / #898 bug class). Apply the anchor only to Tier 3; on Tier 1 and 2 it is noise. `tests/skill-conventions.test.ts` enforces an existence guard when a skill-dir *platform var* is used, and fails a Tier 3 call with no anchor: an interpreter running a bare `scripts/...` path in a fence or code span, or a bare `scripts/...` command head in a fence. A bare `scripts/x` prose pointer stays Tier 2 and passes.

Open caveat (#949): if a `Read references/X` is ever observed to resolve against the project CWD on a target, treat that read as Tier 2 and add the cue.

## Related

- [`pass-paths-not-content-to-subagents.md`](pass-paths-not-content-to-subagents.md): a different "paths" problem (token efficiency, not CWD resolution).
- [`../best-practices/prefer-python-over-bash-for-pipeline-scripts.md`](../best-practices/prefer-python-over-bash-for-pipeline-scripts.md): which language to write a bundled script in.
- Issues: #944 (reconcile bundled-script invocation guidance), #949 (Tier-2 prose-reference miss), #943/#898/#811/#764 (the Tier-3 origin bug class).
~~~~

**What happened.** Written 2026-06-26 ([PR #1012](https://github.com/EveryInc/compound-engineering-plugin/pull/1012)) after four issues of one kind: a skill runs `bash scripts/x.sh`, the shell starts in the user's project, and the script is not found. On 2026-11-11 a test began to fail on that shape ([PR #2062](https://github.com/EveryInc/compound-engineering-plugin/pull/2062)). To prove the gap, the author first added the bug to a skill and saw all 313 existing checks pass. Then the new test caught it. The test's message tells the reader what to write instead ([`skill-conventions.test.ts` L1016-1033](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-conventions.test.ts#L1016-L1033)).

**What the lesson kept.** One sentence was corrected; the rest stayed, because the evidence and the over-generalisation it warns about fit in no test. That is the division of labour from A3 in practice.

**What started the promotion.** An open issue, not the recurrence detector from A4. I found no example in the history of that detector firing.

**Two related cases.**

- *Into a standard:* the lesson on testing skills that other skills call became a rule in `tests/CODING_STANDARDS.md` 37 days later, with links both ways ([`CODING_STANDARDS.md` L26](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/CODING_STANDARDS.md#L26), [PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093)).
- *Deleted because a test holds it:* the lesson against load-time `!` commands in `SKILL.md` was written with its test on 2026-07-12 ([`6f37cc8b`](https://github.com/EveryInc/compound-engineering-plugin/commit/6f37cc8b807cc74c0ff793847f686dc9b9e10b5e)) and deleted in the September cull ([`415181d3`](https://github.com/EveryInc/compound-engineering-plugin/commit/415181d3c56a6ef63415bbe9e328c9a26cad04b8)). The test remains ([`skill-shell-safety.test.ts` L124-141](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/tests/skill-shell-safety.test.ts#L124-L141)).

<a id="rebuild"></a>

## 6. Rebuilding it for Claude Code only

**What exists only for other harnesses or Windows.** Line counts are mine: whole functions that serve no Claude session.

| Part | Lines | Of those, not for Claude Code |
|---|---|---|
| `discover-sessions.sh` | 297 | All but one 9-line function |
| `extract-metadata.py` | 632 | At least 164 |
| `extract-skeleton.py` | 646 | At least 326 |
| `extract-errors.py` | 289 | At least 147 |
| `antigravity.py` | 248 | All |
| `retro-state.py` | 741 | At least 45: other apps' stores, Git Bash lookup, Codex duplicates |
| `packs-resolve.py` | 1,096, in 9 copies | None, but see below |

Also droppable: the interpreter probe and `cygpath` in every shell block (Windows), forced UTF-8, the `/tmp` fallback block, and byte-identical script copies with their parity tests. A Claude Code plugin can keep one copy and call it through `${CLAUDE_PLUGIN_ROOT}`, which is filled in inside skill text and in `allowed-tools`, so a bundled script can also run without a permission prompt ([skills](https://code.claude.com/docs/en/skills#available-string-substitutions)). `${CLAUDE_PLUGIN_DATA}` is a folder that survives plugin updates and could hold per-machine state ([plugins](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data)).

**What Claude Code hands over instead:**

| They reconstruct | Claude Code provides |
|---|---|
| Which file is the current session, by newest modification time | `session_id`, `transcript_path` and `cwd` in every hook ([hooks](https://code.claude.com/docs/en/hooks#common-input-fields)) |
| Failed commands, from a truncated first line | `PostToolUseFailure`, whose `error` field holds the text, for example `Exit code 1\nError: Cannot find module 'express'` ([hooks](https://code.claude.com/docs/en/hooks#posttoolusefailure-input)) |
| The last answer of a turn, from the log | `last_assistant_message` on `Stop` and `SubagentStop`. The docs advise this because the transcript is written late |
| A list of past sessions | `listSessions()` and `getSessionMessages()` in the Agent SDK ([sessions](https://code.claude.com/docs/en/agent-sdk/sessions#resume-across-hosts)) |
| Always-on delivery of rules | `.claude/rules/` with `paths:` |

**A prototype of the extractor.** Illustration (not from the repo). I ran it on their Claude fixture, on the example from [S2](#s2), and on the 12 logs measured there: 78 KB of output against 168 KB for their rules. It keeps the reason and the command of each failure, keeps short replies, keeps the end of long messages as well as the start, and masks common token shapes.

```python
import json, re, sys

NOISE = re.compile(r"<(task-notification|local-command-caveat|local-command-stdout|local-command-stderr|system-reminder)\b[^>]*>.*?</\1>", re.S)
SECRET = re.compile(r"(?<![\w-])(gh[pousr]_|github_pat_|sk-|xox[abprs]-|AKIA)[\w-]{8,}|(?<=://)[^/\s:@]+:[^/\s@]+(?=@)")
clean = lambda t: SECRET.sub("[REDACTED]", NOISE.sub("", t)).strip()
clip = lambda t, n=800: t if len(t) <= n else f"{t[:n // 2]} [...] {t[-n // 2:]}"   # keep the conclusion too

def blocks(content):
    return [{"type": "text", "text": content}] if isinstance(content, str) else content or []

calls, out, seen = {}, [], {"records": 0, "user": 0, "tool": 0, "error": 0}
for line in sys.stdin:
    try: rec = json.loads(line)
    except ValueError: continue
    seen["records"] += 1
    if rec.get("type") not in ("user", "assistant") or rec.get("isMeta"): continue
    ts = rec.get("timestamp", "")[:19]
    for b in blocks(rec["message"].get("content")):
        if b["type"] == "text" and clean(b["text"]):
            seen["user"] += rec["type"] == "user"
            out.append(f"[{ts}] [{rec['type']}] {clip(clean(b['text']))}")
        elif b["type"] == "tool_use":
            seen["tool"] += 1
            i = b.get("input") or {}
            target = next((i[k] for k in ("file_path", "path", "command", "pattern", "query", "prompt") if isinstance(i.get(k), str)), "")
            calls[b.get("id")] = f"{b['name']} {clean(target)[:120]}"
        elif b["type"] == "tool_result" and b.get("is_error"):
            seen["error"] += 1
            body = " ".join(x.get("text", "") for x in blocks(b.get("content")))
            lines = [l for l in clean(body).splitlines() if l.strip()]
            why = " | ".join(lines[:3])[:300]          # "Exit code 1" alone says nothing
            out.append(f"[{ts}] [failed] {calls.get(b.get('tool_use_id'), 'unknown call')} -> {why}")
print("\n".join(out))
if seen["records"] >= 200 and not (seen["tool"] and seen["user"]):
    seen["warning"] = "long session without user turns or tool calls: the log format may have changed"
print(json.dumps({"_meta": True, **seen}))
```

On the example from S2 it gives:

```text
[2026-12-24T10:00:00] [user] run the unit tests for the parser
[2026-12-24T10:00:03] [failed] Bash npm run test:unit -> Exit code 1 | npm error Missing script: "test:unit"
[2026-12-24T10:00:06] [user] no, revert that
[2026-12-24T10:00:07] [assistant] Reverted. The script is called test, not test:unit.
{"_meta": true, "records": 11, "user": 2, "tool": 4, "error": 1}
```

It drops successful calls, so a miner can no longer see "searched four times for the same file". Keep one counted line per run of calls if you want that signal. The token pattern misses plenty, for example a bearer JWT, which I tested.

**What the rest would take:**

| Piece | Build | Take from them |
|---|---|---|
| Failure log | A `PostToolUseFailure` hook that appends tool, command and the first lines of `error` to a per-project JSONL file | File lock on append; close a half line first |
| Session index | A `SessionEnd` hook that stores id, transcript path and `cwd`. These hooks share a 1.5-second budget and cannot block ([hooks](https://code.claude.com/docs/en/hooks)), so index only | Mining stays a separate, requested step |
| Decision ledger | Under 100 lines: append, read latest per key, refuse unknown fields | `signal` or `reason` required; store at the main checkout |
| Lesson check | Path, line and link checks at write time; required fields and enums in the same script | Remedy in every message; `FLAG` and `NOTE` tiers |
| Repeat check | A `just` target or CI job over the whole store, limited to paths git once tracked | Nothing; they lack it |
| Pack resolver, sweep | Leave out | |

Two traps they ran into:

- **`set -e` does nothing in a shell block an agent runs.** Claude Code wraps the command roughly as `eval '<command>' && ...`, where the shell ignores it. Join steps with `&&`, or call a script file ([`set-e-does-not-stop-an-agents-shell.md` L21-33](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/conventions/set-e-does-not-stop-an-agents-shell.md#L21-L33); one machine, macOS, 2026-11-25).
- **A subagent that called the Skill tool hung** ([PR #800](https://github.com/EveryInc/compound-engineering-plugin/pull/800), May 2026). They now run all scripts in the main context and give the subagent file paths only. Test this on the current version before designing around it.

<a id="cek"></a>

## 7. Compared with CEK

| | CE | CEK today |
|---|---|---|
| Trigger | A standing instruction (A1) | `reflexion`: the word "reflect" in the prompt, by hook; `memorize`: on request; judges: during evaluation |
| Reads past sessions | Yes, by script | No |
| Stores | On-demand documents, tests, standards | `CLAUDE.md` bullets and `.claude/rules/` |
| Checks a claim | Script and subagent | Asked for in prose (`plugins/reflexion/skills/memorize/SKILL.md:64`) |
| Detects a duplicate | Subagent with a score | "Check existing `.claude/rules/` files" (`plugins/sadd/agents/judge.md:546`) |
| Remembers rejections | Yes, for `ce-retro` | No |
| Removes | Refresh, by hand | "do not auto-delete" (`memorize/SKILL.md:135`) |

**Problems in the `reflexion` hooks**, all in `plugins/reflexion/hooks/src/`:

1. **Prompts in shared temp.** Every prompt and stop payload is stored in `<tmpdir>/claude-hooks-sessions/<session_id>.json` (`session.ts:6`, `:34`). The folder and file are created without a mode, and nothing deletes them. On a shared Linux machine other users can probably read them. This is the case from [5.1](#entries).
2. **Lost entries.** The file is read, changed and written back without a lock or a rename (`session.ts:36-50`). If it cannot be parsed, the `catch` starts a new list silently (`session.ts:40`).
3. **Whole history in the hook output.** When the stop hook triggers a reflection it returns `debug: invocations`, every stored prompt of the session (`onStopHandler.ts:36`).
4. **Transcript helpers that are unused and wrong.** `getInitialMessage` and `getConversationHistory` look for `item.content` on text blocks (`lib.ts:111`, `:170`). Text blocks carry `text`, so list-form user text is always lost. Both also swallow parse errors, the silent failure from [S3](#s3). Nothing in `plugins/` calls them, but a learning plugin might reach for them.

**`.claude/rules/`** is close to a lesson store: short, one idea each, wrong and right examples, and 10 of 13 are limited by `paths:`. The three without it add 5,957 bytes to every session. What the files lack is anything that would let a script or a later agent retire them.

## 8. Rejected, reversed or removed

| Idea | What happened | Reason |
|---|---|---|
| Subagent runs discovery through helper skills | Moved to the main context 2026-05-08 | It hung ([PR #800](https://github.com/EveryInc/compound-engineering-plugin/pull/800)) |
| Public `/ce-sessions` skill for searching history | Folded into `ce-compound`; no standalone version remains | "Delete as a public product surface" ([`2026-06-19-agentless-plugin-surface-reduction-requirements.md` L47](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/brainstorms/2026-06-19-agentless-plugin-surface-reduction-requirements.md#L47)) |
| Widen the search 7, 30, 90 days | Fixed 7 days with a relevance gate | Runaway searches ([PR #699](https://github.com/EveryInc/compound-engineering-plugin/pull/699)) |
| Match Claude sessions by folder name | Match the recorded `cwd` | Folder names are an undocumented encoding ([`discover-sessions.sh` L52-56](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/discover-sessions.sh#L52-L56)) |
| Decide whether a hex word is a commit | Two tiers | "an instrument that cannot decide whether English prose attributes a token to a commit" ([PR #1608](https://github.com/EveryInc/compound-engineering-plugin/pull/1608)) |
| Shared repo-profile cache | Removed after 18 days | A comparison found that it "contributed no unique decision"; numbers in [section 11](#corrections) ([PR #1172](https://github.com/EveryInc/compound-engineering-plugin/pull/1172)) |
| Hide stale lessons from search | Show them, labelled | A stale mark means "not sure", not "wrong" ([PR #2093](https://github.com/EveryInc/compound-engineering-plugin/pull/2093)) |
| Ledger in commits, or committed | Local file | Squash merges drop trailers; a committed file adds churn ([`2026-11-10-1851-feat-ce-retro-skill-plan.md` L76](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L76)) |
| Lease for the ledger | Not built | Append-only records lose nothing (same plan, [`2026-11-10-1851-feat-ce-retro-skill-plan.md` L88](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/plans/2026-11-10-1851-feat-ce-retro-skill-plan.md#L88)). The script does lock each append |

## 9. Weak spots

1. **No code measures use**, so neither pruning nor the claim that knowledge compounds has data behind it. My count of plan mentions is a stand-in.
2. **`extract-errors.py` still has the detection limit** fixed in its two siblings ([S3](#s3)).
3. **Friction extraction loses what friction is made of** ([S2](#s2)).
4. **A subagent gets two opposite orders.** The dispatch tells the historian to write its findings to a file ([`session-history.md` L74](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/session-history.md#L74)). Its own prompt says "Never write any files" ([`session-historian.md` L36](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/references/agents/session-historian.md#L36)). An inline fallback hides the conflict.
5. **Keyword relevance is a substring count.** "auth" matches "author", and two matches are enough to start the expensive step. Codex wrapper text is stripped before counting; Claude's is not ([`extract-metadata.py` L297-333](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/session-history/extract-metadata.py#L297-L333)).
6. **In shared-branch mode the sweep commits before it releases the lease** ([`run.md` L139-141](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/references/run.md#L139-L141)), so the pushed file still shows an active lease. A review bot pointed this out before the merge, on [PR #1056](https://github.com/EveryInc/compound-engineering-plugin/pull/1056). The bot's next comment, on a race in the same file, was fixed the same day. This one has no visible reply, and the order is the same in the merged version and at the pinned commit.
7. **`CORRUPT` has no instructions.** The engine refuses to touch such a file, and also returns `CORRUPT` for a file owned by someone else. The run prompt has no branch for it.
8. **A branch-pinned pack never updates.** The first clone is reused forever ([`packs-resolve.py` L346-348](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-compound/scripts/packs-resolve.py#L346-L348)). This is documented, and `/ce-setup` reports it.
9. **No real state to inspect.** The ledger is gitignored, and the repo contains no sweep plan or state file. I cannot say how either behaves after months.

## 10. Candidates for CEK

| # | Change | Based on |
|---|---|---|
| 1 | Fix the `reflexion` hook: private folder, mode 0600, ownership check, write then rename, delete on `SessionEnd`, no `debug` field | [Section 7](#cek), [5.1](#entries) |
| 2 | Record failures live with a `PostToolUseFailure` hook instead of parsing them out of logs later | [S2](#s2), [S3](#s3) |
| 3 | If you parse transcripts, use one small Claude-only extractor that fails loudly: warn when a long session has no user turn or no tool call | [S3](#s3), [section 6](#rebuild) |
| 4 | Keep a decision ledger: proposal, accepted or rejected, and the signal that would show it worked. Check it before proposing again | [S6](#s6) |
| 5 | Validate lessons and rules with one script at write time, for schema and citations. Let every message name the remedy | [S4](#s4), [S5](#s5) |
| 6 | Run the same script over the whole store in CI, limited to paths git once tracked | [S4](#s4) |
| 7 | Reject vague `applies_when` lines mechanically: under four words, a stock phrase, or the title again | [S5](#s5) |
| 8 | Test the search patterns against the store itself: every lesson must be found from its own tags | [S8](#s8) |
| 9 | When a plan cites a lesson, turn it into a requirement with a check, not a line under "Sources" | [S7](#s7) |
| 10 | Mask common token shapes in code, and test with a secret in a user message and in a command | [S9](#s9) |
| 11 | Remove or fix the transcript helpers in `lib.ts` | [Section 7](#cek) |

**Leave out:** the pack resolver (use `.claude/rules/` with `paths:`, or a plugin), the sweep, the six reviewer prompts, session mining inside every capture.

Candidates 2, 6, 8 and 9 are my own inference. Nothing in the repo tests them.

<a id="corrections"></a>

## 11. Corrections to the first pass

1. **Section 5, shared repo-profile cache:** "I found no written reason". There is one, in [PR #1172](https://github.com/EveryInc/compound-engineering-plugin/pull/1172) and in a lesson that was later culled ([`cross-skill-shared-cache-primitive.md`](https://github.com/EveryInc/compound-engineering-plugin/blob/c184234b1cb342c3369a13e716f11c4ebad4fcae/docs/solutions/skill-design/cross-skill-shared-cache-primitive.md)). They gave the same planning task to two arms, one with a stored project profile and one that read only what the task needed. Both reached the same design. The arm without the profile took 156 seconds against 177, used 22 shell lines against 32, and opened 22 files against 26. **Limits:** it reads as one run per arm on one task, and no model is named.
2. **Section 6, item 3:** `applies_when` matching is said to exist in the `ce-code-review` copy of the researcher. There it applies to pack folders only ([`learnings-researcher.md` L18-23](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-code-review/references/personas/learnings-researcher.md#L18-L23)). For `docs/solutions/`, only `ce-plan`'s copy has it.
3. **A2:** of the 34 lessons removed in the cull, 26 were deleted and 8 merged into others ([PR #1625](https://github.com/EveryInc/compound-engineering-plugin/pull/1625)).
4. **A6 and A7** do not mention the CI audit of the lesson store ([S5](#s5)).
5. **A18:** "the only writer of state, behind a lease". Three subcommands write without the lease: `run-record`, `validate` and `import-legacy`. A file lock protects them ([`sweep-state.py` L750-761](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-sweep/scripts/sweep-state.py#L750-L761)).
6. **Section 7, candidate 7:** 3 of 13 CEK rules now lack `paths:`, not 3 of 12. A rule was added today.
