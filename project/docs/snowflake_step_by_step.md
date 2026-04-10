# Snowflake Step-by-Step Runbook

1. Run `sql/01_setup.sql`
2. Generate local CSV using `scripts/generate_tasks_data.py`
3. Upload `data/tasks.csv` to `@STG_WORKFLOW_TASKS`
4. Run `sql/02_load_raw.sql`
5. Run `sql/03_transform_clean.sql`
6. Run `sql/04_kpi_engine.sql`
7. Run `sql/05_bottleneck_views.sql`
8. Run `sql/06_insights.sql`
9. Run `sql/07_automation.sql`
10. Run `sql/08_final_output.sql`
