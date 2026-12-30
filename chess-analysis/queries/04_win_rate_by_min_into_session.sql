/*
Q: Is my win rate affected by time into a playing session, possibly due to decline in focus?

F: (data through 12/13/2026, 10-min session gap) How long I've been playing doesn't affect my results: games 40+ min into a session score 46.5% (303 games) vs 48.8% for a session's first game (2,694), within chance, and the pattern holds with a 5-min gap too; if tilt costs me, it's likely in loss streaks rather than session length.

Time Buckets:
0_first_game	new_session = 1	every session's first game
1_early	over 0 to 10 min
2_mid	10–20 min
3_late	20–40 min
4_long	40+ min

*new session = gap of 10+ min from the previous game's end; checked with 5 min, same pattern.

**Bullet is included since this query is about focus not openings or time_control.

***Reliability: 400+ games is high, 100-399 is medium, <100 is low.
*/

WITH w_time_since_prev_game as (
  SELECT
    game_url,
    start_time,
    time_class,
    time_control,
    result,
    TIMESTAMP_DIFF(start_time, LAG(end_time) OVER(chrono_order), SECOND) as time_since_prev_game
  FROM `da-course-514702`.chess_analytics.games
  WiNDOW chrono_order as (ORDER BY start_time, game_url)
),

new_session_flag as (
  SELECT
    *,
    CASE 
      WHEN time_since_prev_game IS NULL
        THEN 1 --first game is null, and is a new_session
      WHEN time_since_prev_game < 600
        THEN 0
      ELSE 1
    END as new_session
  FROM w_time_since_prev_game
),

w_session_id as (
  SELECT
    *,
    SUM(new_session) OVER(ORDER BY start_time, game_url ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as session_id
  FROM new_session_flag
),

w_min_into_session AS (
  SELECT
    *,
    ROUND(TIMESTAMP_DIFF(start_time, MIN(start_time) OVER (PARTITION BY session_id), SECOND) / 60.0, 2) as min_into_session
  FROM w_session_id
),

grouped_by_time_bucket AS (
  SELECT
    *,
    CASE
      WHEN new_session = 1
        THEN '0_first_game'
      WHEN min_into_session < 10
        THEN '1_early'
      WHEN min_into_session < 20
        THEN '2_mid'
      WHEN min_into_session < 40
        THEN '3_late'
      ELSE '4_long'
    END AS time_bucket
  FROM w_min_into_session
)

--*query below is used to figure out time buckets for the final query.
-- SELECT
--   APPROX_QUANTILES(min_into_session, 10)
-- FROM w_min_into_session
-- WHERE min_into_session > 0

SELECT
  time_bucket,
  COUNT(*) AS game_count,
  CASE 
    WHEN COUNT(*) >= 400
      THEN 'high'
    WHEN COUNT(*) >= 100
      THEN 'medium'
    ELSE 'low'
  END as reliability,
  ROUND(COUNTIF(result = 'win') / COUNT(*) * 100.0, 1) as win_rate,
  ROUND(COUNTIF(result = 'loss') / COUNT(*) * 100.0, 1) as loss_rate,
  ROUND(COUNTIF(result = 'draw') / COUNT(*) * 100.0, 1) as draw_rate
FROM grouped_by_time_bucket
GROUP BY time_bucket
ORDER BY time_bucket ASC