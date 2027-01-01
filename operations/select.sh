#!/usr/bin/bash

# 1) All rows
# 2) Row by primary key
# 3) Rows where <column> = <value>
#    - List columns

display_table() {
    local data=$1
    local column_names=$2

    # The comma added to each line makes an empty last column, so the real last column gets padded
    # Then remove the extra separator, keeping the padding so the underline spans the full width
    { echo "$column_names"; echo "$data"; } | sed 's/$/,/' | column -t -s , -o "  |  " |
        sed -e 's/  |  *$//' -e $'1s/.*/\e[4m&\e[0m/'
    return 0
}

display_all_rows() {
    local data_path=$1
    local meta_path=$2

    local column_names=$(grep '^names=' "$meta_path" | cut -d= -f2)

    display_table "$(cat "$data_path")" "$column_names"
    return 0
}

display_row_by_pk() {
    local data_path=$1
    local meta_path=$2
    local primary_key=$3

    local column_names=$(grep '^names=' "$meta_path" | cut -d= -f2)
    local row=$(awk -F, -v primary_key="$primary_key" '($1"") == primary_key {print $0}' "$data_path")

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

    local data_path="$db_path/$table/data.csv"
    local meta_path="$db_path/$table/metadata"

    if [[ ! -s $data_path ]]; then
        echo "$table is empty"
        return 0
    fi

    echo "Choose what to display (q to cancel):"
    local choice
    select choice in "All rows" "Row by primary key"
    do
        echo
        case $REPLY in
            1) 
                display_all_rows "$data_path" "$meta_path"
                return 0
                ;;
            2) 
                local pk_type=$(get_pk_type "$meta_path")
                local primary_key # on its own line, because local would hide the exit status
                primary_key=$(get_primary_key "$pk_type") || return 1

                echo
                display_row_by_pk "$data_path" "$meta_path" "$primary_key"
                return 0
                ;;
            q)
                echo "Operation cancelled"
                return 0
                ;;
            *) echo "Invalid Choice"
                ;;
        esac
    done

}