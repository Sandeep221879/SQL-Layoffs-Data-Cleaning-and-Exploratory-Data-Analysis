####        SQL FINAL PROJECT 
CREATE database SQL_PROJECT;
USE SQL_PROJECT;
SHOW TABLES;
SELECT * FROM LAYOFFS ;
SELECT distinct *  FROM LAYOFFS;

                                                       ## COPY OF ORIGINAL TABLE
CREATE TABLE LAYOFFS_STAGING
LIKE LAYOFFS;

INSERT INTO LAYOFFS_STAGING
SELECT * FROM LAYOFFS;


SELECT * FROM LAYOFFS_STAGING;


												#1    REMOVING DUPLICATES:

SELECT *,
ROW_NUMBER() OVER(partition by COMPANY,LOCATION,INDUSTRY,TOTAL_LAID_OFF,PERCENTAGE_LAID_OFF,`DATE`,STAGE,COUNTRY,FUNDS_RAISED_MILLIONS) ROW_NUMS
FROM LAYOFFS_STAGING;


WITH CTE_S1 AS
(
SELECT *,
ROW_NUMBER() OVER(partition by COMPANY,LOCATION,INDUSTRY,TOTAL_LAID_OFF,PERCENTAGE_LAID_OFF,`DATE`,STAGE,COUNTRY,FUNDS_RAISED_MILLIONS) ROW_NUMS
FROM LAYOFFS_STAGING
)
SELECT * FROM CTE_S1
WHERE ROW_NUMS>1;


CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `ROW_NUMS` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


SELECT * FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (PARTITION BY COMPANY,LOCATION,INDUSTRY,TOTAL_LAID_OFF,PERCENTAGE_LAID_OFF,`DATE`,STAGE,COUNTRY,FUNDS_RAISED_MILLIONS) ROW_NUMS
FROM LAYOFFS_STAGING;
 
 DELETE FROM layoffs_staging2 WHERE ROW_NUMS>1;
 
 
                                     ----------------------------- 2.STANDARDIZING
 
 SELECT COMPANY FROM layoffs_staging2;
 
 UPDATE layoffs_staging2
 SET COMPANY=TRIM(COMPANY);
 
												-------------------------CHECKING DUPLICATES
SELECT * FROM layoffs_staging2
WHERE COMPANY LIKE 'CLEAR%';


SELECT distinct INDUSTRY FROM layoffs_staging2
ORDER BY 1;

SELECT * FROM layoffs_staging2 WHERE INDUSTRY LIKE 'CRYPTO%';

SELECT INDUSTRY, COUNT(*)
FROM layoffs_staging2
WHERE INDUSTRY LIKE '%crypto%'
GROUP BY INDUSTRY;	

UPDATE layoffs_staging2
SET INDUSTRY ='CRYPTO'
WHERE INDUSTRY LIKE 'CRYPTO%';


SELECT DISTINCT(COUNTRY) FROM layoffs_staging2;


SELECT * FROM layoffs_staging2 WHERE COUNTRY LIKE 'UNITED STATES%';
																								# advance option to remove error use trailing
									select distinct country,trim(trailing '.' from country)
											from layoffs_staging2
													order by 1;                                              

UPDATE layoffs_staging2 
SET COUNTRY='UNITED STATES'     # OR       trim(trailing '.' from country)
WHERE COUNTRY LIKE 'UNITED STATES%';

SELECT distinct(location),count(*) FROM layoffs_staging2
group by location
order by 1;


select DATE from layoffs_staging2;

select date,str_to_date(`date`,'%m/%d/%Y')
from layoffs_staging2;


update layoffs_staging2
set `date`=str_to_date(`date`,'%m/%d/%Y');

alter table layoffs_staging2 modify column `date` date;



-------------------------------------------  3.HANDLING NULL AND EMPTY VALUES

SELECT * FROM layoffs_staging2  WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

SELECT * FROM layoffs_staging2
WHERE industry IS NULL
OR INDUSTRY=''; 

SELECT * FROM layoffs_staging2 WHERE COMPANY ='AIRBNB';

SELECT * FROM layoffs_staging2 L1
JOIN layoffs_staging2 L2
ON L1.company=L2.company
AND L1.LOCATION=L2.LOCATION
WHERE L1.INDUSTRY IS NULL OR L1.industry=''
AND L2.industry IS NOT NULL;


SELECT L1.industry,L2.industry FROM layoffs_staging2 L1
JOIN layoffs_staging2 L2
ON L1.company=L2.company
AND L1.LOCATION=L2.location
WHERE L1.INDUSTRY IS NULL 
AND L2.industry IS NOT NULL;

UPDATE layoffs_staging2 
SET INDUSTRY =null
WHERE INDUSTRY='';

SELECT COMPANY,industry FROM layoffs_staging2 WHERE INDUSTRY IS NULL;


UPDATE layoffs_staging2 L1
JOIN
layoffs_staging2 L2 ON
L1.COMPANY=L2.COMPANY AND 
L1.LOCATION=L2.LOCATION
SET L1.INDUSTRY=L2.INDUSTRY
WHERE L1.INDUSTRY IS NULL AND L2.INDUSTRY IS NOT NULL;


SELECT * FROM layoffs_staging2 WHERE company='AIRBNB';

SELECT * FROM layoffs_staging2 WHERE company LIKE 'BALLY%';

---------------------------------------------------------------------------------------------------------------------------------------------------------
                                              # 4 DELETING ADDITIONAL COLUMNS 

SELECT * FROM layoffs_staging2;

SELECT * FROM layoffs_staging2 WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;


DELETE FROM layoffs_staging2 
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL; 


					ALTER TABLE layoffs_staging2
									DROP COLUMN ROW_NUMS;
                                    
                                    
                                    
                                    
                                    
								
-------------------------------------------------------------------- ## EXPLORATORY DATA ANALYSIS    
                  
USE SQL_PROJECT;                  
SELECT * FROM layoffs_staging2;

SELECT YEAR(DATE) YEARS ,COUNTRY,SUM(total_laid_off) TOTAL_LAYOFFS FROM layoffs_staging2
GROUP BY YEARS,COUNTRY
ORDER BY 3 DESC;



WITH CTE_S AS
(
SELECT substring(`DATE`,1,7) MONTHS,SUM(total_laid_off) TOTAL_LAYOFFS
FROM layoffs_staging2
WHERE substring(`DATE`,1,7) IS NOT NULL
GROUP BY MONTHS
)
SELECT MONTHS,TOTAL_LAYOFFS,SUM(TOTAL_LAYOFFS) OVER(ORDER by MONTHS) ROLLING_TOTAL FROM CTE_S;



SELECT YEAR(`DATE`) YEARS,MONTH(`DATE`) MONTHS,COUNTRY,SUM(total_laid_off) TOTAL_LAYOFFS FROM layoffs_staging2
GROUP BY COUNTRY,YEARS,MONTHS
ORDER BY TOTAL_LAYOFFS DESC;


WITH COMPANY_RANKING AS 
(
SELECT company,YEAR(`DATE`) YEARS,SUM(total_laid_off) TOTAL_LAYOFFS
FROM layoffs_staging2
GROUP BY COMPANY,YEARS
),
COMPANY_RANKING2 AS
(
SELECT *,
dense_rank() OVER(partition by YEARS ORDER BY TOTAL_LAYOFFS DESC) RANKING
FROM COMPANY_RANKING
WHERE YEARS IS NOT NULL
)
SELECT * FROM COMPANY_RANKING2
WHERE RANKING <=5;


SELECT * FROM layoffs_staging2;

SELECT DATE,company FROM layoffs_staging2 WHERE DATE IS NULL;


SELECT COUNT(*)
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;



SELECT
    COUNT(*) AS TOTAL_ROWS,
    SUM(total_laid_off IS NULL) AS NULL_LAYOFFS,
    SUM(total_laid_off = 0) AS ZERO_LAYOFFS,
    SUM(funds_raised_millions IS NULL) AS NULL_FUNDS,
    SUM(funds_raised_millions = 0) AS ZERO_FUNDS
FROM layoffs
UNION ALL
SELECT
    COUNT(*) AS TOTAL_ROWS,
    SUM(total_laid_off IS NULL) AS NULL_LAYOFFS,
    SUM(total_laid_off = 0) AS ZERO_LAYOFFS,
    SUM(funds_raised_millions IS NULL) AS NULL_FUNDS,
    SUM(funds_raised_millions = 0) AS ZERO_FUNDS
FROM layoffs_staging2;



