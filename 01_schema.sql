CREATE TABLE students (
    student_id NUMBER PRIMARY KEY,
    first_name VARCHAR2(50) NOT NULL,
    last_name VARCHAR2(50) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    university VARCHAR2(100)
);

CREATE TABLE categories (
    category_id NUMBER PRIMARY KEY,
    category_name VARCHAR2(50) NOT NULL UNIQUE,
    category_type VARCHAR2(10) NOT NULL,
    CHECK (category_type IN ('INCOME', 'EXPENSE'))
);

CREATE TABLE transactions (
    transaction_id NUMBER PRIMARY KEY,
    student_id NUMBER NOT NULL,
    category_id NUMBER NOT NULL,
    amount NUMBER(10,2) NOT NULL,
    transaction_date DATE NOT NULL,
    description VARCHAR2(200),

    CHECK (amount > 0),

    FOREIGN KEY (student_id)
        REFERENCES students(student_id),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

CREATE TABLE budgets (
    budget_id NUMBER PRIMARY KEY,
    student_id NUMBER NOT NULL,
    category_id NUMBER NOT NULL,
    budget_month DATE NOT NULL,
    limit_amount NUMBER(10,2) NOT NULL,

    CHECK (limit_amount > 0),

    CHECK (budget_month = TRUNC(budget_month, 'MM')),

    UNIQUE (student_id, category_id, budget_month),

    FOREIGN KEY (student_id)
        REFERENCES students(student_id),

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);

CREATE TABLE savings_goals (
    goal_id NUMBER PRIMARY KEY,
    student_id NUMBER NOT NULL,
    goal_name VARCHAR2(100) NOT NULL,
    target_amount NUMBER(10,2) NOT NULL,
    saved_amount NUMBER(10,2) DEFAULT 0 NOT NULL,
    target_date DATE,

    CHECK (target_amount > 0),
    CHECK (saved_amount >= 0),

    FOREIGN KEY (student_id)
        REFERENCES students(student_id)
);
