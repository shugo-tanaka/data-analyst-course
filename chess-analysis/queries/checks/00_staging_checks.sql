-- 00_staging_checks.sql
-- One row of checks for the staging view. Expected values in comments.

WITH raw_filtered AS (
  SELECT COUNT(*) AS n
  FROM `da-course-514702.chess_analytics.raw_games`
  WHERE rules = 'chess'
    AND time_control IN ('60', '180', '300', '600', '1800')
    AND rated
)

SELECT
  -- Row counts and key
  COUNT(*)                                              AS view_rows,         -- = raw_rows
  (SELECT n FROM raw_filtered)                          AS raw_rows,
  COUNT(DISTINCT game_url)                              AS distinct_games,    -- = view_rows

  --start time
  COUNTIF(start_time IS NULL)                           AS missing_start_time, -- = small
  COUNTIF(start_time_local IS NULL)                     AS missing_start_time_local, -- = small

  -- Openings
  COUNTIF(eco_code IS NULL)                             AS missing_eco,       -- small
  COUNTIF(eco_code IS NOT NULL
          AND opening_family IS NULL)                   AS join_misses,       -- 0
  COUNTIF(opening_line IS NULL)                         AS missing_line,      -- small

  -- Results
  COUNTIF(result = 'win')                               AS wins,
  COUNTIF(result = 'loss')                              AS losses,
  COUNTIF(result = 'draw')                              AS draws,
  COUNTIF(result IS NULL
          OR result NOT IN ('win', 'loss', 'draw'))     AS bad_results,       -- 0

  -- Clock
  MIN(my_time_used_sec)                                 AS min_my_time,       -- >= 0
  MAX(my_time_used_sec)                                 AS max_my_time,       -- <= 1800
  MIN(opp_time_used_sec)                                AS min_opp_time,      -- >= 0
  MAX(opp_time_used_sec)                                AS max_opp_time,      -- <= 1800
  COUNTIF(my_time_used_sec IS NULL)                     AS missing_my_time    -- small

FROM `da-course-514702.chess_analytics.games`