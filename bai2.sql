CREATE DATABASE sales_management;
USE sales_management;

CREATE TABLE customers(
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    gender BIT NOT NULL,
    birth_date DATE NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE
);

CREATE TABLE categories(
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products(
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK(price >= 0),
    stock INT NOT NULL CHECK(stock >= 0),
    category_id INT,
    FOREIGN KEY(category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders(
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'PENDING',
    FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_detail(
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK(quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK(unit_price >= 0),
    PRIMARY KEY(order_id, product_id),
    FOREIGN KEY(order_id) REFERENCES orders(order_id),
    FOREIGN KEY(product_id) REFERENCES products(product_id)
);

INSERT INTO customers(full_name, gender, birth_date, email, phone)
VALUES
('Nguyen Van A', 1, '2000-05-10', 'a@gmail.com', '0901111111'),
('Tran Thi B', 0, '1998-08-20', 'b@gmail.com', '0902222222'),
('Le Van C', 1, '2005-03-15', 'c@gmail.com', '0903333333'),
('Pham Thi D', 0, '2003-11-01', 'd@gmail.com', '0904444444'),
('Hoang Van E', 1, '1995-07-25', 'e@gmail.com', '0905555555');

INSERT INTO categories(category_name)
VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('The thao'),
('Sach');

INSERT INTO products(product_name, price, stock, category_id)
VALUES
('Laptop', 20000000, 10, 1),
('Iphone', 15000000, 15, 1),
('Ao Hoodie', 500000, 30, 2),
('May giat', 7000000, 5, 3),
('Giay the thao', 1200000, 20, 4);

INSERT INTO orders(customer_id, status)
VALUES
(1, 'COMPLETED'),
(2, 'PENDING'),
(3, 'COMPLETED'),
(1, 'CANCELLED'),
(4, 'COMPLETED');

INSERT INTO order_detail(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 20000000),
(1, 3, 2, 500000),
(2, 2, 1, 15000000),
(3, 5, 1, 1200000),
(5, 4, 1, 7000000);

UPDATE products
SET price = 18000000
WHERE product_id = 1;

UPDATE customers
SET email = 'newemail@gmail.com'
WHERE customer_id = 2;

DELETE FROM order_detail
WHERE order_id = 2 AND product_id = 2;

SELECT 
    full_name AS ho_ten,
    email AS thu_dien_tu,
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS gioi_tinh
FROM customers;

SELECT 
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM customers
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id,
    c.full_name,
    o.order_date,
    o.status
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id;

SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM categories c
INNER JOIN products p
ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

SELECT *
FROM customers
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM orders
);

SELECT 
    c.category_name,
    SUM(od.quantity * od.unit_price) AS revenue
FROM categories c
INNER JOIN products p
ON c.category_id = p.category_id
INNER JOIN order_detail od
ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.unit_price) AS total_revenue
        FROM order_detail od
        INNER JOIN products p
        ON od.product_id = p.product_id
        GROUP BY p.category_id
    ) AS temp
);

SELECT *
FROM products p1
WHERE price = (
    SELECT MAX(price)
    FROM products p2
    WHERE p1.category_id = p2.category_id
);

SELECT *
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_id IN (
        SELECT order_id
        FROM order_detail
        WHERE product_id IN (
            SELECT product_id
            FROM products
            WHERE category_id = (
                SELECT category_id
                FROM categories
                WHERE category_name = 'Dien tu'
            )
        )
    )
);