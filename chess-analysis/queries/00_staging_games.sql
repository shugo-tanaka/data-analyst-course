/*
00_staging_games.sql
View:   da-course-514702.chess_analytics.games
Source: da-course-514702.chess_analytics.raw_games (chess.com API, loaded by load_games.py)
        da-course-514702.chess_analytics.eco_families (ECO code -> opening family lookup)
Grain:  one row per game, from my point of view

Filters:
  rules = 'chess'         standard chess only (no variants)
  rated = TRUE            unrated games don't affect rating
  time_control in 60, 180, 300, 600, 1800
                          1/3/5/10/30 min, no-increment games only

Columns:
  game_url            chess.com game URL; unique key
  start_time          TIMESTAMP (UTC) from PGN header; use with end_time for gaps between games
  start_time_local    DATETIME in America/New_York; use to compare to end_time_local
  end_time            TIMESTAMP (UTC); use for ordering
  end_time_local      DATETIME in America/New_York; use for hour/day analysis
  time_class          bullet / blitz / rapid; partition rating queries by this
  time_control        starting seconds per side
  my_color            'white' / 'black'
  my_rating           my rating after the game
  opp_rating          opponent's rating after the game
  eco_code            ECO code from the PGN header (e.g. B10)
  opening_family      opening family from eco_families, joined on eco_code
  opening_line        chess.com's opening name from the eco URL, moves removed
  my_result_code      raw chess.com result code for my side
  result              win / loss / draw
                        draw = agreed, repetition, stalemate, insufficient,
                               50move, timevsinsufficient
                        loss = every other non-'win' code
  my_time_used_sec    seconds I used (start - my final clock); NULL if no clock data
  opp_time_used_sec   seconds opponent used; NULL if no clock data

Notes:
  Time used is measured at each side's last move, so losses on time can
  show a few seconds remaining.
*/

CREATE OR REPLACE VIEW `da-course-514702.chess_analytics.games` AS

WITH base as (
  SELECT
    *,
    CASE
    WHEN lower(white.username) = 'shugot'
      THEN 'white'
    ELSE 'black' END as my_color
  FROM `da-course-514702.chess_analytics.raw_games`
  WHERE rules = 'chess' and time_control in ('60', '180', '300', '600', '1800') AND rated
  -- only looking at standard chess format, rated games, with no increment time controls.
),

my_pov as (
  SELECT
    url as game_url,
    TIMESTAMP(
      CONCAT(
        REPLACE(REGEXP_EXTRACT(pgn, r'\[Date "(\d{4}.\d{2}.\d{2})"\]'),'.','-')
        , ' '
        , REGEXP_EXTRACT(pgn, r'\[StartTime "(\d{2}:\d{2}:\d{2})"\]'))
    ) as start_time,
    --[StartTime "16:35:36"]. [Date "2026.03.12"]
    TIMESTAMP_SECONDS(end_time) as end_time,
    DATETIME(TIMESTAMP_SECONDS(end_time),'America/New_York') as end_time_local,
    REGEXP_EXTRACT(pgn, r'\[ECO "([A-E]\d{2})"\]') as eco_code,
    --[ECO "B10"]
        COALESCE(
      REGEXP_EXTRACT(eco, r'https://www\.chess\.com/openings/(.*?)(?:-|\.\.\.)\d'),
      REGEXP_EXTRACT(eco, r'https://www\.chess\.com/openings/(.*)')
    ) as opening_line,
    my_color,
    CASE
      WHEN my_color = 'white'
        THEN white.rating
      ELSE black.rating END as my_rating,
    CASE
      WHEN my_color = 'white'
        THEN black.rating
      ELSE white.rating END as opp_rating,
    CASE
      WHEN my_color = 'white'
        THEN white.result
      ELSE black.result END as my_result_code,
    time_class,
    CAST(time_control as INT) as time_control
  FROM base
),

clocks AS (
  SELECT
    CAST(time_control as FLOAT64) as time_per_side,
    url,
    REGEXP_EXTRACT_ALL(pgn, r'%clk (\d+:\d{2}:\d{2}(?:\.\d+)?)') AS move_times
  FROM base
),

clocks_2 AS (
  SELECT
    time_per_side,
    url,
    move_times,
    ARRAY_LENGTH(move_times) AS n_clocks,
    SPLIT(move_times[SAFE_OFFSET(ARRAY_LENGTH(move_times) - 1)],':') AS last_clock,
    SPLIT(move_times[SAFE_OFFSET(ARRAY_LENGTH(move_times) - 2)],':') AS second_last_clock
  FROM clocks
),

final_clocks as (
  SELECT
    time_per_side,
    url,
    move_times,
    n_clocks,
    CAST(last_clock[SAFE_OFFSET(0)] as FLOAT64) * 3600 + CAST(last_clock[SAFE_OFFSET(1)] as FLOAT64) * 60 + CAST(last_clock[SAFE_OFFSET(2)] as FLOAT64) as last_clock_seconds,
    CAST(second_last_clock[SAFE_OFFSET(0)] as FLOAT64) * 3600 + CAST(second_last_clock[SAFE_OFFSET(1)] as FLOAT64) * 60 + CAST(second_last_clock[SAFE_OFFSET(2)] as FLOAT64) as second_last_clock_seconds
  FROM clocks_2
)

, final_time as (SELECT
  url,
  n_clocks,
  CASE
    WHEN n_clocks = 0 THEN NULL
    WHEN MOD(n_clocks, 2) = 1 THEN time_per_side - last_clock_seconds   -- odd: white moved last
    ELSE time_per_side - second_last_clock_seconds
  END AS white_time_used,
  CASE
    WHEN n_clocks = 0 THEN NULL
    WHEN MOD(n_clocks, 2) = 0 THEN time_per_side - last_clock_seconds   -- even: black moved last
    ELSE time_per_side - second_last_clock_seconds
  END AS black_time_used
FROM final_clocks
)

SELECT
  my_pov.game_url,
  my_pov.start_time,
  DATETIME(my_pov.start_time, 'America/New_York') as start_time_local,
  my_pov.end_time,
  my_pov.end_time_local,
  my_pov.time_class,
  my_pov.time_control,
  my_pov.my_color,
  my_pov.my_rating,
  my_pov.opp_rating,
  my_pov.eco_code,
  eco_families.opening_family,
  my_pov.opening_line,
  my_pov.my_result_code,
  CASE 
    WHEN my_result_code = 'win'
      THEN 'win'
    WHEN my_result_code IN ('agreed', 'repetition', 'insufficient', '50move', 'stalemate', 'timevsinsufficient')
      THEN 'draw'
    ELSE 'loss' END as result,
  CASE
    WHEN my_color = 'white'
      THEN final_time.white_time_used
    ELSE final_time.black_time_used END as my_time_used_sec,
  CASE
    WHEN my_color = 'white'
      THEN final_time.black_time_used
    ELSE final_time.white_time_used END as opp_time_used_sec
FROM my_pov
LEFT JOIN final_time
ON final_time.url = my_pov.game_url
LEFT JOIN `da-course-514702.chess_analytics.eco_families` as eco_families
ON my_pov.eco_code = eco_families.eco_code