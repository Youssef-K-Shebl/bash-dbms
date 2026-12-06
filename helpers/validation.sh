# $1 Value
# $2 Label
# Validate name that is statrt with character and have digits and _ only, length less than 30
validate_name() {
  if [[ ! $1 =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
    VALIDATION_ERROR="Invalid $2 Name"
    return 1
  fi
  
  if (( ${#1} > 30 )); then
    VALIDATION_ERROR="Database Name Is Too Long!"
    return 1
  fi
  return 0
}

check_database_duplication() {
  if [[ -d $DB_ROOT/$database_name ]]; then
    VALIDATION_ERROR="Database Already Exist"
    return 1
  fi
  return 0
}

check_database_existence() {
  if [[ ! -d $DB_ROOT/$database_name ]]; then
    VALIDATION_ERROR="Database does not Exist"
    return 1
  fi
  return 0
}

# $1 Table name
check_table_duplication() {
  if [[ -d $CURRENT_DB/$1 ]]; then
    VALIDATION_ERROR="Table Already Exist"
    return 1
  fi
  return 0
}

# $1 Value you want to search for
# $2 Label
# $3 The array To search in
check_value_duplication_in_array() {
  local -a array=("${@:3}")

  for value in ${array[@]}; do
    if [[ $value = $1 ]]
    then
      VALIDATION_ERROR="$2 Already Exist"
      return 1
    fi
  done
  return 0
}

# $1 Data type
validate_data_type() {
  local data_type="${1,,}"

  if [[ $data_type == "int" || $data_type == "string" ]]; then
    return 0
  fi
  
  VALIDATION_ERROR="Invalid Data Type"
  return 1
}

# $1 Table name
check_table_existence() {
  if [[ ! -d $CURRENT_DB/$1 ]]; then
    VALIDATION_ERROR="Table does not Exist"
    return 1
  fi
  return 0
}


# $1 Value
# $2 Data Type
validate_value() {
    if [[ $2 == "int" ]]; then
        if [[ ! $1 =~ ^[0-9]+$ ]]; then
            VALIDATION_ERROR="Invalid input syntax for type integer: \"$1\""
            return 1
        fi

    elif [[ $2 == "string" ]]; then
        if [[ -z $1 ]]; then
            VALIDATION_ERROR="String Cannot Be Empty"
            return 1
        fi

        if [[ $1 == *:* ]]; then
            VALIDATION_ERROR="Invalid String ':'"
            return 1
        fi
    fi
    return 0
}


# $1 Value
# $2 column position
# $3 data_file
validate_primary_key() {
  if [[ -z $1 ]]; then
    VALIDATION_ERROR="Primary Key Cannot Be Empty"
    return 1
  fi

  if cut -d: -f"$2" "$3" | grep -Fxq "$1"; then
    VALIDATION_ERROR="Primary Key Value Already Exist"
    return 1
  fi
  return 0
}

# $1 Table number
# Check that the entered number not greater than number of tables
check_table_number() {
  tables_count=$(ls $CURRENT_DB | wc -l)
  if (($1 > tables_count)); then
    VALIDATION_ERROR="Invalid Table Number"
    return 1
  fi
  
  return 0
}

# $1 Column number
# $2 Table name
# Check that the entered number not greater than number of columns
check_column_number() {
  columns_count=$(wc -l < $CURRENT_DB/$2/.$2.meta)
  if (($1 > columns_count)); then
    VALIDATION_ERROR="Invalid Column Number"
    return 1
  fi
  return 0
}

# $1 filter_value
# $2 filter_column_number
# $3 data_file
# $4 skip_filter
check_primary_key_integrity() {
  declare -i occurrence
  if [[ $4 = 1 ]]; then
    occurrence=$(wc -l < "$3")
  else
    occurrence=$(cut -d: -f"$2" "$3" | grep -Fx "$1"| wc -l)
  fi
  
  if (($occurrence > 1)); then
    VALIDATION_ERROR="Primary key cannot be duplicated"
    return 1
  fi
  return 0
}

# $1 Number
# $2 Label
check_positive_int() {
  if (( $1 <= 0 )); then
    VALIDATION_ERROR="$2 must be positive number"
    return 1
  fi
  return 0
}

# $1 file path
check_file_empty() {
  if [[ ! -s "$1" ]]; then
    VALIDATION_ERROR='Table has no rows'
    return 1
  fi
  return 0
}

# $1 Column number
# $2 data_file
# $3 value
# $4 operation
check_rows_exist() {
  rows=$(cut -d: -f "$1" "$2" | grep -Fx "$3")
  
  if [[ -z "$rows" ]]; then
    VALIDATION_ERROR="No rows found to $4"
    return 1
  fi
  return 0
}