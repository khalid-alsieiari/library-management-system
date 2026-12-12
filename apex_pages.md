# Oracle APEX application pages

The front end is built in Oracle APEX on top of this schema, with separate
Admin and Librarian roles.

| Page | Purpose | Key objects |
|---|---|---|
| Login | Role-based sign-in (Admin / Librarian) | APEX authentication |
| Dashboard | Counts: books, members, active loans, overdue, unpaid fines | v_active_loans, v_member_fines |
| Book Catalog | Searchable interactive report, add/edit books | v_book_catalog |
| Members | Member CRUD, suspend/activate | members |
| Borrow | Form calling `borrow_book` | procedures.sql |
| Return | Form calling `return_book`, shows fine if late | procedures.sql |
| Reservations | Waiting list, ready-for-collection | reservations |
| Fines | Unpaid fines, pay/waive | fines, pay_fine |
| Reports | Popular books, overdue list, loans per category | views_reports.sql |

Validation in APEX mirrors the PL/SQL rules (max 3 loans, active members
only, copies available) so users get friendly messages, while the database
procedures and triggers remain the final guard.
