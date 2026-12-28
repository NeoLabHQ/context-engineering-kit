---
title: Add respond-concisely plugin and reader-first writing rules for agents
---

## Initial User Prompt

### Requirements

Agents in this kit write text that is hard to read. This task gives them short writing rules for each kind of text they produce, and removes the existing instructions that cause the problem.

The drafts in sections 4-8 are a starting point. Before you finish them, read the sources in section 12 and add the ideas that fit.

Line numbers below refer to commit `43736a8`.

#### 1. Problems to solve

1. **Wrong reader.** The agent does not decide who will read the text, what they already know, and what they will do with it. It writes a skill as background reading for a human, although an agent has to follow it. Then it writes the human docs for that skill as orders for an agent.
2. **Missing context.** The text relies on something only the agent has seen, such as the chat or a source file.
3. **Terms replace the explanation.** The agent names an idea without saying what it means or why it matters.
4. **The agent writes what it found, not what was asked.** Side facts stay in because nothing makes the agent leave them out.
5. **The order does not follow the reader's question.** The answer is there, but the reader has to search for it.
6. **Sentences are harder than the idea.**
7. **Easy to read, but says nothing new.** This mostly affects code comments, such as "Calculates the total price" above `calcTotalPrice()`.

Our working guess is that problems 2-5 and 7 follow from problem 1. This was not tested. It is the reason why every rule set below starts with the reader.

#### 2. What to change

| Kind of text | Reader | Where the rules go |
|---|---|---|
| Replies to the user | The user | New plugin `respond-concisely`, as an output style |
| Documentation | A human who uses or maintains the project | `plugins/sdd/agents/tech-writer.md` |
| Research reports | A human who does not know the topic | `plugins/sdd/agents/researcher.md`, its calls in `plugins/sdd/skills/plan-task/SKILL.md`, and `.claude/skills/research/SKILL.md` |
| Code comments | A developer who has the code open | `plugins/sdd/agents/developer.md` |
| Skills and agent files | An agent that will do the task | `create-skill`, `create-agent` and `prompt-engineering` in `plugins/customaize-agent/skills/` |

An output style is a Markdown file with instructions on how Claude writes its replies. Claude Code applies it to the main conversation only. Agents that Claude starts for a subtask do not get it, so their rules go into their own files.

#### 3. How to word the rules

These points apply to every rule this task adds:

- [ ] Write each rule as a direct order: "Put the answer in the first sentence."
- [ ] Replace "if" sentences with an order, or with a table row that names the case.
- [ ] Use "do not" only to limit what the agent does. Use an order for anything the agent has to produce.
- [ ] Use normal letter case. Leave out `MUST`, `CRITICAL` and `IMPORTANT`.
- [ ] Express rules as checklists and Good/Bad examples. Keep other prose to a few lines.
- [ ] Make every example obey all the rules in the same file.

**Why orders.** One study added a single rule to 86 Python tasks: put the comment `# @tracked` in every function you change. The rule was worded in different ways. This is the share of sessions in which every changed function had the comment ([source](https://arxiv.org/html/2611.04367)):

| Model | Order: "Add the comment..." | "If you add or modify..., add..." | "Never add or modify... without..." |
|---|---|---|---|
| Sonnet 5 | 71.6% | 35.6% | 17.3% |
| Opus 5 | 78.0% | 64.2% | 70.7% |

The study tested a marker comment, not writing style.

**Why no capital letters.** Anthropic says Claude applies rules with IMPORTANT and MUST in all caps "too widely", and advises writing them as normal sentences ([source](https://claude.dev/blog/rethinking-claude-code-best-practices/)). `CONTRIBUTING.md` still recommends MUST and SHOULD tags. The new rules follow Anthropic here.

#### 4. New plugin: `respond-concisely`

Create `plugins/respond-concisely/` with `.claude-plugin/plugin.json` (version 1.0.0), `README.md` and `output-styles/respond-concisely.md`.

Two settings in the output style matter:

- `keep-coding-instructions: true` keeps the coding instructions that Claude Code otherwise drops when a custom style is active.
- `force-for-plugin: true` turns the style on whenever the plugin is enabled, so users switch it on and off with the plugin. It also overrides an output style the user chose before. The README has to say so.

Draft of `output-styles/respond-concisely.md`. The first paragraph is copied word for word from [Anthropic's Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2). Keep it unchanged.

`````markdown
---
name: Respond Concisely
description: Replies you can follow without having seen the work behind them
keep-coding-instructions: true
force-for-plugin: true
---

# Communicating clearly

Write for an intelligent but low-context reader. The person reading has not seen your tool calls, your reasoning or the files you opened, and may be switching in from other work. Messages should generally be self-contained: the reader should understand what you mean without having to dig for other context. Put the key points in the first few sentences. Practice progressive disclosure in your sentence order, and do not use undefined references and ideas in line 1 that won't make sense until the reader reaches line 12.

## Before you write

Settle three things:

1. What does the reader already know? Count only what they wrote and what you explained to them in this conversation.
2. What do they want to learn, decide or do?
3. Which facts do they need for that? Write those and leave out the rest.

## Check every reply before you send it

- [ ] The first sentence gives the answer or the result.
- [ ] Every file, tool, feature and study comes with a few words that say what it is, the first time it appears.
- [ ] Every term is a plain word, a word the reader used first, or a term explained right where it appears.
- [ ] Every label you made up during the work is replaced by a description of the thing.
- [ ] Each thing keeps one name from start to end.
- [ ] Each sentence carries one idea, in common words.
- [ ] Every fact that is left changes what the reader understands, decides or does.
- [ ] The explanations are still there. Shorten a reply by cutting side facts, not by cutting context.

## Examples

**Introduce a thing before you use it**

Bad: "Output styles don't reach subagents, so `tech-writer.md` needs its own rules."

Good: "Claude Code can load a file, called an output style, that tells Claude how to write its replies. Only the main conversation gets it. The agents that Claude starts for subtasks do not, so the documentation agent needs the rules in its own file, `tech-writer.md`."

**Report the result, not your process**

Bad: "Phase 2 passed at 3.6/5 after an opus re-dispatch. One finding was accepted under the discretion rule."

Good: "Password reset works: users get an email with a link that expires after one hour. One small problem is left: the message for an expired link does not say how to get a new one."

**Keep the explanation when you shorten**

Bad: "Race in token refresh. Fixed via mutex."

Good: "Users were logged out at random because two requests could renew the same login at the same time, and the second one failed. Now the second request waits for the first."
`````

The README of the plugin is for humans. It says what changes in the replies, with one before/after example, how to install it, and how to turn it off. It also says how the style differs from Concise, a style built into Claude Code: Concise makes replies shorter, while this one removes side facts and keeps the explanations. It also has this section for people who do not use Claude Code, or whose Claude Code does not load the style:

`````markdown
## Use it without the plugin

Give your agent this prompt:

```text
Download this file with curl:
https://raw.githubusercontent.com/NeoLabHQ/context-engineering-kit/master/plugins/respond-concisely/output-styles/respond-concisely.md

Copy its content into the AGENTS.md file in this project. Leave out the settings between the two "---" lines at the top. Copy the rest word for word, and keep everything that is already in AGENTS.md.
```

In Claude Code, use `CLAUDE.md` instead of `AGENTS.md`.
`````

The link works only after the plugin is merged to `master`.

Register the plugin in every place that lists plugins: `.claude-plugin/marketplace.json`, the `plugins` list in `justfile`, `CLAUDE.md`, `README.md`, `docs/README.md`, `docs/SUMMARY.md` and `docs/plugins/README.md`.

#### 5. Documentation rules: `tech-writer.md`

Replace the `### Writing Style` section (from line 426 up to `### Celebrating Good Documentation`) with this draft:

`````markdown
### Writing Style

**Before you write, settle four things in your notes:**

1. Reader: who opens this document, and what do they already know?
2. Moment: what are they doing when they open it?
3. Question: which one question does the document answer? Give a second question its own document.
4. Outline: which headings answer that question, in the order the reader needs them?

**Match the text to the reader:**

| Reader | Files | Write |
|---|---|---|
| Human | `README.md`, `docs/`, guides | What the thing is, when to use it, how to use it, what result to expect |
| Agent | Skills, agent files, `CLAUDE.md`, `AGENTS.md` | Orders to carry out, and the facts needed to carry them out |

**Check the document before you finish:**

- [ ] The first paragraph answers the question.
- [ ] Every section helps to answer it. Delete the others, or move them to their own document and link to it.
- [ ] The text stands alone. It does not mention the chat, the request, the task file or a source the reader has not opened.
- [ ] Every term is replaced by a plain word, or explained in a few words where it first appears.
- [ ] Every rule or feature the reader has to apply comes with an example.
- [ ] Each thing keeps one name in the whole document.
- [ ] Each sentence carries one idea, in common words, with at most three nouns in a row.
- [ ] Text that your change made outdated or repeated is deleted.

**Write docs about a skill for the person who runs it**

Bad (orders for an agent): "Read the task file. Write the acceptance criteria. Then dispatch the architect."

Good: "`/plan-task` turns a short task description into a plan: what must be true when the task is done, the design, and the steps. Run it after `/add-task`, and read the plan before you run `/implement-task`."

**Say what a thing does before you name its parts**

Bad: "The retry layer wraps the transport with jittered exponential backoff."

Good: "Failed requests are sent again, up to three times. The wait gets longer after each failure, so a server that is overloaded has time to recover."
`````

Change or delete the instructions that work against these rules:

| Line | Today | Change |
|---|---|---|
| 290-295 | A fixed six-part structure for every document | Take the structure from the outline above. Keep only the title and an opening that answers the question |
| 598 | "overall module summaries for LLM navigation" | Delete it. It puts text for a model into human docs |
| 601 | "Cover all implemented features with usage examples" | Cover the features the reader needs for the document's question |
| 1015 | "Have I covered all edge cases, error conditions, prerequisites, and related concepts" | "Does every section help to answer the document's question, and what did I cut?" |
| 1096 | "address EVERY gap" | Fix gaps by cutting side facts as well as by adding missing context |
| 1150-2151 | A near-copy of *The Elements of Style* | Delete it. It mostly covers grammar, and has no rules on the reader's knowledge or on explaining terms |

In `plugins/docs/skills/update-docs/SKILL.md`, line 159 asks for "comprehensive documentation". Replace that goal with documentation that answers the reader's question.

In `CLAUDE.md`, lines 80-85 tell agents to document skills with "tables for structured information (not prose)" and "one-line explanations". Ask instead for what a human needs: when to use the skill, what it does, an example, and what result to expect. Keep tables for lists of separate items.

#### 6. Research rules: `researcher.md` and the `research` skill

Today `researcher.md` always writes a skill, even when a human asked for the research. Change it to write one file per request, for one reader:

- **By default:** a report for humans in `.specs/research/<topic>.md`.
- **When the prompt asks for a skill:** only the skill.
- **When the prompt asks for both:** the report and the skill.

`/plan-task` asks for a skill, so its next steps keep working as they do today.

Draft of the output rules for `researcher.md`:

`````markdown
### Choose the output

| The prompt asks for | Write |
|---|---|
| Research, with no file type named | Only a report for humans: `.specs/research/<topic>.md` |
| A skill | Only a skill for agents: `.claude/skills/<skill-name>/SKILL.md` |
| A report and a skill | Both files |

### Write a skill

The reader is an agent that has to design or build something with this skill.

1. Look in `.claude/skills/` for a skill on the same topic. Update that skill, or create a new one when none fits.
2. Load the `create-skill` skill and follow it together with the instructions in this file. Take the content and the length limit from this file, and the wording and the settings at the top of the skill from `create-skill`. Skip its steps that start other agents or commit to git, because this file forbids both.
3. Without `create-skill`, follow the checklist for reports, with an agent as the reader: write orders to carry out, the facts needed for them, and examples.
4. Put everything the agent needs into the skill: the options with their trade-offs, the recommended choice, versions, patterns, known problems, code examples and sources.
5. Add a reference to the skill to the task file that the prompt names.
`````

Draft of the report rules for `researcher.md`:

`````markdown
### Report Structure

```markdown
# [The question this report answers]

[The answer in two to four sentences: what to do, and how sure you are.]

## What to do

### 1. [Recommendation, written as an order]

[An example to copy: the real prompt, rule or code]

**Why:** [what was tested, in plain words, then the result with its counts and a link]

**Limits:** [what was not tested, and where the advice does not apply]

## What made no difference

## Open questions

## Sources
```

**Check the report before you finish:**

- [ ] The title is the question that was asked, and the first paragraph answers it.
- [ ] The most useful recommendation comes first.
- [ ] Every finding supports a recommendation, or a line under "What made no difference". Delete the others.
- [ ] A reader who has not opened the sources can tell what each study tested.
- [ ] Each study keeps one name in the whole report.
- [ ] A result and the caveat that changes it stand in the same place.
- [ ] Research terms are replaced by what they mean for the reader.
- [ ] Sections with nothing to say are left out.

**Give the meaning, not the research term**

Bad: "The registered main hypothesis, which also counted correct solutions, was not established."

Good: "This is one rule tested on two tasks. Treat it as a warning, not as proof."

**Resolve a confusing source for the reader**

Bad: "Its table 12 says no for all three vendors. Its figure 4 says yes for Anthropic models (0.42 against 0.32)."

Good: "The paper contradicts itself on whether mixing models helps, so test it on your own work."
`````

Both Bad lines are real text from `.specs/resources/how-to-write-agent.md` (lines 1346 and 820).

Change the parts of `researcher.md` that assume a skill is always written:

| Lines | Today | Change |
|---|---|---|
| 3, 19, 21 | The goal is a "reusable skill" | The goal is one file that answers the question: a report by default, a skill on request |
| 43, 146-176, 263-287 | Look for existing skills before any research | Do this only when the prompt asks for a skill |
| 395-430 | Stage 6 creates or updates a skill | Write the file that `### Choose the output` names |
| 432-566 | A template for the skill file | Use it only for skills. Keep its content, because the software architect uses it to choose a design. Drop "why it's important" from the overview, and leave out sections with nothing to say |
| 570 | Self-critique "AFTER creating/updating the skill file" | After writing the output file |
| 636-670, 683, 697 | Always add a skill reference to the task file | Do this only when a skill was written |
| 705, 717-719, 740-750 | The checklist and the final message expect a skill | Name the file that was written, a report or a skill |
| 708-711 | Minimum counts, such as "At least 3 alternatives compared" | Ask for enough evidence to support each recommendation |

Change `plugins/sdd/skills/plan-task/SKILL.md`:

- [ ] Ask for the skill in the call to the researcher (lines 514-523). Draft of the prompt:

  ```text
  CLAUDE_PLUGIN_ROOT=${CLAUDE_PLUGIN_ROOT}

  Task File: <TASK_FILE>
  Task Title: <title from task file>

  Write a skill for the agents that will design and build this task.
  Keep the research itself out of your reply. Send only the summary described under "Expected Output" in your instructions.
  ```

- [ ] Change the instruction to the judge of this phase (line 634). Today it says "Evaluate comprehensiveness and reusability", which rewards longer text. Ask whether the skill holds what the agents need to design and build the task.

Leave the rest of `/plan-task` as it is. The software architect reads the skill as before.

Then update the three places that say the researcher always creates a skill: `README.md` (line 481), `plugins/sdd/README.md` (line 135) and `docs/reference/agents.md` (line 30).

For the `research` skill of this repository:

- [ ] In `.claude/skills/research/SKILL.md`, tell the writing agent to follow `### Report Structure` in `plugins/sdd/agents/researcher.md`, so the structure exists in one place.
- [ ] Keep `.claude/rules/use-examples-and-citations-in-research.md` as it is. It fixed the problem of studies cited without an explanation.

#### 7. Comment rules: `developer.md`

Add this section next to `## Mandatory Code Rules` (line 1153):

`````markdown
### Code Comments

The reader has the code open and knows the language. Write a comment to tell them something the code cannot show.

Ask for each comment: what would the reader get wrong, or have to look up, without it? Delete the comment when the answer is "nothing".

**Comment on:**

- [ ] The reason for a choice that looks wrong or unusual
- [ ] Units, limits and allowed values
- [ ] What `null`, an empty list or a special value means
- [ ] Side effects and the order in which calls have to happen
- [ ] Limits set from outside, such as a rule of an external API

**Check each comment:**

- [ ] It adds something to the names and the code below it. Try a better name first.
- [ ] It describes the code as it is now, without its history.
- [ ] It makes sense without the task file, the plan, the ticket or the review.
- [ ] It uses common words and short sentences.

**Doc comments** such as JSDoc and docstrings follow the same rules. Where the project or a linter requires one, use it for units, special values and errors.

Bad, repeats the name:

```ts
/** Calculates the total price. */
function calcTotalPrice(items: Item[]): number
```

Good, tells the reader what the name cannot:

```ts
/** Returns cents. Rounds tax per item, because the invoice shows tax on every line. */
function calcTotalPrice(items: Item[]): number
```

Bad, tells the history:

```ts
// Tried batching here, p95 went from 180ms to 240ms, reverted in step 3 of the plan.
for (const order of orders) await send(order);
```

Good, gives the reason that still holds:

```ts
// One request at a time: the payment API rejects parallel requests from one account.
for (const order of orders) await send(order);
```

Good, needs no comment:

```ts
function getUserById(id: UserId): User | undefined
```
`````

Change the instructions that work against these rules:

| Line | Today | Change |
|---|---|---|
| 306, 774, 1159, 2147 | Four short, different rules about comments | Point to `### Code Comments`, or delete them |
| 854-867 | A model comment with "Why / When to use / When not to use" for one function | Replace it with a comment that follows the new rules |
| 1158 | "You MUST write JSDoc for every class, method, and function you create or modify" | Delete it. It asks for comments that repeat the name |
| 1165 | "Justify in comments why no library was used" | Ask for this in the agent's report, not in the code |

#### 8. Rules for skills and agent files: `customaize-agent`

Add this draft to `create-skill/SKILL.md`, in place of the `**Writing Style:**` paragraph in Step 4. Add the same checklist to `create-agent/SKILL.md`, under `### System Prompt Principles`.

`````markdown
**Writing style.** The reader is an agent that has to do the task now. It does not read the skill to learn about the topic.

- [ ] Every line is an order, a fact needed to carry out an order, or an example.
- [ ] Every rule is a direct order. Special cases go into a table that names the case and the action.
- [ ] "Do not" only limits what the agent does.
- [ ] The text uses normal letter case, without MUST or CRITICAL.
- [ ] The rules that matter most have a Good/Bad example.
- [ ] Background, history and the value of the skill go into the human docs.

Bad, background for a human: "Database migrations are a critical part of every release. This skill explains the main concepts and why a rollback plan matters."

Good, orders for an agent: "Write the rollback script before the migration. Run both on a copy of the database. Report the row counts before and after."

Good, human docs for the same skill: "Use this skill before you change the database schema. It writes a script that can undo the change, tests both on a copy of the database, and shows you the row counts, so you can see whether data was lost."
`````

Change the instructions that work against this checklist:

| File | Line | Today | Change |
|---|---|---|---|
| `create-skill` | 27-34 | Skills are "onboarding guides" and a "reference guide" | Say that a skill is a set of instructions an agent carries out |
| `create-skill` | 156-157, 178-179 | The template opens with "What is this?" and ends with "Real-World Impact" | Remove both sections. Open with what the agent has to do |
| `create-skill` | 508 | Points to `persuasion-principles.md`, which does not exist | Delete the reference |
| `create-skill` | 780 | "Each start wit "You MUST ..."" | Ask for direct orders in normal letter case |
| `create-skill` | 819 | "What is the purpose of the skill, in a few sentences?" | "What does the agent have to do, and what shows that it is done?" |
| `create-agent` | 344 | A required section named "CRITICAL: Load Context" | Name it "Load Context" |
| `prompt-engineering` | 242 | "Claude is already very smart", so leave out what Claude knows | Add that this applies to text for agents only. Text for humans needs that context |
| `prompt-engineering` | 360 | Says persuasion "more than doubled compliance rates" | Remove the claim. The study measured whether a model gives in to requests it should refuse, not whether agents follow project rules |
| `prompt-engineering` | 370, 406, 518 | Recommends "YOU MUST", "Never" and "Always" | Recommend direct orders in normal letter case |

Then check every example in these three files against the new checklist, and rewrite the ones that break it.

#### 9. Final report of `/implement-task`

The report template in `plugins/sdd/skills/implement-task/SKILL.md` (from line 990) lists settings, models and scores, but never says what was built. It would work against the new output style. Add an opening section, `### What was built`, that says in plain words what the user can do now, how to try it, and what is still open. Keep the existing tables after it.

#### 10. Finish

- [ ] Bump the versions of `sdd`, `customaize-agent`, `docs` and the marketplace with the `just` commands from `CLAUDE.md`.
- [ ] Sync the docs with `just sync-plugins-to-docs`, and the generated folders with `just sync-provider-formats`.
- [ ] Add the sources used for the rules to `docs/resources/`.
- [ ] Confirm in a real session that enabling the plugin turns the style on, and disabling it turns it off.
- [ ] Run the researcher once for each case, and check which files it writes:

  | The prompt asks for | `create-skill` installed | Expected files |
  |---|---|---|
  | Research | Either | Only the report |
  | A skill | Yes | Only the skill |
  | A skill | No | Only the skill |
  | A report and a skill | Either | Both |

- [ ] Run `/plan-task` on a small task, and check that the software architect gets a skill with options and trade-offs.
- [ ] Check that replies keep their explanations with the style on. Claude also sees the name of the style, and "concisely" can push it to cut too much.
- [ ] Write one sample of each kind of text with the old and the new instructions, on the same task and model. The user compares them and decides whether the rules work.

#### 11. Not part of this task

- A reviewer agent or judge that checks readability. Designing one well is a separate, complex task.
- Hooks or scripts that check text automatically.
- Rewriting existing documents, such as `.specs/resources/how-to-write-agent.md`.
- The `write-concisely` skill, which stays available to users who want the full book.

#### 12. Sources, and how to borrow more from them

The drafts take only one or two ideas from most sources. Read each source before you finish the rules, and add every other idea that fits. The last column shows where to start, not where to stop.

| Source | Already in the drafts | Start here for more |
|---|---|---|
| [Anthropic, Fable 5.2 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2) | The opening paragraph of the output style | The second paragraph of the same text: plain words, full sentences, when to use prose and when to use bullets |
| [ASD-STE100, Issue 9](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf), a simplified English standard for aircraft manuals | One name per thing, one idea per sentence, at most three nouns in a row | "Give information gradually", one topic per paragraph |
| *The Elements of Style*, in `plugins/docs/skills/write-concisely/SKILL.md` | Nothing taken directly | Rules 9-12, 15, 16 and 18: topic sentence first, active voice, positive form, concrete words, similar ideas in similar form, related words together, the important words at the end |
| [Gopen and Swan, The Science of Scientific Writing](https://www.usenix.org/sites/default/files/gopen_and_swan_science_of_scientific_writing.pdf) | Give context before anything new | Start a sentence with what the reader already knows |
| [US plain language guidelines](https://github.com/GSA/plainlanguage.gov/tree/main/_pages/guidelines) | Start with the main answer, replace a term before you define it | Main idea before exceptions and conditions, separate texts for separate readers |
| [Pinker, Why Academics Stink at Writing](https://davidlabaree.com/2021/07/08/pinker-why-academics-stink-at-writing/) | Explain a term in a few words | Why experts forget what their readers do not know |
| [Diátaxis](https://diataxis.fr/how-to-guides/), a guide to structuring docs | Link to side material instead of including it | Four kinds of document, each with its own purpose |
| [Google technical writing course](https://developers.google.com/tech-writing/one/audience) | Write what the reader needs, minus what they know | State what the document does not cover |
| [Ousterhout, lecture notes on comments](https://web.stanford.edu/~ouster/cgi-bin/cs190-winter18/lecture.php?topic=comments) | Comment on what the code does not show | His examples of useful and useless comments |
| Google style guides for [Python](https://google.github.io/styleguide/pyguide.html) and [C++](https://google.github.io/styleguide/cppguide.html) | The reader of a comment knows the language | The sections on comments |
| [`ce-noslop`](https://github.com/EveryInc/compound-engineering-plugin/tree/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop), the writing skill of the compound engineering plugin | Nothing taken directly | "Could the sentence move to another project unchanged? Then it carries no fact about this one." Also its list of weak patterns in `references/patterns.md` |

Add an idea when all of these are true:

- [ ] It solves one of the problems in section 1.
- [ ] No rule in the same draft covers it yet.
- [ ] It fits in one checklist line or one Good/Bad example.
- [ ] It suits the reader of that kind of text.

Other good sources are welcome under the same conditions. In the final report, list each idea you added, its source, and the problem it solves.

Borrow habits from ASD-STE100, but do not name it in the rules or use its word limits. For Opus 5.5 and 5.6, Anthropic advises removing rules that apply the standard to all writing, because the text "gets stiffer and less natural" ([source](https://github.com/anthropics/skills/blob/main/skills/claude-api/shared/prompt-audit.md)).

None of these sources tested writing rules like ours on coding agents. The comparison in section 10 is the first check.

### Original messages

These are the user's messages from the brainstorm, word for word. The requirements above take priority where they differ.

#### Message 1: Request

``````text
/brainstorm Goal of task is to write a proper instruction for agent how to write text so it will be easy to read. Currently agents have common problems:
- They write documents and respond with text that not have enough context. It sounds like they assume that human already knows the answer, so it will be enough to mixup some termins and human will figure out their meaning on it's own or will check content of sources that agent have read.
- second related to first, but it more complex, agent commonly overuses terms. Terms not bad on it's own. But there definite difference between someone who uses termins in answer and understand what he saying, so his answer easy to read and with someone who answers with bunch of terms just to confuse the reader, without knowing proper answer in reality. The agents sounds like second case.
- The docs that agents write always is little bit off from target and not really answer original question, include many unrelated and narrow info, while containing information that doc is created to answer, but structure of answer that agent choose to use in order to write it is kinda strange for the case. When reading it, there always feeling that you trying to go through noise in order to find real answer. For example @.specs/resources/how-to-write-agent.md. And it sounds like agent that wrote it was trying to increase overall size of doc, instead of decreasing it.
- Last one related to previous, but still different angle. Agent when writing uses too complex sentence structure and words, when there exists possible to write it simpler, with less cognitive load.

For me hard to even formulate problems properly, so first part of the work is to properly formulate them so we can try to find solution for them.

Second part, there exits partial answers for some of these problem, for example ask agent to use ASD-STE100 or follow Elements of style book. But there two issues even with that, that need to find a solution:
1. they both too big to give agents in full form each time, so all of real word applications use some agent rewrite of them in order to inject it to new agents, and this rewrites usual not very correct, for example there rule written by agent: 
---
name: comment-brevity
description: Comments state logic only, never rationale/history/benchmarks or plan references; docstrings are verb-first and 1-2 lines max; follow ASD-STE100 principles for clear, simple English
---

Long rationale comments do not get read. Rationale, history and benchmark numbers written inline bury the code that has to be read.

## Rules

1. Write comments that explain the **logic**. Never write benchmark numbers, measurement data, failure traces, incident history, or an argument against an earlier reading of the code.

2. Keep every function/class docstring to **1-2 lines, hard limit**, opening with a third-person verb: `Performs`, `Returns`, `Calculates`, `Logs`. Open exception docstrings with `Raised when`.

3. Pin a behavioural contract or edge case with a test, not with a comment describing it — the test name and assertion are the record.

4. Never reference a plan file, task file, ticket, review finding, or any other session artifact from code or comments. They live outside the repo, get deleted, or are temporary, so the pointer is dead on arrival and the reader learns nothing. Put long-form rationale in a test name and assertion instead, or drop it once the code embodies the behaviour.

5. When a fact fits none of the above, decide its home before typing it: if it is not worth a test or a spec line, it is not worth a comment either.

6. Punctuate comment **prose** plainly. An editor renders a comment as plain text, so this markup is only noise. Replace a `;` with a full stop and start a new sentence, the way people actually speak. Replace a `--` or `—` aside with a full stop or a single `-`. Drop `**bold**` entirely.

   Fine and not prose: backticks around an identifier, code in a fenced block, `-`/`*` bullet lists, CLI flags such as `--durations=5`, and a `# --- section ---` divider.

7. Follow **ASD-STE100 (Simplified Technical English)** principles when writing comments and docstrings.

   - Use simple, familiar words. Prefer common words over complex alternatives.
   - Use short, direct sentences.
   - Prefer active voice over passive voice.
   - Use the present tense where possible.
   - Use one clear meaning for each word. Avoid ambiguous wording.
   - Avoid unnecessary words, jargon, idioms, and figures of speech.
   - Use consistent terms for the same concept.
   - Prefer positive instructions over negative ones when they are equally clear.
   - Use approved ASD-STE100 words where practical. Keep necessary programming terms, API names, and domain-specific terminology.

   Examples:

   **Bad:**
   ```python
   # Utilizes the cache to facilitate the retrieval of previously computed values.
   ```

   **Good:**
   ```python
   # Uses the cache to get stored values.
   ```

   ---

   **Bad:**
   ```python
   # The request is processed after the connection has been successfully established.
   ```

   **Good:**
   ```python
   # Processes the request after it connects.
   ```

   ---

   **Bad:**
   ```python
   # This method is responsible for the validation of the input data.
   ```

   **Good:**
   ```python
   # Validates the input data.
   ```

   ---

   **Bad:**
   ```python
   # In order to prevent duplicate records, the system performs a verification of existing entries.
   ```

   **Good:**
   ```python
   # Checks for an existing record before it creates a new one.
   ```

   ---

   **Bad:**
   ```python
   # The operation may fail in the event that the remote service is unavailable.
   ```

   **Good:**
   ```python
   # Returns an error if the remote service is not available.
   ```

   ---

   **Bad:**
   ```python
   """This method is utilized for the calculation of the total price."""
   ```

   **Good:**
   ```python
   """Calculates the total price."""
   ```

   These are ASD-STE100-inspired writing rules, not a requirement to use the full controlled vocabulary in every code comment.

## Examples

**1. Keep comments concise**

**Bad:**
```python
# Tried batching here; p95 went 180ms -> 240ms, and the old comment claiming this is O(1) is wrong.
```

**Good:**
```python
# Requests that fail on the primary endpoint. Try the backup endpoint first.
```

---

**2. Keep docstrings short**

**Bad:**
```python
"""This function will calculate the total price. It is important to understand that..."""
```

**Good:**
```python
"""Returns the total price, including tax."""
```

---

**3. Explain logic, not rationale**

**Bad:**
```python
# The value is read from the cache rather than the database, because a database read would make this operation slower.
```

**Good:**
```python
# Reads the value from the cache, not the database.
```

---

**4. Do not reference external specifications**

**Bad:**
```python
# Applies the special validation rule; see specs/validation.md §5.2.
```

**Good:**
```python
# Validates the input before processing it.
```

---

**5. Do not reference plans or tasks**

**Bad:**
```python
# Deferred per step 3 of the plan; see .claude/plans/fix-validation.md.
```

**Good:**
```python
# Waits until the queue has items to process.
```

---

**6. Do not use Markdown formatting in comments**

**Bad:**
```python
"""Returns the **total price** -- including tax; excludes shipping."""
```

**Good:**
```python
"""Returns the total price, including tax but not shipping."""
```

---

**7. Use simple, direct English (ASD-STE100)**

**Bad:**
```python
# Utilizes the cache to facilitate the retrieval of previously computed values.
```

**Good:**
```python
# Uses the cache to get stored values.
```

**Bad:**
```python
# The request is processed after the connection has been successfully established.
```

**Good:**
```python
# Processes the request after it connects.
```

**Bad:**
```python
# In order to prevent duplicate records, the system performs a verification of existing entries.
```

**Good:**
```python
# Checks for an existing record before it creates a new one.
```

**Bad:**
```python
# The operation may fail in the event that the remote service is unavailable.
```

**Good:**
```python
# Returns an error if the remote service is not available.
```

**Bad:**
```python
"""This method is utilized for the calculation of the total price."""
```

**Good:**
```python
"""Calculates the total price."""
```
It made reading comments in code much easier, but it obviously incorrect. Writing comment like: Calculate the total price is useless in reality, it easy to read but it gives nothing, usually comment should explain something or provide additional context. But this info is definitely will be visible in method if it properly named as calcTotalPrice.
2. even when agent given these rules in full form, they rarely follow them properly and fully. For example I was giving the docs writer agent the skill @plugins/docs/skills/write-concisely/SKILL.md and noticed just slight improvement, but when I summarise and picked only top rules and added to claude.md new agents just them.

---
Next problems relates to previous cases:
- first agents can and usually ignore the rules how to write, so we need find proper way to give them. Maybe writing in CLAUDE.md or some other file and injecting as `@voice.md` or something other form so agent finally understand that this is critical requirement.
- I remember that some recent Anthropic publications suggested that using the ASD can be meangfull for code comments, but not for docs. So maybe need actually  have separate writing rules per content type:
- response to user
- documentation
- code comments
---
Finally, what need to do before writing task:
- property formulate problems 
- decide from what sources can be used to borrow info: ASD, Elements of style, and I pretty sure there exits additional good sources
- understand how to borrow it properly so it can be actually useful and how they can be combined to resolve all problems 
- how to force agent to use it per each case (for example rewriting tech-writer.md with rules how to write docs properly can solve case with writing docs, updating developer.md can solve issues with code comments)
- what text structure use to write them, for example claude.md with ## voice section, or maybe put it in identity, soul.md and etc.
---
Use agents to firstly explore the @.specs/resources/ and @.specs/research/ and @plugins/docs/ to find useful information, before reading it yourself. 
For example I know that compound marketplace contain set of rules of their own based on ASD, and they probably should be in one of the researches
``````

#### Message 2: Correction after the research

``````text
> file grew by 29% about 85 minutes after we added our own rule that every cited study needs its setup, an example, counts and limits
Grow in itself not an issue, until it helps. In case of this rule, it helped with specific problem of missing examples. The rest of the text is actually the problem.
> CLAUDE. md is always loaded and also reaches custom subagents, which may be why your short version worked better
I haven't said it was better, I said it shorter version was worthless
``````

#### Message 3: Answer on the problem list

``````text
List mostly matches what I meant, but I think one more point missing, that relates to the rest:
Agent need keep in mind for whom he write the text, what background/understanding writer have. For example I noticed that agent usually write skills content for the human reader, with expectations that he will read it to know before using. While docs based on this skills, that meant for human, he writes like it info for agent that will follow this skill.
---
> Write for an intelligent but low-context reader. The person reading has not seen your tool calls, your reasoning or the files you opened [...] do not use undefined references and ideas in line 1 that won't make sense until the reader reaches line 12.

I'm also like this, let's reuse exactly in our version.
---
> output style, which is a file that sets how Claude writes, doesn't reach ordinary subagents.

First time hear about this file. You also making same mistakes of not giving enough context. If it only applies for Claude main agent maybe we can use it for rules for writing response?
---
Does sub-agents receive content of claude.md docs says it true, but my real tests showed that they don't
``````

#### Message 4: Choice of the approach

``````text
Fresh reader is essentially a judge from this repo, or Critic from Generator/Critic model. Designing it correctly very complex task, that mainly depends on set of rules that it will use. Let's skip this from task, and focus on rules itself.
---
Let's use as base option 1, but also add there updates for research agent. They probably should have similar set of rules like in tech-writer case, but more specific document structure adjusted for researches reports. 
Also, because we create new output-style let's create new plugin, so people can enable/disable it separately. Also let's include in docs for this plugin instruction what to do for not Claude code users or if Claude code have bug with loading it:
Give agent following prompt: "Load following file: gitHub.com/context-engineering-kit/plugins/... And copy it's content to agent.md file"

---

Let's include in task to use stronger wording instead of "if" cases, as it suggested in researches.
Also, use checklists or good/bad examples as main ways to describe rules
``````

#### Message 5: Skill-writing fixes and sources

``````text
I remember you said that there need some corrections for skill writing skill, does it included in task?
Also, you noted 4 sources in addition to 2 sources that I mentioned? How much of them included in task?
Also, please ask agent not stop on borrowing only parts that mentioned in task from sources, if there additional good ideas that fits, please use them
``````

#### Message 6: Plugin name and researcher output

``````text
- let's name new plugin: respond-conciesly
- let's in scope of the task update the researcher to write only .specs/research/*.md file for humans. The skill he can write only if it asked in scope of the prompt, and in this case he must load create-skill skill if it available and follow it in addition to base instructions, if not available then follow same rules as for human, but expect that reader is agent. (So also update plan-task skill to ask agent to write skill in scope of the agent call)
The rest of decisions is good
``````

#### Message 7: One output file for the researcher

``````text
1. No, plan-task should ask about skill, and researcher should write only skill. By default researcher should produce single file: report or skill, until he asked explicitly to write both.
2. No, all info stays in skill, so architect will read it as before
3. Agree
``````

## Description

// Will be filled in future stages by business analyst
