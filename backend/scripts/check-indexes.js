const db = require('../src/db/connection');

const indexes = db.prepare(`
  SELECT name, tbl_name, sql
  FROM sqlite_master
  WHERE type = 'index'
    AND sql IS NOT NULL
  ORDER BY tbl_name, name
`).all();

console.table(indexes);
db.close();