#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Verificar si no se proporcionaron argumentos
if [ $# -eq 0 ]; then
  echo "Please provide an element as an argument."
  exit 0
fi

# Determinar si el argumento es un número, símbolo o nombre
if [[ "$1" =~ ^[0-9]+$ ]]; then
  # Búsqueda por número atómico
  CONDITION="e.atomic_number = $1"
elif [[ "$1" =~ ^[A-Za-z]{1,2}$ ]]; then
  # Búsqueda por símbolo (capitalizado correctamente)
  SYMBOL=$(echo "$1" | sed 's/^./\u&/')
  CONDITION="e.symbol = '$SYMBOL'"
else
  # Búsqueda por nombre (capitalizado correctamente)
  NAME=$(echo "$1" | sed 's/^./\u&/')
  CONDITION="e.name = '$NAME'"
fi

# Consulta a la base de datos
ELEMENT_INFO=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e JOIN properties p ON e.atomic_number = p.atomic_number JOIN types t ON p.type_id = t.type_id WHERE $CONDITION")



# Si no se encontró el elemento
if [[ -z "$ELEMENT_INFO" ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

# Extraer información
IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT <<< "$ELEMENT_INFO"

# Mostrar información formateada
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."

