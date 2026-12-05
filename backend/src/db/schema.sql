PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS batches (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  name         TEXT NOT NULL,
  product_type TEXT,
  line_id      INTEGER NOT NULL DEFAULT 1,
  started_at   TEXT NOT NULL DEFAULT (datetime('now')),
  ended_at     TEXT,
  status       TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','closed'))
);

CREATE TABLE IF NOT EXISTS inspections (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id     INTEGER NOT NULL,
  product_type TEXT NOT NULL,
  status       TEXT NOT NULL CHECK (status IN ('good','defective')),
  confidence   REAL CHECK (confidence >= 0 AND confidence <= 1),
  defect_type  TEXT,
  line_id      INTEGER NOT NULL DEFAULT 1,
  image_path   TEXT,
  captured_at  TEXT NOT NULL DEFAULT (datetime('now')),
  size_category TEXT CHECK (size_category IN ('small','medium','large')),
  needs_review  INTEGER NOT NULL DEFAULT 0 CHECK (needs_review IN (0,1)),
  model_version TEXT, 
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS alerts (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id    INTEGER NOT NULL,
  type        TEXT NOT NULL,
  message     TEXT NOT NULL,
  defect_rate REAL,
  is_read     INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0,1)),
  created_at  TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS production_records (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id    INTEGER NOT NULL,
  quantity    INTEGER NOT NULL,
  recorded_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS waste_records (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id    INTEGER NOT NULL,
  quantity    INTEGER NOT NULL,
  reason      TEXT,
  recorded_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS costs (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id    INTEGER NOT NULL,
  amount      REAL NOT NULL,
  category    TEXT,
  recorded_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS revenue (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  batch_id    INTEGER NOT NULL,
  amount      REAL NOT NULL,
  recorded_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

CREATE TABLE IF NOT EXISTS agent_logs (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  question   TEXT NOT NULL,
  answer     TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_insp_batch    ON inspections(batch_id);
CREATE INDEX IF NOT EXISTS idx_insp_captured ON inspections(captured_at);
CREATE INDEX IF NOT EXISTS idx_alerts_read   ON alerts(is_read);

-- Performance indexes for inspection reports
CREATE INDEX IF NOT EXISTS idx_insp_captured_status
ON inspections(captured_at, status);

CREATE INDEX IF NOT EXISTS idx_insp_defect_type
ON inspections(defect_type)
WHERE status = 'defective';

-- Foreign key and batch aggregation indexes
CREATE INDEX IF NOT EXISTS idx_alerts_batch
ON alerts(batch_id);

CREATE INDEX IF NOT EXISTS idx_production_batch
ON production_records(batch_id);

CREATE INDEX IF NOT EXISTS idx_waste_batch
ON waste_records(batch_id);

CREATE INDEX IF NOT EXISTS idx_costs_batch
ON costs(batch_id);

CREATE INDEX IF NOT EXISTS idx_revenue_batch
ON revenue(batch_id);

-- Users
CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT,
  role TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Human review decisions
CREATE TABLE IF NOT EXISTS review_decisions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  inspection_id INTEGER NOT NULL,
  user_id INTEGER,
  decision TEXT NOT NULL,
  notes TEXT,
  reviewed_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (inspection_id) REFERENCES inspections(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Device tokens
CREATE TABLE IF NOT EXISTS device_tokens (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  token TEXT NOT NULL UNIQUE,
  platform TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Video tasks
CREATE TABLE IF NOT EXISTS video_tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_number TEXT NOT NULL UNIQUE,
  batch_id INTEGER,
  status TEXT NOT NULL DEFAULT 'pending',
  video_path TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT,
  FOREIGN KEY (batch_id) REFERENCES batches(id)
);

-- Required indexes
CREATE INDEX IF NOT EXISTS idx_review_decisions_inspection_time
ON review_decisions(inspection_id, reviewed_at DESC, id DESC);

CREATE UNIQUE INDEX IF NOT EXISTS idx_video_tasks_task_number
ON video_tasks(task_number);

CREATE UNIQUE INDEX IF NOT EXISTS idx_device_tokens_token
ON device_tokens(token);

CREATE INDEX IF NOT EXISTS idx_inspections_batch_time
ON inspections(batch_id, captured_at DESC);
