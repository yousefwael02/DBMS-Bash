#!/usr/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

delete_from_table() {
    local db_path=$1
    local table
    table=$(get_table "$1") || return 1

    local data_path="$db_path/$table/data.csv"
    local data=$(cat "$db_path/$table/data.csv")
    local metadata=$(cat "$db_path/$table/metadata")

    local types=$(grep '^types=' <<< "$metadata" | cut -d= -f2)
    IFS=, read -r -a types <<< "$types"

    # Check if table is empty
    if [[ -z $data ]]; then
        echo "$table is empty"
        return 0
    fi

    # Get and validate PK type
    echo "Input primary key:"
    local primary_key

    # Get and validate PK type
    while true
    do
        read -r primary_key
        if [[ ${types[0]} == "int" && ! "$primary_key" =~ ^[0-9]+$ ]]; then
            echo "Invalid primary key. Enter an integer primary key."  >&2
            continue
        fi
        break
    done

    # Delete if exists
    local row=$(awk -F, -v primary_key="$primary_key" '$1==primary_key {print $0}' <<< "$data")
    if [[ -n $row ]]; then
        sed -i "/^$primary_key,/d" "$data_path" || return 1
        echo "Data deleted successfully."
        cat "$db_path/$table/data.csv"
    else
        echo "No data for primary key $primary_key"
    fi

    return 0
}