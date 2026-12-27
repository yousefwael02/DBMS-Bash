#!/usr/bin/bash

list_tables() {
    local db_path=$1 # ./Databases/DB1
    ls $db_path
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

    local choice
    select choice in "${tables[@]}"
    do
        # Using double brackets is a bash keyword and safer
        # if the input is an invalid menu number, choice stores an empty value
        if [[ -n $choice ]]
        then
            break
        fi
        echo "Invalid choice, try again" >&2
    done
    echo "$choice"
}