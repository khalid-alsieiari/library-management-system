-- =====================================================================
-- PL/SQL procedures and functions: borrow, return, renew, reserve, fines
-- Business rules: 14-day loan, max 3 active loans per member,
-- AED 1 fine per late day, one renewal of 7 days.
-- =====================================================================

CREATE OR REPLACE PROCEDURE borrow_book(p_member IN NUMBER, p_book IN NUMBER) AS
    v_copies NUMBER;
    v_active NUMBER;
    v_status members.status%TYPE;
BEGIN
    SELECT status INTO v_status FROM members WHERE member_id = p_member;
    IF v_status <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Member is not active');
    END IF;
    SELECT COUNT(*) INTO v_active FROM loans
     WHERE member_id = p_member AND status = 'ACTIVE';
    IF v_active >= 3 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Member already has 3 active loans');
    END IF;
    SELECT available_copies INTO v_copies FROM books
     WHERE book_id = p_book FOR UPDATE;
    IF v_copies < 1 THEN
        RAISE_APPLICATION_ERROR(-20003, 'No copies available - reserve the book instead');
    END IF;
    INSERT INTO loans (member_id, book_id, loan_date, due_date)
    VALUES (p_member, p_book, SYSDATE, SYSDATE + 14);
    UPDATE books SET available_copies = available_copies - 1 WHERE book_id = p_book;
    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Member or book not found');
END;
/

CREATE OR REPLACE PROCEDURE return_book(p_loan IN NUMBER) AS
    v_book loans.book_id%TYPE;
    v_due  loans.due_date%TYPE;
    v_late NUMBER;
BEGIN
    SELECT book_id, due_date INTO v_book, v_due FROM loans
     WHERE loan_id = p_loan AND status IN ('ACTIVE','OVERDUE') FOR UPDATE;
    UPDATE loans SET return_date = SYSDATE, status = 'RETURNED' WHERE loan_id = p_loan;
    UPDATE books SET available_copies = available_copies + 1 WHERE book_id = v_book;
    v_late := GREATEST(0, TRUNC(SYSDATE) - TRUNC(v_due));
    IF v_late > 0 THEN
        INSERT INTO fines (loan_id, amount) VALUES (p_loan, v_late * 1);
    END IF;
    -- Offer the copy to the longest-waiting reservation
    UPDATE reservations SET status = 'READY', expiry_date = SYSDATE + 3
     WHERE reservation_id = (SELECT MIN(reservation_id) FROM reservations
                              WHERE book_id = v_book AND status = 'WAITING');
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE renew_loan(p_loan IN NUMBER) AS
    v_renewed loans.renewed%TYPE;
    v_waiting NUMBER;
BEGIN
    SELECT renewed INTO v_renewed FROM loans
     WHERE loan_id = p_loan AND status = 'ACTIVE' FOR UPDATE;
    IF v_renewed = 1 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Loan was already renewed once');
    END IF;
    SELECT COUNT(*) INTO v_waiting FROM reservations r
      JOIN loans l ON l.book_id = r.book_id
     WHERE l.loan_id = p_loan AND r.status = 'WAITING';
    IF v_waiting > 0 THEN
        RAISE_APPLICATION_ERROR(-20006, 'Another member is waiting for this book');
    END IF;
    UPDATE loans SET due_date = due_date + 7, renewed = 1 WHERE loan_id = p_loan;
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE reserve_book(p_member IN NUMBER, p_book IN NUMBER) AS
BEGIN
    INSERT INTO reservations (member_id, book_id) VALUES (p_member, p_book);
    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE pay_fine(p_fine IN NUMBER) AS
BEGIN
    UPDATE fines SET status = 'PAID', paid_date = SYSDATE
     WHERE fine_id = p_fine AND status = 'UNPAID';
    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Fine not found or already paid');
    END IF;
    COMMIT;
END;
/

CREATE OR REPLACE FUNCTION member_unpaid_fines(p_member IN NUMBER) RETURN NUMBER AS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(f.amount),0) INTO v_total
      FROM fines f JOIN loans l ON l.loan_id = f.loan_id
     WHERE l.member_id = p_member AND f.status = 'UNPAID';
    RETURN v_total;
END;
/

CREATE OR REPLACE FUNCTION book_availability(p_book IN NUMBER) RETURN VARCHAR2 AS
    v_copies NUMBER;
BEGIN
    SELECT available_copies INTO v_copies FROM books WHERE book_id = p_book;
    RETURN CASE WHEN v_copies > 0 THEN v_copies || ' copy(ies) available'
                ELSE 'All copies on loan' END;
END;
/

-- Nightly job body: mark overdue loans and expire stale reservations
CREATE OR REPLACE PROCEDURE nightly_maintenance AS
BEGIN
    UPDATE loans SET status = 'OVERDUE'
     WHERE status = 'ACTIVE' AND due_date < TRUNC(SYSDATE);
    UPDATE reservations SET status = 'EXPIRED'
     WHERE status = 'READY' AND expiry_date < SYSDATE;
    COMMIT;
END;
/
