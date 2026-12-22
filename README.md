<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/banner-v3-dark.png">
  <img src="media/banner-v3.png" alt="gauntlet lean, next to a verdict from its critic" width="100%">
</picture>

# Gauntlet Lean

A Claude Code plugin that runs a gauntlet loop with fewer tokens, so it fits within the usage limits of a Claude Pro plan.

## What a gauntlet loop is

A gauntlet loop makes AI agents keep improving a piece of work until it beats the bar. The bar is an existing piece of work that you want to beat, such as one page of the react.dev docs.

A lead agent splits your project into pieces. Each piece goes through rounds. In each round:

1. A builder agent makes or fixes the piece.
2. A new critic agent, with no memory of earlier rounds, gets your piece and the bar as A and B. It doesn't know which is which.
3. The critic picks the better one and lists the gaps between them.
4. The builder fixes those gaps in the next round.

The rounds repeat until your piece wins.

## Why this fork exists

This repo is a fork of the [gauntlet-loop skill](https://github.com/robonuggets/gauntlet-loop) by RoboNuggets. The original skill turns on ultracode, a Claude Code mode that fans work out to many agents. In my test, those agents ran at high effort. The original skill also splits the work into many small pieces, and it stops a piece only when that piece wins. Every piece and every round starts new agents, and each agent spends thousands of tokens before it does any work.

This fork keeps the loop and spends fewer tokens on it. On the same one-page docs task, the original used 12 points of the five-hour window and still had no page when I stopped it. This fork finished the page in 2 points.

## What this fork changes

- **Medium effort by default.** You pick the model and effort for each role.
- **Fewer, larger pieces.** The lead splits your project into at most 5 pieces.
- **One capture of the bar.** The lead saves the bar to files at the start. No agent fetches it again.
- **Short tool lists.** The builder and critic agents get only the tools they need, so each one starts with fewer tokens.
- **Every gap in one round.** The critic lists as many gaps as fit in 150 words, not only the biggest. The builder fixes them all at once.
- **A round cap.** A piece stops after 3 rounds by default, even if it has not won. It also stops early when the critic names the same biggest gap twice in a row. The lead writes down the gaps that remain.
- **Prose rules.** The builder checks its writing against `unslop.md`, a list of AI writing habits to cut.
- **A check on the critic.** A model critic's taste can differ from yours, so the lead shows you each piece's first verdict and waits. You keep, cut, or add gaps before round 2. You can turn this off for an unattended run.
- **A second check.** When your piece wins, another new critic judges again with A and B swapped. The piece is done only if it wins both times.
- **A usage meter.** The run saves its progress and stops at 80% of the five-hour limit or 95% of the weekly limit. After the reset, you start it again and it continues. The meter needs a Pro or Max plan. With API billing, it does nothing and the run never stops for usage.

The measurements and sources behind most changes are in [Why each choice](docs/research.md).

## Quick start

You need Claude Code. On Windows, you also need [Git for Windows](https://gitforwindows.org), because Claude Code downloads plugins with Git and the lead runs its commands in Git Bash. Visual work needs Node.

1. Install the plugin. In a terminal, run these commands one at a time. They are the same on macOS, Linux, and Windows (PowerShell or Command Prompt):

   ```
   claude plugin marketplace add 0xPayne/gauntlet-loop-lean
   claude plugin install gauntlet-lean@gauntlet-lean
   ```

   If you see `Command 'git' not found`, install Git for Windows, open a new terminal, and run them again.

2. In Claude Code, in your project, run the skill with your goal:

   ```
   /gauntlet-lean:gauntlet-lean docs pages for my C library, as clear as react.dev
   ```

3. Confirm your bar, or pick one of the 2 or 3 bars it offers. Pick a preset from the [table below](#presets). Then choose whether to review each piece's first verdict.
4. Approve the builder agent, the critic agent, and the usage meter that the skill writes to `.claude/`. If you already have a status line, it still shows.
5. Start a new session with the launch command that the skill prints. Then paste the prompt that it prints. If you chose to review first verdicts, answer the lead in that session when it asks.

When the run stops near a usage limit, wait for the reset. Then run the same command and paste the same prompt. The lead continues from `.gauntlet/progress.md`.

### Presets

| Preset | Lead | Builder | Critic |
|---|---|---|---|
| Balanced (recommended) | Opus, medium | Opus, medium | Opus, medium |
| Lean (tested on docs) | Opus, medium | Sonnet, medium | Opus, medium |
| Quality | Opus, high | Opus, high | Opus, high |

You can also pick `opus`, `sonnet`, or `haiku` at `low`, `medium`, `high`, or `xhigh` effort. If your plan includes `fable`, you can pick it too.

These names follow Claude Code's current models. On the Claude API and on Claude plans, `opus` runs Opus 5.6 and `sonnet` runs Sonnet 5.6 from Claude Code 2.1.354. Check yours with `claude --version`, and run `claude update` if it is older.

### Tips

- To skip permission prompts, add `--permission-mode auto` to the launch command.
- To keep the working files out of git, add `.gauntlet/` to `.gitignore`.
- Pick a bar that a first draft won't beat, so the loop has gaps to fix. The loop only runs a second round when round 1 loses. See [Does it work?](#does-it-work).

### Update

Run these commands, then restart Claude Code:

```
claude plugin marketplace update gauntlet-lean
claude plugin update gauntlet-lean@gauntlet-lean
```

Then run the skill again in each project, so the project gets the new agents and meter.

### Install in one project only

Copy the skill folder into your project, then run it as `/gauntlet-lean`. On Windows, run these commands in Git Bash:

```
git clone https://github.com/0xPayne/gauntlet-loop-lean
mkdir -p your-project/.claude/skills
cp -r gauntlet-loop-lean/plugins/gauntlet-lean/skills/gauntlet-lean your-project/.claude/skills/
```

## Does it work?

Yes. It costs a fraction of the original skill, and it makes better work than a single ask. I tested it on a small C library and judged the results myself. The [test results](docs/test-run-2026-12-19.md) have every run, cost, and verdict.

### Against the original skill

Both skills got the same docs task: one reference page, with curl's `curl_slist_append` page as the bar.

| | Gauntlet Lean | Original gauntlet-loop |
|---|---|---|
| Cost at API prices | $1.12 | $5.27 when I stopped it |
| Five-hour window | 2 points | 12 points when I stopped it |
| Result | A finished page that beat the bar twice | No page yet. 2 of its 5 sections had won round 1. |

The original split one page into five sections and ran 10 Opus agents at high effort in 4 minutes. Gauntlet Lean ran one builder and two critics at medium effort.

### Against a single ask

| Task | Gauntlet Lean | Single Opus ask | Verdict |
|---|---|---|---|
| Landing page hero, bar: bun.sh's hero | Lost round 1, then won round 2 and the swapped check. $2.50 | Lost to bun.sh. $0.91 | The critic and I both preferred the gauntlet page. I called it "much better. Less AI looking." |
| One API reference page, bar: curl's page | Won round 1 and the swapped check. $0.93 to $1.12 | Beat the curl page. $0.27 | I ranked all three gauntlet pages above the single ask, blind. |

- **It beats a bar that a first draft can't.** On the landing page, the single ask lost to bun.sh. The gauntlet lost round 1 on five named gaps, fixed them, and then beat both bun.sh and the single ask.
- **It makes better pages even in one round.** On docs, every run won round 1, and its pages still beat the single ask, for about 3 times the cost.
- **It works on code.** With curl's `lib/slist.c` as the bar for strlist's implementation, the builder added an overflow check and a C99 string copy. The file won round 1 and the swapped check, for $1.25 and 2 points of the five-hour window. Its tests pass, and it runs clean under AddressSanitizer.
- **It stops and resumes cleanly.** When the meter passed the stop threshold, the lead saved its progress and ended its turn. Started again, it finished both of its pieces in order.
- **The critic's taste can differ from yours.** On docs, the critic preferred the single-ask page that I ranked last. That's why the lead asks you about each piece's first verdict.
- **Balanced beat Lean.** I ranked the Balanced page first and the two Lean pages second. Lean cost about 5% less, because the lead is most of the cost.

## Credit

- The gauntlet loop technique is [Matt Shumer's](https://github.com/mshumer). He wrote the [original prompt](https://github.com/mshumer/Claude-of-Duty/blob/main/prompt.md) for [Claude of Duty](https://github.com/mshumer/Claude-of-Duty).
- Jay E at [RoboNuggets](https://robonuggets.com) wrote the [skill](https://github.com/robonuggets/gauntlet-loop) that this fork builds on.
- `unslop.md` comes unchanged from the `unslop` skill in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan.

## License

This repo uses CC BY 4.0, the same as the original. You can use it with attribution. `unslop.md` stays under the MIT License. Its notice is at the end of that file.
