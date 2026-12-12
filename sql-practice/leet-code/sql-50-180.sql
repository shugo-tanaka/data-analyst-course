/*
Table: Logs

+-------------+---------+
| Column Name | Type    |
+-------------+---------+
| id          | int     |
| num         | varchar |
+-------------+---------+
In SQL, id is the primary key for this table.
id is an autoincrement column starting from 1.
 

Find all numbers that appear at least three times consecutively.

Return the result table in any order.
*/

SELECT
    DISTINCT L1.num as ConsecutiveNums
FROM Logs as L1
JOIN Logs as L2
ON L1.id = l2.id - 1 AND l1.num = l2.num
JOIN Logs as L3
ON L1.id = l3.id - 2 AND l1.num = l3.num