/*
Assume we have a table of Google employees with their corresponding managers.

A manager is an employee with a direct report. A senior manager is an employee who manages at least one manager, but none of their direct reports is senior managers themselves. Write a query to find the senior managers and their direct reports.

Output the senior manager's name and the count of their direct reports. The senior manager with the most direct reports should be the first result.

Assumption:

An employee can report to two senior managers.
*/

with senior_managers as (
  SELECT DISTINCT 
    manager_id as senior_id,
    manager_name as senior_name,
    emp_id as manager_id
  FROM employees
  WHERE employees.manager_id IS NOT NULL
    AND EXISTS (SELECT dr.emp_id FROM employees as dr WHERE dr.manager_id = employees.emp_id)
),

disqualified as (
  SELECT DISTINCT
    parent.senior_id
  FROM senior_managers as parent
  JOIN senior_managers as child
  on child.senior_id = parent.manager_id
)

SELECT
  senior_name,
  COUNT(DISTINCT manager_id) as direct_reportees
FROM senior_managers
WHERE NOT EXISTS (SELECT 1 FROM disqualified as d where d.senior_id = senior_managers.senior_id)
GROUP BY 1
ORDER BY 2 DESC