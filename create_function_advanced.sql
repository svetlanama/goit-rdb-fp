-- Use the pandemic schema
USE pandemic;

-- ============================================
-- Create Advanced Period Calculator Function
-- ============================================
-- Purpose: Calculate average disease cases per time period
--          by dividing yearly cases by a custom divisor
-- Parameters:
--   - total_cases: Number of disease cases per year
--   - period_divisor: Time period divisor (12=month, 4=quarter, 2=half-year)
-- Returns: Average cases per period
-- ============================================

-- Change delimiter for function creation
DELIMITER $$

-- Drop function if it exists
DROP FUNCTION IF EXISTS calculate_cases_per_period$$

-- Create the function with NULL and division-by-zero handling
CREATE FUNCTION calculate_cases_per_period(
    total_cases DECIMAL(15,2),
    period_divisor INT
)
RETURNS DECIMAL(15,2)
DETERMINISTIC
NO SQL
COMMENT 'Calculates average disease cases per period (month/quarter/half-year)'
BEGIN
    -- Handle NULL values and division by zero
    IF total_cases IS NULL OR period_divisor IS NULL OR period_divisor = 0 THEN
        RETURN NULL;
    END IF;

    -- Return the average cases per period
    RETURN total_cases / period_divisor;
END$$

-- Reset delimiter
DELIMITER ;

-- ============================================
-- Test the function with known values
-- ============================================

SELECT 'Function Tests' AS test_section;

-- Test 1: Calculate monthly average from 12,000 yearly cases
SELECT calculate_cases_per_period(12000, 12) AS monthly_avg;
-- Expected: 1000.00

-- Test 2: Calculate quarterly average from 12,000 yearly cases
SELECT calculate_cases_per_period(12000, 4) AS quarterly_avg;
-- Expected: 3000.00

-- Test 3: Calculate half-yearly average from 12,000 yearly cases
SELECT calculate_cases_per_period(12000, 2) AS half_yearly_avg;
-- Expected: 6000.00

-- Test 4: Test NULL handling
SELECT calculate_cases_per_period(NULL, 12) AS null_test;
-- Expected: NULL

-- Test 5: Test division by zero protection
SELECT calculate_cases_per_period(12000, 0) AS division_by_zero_test;
-- Expected: NULL

-- ============================================
-- Usage Example 1: Malaria cases by period
-- ============================================

SELECT 'Example 1: Malaria Cases by Period' AS example;

SELECT
    Entity,
    Code,
    Year,
    Number_malaria AS yearly_malaria,
    calculate_cases_per_period(Number_malaria, 12) AS monthly_avg,
    calculate_cases_per_period(Number_malaria, 4) AS quarterly_avg,
    calculate_cases_per_period(Number_malaria, 2) AS half_yearly_avg
FROM infectious_cases
WHERE Number_malaria IS NOT NULL
ORDER BY Number_malaria DESC
LIMIT 15;

-- ============================================
-- Usage Example 2: Compare diseases monthly
-- ============================================

SELECT 'Example 2: Compare Multiple Diseases (Monthly Average)' AS example;

SELECT
    Entity,
    Year,
    calculate_cases_per_period(Number_malaria, 12) AS malaria_monthly,
    calculate_cases_per_period(Number_hiv, 12) AS hiv_monthly,
    calculate_cases_per_period(Number_tuberculosis, 12) AS tb_monthly,
    calculate_cases_per_period(Number_rabies, 12) AS rabies_monthly
FROM infectious_cases
WHERE Number_malaria IS NOT NULL
  AND Number_hiv IS NOT NULL
  AND Number_tuberculosis IS NOT NULL
ORDER BY Year DESC
LIMIT 10;

-- ============================================
-- Usage Example 3: Highest monthly rabies cases
-- ============================================

SELECT 'Example 3: Top 10 Countries by Monthly Rabies Cases' AS example;

SELECT
    Entity,
    Code,
    Year,
    Number_rabies AS yearly_rabies,
    calculate_cases_per_period(Number_rabies, 12) AS monthly_rabies,
    ROUND(calculate_cases_per_period(Number_rabies, 365), 2) AS daily_avg
FROM infectious_cases
WHERE Number_rabies IS NOT NULL
ORDER BY monthly_rabies DESC
LIMIT 10;

-- ============================================
-- Usage Example 4: Tuberculosis quarterly trends
-- ============================================

SELECT 'Example 4: Tuberculosis Quarterly Averages by Decade' AS example;

SELECT
    FLOOR(Year / 10) * 10 AS decade,
    COUNT(*) AS record_count,
    ROUND(AVG(Number_tuberculosis), 2) AS avg_yearly_tb,
    ROUND(AVG(calculate_cases_per_period(Number_tuberculosis, 4)), 2) AS avg_quarterly_tb,
    ROUND(MIN(calculate_cases_per_period(Number_tuberculosis, 4)), 2) AS min_quarterly_tb,
    ROUND(MAX(calculate_cases_per_period(Number_tuberculosis, 4)), 2) AS max_quarterly_tb
FROM infectious_cases
WHERE Number_tuberculosis IS NOT NULL
GROUP BY decade
ORDER BY decade DESC;

-- ============================================
-- Usage Example 5: HIV half-yearly analysis
-- ============================================

SELECT 'Example 5: HIV Cases - Half-Yearly Analysis' AS example;

SELECT
    Entity,
    Year,
    Number_hiv AS yearly_hiv,
    calculate_cases_per_period(Number_hiv, 2) AS half_yearly_hiv,
    calculate_cases_per_period(Number_hiv, 4) AS quarterly_hiv,
    calculate_cases_per_period(Number_hiv, 12) AS monthly_hiv
FROM infectious_cases
WHERE Number_hiv IS NOT NULL
  AND Year >= 2010
ORDER BY Number_hiv DESC
LIMIT 15;

-- ============================================
-- Usage Example 6: Custom divisor (weekly estimate)
-- ============================================

SELECT 'Example 6: Polio Cases - Weekly Estimate (Divisor=52)' AS example;

SELECT
    Entity,
    Year,
    polio_cases AS yearly_polio,
    calculate_cases_per_period(polio_cases, 52) AS weekly_estimate,
    calculate_cases_per_period(polio_cases, 365) AS daily_estimate
FROM infectious_cases
WHERE polio_cases IS NOT NULL
  AND polio_cases > 0
ORDER BY weekly_estimate DESC
LIMIT 10;
