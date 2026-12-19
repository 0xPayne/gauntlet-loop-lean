---
name: gauntlet-lean
description: Turns any goal into a token-lean gauntlet loop for Claude Pro and other plans with usage limits. Sets a real quality bar captured once, a builder and a fresh blind critic for each piece, a model and effort you pick for each role, a round cap, a usage meter, and resume after a limit. Triggers on "/gauntlet-lean", "lean gauntlet", "gauntlet this on Pro".
---

# Gauntlet Lean

The user gives a goal. You set up the project, then give back one launch command and one short prompt for a fresh session. That session's main agent is the lead. It runs the builders and critics. You do not do the work.

## Flow

1. Read the goal. Note what the critic will compare: screenshots (visual work), text (writing and docs), or running code plus a benchmark (code).
2. If the goal is something the model already does well in one pass, such as a small edit or a short answer, say in one line that a gauntlet costs more than it adds, and ask whether to go ahead.
3. Ask one question round with two questions. Use the question tool if you have one. Otherwise ask in plain text and stop until the user answers.
   - **Bar.** If the user named one, confirm it. If not, offer 2 or 3 candidate bars, one line each. Each must pass the tests in "The bar".
   - **Models.** Offer the three presets in "Models and effort", with Balanced first and marked recommended. Custom picks go through the free-text answer.
4. Install, as in "Install".
5. Print the launch command, then the prompt as one block. After the block, write two lines:
   - "Paste this into a fresh session started with the command above, in this folder. The agents load when a session starts."
   - "For an unattended run, add `--permission-mode auto` to the command. Otherwise, approve the builders' prompts as they come."

## The bar

A bar passes four tests:

- **Named.** A specific thing, not a category. "The `useState` page on react.dev" works. "Great docs" does not.
- **Fetchable.** The lead can capture it to files: screenshot the page, save the text, clone the repo, run the binary.
- **Comparable.** Ours and the bar can sit side by side, and a judge can pick one.
- **Matched in size.** Compare one page with one page, one function's docs with one reference page. Never use a whole product as the bar for a small project. Name the pages or sections, one for each piece where you can.

If the goal has a measurable half, such as load time, a benchmark, or a test pass rate, name it next to the bar.

## Models and effort

| Preset | Lead | Builder | Critic |
|---|---|---|---|
| Balanced (recommended) | opus, medium | opus, medium | opus, medium |
| Lean | opus, medium | sonnet, medium | opus, medium |
| Quality | opus, high | opus, high | opus, high |

- Describe Lean as untested.
- Custom models are `opus`, `sonnet`, `haiku`, and `fable`. Custom effort levels are `low`, `medium`, `high`, and `xhigh`. Never offer `max`.
- If a custom pick puts `haiku` on the critic, warn in one line that small judges are easy to fool, then accept the pick.
- If a custom pick uses `xhigh`, warn in one line that it uses about 2.4 times the output tokens of `medium`, then accept the pick.
- Offer `fable` only if the user says that their plan includes it.

## Install

Run each step from the project root. Each step is safe to run again.

1. Run `mkdir -p .gauntlet/bar .claude/agents`.
2. Copy `agents/gauntlet-builder.md` and `agents/gauntlet-critic.md` from this skill's folder into `.claude/agents/`. Overwrite earlier copies. Set the `model:` and `effort:` lines of each copy to the user's picks.
3. Copy `unslop.md` from this skill's folder to `.gauntlet/unslop.md`.
4. Set up the usage meter.
   - If `command -v jq` finds nothing, skip the meter, tell the user, and leave the usage paragraph out of the prompt.
   - Copy `statusline.sh` from this skill's folder to `.claude/gauntlet-statusline.sh`, overwriting an earlier copy, and make it executable. In the steps below, `<meter>` is the absolute path of that copy.
   - If a `statusLine` command in `.claude/settings.local.json` already contains `gauntlet-statusline.sh`, skip the rest of this step.
   - If no `statusLine` is set in `.claude/settings.local.json`, `.claude/settings.json`, or `~/.claude/settings.json`, add `"statusLine": {"type": "command", "command": "<meter>"}` to `.claude/settings.local.json` and keep its other keys.
   - If another `statusLine` is set, set the command in `.claude/settings.local.json` to `<meter> '<their current command>'`. Write each `'` inside their command as `'\''`. Tell the user in one line.

## Launch command

```
claude --model <lead model> --effort <lead effort>
```

## Prompt template

Fill the brackets. Keep the rest word for word, except the usage paragraph when the meter is off.

```
Build [GOAL].

The bar is [BAR, naming the page or section that each part of the work competes with]. If .gauntlet/bar/ already has files, skip this step. Otherwise capture the bar once: [CAPTURE]. Capture with commands that write straight to .gauntlet/bar/, and do not read the captured pages yourself. After that, nobody fetches the bar again.

Split the work into 3 to 5 pieces that can be judged on their own. Before round one, write each piece and the bar files it competes with to .gauntlet/progress.md. If that file already lists pieces, keep them and resume from the last verdict.

A round is one gauntlet-builder run, then one fresh gauntlet-critic run. For the critic, put our output and the matching bar part into .gauntlet/blind/<piece>/ in the same format, as A and B in random order, with names and branding removed where you can. Tell the critic only what kind of piece it is. Write which letter was ours to .gauntlet/progress.md only after the verdict, with the round, the winner, and the gaps. Send all of the gaps back to the builder in the next round. Read the critics' verdicts, not the builders' files.

When ours wins, run one more fresh critic with A and B swapped. A piece is done when it wins both times. Stop a piece after [ROUNDS] rounds, or when the top gap is the same as in the last round, and record what is left.

Before each round, read .gauntlet/usage.json. Ignore the file if it is missing or if its resets_at time has passed. If five_hour.used_percentage is 80 or more, or seven_day.used_percentage is 95 or more, update .gauntlet/progress.md and end the turn.

Run everything in this turn, one piece at a time. Do not use /loop, ultracode, or dynamic workflows.
```

How to fill the brackets:

- **[CAPTURE].** Visual work: screenshots of the named pages at one desktop and one mobile viewport, no more than 1568 pixels on the long edge, taken with a headless browser such as `npx playwright screenshot`. Writing and docs: the text of the named pieces, saved with `curl` or a checkout. Code: a checkout of the named repo, the benchmark command, and its baseline numbers.
- **[ROUNDS].** 3, unless the user asked for another number.
- Add a cost ceiling only if the user named one. Add tool names only if the goal needs them, such as image generation or a deploy target.
- Leave out architecture, file layout, stack choice, and how to split the pieces.
