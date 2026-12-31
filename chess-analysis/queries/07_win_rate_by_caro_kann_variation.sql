/*
Q: Which Caro-Kann variations do I score best and worst against as Black, and which should I study?

F: (data through 12/13/2026, rapid 1550+) Against the Caro-Kann Advance I score 47.1% (104 games) vs 52.3%
   overall, and it's also my weakest major line in blitz (43.5%, 23 games); not conclusive at these sample
   sizes, but enough to make the Advance my next study priority. The Exchange looks strong (57.8%, 102 games)
   but may reflect weaker opponents.

Results (rapid, baseline 52.3%):
  - Unnamed / sidelines: 51.3% (158 games), close to baseline
  - Advance: 47.1% (104), about 5 pts below
  - Exchange: 57.8% (102), about 5.5 pts above
  - Other, Panov, Two Knights: under 40 games each, too few to read
  - Advance vs Exchange gap (10.7 pts) is within chance: about +/-14 pts at these sizes

Blitz (baseline 50.0%): every variation has under 40 games. Advance is lowest of the major lines
  (43.5%, 23 games), the same direction as rapid. Needs more games before drawing conclusions.

Variation groups (from opening_line, checked in this order):
  - unnamed_sidelines: chess.com gave no line name (e.g. 2.f4, 2.d3)
  - two_knights_variation: all Two-Knights lines (checked before Exchange, because of the
    Two-Knights-Mindeno-Exchange-Line)
  - exchange_variation: Exchange, Exchange-Rubinstein
  - advance_variation: Advance, Botvinnik-Carls, Short, Tal
  - panov_variation: Panov and Accelerated Panov lines
  - other: Classical, Main-Line, Breyer, Modern, Tartakower, Fantasy, Gurgenidze, Euwe

Caveats:
  - Opponent strength may differ by variation (e.g. Exchange players may be weaker on average).
    Not measured here; could add AVG(opp_rating - my_rating) per variation.
  - my_rating is post-game, so games near the rating cutoffs are slightly biased toward wins.

Notes:
  - Bullet excluded: played casually.
  - Rating cutoffs match query 01: rapid 1550+, blitz 1200+.
  - Reliability: high 400+ games (about +/-5 pts), medium 100-399, low under 100 (+/-10 pts or more).
*/

WITH games_filtered AS (
  SELECT
    *,
    CASE
      WHEN opening_line = 'Caro-Kann-Defense'
        THEN 'unnamed_sidelines'
      WHEN LOWER(opening_line) LIKE('%two-knights%')
        THEN 'two_knights_variation'
      WHEN LOWER(opening_line) LIKE('%exchange%')
        THEN 'exchange_variation'
      WHEN LOWER(opening_line) LIKE('%advance%')
        THEN 'advance_variation'
      WHEN LOWER(opening_line) LIKE('%panov%')
        THEN 'panov_variation'
      ELSE 'other' END as caro_kann_variation,
      ROUND(COUNTIF(result = 'win') OVER(by_time_class) / COUNT(*) OVER(by_time_class) * 100.0,1) as caro_kann_base_win_rate
  FROM `da-course-514702`.chess_analytics.games
  WHERE opening_family = 'Caro-Kann Defense' AND my_color = 'black' AND ((time_class = 'blitz' AND my_rating > 1200) OR (time_class = 'rapid' AND my_rating > 1550))
  WINDOW by_time_class as (PARTITION BY time_class)
)

SELECT
  time_class,
  caro_kann_variation,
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
  ANY_VALUE(caro_kann_base_win_rate) AS base_win_rate
FROM games_filtered
GROUP BY time_class, caro_kann_variation
ORDER BY time_class DESC, game_count DESC