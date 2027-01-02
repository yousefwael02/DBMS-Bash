#!/usr/bin/bash

# Each function returns 0 if the value is valid, otherwise prints why and returns 1

validate_not_empty() {
    local input=$1

    if [[ -z $input ]]; then
        echo "Invalid input (Empty Primary key). Enter a valid non-empty primary key" >&2
        return 1
    fi
}

validate_int() {
    local input=$1

    if [[ ! $input =~ ^[0-9]+$ ]]; then
        echo "Invalid input (not integer). Enter a valid integer." >&2
        return 1
    fi
}

validate_no_comma() {
    local input=$1

    if [[ $input =~ , ]]; then
        echo "Invalid input (contains comma \",\"). Enter a valid string." >&2
        return 1
    fi
}

# For table and column names
validate_name() {
    local name=$1

    if [[ -z $name ]]; then
        echo "Invalid input (empty name). Enter a valid name." >&2
        return 1
    fi

    validate_no_comma "$name"
}

validate_unique_pk() {
    local input=$1
    local data_path=$2
    local type=$3
    local primary_keys
    readarray -t primary_keys < <(cut -d, -f1 "$data_path")

    # The key must not exist, so its "No data" message is discarded
    if validate_pk_exists "$input" "$data_path" 2>/dev/null; then
        echo "Primary key $input already exists. Enter a unique primary key." >&2
        # The last key only hints at the next one if the keys are numbers
        if [[ $type == "int" ]]; then
            echo "Note: Last primary key is ${primary_keys[-1]}" >&2
        fi
        return 1
    fi
}

# Runs every check that applies to a value of the column at the given index
# And returns it (relevant for removing leading 0s in case of integers)
validate_input() {
    local input=$1
    local type=$2
    local index=$3
    local data_path=$4

    # The first column is the primary key
    if [[ $index -eq 0 ]]; then
        validate_not_empty "$input" || return 1
    fi

    # Validate int only if non-empty (empty values allowed for non-pk)
    if [[ $type == "int" && -n $input ]]; then
        validate_int "$input" || return 1
        input=$((10#$input))
    fi

    validate_no_comma "$input" || return 1

    if [[ $index -eq 0 ]]; then
        validate_unique_pk "$input" "$data_path" "$type" || return 1
    fi

    echo "$input"
}

validate_pk_exists() {
    local pk=$1
    local data_path=$2

    if ! awk -F, -v pk="$pk" '($1 "") == pk {found=1; exit} END {exit !found}' "$data_path"; then
        echo "No data for primary key $pk" >&2
        return 1
    fi

    return 0
}
