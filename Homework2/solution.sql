DROP table if exists Orders cascade;
DROP table if exists Products  cascade;
DROP table if exists Order_Items cascade;
CREATE TABLE Orders (
    o_id SERIAL PRIMARY KEY,
    order_date DATE NOT NULL
);

CREATE TABLE Products (
    p_name TEXT PRIMARY KEY,
    price MONEY NOT NULL
);

CREATE TABLE Order_Items (
    order_id INT NOT NULL,
    product_name TEXT NOT NULL,
    amount numeric(7,2) NOT NULL default 1 CHECK (amount > 0),
    PRIMARY KEY (order_id, product_name),
    FOREIGN KEY (order_id) REFERENCES Orders(o_id),
    FOREIGN KEY (product_name) REFERENCES Products(p_name)
);


INSERT INTO Orders (order_date) VALUES ('1939-09-01');
INSERT INTO Orders (order_date) VALUES ('1945-09-02');

INSERT INTO Products (p_name, price) VALUES ('p1', 19.84);
INSERT INTO Products (p_name, price) VALUES ('p2', 420.69);

INSERT INTO Order_Items (order_id, product_name)
VALUES 
    (1, 'p1'),
    (1, 'p2');

INSERT INTO Order_Items (order_id, product_name, amount)
VALUES
    (2, 'p1', 228),
    (2, 'p2', 42);


ALTER TABLE Products
    ADD COLUMN p_id SERIAL NOT NULL;

ALTER TABLE Products
    ADD CONSTRAINT products_p_name_unique UNIQUE (p_name);
	
ALTER TABLE Order_Items
    DROP CONSTRAINT order_items_product_name_fkey;

ALTER TABLE Products
    DROP CONSTRAINT products_pkey;

ALTER TABLE Products
    ADD PRIMARY KEY (p_id);

ALTER TABLE Order_Items
    ADD CONSTRAINT order_items_product_name_fkey
    FOREIGN KEY (product_name) REFERENCES Products(p_name);


ALTER TABLE Order_Items
    ADD COLUMN price MONEY,
    ADD COLUMN total MONEY;


UPDATE Order_Items oi
SET price = p.price
FROM Products p
WHERE oi.product_name = p.p_name;

UPDATE Order_Items
SET total = amount * price;


ALTER TABLE Order_Items
	ADD CONSTRAINT notnullprice CHECK (price is not null),
	ADD CONSTRAINT notnulltotal CHECK (total is not null);

ALTER TABLE Order_Items
    ADD CONSTRAINT total_check CHECK (total = amount * price);
	
ALTER TABLE Order_Items
    DROP CONSTRAINT order_items_product_name_fkey;

UPDATE Products SET p_name = 'product1' WHERE p_name = 'p1';
UPDATE Order_Items SET product_name = 'product1' WHERE product_name = 'p1';
ALTER TABLE Order_Items
    ADD CONSTRAINT order_items_product_name_fkey
    FOREIGN KEY (product_name) REFERENCES Products(p_name);


DELETE FROM Order_Items
WHERE order_id = 1 AND product_name = 'p2';

DELETE FROM Order_Items
WHERE order_id = 2;

DELETE FROM Orders
WHERE o_id = 2;

UPDATE Products
SET price = 5
WHERE p_name = 'product1';

UPDATE Order_Items oi
SET price = p.price,
    total = oi.amount * p.price
FROM Products p
WHERE oi.product_name = p.p_name;

WITH new_order AS (
    INSERT INTO Orders (order_date)
    VALUES (CURRENT_DATE)
    RETURNING o_id
)
INSERT INTO Order_Items (order_id, product_name, amount, price, total)
SELECT o_id, p_name, 3, price, price * 3
FROM new_order, Products
WHERE p_name = 'product1';


