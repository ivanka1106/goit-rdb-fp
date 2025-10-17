-- 1

CREATE SCHEMA IF NOT EXISTS pandemic;

USE pandemic;

-- 2

CREATE TABLE IF NOT EXISTS countries AS
SELECT DISTINCT Code AS code, Entity AS name
FROM infectious_cases
WHERE Code IS NOT NULL AND Entity IS NOT NULL;


ALTER TABLE countries
  ADD COLUMN id INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST,
  MODIFY code CHAR(8) NOT NULL,
  MODIFY name VARCHAR(100) NOT NULL,
  ADD UNIQUE KEY uk_countries_code (code);

CREATE TABLE infectious_cases_norm AS
SELECT
  c.id AS country_id,
  ic.Year AS year,
  ic.Number_yaws,
  ic.polio_cases,
  ic.cases_guinea_worm,
  ic.Number_rabies,
  ic.Number_malaria,
  ic.Number_hiv,
  ic.Number_tuberculosis,
  ic.Number_smallpox,
  ic.Number_cholera_cases
FROM infectious_cases ic
JOIN countries c ON c.code = ic.Code;

ALTER TABLE infectious_cases_norm
  MODIFY year INT NOT NULL,
  ADD PRIMARY KEY (country_id, year),
  ADD CONSTRAINT fk_cases_country
    FOREIGN KEY (country_id) REFERENCES countries(id);
 
 
 -- 3
SELECT
  c.name,
  c.code,
  AVG(CAST(NULLIF(n.Number_rabies,'') AS DECIMAL(18,6))) AS avg_r,
  MIN(CAST(NULLIF(n.Number_rabies,'') AS DECIMAL(18,6))) AS min_r,
  MAX(CAST(NULLIF(n.Number_rabies,'') AS DECIMAL(18,6))) AS max_r,
  SUM(CAST(NULLIF(n.Number_rabies,'') AS DECIMAL(18,6))) AS sum_r
FROM infectious_cases_norm n
JOIN countries c ON c.id = n.country_id
WHERE NULLIF(n.Number_rabies,'') IS NOT NULL
GROUP BY c.name, c.code
ORDER BY avg_r DESC
LIMIT 10;

-- 4

SELECT
  year,
  MAKEDATE(year,1) AS jan_1_of_year,
  CURDATE()        AS today,
  TIMESTAMPDIFF(YEAR, MAKEDATE(year,1), CURDATE()) AS diff_years
FROM infectious_cases_norm
LIMIT 10;

DROP FUNCTION IF EXISTS years_since_year;
DELIMITER //
CREATE FUNCTION years_since_year(p_year INT)
RETURNS INT
DETERMINISTIC NO SQL
BEGIN
  IF p_year IS NULL OR p_year < 1 THEN RETURN NULL; END IF;
  RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(p_year,1), CURDATE());
END//
DELIMITER ;

SELECT year, years_since_year(year) AS diff_years
FROM infectious_cases_norm
LIMIT 10;

