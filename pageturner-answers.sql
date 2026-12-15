USE bookstore;

-- ============================================
-- PageTurner Bookstore
-- Student Workshop 7w
-- Version 7.2
-- All 30 SQL Questions
-- ============================================


-- ============================================
-- TIER 1: QUERYING A SINGLE TABLE
-- ============================================

-- Q1
-- List every book's title and price,
-- with the most expensive first.

SELECT title, price
FROM books
ORDER BY price DESC;


-- Q2
-- Show titles and publication years of all
-- books published after the year 2000.

SELECT title, publication_year
FROM books
WHERE publication_year > 2000;


-- Q3
-- List the full details of all customers
-- from the USA.

SELECT *
FROM customers
WHERE country = 'USA';


-- Q4
-- List each country only once.

SELECT DISTINCT country
FROM customers;


-- Q5
-- Show the 5 cheapest books.

SELECT title, price
FROM books
ORDER BY price ASC
LIMIT 5;


-- Q6
-- Find every book whose title contains
-- the word Foundation.

SELECT *
FROM books
WHERE title LIKE '%Foundation%';


-- Q7
-- List all books that are out of stock.

SELECT *
FROM books
WHERE stock_quantity = 0;



-- ============================================
-- TIER 2: SUMMARIZING DATA
-- ============================================

-- Q8
-- How many books does the store carry?

SELECT COUNT(*) AS total_books
FROM books;


-- Q9
-- Average book price rounded to 2 decimals.

SELECT ROUND(AVG(price), 2) AS average_price
FROM books;


-- Q10
-- Highest and lowest book prices.

SELECT
    MAX(price) AS highest_price,
    MIN(price) AS lowest_price
FROM books;


-- Q11
-- Count books in each genre.

SELECT
    genre_id,
    COUNT(*) AS total_books
FROM books
GROUP BY genre_id;


-- Q12
-- Total stock quantity in each genre.

SELECT
    genre_id,
    SUM(stock_quantity) AS total_stock
FROM books
GROUP BY genre_id;


-- Q13
-- Genres containing more than 3 books.

SELECT
    genre_id,
    COUNT(*) AS total_books
FROM books
GROUP BY genre_id
HAVING COUNT(*) > 3;


-- Q14
-- Count orders for each order status.

SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status;



-- ============================================
-- TIER 3: COMBINING TABLES WITH JOINS
-- ============================================

-- Q15
-- Show each book title and author's full name.

SELECT
    b.title,
    CONCAT(a.first_name, ' ', a.last_name)
        AS author_name
FROM books b
INNER JOIN authors a
    ON b.author_id = a.author_id;


-- Q16
-- Show each book title and genre name.

SELECT
    b.title,
    g.name AS genre_name
FROM books b
INNER JOIN genres g
    ON b.genre_id = g.genre_id;


-- Q17
-- Show order ID, order date,
-- and customer's full name.

SELECT
    o.order_id,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id;


-- Q18
-- Show each order item's book title,
-- quantity, and unit price.

SELECT
    b.title,
    oi.quantity,
    oi.unit_price
FROM order_items oi
INNER JOIN books b
    ON oi.book_id = b.book_id;


-- Q19
-- Show every author and number of books.
-- Include authors with zero books.

SELECT
    CONCAT(a.first_name, ' ', a.last_name)
        AS author_name,
    COUNT(b.book_id) AS total_books
FROM authors a
LEFT JOIN books b
    ON a.author_id = b.author_id
GROUP BY
    a.author_id,
    a.first_name,
    a.last_name;


-- Q20
-- Show every customer and number of orders.
-- Include customers with zero orders.

SELECT
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;


-- Q21
-- Average rating for each reviewed book.
-- Round to 1 decimal place.

SELECT
    b.title,
    ROUND(AVG(r.rating), 1) AS average_rating
FROM books b
INNER JOIN reviews r
    ON b.book_id = r.book_id
GROUP BY
    b.book_id,
    b.title;



-- ============================================
-- TIER 4: SUBQUERIES
-- ============================================

-- Q22
-- Find books priced above average.

SELECT
    title,
    price
FROM books
WHERE price > (
    SELECT AVG(price)
    FROM books
);


-- Q23
-- Find books that have never been ordered.

SELECT
    b.title
FROM books b
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.book_id = b.book_id
);


-- Q24
-- Find customers who never placed an order.

SELECT
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);


-- Q25
-- Find the book with the most reviews.

SELECT
    b.title,
    COUNT(r.review_id) AS total_reviews
FROM books b
INNER JOIN reviews r
    ON b.book_id = r.book_id
GROUP BY
    b.book_id,
    b.title
ORDER BY total_reviews DESC
LIMIT 1;



-- ============================================
-- TIER 5: STRETCH CHALLENGES
-- ============================================

-- Q26
-- Find the single book with the most
-- total copies sold.

SELECT
    b.title,
    SUM(oi.quantity) AS total_copies_sold
FROM books b
INNER JOIN order_items oi
    ON b.book_id = oi.book_id
GROUP BY
    b.book_id,
    b.title
ORDER BY total_copies_sold DESC
LIMIT 1;


-- Q27
-- Total revenue generated by each genre.
-- Highest revenue first.

SELECT
    g.name AS genre_name,
    SUM(oi.quantity * oi.unit_price)
        AS total_revenue
FROM genres g
INNER JOIN books b
    ON g.genre_id = b.genre_id
INNER JOIN order_items oi
    ON b.book_id = oi.book_id
GROUP BY
    g.genre_id,
    g.name
ORDER BY total_revenue DESC;


-- Q28
-- Total amount spent by each customer.
-- Include customers who never ordered as 0.
-- Highest spender first.

SELECT
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    COALESCE(
        SUM(oi.quantity * oi.unit_price),
        0
    ) AS total_spent
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spent DESC;


-- Q29
-- Find the author with the highest
-- average review rating across all books.

SELECT
    CONCAT(a.first_name, ' ', a.last_name)
        AS author_name,
    ROUND(AVG(r.rating), 2)
        AS average_rating
FROM authors a
INNER JOIN books b
    ON a.author_id = b.author_id
INNER JOIN reviews r
    ON b.book_id = r.book_id
GROUP BY
    a.author_id,
    a.first_name,
    a.last_name
ORDER BY average_rating DESC
LIMIT 1;


-- Q30
-- Find the most expensive book
-- in each genre.
-- Includes ties if books share the
-- highest price in their genre.

SELECT
    g.name AS genre_name,
    b.title,
    b.price
FROM books b
INNER JOIN genres g
    ON b.genre_id = g.genre_id
WHERE b.price = (
    SELECT MAX(b2.price)
    FROM books b2
    WHERE b2.genre_id = b.genre_id
)
ORDER BY
    g.name,
    b.title;


-- ============================================
-- END OF WORKSHOP
-- ============================================