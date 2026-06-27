/*=============================================================================
  USE CASE 2: CORTEX SEARCH — Enterprise Knowledge Retrieval & RAG
  
  Enterprise Value: Employees search company policies, product documentation,
  and internal guides using natural language. Cortex Search provides managed
  hybrid search (semantic + keyword) with automatic index refresh.
  Combined with AI_COMPLETE for grounded, cited answers (RAG pattern).
  
  Components:
    - CREATE CORTEX SEARCH SERVICE: Build a managed search index
    - SEARCH_PREVIEW: Query the index from SQL
    - AI_COMPLETE: Generate grounded answers from retrieved documents (RAG)
=============================================================================*/

USE WAREHOUSE CORTEX_SA_DEMO_WH;
USE SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: CREATE CORTEX SEARCH SERVICE — Index the knowledge base
  
  Key parameters:
  - ON: The text column to search over
  - ATTRIBUTES: Columns available for filtering results
  - WAREHOUSE: Used for index creation and refreshes
  - TARGET_LAG: How fresh the index stays relative to source data
  - AS: Source query defining what gets indexed
-----------------------------------------------------------------------------*/
CREATE OR REPLACE CORTEX SEARCH SERVICE KNOWLEDGE_SEARCH_SVC
  ON content
  ATTRIBUTES category, department
  WAREHOUSE = CORTEX_SA_DEMO_WH
  TARGET_LAG = '1 hour'
  AS (
    SELECT
        doc_id,
        title,
        category,
        department,
        content,
        last_updated
    FROM CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_BASE
  );

-- Verify the service was created
SHOW CORTEX SEARCH SERVICES IN SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;


/*-----------------------------------------------------------------------------
  STEP 2: SEARCH_PREVIEW — Query the search service from SQL
  Demonstrates hybrid search with natural language queries.
-----------------------------------------------------------------------------*/

-- Query 1: Simple knowledge search — "What is our PTO policy?"
SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
  '{
    "query": "How many PTO days do employees get per year?",
    "columns": ["title", "content", "category"],
    "limit": 3
  }'
) AS SEARCH_RESULTS;


-- Query 2: Filtered search — Only HR policies
SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
  '{
    "query": "remote work requirements and office days",
    "columns": ["title", "content", "department"],
    "filter": {"@eq": {"category": "HR Policy"}},
    "limit": 3
  }'
) AS SEARCH_RESULTS;


-- Query 3: Technical documentation search
SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
  '{
    "query": "What file size limit does CloudSync support?",
    "columns": ["title", "content", "category"],
    "filter": {"@eq": {"category": "Product Documentation"}},
    "limit": 2
  }'
) AS SEARCH_RESULTS;


-- Query 4: Security policy search
SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
  '{
    "query": "incident response time SLA for critical outages",
    "columns": ["title", "content", "department"],
    "filter": {"@eq": {"department": "Information Security"}},
    "limit": 2
  }'
) AS SEARCH_RESULTS;


/*-----------------------------------------------------------------------------
  STEP 3: RAG PATTERN — Search + AI_COMPLETE for grounded answers
  Retrieve relevant documents, then use them as context for LLM generation.
  This is the enterprise chatbot pattern.
-----------------------------------------------------------------------------*/

-- RAG Example 1: Employee question about expense policy
WITH SEARCH_RESULTS AS (
    SELECT PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
            '{
                "query": "What is the meal per diem for international travel?",
                "columns": ["title", "content"],
                "limit": 3
            }'
        )
    ) AS RESULTS
),
CONTEXT_DOCS AS (
    SELECT LISTAGG(
        '[Source: ' || r.value:title::STRING || '] ' || r.value:content::STRING,
        ' | '
    ) AS COMBINED_CONTEXT
    FROM SEARCH_RESULTS, LATERAL FLATTEN(input => RESULTS:results) r
)
SELECT SNOWFLAKE.CORTEX.AI_COMPLETE(
    'mistral-large2',
    'You are a helpful company assistant. Answer the question based ONLY on the provided sources. Cite your sources in brackets. If the answer is not in the sources, say so.\n\nSOURCES:\n'
    || COMBINED_CONTEXT
    || '\n\nQUESTION: What is the meal per diem for international travel?\nANSWER:'
) AS RAG_ANSWER
FROM CONTEXT_DOCS;


-- RAG Example 2: Manager asking about discount authority
WITH SEARCH_RESULTS AS (
    SELECT PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
            '{
                "query": "How much discount can a sales manager authorize?",
                "columns": ["title", "content"],
                "limit": 3
            }'
        )
    ) AS RESULTS
),
CONTEXT_DOCS AS (
    SELECT LISTAGG(
        '[Source: ' || r.value:title::STRING || '] ' || r.value:content::STRING,
        ' | '
    ) AS COMBINED_CONTEXT
    FROM SEARCH_RESULTS, LATERAL FLATTEN(input => RESULTS:results) r
)
SELECT SNOWFLAKE.CORTEX.AI_COMPLETE(
    'mistral-large2',
    'You are a helpful company assistant. Answer based ONLY on the provided sources. Be specific with numbers and percentages. Cite sources.\n\nSOURCES:\n'
    || COMBINED_CONTEXT
    || '\n\nQUESTION: How much discount can a sales manager authorize without escalation?\nANSWER:'
) AS RAG_ANSWER
FROM CONTEXT_DOCS;


-- RAG Example 3: New hire question about onboarding
WITH SEARCH_RESULTS AS (
    SELECT PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            'CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC',
            '{
                "query": "What is the standard onboarding timeline for new customers?",
                "columns": ["title", "content"],
                "limit": 3
            }'
        )
    ) AS RESULTS
),
CONTEXT_DOCS AS (
    SELECT LISTAGG(
        '[Source: ' || r.value:title::STRING || '] ' || r.value:content::STRING,
        ' | '
    ) AS COMBINED_CONTEXT
    FROM SEARCH_RESULTS, LATERAL FLATTEN(input => RESULTS:results) r
)
SELECT SNOWFLAKE.CORTEX.AI_COMPLETE(
    'mistral-large2',
    'You are a helpful company assistant. Answer based ONLY on sources provided. Include specific timelines and criteria. Cite sources.\n\nSOURCES:\n'
    || COMBINED_CONTEXT
    || '\n\nQUESTION: What is our standard customer onboarding process and timeline?\nANSWER:'
) AS RAG_ANSWER
FROM CONTEXT_DOCS;


-- KEY INSIGHT:
-- Cortex Search provides:
-- 1. MANAGED hybrid search (semantic + keyword) — no embedding pipeline to build
-- 2. Automatic index refresh via TARGET_LAG — always up to date
-- 3. Attribute-based filtering (category, department) for precise results
-- 4. Low-latency serving — sub-second query response
-- 5. Combined with AI_COMPLETE, you get a full RAG system in pure SQL
--
-- In production, this powers:
-- - Internal knowledge chatbots
-- - Customer support search
-- - Document discovery in Cortex Agents
