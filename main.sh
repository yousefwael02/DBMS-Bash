#!/bin/bash

select choice in "Create Database" "List Database" "Connect To Databases" "Drop Database" "Exit"
do
	case $REPLY in
		1) Echo "Creating Database"
			;;
		2) Echo "Listing Database"
			;;
		3) Echo "Connecting to Database"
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
