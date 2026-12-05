# 📦 Shelf-to-Shipment: Multi-Channel Inventory & Fulfillment Analytics

An end-to-end supply chain and e-commerce analytics project transforming raw warehouse inventory and multi-channel sales logs into actionable operational insights using **Advanced Excel**, **SQL (SQLite)**, and **Tableau Public**.

🔗 **[View Interactive Tableau Executive Dashboard](https://public.tableau.com/app/profile/omar.moamen/viz/Shelf_to_Shipment_Analytics/Shelf-to-ShipmentExecutiveDashboard#1)**

---

## 📊 Executive Summary & Dataset Scope
This project audits catalog stock health, multi-channel revenue performance, and order fulfillment bottlenecks across domestic and international marketplaces (Amazon SA, Amazon AE, Amazon US, Amazon CA, Amazon Vendor DF, Noon, and direct channels).

* **Catalog Size:** 5,801 unique book titles (`24,037` total physical units)
* **Order Volume:** 6,744 unique orders
* **Total Multi-Channel Revenue:** SAR 1,045,962
* **Inventory Valuation Breakdown:**
  * **Healthy Stock (10+ units):** SAR 1,893,857
  * **Low Stock (<10 units):** SAR 1,320,994
  * **Out of Stock:** 0 SAR (reorder priority flagged)

---

## 🛠️ Project Workflow & Technical Stack

### 1️⃣ Phase 1: Advanced Excel Modeling & Executive Summary
* **Data Structuring & Lookup Logic:** Linked warehouse catalog records (`Inventory_Master`) with multi-channel order logs (`Orders_Log`) using `XLOOKUP` and `IFERROR` to dynamically classify **Fulfillment Risk** (`Healthy`, `Low Stock (< Order Qty)`, `Missing ISBN/Stock`, `Out of Stock - Action`).
* **Pivot Tables & Charts:** Built Pivot Tables and visual charts summarizing stock health valuation, marketplace status breakdown (Cancelled, Dispatched, Pending, Returned), and fulfillment risk counts.
* 📁 **Workbook:** [`Shelf_to_Shipment_Multi_Channel_Inventory_Fulfillment_Analytics.xlsx`](./Shelf_to_Shipment_Multi_Channel_Inventory_Fulfillment_Analytics.xlsx)

![Excel Stock Health & Marketplace Breakdown](./Image%201%20Ex.PNG)
![Excel Fulfillment Risk & Channel Summary](./Image%202%20%20Ex.PNG)

### 2️⃣ Phase 2: Relational Data Modeling & SQL Analysis (SQLite)
* Modeled `Inventory_master` and `orders_log` tables in SQLite and executed **5 core analytical queries** (`Query 01` to `Query 05`) in [`analysis_queries.sql`](./analysis_queries.sql):
  1. **Stock Health & Valuation:** Categorized catalog into `Healthy Stock (10+)`, `Low Stock (<10)`, and `Out of Stock` with unit and SAR totals.
  2. **Order Fulfillment Risk (`LEFT JOIN`):** Matched order lines against warehouse stock by `ISBN` to quantify fulfillment risk tiers.
  3. **Marketplace Performance:** Compared channels by orders, units sold, revenue, average order value (AOV), and return rates.
  4. **Top Ordered Titles:** Identified highest-demand ISBNs and checked current warehouse stock availability.
  5. **Urgent Action List:** Flagged non-dispatched orders on zero-stock titles prioritized by SAR value.

![SQL 1 Inventory Health Status & Stock Valuation](./SQL%201%20Inventory%20Health%20Status%20%26%20Stock%20Valuation.PNG)
![SQL 2 Order Fulfillment Risk](./SQL%202%20%20Order%20Fulfillment%20Risk%20via%20LEFT%20JOIN%20with%20Inventory%20master.PNG)
![SQL 3 Marketplace Performance](./SQL%203%20Marketplace%20Performance%20%26%20Order%20Status%20Breakdown.PNG)
![SQL 4 Top Ordered Titles](./SQL%204%20Top%20Ordered%20Titles%20%26%20Stock%20Coverage%20Snapshot.PNG)
![SQL 5 Urgent Action List](./SQL%205%20Urgent%20Action%20List%20-%20Out%20of%20Stock%20Orders%20Not%20Dispatched.PNG)

### 3️⃣ Phase 3: Interactive BI Visualization (Tableau Public)
* Connected and harmonized inventory and order tables by `ISBN`, built three core views (**Marketplace Performance**, **Fulfillment Risk**, and **Stock Health Overview**), and published the interactive dashboard on **Tableau Public**.

![Tableau Public Executive Dashboard](./Shelf-to-Shipment%20Executive%20Dashboard.png)

---

## 💡 Key Operational Insights & Recommendations
1. **Channel Concentration:** **Amazon SA** and **Noon** account for the core share of revenue and order volume, requiring dedicated safety-stock buffers for high-velocity titles.
2. **Catalog & SKU Hygiene:** Order lines flagged under `Missing ISBN/Stock` highlight the need to standardize ISBN/SKU mapping between marketplace listings and warehouse master data.
3. **Working Capital Optimization:** Over **SAR 1.32M** of inventory sits in the `Low Stock (<10)` tier across 4,238 titles, calling for proactive reorder-point alerts before stockouts affect order fulfillment.

---

## 👤 Author
**Omar Moamen**  
*Inventory Controller | Supply Chain & E-Commerce Operations | Data Analytics (Excel, SQL, Tableau)*  
🔗 [LinkedIn Profile](https://www.linkedin.com/in/omar-moamen-op/) | 📊 [Tableau Public Portfolio](https://public.tableau.com/app/profile/omar.moamen)
