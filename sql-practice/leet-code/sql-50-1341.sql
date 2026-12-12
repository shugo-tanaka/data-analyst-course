/*
I learned - ordering doesn't matter in the initial CTE.
Because there might be duplicate names, user_id should be used since its the unique identifier.

Table: Movies

+---------------+---------+
| Column Name   | Type    |
+---------------+---------+
| movie_id      | int     |
| title         | varchar |
+---------------+---------+
movie_id is the primary key (column with unique values) for this table.
title is the name of the movie.
Each movie has a unique title.
Table: Users

+---------------+---------+
| Column Name   | Type    |
+---------------+---------+
| user_id       | int     |
| name          | varchar |
+---------------+---------+
user_id is the primary key (column with unique values) for this table.
The column 'name' has unique values.
Table: MovieRating

+---------------+---------+
| Column Name   | Type    |
+---------------+---------+
| movie_id      | int     |
| user_id       | int     |
| rating        | int     |
| created_at    | date    |
+---------------+---------+
(movie_id, user_id) is the primary key (column with unique values) for this table.
This table contains the rating of a movie by a user in their review.
created_at is the user's review date. 
 

Write a solution to:

Find the name of the user who has rated the greatest number of movies. In case of a tie, return the lexicographically smaller user name.
Find the movie name with the highest average rating in February 2020. In case of a tie, return the lexicographically smaller movie name.
*/

WITH most_user_id AS (
    SELECT
        user_id,
        COUNT(*) as ratings
    FROM MovieRating
    GROUP BY user_id
),
ordered_mui AS (
    SELECT
        u.name
    FROM most_user_id AS mui
    JOIN Users AS u
    ON mui.user_id = u.user_id
    ORDER BY mui.ratings DESC, u.name ASC
    LIMIT 1
),
highest_rating_movie_id AS (
    SELECT
        movie_id,
        AVG(rating) as avg_rating
    FROM MovieRating
    WHERE created_at >= '2020-02-01' AND created_at < '2020-03-01'
    GROUP BY movie_id
),
ordered_hrmi AS (
    SELECT
        m.title
    FROM highest_rating_movie_id AS hrmi
    JOIN Movies as m
    ON hrmi.movie_id = m.movie_id
    ORDER BY hrmi.avg_rating DESC, m.title ASC
    LIMIT 1
)
SELECT name AS results FROM ordered_mui
UNION ALL
SELECT title AS results FROM ordered_hrmi