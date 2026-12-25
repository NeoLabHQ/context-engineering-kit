# sh008/claude-lore: a five-file project memory with no code behind it

| | |
| --- | --- |
| Repo | [sh008/claude-lore](https://github.com/sh008/claude-lore), MIT, one author |
| Commit | `affb74a99676a726ac81af87e8eca3fff7cde4d2` (2026-07-19, v1.0.1), remote `main` head on 2026-12-25 |
| Read | All 11 files and both commits |
| Size | One skill (`lore`), five templates, one `CLAUDE.md` block, two manifests. No hooks or scripts |
| Evidence | None. No measurements, tests or filled-in `docs/lore/` in the repo |

Everything below is what the author **asks the model to do**, not what was shown to happen. "My reading" marks my own inference.

lore is a skill (a Markdown instruction file the agent loads) that keeps a project's memory in five files under `docs/lore/`: `STATE.md` (where things stand and the next steps, each marked `▶️` can start now or `⛔` needs the user), `ROADMAP.md` (phases), `DECISIONS.md` (choices and rejected options), `LEARNINGS.md` (traps; each entry has a `Trigger:` line naming files or tools, used as a search key) and `JOURNAL.md` (work log). A short block added to the project's `CLAUDE.md`, the instruction file Claude Code loads in every session, tells the agent when to read and write them.

## 1. Findings, ranked

1. **The retrieval command cuts off the answer.** Lessons are found with [`grep -i -A6`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L29-L33). The [template](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/LEARNINGS.md?plain=1#L15-L27) puts `Do instead:` six lines below `Trigger:` and `Don't retry:` eight lines below, even with every field on one line. So a match on `Trigger:` never reaches `Don't retry:`, and any wrapped field pushes the fix out too. I ran the command on the README's [example entry](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L101-L114): the keyword `docker-compose.yml`, which is on the `Trigger:` line, returns output that ends with the `Cause:` paragraph. It loses the fix, the "don't retry" line (which the README calls [the point of the project](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L117)) and, having no `-B`, the dated heading. `healthcheck` returns the whole entry only because it also matches further down. A replacement that prints whole entries (mine; it skips the file header, and I tried it on that example and on a two-entry sample file):

   ```bash
   awk -v k="docker-compose.yml" 'function flush(){if(e!="" && index(tolower(e),tolower(k)))printf "%s",e; e=""}
     /^## /{flush(); on=1} on{e=e $0 "\n"} END{flush()}' docs/lore/LEARNINGS.md
   ```

2. **The always-loaded block leaves out three upkeep rules.** The [`CLAUDE.md` block](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/references/protocol-block.md?plain=1#L12-L45) lacks the [150-line cap](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L22), the [check for an existing entry before adding one](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L89) and [verify what `STATE.md` says is done](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L39). A session that follows the block without loading the skill never sees them. The cap survives because it is also written in the [header of `STATE.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/STATE.md?plain=1#L3-L4). **My reading:** rules in a file's own header reach the model at the moment it edits that file, which is worth copying. The duplicate check has no such copy.
3. **Nothing is saved mid-task unless the user asks** (the README offers [*"record that"*](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L92); the skill lists a [request to record](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L54) as a write trigger). Otherwise writing happens [at the end of each task](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L56), to avoid batching at session end. The `In progress` section asks [where work stopped](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/STATE.md?plain=1#L22-L26), but a crash or a context cut inside a task happens before the write. A context cut here includes compaction: the tool summarises a long conversation to free space. The README leaves that case to other tools: ["Use a handoff tool for mid-task compaction"](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L165), a handoff being a snapshot of one conversation for the next. After a crash, `STATE.md` still shows the last finished task, unless the user asked for a record since.
4. **A resume marker came from one failed resume.** v1.0.1 added `▶️` / `⛔ [needs user]` to next steps because the session [stopped and asked which task to take](https://github.com/sh008/claude-lore/commit/affb74a99676a726ac81af87e8eca3fff7cde4d2): two user-blocked steps were listed first with nothing marking them. It is the only recorded change made from use.
5. **That fix can override the user.** The block says to [start the first `▶️` step](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/references/protocol-block.md?plain=1#L24-L26) at session start, with no "unless the user asked for something else". The skill says both [wait or proceed as asked](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L35) and [start rather than ask](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L37). **My reading:** a session opened for an unrelated question is told to start project work. Because `STATE.md` is committed, anyone who can change it can also queue work the agent starts unprompted.
6. **The record test is one question.** [Would a competent developer with full repo access still not know this?](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L68) The reason given: skills that record everything ["produce a file that's expensive to read and mostly restates the diff"](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L155). The write triggers are narrower than the list of what to record: the list includes measured facts and dependency behaviour, but `LEARNINGS.md` is written [if time was lost](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L61). The `DECISIONS.md` header also sends [constraints](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/DECISIONS.md?plain=1#L4-L5) to `LEARNINGS.md`, with no time condition.

## 2. Map and files

```text
claude-lore/
├── README.md, LICENSE
├── .claude-plugin/{plugin.json, marketplace.json}
└── skills/lore/
    ├── SKILL.md                      the only skill
    ├── references/protocol-block.md  appended to the target CLAUDE.md
    └── templates/{STATE,ROADMAP,DECISIONS,LEARNINGS,JOURNAL}.md
```

Init creates these in the target project. The model is the only writer named; the user is [asked before an existing file is restructured](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L45).

| File | Read | Written | Limit | Correction and removal |
| --- | --- | --- | --- | --- |
| `docs/lore/STATE.md` | Every session, fully | End of every task; when a claim in it [proves stale](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L39) | ~150 lines | Past items [move](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L22) to `JOURNAL`, `DECISIONS` or `LEARNINGS` |
| `docs/lore/ROADMAP.md` | Every session, fully; [when picking the next task](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L17) | Tick when a phase advances | none | [Split a phase that has been open a long time](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/ROADMAP.md?plain=1#L3-L5). Decided-against ideas go to [out of scope](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/ROADMAP.md?plain=1#L30-L33) |
| `docs/lore/DECISIONS.md` | Before architectural changes; when asked why | A choice between real alternatives | none | [Never delete a reversed one; add a superseding entry](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/DECISIONS.md?plain=1#L7-L8) |
| `docs/lore/LEARNINGS.md` | Grep before touching an area | Time lost to a trap | none | [Revise an existing entry, not a duplicate; correct or delete wrong facts](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L89) |
| `docs/lore/JOURNAL.md` | Rarely | End of every task | [allowed to grow](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/JOURNAL.md?plain=1#L3-L6) | No rule of its own |
| `CLAUDE.md` block | Loaded by Claude Code | Once, at init | none set (it is 32 lines) | Not stated |

The [correct-or-delete rule](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L89) is worded for any recorded fact. No file or entry expires, and there is no archive or review step. `JOURNAL` and `DECISIONS` headers say newest first ([`JOURNAL`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/JOURNAL.md?plain=1#L3), [`DECISIONS`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/DECISIONS.md?plain=1#L3)) while the instructions say "append", so where a new entry goes is ambiguous.

## 3. Workflow

There are no skills to hand over between. One skill has three modes, and sessions connect only through the files and the `CLAUDE.md` block.

```text
INIT (no docs/lore/)                                      [person: approves restructuring]
  find STATUS.md / NOTES.md / CHANGELOG.md / README "## Status" -> migrate it
  copy 5 templates -> docs/lore/ ; fill from known facts, leave unknowns empty
  write ROADMAP phases, each with "Done when"
  append protocol block -> CLAUDE.md ; show the user
        |
        v
RESUME (session start, "continue", "where were we")
  read STATE + ROADMAP in full ; grep LEARNINGS for the area ; open only needed files
  report status, "then wait or proceed as they asked"
  start first ▶️ ; mention ⛔ once                          [person: unblocks ⛔]
        |
        |  before an architectural change: read DECISIONS; tell the user before reversing one
        v
  work
        |
        v
LOG (task done, bug fixed, approach failed, choice made, "record that")
  always: STATE, JOURNAL          conditional: DECISIONS, LEARNINGS, ROADMAP
        |
        +--> next task, or next session -> RESUME
```

No stop condition is defined. After a new session the block restarts RESUME. After a crash, the `STATE.md` it reads still shows the last finished task, unless the user asked for a record since. After compaction, a project-root `CLAUDE.md` is [re-read from disk](https://code.claude.com/docs/en/memory), so the block persists, but its reading steps are headed "At session start" and nothing in lore asks for `STATE.md` to be read again. The README's answer for mid-task compaction is a separate handoff tool ([quoted in finding 3](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L163-L165)).

## 4. The skill and the block, verbatim

[`skills/lore/SKILL.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L1-L89), complete:

````markdown
---
name: lore
description: "Persistent project knowledge base so a new session resumes from recorded state instead of re-reading the whole codebase. Sets up and maintains docs/lore/ (STATE, ROADMAP, DECISIONS, LEARNINGS, JOURNAL): current status, phased progress path, why decisions were made, what was tried and failed, and dead ends not to retry. Use when: starting a new project or scaffolding its docs; beginning a session on a project that has docs/lore/ and you need context; finishing a task, fixing a bug, or making an architectural choice and the outcome should be recorded; the user says continue/resume, asks what the state is, asks to record a decision or lesson, or asks why something was done a certain way."
---

# Lore

A project's real knowledge is not in its code. Code shows *what* exists; it never shows what was tried and abandoned, why one approach beat another, or which trap costs an hour every time someone forgets it. Without that record, every new session re-derives it — usually by re-reading the whole repo, sometimes by repeating a mistake that was already paid for once.

This skill maintains that record as five files under `docs/lore/`, and defines when to read each and when to write to it.

## The files

| File | Holds | Read when |
|---|---|---|
| `STATE.md` | Current status: what works, what's mid-flight, active blockers, next steps. **The entry point.** | Every session start — always, fully |
| `ROADMAP.md` | Phased progress path with checkboxes. Where the project is going. | Session start; when picking the next task |
| `DECISIONS.md` | Dated decisions: what was chosen, why, what was rejected. | Before changing anything architectural; when asked "why is it like this?" |
| `LEARNINGS.md` | Traps, failed approaches, dead ends. Each entry has a `Trigger:` line. | Grep before touching an area — see below |
| `JOURNAL.md` | Append-only dated work log. Raw history. | Rarely — only to reconstruct a specific past session |

**Size discipline:** `STATE.md` stays under ~150 lines. It is the only file read in full every session, so it must describe the present, not accumulate history. When something in it becomes past tense, move it: a finished task → `JOURNAL.md`, a resolved choice → `DECISIONS.md`, a paid-for mistake → `LEARNINGS.md`. `STATE.md` is a dashboard, not an archive.

## Mode 1 — Session start (resume)

Trigger: a session begins on a project containing `docs/lore/`, or the user says continue / resume / "where were we".

1. Read `docs/lore/STATE.md` and `docs/lore/ROADMAP.md` in full. That is the context load — **do not fan out and read the codebase to rebuild context.** The point of the lore is to make that unnecessary.
2. Grep `LEARNINGS.md` for the area about to be touched:
   ```bash
   grep -i -A6 "<area keyword>" docs/lore/LEARNINGS.md
   ```
   Every entry carries a `Trigger:` line naming the files or subsystems it applies to, so grep against a filename, module, or tool name.
3. Open only the specific files the task needs.
4. Tell the user briefly, in their language, where things stand and what the next step is per `STATE.md` — then wait or proceed as they asked.

Steps in `STATE.md` are marked `▶️` (actionable now) or `⛔ [needs user]` (blocked on a credential, a decision, or something only the user can run or see). **Start the first `▶️` step rather than asking which to do** — mention the `⛔` ones once as reminders and move on. Asking the user to choose when the file already answers it defeats the point of having written it down.

If `STATE.md` claims something is done, treat that as a claim to verify cheaply (run the test, check the file exists), not as ground truth. Records go stale; say so when one is wrong and fix it.

## Mode 2 — New project (init)

Trigger: starting a new project, or an existing project with no `docs/lore/`.

1. **Check for an existing knowledge file first** — `docs/STATUS.md`, `NOTES.md`, `CHANGELOG.md`, a `## Status` section in the README. If one exists, **adopt and migrate it; never create a parallel second source of truth.** Ask before restructuring a file the user already maintains.
2. Copy the five templates from this skill's `templates/` directory into `docs/lore/`.
3. Fill them from what is actually known now — project goal, stack, constraints. Leave a section empty rather than inventing content for it.
4. Build `ROADMAP.md` as phases with checkboxes, each phase a shippable slice with a stated "done when" condition. This is the progress path.
5. Append the protocol block from `references/protocol-block.md` to the project's `CLAUDE.md` (create it if absent). Without that block, a future session has no instruction to read the lore at all — **this step is what makes the whole thing work.**
6. Show the user what was created and how to keep it alive.

## Mode 3 — Recording (log)

Trigger: a task finished, a bug was fixed, an approach failed, a design choice was made, or the user asks to record something.

Do this **at the end of a task, before reporting completion** — not batched at session end, where a context cutoff loses it.

1. Update `STATE.md`: refresh the status section and its date, move finished items out, and mark each next step `▶️` or `⛔ [needs user]`.
2. Append to `JOURNAL.md`: one dated entry, what was done and what changed.
3. If a choice was made between real alternatives → append to `DECISIONS.md` with the rejected option and the reason.
4. If time was lost to something → append to `LEARNINGS.md` with a `Trigger:` line.
5. If a phase advanced → tick the checkbox in `ROADMAP.md`.

Steps 3–5 are conditional; 1–2 are not.

## What is worth recording

The test: **would a competent developer with full repo access still not know this?** If they'd learn it by reading the code or `git log`, it does not belong in the lore.

Record:
- A failed approach and the reason it failed — the highest-value entry type, because it is exactly what a fresh session would otherwise retry.
- A non-obvious constraint discovered by hitting it (version incompatibility, API quirk, an ordering that matters).
- Why the rejected alternative was rejected.
- A measured fact that contradicts an intuition — "X was expected to be faster; it wasn't, by 3x."
- An external dependency's real behavior, when it differs from its docs.

Do not record:
- What the code structure already says, or what `git log` already says.
- Restatements of the task the user just gave.
- Speculation, or a plan not yet acted on. Record outcomes.
- Anything that only matters inside the current conversation.

## Writing rules

- **Dates absolute.** "2026-07-19", never "yesterday" or "last session" — relative time is meaningless when read months later.
- **Language:** write entries in the language the user communicates in; keep headings and field keys (`Trigger:`, `Why:`, `Rejected:`) in English so grep works across languages.
- **Every learning gets a `Trigger:`** naming the file, module, or tool it fires on. An entry nobody can find is an entry that does not exist.
- **State the negative plainly.** "This did not work" is the useful part; hedging destroys the value of the record.
- **Update in place, don't append duplicates.** Before adding an entry, check whether an existing one covers it and revise that instead. When a recorded fact turns out to be wrong, correct or delete it — a stale lore is worse than none, because it is trusted.
````

[`references/protocol-block.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/references/protocol-block.md?plain=1#L1-L45). Its [preface](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/references/protocol-block.md?plain=1#L3-L8) says to adjust the project name and paths, translate the prose into the language of the project's docs, and keep paths and field keys. The block:

````markdown
## Session protocol (mandatory)

`docs/lore/` is this project's knowledge base. It exists so a session starts from
recorded state instead of re-reading the repository.

**At session start:**
1. Read `docs/lore/STATE.md` and `docs/lore/ROADMAP.md` in full.
2. Before touching an area, grep it for known traps:
   `grep -i -A6 "<area>" docs/lore/LEARNINGS.md`
3. Open only the files the task needs. Do not rebuild context by reading the codebase —
   that is what these files replace.
4. Next steps are marked `▶️` (actionable now) or `⛔ [needs user]` (blocked on a credential,
   a decision, or something only the user can run or see). Start the first `▶️` step rather
   than asking which to do; mention the `⛔` ones once as reminders.

**Before changing anything architectural:** check `docs/lore/DECISIONS.md` for why the
current shape was chosen. If you are about to reverse a recorded decision, say so
explicitly to the user first.

**At the end of each task, before reporting it done:**
1. Update `docs/lore/STATE.md` — status, its date, move finished items out, and mark each
   next step `▶️` or `⛔ [needs user]`.
2. Append a dated entry to `docs/lore/JOURNAL.md`.
3. If a choice was made between real alternatives → `docs/lore/DECISIONS.md`
   (include what was rejected and why).
4. If time was lost to a trap or a failed approach → `docs/lore/LEARNINGS.md`
   (include a `Trigger:` line so it can be found by grep).
5. If a phase advanced → tick the box in `docs/lore/ROADMAP.md`.

Record outcomes, not plans. Use absolute dates. Do not record what the code or
`git log` already says. If a recorded fact turns out to be wrong, correct or delete
it — a stale record is worse than none, because it gets trusted.
````

Reasons the project gives for its wording:

| Rule | Reason |
| --- | --- |
| 150-line cap | [`STATE.md` is read in full every session](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L141). No reason for the number itself |
| `Trigger:` line | [The file is grepped, not read](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L143-L149) |
| Failed approaches rank first | [A dead end leaves no trace in code](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L153) |
| Record test | [Recording everything gives a costly file that restates the diff](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L155) |
| Correct or delete wrong facts | [Recorded knowledge is trusted](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L157) |
| Write at task end | [A context cut loses a session-end batch](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L56) |
| Start the first `▶️`, do not ask | [Asking defeats the point of writing it down](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L37) |
| Do not read the codebase to rebuild context | [The files exist to make that unnecessary](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L28) |
| Append the block at init | [Without it no future session is told to read the files](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L49) |
| Field keys in English | [So grep works across languages](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L86) |
| Absolute dates | [Relative time is meaningless when read months later](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L85) |

I found no stated reason in the repo for these rules: the `-A6` window, asking before restructuring a file, revising an entry instead of adding a duplicate, leaving an unknown section empty, telling the user before reversing a decision, and recording outcomes rather than plans.

## 5. Templates, verbatim

[`STATE.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/STATE.md?plain=1#L1-L45)

````markdown
# STATE — <project name>

> Read this first, every session. Keep under ~150 lines: this is a dashboard of *now*,
> not an archive. Anything that becomes past tense moves to JOURNAL / DECISIONS / LEARNINGS.

**Last updated:** <YYYY-MM-DD>

## What this project is

<2–4 lines. The goal, and who/what it is for. Not a feature list.>

## Stack & entry points

- **Run:** `<command>` → `<url or output>`
- **Test:** `<command>`
- **Key files:** `<path>` — <one-line role>

## Works right now

- [x] <capability that is done and verified — say how it was verified>

## In progress

- [ ] <what is half-built, and precisely where it stopped>
  - Files touched: `<paths>`
  - Stopped because: <reason>

## Blockers

- **<blocker>** — <what is blocked, what would unblock it, who/what it waits on>

## Next steps

> Mark every step: `▶️` = actionable now · `⛔ [needs user]` = blocked on the user
> (a credential, a decision, a judgement call, something only they can run or see).
> A session picks the first `▶️` and starts; `⛔` items are reported as reminders, not asked about.

1. ⛔ [needs user] <what only they can do, and what it unblocks>
2. ▶️ <the first thing a session can actually start on>
3. ▶️ <then this>

## Gotchas to remember right now

<Short-lived warnings about the current working state — "the dev server must be restarted
after editing server/src". Durable lessons belong in LEARNINGS.md instead.>
````

[`ROADMAP.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/ROADMAP.md?plain=1#L1-L33)

````markdown
# ROADMAP — <project name>

> The progress path. Each phase is a shippable slice with a stated "done when".
> Tick boxes as phases land. A phase that has been open a long time is a signal
> it was scoped too big — split it rather than letting it rot.

## Phase 0 — <foundation>
**Done when:** <observable condition, not a feeling>

- [ ] <task>
- [ ] <task>

## Phase 1 — <first real capability>
**Done when:** <observable condition>

- [ ] <task>

## Phase 2 — <next>
**Done when:** <observable condition>

- [ ] <task>

---

## Later / maybe

<Ideas not committed to. Keeping them here stops them from leaking into the
active phases and inflating scope.>

## Explicitly out of scope

<Things decided against building. Record these — otherwise they get re-proposed
every few sessions. Point at the DECISIONS.md entry if there is one.>
````

[`DECISIONS.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/DECISIONS.md?plain=1#L1-L25)

````markdown
# DECISIONS — <project name>

> Why the project is the way it is. Newest first.
> Only decisions with a real alternative belong here — if there was no other option,
> it was not a decision, it was a constraint (those go in LEARNINGS.md).
>
> When a decision is later reversed, do not delete it: add a new entry that
> supersedes it and link back. The reversal is itself the valuable record.

---

## <YYYY-MM-DD> — <decision in one line>

**Chose:** <what>

**Why:** <the reason that actually drove it — cost, a measurement, a constraint>

**Rejected:** <alternative> — <why not. This line is the one a future session needs.>

**Affects:** `<files or subsystems>`

**Revisit if:** <the condition that would make this the wrong call — e.g. "if the
dataset passes ~1M rows". Leave out if there isn't one.>

---
````

[`LEARNINGS.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/LEARNINGS.md?plain=1#L1-L29)

````markdown
# LEARNINGS — <project name>

> Traps, failed approaches, and dead ends. The most valuable file here: it is the
> only one that stops a fresh session from re-paying a cost that was already paid.
>
> Every entry needs a `Trigger:` line naming the file, module, or tool it fires on —
> future sessions find these by grep, not by reading top to bottom:
>
>     grep -i -A6 "<keyword>" docs/lore/LEARNINGS.md
>
> Write the negative result plainly. "This did not work" is the whole point.

---

## <YYYY-MM-DD> — <the lesson, stated as a rule>

**Trigger:** <filenames / module / library / command this applies to — be generous
with keywords, this is the search index>

**What happened:** <the symptom, concretely — the error, the wrong output, the hang>

**Cause:** <the real cause, once found>

**Do instead:** <the working approach>

**Don't retry:** <the specific thing that looks reasonable but is already known to
fail — name it explicitly so it isn't attempted again>

---
````

[`JOURNAL.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/templates/JOURNAL.md?plain=1#L1-L18)

````markdown
# JOURNAL — <project name>

> Append-only dated work log. Newest first.
> This is raw history and is allowed to grow — it is read rarely and only to
> reconstruct a specific past session. Keep entries short; anything with lasting
> value should have been promoted to DECISIONS.md or LEARNINGS.md at the time.

---

## <YYYY-MM-DD>

**Did:** <what was built, changed, or fixed>

**Result:** <what works now that didn't before — or what still doesn't, honestly>

**Promoted:** <links to any DECISIONS/LEARNINGS entries added this session, or "—">

---
````

The only filled-in examples are illustrations in the README. [A lesson](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L101-L114):

````markdown
## 2026-03-14 — Vite dev server must bind 0.0.0.0 for the Docker healthcheck

**Trigger:** vite.config.ts, docker-compose.yml, healthcheck, "connection refused"

**What happened:** Container healthcheck failed with ECONNREFUSED while
`curl localhost:5173` worked fine from inside the container.

**Cause:** Vite binds 127.0.0.1 by default. The healthcheck hits the container IP,
not loopback.

**Do instead:** `server.host: '0.0.0.0'` in vite.config.ts.

**Don't retry:** Raising the healthcheck `start_period`. It looks like a timing
issue and it isn't — spent 40 minutes there.
````

[A decision](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L122-L134):

````markdown
## 2026-03-02 — Server-side sessions, not JWTs

**Chose:** Redis-backed sessions with an opaque cookie.

**Why:** Instant revocation is a hard requirement (support needs to kill a session
on a stolen-device report). Redis is already deployed for the job queue.

**Rejected:** JWTs — revocation needs a denylist, which is the session table again,
with worse ergonomics and a token that stays valid until expiry.

**Affects:** src/auth/, middleware/session.ts

**Revisit if:** we ever need to authenticate across services that can't reach Redis.
````

## 6. Mechanisms, history, evidence

**Enforced by code: nothing.** The README says [no scripts](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L65). The model is trusted to notice that a session started, load or follow the skill, grep before editing, notice that a task ended, decide that a choice or a trap is worth an entry, count lines, find duplicates and verify old claims. The README calls the 150-line limit a ["hard ~150-line cap"](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L141), but nothing enforces it. The harness (the program that runs the model, here Claude Code) contributes two things: it loads `CLAUDE.md`, and it lists the skill's [description](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L3) (about 700 characters) so the model can choose it. The appended block is about 280 words.

For contrast, Claude Code's built-in [auto memory](https://code.claude.com/docs/en/memory) has a checked limit: after a write to its `MEMORY.md` index, the harness measures the file and tells the model to shorten it near or over 200 lines or 25KB. It is on by default in local sessions and stored outside the repo, so while it is on, a lore project has two memory writers. lore does not mention it; the README only sets lore apart from [personal/global agent memory](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L167).

**History.** Two commits, 22 minutes apart. The second is finding 4. On 2026-12-25 the GitHub API showed [7 stars](https://api.github.com/repos/sh008/claude-lore) and no [issues](https://api.github.com/repos/sh008/claude-lore/issues?state=all), [pull requests](https://api.github.com/repos/sh008/claude-lore/pulls?state=all), [releases](https://api.github.com/repos/sh008/claude-lore/releases), [tags](https://api.github.com/repos/sh008/claude-lore/tags) or [forks](https://api.github.com/repos/sh008/claude-lore/forks). Nothing was removed or reversed.

**Evidence.** None. The "first real resume test" in the commit message is one unrecorded anecdote. The "40 minutes" in the lesson above is sample text. The README's promise that ["the next session starts where the last one stopped"](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L3) is untested, as is any saving in time or tokens.

## 7. Weak spots

Beyond findings 1, 2, 3 and 5:

- `CHANGELOG.md` is listed among knowledge files to [adopt and migrate](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L45). **My reading:** a release changelog is not a memory file. The only guard is "ask before restructuring".
- No rule about secrets or private data, although the files are committed. A search of the repo for "secret", "password" and "sensitive" finds nothing.
- Nothing on parallel sessions, branches or merges. **My reading:** every task [edits `STATE.md` and appends to `JOURNAL.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L58-L64), so parallel branches are likely to conflict in those two; `DECISIONS`, `LEARNINGS` and `ROADMAP` change only when their condition is met.
- The block goes only into [`CLAUDE.md`](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L49). The README says other `SKILL.md` agents [also work](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/README.md?plain=1#L5); nothing writes `AGENTS.md` or another instruction file for them.
- `LEARNINGS.md` and `DECISIONS.md` have no size bound or periodic pruning. A wrong entry is fixed only when someone [notices it](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L89).

## 8. Candidates for CEK

**What CEK does today: lessons.** [`/reflexion:memorize`](../../plugins/reflexion/skills/memorize/SKILL.md) writes one place, `CLAUDE.md`; I found nothing in `plugins/` that runs it automatically. Its entry has Context, Pattern, Avoid, Confidence and Source (L184-209). It harvests failed approaches (L37), says to merge or skip near-duplicates (L93) and bans secrets, tokens, internal URLs and private data (L96). It asks whether entries are outdated (L85), but on a conflict only marks the older bullet and does not auto-delete it (L135), and it is told not to overwrite existing context (L299). The plugin [registers](../../plugins/reflexion/hooks/hooks.json) `Stop` and `UserPromptSubmit` hooks (scripts the harness runs by itself); if `bun` is installed, the [`Stop` handler](../../plugins/reflexion/hooks/src/onStopHandler.ts) starts `reflect`, not `memorize`, when the last prompt had the word "reflect" outside a slash command.

**What CEK does today: state and resume.**

| Piece | What it brings back | Lacks, compared with `STATE.md` |
| --- | --- | --- |
| [`/mcp:setup-codemap-cli`](../../plugins/mcp/skills/setup-codemap-cli/SKILL.md) (L144-243), if the user runs it | Adds a `SessionStart` hook for the external codemap tool, described as giving "Full tree, hubs, branch diff, last session context" (L166). Offers `PreCompact` (saves hub files, meaning heavily imported ones, to `.codemap/hubs.txt`) and `SessionEnd` (edit timeline) hooks (L170-171) | In codemap's source at `9e0de7e`, the previous-session part is [changed files](https://github.com/JordanCoin/codemap/blob/9e0de7edf3f0efd95c5398a26270d7bf9b5b67fb/cmd/hooks.go#L511-L522): [up to five from an event log](https://github.com/JordanCoin/codemap/blob/9e0de7edf3f0efd95c5398a26270d7bf9b5b67fb/cmd/hooks.go#L916-L960), or a [handoff summary](https://github.com/JordanCoin/codemap/blob/9e0de7edf3f0efd95c5398a26270d7bf9b5b67fb/handoff/render.go#L196-L237) with branch, base and risk files. No statement of what works, why work stopped, blockers or chosen next steps |
| [`sdd:implement-task --continue`](../../plugins/sdd/skills/implement-task/SKILL.md) (L76-99), [`plan-task --continue`](../../plugins/sdd/skills/plan-task/SKILL.md) (L253-256) | One task, from markers in its file. The [README](../../plugins/sdd/README.md) (L169-171) advises this over continuing after compaction | One task only; the user must run it |
| [`/fpf:status`](../../plugins/fpf/skills/status/SKILL.md) (L65-88) | Phase of a reasoning cycle, read from `.fpf/`; warns about evidence past or near its `valid_until` date and suggests `/fpf:decay` | Not project work state; run by hand |

The codemap skill's first hook snippet (L151) uses the key `session-start`, while the documented event name is [`SessionStart`](https://code.claude.com/docs/en/hooks), used in its full example (L179). My reading: the first form would not fire. I found no project-wide file in `plugins/` or `.claude/` that records next steps and is read at session start.

This repo's own lessons already live in [`.claude/rules/`](../../.claude/rules/) (13 files, 10 with `paths:`) and in [`CLAUDE.md`](../../CLAUDE.md) "Problems and Solutions". The same `CLAUDE.md` tells agents to track tasks with the external Minibeads tool (`mb ready`, `mb list --status=in_progress`). It is 256 lines; the docs' [target is under 200](https://code.claude.com/docs/en/memory).

None of these has measured support. The case for each is the reasoning given.

| # | Change | Where | Why | Cost and risk |
| --- | --- | --- | --- | --- |
| 1 | Turn a lesson's file triggers into a [path-scoped rule](https://code.claude.com/docs/en/memory) (`paths:`); keep a searchable store only for error strings, commands and tools | New continuous-learning plugin | The harness loads the rule on Read, Write or Edit of a matching file, or a Bash command that counts as a read (`cat`, `head`), so the model need not remember to grep. It does not load for `sed -i` edits | More files; each matching rule costs context. [`create-rule`](../../plugins/customaize-agent/skills/create-rule/SKILL.md) already covers the format |
| 2 | If there is a searchable store, return whole entries and test retrieval on a sample entry | New plugin | Finding 1 | Small |
| 3 | Add "correct or delete an entry proven wrong" | `memorize`, L135 and L299 | Today a conflicting bullet is only marked. lore: a stale record [gets trusted](https://github.com/sh008/claude-lore/blob/affb74a99676a726ac81af87e8eca3fff7cde4d2/skills/lore/SKILL.md?plain=1#L89) | Deletion can lose good content, which `memorize` guards against on purpose. Require the proof in the report |
| 4 | Add `Trigger:` and `Rejected:` fields and sharpen `Avoid` to name what not to retry; consider replacing the nested YAML template | `memorize`, L180-209 | Records the rejected option and gives a search key | Small. Likely shorter than today's template |
| 5 | Add the one-question record test (finding 6) | `memorize`, Phase 1 | L64 asks for evidence and L93 compares with existing bullets; neither asks whether the code or `git log` already says it | One line |
| 6 | Write each store's upkeep rules in its own file header | New plugin, any generated memory file | Finding 2 | A few lines per file |
| 7 | Optional, later: a state file of intent (what works, where work stopped, `▶️` / `⛔ [needs user]`), updated at checkpoints, not only at task end; start a step only when the user says continue. Feed it through the session-start route, not beside it | New plugin | Findings 3 to 5. The codemap hook restores changed files, not intent | Highest upkeep; overlaps `sdd` task files and the codemap hook, which has no matcher and so [also runs after compaction](https://code.claude.com/docs/en/hooks). A `SessionStart` hook with the `compact` matcher (the filter for how the session started) could re-add the state; [`create-hook`](../../plugins/customaize-agent/skills/create-hook/SKILL.md) (L463-487) already shows the pattern |

See also [compound-engineering-learning-scripts.md](compound-engineering-learning-scripts.md) (lesson store with schema checks) and [mattpocock-skills.md](mattpocock-skills.md) (turning lessons into checks before `CLAUDE.md` lines).

## 9. Not verified

- Whether a model follows any of this: nothing from the repo was installed or run, apart from my own `grep` and `awk` on copied example text.
- That the skill works in other `SKILL.md` agents.
- The "session-handoff tools" the README compares itself with; I did not open them.
- codemap: I read parts of its source at one commit and did not install it. CEK does not pin a codemap version, so an installed one may behave differently.

**Link and quote check, 2026-12-25.** The triage script found 69 GitHub file links into lore and codemap, all with a full SHA and line numbers; 66 point into the local lore clone and none is broken (the other three are codemap links). All 10 distinct web URLs other than those file links returned 200. It compared 19 inline and block quotes; its 7 misses are my own `awk` command, two diagrams, proposed or negated wording, and places where it paired the wrong quote marks. The 9 verbatim file blocks match their sources line for line. Because an existing line can still be the wrong line, I also opened all 69 cited ranges, and the 19 distinct line ranges cited in this repo, and compared each with its claim.
