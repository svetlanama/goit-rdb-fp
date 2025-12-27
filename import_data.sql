-- Use the pandemic schema
USE pandemic;

-- Create the infectious_cases table
CREATE TABLE IF NOT EXISTS infectious_cases (
    Entity VARCHAR(255) NOT NULL,
    Code VARCHAR(10),
    Year INT NOT NULL,
    Number_yaws DECIMAL(15, 2),
    polio_cases INT,
    cases_guinea_worm INT,
    Number_rabies DECIMAL(15, 2),
    Number_malaria DECIMAL(15, 2),
    Number_hiv DECIMAL(15, 2),
    Number_tuberculosis DECIMAL(15, 2),
    Number_smallpox INT,
    Number_cholera_cases INT,
    PRIMARY KEY (Entity, Year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Load data from CSV file
LOAD DATA LOCAL INFILE '/Users/svitlanamoiseyenko/Repos/GOIT/goit-rdb-fp/infectious_cases.csv'
INTO TABLE infectious_cases
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Entity, @Code, Year, @Number_yaws, @polio_cases, @cases_guinea_worm,
 @Number_rabies, @Number_malaria, @Number_hiv, @Number_tuberculosis,
 @Number_smallpox, @Number_cholera_cases)
SET
    Code = NULLIF(@Code, ''),
    Number_yaws = NULLIF(@Number_yaws, ''),
    polio_cases = NULLIF(@polio_cases, ''),
    cases_guinea_worm = NULLIF(@cases_guinea_worm, ''),
    Number_rabies = NULLIF(@Number_rabies, ''),
    Number_malaria = NULLIF(@Number_malaria, ''),
    Number_hiv = NULLIF(@Number_hiv, ''),
    Number_tuberculosis = NULLIF(@Number_tuberculosis, ''),
    Number_smallpox = NULLIF(@Number_smallpox, ''),
    Number_cholera_cases = NULLIF(@Number_cholera_cases, '');

-- Verify the import
SELECT COUNT(*) AS total_rows FROM infectious_cases;
SELECT * FROM infectious_cases LIMIT 10;
