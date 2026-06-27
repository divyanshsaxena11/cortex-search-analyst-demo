/*=============================================================================
  CORTEX ANALYST & SEARCH DEMO — SETUP SCRIPT
  Creates database, schema, warehouse, and loads synthetic enterprise data.
=============================================================================*/

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE DATABASE CORTEX_SEARCH_ANALYST_DEMO;
CREATE OR REPLACE SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;

CREATE OR REPLACE WAREHOUSE CORTEX_SA_DEMO_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

USE WAREHOUSE CORTEX_SA_DEMO_WH;
USE SCHEMA CORTEX_SEARCH_ANALYST_DEMO.ENTERPRISE;

GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

/*-----------------------------------------------------------------------------
  TABLE 1: SALES_ORDERS
  Structured sales transaction data for Cortex Analyst use case.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE SALES_ORDERS (
    ORDER_ID        INT,
    CUSTOMER_NAME   VARCHAR(100),
    PRODUCT_NAME    VARCHAR(100),
    REGION          VARCHAR(50),
    AMOUNT          DECIMAL(10,2),
    QUANTITY        INT,
    ORDER_DATE      DATE,
    STATUS          VARCHAR(20)
);

INSERT INTO SALES_ORDERS VALUES
(5001, 'Acme Corp', 'CloudSync Pro', 'North America', 24500.00, 50, '2024-01-15', 'Completed'),
(5002, 'TechFlow Inc', 'DataVault Enterprise', 'North America', 89000.00, 25, '2024-01-22', 'Completed'),
(5003, 'EuroTech GmbH', 'CloudSync Pro', 'Europe', 18200.00, 40, '2024-02-03', 'Completed'),
(5004, 'Pacific Solutions', 'LogiTrack Suite', 'Asia Pacific', 45000.00, 15, '2024-02-10', 'Completed'),
(5005, 'Nordic Analytics', 'DataVault Enterprise', 'Europe', 67500.00, 18, '2024-02-18', 'Completed'),
(5006, 'Acme Corp', 'LogiTrack Suite', 'North America', 32000.00, 10, '2024-03-01', 'Completed'),
(5007, 'SouthStar Ltd', 'CloudSync Pro', 'Asia Pacific', 15800.00, 35, '2024-03-05', 'Completed'),
(5008, 'GlobalBank', 'DataVault Enterprise', 'North America', 125000.00, 50, '2024-03-12', 'Completed'),
(5009, 'MedTech Solutions', 'CloudSync Pro', 'Europe', 29400.00, 60, '2024-03-15', 'Completed'),
(5010, 'RetailMax', 'LogiTrack Suite', 'North America', 55000.00, 20, '2024-03-20', 'Pending'),
(5011, 'Tokyo Dynamics', 'DataVault Enterprise', 'Asia Pacific', 78000.00, 22, '2024-03-25', 'Completed'),
(5012, 'BerlinTech', 'CloudSync Pro', 'Europe', 21000.00, 45, '2024-04-02', 'Completed'),
(5013, 'Acme Corp', 'DataVault Enterprise', 'North America', 95000.00, 30, '2024-04-10', 'Completed'),
(5014, 'AussieTrade', 'LogiTrack Suite', 'Asia Pacific', 38500.00, 12, '2024-04-15', 'Pending'),
(5015, 'FrenchRetail', 'CloudSync Pro', 'Europe', 16500.00, 32, '2024-04-20', 'Completed'),
(5016, 'TechFlow Inc', 'LogiTrack Suite', 'North America', 42000.00, 14, '2024-04-25', 'Completed'),
(5017, 'Singapore Hub', 'DataVault Enterprise', 'Asia Pacific', 82000.00, 28, '2024-05-01', 'Completed'),
(5018, 'Nordic Analytics', 'CloudSync Pro', 'Europe', 27300.00, 55, '2024-05-08', 'Completed'),
(5019, 'GlobalBank', 'CloudSync Pro', 'North America', 35000.00, 70, '2024-05-15', 'Pending'),
(5020, 'MedTech Solutions', 'DataVault Enterprise', 'Europe', 71000.00, 20, '2024-05-20', 'Completed');


/*-----------------------------------------------------------------------------
  TABLE 2: PRODUCT_CATALOG
  Product reference data with pricing and categories.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE PRODUCT_CATALOG (
    PRODUCT_ID      INT,
    PRODUCT_NAME    VARCHAR(100),
    CATEGORY        VARCHAR(50),
    UNIT_PRICE      DECIMAL(10,2),
    LAUNCH_DATE     DATE,
    DESCRIPTION     VARCHAR(500)
);

INSERT INTO PRODUCT_CATALOG VALUES
(101, 'CloudSync Pro', 'Collaboration', 490.00, '2022-06-01', 'Real-time file synchronization and team collaboration platform with conflict resolution and offline support.'),
(102, 'DataVault Enterprise', 'Data Governance', 3500.00, '2021-03-15', 'Enterprise data governance platform with automated compliance, lineage tracking, and sensitive data classification.'),
(103, 'LogiTrack Suite', 'Supply Chain', 2800.00, '2023-01-10', 'AI-powered logistics and supply chain management with predictive delivery and route optimization.'),
(104, 'SecureAuth Plus', 'Security', 1200.00, '2023-08-20', 'Multi-factor authentication and identity management solution with SSO and adaptive risk-based authentication.'),
(105, 'AnalyticsPro', 'Business Intelligence', 1800.00, '2022-11-01', 'Self-service analytics platform with customizable dashboards, natural language queries, and embedded BI.'),
(106, 'DevOps Accelerator', 'Developer Tools', 950.00, '2024-01-15', 'CI/CD pipeline automation with integrated testing, deployment orchestration, and observability.'),
(107, 'CustomerAI', 'CRM', 2200.00, '2023-05-10', 'AI-powered CRM with predictive lead scoring, churn prediction, and automated engagement workflows.'),
(108, 'ComplianceHub', 'Regulatory', 4200.00, '2022-09-01', 'Automated regulatory compliance monitoring with real-time alerts, audit trails, and reporting.'),
(109, 'EdgeCompute', 'Infrastructure', 3100.00, '2024-03-01', 'Edge computing platform for IoT workloads with real-time processing and low-latency data streaming.'),
(110, 'TalentSync', 'HR Tech', 1500.00, '2023-07-15', 'AI-driven talent management with skills matching, performance analytics, and succession planning.');


/*-----------------------------------------------------------------------------
  TABLE 3: KNOWLEDGE_BASE
  Unstructured enterprise documents for Cortex Search use case.
  Includes company policies, product FAQs, and technical documentation.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE KNOWLEDGE_BASE (
    DOC_ID      VARCHAR(20),
    TITLE       VARCHAR(200),
    CATEGORY    VARCHAR(50),
    DEPARTMENT  VARCHAR(50),
    CONTENT     VARCHAR(5000),
    LAST_UPDATED DATE
);

INSERT INTO KNOWLEDGE_BASE VALUES
('KB-001', 'Employee PTO and Leave Policy', 'HR Policy', 'Human Resources',
 'All full-time employees accrue 20 days of paid time off (PTO) per calendar year, prorated for partial years. PTO accrues at a rate of 1.67 days per month. Unused PTO may be carried over up to a maximum of 5 days into the next calendar year. Employees must submit PTO requests at least 5 business days in advance for planned absences. For unplanned absences (illness), employees should notify their manager before the start of business. After 5 consecutive sick days, a doctors note is required. Parental leave is 16 weeks fully paid for primary caregivers and 8 weeks for secondary caregivers. Bereavement leave is 5 days for immediate family and 3 days for extended family.',
 '2024-01-15'),

('KB-002', 'Remote Work and Hybrid Policy', 'HR Policy', 'Human Resources',
 'Our company operates on a hybrid model. Employees are expected to work from the office a minimum of 2 days per week (Tuesday and Thursday are anchor days). Remote work is permitted for the remaining days with manager approval. Fully remote positions are available for specific roles and require VP-level approval. Remote employees must maintain a dedicated workspace with reliable internet (minimum 50 Mbps). All remote workers must be available during core hours (10 AM - 3 PM in their local timezone). Equipment stipend of $1,500 is provided for home office setup upon hire.',
 '2024-02-01'),

('KB-003', 'Data Security and Classification Policy', 'Security', 'Information Security',
 'All company data must be classified into one of four categories: Public, Internal, Confidential, and Restricted. Public data may be shared externally without approval. Internal data is for employees only and requires no special handling. Confidential data (customer PII, financial records, trade secrets) must be encrypted at rest and in transit, accessed only on a need-to-know basis, and never stored on personal devices. Restricted data (credentials, encryption keys, security configurations) requires multi-factor authentication for access and must be stored only in approved vaults. Data breaches must be reported to security@company.com within 1 hour of discovery. Annual security training is mandatory for all employees.',
 '2024-03-01'),

('KB-004', 'Expense Reimbursement Policy', 'Finance', 'Finance',
 'Employees may submit expense reports for business-related costs within 30 days of the expense. Pre-approval is required for expenses exceeding $500. Travel expenses: Economy class airfare for flights under 6 hours, business class for longer flights. Hotel costs capped at $250/night domestic, $350/night international. Meal per diem: $75/day domestic, $100/day international. Mileage reimbursement: $0.67/mile for personal vehicle use. All expenses must include receipts. Reports are processed within 5 business days of approval. Corporate card statements reconcile monthly. Non-compliant expenses will be deducted from payroll.',
 '2024-01-20'),

('KB-005', 'CloudSync Pro - Technical FAQ', 'Product Documentation', 'Engineering',
 'Q: What is the maximum file size supported by CloudSync Pro? A: Individual files up to 50GB are supported. For larger files, use the chunked upload API. Q: How does conflict resolution work? A: CloudSync uses operational transformation (OT) for real-time conflict resolution. When two users edit simultaneously, changes are merged automatically. If automatic merge fails, the user is prompted to resolve manually. Q: What platforms are supported? A: Windows 10+, macOS 12+, Linux (Ubuntu 20.04+), iOS 15+, Android 12+. Web access via Chrome, Firefox, Safari, Edge. Q: What is the sync frequency? A: Real-time sync for active files, batch sync every 5 minutes for background changes. Q: Is end-to-end encryption supported? A: Yes, AES-256 encryption at rest, TLS 1.3 in transit. Optional client-side encryption with customer-managed keys.',
 '2024-04-01'),

('KB-006', 'DataVault Enterprise - Technical FAQ', 'Product Documentation', 'Engineering',
 'Q: What compliance frameworks does DataVault support? A: SOC2 Type II, HIPAA, GDPR, CCPA, PCI-DSS, ISO 27001, and FedRAMP Moderate. Q: How does automated data lineage work? A: DataVault traces data from source to consumption using metadata extraction from SQL queries, ETL jobs, and API calls. Lineage graphs update in real-time. Q: What is the maximum dataset size? A: No theoretical limit. Tested with datasets up to 500TB across 10,000+ tables. Q: How are sensitive data columns detected? A: Machine learning classifiers scan column names, data patterns, and sampling to detect PII, PHI, and financial data with 98% accuracy. Q: What databases are supported for lineage? A: Snowflake, PostgreSQL, MySQL, Oracle, SQL Server, BigQuery, Redshift, Databricks.',
 '2024-04-15'),

('KB-007', 'Sales Discount Authorization Matrix', 'Sales Policy', 'Sales',
 'Discount authority is tiered by role: Account Executives may offer up to 10% discount without approval. Sales Managers may authorize up to 20% discount. Regional VPs may authorize up to 30% discount. Discounts above 30% require CEO approval and finance review. Volume discounts: 50-99 licenses = 5% automatic, 100-499 licenses = 10% automatic, 500+ licenses = 15% automatic plus negotiable additional discount. Annual contracts receive 5% discount over monthly billing. Multi-year commitments (3+ years): additional 10% discount. All discounts must be documented in Salesforce with justification. Promotional pricing must be pre-approved by marketing and finance.',
 '2024-02-15'),

('KB-008', 'Incident Response Procedure', 'Security', 'Information Security',
 'Severity levels and response times: P1 (Critical) - Complete service outage affecting all customers. Response: 15 minutes. Resolution target: 4 hours. Requires war room activation and executive notification. P2 (High) - Major feature unavailable, no workaround. Response: 1 hour. Resolution target: 8 hours. Requires team lead notification. P3 (Medium) - Feature degraded, workaround available. Response: 4 hours. Resolution target: 48 hours. P4 (Low) - Minor issue, cosmetic or documentation. Response: 24 hours. Resolution target: 5 business days. All incidents must be logged in PagerDuty. Post-mortems required for P1 and P2 within 48 hours of resolution. Blameless culture - focus on systemic improvements, not individual fault.',
 '2024-03-10'),

('KB-009', 'Customer Onboarding Process', 'Operations', 'Customer Success',
 'Standard onboarding timeline: Week 1 - Kickoff call, requirement gathering, environment provisioning. Week 2 - Data migration planning, SSO/SAML configuration, admin training. Weeks 3-4 - Data migration execution, integration setup, user acceptance testing. Weeks 5-6 - End-user training (up to 3 sessions), go-live support, success metrics definition. Enterprise customers (100+ users) receive a dedicated Customer Success Manager. Technical Account Manager assigned for deals over $200K ARR. Onboarding completion criteria: 80% user activation within 30 days, at least one workflow automated, admin trained on all modules. Escalation path: CSM -> Director of CS -> VP Customer Success.',
 '2024-03-20'),

('KB-010', 'Annual Performance Review Process', 'HR Policy', 'Human Resources',
 'Performance reviews are conducted annually in April. Timeline: Self-assessment due April 7. Manager review due April 14. Calibration sessions April 15-18 (ensures consistency across teams). Employee 1:1 discussions April 22-30. Rating scale: 1 (Below Expectations), 2 (Partially Meets), 3 (Meets Expectations), 4 (Exceeds), 5 (Exceptional). Ratings of 1 or 2 trigger a Performance Improvement Plan (PIP) of 60 days. Compensation adjustments: Merit pool is 4% of total compensation. Distribution: Rating 5 receives 7-10% increase, Rating 4 receives 5-7%, Rating 3 receives 3-5%, Ratings 1-2 receive 0%. Equity refresh grants are separate and based on performance + retention risk. Promotion nominations require VP sponsorship and calibration committee approval.',
 '2024-04-01'),

('KB-011', 'IT Equipment and Software Requests', 'Operations', 'IT',
 'Standard laptop options: MacBook Pro 14-inch (M3 Pro, 18GB RAM) for engineering and design roles. Dell Latitude 5540 for business roles. Refresh cycle is every 3 years. Additional monitors (up to 2 external displays) available upon request. Software requests: Submit via ServiceNow. Standard approvals (Slack, Zoom, Office 365) are automatic. Restricted software (admin tools, security software) requires manager + IT Security approval within 2 business days. Development tools (IDE licenses, cloud subscriptions) approved by engineering manager. Budget ownership: IT covers standard equipment. Department budgets cover specialized tools. Personal device use requires MDM enrollment and security compliance.',
 '2024-02-20'),

('KB-012', 'LogiTrack Suite - Integration Guide', 'Product Documentation', 'Engineering',
 'LogiTrack Suite offers REST APIs and webhooks for integration with external systems. Supported ERP integrations: SAP S/4HANA, Oracle NetSuite, Microsoft Dynamics 365. Warehouse Management: Manhattan Associates, Blue Yonder, Infor WMS. Carrier integrations: FedEx, UPS, DHL, USPS via pre-built connectors. Custom carrier integration via webhook API. API rate limits: Standard tier - 100 requests/minute. Enterprise tier - 1000 requests/minute. Burst allowance: 2x for 30 seconds. Authentication: OAuth 2.0 with JWT tokens. Webhook delivery: At-least-once semantics with retry (3 attempts, exponential backoff). Data format: JSON for REST, Protocol Buffers for streaming endpoints.',
 '2024-05-01'),

('KB-013', 'Company Travel Policy', 'Finance', 'Finance',
 'All business travel must be pre-approved via Concur. Domestic travel requires manager approval. International travel requires VP approval at least 2 weeks in advance. Booking: Use corporate travel portal (Navan) for flights and hotels. Flights should be booked 14+ days in advance when possible. Preferred airlines: United, Delta, American (for loyalty program alignment). Hotel chains: Marriott, Hilton, Hyatt preferred. Rental cars: Enterprise/National only. Travel class: Economy for flights under 6 hours. Premium economy for 6-10 hours. Business class for 10+ hours or overnight flights. First class not permitted except with CEO exception. Weekend travel: If travel requires a Saturday night stay and total cost is lower, the employee may expense a personal day at destination.',
 '2024-01-25'),

('KB-014', 'Data Retention and Deletion Policy', 'Security', 'Legal',
 'Data retention periods by category: Customer transaction data - 7 years (regulatory requirement). Customer PII - Duration of contract + 2 years, then deletion within 30 days. Employee records - Duration of employment + 7 years. Marketing data - 3 years from last interaction. System logs - 90 days in hot storage, 1 year in cold storage. Backup tapes - 1 year rotation. Deletion process: Automated purge jobs run monthly. Manual deletion requests (GDPR/CCPA) processed within 30 days. Deletion certificates issued upon request. Legal holds override all retention policies - data under hold must NOT be deleted regardless of retention schedule. Audit: Annual audit of data retention compliance by internal audit team.',
 '2024-03-15'),

('KB-015', 'Engineering On-Call Rotation', 'Operations', 'Engineering',
 'On-call rotation: Each team maintains a primary and secondary on-call engineer. Rotation period: 1 week (Monday 9 AM to following Monday 9 AM). Primary on-call must respond to pages within 15 minutes during business hours, 30 minutes after hours. Secondary activates if primary does not acknowledge within escalation window. Compensation: $500/week flat on-call stipend. Additional $200 per after-hours incident responded to. On-call engineers should not be assigned sprint work exceeding 50% capacity during their rotation week. Handoff: Friday sync meeting between outgoing and incoming on-call. Document active incidents, known issues, and any pending maintenance windows. Tools: PagerDuty for alerting, Slack #incidents for coordination, Statuspage for external communication.',
 '2024-04-10');


-- Verify data loaded
SELECT 'SALES_ORDERS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM SALES_ORDERS
UNION ALL
SELECT 'PRODUCT_CATALOG', COUNT(*) FROM PRODUCT_CATALOG
UNION ALL
SELECT 'KNOWLEDGE_BASE', COUNT(*) FROM KNOWLEDGE_BASE;
