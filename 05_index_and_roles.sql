-- An index helps searches by title once the table is large.
CREATE INDEX IF NOT EXISTS idx_book_title ON Book(title);
SELECT book_id, title FROM Book WHERE title = 'Clean Code';

-- Each role sees only what its job needs.
DO $$
DECLARE r TEXT;
BEGIN
    FOREACH r IN ARRAY ARRAY['librarian', 'assistant', 'auditor'] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('CREATE ROLE %I', r);
        END IF;
    END LOOP;
END $$;

GRANT SELECT ON Book TO librarian;
GRANT SELECT ON Member TO assistant;
REVOKE SELECT ON Member FROM assistant;
GRANT SELECT ON v_unpaid_fines TO auditor;

SELECT has_table_privilege('librarian', 'book', 'SELECT')           AS librarian_reads_books,
       has_table_privilege('assistant', 'member', 'SELECT')         AS assistant_reads_members,
       has_table_privilege('auditor', 'v_unpaid_fines', 'SELECT')   AS auditor_reads_unpaid_fines,
       has_table_privilege('auditor', 'member', 'SELECT')           AS auditor_reads_members;
