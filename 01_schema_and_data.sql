-- Small library database: tables and made-up sample data (PostgreSQL)
DROP MATERIALIZED VIEW IF EXISTS mv_members_2023;
DROP TABLE IF EXISTS Fine, Loan, Book, Member CASCADE;
DROP DOMAIN IF EXISTS phone_dom;

CREATE TABLE Member (
    member_id INT PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100) UNIQUE,          -- optional, but never shared
    phone     VARCHAR(15),
    join_date DATE NOT NULL
);

CREATE TABLE Book (
    book_id        INT PRIMARY KEY,
    title          VARCHAR(200) NOT NULL,
    author         VARCHAR(100) NOT NULL,
    published_year INT,
    category       VARCHAR(50)
);

CREATE TABLE Loan (
    loan_id     INT PRIMARY KEY,
    member_id   INT NOT NULL REFERENCES Member(member_id) ON DELETE CASCADE,
    book_id     INT NOT NULL REFERENCES Book(book_id) ON DELETE CASCADE,
    loan_date   DATE NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    CHECK (due_date >= loan_date)
);

CREATE TABLE Fine (
    fine_id INT PRIMARY KEY,
    loan_id INT NOT NULL UNIQUE REFERENCES Loan(loan_id) ON DELETE CASCADE,
    amount  NUMERIC(6, 2) NOT NULL CHECK (amount >= 0),
    status  VARCHAR(10) NOT NULL CHECK (status IN ('Paid', 'Unpaid'))
);

INSERT INTO Member VALUES
    (1, 'Alice Example', 'alice@example.com', '555-010-0001', '2022-09-01'),
    (2, 'Bilal Example', 'bilal@example.com', '555-010-0002', '2023-01-15'),
    (3, 'Chloe Example', NULL,                '555-010-0003', '2024-02-20');

INSERT INTO Book VALUES
    (101, 'Clean Code',              'Robert C. Martin',  2008, 'Programming'),
    (102, 'Introduction to Algorithms', 'Thomas H. Cormen', 1990, 'Programming'),
    (103, 'Pride and Prejudice',     'Jane Austen',       1813, 'Fiction');

INSERT INTO Loan VALUES
    (201, 1, 101, '2023-03-01', '2023-03-15', '2023-03-20'),
    (202, 1, 102, '2024-05-01', '2024-05-15', NULL),
    (203, 2, 103, '2023-11-01', '2023-11-15', NULL);

INSERT INTO Fine VALUES
    (301, 201, 2.50, 'Paid'),
    (302, 203, 8.00, 'Unpaid');
