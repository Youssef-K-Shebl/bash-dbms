create_table() {
  while true; do
    table_name=$(prompt_input "Enter Table Name:") || return 1
    if ! validate_name "$table_name" Table || ! check_table_duplication $table_name; then
      echo $VALIDATION_ERROR
      continue
    fi
    break
  done
  
  declare -a columns
  declare -a data_types
  declare primary_key
  
  while true; do
    columns_no=$(prompt_input "Enter Number of Columns:") || return 1
    
    if ! validate_value "$columns_no" int || ! check_positive_int "$columns_no" "Column number"; then
      echo "$VALIDATION_ERROR"
      continue
    fi
    break
  done
  
  declare -i i=0
  
  while ((i<columns_no))
  do
    while true; do
      column_name=$(prompt_input "Enter Name for Columns $(($i+1)):") || return 1
      if ! validate_name "$column_name" Column || ! check_value_duplication_in_array $column_name Column ${columns[@]}; then
        echo $VALIDATION_ERROR
        continue
      fi
      break
    done
    
    while true; do
      data_type=$(prompt_input "Enter Data Type for $column_name (int or string):") || return 1
      if ! validate_data_type $data_type; then
        echo $VALIDATION_ERROR
        continue
      fi
      break
    done
    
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