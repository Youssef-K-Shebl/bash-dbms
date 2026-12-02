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
    VALIDATION_ERROR="Database Not Exist"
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
# $2 The array To search in
# $3 Label
check_value_duplication_in_array() {
  for value in $2; do
    if [[ $value = $1 ]]
    then
      VALIDATION_ERROR="$3 Already Exist"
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