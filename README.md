# Library Management System (SQL)

A relational database project that models a library: books, authors, members, loans and fines. It demonstrates schema design, constraints, joins, aggregation, window functions, views, triggers and stored procedures.

**Database:** MySQL 8.0+

## Entity Relationship Diagram

```mermaid
erDiagram
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    BOOKS   ||--o{ BOOK_AUTHORS : "written by"
    BOOKS   ||--o{ LOANS : "borrowed in"
    MEMBERS ||--o{ LOANS : makes
    LOANS   ||--o| FINES : "may incur"

    AUTHORS { int author_id PK
              string name }
    BOOKS { int book_id PK
            string title
            string isbn
            int total_copies
            int copies_available }
    BOOK_AUTHORS { int book_id FK
                   int author_id FK }
    MEMBERS { int member_id PK
              string name
              string email
              date join_date }
    LOANS { int loan_id PK
            int book_id FK
            int member_id FK
            date issue_date
            date due_date
            date return_date }
    FINES { int fine_id PK
            int loan_id FK
            decimal amount
            boolean paid }
```

## Project Structure

| File | Purpose |
|------|---------|
| `schema.sql` | Creates the database, tables, constraints and indexes |
| `seed_data.sql` | Inserts sample authors, books, members, loans and fines |
| `views_triggers.sql` | Views, triggers and stored procedures |
| `queries.sql` | 12 analysis queries |

## How to Run

Run the files in this order:

```bash
mysql -u root -p < schema.sql
mysql -u root -p < seed_data.sql
mysql -u root -p < views_triggers.sql
mysql -u root -p < queries.sql
```

Or open each file in MySQL Workbench and execute it in the same order.

## Features

- **Constraints:** primary and foreign keys, `UNIQUE`, `CHECK`, `NOT NULL`, defaults
- **Many-to-many relationship:** books and authors through `book_authors`
- **Views:** `overdue_books` (with live fine calculation) and `book_catalog`
- **Triggers:**
  - blocks issuing a book when no copies are left
  - reduces stock when a book is issued
  - restores stock when a book is returned
- **Stored procedures:**
  - `issue_book(book_id, member_id)` creates a 14-day loan
  - `return_book(loan_id)` records the return and adds a fine of Rs. 2 per late day

## Example Usage

```sql
CALL issue_book(3, 10);        -- member 10 borrows book 3
CALL return_book(21);          -- return loan 21 (adds a fine if late)
SELECT * FROM overdue_books;   -- see who is overdue
```

## Sample Queries

| # | Question answered |
|---|-------------------|
| 1 | Which books are currently borrowed, and by whom? |
| 2 | Which loans are overdue and what is the fine so far? |
| 3 | What are the 5 most borrowed books? |
| 4 | Which members have been inactive for 6 months? |
| 5 | How many loans were issued each month? |
| 6 | Who are the most active members (window function `RANK`)? |
| 7 | How much unpaid fine does each member owe? |
| 8 | What does the catalog look like, with authors and availability? |

## SQL Skills Demonstrated

`JOIN` (inner and left), `GROUP BY` / `HAVING`, subqueries, window functions, `CASE` and date functions, views, triggers, stored procedures, indexing, data integrity constraints.

## Possible Improvements

- Add a `categories` table and a book-category relationship
- Add a reservation system for books that are out
- Add librarian/staff roles with different permissions
- Build a small front end (Python Flask or Node.js) on top of this database

## Author

Your Name - [GitHub](https://github.com/your-username)
