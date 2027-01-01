#!/usr/bin/bash

insert_into_table() {
    local db_path=$1
    local table
    table=$(get_table "$db_path") || return 1

    local data_path="$db_path/$table/data.csv"
    local meta_path="$db_path/$table/metadata"

    local names
    local types
    readarray -t names < <(get_columns "$meta_path")
    readarray -t types < <(get_types "$meta_path")

    echo "Required columns: ${names[@]}"

    # an array that we will make a string later
    local row_parts=()
    local input
    local i
    for i in "${!names[@]}"
    do
        while true
        do
            read -r -p "${names[i]} (${types[i]}): " input || return 1 # read fails on Ctrl+D
            input=$(validate_input "$input" "${types[i]}" "$i" "$data_path") || continue

            row_parts+=("$input") # without () it would append text to the first element
            break
        done
    done

    local row=$(IFS=,; echo "${row_parts[*]}")

    # Add a new line if the file doesn't end with one (in case of manual entry of data was done)
    if [[ -n $(tail -c 1 "$data_path") ]]; then
        echo >> "$data_path"
    fi

    echo "$row" >> "$data_path"
    echo
    echo "Data recorded successfully."
    return 0
}
