/*
UnitedHealth Group (UHG) has a program called Advocate4Me, which allows policy holders (or, members) to call an advocate and receive support for their health care needs – whether that's claims and benefits support, drug coverage, pre- and post-authorisation, medical records, emergency assistance, or member portal services.

To analyze the performance of the program, write a query to determine the month-over-month growth rate specifically for long-calls. A long-call is defined as any call lasting more than 5 minutes (300 seconds).

Output the year and month in numerical format and chronological order, along with the growth percentage rounded to 1 decimal place.
*/
WITH monthly_long_calls AS (
  SELECT
    DATE_TRUNC('month', call_date) AS call_month,
    COUNT(*) FILTER (WHERE call_duration_secs > 300) AS long_calls
  FROM callers
  GROUP BY DATE_TRUNC('month', call_date)
)

SELECT
  EXTRACT(YEAR FROM call_month) AS yr,
  EXTRACT(MONTH FROM call_month) AS mth,
  ROUND(
    100.0 * long_calls
      / NULLIF(LAG(long_calls) OVER (ORDER BY call_month), 0)
    - 100, 1) AS long_calls_growth_pct
FROM monthly_long_calls
ORDER BY yr, mth;