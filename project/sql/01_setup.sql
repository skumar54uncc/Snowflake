-- Advisor Workflow Optimization Engine
-- Step 2: Snowflake setup

CREATE DATABASE IF NOT EXISTS LPL_WORKFLOW;
CREATE SCHEMA IF NOT EXISTS LPL_WORKFLOW.ANALYTICS;

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE TABLE RAW_TASKS (
  advisor_id STRING,
  task_type STRING,
  task_start_time TIMESTAMP_TZ,
  task_end_time TIMESTAMP_TZ,
  task_status STRING,
  client_id STRING,
  region STRING,
  channel STRING,
  load_ts TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE CLEAN_TASKS (
  advisor_id STRING,
  task_type STRING,
  task_start_time TIMESTAMP_TZ,
  task_end_time TIMESTAMP_TZ,
  task_status STRING,
  client_id STRING,
  region STRING,
  channel STRING,
  task_duration_minutes FLOAT,
  delay_flag NUMBER(1,0),
  failure_flag NUMBER(1,0),
  process_date DATE,
  load_ts TIMESTAMP_TZ
);

CREATE OR REPLACE TABLE TASK_METRICS (
  metric_date DATE,
  avg_task_duration FLOAT,
  tasks_per_advisor FLOAT,
  failure_rate FLOAT,
  delay_rate FLOAT,
  automation_rate FLOAT,
  computed_ts TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE INSIGHTS (
  metric_date DATE,
  insight_type STRING,
  insight_text STRING,
  severity STRING,
  created_ts TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE FINAL_WORKFLOW_METRICS (
  metric_date DATE,
  region STRING,
  task_type STRING,
  avg_task_duration FLOAT,
  tasks_per_advisor FLOAT,
  failure_rate FLOAT,
  delay_rate FLOAT,
  automation_rate FLOAT,
  computed_ts TIMESTAMP_TZ DEFAULT CURRENT_TIMESTAMP()
);
