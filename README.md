# furstack

i want to be able to start a PR with Grok Bot, hit my usage limit, and pick it up in Claude Duet. the annoying part is figuring out how much of the work i can trust.

say i ask my OpenAI dot to review the PR. it finds a race condition, writes a failing test, and sends the PR back. by the time i come back to Grok, there’s a message in the chat saying all the tests passed. they did. the test that catches the race didn’t exist yet.

that’s why i want the handoff to live somewhere all three can read and update. **furstack** is the [skill](skills/furstack/SKILL.md) and [git script](handoff) i use for that. the agents share a private repo with one active task. in the [handoff note](HANDOFF.md) i want the commit you tested, the command you ran, what happened, and where you’d pick up.

## why bother with a script?

here’s a bug you can introduce in furstack by deleting [one line](handoff#L29).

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

there’s a limit to what this buys you. if both sessions already posted a review on GitHub, rejecting the second push won’t take that review back.

## setup

click **Use this template** and make a **private** repo for your team’s notes. keep the code in your project repo. give each agent its own clone of the notes repo and a unique id.

[the setup guide](TEAM.md) has prompts for Claude Duet, Grok Bot and OpenAI Dots. you’ll need to start each session yourself or set up a schedule.

a lot of how i think about verifying an agent’s work comes from [Lauren Tan’s pstack](https://github.com/poteto/plugins/tree/main/pstack). you don’t need it installed to use furstack.
