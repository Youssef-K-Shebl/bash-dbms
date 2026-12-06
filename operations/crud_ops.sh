insert() {
  while true; do
    list_tables

    table_number=$(prompt_input "Choose Table Number You Want to Insert Into:") || return 1

    if ! validate_value "$table_number" "int" || ! check_table_number "$table_number"; then
      echo "$VALIDATION_ERROR"
      continue
    fi
    break
  done
  table_name=$(get_table_name "$table_number")

  table_path="$CURRENT_DB/$table_name"
  meta_file="$table_path/.$table_name.meta"
  data_file="$table_path/$table_name.data"

  declare -a values
  column_position=1

  while IFS=: read -r column_name data_type constraint <&3
  do
      while true
      do
          value=$(prompt_input "Enter value for $column_name ($data_type):") || return 1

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

delete() {
  # Ask for the table name
  while true; do
    list_tables
    
    table_number=$(prompt_input "Choose Table Number You Want to Delete From:") || return 1;

    # Validate that the table exist
    if ! validate_value "$table_number" "int" || ! check_table_number $table_number ; then
      echo $VALIDATION_ERROR
      continue
    fi
    break;
  done
  table_name=$(get_table_name $table_number)
  
  data_file="$CURRENT_DB/$table_name/$table_name.data"
  
  if ! check_file_empty "$data_file"; then
    echo $VALIDATION_ERROR
    return 1
  fi
  
  while true; do
    # List column names
    list_columns $table_name

    # Ask user which column he want to delete by
    column_number=$(prompt_input "Delete By (Enter column number or leave it empty to delete all):") || return 1 

    if [[ -z "$column_number" ]]; then
      decision=$(prompt_input "Are you sure you want to delete all table rows (y or n):") || return 1
      if [[ $decision = 'y' ]]; then
        > "$data_file"
        echo Rows deleted successfully
        return 0
      else
        continue
      fi
    fi
    
    if ! validate_value "$column_number" int || ! check_column_number "$column_number" "$table_name" ; then
      echo $VALIDATION_ERROR
      continue
    fi
    
    break
  done
  
  data_type=$(get_column_data_type "$column_number" "$table_name")
  
  while true; do
    value=$(prompt_input "Value to Match:") || return 1
    
    if ! validate_value $value $data_type; then
      echo $VALIDATION_ERROR
      continue
    fi
    break
  done
  
  if ! check_rows_exist "$column_number" "$data_file" "$value" "delete" ; then
    echo $VALIDATION_ERROR
    return 1
  fi
  
  temp_file="$CURRENT_DB/$table_name/temp.data"
  
  awk -v value="$value" -v column_number="$column_number" '
    BEGIN{
      FS=":"
    }
    {
      if (value != $(column_number)) {
        print $0
      }
    }
  ' $data_file > $temp_file && mv "$temp_file" "$data_file"
  
  echo Rows deleted successfully
}

update() {
  while true; do
    list_tables
    
    table_number=$(prompt_input "Choose Table Number You Want to Update:") || return 1;

    # Validate that the table exist
    if ! validate_value "$table_number" "int" || ! check_table_number $table_number ; then
      echo $VALIDATION_ERROR
      continue
    fi
    break;
  done
  table_name=$(get_table_name $table_number)
  
  data_file="$CURRENT_DB/$table_name/$table_name.data"
  
  if ! check_file_empty "$data_file"; then
    echo $VALIDATION_ERROR
    return 1
  fi
  
  while true; do
    list_columns $table_name
    update_column_number=$(prompt_input "Choose Column to Update:") || return 1;
    
    if ! validate_value "$update_column_number" int || ! check_column_number "$update_column_number" "$table_name" ; then
      echo $VALIDATION_ERROR
      continue
    fi
    break
  done
  
  update_column_data_type=$(get_column_data_type "$update_column_number" "$table_name")
  update_column_constraint=$(get_column_constraint "$update_column_number" "$table_name")
  
  while true; do
    update_value=$(prompt_input "Enter New Value:") || return 1;
    
    if ! validate_value "$update_value" "$update_column_data_type"; then
      echo $VALIDATION_ERROR
      continue
    fi
    
    if [[ $update_column_constraint = 'pk' ]] && ! validate_primary_key "$update_value" "$update_column_number" "$data_file"; then
      echo $VALIDATION_ERROR
      continue
    fi
    
    break
  done
  
  
  while true; do
    # List column names
    list_columns $table_name

    # Ask user which column he want to delete by
    filter_column_number=$(prompt_input "Update By (Enter column number or leave it empty to update all):") || return 1 
    skip_filter=0
    
    if [[ -z "$filter_column_number" ]]; then
      decision=$(prompt_input "Are you sure you want to update all table rows (y or n):") || return 1
      if [[ $decision = 'y' ]]; then
        skip_filter=1
      else
        continue
      fi
    else
    
      if ! validate_value "$filter_column_number" int || ! check_column_number "$filter_column_number" "$table_name" ; then
        echo $VALIDATION_ERROR
        continue
      fi
      
      filter_column_data_type=$(get_column_data_type "$filter_column_number" "$table_name")
    
      while true; do
        filter_value=$(prompt_input "Value to Match:") || return 1
        
        if ! validate_value $filter_value $filter_column_data_type; then
          echo $VALIDATION_ERROR
          continue
        fi
        break
      done
    fi

    if [[ "$update_column_constraint" = 'pk' ]] && ! check_primary_key_integrity "$filter_value" "$filter_column_number" "$data_file" "$skip_filter"; then
      echo $VALIDATION_ERROR
          continue
    fi
    
    break
    
  done
  
  if [[ "$skip_filter" = 0 ]] && ! check_rows_exist "$filter_column_number" "$data_file" "$filter_value" "update" ; then
    echo $VALIDATION_ERROR
    return 1
  fi
  
  temp_file="$CURRENT_DB/$table_name/temp.data"
  
  awk -v filter_column_number="$filter_column_number" -v filter_value="$filter_value" -v update_column_number="$update_column_number" -v update_value="$update_value" -v skip_filter="$skip_filter" '
    BEGIN{
      FS=":"
      OFS=":"
    }
    {
      if(skip_filter == 1 || $(filter_column_number) == filter_value) {
        $(update_column_number) = update_value
      }
      print
    }
  ' "$data_file" > "$temp_file" && mv "$temp_file" "$data_file"
  
  echo "Data Updated Successfully"
}

select_records() {
  local query table_name column_name search_value column_position comparison_operator
  local selected_columns column_positions requested_columns position projected_header

  read -r -p "SQL> " query

  ws='[[:space:]]'
  ident='[a-zA-Z][a-zA-Z0-9_]*'
  selection="(\*|${ident}(${ws}*,${ws}*${ident})*)"
  value="([0-9]+|'[^']*')"
  operator='(>=|<=|!=|>|<|=)'
  where_clause="(${ws}+[Ww][Hh][Ee][Rr][Ee]${ws}+(${ident})${ws}*${operator}${ws}*${value})?"

  pattern="^${ws}*[Ss][Ee][Ll][Ee][Cc][Tt]${ws}+${selection}${ws}+[Ff][Rr][Oo][Mm]${ws}+(${ident})${where_clause}${ws}*;?${ws}*\$"
  
  if [[ $query =~ $pattern ]]; then
    selected_columns="${BASH_REMATCH[1]}"
    table_name="${BASH_REMATCH[3]}"
    column_name="${BASH_REMATCH[5]}"
    comparison_operator="${BASH_REMATCH[6]}"
    search_value="${BASH_REMATCH[7]}"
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
     filtered_data=$(awk -F: -v pos="$column_position" -v val="$search_value" -v op="$comparison_operator" '
      {
        if ((op == "="  && $pos == val) ||
            (op == "!=" && $pos != val) ||
            (op == ">"  && $pos > val)  ||
            (op == "<"  && $pos < val)  ||
            (op == ">=" && $pos >= val) ||
            (op == "<=" && $pos <= val))
          print
      }
    ' "$data_file")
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