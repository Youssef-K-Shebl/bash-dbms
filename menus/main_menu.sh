#! /bin/bash

source ./operations/db_ops.sh

PS3="Main Menu > "

select option in "Create Database" "List Databases" "Connect To Database" "Drop Database" "Exit"
do
case $option in
  "Create Database")
    create_database
    ;;
  "List Databases")
    list_databases
    ;;
  "Connect To Database")
    connect_database
    ;;
  "Drop Database")
    drop_datebase
    ;;
  "Exit")
    echo "Exiting DBMS..."
    break
    ;;
  *)
    echo $option
    ;;
esac
done