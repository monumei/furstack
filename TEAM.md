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

## Assign the first task

In the private copy, edit KNOWLEDGE.md with stable project decisions, test commands and links. Commit and push those edits between turns. Editing shared files during a claim changes the revision and will block the handoff.

Write a task note outside the clone. Include the project revision, intended behavior and what the first agent may change. From a synced main branch run:

```sh
./handoff pass unassigned duet "$(git rev-parse HEAD)" < ../task.md
```

For each manual turn, save the full revision printed by the successful claim. Use that revision to pass the note. A failed claim means stop. Use a separate clone per worker.

## Give each session its instructions

Replace the paths and task scope with your own. These prompts assume the operator has authorized transfers inside the private state repo. Start each session only when its predecessor has confirmed the push. These prompts are for manual turns. Skip the claim and pass commands when using the scheduled wrapper below.

### Claude Duet

> Your ID is duet. Read skills/furstack/SKILL.md in ~/demo-state and run ./handoff claim duet there. Stop on error. Reproduce the assigned issue in ~/project. Record the project commit, command, expected result and actual output. If it reproduces, pass the evidence to grok. Otherwise checkpoint to duet with the missing evidence. Do not change the project.

### Grok Bot

> Your ID is grok. Follow skills/furstack/SKILL.md in ~/demo-state and run ./handoff claim grok there. Stop on error. Confirm the failure in ~/project before making the authorized change. Record the failing and passing checks. Pass to dots only when the fixed project revision is accessible to the reviewer. Otherwise checkpoint to grok with the blocker.

### OpenAI Dots

> Your ID is dots. Follow skills/furstack/SKILL.md in ~/demo-state and run ./handoff claim dots there. Stop on error. Independently check the supplied project revision in a clean checkout. Compare actual output to the original report. Pass your verdict and evidence back to duet. Do not merge or deploy.

A [dot can delegate work to Codex](https://developers.openai.com/training/walkthroughs/dots/work-and-codex). If the dot lacks shell access, give one authorized Codex task the reviewer prompt and the actual clone paths. Ask it to return the state commit and review result. Keep the dot from running the same transfer in parallel. If the runner lacks access, leave ownership unchanged and report the blocker.

## Exercise the handoff without a project

Run `sh tests/team.sh` from the template root. The test creates a temporary bare Git remote and three local clones. It passes synthetic notes through duet → grok → dots → duet and checks rejection of stale and wrong-owner writes. No provider accounts are involved.

For a live smoke test, use a fresh private copy and substitute the following task for the project work in all three prompts. Each agent should append its ID to the note and pass it on once. Stop when duet receives the note back.

```sh
printf 'Record each ID in order. No project edits.\n' |
  ./handoff pass unassigned duet "$(git rev-parse HEAD)"
```

After each successful claim, use the full revision printed by that claim. For example, with the saved revision in the shell variable `revision`, duet runs:

```sh
{ cat HANDOFF.md; printf 'duet\n'; } | ./handoff pass duet grok "$revision"
```

The final owner should be duet, with four transfer entries in history.md including the initial assignment. If a push times out, inspect remote main before retrying. Anyone with read access can see every inbox.


## Scheduled runs

Schedule one invocation per environment with its existing scheduler. For example, on the Grok host, run the following from the private clone. Replace the last argument with the path to your own trusted provider adapter.

```sh
./turn grok dots duet /path/to/grok-worker
```

The arguments are the worker ID, normal recipient, quota fallback and command. The wrapper claims first. It gives the command the current note, shared knowledge and recent history on stdin. The command works in a separate project checkout and writes **only a complete replacement note** to stdout. Send logs to stderr. Never let note contents select a command.

- Exit 0 passes the note to dots.
- Exit 42 passes it to duet. Reserve 42 for a confirmed usage limit with work safely paused. Include any partial results and pending actions. If the provider stops before it can write a note, the adapter must preserve the previous task and state what remains unknown.
- Other failures or empty notes leave the claim in place. The next scheduled run cannot take over.

The wrapper runs once. It does not query providers, wake another machine or retry. Use one scheduler per ID. Pause schedules when a task is complete or pass to a human ID with no scheduler. To test the wrapper without accounts, run `sh tests/run.sh` in the public template.

## Recover an interrupted run

Stop the original worker and its schedule. Inspect remote main in a fresh clone. Run `./handoff read grok` for the current owner and check the run ID, project changes and external actions. If the original push already transferred the task, leave it alone. If you cannot tell whether a side effect succeeded, wait for confirmation.

Once the operator has confirmed the worker stopped and reconciled the results, save the displayed revision in `revision` and write the corrected note outside the clone. To release the claim back to the same owner:

```sh
./handoff pass grok grok "$revision" < ../recovered.md
```

Never force-push a rejected claim. Use a fresh clone for the next run if a failed push left local commits behind. Claims coordinate cooperating workers in one repo. They cannot undo an external action or keep a writer with repo access from bypassing the protocol.
