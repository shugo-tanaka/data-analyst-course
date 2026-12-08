--Imagine you're an HR analyst at a tech company tasked with analyzing employee salaries. Your manager is keen on understanding the pay distribution and asks you to determine the second highest salary among all employees.

-- It's possible that multiple employees may share the same second highest salary. In case of duplicate, display the salary only once.

with cte as (
SELECT
  *,
  rank() OVER(ORDER BY salary DESC) as rank
FROM employee
)

SELECT
  salary as second_highest_salary
FROM cte
WHERE rank = 2