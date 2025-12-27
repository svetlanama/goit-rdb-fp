-- Use the pandemic schema
USE pandemic;

-- ============================================
-- Create Custom Year Difference Function
-- ============================================
-- Purpose: Create a user-defined function that calculates
--          the difference in years between a given year
--          and the current date
-- ============================================

-- Change delimiter to allow semicolons in function body
DELIMITER $$

-- Drop function if it already exists (for idempotency)
DROP FUNCTION IF EXISTS calculate_year_difference$$

-- Create the function
CREATE FUNCTION calculate_year_difference(input_year INT)
RETURNS INT
DETERMINISTIC
NO SQL
COMMENT 'Calculates years between input year and current date'
BEGIN
    -- Convert input year to January 1st date and calculate difference
    RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE());
END$$

-- Reset delimiter back to semicolon
DELIMITER ;

-- ============================================
-- Test the function
-- ============================================

-- Test 1: Direct function call with specific year
SELECT calculate_year_difference(1996) AS years_from_1996;

-- Test 2: Direct function call with current year
SELECT calculate_year_difference(YEAR(CURDATE())) AS years_from_current;

-- Test 3: Direct function call with various years
SELECT
    1980 AS year,
    calculate_year_difference(1980) AS years_ago
UNION ALL
SELECT 1990, calculate_year_difference(1990)
UNION ALL
SELECT 2000, calculate_year_difference(2000)
UNION ALL
SELECT 2010, calculate_year_difference(2010)
UNION ALL
SELECT 2020, calculate_year_difference(2020);

-- ============================================
-- Use function with infectious_cases table
-- ============================================

-- Query 1: Show years and calculated difference
SELECT
    Entity,
    Code,
    Year,
    calculate_year_difference(Year) AS years_since
FROM infectious_cases
ORDER BY Year DESC
LIMIT 20;

-- Query 2: Filter records older than 30 years
SELECT
    Entity,
    Year,
    calculate_year_difference(Year) AS years_ago
FROM infectious_cases
WHERE calculate_year_difference(Year) > 30
ORDER BY calculate_year_difference(Year) DESC
LIMIT 10;

-- Query 3: Group by decade and show average years since
SELECT
    FLOOR(Year / 10) * 10 AS decade,
    COUNT(*) AS record_count,
    AVG(calculate_year_difference(Year)) AS avg_years_ago,
    MIN(calculate_year_difference(Year)) AS min_years_ago,
    MAX(calculate_year_difference(Year)) AS max_years_ago
FROM infectious_cases
GROUP BY decade
ORDER BY decade DESC;
