-- =====================================================================
-- Library Management System - Oracle Database schema
-- Higher Colleges of Technology, Abu Dhabi - Application Development
-- Khalid Faraj Alsieiari
-- Tables, constraints, sequences and indexes for the Oracle APEX app.
-- =====================================================================

CREATE SEQUENCE members_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE books_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE loans_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE reservations_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE fines_seq START WITH 1 INCREMENT BY 1;

CREATE TABLE categories (
    category_id   NUMBER PRIMARY KEY,
    category_name VARCHAR2(60) NOT NULL UNIQUE
);

CREATE TABLE authors (
    author_id   NUMBER PRIMARY KEY,
    full_name   VARCHAR2(120) NOT NULL,
    nationality VARCHAR2(60)
);

CREATE TABLE members (
    member_id   NUMBER DEFAULT members_seq.NEXTVAL PRIMARY KEY,
    full_name   VARCHAR2(120) NOT NULL,
    email       VARCHAR2(120) NOT NULL UNIQUE,
    phone       VARCHAR2(20),
    member_type VARCHAR2(20) DEFAULT 'STUDENT'
                CHECK (member_type IN ('STUDENT','STAFF','PUBLIC')),
    joined_date DATE DEFAULT SYSDATE NOT NULL,
    status      VARCHAR2(15) DEFAULT 'ACTIVE'
                CHECK (status IN ('ACTIVE','SUSPENDED','EXPIRED'))
);

CREATE TABLE books (
    book_id       NUMBER DEFAULT books_seq.NEXTVAL PRIMARY KEY,
    title         VARCHAR2(250) NOT NULL,
    author_id     NUMBER REFERENCES authors(author_id),
    category_id   NUMBER REFERENCES categories(category_id),
    isbn          VARCHAR2(20) UNIQUE,
    publisher     VARCHAR2(120),
    publish_year  NUMBER(4) CHECK (publish_year BETWEEN 1000 AND 2100),
    total_copies  NUMBER DEFAULT 1 CHECK (total_copies >= 0),
    available_copies NUMBER DEFAULT 1 CHECK (available_copies >= 0),
    shelf_location VARCHAR2(30),
    CONSTRAINT chk_copies CHECK (available_copies <= total_copies)
);

CREATE TABLE loans (
    loan_id     NUMBER DEFAULT loans_seq.NEXTVAL PRIMARY KEY,
    member_id   NUMBER NOT NULL REFERENCES members(member_id),
    book_id     NUMBER NOT NULL REFERENCES books(book_id),
    loan_date   DATE DEFAULT SYSDATE NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    renewed     NUMBER(1) DEFAULT 0 CHECK (renewed IN (0,1)),
    status      VARCHAR2(15) DEFAULT 'ACTIVE'
                CHECK (status IN ('ACTIVE','RETURNED','OVERDUE','LOST')),
    CONSTRAINT chk_loan_dates CHECK (due_date >= loan_date),
    CONSTRAINT chk_return_date CHECK (return_date IS NULL OR return_date >= loan_date)
);

CREATE TABLE reservations (
    reservation_id NUMBER DEFAULT reservations_seq.NEXTVAL PRIMARY KEY,
    member_id      NUMBER NOT NULL REFERENCES members(member_id),
    book_id        NUMBER NOT NULL REFERENCES books(book_id),
    reserved_date  DATE DEFAULT SYSDATE NOT NULL,
    expiry_date    DATE,
    status         VARCHAR2(15) DEFAULT 'WAITING'
                   CHECK (status IN ('WAITING','READY','COLLECTED','EXPIRED','CANCELLED'))
);

CREATE TABLE fines (
    fine_id    NUMBER DEFAULT fines_seq.NEXTVAL PRIMARY KEY,
    loan_id    NUMBER NOT NULL REFERENCES loans(loan_id),
    amount     NUMBER(8,2) NOT NULL CHECK (amount >= 0),
    issued_date DATE DEFAULT SYSDATE NOT NULL,
    paid_date  DATE,
    status     VARCHAR2(10) DEFAULT 'UNPAID' CHECK (status IN ('UNPAID','PAID','WAIVED'))
);

CREATE TABLE audit_log (
    audit_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR2(40),
    action     VARCHAR2(10),
    record_id  NUMBER,
    changed_by VARCHAR2(60) DEFAULT USER,
    changed_at TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_book ON loans(book_id);
CREATE INDEX idx_loans_status_due ON loans(status, due_date);
CREATE INDEX idx_books_title ON books(UPPER(title));
CREATE INDEX idx_reservations_book ON reservations(book_id, status);
