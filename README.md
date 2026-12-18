# agent-handoff

i’d like to be able to start debugging something with Grok Bot, hit my usage limit, and tell Claude Duet “can you pick this up?” without spending the next ten minutes explaining what we already tried.

the part i care about is what we ruled out. say we’re debugging a CSV import that drops the last row. this is about as much context as i’d want to pass along.

> i got it down to a two-line file. add a newline at the end and both rows show up. take it out and you only get one. i can reproduce it by calling the parser directly, so you can skip the upload flow. start with the failing test on `fix-csv`.

i’d take that over the entire chat history. and if i ask my OpenAI dot to review the fix later, it knows exactly what to try.

this is a small piece of how i run my agent team. it’s a [skill](skills/agent-handoff/SKILL.md) and a [shell script](handoff) that pass a task around using git. a lot of how i think about verifying the work comes from [Lauren Tan’s pstack](https://github.com/poteto/plugins/tree/main/pstack). you can use this without installing pstack.

## try it locally

run this from a clone of the repo.

```sh
sh tests/team.sh
```

that creates three temporary clones and passes a note from `duet` to `grok` to `dots` and back. it also tries something a little annoying. by the end it’s duet’s turn again, so can an old duet session overwrite everyone else’s work?

it can’t. the script checks the git revision you read when you started, even if the name in [OWNER](OWNER) matches yours again.

## use it with your agents

click **Use this template** and create a **private** repo for your notes. keep your project code in its own repo. give each agent a separate clone of the notes repo and a unique id.

[the setup guide](TEAM.md) has prompts for Claude Duet, Grok Bot and OpenAI Dots, including how to use Codex if your dot doesn’t have shell access.

there’s one active task per repo. when you pass it on, the next agent gets [the current note](HANDOFF.md) in its inbox. you can look through `history.md` to see who had it when. you still have to start the next session yourself unless you’ve set up a schedule.

two sessions with the same id can both start working. git can reject the second push, but by then you might have opened the same issue twice. if a request times out, check what happened before you retry it.
