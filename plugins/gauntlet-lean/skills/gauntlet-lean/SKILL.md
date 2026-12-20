---
name: gauntlet-lean
description: Turns any goal into a token-lean gauntlet loop for Claude Pro and other plans with usage limits. Sets a real quality bar captured once, a builder and a fresh blind critic for each piece, a model and effort you pick for each role, a round cap, a usage meter, and resume after a limit. Triggers on "/gauntlet-lean", "lean gauntlet", "gauntlet this on Pro".
---

# Gauntlet Lean

The user gives a goal. You set up the project, then give back one launch command and one short prompt for a fresh session. That session's main agent is the lead. It runs the builders and critics. You do not do the work.

## Flow

1. Read the goal. Note what the critic will compare: screenshots (visual work), text (writing and docs), or running code plus a benchmark (code).
2. If the goal is something the model already does well in one pass, such as a small edit, a short answer, or a single short doc page, say in one line that a gauntlet costs about 3 times a single ask here, for a somewhat better result, and ask whether to go ahead. The loop only runs a second round when the bar beats a first draft.
3. Ask one question round with three questions. Use the question tool if you have one. Otherwise ask in plain text and stop until the user answers.
   - **Bar.** If the user named one, confirm it. If not, offer 2 or 3 candidate bars, one line each. Each must pass the tests in "The bar".
   - **Models.** Offer the three presets in "Models and effort", with Balanced first and marked recommended. Custom picks go through the free-text answer.
   - **First verdict.** Offer "Show me the first verdict on each piece" (recommended) and "Run unattended". Say in one line that a model critic's taste can differ from theirs, and that the check lets them keep, cut, or add gaps before round 2.
4. Install, as in "Install".
5. Print the launch command, then the prompt as one block. After the block, write two lines:
   - "Paste this into a fresh session started with the command above, in this folder."
   - "Add `--permission-mode auto` to the command so the builders' prompts don't need approval." If the user picked the first-verdict check, add: "The lead stops after each piece's first verdict and asks you about the gaps. Answer in that session."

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

- Describe Lean as tested on docs pages only, where Balanced did a little better.
- Custom models are `opus`, `sonnet`, `haiku`, and `fable`. Custom effort levels are `low`, `medium`, `high`, and `xhigh`. Never offer `max`.
- If a custom pick puts `haiku` on the critic, warn in one line that small judges are easy to fool, then accept the pick.
- If a custom pick uses `xhigh`, warn in one line that it uses about 2.4 times the output tokens of `medium`, then accept the pick.
- Offer `fable` only if the user says that their plan includes it.

## Install

Run each step from the project root. If you have no Bash tool, as on Windows without Git for Windows, tell the user to install Git for Windows and stop. The lead's commands need Git Bash.

1. Run `mkdir -p .gauntlet/bar .claude/agents`.
2. Copy `agents/gauntlet-builder.md` and `agents/gauntlet-critic.md` from this skill's folder into `.claude/agents/`. Overwrite earlier copies. Set the `model:` and `effort:` lines of each copy to the user's picks. If the critic compares running code, set the critic copy's `tools:` line to `Read, Bash`.
3. Copy `unslop.md` from this skill's folder to `.gauntlet/unslop.md`.
4. Set up the usage meter.
   - If `perl -MJSON::PP -e 1` fails, skip the meter, tell the user, and leave the usage paragraph out of the prompt.
   - Copy `statusline.sh` from this skill's folder to `.claude/gauntlet-statusline.sh`, overwriting an earlier copy, and make it executable. In the steps below, `<meter>` is the absolute path of that copy. On Windows, write it with forward slashes, because Git Bash reads a backslash as an escape.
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

The bar is [BAR, naming the page or section that each piece competes with]. Capture any bar files that are missing from .gauntlet/bar/: [CAPTURE]. Capture with commands that write straight to .gauntlet/bar/, and do not read the captured files yourself. After that, nobody fetches the bar again.

Make exactly one piece for each bar part named above, at most 5, and never split a bar part further. Before round one, write each piece and its bar files to .gauntlet/progress.md. If that file already lists pieces, keep them and resume from the last entry.

A round is one gauntlet-builder run, then one fresh gauntlet-critic run. Before each builder run, run one Bash command that picks ours with `[ $((RANDOM % 2)) -eq 0 ] && ours=A || ours=B`, prints it, empties .gauntlet/blind/<piece>/, makes the folders A and B in it, copies the bar part's files into the other letter's folder with cp, leaving out any .git folder, and in text files other than code runs `perl -pi -e '$c = !$c if /^\s*(```|~~~)/; s/(?<![*(&"-])\b(?:[NAMES])\b(?![\/._-]\w)(?!\s*[=;,)(\[])/the library/g unless $c'` on them, which leaves code blocks, paths, identifiers, and names used as code alone. Do not open the copied files. Tell the builder where the finished files go, and to save a copy for the critic in .gauntlet/blind/<piece>/<ours>/, with the same file names and formats as the bar part's files. Send each critic only this message, with no criteria or other words added: "[KIND]. Candidate A: <the path of each file in A>. Candidate B: <the path of each file in B>." For code, give the two folder paths. After the verdict, in your next Bash command, add an entry to .gauntlet/progress.md with the round, which letter was ours, the winner, and the gaps. Never write which letter is ours before the verdict. Send all of the gaps back to the builder in the next round. Read the critics' verdicts, not the builders' files.

When ours wins, swap the folders with `(cd .gauntlet/blind/<piece> && mv A t && mv B A && mv t B)`, run one more fresh critic, and mark that entry "confirm". A piece is done when it wins both times. If the confirm critic picks the bar, send its gaps to the builder in the next round. A confirm run does not count as a round. Stop a piece after [ROUNDS] rounds, or when the top gap is the same as in the last round, and record what is left.

Before each round, read .gauntlet/usage.json if it exists. Skip five_hour if five_hour.resets_at has passed, and skip seven_day if seven_day.resets_at has passed. If five_hour.used_percentage is 80 or more, or seven_day.used_percentage is 95 or more, update .gauntlet/progress.md and end the turn.

[FIRST VERDICT]

Work on one piece at a time, and wait for each agent's reply before the next step. Do not use /loop, ultracode, or dynamic workflows.
```

How to fill the brackets:

- **[CAPTURE].** Visual work: run `npx -y playwright@latest install chromium`, then take viewport screenshots of each named section at one desktop and one mobile size, no more than 1568 pixels on the long edge, with `npx -y playwright@latest screenshot`. Writing and docs: Markdown or plain text of the named pieces, from the site's source repo if it has one, otherwise the page's visible text from a headless browser. If the source file is a template, with front matter or placeholders that the site fills in when it builds the page (such as `%PROTOCOLS%`), capture the visible text of the built page or its installed man page instead, so the bar is what a reader sees. Never raw HTML. Never run scripts from the bar's repo to build it: an unattended run's permission check blocks them. Code: a checkout of the named repo, the benchmark command, and its baseline numbers.
- **[NAMES].** Brand and product names that would reveal either side, joined with `|`, such as `libcurl|cURL|curl`. Never API, function, or command names.
- **[KIND].** What kind of piece it is, never its subject, such as "An API reference page".
- **[ROUNDS].** 3, unless the user asked for another number.
- **[FIRST VERDICT].** If the user picked the check, this paragraph, word for word: "After each piece's first verdict, and its progress entry, show the user the winner, which letter was ours, and the numbered gaps, then end the turn and wait for their answer. They may keep, cut, change, or add gaps, or tell you to stop the piece. Send the builder only the gaps as the user left them, and add them to .gauntlet/progress.md marked "user". If ours won but the user gives gaps, treat it as a loss and run the next round instead of the confirm. Ask once for each piece; later rounds and confirms run without asking." If the user picked unattended, leave the line out.
- Add a cost ceiling only if the user named one. Add tool names only if the goal needs them, such as image generation or a deploy target.
- Leave out architecture, file layout, and stack choice.
