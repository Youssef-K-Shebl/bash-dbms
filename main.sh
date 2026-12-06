#! /bin/bash

readonly CANCEL_TOKEN=":q"
DB_ROOT=$PWD/data
CURRENT_DB=

VALIDATION_ERROR=
source ./helpers/validation.sh
source ./helpers/utils.sh
source ./menus/main_menu.sh