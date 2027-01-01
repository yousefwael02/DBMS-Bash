#!/usr/bin/bash

delete_from_table() {
    local db_path=$1
    local table
    table=$(get_table "$db_path") || return 1

    local data_path="$db_path/$table/data.csv"
    local meta_path="$db_path/$table/metadata"

    # Check if table is empty
    if [[ ! -s $data_path ]]; then
        echo "$table is empty"
        return 0
    fi

    # Get and validate PK
    local pk_type=$(get_pk_type "$meta_path")
    local primary_key # on its own line, because local would hide the exit status
    primary_key=$(get_primary_key "$pk_type") || return 1
    validate_pk_exists "$primary_key" "$data_path" || return 0

    # Delete if exists
    # Using ($1 "") concats an empty string to enforce string comparison
    # Which would otherwise, for example, delete both 7 and 07 for string codes
    awk -i inplace -v pk="$primary_key" \
    'BEGIN {FS=OFS=","} ($1 "") !=pk {print $0}' "$data_path"

    if [[ $? == 0 ]]; then
        echo
        echo "Data deleted successfully."
        return 0
    else
        echo "Failed to delete data." >&2
        return 1
    fi
}