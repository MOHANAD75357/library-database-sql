-- Member 1 returns book 102. The first try is undone, the second is saved.
BEGIN;
UPDATE Loan SET return_date = CURRENT_DATE WHERE loan_id = 202;
ROLLBACK;
SELECT loan_id, return_date IS NULL AS still_on_loan FROM Loan WHERE loan_id = 202;

BEGIN;
UPDATE Loan SET return_date = CURRENT_DATE WHERE loan_id = 202;
COMMIT;
SELECT loan_id, return_date IS NULL AS still_on_loan FROM Loan WHERE loan_id = 202;
