use Insurancedb
select *  from [dbo].[InsuranceData]
-------------------------------------Query 1: Total Premium Revenue
SELECT SUM(PremiumAmount) AS Total_Premium_Revenue
FROM InsuranceData;
-------------------------------------Query 2: Total Claim Amount
SELECT SUM(ClaimAmount) AS Total_Claim_Amount
FROM InsuranceData;
------------------------------------Query 3: Premium Revenue by Policy Type
SELECT PolicyType,
       SUM(PremiumAmount) AS Total_Premium
FROM InsuranceData
GROUP BY PolicyType
ORDER BY Total_Premium DESC;
-------------------------------------Query 4: Claim Amount by Policy Type
SELECT PolicyType,
       SUM(ClaimAmount) AS Total_Claims
FROM InsuranceData
GROUP BY PolicyType
ORDER BY Total_Claims DESC;
---------------------------------------Query 5: Claim Status Distribution
SELECT ClaimStatus,
       COUNT(*) AS Total_Count
FROM InsuranceData
GROUP BY ClaimStatus;
---------------------------------------Query 6: Average Premium by Policy Type
SELECT PolicyType,
       AVG(PremiumAmount) AS Avg_Premiums
FROM InsuranceData
GROUP BY PolicyType;
---------------------------------------Query 7: Rank claims within each PolicyType by ClaimAmount (Window Function)
-- Shows each individual claim alongside its rank within its own PolicyType,
-- without collapsing rows like GROUP BY would.
SELECT PolicyType,
       PolicyNumber,
       ClaimAmount,
       RANK() OVER (PARTITION BY PolicyType ORDER BY ClaimAmount DESC) AS Claim_Rank_In_PolicyType
FROM InsuranceData
ORDER BY PolicyType, Claim_Rank_In_PolicyType;
---------------------------------------Query 8: Claim Settlement Rate by PolicyType (CTE)
-- Step 1 (CTE): pre-aggregate total and settled claim counts per PolicyType
-- Step 2: use the CTE to calculate settlement rate %
WITH ClaimSummary AS (
    SELECT PolicyType,
           COUNT(*) AS Total_Claims,
           SUM(CASE WHEN ClaimStatus = 'Settled' THEN 1 ELSE 0 END) AS Settled_Claims
    FROM InsuranceData
    GROUP BY PolicyType
)
SELECT PolicyType,
       Total_Claims,
       Settled_Claims,
       ROUND(Settled_Claims * 100.0 / Total_Claims, 2) AS Settlement_Rate_Pct
FROM ClaimSummary
ORDER BY Settlement_Rate_Pct DESC;
---------------------------------------Query 9: Running Total of Premium Revenue by Month (Window Function)
-- Cumulative premium collected over time, ordered by policy start month.
-- This cannot be done with a simple GROUP BY since it depends on row order.
-- Note: group/order by an actual DATE (month start), not a formatted string,
-- to avoid SQL Server's window-frame size limit on large VARCHAR sort keys.
SELECT
    DATEFROMPARTS(YEAR(PolicyStartDate), MONTH(PolicyStartDate), 1) AS Policy_Month,
    SUM(PremiumAmount) AS Monthly_Premium,
    SUM(SUM(PremiumAmount)) OVER (ORDER BY DATEFROMPARTS(YEAR(PolicyStartDate), MONTH(PolicyStartDate), 1)) AS Running_Total_Premium
FROM InsuranceData
GROUP BY DATEFROMPARTS(YEAR(PolicyStartDate), MONTH(PolicyStartDate), 1)
ORDER BY Policy_Month;
---------------------------------------Query 10: Highest Claim per Customer (CTE + ROW_NUMBER)
-- Classic "top N per group" pattern: find each customer's single largest claim.
WITH RankedClaims AS (
    SELECT CustomerID,
           PolicyType,
           ClaimAmount,
           ClaimStatus,
           ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY ClaimAmount DESC) AS rn
    FROM InsuranceData
)
SELECT CustomerID,
       PolicyType,
       ClaimAmount,
       ClaimStatus
FROM RankedClaims
WHERE rn = 1
ORDER BY ClaimAmount DESC;