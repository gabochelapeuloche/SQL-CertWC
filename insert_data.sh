#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$PSQL "TRUNCATE TABLE games, teams"

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WGOALS OGOALS
do

  if [[ $YEAR != year ]]
  then

    : '
    teams(
      team_id SERIAL PRIMARY KEY,
      name VARCHAR UNIQUE NOT NULL
    );CREATE TABLE 
    '
    
    # ADD WINNER AND OPPONENT TO TEAMS

    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    if [[ -z $WINNER_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$WINNER')"
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    fi

    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    if [[ -z $OPPONENT_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')"
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    fi

    # ADD GAMES
    : '
    games(
      game_id SERIAL PRIMARY KEY,
      year INT NOT NULL,
      round VARCHAR NOT NULL,
      winner_id INT NOT NULL REFERENCES teams(team_id),
      opponent_id INT NOT NULL REFERENCES teams(team_id),
      winner_goals INT NOT NULL,
      opponent_goals INT NOT NULL
    );
    '

    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WGOALS, $OGOALS)"

  fi

done