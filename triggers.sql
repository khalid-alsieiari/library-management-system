-- Triggers: audit trail and data-integrity guards

CREATE OR REPLACE TRIGGER trg_loans_audit
AFTER INSERT OR UPDATE OR DELETE ON loans FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id)
    VALUES ('LOANS',
            CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
            NVL(:NEW.loan_id, :OLD.loan_id));
END;
/

CREATE OR REPLACE TRIGGER trg_books_audit
AFTER INSERT OR UPDATE OR DELETE ON books FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, action, record_id)
    VALUES ('BOOKS',
            CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
            NVL(:NEW.book_id, :OLD.book_id));
END;
/

-- A suspended member cannot borrow (defence in depth with borrow_book)
CREATE OR REPLACE TRIGGER trg_check_member_active
BEFORE INSERT ON loans FOR EACH ROW
DECLARE v_status members.status%TYPE;
BEGIN
    SELECT status INTO v_status FROM members WHERE member_id = :NEW.member_id;
    IF v_status <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20010, 'Suspended/expired members cannot borrow');
    END IF;
END;
/

-- Keep available_copies inside sane bounds
CREATE OR REPLACE TRIGGER trg_copies_bounds
BEFORE UPDATE OF available_copies ON books FOR EACH ROW
BEGIN
    IF :NEW.available_copies < 0 THEN :NEW.available_copies := 0; END IF;
    IF :NEW.available_copies > :NEW.total_copies THEN
        :NEW.available_copies := :NEW.total_copies;
    END IF;
END;
/
