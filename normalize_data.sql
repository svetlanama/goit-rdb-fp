-- Use the pandemic schema
USE pandemic;

-- ============================================
-- Step 1: Create normalized entities table
-- ============================================
CREATE TABLE IF NOT EXISTS entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_name VARCHAR(255) UNIQUE NOT NULL,
    code VARCHAR(10),
    INDEX idx_entity_name (entity_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Step 2: Create normalized disease_cases table
-- ============================================
CREATE TABLE IF NOT EXISTS disease_cases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    year INT NOT NULL,
    disease_type VARCHAR(50) NOT NULL,
    cases DECIMAL(15, 2),
    UNIQUE KEY unique_case (entity_id, year, disease_type),
    FOREIGN KEY (entity_id) REFERENCES entities(id) ON DELETE CASCADE,
    INDEX idx_entity_year (entity_id, year),
    INDEX idx_disease_type (disease_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Step 3: Populate entities table
-- ============================================
INSERT INTO entities (entity_name, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases
ORDER BY Entity;

-- ============================================
-- Step 4: Populate disease_cases table
-- Convert wide format to long format using UNION ALL
-- ============================================
INSERT INTO disease_cases (entity_id, year, disease_type, cases)
SELECT e.id, ic.Year, 'yaws', ic.Number_yaws
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_yaws IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'polio', ic.polio_cases
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.polio_cases IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'guinea_worm', ic.cases_guinea_worm
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.cases_guinea_worm IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'rabies', ic.Number_rabies
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_rabies IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'malaria', ic.Number_malaria
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_malaria IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'hiv', ic.Number_hiv
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_hiv IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'tuberculosis', ic.Number_tuberculosis
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_tuberculosis IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'smallpox', ic.Number_smallpox
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_smallpox IS NOT NULL

UNION ALL

SELECT e.id, ic.Year, 'cholera', ic.Number_cholera_cases
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
WHERE ic.Number_cholera_cases IS NOT NULL;

-- ============================================
-- Step 5: Verification Queries
-- ============================================

-- Count records in original table (for mentor verification)
SELECT COUNT(*) AS original_table_count FROM infectious_cases;

-- Count unique entities
SELECT COUNT(*) AS entities_count FROM entities;

-- Count disease case records (should be much more than original due to unpivoting)
SELECT COUNT(*) AS disease_cases_count FROM disease_cases;

-- Show sample data from normalized tables
SELECT * FROM entities LIMIT 10;
SELECT * FROM disease_cases LIMIT 20;

-- Verify data integrity: show counts by disease type
SELECT disease_type, COUNT(*) AS count,
       MIN(cases) AS min_cases,
       MAX(cases) AS max_cases,
       AVG(cases) AS avg_cases
FROM disease_cases
GROUP BY disease_type
ORDER BY disease_type;
