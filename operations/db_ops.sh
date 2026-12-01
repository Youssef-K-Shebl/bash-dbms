source ./helpers/validation.sh

create_database() {
  while true; do
    read -p "Enter Database Name: " database_name
    database_name=${database_name,,}
    res=$(validate_database_name)
  
    if (( ${#res} > 0 ))
    then
      echo $res
      continue
    fi

    mkdir $DB_ROOT/$database_name
    
    echo Database Created Successfully
    break
  done
}

drop_datebase() {
  while true; do
    read -p "Enter Database Name You Want to Drop: " database_name
    database_name=${database_name,,}
    res=$(check_database_existence)
  
    if (( ${#res} > 0 ))
    then
      echo $res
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