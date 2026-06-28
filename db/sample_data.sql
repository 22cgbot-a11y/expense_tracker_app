-- ============================================================
--  Expense Tracker App — Sample / Seed Data
--  (for understanding the structure — NOT real passwords)
-- ============================================================

-- ── Sample Users ──────────────────────────────────────────────
--
--  passwordHash is SHA-256 of the plain-text password shown in comments
--

INSERT INTO users (id, name, email, passwordHash) VALUES
  (1, 'Alice Johnson', 'alice@example.com',
      'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f'),
   -- plain password: "password123"

  (2, 'Bob Smith', 'bob@example.com',
      '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8'),
   -- plain password: "password"

  (3, 'Sokha Vann', 'sokha@example.com',
      '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92');
   -- plain password: "123456"


-- ── Sample Expenses (User 1 — Alice) ─────────────────────────

INSERT INTO expenses (id, userId, title, amount, category, date) VALUES
  (1,  1, 'Lunch at MK',        233.00, 'Food',     '2026-06-27T12:00:00.000'),
  (2,  1, 'Grab to Office',       5.00, 'Travel',   '2026-06-27T08:15:00.000'),
  (3,  1, 'Morning Coffee',       1.00, 'Food',     '2026-06-27T07:30:00.000'),
  (4,  1, 'Netflix',             15.99, 'Bills',    '2026-06-25T00:00:00.000'),
  (5,  1, 'New Sneakers',       120.00, 'Shopping', '2026-06-20T14:00:00.000');


-- ── Sample Expenses (User 2 — Bob) ────────────────────────────

INSERT INTO expenses (id, userId, title, amount, category, date) VALUES
  (6,  2, 'Pizza Night',         22.50, 'Food',     '2026-06-26T19:00:00.000'),
  (7,  2, 'Electricity Bill',    45.00, 'Bills',    '2026-06-24T09:00:00.000'),
  (8,  2, 'Bus Pass',            12.00, 'Travel',   '2026-06-22T07:00:00.000');


-- ── Sample Expenses (User 3 — Sokha) ─────────────────────────

INSERT INTO expenses (id, userId, title, amount, category, date) VALUES
  (9,  3, 'ខ្មែរ Noodles',       4000.00, 'Food',    '2026-06-27T12:30:00.000'),
  (10, 3, 'Tuk-tuk Ride',        2000.00, 'Travel',  '2026-06-27T08:00:00.000'),
  (11, 3, 'Phone Top-up',        5000.00, 'Bills',   '2026-06-26T15:00:00.000');
