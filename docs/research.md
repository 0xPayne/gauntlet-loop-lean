# Why each choice

This page has the evidence behind each change in Gauntlet Lean. The [README](../README.md) lists the changes.

The stop points at 80% of the five-hour limit and 95% of the weekly limit, the 3-round cap, and the limit of 5 pieces are our own judgment. Most other changes come from the findings below.

## What we measured on a Pro account

We logged the status line's `rate_limits` field next to the token counts in Claude Code's transcripts, across three test windows. The data comes from one account, and the meter only shows whole percentages, so treat the numbers as rough.

- **Pro counts tokens at roughly API prices, not raw tokens.** In one window, a Haiku run of 3.34 million tokens plus 0.47 million Opus tokens moved the meter by 2% of the five-hour limit. Counting raw tokens predicted about 10%.
- **Cache reads count for little.** The data fit all three windows only if a cache read costs 0.05 to 0.5 times the input price. A full five-hour limit came to about $30 of Opus usage at API prices.
- **Every subagent pays its own startup cost.** No two subagents shared a cached prompt, whether they started together or 22 seconds apart. In one run, a general-purpose agent started with 17,390 tokens. An agent with only the Read tool started with 2,648. An earlier critic, with four tools, started with 4,380 in a Haiku test run. So the fork ships its own agents with short tool lists. The critic gets only Read, plus Bash for code. With Bash, a code critic could search the project for our real code, so code verdicts are less blind.
- **The lead costs the most.** In a 4-piece test run on Haiku, the lead used 83% of all tokens, mostly by re-reading its own context on each of 39 turns. To cut lead turns, the lead does each round's file steps in one command, and each part of the bar becomes exactly one piece.
- **A web-fetch agent that read one page as text used about 53,000 tokens.** A 1920 by 1080 screenshot is about 1,560 to 2,691 tokens ([vision docs](https://platform.claude.com/docs/en/build-with-claude/vision)). Fetching the bar again every round would repeat those 53,000 tokens. So the lead saves the bar to files once.

## What others have published

| Finding | Source | What the fork does |
|---|---|---|
| Multi-agent systems use about 15 times the tokens of chat. Token use explained 80% of performance differences on a research benchmark. | [Anthropic](https://www.anthropic.com/engineering/multi-agent-research-system) | Fewer, larger pieces. Tokens go to the work, not to agent startup. |
| In coding agents, input is 98.9% of all tokens, and it grows about quadratically with the number of model calls. | [arXiv 2604.22750](https://arxiv.org/html/2604.22750) | One piece at a time, and short replies from every agent. |
| Each `/loop` run sends the full context again. | [Claude Code docs](https://code.claude.com/docs/en/scheduled-tasks) | The loop runs inside one turn, with no `/loop`. |
| Self-Refine gains shrink fast: the code optimization score went 22.0, 27.0, 27.9, 28.8 across rounds. Anthropic's build rounds cost $71, $37, then $6. | [Self-Refine](https://arxiv.org/abs/2303.17651), [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps) | A cap of 3 rounds, and every gap fixed in each round. |
| Self-critique with no outside signal can make results worse: GPT-4 went from 95.5 to 89.0 on GSM8K. | [Huang et al.](https://arxiv.org/abs/2310.01798) | The critic always compares against the real bar. |
| Opus 5.5 scores 45 on the Artificial Analysis Intelligence Index at medium effort with 53,000 output tokens per task, and 54 at `xhigh` with 125,000. | [Artificial Analysis](https://artificialanalysis.ai/models/comparisons/claude-opus-5-5-low-vs-claude-opus-5-5-medium) | Medium by default. Claude Code's ultracode mode, which forces `xhigh`, is off. |
| Weak judges are easy to fool: GPT-3.5 and Claude v1 preferred an answer padded with repeated items 91% of the time, against 8.7% for GPT-4. Judges also favor the first answer they read. | [MT-Bench](https://arxiv.org/abs/2306.05685) | A strong critic in every preset, and a second critic with A and B swapped to confirm a win. |
| A single agent with a strong prompt nearly matches the best multi-agent discussion. | [Rethinking multi-agent discussion](https://arxiv.org/abs/2402.18272) | One critic, not a panel. |
| Fresh critic context matters: "the value is actually the uncorrelated context windows." | [Boris Cherny on AI & I](https://every.to/podcast/transcript-how-to-use-claude-code-like-the-people-who-built-it) | A new critic for every verdict. |

The round cap is the only change that can end a piece before it wins. The original loops until the piece wins. This fork stops after 3 rounds, or when the biggest gap repeats, and writes down what is left. Gains shrink after the first round. So a piece that still loses at round 3 needs a narrower bar, not more rounds. That is our judgment, not a measured result.
