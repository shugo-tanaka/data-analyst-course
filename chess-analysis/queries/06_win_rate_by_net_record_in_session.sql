/*
Q: Does my net record so far in a session (wins - losses before this game) affect my win rate on the next game?

F: (data through 12/13/2026) Being down in a session doesn't hurt my next game: down 1 = 48.7% (820 games)
   and down 2 = 48.4% (254) vs 48.8% for a session's first game (2,694), so a stop rule at -1 or -2 wouldn't
   improve my results; there are too few games at -3 or worse (136) to judge a deeper stop rule.

Hypothesis: I have good and bad focus days; after losing 2-3 games in a session, I should stop.
Verdict: not supported at -1/-2; untestable at -3 or worse with current data.

Definitions:
  - Session: games with less than 10 min between one game's end and the next game's start
    (same rule as the session-length query).
  - Net record: wins - losses in the session BEFORE this game (draws = 0). The current game is excluded.
  - First game of a session is its own bucket (net 0, but a fresh start), used as the baseline.

Other observations:
  - Winning sessions may carry on: up 2 or better = 55.1% combined (98 of 178 games) vs 48.8% baseline.
    +6 pts, but at 178 games chance alone is about +/-7.5 pts, so not conclusive. Worth re-checking
    with more data; if it holds, "good days" are real even though "bad days" aren't.
  - Losing sessions don't continue the same way: down 3 or worse = 52.2% combined (71 of 136),
    not below baseline.
  - I rarely get deep into a bad session: only ~3% of games (136 of 4,959) start at -3 or worse,
    and 54% of games are the first game of a session.

Caveats:
  - I chose when to stop: sessions where I felt off and quit early aren't in the deeper buckets,
    so this may understate the cost of a bad session.
  - Matchmaking: losses lower my rating, so later opponents are weaker, which pushes win rate up
    after losses. Not measured here (could add AVG(opp_rating - my_rating) per bucket).

Notes:
  - Bullet included: this query is about tilt and focus within a session, not openings or time-class
    win rates. Sessions are built from all games.
  - Reliability: high 400+ games (about +/-5 pts), medium 100-399, low under 100 (+/-10 pts or more).
*/
WITH w_secs_between_games as (
  SELECT
    *,
    TIMESTAMP_DIFF(start_time, LAG(end_time) OVER(ORDER BY end_time, game_url), SECOND) AS secs_between_games
  FROM `da-course-514702`.chess_analytics.games
)

, first_session_game_flag as (
  SELECT
    *,
    CASE 
      WHEN secs_between_games IS NULL
        THEN 1
      WHEN secs_between_games < 600
        THEN 0
      ELSE 1
    END as first_game_in_session
  FROM w_secs_between_games
)

, w_session_id as (
  SELECT
    *,
    SUM(first_game_in_session) OVER(ORDER BY end_time, game_url ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as session_id
  FROM first_session_game_flag
)

, w_net_record AS (
  SELECT
    *,
    COALESCE(SUM(CASE WHEN result = 'win' THEN 1 WHEN result = 'loss' THEN -1 ELSE 0 END) OVER(PARTITION BY  session_id ORDER BY end_time, game_url ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) as net_record
  FROM w_session_id
)

, w_net_record_bucket AS (
  SELECT
    *,
    CASE
      WHEN first_game_in_session = 1
        THEN '00_first_game_in_session'
      WHEN net_record < -3
        THEN '01_down_4+'
      WHEN net_record = -3
        THEN '02_down_3'
      WHEN net_record = -2
        THEN '03_down_2'
      WHEN net_record = -1
        THEN '04_down_1'
      WHEN net_record = 0
        THEN '05_even'
      WHEN net_record = 1
        THEN '06_up_1'
      WHEN net_record = 2
        THEN '07_up_2'
      WHEN net_record = 3
        THEN '08_up_3'
      ELSE '09_up_4+'
    END as net_label
  FROM w_net_record
)

SELECT
  net_label,
  COUNT(*) as game_count,
  CASE
    WHEN COUNT(*) >= 400
      THEN 'high'
    WHEN COUNT(*) >= 100
      THEN 'medium'
    ELSE 'low'
  END AS reliability,
  ROUND(COUNTIF(result = 'win') / COUNT(*) * 100.0, 1) as win_rate,
  ROUND(COUNTIF(result = 'loss') / COUNT(*) * 100.0, 1) as loss_rate,
  ROUND(COUNTIF(result = 'draw') / COUNT(*) * 100.0, 1) as draw_rate
FROM w_net_record_bucket
GROUP BY net_label
ORDER BY net_label