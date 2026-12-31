# /create-agent - Agent Creation Guide

Comprehensive guide for creating Claude Code agents with proper structure, triggering conditions, system prompts, and validation. Combines official Anthropic best practices with proven patterns.

- Purpose - Create autonomous agents that handle complex, multi-step tasks independently
- Output - Complete agent file with frontmatter and system prompt, and scenarios to test when the agent triggers

```bash
/create-agent [agent-name] [optional description]
```

## Arguments

Optional agent name (kebab-case) and description of the agent's purpose.

## Usage Examples

```bash
# Create a code review agent
> /create-agent code-reviewer "Review code for quality and security"

# Create a test generation agent
> /create-agent test-generator

# Start interactive agent creation
> /create-agent
```

## How It Works

1. **Gather Requirements**: Collects agent specifications
   - Agent name (kebab-case, 3-50 characters)
   - Purpose and core responsibilities
   - Triggering conditions (when Claude should use this agent)
   - Required tools (principle of least privilege)
   - Model requirements (inherit/sonnet/opus/haiku)

2. **Design Triggering**: Writes the description field
   - One sentence that starts with "Use this agent when..." and names the triggering conditions
   - No `<example>` blocks, because Claude loads the description into every conversation

3. **Write System Prompt**: Generates comprehensive prompt
   - Role statement with specialization
   - Core responsibilities (numbered list)
   - Analysis/work process (step-by-step)
   - Quality standards (measurable criteria)
   - Output format (specific structure)
   - Edge cases, as a table that names each case and the action
   - Limits, each with its reason
   - A Bad and Good example of the most important rule
   - The check that shows that the task is done

4. **Validate & Test**: Ensures agent quality
   - Check of the system prompt against the command's rules on what to say and how to word it
   - Structural validation (frontmatter, name, description)
   - Triggering tests with various scenarios
   - Verification of agent behavior

## Triggering Patterns

| Pattern | Description | Example |
|---------|-------------|---------|
| **Explicit Request** | User directly asks for function | "Review my code" |
| **Implicit Need** | Context suggests agent needed | "This code is confusing" |
| **Proactive Trigger** | After completing relevant work | Code written → review |
| **Tool Usage Pattern** | Based on prior tool usage | Multiple edits → test analyzer |

## Frontmatter Fields

| Field | Required | Format | Example |
|-------|----------|--------|---------|
| `name` | Yes | lowercase, hyphens, 3-50 chars | `code-reviewer` |
| `description` | Yes | one sentence, without `<example>` blocks | `Use this agent when...` |
| `model` | No (default `inherit`) | inherit/sonnet/opus/haiku | `inherit` |
| `color` | No | red/blue/green/yellow/purple/orange/pink/cyan | `blue` |
| `tools` | No | Array of tool names | `["Read", "Grep"]` |

