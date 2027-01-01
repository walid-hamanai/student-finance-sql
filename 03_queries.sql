-- StudentFinance
-- 03_queries.sql
-- Ten analytical questions, SQL queries and expected results.
-- Monetary values are expressed in Moroccan dirhams (MAD).

-- QUESTION 1:
-- Who are the registered students?

SELECT student_id,
       first_name || ' ' || last_name AS full_name,
       university
FROM students
ORDER BY full_name;

/*
RESULT:
101 | Demo Student 101 | INSEA
102 | Demo Student 102 | ENSIAS
103 | Demo Student 103 | INSEA
104 | Demo Student 104 | INPT
105 | Demo Student 105 | INSEA
*/


-- QUESTION 2:
-- Which individual expenses exceed 200 MAD?

SELECT t.transaction_id,
       t.student_id,
       c.category_name,
       t.amount,
       NVL(t.description, 'Not specified') AS details
FROM transactions t
JOIN categories c
    ON t.category_id = c.category_id
WHERE c.category_type = 'EXPENSE'
    AND t.amount > 200
ORDER BY t.amount DESC, t.transaction_id;

/*
RESULT: 50 transactions.

Transaction ID | Student ID | Category | Amount | Details

10 | 102 | Food | 650 | Meals
36 | 102 | Food | 650 | Not specified
62 | 102 | Food | 650 | Meals
88 | 102 | Food | 650 | Meals
22 | 104 | Accommodation | 600 | Rent
48 | 104 | Accommodation | 600 | Rent
74 | 104 | Accommodation | 600 | Rent
12 | 102 | Accommodation | 500 | Rent
20 | 104 | Food | 500 | Meals
38 | 102 | Accommodation | 500 | Rent
46 | 104 | Food | 500 | Not specified
64 | 102 | Accommodation | 500 | Rent
72 | 104 | Food | 500 | Meals
90 | 102 | Accommodation | 500 | Rent
3  | 101 | Food | 450 | Meals
29 | 101 | Food | 450 | Meals
55 | 101 | Food | 450 | Meals
81 | 101 | Food | 450 | Not specified
16 | 103 | Food | 400 | Meals
42 | 103 | Food | 400 | Meals
68 | 103 | Food | 400 | Meals
94 | 103 | Food | 400 | Meals
25 | 101 | Food | 380 | Meals
51 | 101 | Food | 380 | Not specified
77 | 101 | Food | 380 | Meals
5  | 101 | Accommodation | 350 | Student residence
17 | 103 | Accommodation | 350 | Residence
26 | 101 | Accommodation | 350 | Residence
31 | 101 | Accommodation | 350 | Not specified
43 | 103 | Accommodation | 350 | Residence
52 | 101 | Accommodation | 350 | Residence
57 | 101 | Accommodation | 350 | Student residence
69 | 103 | Accommodation | 350 | Residence
78 | 101 | Accommodation | 350 | Residence
83 | 101 | Accommodation | 350 | Student residence
95 | 103 | Accommodation | 350 | Residence
13 | 102 | Entertainment | 300 | Leisure
39 | 102 | Entertainment | 300 | Leisure
65 | 102 | Entertainment | 300 | Leisure
91 | 102 | Entertainment | 300 | Not specified
21 | 104 | Transport | 250 | Transport
23 | 104 | Entertainment | 250 | Not specified
47 | 104 | Transport | 250 | Transport
49 | 104 | Entertainment | 250 | Not specified
73 | 104 | Transport | 250 | Transport
75 | 104 | Entertainment | 250 | Not specified
11 | 102 | Transport | 220 | Transport
37 | 102 | Transport | 220 | Transport
63 | 102 | Transport | 220 | Transport
89 | 102 | Transport | 220 | Transport
*/


-- QUESTION 3:
-- How much has each student spent?

SELECT s.student_id,
       s.first_name,
       s.last_name,
       SUM(CASE
           WHEN c.category_type = 'EXPENSE'
           THEN t.amount ELSE 0
       END) AS total_expenses
FROM students s
LEFT JOIN transactions t
    ON s.student_id = t.student_id
LEFT JOIN categories c
    ON t.category_id = c.category_id
GROUP BY s.student_id, s.first_name, s.last_name
ORDER BY total_expenses DESC;

/*
RESULT:
101 | Demo Student 101 | 7910
102 | Demo Student 102 | 6680
104 | Demo Student 104 | 4800
103 | Demo Student 103 | 3800
105 | Demo Student 105 | 0

Student 105 is retained because of the LEFT JOIN.
*/


-- QUESTION 4:
-- Which categories account for the most spending?

SELECT c.category_name,
       NVL(SUM(t.amount), 0) AS total_spent,
       COUNT(t.transaction_id) AS transaction_count
FROM categories c
LEFT JOIN transactions t
    ON c.category_id = t.category_id
WHERE c.category_type = 'EXPENSE'
GROUP BY c.category_name
ORDER BY total_spent DESC;

/*
RESULT:
Category      | Total spent | Transaction count
Food          | 8640        | 18
Accommodation | 7650        | 18
Entertainment | 2750        | 11
Transport     | 2350        | 11
Education     | 1400        | 8
Internet      | 400         | 4

Food represents the largest expense category.
*/


-- QUESTION 5:
-- Which students exceeded their monthly budgets?

SELECT b.student_id,
       c.category_name,
       b.budget_month,
       b.limit_amount,
       NVL(SUM(t.amount), 0) AS actual_spending,
       NVL(SUM(t.amount), 0) - b.limit_amount
           AS overspending
FROM budgets b
JOIN categories c
    ON b.category_id = c.category_id
LEFT JOIN transactions t
    ON b.student_id = t.student_id
    AND b.category_id = t.category_id
    AND TRUNC(t.transaction_date, 'MM')
        = TRUNC(b.budget_month, 'MM')
WHERE c.category_type = 'EXPENSE'
GROUP BY b.budget_id, b.student_id,
         c.category_name, b.budget_month,
         b.limit_amount
HAVING NVL(SUM(t.amount), 0) > b.limit_amount
ORDER BY overspending DESC;

/*
RESULT:
Student | Category | Month | Limit | Spending | Excess

102 | Food          | 2026-12 | 550 | 2600 | 2050
101 | Food          | 2026-12 | 600 | 1800 | 1200
103 | Food          | 2026-12 | 500 | 1600 | 1100
104 | Food          | 2026-12 | 450 | 1500 | 1050
102 | Entertainment | 2026-12 | 200 | 1200 | 1000
101 | Entertainment | 2026-12 | 150 | 800  | 650
104 | Transport     | 2026-12 | 200 | 750  | 550
101 | Transport     | 2026-12 | 200 | 720  | 520
*/


-- QUESTION 6:
-- Which students spend more than the average spender?

WITH spending AS (
    SELECT t.student_id,
           SUM(t.amount) AS total_expenses
    FROM transactions t
    JOIN categories c
        ON t.category_id = c.category_id
    WHERE c.category_type = 'EXPENSE'
    GROUP BY t.student_id
)
SELECT student_id, total_expenses
FROM spending
WHERE total_expenses > (
    SELECT AVG(total_expenses)
    FROM spending
)
ORDER BY total_expenses DESC;

/*
RESULT:
101 | 7910
102 | 6680

Average among students with expenses: 5797.50 MAD.
*/


-- QUESTION 7:
-- Which students have no recorded transactions?

SELECT s.student_id,
       s.first_name,
       s.last_name
FROM students s
LEFT JOIN transactions t
    ON s.student_id = t.student_id
WHERE t.transaction_id IS NULL;

/*
RESULT:
105 | Demo | Student 105

An inner join would exclude this student.
*/


-- QUESTION 8:
-- What is each student's recorded net cash flow?

SELECT s.student_id,
       SUM(CASE
           WHEN c.category_type = 'INCOME'
           THEN t.amount ELSE 0
       END) AS total_income,
       SUM(CASE
           WHEN c.category_type = 'EXPENSE'
           THEN t.amount ELSE 0
       END) AS total_expenses,
       SUM(CASE
           WHEN c.category_type = 'INCOME'
           THEN t.amount
           WHEN c.category_type = 'EXPENSE'
           THEN -t.amount
           ELSE 0
       END) AS net_cash_flow
FROM students s
LEFT JOIN transactions t
    ON s.student_id = t.student_id
LEFT JOIN categories c
    ON t.category_id = c.category_id
GROUP BY s.student_id
ORDER BY net_cash_flow DESC;

/*
RESULT:
Student | Income | Expenses | Net cash flow

101 | 16000 | 7910 | 8090
103 | 11200 | 3800 | 7400
102 | 7200  | 6680 | 520
105 | 0     | 0    | 0
104 | 4500  | 4800 | -300

Student 104 has a recorded deficit of 300 MAD.
Student 105 has no financial records, not a verified zero bank balance.
*/


-- QUESTION 9:
-- How close are students to achieving their savings goals?

SELECT student_id,
       goal_name,
       target_amount,
       saved_amount,
       target_amount - saved_amount AS remaining_amount,
       ROUND(
           saved_amount / NULLIF(target_amount, 0) * 100,
           2
       ) AS progress_percentage
FROM savings_goals
ORDER BY progress_percentage DESC NULLS LAST,
         student_id, goal_id;

/*
RESULT:
Student | Goal | Target | Saved | Remaining | Progress

103 | Professional certification | 2000 | 1200 | 800  | 60%
101 | Emergency fund             | 3000 | 800  | 2200 | 26.67%
101 | New laptop                 | 6000 | 1500 | 4500 | 25%
102 | Summer vacation             | 4000 | 1000 | 3000 | 25%
104 | New smartphone              | 3500 | 500  | 3000 | 14.29%
*/


-- QUESTION 10:
-- Which spending budgets require financial intervention?
-- Innovation: early-warning classification based on budget consumption.

SELECT b.student_id,
       c.category_name,
       b.budget_month,
       b.limit_amount,
       NVL(SUM(t.amount), 0) AS actual_spending,
       ROUND(
           NVL(SUM(t.amount), 0)
           / NULLIF(b.limit_amount, 0) * 100,
           2
       ) AS consumption_percentage,
       CASE
           WHEN b.limit_amount <= 0
               THEN 'CHECK BUDGET'
           WHEN NVL(SUM(t.amount), 0) > b.limit_amount
               THEN 'OVER BUDGET'
           WHEN NVL(SUM(t.amount), 0) >= b.limit_amount * 0.8
               THEN 'WARNING'
           ELSE 'ON TRACK'
       END AS financial_status
FROM budgets b
JOIN categories c
    ON b.category_id = c.category_id
LEFT JOIN transactions t
    ON b.student_id = t.student_id
    AND b.category_id = t.category_id
    AND TRUNC(t.transaction_date, 'MM')
        = TRUNC(b.budget_month, 'MM')
WHERE c.category_type = 'EXPENSE'
GROUP BY b.budget_id, b.student_id,
         c.category_name, b.budget_month,
         b.limit_amount
ORDER BY consumption_percentage DESC NULLS LAST;

/*
RESULT: December 2026 budgets.

Student | Category | Limit | Spending | Consumption | Status

102 | Entertainment | 200 | 1200 | 600.00% | OVER BUDGET
101 | Entertainment | 150 | 800  | 533.33% | OVER BUDGET
102 | Food          | 550 | 2600 | 472.73% | OVER BUDGET
104 | Transport     | 200 | 750  | 375.00% | OVER BUDGET
101 | Transport     | 200 | 720  | 360.00% | OVER BUDGET
104 | Food          | 450 | 1500 | 333.33% | OVER BUDGET
103 | Food          | 500 | 1600 | 320.00% | OVER BUDGET
101 | Food          | 600 | 1800 | 300.00% | OVER BUDGET

DECISION:
Student 102's entertainment budget requires particular attention,
with consumption reaching 600% of its allocated limit.

LIMITATION:
The data is synthetic and generated transactions repeat some
financial patterns. All eight recorded budgets are exceeded.
The 80% warning threshold is a project design choice.
*/
