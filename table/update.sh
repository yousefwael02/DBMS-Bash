#!/usr/bin/bash

update_table_by_pk() {
    local db_path=$1

    # Get table name
    local table
    table=$(get_table "$db_path") || return 1
    local data_path="$db_path/$table/data.csv"
    local meta_path="$db_path/$table/metadata"

    # Check if table is empty
    if [[ ! -s $data_path ]]; then
        echo "$table is empty"
        return 0
    fi

    # Get and validate PK type
    local pk_type=$(get_pk_type "$meta_path")
    local primary_key # on its own line, because local would hide the exit status
    primary_key=$(get_primary_key "$pk_type") || return 1

    # Validate PK existance
    validate_pk_exists "$primary_key" "$data_path" || return 0

    # Print row for reference
    echo
    display_row_by_pk "$data_path" "$meta_path" "$primary_key"

    # Get update column
    local columns
    local types
    readarray -t columns < <(get_columns "$meta_path")
    readarray -t types < <(get_types "$meta_path")
    
    echo
    echo "Select the column to update (q to cancel):"
    local update_col
    select update_col in "${columns[@]}"
    do
        # Using double brackets is a bash keyword and safer
        # if the input is an invalid menu number, choice stores an empty value
        if [[ -n $update_col || $REPLY == "q" ]]; then break; fi

        echo "Invalid choice, try again" >&2
    done

    echo

    # update_col is empty if the user typed q or pressed Ctrl+D
    if [[ -z $update_col ]]; then
        echo "Operation cancelled"
        return 0
    fi

    # Get Update value
    local update_val
    local field_num=$REPLY
    local col_index=$((REPLY-1))
    while true
    do
        read -r -p "Input new value: " update_val || return 1 # read fails on Ctrl+D
        update_val=$(validate_input "$update_val" "${types[col_index]}" "$col_index" "$data_path") || continue
        break
    done
    
    # Update
    awk -i inplace -v pk="$primary_key" -v fn="$field_num" -v val="$update_val" \
    'BEGIN {FS=OFS=","} ($1 "") == pk {$fn= val} 1' "$data_path"

    if [[ $? == 0 ]]; then
        echo
        echo "Value updated successfully."
        # If the primary key itself was updated, the row now has the new key
        if [[ $col_index -eq 0 ]]; then
            primary_key=$update_val
        fi
        display_row_by_pk "$data_path" "$meta_path" "$primary_key"
        return 0
    else
        echo "Failed to update value."
        return 1
    fi
}