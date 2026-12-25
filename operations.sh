#!/usr/bin/bash

# expand unmatched glob to empty array instead of literaly text
shopt -s nullglob

# this will be provided from the connect step
db_name=DB1
tables=(./Databases/$db_name/*/)

tables=("${tables[@]%/}")       # step 1: remove the trailing /
tables=("${tables[@]##*/}")     # step 2: remove everything up to the last /

# If there are no tables, exit
if [[ ${#tables[@]} -eq 0 ]]; then
    echo "$db_name is currently empty. Create a table first."
    exit 1
fi

# We use quotes to treat spaced values as a single word
select choice in "${tables[@]}"
do
    # Using double brackets is a bash keyword and safer
    if [[ -n $choice ]]
    then
        break
    fi
    echo "Invalid choice, try again"
done

data_path=./Databases/$db_name/$choice/data.csv
metadata_path=./Databases/$db_name/$choice/metadata

names=$(grep '^names=' $metadata_path | cut -d= -f2)
types=$(grep '^types=' $metadata_path | cut -d= -f2)

# Set the Internal Field Separator to ,
# Only affects the command since its written on the same line
# -r treats \ as literal, -a means the result should be stored as an array
# "names" is the variable where the result is stored
IFS=, read -r -a names <<< $names
IFS=, read -r -a types <<< $types

# Read primary keys
readarray -t primary_keys < <(cut -d, -f1 "$data_path")

echo
echo "Required columns: ${names[@]}"

# an array that we will make a string later
row_parts=()
for i in "${!names[@]}"
do
    while [[ true ]]
    do
        read -r -p "${names[i]} (${types[i]}): " input

        # Validate no empty primary key
        # -z works with leading and trailing spaces because read strips them if the result is store in a variable (unlike using REPLY)
        if [[ i -eq 0 && -z "$input" ]]; then
            echo "Invalid input (Empty Primary key). Enter a valid non-empty primary key"
            continue
        fi

        # Validate integer inputs
        if [[ ${types[i]} == "int" && ! "$input" =~ ^[0-9]+$ ]]; then
            echo "Invalid input (not integer). Enter a valid integer."
            continue
        fi

        # Validate no comma
        if [[ "$input" =~ , ]]; then
            echo "Invalid input (contains comma \",\"). Enter a valid string."
            continue
        fi

        # Validate primary key uniqueness
        if [[ i -eq 0 ]]; then
            unique=true
            for key in "${primary_keys[@]}"
            do
                if [[ $input == "$key" ]]; then
                    unique=false
                    break
                fi
            done

            if [[ $unique == false ]]; then
                echo "Primary key $input already exists. Enter a unique primary key."
                echo "Note: Last primary key is ${primary_keys[-1]}"
                continue
            fi
        fi

        row_parts+=("$input") # without () it would append text to the first element
        break
    done
done

row=$(IFS=,; echo "${row_parts[*]}")

# Add a new line if the file doesn't end with one (in case of manual entry of data was done)
if [[ -n $(tail -c 1 "$data_path") ]]; then
    echo >> "$data_path"
fi

echo "$row" >> "$data_path"
echo "Data recorded successfully."
