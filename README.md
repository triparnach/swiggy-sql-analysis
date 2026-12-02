# Swiggy Restaurant Analysis with SQL

An exploratory SQL analysis of **148,541 restaurant records** in a SQLite table named `swiggy`. The project compares restaurant counts, cuisine labels, chain presence, ratings, and listed costs across the location labels recorded in the dataset.

## Project overview

The goal was to turn restaurant-level records into practical comparisons: where listings are concentrated, which cuisine label appears most often, which chain has the most branches, and how ratings and listed costs vary by location.

## Dataset and schema

The analysis used the `swiggy` table in SQLite. The accompanying CSV header lists these columns; the data types were not documented.

| Column | Use in the analysis |
| --- | --- |
| `id` | Record identifier; not used in the reported comparisons. |
| `name` | Restaurant name; grouped to compare branch counts. |
| `city` | Location label used for grouping. Some values identify localities within a larger city. |
| `rating` | Converted to a numeric value for average-rating comparisons, after excluding `NEW` and `--`. |
| `rating_count` | Displayed rating-count label, including strings such as `1K+ ratings`. |
| `cost` | Listed cost; cleaned and converted to an integer for average-cost comparisons. |
| `cuisine` | Cuisine label counted and compared by average rating. |
| `lic_no`, `link`, `address`, `menu` | Additional columns present in the CSV; not used in the reported findings. |

The SQL file preserves the query editor's iterations. An early null-check refers to `restaurant_name`, while the CSV header uses `name`; that early attempt is commented out.

## Tools

- SQLite
- DB Browser for SQLite
- SQL

## Project files

- [`swiggy_sql_analysis.sql`](swiggy_sql_analysis.sql) — query history, including exploratory versions; data-changing statements are commented out.
- [`findings.md`](findings.md) — five key insights in bullet points.

## Analysis questions

The project covered these eight questions:

1. Which location labels have the most restaurant listings?
2. Which cuisine label appears most often?
3. Which restaurant chain has the most branches?
4. Which location has the highest average rating, subject to a restaurant-count threshold?
5. How does average listed cost vary across locations?
6. Which cuisines have the highest average ratings?
7. Which highly rated restaurants are shown with `1K+ ratings`?
8. Which locations rank highest by average rating, with average cost as a tie-breaker?

## Key findings

| Question | Observed result |
| --- | --- |
| Most restaurant listings | Bikaner — **850** |
| Most common cuisine label | North Indian, Chinese — **2,911 listings** |
| Chain with the most branches | Domino's Pizza — **409 branches** |
| Highest-rated location with 50+ restaurants | Mylapore, Chennai — **4.23 average rating** across **94 restaurants** |
| Highest average listed cost | Khan Market, Delhi — **₹624** |
| Lowest average listed cost | Bathinda — **₹172** |

The pricing values are averages of non-null costs. Location names above are shown as they appeared in the results; in particular, some entries are locality labels rather than city-wide aggregates.

The rating-and-cost ranking also put Mylapore, Chennai first (**4.23** average rating, **₹313** average cost), followed by Adyar, Chennai (**4.22**, **₹350**) and Frazer Town, Bangalore (**4.22**, **₹360**). This query orders by rating first and cost second; it does not calculate a separate value-for-money score.

## Methodology and data cleaning

- Grouped restaurant records by the `city` location label for location comparisons.
- Excluded `NEW` and `--` rating values before converting ratings to floating-point numbers for the visible rating-and-cost query.
- Removed the rupee symbol (`₹`), commas, and spaces from `cost`, then cast the cleaned text to an integer before averaging and rounding the result.
- Excluded null costs in the cheapest-location query and required more than 30 rows in each location group. In the rating-and-cost query, the group filter was also `HAVING COUNT(*) > 30`.
- Used a categorical filter for rating-count labels such as `1K+ ratings`; a numeric cast attempt is retained in the SQL history but does not normalize `K` into a numeric multiplier.

## SQL highlights

### Average rating and cost by location

```sql
SELECT city,
       ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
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
WHERE rating NOT IN ('NEW', '--')
GROUP BY city
HAVING COUNT(*) > 30
ORDER BY avg_rating DESC, avg_cost ASC
LIMIT 10;
```

### Lowest average cost by location

```sql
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
```

## Limitations

- **Location labels:** The `city` field includes locality-level labels such as Mylapore, Chennai and Khan Market, Delhi. Results should be read as comparisons of recorded labels, not necessarily whole-city totals.
- **Rating counts:** Values such as `1K+ ratings` are text labels, not exact numeric counts. Without normalizing them, numeric sorting, thresholds, or rating-count-weighted averages are not reliable.
- **Cost parsing:** The shown cleanup removes `₹`, commas, and spaces before casting to integer. It assumes the remaining value is numeric; other text formats are not handled in the query. Casting to an integer can also discard fractional precision.
- **Rating parsing:** The visible query filters `NEW` and `--`; it does not show handling for any other nonnumeric rating values.
- **Thresholds and coverage:** The visible location queries use `HAVING COUNT(*) > 30`. The reported highest-rated result has 94 restaurants and therefore meets the requested 50+ criterion, but query text for every finding was not retained.
- **Ranking meaning:** The rating-and-cost query sorts by average rating and then average cost. It is not a statistically weighted rating or a standalone value-for-money metric.

## Resume bullet

> Analysed 148,541 Swiggy restaurant records using SQL, identifying city-wise restaurant distribution, cuisine popularity, chain performance, customer ratings, and pricing trends across India.
