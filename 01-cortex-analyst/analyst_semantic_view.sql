/*=============================================================================
  USE CASE 1: CORTEX ANALYST — Natural Language to SQL
  
  Enterprise Value: Business users ask questions in plain English and get
  accurate SQL + results. No SQL knowledge required. The semantic view
  defines business logic so the AI generates correct queries every time.
  
  Components:
    - CREATE SEMANTIC VIEW: Define metrics, dimensions, relationships
    - CREATE AGENT: Build conversational interface with Analyst tool
    - DATA_AGENT_RUN: Test the agent from SQL
=============================================================================*/

USE WAREHOUSE CORTEX_SA_DEMO_WH;
USE SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: CREATE SEMANTIC VIEW — Define business semantics over sales data
  Maps physical columns to business concepts with synonyms and descriptions.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE SEMANTIC VIEW SALES_ANALYTICS_SV

  TABLES (
    orders AS CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ORDERS
      PRIMARY KEY (ORDER_ID)
      WITH SYNONYMS ('sales orders', 'transactions', 'deals')
      COMMENT = 'Sales transaction data with customer, product, region, and amounts',
    products AS CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.PRODUCT_CATALOG
      PRIMARY KEY (PRODUCT_ID)
      UNIQUE (PRODUCT_NAME)
      WITH SYNONYMS ('product catalog', 'products', 'offerings')
      COMMENT = 'Product reference data with pricing and categories'
  )

  RELATIONSHIPS (
    orders_to_products AS
      orders (PRODUCT_NAME) REFERENCES products (PRODUCT_NAME)
  )

  FACTS (
    orders.amount AS AMOUNT
      WITH SYNONYMS ('revenue', 'sales amount', 'deal value', 'order value')
      COMMENT = 'Dollar amount of the order',
    orders.quantity AS QUANTITY
      WITH SYNONYMS ('units', 'licenses', 'seats')
      COMMENT = 'Number of units/licenses sold',
    products.unit_price AS UNIT_PRICE
      WITH SYNONYMS ('price', 'list price', 'cost per unit')
      COMMENT = 'Standard unit price from catalog'
  )

  DIMENSIONS (
    orders.customer_name AS CUSTOMER_NAME
      WITH SYNONYMS ('customer', 'client', 'account', 'buyer')
      COMMENT = 'Name of the purchasing organization',
    orders.product_name AS PRODUCT_NAME
      WITH SYNONYMS ('product', 'solution', 'software')
      COMMENT = 'Name of the product sold',
    orders.region AS REGION
      WITH SYNONYMS ('geography', 'territory', 'market')
      COMMENT = 'Sales region: North America, Europe, or Asia Pacific',
    orders.status AS STATUS
      WITH SYNONYMS ('order status', 'state')
      COMMENT = 'Order status: Completed or Pending',
    orders.order_date AS ORDER_DATE
      WITH SYNONYMS ('date', 'sale date', 'transaction date', 'when')
      COMMENT = 'Date the order was placed',
    products.category AS CATEGORY
      WITH SYNONYMS ('product category', 'type', 'segment')
      COMMENT = 'Product category like Collaboration, Data Governance, Supply Chain',
    products.launch_date AS LAUNCH_DATE
      COMMENT = 'Date the product was launched'
  )

  METRICS (
    orders.total_revenue AS SUM(AMOUNT)
      WITH SYNONYMS ('total sales', 'total revenue', 'gross revenue', 'total amount')
      COMMENT = 'Sum of all order amounts',
    orders.order_count AS COUNT(ORDER_ID)
      WITH SYNONYMS ('number of orders', 'deal count', 'total orders')
      COMMENT = 'Total number of orders',
    orders.average_deal_size AS AVG(AMOUNT)
      WITH SYNONYMS ('average order value', 'avg deal size', 'AOV')
      COMMENT = 'Average dollar value per order',
    orders.total_units AS SUM(QUANTITY)
      WITH SYNONYMS ('total quantity', 'units sold', 'total licenses')
      COMMENT = 'Total number of units sold'
  )

  COMMENT = 'Sales analytics semantic view for natural language querying of revenue, orders, and products';

-- Verify
SHOW SEMANTIC VIEWS IN SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;


/*-----------------------------------------------------------------------------
  STEP 2: CREATE AGENT — Conversational Analyst interface
-----------------------------------------------------------------------------*/
CREATE OR REPLACE AGENT SALES_ANALYST_AGENT
  FROM SPECIFICATION $$
models:
  orchestration: auto
instructions:
  orchestration: >
    You are a sales analytics assistant. Use the Analyst tool to answer
    questions about sales orders, revenue, products, customers, and regions.
    Always provide specific numbers. If the user asks about trends, compare
    periods. If asked about top/bottom, sort and limit appropriately.
  response: >
    Be concise and data-driven. Format currency with dollar signs.
    When presenting data, use clear labels. Mention the time period
    covered by the data when relevant.
tools:
  - tool_spec:
      type: cortex_analyst_text_to_sql
      name: sales_analyst
      description: >
        Answers questions about sales orders, revenue, products, customers,
        and regional performance. Can compute totals, averages, counts,
        and comparisons across time periods and dimensions.
tool_resources:
  sales_analyst:
    semantic_view: CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYTICS_SV
    execution_environment:
      type: warehouse
      warehouse: CORTEX_SA_DEMO_WH
$$;

-- Verify
SHOW AGENTS IN SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;


/*-----------------------------------------------------------------------------
  STEP 3: Test the Agent — Ask business questions
  Each query demonstrates a different analytics pattern.
-----------------------------------------------------------------------------*/

-- Question 1: Simple aggregation — "Total revenue by region"
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYST_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is the total revenue by region?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';

-- Question 2: Filtering + ranking — "Top customers"
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYST_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "Who are our top 3 customers by total spend?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';

-- Question 3: Time-based — "Monthly trend"
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYST_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "How many orders were placed each month in 2024?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';

-- Question 4: Cross-dimensional — "Average deal size by product"
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYST_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is the average deal size for each product?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';

-- KEY INSIGHT:
-- The semantic view provides:
-- 1. Business-friendly names (synonyms) so users can say "revenue" or "sales" or "amount"
-- 2. Pre-defined metrics with correct aggregation (SUM, AVG, COUNT)
-- 3. Relationships between tables so joins are automatic
-- 4. The Agent handles multi-turn conversations via threads in CoWork
