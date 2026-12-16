---
name: silvermere-pack-pr
description: Ship a silvermere-modules change — branch naming, pack version bump, README row, design doc and book updates, the checks, commit message and pull request on jyurkiw/silvermere-modules. Use when a pack change is ready to commit, push or open as a PR, or when the user asks to ship, commit or PR pack work.
---

# Shipping a pack change

Commit and push only when the user asks. Keep each PR small: one rule or one feature, with
its tests and a mutation check.

## Branch

Off `main`, named `<pack>/<topic>` or `<pack>/NN-<topic>` for a numbered series:
`armsman/stomp-draw`, `armsman/longer-cooldowns`, `zone/01-old_trade_road`,
`sysop/room-command`. Never bare `git stash` to switch: commit, or stash with a name and say so.

## Where a new pack goes

In one of `abilities/`, `classes/`, `items/`, `monsters/`, `quests/`, `races/`, `systems/`,
`tools/` or `zones/`, by what it's mainly for (the README's Layout section has the rule and examples). The
folder's name is the pack's `name`, with underscores (`war_mage`). Every `depends` entry gives
its `source` (`jyurkiw/silvermere-modules:<folder>/<pack>`): a plain name is only found beside
the pack, in the same folder.

## Before committing

1. **Version:** bump the pack's `pack.toml` `version` (a new rule or setting is a minor bump:
   0.2.0 to 0.3.0; a fix is a patch).
2. **Docs that go with it:**
   - The pack's `design/*.md` where the build changed a decision.
   - The README: the pack's row in its folder's table (what it adds, and what it needs: other
     packs, silvermere-lua PRs), and for a new pack its `scripts install` line under Installing.
   - `book/src/`: the pack's tutorial if it changes what the tutorial shows, `docs/hooks.md`
     "Used by" for a hook newly used, and a new tutorial for a new kind of pack (add it to
     `SUMMARY.md`).
3. **Checks:** `cargo fmt --check`, `cargo clippy --locked --all-targets -- -D warnings`,
   `cargo test --locked`, and `mdbook build book` if the book changed. All must pass.
4. **Cargo pin:** `main`, unless the change needs an unmerged silvermere-lua branch
   (`silvermere-engine-hook`); then the PR body says which PR must merge first.
5. **Don't commit** secrets, `target/`, or the stock database. Commit `ids.lock` when the pack
   makes records.

## Commit

A one-line subject saying what the player or sysop gets ("STOMP turns the room's foes on the
armsman"), a body if it needs one, and the trailer:

```
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

## Pull request

- `gh pr create --repo jyurkiw/silvermere-modules --base main`. Always pass `--repo`.
- **The body:**
  - what changed and why;
  - how it was tested, including the mutants that were tried and failed;
  - anything that must merge first.

  End it with:

  ```
  🤖 Generated with [Claude Code](https://claude.com/claude-code)
  ```

  On Windows write the body to a file with Python (`newline=''`, `PYTHONIOENCODING=utf-8`) and
  pass `--body-file`, so backticks and the emoji survive the shell.
- After opening, watch CI. A failure in the pack's checks is yours to fix. A known flaky
  engine test means a rerun, which you mention.
- Posting comments under the user's account needs their yes first. Never enable auto-merge
  unless asked. Never push a tag.
