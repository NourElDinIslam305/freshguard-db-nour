# FreshGuard Database Index Documentation

## Purpose
Indexes improve query performance by reducing the amount of data SQLite needs to scan.

## Indexes and Their Rationale

| Index | Table / Columns | Purpose |
|---|---|---|
| idx_insp_batch | inspections(batch_id) | Speeds up retrieving inspections for a batch. |
| idx_insp_captured | inspections(captured_at) | Speeds up filtering and sorting inspections by capture time. |
| idx_alerts_read | alerts(is_read) | Helps retrieve read or unread alerts. |
| idx_insp_captured_status | inspections(captured_at, status) | Supports queries filtering by inspection time and status. |
| idx_insp_defect_type | inspections(defect_type) WHERE status = 'defective' | Speeds up defect-type analysis for defective inspections. |
| idx_alerts_batch | alerts(batch_id) | Speeds up retrieving alerts associated with a batch. |
| idx_production_batch | production_records(batch_id) | Speeds up production records lookup by batch. |
| idx_waste_batch | waste_records(batch_id) | Speeds up waste records lookup by batch. |
| idx_costs_batch | costs(batch_id) | Speeds up cost records lookup by batch. |
| idx_revenue_batch | revenue(batch_id) | Speeds up revenue records lookup by batch. |
| idx_review_decisions_inspection_time | review_decisions(inspection_id, reviewed_at DESC, id DESC) | Supports retrieving the latest review decision for an inspection. |
| idx_video_tasks_task_number | video_tasks(task_number) UNIQUE | Prevents duplicate video task numbers. |
| idx_device_tokens_token | device_tokens(token) UNIQUE | Prevents duplicate device tokens. |
| idx_inspections_batch_time | inspections(batch_id, captured_at DESC) | Supports retrieving inspections for a batch ordered by capture time. |

## Query Plan Verification

EXPLAIN QUERY PLAN was used to verify important queries.

The review-decision lookup uses:
idx_review_decisions_inspection_time

The batch inspection lookup uses:
idx_inspections_batch_time

Both query plans showed index-based searches.

## Notes
- UNIQUE indexes enforce data integrity by preventing duplicate values.
- The partial defect-type index only covers defective inspections.
- Some indexes cover different query patterns even when they involve overlapping columns.
- Indexes should be reviewed against actual query workloads to balance read performance and write overhead.
