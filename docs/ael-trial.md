# AEL trial

This note records the trial of [AEL](https://github.com/0xff-ai/ael) 0.2.0 from #229: what it checks in this repository, what was hard, and whether it is worth keeping.

## What `.ael/` records

- **Ownership.** One component per package, plus `config_cli` for `rulepack/config/cli.py` and `scripts` for the CI scripts. `ael check` fails on a Python file no component owns, so a new package needs an entry.
- **Boundaries.** Every cross-component import is declared with a purpose. The `forbids` repeat the import-linter contracts in `pyproject.toml` for engine, utils and config, and no more: an observed one-way import is not a rule.
- **One decision.** "Build packs in one place" from AGENTS.md (#247, #252), as a decision with its rejected alternatives, an invariant, the `load_packs` signature and the test that guards it.

`ael check --strict --depth` passes on this branch. Adding `from rulepack.config import ConfigError` to `rulepack/engine/sarif.py` fails it with `arch/forbidden-dep`. The `AEL check` CI job runs `ael check --yes --strict` against the merge base on every pull request and writes `ael diff` to the job summary.

## What was hard

- **No Windows build.** The npm package installs on Windows but exits with `unsupported platform (win32/x64)` ([0xff-ai/ael#45](https://github.com/0xff-ai/ael/issues/45)). It runs in the devcontainer, so the hooks it offers (`ael hook install`) cannot run on a Windows host.
- **Worktrees in the container.** A `git worktree` checkout stores a Windows path in `.git`, so git inside the container cannot open it. Pointing `GIT_DIR` at the worktree let `ael check` run, but `ael scan` still saw no Git history, and the variable leaked into the test fixtures' own `git` commands, which wrote to the shared repository config. Open a regular clone in the container.
- **Two sources of boundary rules.** import-linter already enforces the `forbids`, with finer rules AEL cannot express: "only `rulepack.cli` may import a feature's CLI" and "a package's internals are private". Each boundary change now has to be made in both places.
- **Hand-written spec.** `ael setup` writes no spec; the agent drafts `.ael/system.k` from `ael scan` and `ael reconcile`. The draft for this repository took one session, and `ael reconcile` made the missing `uses` easy to find.

## Is it worth keeping?

What AEL adds over import-linter is the edit contract: `ael contract rulepack/packs/sources.py` tells an agent which decision governs the file, why, and which test to run, and the lock flags a change to the `load_packs` signature for review. The cost is a second set of boundary rules and a tool that does not run on Windows, where this repository is maintained.

Keep the trial running while it costs little, and decide once [0xff-ai/ael#45](https://github.com/0xff-ai/ael/issues/45) is answered. If AEL gains Windows support, move the import-linter contracts it can express into `.ael/` so each rule lives in one place; if it does not, remove `.ael/`, the `AEL check` job and the devcontainer.
