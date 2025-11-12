E-Commerce Data Analysis Using MySQL (Kaggel Dataset - https://www.kaggle.com/datasets/narendrabariha/e-commerce-target-sales-dataset?select=customers.csv)
 Project Overview
This project focuses on analyzing an end-to-end e-commerce dataset using MySQL to uncover insights across customer behavior, payment trends, order performance, and operational efficiency.
The primary goal was to clean, structure, and analyze data across multiple tables — including customers, orders, payments, sellers, and products — to support business decisions around sales performance, payment reconciliation, and delivery timelines.
Through systematic SQL exploration, I built a foundation for data-driven reporting and strategic insights relevant for sales, operations, and finance teams.
________________________________________
 Dataset & Tables Used
The project integrates and analyzes the following tables:
•	customers – Customer demographics and regional distribution
•	orders – Order transactions, timestamps, and delivery data
•	order_items – Product and freight details per order
•	order_payments – Payment method, value, and installments
•	products – Product categories and identifiers
•	sellers – Seller location and performance
________________________________________
 Data Cleaning & Preparation
 Customer Data Cleaning
•	Removed duplicates and trimmed text fields
•	Standardized case: state names in UPPERCASE, city names in lowercase
•	Defined Primary Key (customer_id) to ensure uniqueness
________________________________________
 Order & Payment Data Analysis
 Data Consistency Check
•	Verified relationships between orders, order_items, and order_payments
•	Identified mismatches such as orders marked as invoiced/delivered but with null payment values
•	Highlighted data inconsistencies for ETL or finance review
________________________________________
 Financial Reconciliation & Sales Insights
 Findings:
•	Total Sales: $16,184,784
•	Total Payments Received: $19,858,571
•	Reconciliation Difference: $3,673,781.44 → flagged as unearned revenue for finance validation
________________________________________
 Delivery & Operational Insights
Insight:
•	Average delivery time: ~12 days
•	Average deviation: Negative, indicating most deliveries were completed earlier than estimated
________________________________________
Sales and Regional Trends
 Top Performing Customer States
Top 5 Target States:
SP, RJ, MG, SC & PR — High customer density and order frequency.
________________________________________
 Product & Seller Insights
Top Product Categories:
•	Bed, Table, and Bath
•	Health & Beauty
•	Sports & Leisure
•	Furniture & Decoration
•	Computer Accessories
 Seller Performance by Region
 Seller states with the highest order values align with top customer states, suggesting strong regional trade alignment.
________________________________________
 Key Business Insights
1.	Strong Market Presence in states SP, RJ, MG, SC and PR
2.	Credit Card & UPI dominate customer payment preferences
3.	Reconciliation gap of $3.67M requires finance review (potential unearned revenue)
4.	Delivery efficiency improved year over year, with earlier-than-expected deliveries
5.	Pipeline Sales worth $2.76M indicate pending fulfillment or unearned income
________________________________________
 Strategic Impact
This analysis provides:
•	Finance teams with reconciliation and unearned revenue identification
•	Operations teams with delivery efficiency metrics
•	Sales teams with high-value regional and product insights
•	Leadership with a complete overview of revenue integrity and fulfillment efficiency
________________________________________
 Tools & Techniques Used
•	SQL (MySQL 9.2) – Data cleaning, joining, aggregation, and business logic
•	CTEs & CASE statements – For layered, readable analysis
•	Data Validation & QA – Checking nulls, duplicates, and referential mismatches
•	Analytical Thinking – Translating raw data into business-ready insights
________________________________________
 Outcome
A complete data quality and performance analysis framework for an e-commerce business.
This project highlights my ability to:
•	Structure and clean messy datasets
•	Identify data inconsistencies impacting revenue
•	Build actionable insights for decision-making
•	Communicate findings with clarity and business context
________________________________________

