source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/select.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../validation.sh"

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
    local primary_key=$(get_primary_key $pk_type)

    # Validate PK existance
    validate_pk_exists "$primary_key" "$data_path" || return 0

    # Print row for reference
    display_row_by_pk "$data_path" "$meta_path" "$primary_key"

    # Get update column
    local columns
    local types
    readarray -t columns < <(get_columns "$meta_path")
    readarray -t types < <(get_types "$meta_path")
    
    echo "Select the column to update:"
    local update_col
    select update_col in "${columns[@]}" "Abort Operation!"
    do
        # Using double brackets is a bash keyword and safer
        # if the input is an invalid menu number, choice stores an empty value
        if [[ $update_col == "Abort Operation!" ]]; then return 0; fi
        if [[ -n $update_col ]]; then break; fi

        echo "Invalid choice, try again" >&2
    done

    # Get Update value
    local update_val
    local field_num=$REPLY
    local col_index=$((REPLY-1))
    while true
    do
        read -r -p "Input new value: " update_val
        update_val=$(validate_input "$update_val" "${types[col_index]}" "$col_index" "$data_path") || continue
        break
    done
    
    # Update
    awk -i inplace -v pk="$primary_key" -v fn="$field_num" -v val="$update_val" \
    'BEGIN {FS=OFS=","} ($1 "") == pk {$fn= val} 1' "$data_path"

    if [[ $? == 0 ]]; then
        echo "Value updated successfully."
        display_row_by_pk "$data_path" "$meta_path" "$primary_key"
        return 0
    else
        echo "Failed to update value."
        return 1
    fi
}