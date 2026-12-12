-- Library Management System (Oracle Database / PL-SQL)
CREATE TABLE members (member_id NUMBER PRIMARY KEY, full_name VARCHAR2(100), email VARCHAR2(100) UNIQUE, joined DATE DEFAULT SYSDATE);
CREATE TABLE books (book_id NUMBER PRIMARY KEY, title VARCHAR2(200), author VARCHAR2(100), isbn VARCHAR2(20) UNIQUE, copies NUMBER DEFAULT 1 CHECK (copies >= 0));
CREATE TABLE loans (loan_id NUMBER PRIMARY KEY, member_id NUMBER REFERENCES members(member_id), book_id NUMBER REFERENCES books(book_id),
  loan_date DATE DEFAULT SYSDATE, due_date DATE, return_date DATE, fine NUMBER DEFAULT 0);
CREATE OR REPLACE PROCEDURE borrow_book(p_member NUMBER, p_book NUMBER) AS
  v_copies NUMBER;
BEGIN
  SELECT copies INTO v_copies FROM books WHERE book_id = p_book FOR UPDATE;
  IF v_copies < 1 THEN RAISE_APPLICATION_ERROR(-20001, 'No copies available'); END IF;
  INSERT INTO loans VALUES ((SELECT NVL(MAX(loan_id),0)+1 FROM loans), p_member, p_book, SYSDATE, SYSDATE+14, NULL, 0);
  UPDATE books SET copies = copies - 1 WHERE book_id = p_book;
END;
/
CREATE OR REPLACE PROCEDURE return_book(p_loan NUMBER) AS
BEGIN
  UPDATE loans SET return_date = SYSDATE,
    fine = GREATEST(0, SYSDATE - due_date) * 1  -- AED 1 per late day
  WHERE loan_id = p_loan AND return_date IS NULL;
  UPDATE books SET copies = copies + 1 WHERE book_id = (SELECT book_id FROM loans WHERE loan_id = p_loan);
END;
/
