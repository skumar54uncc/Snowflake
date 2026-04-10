-- Step 6: insights engine

USE DATABASE LPL_WORKFLOW;
USE SCHEMA ANALYTICS;

INSERT OVERWRITE INTO INSIGHTS
WITH k AS (
  SELECT * FROM TASK_METRICS
),
rule_rows AS (
  SELECT
    metric_date,
    'ONBOARDING_DURATION' AS insight_type,
    IFF(
      (
        SELECT AVG(task_duration_minutes)
        FROM CLEAN_TASKS c
        WHERE c.process_date = k.metric_date
          AND c.task_type = 'onboarding'
      ) > 120,
      'Onboarding inefficiency: average onboarding duration exceeded threshold (120 minutes).',
      NULL
    ) AS insight_text,
    'MEDIUM' AS severity
  FROM k

  UNION ALL

  SELECT
    metric_date,
    'DELAY_RATE' AS insight_type,
    IFF(
      delay_rate > 0.30,
      'Workflow bottleneck: delay rate is above 30%. Investigate queueing and approvals.',
      NULL
    ) AS insight_text,
    IFF(delay_rate > 0.40, 'HIGH', 'MEDIUM') AS severity
  FROM k

  UNION ALL

  SELECT
    metric_date,
    'AUTOMATION_RATE' AS insight_type,
    IFF(
      automation_rate < 0.35,
      'Automation opportunity: automated channel usage is below 35%. Prioritize automation candidates.',
      NULL
    ) AS insight_text,
    IFF(automation_rate < 0.25, 'HIGH', 'MEDIUM') AS severity
  FROM k
)
SELECT
  metric_date,
  insight_type,
  insight_text,
  severity,
  CURRENT_TIMESTAMP() AS created_ts
FROM rule_rows
WHERE insight_text IS NOT NULL;

SELECT * FROM INSIGHTS ORDER BY metric_date DESC, severity DESC;
