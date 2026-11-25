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