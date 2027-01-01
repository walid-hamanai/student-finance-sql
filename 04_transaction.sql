-- StudentFinance
-- 04_transaction.sql
-- Demonstrates how a transaction prevents an accidental
-- modification of a student's monthly budget.

-- Step 1: Display the original budget.
-- Expected amount: 600 MAD.

SELECT budget_id, limit_amount
FROM budgets
WHERE budget_id = 1;

-- Step 2: Create a recovery point.

SAVEPOINT before_mistake;

-- Step 3: Simulate an accidental budget increase.

UPDATE budgets
SET limit_amount = limit_amount + 1000
WHERE budget_id = 1;

-- Step 4: Display the incorrect amount.
-- Expected amount: 1600 MAD.

SELECT budget_id, limit_amount
FROM budgets
WHERE budget_id = 1;

-- Step 5: Undo the accidental modification.

ROLLBACK TO before_mistake;

-- Step 6: Verify that the original amount is restored.
-- Expected amount: 600 MAD.

SELECT budget_id, limit_amount
FROM budgets
WHERE budget_id = 1;

COMMIT;

/*
CONCLUSION:
The SAVEPOINT allows the database to reverse an incorrect
financial modification before it is permanently committed.
The original budget of 600 MAD is preserved.
*/
