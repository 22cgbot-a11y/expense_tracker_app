-- ============================================================
--  Expense Tracker App — SQLite Schema  (expenses.db  v2)
-- ============================================================

-- ── Users table ──────────────────────────────────────────────
CREATE TABLE users (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  name         TEXT    NOT NULL,
  email        TEXT    NOT NULL UNIQUE,
  passwordHash TEXT    NOT NULL          -- SHA-256 hex digest
);

-- ── Expenses table ────────────────────────────────────────────
CREATE TABLE expenses (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  userId   INTEGER NOT NULL,
  title    TEXT    NOT NULL,
  amount   REAL    NOT NULL,
  category TEXT    NOT NULL,             -- Food | Travel | Bills | Shopping | Other
  date     TEXT    NOT NULL,             -- ISO-8601  e.g. 2026-06-27T08:30:00.000
  FOREIGN KEY (userId) REFERENCES users(id)
);

-- ── Indexes (for fast look-up by user) ────────────────────────
CREATE INDEX IF NOT EXISTS idx_expenses_userId
  ON expenses (userId);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email
  ON users (email);
