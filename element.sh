#!/bin/bash 

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

#DELETING row with atomic_number = 1000
# REMOVE_FROM_PROPERTIES=$($PSQL "DELETE FROM properties WHERE atomic_number = 1000;")
# REMOVE_FROM_ELEMENTS=$($PSQL "DELETE FROM elements WHERE atomic_number = 1000;")

#FIX typos on Element table

# RESULT=$($PSQL "
# UPDATE elements
# SET symbol = CASE
#   WHEN symbol = 'li' THEN 'Li'
#   WHEN symbol = 'he' THEN 'He'
# END
# WHERE symbol IN ('li', 'he');
# ")
# echo -e "\nElement name was updated succesfully."

#FIX atomic mass values and column type

# cat ../atomic_mass.txt | while IFS='|' read ATOMIC_NUMBER ATOMIC_MASS
# do
#   if [[ $ATOMIC_MASS != " atomic_mass" ]]
#     then
#     echo "masa atomica: $ATOMIC_MASS | numero atomico: $ATOMIC_NUMBER"

#     QUERY=$($PSQL "
#     UPDATE properties 
#     SET atomic_mass = $ATOMIC_MASS
#     WHERE atomic_number = $ATOMIC_NUMBER;
#     ")
#   fi
# done  

##### STARTING PROGRAM


if [[ $1 ]]
  then
    CHECK_VALUE=$($PSQL "
    SELECT e.atomic_number,
      e.symbol, 
      e.name, 
      p.atomic_mass,
      p.melting_point_celsius,
      p.boiling_point_celsius,
      t.type
    FROM elements e
    INNER JOIN properties p 
    ON e.atomic_number = p.atomic_number
    INNER JOIN types t 
    ON t.type_id = p.type_id
    WHERE CAST(e.atomic_number AS TEXT) = '$1' 
    OR e.symbol = '$1' 
    OR e.name = '$1';
    " | xargs)

  if [[ -z $CHECK_VALUE ]]
    then
    echo "I could not find that element in the database."
  else
    IFS="|" read ID SYMBOL NAME ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE  <<< $CHECK_VALUE
    echo "The element with atomic number $ID is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi
else
  echo "Please provide an element as an argument."
fi
