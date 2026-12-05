list_tables() {
    if [[ ! -d "$CURRENT_DB" ]]; then
      VALIDATION_ERROR="No tables found."
      return 1
  fi

  local tables
  tables=$( ls -F "$CURRENT_DB" | grep /)

  if [[ -z "$tables" ]]; then
        VALIDATION_ERROR="No tables found."
        return 1
  fi

  echo "========== Tables =========="

  local counter=1
  for table in $tables; do
      echo "$counter. ${table%/}"
      ((counter++))
  done
  echo -e "=============================\n"
}

# $1 table_name
list_columns() {
  table_meta_path=$CURRENT_DB/$1/.$1.meta
  echo "========== Columns =========="
  awk '
	BEGIN{
		FS=":"
    OFS=". "
	}
	{
		print NR,$1
	}
  ' $table_meta_path
  echo -e "=============================\n"
}

# $1 Table number
get_table_name() {
  echo $(ls "$CURRENT_DB" | sed -n "${1}p")
}

# $1 Column number
# $2 Table name
get_column_data_type() {
  echo $(sed -n "${1}p" $CURRENT_DB/$2/.$2.meta | cut -d : -f 2)
}

# $1 Column number
# $2 Table name
get_column_constraint() {
  echo $(sed -n "${1}p" $CURRENT_DB/$2/.$2.meta | cut -d : -f 3)
}

prompt_input() {
    local label="$1" value
    read -r -p "$label (or $CANCEL_TOKEN to cancel): " value || return 1
    [[ "$value" == "$CANCEL_TOKEN" ]] && return 1
   echo "$value"
}
format_table() {
    awk -F: '
    {
        for (i = 1; i <= NF; i++) {
            if (length($i) > width[i])
                width[i] = length($i)
        }

        rows[NR] = $0
        if (NF > max_fields)
            max_fields = NF
    }

    END {
        for (i = 1; i <= max_fields; i++) {
            separator = separator "+"
            for (j = 1; j <= width[i] + 2; j++)
                separator = separator "-"
        }
        separator = separator "+"

        print separator

        for (r = 1; r <= NR; r++) {
            printf "|"
            fields_count = split(rows[r], fields, ":")

            for (i = 1; i <= max_fields; i++) {
                printf " %-*s |", width[i], fields[i]
            }

            print ""

            if (r == 1)
                print separator
        }

        print separator
    }'
}
