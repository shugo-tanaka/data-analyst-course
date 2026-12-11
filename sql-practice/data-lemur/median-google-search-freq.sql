/*
Google's marketing team is making a Superbowl commercial and needs a simple statistic to put on their TV ad: the median number of searches a person made last year.

However, at Google scale, querying the 2 trillion searches is too costly. Luckily, you have access to the summary table which tells you the number of searches made last year and how many Google users fall into that bucket.

Write a query to report the median of searches made by a user. Round the median to one decimal point.
*/

WITH CTE AS (
  SELECT
    searches,
    num_users,
    SUM(num_users) OVER(ORDER BY searches ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as end_count,
    SUM(num_users) OVER(ORDER BY searches ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) - num_users + 1 as beg_count
  FROM search_frequency
),
total AS (
  SELECT
    SUM(num_users)
  FROM search_frequency
)

SELECT
  ROUND((SUM(searches)FILTER(WHERE FLOOR(((SELECT*FROM total)+1)/2) BETWEEN beg_count and end_count) + SUM(searches)FILTER(WHERE FLOOR(((SELECT*FROM total)+2)/2) BETWEEN beg_count and end_count))/2.0,1) as median 
FROM CTE