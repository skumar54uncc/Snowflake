-- Step 7: stream + task automation
-- This runs incremental processing when new rows land in RAW_TASKS.

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE STREAM STRM_RAW_TASKS
  ON TABLE RAW_TASKS
  APPEND_ONLY = TRUE;

CREATE OR REPLACE TASK TASK_DAILY_WORKFLOW_REFRESH
  WAREHOUSE = COMPUTE_WH
  SCHEDULE = 'USING CRON 0 2 * * * UTC'
AS
BEGIN
  -- Merge stream deltas into clean table
  MERGE INTO CLEAN_TASKS tgt
  USING (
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
    FROM STRM_RAW_TASKS
    WHERE METADATA$ACTION = 'INSERT'
      AND advisor_id IS NOT NULL
      AND client_id IS NOT NULL
      AND task_type IS NOT NULL
      AND task_start_time IS NOT NULL
      AND task_end_time IS NOT NULL
      AND task_end_time >= task_start_time
  ) src
  ON tgt.advisor_id = src.advisor_id
     AND tgt.client_id = src.client_id
     AND tgt.task_start_time = src.task_start_time
     AND tgt.task_end_time = src.task_end_time
  WHEN MATCHED THEN UPDATE SET
    task_type = src.task_type,
    task_status = src.task_status,
    region = src.region,
    channel = src.channel,
    task_duration_minutes = src.task_duration_minutes,
    delay_flag = src.delay_flag,
    failure_flag = src.failure_flag,
    process_date = src.process_date,
    load_ts = src.load_ts
  WHEN NOT MATCHED THEN INSERT (
    advisor_id,
    task_type,
    task_start_time,
    task_end_time,
    task_status,
    client_id,
    region,
    channel,
    task_duration_minutes,
    delay_flag,
    failure_flag,
    process_date,
    load_ts
  ) VALUES (
    src.advisor_id,
    src.task_type,
    src.task_start_time,
    src.task_end_time,
    src.task_status,
    src.client_id,
    src.region,
    src.channel,
    src.task_duration_minutes,
    src.delay_flag,
    src.failure_flag,
    src.process_date,
    src.load_ts
  );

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
    CURRENT_TIMESTAMP()
  FROM daily;

END;

-- Enable task after verifying first run manually:
-- ALTER TASK TASK_DAILY_WORKFLOW_REFRESH RESUME;
-- EXECUTE TASK TASK_DAILY_WORKFLOW_REFRESH;
