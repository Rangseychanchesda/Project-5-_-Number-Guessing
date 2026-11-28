#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read -r USERNAME

# Check whether the username exists
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ID ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  STATS=$($PSQL "SELECT COUNT(g.game_id), COALESCE(MIN(g.number_of_guesses), 0) FROM games g INNER JOIN users u ON g.user_id = u.user_id WHERE u.username='$USERNAME'")

  IFS="|" read -r GAMES_PLAYED BEST_GAME <<< "$STATS"

  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate a random secret number
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read -r GUESS

while [[ $GUESS != "$SECRET_NUMBER" ]]
do
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif (( GUESS > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
    NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))
  else
    echo "It's higher than that, guess again:"
    NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))
  fi

  read -r GUESS
done

NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

# Save the completed game
$PSQL "INSERT INTO games(user_id, number_of_guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)" > /dev/null

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
