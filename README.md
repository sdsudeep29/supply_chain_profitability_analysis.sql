&nbsp;**📦 Supply Chain \& Profitability Analysis using SQL (MySQL)**



&nbsp;**📌 Project Overview**



This project is an end-to-end supply chain analytics case study built using MySQL, focused on understanding how pricing, discounts, and shipment performance impact profitability.



The analysis is performed on real-world transactional data (orders, shipments, inventory), with an emphasis on:



> Handling messy, imperfect data

> Writing defensive, production-style SQL

> Translating SQL outputs into business insights



&nbsp;**🎯 Business Objectives**



The project answers the following core business questions:



1\. What are the overall revenue, profit, and profit margin?

2\. Which product categories generate high revenue but low profit margins?

3\. Is heavy discounting associated with lower profitability?

4\. How does shipment mode impact profit margins?

5\. Do longer planned shipment times correlate with profitability?



&nbsp;**🗂️ Dataset Description**



**Source: Kaggle (Order Fulfillment dataset)**



Main tables used:



> `orders\_and\_shipments`

> `inventory`

> `fulfillment`



Key fields include:



> Order details (order ID, product category, quantity)

> Financials (gross sales, profit, discount %)

> Shipment details (shipment mode, scheduled shipment days)

> Customer and warehouse information



**⚠️ Important:**

**The dataset contains dirty and inconsistent values (e.g. `'-'` in numeric columns), which are intentionally handled using SQL.**





&nbsp;**🛠️ Tools \& Technologies**



> Database: MySQL

> IDE: MySQL Workbench

> Language: SQL (MySQL dialect)

> Techniques:



&nbsp; > CTEs (`WITH`)

&nbsp; > Regular Expressions (`REGEXP`)

&nbsp; > Safe casting \& NULL handling

&nbsp; > Defensive aggregation

&nbsp; > KPI design





&nbsp;**🧹 Data Cleaning Approach**



Instead of modifying raw tables, a cleaned analytical layer was built using CTEs.



&nbsp;Key cleaning principles:



> Raw data is never overwritten

> Numeric fields are validated using `REGEXP`

> Invalid values are converted to `NULL`

> KPIs are calculated only on valid revenue rows



 **📊 Analysis Performed**



&nbsp;1️⃣ Overall Business KPIs



> Total revenue

> Total profit

> Profit margin



&nbsp;2️⃣ Product Category Performance



> Category-level revenue \& profit

> Profit margins

> Order volume



&nbsp;3️⃣ Discount Effectiveness



> Average discount per category

> Discount penetration rate

> Relationship between discounts and margins



&nbsp;4️⃣ Shipment Mode Analysis



> Revenue and margin by shipment mode

> Volume vs margin trade-offs



&nbsp;5️⃣ Shipment Speed Analysis



> Profitability comparison across speed buckets







&nbsp;🧠 **Key Business Insights**



> Heavy discounting does not always improve profitability

> Some high-revenue categories suffer from weak margins

> Faster shipment modes can erode margins due to higher operational costs

> Certain shipment speed ranges show a better balance between cost and profitability



These insights demonstrate how operational and pricing decisions directly affect financial outcomes.



&nbsp;🧩 **Key SQL Concepts Demonstrated**



> Real-world data cleaning using SQL

> Regex-based numeric validation

> Correct SQL execution order awareness

> Avoiding premature aggregation

> Safe KPI calculations (`NULLIF`, `COALESCE`)

> Analytical use of CTEs





&nbsp;🔮 Possible Extensions



> Analyze actual vs scheduled delivery delays

> Customer-level profitability and lifetime value

> Return rates vs shipment speed

> Time-based trends (YoY / MoM profitability)



&nbsp;👤 Author



SUDEEP S D

MBA Candidate | Data \& Business Analytics

SQL (MySQL) | Business Intelligence | Supply Chain Analytics| AI | Power BI





