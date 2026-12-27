#!/bin/bash

source ./table.sh

DATABASE="Databases"

if [ ! -d $DATABASE ]; then
	mkdir -p $DATABASE
fi

create_database() {
	read -p "Enter database name: " DBNAME
	if [ -d $DATABASE/$DBNAME ]; then
		echo "Database already exists"
	else
		mkdir $DATABASE/$DBNAME
		echo "Database created successfully"
	fi
}

list_databases() {
	ls $DATABASE
}

connect_database() {
	read -p "Enter database name: " DBNAME
	if [ ! -d $DATABASE/$DBNAME ]; then
		echo "Database does not exsit"
	else
		select choice in "Create table" "List tables" "Drop tables" "Store table metadata" "return to main menu"
		do
			case $REPLY in
				1) create_table
					;;
				2) list_tables $DATABASE/$DBNAME
					;;
				3) drop_table $DATABASE/$DBNAME
					;;
				4) store_table_metadata $DATABASE/$DBNAME
					;;
				5) echo "Returning to main menu"
					break
					;;
				*) echo "Invalid choice"
			esac
		done
	fi
}









