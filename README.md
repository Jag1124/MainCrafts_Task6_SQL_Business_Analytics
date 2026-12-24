## SQL for Business Analytics, Advanced Querying & Reporting Integration
### Project Overview
This project focuses on advanced SQL querying, PostgreSQL database management, and integration of SQL views with Power BI using DirectQuery.
The objective is to analyze Superstore sales data and create an interactive business analytics dashboard.
### Tools & Technologies
- PostgreSQL 17
- pgAdmin 4
- Microsoft Power BI Desktop
- SQL
- DAX
- GitHub

### Project Work
**1. Database Preparation**
- Created `MainCrafts_Task6` database.
- Imported Superstore sales data.
- Prepared and verified the dataset.
**2. Advanced SQL Queries**
- RANK() for Top 10 Customers.
- DENSE_RANK() for Top 3 Customers per Region.
- CTE for Monthly Sales Analysis.
- LAG() for Month-over-Month Sales Growth.
**3. SQL Views Created**
- `vw_CustomerKPIs`
- `vw_MonthlyTrend`
- `vw_ProductPerformance`
- `vw_RegionalSummary`
**4. Stored Function & Procedure**
- Created a monthly sales summary function.
- Created and executed `sp_MonthlySummary_Procedure`.

Sample execution:
```sql
CALL sp_MonthlySummary_Procedure(2018, 11);
```
Result:
- Total Orders: 259
- Total Sales: 117,938.14
**5. Power BI Integration**
- Connected PostgreSQL to Power BI.
- Used DirectQuery mode.
- Created KPI cards and interactive sales visualizations.
### Dashboard Highlights
- Total Sales
- Total Orders
- Total Customers
- Average Sales per Order
- Monthly Sales Trend
- Product Category Performance
- Regional Sales Analysis
### Project Deliverables
- SQL Script
- Power BI Dashboard (.pbix)
- SQL Architecture Diagram
- Project Documentation (PDF)
- Dashboard Screenshot
### Publishing Note
The Power BI dashboard was developed and connected to PostgreSQL using DirectQuery. A public Power BI Service publishing link could not be generated because an eligible organizational account was unavailable.
The Power BI Desktop file is included in this repository for review.
### Learning Outcomes
- Advanced SQL querying and window functions.
- Database views and stored procedures.
- PostgreSQL and Power BI integration.
- DirectQuery reporting.
- Business analytics and dashboard development.
