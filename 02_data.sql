-- StudentFinance
-- 02_data.sql
-- Inserts 122 fictional records into the database.

-- 1. Students (5 rows)

INSERT INTO students VALUES (101, 'Demo', 'Student 101', 'student101@example.invalid', 'INSEA');
INSERT INTO students VALUES (102, 'Demo', 'Student 102', 'student102@example.invalid', 'ENSIAS');
INSERT INTO students VALUES (103, 'Demo', 'Student 103', 'student103@example.invalid', 'INSEA');
INSERT INTO students VALUES (104, 'Demo', 'Student 104', 'student104@example.invalid', 'INPT');
INSERT INTO students VALUES (105, 'Demo', 'Student 105', 'student105@example.invalid', 'INSEA');

-- 2. Categories (8 rows)

INSERT INTO categories VALUES (1, 'Family Support', 'INCOME');
INSERT INTO categories VALUES (2, 'Scholarship', 'INCOME');
INSERT INTO categories VALUES (3, 'Food', 'EXPENSE');
INSERT INTO categories VALUES (4, 'Transport', 'EXPENSE');
INSERT INTO categories VALUES (5, 'Accommodation', 'EXPENSE');
INSERT INTO categories VALUES (6, 'Entertainment', 'EXPENSE');
INSERT INTO categories VALUES (7, 'Education', 'EXPENSE');
INSERT INTO categories VALUES (8, 'Internet', 'EXPENSE');

-- 3. Initial transactions (26 rows)

INSERT INTO transactions VALUES (1, 101, 1, 2000, DATE '2026-12-01', 'Family allowance');
INSERT INTO transactions VALUES (2, 101, 2, 500, DATE '2026-12-03', 'Scholarship');
INSERT INTO transactions VALUES (3, 101, 3, 450, DATE '2026-12-10', 'Meals');
INSERT INTO transactions VALUES (4, 101, 4, 180, DATE '2026-12-12', 'Train tickets');
INSERT INTO transactions VALUES (5, 101, 5, 350, DATE '2026-12-05', 'Student residence');
INSERT INTO transactions VALUES (6, 101, 6, 200, DATE '2026-12-18', 'Leisure');
INSERT INTO transactions VALUES (7, 101, 7, 150, DATE '2026-12-20', 'Books');
INSERT INTO transactions VALUES (8, 101, 8, 100, DATE '2026-12-22', 'Internet');
INSERT INTO transactions VALUES (9, 102, 1, 1800, DATE '2026-12-01', 'Family allowance');
INSERT INTO transactions VALUES (10, 102, 3, 650, DATE '2026-12-10', 'Meals');
INSERT INTO transactions VALUES (11, 102, 4, 220, DATE '2026-12-12', 'Transport');
INSERT INTO transactions VALUES (12, 102, 5, 500, DATE '2026-12-04', 'Rent');
INSERT INTO transactions VALUES (13, 102, 6, 300, DATE '2026-12-19', 'Leisure');
INSERT INTO transactions VALUES (14, 103, 1, 2200, DATE '2026-12-01', 'Family allowance');
INSERT INTO transactions VALUES (15, 103, 2, 600, DATE '2026-12-03', 'Scholarship');
INSERT INTO transactions VALUES (16, 103, 3, 400, DATE '2026-12-11', 'Meals');
INSERT INTO transactions VALUES (17, 103, 5, 350, DATE '2026-12-05', 'Residence');
INSERT INTO transactions VALUES (18, 103, 7, 200, DATE '2026-12-15', 'Study materials');
INSERT INTO transactions VALUES (19, 104, 1, 1500, DATE '2026-12-01', 'Family allowance');
INSERT INTO transactions VALUES (20, 104, 3, 500, DATE '2026-12-11', 'Meals');
INSERT INTO transactions VALUES (21, 104, 4, 250, DATE '2026-12-14', 'Transport');
INSERT INTO transactions VALUES (22, 104, 5, 600, DATE '2026-12-05', 'Rent');
INSERT INTO transactions VALUES (23, 104, 6, 250, DATE '2026-12-20', NULL);
INSERT INTO transactions VALUES (24, 101, 1, 2000, DATE '2026-11-01', 'Family allowance');
INSERT INTO transactions VALUES (25, 101, 3, 380, DATE '2026-11-15', 'Meals');
INSERT INTO transactions VALUES (26, 101, 5, 350, DATE '2026-11-05', 'Residence');

-- 4. Generate 70 additional fictional transactions.
-- Existing student and category IDs preserve referential integrity.
-- Some descriptions are deliberately NULL.

INSERT INTO transactions (
    transaction_id,
    student_id,
    category_id,
    amount,
    transaction_date,
    description
)
SELECT
    (SELECT MAX(transaction_id) FROM transactions) + g.n,
    t.student_id,
    t.category_id,
    t.amount,
    TRUNC(t.transaction_date, 'MM') + MOD(g.n - 1, 28),
    CASE
        WHEN MOD(g.n, 5) = 0 THEN NULL
        ELSE t.description
    END
FROM (
    SELECT LEVEL AS n
    FROM dual
    CONNECT BY LEVEL <= 70
) g
JOIN (
    SELECT transactions.*,
           ROW_NUMBER() OVER (ORDER BY transaction_id) AS rn,
           COUNT(*) OVER () AS cnt
    FROM transactions
) t
ON t.rn = MOD(g.n - 1, t.cnt) + 1;

-- 5. Monthly budgets (8 rows)

INSERT INTO budgets VALUES (1, 101, 3, DATE '2026-12-01', 600);
INSERT INTO budgets VALUES (2, 101, 4, DATE '2026-12-01', 200);
INSERT INTO budgets VALUES (3, 101, 6, DATE '2026-12-01', 150);
INSERT INTO budgets VALUES (4, 102, 3, DATE '2026-12-01', 550);
INSERT INTO budgets VALUES (5, 102, 6, DATE '2026-12-01', 200);
INSERT INTO budgets VALUES (6, 103, 3, DATE '2026-12-01', 500);
INSERT INTO budgets VALUES (7, 104, 4, DATE '2026-12-01', 200);
INSERT INTO budgets VALUES (8, 104, 3, DATE '2026-12-01', 450);

-- 6. Savings goals (5 rows)

INSERT INTO savings_goals VALUES (1, 101, 'New laptop', 6000, 1500, DATE '2027-06-30');
INSERT INTO savings_goals VALUES (2, 101, 'Emergency fund', 3000, 800, DATE '2027-05-31');
INSERT INTO savings_goals VALUES (3, 102, 'Summer vacation', 4000, 1000, DATE '2027-07-01');
INSERT INTO savings_goals VALUES (4, 103, 'Professional certification', 2000, 1200, DATE '2027-04-01');
INSERT INTO savings_goals VALUES (5, 104, 'New smartphone', 3500, 500, DATE '2027-08-01');

-- Permanently save the fictional dataset.

COMMIT;
