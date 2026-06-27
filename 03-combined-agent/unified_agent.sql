/*=============================================================================
  USE CASE 3: UNIFIED AGENT — Structured + Unstructured Intelligence
  
  Enterprise Value: A single conversational agent that intelligently routes
  questions to the right tool. Numbers/analytics questions go to Cortex
  Analyst. Policy/knowledge questions go to Cortex Search. Users don't need
  to know where data lives — they just ask.
  
  This is the capstone demo showing how Cortex Agents orchestrate across
  both structured and unstructured data in one conversation.
  
  Components:
    - CREATE AGENT with BOTH cortex_analyst_text_to_sql AND cortex_search tools
    - Multi-tool routing demonstrated via DATA_AGENT_RUN
=============================================================================*/

USE WAREHOUSE CORTEX_SA_DEMO_WH;
USE SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: CREATE UNIFIED AGENT — Both Analyst + Search tools
  The agent decides which tool to use based on the question.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE AGENT ENTERPRISE_ASSISTANT_AGENT
  FROM SPECIFICATION $$
models:
  orchestration: auto
instructions:
  orchestration: >
    You are an enterprise assistant that can answer both data analytics
    questions and knowledge/policy questions.
    
    Use the sales_analyst tool for questions about:
    - Revenue, sales, orders, deals
    - Customer spending, product performance
    - Regional comparisons, time trends
    - Any question requiring SQL or numerical analysis
    
    Use the knowledge_search tool for questions about:
    - Company policies (PTO, remote work, expenses, travel)
    - Product documentation and technical FAQs
    - Security procedures and incident response
    - HR processes (performance reviews, onboarding)
    - IT equipment and software requests
    
    If a question spans both (e.g., "What discount can I give to our top customer?"),
    use both tools and synthesize the answer.
  response: >
    Be helpful and concise. For data questions, include specific numbers.
    For policy questions, cite the relevant policy document.
    If you use both tools, clearly separate the data insight from the
    policy guidance.
tools:
  - tool_spec:
      type: cortex_analyst_text_to_sql
      name: sales_analyst
      description: >
        Answers questions about sales data: revenue, orders, customers,
        products, regions, and trends. Use for any numerical or analytical query.
  - tool_spec:
      type: cortex_search
      name: knowledge_search
      description: >
        Searches company knowledge base for policies, procedures, product
        documentation, and FAQs. Use for any question about how things work,
        what the rules are, or how to do something.
tool_resources:
  sales_analyst:
    semantic_view: CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.SALES_ANALYTICS_SV
    execution_environment:
      type: warehouse
      warehouse: CORTEX_SA_DEMO_WH
  knowledge_search:
    name: CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC
    max_results: 5
$$;

-- Verify
SHOW AGENTS IN SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;


/*-----------------------------------------------------------------------------
  STEP 2: Test routing — Analytics questions go to Analyst
-----------------------------------------------------------------------------*/

-- This should route to sales_analyst tool
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.ENTERPRISE_ASSISTANT_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is our total revenue by product?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';


/*-----------------------------------------------------------------------------
  STEP 3: Test routing — Knowledge questions go to Search
-----------------------------------------------------------------------------*/

-- This should route to knowledge_search tool
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.ENTERPRISE_ASSISTANT_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is our remote work policy? How many days do I need to be in office?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';


/*-----------------------------------------------------------------------------
  STEP 4: Test routing — Security/Operations questions
-----------------------------------------------------------------------------*/

-- This should route to knowledge_search tool
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.ENTERPRISE_ASSISTANT_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is the response time SLA for a P1 incident?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';


/*-----------------------------------------------------------------------------
  STEP 5: Test complex question — May use both tools
-----------------------------------------------------------------------------*/

-- This could use analyst for customer data + search for discount policy
WITH RESP AS (
  SELECT TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.ENTERPRISE_ASSISTANT_AGENT',
    $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "Who is our biggest customer and what discount level would they qualify for based on their volume?"}]}] }$$,
    TRUE)) AS R
)
SELECT f.value:text::STRING AS ANSWER FROM RESP, LATERAL FLATTEN(input => R:content) f WHERE f.value:type = 'text';


/*-----------------------------------------------------------------------------
  STEP 6: Demo in Snowflake Intelligence (CoWork)
  
  LIVE DEMO STEPS:
  1. Navigate to Snowflake Intelligence (CoWork) in the left sidebar
  2. The ENTERPRISE_ASSISTANT_AGENT appears in available agents
  3. Ask a mix of questions to show intelligent routing:
     - "What was our Q1 revenue?" (→ Analyst)
     - "How many PTO days do I have?" (→ Search)
     - "Which region is growing fastest?" (→ Analyst)
     - "What compliance frameworks does DataVault support?" (→ Search)
     - "How much discount can I offer our top customer?" (→ Both!)
  4. Show multi-turn: follow up on a previous answer
  5. Show the thread persisting context across turns
-----------------------------------------------------------------------------*/

-- ARCHITECTURE RECAP:
--
-- ONE AGENT handles everything:
--
--   User: "What was total revenue last month?"
--     → Agent routes to Cortex Analyst
--     → Semantic View translates to SQL
--     → Warehouse executes query
--     → Agent formats response with numbers
--
--   User: "What's our data retention policy?"
--     → Agent routes to Cortex Search
--     → Hybrid search finds relevant document
--     → Agent summarizes the policy
--
--   User: "What discount can I give Acme Corp based on their spending?"
--     → Agent uses Analyst to find Acme's total spend
--     → Agent uses Search to find discount authorization matrix
--     → Agent synthesizes: "Acme spent $X, qualifying for Y% discount per policy"
--
-- This is the power of Cortex Agents: unified access to ALL enterprise data.
