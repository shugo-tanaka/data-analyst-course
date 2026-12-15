/*
UnitedHealth Group (UHG) has a program called Advocate4Me, which allows policy holders (or, members) to call an advocate and receive support for their health care needs – whether that's claims and benefits support, drug coverage, pre- and post-authorisation, medical records, emergency assistance, or member portal services.

Write a query to obtain the number of unique callers who made calls within a 7-day interval of their previous calls. If a caller made more than two calls within the 7-day period, count them only once.
*/

WITH CTE AS (
SELECT
  policy_holder_id,
  call_date,
  lag(call_date) OVER(PARTITION BY policy_holder_id ORDER BY call_date) as prev_call
FROM callers
)

SELECT
  COUNT(DISTINCT policy_holder_id) as policy_holder_count
FROM CTE
WHERE call_date - prev_call <=  INTERVAL '7 days'