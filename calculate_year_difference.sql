-- Use the pandemic schema
USE pandemic;

-- ============================================
-- Year Difference Calculation Query
-- ============================================
-- Purpose: Build calculated date columns from Year attribute
-- Output: Shows year as date, current date, and years elapsed
-- ============================================

SELECT
    Entity,
    Code,
    Year,
    -- Create date of January 1st for the year
    MAKEDATE(Year, 1) AS year_start_date,
    -- Get current date
    CURDATE() AS current_date,
    -- Calculate difference in years
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) AS years_difference
FROM infectious_cases
ORDER BY Year DESC
LIMIT 20;  -- Show sample of 20 most recent years

-- ============================================
-- Alternative approach using simpler arithmetic
-- ============================================
-- Uncomment below to use this version instead:

/*
SELECT
    Entity,
    Code,
    Year,
    CONCAT(Year, '-01-01') AS year_start_date,
    CURDATE() AS current_date,
    YEAR(CURDATE()) - Year AS years_difference
FROM infectious_cases
ORDER BY Year DESC
LIMIT 20;
*/
