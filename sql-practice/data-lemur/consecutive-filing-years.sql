/*
Intuit, a company known for its tax filing products like TurboTax and QuickBooks, offers multiple versions of these products.

Write a query that identifies the user IDs of individuals who have filed their taxes using any version of TurboTax for three or more consecutive years. Each user is allowed to file taxes once a year using a specific product. Display the output in the ascending order of user IDs.
*/

SELECT 
  DISTINCT ft.user_id
FROM filed_taxes as ft
JOIN filed_taxes as ft2
ON EXTRACT('year' FROM ft.filing_date) = EXTRACT('year' FROM ft2.filing_date) + 1
  AND ft.user_id = ft2.user_id
  AND ft.product ILIKE('turbotax%')
  AND ft2.product ILIKE('turbotax%')
JOIN filed_taxes as ft3
ON EXTRACT('year' FROM ft.filing_date) = EXTRACT('year' FROM ft3.filing_date) + 2
  AND ft.user_id = ft3.user_id
  AND ft.product ILIKE('turbotax%')
  AND ft3.product ILIKE('turbotax%')
ORDER BY 1 ASC