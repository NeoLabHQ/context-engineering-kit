---
paths:
  - ".specs/research/**"
  - ".specs/resources/**"
---

# Explain Research Findings with Examples, Citations and Limits

When citing a study in a document or an answer, a reader who has not opened the paper must be able
to tell what was tested. A number without the setup behind it ("65% vs 16%") cannot be understood,
checked or applied.

For each study you cite:

1. **Say what was tested** in plain words, before any number. Define the paper's own terms.
2. **Show it** with a short example of the actual rule, prompt or code. Label it if you adapted it.
3. **Link each claim to its own source**, not a shared source list at the end of the section.
4. **Give raw counts and conditions**: `371 of 572 files (65%)`, the model, the kind of tasks.
5. **State the limits**: what the study did not test, and which advice is your inference.

Take these from the paper's text, not from its abstract or a summary of it.

## Incorrect

The reader cannot tell what "a comment rule" or "per-function rule" is, or which source supports
which number. "Measured twice" is also wrong: only the first study compared the two rules. Nothing
says that the recommended fix was never tested.

````markdown
### 4.4 Make a rule fire once, or automate it

**Do.** Convert "for every function" into one step at the end, a script, or a lint rule.

*Adapted*:

```text
Before you report, run `scripts/check-docstrings.sh` once and fix every line it prints.
```

**Why.** Measured twice.

- Same model, same tasks: a comment rule that applied once per file was followed in 65% of files. A docstring rule that applied to each function was followed in 16% of functions (Qwen3.6-35B).
- In 1,650 Claude Code sessions, the odds of following a per-function rule fell about 5.6% with each further function written. The typical first miss was at the fourth function (mainly Sonnet 4.6, same direction on Opus 4.6).

Sources: [Notary-gated loop](https://arxiv.org/html/2611.29727), [Factorial study of instruction adherence](https://arxiv.org/pdf/2605.10039)
````

## Correct

````markdown
### 4.4 Make a rule fire once, or automate it

**Do.** Convert "for every function" into one step at the end, a script, or a lint rule.

*Adapted*:

```text
Before you report, run `scripts/check-docstrings.sh` once and fix every line it prints.
```

**Why.** Agents often miss a rule they must remember again for every item. Two studies planted a
trivial dummy rule in the agent's prompt, then checked the diff to see whether it was followed.

**Study 1: per file vs per function** ([Notary-gated loop](https://arxiv.org/html/2611.29727)).
An agent (Qwen3.6-35B) fixed issues in Python repositories with one of two rules:

- Per file: put one comment above the first changed line of each existing `.py` file you modify.
- Per function: start the docstring of every function you add or modify with `Changed:`.

```python
# Changed: handle empty input          <- per-file rule: once, however much you edit
def parse(x):
    """Changed: handle empty input"""  <- per-function rule: needed here
def render(x):
    """Changed: support unicode"""     <- and again here
```

| Rule | Followed | PRs with no misses |
|---|---|---|
| Per file | 371 of 572 files (65%) | 42% |
| Per function | 130 of 789 functions (16%) | 2% |

**Study 2: decline within a session** ([Factorial study](https://arxiv.org/pdf/2605.10039)).
In 1,650 Claude Code sessions (mainly Sonnet 4.6), the agent had to start every new or modified
TypeScript function with `// @tracked`:

```ts
function getUser() {
  // @tracked
}
```

On average, each further function written lowered the odds of compliance by 5.6% (odds, not
percentage points; the decline was not steady). In the 66% of runs that had a miss, the median
first miss was at the fourth function.

**Limits.** Only study 1 compares the two frequencies. It used one local model and two
repositories, and its authors call the per-function test exploratory. Neither study tested a script
or a final step: that advice is our inference.
````
