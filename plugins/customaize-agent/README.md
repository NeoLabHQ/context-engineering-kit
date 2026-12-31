# Customaize Agent Plugin

Framework for creating, testing, and optimizing Claude Code extensions including commands, skills, and hooks with built-in prompt engineering best practices.

Focused on:

- **Extension creation** - Interactive assistants for building commands, skills, and hooks with proper structure
- **TDD for prompts** - RED-GREEN-REFACTOR cycle applied to prompt engineering with subagent testing
- **Anthropic best practices** - Official guidelines for skill authoring, progressive disclosure, and discoverability
- **Prompt optimization** - Persuasion principles and token efficiency techniques

## Plugin Target

- Build reusable extensions - Create commands, skills, and hooks that follow established patterns
- Ensure prompt quality - Test prompts before deployment using isolated subagent scenarios
- Optimize for discoverability - Apply Claude Search Optimization (CSO) principles

## Overview

The Customaize Agent plugin provides a complete toolkit for extending Claude Code's capabilities. It applies Test-Driven Development principles to prompt engineering: you write test scenarios first, watch agents fail, create prompts that address those failures, and iterate until bulletproof.

The plugin is built on Anthropic's official skill authoring best practices. It also uses persuasion principles, such as asking an agent to announce a step before it takes the step. The agents and skills that you create with it get their rules as direct orders in normal letter case.

## Quick Start

```bash
# Install the plugin
/plugin install customaize-agent@NeoLabHQ/context-engineering-kit

# Create a new agent
> /create-agent code-reviewer "Review code for quality"

# Create a new command
> /create-command validate API documentation

# Create a new skill
> /create-skill image-editor

# Test a prompt before deployment
> /test-prompt

# Apply Anthropic's best practices to a skill
> /apply-anthropic-skill-best-practices
```

[Usage Examples](./usage-examples.md)

## Commands

- [/create-agent](./create-agent.md) - Comprehensive guide for creating Claude Code agents with proper structure, triggering conditions, system prompts, and validation. Combines official Anthropic best practices with proven patterns.
- [/create-command](./create-command.md) - Interactive assistant for creating new Claude commands with proper structure, patterns, and MCP tool integration.
- [/create-workflow-command](./create-workflow-command.md) - Create commands that orchestrate multi-step workflows by dispatching sub-agents with task-specific instructions stored in separate files. Solves the **context bloat problem** by keeping orchestrator commands lean.
- [/create-skill](./create-skill.md) - Guide for creating effective skills using a TDD-based approach. This command treats skill creation as Test-Driven Development applied to process documentation.
- [/create-hook](./create-hook.md) - Analyze the project, suggest practical Claude Code hooks, and create them with proper testing. Intelligent project analysis detects tooling and suggests relevant hooks.
- [/test-prompt](./test-prompt.md) - Test any prompt (commands, hooks, skills, subagent instructions) using the RED-GREEN-REFACTOR cycle with subagents for isolated testing.
- [/test-skill](./test-skill.md) - Verify skills work under pressure and resist rationalization using the RED-GREEN-REFACTOR cycle. Critical for discipline-enforcing skills.
- [/apply-anthropic-skill-best-practices](./apply-anthropic-skill-best-practices.md) - Comprehensive guide for skill development based on Anthropic's official best practices. Use for complex skills requiring detailed structure and optimization.

## Skills

- [prompt-engineering](./prompt-engineering.md) - Advanced prompt engineering techniques including Anthropic's official best practices and persuasion principles.
- [context-engineering](./context-engineering.md) - Use when writing, editing, or optimizing commands, skills, or sub-agent prompts. Provides deep understanding of context mechanics in agent systems.
- [agent-evaluation](./agent-evaluation.md) - Use when testing prompt effectiveness, validating context engineering choices, or measuring agent improvement quality.

## Theoretical Foundation

The Customaize Agent plugin is based on:

### Persuasion Research

- **[Call Me A Jerk: Persuading AI to Comply with Objectionable Requests](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5357179)** - The source of the seven persuasion principles. The study ran 28,000 conversations with the model GPT-4o mini. It asked the model for two things that the model should refuse: to insult the user, and to explain how to make a regulated drug. The model gave in to 33% of the requests without a persuasion principle and to 72% with one. The study did not test whether agents follow project rules.

### Agent Skills for Context Engineering

- [Agent Skills for Context Engineering project](https://github.com/muratcankoylan/Agent-Skills-for-Context-Engineering) by Murat Can Koylan.
