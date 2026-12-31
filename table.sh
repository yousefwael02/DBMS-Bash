#!/bin/bash

#ROOTPATH="$DATABASE/$DBNAME"

create_table() {
	read -p "Enter table name: " TBNAME
	if [ -d $DATABASE/$DBNAME/$TBNAME ]; then
		echo "Table already exists"
	else
		mkdir $DATABASE/$DBNAME/$TBNAME
		touch $DATABASE/$DBNAME/$TBNAME/data.csv
		touch $DATABASE/$DBNAME/$TBNAME/metadata
		echo "table=$TBNAME" >> $DATABASE/$DBNAME/$TBNAME/metadata
		read -p "Enter number of columns: " COLUMNS
		echo "columns=$COLUMNS" >> $DATABASE/$DBNAME/$TBNAME/metadata
		NAMES=""
		for ((i=1; i <= $COLUMNS; i++)); do
			read -p "Enter column $i name: " COLNAME
			NAMES+="$COLNAME,"
		done
		echo "names=${NAMES%?}" >> $DATABASE/$DBNAME/$TBNAME/metadata
		TYPES=""
		for ((i=1; i <= $COLUMNS; i++ )); do
			read -p "Enter column $i datatype: " COLTYPE
			TYPES+="$COLTYPE,"
		done
		echo "types=${TYPES%?}" >> $DATABASE/$DBNAME/$TBNAME/metadata
		echo "Table created successfully"
	fi
}

list_tables() {
	ls $DATABASE/$DBNAME
}

drop_table() {
	read -p "Enter table name: " TBNAME
	if [ ! -d $DATABASE/$DBNAME/$TBNAME ]; then
		echo "Table does not exist"
	else
		rm -rf $DATABASE/$DBNAME/$TBNAME		
		echo "Table deleted successfully"
	fi
}








