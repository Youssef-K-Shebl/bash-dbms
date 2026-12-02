#!/bin/bash

source ./operations/table_ops.sh

PS3="[$database_name] Table Menu > "

select option in "Create Table" "List Tables" "Drop Table" "Insert Into Table" "Select From Table" "Delete From Table" "Update Table" "Disconnect"
do
    case $option in
        "Create Table")
            create_table
            ;;
        "List Tables")
            echo "List Tables"
            ;;
        "Drop Table")
            echo "Drop Table"
            ;;
        "Insert Into Table")
            echo "Insert Into Table"
            ;;
        "Select From Table")
            echo "Select From Table"
            ;;
        "Delete From Table")
            echo "Delete From Table"
            ;;
        "Update Table")
            echo "Update Table"
            ;;
        "Disconnect")
            echo "Disconnected from $database_name."
            break
            ;;
        *)
            echo "Invalid option."
            ;;
    esac
done