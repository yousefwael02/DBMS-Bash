#!/bin/bash

DATABASE="Databases"

if [[ ! -d $DATABASE ]]; then
	mkdir -p $DATABASE
fi

create_database() {
	read -p "Enter database name: " DBNAME
	if [[ -d "$DATABASE/$DBNAME" && -n "$DBNAME" ]]; then
		echo "Database already exists"
	elif [[ -n "$DBNAME" ]]; then
		mkdir $DATABASE/$DBNAME
		echo "Database created successfully"
	else
		echo "Please enter a valid name"
	fi
}

list_databases() {
	ls $DATABASE
}

connect_database() {
	read -p "Enter database name: " DBNAME
	local db_path=$DATABASE/$DBNAME

	if [ ! -d "$db_path" ]; then
		echo "Database does not exsit"
	else
		select choice in "Create table" "List tables" "Drop tables" "Select from Table" "Insert to Table" "Update Table" "Delete from Table" "return to main menu"
		do
			case $REPLY in
				1) create_table
					;;
				2) list_tables
					;;
				3) drop_table
					;;
				4) select_from_table "$db_path"
					;;
				5) insert_into_table "$db_path"
					;;
				6) update_table_by_pk "$db_path"
					;;
				7) delete_from_table "$db_path"
					;;
				8) echo "Returning to main menu"
					break
					;;
				*) echo "Invalid choice"
			esac
		done
	fi
}

drop_database() {
	read -p "Enter database name: " DBNAME
	local db_path=$DATABASE/$DBNAME

	if [[ ! -d $db_path && -n $DBNAME ]]; then
		echo "Database does not exist"
	elif [[ -n $DBNAME ]]; then
		rm -rf $db_path
		echo "Database deleted successfully"
	else
		echo "Enter a valid name"
	fi
}







