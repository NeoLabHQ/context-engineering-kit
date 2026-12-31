---
title: Expand the writing rules with rules, examples and prose from their sources
depends_on: .specs/tasks/done/add-clear-writing-rules.feature.md
---

## Initial User Prompt

### Requirements

The previous task, `add-clear-writing-rules`, gave the agents of this kit writing rules for replies, documentation, research reports, code comments and skills. The rules are too short. The task named good sources, but most of their ideas were left out.

This task adds what is missing. Read every source in section 3, find the parts that help, and put them into the files in section 2 as rules, examples and prose. Build on the text that is already there.

#### 1. Problems the rules have to solve

Section 3 refers to these numbers.

1. **Wrong reader.** The writer does not decide who will read the text, what they know, and what they will do with it.
2. **Missing context.** The text relies on something only the writer has seen.
3. **Terms replace the explanation.** An idea is named, but not explained.
4. **The text holds what the writer found, not what was asked.** Side facts stay in.
5. **The order does not follow the reader's question.** The reader has to search for the answer.
6. **Sentences are harder than the idea.**
7. **Easy to read, but says nothing new.**

#### 2. Files to update

| File | Kind of text | Reader |
|---|---|---|
| `plugins/respond-concisely/output-styles/respond-concisely.md` | Replies | The user, who has not seen the work |
| `plugins/sdd/agents/tech-writer.md`, section `### Writing Style` | Documentation | A human who uses or maintains the project |
| `plugins/sdd/agents/researcher.md`, sections `### Report Structure` and `### Write a skill` | Research reports, and skills on request | A human who does not know the topic. For a skill, an agent |
| `plugins/sdd/agents/developer.md`, section `### Code Comments` | Code comments | A developer who has the code open |
| `plugins/customaize-agent/skills/create-skill/SKILL.md`, `**Writing style.**` in Step 4 | Skills | An agent that has to do the task |
| `plugins/customaize-agent/skills/create-agent/SKILL.md`, section `### System Prompt Principles` | Agent files | An agent that has to do the task |
| `plugins/customaize-agent/skills/prompt-engineering/SKILL.md` | Prompts | An agent that has to do the task |

The previous task also changed the files below. Update them where the new rules affect them:

- `plugins/sdd/skills/implement-task/SKILL.md`: the final report, which the user reads
- `plugins/sdd/skills/plan-task/SKILL.md`: the call to the researcher and the instruction to its judge
- `plugins/docs/skills/update-docs/SKILL.md`: the goals given to the documentation agents
- `.claude/skills/research/SKILL.md`: what the writing agent has to follow
- `CLAUDE.md`: the Skill Documentation Pattern
- The README files and the pages in `docs/` that describe any file above

The folders `agents/`, `skills/` and `antigravity/` are generated. Update them with `just sync-provider-formats`.

#### 3. Sources, and what each one has to cover

Every case in these tables has to end up in at least one of the files named beside it. The cases are the minimum. Take other useful parts of the same source too.

**General writing**

| Source | Cases to cover | Problems | Files |
|---|---|---|---|
| *The Elements of Style*, full text in `plugins/docs/skills/write-concisely/SKILL.md` | One topic in each paragraph, with its main sentence first. Active voice. Positive statements. Concrete words. Needless words. Similar ideas in similar form. Related words together. Important words at the end. Commonly misused words | 5, 6, 7 | Replies, documentation, reports |
| [ASD-STE100, Issue 9](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf), a simplified English standard for aircraft manuals | One name for each thing and one meaning for each word. Long groups of nouns. Simple verb forms. Words that must not be left out of a sentence. Connecting words. One instruction in each sentence. Information given gradually. Conditions and warnings before the step. Lists. The preferred limits in section 5 | 3, 5, 6 | All |
| [US plain language guidelines](https://github.com/GSA/plainlanguage.gov/tree/main/_pages/guidelines), all pages in the folder | Writing for one known reader. Main point first, background last. Main idea before exceptions. Verbs hidden in nouns. Jargon, abbreviations and definitions. Simple words in place of complex ones, with the word pairs described in section 5. Word order. Useful headings. Lists, tables and examples. Few references to other places | 1, 2, 3, 5, 6 | Replies, documentation, reports |
| [Gopen and Swan, The Science of Scientific Writing](https://www.usenix.org/sites/default/files/gopen_and_swan_science_of_scientific_writing.pdf) | Context before anything new. Known information at the start of a sentence and new information at its end. Subject close to its verb. The action in the verb. A clear link from each sentence to the next | 2, 5, 6 | Replies, documentation, reports |
| [Pinker, Why Academics Stink at Writing](https://davidlabaree.com/2021/07/08/pinker-why-academics-stink-at-writing/) | Why writers forget what readers do not know. Technical terms, abbreviations and private shorthand. Examples for abstract ideas. Text about the text. Too many hedges. Abstract nouns in place of actions | 2, 3, 6, 7 | Replies, documentation, reports |

**Text written by AI agents**

| Source | Cases to cover | Problems | Files |
|---|---|---|---|
| Anthropic's guides for [Fable 5.2](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2), [Fable 5](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5) and [Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6), and its [migration guide](https://github.com/anthropics/skills/blob/main/skills/claude-api/shared/model-migration.md) | A reader who did not see the work. The final report after long work. Labels and shorthand from the work. Names of files and other identifiers. Short through selection, not through compression. Prose or lists. Updates during the work | 1, 2, 3, 4, 6 | Replies, documentation, reports, the final report of `implement-task` |
| `ce-noslop`, the writing skill of the compound engineering plugin: [the skill](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/SKILL.md), [its patterns](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/references/patterns.md) and [its terminology file](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/references/terminology.md) | All tests in the skill and all groups of patterns: content, language, structure, formatting, chat phrases and plain speech | 2, 3, 4, 5, 6, 7 | Replies, documentation, reports |
| [`wtf`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/wtf/SKILL.md), a skill of the same plugin that explains a confusing message | How to explain something to a smart reader who was not there: what comes first, what to leave out, when to use a table or a diagram, and which caveats have to stay | 2, 3, 4, 5 | Replies |
| Three more files of the same plugin: [review findings](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md), [questions to the user](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md) and [pull request text](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-commit-push-pr/references/pr-description-writing.md) | A problem described by its consequence. A decision described by its effect on the user. Text the reader could work out from the change itself | 2, 3, 4 | Replies, the final report of `implement-task` |
| [`wait-what`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/wait-what/SKILL.md) and [`writing-beats`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-beats/SKILL.md), two skills by Matt Pocock | What the reader already knows, and which new ideas each part may add. Words the project already uses | 1, 2, 3 | Replies, documentation, reports |
| [Style](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/style.md) and [comprehension](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/comprehension.md) instructions of Google's elephant-goldfish model | What to do with a hedge. A text whose terms are all defined but whose parts do not connect. Take only the writing advice and leave out the separate reviewer agent | 2, 3, 6 | Documentation, reports |

**Documentation and reports**

| Source | Cases to cover | Problems | Files |
|---|---|---|---|
| Diátaxis, a guide to structuring docs: [how-to guides](https://diataxis.fr/how-to-guides/), [tutorials](https://diataxis.fr/tutorials/), [reference](https://diataxis.fr/reference/), [explanation](https://diataxis.fr/explanation/) and [how to choose between them](https://diataxis.fr/compass/) | The purpose of each kind of document, how each one is written, and what does not belong in it | 1, 4, 5 | Documentation |
| Google's technical writing course, all units of [part one](https://developers.google.com/tech-writing/one) | What the reader needs and already knows. Scope of a document, and what it leaves out. New terms and unclear pronouns. Active voice. Clear and short sentences. Lists, tables and paragraphs | 1, 2, 3, 4, 5, 6 | Documentation, reports |
| [Google developer documentation style guide](https://developers.google.com/style) | Docs that stay true over time. Steps, headings, links and examples | 2, 5, 6 | Documentation |
| [Nielsen Norman Group, How Users Read on the Web](https://www.nngroup.com/articles/how-users-read-on-the-web/) | Readers who scan the page | 5 | Documentation, reports |
| [`PLANS.md`](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/PLANS.md) of the OpenAI Agents SDK | A document for a reader who knows nothing about the project | 1, 2, 3 | Documentation, skills |

**Code comments**

| Source | Cases to cover | Problems | Files |
|---|---|---|---|
| [Ousterhout, lecture notes on comments](https://web.stanford.edu/~ouster/cgi-bin/cs190-winter18/lecture.php?topic=comments) | Comments that repeat the code, and comments that miss what is not obvious. Precise details and the general idea. What a caller needs, kept apart from how the code works inside. Where a comment belongs | 2, 7 | Code comments |
| Google style guides for [Python](https://google.github.io/styleguide/pyguide.html) and [C++](https://google.github.io/styleguide/cppguide.html), sections on comments | Comments for files, classes, functions, variables and tricky code. Good and bad examples. What the reader of the code already knows | 1, 2, 7 | Code comments |
| [Linux kernel coding style](https://docs.kernel.org/process/coding-style.html), section on commenting | What a function does against how it does it. Too many comments | 4, 7 | Code comments |
| [Comment reviewer](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md) of the compound engineering plugin | Which comments to keep and which to delete | 4, 7 | Code comments |

**Text for agents**

| Source | Cases to cover | Problems | Files |
|---|---|---|---|
| [`writing-for-agents`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md), a skill by Matt Pocock | Orders in place of bans. Sentences that do not change what the agent does | 1, 4, 7 | Skills, agent files, prompts |
| [Glossary format](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md) by the same author | How to define a term, and which other words for it to avoid | 3 | Skills, documentation |
| [Anthropic's prompt audit](https://github.com/anthropics/skills/blob/main/skills/claude-api/shared/prompt-audit.md) | Outdated, vague, contradicting and too strong instructions | 1, 4, 6 | Skills, agent files, prompts |
| `.specs/resources/how-to-write-agent.md` and `.specs/resources/how-to-write-system-prompts.md` | How to word a rule so that an agent follows it | 1, 6 | Skills, agent files, prompts |

Other good sources are welcome. Add them in the same way.

#### 4. How to borrow

- [ ] Read each source itself, from start to end or the whole section named above. The notes in `.specs/research/` and the lists of the previous task are not a replacement.
- [ ] Copy the exact text of the source wherever it makes sense for the reader of that file. This includes its rules, its good and bad examples and its explanations.
- [ ] Change the text only where the original does not work: it speaks to another kind of writer, needs context the agent does not have, or contradicts a decision of this task. Change as little as possible.
- [ ] Keep the wording of the source where it differs from the wording rules of the previous task, such as "if" sentences or "never". Use direct orders for text you write yourself.
- [ ] Bring the example along with its rule. Add a Good/Bad example where the source has none and the rule is hard to picture.
- [ ] Use prose where a rule needs an explanation. A checklist line does not have to hold everything.
- [ ] Check the license of each source before you copy long passages. Where it does not allow that, use short quotes and write the rest in your own words. Credit every source in `docs/resources/`.

**Choose generously.** The previous task rejected most ideas because each one had to fit in one line, overlap with no other rule, and pass a test of importance. These conditions no longer apply. Go through the rejected ideas again, in the tables near the end of `.specs/scratchpad/add-clear-writing-rules-source-ideas.md`, and add the ones that help.

Leave a part out only for one of these reasons:

- It is not about writing.
- It does not suit the reader of any file in section 2.
- It contradicts a rule that stays. Name that rule.
- The same rule is already there in equally clear words. Keep the better version, and prefer the text of the source.

Length alone is not a reason to leave a part out.

#### 5. How to fit the new text in

- [ ] Keep the rules that are there. Replace one only with a better version of the same rule.
- [ ] Group the rules under headings, such as what to say, in which order, how to explain, how to word sentences, and how to format. One long list is hard to follow.
- [ ] Give each file the rules for its own reader. Rules that explain more context fit text for humans, and can be wrong for skills.
- [ ] Keep the first paragraph of the output style word for word. The user chose it.
- [ ] The second paragraph of the same Anthropic text may now be copied too, including its mention of ASD-STE100. The previous task did not allow that name.
- [ ] Add the preferred limits and the preferred words below. Both are required parts of this task.
- [ ] Check every example in a file against the new rules of that file.

**Preferred limits.** Add these limits from ASD-STE100 to the rules for every kind of text in section 2. Code comments need only the limits on sentences and nouns, and the limit for comments below the table.

| What | Preferred maximum |
|---|---|
| Sentence in an instruction | 20 words |
| Sentence in a description | 25 words |
| Paragraph | 6 sentences |
| Nouns in a row | 3 |

Add this limit to `### Code Comments` in `plugins/sdd/agents/developer.md`. It is our own rule, not a rule from ASD-STE100:

```markdown
Keep a comment or docstring to 1-2 lines. Use more only when the reader needs each extra fact, such as units, special values, errors or the order of calls.
```

Word all these limits as preferred, not as hard limits: a longer sentence is fine when splitting it would hide how its ideas connect. Anthropic's Fable 5.2 guide warns that a hard limit "can make its prose choppy". Add an example for each risk, such as these two:

```markdown
**Split a sentence that is too long**

Bad: "Prior to the commencement of the import, the script performs a validation of every row and, in the event that a row is not valid, terminates the process and writes the row number to the log."

Good: "The script checks every row before the import starts. If a row is not valid, the script stops and writes the row number to the log."

**Keep connected ideas together**

Bad: "The cache was full. The server could not save prices. The shop showed old prices."

Good: "The shop showed old prices because the cache was full and the server could not save the new ones."
```

**Preferred words.** Add a table of word pairs from the [US plain language word list](https://github.com/GSA/plainlanguage.gov/blob/main/_pages/guidelines/words/use-simple-words-phrases.md) to the rules for replies, documentation, research reports and code comments. The list has 237 pairs, such as "utilize" and "use", or "prior to" and "before". It is free to copy.

- [ ] Go through the whole list, and copy every pair that fits text about software in its exact words.
- [ ] Leave out a pair that suits only government letters, or whose complex word has an exact meaning in software. List these pairs in the report from section 6.
- [ ] Present the table as preferred words. A technical term stays when the simple word would change the meaning.
- [ ] Add a Good/Bad example that uses several pairs from the table.

Leave out the approved word list of ASD-STE100. Copying it needs written permission from its owner, and it is made for aircraft manuals: it replaces "delete" with "erase".

#### 6. Finish

- [ ] Write a report in `.specs/reports/` with one table for each source. List every case from section 3, the file and heading where it went, and whether the text is exact or changed. For a changed text, say why.
- [ ] In the same report, list the parts you left out, each with its reason from section 4.
- [ ] Update the plugin READMEs, sync the docs with `just sync-plugins-to-docs`, and sync the generated folders with `just sync-provider-formats`.
- [ ] Bump the versions of the changed plugins and the marketplace with the `just` commands from `CLAUDE.md`.
- [ ] Write one sample of each kind of text with the rules before and after this task, on the same prompt and model. The user compares them and decides.

#### 7. Not part of this task

- A reviewer agent or judge that checks readability
- Hooks or scripts that check text automatically
- Rewriting existing documents by the new rules

### Original messages

``````text
I have commited all files as it was. Write new task to work on top of what already done. 
Write there all sources that should be included and write which cases/problems from this sources should be covered by borrowing ideas/rules from them. Agent that should update all files that was updated by previus task, by including additional rules/examples/prose from them. Ask them to use exact sources text instead of rewrites where it possible and meangfull.
``````

``````text
No, it not your work to quote sources. It is requirement in task to explore sources, find usefull parts and include them in final texts/skils!!
``````

``````text
how big approved word list and word limits from ASD-STE100, can they be just added as "prefered" word list and limit and on top of it added bad/good example that uses it
``````

``````text
let's include in task prefered limnits and US plain language pairs as requirements. 
Do you want me to make this change in expand-writing-rules-from-sources.feature.md? - yes, update
``````

``````text
one more question, what limit for code comment applied previus task?
``````

``````text
yes, add
``````

The last message approves the limit of 1-2 lines for code comments in section 5.

## Description

// Will be filled in future stages by business analyst
