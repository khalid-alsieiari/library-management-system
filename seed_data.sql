-- Seed / sample data
INSERT INTO categories VALUES (1, 'AI');
INSERT INTO categories VALUES (2, 'Computer Science');
INSERT INTO categories VALUES (3, 'Databases');
INSERT INTO categories VALUES (4, 'Networks');
INSERT INTO categories VALUES (5, 'Programming');
INSERT INTO categories VALUES (6, 'Software Engineering');
INSERT INTO authors VALUES (1, 'Abraham Silberschatz', NULL);
INSERT INTO authors VALUES (2, 'Andrew Hunt', NULL);
INSERT INTO authors VALUES (3, 'Andrew Tanenbaum', NULL);
INSERT INTO authors VALUES (4, 'Eric Matthes', NULL);
INSERT INTO authors VALUES (5, 'Erich Gamma', NULL);
INSERT INTO authors VALUES (6, 'Ian Sommerville', NULL);
INSERT INTO authors VALUES (7, 'Kathy Sierra', NULL);
INSERT INTO authors VALUES (8, 'Robert C. Martin', NULL);
INSERT INTO authors VALUES (9, 'Robert Lafore', NULL);
INSERT INTO authors VALUES (10, 'Stuart Russell', NULL);
INSERT INTO authors VALUES (11, 'Thomas H. Cormen', NULL);

INSERT INTO members (full_name,email,phone,member_type) VALUES ('Khalid Faraj Alsieiari','khalid2446702@gmail.com','+971502446702','STUDENT');
INSERT INTO members (full_name,email,member_type) VALUES ('Ahmed Al Mansoori','ahmed@example.ae','STUDENT');
INSERT INTO members (full_name,email,member_type) VALUES ('Fatima Al Suwaidi','fatima@example.ae','STUDENT');
INSERT INTO members (full_name,email,member_type) VALUES ('Mariam Al Ketbi','mariam@example.ae','STUDENT');
INSERT INTO members (full_name,email,member_type) VALUES ('Omar Al Hashimi','omar@example.ae','STUDENT');
INSERT INTO members (full_name,email,member_type) VALUES ('Sara Al Falasi','sara@example.ae','STUDENT');

INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Clean Code',8,5,'9780000000001',3,3,'A-1');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Introduction to Algorithms',11,2,'9780000000002',4,4,'A-2');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Database System Concepts',1,3,'9780000000003',5,5,'A-3');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('The Pragmatic Programmer',2,5,'9780000000004',2,2,'A-4');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Artificial Intelligence: A Modern Approach',10,1,'9780000000005',3,3,'A-5');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Computer Networks',3,4,'9780000000006',4,4,'A-6');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Operating System Concepts',1,2,'9780000000007',5,5,'A-7');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Head First Java',7,5,'9780000000008',2,2,'A-8');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Python Crash Course',4,5,'9780000000009',3,3,'A-9');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Design Patterns',5,6,'9780000000010',4,4,'A-10');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Software Engineering',6,6,'9780000000011',5,5,'A-11');
INSERT INTO books (title,author_id,category_id,isbn,total_copies,available_copies,shelf_location) VALUES ('Data Structures and Algorithms in Java',9,2,'9780000000012',2,2,'A-12');

COMMIT;
