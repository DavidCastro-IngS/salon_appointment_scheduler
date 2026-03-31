#! /bin/bash
PSQL="psql -U freecodecamp -d salon -t -A -c"

options=()
SALON_SERVICES=$($PSQL "SELECT * FROM services;")
while IFS='|' read ID NAME
do
  options+=("$ID")
done <<< "$SALON_SERVICES"

MAIN_MENU(){

  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi

  echo Menu:
  echo "$SALON_SERVICES" | while IFS='|' read S_ID S_NAME
  do
    echo "$S_ID) $S_NAME"
  done
  

  read SERVICE_ID_SELECTED
  if [[ " ${options[@]} " =~ " $SERVICE_ID_SELECTED " ]]
  then
    echo Please, enter your number phone:
    read CUSTOMER_PHONE
    USER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    if [[ -z $USER_ID ]]
    then
      echo "You've not registered. Please, enter your name:"
      read CUSTOMER_NAME
      INSERT_USER=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME');")
      USER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    fi
    
    echo Please, enter your appointment date:
    read SERVICE_TIME
    APPOINTMENT=$($PSQL "SELECT * FROM appointments WHERE customer_id=$USER_ID AND service_id=$SERVICE_ID_SELECTED AND time='$SERVICE_TIME';")
    if [[ -z $APPOINTMENT ]]
    then
      INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($USER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME');")
      APPOINTMENT=$($PSQL "SELECT a.time AS date, c.name AS customer, s.name AS service FROM appointments a INNER JOIN customers c USING(customer_id) INNER JOIN services s USING(service_id) WHERE customer_id=$USER_ID AND service_id=$SERVICE_ID_SELECTED AND time='$SERVICE_TIME';")
      IFS='|' read DATE CUSTOMER SERVICE_NAME <<< "$APPOINTMENT"
      echo I have put you down for a $SERVICE_NAME at $DATE, $CUSTOMER.
    else
      echo You have an appointment assigned in that date.
    fi

  else
    MAIN_MENU "Try again:"
  fi
}

MAIN_MENU