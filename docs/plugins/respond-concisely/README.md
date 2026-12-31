# Respond Concisely Plugin

This plugin makes Claude Code write replies that you can follow without having watched the work. It adds an output style, which is a file of instructions on how Claude writes its replies.

## What changes in your replies?

- The first sentence gives the answer or the result.
- Claude adds a few words that say what a file, tool or term is, such as "`auth.ts`, the file that handles login".
- Claude says what it did, what is left and what you have to do, such as "you still have to add the secret key".
- Claude marks what it did not check, such as a fix that it did not test.
- Claude leaves out side facts, which are facts that do not change what you understand, decide or do. An unrelated detail that Claude noticed in another file is one example.
- Claude keeps the explanations, such as why an error happened.
- Claude prefers short sentences and common words, such as "use" for "utilize".
- When Claude asks you to decide, it says what each choice changes for you.

For example, a reply about a fixed login bug changes like this.

Before:

> Race in token refresh. Fixed via mutex. Ran the tests, also noticed the logger setup is a bit odd.

After:

> The random logouts are fixed. They happened because two requests could renew the same login at the same time. The second request failed, which logged the user out. Now the second request waits for the first. The existing tests pass, but I did not test two requests at once.

The style changes the replies in your main conversation. A fork, which is a copy of your conversation that works on a side task, gets the style too. A subagent, which is a separate agent that starts without your conversation, does not get the style. One example of a subagent is an agent that Claude starts to search your code.

## Install the plugin

You need Claude Code to install the plugin. If you use another coding agent, or your Claude Code does not load the style, [use the style without the plugin](#use-it-without-the-plugin).

While the plugin is enabled, its style replaces any output style that you chose before, such as Explanatory. You do not have to select it. When another enabled plugin also forces its own output style, Claude Code uses the style of the plugin that it loads first.

1. In Claude Code, add the marketplace, which is the catalog that lists the plugins of Context Engineering Kit. Skip this step if you added it before.

   ```bash
   /plugin marketplace add NeoLabHQ/context-engineering-kit
   ```

2. Install the plugin.

   ```bash
   /plugin install respond-concisely@context-engineering-kit
   ```

   The command installs the plugin in user scope, which covers all your projects.

3. Start a new session.

## Turn the plugin off

Choosing another style with `/output-style` does not turn this one off. Disable the plugin instead:

1. In your terminal, run this command.

   ```bash
   claude plugin disable respond-concisely@context-engineering-kit
   ```

2. Start a new session.

To turn the style on again, run `claude plugin enable respond-concisely@context-engineering-kit` in your terminal and start a new session.

## How is it different from Concise?

Concise is an output style built into Claude Code. It makes replies shorter: Claude leaves out the introduction, the account of each step and the closing summary. It still answers in full when you ask for an explanation.

This plugin aims at replies that are easy to follow. It removes side facts and keeps the explanations, so a reply can be longer than a Concise one. To use Concise instead, disable this plugin and run `/output-style concise`.

## Use it without the plugin

The style is long, about 13,500 words, and your agent reads all of it in every session. Codex reads at most 32 KiB of `AGENTS.md` files by default, which is less than half of the style. In Codex, set [`project_doc_max_bytes`](https://github.com/openai/codex/blob/main/codex-rs/config/src/config_toml.rs) to at least `131072` first.

Give your agent this prompt:

```text
Download this file with curl:
https://raw.githubusercontent.com/NeoLabHQ/context-engineering-kit/master/plugins/respond-concisely/output-styles/respond-concisely.md

Copy its content into the AGENTS.md file in this project. Leave out the settings between the two "---" lines at the top. Copy the rest word for word, and keep everything that is already in AGENTS.md.
```

In Claude Code, use `CLAUDE.md` instead of `AGENTS.md`.
