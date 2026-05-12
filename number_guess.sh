#!/bin/bash
NUM=$((1 + $RANDOM % 1000))
PSQL="psql -X --username=freecodecamp --dbname=number_guess --tuples-only --no-align -c"

echo "Enter your username:"
read USERNAME
# checking if user exist
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
if [[ -z $USER_ID ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES ('$USERNAME')" > /dev/null
else
  DATA=$($PSQL "SELECT u.username, COALESCE(MIN(g.number_of_guess), 0) AS best_game, COUNT(g.game_id) AS games_played FROM users u LEFT JOIN games g ON u.user_id = g.user_id WHERE u.user_id = $USER_ID GROUP BY u.username;")
  echo $DATA | while IFS="|" read NAME BEST COUNT
  do
    echo "Welcome back, $NAME! You have played $COUNT games, and your best game took $BEST guesses."
  done
fi
echo "Guess the secret number between 1 and 1000:"

IS_RIGHT=0
TRIES=0
while [[ $IS_RIGHT != 1 ]]
do
  read GUESS
  ((++TRIES))
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    if [[ $GUESS -gt $NUM ]]
    then
      echo "It's lower than that, guess again:"
    elif [[ $GUESS -lt $NUM ]]
    then
      echo "It's higher than that, guess again:"
    else
      echo "You guessed it in $TRIES tries. The secret number was $GUESS. Nice job!"
      IS_RIGHT=1
      USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
      $PSQL "INSERT INTO GAMES(user_id,number_of_guess) VALUES ($USER_ID,$TRIES)" > /dev/null
    fi
  fi

done