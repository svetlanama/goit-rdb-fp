-- Use the pandemic schema
USE pandemic;

-- ============================================
-- Rabies Data Analysis Query
-- ============================================
-- Purpose: Calculate aggregate statistics (AVG, MIN, MAX, SUM) for Number_rabies
--          grouped by Entity and Code combination
-- Output: Top 10 entities with highest average rabies cases
-- ============================================

SELECT
    Entity,
    Code,
    AVG(Number_rabies) AS avg_rabies,
    MIN(Number_rabies) AS min_rabies,
    MAX(Number_rabies) AS max_rabies,
    SUM(Number_rabies) AS sum_rabies
FROM infectious_cases
WHERE Number_rabies IS NOT NULL  -- Filter out NULL values
GROUP BY Entity, Code           -- Group by unique entity-code combinations
ORDER BY avg_rabies DESC        -- Sort by average in descending order
LIMIT 10;                       -- Show top 10 results
