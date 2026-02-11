#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=users -t --no-align -c"

#generating the random number
MIN=1  # Lower limit
MAX=1000  # Upper limit

# Calculate the range difference plus one to make the max inclusive
RANGE=$((MAX - MIN + 1))

# Generate a random number within the range and add the minimum value
RAND_NUM=$((MIN + RANDOM % RANGE))

#asking for username
echo "Enter your username:"
read ENTERED_USERNAME

USER_ID=$($PSQL "SELECT user_id FROM usernames WHERE username='$ENTERED_USERNAME'")

if [[ -z $USER_ID ]]
then
  INSERT_NAME=$($PSQL "INSERT INTO usernames(username, games_played) VALUES ('$ENTERED_USERNAME', 0)")
  echo "Welcome, $ENTERED_USERNAME! It looks like this is your first time here."
else
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM usernames WHERE username='$ENTERED_USERNAME'")
  BEST_GAME=$($PSQL "SELECT best_game FROM usernames WHERE username='$ENTERED_USERNAME'")
  echo "Welcome back, $ENTERED_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

#guessing part
echo "Guess the secret number between 1 and 1000:"
read GUESS
GUESS_NUMBER=1

while [[ ! $GUESS =~ ^[0-9]+$ || $GUESS != $RAND_NUM ]]
do
  #if guess is not a number
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    read GUESS
  else
    if [[ $GUESS <  $RAND_NUM ]]
    then
      echo "It's higher than that, guess again:"
      read GUESS
    elif [[ $GUESS > $RAND_NUM ]]
    then
      echo "It's lower than that, guess again:"
      read GUESS
    fi
  fi
  GUESS_NUMBER=$((GUESS_NUMBER+1))
done

echo "You guessed it in $GUESS_NUMBER tries. The secret number was $RAND_NUM. Nice job!"
#updating table
UPDATE_GAMES_PLAYED=$($PSQL "UPDATE usernames SET games_played=games_played+1 WHERE username='$ENTERED_USERNAME'")
UPDATE_BEST_GUESS=$($PSQL "UPDATE usernames SET best_game=$GUESS_NUMBER WHERE username='$ENTERED_USERNAME' AND (best_game IS NULL OR best_game>$GUESS_NUMBER)")
