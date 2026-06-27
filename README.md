# Cortex Analyst & Cortex Search — Enterprise Demo

## Session Title

**Bridging Structured & Unstructured Data with Snowflake Cortex Analyst and Cortex Search**

## Abstract

This 1-hour hands-on session demonstrates how Snowflake's Cortex Analyst and Cortex Search services enable enterprise users to interact with both structured data (sales, products) and unstructured knowledge (policies, documentation) through natural language. We showcase three progressive use cases: accurate text-to-SQL analytics via Cortex Analyst, intelligent document retrieval with Cortex Search, and a unified Cortex Agent that seamlessly routes between both — delivering a complete enterprise intelligence experience accessible in Snowflake Intelligence (CoWork).

---

## Prerequisites

| Requirement | Details |
|-------------|---------|
| Snowflake Account | Enterprise or Business Critical edition |
| Cross-Region Inference | Enabled (`ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION'`) |
| Role | ACCOUNTADMIN (for setup) or role with `CORTEX_USER` database role |
| Warehouse | XS warehouse sufficient for demo |
| Region | AWS US East/West recommended for full Cortex Search + Analyst availability |

---

## Session Agenda (60 minutes)

| Time | Topic | Folder |
|------|-------|--------|
| 0:00 - 0:05 | Introduction — Why Cortex Analyst + Cortex Search? | — |
| 0:05 - 0:12 | Environment Setup (DB, tables, data load) | `00-setup/` |
| 0:12 - 0:30 | **Use Case 1**: Cortex Analyst — Natural Language to SQL | `01-cortex-analyst/` |
| 0:30 - 0:48 | **Use Case 2**: Cortex Search — Enterprise Knowledge RAG | `02-cortex-search/` |
| 0:48 - 0:57 | **Use Case 3**: Unified Agent — Structured + Unstructured | `03-combined-agent/` |
| 0:57 - 1:00 | Wrap-up, Architecture Recap & Q&A | — |

---

## Use Cases Overview

### 1. Cortex Analyst — Natural Language to SQL
**Services**: Semantic View + Cortex Agent (cortex_analyst_text_to_sql tool)

Business users ask questions like "What was total revenue by region in March?" and get accurate SQL generated from the semantic model, executed on a warehouse, with results returned conversationally. No SQL knowledge required.

**Key Features:**
- Semantic View defines business logic (metrics, dimensions, relationships)
- Verified queries improve accuracy
- Synonyms enable natural phrasing ("revenue" = "sales" = "amount")
- Multi-turn conversations via threads

### 2. Cortex Search — Enterprise Knowledge Retrieval & RAG
**Services**: Cortex Search Service + AI_COMPLETE

A managed hybrid search service indexes unstructured enterprise content (policies, product docs, FAQs). Employees search in natural language and get grounded, cited answers via RAG — combining retrieval with LLM generation.

**Key Features:**
- Hybrid search (semantic + keyword) with no infrastructure to manage
- Attribute-based filtering (category, department)
- Automatic index refresh via TARGET_LAG
- SEARCH_PREVIEW function for SQL-based querying

### 3. Unified Agent — Structured + Unstructured Intelligence
**Services**: Cortex Agent with both Analyst and Search tools

A single agent that intelligently routes: numbers/analytics questions go to Cortex Analyst, policy/knowledge questions go to Cortex Search. Accessible in Snowflake Intelligence (CoWork).

---

## How to Run

1. Open a Snowflake Worksheet or use Cortex Code CLI
2. Execute `00-setup/01_create_database_and_data.sql`
3. Run each use case script (01, 02, 03) sequentially
4. When done, run `teardown/cleanup.sql`

---

## Architecture

```
┌──────────────────────────────────────────────────────────────┐
│               USER (Natural Language Question)                 │
└───────────────────────────┬──────────────────────────────────┘
                            │
                            ▼
┌──────────────────────────────────────────────────────────────┐
│                     CORTEX AGENT                              │
│              (Orchestration + Reasoning)                       │
├──────────────────────┬───────────────────────────────────────┤
│                      │                                        │
│  ┌───────────────────▼───────────┐  ┌───────────────────────┐│
│  │     CORTEX ANALYST            │  │    CORTEX SEARCH       ││
│  │  (Text-to-SQL via Semantic    │  │  (Hybrid retrieval     ││
│  │   View + Warehouse Exec)      │  │   over unstructured    ││
│  │                               │  │   content)             ││
│  │  "What was Q1 revenue?"       │  │  "What is our PTO     ││
│  │  → SQL → Results              │  │   policy?" → Docs     ││
│  └───────────────────────────────┘  └───────────────────────┘│
│                                                               │
├───────────────────────────────────────────────────────────────┤
│                    SNOWFLAKE DATA LAYER                        │
│                                                               │
│  ┌─────────────────────┐    ┌────────────────────────┐       │
│  │ Structured Tables    │    │ Unstructured Docs       │       │
│  │ (Sales, Products)    │    │ (Policies, FAQs, Guides)│       │
│  └─────────────────────┘    └────────────────────────┘       │
└───────────────────────────────────────────────────────────────┘
```

---

## Dataset Summary

| Table | Rows | Purpose |
|-------|------|---------|
| `SALES_ORDERS` | 20 | Structured sales transactions |
| `PRODUCT_CATALOG` | 10 | Product reference data |
| `KNOWLEDGE_BASE` | 15 | Unstructured enterprise documents |

---

## Key Talking Points

- **Cortex Analyst** solves text-to-SQL accurately via semantic models (not just schema)
- **Cortex Search** is a managed hybrid search — no vector DB, no embedding pipeline to build
- **Combined Agent** = one interface for all enterprise data, structured or unstructured
- **Governed** by Snowflake RBAC — same privilege model as tables and views
- **No infrastructure** — fully managed services, no GPUs, no vector indexes to maintain
- **Auto-refreshing** — Cortex Search stays in sync with source data via TARGET_LAG
