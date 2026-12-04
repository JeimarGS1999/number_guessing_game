#!/bin/bash

# PostgreSQL connection
PSQL="psql --username=freecodecamp --dbname=number_guess -X -t --no-align -q -v ON_ERROR_STOP=1 -c"

# Ask for username
echo "Enter your username:"
read -r USERNAME || exit 0

# Escape single quotes for SQL
USERNAME_SQL=${USERNAME//\'/\'\'}

# Search user
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME_SQL'") || exit 1

# Check if user exists
if [[ -z $USER_ID ]]
then

  # Register new user
  USER_ID=$($PSQL "INSERT INTO users(username) VALUES ('$USERNAME_SQL') RETURNING user_id") || exit 1

  echo "Welcome, $USERNAME! It looks like this is your first time here."

else

  # Get user statistics
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id = $USER_ID") || exit 1

  BEST_GAME=$($PSQL "SELECT COALESCE(MIN(guesses), 0) FROM games WHERE user_id = $USER_ID") || exit 1

  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."

fi

# Generate random number between 1 and 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Initialize guesses counter
NUMBER_OF_GUESSES=0

# Ask for first guess
echo "Guess the secret number between 1 and 1000:"

while true
do

  # Read user guess
  read -r GUESS || exit 0

  # Increase guesses counter
  NUMBER_OF_GUESSES=$(( NUMBER_OF_GUESSES + 1 ))

  # Validate integer
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
  then

    echo "That is not an integer, guess again:"

  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then

    echo "It's lower than that, guess again:"

  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then

    echo "It's higher than that, guess again:"

  else

    break

  fi

done

# Save game result
$PSQL "INSERT INTO games(user_id, guesses) VALUES ($USER_ID, $NUMBER_OF_GUESSES)" || exit 1

# Display final message
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

# Finish program
exit 0
