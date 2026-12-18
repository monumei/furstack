# Contributing

For a bug, include the starting owner, the order of events, and what you expected to see on remote main. Use made-up notes and scrub private paths.

For a PR, explain why the change matters and how you tested it. If you fixed a race, show a test that fails without the fix. Run both scripts from a clone of the public template.

```sh
sh tests/team.sh
sh tests/run.sh
```

They use temporary local Git remotes. A rejected push during the race test is expected. Both scripts should exit zero. Keep the runtime to Git, a POSIX shell and common Unix tools.
