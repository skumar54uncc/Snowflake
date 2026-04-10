-- Step 1 + Step 2.5: load generated CSV into RAW_TASKS
-- Run after uploading local file to stage OR use SnowSQL/Python loader.

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE STAGE STG_WORKFLOW_TASKS;

CREATE OR REPLACE FILE FORMAT FF_WORKFLOW_TASKS_CSV
  TYPE = CSV
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('', 'NULL', 'null')
  EMPTY_FIELD_AS_NULL = TRUE;

-- Upload file manually in Snowsight:
-- Data > Databases > LPL_WORKFLOW > ANALYTICS > Stages > STG_WORKFLOW_TASKS > + Files > Upload
-- Upload project/data/tasks.csv

TRUNCATE TABLE RAW_TASKS;

COPY INTO RAW_TASKS (
  advisor_id,
  task_type,
  task_start_time,
  task_end_time,
  task_status,
  client_id,
  region,
  channel
)
FROM @STG_WORKFLOW_TASKS
FILE_FORMAT = (FORMAT_NAME = FF_WORKFLOW_TASKS_CSV)
FORCE = TRUE
ON_ERROR = 'CONTINUE';

SELECT COUNT(*) AS raw_task_rows FROM RAW_TASKS;
