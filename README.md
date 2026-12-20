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
3. The critic picks the better one and names the biggest gap.
4. The builder fixes that gap in the next round.

The rounds repeat until your piece wins.

## Why this fork exists

This repo is a fork of the [gauntlet-loop skill](https://github.com/robonuggets/gauntlet-loop) by RoboNuggets. The original skill turns on ultracode, a Claude Code mode that runs agents at `xhigh` effort. At `xhigh`, a task uses about 2.4 times the output tokens of `medium`. The original skill also splits the work into many small pieces, and it stops a piece only when that piece wins. Every piece and every round starts new agents, and each agent spends thousands of tokens before it does any work. I ran it on a docs task for a small C library, on a Pro plan. The task hit the five-hour usage limit several times.

This fork keeps the loop and spends fewer tokens on it.

## What this fork changes

- **Medium effort by default.** You pick the model and effort for each role.
- **Fewer, larger pieces.** The lead splits your project into at most 5 pieces.
- **One capture of the bar.** The lead saves the bar to files at the start. No agent fetches it again.
- **Short tool lists.** The builder and critic agents get only the tools they need, so each one starts with fewer tokens.
- **Every gap in one round.** The critic lists as many gaps as fit in 150 words, not only the biggest. The builder fixes them all at once.
- **A round cap.** A piece stops after 3 rounds by default, even if it has not won. It also stops early when the critic names the same biggest gap twice in a row. The lead writes down the gaps that remain.
- **Prose rules.** The builder checks its writing against `unslop.md`, a list of AI writing habits to cut.
- **A check on the critic.** By default, the lead shows you each piece's first verdict and waits. You keep, cut, or add gaps before round 2, because a model critic's taste can differ from yours. You can turn this off for an unattended run.
- **A second check.** When your piece wins, another new critic judges again with A and B swapped. The piece is done only if it wins both times.
- **A usage meter.** The run saves its progress and stops at 80% of the five-hour limit or 95% of the weekly limit. After the reset, you start it again and it continues. The meter needs a Pro or Max plan. With API billing, it does nothing and the run never stops for usage.

The measurements and sources behind most changes are in [Why each choice](docs/research.md).

## Quick start

You need Claude Code. The usage meter needs `jq`, and visual work needs Node.

1. Install the plugin. In a terminal, run:

   ```
   claude plugin install gauntlet-lean --marketplace 0xPayne/gauntlet-loop-lean
   ```

2. In Claude Code, in your project, run the skill with your goal:

   ```
   /gauntlet-lean:gauntlet-lean docs pages for my C library, as clear as react.dev
   ```

3. Confirm your bar, or pick one of the 2 or 3 bars it offers. Then pick a preset from the [table below](#presets).
4. Approve the builder agent, the critic agent, and the usage meter that the skill writes to `.claude/`. If you already have a status line, it still shows.
5. Start a new session with the launch command that the skill prints. Then paste the prompt that it prints.

When the run stops near a usage limit, wait for the reset. Then run the same command and paste the same prompt. The lead continues from `.gauntlet/progress.md`.

### Presets

| Preset | Lead | Builder | Critic |
|---|---|---|---|
| Balanced (recommended) | Opus, medium | Opus, medium | Opus, medium |
| Lean (tested once) | Opus, medium | Sonnet, medium | Opus, medium |
| Quality | Opus, high | Opus, high | Opus, high |

You can also pick `opus`, `sonnet`, or `haiku` at `low`, `medium`, `high`, or `xhigh` effort. If your plan includes `fable`, you can pick it too.

### Tips

- To skip permission prompts, add `--permission-mode auto` to the launch command.
- To keep the working files out of git, add `.gauntlet/` to `.gitignore`.
- Pick a bar that a first draft won't beat. See [Does it work?](#does-it-work).

### Update

Run these commands, then restart Claude Code:

```
claude plugin marketplace update gauntlet-lean
claude plugin update gauntlet-lean@gauntlet-lean
```

Then run the skill again in each project, so the project gets the new agents and meter.

### Install in one project only

Copy the skill folder into your project, then run it as `/gauntlet-lean`:

```
git clone https://github.com/0xPayne/gauntlet-loop-lean
mkdir -p your-project/.claude/skills
cp -r gauntlet-loop-lean/plugins/gauntlet-lean/skills/gauntlet-lean your-project/.claude/skills/
```

## Does it work?

I tested it on a small C library ([full report](docs/test-run-2026-12-19.md)).

- **Against a strong bar, it helped.** For a landing page hero against bun.sh's, round 1 lost. The builder fixed the critic's five gaps, and the page won round 2 and the swapped check. A blind critic preferred it to a single Opus ask, at about 2.5 times the cost (around $2.30 at API prices).
- **Against a bar a first draft already beats, the loop never iterates.** For one or two reference pages, every run won round 1. The critic preferred a single ask, but a blind human ranking put the single ask last and the gauntlet pages above it, for about 3 times the cost.
- **A human agreed on the visual piece.** They called the gauntlet hero "much better. Less AI looking." They weren't blind to which page was which.
- **The parts work.** The usage stop, resume, two pieces, the blind A/B pick, and per-agent effort all worked on Opus without help. Lean matched Balanced on docs.
- **Not yet tested:** code pieces, and the 3-round cap, because no piece needed a third round.

## Credit

- The gauntlet loop technique is [Matt Shumer's](https://github.com/mshumer). He wrote the [original prompt](https://github.com/mshumer/Claude-of-Duty/blob/main/prompt.md) for [Claude of Duty](https://github.com/mshumer/Claude-of-Duty).
- Jay E at [RoboNuggets](https://robonuggets.com) wrote the [skill](https://github.com/robonuggets/gauntlet-loop) that this fork builds on.
- `unslop.md` comes unchanged from the `unslop` skill in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan.

## License

This repo uses CC BY 4.0, the same as the original. You can use it with attribution. `unslop.md` stays under the MIT License. Its notice is at the end of that file.
