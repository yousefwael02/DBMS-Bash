Edge cases and issues to handle later.

## General
- There are many redundancies in the operations file, probably need refactoring
    - See if using global variables for the current selected table is better (data/metadata/paths/columns/types/etc..)

## insert.sh
- `Ctrl+D` at a prompt `read -r -p "${names[i]} (${types[i]}): " input`: read fails, and for the key or an int column the loop repeats forever. Return if read fails.
- Int keys: 1 and 01 both pass the uniqueness check, though they're the same number.