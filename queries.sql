-- ============================================================
-- Library Management System - Analysis Queries
-- ============================================================
USE library;

-- 1. Books currently borrowed, and by whom
SELECT b.title, m.name AS borrowed_by, l.issue_date, l.due_date
FROM loans l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL
ORDER BY l.due_date;

-- 2. Overdue books with fine so far (uses the view)
SELECT * FROM overdue_books ORDER BY days_late DESC;

-- 3. Top 5 most borrowed books
SELECT b.title, COUNT(*) AS times_borrowed
FROM loans l
JOIN books b ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 5;

-- 4. Members with no loans in the last 6 months (or never)
SELECT m.member_id, m.name, MAX(l.issue_date) AS last_borrowed
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name
HAVING last_borrowed IS NULL
    OR last_borrowed < DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH);

-- 5. Monthly loan trend
SELECT DATE_FORMAT(issue_date, '%Y-%m') AS month,
       COUNT(*) AS loans_issued
FROM loans
GROUP BY month
ORDER BY month;

-- 6. Most active members (with ranking)
SELECT m.name,
       COUNT(l.loan_id) AS total_loans,
       RANK() OVER (ORDER BY COUNT(l.loan_id) DESC) AS activity_rank
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name
ORDER BY activity_rank, m.name;

-- 7. Unpaid fines per member
SELECT m.name, SUM(f.amount) AS unpaid_fines
FROM fines f
JOIN loans   l ON l.loan_id   = f.loan_id
JOIN members m ON m.member_id = l.member_id
WHERE f.paid = FALSE
GROUP BY m.member_id, m.name
ORDER BY unpaid_fines DESC;

-- 8. Books and their authors with current availability (uses the view)
SELECT * FROM book_catalog ORDER BY title;

-- 9. Books that have never been borrowed
SELECT b.title
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id
WHERE l.loan_id IS NULL;

-- 10. Average days a book is kept (returned loans only)
SELECT ROUND(AVG(DATEDIFF(return_date, issue_date)), 1) AS avg_days_kept
FROM loans
WHERE return_date IS NOT NULL;

-- 11. Percentage of returned loans that were late
SELECT ROUND(100 * SUM(return_date > due_date) / COUNT(*), 1) AS pct_late_returns
FROM loans
WHERE return_date IS NOT NULL;

-- 12. Number of books per author
SELECT a.name, COUNT(ba.book_id) AS books_written
FROM authors a
LEFT JOIN book_authors ba ON ba.author_id = a.author_id
GROUP BY a.author_id, a.name
ORDER BY books_written DESC, a.name;
