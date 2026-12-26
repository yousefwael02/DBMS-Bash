Edge cases and issues to handle later.

## insert.sh
- `Ctrl+D` at a prompt `read -r -p "${names[i]} (${types[i]}): " input`: read fails, and for the key or an int column the loop repeats forever. Return if read fails.
- Int keys: 1 and 01 both pass the uniqueness check, though they're the same number.