# Customer Satisfaction (CSAT) Analytics

## Project Overview

This project was completed as part of my Data Analytics Internship at DataMites (PRDA-02).

The objective is to analyze customer service interactions, customer satisfaction, sentiment, and call center performance using MySQL and Microsoft Power BI.

The analysis identifies customer dissatisfaction patterns, operational challenges, and opportunities to improve customer service.

## Tools and Technologies

- MySQL - Data cleaning, validation and analysis
- Power BI - Interactive dashboards and visualization
- DAX - KPI calculations and measures
- Microsoft PowerPoint - Business presentation

## Dataset Overview

| Attribute | Details |
|---|---|
| Total Records | 32,941 |
| Total Columns | 13 |
| Analysis Period | October 2020 |
| Call Centers | 4 |
| Communication Channels | 4 |
| Sentiment Categories | 5 |
| Call Reasons | 3 |
| SLA Categories | 3 |

## Business Objectives

- Analyze customer satisfaction and sentiment patterns.
- Identify major reasons for customer interactions.
- Evaluate call center and SLA performance.
- Analyze daily call volume and geographic distribution.
- Examine call duration and customer sentiment.
- Provide actionable business recommendations.

## Data Cleaning and Validation

- Verified dataset structure and record counts.
- Checked missing values and duplicate call IDs.
- Standardized inconsistent date formats.
- Validated CSAT scores and call duration.
- Analyzed CSAT scores with and without zero values.
- Retained all original records.
- Cross-checked key Power BI metrics with SQL results.

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Calls | 32,941 |
| Average Call Duration | 25.02 Minutes |
| Negative and Very Negative Calls | 17,089 |
| Negative Sentiment | 51.88% |
| Within SLA Calls | 20,625 |
| Within SLA Percentage | 62.61% |
| Average CSAT Including Zero | 2.07 |
| Average CSAT Excluding Zero | 5.55 |
| Non-Zero CSAT Coverage | 37.25% |

## Power BI Dashboard

The project includes four interactive dashboard pages.

### 1. Executive Overview

Provides an overall summary of call volume, customer sentiment, satisfaction scores, and operational performance.

![Executive Overview](Screenshot/01_Executive_Overview.png)

### 2. Customer Satisfaction Analysis

Analyzes customer sentiment, satisfaction scores, communication channels, and reasons for contact.

![Customer Satisfaction Analysis](Screenshot/02_Customer_Satisfaction_Analysis.png)

### 3. Call Center and SLA Performance

Evaluates call center performance, response-time categories, and geographic distribution.

![Call Center SLA Performance](Screenshot/03_Call_Center_SLA_Performance.png)

### 4. Call Duration and Sentiment Analysis

Examines call duration patterns and their relationship with customer sentiment.

![Call Duration Sentiment Analysis](Screenshot/04_Call_Duration_Sentiment_Analysis.png)

## Key Findings

- 51.88% of customer interactions had negative or very negative sentiment.
- Billing questions accounted for 71.22% of total interactions, making billing the largest improvement opportunity by volume.
- Email recorded the highest negative sentiment rate at 52.33%.
- 62.61% of interactions were classified as Within SLA.
- Los Angeles and Baltimore handled 75.12% of total interactions.
- Negative sentiment rates across SLA categories differed by only 0.35 percentage points.
- October 31 contained only one recorded interaction, indicating a potential data completeness issue.
- Zero CSAT scores accounted for 62.75% of records, requiring clarification before selecting an official satisfaction metric.

## Business Recommendations

- Improve billing information, FAQs, and self-service support.
- Investigate recurring customer dissatisfaction across communication channels.
- Review email response and resolution quality.
- Compare call center practices while considering workload and case complexity.
- Confirm the business meaning of zero CSAT scores.
- Validate daily data completeness and monitor service performance regularly.

## Project Limitations

- The analysis covers only one month of data.
- The meaning of zero CSAT scores is unconfirmed.
- Exact SLA thresholds are unavailable.
- Non-zero CSAT coverage is not a confirmed survey response rate.
- Observed relationships do not establish causation.

## Repository Structure

| Folder | Description |
|---|---|
| [Dashboard](Dashboard/) | Power BI dashboard PDF |
| [Presentation](Presentation/) | Project presentation |
| [Report](Report/) | Detailed analytical report |
| [Screenshot](Screenshot/) | Four dashboard screenshots |
| [SQL](SQL/) | SQL analysis and validation queries |

## Project Deliverables

- [Power BI Dashboard PDF](Dashboard/PRDA-02_CSAT_Analysis.pdf)
- [SQL Analysis Script](SQL/PRDA-02_CSAT_Analysis.sql)
- [Analytical Report](Report/PRDA-02_CSAT_Analytical_Report.pdf)
- [Project Presentation](Presentation/PRDA-02_CSAT_Analytics_Presentation.pptx)

## Skills Demonstrated

- SQL Data Analysis
- Data Cleaning and Validation
- Exploratory Data Analysis
- KPI Development
- DAX Calculations
- Power BI Dashboard Development
- Business Intelligence
- Analytical Reporting
- Data Storytelling

## Conclusion

This project demonstrates how SQL and Power BI can be used together to transform customer service data into meaningful business insights.

The analysis highlights billing-related interactions as a major improvement opportunity and identifies the need for better customer feedback definitions, service quality monitoring, and data validation.

## Author

**Harshit Jaiswal**

Aspiring Data Analyst

B.Sc. Data Science and Artificial Intelligence

DataMites - Data Analytics Internship

[GitHub Profile](https://github.com/harshitjaiswal6127)
