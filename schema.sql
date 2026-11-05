-- Case Management API schema for SQLite only.
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'viewer' -- 'admin' or 'viewer' (role-based access control)
);
CREATE TABLE IF NOT EXISTS tokens (
    token TEXT PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS cases (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','in_progress','resolved','closed')),
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low','medium','high')),
    created_by INTEGER NOT NULL REFERENCES users(id),
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
-- seed: admin / AdminPass123 (hash generated with password_hash, see README)
INSERT OR IGNORE INTO users (id, username, password_hash, role) VALUES
  (1, 'admin', '$2y$10$Y4R8AqmFRiPVwvotb37E/eN6pUGdyIF65OsKRFREZU64Az84izJl.', 'admin'),
  (2, 'viewer', '$2y$10$XxvVtPHjB5C0vuUGfjDxg.mCwNsgTd/N/GDrlZSWBmOtN3KpA1Nii', 'viewer');
