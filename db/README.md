# 📦 Expense Tracker — Database Reference

This folder documents the SQLite database (`expenses.db`) used by the app.

---

## 📁 Folder Contents

| File | Description |
|------|-------------|
| `schema.sql` | The full SQL to create all tables |
| `sample_data.sql` | Example rows for users & expenses |
| `README.md` | This file — overview & explanation |

---

## 🗃️ Database File Location (on device)

```
Android: /data/data/com.example.expense_tracker_app/databases/expenses.db
```

---

## 📊 Tables Overview

```
┌──────────────────────────────────┐
│             users                │
├──────┬──────┬────────┬───────────┤
│  id  │ name │ email  │ passwordH │
└──────┴──────┴────────┴───────────┘
          │
          │ 1 user  →  many expenses
          ▼
┌─────────────────────────────────────────────────────┐
│                      expenses                        │
├──────┬────────┬──────────┬──────────┬───────────────┤
│  id  │ userId │  title   │  amount  │ category │date │
└──────┴────────┴──────────┴──────────┴──────────┴────┘
```

---

## 👤 `users` Table

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER PK | Auto-increment unique ID |
| `name` | TEXT | User's display name |
| `email` | TEXT UNIQUE | Login email (must be unique) |
| `passwordHash` | TEXT | SHA-256 hash of password |

---

## 💸 `expenses` Table

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER PK | Auto-increment unique ID |
| `userId` | INTEGER FK | Links to `users.id` |
| `title` | TEXT | Expense label (e.g. "Lunch") |
| `amount` | REAL | Amount in selected currency |
| `category` | TEXT | One of: Food / Travel / Bills / Shopping / Other |
| `date` | TEXT | ISO-8601 datetime string |

---

## 🔗 Relationships

- One **user** can have **many expenses**
- Each **expense** belongs to exactly **one user**
- Deleting a user does NOT cascade-delete expenses (handle in app)

---

## 🔒 Password Storage

Passwords are **never stored in plain text**.  
The app hashes the password using **SHA-256** before saving:

```
user types "mypassword123"
        ↓
SHA-256("mypassword123")
        ↓
stored as: "ef92b778bafe771..."
```

---

## 📋 Categories Reference

| Category | Icon | Color |
|----------|------|-------|
| Food | 🍽️ restaurant | `#FF6B6B` (red) |
| Travel | 🚗 car | `#4ECDC4` (teal) |
| Bills | 🧾 receipt | `#45B7D1` (blue) |
| Shopping | 🛍️ bag | `#FFBE0B` (yellow) |
| Other | 📦 category | `#6C63FF` (purple) |

---

## 💱 Supported Currencies

| Code | Symbol | Name |
|------|--------|------|
| USD | $ | US Dollar |
| KHR | ៛ | Cambodian Riel |
| EUR | € | Euro |
