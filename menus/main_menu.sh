#! /bin/bash

source ./operations/db_ops.sh

select option in "Create Datebase" "List Database" "Connect To Database" "Drop Database"
do
case $option in
  "Create Datebase")
    create_database
    ;;
  *)
    echo $option
    ;;
esac
done