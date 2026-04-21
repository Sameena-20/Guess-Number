#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Check if user exists
USER_INFO=$($PSQL "SELECT username, games_played, best_game FROM user_game WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  # New user
  $PSQL "INSERT INTO user_game(username, games_played, best_game) VALUES('$USERNAME', 0, NULL)" > /dev/null
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Returning user
  IFS='|' read DB_USERNAME GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $DB_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate secret number
SECRET_NUMBER=$((RANDOM % 1000 + 1))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"
read GUESS

while true
do
  # Validate integer
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    read GUESS
    continue
  fi

  ((GUESS_COUNT++))

  if (( GUESS > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
  elif (( GUESS < SECRET_NUMBER ))
  then
    echo "It's higher than that, guess again:"
  else
    # Correct guess
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Get current stats
    USER_STATS=$($PSQL "SELECT games_played, best_game FROM user_game WHERE username='$USERNAME'")
    IFS='|' read GAMES_PLAYED BEST_GAME <<< "$USER_STATS"

    NEW_GAMES=$((GAMES_PLAYED + 1))

    # Update best game if needed
    if [[ -z $BEST_GAME || $GUESS_COUNT -lt $BEST_GAME ]]
    then
      $PSQL "UPDATE user_game SET games_played=$NEW_GAMES, best_game=$GUESS_COUNT WHERE username='$USERNAME'" > /dev/null
    else
      $PSQL "UPDATE user_game SET games_played=$NEW_GAMES WHERE username='$USERNAME'" > /dev/null
    fi

    break
  fi

  read GUESS
done
