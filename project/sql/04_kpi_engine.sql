-- Step 4: KPI engine

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

INSERT OVERWRITE INTO TASK_METRICS
WITH daily AS (
  SELECT
    process_date AS metric_date,
    COUNT(*) AS total_tasks,
    COUNT(DISTINCT advisor_id) AS advisors,
    AVG(task_duration_minutes)::FLOAT AS avg_task_duration,
    AVG(failure_flag)::FLOAT AS failure_rate,
    AVG(delay_flag)::FLOAT AS delay_rate,
    AVG(IFF(channel = 'automated', 1, 0))::FLOAT AS automation_rate
  FROM CLEAN_TASKS
  GROUP BY process_date
)
SELECT
  metric_date,
  avg_task_duration,
  (total_tasks / NULLIF(advisors, 0))::FLOAT AS tasks_per_advisor,
  failure_rate,
  delay_rate,
  automation_rate,
  CURRENT_TIMESTAMP() AS computed_ts
FROM daily;

SELECT * FROM TASK_METRICS ORDER BY metric_date DESC LIMIT 10;
