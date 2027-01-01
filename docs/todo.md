Edge cases and issues to handle, highest priority first in each section.

# Other

## User experience
- [ ] **Connect to Database asks you to type the name** (Yousef). Show the existing databases and let the user pick one.
- [ ] **Update shows the current row with no label** (Osama).

## Refactoring
- [ ] `list_tables` is defined in both `table.sh` and `common.sh` (Osama, Yousef). The one sourced last silently replaces the other, so `get_table` currently runs the `table.sh` version and its argument is ignored. Keep one, or rename one.
- [ ] There are many redundancies in the operations file, probably need refactoring (Osama).
- [ ] `delete.sh:7-22` and `update.sh:9-25` repeat the same opening steps (Osama) (pick a table, check it isn't empty, read a key, check it exists). Move them into one helper in `common.sh` that sets the caller's `local` variables.
    - Call the helper directly, not inside `$(...)`, or the variables are lost in the subshell.
