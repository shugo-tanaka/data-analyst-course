/*
Table: Insurance

+-------------+-------+
| Column Name | Type  |
+-------------+-------+
| pid         | int   |
| tiv_2015    | float |
| tiv_2016    | float |
| lat         | float |
| lon         | float |
+-------------+-------+
pid is the primary key (column with unique values) for this table.
Each row of this table contains information about one policy where:
pid is the policyholder's policy ID.
tiv_2015 is the total investment value in 2015 and tiv_2016 is the total investment value in 2016.
lat is the latitude of the policy holder's city. It's guaranteed that lat is not NULL.
lon is the longitude of the policy holder's city. It's guaranteed that lon is not NULL.
 

Write a solution to report the sum of all total investment values in 2016 tiv_2016, for all policyholders who:

have the same tiv_2015 value as one or more other policyholders, and
are not located in the same city as any other policyholder (i.e., the (lat, lon) attribute pairs must be unique).
Round tiv_2016 to two decimal places.
*/

WITH w_coordinate as (
    SELECT
        pid,
        tiv_2015,
        tiv_2016,
        CONCAT(lat,',',lon) as coordinate
    FROM Insurance
)
,coordinate_count as (
    SELECT
        coordinate,
        COUNT(*) as count
    FROM w_coordinate
    GROUP BY 1
    HAVING COUNT(*) = 1
)
,tiv_2015_count as (
    SELECT
        tiv_2015,
        COUNT(*) as count
    FROM w_coordinate
    GROUP BY 1
    HAVING COUNT(*) > 1
)
SELECT
    ROUND(SUM(w.tiv_2016),2) as tiv_2016
FROM w_coordinate as w
JOIN coordinate_count as c
ON w.coordinate = c.coordinate
JOIN tiv_2015_count as t
ON w.tiv_2015 = t.tiv_2015



