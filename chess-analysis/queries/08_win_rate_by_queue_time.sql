/*
Q: After a loss, does how quickly I start my next game change my win rate, compared with after a win?

F: (data through 12/13/2026) I tilt queue: after a loss I start the next game within 30 seconds 47% of the time
   (769 of 1,639) vs 23% after a win (325 of 1,416). Those fast games after a loss score 47.9% vs 51.4% when
   I wait 30+ seconds; within chance, but it points the same way as my theory, so a 30-second pause after a
   loss is a cheap rule worth trying.

Hypothesis: requeueing immediately after a loss (tilt queueing) lowers my win rate.
Verdict: the behavior is clearly real; the cost is suggestive but not conclusive.

Results, split at 30 seconds:
  After a loss: under 30 s = 47.9% (769 games), 30 s or longer = 51.4% (870), a 3.5 pt drop when fast
  After a win:  under 30 s = 51.4% (325 games), 30 s or longer = 48.7% (1,091), 2.7 pts higher when fast
  - Fast requeues go slightly worse after losses and slightly better after wins, which fits tilt rather
    than "rushing is always bad". Each gap is within chance at these sizes (about +/-5 pts).

By bucket (after a loss): instant <10 s 47.8% (481), quick 10-30 s 47.9% (288), moderate 30 s-2 min 51.0% (247),
  pause 2-10 min 50.7% (270), break 10-60 min 52.1% (353). Win rate rises fairly steadily with the gap.

Definitions:
  - Gap: seconds from the previous game's end to this game's start.
  - Buckets chosen from the deciles of post-loss gaps (see the commented-out quantile query below).
  - The 30-second split groups instant + quick vs everything slower, to compare larger groups.

Notes:
  - Bullet included in both the game sequence and the outcomes, consistent with the other tilt queries.
  - Gaps of 60+ minutes excluded: a game hours or days later isn't really "after" the previous one.
  - Games after a draw excluded: too few to analyze.
  - Reliability: high >= 400 games, medium >=100, low <100.
*/

WITH w_prev_game AS (
  SELECT
    *,
    LAG(result) OVER(ORDER BY end_time, game_url) AS prev_result,
    TIMESTAMP_DIFF(start_time, LAG(end_time) OVER(ORDER BY end_time, game_url), SECOND) as secs_since_prev_game
  FROM `da-course-514702`.chess_analytics.games
)

, w_queue_time_buckets AS (
  SELECT
    *,
    CASE
      WHEN secs_since_prev_game < 10
        THEN '0_instant'
      WHEN secs_since_prev_game < 30
        THEN '1_quick'
      WHEN secs_since_prev_game < 120
        THEN '2_moderate'
      WHEN secs_since_prev_game < 600
        THEN '3_pause'
      ELSE '4_break' END AS queue_time_buckets
  FROM w_prev_game
  WHERE secs_since_prev_game < 3600 and prev_result != 'draw'
)

--Used to determine queue_time_buckets
-- SELECT
--   APPROX_QUANTILES(secs_since_prev_game, 10) AS gap_deciles
-- FROM w_prev_game
-- WHERE prev_result = 'loss'
--   AND secs_since_prev_game < 3600

SELECT
  prev_result,
  queue_time_buckets,
  COUNT(*) as game_count,
  CASE
    WHEN COUNT(*) >= 400 
      THEN 'high'
    WHEN COUNT(*) >= 100
      THEN 'medium'
    ELSE 'low' END AS reliability,
  ROUND(COUNTIF(result = 'win') / COUNT(*) * 100.0,1) as win_rate,
  ROUND(COUNTIF(result = 'loss') / COUNT(*) * 100.0,1) as loss_rate,
  ROUND(COUNTIF(result = 'draw') / COUNT(*) * 100.0,1) as draw_rate,
FROM w_queue_time_buckets
WHERE prev_result IS NOT NULL
GROUP BY prev_result, queue_time_buckets
ORDER BY prev_result ASC, queue_time_buckets ASC