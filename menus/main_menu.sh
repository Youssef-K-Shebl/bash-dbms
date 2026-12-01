#! /bin/bash

source ./operations/db_ops.sh

select option in "Create Datebase" "List Database" "Connect To Database" "Drop Database"
do
case $option in
  "Create Datebase")
    create_database
    ;;
  "Drop Database")
    drop_datebase
    ;;
  *)
    echo $option
    ;;
esac
done