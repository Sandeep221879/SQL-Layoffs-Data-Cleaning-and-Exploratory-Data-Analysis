# SQL-Layoffs-Data-Cleaning-and-Exploratory-Data-Analysis# SQL Layoffs Data Cleaning and Exploratory Data Analysis

## 1. Project Overview

This project focuses on cleaning and analysing a global layoffs dataset using MySQL.

The objective is to identify data-quality issues, standardise inconsistent values, handle missing information, and perform Exploratory Data Analysis (EDA) to understand workforce layoff trends.

## 2. Dataset

The dataset contains company layoff information, including:

- Company
- Location
- Industry
- Total Laid Off
- Percentage Laid Off
- Date
- Stage
- Country
- Funds Raised (Millions)

**Original records:** 2,361  
**Cleaned records:** 1,995

## 3. Tools Used

- MySQL
- MySQL Workbench
- SQL

## 4. Data Cleaning Process

The following steps were performed:

1. Created staging tables to preserve the original dataset.
2. Identified and removed duplicate records using `ROW_NUMBER()`.
3. Standardised company names using `TRIM()`.
4. Standardised inconsistent industry and country values.
5. Converted date values from text to DATE format using `STR_TO_DATE()`.
6. Identified and handled missing values using NULL checks and self-joins.
7. Populated missing industry values using matching company records where reliable information was available.
8. Removed records where both `total_laid_off` and `percentage_laid_off` were NULL.
9. Removed the temporary row-number column.

### Handling Missing Values

Some NULL values were retained because reliable information was unavailable to populate them.

Records with missing values in both `total_laid_off` and `percentage_laid_off` were removed because they did not provide usable layoff information.

## 5. Exploratory Data Analysis

The following analyses were performed:

- Total layoffs by year and country.
- Monthly layoffs and rolling totals.
- Country-wise monthly layoff analysis.
- Top five companies with the highest layoffs in each year using `DENSE_RANK()`.

## 6. SQL Concepts Used

- SELECT, WHERE, GROUP BY, ORDER BY
- Aggregate functions
- Window functions
- ROW_NUMBER()
- DENSE_RANK()
- Common Table Expressions (CTEs)
- JOINs and self-joins
- UPDATE and DELETE
- CASE statements
- String functions
- Date functions
- NULL handling

## 7. Project Files

| File | Description |
|---|---|
| layoffs.csv | Original dataset |
| LAYOFF_CLEANED.csv | Cleaned dataset |
| layoffs_data_cleaning_eda.sql | SQL queries used for cleaning and analysis |
| README.md | Project documentation |

## 8. Conclusion

This project provided practical experience in SQL-based data cleaning and exploratory data analysis.

It demonstrates how SQL can be used to identify data-quality issues, transform raw datasets, and analyse business trends.


