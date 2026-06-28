-- ============================================================
--  Expense Tracker App — Useful Query Examples
-- ============================================================

-- ── 1. See all users ─────────────────────────────────────────
SELECT id, name, email FROM users;

/*
 id │ name          │ email
────┼───────────────┼──────────────────
  1 │ Alice Johnson │ alice@example.com
  2 │ Bob Smith     │ bob@example.com
  3 │ Sokha Vann    │ sokha@example.com
*/


-- ── 2. See all expenses for a specific user (userId = 1) ─────
SELECT id, title, amount, category, date
FROM expenses
WHERE userId = 1
ORDER BY date DESC;

/*
 id │ title            │ amount │ category │ date
────┼──────────────────┼────────┼──────────┼──────────────────────
  1 │ Lunch at MK      │ 233.00 │ Food     │ 2026-06-27T12:00:00
  3 │ Morning Coffee   │   1.00 │ Food     │ 2026-06-27T07:30:00
  2 │ Grab to Office   │   5.00 │ Travel   │ 2026-06-27T08:15:00
  4 │ Netflix          │  15.99 │ Bills    │ 2026-06-25T00:00:00
  5 │ New Sneakers     │ 120.00 │ Shopping │ 2026-06-20T14:00:00
*/


-- ── 3. Total spent per user ───────────────────────────────────
SELECT u.name, SUM(e.amount) AS total_spent, COUNT(*) AS num_expenses
FROM users u
LEFT JOIN expenses e ON e.userId = u.id
GROUP BY u.id;

/*
 name          │ total_spent │ num_expenses
───────────────┼─────────────┼─────────────
 Alice Johnson │      374.99 │ 5
 Bob Smith     │       79.50 │ 3
 Sokha Vann    │    11000.00 │ 3
*/


-- ── 4. Spending by category for user 1 ───────────────────────
SELECT category, SUM(amount) AS total, COUNT(*) AS count
FROM expenses
WHERE userId = 1
GROUP BY category
ORDER BY total DESC;

/*
 category │  total  │ count
──────────┼─────────┼───────
 Food     │  234.00 │ 2
 Shopping │  120.00 │ 1
 Bills    │   15.99 │ 1
 Travel   │    5.00 │ 1
*/


-- ── 5. All expenses with user name joined ─────────────────────
SELECT u.name, e.title, e.amount, e.category, e.date
FROM expenses e
JOIN users u ON u.id = e.userId
ORDER BY e.date DESC;


-- ── 6. Most expensive single expense ─────────────────────────
SELECT u.name, e.title, e.amount, e.category
FROM expenses e
JOIN users u ON u.id = e.userId
ORDER BY e.amount DESC
LIMIT 1;


-- ── 7. Delete all expenses for a user (when deleting account) ─
-- DELETE FROM expenses WHERE userId = ?;
-- DELETE FROM users WHERE id = ?;
