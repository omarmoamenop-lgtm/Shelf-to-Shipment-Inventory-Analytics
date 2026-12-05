-- ============================================================================
-- Project: Shelf-to-Shipment Multi-Channel Inventory & Fulfillment Analytics
-- Part 2: SQLite Analytical Queries (Query 01 to Query 05)
-- Source Tables: Inventory_master, orders_log
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Query 01: Inventory Health Status & Stock Valuation
-- Purpose: Classify titles into stock health tiers and summarize units & SAR value.
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN CAST(total_qty AS REAL) <= 0 THEN 'Out of Stock'
        WHEN CAST(total_qty AS REAL) < 10 THEN 'Low Stock (<10)'
        ELSE 'Healthy Stock (10+)'
    END AS stock_health_status,
    COUNT(*) AS title_count,
    SUM(CAST(total_qty AS REAL)) AS total_units,
    ROUND(SUM(CAST(azs_stock_value AS REAL)), 2) AS stock_value_sar
FROM Inventory_master
WHERE TRIM(COALESCE(title, '')) <> ''
GROUP BY 1
ORDER BY title_count DESC;


-- ----------------------------------------------------------------------------
-- Query 02: Order Fulfillment Risk via LEFT JOIN with Inventory_master
-- Purpose: Match orders against warehouse stock by ISBN to flag fulfillment risk.
-- ----------------------------------------------------------------------------
WITH joined_orders AS (
    SELECT 
        o.order_number,
        o.marketplace,
        o.status,
        TRIM(CAST(o.isbn AS TEXT)) AS order_isbn,
        CAST(o.qty AS REAL) AS order_qty,
        CAST(o.grand_total AS REAL) AS grand_total,
        inv.stock_qty
    FROM orders_log o
    LEFT JOIN (
        SELECT 
            TRIM(CAST(isbn AS TEXT)) AS inv_isbn,
            MAX(CAST(total_qty AS REAL)) AS stock_qty
        FROM Inventory_master
        WHERE TRIM(COALESCE(isbn, '')) <> ''
        GROUP BY TRIM(CAST(isbn AS TEXT))
    ) inv
        ON TRIM(CAST(o.isbn AS TEXT)) = inv.inv_isbn
    WHERE TRIM(COALESCE(o.order_number, '')) <> ''
)
SELECT 
    CASE 
        WHEN stock_qty IS NULL THEN 'Missing ISBN/Stock'
        WHEN stock_qty <= 0 AND LOWER(COALESCE(status, '')) <> 'dispatched' THEN 'Out of Stock - Action'
        WHEN stock_qty < order_qty THEN 'Low Stock (< Order Qty)'
        ELSE 'Healthy'
    END AS fulfillment_risk,
    COUNT(*) AS order_count,
    SUM(order_qty) AS total_order_qty,
    ROUND(SUM(grand_total), 2) AS total_sales_sar
FROM joined_orders
GROUP BY 1
ORDER BY order_count DESC;


-- ----------------------------------------------------------------------------
-- Query 03: Marketplace Performance & Order Status Breakdown
-- Purpose: Compare channels by orders, units, revenue, AOV, and return rate.
-- ----------------------------------------------------------------------------
SELECT 
    COALESCE(NULLIF(TRIM(marketplace), ''), 'Unknown') AS marketplace,
    COUNT(*) AS total_orders,
    SUM(CAST(qty AS REAL)) AS total_units_sold,
    ROUND(SUM(CAST(grand_total AS REAL)), 2) AS total_revenue_sar,
    ROUND(AVG(CAST(grand_total AS REAL)), 2) AS avg_order_value_sar,
    SUM(CASE WHEN LOWER(TRIM(status)) = 'dispatched' THEN 1 ELSE 0 END) AS dispatched_orders,
    SUM(CASE WHEN LOWER(TRIM(status)) = 'returned' THEN 1 ELSE 0 END) AS returned_orders,
    ROUND(
        100.0 * SUM(CASE WHEN LOWER(TRIM(status)) = 'returned' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS return_rate_pct
FROM orders_log
WHERE TRIM(COALESCE(order_number, '')) <> ''
GROUP BY 1
ORDER BY total_revenue_sar DESC;


-- ----------------------------------------------------------------------------
-- Query 04: Top Ordered Titles & Stock Coverage Snapshot
-- Purpose: Identify highest-demand ISBNs and check current inventory coverage.
-- ----------------------------------------------------------------------------
SELECT 
    TRIM(CAST(o.isbn AS TEXT)) AS isbn,
    COALESCE(MAX(NULLIF(TRIM(inv.title), '')), MAX(NULLIF(TRIM(o.title), '')), 'Untitled') AS book_title,
    COALESCE(MAX(NULLIF(TRIM(inv.main_category), '')), 'Uncategorized') AS main_category,
    COUNT(*) AS order_lines,
    SUM(CAST(o.qty AS REAL)) AS total_ordered_qty,
    ROUND(SUM(CAST(o.grand_total AS REAL)), 2) AS total_sales_sar,
    MAX(CAST(inv.total_qty AS REAL)) AS current_stock_qty
FROM orders_log o
LEFT JOIN Inventory_master inv
    ON TRIM(CAST(o.isbn AS TEXT)) = TRIM(CAST(inv.isbn AS TEXT))
WHERE TRIM(COALESCE(o.isbn, '')) <> ''
GROUP BY TRIM(CAST(o.isbn AS TEXT))
ORDER BY total_ordered_qty DESC
LIMIT 15;


-- ----------------------------------------------------------------------------
-- Query 05: Urgent Action List - Out of Stock Orders Not Dispatched
-- Purpose: Prioritize non-dispatched orders on zero-stock titles by SAR value.
-- ----------------------------------------------------------------------------
SELECT 
    o.order_number,
    o.marketplace,
    o.status,
    TRIM(CAST(o.isbn AS TEXT)) AS isbn,
    COALESCE(NULLIF(TRIM(inv.title), ''), NULLIF(TRIM(o.title), ''), 'Untitled') AS book_title,
    CAST(o.qty AS REAL) AS order_qty,
    CAST(inv.total_qty AS REAL) AS current_stock_qty,
    ROUND(CAST(o.grand_total AS REAL), 2) AS order_value_sar
FROM orders_log o
LEFT JOIN Inventory_master inv
    ON TRIM(CAST(o.isbn AS TEXT)) = TRIM(CAST(inv.isbn AS TEXT))
WHERE TRIM(COALESCE(o.order_number, '')) <> ''
  AND inv.total_qty IS NOT NULL
  AND CAST(inv.total_qty AS REAL) <= 0
  AND LOWER(TRIM(COALESCE(o.status, ''))) <> 'dispatched'
ORDER BY order_value_sar DESC;