source ./helpers/validation.sh

create_database() {
  while true; do
    read -p "Enter Database Name: " database_name
    database_name=${database_name,,}
  
    if ! validate_database_name || ! check_database_duplication
    then
      echo $VALIDATION_ERROR
      continue
    fi

    mkdir $DB_ROOT/$database_name
    
    echo Database Created Successfully
    break
  done
}

list_databases() {

  if [[ ! -d "$DB_ROOT" ]]; then
      echo "No databases found."
      return
  fi

  local databases
  databases=$( ls -F "$DB_ROOT" | grep /)

  if [[ -z "$databases" ]]; then
        echo "No databases found."
        return
  fi

  echo "========== Databases =========="

  local counter=1
  for database in $databases; do
      echo "$counter. ${database%/}"
      ((counter++))
  done
}

connect_database(){
  read -p "Enter Database Name: " database_name
  database_name=${database_name,,}

  if [[ ! -z $database_name && -d "$DB_ROOT/$database_name" ]]; then
      CURRENT_DB="$DB_ROOT/$database_name"
      echo "Connected to $database_name successfully."
      source ./menus/table_menu.sh
      PS3="Main Menu > "
  else
      echo "Database does not exist."
  fi
}

drop_datebase() {
  while true; do
    read -p "Enter Database Name You Want to Drop: " database_name
    database_name=${database_name,,}
  
    if ! validate_database_name || ! check_database_existence
    then
      echo $VALIDATION_ERROR
      continue
    fi
    
    read -p "Are you sure you want to drop database $database_name (y/n): " decision

    if [[ $decision != 'y' ]]; then
      break;
    fi
    
    rm -r $DB_ROOT/$database_name
    
    echo Database Dropped Successfully
    break
  done
}