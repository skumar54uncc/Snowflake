-- Step 3: build CLEAN_TASKS

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

INSERT OVERWRITE INTO CLEAN_TASKS
SELECT
  advisor_id,
  LOWER(TRIM(task_type)) AS task_type,
  task_start_time,
  task_end_time,
  LOWER(TRIM(task_status)) AS task_status,
  client_id,
  UPPER(TRIM(region)) AS region,
  LOWER(TRIM(channel)) AS channel,
  DATEDIFF('minute', task_start_time, task_end_time)::FLOAT AS task_duration_minutes,
  IFF(
    DATEDIFF('minute', task_start_time, task_end_time) > 90
    OR LOWER(TRIM(task_status)) = 'delayed',
    1,
    0
  ) AS delay_flag,
  IFF(LOWER(TRIM(task_status)) = 'failed', 1, 0) AS failure_flag,
  CAST(task_start_time AS DATE) AS process_date,
  load_ts
FROM RAW_TASKS
WHERE advisor_id IS NOT NULL
  AND client_id IS NOT NULL
  AND task_type IS NOT NULL
  AND task_start_time IS NOT NULL
  AND task_end_time IS NOT NULL
  AND task_end_time >= task_start_time;

SELECT COUNT(*) AS clean_task_rows FROM CLEAN_TASKS;
