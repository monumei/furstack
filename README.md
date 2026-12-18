# Agent handoff

I use this pattern when I start work with one agent and want another to pick it up. Each agent reads the same short note. Git keeps the older versions so the next agent can see why a decision changed.

One private repo holds one active task. Each agent needs its own clone, a distinct ID, Git write access and a POSIX shell. The project code lives elsewhere.

## Try a handoff

Create a **private** copy using **Use this template**. Clone that copy on both machines. Run these commands from the first clone as the operator.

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

## If two runs overlap

The script checks the saved revision and pushes the owner and note in one commit. A competing push can leave a local commit behind. Keep that clone intact, inspect remote main in a fresh clone and reconcile any missing details with the current owner.

IDs are labels. Anyone with write access can change them. Two processes using the same ID can both start work. Run one per ID and check external actions separately. Git cannot tell you whether a timed-out request created an issue.
