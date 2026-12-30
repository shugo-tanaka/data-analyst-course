/*
Q: Is my win rate higher at a certain time of day?

F: (data through 12/13/2026) No clear winner when it comes to time of day. More games are needed to determine if late afternoon is has higher win rate with high reliability.

Rapid: There seems to be not much difference amongst the time buckets. morning (46.1%), early afternoon (49.9%), late afternoon (48.7%), evening (48.5%), late night (48.4%), other (45.8%). Most of these are high reliability due to high game counts, except for late night (medium) and other (low). I'm surprised that morning wasn't a clear winner since I thought I would have more focus towards the morning. Rather, they are all within 2-4 percentage points of one another.

Blitz: More games need to be played in order to determine a clear result. late afternoon seems to show high win rate (58.5%) but reliability is medium due to game count. Amongst high reliability, morning (50.7%) and early afternoon (52.0%) are within 1.3 percentage points of one another. evening and late night are low reliability.

Bullet: excluded since I have played this for fun, and not competitively.

*All days included (not separated weekend vs weekday)

Time Buckets: 
*Note, the end points don't overlap because I am using EXTRACT(HOUR from start_time_local)
1_morning 9 - 12
2_early_afternoon 13 - 16
3_late_afternoon 17 - 19
4_evening 20 - 23
5_late_night 0 - 2
6_other 3 - 8
*/

WITH filter_plus_hour as (
  SELECT 
    EXTRACT(HOUR from start_time_local) as hour,
    * 
  FROM `da-course-514702.chess_analytics.games`
  WHERE time_class != 'bullet'
)

, categorized_hour_bucket as (
  SELECT
    *,
    CASE
      WHEN hour BETWEEN 9 and 12
        THEN '1_morning'
      WHEN hour BETWEEN 13 and 16
        THEN '2_early_afternoon'
      WHEN hour BETWEEN 17 and 19
        THEN '3_late_afternoon'
      WHEN hour BETWEEN 20 and 23
        THEN '4_evening'
      WHEN hour BETWEEN 0 and 2
        THEN '5_late_night'
      ELSE '6_other'
    END as time_bucket
  FROM filter_plus_hour
)

SELECT
  time_class,
  time_bucket,
  COUNT(*) as total_games,
  ROUND(100.0*COUNTIF(result = 'win') / COUNT(*),1) as win_rate,
  ROUND(100.0*COUNTIF(result = 'loss') / COUNT(*),1) as loss_rate,
  ROUND(100.0*COUNTIF(result = 'draw') / COUNT(*),1) as draw_rate,
  CASE
    WHEN COUNT(*) > 100
      THEN 'high'
    WHEN COUNT(*) > 50
      THEN 'medium'
    ELSE 'low'
  END as reliability
FROM categorized_hour_bucket
GROUP BY 1, 2
ORDER BY 1 DESC, 2 ASC