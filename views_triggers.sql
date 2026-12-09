-- ============================================================
-- Library Management System - Views, Triggers, Stored Procedures
-- Run AFTER schema.sql and seed_data.sql
-- ============================================================
USE library;

-- ---------- VIEWS ----------

CREATE OR REPLACE VIEW overdue_books AS
SELECT l.loan_id,
       b.title,
       m.name  AS member_name,
       m.email,
       l.due_date,
       DATEDIFF(CURRENT_DATE, l.due_date)     AS days_late,
       DATEDIFF(CURRENT_DATE, l.due_date) * 2 AS fine_so_far
FROM loans l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL
  AND l.due_date < CURRENT_DATE;

CREATE OR REPLACE VIEW book_catalog AS
SELECT b.book_id,
       b.title,
       GROUP_CONCAT(a.name ORDER BY a.name SEPARATOR ', ') AS authors,
       b.total_copies,
       b.copies_available
FROM books b
JOIN book_authors ba ON ba.book_id   = b.book_id
JOIN authors      a  ON a.author_id  = ba.author_id
GROUP BY b.book_id, b.title, b.total_copies, b.copies_available;

-- ---------- TRIGGERS ----------

DROP TRIGGER IF EXISTS before_loan_insert;
DROP TRIGGER IF EXISTS after_loan_insert;
DROP TRIGGER IF EXISTS after_loan_update;

DELIMITER //

-- Block issuing a book that has no copies left
CREATE TRIGGER before_loan_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
    DECLARE available INT;
    SELECT copies_available INTO available FROM books WHERE book_id = NEW.book_id;
    IF available IS NULL OR available <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No copies of this book are available';
    END IF;
END//

-- Reduce stock when a book is issued
CREATE TRIGGER after_loan_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NULL THEN
        UPDATE books SET copies_available = copies_available - 1
        WHERE book_id = NEW.book_id;
    END IF;
END//

-- Increase stock when a book is returned
CREATE TRIGGER after_loan_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF OLD.return_date IS NULL AND NEW.return_date IS NOT NULL THEN
        UPDATE books SET copies_available = copies_available + 1
        WHERE book_id = NEW.book_id;
    END IF;
END//

-- ---------- STORED PROCEDURES ----------

DROP PROCEDURE IF EXISTS issue_book//
CREATE PROCEDURE issue_book(IN p_book_id INT, IN p_member_id INT)
BEGIN
    -- Loan period is 14 days. The trigger checks availability and updates stock.
    INSERT INTO loans (book_id, member_id, issue_date, due_date)
    VALUES (p_book_id, p_member_id, CURRENT_DATE, DATE_ADD(CURRENT_DATE, INTERVAL 14 DAY));
END//

DROP PROCEDURE IF EXISTS return_book//
CREATE PROCEDURE return_book(IN p_loan_id INT)
BEGIN
    DECLARE v_due DATE;
    DECLARE v_returned DATE;
    DECLARE v_days_late INT DEFAULT 0;

    SELECT due_date, return_date INTO v_due, v_returned
    FROM loans WHERE loan_id = p_loan_id;

    IF v_due IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found';
    ELSEIF v_returned IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book already returned';
    ELSE
        UPDATE loans SET return_date = CURRENT_DATE WHERE loan_id = p_loan_id;

        SET v_days_late = DATEDIFF(CURRENT_DATE, v_due);
        IF v_days_late > 0 THEN
            INSERT INTO fines (loan_id, amount) VALUES (p_loan_id, v_days_late * 2);
        END IF;
    END IF;
END//

DELIMITER ;

-- Try it:
--   CALL issue_book(3, 10);
--   CALL return_book(21);
--   SELECT * FROM overdue_books;
