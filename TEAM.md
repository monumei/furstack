# One task across three agents

Give each environment a separate clone of the same **private** state repo. Keep project checkouts separate too. Use an account with access only to the repos needed for the task. Each runner needs a POSIX shell, Git author settings and permission to push to the state repo’s main branch.

## Check the connection

Run these commands in each state clone. Verify that the remote points at your private copy before writing anything.

```sh
git remote get-url origin
git fetch origin main
git push --dry-run origin HEAD:main
```

A dry run can catch missing credentials. Only a real transfer confirms that branch rules allow the write. If a session can read GitHub but cannot push, use an authorized runner or return the proposed note to the operator. Never paste tokens into prompts or notes.

## Give each session its instructions

Replace the paths and task scope with your own. These prompts assume the operator has authorized transfers inside the private state repo. Start each session only when its predecessor has confirmed the push.

### Claude Duet

> Your ID is duet. Read skills/agent-handoff/SKILL.md in ~/demo-state and run ./handoff read duet there. Stop on error. Reproduce the assigned issue in ~/project. Record the project commit, command, expected result and actual output. If it reproduces, pass the evidence to grok. Otherwise checkpoint to duet with the missing evidence. Do not change the project.

### Grok Bot

> Your ID is grok. Follow skills/agent-handoff/SKILL.md in ~/demo-state and run ./handoff read grok there. Stop on error. Confirm the failure in ~/project before making the authorized change. Record the failing and passing checks. Pass to dots only when the fixed project revision is accessible to the reviewer. Otherwise checkpoint to grok with the blocker.

### OpenAI Dots

> Your ID is dots. Follow skills/agent-handoff/SKILL.md in ~/demo-state and run ./handoff read dots there. Stop on error. Independently check the supplied project revision in a clean checkout. Compare actual output to the original report. Pass your verdict and evidence back to duet. Do not merge or deploy.

A [dot can delegate work to Codex](https://developers.openai.com/training/walkthroughs/dots/work-and-codex). If the dot lacks shell access, give one authorized Codex task the reviewer prompt and the actual clone paths. Ask it to return the state commit and review result. Keep the dot from running the same transfer in parallel. If the runner lacks access, leave ownership unchanged and report the blocker.

## Exercise the handoff without a project

Run `sh tests/team.sh` from the template root. The test creates a temporary bare Git remote and three local clones. It passes synthetic notes through duet → grok → dots → duet and checks rejection of stale and wrong-owner writes. No provider accounts are involved.

For a live smoke test, use a fresh private copy and substitute the following task for the project work in all three prompts. Each agent should append its ID to the note and pass it on once. Stop when duet receives the note back.

```sh
printf 'Record each ID in order. No project edits.\n' |
  ./handoff pass unassigned duet "$(git rev-parse HEAD)"
```

After each successful read, use the full revision printed by that read. For example, with the saved revision in the shell variable `revision`, duet runs:

```sh
{ cat HANDOFF.md; printf 'duet\n'; } | ./handoff pass duet grok "$revision"
```

The final owner should be duet, with four entries in history.md including the initial assignment. If a push times out, inspect remote main before retrying. An inbox stores the latest note for one ID. It is neither a private channel nor a queue. The owner check coordinates cooperative runners. It cannot enforce a global builder limit across repositories or prevent duplicate external actions.
