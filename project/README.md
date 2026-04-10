# Advisor Workflow Optimization Engine

Snowflake-native analytics system to identify workflow inefficiencies, delays, and automation opportunities in advisor operations.

## Problem statement
Advisor operations span onboarding, trade, support, and compliance tasks. Slow or failure-prone workflows reduce advisor productivity, increase client wait time, and create compliance risk. This project builds a Snowflake-native analytics pipeline to detect bottlenecks and prioritize process automation.

## KPIs
- **AVG_TASK_DURATION**: average end-to-end task time (minutes)
- **TASKS_PER_ADVISOR**: total tasks / distinct advisors
- **FAILURE_RATE**: failed tasks / total tasks
- **DELAY_RATE**: delayed (or long-running) tasks / total tasks
- **AUTOMATION_RATE**: automated tasks / total tasks

## Snowflake features used
- Core objects: database, schema, tables, views
- Data loading: stage + file format + `COPY INTO`
- Transformations: SQL standardization and derived flags
- Incremental processing: `STREAM` on `RAW_TASKS`
- Orchestration: scheduled `TASK` for daily metric refresh

## Project structure
```
project/
  data/
  scripts/
  sql/
  docs/
  README.md
```

## Files
- Data generator: `scripts/generate_tasks_data.py`
- Snowflake setup: `sql/01_setup.sql`
- Load raw data: `sql/02_load_raw.sql`
- Clean transform: `sql/03_transform_clean.sql`
- KPI engine: `sql/04_kpi_engine.sql`
- Bottleneck views: `sql/05_bottleneck_views.sql`
- Insights engine: `sql/06_insights.sql`
- Stream + task automation: `sql/07_automation.sql`
- Final output table: `sql/08_final_output.sql`

## Business impact
- Highlights slow workflow segments by task type and region
- Quantifies failure and delay hotspots for operational remediation
- Surfaces low-automation opportunities for process redesign
- Supports daily monitoring using Snowflake-native automation
