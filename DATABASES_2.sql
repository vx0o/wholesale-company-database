
CREATE TYPE outlet_type_t AS ENUM('Cafe', 'Restaurant', 'Grocery shop', 'Corner Shop');
CREATE TYPE order_status_t AS ENUM('Pending', 'Processing', 'Dispatched', 'Delivered', 'Canceled');
CREATE TYPE payment_status_t AS ENUM('Unpaid', 'Paid', 'Returned');
CREATE TYPE address_type_t AS ENUM('Billing', 'Shipping');
CREATE TYPE invoice_status_t AS ENUM('Draft', 'Issued', 'Paid', 'Overdue');
CREATE TYPE payment_method_t AS ENUM('Bank Transfer', 'Cash', 'Cheque', 'Card');



CREATE TABLE STAFF (
    staff_id SERIAL NOT NULL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    phone_no VARCHAR(20) NOT NULL,
    emergency_contact_first_name VARCHAR(50) NOT NULL,
    emergency_contact_last_name VARCHAR(50) NOT NULL,
    emergency_contact_no VARCHAR(20) NOT NULL,
    personal_email VARCHAR(150) NOT NULL UNIQUE,
    business_email VARCHAR(150) NOT NULL UNIQUE,
    hire_date DATE NOT NULL,
    leaving_date DATE NULL CHECK( leaving_date IS NULL OR leaving_date > hire_date),
    has_license BOOLEAN NOT NULL
);


CREATE TABLE CUSTOMER (
    customer_id SERIAL PRIMARY KEY NOT NULL,
    company_name VARCHAR(50) NOT NULL,
    company_phone VARCHAR(50) NOT NULL,
    company_email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE ROUTE (
    route_id SERIAL PRIMARY KEY,
    route_name VARCHAR(50) NOT NULL UNIQUE,
    start_city VARCHAR(50) NOT NULL,
    end_city VARCHAR(50) NOT NULL,
    distance_km NUMERIC(6, 2) NOT NULL CHECK ( distance_km >= 0),
    estimated_duration INTERVAL
);

CREATE TABLE PRODUCT (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    category VARCHAR(30) NOT NULL CHECK( category IN ('Fruit', 'Vegetable', 'Dairy', 'Other') ),
    wholesale_price NUMERIC(10, 2) NOT NULL CHECK ( wholesale_price >= 0 ),
    retail_price NUMERIC(10, 2) NOT NULL CHECK ( retail_price >= 0),
    has_customer_agreement BOOLEAN NOT NULL
);

CREATE TABLE WAREHOUSE (
    warehouse_id SERIAL PRIMARY KEY,
    name VARCHAR(40) NOT NULL,
    address_line_1 VARCHAR(60) NOT NULL,
    address_line_2 VARCHAR(60),
    city VARCHAR(50) NOT NULL,
    post_code VARCHAR(10) NOT NULL
);

CREATE TABLE VEHICLE (
    vehicle_id SERIAL PRIMARY KEY,
    vehicle_type VARCHAR(15) NOT NULL,
    license_plate VARCHAR(20) NOT NULL UNIQUE,
    model VARCHAR(30) NOT NULL,
    capacity NUMERIC(8, 2) NOT NULL CHECK ( capacity >= 0 ),
    wheel_tax_due DATE NOT NULL,
    mileage INT NOT NULL CHECK ( mileage >= 0)
);

CREATE TABLE ROLE (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(40) NOT NULL UNIQUE,
    role_description TEXT
);


CREATE TABLE OUTLET (
    outlet_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    outlet_name VARCHAR(80) NOT NULL,
    address_line1 VARCHAR(30) NOT NULL,
    address_line2 VARCHAR(30),
    postcode VARCHAR(10) NOT NULL,
    city VARCHAR(50) NOT NULL,
    outlet_type outlet_type_t NOT NULL,
    opening_time TIME NOT NULL,
    closing_time TIME NOT NULL CHECK (closing_time >= opening_time),
    contact_phone_no VARCHAR(20) NOT NULL,
    outlet_email VARCHAR(250) NOT NULL UNIQUE,
    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id)
);


CREATE TABLE STAFF_LICENSE_DETAILS (
    drivers_license SERIAL NOT NULL PRIMARY KEY,
    staff_id INT NOT NULL,
    license_no VARCHAR(20) NOT NULL UNIQUE,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    issuing_country VARCHAR(50) NOT NULL,
    issuing_authority VARCHAR(20) NOT NULL,
    vehicle_class VARCHAR(10) NOT NULL,
    FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id)
);

CREATE TABLE STAFF_ROLE (
    staff_id INT NOT NULL,
    role_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NULL CHECK (to_date >= from_date),
    PRIMARY KEY (staff_id, role_id, from_date),
    FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id),
    FOREIGN KEY (role_id) REFERENCES ROLE(role_id)
);

CREATE TABLE STAFF_SCHEDULE (
    schedule_id SERIAL PRIMARY KEY,
    staff_id INT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL CHECK ( end_time >= start_time),
    break_mins INT CHECK ( break_mins >= 0 ),
    FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id)
);

CREATE TABLE VEHICLE_ASSIGNMENT_HISTORY (
    assignment_id SERIAL PRIMARY KEY,
    staff_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    assigned_from TIMESTAMP NOT NULL,
    assigned_to TIMESTAMP NULL CHECK ( assigned_to >= assigned_from OR assigned_to IS NULL),
    reason VARCHAR(50),
    FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id),
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id)
);

CREATE TABLE STAFF_WAREHOUSE (
    sw_id SERIAL PRIMARY KEY,
    staff_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL CHECK ( to_date >= from_date ),
    FOREIGN KEY (staff_id) REFERENCES STAFF(staff_id),
    FOREIGN KEY (warehouse_id) REFERENCES WAREHOUSE(warehouse_id)
);

CREATE TABLE INVENTORY (
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    shelf_location VARCHAR(20),
    last_stock_count DATE NOT NULL,
    PRIMARY KEY (warehouse_id, product_id),
    FOREIGN KEY (warehouse_id) REFERENCES WAREHOUSE(warehouse_id),
    FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
);



CREATE TABLE "ORDER" (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    outlet_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_reference VARCHAR(20) NOT NULL UNIQUE,
    order_status order_status_t NOT NULL,
    tracking_number VARCHAR(30) UNIQUE,
    total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0),
    payment_status payment_status_t NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id),
    FOREIGN KEY (outlet_id) REFERENCES OUTLET(outlet_id)
);

-- fixed: quoted reserved table name
CREATE TABLE "RETURN" ( 
    return_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    return_date DATE NOT NULL,
    reason TEXT,
    refund_amount NUMERIC(10, 2) NOT NULL check ( refund_amount >= 0),
    FOREIGN KEY (order_id) REFERENCES "ORDER"(order_id)
);


CREATE TABLE ORDER_LINE (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    line_no INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount NUMERIC(5, 2) NOT NULL CHECK (discount >= 0 AND discount <= 100),
    PRIMARY KEY (order_id, line_no),
    FOREIGN KEY (order_id) REFERENCES "ORDER"(order_id),
    FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
);

CREATE TABLE RETURN_LINE (
    return_id INT NOT NULL,
    order_id INT NOT NULL,
    line_no INT NOT NULL,
    product_id INT NOT NULL,
    qty_returned INT NOT NULL CHECK (qty_returned > 0),
    PRIMARY KEY (return_id, line_no, product_id),
    FOREIGN KEY (return_id) REFERENCES "RETURN"(return_id),
    FOREIGN KEY (order_id, line_no) REFERENCES ORDER_LINE(order_id, line_no),
    FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
);

CREATE TABLE STAFF_ROUTE (
    sw_id INT NOT NULL,
    route_id INT NOT NULL,
    assignment_date DATE NOT NULL,
    notes TEXT,
    PRIMARY KEY (sw_id, route_id, assignment_date),
    FOREIGN KEY (sw_id) REFERENCES STAFF_WAREHOUSE(sw_id),
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id)
);

CREATE TABLE RUNSTOP (
    stop_no INT NOT NULL,
    route_id INT NOT NULL,
    outlet_id INT NOT NULL,
    est_arrival_time TIME NOT NULL,
    PRIMARY KEY (route_id, stop_no),
    FOREIGN KEY (route_id) REFERENCES ROUTE(route_id),
    FOREIGN KEY (outlet_id) REFERENCES OUTLET(outlet_id)
);

CREATE TABLE CUSTOMER_ADDRESS (
    address_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    address_line1 VARCHAR(60) NOT NULL,
    address_line2 VARCHAR(60),
    post_code VARCHAR(10) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address_type address_type_t NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id)
);

CREATE TABLE INVOICE (
    invoice_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    invoice_no VARCHAR(20) NOT NULL UNIQUE,
    invoice_date DATE NOT NULL,
    due_date DATE NOT NULL CHECK ( due_date >= invoice_date),
    amount NUMERIC(10, 2) NOT NULL check ( amount >= 0),
    vat NUMERIC(4, 2) NOT NULL check ( vat >= 0 AND vat <= 100),
    invoice_status invoice_status_t NOT NULL,
    FOREIGN KEY (order_id) REFERENCES "ORDER"(order_id)
);

CREATE TABLE PAYMENT (
    payment_id SERIAL PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_method payment_method_t NOT NULL,
    amount NUMERIC(10, 2) NOT NULL check ( amount >= 0),
    bank_reference VARCHAR(50) NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES INVOICE(invoice_id)
);

CREATE INDEX idx_order_customer ON "ORDER"(customer_id);
CREATE INDEX idx_order_outlet ON "ORDER"(outlet_id);


INSERT INTO STAFF (
  first_name, last_name, date_of_birth, phone_no,
  emergency_contact_first_name, emergency_contact_last_name, emergency_contact_no,
  personal_email, business_email, hire_date, leaving_date, has_license
) VALUES
('Sam',  'Turner', '1992-04-11', '+44 7700 900111', 'Emma', 'Turner', '+44 7700 900112', 'sam.turner@gmail.com',  'sam.turner@dsd.co.uk',  '2021-03-01', NULL, TRUE),
('Nina', 'Lopez',  '1997-09-22', '+44 7700 900121', 'Luis', 'Lopez',  '+44 7700 900122', 'nina.lopez@gmail.com', 'nina.lopez@dsd.co.uk', '2022-06-15', NULL, FALSE),
('Omar', 'Hassan', '1989-12-03', '+44 7700 900131', 'Sara', 'Hassan', '+44 7700 900132', 'omar.hassan@gmail.com','omar.hassan@dsd.co.uk','2020-01-10', NULL, TRUE),
('Ivy',  'Chen',   '1995-07-18', '+44 7700 900141', 'Kai',  'Chen',   '+44 7700 900142', 'ivy.chen@gmail.com',  'ivy.chen@dsd.co.uk',  '2023-02-01', NULL, TRUE);


INSERT INTO ROLE (role_name, role_description) VALUES
('Driver', 'Delivers orders to outlets and handles vehicle checks.'),
('Warehouse Operative', 'Picks, packs and manages stock in the warehouse.'),
('Dispatcher', 'Plans routes and schedules deliveries.');

INSERT INTO CUSTOMER (company_name, company_phone, company_email) VALUES
('Harbour Foods Ltd',   '+44 23 8000 1000', 'accounts@harbourfoods.co.uk'),
('City Corner Stores',  '+44 23 8000 2000', 'billing@citycorner.co.uk'),
('Green Basket Group',  '+44 23 8000 3000', 'finance@greenbasket.co.uk');

INSERT INTO WAREHOUSE (name, address_line_1, address_line_2, city, post_code) VALUES
('Portsmouth Central WH', '12 Dock Road', NULL,        'Portsmouth', 'PO1 2AB'),
('Southampton Cold WH',   '8 River Way',  'Unit 4B',   'Southampton','SO14 3CD');

INSERT INTO VEHICLE (vehicle_type, license_plate, model, capacity, wheel_tax_due, mileage) VALUES
('Van',  'DSD-PO-001', 'Ford Transit', 1200.00, '2026-06-30', 84500),
('Truck','DSD-SO-002', 'MAN TGL',      7000.00, '2026-04-30', 132000);

INSERT INTO ROUTE (route_name, start_city, end_city, distance_km, estimated_duration) VALUES
('PO -> City Loop',  'Portsmouth',  'Portsmouth',  28.50, '01:20:00'),
('PO -> SO Drop',    'Portsmouth',  'Southampton', 40.00, '00:55:00');

INSERT INTO PRODUCT (product_name, category, wholesale_price, retail_price, has_customer_agreement) VALUES
('Bananas (1kg)',          'Fruit',      0.80,  1.20, TRUE),
('Apples (1kg)',           'Fruit',      1.10,  1.70, FALSE),
('Tomatoes (1kg)',         'Vegetable',  1.30,  2.10, TRUE),
('Milk 2L',                'Dairy',      1.05,  1.60, TRUE),
('Greek Yogurt 500g',      'Dairy',      1.25,  1.95, FALSE),
('Paper Towels (6 pack)',  'Other',      2.20,  3.50, FALSE);

INSERT INTO OUTLET (
  customer_id, outlet_name, address_line1, address_line2, postcode, city,
  outlet_type, opening_time, closing_time, contact_phone_no, outlet_email
) VALUES
(1, 'Harbour Foods - Cafe 1', '5 Queen St',  NULL, 'PO1 3AA', 'Portsmouth',  'Cafe',         '07:30', '17:00', '+44 23 8000 1111', 'cafe1@harbourfoods.co.uk'),
(1, 'Harbour Foods - Grocery', '22 Albert Rd', NULL,'PO4 0JR','Portsmouth',  'Grocery shop', '08:00', '20:00', '+44 23 8000 1112', 'grocery@harbourfoods.co.uk'),
(2, 'City Corner - Southsea', '1 Beach Rd',   'Unit 2', 'PO5 2TT', 'Portsmouth', 'Corner Shop','08:00','22:00', '+44 23 8000 2222', 'southsea@citycorner.co.uk'),
(3, 'Green Basket - Restaurant', '77 High St',NULL, 'SO14 1AA', 'Southampton', 'Restaurant', '10:00','23:00', '+44 23 8000 3333', 'restaurant@greenbasket.co.uk');

INSERT INTO CUSTOMER_ADDRESS (customer_id, address_line1, address_line2, post_code, city, address_type) VALUES
(1, 'Accounts Dept, 12 Dock Road', NULL, 'PO1 2AB', 'Portsmouth',  'Billing'),
(1, 'Receiving Bay, 12 Dock Road', NULL, 'PO1 2AB', 'Portsmouth',  'Shipping'),
(2, '15 Market Street',            NULL, 'PO1 9ZZ', 'Portsmouth',  'Billing'),
(3, '77 High Street',              NULL, 'SO14 1AA','Southampton', 'Billing');

INSERT INTO STAFF_LICENSE_DETAILS (
  staff_id, license_no, issue_date, expiry_date, issuing_country, issuing_authority, vehicle_class
) VALUES
(1, 'UK-TRN-99221', '2015-05-01', '2027-05-01', 'United Kingdom', 'DVLA', 'C1'),
(3, 'UK-HSN-77118', '2012-03-12', '2026-03-12', 'United Kingdom', 'DVLA', 'C'),
(4, 'UK-CHN-55390', '2018-09-20', '2028-09-20', 'United Kingdom', 'DVLA', 'B');

INSERT INTO STAFF_ROLE (staff_id, role_id, from_date, to_date) VALUES
(1, 1, '2021-03-01', NULL),  
(2, 3, '2022-06-15', NULL),  
(3, 1, '2020-01-10', NULL), 
(4, 2, '2023-02-01', NULL);  



INSERT INTO STAFF_SCHEDULE (staff_id, start_time, end_time, break_mins) VALUES
(1, '2025-10-10 08:00', '2025-10-10 16:30', 30),
(2, '2025-10-10 09:00', '2025-10-10 17:00', 45),
(3, '2025-10-10 07:00', '2025-10-10 15:30', 30),
(4, '2025-10-10 10:00', '2025-10-10 18:00', 30);

INSERT INTO VEHICLE_ASSIGNMENT_HISTORY (staff_id, vehicle_id, assigned_from, assigned_to, reason) VALUES
(1, 1, '2025-10-01 08:00', NULL, 'Primary delivery van'),
(3, 2, '2025-10-01 07:00', NULL, 'Southampton route coverage');

INSERT INTO STAFF_WAREHOUSE (staff_id, warehouse_id, from_date, to_date) VALUES
(1, 1, '2025-09-01', '2026-12-31'),
(2, 1, '2025-09-01', '2026-12-31'),
(3, 2, '2025-09-01', '2026-12-31'),
(4, 1, '2025-09-01', '2026-12-31');

INSERT INTO INVENTORY (warehouse_id, product_id, quantity, shelf_location, last_stock_count) VALUES
(1, 1, 250, 'A1-01', '2025-10-01'),
(1, 3, 180, 'B2-03', '2025-10-01'),
(1, 4, 120, 'C1-02', '2025-10-01'),
(2, 2, 140, 'A2-02', '2025-10-01'),
(2, 5,  90, 'C3-01', '2025-10-01'),
(2, 6,  60, 'D1-04', '2025-10-01');


INSERT INTO STAFF_ROUTE (sw_id, route_id, assignment_date, notes) VALUES
(1, 1, '2025-10-10', 'City loop deliveries'),
(3, 2, '2025-10-10', 'Southampton drop run');

INSERT INTO RUNSTOP (stop_no, route_id, outlet_id, est_arrival_time) VALUES
(1, 1, 1, '09:00'),
(2, 1, 2, '10:15'),
(3, 1, 3, '11:10'),

(1, 2, 4, '12:30');

INSERT INTO "ORDER" (
  customer_id, outlet_id, order_date, order_reference, order_status,
  tracking_number, total_amount, payment_status
) VALUES
(1, 1, '2025-10-10', 'ORD-PO-1001', 'Processing',  'TRK-PO-90001', 145.50, 'Unpaid'),
(1, 2, '2025-10-10', 'ORD-PO-1002', 'Dispatched',  'TRK-PO-90002',  88.20, 'Paid'),
(2, 3, '2025-10-09', 'ORD-PO-1003', 'Delivered',   'TRK-PO-90003', 210.00, 'Paid'),
(3, 4, '2025-10-08', 'ORD-SO-2001', 'Delivered',   'TRK-SO-80001', 165.75, 'Paid');

INSERT INTO ORDER_LINE (order_id, product_id, line_no, quantity, unit_price, discount) VALUES
(1, 1, 1, 50,  1.20,  0.00),
(1, 4, 2, 20,  1.60,  5.00),
(1, 6, 3, 10,  3.50,  0.00),

(2, 3, 1, 25,  2.10,  0.00),
(2, 4, 2, 15,  1.60, 10.00),

(3, 2, 1, 60,  1.70,  0.00),
(3, 5, 2, 30,  1.95,  0.00),

(4, 1, 1, 40,  1.20,  0.00),
(4, 3, 2, 35,  2.10,  0.00);

INSERT INTO INVOICE (
  order_id, invoice_no, invoice_date, due_date, amount, vat, invoice_status
) VALUES
(1, 'INV-2025-1001', '2025-10-10', '2025-10-24', 145.50, 20.00, 'Issued'),
(2, 'INV-2025-1002', '2025-10-10', '2025-10-24',  88.20, 20.00, 'Paid'),
(3, 'INV-2025-1003', '2025-10-09', '2025-10-23', 210.00, 20.00, 'Paid'),
(4, 'INV-2025-2001', '2025-10-08', '2025-10-22', 165.75, 20.00, 'Paid');

INSERT INTO PAYMENT (invoice_id, payment_date, payment_method, amount, bank_reference) VALUES
(2, '2025-10-10', 'Card',          88.20,  'BANK-REF-PO-1002'),
(3, '2025-10-09', 'Bank Transfer', 210.00, 'BANK-REF-PO-1003'),
(4, '2025-10-08', 'Card',          165.75, 'BANK-REF-SO-2001');

INSERT INTO "RETURN" (order_id, return_date, reason, refund_amount) VALUES
(3, '2025-10-11', 'Damaged goods on delivery', 34.00);

INSERT INTO RETURN_LINE (return_id, order_id, line_no, product_id, qty_returned) VALUES
(1, 3, 1, 2, 20);
