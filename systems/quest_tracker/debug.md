# quest_tracker: debug lines

The tracker writes with `sm.debug_write`, so its lines appear only when the sysop turns
debugging on (`[scripts.debug]` in silvermere's config), in
`<data_dir>/logs/debug/quest_tracker--<name>.log`.

## `sync`

The sync at the first call in play, once a start:

| Line | Means |
|---|---|
| `pack <name> is number <n>` | a pack registered its first quest and was given its `pack_id` |
| `added <pack>:<key>` | a quest new to the tables |
| `updated <pack>:<key>` | a quest whose definition changed (its names, description, series, step, `general` or `ui_tracking`), or that was retired and is defined again |
| `retired <pack>:<key>, no pack defines it; its progress is kept` | a quest in the tables that no pack defined this start: its pack wasn't loaded, or it dropped or renamed the quest |

A quest retired by mistake comes back unharmed when its pack defines it again: retiring
deletes nothing.
