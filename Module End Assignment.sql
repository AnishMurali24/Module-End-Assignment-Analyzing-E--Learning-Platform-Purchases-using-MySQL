Create Database learning;

Show databases;
use learning;

CREATE TABLE learners (
    learner_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT NOT NULL,
    course_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    purchase_date DATE NOT NULL,
    FOREIGN KEY (learner_id) REFERENCES learners(learner_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO learners (learner_id, full_name, country)
VALUES
(101, 'John Smith', 'USA'),
(102, 'Priya Sharma', 'India'),
(103, 'Emily Johnson', 'Canada'),
(104, 'David Lee', 'Australia'),
(105, 'Ahmed Khan', 'UAE');

INSERT INTO courses (course_id, course_name, category, unit_price)
VALUES
(201, 'SQL Fundamentals', 'Database', 120.00),
(202, 'Python Programming', 'Programming', 180.00),
(203, 'Power BI Essentials', 'Analytics', 150.00),
(204, 'Agile Scrum Master', 'Management', 220.00),
(205, 'Machine Learning Basics', 'AI', 300.00);

INSERT INTO purchases (purchase_id, learner_id, course_id, quantity, purchase_date)
VALUES
(1, 101, 201, 1, '2026-01-10'),
(2, 102, 202, 2, '2026-01-12'),
(3, 103, 203, 1, '2026-01-15'),
(4, 104, 204, 3, '2026-01-18'),
(5, 105, 205, 1, '2026-01-20'),
(6, 101, 203, 2, '2026-01-22'),
(7, 102, 201, 1, '2026-01-25'),
(8, 103, 205, 2, '2026-01-28');

Describe purchases;
Describe courses;
Describe learners;



/*Display: Learner name, Course name, Category, Quantity, Total amount, Purchase date */
/*Inner Join*/
SELECT
    l.full_name AS Learner_Name,
    c.course_name AS Course_Name,
    c.category AS Category,
    p.quantity AS Quantity,
    FORMAT(c.unit_price * p.quantity, 2) AS Total_Amount,
    p.purchase_date AS Purchase_Date
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
ORDER BY (c.unit_price * p.quantity) DESC;


/* Q1. Display each learner’s total spending with their country. */
SELECT
    l.full_name AS Learner_Name,
    l.country AS Country,
    FORMAT(SUM(c.unit_price * p.quantity), 2) AS Total_Spending
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.full_name,
    l.country
ORDER BY
    SUM(c.unit_price * p.quantity) DESC;
/*Q2. Find the top 3 most purchased courses by quantity. */
SELECT
    c.course_name AS Course_Name,
    c.category AS Category,
    SUM(p.quantity) AS Total_Quantity_Purchased
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.course_id,
    c.course_name,
    c.category
ORDER BY
    Total_Quantity_Purchased DESC
LIMIT 3;

/*Q3. Show each category’s: 
● Total revenue 
● Number of unique learners */

SELECT
    c.category AS Category,
    FORMAT(SUM(c.unit_price * p.quantity), 2) AS Total_Revenue,
    COUNT(DISTINCT p.learner_id) AS Unique_Learners
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.category
ORDER BY
    SUM(c.unit_price * p.quantity) DESC;
/*Q4. List learners who purchased from more than one category. */
SELECT
    l.learner_id AS Learner_ID,
    l.full_name AS Learner_Name,
    COUNT(DISTINCT c.category) AS Categories_Purchased
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.full_name
HAVING
    COUNT(DISTINCT c.category) > 1
ORDER BY
    Categories_Purchased DESC,
    Learner_Name;
/*Q5. Identify courses never purchased.*/
SELECT
    c.course_id AS Course_ID,
    c.course_name AS Course_Name,
    c.category AS Category,
    FORMAT(c.unit_price, 2) AS Unit_Price
FROM courses c
LEFT JOIN purchases p
    ON c.course_id = p.course_id
WHERE p.course_id IS NULL;
/*Q6. Find learners whose total spending is above the average learner spending. */
SELECT
    l.learner_id AS Learner_ID,
    l.full_name AS Learner_Name,
    l.country AS Country,
    FORMAT(SUM(c.unit_price * p.quantity), 2) AS Total_Spending
FROM learners l
INNER JOIN purchases p
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.full_name,
    l.country
HAVING
    SUM(c.unit_price * p.quantity) >
    (
        SELECT AVG(Total_Spending)
        FROM
        (
            SELECT
                SUM(c.unit_price * p.quantity) AS Total_Spending
            FROM purchases p
            INNER JOIN courses c
                ON p.course_id = c.course_id
            GROUP BY p.learner_id
        ) AS AvgSpending
    )
ORDER BY
    SUM(c.unit_price * p.quantity) DESC;
    
/*Q7. Display courses whose price is higher than any course in the ‘Management’ category. */
SELECT
    course_id AS Course_ID,
    course_name AS Course_Name,
    category AS Category,
    FORMAT(unit_price, 2) AS Unit_Price
FROM courses
WHERE unit_price > ANY
(
    SELECT unit_price
    FROM courses
    WHERE category = 'Management'
)
ORDER BY unit_price DESC;    

/*Q8 . Find learners who spent more than the average spending in their country. */
WITH LearnerSpending AS (
    SELECT
        l.learner_id,
        l.full_name,
        l.country,
        SUM(c.unit_price * p.quantity) AS Total_Spending
    FROM learners l
    INNER JOIN purchases p
        ON l.learner_id = p.learner_id
    INNER JOIN courses c
        ON p.course_id = c.course_id
    GROUP BY
        l.learner_id,
        l.full_name,
        l.country
)
SELECT
    learner_id AS Learner_ID,
    full_name AS Learner_Name,
    country AS Country,
    FORMAT(Total_Spending, 2) AS Total_Spending
FROM LearnerSpending ls
WHERE Total_Spending >
(
    SELECT AVG(ls2.Total_Spending)
    FROM LearnerSpending ls2
    WHERE ls2.country = ls.country
)
ORDER BY
    country,
    Total_Spending DESC;
    
/*Q9. Use a CTE to calculate total spending per learner, then:  */
WITH LearnerSpending AS (
    SELECT
        l.learner_id,
        l.full_name,
        l.country,
        SUM(c.unit_price * p.quantity) AS Total_Spending
    FROM learners l
    INNER JOIN purchases p
        ON l.learner_id = p.learner_id
    INNER JOIN courses c
        ON p.course_id = c.course_id
    GROUP BY
        l.learner_id,
        l.full_name,
        l.country
)
SELECT
    learner_id AS Learner_ID,
    full_name AS Learner_Name,
    country AS Country,
    FORMAT(Total_Spending, 2) AS Total_Spending
FROM LearnerSpending
WHERE Total_Spending > 500
ORDER BY Total_Spending DESC;

/*Q10. CASE Expression */
WITH LearnerSpending AS (
    SELECT
        l.learner_id,
        l.full_name,
        l.country,
        SUM(c.unit_price * p.quantity) AS Total_Spending
    FROM learners l
    INNER JOIN purchases p
        ON l.learner_id = p.learner_id
    INNER JOIN courses c
        ON p.course_id = c.course_id
    GROUP BY
        l.learner_id,
        l.full_name,
        l.country
)
SELECT
    learner_id AS Learner_ID,
    full_name AS Learner_Name,
    country AS Country,
    FORMAT(Total_Spending, 2) AS Total_Spending,
    CASE
        WHEN Total_Spending > 500 THEN 'High Value'
        WHEN Total_Spending BETWEEN 300 AND 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Learner_Category
FROM LearnerSpending
ORDER BY Total_Spending DESC;

/*Q11 .  NULL Handling 
● Display all courses and replace NULL purchase counts with 0 using: IFNULL() or 
COALESCE() */
SELECT
    c.course_id AS Course_ID,
    c.course_name AS Course_Name,
    c.category AS Category,
    IFNULL(SUM(p.quantity), 0) AS Purchase_Count
FROM courses c
LEFT JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.course_id,
    c.course_name,
    c.category
ORDER BY
    Purchase_Count DESC;


/* Create a view: category_performance_view */    
CREATE VIEW category_performance_view AS
SELECT
    c.category AS Category,
    SUM(c.unit_price * p.quantity) AS Total_Revenue,
    COUNT(p.purchase_id) AS Number_of_Purchases,
    ROUND(AVG(c.unit_price * p.quantity), 2) AS Average_Revenue_Per_Purchase
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.category;

SELECT * 
FROM category_performance_view;