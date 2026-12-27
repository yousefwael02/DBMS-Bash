#!/bin/bash

create_table() {
	read -p "Enter table name: " TBNAME
	if [ -f $DATABASE/$DBNAME/$TBNAME.csv ]; then
		echo "Table already exists"
	else
		touch $DATABASE/$DBNAME/$TBNAME.csv
		echo "Table created successfully"
	fi
}
