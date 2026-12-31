# prompt-engineering

Advanced prompt engineering techniques including Anthropic's official best practices and persuasion principles.

**Includes:**

- **Few-Shot Learning** - Teach by showing examples
- **Chain-of-Thought** - Step-by-step reasoning, for models without built-in thinking. Current Claude models think without being asked
- **Prompt Optimization** - Systematic improvement through testing
- **Template Systems** - Reusable prompt structures
- **System Prompt Design** - Global behavior and constraints
- **Wording and testing** - How to word an order, remove outdated or contradicting orders, brief a sub-agent and test a prompt

**Persuasion Principles (from [a study of persuading AI models](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5357179)):**

Use a principle to choose what a rule says. Word the rule itself as a direct order in normal letter case.

| Principle | Use For | Example |
|-----------|---------|---------|
| **Authority** | Discipline enforcement | "Write the test before the code" |
| **Commitment** | Accountability | "Announce skill usage", "Choose A, B, or C" |
| **Scarcity** | Preventing procrastination | "Request a code review before you start the next task" |
| **Social Proof** | Establishing norms | "Track every checklist, because steps without a todo get skipped" |
| **Unity** | Collaboration | "our codebase", "we both want quality" |

**Key Concepts:**

- **Context Window Management** - The window is a shared resource; be concise
- **Degrees of Freedom** - Match specificity to task fragility
- **Progressive Disclosure** - Start simple, add complexity when needed
