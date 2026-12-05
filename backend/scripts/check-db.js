
const db = require('../src/db/connection');

const requiredSchema = {
  batches: [
    'id', 'name', 'product_type', 'line_id',
    'started_at', 'ended_at', 'status'
  ],
  inspections: [
    'id', 'batch_id', 'product_type', 'status',
    'confidence', 'defect_type', 'line_id',
    'image_path', 'captured_at', 'size_category',
    'needs_review', 'model_version'
  ],
  alerts: [
    'id', 'batch_id', 'type', 'message',
    'defect_rate', 'is_read', 'created_at'
  ],
  production_records: [
    'id', 'batch_id', 'quantity', 'recorded_at'
  ],
  waste_records: [
    'id', 'batch_id', 'quantity', 'reason', 'recorded_at'
  ],
  costs: [
    'id', 'batch_id', 'amount', 'category', 'recorded_at'
  ],
  revenue: [
    'id', 'batch_id', 'amount', 'recorded_at'
  ],
  agent_logs: [
    'id', 'question', 'answer', 'created_at'
  ],
  users: [
    'id', 'name', 'email', 'password_hash', 'role', 'created_at'
  ],
  review_decisions: [
    'id', 'inspection_id', 'user_id',
    'decision', 'notes', 'reviewed_at'
  ],
  device_tokens: [
    'id', 'user_id', 'token', 'platform', 'created_at'
  ],
  video_tasks: [
    'id', 'task_number', 'batch_id',
    'status', 'video_path', 'created_at', 'updated_at'
  ]
};

let errors = 0;

try {
  console.log('Checking FreshGuard database schema...\n');

  for (const [table, requiredColumns] of Object.entries(requiredSchema)) {
    const exists = db.prepare(`
      SELECT name FROM sqlite_master
      WHERE type = 'table' AND name = ?
    `).get(table);

    if (!exists) {
      console.log(`FAIL: Missing table ${table}`);
      errors++;
      continue;
    }

    const actualColumns = db.prepare(
      `PRAGMA table_info("${table}")`
    ).all().map(column => column.name);

    const missing = requiredColumns.filter(
      column => !actualColumns.includes(column)
    );

    if (missing.length) {
      console.log(`FAIL: ${table} missing: ${missing.join(', ')}`);
      errors++;
    } else {
      console.log(`PASS: ${table}`);
    }
  }

  console.log(`\nResult: ${12 - errors}/12 table checks passed.`);

  if (errors > 0) {
    console.log('Database schema check failed.');
    process.exitCode = 1;
  } else {
    console.log('All required tables and columns exist.');
  }
} catch (error) {
  console.error('Database check failed:', error.message);
  process.exitCode = 1;
} finally {
  db.close();
}
