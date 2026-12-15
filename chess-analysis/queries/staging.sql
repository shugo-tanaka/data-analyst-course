/*
in the process of figuring out game duration, handling nulls/blanks/spaces, and working with types
*/
SELECT
  url as id,
  DATETIME(TIMESTAMP_SECONDS(end_time),'America/New_York') as date_time,
  time_control,
  REPLACE(eco, 'https://www.chess.com/openings/', '') as eco,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN 'white'
    ELSE 'black' END as my_color,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN white.rating
    ELSE black.rating END as my_rating,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN black.rating
    ELSE white.rating END as opp_rating,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN white.result
    ELSE black.result END as raw_result,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN accuracies.white
    ELSE accuracies.black END as my_accuracy,
  CASE
    WHEN lower(white.username) = 'shugot'
      THEN accuracies.black
    ELSE accuracies.white END as opp_accuracy,
  time_class as time_class
FROM chess_analytics.raw_games
WHERE rules = 'chess' and time_control in ('60', '180', '300', '600', '1800')