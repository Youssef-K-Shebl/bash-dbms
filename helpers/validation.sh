validate_database_name() {
  if [[ ! $database_name =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
    echo "Invalid Database Name"
    return
  fi
  
  if (( ${#database_name} > 30 )); then
    echo "Database Name Is Too Long!"
    return
  fi
  
  if [[ -d $DB_ROOT/$database_name ]]; then
    echo "Database Already Exist"
    return
  fi
}

check_database_existence() {
  if [[ -z $database_name || ! -d $DB_ROOT/$database_name ]]; then
    echo "Database Not Exist"
    return
  fi
}