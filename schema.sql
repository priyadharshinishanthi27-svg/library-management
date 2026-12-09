-- ============================================================
-- Library Management System - Schema
-- Database: MySQL 8.0+
-- Run order: schema.sql -> seed_data.sql -> views_triggers.sql -> queries.sql
-- ============================================================

DROP DATABASE IF EXISTS library;
CREATE DATABASE library CHARACTER SET utf8mb4;
USE library;

-- Authors -----------------------------------------------------
CREATE TABLE authors (
    author_id   INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL
);

-- Books -------------------------------------------------------
CREATE TABLE books (
    book_id           INT PRIMARY KEY AUTO_INCREMENT,
    title             VARCHAR(200) NOT NULL,
    isbn              VARCHAR(20)  UNIQUE,
    total_copies      INT NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    copies_available  INT NOT NULL DEFAULT 1 CHECK (copies_available >= 0),
    CHECK (copies_available <= total_copies)
);

-- Many-to-many link between books and authors -----------------
CREATE TABLE book_authors (
    book_id    INT NOT NULL,
    author_id  INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id)   REFERENCES books(book_id)     ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- Members -----------------------------------------------------
CREATE TABLE members (
    member_id  INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    join_date  DATE NOT NULL DEFAULT (CURRENT_DATE)
);

-- Loans -------------------------------------------------------
CREATE TABLE loans (
    loan_id      INT PRIMARY KEY AUTO_INCREMENT,
    book_id      INT  NOT NULL,
    member_id    INT  NOT NULL,
    issue_date   DATE NOT NULL,
    due_date     DATE NOT NULL,
    return_date  DATE NULL,
    FOREIGN KEY (book_id)   REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    CHECK (due_date >= issue_date),
    CHECK (return_date IS NULL OR return_date >= issue_date)
);

-- Fines (Rs. 2 per day late) ----------------------------------
CREATE TABLE fines (
    fine_id    INT PRIMARY KEY AUTO_INCREMENT,
    loan_id    INT NOT NULL UNIQUE,
    amount     DECIMAL(8,2) NOT NULL CHECK (amount >= 0),
    paid       BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

-- Indexes for common lookups ----------------------------------
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_book   ON loans(book_id);
CREATE INDEX idx_loans_due    ON loans(due_date);
