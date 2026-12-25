#!/usr/bin/bash

# expand unmatched glob to empty array instead of literaly text
shopt -s nullglob

# this will be provided from the connect step
db_name=DB1
tables=(./Databases/$db_name/*/)

tables=("${tables[@]%/}")       # step 1: remove the trailing /
tables=("${tables[@]##*/}")     # step 2: remove everything up to the last /

# We use quotes to tread spaced values as a single word
select choice in "${tables[@]}"
do
    # Using double brackets is a bash keyword and safer
    if [[ -n $choice ]]
    then
        break
    fi
    echo "Invalid choice, try again"
done

metadata_path=./Databases/$db_name/$choice/metadata
names=$(grep '^names=' $metadata_path | cut -d= -f2)
types=$(grep '^types=' $metadata_path | cut -d= -f2)

# Set the Internal Field Separator to ,
# Only affects the command since its written on the same line
# -r treats \ as literal, -a means the result should be stored as an array
# "names" is the variable where the result is stored
IFS=, read -r -a names <<< $names
IFS=, read -r -a types <<< $types

echo
echo "Required columns: ${names[@]}"

# an array that we will make a string later
row_parts=()
for i in "${!names[@]}"
do
    read -r -p "${names[i]} (${types[i]}): " 

    while [[ ${types[i]} == "int" && ! "$REPLY" =~ ^[0-9]+$ ]]
    do
        echo "Invalid input (not integer). Enter a valid integer."
        read -r -p "${names[i]} (${types[i]}): "
    done

    while [[ "$REPLY" =~ , ]]
    do
        echo "Invalid input (contains comma \",\"). Enter a valid string."
        read -r -p "${names[i]} (${types[i]}): "
    done

    row_parts+=("$REPLY") # without () it would append text to the first element
done

row=$(IFS=,; echo "${row_parts[*]}")

data_path=./Databases/$db_name/$choice/data.csv

# Add a new line if the file doesn't end with one (in case of manual entry of data was done)
if [[ -n $(tail -c 1 "$data_path") ]]; then
    echo >> "$data_path"
fi

echo "$row" >> "$data_path"
echo "Data recorded successfully."
