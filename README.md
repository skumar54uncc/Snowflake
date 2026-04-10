# Advisor Workflow Optimization Engine (Snowflake Native)

End-to-end analytics platform to monitor advisor workflows, surface bottlenecks, and identify automation opportunities using Snowflake-native capabilities.

![Snowflake Dashboard Overview](project/docs/images/snowflake_dashboard_overview.png)

## Live dashboard

- Snowsight dashboard: [Advisor Workflow Optimization Engine | Snowflake Native](https://app.snowflake.com/us-east-1/ugc14831/#/advisor-workflow-optimization-engine-snowflake-native-dHelYTcYw)
- Note: Snowflake sign-in and account access are required to view this dashboard.

## Why this project matters

Advisor operations (onboarding, trade, support, compliance) are often delayed by manual processes, queue backlogs, and repeated failures. This solution turns raw task events into actionable KPIs and insights so operations teams can reduce turnaround time and improve advisor productivity.

## What this system does

- Generates realistic workflow task data (12,000+ records).
- Loads raw data into Snowflake and standardizes it into a clean analytical layer.
- Calculates operational KPIs for duration, throughput, delay, failure, and automation.
- Detects bottlenecks through task-type and regional analysis views.
- Produces plain-language insight statements for business stakeholders.
- Automates daily refresh using Snowflake `STREAM` + `TASK`.

## KPI framework

- `AVG_TASK_DURATION`: average time to complete tasks (minutes)
- `TASKS_PER_ADVISOR`: workload throughput per advisor
- `FAILURE_RATE`: failed tasks / total tasks
- `DELAY_RATE`: delayed tasks / total tasks
- `AUTOMATION_RATE`: automated tasks / total tasks

## Architecture

`Python generator -> RAW_TASKS -> CLEAN_TASKS -> TASK_METRICS + Views + INSIGHTS -> FINAL_WORKFLOW_METRICS -> Snowsight Dashboard`

## Snowflake features used

- Database/schema/table modeling
- Stage + file format + `COPY INTO`
- Transform SQL for clean semantic layer
- Analytical views for bottleneck detection
- `STREAM` for incremental change capture
- Scheduled `TASK` for daily metric refresh

## Project structure

```text
project/
  data/tasks.csv
  scripts/generate_tasks_data.py
  sql/
    01_setup.sql
    02_load_raw.sql
    03_transform_clean.sql
    04_kpi_engine.sql
    05_bottleneck_views.sql
    06_insights.sql
    07_automation.sql
    08_final_output.sql
  docs/
    snowflake_step_by_step.md
    images/snowflake_dashboard_overview.png
```

## How to run

1. Generate source data:
   - `python project/scripts/generate_tasks_data.py --rows 12000 --seed 42`
2. In Snowflake, execute SQL scripts in order:
   - `project/sql/01_setup.sql`
   - `project/sql/02_load_raw.sql` (after uploading `project/data/tasks.csv` to `@STG_WORKFLOW_TASKS`)
   - `project/sql/03_transform_clean.sql`
   - `project/sql/04_kpi_engine.sql`
   - `project/sql/05_bottleneck_views.sql`
   - `project/sql/06_insights.sql`
   - `project/sql/07_automation.sql`
   - `project/sql/08_final_output.sql`

## Business impact

- Improves visibility into workflow latency and operational risk.
- Highlights high-delay regions and task types for process redesign.
- Quantifies automation opportunity to reduce manual workload.
- Enables repeatable daily monitoring with Snowflake-native orchestration.

