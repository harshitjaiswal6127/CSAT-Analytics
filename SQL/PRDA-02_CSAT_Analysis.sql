-- Select the CSAT Analytics project database
USE project_csat_analytics;

-- Identify available tables in the CSAT database
SHOW TABLES;

-- Examine the CSAT table structure and data types
DESCRIBE CSAT;

-- Verify the total number of records in the CSAT dataset
SELECT COUNT(*) AS total_records
FROM CSAT;

-- Inspect sample records to understand the dataset values
SELECT *
FROM CSAT
LIMIT 10;

-- Check missing and blank values across all dataset columns
SELECT
    SUM(id IS NULL OR TRIM(id) = '') AS missing_id,
    SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_name,
    SUM(sentiment IS NULL OR TRIM(sentiment) = '') AS missing_sentiment,
    SUM(csat_score IS NULL) AS missing_csat_score,
    SUM(call_timestamp IS NULL OR TRIM(call_timestamp) = '') AS missing_timestamp,
    SUM(Call_Day IS NULL) AS missing_call_day,
    SUM(reason IS NULL OR TRIM(reason) = '') AS missing_reason,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
    SUM(state IS NULL OR TRIM(state) = '') AS missing_state,
    SUM(channel IS NULL OR TRIM(channel) = '') AS missing_channel,
    SUM(response_time IS NULL OR TRIM(response_time) = '') AS missing_response_time,
    SUM(call_duration_in_minutes IS NULL) AS missing_duration,
    SUM(call_center IS NULL OR TRIM(call_center) = '') AS missing_call_center
FROM CSAT;

-- Verify call ID uniqueness and identify duplicate IDs
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT id) AS unique_call_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM CSAT;

-- Analyze CSAT score distribution and identify potential anomalies
SELECT
    csat_score,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS percentage
FROM CSAT
GROUP BY csat_score
ORDER BY csat_score;

-- Investigate zero CSAT scores across customer sentiment categories
SELECT
    sentiment,
    COUNT(*) AS total_calls,
    SUM(csat_score = 0) AS zero_score_calls,
    SUM(csat_score > 0) AS non_zero_score_calls,
    ROUND(SUM(csat_score = 0) * 100.0 / COUNT(*), 2) AS zero_score_percentage
FROM CSAT
GROUP BY sentiment
ORDER BY zero_score_percentage DESC;

-- Validate date conversion and consistency of the Call_Day column
SELECT
    COUNT(*) AS total_records,
    MIN(parsed_date) AS earliest_date,
    MAX(parsed_date) AS latest_date,
    SUM(parsed_date IS NULL) AS unparsed_dates,
    SUM(CASE
        WHEN DAY(parsed_date) <> Call_Day THEN 1
        ELSE 0
    END) AS mismatched_days
FROM (
    SELECT
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        ) AS parsed_date,
        Call_Day
    FROM CSAT
) AS date_check;

-- Validate response time categories and call duration values
SELECT
    response_time,
    COUNT(*) AS total_calls,
    MIN(call_duration_in_minutes) AS min_duration,
    MAX(call_duration_in_minutes) AS max_duration,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_duration,
    SUM(call_duration_in_minutes = 0) AS zero_duration_calls,
    SUM(call_duration_in_minutes < 0) AS negative_duration_calls
FROM CSAT
GROUP BY response_time
ORDER BY total_calls DESC;

/*
DATA QUALITY SUMMARY AND CLEANING DECISIONS

1. Actual dataset contains 32,941 records and 13 columns.
2. No NULL or blank values were identified by the checks.
3. All call IDs are unique.
4. CSAT scores range from 0 to 10.
5. Zero scores account for 62.75% of all records.
6. Zero score meaning is unconfirmed; retain original values
   and compare averages including and excluding zeros.
7. Mixed date separators require standardization.
8. All dates were successfully parsed.
9. Dataset covers October 1 to October 31, 2020.
10. Call_Day represents the day of the month.
11. Response time contains three SLA categories.
12. Call duration ranges from 5 to 45 minutes.
13. No zero or negative call durations were identified.
14. All original records are retained.
15. No source database modifications are performed.
*/

-- Calculate overall call volume, CSAT metrics and call duration
SELECT
    COUNT(*) AS total_calls,
    SUM(csat_score = 0) AS zero_score_calls,
    SUM(csat_score > 0) AS non_zero_score_calls,
    ROUND(SUM(csat_score > 0) * 100.0 / COUNT(*), 2) AS non_zero_score_percentage,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    SUM(call_duration_in_minutes) AS total_call_duration,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT;

-- Analyze customer sentiment distribution and associated performance metrics
SELECT
    sentiment,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY sentiment
ORDER BY total_calls DESC;

-- Analyze call reasons and identify customer dissatisfaction patterns
SELECT
    reason,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY reason
ORDER BY total_calls DESC;

-- Compare customer satisfaction and operational performance across support channels
SELECT
    channel,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY channel
ORDER BY total_calls DESC;

-- Analyze customer satisfaction and negative sentiment across SLA categories
SELECT
    response_time,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero
FROM CSAT
GROUP BY response_time
ORDER BY total_calls DESC;

-- Compare call center performance using volume, sentiment, CSAT and duration
SELECT
    call_center,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY call_center
ORDER BY total_calls DESC;

-- Analyze state-wise customer satisfaction and interaction volume
SELECT
    state,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY state
ORDER BY total_calls DESC;

-- Analyze daily call volume and customer satisfaction trends
SELECT
    STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y') AS call_date,
    COUNT(*) AS total_calls,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY call_date
ORDER BY call_date;

-- Analyze weekday call volume and customer satisfaction performance
SELECT
    DAYNAME(call_date) AS weekday_name,
    COUNT(*) AS total_calls,
    COUNT(DISTINCT call_date) AS number_of_days,
    ROUND(COUNT(*) / COUNT(DISTINCT call_date), 2) AS avg_daily_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM (
    SELECT
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y') AS call_date,
        sentiment,
        csat_score,
        call_duration_in_minutes
    FROM CSAT
) AS weekday_data
GROUP BY DAYNAME(call_date)
ORDER BY FIELD(weekday_name, 'Monday', 'Tuesday',
    'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');
    
-- Analyze customer satisfaction across call duration groups
SELECT
    CASE
        WHEN call_duration_in_minutes <= 15 THEN '5-15 Minutes'
        WHEN call_duration_in_minutes <= 30 THEN '16-30 Minutes'
        ELSE '31-45 Minutes'
    END AS duration_group,
    COUNT(*) AS total_calls,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT), 2) AS call_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY duration_group
ORDER BY MIN(call_duration_in_minutes);

-- Identify customer dissatisfaction across call reasons and channels
SELECT
    reason,
    channel,
    COUNT(*) AS total_calls,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero,
    ROUND(AVG(call_duration_in_minutes), 2) AS avg_call_duration
FROM CSAT
GROUP BY reason, channel
ORDER BY negative_sentiment_percentage DESC;

-- Compare SLA performance and customer satisfaction across call centers
SELECT
    call_center,
    COUNT(*) AS total_calls,
    SUM(response_time = 'Within SLA') AS within_sla_calls,
    SUM(response_time = 'Below SLA') AS below_sla_calls,
    SUM(response_time = 'Above SLA') AS above_sla_calls,
    ROUND(SUM(response_time = 'Within SLA') * 100.0 / COUNT(*), 2) AS within_sla_percentage,
    ROUND(SUM(response_time = 'Below SLA') * 100.0 / COUNT(*), 2) AS below_sla_percentage,
    ROUND(SUM(response_time = 'Above SLA') * 100.0 / COUNT(*), 2) AS above_sla_percentage,
    SUM(sentiment IN ('Negative', 'Very Negative')) AS negative_calls,
    ROUND(SUM(sentiment IN ('Negative', 'Very Negative')) * 100.0 / COUNT(*), 2) AS negative_sentiment_percentage,
    COUNT(NULLIF(csat_score, 0)) AS non_zero_score_calls,
    ROUND(AVG(csat_score), 2) AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2) AS avg_csat_excluding_zero
FROM CSAT
GROUP BY call_center
ORDER BY within_sla_percentage DESC;

-- Extract the complete CSAT dataset with a standardized call date
SELECT
    CSAT.*,
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS call_date
FROM CSAT;

-- Verify the daily call volume for the last five days of October
SELECT
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS call_date,
    COUNT(*) AS total_calls
FROM CSAT
GROUP BY call_date
ORDER BY call_date DESC
LIMIT 5;

-- Verify overall SQL KPIs against the Power BI dashboard
SELECT
    COUNT(*) AS total_calls,
    ROUND(AVG(call_duration_in_minutes), 2)
        AS avg_call_duration,
    SUM(sentiment IN ('Negative', 'Very Negative'))
        AS negative_calls,
    ROUND(
        SUM(sentiment IN ('Negative', 'Very Negative'))
        * 100.0 / COUNT(*), 2
    ) AS negative_sentiment_percentage,
    SUM(response_time = 'Within SLA')
        AS within_sla_calls,
    ROUND(
        SUM(response_time = 'Within SLA')
        * 100.0 / COUNT(*), 2
    ) AS within_sla_percentage,
    SUM(response_time = 'Below SLA')
        AS below_sla_calls,
    SUM(response_time = 'Above SLA')
        AS above_sla_calls,
    ROUND(AVG(csat_score), 2)
        AS avg_csat_including_zero,
    ROUND(AVG(NULLIF(csat_score, 0)), 2)
        AS avg_csat_excluding_zero,
    SUM(csat_score = 0)
        AS zero_score_calls,
    SUM(csat_score > 0)
        AS non_zero_score_calls,
    ROUND(
        SUM(csat_score > 0) * 100.0 / COUNT(*), 2
    ) AS non_zero_score_percentage
FROM CSAT;

-- Verify total calls by state against the Power BI map
SELECT
    state,
    COUNT(*) AS total_calls
FROM CSAT
GROUP BY state
ORDER BY total_calls DESC;

-- Verify average call duration by customer sentiment
SELECT
    sentiment,
    COUNT(*) AS total_calls,
    ROUND(AVG(call_duration_in_minutes), 2)
        AS avg_call_duration
FROM CSAT
GROUP BY sentiment
ORDER BY avg_call_duration DESC;

-- Verify call volume and negative sentiment percentage by duration group
SELECT
    CASE
        WHEN call_duration_in_minutes BETWEEN 5 AND 15
            THEN '5-15 Minutes'
        WHEN call_duration_in_minutes BETWEEN 16 AND 30
            THEN '16-30 Minutes'
        WHEN call_duration_in_minutes BETWEEN 31 AND 45
            THEN '31-45 Minutes'
        ELSE 'Other'
    END AS duration_group,
    COUNT(*) AS total_calls,
    SUM(CASE
        WHEN sentiment IN ('Negative', 'Very Negative')
            THEN 1 ELSE 0
    END) AS negative_calls,
    ROUND(
        SUM(CASE
            WHEN sentiment IN ('Negative', 'Very Negative')
                THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS negative_sentiment_percentage
FROM CSAT
GROUP BY duration_group
ORDER BY MIN(call_duration_in_minutes);

-- Verify average call duration by weekday
SELECT
    DAYNAME(
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        )
    ) AS weekday_name,
    COUNT(*) AS total_calls,
    ROUND(AVG(call_duration_in_minutes), 2)
        AS avg_call_duration
FROM CSAT
GROUP BY weekday_name
ORDER BY FIELD(
    weekday_name,
    'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday', 'Sunday'
);

-- Verify daily call volume against the Power BI trend chart
SELECT
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS call_date,
    COUNT(*) AS total_calls
FROM CSAT
GROUP BY call_date
ORDER BY call_date;