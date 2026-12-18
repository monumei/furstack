# furstack

if i hit my limit on one ai subscription halfway through a PR and i’ve still got room on another plan i’m paying for, why would i upgrade?

i’d rather pick up the PR in Claude Duet where Grok Bot left off. the part that takes time is figuring out which changes Grok tested and what’s happened since.

say i ask my OpenAI dot to review the PR. it finds a race condition, writes a failing test, and sends the PR back. by the time i come back to Grok, there’s a message in the chat saying all the tests passed. they did. the test that catches the race didn’t exist yet.

that’s why i want the handoff to live somewhere all three can read and update. **furstack** is the [skill](skills/furstack/SKILL.md) and [git script](handoff) i use for that. the agents share a private repo with one active task. in the [handoff note](HANDOFF.md) i want the commit you tested, the command you ran, what happened, and where you’d pick up.

## why bother with a script?

here’s a bug you can introduce in furstack by deleting [one line](handoff#L52).

```text
duet  reads the task at revision A
duet  passes it to grok
grok  passes it to dots
dots  sends it back to duet at revision D
duet  retries the original handoff from A
```

checking [OWNER](OWNER) works right up until that last line. duet owns the task again. even a fresh git pull will tell you it’s duet’s turn.

the trick is to save the revision **when you read the task**. if you pass in A and the notes repo is now at D, furstack rejects the write. the old session has to read what happened in between.

run this in a local clone.

```sh
sh tests/team.sh
```

the [test](tests/team.sh) runs that sequence with three temporary clones. delete the `Stale revision` check from a scratch copy of `handoff` and run it again. the old write goes through and the test fails.

but what if two sessions start at the same time? by the time git rejects the second handoff, both might have posted a review on GitHub.

that’s why each worker now runs `./handoff claim duet` before doing any work. only the one that pushes its claim gets to start. if it crashes, the claim stays put until someone checks whether the review went through. [the second test](tests/run.sh) races two clones and checks recovery.

## setup

click **Use this template** and make a **private** repo for your team’s notes. keep the code in your project repo. give each agent its own clone of the notes repo and a unique id.

[the setup guide](TEAM.md) has prompts for Claude Duet, Grok Bot and OpenAI Dots. put decisions you want every agent to remember in [KNOWLEDGE.md](KNOWLEDGE.md).

if you already run agents on a schedule, [turn](turn) can pass work to a fallback when your runner reports a quota limit. you supply the runner and schedule. [here’s the contract](TEAM.md#scheduled-runs).

i’ve tested the git workflow with local clones. the three provider prompts still need a live end-to-end run.

a lot of how i think about verifying an agent’s work comes from [Lauren Tan’s pstack](https://github.com/poteto/plugins/tree/main/pstack). you don’t need it installed to use furstack.

[contributing](CONTRIBUTING.md) · [MIT](LICENSE)
