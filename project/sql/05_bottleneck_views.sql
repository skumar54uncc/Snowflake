-- Step 5: bottleneck detection views

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE VIEW VW_SLOW_TASKS AS
SELECT
  advisor_id,
  client_id,
  task_type,
  region,
  channel,
  task_status,
  task_start_time,
  task_end_time,
  task_duration_minutes,
  delay_flag,
  failure_flag
FROM CLEAN_TASKS
QUALIFY ROW_NUMBER() OVER (ORDER BY task_duration_minutes DESC) <= 200;

CREATE OR REPLACE VIEW VW_TASK_BY_TYPE AS
SELECT
  process_date,
  task_type,
  COUNT(*) AS task_count,
  AVG(task_duration_minutes)::FLOAT AS avg_duration_minutes,
  AVG(delay_flag)::FLOAT AS delay_rate,
  AVG(failure_flag)::FLOAT AS failure_rate
FROM CLEAN_TASKS
GROUP BY process_date, task_type;

CREATE OR REPLACE VIEW VW_REGION_PERFORMANCE AS
SELECT
  process_date,
  region,
  COUNT(*) AS task_count,
  AVG(task_duration_minutes)::FLOAT AS avg_duration_minutes,
  AVG(delay_flag)::FLOAT AS delay_rate,
  AVG(failure_flag)::FLOAT AS failure_rate
FROM CLEAN_TASKS
GROUP BY process_date, region;
