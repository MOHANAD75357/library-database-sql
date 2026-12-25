-- Rules that stop bad data. Each block tries something invalid and checks that it is refused.
ALTER TABLE Book DROP CONSTRAINT IF EXISTS chk_book_year;
ALTER TABLE Book ADD CONSTRAINT chk_book_year CHECK (published_year > 1800);
ALTER TABLE Fine DROP CONSTRAINT IF EXISTS chk_fine_amount_max;
ALTER TABLE Fine ADD CONSTRAINT chk_fine_amount_max CHECK (amount <= 100);

DO $$
BEGIN
    INSERT INTO Member VALUES (90, 'Copy Example', 'alice@example.com', NULL, CURRENT_DATE);
    RAISE EXCEPTION 'TEST FAILED: duplicate email was accepted';
EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK: duplicate email refused';
END $$;

DO $$
BEGIN
    INSERT INTO Book VALUES (190, 'Too Old', 'Example', 1750, 'History');
    RAISE EXCEPTION 'TEST FAILED: year 1750 was accepted';
EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK: year 1750 refused';
END $$;

DO $$
BEGIN
    UPDATE Fine SET amount = 150 WHERE fine_id = 302;
    RAISE EXCEPTION 'TEST FAILED: fine of 150 was accepted';
EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK: fine above 100 refused';
END $$;

-- A domain is a reusable type with its own rule: ###-###-####
DROP DOMAIN IF EXISTS phone_dom CASCADE;
CREATE DOMAIN phone_dom AS VARCHAR(15) CHECK (VALUE ~ '^[0-9]{3}-[0-9]{3}-[0-9]{4}$');
ALTER TABLE Member ALTER COLUMN phone TYPE phone_dom USING phone::phone_dom;

DO $$
BEGIN
    UPDATE Member SET phone = '5550100001' WHERE member_id = 1;
    RAISE EXCEPTION 'TEST FAILED: badly formatted phone was accepted';
EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK: badly formatted phone refused';
END $$;

-- Deleting a member also deletes their loans, and the fines on those loans.
BEGIN;
DELETE FROM Member WHERE member_id = 2;
SELECT (SELECT COUNT(*) FROM Loan WHERE member_id = 2) AS loans_left,
       (SELECT COUNT(*) FROM Fine WHERE fine_id = 302)  AS fines_left;
ROLLBACK;
