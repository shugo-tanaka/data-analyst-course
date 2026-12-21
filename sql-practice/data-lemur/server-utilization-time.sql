/*
Amazon Web Services (AWS) is powered by fleets of servers. Senior management has requested data-driven solutions to optimize server usage.

Write a query that calculates the total time that the fleet of servers was running. The output should be in units of full days.

Assumptions:

Each server might start and stop several times.
The total time in which the server fleet is running can be calculated as the sum of each server's uptime.
*/

with time_diff as (
SELECT
  server_id,
  session_status,
  status_time,
  status_time - LAG(status_time) OVER(PARTITION BY server_id ORDER BY status_time ASC) as time_running
FROM server_utilization
ORDER BY server_id, status_time
)

SELECT
  FLOOR(SUM(EXTRACT('epoch' FROM time_running) / (60*60*24))) as total_uptime_days
FROM time_diff
WHERE session_status = 'stop'