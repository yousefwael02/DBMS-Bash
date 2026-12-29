Edge cases and issues to handle later.

## General
- There are many redundancies in the operations file, probably need refactoring
    - See if using global variables for the current selected table is better (data/metadata/paths/columns/types/etc..)
- `delete.sh:7-22` and `update.sh:9-25` repeat the same opening steps (pick a table, check it isn't empty, read a key, check it exists). Move them into one helper in `common.sh` that sets the caller's `local` variables.
    - Call the helper directly, not inside `$(...)`, or the variables are lost in the subshell.

## Ctrl+D (end of input)
`read` and `select` fail on `Ctrl+D`, and the code doesn't check for it.
- `get_table` (`common.sh`): `Ctrl+D` at the table menu returns an empty table name with status 0, so the operation carries on. It should return non-zero.
- `get_primary_key` (`common.sh`): a string key comes back empty with status 0. Return non-zero if `read` fails, and have the callers check it.
- Value prompts in `insert.sh` and `update.sh`: `Ctrl+D` is treated like an empty value. Return if `read` fails.
- If input comes from a file or pipe instead of the terminal, the int and primary key loops repeat forever. Checking `read` fixes this too.

## insert.sh
- Int keys: 1 and 01 both pass the uniqueness check, though they're the same number.