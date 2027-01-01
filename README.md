# StudentFinance

An Oracle SQL database for student financial management.

## 1. Project Overview

University students regularly receive money from family support,
scholarships and other sources. However, managing food, transport,
accommodation and educational expenses can be difficult without
a structured financial tracking system.

StudentFinance is designed to help students monitor their income,
expenses, monthly budgets and savings objectives.

The objective is to transform financial records into useful
indicators that support better financial decisions.

## 2. Main Features

- Income and expense tracking.
- Spending analysis by student and category.
- Monthly budget monitoring.
- Savings goal progress measurement.
- Identification of students with negative recorded cash flow.
- Financial early-warning classification.
- Transaction protection against accidental modifications.

## 3. Database Architecture

The database contains five related tables.

| Table | Purpose | Number of rows |
|---|---|---:|
| STUDENTS | Fictional student profiles | 5 |
| CATEGORIES | Income and expense categories | 8 |
| TRANSACTIONS | Financial transactions | 96 |
| BUDGETS | Monthly spending limits | 8 |
| SAVINGS_GOALS | Individual savings objectives | 5 |
| **Total** | | **122** |

### Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENTS ||--o{ TRANSACTIONS : records
    STUDENTS ||--o{ BUDGETS : defines
    STUDENTS ||--o{ SAVINGS_GOALS : sets
    CATEGORIES ||--o{ TRANSACTIONS : classifies
    CATEGORIES ||--o{ BUDGETS : concerns

    STUDENTS {
        NUMBER student_id PK
        VARCHAR2 first_name
        VARCHAR2 last_name
        VARCHAR2 email
        VARCHAR2 university
    }

    CATEGORIES {
        NUMBER category_id PK
        VARCHAR2 category_name
        VARCHAR2 category_type
    }

    TRANSACTIONS {
        NUMBER transaction_id PK
        NUMBER student_id FK
        NUMBER category_id FK
        NUMBER amount
        DATE transaction_date
        VARCHAR2 description
    }

    BUDGETS {
        NUMBER budget_id PK
        NUMBER student_id FK
        NUMBER category_id FK
        DATE budget_month
        NUMBER limit_amount
    }

    SAVINGS_GOALS {
        NUMBER goal_id PK
        NUMBER student_id FK
        VARCHAR2 goal_name
        NUMBER target_amount
        NUMBER saved_amount
        DATE target_date
    }
```

## 4. Data Integrity

The database uses the following SQL constraints:

- PRIMARY KEY: uniquely identifies each record.
- FOREIGN KEY: maintains relationships between tables.
- NOT NULL: prevents missing mandatory values.
- UNIQUE: prevents duplicate emails, category names and budgets.
- CHECK: validates monetary amounts, category types and budget dates.

The fictional dataset also includes 17 NULL transaction descriptions
and a student without transactions, allowing meaningful
demonstrations of NULL handling and outer joins.

## 5. Analytical Questions

The project answers ten financial questions:

1. Who are the registered students?
2. Which expenses exceed 200 MAD?
3. How much has each student spent?
4. Which categories account for the most spending?
5. Which students have exceeded their monthly budgets?
6. Which students spend more than the average spender?
7. Which students have no recorded transactions?
8. What is each student's recorded net cash flow?
9. How close are students to achieving their savings goals?
10. Which spending budgets require financial intervention?

The SQL queries and expected results are available in
[03_queries.sql](03_queries.sql).

## 6. Innovation: Financial Early-Warning Indicator

Unlike a simple expense tracker, StudentFinance classifies
monthly budgets according to their consumption percentage.

| Budget consumption | Status |
|---|---|
| Below 80% | ON TRACK |
| 80% to 100% | WARNING |
| Above 100% | OVER BUDGET |

The warning threshold is a configurable project design choice.

The objective is to help students identify financial problems
before or after exceeding their spending limits.

### Example findings

In the fictional dataset:

- Food represents the largest expense category, with 8,640 MAD.
- Student 104 has a negative recorded cash flow of 300 MAD.
- Student 102's entertainment spending reaches 600% of the
  corresponding budget.

These indicators illustrate how a database can support decisions
rather than simply store information.

## 7. Transaction Safety

The project simulates an accidental increase of a monthly budget
from 600 MAD to 1,600 MAD.

A SAVEPOINT and ROLLBACK restore the original amount.

This demonstrates how transaction management protects financial
information from accidental modifications.

## 8. How to Run the Project

Requirements:

- Oracle Database or Oracle FreeSQL.
- An empty database schema.

Open the SQL worksheet and execute the following files in order:

1. [01_schema.sql](01_schema.sql) — Create tables and constraints.
2. [02_data.sql](02_data.sql) — Insert fictional data.
3. [03_queries.sql](03_queries.sql) — Execute analytical queries.
4. [04_transaction.sql](04_transaction.sql) — Demonstrate rollback.

Use the Run Script option when executing complete SQL files.

To verify the number of records, execute:

```sql
SELECT
    (SELECT COUNT(*) FROM students) +
    (SELECT COUNT(*) FROM categories) +
    (SELECT COUNT(*) FROM transactions) +
    (SELECT COUNT(*) FROM budgets) +
    (SELECT COUNT(*) FROM savings_goals)
    AS total_rows
FROM dual;
```

Expected result: 122.

## 9. Dataset Limitations and Privacy

The dataset is fictional and uses anonymized student profiles
and non-real email addresses.

Additional transactions are generated from initial fictional
financial patterns. Consequently, some patterns are repeated
and spending levels may not represent realistic student behaviour.

The results demonstrate SQL functionality and should not be
interpreted as conclusions about real university students.

## 10. Course Skills and AI Declaration

- [SKILLS.md](SKILLS.md): twelve selected SQL skills.
- [AI.md](AI.md): declaration of AI assistance.

## Academic Context

Individual SQL-2026 course project.
INSEA — Institut National de Statistique et d'Économie Appliquée.
