/*
Q: How has my rating trended over time, using a 30-game moving average per time class (rapid since 2023, blitz since Oct 2026)?

Finding: (data through 12/13/2026) My rapid average climbed fast from 1,315 to 1,575 between Sep and Dec 2025 (+260 in 3 months), but since May 2026 it has stayed in a 1,538-1,653 band for 8 months, with each new peak barely higher than the last (1,641 -> 1,653), so my current way of studying and playing has stopped moving me up.

Hypothesis: after a local peak my rating drops ~75 and stays flat ~1.5 months before the next peak;
since reaching 1,700 I've been stuck around 1,600.

Verdict:
  - Peak -> drop: supported, and drops are often bigger than expected (-80 to -147):
      Dec 2025 1,575 -> Feb 2026 1,495; Mar 1,592 -> Apr 1,445; May 1,641 -> Jul 1,538; Sep 1,653 -> Oct 1,574
  - Recovery to a new high took 1-3 months: roughly supported.
  - Plateau: supported, but it's a band around 1,600, not just under 1,700. The 30-game average
    never reached 1,700 (max 1,653), even if my actual rating touched it.

Notes:
  - Month value = 30-game average at the last game of each month (a snapshot, not a monthly average),
    so one bad week at month end can pull a month down (e.g. Apr 2026 1,445).
  - Every displayed average covers exactly 30 games; partial windows show NULL, so no reliability flag.
  - Months with no games are missing (e.g. 2023-03, 2024-06).
  - Blitz starts Oct 2026: earlier blitz games go back to 2015, and after the long break chess.com
    allowed large rating jumps until my rating caught up, so older games distort the average.
    Blitz has only ~2 months of usable data (~1,265-1,270).
  - Dec 2026 is a partial month (data ends 2026-12-13).
  - Bullet excluded since I play it casually.
*/

WITH rating_avg_30_games as (
  SELECT
    time_class,
    end_time,
    end_time_local,
    DATE_TRUNC(DATE(end_time_local), MONTH) as mth,
    my_rating,
    CASE
      WHEN COUNT(*) OVER(avg_window) = 30
        THEN ROUND(AVG(my_rating) OVER(avg_window),0)
      ELSE NULL END AS avg_rating,
    ROW_NUMBER() OVER(PARTITION BY time_class, DATE_TRUNC(DATE(end_time_local), MONTH) ORDER BY end_time DESC, game_url)as row_num
  FROM `da-course-514702`.chess_analytics.games
  WHERE time_class = 'rapid' OR (time_class = 'blitz' AND DATE(end_time_local) > DATE('2026-09-30'))
  WINDOW avg_window AS (PARTITION BY time_class ORDER BY end_time, game_url ROWS BETWEEN 29 PRECEDING AND CURRENT ROW)
)

SELECT
  time_class,
  FORMAT_DATE('%Y-%m', mth) as month,
  avg_rating as EOM_avg_rating
FROM rating_avg_30_games
WHERE row_num = 1
ORDER BY time_class DESC, mth
