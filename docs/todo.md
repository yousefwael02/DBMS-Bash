Edge cases and issues to handle, highest priority first in each section.

# Must handle immediately

## 1. Empty database or table name (Yousef)
- [ DONE ] **Data loss:** an empty name in Drop Table makes `rm -rf` delete the whole current database. If the database name was also left empty at Connect, it deletes all databases.
- [ DONE ] Create Database and Create Table report "already exists", and Connect accepts an empty name.

## 2. Create Table accepts anything (Yousef)
- [ DONE ] The column count and data types are not validated, so a table can be saved with broken metadata.

## 3. Drop Database is not implemented (Yousef)
- [ DONE ] Choosing it in the main menu only prints a message (`main.sh`). It is a required feature.

## 4. Databases folder depends on where you run the script (Yousef)
- [ ] `database.sh` uses the relative path `Databases`, so the folder is created in the current directory. The project description wants it in the same location as the script.

## 5. `COLUMNS` name clash (Yousef)
- [ DONE ] `table.sh` uses `COLUMNS` (not `local`) for the number of table columns. `select` uses the same variable to lay out menus, so creating a table changes how later menus look. Rename it.

# Other

## User experience
- [ ] **Menu doesn't reappear after an action** (Yousef). You have to press Enter to see it again.
- [ ] **Database menu is hard to read** (Yousef). It is split into two rows of four options.
- [ ] **Connect to Database asks you to type the name** (Yousef). Show the existing databases and let the user pick one.
- [ ] **No message asking to select a table** (Osama) before the table list.
- [ ] **Update shows the current row with no label** (Osama).
- [ ] **No spacing between operations and output** (Osama, Yousef).

## Ctrl+D (end of input)
`read` and `select` fail on `Ctrl+D`, and the code doesn't check for it.
- [ ] `get_table` (`common.sh`) (Osama): `Ctrl+D` at the table menu returns an empty table name with status 0, so the operation carries on. It should return non-zero.
- [ ] `get_primary_key` (`common.sh`) (Osama): a string key comes back empty with status 0. Return non-zero if `read` fails, and have the callers check it.
- [ ] Value prompts in `insert.sh` and `update.sh` (Osama): `Ctrl+D` is treated like an empty value. Return if `read` fails.
- [ ] If input comes from a file or pipe instead of the terminal, the int and primary key loops repeat forever (Osama). Checking `read` fixes this too.

## Refactoring
- [ ] `list_tables` is defined in both `table.sh` and `common.sh` (Osama, Yousef). The one sourced last silently replaces the other, so `get_table` currently runs the `table.sh` version and its argument is ignored. Keep one, or rename one.
- [ ] There are many redundancies in the operations file, probably need refactoring (Osama).
- [ ] `delete.sh:7-22` and `update.sh:9-25` repeat the same opening steps (Osama) (pick a table, check it isn't empty, read a key, check it exists). Move them into one helper in `common.sh` that sets the caller's `local` variables.
    - Call the helper directly, not inside `$(...)`, or the variables are lost in the subshell.
