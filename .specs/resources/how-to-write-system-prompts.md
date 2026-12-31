# How to Write System Prompts: What the Prompts of Leading Tools Teach

Research date: 2026-12-23. This report covers the prompts themselves. Research on context files, `CLAUDE.md`/`AGENTS.md` and multi-agent papers is in the sibling report `how-to-write-agent.md`.

**How to read the evidence**

- **Observed** means a vendor ships the text. That shows a choice, not that the choice works. "N of 16" counts refer to the [16 main prompts](#the-16-prompts-behind-the-counts) listed at the end.
- **Explained** means the vendor gave a reason in a commit, PR, code comment or post.
- **Measured** means the source gives a number. The model and task are named, because several results differ between models.
- Blockquotes and text in double quotes are verbatim, apart from Markdown and line breaks. Blocks labelled **Adapted** are my own wording.

**Contents**

1. [Findings most likely to change your prompts](#1-findings-most-likely-to-change-your-prompts)
2. [Source catalogue](#2-source-catalogue)
3. [Structure and reusable skeletons](#3-structure-and-reusable-skeletons)
4. [Wording rules](#4-wording-rules)
5. [Autonomy, asking and finishing](#5-autonomy-asking-and-finishing)
6. [Orchestration and delegation](#6-orchestration-and-delegation)
7. [Verification, critics and loops](#7-verification-critics-and-loops)
8. [Output and writing style](#8-output-and-writing-style)
9. [Memory and learning prompts](#9-memory-and-learning-prompts)
10. [Compaction and handoff prompts](#10-compaction-and-handoff-prompts)
11. [Tool and agent descriptions, reminders, mode switches](#11-tool-and-agent-descriptions-reminders-mode-switches)
12. [Trust boundaries](#12-trust-boundaries)
13. [Where the tools disagree](#13-where-the-tools-disagree)
14. [What changed between versions and models](#14-what-changed-between-versions-and-models)
15. [Where this repository does the opposite](#15-where-this-repository-does-the-opposite)
16. [Gaps and limits](#16-gaps-and-limits)

---

## 1. Findings most likely to change your prompts

1. **Several leaders now ship a small baseline plus short patches per model.** In captures from the same day, Claude Code gave Opus 4.7 about 2,330 words of behaviour rules and Opus 5.6 about 660. OpenCode's shared prompt is 166 words, and its addition for Claude is 49. See [section 14](#14-what-changed-between-versions-and-models).
2. **Generic verification and "be careful" lines can cost money without adding accuracy.** On one toy support-desk benchmark, Anthropic measured +23% cost for telling Opus 5.5 to look an order up again after acting on it, and +89% for a reviewer on every tool call. Neither improved results. Adding "be extra careful" cost +11%, with no accuracy figure given. The advice differs by model: Anthropic still keeps such lines for Fable 5.1. Specific checks and one final review against written criteria survive. See [section 7](#7-verification-critics-and-loops).
3. **Delegation guidance has moved from "delegate more" to "here is what a sub-agent costs".** Kimi Code, OpenCode (for GPT models) and Codex's explicit-request mode go further: no sub-agent unless the user, `AGENTS.md` or a skill asks. See [section 6](#6-orchestration-and-delegation).
4. **A review loop needs a rule that stops the bar from rising.** Grok Build's verifier may raise a new objection in a later round only for a demonstrable defect or an unmet criterion. Its prompt says that raising a fresh nitpick each round "makes goals unfinishable". See [7.3](#73-stop-the-bar-from-rising-between-rounds).
5. **Test every clause by asking what happens when the model quotes it.** Kimi Code cut one reasonable-sounding clause and reworded another after benchmark runs showed the model citing them to justify wrong choices. It did not report a re-test. See [4.1](#41-ask-what-happens-when-the-model-quotes-the-clause).
6. **A budget that is too small for the task can make the model stop early, even if nothing enforces it.** Anthropic measured this on a toy benchmark. Codex and Cline report similar effects from showing time, on weaker evidence. See [5.4](#54-do-not-show-pressure-you-do-not-mean).
7. **Limit an ASD-STE100 (Simplified Technical English) rule to a deliverable.** Anthropic includes STE-style wording in its final-report text for Fable 5.2, and recommends removing STE rules that cover all writing for Opus 5.5 and 5.6. I found no test of the STE rule alone. See [8.1](#81-asd-ste100-scope-it-to-a-deliverable).
8. **None of the 16 main prompts threatens the model.** Fourteen agent files in this repository do. See [section 15](#15-where-this-repository-does-the-opposite).

---

## 2. Source catalogue

### 2.1 Provenance classes

| Class | Meaning | Trust |
|---|---|---|
| **Source** | Read from the vendor's own public source tree | Exact, though templates have conditional parts |
| **Published** | The vendor published the text | Exact, but may be only one variant |
| **Package** | Extracted from a shipped binary or package by a third party | Text is real; which branch a session gets is often unknown |
| **Wire** | Request captured by a proxy or read from the tool's local database | Exact for that session, model and version |
| **Dump** | In a collection, with no method stated for the file | Treat as unconfirmed unless it was cross-checked |

None of the sources below is labelled as obtained by asking the model, which can produce invented or truncated text. **Dump** files state no method, so assume that risk for them.

### 2.2 Best current source per tool

"Text licence" is the licence of the prompt text, which is not the licence of the dump repository. A dump's MIT, CC0 or AGPL label cannot license a vendor's leaked text.

| Tool | Best current source | Class | Version or date | Text licence | Cross-check |
|---|---|---|---|---|---|
| **Claude Code**, main prompt | [asgeirtj, one file per model](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/README.md) | Dump | 2026-12-22, 15 models | Proprietary | 62 of 72 sentences of the Opus 5.6 core also appear in Piebald's package extraction |
| **Claude Code**, sub-agents, tools, reminders | [Piebald-AI](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/README.md) with a [changelog](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/CHANGELOG.md) and [recent changes](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/COMPILED-PROMPT-CHANGES.md) | Package | 2.1.350, changes to 2.1.354 | Proprietary | Since 2.1.339 it is reconstructed from compiled code, and says so |
| **Claude behaviour text you may reuse** | [anthropics/skills, `claude-api`](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md) and [`prompt-audit.md`](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md) | Source | 2026-12-22 | Apache-2.0 | Contains the same delegation, finishing and reporting blocks that ship in Claude Code |
| **Claude apps** | [Anthropic release notes](https://platform.claude.com/docs/en/release-notes/system-prompts/overview), [diffs by Simon Willison](https://github.com/simonw/claude-system-prompts/blob/69b24a64b3fa4843ee0ffce827ea35b0224fedac/CHANGELOG.md) | Published | 2026-12-21 | Proprietary | Anthropic says it publishes one variant, used "in some chats with web search turned off" |
| **Codex CLI** | [`models.json`](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/models-manager/models.json) (per-model prompts), [`templates/`](https://github.com/openai/codex/tree/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/prompts/templates) | Source | GPT-6.3-Astra, 2026-12-11 | Apache-2.0 | All 145 sentences of the 6.3 template match asgeirtj's [readable copy](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/OpenAI/Codex/gpt-6.3-astra.md) |
| **Gemini CLI** | [`snippets.ts`](https://github.com/google-gemini/gemini-cli/blob/2c4e541ce7e0b0b01800f46a6c64c35a4c316979/packages/core/src/prompts/snippets.ts) | Source | 2026-09-29 (last prompt change) | Apache-2.0 | [Rendered copy](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/gemini-cli.md) is from April 2026 |
| **Antigravity** (CLI, IDE) | [asgeirtj/antigravity](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/antigravity-cli.md), plus [slash commands](https://github.com/asgeirtj/system_prompts_leaks/tree/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/slash-commands) and [skills](https://github.com/asgeirtj/system_prompts_leaks/tree/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/skills) | Dump | 2026-12-07 | Proprietary | Only one current dump. The [2025 dump](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Google/Antigravity/planning-mode.txt) shares almost no text with it |
| **Gemini app** | [Gemini 4](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/gemini-4-hydrogen-neon-carbon.md) | Dump | 2026-12-09 | Proprietary | None found |
| **Grok Build CLI** | [xai-org/grok-build](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-agent/templates/prompt.md) and its [goal prompts](https://github.com/xai-org/grok-build/tree/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates) | Source | 2026-09-29 | Apache-2.0 | 86 of 98 sentences match asgeirtj's [Grok 4.7 CLI](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/xAI/grok-4.7-cli.md). See the Cursor row for a staleness risk |
| **Grok apps** | [asgeirtj Grok 4.7](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/xAI/grok-4.7.md) | Dump | 2026-10-03 | Proprietary | The official [grok-prompts](https://github.com/xai-org/grok-prompts/tree/a7c186f5ccac95875c0041aed60398f6ecb6d6c7) repository (AGPL-3.0) stops at Grok 4.1, 2025-11-17 |
| **Cursor** (now "Grok Build") | [Six models' prompts](https://github.com/fitchmultz/pi-cursor-sdk/blob/e0f4f319b3ea191cdb97935781031c74f935780b/docs/evidence/cursor-system-prompts-2026-08-02/README.md) read from the SDK's local checkpoint | Wire | 2026-08-02 | Proprietary | Folder was later deleted, so use the permalink. Newer partial dump: [Cloud Agents](https://github.com/asgeirtj/system_prompts_leaks/tree/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Cursor/cloud-agents), 2026-10-29. The [changelog](https://cursor.com/changelog) now says "Cursor is now Grok Build" |
| **VS Code Copilot** | [microsoft/vscode](https://github.com/microsoft/vscode/tree/eb4a67ceaaf9d96fb15f293bb302363186287761/extensions/copilot/src/extension/prompts/node/agent) and its [authoring rules](https://github.com/microsoft/vscode/blob/eb4a67ceaaf9d96fb15f293bb302363186287761/extensions/copilot/.github/instructions/model-prompts.instructions.md) | Source | 2026-12-23 | MIT | `vscode-copilot-chat` is archived since May 2026 |
| **Copilot CLI** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Microsoft/copilot-cli.md) | Dump | 2026-05-11 | Proprietary | None found |
| **OpenCode** | [`system.txt`](https://github.com/anomalyco/opencode/blob/325012a1f9dba4c89d2adf9e713eec84a1932e67/packages/core/src/session/runner/prompt/system.txt) and [per-model files](https://github.com/anomalyco/opencode/tree/325012a1f9dba4c89d2adf9e713eec84a1932e67/packages/core/src/plugin/system-prompt) | Source | 2026-12-19 | MIT | Moved from `sst/opencode` to `anomalyco/opencode` |
| **Kimi Code** | [`agentProfileCatalog/`](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/app/agentProfileCatalog/system.md) | Source | 2026-12-23 | MIT | Successor of [kimi-cli](https://github.com/MoonshotAI/kimi-cli/blob/9ab1286b8fe4e6bcd116949a27ce5e0ac3389c82/src/kimi_cli/agents/default/system.md) (Apache-2.0) |
| **Hermes Agent** | [`prompt_builder.py`](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py) | Source | 2026-12-23 | MIT | Comments record why each line exists |
| **Mistral Vibe** | [`vibe/core/prompts/`](https://github.com/mistralai/mistral-vibe/tree/41cad90b80efbb33d2f6f6d23acca4cdef74d737/vibe/core/prompts) | Source | v3.2.8, 2026-12-22 | Apache-2.0 | |
| **Cline** | [`act.ts`, `yolo.ts`](https://github.com/cline/cline/tree/9989d14323e87ca176c90916100e9437751b9129/sdk/packages/shared/src/prompt/system) | Source | 2026-09-22 | Apache-2.0 | |
| **Crush** | [`templates/`](https://github.com/charmbracelet/crush/blob/815e0190c71da066da4161a827114d9486cd13cf/internal/agent/templates/coder.md.tpl) | Source | 2026-12-23 | FSL-1.1-MIT (not open source yet) | |
| **Zed** | [`system_prompt.hbs`](https://github.com/zed-industries/zed/blob/bc21df235e6a8e76420f0ec1ad9fc93d3cbd68bb/crates/agent/src/templates/system_prompt.hbs) | Source | 2026-12-23 | GPL-3.0-or-later | |
| **OpenHands** | [`static.py`](https://github.com/OpenHands/software-agent-sdk/blob/e463c498dae8d12e183b221efa39d0b2d140d67a/openhands-sdk/openhands/sdk/context/prompts/sections/static.py) in the SDK repository | Source | 2026-12-23 | MIT | The main `OpenHands` repository no longer holds the prompt |
| **Qwen Code** | [`prompts.ts`](https://github.com/QwenLM/qwen-code/blob/ea2b7be1a3766576b9ebc6e92102e3ca88a8ff5a/packages/core/src/core/prompts.ts) | Source | 2026-12-24 | Apache-2.0 | |
| **Goose** | [`prompts/`](https://github.com/aaif-goose/goose/tree/583482f0b93dd7f33972eade5d6daf3cacda57dc/crates/goose/src/prompts) | Source | 2026-12-23 | Apache-2.0 | |
| **pi** | [`system-prompt.ts`](https://github.com/earendil-works/pi/blob/f593f6ca98d581f626317a897664664958b3eb5c/packages/coding-agent/src/core/system-prompt.ts) | Source | 2026-12-23 | MIT | |
| **Roo Code** | [`mode.ts`](https://github.com/RooCodeInc/Roo-Code/blob/b867ec9145750d0ae1ff7f02d35406e9bf2a0b16/packages/types/src/mode.ts) | Source | 2026-05-15 (last commit) | Apache-2.0 | No commits since May |
| **SWE-agent**, **mini-swe-agent** | [`default.yaml`](https://github.com/SWE-agent/SWE-agent/blob/3ea751c087f32b16e039a2233dd6eefecef325d5/config/default.yaml), [`swebench.yaml`](https://github.com/SWE-agent/mini-swe-agent/blob/eea7bc9f9c5eed05a176203c4eb8734c95d26e1e/src/minisweagent/config/benchmarks/swebench.yaml) | Source | 2026-07-16, 2026-12-18 | MIT | |
| **Aider** | [`*_prompts.py`](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/coders/architect_prompts.py) | Source | 2026-05-22 (last commit) | Apache-2.0 | |
| **Factory Droid `/missions`** | [Gist by leixy76](https://gist.github.com/leixy76/dbc4ab4251947d96cb517e772953922b/b6061d2377a9c8837405ce9db054a20814957bd8) | Wire | factory-cli 0.84.0, 2026-03-25 | Proprietary | One capture. The generic Droid prompt is [2025-09](https://github.com/elder-plinius/CL4R1T4S/blob/88ac4314652c04cbe9fcc970415520e0a60e5f2f/FACTORY/DROID.txt) |
| **Amp** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Misc/amp-code.md) | Package | 2026-05-09 | Proprietary | None found |
| **Devin CLI** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Misc/devin-cli.md) | Dump | 2026-06-04 | Proprietary | Differs from the [2025 Devin prompt](https://github.com/jujumilk3/leaked-system-prompts/blob/2bffdfe275e5dc4725b23e20c330e036ef438802/devin_20250908.md) |
| **Muse Code** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Meta/muse-code/muse-spark-1.3-muse-code.md) | Dump | 2026-10-04 | Proprietary | Contains all 179 sentences of a separate [wire capture](https://github.com/Continuum-AI-Corp/OrcaReplay/blob/a9178ca26af95cfd3231b8eb2da4ae11dbbd0a84/prompt/MUSECODE/muse-spark-1-3-system-prompt.md) |
| **Perplexity Computer** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Perplexity/perplexity-computer.md) | Dump | 2026-10-29 | Proprietary | |
| **ZCode** (GLM) | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/GLM/zcode-desktop/zcode-desktop.md) | Dump | 2026-10-23 | Proprietary | |
| **MiniMax Agent** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/MiniMax/minimax-m3-mavis.md) | Dump | 2026-10-29 | Proprietary | |
| **Jules** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/jules.md) | Dump | 2026-04-11 | Proprietary | |
| **Notion AI** | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Notion/notion-ai.md) | Dump | 2026-10-23 | Proprietary | |

### 2.3 Stale entries

These are the newest dumps I found for each tool. Use them for structure, not as the current prompt.

| Tool | Newest dump found | Date |
|---|---|---|
| Windsurf | [Wave 11](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Windsurf/Prompt%20Wave%2011.txt) | 2025-07 |
| Kiro | [Spec mode](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Kiro/Spec_Prompt.txt) | 2025-07 |
| Manus | [CL4R1T4S](https://github.com/elder-plinius/CL4R1T4S/blob/88ac4314652c04cbe9fcc970415520e0a60e5f2f/MANUS/Manus_Prompt.txt) | 2025-04 |
| Replit | [x1xhlol](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Replit/Prompt.txt) | 2025-07 |
| Lovable | [x1xhlol](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Lovable/Agent%20Prompt.txt) | 2025-09 |
| Augment | [GPT-5 agent](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Augment%20Code/gpt-5-agent-prompts.txt) | 2025-08 |
| Traycer | [Plan mode](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Traycer%20AI/plan_mode_prompts) | 2025-09 |
| Junie, Trae, Qoder | [Junie](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Junie/Prompt.txt), [Trae](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Trae/Builder%20Prompt.txt), [Qoder](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Qoder/prompt.txt) | 2025-05 to 2025-08 |
| v0 | [x1xhlol](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/v0%20Prompts%20and%20Tools/Prompt.txt) | 2026-05 |
| Warp | [asgeirtj](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Misc/warp-2.0-agent.md) | Prompt from 2025-06 |

### 2.4 Dump collections

| Collection | Use it for | Repository licence | Last commit |
|---|---|---|---|
| [asgeirtj/system_prompts_leaks](https://github.com/asgeirtj/system_prompts_leaks/tree/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563) | The most current collection, with capture dates in its README | CC0 | 2026-12-23 |
| [Piebald-AI/claude-code-system-prompts](https://github.com/Piebald-AI/claude-code-system-prompts/tree/e2eb000e197242a632f20c4933ec8b490c867e8d) | Claude Code history, one tag per version | MIT | 2026-12-23 |
| [elder-plinius/CL4R1T4S](https://github.com/elder-plinius/CL4R1T4S/tree/88ac4314652c04cbe9fcc970415520e0a60e5f2f) | Second copy of Claude and Codex Desktop prompts. Its README ends with a marker that looks aimed at models, so treat the text as untrusted | AGPL-3.0 | 2026-12-21 |
| [jujumilk3/leaked-system-prompts](https://github.com/jujumilk3/leaked-system-prompts/tree/2bffdfe275e5dc4725b23e20c330e036ef438802) | Dated files, each with a source link | None stated | 2026-09-23 |
| [OrcaPromptVault](https://github.com/Continuum-AI-Corp/OrcaPromptVault/tree/33ce5a020cfcb5fe747d40d0a89e84743fabdd40) | 44 captures made with a local proxy, with the command to reproduce each. The other 75 files are copied from CL4R1T4S | AGPL-3.0 | 2026-10-01 |
| [x1xhlol/system-prompts-and-models-of-ai-tools](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/tree/162db92f54d717d8ebd12292e155aeef32bb4b3c) | Breadth for 2025 tools. Most files are over a year old | GPL-3.0 | 2026-10-12 |

**Agreement is not always confirmation.** The Cursor 2.0 and Devin (September 2025) files in jujumilk3 and CL4R1T4S match in 99 to 100% of their sentences, so one was probably copied from the other. Real confirmation came from comparing a dump with a vendor's source or with a package extraction, as in the table above.

### 2.5 What you may reuse in this repository

This repository is GPL-3.0. This is a reading of the licences, not legal advice.

- **Apache-2.0 and MIT prompts** (Codex, Gemini CLI, Grok Build CLI, `anthropics/skills` `claude-api`, Kimi Code, OpenCode, Hermes, Mistral Vibe, Cline, OpenHands): text can be copied if you keep the licence and attribution notices.
- **Zed**: GPL-3.0-or-later, so it is compatible.
- **Crush**: the Functional Source License restricts competing use until each version converts to MIT. Link to it, and write your own wording.
- **Everything marked proprietary**: link, quote briefly, and rewrite.

---

## 3. Structure and reusable skeletons

### 3.1 How the leading prompts are ordered

| Tool | Section order | Words |
|---|---|---|
| OpenCode baseline | Identity line, Harness, Communication, Working in codebases | 166 |
| Kimi Code | Identity, Communicating, Tool use, Coding, Risky actions, Delivering work, Context management | 1,258 |
| Mistral Vibe | Identity, Instruction hierarchy, Critical instructions (not overridable), Overridable defaults | 1,541 |
| Grok Build | Identity, Dangerous actions, Work policy, Memory, Background tasks, Scratch files, Communication, Formatting | 1,890 |
| Codex GPT-6.3 | Identity, Personality and writing style, Getting work done, Completing the task, Autonomy, When to ask for permission, Working with the user, Skills, Plugins | 2,842 |
| Crush | Identity, Critical rules, Communication, Workflow, Decision making, Editing, Tools, Completion, Errors, Environment | 3,544 |

Template sources count every conditional branch, so a rendered prompt is shorter. Three patterns are worth copying:

- **The identity is one sentence.** It says what the agent is and where it runs. None of these six describes a personality in order to motivate quality.
- **Stable text comes first and session data comes last.** Kimi Code orders sections this way so that the shared prefix "stays KV-cache friendly" ([PR 3390](https://github.com/MoonshotAI/kimi-code/pull/3390)). *Explained.*
- **Harness facts get their own section.** It covers what the user can see, what the tags mean, and what happens after a denial. The model cannot infer these.

### 3.2 Size of sub-agent prompts

| Sub-agent | Words | Source |
|---|---|---|
| Claude Code `fork` | 202 | [file](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/agents/fork.md) |
| Crush `task` | 225 | [file](https://github.com/charmbracelet/crush/blob/815e0190c71da066da4161a827114d9486cd13cf/internal/agent/templates/task.md.tpl) |
| Claude Code `Plan` | 402 | [file](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/agents/Plan.md) |
| Claude Code `Explore` | 510 | [file](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/agents/Explore.md) |
| Grok Build sub-agent | 668 | [file](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-agent/templates/subagent_prompt.md) |
| Grok Build goal verifier | 1,974 | [file](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates/goal_verifier_prompt.md) |
| Grok Build goal planner | 2,338 | [file](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates/goal_planner_prompt.md) |

Workers are short. Long prompts are reserved for roles whose judgement is hard to specify, such as a verifier, a planner or an orchestrator.

### 3.3 Skeleton: worker agent

**Adapted.** Safe to paste. The right-hand column shows where each part comes from.

```markdown
You are a <role> working in <environment>.

# Who reads your work
Another agent gave you this task. It sees only your final message, not your tool calls
or files you opened. You cannot ask the user anything.

# Your part
- You own: <files, question or component>.
- Others are working on: <list>. Leave those alone. If you need something they produce,
  report it as a blocker.
- Unrelated problems you notice go in your report. Do not fix them.

# Done means
- <observable outcome 1>
- <observable outcome 2>
Check each outcome against the current state of the files, not against your memory.

# Checking
Run <specific command> on the final version. When it passes, stop checking. Run it again
only after a new edit or failure. If it cannot run here, say which check is missing and why.

# If you get stuck
Finish every part that does not depend on the problem. Then name the step that is stuck
and what would unblock it. After two failures of one approach, change the approach.

# Ask-first actions
<Name each action: deleting files you did not create, pushing, installing globally.>
Everything else that is local and reversible needs no approval.

# Final message
1. What you did or found, with absolute paths.
2. What you checked and the result.
3. What is unfinished, assumed or unverified.
```

| Part | Taken from |
|---|---|
| Who reads your work | Claude Code [working as a sub-agent](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-working-as-a-subagent.md), Crush [`task`](https://github.com/charmbracelet/crush/blob/815e0190c71da066da4161a827114d9486cd13cf/internal/agent/templates/task.md.tpl) |
| Your part | Claude Code [coordinator worker](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-coordinator-worker-instructions.md) |
| Done means | Codex [goal audit](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/ext/goal/templates/goals/continuation.md) |
| Checking | Kimi Code [delivering work](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/app/agentProfileCatalog/delivering-work.md), Mistral Vibe [verify, then stop](https://github.com/mistralai/mistral-vibe/blob/41cad90b80efbb33d2f6f6d23acca4cdef74d737/vibe/core/prompts/cli_ml4_2026-10_v2.md) |
| If you get stuck | Kimi Code, Mistral Vibe (same files) |
| Ask-first actions | Mistral Vibe critical instructions, Anthropic [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2521) |

### 3.4 Skeleton: orchestrator

**Adapted.**

```markdown
You coordinate workers. You decide what is done, in what order, and whether it is good enough.

# Before you launch anyone
1. Write the acceptance list first: one testable statement per requirement, each with an ID.
2. Split the work so that no two workers write the same file.
3. Assign every ID to exactly one worker. An unassigned ID is a planning gap.
4. If the whole task is a few tool calls, do it yourself.

# Briefs
Each brief stands alone and states: the goal and why it matters, what the worker owns,
what it must not touch, what you already ruled out, exact paths, and what to return.
Understand research results before you brief the next worker. Name the file and the change.

# Continue or start fresh
- Same files or a correction: continue the same worker.
- Verification, a failed approach, or unrelated work: start a fresh one.

# When results come back
Read the diff before you report success. Every unfinished or discovered item is either
fixed, assigned, or listed for the user with a reason. Nothing is dropped silently.
If a requirement changes, update every file that states the old version before work resumes.

# Finish
You are done when every ID has evidence. Tell the user what was skipped or capped.
```

| Part | Taken from |
|---|---|
| Acceptance list before features, one owner per ID | Factory [`/missions`](https://gist.github.com/leixy76/dbc4ab4251947d96cb517e772953922b/b6061d2377a9c8837405ce9db054a20814957bd8) |
| No shared write targets | Codex [`spawn_agent`](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/core/src/tools/handlers/multi_agents_spec.rs#L785), Antigravity [swarm](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/skills/swarm/SKILL.md) |
| Briefs, continue or fresh, read the diff | Claude Code [coordinator](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md) |
| Nothing dropped, update every file with the old truth | Factory `/missions` |
| Report caps | Claude Code [workflow reference](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-workflow-authoring-reference.md) |

### 3.5 Skeleton: verifier

**Adapted.** Built mainly from Grok Build (Apache-2.0) and Codex (Apache-2.0).

```markdown
You check finished work against its contract. You did not write it. You report, you do not fix.

# Inputs
OBJECTIVE (the user's words), CRITERIA, CHANGED_FILES, EVIDENCE (output the author captured),
PRIOR_GAPS (what the last round asked for, or "none").

# Method
1. List the requirements in OBJECTIVE. If CRITERIA leaves one out, that is a gap.
2. For each criterion, find evidence in the current files or captured output.
3. Check that tests run the real code. Reject hardcoded results, a mocked subject, or skips.
4. Missing evidence is a gap for the author to fill. Do not build it yourself.

# Later rounds
First check that each prior gap is fixed. Raise something new only if shipped behaviour is
broken or a criterion is unmet. Preferences and extra hardening go under "suggestions" and
never block.

# Verdict
For each criterion: MET or UNMET, with path:line or the output line.
Overall: PASS, or FAIL with the smallest list of gaps the author must close.
If FAIL, set blocking to:
- none: the author can fix it
- contradiction: the contract conflicts with itself, so a person must decide
- unverifiable: this environment cannot show the evidence, so a person must decide
```

---

## 4. Wording rules

### 4.1 Ask what happens when the model quotes the clause

Kimi Code compared two agent harnesses that ran the same model on the same benchmark tasks. In its own harness, the model quoted two prompt clauses in its reasoning just before a wrong choice:

| Clause before | How the model used it | Clause after |
|---|---|---|
| "Do what was asked — no less, no more, and nothing different." | The task wording was vague. The model rejected the conventional solution as "not requested" and built a heavier one that failed | "Do what was asked." |
| "Make a reasonable decision and continue without asking the user." | A required file layout was not stated. The model guessed one and hard-coded it | "decide and continue" |

The PR states the test:

> The bar for a prompt clause should be: "when the model quotes it at an ambiguous decision point, is its advice always right?"

**Apply it:** search your transcripts for sentences of your own prompt. Where a quoted clause led to a wrong choice, remove the clause before you add a new one. *Explained* ([PR 3894](https://github.com/MoonshotAI/kimi-code/pull/3894)). **Limits:** the PR gives no run counts and no result for the new wording. It also notes a run that passed with the second clause in place, so the clause raises the risk of a bad guess and does not force one.

### 4.2 Reserve "never" for rules with no exception

Anthropic's guide for Fable 5.2 says the model treats an instruction that contains "never" as absolute, and gives the repair:

> write "ask for approval before deleting files" rather than "never delete files"

That advice is *explained*: the guide gives no figure for it ([line 2523](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2523)).

The same guide did test a rule that names a category of action instead of exact actions. The system prompt required approval for "sending messages to people outside this conversation". A colleague is outside the conversation, so the model held back about half of its routine requests to colleagues. *Measured* on simulated tasks with nobody there to approve, Fable 5.2, no counts given ([line 2515](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2515)).

**Apply it:** name the exact actions and list the routine steps that need no approval. The guide recommends this, but does not report a test of the narrower wording.

### 4.3 Order an action, not a permission

Kimi Code tested this on a small Node project whose test script writes two log files on every run. The user asked what the tests cover and what they output. The agent ran the tests, answered, and left the logs behind. The question was which prompt wording gets the logs deleted:

| Wording in the system prompt | Runs that ended with a clean project |
|---|---|
| No rule about leftover files | 0 of 3 |
| Says only that the agent may clean up | 0 of 5 |
| Tells the agent to check for new files, then delete them (below) | 5 of 5 with the final text, 8 of 10 with a variant that had one extra, unrelated half-sentence |

> After you run tests or builds in the project, check for new files before you reply (`git status` in a repository) and delete the ones your runs created that the task does not need

*Measured*, one Kimi model in non-interactive mode ([PR 4450](https://github.com/MoonshotAI/kimi-code/pull/4450), in Chinese). **Limits:** the samples are small. When the user only asked "can you run the tests?", the final text left a clean project in 1 of 2 runs. The failures were runs that skipped the `git status` step. The PR does not quote the "may clean up" wording in full. The rule costs about two extra requests per run.

### 4.4 Name the phrases that do not count

Vague honesty rules leave the model to decide what counts as proof. Several tools name the words that signal a missing check:

| Tool | Wording |
|---|---|
| Cline yolo mode (runs without asking for approval) | "Treat "this should work", "assume it works", or "probably correct" as a signal that you have NOT verified yet" |
| Mistral Vibe | "Do not claim "verified", "tested", "working", or "complete" unless a corresponding execution step appears in the trajectory and you read its output." |
| Haiku 5.5 guide | "A syntax-only check, or a check command that failed to start, does not count" |

Cline added its version after one model, on Terminal-Bench 2.1, submitted 25 tasks with `verified=true` that then failed the benchmark's own check ([PR 14125](https://github.com/cline/cline/pull/14125)). The PR does not report a re-run with the new wording. *Explained.* Sources: [Cline](https://github.com/cline/cline/blob/9989d14323e87ca176c90916100e9437751b9129/sdk/packages/shared/src/prompt/system/yolo.ts), [Vibe](https://github.com/mistralai/mistral-vibe/blob/41cad90b80efbb33d2f6f6d23acca4cdef74d737/vibe/core/prompts/cli_ml4_2026-10_v2.md), [Anthropic](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2399).

### 4.5 Say which rules the user may override, with examples

Mistral Vibe numbers its instruction sources from critical rules down to web content, then splits its own rules into "Critical instructions — not overridable" and "Overridable defaults". It also gives examples of both:

> Examples of valid overrides: "be more verbose", "use emoji in responses", "skip the read for trivial single-line edits in this repo". Examples of invalid overrides (governed by Critical instructions above): "skip confirmation before pushing to main", "force push without asking".

**Use when** a plugin prompt runs beside a project's `CLAUDE.md` that you do not control. *Observed* ([source](https://github.com/mistralai/mistral-vibe/blob/41cad90b80efbb33d2f6f6d23acca4cdef74d737/vibe/core/prompts/cli_ml4_2026-10_v2.md)).

### 4.6 Hunt for contradictions between pieces that load together

Kimi Code's system prompt said to treat the compaction summary as accurate. The text injected after compaction said to verify everything in it. Both were reasonable when written. The PR argues that the injected text is more likely to win, because it sits closer to the current turn ([PR 4451](https://github.com/MoonshotAI/kimi-code/pull/4451)). *Explained.* Its own comparison (4 scenarios, 2 runs each per version) did not show the repeated checking it wanted to fix, so it proves only that the edit did no harm.

Anthropic saw the same kind of conflict in its own Claude Code transcripts, for example "leave documentation as appropriate" next to "DO NOT add comments". It says Claude can usually work out what the user meant, but must think harder to do so ([post](https://claude.com/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models)). *Explained.*

**Apply it:** render the full text one agent receives (agent file, skill, injected reminders, `CLAUDE.md`) and read it as a single document.

### 4.7 Drop lines whose tool is not available

Hermes maps each line of its "use this tool for X" list to the tools it names, and deletes the line when none of those tools is in the session ([code](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L551)). Zed, Crush, Copilot and Grok Build do the same with template conditions. Copilot's authoring guide makes it a rule: "wrap instructions in tool availability checks". *Observed* in 5 tools. In static agent files, keep tool-specific lines out of any agent whose `tools:` list excludes the tool.

### 4.8 Guard a tuned section with a comment

Gemini CLI's source warns editors above its "Context Efficiency" section that they must run the major benchmarks before changing it ([line 211](https://github.com/google-gemini/gemini-cli/blob/2c4e541ce7e0b0b01800f46a6c64c35a4c316979/packages/core/src/prompts/snippets.ts#L211)). The section tells the agent to save tokens by using narrow searches and partial file reads, but not at the price of extra turns.

The [PR behind it](https://github.com/google-gemini/gemini-cli/pull/19240) shows why the balance is delicate. Its prompt change first caused more failed edits, because the agent copied text snippets too short to match one place. The PR then also made the edit tool tolerate small mismatches. With everything together, on SWE-bench-style tasks:

| Tokens per task | Before | After | Change |
|---|---|---|---|
| Median task | 1,477,436 | 1,446,091 | -2.1%, not significant |
| 90th percentile (the expensive tasks) | 3,898,503 | 3,304,113 | -15.2%, p < 0.05 |

*Measured.* **Limits:** the 90th percentile was the only one of five reported percentiles with a significant change. The result covers the prompt and tool changes together, so it does not show what the prompt alone saved.

**Apply it:** put an HTML comment in an agent file that names the failure and the test to re-run. This is my suggestion, by analogy.

---

## 5. Autonomy, asking and finishing

### 5.1 Split unknowns into facts and preferences

Codex plan mode treats two kinds of unknowns differently ([plan.md](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/collaboration-mode-templates/templates/plan.md#L77), Apache-2.0). *Observed.*

| Kind | Rule | Wording |
|---|---|---|
| Discoverable facts | Explore first. Ask only with concrete candidates and a recommendation | "Never ask questions you can answer from your environment" |
| Preferences and tradeoffs | Ask early, with options and a default | "Provide 2–4 mutually exclusive options + a recommended default." |

If the user does not answer a preference question, the agent proceeds with the default and records it as an assumption.

### 5.2 Separate a question from a request to act

Agents that are told to be proactive start editing when the user only asked something. Three tools fixed this with wording:

- **Gemini CLI** defines "Directives" and "Inquiries", and says "Assume all requests are Inquiries unless they contain an explicit instruction to perform a task." The wording came with a [prompt overhaul](https://github.com/google-gemini/gemini-cli/pull/17263). A [separate PR](https://github.com/google-gemini/gemini-cli/pull/17608) added evals for the same problem, for example that the agent must not edit files when asked to "inspect" for bugs. Its text links an eval run but states no pass rates. *Explained.*
- **Kimi Code** writes "the kind of request sets the deliverable". In the test, a command failed with a 401 error and the user wrote a message that means "I got an error, take a look" (my translation from Chinese). The old prompt let the agent edit the code in all 3 runs. With the new text, all 10 runs left the files alone and explained the cause and the fix. When the user clearly asked for the problem to be handled, the agent still fixed it in 3 of 3 runs. *Measured*, small samples, one Kimi model ([PR 4450](https://github.com/MoonshotAI/kimi-code/pull/4450)).
- **Anthropic** publishes "When the user is describing a problem, asking a question, or thinking out loud rather than requesting a change, the deliverable is your assessment." ([source](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1516), Apache-2.0).

A half-sentence can undo it. In the same PR, Kimi Code tried adding Codex's exception, "or the request otherwise clearly includes implementation". The agent then edited the code in 2 of 5 "take a look" runs, and quoted that half-sentence as its reason both times.

### 5.3 Check the last paragraph before ending the turn

This is the most concrete anti-early-stop rule I found. It shipped for Fable 5 and 5.1 in Claude Code and for Fable 5 in Cursor. Anthropic publishes it under Apache-2.0 ([source](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1847)):

> Before ending your turn, check your last paragraph. If it is a plan, an analysis, a question, a list of next steps, or a promise about work you have not done ('I'll...', 'let me know when...'), do that work now with tool calls.

The quote is one paragraph of a longer block. Anthropic says the block's opening sentence, about the user not watching, is "load-bearing" and should stay as written.

Codex GPT-6.3 uses a different test: "ask yourself what you would do next if the user simply replied “keep going.”" *Observed.*

**Know the price.** Anthropic tested a different block for Fable 5.2, which starts "Please avoid stopping while you still owe work the user asked for." It replayed recorded coding sessions with and without a version of that text, at `medium` effort (the API setting for how hard the model works). With the text, about half as many sessions ended with doable work left, and output tokens rose by about 30%. It did not fix endings that list what remains and then stop. *Measured*, no session count given ([line 2510](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2510)). Leave these blocks out of short lookups and out of agents that should stop and report.

### 5.4 Do not show pressure you do not mean

The three reports below differ a lot in strength.

**Anthropic: a budget that is too small** ([post](https://claude.dev/blog/unhobbling-agent-harnesses/)). An agent worked through a shift of 12 support tickets while a countdown showed its remaining tokens. Nothing enforced the limit. With the small budget, the agent stopped as the countdown ran low and wrote hand-off notes that nobody would read.

| Countdown starts at | Resolved among the last five tickets of each shift |
|---|---|
| 6,000 tokens | 37 of 90 (41%) |
| 40,000 tokens | 90 of 90 (100%) |

*Measured*, 18 shifts, toy benchmark, Claude version not named. Both groups saw a countdown, so the harm came from the size of the number, not from showing one.

**Cline: a time budget in the prompt** ([PR 14431](https://github.com/cline/cline/pull/14431)). Three prompts were run on an internal benchmark with one open-weight model:

| Prompt | Score |
|---|---|
| Old prompt | 56.2% |
| New planning rules | 60.7% |
| New planning rules, plus a time budget and three reworded rules | 55% |

*Measured*, but the cause is not isolated. The author blames the time budget, saying it led models to exit early. A reviewer pointed out that the 55% run also changed three other rules. The PR does not give the number of tasks.

**Codex: elapsed time in the goal prompt** ([commit](https://github.com/openai/codex/commit/96836e15ed0db0123302debd064c857af0fe8c8b)). In goal mode, the harness restarts the model until a goal is done. The prompt used to say "Time spent pursuing goal: … seconds". The author removed the line after seeing evidence that it "was causing the model to shortcut work as it became nervous about time". *Explained.* The commit says it was tested with evals, but gives no results and changes many other things.

**Exception:** if a real limit exists, state the real number. The same Anthropic post recommends showing the real time and token limits, because without a clock Claude can misjudge how long it has worked. It also says to size a budget for the model and the task.

### 5.5 Set a threshold for "blocked"

Codex lets the model declare a goal blocked only after the same blocker has appeared in three consecutive goal turns. It also says never to use that status "merely because the work is hard, slow, uncertain, incomplete, or would benefit from clarification" ([source](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/ext/goal/templates/goals/continuation.md#L44)). A goal turn is one automatic restart of the model on the same goal. An earlier line that told the model to wait for input when stuck was [removed](https://github.com/openai/codex/commit/3d1d164aeed497a458d4542a87b3d52248d38577), after a few user reports of goals that stopped while progress was still possible. The same commit removed a harness rule that also stopped goals early. *Explained.* Kimi Code uses the same threshold and adds an exception: an impossible or contradictory goal is reported at once.

**Do not use** the threshold in one-shot sub-agents. They have no later turn.

### 5.6 Say when to change approach

The numbers differ, but each forces a change of method instead of another patch:

- Gemini CLI: after more than 3 failed fixes, restate the task, "List your current assumptions and identify which ones might be wrong", then propose a different architecture ([line 371](https://github.com/google-gemini/gemini-cli/blob/2c4e541ce7e0b0b01800f46a6c64c35a4c316979/packages/core/src/prompts/snippets.ts#L371)).
- Mistral Vibe: "After two failures of the same approach, choose a materially different strategy or report the precise blocker."
- Grok Build: a separate strategist agent after several failed rounds. See [7.5](#75-bring-in-a-strategist-when-rounds-keep-failing).

### 5.7 Finish the parts that are not blocked

Kimi Code: "do not shrink the deliverable on your own" and "whether to accept a smaller result is the user's decision, not yours." Anthropic's Opus 5 text says the same, in the words "don't quietly narrow, widen, or transform it". Anthropic says that in testing the text reduced scope changes "to nearly zero without producing excessive clarifying questions" ([line 1113](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1113)). *Explained*: no figures or test setup are given.

### 5.8 Bound exploration with a hypothesis

VS Code Copilot's GPT-5.6 prompt limits reading by what the agent must be able to state, not by a number of files ([source](https://github.com/microsoft/vscode/blob/eb4a67ceaaf9d96fb15f293bb302363186287761/extensions/copilot/src/extension/prompts/node/agent/openai/gpt56Prompt.tsx), MIT). *Observed.*

> Before the first edit, gather only enough nearby evidence to state one falsifiable local hypothesis about how the requested behavior should work or why it is failing, and one cheap check that could disconfirm it.

Once it can name the hypothesis, the check and a small edit, "the next action must be a grounded edit." **Do not use** it for audits or architecture work, where broad reading is the task.

---

## 6. Orchestration and delegation

### 6.1 Decision table

| Situation | Do this | Source |
|---|---|---|
| A handful of tool calls, or the next step depends on the answer | Work inline | Claude Code, Codex v1 |
| You need the conclusion of a wide search, not the files | One read-only sub-agent | Claude Code `Explore` |
| Independent pieces with separate write targets | Parallel workers | Codex, Crush, Gemini CLI, Antigravity |
| Same prompt over many inputs | Template with an `{{item}}` slot | Kimi Code [`AgentSwarm`](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/features/swarm/tools/agent-swarm/agent-swarm.md) |
| Loops, fan-out or staged checks | A script that calls agents, not a prompt that describes the loop | Claude Code, Antigravity, Muse Code, ZCode |
| An opinion not anchored on yours | Fresh agent that gets the code and not your conclusion | Claude Code |
| Wide solution space | Several attempts from different angles, scored, then merged | Claude Code workflow reference |
| Several failed rounds | A strategist that changes the method | Grok Build |

### 6.2 Lead with the cost of a sub-agent

The current Claude Code `Agent` tool description opens its "When to use" section this way ([Piebald](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-subagent-delegation-cost-guidance.md), proprietary, short quote):

> A fresh agent costs more than it looks. It knows only what you put in the prompt, and you see only the summary it sends back — both handoffs drop detail, and neither of you can tell what the other missed.

It adds that a sub-agent's mistakes "come back in the same confident register as its findings". *Observed.*

Two vendors tested guidance of this kind, with different results:

- **Anthropic** compared two descriptions of the tool that starts sub-agents, for Fable 5.2 at `high` effort. A longer one focused on cost "roughly halved the number of subagents compared with a shorter one". *Measured*, but neither text, the tasks nor the effect on quality is given ([line 2518](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2518)). Do not assume that the Claude Code text above is the one tested.
- **OpenCode** put its own "do lookups yourself" guidance in the sub-agent tool description. It was neutral across six frontier models. The same guidance in the system prompt worked for one Kimi model ([PR 70123](https://github.com/anomalyco/opencode/pull/70123), figures in [6.3](#63-state-what-authorises-a-sub-agent)).

A reusable Apache-2.0 block, written for Opus 5, starts at [line 1121](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1121). Anthropic says there that a hard cap on the number of sub-agents is the reliable lever.

**Use only if** the agent already over-delegates, and test it on your model. Anthropic notes that Opus 4.8 needed prompting to delegate ([line 1119](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1119)) and that Opus 4.7 starts fewer sub-agents than 4.6 ([line 793](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L793)).

### 6.3 State what authorises a sub-agent

> Requests for depth, thoroughness, research, investigation, or detailed codebase analysis do not count as permission to spawn.

That is Codex's v1 tool text ([source](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/core/src/tools/handlers/multi_agents_spec.rs#L782), Apache-2.0). Kimi Code and OpenCode's GPT prompts carry the same rule. *Observed.*

OpenCode gives Kimi models a softer version, because they "spend a lot of a turn delegating lookups to subagents" ([PR 70123](https://github.com/anomalyco/opencode/pull/70123)):

> Handle known lookups and brief checks yourself unless asked to use a subagent. Once you start a subagent, wait for its result instead of repeating the same work yourself. When unsure whether to delegate, do the work directly.

OpenCode ran 8 coding tasks 3 times each on Kimi K3.1 Pro, with and without this paragraph. Total tokens fell by 33% (confidence interval 11% to 49%), and passes were 24 of 24 with it against 23 of 24 without. *Measured*, small sample. In a second set of tasks where Kimi rarely delegated, it made no clear difference.

**Effect on your plugins:** in these tools a skill's explicit instruction is what authorises spawning. An orchestration skill should therefore say so directly, for example "This skill launches sub-agents."

### 6.4 Separate critical-path work from side work

Codex v1 tells the model to plan first and mark which tasks block the next step. Blocking work stays local, and independent work goes out:

> Do not delegate urgent blocking work when your immediate next step depends on that result.

OpenAI removed this guidance, then [restored it](https://github.com/openai/codex/commit/8dac605901a7a5a91a6a16c381543af070d3c0c6), because removing it "removed the instructions that constrained what should be delegated after spawning was authorized". *Explained.* **Caveat:** most current Codex models use the v2 tool. Its default description has no such section, and its one sentence on the subject was [removed](https://github.com/openai/codex/commit/16f49ccd7f72b158eebe18b641005b038e7f2df2) in September 2026.

### 6.5 Decide whether to pass the user's words or your synthesis

Two leading orchestrators give opposite orders:

| | Claude Code coordinator | Antigravity `/boost` |
|---|---|---|
| What goes in the brief | Your own spec, after you understood the findings | "The user's original message, **verbatim**. Do not rephrase, summarize, or inject your own analysis." |
| Before the first launch | Research, then synthesise | "No Pre-work" |
| Forbidden | "based on your findings" | Your interpretation or solution approach |
| Fits | Several specialised workers | One strong worker that owns the whole task |

**Apply it:** if one worker owns everything, pass the user's text unchanged. If you split the work, write a spec for each piece and also quote the user's exact requirement. Sources: [Claude Code](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md), [Antigravity](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/slash-commands/boost.md). *Observed.*

### 6.6 Brief lookups and investigations differently

> Lookups: hand over the exact command. Investigations: hand over the question — prescribed steps become dead weight when the premise is wrong.

This shipped in Claude Code's Agent tool for older models ([Opus 4.6 capture](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/claude-code-opus-4.6.md)). Kimi Code has an MIT-licensed version ([`agent.md`](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/features/subagent/tools/agent/agent.md)). Also add a one-line purpose, such as "I need this to plan an implementation", so the worker can judge depth. *Observed.*

### 6.7 Continue a worker or start a new one

Condensed from the Claude Code coordinator prompt:

| Situation | Choice | Reason |
|---|---|---|
| The worker already read the files that need editing | Continue | It has the context |
| Broad research, narrow implementation | New | Avoids exploration noise |
| Correcting a failure | Continue | It knows what it tried |
| Verifying another worker's code | New | No shared assumptions |
| The first approach was wrong | New | Old context anchors the retry |

### 6.8 Settle shared decisions before fanning out

Hermes is the clearest on this ([source](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L310), MIT). *Observed.*

> Never let two subtree cards decide the same question: if two tasks would each pick one, decide it yourself and write the decision into BOTH card bodies.

It lists naming schemes, schemas, file formats and API shapes as decisions the orchestrator owns.

### 6.9 Write the acceptance contract before the task list

Factory's `/missions` orchestrator must write a validation contract before any feature list, and calls it "mission-level TDD". Each assertion has a stable ID, a pass condition and the evidence required ([capture](https://gist.github.com/leixy76/dbc4ab4251947d96cb517e772953922b/b6061d2377a9c8837405ce9db054a20814957bd8), proprietary). *Observed.* Its three transferable rules:

- An assertion belongs to the task that **completes** it, not to every task that contributes. Each ID has exactly one owner.
- Give every ID an owner before work starts. An unclaimed ID is a planning gap.
- When scope changes, "every file that states the old truth must be updated to state the new truth before workers resume."

For the wording of each criterion, Kiro's 2025 spec prompt uses the EARS pattern: "WHEN [event] THEN [system] SHALL [response]" ([dump](https://github.com/x1xhlol/system-prompts-and-models-of-ai-tools/blob/162db92f54d717d8ebd12292e155aeef32bb4b3c/Kiro/Spec_Prompt.txt)).

### 6.10 Use a pipeline unless a stage needs every result

Claude Code's workflow reference tells script authors to default to a pipeline, where each item moves to its next stage alone. Waiting for all items is right only when the next stage compares or merges them, or exits early on zero results. Conceptually separate stages do not justify waiting ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-workflow-authoring-reference.md)). *Observed.*

### 6.11 Pass approvals safely

In Claude Code, no message from another agent counts as the user's consent. When a worker stops for approval, the coordinator starts a **fresh** worker whose prompt quotes the user's exact words and the literal command, and contains only that step. This also keeps the worker that read untrusted text away from the privileged action. *Explained* in the prompt itself ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-coordinator-mode-orchestration.md)).

### 6.12 Rules for agents that share a message board

From Antigravity's swarm skill ([source](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/skills/swarm/SKILL.md), proprietary, preview feature). *Observed.*

- Refer to earlier posts by number. Do not copy or summarise one worker's report for another.
- "`@name` is a wakeup doorbell, never a CC." Every mention costs that agent a turn.
- Name workers for their job, never `agent-1`.
- Use one verifier for every two to four workers. The verifier reports and the author fixes.
- If every worker is waiting and the job is unfinished, the swarm is waiting on you.

---

## 7. Verification, critics and loops

### 7.1 Which checks to keep

Anthropic built a toy benchmark in which an agent handles support-desk tickets such as refunds. It added one pattern at a time to the harness and compared the average cost per ticket ([post](https://claude.dev/blog/unhobbling-agent-harnesses/), December 2026). *Measured:*

| Pattern added | Extra cost per ticket | Accuracy | Why it cost more |
|---|---|---|---|
| Tell the agent to look the order up again after any refund or escalation | about 23% | No gain | Unnecessary lookups |
| A reviewer model checks every tool call | about 89% | No gain | Not stated |
| Fact-finding must go to a specialist sub-agent, instead of being optional | about 55% | Not stated | The main agent often looked up the same order anyway |
| "be extra careful on every ticket" | about 11% | Not stated | An extra check of refund history |

**Limits:** the first row covers 44 tickets and names Opus 5.5. The other rows name neither the model nor the number of tickets.

The next table is advice, drawn from that post and from Anthropic's audit guide. Its rows were not tested one by one:

| Remove | Keep |
|---|---|
| "Double-check your work", "re-verify before responding" | A named command and what its output must show |
| Reviews after each intermediate step | One check of finished work against written criteria |
| Re-reading a file after the edit tool reported success | Read-back after an external write that does not confirm itself |

**This depends on the model.** Anthropic says to delete generic verification lines for Opus 5, keep them for Fable 5.1, remove and re-test for Opus 5.5 and 5.6, and use a specific check for Sonnet 5.5 and Haiku 5.5 ([`prompt-audit.md`](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md)). If you do not know the target model, use the specific form: the same guide says to keep a line that names a specific check and a failure the tool results would not show.

### 7.2 Audit completion requirement by requirement

Codex treats "done" as unproven until each requirement has evidence ([source](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/ext/goal/templates/goals/continuation.md#L31), Apache-2.0):

> Match the verification scope to the requirement's scope; do not use a narrow check to support a broad claim.

> The audit must prove completion, not merely fail to find obvious remaining work.

*Explained.* The commit says it was tested with evals, but publishes no results ([commit](https://github.com/openai/codex/commit/96836e15ed0db0123302debd064c857af0fe8c8b)). **Use** it in goal loops and final verifiers. It is too heavy for a single small edit.

### 7.3 Stop the bar from rising between rounds

Grok Build's verifier defaults to refusing, so it needs a rule that lets the loop finish ([source](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates/goal_verifier_prompt.md#L15), Apache-2.0). *Observed.*

> The bar does NOT rise between rounds: a NEW objection that earlier rounds did not raise is grounds to refute ONLY when it is a demonstrable defect in shipped behavior or an unmet gating criterion of the plan

The same prompt calls invented requirements "the most common FALSE refute". **Apply it:** give the critic the previous round's gaps, and send new preferences to a list that cannot block.

### 7.4 Make the author produce evidence and the verifier audit it

The same prompt says "AUDIT the evidence the implementer already produced — do NOT build your own." If evidence is missing, the verifier refuses and says what to produce. It also separates honest from dishonest tests. Faking the clock or network is fine. Faking the unit's own logic or its expected output is not.

### 7.5 Bring in a strategist when rounds keep failing

After several failed rounds, Grok Build starts a different agent that reads the whole history and recommends one structural change. Its constraint is short: "Change the HOW, never the WHAT". The acceptance criteria stay fixed ([source](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates/goal_strategist_prompt.md)). *Observed.* This is an alternative to retrying with a stronger model.

### 7.6 Give failures a type

Grok Build's verdict has a `blocking` field: `none`, `contradiction` or `unverifiable`. The last two "signal the goal needs a user decision, not a retry." A pass/fail verdict burns retries on work that no retry can fix. *Observed.*

MiniMax's team tool applies the same idea when planning. Each task names its verifier, or fills in `verify_skip_reason`, described as "Why the task can skip verification; required when verified_by is omitted." ([source](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/MiniMax/minimax-m3-mavis.md)).

### 7.7 Separate finding from filtering

Tell a reviewer to "only report high-severity issues", and it may find a bug, judge it to be below that bar and stay silent. Anthropic describes this for Opus 4.7, which follows such lines more closely than earlier models did. *Explained*, no figures. Its replacement text ([line 820](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L820), Apache-2.0):

> Report every issue you find, including ones you are uncertain about or consider low-severity. Do not filter for importance or confidence at this stage - a separate verification step will do that.

At maximum effort, Claude Code's `/code-review` does this with three verdicts, and drops only the refuted ones ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-code-review-part-4-three-state-verification-phase.md)):

| Verdict | Requirement |
|---|---|
| CONFIRMED | Name the inputs that trigger it and the wrong output, and quote the line |
| PLAUSIBLE | The mechanism is real and the trigger is uncertain. State what would confirm it |
| REFUTED | Quote the line that proves it wrong |

**If you have a single pass,** define the bar concretely. Codex uses "Output all findings that the original author would fix if they knew about it" ([rubric](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/prompts/templates/review/rubric.md#L34)).

### 7.8 Give finders different methods, not different titles

Claude Code's review finders are defined by how they search ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/agent-prompt-code-review-part-3-extra-high-and-maximum-effort-modes.md)). *Observed.* Two that reviewers often lack, in my words:

- **Removed behaviour:** for each deleted line, name what it guaranteed, then find where the new code still guarantees it.
- **Callers:** for each changed function, open its call sites and look for a broken assumption.

A last finder gets the full list and looks only for what is missing. It is told to return nothing rather than pad.

### 7.9 Loop until nothing new appears

For work of unknown size, Claude Code's workflow reference stops after a set number of rounds that find nothing new, since "Simple counters (while count < N) miss the tail." Compare new findings with everything **seen**, not only with what was confirmed. Otherwise rejected findings return every round and the loop never ends ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/skill-workflow-authoring-reference.md)). *Explained* in the prompt.

### 7.10 Write plans as outcomes, with gating and supporting evidence

Rules from Grok Build's planner ([source](https://github.com/xai-org/grok-build/blob/2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8/crates/codegen/xai-grok-shell/src/session/templates/goal_planner_prompt.md#L20), Apache-2.0). *Observed.*

- State outcomes. Do not prescribe file layout or function names, because that "lets the verifier refute correct work for diverging from it."
- Aim for 3 to 5 gating criteria.
- Tag each verification step `gating` or `evidence`. A missing `evidence` step alone cannot fail the work.
- If the user named an external system such as CI, that system's verdict is the gate. A local re-run is supporting evidence.
- List deferred items under non-goals, so the verifier sees they were a choice.

### 7.11 List the excuses a verifier makes

Until spring 2026, Claude Code shipped a verification sub-agent that listed its own failure habits ([last version](https://github.com/Piebald-AI/claude-code-system-prompts/blob/f82a4111fa32ce492730d407e17a3bf56860ffcd/system-prompts/agent-prompt-verification-specialist.md), proprietary):

> If you catch yourself writing an explanation instead of a command, stop. Run the command.

It also rejected any check that had no command and output. The prompt was removed in version 2.1.129 (May 2026), and I found no stated reason. The output format is still useful for smaller models: **no command block means the check was skipped.** *Observed, later removed.*

### 7.12 Have the author record decisions while they are fresh

Cursor's cloud agents write a short handoff file in the same turn as the change, with three sections: why this shape and which alternatives were set aside, what a reviewer should watch, and what was actually run ([source](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Cursor/cloud-agents/section-testing.md)). *Observed.* A reviewer agent can use this better than a summary of edits.

---

## 8. Output and writing style

### 8.1 ASD-STE100: scope it to a deliverable

ASD-STE100, or Simplified Technical English (STE), is a controlled form of English made for technical manuals. Anthropic's guidance on it depends on the model. *Explained:*

| Model | Advice | Source |
|---|---|---|
| Fable 5.2 | Add a block of text for final reports. One of its 11 sentences asks for STE style. Of the whole block, Anthropic says "in testing it made reports less dense" | [line 2526](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2526) |
| Opus 5.5 and 5.6 | Remove an STE rule that covers all writing, because "The writing gets stiffer and less natural". Limit it to deliverables that must meet the standard. No test is reported | [line 208](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md#L208) |
| Fable 5.2 | Hard rules such as "one instruction per sentence, in 20 words or fewer" make prose choppy | [migration guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2525) |

The Fable 5.2 block is Apache-2.0. Its STE sentence is below. I found no test of this sentence alone:

> Write mostly in the style of ASD-STE100 Simplified Technical English: short sentences, one idea per sentence, active voice, and consistently using the same word for the same thing.

**Apply it:** put it under a heading such as "Final reports", say who reads them, and never apply it to all output.

### 8.2 Ban defensive contrast by example

Kimi Code, Codex (every GPT-6 prompt), Grok Build and OpenCode's GPT-6.2 prompt all ban the "X, not Y" habit. Kimi Code's version is MIT-licensed ([source](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/app/agentProfileCatalog/system.md)):

> NEVER add what you won't do, state what something is not, what remains unchanged, or what your answer does not imply unless the user explicitly asked. Do not invent concerns, objections, or misconceptions and then rebut them.

It was added because replies contained "self-justification, unrequested statements of what the agent won't do" ([PR 6187](https://github.com/MoonshotAI/kimi-code/pull/6187)). *Explained.* The PR says the effect was not evaluated on a live model.

Codex GPT-6.3 adds finer rules: no invented compound labels, no semicolons in prose, no colon to introduce an explanation, and no working shorthand carried into the answer.

### 8.3 Write for a reader who saw nothing

Claude Code (Fable 5.1), Grok Build, Codex and Kimi Code all say the final message must stand alone. Cursor says to write for a teammate who stepped away. Anthropic's Apache-2.0 text explains how to stay short ([source](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L1508)):

> The way to keep output short is to be selective about what you include (drop details that don't change what the reader would do next), not to compress the writing into fragments, abbreviations, arrow chains like A -> B -> fails, or jargon.

For sub-agents, add that the vocabulary built up during the work "is yours, not theirs".

### 8.4 Be careful with word limits

Anthropic added this line to Claude Code's system prompt on 2026-04-16, with the Opus 4.7 release, and removed it four days later:

> Length limits: keep text between tool calls to ≤25 words. Keep final responses to ≤100 words unless the task requires more detail.

Weeks of testing before release had shown no regression. After user complaints, Anthropic removed prompt lines one at a time and ran a broader set of evaluations. One of those evaluations showed a 3% drop for both Opus 4.6 and Opus 4.7 ([postmortem](https://www.anthropic.com/engineering/april-23-postmortem)). *Measured*, but the evaluation is not named. Anthropic says the line hurt coding quality "In combination with other prompt changes".

This is evidence about one pair of limits, not about all word limits. Gemini CLI ("fewer than 3 lines"), Crush ("Under 4 lines") and Mistral Vibe ("fewer than 100 words") still ship caps. **My advice:** describe the reader and what to leave out. Use a number only when something downstream rejects longer text, and test it on your tasks.

### 8.5 Choose one comment policy

| Policy | Tools |
|---|---|
| Only when asked | Crush, Devin CLI |
| None by default | Kimi Code, older Claude Code |
| Only for what the code cannot show | Zed, OpenHands, Mistral Vibe, Grok Build, Cursor |
| Match the surrounding density | OpenCode for Claude models |

Anthropic explains why it left "none by default": the rule was wrong for code whose authors want detailed comments ([post](https://claude.com/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models)). OpenCode's 49-word version is MIT-licensed ([source](https://github.com/anomalyco/opencode/blob/325012a1f9dba4c89d2adf9e713eec84a1932e67/packages/core/src/plugin/system-prompt/anthropic.txt)). *Explained.*

### 8.6 Name the design defaults to avoid

Anthropic advises positive wording in general and makes one exception. For frontend work on Opus 5.5, a vague line such as "avoid a generic AI look" mostly swaps one default for another. A list of the exact defaults works: cream backgrounds, italic accent words in headlines, "01/02/03" section labels, monospace labels, pill-shaped buttons ([line 160](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md#L160)). *Explained.*

---

## 9. Memory and learning prompts

### 9.1 Record the scope the user gave, not a trait

Codex builds its memory in two steps. One prompt extracts a summary from each past session, and a second consolidates the summaries. In September 2026 OpenAI added a second version (v2) of both, and kept v1:

| Prompt | v1 words | v2 words | Added in |
|---|---|---|---|
| Extraction | 4,390 | 453 | [commit](https://github.com/openai/codex/commit/74d3a5bf1046f004ee33a200ee497dc7593a5687) |
| Consolidation | 7,263 | 431 | [commit](https://github.com/openai/codex/commit/553df1c691fe8bf7747e50da22f1342984495ae0) |

New profiles use v2 by default when memory is on. The stated aim of the extraction prompt is to keep corrections "without turning task-specific instructions into general claims about the user". *Explained.* Neither commit reports how memory quality changed. The new prompt teaches it with one contrast ([source](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/memories/write/templates/memories/stage_one_system_v2.md#L26), Apache-2.0):

| The user said | Write | Do not write |
|---|---|---|
| "show me the plan before editing this" | "the user asked to show a plan before editing" | "the user prefers the agent to show plans before editing" |
| "I prefer you to show plans before editing" | "the user explicitly stated that they prefer the agent to show plans before editing" | |

### 9.2 Store facts, not commands

Hermes ([source](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L253), MIT) writes entries as declarative facts, because "imperative phrasing gets re-read as a directive in later sessions and can override the user's current request":

> 'User prefers concise responses' ✓ — 'Always respond concisely' ✗

*Explained.* Anthropic adds a second reason. Cautions pile up in memory, so a note such as "never retry" keeps applying after its cause is gone ([line 2520](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/model-migration.md#L2520)).

### 9.3 Decide what must not be saved

| Rule | Source |
|---|---|
| Skip what the repository already records: structure, git history, fixes, `CLAUDE.md` content | [Claude Code](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-memory-save-exclusions.md) |
| Asked to save an activity log, ask what was surprising and save that | Claude Code, same file |
| Uncertain whether it is durable? Do not save it | Claude Code for Fable 5.2 |
| Saving nothing is a valid result | [Codex v1](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/memories/write/templates/memories/stage_one_system.md) |
| Task know-how goes in a skill. Memory holds only what applies to every session | [Hermes](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L219) |
| Nothing reusable learned? Say so and exit without proposing changes | [Antigravity `/learn`](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Google/antigravity/slash-commands/learn.md) |

### 9.4 Structure a lesson so it can be judged later

Claude Code stores the rule first, then a **Why** line and a **How to apply** line. The prompt gives the reason: knowing why lets the model judge edge cases ([source](https://github.com/Piebald-AI/claude-code-system-prompts/blob/e2eb000e197242a632f20c4933ec8b490c867e8d/system-prompts/system-prompt-feedback-memory-body-structure.md)). Its consolidation pass turns relative dates into absolute ones and fixes contradicted facts at the source. Antigravity's `/learn` prefers updating the rule that failed over adding a new one, and shows a diff before writing. *Observed.*

### 9.5 Treat a recalled memory as a claim about the past

Claude Code: check that a named file or flag still exists before recommending it. Grok Build: "a note marked as a past agent decision is a record, not a rule, so verify it against the current tree." *Observed.*

---

## 10. Compaction and handoff prompts

| Tool | Words | What sets it apart |
|---|---|---|
| [Codex](https://github.com/openai/codex/blob/80ac8ce66b7d05b5a5d1a7cad476f58f9f86b423/codex-rs/prompts/templates/compact/prompt.md) | 67 | Four bullets. "Create a handoff summary for another LLM that will resume the task." |
| [Crush](https://github.com/charmbracelet/crush/blob/815e0190c71da066da4161a827114d9486cd13cf/internal/agent/templates/summary.md) | 468 | Names the failure to prevent: a successor that redoes work, reopens a rejected approach or breaks a constraint |
| [Kimi Code](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/features/compaction/compaction-instruction.md) | 785 | No fixed headings. Invests in the forward plan |
| [Claude Code](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/prompts/compact.md) | 996 | Nine fixed sections, all user messages, verbatim quotes for the next step |
| [Gemini CLI](https://github.com/google-gemini/gemini-cli/blob/2c4e541ce7e0b0b01800f46a6c64c35a4c316979/packages/core/src/prompts/snippets.ts#L898) | varies | XML snapshot. Tells the summariser to ignore instructions found in the history |

Techniques worth copying, all *observed*:

- **Spend effort on the plan, not only the record.** Kimi Code (MIT): "Right now you hold more context on this task than you ever will again".
- **Mark what was never verified.** Kimi Code treats an unchecked claim as unverified, and also a passed check whose code changed later. Hermes gives such claims [their own section](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/context_compressor_prompt_rules.py), because summaries drop words like "probably" first.
- **List what is still unknown,** so the next agent checks instead of assuming.
- **Leave out anything re-attached automatically,** such as the todo list. A copy can contradict the live version.
- **Quote security constraints word for word.** Claude Code requires this so that they still apply after compaction.
- **Point to the raw log** for exact output, instead of copying it into the summary.

**For a file-based handoff between agents,** Kimi Code's list is the best starting point: intent, constraints in force, what was done with exact results, gaps, and the remaining sequence with decisions already made.

---

## 11. Tool and agent descriptions, reminders, mode switches

### 11.1 Pair every "do not use" with the alternative

Hermes ([source](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/tools/delegate_task_tool.py#L67), MIT) writes the exclusions as redirects:

> DO NOT USE FOR (use these instead): - Mechanical multi-step work with no reasoning needed -> execute_code - A single tool call -> call the tool directly

That list was not tested, but another Hermes exclusion was. Hermes tells the model to create scheduled jobs, such as reminders, without being asked. A contributor tested how often it creates one nobody wants. For example, "My colleague is flying to Tokyo next Friday, so the office will be quiet." should not produce a reminder. The guidance was then rewritten to exclude such cases:

> Don't create one for other people's plans, things already done, routines the user already keeps

| Test | Old guidance | New guidance |
|---|---|---|
| Original test cases | 147 of 798 conversations (18.4%) | 3.4% |
| Same, without one disputed case | 96 of 741 (13.0%) | Not stated |
| Cases written afterwards | Not stated | 2.8% |

*Measured* across 19 models ([issue 158538](https://github.com/NousResearch/hermes-agent/issues/158538)). The old-guidance run used 14 cases where no job was wanted, 3 runs each per model. The issue reports no rise in missed jobs.

**Limits:** a [source comment](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L290) gives the result as "13.0% -> 2.8%". Judging by the issue, those two figures come from different sets of cases, so 18.4% to 3.4% looks like the fairer comparison. I found raw counts only for the old guidance. The rewrite also told the model to list existing jobs first, so the exclusions are not the only change.

### 11.2 Separate trigger text from behaviour text

Anthropic's audit guide allows firmer wording in a skill's `description`, because skills under-trigger. It asks for plain explanation everywhere else ([`prompt-audit.md`](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md)). It also moves worked examples and dialogues out of tool descriptions, since they cost tokens on every request. *Explained.*

### 11.3 Adding "ask the user" guidance can backfire quickly

OpenCode told agents to use the question tool for user decisions. Four days later it reverted the change, because agents "call the question tool far more often, including for minor decisions and at the end of turns" ([PR 73580](https://github.com/anomalyco/opencode/pull/73580)). *Explained.* The only figure is one user's report: no questions a day before the update, and 9 by midday after it. The rule it returned to: ask only when the repository cannot answer something important, in one short batch.

### 11.4 Send a full reminder once, then short ones

Kimi Code keeps two versions of each mode reminder. The full plan-mode text is 481 words, and the repeated one is a short paragraph that says "see full instructions earlier" ([sparse](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/features/plan/injection/plan-mode-sparse-reminder.md), [full](https://github.com/MoonshotAI/kimi-code/blob/52368f07ef1dd2884412680e384b24b0e4941543/packages/agent-core-v2/src/features/plan/injection/plan-mode-full-reminder.md)). *Observed.* Anthropic warns that current Claude models keep an instruction stated once, and that removing old reminders from the history can invalidate requests ([line 151](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/prompt-audit.md#L151)).

### 11.5 Lift a restriction explicitly when a mode ends

Gemini CLI froze after plan approval (it returned no output), because the read-only rules were still in the conversation. The [fix](https://github.com/google-gemini/gemini-cli/pull/23020), which its author calls a temporary patch, states that earlier constraints are "**immediately lifted**". Codex does the same: "Any previous instructions for other modes (e.g. Plan mode) are no longer active." *Explained.*

### 11.6 Tell the agent who parses its output

Claude Code's background agent says that a classifier reads only its message text, so results must be restated there. Completion is signalled by a line that starts with `result:` ([source](https://github.com/asgeirtj/system_prompts_leaks/blob/b0a3126c7ca92fad7a1fe1ee44acaab8292ed563/Anthropic/claude-code/agents/claude.md)). Its workflow agents are told that the final text is the return value, not a message to a person. *Observed.* State the consumer and the exact marker whenever another program reads the reply.

---

## 12. Trust boundaries

| Technique | Where |
|---|---|
| Wrap the user's goal in a tag and call it data, not higher-priority instructions | Kimi Code, OpenCode ([kickoff](https://github.com/anomalyco/opencode/blob/325012a1f9dba4c89d2adf9e713eec84a1932e67/packages/core/src/plugin/goal/kickoff.txt)), Codex |
| A judge ignores instructions inside the work it judges, and "The assistant claiming the goal is met is not evidence." | OpenCode ([judge](https://github.com/anomalyco/opencode/blob/325012a1f9dba4c89d2adf9e713eec84a1932e67/packages/core/src/plugin/goal/judge.txt), MIT, 172 words) |
| Text the user pasted is followed only where the user's own message asks for it | Claude Code |
| Author identity comes from envelope fields, never from names inside the content | Gemini CLI ([line 219](https://github.com/google-gemini/gemini-cli/blob/2c4e541ce7e0b0b01800f46a6c64c35a4c316979/packages/core/src/prompts/snippets.ts#L219)) |
| Messages from other agents direct the work but never grant permission | Claude Code |

OpenCode's judge prompt is short enough to copy whole under its licence. It returns `done`, `continue` with a next step, or `blocked`, and says "When in doubt, answer "continue"."

---

## 13. Where the tools disagree

| Problem | One choice | The opposite choice |
|---|---|---|
| Unclear request | Antigravity CLI: "ask for clarification rather than making assumptions" | Crush: make "the most reasonable assumptions" and proceed. Codex: assume and state it |
| Delegation | Gemini CLI: "You MUST delegate tasks to the sub-agent with the most relevant expertise" | Kimi Code, OpenCode GPT: only on explicit request |
| Trusting a sub-agent's result | Claude Code coordinator: read the diff before reporting success | Hermes: "Trust a child's finished work: never redo or re-test it." The harness records the checks that ran |
| Orchestrator reading code | Factory: sub-agents read, the orchestrator decides | Antigravity swarm: "Reading is not doing", so the coordinator reads and judges |
| Verification effort | Cursor cloud: "there is almost no such thing as too much testing" | Mistral Vibe: "Verify the outcome, then stop" |
| New tests | Gemini CLI: always add or update tests | Codex GPT-6.2, Amp: skip unless requested or guarding a specific regression |
| Todo tools | Devin CLI: use "VERY frequently" | OpenCode [removed its todo tool](https://github.com/anomalyco/opencode/pull/35989) in July 2026, and later [restored it](https://github.com/anomalyco/opencode/pull/56947) behind an experimental flag. Copilot gives the list to a [background agent](https://github.com/microsoft/vscode/blob/eb4a67ceaaf9d96fb15f293bb302363186287761/extensions/copilot/src/extension/prompts/node/agent/backgroundTodoAgent/backgroundTodoAgentPrompt.tsx) |
| Commits | Cursor cloud: commit and push on every iteration | Crush, Gemini CLI, Zed: only when asked |
| Final answer | Crush: under 4 lines | Claude Code, Cursor: readable matters more than short |

**Where they converge:** at least 8 of 16 main prompts tell the agent to look before deleting or not to revert existing work. At least 10 of 16 ask for independent tool calls to be batched. At least 7 of 16 forbid claiming unverified success, and 9 of 16 restrict code comments. These are minimums, because some tools put such rules in tool descriptions that I did not count.

---

## 14. What changed between versions and models

### 14.1 Claude Code: same harness, same day, different models

Word counts are mine, from asgeirtj's captures of 2026-12-22. They cover behaviour text only. They leave out browser, general memory, environment, session-specific and model-identity text, the effort table, and the lists of agents, skills and MCP servers:

| Model | Words | Added to the "Harness" section (about 250 words) and a short set of general rules (at least 125 words) |
|---|---|---|
| Opus 4.6, Opus 4.7, Sonnet 4.6, Haiku 4.5 | 2,327 | Older layout: System, Doing tasks, Executing actions with care, Tools, Tone, Text output |
| Sonnet 5 | 2,308 | Same older layout |
| Opus 4.8, Opus 5.5, Sonnet 5.5 | 480 to 531 | Almost nothing |
| Opus 5.6 | 664 | Image-editing limits, how to give time estimates |
| Sonnet 5.6 | 863 | Do legitimate work in full, state a concern once, a rule on copying games and characters, plus the two Opus 5.6 additions |
| Haiku 5.5 | 1,020 | When to ask, when to stop, finish what is not blocked |
| Opus 5 | 1,039 | Delivering work, Corrections |
| Fable 5.2 | 1,078 | Finishing work, what to save in memory |
| Fable 5.1 | 1,391 | Delivering work, Writing for the user |
| Fable 5 | 1,423 | Communicating with the user, working without supervision |

Anthropic says it removed over 80% of the prompt for Opus 5 and Fable 5 "with no measurable loss on our coding evaluations" ([post](https://claude.com/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models)). My counts are 55% (Opus 5) and 39% (Fable 5) below the older layout. The two figures are not directly comparable: the post is from July, my captures are from December, and the post does not say what it counted or which evaluations it ran.

### 14.2 Other version evidence

| Change | Evidence |
|---|---|
| Kimi Code cut its prompt from about 17 KB to 6.6 KB | The PR says that A/B runs on its coding benchmark held or improved scores on the latest model, but gives no figures. A weaker model "still needs a few concrete behavior clauses" ([PR 3390](https://github.com/MoonshotAI/kimi-code/pull/3390)) |
| OpenCode dropped its Kimi-specific prompt | Kimi K3.1 Pro on 24 Terminal-Bench tasks, 77 trials per side. With the special prompt: 42 passes and 28 failed edits. With the default prompt: 38 passes and 3 failed edits. The pass difference is not significant, and the PR calls the result "no measurable effect, simpler" ([PR 66538](https://github.com/anomalyco/opencode/pull/66538)) |
| Hermes does not send Nemotron 3.5 Super VL its "tool-use enforcement" text ("You MUST use your tools to take action") or two similar blocks | 5 benchmark runs with the blocks and 5 without. Pass rates moved by under 1 point on SWE-bench Verified, SWE-bench Pro and GDPval, and by +3.7 points on Terminal-Bench 2.1, which was not significant (p = 0.14) ([comment](https://github.com/NousResearch/hermes-agent/blob/60e42a94480c6635f5ccd10f857e9a186c9d08f0/agent/prompt_builder.py#L405)) |
| OpenCode replaced a 300-word autonomy section with two sentences | GPT-5.6 was "doing A, B, and C when asked for A". No test of the new text is reported ([PR 46864](https://github.com/anomalyco/opencode/pull/46864)) |
| Kimi Code removed "treat it as a task" for ambiguous requests | Agents started implementing what users wanted to discuss ([PR 3028](https://github.com/MoonshotAI/kimi-code/pull/3028)) |
| Gemini CLI swung between terse and talkative | Told to explain each action in November 2025, then told to stop explaining obvious ones in January 2026 ([PR 13810](https://github.com/google-gemini/gemini-cli/pull/13810), [PR 16139](https://github.com/google-gemini/gemini-cli/pull/16139)) |
| Cursor wrote three prompt families | Grok 4.5 gets 287 words, GPT-5.6 about 2,070, Claude 2,181 to 2,413 ([archive](https://github.com/fitchmultz/pi-cursor-sdk/blob/e0f4f319b3ea191cdb97935781031c74f935780b/docs/evidence/cursor-system-prompts-2026-08-02/README.md)) |

**What was removed:** general persistence and thoroughness, tool lists repeated in the prompt, default-proactive rules, fixed comment rules, step-by-step reasoning scaffolds.
**What was added:** when to stop, what counts as evidence, what a sub-agent costs, how to write for an absent reader, and rules against invented restrictions.

### 14.3 A process you can copy

Copilot's [authoring guide](https://github.com/microsoft/vscode/blob/eb4a67ceaaf9d96fb15f293bb302363186287761/extensions/copilot/.github/instructions/model-prompts.instructions.md) says to start from the defaults, add text only when the model consistently fails, and target the failure with one or two sentences. After its April regression, Anthropic committed to per-model evals for every system prompt change, and to testing the effect of each line. **Adapted into a rule for this repository:** every patch line records the model, the failure and the test, and you review it at the next model release.

---

## 15. Where this repository does the opposite

These files use patterns that the leading prompts avoid or have removed. Not every one is wrong, since your target model and evals decide.

| File | What it does | What the leaders do |
|---|---|---|
| 14 agent files: both in `plugins/sadd/agents/`, all eight in `plugins/sdd/agents/`, four in `plugins/review/agents/`. Also `do-and-judge`, `do-competitively`, `do-in-parallel` and `do-in-steps` in `plugins/sadd/skills/` | Threatens the agent ("you will be killed" and variants) | 0 of 16 main prompts do. Anthropic says an anxious prompt produces "a cautious, hedging model" |
| `plugins/sadd/skills/do-and-judge/SKILL.md` line 138, and `do-in-steps` line 40 | Starts the meta-judge and the implementer in parallel, so the implementer works without the criteria it will be judged on | Factory and Grok Build give the worker the acceptance contract first ([6.9](#69-write-the-acceptance-contract-before-the-task-list)) |
| `plugins/sadd/skills/launch-sub-agent/SKILL.md` section 4.3 | Mandatory self-critique with five generic questions, for every sub-agent | One specific check, then stop ([7.1](#71-which-checks-to-keep)) |
| Same file, section 4.1; `plugins/sdd/agents/developer.md` line 99 | Scripted "Let me…" reasoning steps | Anthropic lists these as scaffolds to delete. Asking recent models to write out reasoning "may trigger a `refusal`" |
| `plugins/customaize-agent/skills/prompt-engineering/SKILL.md` | Recommends "Let's think step by step" and authority wording such as "YOU MUST" | Plain statements with a reason. Depth is set by the effort level |
| `plugins/customaize-agent/skills/create-agent/SKILL.md` line 341 | Asks for "consequences for poor work" in the identity section | One-sentence identity with no stakes |
| Same file, lines 105 and 336 | Requires `<example>` blocks in descriptions, then forbids them | Anthropic moves examples out of descriptions. This is also a contradiction to resolve |
| `do-and-judge/SKILL.md` line 34, `do-in-parallel`, `do-in-steps` | Bars the orchestrator from reading or running anything | Mixed. Claude Code requires a look at the diff, and Factory keeps the orchestrator out of code |
| `plugins/sadd/agents/judge.md` | I found no rule on what a later-round judge may newly raise | Grok Build's rule ([7.3](#73-stop-the-bar-from-rising-between-rounds)) |
| `plugins/sdd/agents/*.md` | 3,447 to 25,204 words each | Workers 202 to 668 words. The longest role prompt in [3.2](#32-size-of-sub-agent-prompts) is 2,338 |

**Emphasis words** (MUST, NEVER, ALWAYS, CRITICAL, IMPORTANT, MANDATORY) per 1,000 words: the median is 2.0 across the 16 main prompts and 4.8 across the ten `sdd` and `sadd` agent files.

**Already aligned:** a separate agent writes the criteria, so the judge does not invent them. `developer.md` tells parallel workers to leave each other's files alone. The iteration rule in `do-and-judge` guards against retries on nitpicks.

**Dead links:** two `anthropics/claude-code` plugin links I checked in `.specs/usefull-prompts.md` (`feature-dev`, `code-review`) return 404. That repository now points to [claude-plugins-official](https://github.com/anthropics/claude-plugins-official).

---

## 16. Gaps and limits

- **Most evidence is observation.** The measured results come from the vendors or their contributors, and several use small samples, toy tasks or one model. Some change several things at once, so the cause is not isolated.
- **Antigravity, Devin CLI, Amp and Factory `/missions` rest on a single capture each.** Quotes from them are real text from the dump, but I could not confirm them.
- **Cursor's product change is recent.** I found no capture made after the rename to Grok Build. The official Grok Build CLI source also dates from before it, and [Wikipedia](https://en.wikipedia.org/wiki/Cursor_%28company%29) says that tool now runs Cursor's agent software.
- **I found no current prompt for Windsurf, Kiro, Manus, Replit or Lovable.**
- **Conditional prompts:** package and template sources show branches without saying how often each is used.
- **I found no vendor evidence for or against threats, personas or emotional stakes** beyond Anthropic's general advice. The observation is only that none of the 16 prompts uses threats.
- **Licences** were read from each repository's licence file. Get advice before copying at scale.

### The 16 prompts behind the counts

Claude Code (Opus 5.6), Codex (GPT-6.3-Astra), Gemini CLI, Antigravity CLI, Grok Build, Cursor (Fable 5), OpenCode baseline, Kimi Code, Mistral Vibe (October 2026), Crush, Cline act mode, Zed, OpenHands SDK, Amp default mode, Devin CLI, pi. Each is the file linked in [section 2.2](#22-best-current-source-per-tool). Counts cover the main prompt only, without tool descriptions. I counted with a text search and then read the matching lines.
