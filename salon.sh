#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -c"

MAIN_MENU()
{
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  echo "$($PSQL "select * from services;")" | while read SERVICE_ID BAR NAME
  do
  echo "$SERVICE_ID) $NAME"
  done
  read SERVICE_ID_SELECTED
  SERVICE_RESULT="$($PSQL "select name from services where service_id = $SERVICE_ID_SELECTED;")"
  if [[ -z $SERVICE_RESULT ]]
  then
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    CREATE_APPOINTMENT $SERVICE_RESULT
  fi
  
}

GET_CUSTOMER()
{
   echo "$($PSQL "select customer_id,name from customers where phone = '$1';")"
}

CREATE_APPOINTMENT()
{
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_RESULT=$(GET_CUSTOMER "$CUSTOMER_PHONE")
  if [[ -z $CUSTOMER_RESULT ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    INSERT_RESULT="$($PSQL "insert into customers(phone,name) values('$CUSTOMER_PHONE','$CUSTOMER_NAME');")"
    CUSTOMER_RESULT=$(GET_CUSTOMER $CUSTOMER_PHONE)
  fi
  CUSTOMER_NAME=$(echo $CUSTOMER_RESULT | cut -d '|'  -f 2 | xargs)
  CUSTOMER_ID=$(echo $CUSTOMER_RESULT | cut -d '|'  -f 1 | xargs)
  echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
  read SERVICE_TIME
  INSERT_RESULT="$($PSQL "insert into appointments(customer_id,service_id,time) values('$CUSTOMER_ID','$SERVICE_ID_SELECTED','$SERVICE_TIME');")"
  echo -e "\nI have put you down for a $1 at $SERVICE_TIME, $CUSTOMER_NAME."
}


echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"
MAIN_MENU


