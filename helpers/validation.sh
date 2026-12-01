validate_database_name() {
  if [[ ! $database_name =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
    VALIDATION_ERROR="Invalid Database Name"
    return 1
  fi
  
  if (( ${#database_name} > 30 )); then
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