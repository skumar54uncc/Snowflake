-- Step 8: final output table

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

INSERT OVERWRITE INTO FINAL_WORKFLOW_METRICS
WITH by_slice AS (
  SELECT
    process_date AS metric_date,
    region,
    task_type,
    COUNT(*) AS total_tasks,
    COUNT(DISTINCT advisor_id) AS advisors,
    AVG(task_duration_minutes)::FLOAT AS avg_task_duration,
    AVG(failure_flag)::FLOAT AS failure_rate,
    AVG(delay_flag)::FLOAT AS delay_rate,
    AVG(IFF(channel = 'automated', 1, 0))::FLOAT AS automation_rate
  FROM CLEAN_TASKS
  GROUP BY process_date, region, task_type
)
SELECT
  metric_date,
  region,
  task_type,
  avg_task_duration,
  (total_tasks / NULLIF(advisors, 0))::FLOAT AS tasks_per_advisor,
  failure_rate,
  delay_rate,
  automation_rate,
  CURRENT_TIMESTAMP() AS computed_ts
FROM by_slice;

SELECT * FROM FINAL_WORKFLOW_METRICS ORDER BY metric_date DESC LIMIT 100;
