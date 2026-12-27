#!/bin/bash

source ./database.sh

select choice in "Create Database" "List Database" "Connect To Databases" "Drop Database" "Exit"
do
	case $REPLY in
		1) create_database
			;;
		2) list_databases
			;;
		3) connect_database
			;;
		4) Echo "Dropping a Database"
			;;
		5) Echo "Exiting"
			break
			;;
		*) Echo "Invalid Choice"
			;;
	esac
done
