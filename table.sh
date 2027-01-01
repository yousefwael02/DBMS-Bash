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
		read -p "Enter number of columns: " COLS
		if validate_int "$COLS"; then
			echo "columns=$COLS" >> $DATABASE/$DBNAME/$TBNAME/metadata
			NAMES=""
			for ((i=1; i <= $COLS; i++)); do
				read -p "Enter column $i name: " COLNAME
				NAMES+="$COLNAME,"
			done
			echo "names=${NAMES%?}" >> $DATABASE/$DBNAME/$TBNAME/metadata
			TYPES=""
			for ((i=1; i <= $COLS; i++ )); do
				read -p "Enter column $i datatype: " COLTYPE
				while [[ "$COLTYPE" != "int" && "$COLTYPE" != "string" ]];
				do
					read -p "Datatype can only be int or string: " COLTYPE
				done
				TYPES+="$COLTYPE,"
			done
			echo "types=${TYPES%?}" >> $DATABASE/$DBNAME/$TBNAME/metadata
			echo "Table created successfully"
		fi 
	fi
}

list_tables() {
	ls $DATABASE/$DBNAME
}

drop_table() {
	read -p "Enter table name: " TBNAME
	if [[ ! -d $DATABASE/$DBNAME/$TBNAME && -n $TBNAME ]]; then
		echo "Table does not exist"
	elif [[ -n $TBNAME ]]; then
		rm -rf $DATABASE/$DBNAME/$TBNAME		
		echo "Table deleted successfully"
	else
		echo "Enter an existing table name"
	fi
}








