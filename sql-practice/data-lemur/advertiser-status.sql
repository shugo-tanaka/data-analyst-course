/*
You're provided with two tables: the advertiser table contains information about advertisers and their respective payment status, and the daily_pay table contains the current payment information for advertisers, and it only includes advertisers who have made payments.

Write a query to update the payment status of Facebook advertisers based on the information in the daily_pay table. The output should include the user ID and their current payment status, sorted by the user id.

The payment status of advertisers can be classified into the following categories:

New: Advertisers who are newly registered and have made their first payment.
Existing: Advertisers who have made payments in the past and have recently made a current payment.
Churn: Advertisers who have made payments in the past but have not made any recent payment.
Resurrect: Advertisers who have not made a recent payment but may have made a previous payment and have made a payment again recently.
*/

WITH CTE as (
  SELECT
    COALESCE(ad.user_id, dp.user_id) as user_id,
    ad.status,
    CASE
      WHEN dp.paid IS NOT NULL
        THEN 'paid'
      ELSE 'not paid'
    END as paid
  FROM advertiser as ad 
  FULL OUTER JOIN daily_pay as dp
  ON ad.user_id = dp.user_id
)

SELECT
  user_id,
  CASE
    WHEN status IS NULL
      THEN 'NEW'
    WHEN paid = 'not paid'
      THEN 'CHURN'
    ELSE
      CASE
        WHEN CTE.status IN ('EXISTING', 'NEW', 'RESURRECT')
          THEN 'EXISTING'
        ELSE 'RESURRECT'
      END
  END as new_status
FROM CTE
ORDER BY 1