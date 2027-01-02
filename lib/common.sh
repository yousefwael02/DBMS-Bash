#!/usr/bin/bash

list_tables() {
    local db_path=$1 # ./Databases/DB1
    ls "$db_path"
}

get_table() {
    local db_path=$1
    local output
    output=$(list_tables "$db_path")

    # If the output is empty, there are no tables, so raise an error
    if [[ -z $output ]]; then
        local db_name=${db_path%/}
        db_name=${db_name##*/}
        echo "$db_name is currently empty. Create a table first." >&2
        return 1
    fi

    local tables
    readarray -t tables <<< "$output"

    # Use stderr because callers capture stdout as the table name
    echo "Select a table (q to cancel):" >&2
    local choice
    select choice in "${tables[@]}"
    do
        # Using double brackets is a bash keyword and safer
        # if the input is an invalid menu number, choice stores an empty value
        if [[ -n $choice || $REPLY == "q" ]]
        then
            break
        fi
        echo "Invalid choice, try again" >&2
    done
    echo >&2

    # choice is empty if the user typed q or pressed Ctrl+D
    # Returning 1 makes the callers stop, since they use: || return 1
    if [[ -z $choice ]]; then
        echo "Operation cancelled" >&2
        return 1
    fi
    echo "$choice"
}

get_primary_key() {
    local pk_type=$1
    local primary_key

    # Validate PK in case of int
    while true
    do
        read -r -p "Input primary key: " primary_key || return 1 # read fails on Ctrl+D
        if [[ $pk_type == "int" ]]; then
            validate_int "$primary_key" || continue
            primary_key=$((10#$primary_key))
        fi
        break
    done
    
    echo "$primary_key"
}

get_types() {
    # outputs types, line separated, from metadata
    local meta_path=$1
    grep '^types=' "$meta_path" | cut -d= -f2 | tr , '\n'
}

get_pk_type() {
    local meta_path=$1
    grep '^types=' "$meta_path" | cut -d= -f2 | cut -d, -f1
}

get_columns() {
    # outputs columns, line separated, from metadata
    local meta_path=$1
    grep '^names=' "$meta_path" | cut -d= -f2 | tr , '\n'
}