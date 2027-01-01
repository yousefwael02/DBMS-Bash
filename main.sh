#!/bin/bash

SCRIPT_DIR=$(dirname "${BASH_SOURCE[0]}")
DATABASE="$SCRIPT_DIR/Databases" # used by database.sh and table.sh, so set it before sourcing them

# table.sh must come after common.sh: both define list_tables, and the last one wins
for file in "$SCRIPT_DIR"/operations/*.sh "$SCRIPT_DIR"/{database,table,validation}.sh
do
	source "$file"
done

select choice in "Create Database" "List Database" "Connect To Databases" "Drop Database" "Exit"
do
	echo
	case $REPLY in
		1) create_database
			;;
		2) list_databases
			;;
		3) connect_database
			;;
		4) drop_database
			;;
		5) echo "Exiting"
			break
			;;
		*) echo "Invalid Choice"
			;;
	esac
	echo # empty line for prettier output
	REPLY="" # simulate pressing enter so the menu appears again immediately
done
