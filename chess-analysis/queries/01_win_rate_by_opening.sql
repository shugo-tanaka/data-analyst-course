-- Q: What is my win rate by opening family, by color and time class (rapid 1550+, blitz 1200+)?
-- Finding: (data through 12/13/2026, rapid 1550+) I win 47.8% as White vs 52.3% as Black (~630 games each), and no major defense explains it: Sicilian 45.3% (106), Caro-Kann 44.8% (58) and Philidor 43.8% (48) are all within chance of my White average, so my White problem is broad, starting with my main opening, the Ruy Lopez (46.7% over 184 games).

/*
Details:
White + rapid + 1550+  (~640 games, win rate ~47.8%)
  - Best results vs: Pirc 58.6% (29), Scandinavian 57.4% (47). These are Black's choices, not mine.
  - My own choices: Ruy Lopez 46.7% (184), Vienna 56.0% (25). The Vienna gap is within chance
    at 25 games (about ±10 pts), but worth playing more to test.
  - Weakest major defenses: Sicilian 45.3% (106), Caro-Kann 44.8% (58), Philidor 43.8% (48).
    All within ~4 pts of my White average, so not clearly worse than my other games.
  - King's Knight Opening (C40/C44) = Black's unusual 2nd moves vs 2.Nf3; not something I choose.

Black + rapid + 1550+  (~630 games, win rate ~52.3%)
  - vs 1.e4: Caro-Kann 52.3% (421)
  - vs 1.d4: Indian Game 56.2% (89) + King's Indian 50.9% (57) = 54.1% (146) combined.
    Same choice for me; White's setup decides which family it's labeled as.
  - Idea: break the Caro-Kann down by opening_line (421 games is enough).

Blitz + 1200+  (mostly low sample)
  - White: Ruy Lopez 63.4% (41) vs a blitz White average of ~52.9%; other rows under 20 games.
  - Black: Caro-Kann 50.0% (94); vs 1.d4 rows are under 20 games each.

Query notes:
  - bullet excluded: openings matter less at 1 min
  - my_rating is post-game; games near the cutoffs are slightly biased toward wins
  - reliability = 'low' means under 20 games; don't act on those rows
  - win_rate counts draws as non-wins
*/
WITH filtered_games as (
  SELECT *
  FROM chess_analytics.games
  WHERE time_class != 'bullet'
    AND CASE
          WHEN time_class = 'rapid'
            THEN my_rating > 1550
          WHEN time_class = 'blitz'
            THEN my_rating > 1200
        END
),
result_rates as (
  SELECT
    time_class,
    my_color,
    opening_family,
    COUNT(*) as games_count,
    CASE
      WHEN COUNT(*) >= 20 THEN 'ok'
      ELSE 'low' 
    END as reliability,
    ROUND(AVG(my_rating)) as average_rating,
    ROUND(MIN(my_rating)) as min_rating,
    ROUND(MAX(my_rating)) as max_rating,
    ROUND(100.0 * SUM(CASE WHEN result = 'win'THEN 1 ELSE 0 END) / COUNT(*),1) as win_rate,
    ROUND(100.0 * SUM(CASE WHEN result = 'loss'THEN 1 ELSE 0 END) / COUNT(*),1) as loss_rate,
    ROUND(100.0 * SUM(CASE WHEN result = 'draw'THEN 1 ELSE 0 END) / COUNT(*),1) as draw_rate
  FROM filtered_games
  GROUP BY 1, 2, 3
)

SELECT
  *
FROM result_rates
WHERE games_count >= 10
ORDER BY time_class DESC, my_color DESC, win_rate DESC
