/*
Assume you're given tables with information on Snapchat users, including their ages and time spent sending and opening snaps.

Write a query to obtain a breakdown of the time spent sending vs. opening snaps as a percentage of total time spent on these activities grouped by age group. Round the percentage to 2 decimal places in the output.
*/

SELECT
  age_breakdown.age_bucket as age_bucket,
  ROUND(100.0*SUM(activities.time_spent) filter(where activity_type = 'send')/(SUM(activities.time_spent) filter(where activity_type = 'send')+SUM(activities.time_spent) filter(where activity_type = 'open')),2) as send_perc,
  ROUND(100.0*SUM(activities.time_spent) filter(where activity_type = 'open')/(SUM(activities.time_spent) filter(where activity_type = 'send')+SUM(activities.time_spent) filter(where activity_type = 'open')),2) as open_perc
FROM activities
JOIN age_breakdown
ON activities.user_id = age_breakdown.user_id
GROUP BY age_breakdown.age_bucket