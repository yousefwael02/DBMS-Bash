#!/usr/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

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

    # Get and validate PK type
    local pk_type=$(get_pk_type "$meta_path")
    local primary_key=$(get_primary_key $pk_type)

    # Delete if exists
    local before=$(wc -l < "$data_path")
    sed -i "/^$primary_key,/d" "$data_path" || return 1
    local after=$(wc -l < "$data_path")

    if [[ $before != $after ]]; then
        echo "Data deleted successfully."
    else
        echo "No data for primary key $primary_key"
    fi

    return 0
}