create_table() {
  read -p "Enter Table Name: " table_name
  if ! validate_name "$table_name" Table || ! check_table_duplication $table_name; then
    echo $VALIDATION_ERROR
    return 1
  fi 
  
  declare -a columns
  declare -a data_types
  declare primary_key
  
  read -p "Enter Number of Columns: " columns_no
  
  if ! validate_value "$columns_no" int; then
    echo "$VALIDATION_ERROR"
    return 1
  fi
  
  declare -i i=0
  
  while ((i<columns_no))
  do
    read -p "Enter Name for Columns $(($i+1)): " column_name
    if ! validate_name "$column_name" Column || ! check_value_duplication_in_array $column_name Column ${columns[@]}; then
      echo $VALIDATION_ERROR
      continue
    fi
    
    read -p "Enter Data Type for $column_name (int or string): " data_type
    if ! validate_data_type $data_type; then
      echo $VALIDATION_ERROR
      continue
    fi
    
    if [[ -z $primary_key ]]; then
      read -p "Do You Want to Make it Primary Key (y or n): " pk_descision
      if [[ $pk_descision = y ]]; then
        primary_key=$column_name
      fi
    fi
    
    columns[$i]=$column_name
    data_types[$i]=$data_type
    
    ((i++))
  done
  
  table_path=$CURRENT_DB/$table_name
  
  mkdir $table_path
  touch $table_path/$table_name.data
  touch $table_path/.$table_name.meta
  
  declare -a meta_data
  
  for ((i=0; i<$columns_no; i++))
  do
    meta_data[$i]=${columns[$i]}:${data_types[$i]}:$([[ ${columns[$i]} = $primary_key ]] && echo "pk")
  done
  
  (IFS=$'\n'; echo "${meta_data[*]}") >> $table_path/.$table_name.meta
  
  echo "Table $table_name Created Successfully"
}

insert_into_table() {
  read -p "Enter Table Name: " table_name

  if ! validate_name "$table_name" Table || ! check_table_existence $table_name ; then
    echo $VALIDATION_ERROR
    return 1
  fi

  table_path="$CURRENT_DB/$table_name"
  meta_file="$table_path/.$table_name.meta"
  data_file="$table_path/$table_name.data"

  declare -a values
  column_position=1

  while IFS=: read -r column_name data_type constraint <&3
  do
      while true
      do
          read -r -p "Enter value for $column_name ($data_type): " value

        if ! validate_value "$value" "$data_type"; then
          echo "$VALIDATION_ERROR"
          continue
        fi

        if [[ $constraint == "pk" ]]; then
            if ! validate_primary_key "$value" "$column_position" "$data_file"; then
                echo "$VALIDATION_ERROR"
                continue
            fi
        fi

        break
      done
    values[$column_position]="$value"
    ((column_position++))
  done 3< "$meta_file"

  row=""
  for value in "${values[@]}"; do
      row+="$value:"
  done
  row=${row%:}

  echo "$row" >> "$data_file"
  echo "Row inserted successfully."
}