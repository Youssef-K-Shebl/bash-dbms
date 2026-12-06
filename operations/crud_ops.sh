insert() {
  while true; do
    table_name=$(prompt_input "Enter Table Name:") || return 1

    if ! validate_name "$table_name" Table || ! check_table_existence $table_name ; then
      echo $VALIDATION_ERROR
      continue
    fi
    break
  done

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