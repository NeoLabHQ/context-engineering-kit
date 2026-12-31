# Related Projects

Context Engineering Kit builds upon and integrates the best ideas from multiple open-source projects and community initiatives. This page documents the projects that inspired CEK and provides context for where specific techniques and patterns originated.
Rather than starting from scratch, CEK curates and enhances proven plugins, patterns, and techniques from across the Claude Code ecosystem.

## Source Projects

CEK builds upon and integrates ideas from these open-source projects:

- **[anthropics/claude-code](https://github.com/anthropics/claude-code/tree/main/plugins)** - Official plugin examples and templates from Anthropic, providing baseline plugin architecture and patterns
- **[eyaltoledano/claude-task-master](https://github.com/eyaltoledano/claude-task-master)** - Task management system with structured workflows and progress tracking
- **[wshobson/agents](https://github.com/wshobson/agents)** - Multi-agent orchestration framework for coordinating specialized agents
- **[anthropics/skills](https://github.com/anthropics/skills)** - Official collection of example skills demonstrating Claude's capabilities, by Anthropic. Its [model migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md) gave rules for replies, reports, documentation, code comments and the final report of `/implement-task`, on readers who did not see the work. Its [prompt audit file](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md) gave rules for skills, agent files and prompts. Both are under Apache 2.0, Copyright 2026 Anthropic, PBC, and the kit changed the text ([license text](./third-party-notices.md)).
- **[ruvnet/claude-flow](https://github.com/ruvnet/claude-flow)** - Workflow orchestration system with visual design and state management
- **[obra/superpowers](https://github.com/obra/superpowers)** - Collection of productivity-enhancing plugins and commands, by Jesse Vincent. Its [`writing-skills` skill](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/writing-skills/SKILL.md), quoted in the report [how-to-write-agent.md](https://github.com/NeoLabHQ/context-engineering-kit/blob/2487d2f/.specs/resources/how-to-write-agent.md), gave the rule that the form of an instruction depends on how the agent fails. MIT, Copyright (c) 2025 Jesse Vincent ([license text](./third-party-notices.md)).
- **[ComposioHQ/awesome-claude-skills](https://github.com/ComposioHQ/awesome-claude-skills)** - Curated list of community Claude skills and resources
- **[steveyegge/beads](https://github.com/steveyegge/beads)** - Modular system for composing AI capabilities into workflows
- **[obra/the-elements-of-style](https://github.com/obra/the-elements-of-style)** - William Strunk Jr.'s *The Elements of Style* (edition of 1920, public domain in the USA) in markdown format for AI agents. The `write-concisely` skill holds this text.
- **[EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin)** - Plugin with skills for planning, review and writing, by Every. MIT, Copyright (c) 2025 Every ([license text](./third-party-notices.md)). The kit took these parts:
  - [`ce-noslop`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/SKILL.md), with its [patterns](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/references/patterns.md) and [terminology](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-noslop/references/terminology.md), gave tests and patterns of weak writing for replies, documentation and research reports.
  - [`wtf`](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/wtf/SKILL.md) shows how to explain a message that the reader did not follow.
  - [Review findings](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-doc-review/references/rendering-floor.md) gave the rule to describe a problem by its consequence.
  - [Questions to the user](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/docs/solutions/skill-design/confirmations-filter-by-salience-not-length-caps.md) gave the rule to describe a decision by its effect.
  - [Pull request text](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-commit-push-pr/references/pr-description-writing.md) gave the rule to leave out what the reader can work out from the change.
  - [Comment reviewer](https://github.com/EveryInc/compound-engineering-plugin/blob/58772c33a194cf357392147c3718b82d54e2f812/skills/ce-simplify-code/references/personas/comment-reviewer.md) says which code comments to keep and which to delete.
- **[mattpocock/skills](https://github.com/mattpocock/skills)** - Skills by Matt Pocock. MIT, Copyright (c) 2026 Matt Pocock ([license text](./third-party-notices.md)). The kit took these parts:
  - [`wait-what`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/wait-what/SKILL.md) gave the rule to use the words that the project already uses.
  - [`writing-beats`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/in-progress/writing-beats/SKILL.md) gave the rules to start from what the reader knows and to limit the new ideas in each part.
  - [`writing-for-agents`](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/productivity/writing-for-agents/SKILL.md) gave the rules to give orders in place of bans and to delete sentences that do not change what the agent does.
  - [Glossary format](https://github.com/mattpocock/skills/blob/688f28b1fffc493a91d0d92f4a41ec1a8a853194/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md) shows how to define a term and which other words to avoid.
- **[google/elephant-goldfish-model](https://github.com/google/elephant-goldfish-model)** - By Google. Its [style](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/style.md) and [comprehension](https://github.com/google/elephant-goldfish-model/blob/b60338cdfbccfd2783ada25473513f3b2a20ac5f/agents/comprehension.md) instructions gave rules on hedges and on parts that do not connect, for documentation and reports. Apache 2.0, and the kit changed the text ([license text](./third-party-notices.md)).
- **[openai/openai-agents-python](https://github.com/openai/openai-agents-python)** - The OpenAI Agents SDK, by OpenAI. Its [`PLANS.md`](https://github.com/openai/openai-agents-python/blob/fa042d96fbb2aac9211b34fe4e1d1c3f4d92ad2f/PLANS.md) gave rules for a document whose reader knows nothing about the project, for documentation and skills. MIT, Copyright (c) 2025 OpenAI ([license text](./third-party-notices.md)).
- **[MoonshotAI/kimi-code](https://github.com/MoonshotAI/kimi-code)** - Coding agent by Moonshot AI. Its [pull request 3894](https://github.com/MoonshotAI/kimi-code/pull/3894), quoted in the report [how-to-write-system-prompts.md](https://github.com/NeoLabHQ/context-engineering-kit/blob/2487d2f/.specs/resources/how-to-write-system-prompts.md), gave the test for a rule: "when the model quotes it at an ambiguous decision point, is its advice always right?" MIT, Copyright (c) 2026 Moonshot AI ([license text](./third-party-notices.md)).
- **[vercel/next.js](https://github.com/vercel/next.js)** - The Next.js framework, by Vercel. Its [`AGENTS.md`](https://github.com/vercel/next.js/blob/62e3d9fc4b2b63ce95bf668ff60f5ddd8d3a2092/AGENTS.md), quoted in the report [how-to-write-agent.md](https://github.com/NeoLabHQ/context-engineering-kit/blob/2487d2f/.specs/resources/how-to-write-agent.md), gave one example sentence: "There is no `--no-turbopack` flag." That sentence went to skills, agent files and the rules for writing skills of the `researcher` agent. MIT, Copyright (c) 2025 Vercel, Inc. ([license text](./third-party-notices.md)).
- **[Cursor, "Towards self-driving codebases"](https://cursor.com/blog/self-driving-codebases)** - An article by Wilson Lin of Cursor, quoted in the report [how-to-write-agent.md](https://github.com/NeoLabHQ/context-engineering-kit/blob/2487d2f/.specs/resources/how-to-write-agent.md). It gave the example "Generate 20-100 tasks" to the rule on numbers in orders, for skills, agent files and prompts. The article states no license, and Cursor's prompts are proprietary, so the kit uses only this short quote.

---

## Context Engineering & Agent Evaluation

CEK's context engineering and agent evaluation skills integrate research from:

- **[muratcankoylan/Agent-Skills-for-Context-Engineering](https://github.com/muratcankoylan/Agent-Skills-for-Context-Engineering)** - Comprehensive skills for context engineering fundamentals, multi-agent architectures, and agent evaluation frameworks. Source for `context-engineering`, `agent-evaluation`, and `multi-agent-patterns` skills.

---

## First Principles Framework

CEK's FPF plugin implements structured reasoning methodology from:

- **[m0n0x41d/quint-code](https://github.com/m0n0x41d/quint-code)** - CLI tool implementing the First Principles Framework (FPF) for AI-assisted development with structured reasoning, hypothesis generation, and auditable decisions. Source for the `fpf` plugin's ADI cycle workflow and utility commands.
- **[ailev/FPF](https://github.com/ailev/FPF)** - Original First Principles Framework methodology by Anatoly Levenchuk, providing the theoretical foundation for structured reasoning and trust calculus.

The FPF plugin adapts the quint-code approach into a workflow-based architecture:

- **Workflow command** (`/propose-hypotheses`) - Orchestrates the complete ADI cycle using sub-agents
- **Utility commands** (`/status`, `/query`, `/decay`, `/actualize`, `/reset`) - Manage knowledge base state and maintenance

---

## Spec-Driven Development Projects

CEK's Spec-Driven Development (SDD) plugin integrates best practices from these established frameworks:

- **[github/spec-kit](https://github.com/github/spec-kit)** - GitHub's internal Spec-Driven Development methodology and tools
- **[Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec)** - Open-source specification framework for AI-assisted development with detailed templates
- **[bmad-code-org/BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD)** - Behavioral Model-Assisted Development methodology focusing on behavior-driven specifications

---

## How CEK Integrates These Projects

Context Engineering Kit collects these techniques and splits them into separate plugins, with additional features and improvements.

### Token Optimization

Every prompt is optimized to:

- Minimize context pollution
- Load only when needed
- Use commands over always-on skills
- Share common patterns efficiently

### Quality Gates

Enhanced with systematic review:

- Multi-agent code review
- Reflexion loops
- Verification steps
- Continuous improvement

### Modular Architecture

Organized for maximum flexibility:

- Install only needed plugins
- No overlap or redundancy
- Clear dependencies
- Independent operation

## Using These Projects with CEK

### Complementary Use

These projects can work alongside CEK:

- **Use official plugins** for features not in CEK
- **Use Task Master** if you need more detailed task tracking
- **Use Claude Flow** for visual workflow design
- **Use OpenSpec** for more detailed specification templates
