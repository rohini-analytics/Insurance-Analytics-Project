CREATE DATABASE insurance_analytics_project;
USE insurance_analytics_project;
RENAME TABLE policy_data TO Customer_Information;
 RENAME TABLE policy_details TO Policy_Details;
 RENAME TABLE  claims TO Claims;
 RENAME TABLE payment_history TO Payment_History;
RENAME TABLE  `additional information` TO Additional_Information;

#KPI 2
SELECT COUNT(DISTINCT `Customer ID`) AS TOTAL_CUSTOMERS
FROM Customer_information;

#KPI 3
SELECT count(`ï»¿Policy ID`) AS TOTAL_POLICIES 
FROM policy_details;

#KPI 4
SELECT SUM(`Claim Amount`) AS TOTAL_CLAIM_AMOUNT
FROM Claims;

#KPI 5
SELECT ROUND(AVG(`Coverage Amount`),2) AS AVG_COVERAGE_AMT
 FROM policy_details;
 
 #KPI 6
 SELECT ROUND(AVG(`Premium Amount`), 2) AS AVG_PREMIUM_AMT
FROM policy_details;

#KPI 7
SELECT ROUND(COUNT( CASE WHEN status ='Active' THEN 1
		END)*100.0/ COUNT(*),2) AS ACTIVE_PERCENTAGE
		FROM policy_details;
        
 #KPI 8
 SELECT status,
       COUNT(*) AS POLICY_COUNT
       FROM policy_details
       GROUP BY status;
       
#KPI 9
SELECT status,
       COUNT(*) AS POLICY_COUNT
       FROM policy_details
       GROUP BY status
       ORDER BY POLICY_COUNT DESC
       Limit 1;
       
 #KPI 10
 SELECT CONCAT(COUNT(CASE WHEN status ='Active' THEN 1 END),
       ' : ',
       COUNT(CASE WHEN status IN ('Lapsed','Terminated') THEN 1 END))
       AS ACTIVE_INACTIVE_RATIO
       FROM policy_details;
       
#KPI 11
SELECT 
    CASE
        WHEN C.Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN C.Age BETWEEN 31 AND 40 THEN '31-40'
        WHEN C.Age BETWEEN 41 AND 50 THEN '41-50'
        WHEN C.Age BETWEEN 51 AND 60 THEN '51-60'
        ELSE '60+'
    END AS AGE_GROUP,

    COUNT(*) AS POLICY_COUNT

FROM Customer_information C

JOIN Policy_Details P
    ON C.`Customer ID` = P.`Customer ID`

GROUP BY AGE_GROUP
ORDER BY POLICY_COUNT DESC
LIMIT 1;

# KPI 12
SELECT 
    CASE
        WHEN C.Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN C.Age BETWEEN 31 AND 40 THEN '31-40'
        WHEN C.Age BETWEEN 41 AND 50 THEN '41-50'
        WHEN C.Age BETWEEN 51 AND 60 THEN '51-60'
        ELSE '60+'
    END AS AGE_GROUP,

    COUNT(*) AS POLICY_COUNT

FROM Customer_information C

JOIN Policy_Details P
    ON C.`Customer ID` = P.`Customer ID`

GROUP BY AGE_GROUP
ORDER BY POLICY_COUNT DESC
LIMIT 3;

#KPI 13
SELECT
    C.Gender,
    COUNT(*) AS GENDER_PARTICIPATION
FROM Customer_information C
JOIN Policy_Details P
    ON C.`Customer ID` = P.`Customer ID`
GROUP BY C.Gender
ORDER BY GENDER_PARTICIPATION DESC
LIMIT 1;

#KPI 14
SELECT
    ABS(
        SUM(CASE WHEN C.GENDER = 'Male' THEN 1 ELSE 0 END)
        -
        SUM(CASE WHEN C.GENDER = 'Female' THEN 1 ELSE 0 END)
    ) AS MALE_FEMALE_DIFFERENCE
FROM Customer_information C
JOIN Policy_Details P
    ON C.`Customer ID` = P.`Customer ID`;
    
# KPI 15
SELECT
    `Policy Type`,
    COUNT(*) AS POLICY_COUNT
FROM Policy_Details
GROUP BY `Policy Type`
ORDER BY POLICY_COUNT DESC
LIMIT 1;

# KPI 16
SELECT `Policy Type`,
    COUNT(*) AS POLICY_COUNT
FROM Policy_Details
GROUP BY `Policy Type`
ORDER BY POLICY_COUNT ASC
LIMIT 1;

# KPI 17
SELECT
    COUNT(CASE WHEN `Policy Type` = 'Auto' THEN 1 END) AS Auto_Policies,
    COUNT(CASE WHEN `Policy Type` = 'Health' THEN 1 END) AS Health_Policies
FROM policy_details;

# KPI 18
SELECT COUNT(*) AS Total_Policies
FROM policy_details;

#KPI 19
WITH YEARLY_PREMIUM AS (
    SELECT
        YEAR(`Policy Start Date`) AS POLICY_YEAR,
        AVG(`Premium Amount`) AS AVG_PREMIUM
    FROM Policy_Details
    GROUP BY YEAR(`Policy Start Date`)
),
PremiumGrowth AS (SELECT
        POLICY_YEAR,
        AVG_PREMIUM,
        LAG(AVG_PREMIUM) OVER (
            ORDER BY POLICY_YEAR
        ) AS PY_PREMIUM
    FROM YEARLY_PREMIUM
)
SELECT
    ROUND(AVG((AVG_PREMIUM - PY_PREMIUM) / PY_PREMIUM) * 100,2) AS AVG_PRE_GROWTHRATE
FROM PremiumGrowth
WHERE PY_PREMIUM IS NOT NULL;

# KPI 20
WITH YEARLY_PREMIUM AS (
    SELECT
        YEAR(`Policy Start Date`) AS POLICY_YEAR,
        AVG(`Premium Amount`) AS AVG_PREMIUM
    FROM Policy_Details
    GROUP BY YEAR(`Policy Start Date`)
),
PremiumGrowth AS (
    SELECT
        POLICY_YEAR,
        AVG_PREMIUM,
        LAG(AVG_PREMIUM) OVER (
            ORDER BY POLICY_YEAR
        ) AS PY_PREMIUM
    FROM YEARLY_PREMIUM
)
SELECT
    POLICY_YEAR,
    ROUND(
        ((AVG_PREMIUM - PY_PREMIUM) / PY_PREMIUM) * 100,
        2
    ) AS GROWTH_RATE
FROM PremiumGrowth
WHERE PY_PREMIUM IS NOT NULL
ORDER BY POLICY_YEAR;

#KPI 21
SELECT 
    ROUND(MAX(Growth_Rate) - MIN(Growth_Rate), 2)
    AS DIFFERENCE_HIGH_LOW_GROWTH
FROM ( SELECT
        Year,
        ROUND((Total_Premium - Previous_Premium) / Previous_Premium * 100,2) AS Growth_Rate
    FROM (
        SELECT YEAR(`Policy Start Date`) AS Year,
            SUM(`Premium Amount`) AS Total_Premium,
            LAG(SUM(`Premium Amount`))
            OVER (ORDER BY YEAR(`Policy Start Date`)) AS Previous_Premium
        FROM Policy_Details
        GROUP BY YEAR(`Policy Start Date`)
    ) AS yearly_premium
    WHERE Previous_Premium IS NOT NULL
) AS growth_data;

#KPI 22
SELECT YEAR(`Policy End Date`) AS End_Year,
    COUNT(*) AS Policy_Count
FROM policy_details
WHERE YEAR(`Policy End Date`) BETWEEN 2016 AND 2034
GROUP BY YEAR(`Policy End Date`)
ORDER BY END_YEAR;