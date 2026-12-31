---
name: research
description: research the web for information on a given topic
---

# Research

## Goal

Extensivly research resources, best practises, and examples on given topic and write a report or multiple reports in .specs/research/*.md.

## Process

1. Decide on whether topic should be split into multiple sub-topics, for multiple agents to research. It can be caused by complexity of the topic, or size of information that cannot be split into multiple files. 
    - If you not sure, launch agent to make prelaminary overview of the topic and give proper info
2. Load skill for loop structure to follow for research process.
    - if it a single reserch: load and perform /do-and-judge loop
    - if it multiple sub-topics: load and perform /do-in-steps loops
    - for each loop use general purpose agent as implementer with adequate capabilities to perform the task

## Requirements

### Usefulness filter: Focus on useful and unexpected practices

Ask agent to focus on useful and unexpected practices rather than general recommendations. Anything a competent engineer would guess without opening the research report is useless.

#### Example

Bad:
For example if recommendation gives general advice "Keep content clean and readable" it is useless. 

Good:
But if it writes: "Follow these rules list from ASD-STE100 and Elements of style book when responding, writing comments and documentation:..." This is useful.

#### Additional useful cases examples:

- if research topic how to write some type of documents, then usefull suggested documents structure examples, for example: "Identity,Role,Goal,Limitations"
- if research topic on how agent can perform some task, usefull if there approaches or recommendations for agent to how to perform orchestration, when to launch sub-agents, when to use Generator/Critic approach, when split work on multiple parallel agents, when to use loops and evaluation approaches and etc.

### Open scope: Do not stop on predefined categories

Do not stop on searching only on categories and sub-topics that user or this skill mentioned, there can exists many more useful categories that wasn't noticed or not mentioned, and may depend on context of the topic. For example: skill triggering, state between sessions, token budgets, stop conditions, and etc. Provide to agent aditional categories that may be useful for the research, and ask him to find more useful categories and sub-topics.

### Grounding: Keep research report highly grounded

Researcher agent must keep research report highly grounded, add links to all useful projects,blogs,papers that he found. Include examples from them in order to make concepts and ideas easier to apply. Avoid including any marketing slop or general stuff or base recommendations or examples on it.
Every claim needs a link to exact lines and key prompts are quoted verbatim. Each agent should check its links and quotes with a script before finishing the research.

### Prefer high quality sources

Agent should focus and prefer high quality research papers, books, articles, blogs, and science websites rather than general social media posts and articles, but he shouldn't ingore them if they are highly relevant and useful.

### Agent should follow rules for research

Agent should follow rules that applied to .specs/research/* files. For example: @.claude/rules/use-examples-and-citations-in-research.md

### Report structure

Tell the writing agent to read the section `### Report Structure` in `plugins/sdd/agents/researcher.md` before it writes. Tell it to follow the template and every rule in that section: the checklists, the paragraphs, the tables and the examples under all of its headings. Tell it to skip the rest of that file. Where the section asks for a scratchpad, the agent uses a file in `.specs/scratchpad/`. Give each report one question to answer.

Give the judge of the report the same section as its standard, and ask it to check the report against every rule there.

Tell the agent where the content that this skill asks for goes:

| Content | Place in the report |
|---|---|
| Candidates for this kit, compared with what the plugins already do | `## What to do`, as recommendations |
| Trade-offs and weak spots | `**Limits:**` of the recommendation they belong to |
| Workflows, prompts, folder structures and useful concepts | `## What to do`. Write a recommendation for each one that helps to answer the question. Say when to use it, and put its full text there as the example |
| Links to projects, blogs and papers | Next to the claim they support, and in `## Sources` |
| Conclusions of the agent itself | Next to the evidence they come from, labelled as the agent's own conclusion |

### Adoption

Each report covers trade-offs, weak spots and concrete candidates for this kit, compared with what your plugins already do, if it applicable.

### Workflows/Prompts/Structures examples

Look in the sources for workflows, agent prompts, folder or specs structures, and other useful or interesting concepts. Copy each one that helps to answer the question into the report in full, so the reader can use it without opening the source. Leave the others out.

### Avoid marketing slop

Avoid including any marketing slop or general stuff or base recommendations or examples on it.

### Avoid adding opinions to research

Agent personal or someone else personal option should be avoided in reports, except when it can provide usefull concept or idea that unfortunatly lacks enough evidences/research papers.

### Easy to read

Keep report easy to read and understand, use simple language, avoid using too much terms, and provide enough context. Agent should remember that he writing it for someone who doesn't know about the topic, and should be able to understand and what more importantly start applying it from the first read without reading sources.