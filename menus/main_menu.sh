#! /bin/bash

source ./operations/db_ops.sh

select option in "Create Database" "List Databases" "Connect To Database" "Drop Database"
do
case $option in
  "Create Database")
    create_database
    ;;
  "List Databases")
    list_databases
    ;;
  *)
    echo $option
    ;;
esac
done