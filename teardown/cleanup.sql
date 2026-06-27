/*=============================================================================
  TEARDOWN — Clean up all demo objects
  Run this script when you are done with the demo.
=============================================================================*/

USE ROLE ACCOUNTADMIN;

-- Drop the Cortex Search Service first (before dropping the database)
DROP CORTEX SEARCH SERVICE IF EXISTS CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE.KNOWLEDGE_SEARCH_SVC;

-- Drop the entire database (removes tables, semantic views, agents)
DROP DATABASE IF EXISTS CORTEX_SEARCH_ANALYST_DEMO;

-- Drop the demo warehouse
DROP WAREHOUSE IF EXISTS CORTEX_SA_DEMO_WH;

-- Done! All demo objects have been removed.
