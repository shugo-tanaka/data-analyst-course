/*
Q: What is the win rate after a win or loss in the same session?

F: (data through 12/13/2026, games within 5 minutes of the previous one) A single loss doesn't hurt my next game: rapid 48.3% after a loss vs 46.2% after a win (baseline 47.4%), blitz 48.4% vs 47.2% (baseline 49.2%), all within chance, so if tilt exists it's in fast requeues or loss streaks, not one result.

Base Lines (games started within 5 minutes of previous game end)
  rapid - win rate 47.4%, loss_rate 46.7%, draw_rate 5.9%
  blitz - win rate 49.2%, loss_rate 44.4%, draw_rate 6.5%

Results:
  rapid
    after win (high reliability): win rate 46.2%, loss rate 47.4%, draw rate 6.4%
    after loss (high reliability): win rate 48.3%, loss rate 46.3%, draw rate 5.4%
    after draw (medium reliability): win rate 42.7%, loss rate 48.0%, draw rate 9.3%
  blitz
    after win (high reliability): win rate 47.2%, loss rate 47.2%, draw rate 5.6%
    after loss (high reliability): win rate 48.4%, loss rate 44.4%, draw rate 7.3%
    after draw (low reliability): win rate 68.8%, loss rate 25.0%, draw rate 6.3%

*Same session is defined as a game played within 5 minutes of each other (time between end time and start time).

**Bullet is filtered out since I play it much more casually and I am not interested in analyzing it. However, games played within 5 minutes after a bullet game are still considered.

***high reliability is > 100 games, medium reliability is > 50 games, low reliability is <= 50 games.
*/

WITH w_time_difference as (
  SELECT
    time_class,
    start_time,
    result,
    LAG(result) OVER(end_time_window) as previous_result,
    TIMESTAMP_DIFF(start_time, LAG(end_time) OVER(end_time_window), SECOND) as seconds_since_last_game
  FROM `da-course-514702.chess_analytics.games`
  WINDOW end_time_window as (ORDER BY end_time, game_url)
)

SELECT
  time_class,
  previous_result,
  COUNT(*) as game_count,
  CASE
    WHEN COUNT(*) > 100
      THEN 'high'
    WHEN COUNT(*) > 50
      THEN 'medium'
    ELSE 'low'
  END as reliability,
  ROUND(COUNTIF(result = 'win') / COUNT(*) * 100.0, 1) as win_rate,
  ROUND(COUNTIF(result = 'loss') / COUNT(*) * 100.0, 1) as loss_rate,
  ROUND(COUNTIF(result = 'draw') / COUNT(*) * 100.0, 1) as draw_rate
FROM w_time_difference
WHERE seconds_since_last_game < 300 AND time_class != 'bullet'
GROUP BY time_class, previous_result
ORDER BY time_class DESC,
  CASE
    WHEN previous_result = 'win'
      THEN 1
    WHEN previous_result = 'loss'
      THEN 2
    ELSE 3
  END