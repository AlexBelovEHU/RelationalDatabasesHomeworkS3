
DROP TABLE IF EXISTS Reservations;
DROP TABLE IF EXISTS MenuOrders;
DROP TABLE IF EXISTS GroupCustomers;
DROP TABLE IF EXISTS MenuCategories;
DROP TABLE IF EXISTS ReservationGroup;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Servers;
DROP TABLE IF EXISTS TableIds;
DROP TABLE IF EXISTS MenuItems;

CREATE TABLE MenuItems (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    description     TEXT,
    cost            DECIMAL(10, 2)  NOT NULL,
    
    CONSTRAINT chk_menuitem_name_not_empty CHECK (LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_menuitem_cost_positive CHECK (cost > 0)
);
CREATE TABLE MenuCategories (
    itemId          INTEGER         NOT NULL,
    categoryName    VARCHAR(50)     NOT NULL,
    
    PRIMARY KEY (itemId, categoryName),
    
    CONSTRAINT fk_menucategory_item
        FOREIGN KEY (itemId) REFERENCES MenuItems(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_category_name_not_empty CHECK (LENGTH(TRIM(categoryName)) > 0)
);

CREATE TABLE TableIds (
    id              SERIAL          PRIMARY KEY
);

CREATE TABLE Customers (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    
    CONSTRAINT chk_customer_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE ReservationGroup (
    id              SERIAL          PRIMARY KEY
);

CREATE TABLE GroupCustomers (
    customerId      INTEGER         NOT NULL,
    groupId         INTEGER         NOT NULL,
    
    PRIMARY KEY (customerId, groupId),
    
    CONSTRAINT fk_groupcust_customer
        FOREIGN KEY (customerId) REFERENCES Customers(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_groupcust_group
        FOREIGN KEY (groupId) REFERENCES ReservationGroup(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Servers (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    
    CONSTRAINT chk_server_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE MenuOrders (
    orderId         SERIAL          PRIMARY KEY,
    customerId      INTEGER         NOT NULL,
    itemId          INTEGER         NOT NULL,
    groupId         INTEGER         NOT NULL,
    amount          INTEGER         NOT NULL DEFAULT 1,
    
    CONSTRAINT fk_order_customer
        FOREIGN KEY (customerId) REFERENCES Customers(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_order_item
        FOREIGN KEY (itemId) REFERENCES MenuItems(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_order_group
        FOREIGN KEY (groupId) REFERENCES ReservationGroup(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_order_amount_positive CHECK (amount > 0)
);

CREATE TABLE Reservations (
    id              SERIAL          PRIMARY KEY,
    tableId         INTEGER         NOT NULL,
    reservationGroupId INTEGER      NOT NULL,
    serverId        INTEGER         NOT NULL,
    reservationTime TIMESTAMP       NOT NULL,
    
    CONSTRAINT fk_reservation_table
        FOREIGN KEY (tableId) REFERENCES TableIds(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_reservation_group
        FOREIGN KEY (reservationGroupId) REFERENCES ReservationGroup(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_reservation_server
        FOREIGN KEY (serverId) REFERENCES Servers(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_reservation_future CHECK (reservationTime >= CURRENT_TIMESTAMP - INTERVAL '24 hours')
);

