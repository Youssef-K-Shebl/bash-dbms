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

select_from_table() {
  local query table_name column_name search_value column_position 
  local selected_columns column_positions requested_columns position projected_header

  read -r -p "SQL> " query

  ws='[[:space:]]'
  ident='[a-zA-Z][a-zA-Z0-9_]*'
  selection="(\*|${ident}(${ws}*,${ws}*${ident})*)"
  value="([0-9]+|'[^']*')"
  where_clause="(${ws}+[Ww][Hh][Ee][Rr][Ee]${ws}+(${ident})${ws}*=${ws}*${value})?"

  pattern="^${ws}*[Ss][Ee][Ll][Ee][Cc][Tt]${ws}+${selection}${ws}+[Ff][Rr][Oo][Mm]${ws}+(${ident})${where_clause}${ws}*;?${ws}*\$"
  
  if [[ $query =~ $pattern ]]; then
    selected_columns="${BASH_REMATCH[1]}"
    table_name="${BASH_REMATCH[3]}"
    column_name="${BASH_REMATCH[5]}"
    search_value="${BASH_REMATCH[6]}"
  else
      echo "Invalid SELECT Statement"
      return 1
  fi

  if ! validate_name "$table_name" Table || ! check_table_existence "$table_name"; then
      echo "$VALIDATION_ERROR"
      return 1
  fi

  local table_path="$CURRENT_DB/$table_name"
  local meta_file="$table_path/.$table_name.meta"
  local data_file="$table_path/$table_name.data"

  column_positions=""

  if [[ "$selected_columns" != "*" ]]; then
    selected_columns=$(echo "$selected_columns" | sed 's/[[:space:]]//g')
    IFS=',' read -ra requested_columns <<< "$selected_columns"

    for requested_column in "${requested_columns[@]}"; do
      if ! cut -d: -f1 "$meta_file" | grep -Fxq "$requested_column"; then
              echo "Column '$requested_column' does not exist in table '$table_name'."
              return 1
      fi
      position=$(cut -d: -f1 "$meta_file" | grep -n -Fx "$requested_column" | cut -d: -f1)
      column_positions+="${column_positions:+,}$position"
    done
  fi

  if [[ -n "$column_name" ]]; then
    if ! cut -d: -f1 "$meta_file" | grep -Fxq "$column_name"; then
      echo "Column '$column_name' does not exist in table '$table_name'."
      return 1
    fi
    column_position=$(cut -d: -f1 "$meta_file" | grep -n -Fx "$column_name" | cut -d: -f1)
  fi

  if [[ "$search_value" == \'*\' ]]; then
    search_value="${search_value:1:${#search_value}-2}"
  fi

  column_data_type=$(sed -n "${column_position}p" "$meta_file" | cut -d: -f2)
  if ! validate_value "$search_value" "$column_data_type"; then
    echo "$VALIDATION_ERROR"
    return 1
  fi

  header=$(cut -d: -f1 "$meta_file" | paste -sd:)

  if [[ -n "$column_name" ]]; then
    filtered_data=$(awk -F: -v pos="$column_position" -v val="$search_value" '$pos == val' "$data_file")
    else
      filtered_data=$(cat "$data_file")
  fi

  if [[ "$selected_columns" == "*" ]]; then
    projected_header="$header"
    projected_data="$filtered_data"
  else
    projected_header=$(echo "$header" | cut -d: -f"$column_positions")
    projected_data=$(echo "$filtered_data" | cut -d: -f"$column_positions")
  fi

  if [[ -z "$filtered_data" ]]; then
    echo "$projected_header" | format_table
    echo "No matching records found."
    return 0
  fi

  {
    echo "$projected_header"
    echo "$projected_data"
  } | format_table
}


list_tables(){
  local tables
  tables=$(ls -F "$CURRENT_DB" | grep /)

  if [[ -z "$tables" ]]; then
    echo "No tables found in database."
    return
  fi

  echo "========== Tables =========="

  local counter=1
  for table in $tables; do
      echo "$counter. ${table%/}"
      ((counter++))
  done
}

drop_table() {
  while true; do 
    read -p "Enter Table Name You Want to Drop: " table_name
      table_name=${table_name,,}

    if ! validate_name "$table_name" Table || ! check_table_existence "$table_name"
      then
        echo "$VALIDATION_ERROR"
        continue
    fi

    while true; do
      read -r -p "Are you sure you want to drop table $table_name (y/n): " decision
      decision=${decision,,}               

      if [[ $decision == "y" || $decision == "n" ]]; then
        break
      fi
      echo "Please enter 'y' or 'n' only."
    done

    if [[ $decision == "y" ]]; then
      rm -r "$CURRENT_DB/$table_name"
      echo "Table $table_name dropped successfully."
    else
      echo "Drop table canceled."
    fi

    break
  done
}