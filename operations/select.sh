#!/usr/bin/bash

# 1) All rows
# 2) Row by primary key
# 3) Rows where <column> = <value>
#    - List columns

# For get_table
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

display_table() {
    local data=$1
    local column_names=$2

    { echo "$column_names"; echo "$data"; } | column -t -s , -o "  |  " | sed $'1s/.*/\e[4m&\e[0m/'
    return 0
}

display_all_rows() {
    local data=$1
    local metadata=$2

    local column_names=$(grep '^names=' <<< "$metadata" | cut -d= -f2)

    display_table "$data" "$column_names"
    return 0
}

display_row_by_pk() {
    local data=$1
    local metadata=$2
    local primary_key=$3

    local column_names=$(grep '^names=' <<< "$metadata" | cut -d= -f2)
    local row=$(awk -F, -v primary_key="$primary_key" '$1==primary_key {print $0}' <<< "$data")

    if [[ -n $row ]]; then
        display_table "$row" "$column_names"
    else
        echo "No data for primary key $primary_key"
    fi

    return 0
}

select_from_table() {
    local db_path=$1

    local table
    table=$(get_table "$db_path") || return 1

    local data=$(cat "$db_path/$table/data.csv")
    local metadata=$(cat "$db_path/$table/metadata")

    if [[ -z $data ]]; then
        echo "$table is empty"
        return 0
    fi

    local choice
    select choice in "All rows" "Row by primary key"
    do
        case $REPLY in
            1) 
                display_all_rows "$data" "$metadata"
                return 0
                ;;
            2) 
                # Read types for PK validation after getting input
                local types=$(grep '^types=' <<< "$metadata" | cut -d= -f2)
                IFS=, read -r -a types <<< "$types"

                echo "Input primary key:"
                local primary_key

                # Validate PK in case of int
                while [[ true ]]
                do
                    read -r primary_key
                    if [[ ${types[0]} == "int" && ! "$primary_key" =~ ^[0-9]+$ ]]; then
                        echo "Invalid primary key. Enter an integer primary key."  >&2
                        continue
                    fi
                    break
                done

                display_row_by_pk "$data" "$metadata" "$primary_key"
                return 0
                ;;
            *) echo "Invalid Choice"
                ;;
        esac
    done

}