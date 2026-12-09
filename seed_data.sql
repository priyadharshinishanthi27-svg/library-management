-- ============================================================
-- Library Management System - Sample Data
-- ============================================================
USE library;

INSERT INTO authors (name) VALUES
('J.K. Rowling'),        -- 1
('George Orwell'),       -- 2
('Jane Austen'),         -- 3
('J.R.R. Tolkien'),      -- 4
('A.P.J. Abdul Kalam'),  -- 5
('Arundhati Roy'),       -- 6
('Munshi Premchand'),    -- 7
('Neil Gaiman'),         -- 8
('Terry Pratchett'),     -- 9
('Paulo Coelho'),        -- 10
('Yuval Noah Harari'),   -- 11
('Robert C. Martin'),    -- 12
('Arun Tiwari');         -- 13

INSERT INTO books (title, isbn, total_copies, copies_available) VALUES
('Harry Potter and the Philosopher''s Stone', '9780747532699', 4, 4),  -- 1
('1984',                                      '9780451524935', 3, 3),  -- 2
('Animal Farm',                               '9780451526342', 3, 3),  -- 3
('Pride and Prejudice',                       '9780141439518', 2, 2),  -- 4
('The Hobbit',                                '9780547928227', 3, 3),  -- 5
('Wings of Fire',                             '9788173711466', 4, 4),  -- 6
('The God of Small Things',                   '9780812979657', 2, 2),  -- 7
('Godan',                                     '9788171678945', 2, 2),  -- 8
('Good Omens',                                '9780060853983', 2, 2),  -- 9
('The Alchemist',                             '9780062315007', 3, 3),  -- 10
('Sapiens',                                   '9780062316097', 3, 3),  -- 11
('Clean Code',                                '9780132350884', 2, 2);  -- 12

INSERT INTO book_authors (book_id, author_id) VALUES
(1,1),(2,2),(3,2),(4,3),(5,4),(6,5),(6,13),(7,6),
(8,7),(9,8),(9,9),(10,10),(11,11),(12,12);

INSERT INTO members (name, email, join_date) VALUES
('Arun Kumar',     'arun.kumar@example.com',    '2025-06-10'),  -- 1
('Priya Sharma',   'priya.sharma@example.com',  '2025-07-22'),  -- 2
('Karthik Raja',   'karthik.raja@example.com',  '2025-09-01'),  -- 3
('Divya Lakshmi',  'divya.l@example.com',       '2025-10-15'),  -- 4
('Rahul Verma',    'rahul.verma@example.com',   '2025-11-03'),  -- 5
('Sneha Iyer',     'sneha.iyer@example.com',    '2026-01-12'),  -- 6
('Mohammed Imran', 'imran.m@example.com',       '2026-02-18'),  -- 7
('Anjali Menon',   'anjali.menon@example.com',  '2026-03-05'),  -- 8
('Vikram Singh',   'vikram.singh@example.com',  '2026-05-30'),  -- 9
('Meena Nair',     'meena.nair@example.com',    '2026-06-20');  -- 10 (never borrowed)

INSERT INTO loans (book_id, member_id, issue_date, due_date, return_date) VALUES
-- Returned loans
(1,  1, '2026-01-05', '2026-01-19', '2026-01-18'),  -- 1
(2,  2, '2026-01-10', '2026-01-24', '2026-01-30'),  -- 2 late
(5,  3, '2026-02-03', '2026-02-17', '2026-02-15'),  -- 3
(1,  4, '2026-02-14', '2026-02-28', '2026-03-05'),  -- 4 late
(6,  1, '2026-03-02', '2026-03-16', '2026-03-14'),  -- 5
(11, 5, '2026-03-20', '2026-04-03', '2026-04-01'),  -- 6
(12, 6, '2026-04-08', '2026-04-22', '2026-04-20'),  -- 7
(3,  2, '2026-04-15', '2026-04-29', '2026-05-10'),  -- 8 late
(10, 7, '2026-05-04', '2026-05-18', '2026-05-17'),  -- 9
(1,  3, '2026-05-20', '2026-06-03', '2026-06-02'),  -- 10
(4,  8, '2026-06-01', '2026-06-15', '2026-06-13'),  -- 11
(7,  5, '2026-06-18', '2026-07-02', '2026-07-10'),  -- 12 late
(2,  4, '2026-07-06', '2026-07-20', '2026-07-19'),  -- 13
(9,  9, '2026-07-22', '2026-08-05', '2026-08-04'),  -- 14
(5,  1, '2026-08-10', '2026-08-24', '2026-08-30'),  -- 15 late
(6,  6, '2026-08-25', '2026-09-08', '2026-09-07'),  -- 16
(8,  7, '2026-09-12', '2026-09-26', '2026-09-25'),  -- 17
(11, 2, '2026-10-01', '2026-10-15', '2026-10-14'),  -- 18
(1,  8, '2026-10-20', '2026-11-03', '2026-11-01'),  -- 19
(12, 3, '2026-11-02', '2026-11-16', '2026-11-20'),  -- 20 late
-- Books still out
(2,  5, '2026-11-05', '2026-11-19', NULL),          -- 21 overdue
(10, 4, '2026-11-12', '2026-11-26', NULL),          -- 22 overdue
(7,  9, '2026-11-25', '2026-12-09', NULL),          -- 23 due today
(1,  1, '2026-11-30', '2026-12-14', NULL),          -- 24
(5,  6, '2026-12-02', '2026-12-16', NULL);          -- 25

-- Fines for loans that were returned late (Rs. 2 per day)
INSERT INTO fines (loan_id, amount, paid) VALUES
(2,  12.00, TRUE),
(4,  10.00, TRUE),
(8,  22.00, FALSE),
(12, 16.00, FALSE),
(15, 12.00, TRUE),
(20,  8.00, FALSE);

-- Sync available copies with loans that are still out
UPDATE books b
SET copies_available = b.total_copies - (
    SELECT COUNT(*) FROM loans l
    WHERE l.book_id = b.book_id AND l.return_date IS NULL
);
