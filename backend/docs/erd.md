# FreshGuard Database ERD

```mermaid
erDiagram
    batches {
        INTEGER id PK
        TEXT name
        TEXT product_type
        INTEGER line_id
        TEXT started_at
        TEXT ended_at
        TEXT status
    }

    inspections {
        INTEGER id PK
        INTEGER batch_id FK
        TEXT product_type
        TEXT status
        REAL confidence
        TEXT defect_type
        INTEGER line_id
        TEXT image_path
        TEXT captured_at
        TEXT size_category
        INTEGER needs_review
        TEXT model_version
    }

    alerts {
        INTEGER id PK
        INTEGER batch_id FK
        TEXT type
        TEXT message
        REAL defect_rate
        INTEGER is_read
        TEXT created_at
    }

    production_records {
        INTEGER id PK
        INTEGER batch_id FK
        INTEGER quantity
        TEXT recorded_at
    }

    waste_records {
        INTEGER id PK
        INTEGER batch_id FK
        INTEGER quantity
        TEXT reason
        TEXT recorded_at
    }

    costs {
        INTEGER id PK
        INTEGER batch_id FK
        REAL amount
        TEXT category
        TEXT recorded_at
    }

    revenue {
        INTEGER id PK
        INTEGER batch_id FK
        REAL amount
        TEXT recorded_at
    }

    agent_logs {
        INTEGER id PK
        TEXT question
        TEXT answer
        TEXT created_at
    }

    users {
        INTEGER id PK
        TEXT name
        TEXT email
        TEXT password_hash
        TEXT role
        TEXT created_at
    }

    review_decisions {
        INTEGER id PK
        INTEGER inspection_id FK
        INTEGER user_id FK
        TEXT decision
        TEXT notes
        TEXT reviewed_at
    }

    device_tokens {
        INTEGER id PK
        INTEGER user_id FK
        TEXT token
        TEXT platform
        TEXT created_at
    }

    video_tasks {
        INTEGER id PK
        TEXT task_number
        INTEGER batch_id FK
        TEXT status
        TEXT video_path
        TEXT created_at
        TEXT updated_at
    }

    batches ||--o{ inspections : contains
    batches ||--o{ alerts : generates
    batches ||--o{ production_records : tracks
    batches ||--o{ waste_records : records
    batches ||--o{ costs : has
    batches ||--o{ revenue : generates
    batches ||--o{ video_tasks : has

    inspections ||--o{ review_decisions : receives
    users ||--o{ review_decisions : makes
    users ||--o{ device_tokens : owns