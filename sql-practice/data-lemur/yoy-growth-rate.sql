/*
Assume you're given a table containing information about Wayfair user transactions for different products. Write a query to calculate the year-on-year growth rate for the total spend of each product, grouping the results by product ID.

The output should include the year in ascending order, product ID, current year's spend, previous year's spend and year-on-year growth percentage, rounded to 2 decimal places.
*/

with CTE as(
SELECT
  product_id,
  EXTRACT(year FROM transaction_date)as year,
  SUM(spend) as curr_year_spend
FROM user_transactions
GROUP BY product_id, EXTRACT(year FROM transaction_date)
)

SELECT
  CTE.year,
  CTE.product_id,
  CTE.curr_year_spend,
  CTE2.curr_year_spend as prev_year_spend,
  CASE
    WHEN CTE2.curr_year_spend IS NULL THEN NULL
    ELSE ROUND(100.0*CTE.curr_year_spend/CTE2.curr_year_spend-100,2) END as yoy_rate
FROM CTE 
LEFT JOIN CTE as CTE2
ON CTE.product_id = CTE2.product_id and CTE.year = CTE2.year + 1
ORDER BY 2 ASC, 1 ASC