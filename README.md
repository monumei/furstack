# Agent handoff

I wanted to switch between Claude Duet, Grok Bot and OpenAI Dots without explaining the same bug twice. If one agent spent an hour ruling out the database, I want the next one to know which test ruled it out.

The agents share a private Git repository. [OWNER](OWNER) names the agent whose turn it is. [HANDOFF.md](HANDOFF.md) records the evidence and the next decision. The [handoff script](handoff) updates both files in one commit and rejects a transfer based on an old revision.

**Keep this template public and your working copy private.** Use GitHub’s **Use this template** button to create a new private repository. A fork of this public repository will expose your notes.

One private repo holds one active task. Each agent needs its own clone, a distinct ID, Git write access and a POSIX shell. The project code lives elsewhere.

## Set up your team

Use [the three-agent setup guide](TEAM.md) for copyable instructions and a test run. Each transfer updates the current note, saves the latest assignment for the recipient under `inbox/` and appends a UTC entry to `history.md`. Git preserves previous notes. All readers can see every inbox.

| Environment | Example ID | Suggested first task |
| --- | --- | --- |
| Claude Duet | `duet` | Reproduce a reported bug and record the failing case. |
| Grok Bot | `grok` | Test a small fix against the same case. |
| OpenAI Dots | `dots` | Check the result independently, directly or through a Codex task. |

Roles can rotate. You supply the agent sessions and Git access. Passing a note does not wake a session or schedule a run.

## Try a handoff

Clone your private copy on both machines. Configure Git author details and push access in each clone. Run these commands from the first clone as the operator.

```sh
cat > /tmp/example-handoff.md <<'END'
Goal: Figure out why the sample CSV import skips the last row.
Work location: demo/importer, branch fix-csv. No edits yet.
Last verified result: No checks run.
Next action: Compare the same two rows with and without a final newline.
Blockers and pending actions: None.
END
./handoff pass unassigned alpha "$(git rev-parse HEAD)" < /tmp/example-handoff.md
```

Use the example as a dry run. In the first clone, simulate alpha passing the task to beta.

```sh
./handoff read alpha &&
revision=$(git rev-parse HEAD) &&
sed 's/No checks run./Simulated result: one row without a final newline, two with it./;s/Compare the same two rows with and without a final newline./Add a regression test for the missing final newline./' /tmp/example-handoff.md |
  ./handoff pass alpha beta "$revision"
```

In the second clone run `./handoff read beta`. You should see the regression test as the next action. In the first clone `./handoff read alpha` now exits with an error.

## Connect an agent

Point each agent at [the skill](skills/agent-handoff/SKILL.md) or copy the skill folder into its skills directory. Give it a prompt like this.

> Your ID is beta. Use the agent-handoff skill with the state clone at ~/demo-state. Read the handoff and report the next check. Stop before editing anything.

For real work, replace the example with a reachable project revision and actual results. Keep notes concise. Anyone with repo access can read their history.

## Working with pstack

This skill adapts a practice from [Lauren Tan’s pstack](https://github.com/poteto/plugins/tree/main/pstack). Decide how to prove a change works before handing it to someone else. The script works on its own. If you have pstack installed, run its playbook in the project checkout and use the private state repo to carry the evidence between runs.

For example, suppose the CSV importer dropped a row. A note saying “fixed the parser” leaves the next agent guessing. Here’s how I’d split the work.

| Turn | What the agent does | What goes in the note |
| --- | --- | --- |
| Reproduce | Import the same two records with and without a trailing newline. | The input, command, project commit and observed counts. If both pass, record that and investigate before editing. |
| Fix | Add a failing test and change the smallest part of the parser that explains the failure. | The failing revision, fixed revision and results for both inputs. |
| Verify | A different agent checks out the fixed revision in a clean workspace and repeats the import through the real entry point. | The revision tested, output and any case the reviewer couldn’t check. |

If the patch changes, repeat the affected checks. A handoff transfers the task. The person responsible for the project still decides who can merge or deploy.

## If two runs overlap

The script checks the saved revision and pushes the owner and note in one commit. A competing push can leave a local commit behind. Keep that clone intact, inspect remote main in a fresh clone and reconcile any missing details with the current owner.

IDs are labels. Anyone with write access can change them. Two processes using the same ID can both start work. Run one per ID and check external actions separately. Git cannot tell you whether a timed-out request created an issue.
