-- Views save a query. A materialized view also saves its result until it is refreshed.
CREATE OR REPLACE VIEW v_books_on_loan AS
SELECT b.book_id, b.title, b.author, l.loan_date, l.due_date, m.name AS member_name
FROM Book b
JOIN Loan l   ON b.book_id = l.book_id
JOIN Member m ON l.member_id = m.member_id
WHERE l.return_date IS NULL;

CREATE OR REPLACE VIEW v_unpaid_fines AS
SELECT f.fine_id, f.amount, f.status, m.member_id, m.name, m.email
FROM Fine f
JOIN Loan l   ON f.loan_id = l.loan_id
JOIN Member m ON l.member_id = m.member_id
WHERE f.status = 'Unpaid';

SELECT * FROM v_books_on_loan ORDER BY book_id;
SELECT * FROM v_unpaid_fines;

-- The plan shows PostgreSQL reading the tables behind the view.
EXPLAIN SELECT * FROM v_books_on_loan;

-- Members who borrowed at least one book in 2023
DROP MATERIALIZED VIEW IF EXISTS mv_members_2023;
CREATE MATERIALIZED VIEW mv_members_2023 AS
SELECT DISTINCT m.member_id, m.name, m.email, m.join_date
FROM Member m
JOIN Loan l ON l.member_id = m.member_id
WHERE l.loan_date >= DATE '2023-01-01'
  AND l.loan_date <  DATE '2024-01-01';

CREATE UNIQUE INDEX idx_mv_members_2023 ON mv_members_2023(member_id);
REFRESH MATERIALIZED VIEW mv_members_2023;
SELECT * FROM mv_members_2023 ORDER BY member_id;
