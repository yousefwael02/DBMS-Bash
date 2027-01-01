#!/bin/bash

#ROOTPATH="$DATABASE/$DBNAME"

create_table() {
	read -p "Enter table name: " TBNAME
	validate_name "$TBNAME" || return 1

	if [ -d "$DATABASE/$DBNAME/$TBNAME" ]; then
		echo "Table already exists"
		return 1
	fi

	# Validate the count before creating any files, so a bad one doesn't leave a broken table
	read -p "Enter number of columns: " COLS
	validate_int "$COLS" || return 1
	COLS=$((10#$COLS)) # remove leading zeros, otherwise 08 is read as octal
	if [[ $COLS -eq 0 ]]; then
		echo "Number of columns must be more than 0"
		return 1
	fi

	mkdir "$DATABASE/$DBNAME/$TBNAME"
	touch "$DATABASE/$DBNAME/$TBNAME/data.csv"
	touch "$DATABASE/$DBNAME/$TBNAME/metadata"
	echo "table=$TBNAME" >> "$DATABASE/$DBNAME/$TBNAME/metadata"
	echo "columns=$COLS" >> "$DATABASE/$DBNAME/$TBNAME/metadata"

	NAMES=""
	for ((i=1; i <= $COLS; i++)); do
		read -p "Enter column $i name: " COLNAME
		while ! validate_name "$COLNAME"
		do
			read -p "Enter column $i name: " COLNAME
		done
		NAMES+="$COLNAME,"
	done
	echo "names=${NAMES%?}" >> "$DATABASE/$DBNAME/$TBNAME/metadata"

	TYPES=""
	for ((i=1; i <= $COLS; i++ )); do
		read -p "Enter column $i datatype: " COLTYPE
		while [[ "$COLTYPE" != "int" && "$COLTYPE" != "string" ]];
		do
			read -p "Datatype can only be int or string: " COLTYPE
		done
		TYPES+="$COLTYPE,"
	done
	echo "types=${TYPES%?}" >> "$DATABASE/$DBNAME/$TBNAME/metadata"
	echo "Table created successfully"
}

list_tables() {
	ls "$DATABASE/$DBNAME"
}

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








