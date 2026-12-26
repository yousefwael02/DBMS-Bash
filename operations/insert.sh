#!/usr/bin/bash


list_tables() {
    local db_path=$1 # ./Databases/DB1

    # expand unmatched glob to empty array instead of literaly text
    shopt -s nullglob
    local tables=("$db_path"/*/) 
    shopt -u nullglob

    tables=("${tables[@]%/}")       # step 1: remove the trailing /
    tables=("${tables[@]##*/}")     # step 2: remove everything up to the last /
    
    # If there are no tables, exit
    if [[ ${#tables[@]} -eq 0 ]]; then
        local db_name=${db_path%/}
        db_name=${db_name##*/}
        echo "$db_name is currently empty. Create a table first." >&2
        return 1
    fi

    printf '%s\n' "${tables[@]}"
    return 0
}

get_table() {
    local db_path=$1
    local output
    output=$(list_tables "$db_path") # || return 1
    if [[ $? == 1 ]]; then return 1; fi

    local tables
    readarray -t tables <<< "$output"

    local choice
    select choice in "${tables[@]}"
    do
        # Using double brackets is a bash keyword and safer
        # if the input is an invalid menu number, choice stores an empty value
        if [[ -n $choice ]]
        then
            break
        fi
        echo "Invalid choice, try again" >&2
    done
    echo "$choice"
}

insert_into_table() {
    local db_path=$1
    local table
    table=$(get_table "$db_path") || return 1

    local data_path="$db_path/$table/data.csv"
    local metadata_path="$db_path/$table/metadata"

    local names=$(grep '^names=' "$metadata_path" | cut -d= -f2)
    local types=$(grep '^types=' "$metadata_path" | cut -d= -f2)

    # Set the Internal Field Separator to ,
    # Only affects the command since its written on the same line
    # -r treats \ as literal, -a means the result should be stored as an array
    # "names" is the variable where the result is stored
    IFS=, read -r -a names <<< "$names"
    IFS=, read -r -a types <<< "$types"

    # Read primary keys
    # -t removes trailing newlines
    local primary_keys
    readarray -t primary_keys < <(cut -d, -f1 "$data_path")

    echo
    echo "Required columns: ${names[@]}"

    # an array that we will make a string later
    local row_parts=()
    local input
    local i
    for i in "${!names[@]}"
    do
        while [[ true ]]
        do
            read -r -p "${names[i]} (${types[i]}): " input

            # Validate no empty primary key
            # -z works with leading and trailing spaces because read strips them if the result is store in a variable (unlike using REPLY)
            if [[ i -eq 0 && -z "$input" ]]; then
                echo "Invalid input (Empty Primary key). Enter a valid non-empty primary key" >&2
                continue
            fi

            # Validate integer inputs
            if [[ ${types[i]} == "int" && ! "$input" =~ ^[0-9]+$ ]]; then
                echo "Invalid input (not integer). Enter a valid integer."  >&2
                continue
            fi

            # Validate no comma
            if [[ "$input" =~ , ]]; then
                echo "Invalid input (contains comma \",\"). Enter a valid string." >&2
                continue
            fi

            # Validate primary key uniqueness
            if [[ i -eq 0 ]]; then
                local unique=true
                local key
                for key in "${primary_keys[@]}"
                do
                    if [[ $input == "$key" ]]; then
                        unique=false
                        break
                    fi
                done

                if [[ $unique == false ]]; then
                    echo "Primary key $input already exists. Enter a unique primary key."  >&2
                    echo "Note: Last primary key is ${primary_keys[-1]}"  >&2
                    continue
                fi
            fi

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
