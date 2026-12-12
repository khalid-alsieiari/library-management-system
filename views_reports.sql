-- Views and report queries used by the Oracle APEX pages

CREATE OR REPLACE VIEW v_active_loans AS
SELECT l.loan_id, m.full_name AS member_name, b.title, l.loan_date, l.due_date,
       GREATEST(0, TRUNC(SYSDATE) - TRUNC(l.due_date)) AS days_late
  FROM loans l
  JOIN members m ON m.member_id = l.member_id
  JOIN books b   ON b.book_id = l.book_id
 WHERE l.status IN ('ACTIVE','OVERDUE');

CREATE OR REPLACE VIEW v_overdue_loans AS
SELECT * FROM v_active_loans WHERE days_late > 0;

CREATE OR REPLACE VIEW v_book_catalog AS
SELECT b.book_id, b.title, a.full_name AS author, c.category_name,
       b.total_copies, b.available_copies, b.shelf_location
  FROM books b
  LEFT JOIN authors a    ON a.author_id = b.author_id
  LEFT JOIN categories c ON c.category_id = b.category_id;

CREATE OR REPLACE VIEW v_member_fines AS
SELECT m.member_id, m.full_name, COUNT(f.fine_id) AS unpaid_fines,
       NVL(SUM(f.amount),0) AS total_unpaid_aed
  FROM members m
  LEFT JOIN loans l ON l.member_id = m.member_id
  LEFT JOIN fines f ON f.loan_id = l.loan_id AND f.status = 'UNPAID'
 GROUP BY m.member_id, m.full_name;

CREATE OR REPLACE VIEW v_popular_books AS
SELECT b.title, COUNT(l.loan_id) AS times_borrowed
  FROM books b LEFT JOIN loans l ON l.book_id = b.book_id
 GROUP BY b.title ORDER BY times_borrowed DESC;

-- Report: loans per category this month
-- SELECT c.category_name, COUNT(*) AS loans
--   FROM loans l JOIN books b ON b.book_id=l.book_id
--   JOIN categories c ON c.category_id=b.category_id
--  WHERE l.loan_date >= TRUNC(SYSDATE,'MM') GROUP BY c.category_name;

-- Report: members with unpaid fines over AED 10
-- SELECT * FROM v_member_fines WHERE total_unpaid_aed > 10;
