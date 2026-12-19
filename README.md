<p align="center">
  <img src="media/banner.png" alt="gauntlet lean: the gauntlet loop, sized for a Claude Pro plan" width="100%">
</p>

# Gauntlet Lean

A gauntlet loop sized for a Claude Pro plan. It still holds your work to a real reference with a builder and a blind, harsh critic. It cuts the token costs that we measured or found published, and it stops before your five-hour limit does.

This is a fork of [Gauntlet Loop](https://github.com/robonuggets/gauntlet-loop) by Jay E at RoboNuggets, which packages [Matt Shumer's](https://github.com/mshumer) technique as a skill. Thank you to both. The technique and the skill are theirs. This fork changes where the tokens go.

## Quick start

Install it once for every project, as a Claude Code plugin. In a terminal, run:

```
claude plugin install gauntlet-lean --marketplace 0xPayne/gauntlet-loop-lean
```

Or, inside Claude Code, run:

```
/plugin marketplace add 0xPayne/gauntlet-loop-lean
/plugin install gauntlet-lean@gauntlet-lean
```

In Claude Code, in any project, run:

```
/gauntlet-lean:gauntlet-lean docs pages for my C library, as clear as react.dev
```

1. Pick a bar from the 2 or 3 it offers, and pick a model preset.
2. The skill sets up the project, and asks you to approve its writes to `.claude/`. It copies two agents into `.claude/agents/`. It copies the usage meter to `.claude/gauntlet-statusline.sh` and turns the meter on in `.claude/settings.local.json`.
3. It prints a launch command, such as `claude --model opus --effort medium`, and a short prompt.
4. Start a fresh session with that command and paste the prompt. The main agent of that session is the lead. It runs the builders and critics.

If you hit your five-hour limit, wait for the reset. Then start the same command and paste the same prompt. The lead picks up from `.gauntlet/progress.md`.

You need:
- `jq` for the usage meter.
- Node, for visual work. The lead runs `npx playwright install chromium` once, and screenshots use `npx playwright screenshot`.

For a run that doesn't stop at each permission prompt, add `--permission-mode auto` to the launch command. Add `.gauntlet/` to `.gitignore` if you don't want the working files in git.

### Update

Each commit to this repo is a new version. To get the latest, run these commands, then restart Claude Code:

```
claude plugin marketplace update gauntlet-lean
claude plugin update gauntlet-lean@gauntlet-lean
```

Then run the skill again in each project, so that the project gets the new agents and meter.

### Install in one project only

To skip the plugin, copy the skill folder into the project and run it as `/gauntlet-lean`:

```
git clone https://github.com/0xPayne/gauntlet-loop-lean
mkdir -p your-project/.claude/skills
cp -r gauntlet-loop-lean/plugins/gauntlet-lean/skills/gauntlet-lean your-project/.claude/skills/
```

To update this copy, run `git pull` in the clone and copy the folder again.

## How it works

1. **The bar is captured once.** The lead saves screenshots, text, or a repo checkout straight to `.gauntlet/bar/`, without reading the pages itself. Nobody fetches the bar again.
2. **The work splits into one piece for each bar part, at most 5.** Each bar part is what one piece competes with, such as one of your pages against one react.dev page. The list is saved to `.gauntlet/progress.md` so that a resumed run keeps it.
3. **A builder builds each piece.** It runs as the `gauntlet-builder` agent. It edits prose against the [unslop](#credit) rules before it replies.
4. **A fresh critic judges it blind.** The builder saves a copy of ours, and the lead copies the bar part, into one folder as A and B, in the same format and in random order. The lead never opens either file. The critic hears only what kind of piece it is, so it judges craft, not which subject fits. The `gauntlet-critic` agent reads only that folder, picks one, and lists every gap. The lead writes down which letter was ours only after the verdict.
5. **All gaps go back in one round.** When ours wins, a second fresh critic checks with A and B swapped. A piece is done when it wins both times.
6. **The loop stops on its own.** A piece stops when it wins, after 3 rounds, or when the top gap repeats. The whole run saves progress and stops when the meter reads 80% of the five-hour limit or 95% of the weekly limit.

You pick the model and effort for each role:

| Preset | Lead | Builder | Critic |
|---|---|---|---|
| Balanced (default) | Opus, medium | Opus, medium | Opus, medium |
| Lean | Opus, medium | Sonnet, medium | Opus, medium |
| Quality | Opus, high | Opus, high | Opus, high |

A custom pick can use any model at `low`, `medium`, `high`, or `xhigh` effort. The agent files set each role's model and effort in their frontmatter. In a test run on Haiku, the critic's model setting took effect. The effort setting is documented, but we didn't see it take effect. Lean is untested. Sonnet costs half as much as Opus, but nobody has measured Sonnet builders in a gauntlet. Ultracode is always off.

Skip the loop for work the model already does well in one pass. Anthropic found that an evaluator pays off only on tasks beyond what the model does reliably on its own ([harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps)).

## Why this fork exists

The original runs every agent at `xhigh` effort through ultracode, on many small pieces, with no exit except winning. In our use on Pro, a docs task for a small C library hit the five-hour limit several times. Most rules above come from the findings below. The 80% and 95% stop points, the 3-round cap, and the limit of 5 pieces are our own choices.

### What we measured on a Pro account

We logged the status line's `rate_limits` field next to the token counts in Claude Code's transcripts, across three test windows. The data comes from one account, and the meter only shows whole percentages, so treat the numbers as rough.

- **Pro counts tokens at roughly API prices, not raw tokens.** In one window, a Haiku run of 3.34 million tokens plus 0.47 million Opus tokens moved the meter by 2% of the five-hour limit. Counting raw tokens predicted about 10%.
- **Cache reads count for little.** Only weights between 0.05 and 0.5 of the input price fit all three windows. A full five-hour limit came to about $30 of Opus usage at API prices.
- **Every subagent pays its own startup cost.** No two subagents shared a cached prompt, whether they started together or 22 seconds apart. In one run, a general-purpose agent started with 17,390 tokens and an agent with only the Read tool with 2,648. The shipped critic, with four tools, started with 4,380 in a Haiku test run. That's why the fork ships its own agents with short tool lists.
- **The lead costs the most.** In a 4-piece test run on Haiku, the lead used 83% of all tokens, mostly by re-reading its own context on each of 39 turns. That's why the lead does each round's file steps in one command, and why a bar part is never split into more pieces. With both changes, a one-piece rerun took 15 lead turns and 3 agents.
- **A web-fetch agent that read one page as text used about 53,000 tokens.** A 1920×1080 screenshot is about 1,560 to 2,691 tokens ([vision docs](https://platform.claude.com/docs/en/build-with-claude/vision)). That's why the bar is captured to files once.

### What others have published

| Finding | Source | What the fork does |
|---|---|---|
| Multi-agent systems use about 15 times the tokens of chat. Token use explained 80% of performance differences on a research benchmark. | [Anthropic](https://www.anthropic.com/engineering/multi-agent-research-system) | Fewer, larger pieces. Tokens go to the work, not to agent startup. |
| In coding agents, input is 98.9% of all tokens, and it grows about quadratically with the number of model calls. | [arXiv 2604.22750](https://arxiv.org/html/2604.22750) | One piece at a time, and short replies from every agent. |
| Each `/loop` run sends the full context again. | [Claude Code docs](https://code.claude.com/docs/en/scheduled-tasks) | The loop runs inside one turn, with no `/loop`. |
| Self-Refine gains shrink fast: code optimization went 22.0, 27.0, 27.9, 28.8 across rounds. Anthropic's build rounds cost $71, $37, then $6. | [Self-Refine](https://arxiv.org/abs/2303.17651), [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps) | A cap of 3 rounds, and every gap fixed in each round. |
| Self-critique with no outside signal can make results worse: GPT-4 went from 95.5 to 89.0 on GSM8K. | [Huang et al.](https://arxiv.org/abs/2310.01798) | The critic always compares against the real bar. |
| Opus 5.5 scores 45 at medium effort with 53k output tokens per task, and 54 at `xhigh` with 125k. | [Artificial Analysis](https://artificialanalysis.ai/models/comparisons/claude-opus-5-5-low-vs-claude-opus-5-5-medium) | Medium by default. Ultracode, which forces `xhigh`, is off. |
| Weak judges are easy to fool: GPT-3.5 and Claude v1 fell for a trick 91% of the time, against 8.7% for GPT-4. Judges also favor the first answer they read. | [MT-Bench](https://arxiv.org/abs/2306.05685) | A strong critic in every preset, and a second critic with A and B swapped to confirm a win. |
| A single agent with a strong prompt nearly matches the best multi-agent discussion. | [Rethinking multi-agent discussion](https://arxiv.org/abs/2402.18272) | One critic, not a panel. |
| Fresh critic context matters: "the value is actually the uncorrelated context windows." | [Boris Cherny on AI & I](https://every.to/podcast/transcript-how-to-use-claude-code-like-the-people-who-built-it) | A fresh critic for every verdict. |

The round cap is the one rule that breaks from the original. The original never stops until ours wins. This fork stops after 3 rounds and writes down what is left. Gains shrink after the first round. So a piece that still loses at round 3 more likely needs a smaller bar than more rounds. That is our judgment, not a measured result.

## Credit

- The gauntlet loop technique is [Matt Shumer's](https://github.com/mshumer). He wrote the [original prompt](https://github.com/mshumer/Claude-of-Duty/blob/main/prompt.md) for [Claude of Duty](https://github.com/mshumer/Claude-of-Duty).
- The skill this fork builds on is by Jay E at [RoboNuggets](https://robonuggets.com).
- The prose rules in `unslop.md` are copied unchanged from the `unslop` skill in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan.

This fork changes the original skill in these ways:
- It renames it to `gauntlet-lean` and packages it as a plugin.
- It adds the builder and critic agents, the usage meter, and the unslop rules.
- It adds model and effort presets.
- It adds the round cap, a bar captured once, and resume.
- It removes ultracode, `/loop`, and the banner.

## License

CC BY 4.0, the same as the original. Free to use with attribution. `unslop.md` stays under the MIT License, and its notice is at the end of that file.
