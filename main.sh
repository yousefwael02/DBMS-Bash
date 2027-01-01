#!/bin/bash

SCRIPT_DIR=$(dirname "${BASH_SOURCE[0]}")

# table.sh must come after common.sh: both define list_tables, and the last one wins
for file in "$SCRIPT_DIR"/operations/*.sh "$SCRIPT_DIR"/{database,table,validation}.sh
do
	source "$file"
done

select choice in "Create Database" "List Database" "Connect To Databases" "Drop Database" "Exit"
do
	case $REPLY in
		1) create_database
			;;
		2) list_databases
			;;
		3) connect_database
			;;
		4) echo "Dropping a Database"
			;;
		5) echo "Exiting"
			break
			;;
		*) echo "Invalid Choice"
			;;
	esac
done
