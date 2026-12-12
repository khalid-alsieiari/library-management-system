# Library Management System

Web application for members, books, loans, reservations and fines with separate Admin and Librarian roles, built with **Oracle APEX, Oracle Database and PL/SQL** by Khalid Faraj Alsieiari (Higher Colleges of Technology, Abu Dhabi).

## Features
- Book catalog with authors, categories, ISBN, shelf location and copy tracking
- Members with types (student/staff/public) and active/suspended status
- Borrow/return/renew with business rules: 14-day loans, max 3 active loans, one 7-day renewal, AED 1/day late fines
- Reservations queue: returned copies are offered to the longest-waiting member
- Fines issuing/payment, audit log triggers, nightly overdue maintenance
- Reporting views: active/overdue loans, popular books, member fines, catalog

## Files
```
schema.sql         tables, constraints, sequences, indexes
seed_data.sql      sample categories, authors, members, books
procedures.sql     borrow_book, return_book, renew_loan, reserve_book, pay_fine, functions
triggers.sql       audit trail + integrity guards
views_reports.sql  APEX reporting views and report queries
apex_pages.md      Oracle APEX page design (Admin / Librarian)
```

## Run order
```sql
@schema.sql
@seed_data.sql
@procedures.sql
@triggers.sql
@views_reports.sql
EXEC borrow_book(1, 1);
SELECT * FROM v_active_loans;
```

## Tech
Oracle APEX, Oracle Database, PL/SQL, SQL
