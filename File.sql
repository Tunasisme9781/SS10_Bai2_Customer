-- BÀI 2: KIỂM TRA HẠN MỨC TÍN DỤNG BẰNG TRIGGER

-- tạo schema
CREATE SCHEMA ss10_bai2;

-- tạo bảng customers
CREATE TABLE ss10_bai2.customers (
                                     id SERIAL PRIMARY KEY,
                                     name VARCHAR(100) NOT NULL,
                                     credit_limit NUMERIC(12,2) NOT NULL CHECK(credit_limit > 0)
);

-- tạo bảng orders
CREATE TABLE ss10_bai2.orders (
                                  id SERIAL PRIMARY KEY,
                                  customer_id INT REFERENCES ss10_bai2.customers(id),
                                  order_amount NUMERIC(12,2) NOT NULL CHECK(order_amount > 0)
);

-- thêm dữ liệu mẫu customers
INSERT INTO ss10_bai2.customers(name, credit_limit)
VALUES
    ('Nguyen Van A', 5000000),
    ('Tran Thi B', 10000000),
    ('Le Van C', 7000000),
    ('Pham Thi D', 12000000),
    ('Hoang Van E', 8000000);

SELECT * FROM ss10_bai2.customers;

-- thêm dữ liệu mẫu orders
INSERT INTO ss10_bai2.orders(customer_id, order_amount)
VALUES
    (1, 1000000),
    (1, 2000000),
    (2, 3000000);

SELECT * FROM ss10_bai2.orders;

-- tạo function kiểm tra hạn mức tín dụng
CREATE OR REPLACE FUNCTION check_credit_limit()
    RETURNS TRIGGER AS
$$
DECLARE
    total_amount NUMERIC(12,2);
    customer_limit NUMERIC(12,2);

BEGIN

    -- lấy tổng tiền đơn hàng hiện tại của khách hàng
    SELECT COALESCE(SUM(order_amount), 0)
    INTO total_amount
    FROM ss10_bai2.orders
    WHERE customer_id = NEW.customer_id;

    -- lấy hạn mức tín dụng của khách hàng
    SELECT credit_limit
    INTO customer_limit
    FROM ss10_bai2.customers
    WHERE id = NEW.customer_id;

    -- kiểm tra vượt hạn mức
    IF (total_amount + NEW.order_amount) > customer_limit THEN
        RAISE EXCEPTION 'Vuot han muc tin dung cua khach hang';
    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

-- tạo trigger before insert
CREATE OR REPLACE TRIGGER trg_check_credit
    BEFORE INSERT
    ON ss10_bai2.orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

-- test insert hợp lệ
INSERT INTO ss10_bai2.orders(customer_id, order_amount)
VALUES(1, 1000000);

SELECT * FROM ss10_bai2.orders;

-- test insert vượt hạn mức
INSERT INTO ss10_bai2.orders(customer_id, order_amount)
VALUES(1, 3000000);

-- kiểm tra dữ liệu cuối
SELECT * FROM ss10_bai2.customers;

SELECT * FROM ss10_bai2.orders;
