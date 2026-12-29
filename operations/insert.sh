#!/usr/bin/bash

# since sourcing runs from the dir where the script is ran from, it's safer to use this
# BASH_SOURCE[0] is the path of this file
# dirname keeps the dir path only and remove the file
# Then we can access common.sh since we know its our sibling
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../validation.sh"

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

    echo
    echo "Required columns: ${names[@]}"

    # an array that we will make a string later
    local row_parts=()
    local input
    local i
    for i in "${!names[@]}"
    do
        while true
        do
            read -r -p "${names[i]} (${types[i]}): " input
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
    echo "Data recorded successfully."
    return 0
}
