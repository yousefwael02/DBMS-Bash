#!/bin/bash

drop_table() {
	read -p "Enter table name: " TBNAME
	if [[ ! -d $DATABASE/$DBNAME/$TBNAME && -n $TBNAME ]]; then
		echo "Table does not exist"
	elif [[ -n $TBNAME ]]; then
		rm -rf "$DATABASE/$DBNAME/$TBNAME"		
		echo "Table deleted successfully"
	else
		echo "Enter an existing table name"
	fi
}
