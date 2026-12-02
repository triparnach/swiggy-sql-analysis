-- Swiggy Restaurant Analysis
-- SQLite queries preserved from the DB Browser SQL editor.
-- This file includes exploratory and superseded query versions.
-- The original DELETE and UPDATE statements are kept as comments so this file
-- can be reviewed without changing rows in the swiggy table.
-- Run queries individually and review the notes before adapting them.

-- Initial table preview
SELECT *
FROM swiggy
LIMIT 10;

-- Count records
SELECT COUNT(*) AS total_restaurants
FROM swiggy;

-- Preview restaurant names and locations
SELECT name, city
FROM swiggy
LIMIT 20;

-- Second record count from the editor
SELECT COUNT(*)
FROM swiggy;

-- Early null check used a restaurant_name field that is not in the CSV header.
-- Kept as a comment to preserve the attempted query without making the script fail.
-- SELECT
--   SUM(CASE WHEN restaurant_name IS NULL THEN 1 ELSE 0 END) AS null_names,
--   SUM(CASE WHEN rating IS NULL THEN 1 ELSE 0 END) AS null_ratings,
--   SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_cities
-- FROM swiggy;

-- Null checks using the CSV field name, name
SELECT
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS null_names,
    SUM(CASE WHEN rating IS NULL THEN 1 ELSE 0 END) AS null_ratings,
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_cities
FROM swiggy;

-- The original editor contained these data-changing statements.
-- They are commented out here to prevent accidental deletion or type changes.
-- DELETE FROM swiggy
-- WHERE rating = 'NEW' OR rating = '--';

-- UPDATE swiggy
-- SET rating = CAST(rating AS DECIMAL(2,1))
-- WHERE rating NOT IN ('NEW', '--');

-- 1. Restaurants per location label
SELECT city, COUNT(*) AS total_restaurants
FROM swiggy
GROUP BY city
ORDER BY total_restaurants DESC
LIMIT 10;

-- 2. Most common cuisine labels
SELECT cuisine, COUNT(*) AS count
FROM swiggy
GROUP BY cuisine
ORDER BY count DESC
LIMIT 10;

-- 3. Restaurant names ranked by branch count
SELECT name, COUNT(*) AS branches
FROM swiggy
GROUP BY name
ORDER BY branches DESC
LIMIT 10;

-- 4. Highest average ratings for locations with more than 50 records
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       COUNT(*) AS total_restaurants
FROM swiggy
WHERE rating NOT IN ('NEW', '--')
GROUP BY city
HAVING COUNT(*) > 50
ORDER BY avg_rating DESC
LIMIT 5;

-- 5. Average cost by location: first attempt, removing commas only
SELECT city,
       ROUND(AVG(CAST(REPLACE(cost, ',', '') AS INTEGER)), 0) AS avg_cost
FROM swiggy
WHERE cost IS NOT NULL
GROUP BY city
ORDER BY avg_cost DESC
LIMIT 10;

-- 5. Revised average cost by location: remove currency symbol, commas and spaces
SELECT city,
       ROUND(
           AVG(
               CAST(
                   REPLACE(
                       REPLACE(
                           REPLACE(cost, '₹', ''),
                           ',', ''
                       ),
                       ' ', ''
                   ) AS INTEGER
               )
           ), 0
       ) AS avg_cost
FROM swiggy
WHERE cost IS NOT NULL
GROUP BY city
ORDER BY avg_cost DESC
LIMIT 10;

-- 6. Cuisines ranked by average rating
SELECT cuisine,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       COUNT(*) AS restaurant_count
FROM swiggy
WHERE rating NOT IN ('NEW', '--')
GROUP BY cuisine
HAVING COUNT(*) > 100
ORDER BY avg_rating DESC
LIMIT 10;

-- 7. Early rating_count numeric-cast attempt.
-- Values such as '1K+ ratings' are text labels; this cast does not convert K to 1,000.
SELECT name, city, rating, rating_count, cost
FROM swiggy
WHERE CAST(rating AS FLOAT) >= 4.5
  AND CAST(REPLACE(rating_count, '+', '') AS INTEGER) >= 1000
ORDER BY rating DESC
LIMIT 20;

-- Explore rating_count labels among restaurants rated 4.5 or higher
SELECT rating_count, COUNT(*) AS total
FROM swiggy
WHERE CAST(rating AS FLOAT) >= 4.5
GROUP BY rating_count
ORDER BY total DESC
LIMIT 20;

-- 7. Filter using rating_count labels as categories
SELECT name, city, rating, rating_count, cost
FROM swiggy
WHERE CAST(rating AS FLOAT) >= 4.5
  AND rating_count IN ('1K+ ratings', '5K+ ratings')
ORDER BY CAST(rating AS FLOAT) DESC
LIMIT 20;

-- 8. Best-rated locations: early cost parsing attempt
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       ROUND(AVG(CAST(REPLACE(cost, ',', '') AS INTEGER)), 0) AS avg_cost
FROM swiggy
WHERE rating NOT IN ('NEW', '--')
GROUP BY city
HAVING COUNT(*) > 30
ORDER BY avg_rating DESC, avg_cost ASC
LIMIT 10;

-- 8. Best-rated locations with corrected cost parsing
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
       ROUND(AVG(CAST(REPLACE(REPLACE(REPLACE(cost, '₹', ''), ',', ''), ' ', '') AS INTEGER)), 0) AS avg_cost
FROM swiggy
WHERE rating NOT IN ('NEW', '--')
GROUP BY city
HAVING COUNT(*) > 30
ORDER BY avg_rating DESC, avg_cost ASC
LIMIT 10;

-- Cheapest average-cost locations, using non-null costs and groups with >30 rows
SELECT city,
       ROUND(
           AVG(
               CAST(
                   REPLACE(
                       REPLACE(
                           REPLACE(cost, '₹', ''),
                           ',', ''
                       ),
                       ' ', ''
                   ) AS INTEGER
               )
           ), 0
       ) AS avg_cost
FROM swiggy
WHERE cost IS NOT NULL
GROUP BY city
HAVING COUNT(*) > 30
ORDER BY avg_cost ASC
LIMIT 10;
