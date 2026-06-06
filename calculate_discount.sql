CREATE TABLE products
(
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC,
    discount_percent INT
);

-- Dữ liệu mẫu

INSERT INTO products(name, price, discount_percent)
VALUES
    ('Laptop Dell', 25000000, 10),
    ('IPhone 15', 30000000, 60),
    ('Ban Phim Co', 1500000, 20);

-- Procedure


CREATE OR REPLACE PROCEDURE calculate_discount(
    IN p_id INT,
    INOUT p_final_price NUMERIC
)
LANGUAGE plpgsql
AS
$$
DECLARE
v_price NUMERIC;
    v_discount INT;
BEGIN

-- Lấy thông tin sản phẩm
SELECT
    price,
    discount_percent
INTO
    v_price,
    v_discount
FROM products
WHERE id = p_id;

-- Kiểm tra tồn tại
IF v_price IS NULL THEN
        RAISE EXCEPTION 'San pham khong ton tai';
END IF;

-- Giới hạn tối đa 50%
    v_discount :=
        CASE
            WHEN v_discount > 50 THEN 50
            ELSE v_discount
END;

-- Tính giá sau giảm
    p_final_price :=
        v_price - (v_price * v_discount / 100.0);

-- Cập nhật lại bảng
UPDATE products
SET price = p_final_price
WHERE id = p_id;

END;
$$;

-- Kiểm tra dữ liệu trước khi giảm


SELECT
    id,
    name,
    price,
    discount_percent
FROM products;

-- Test Procedure


CALL calculate_discount(2, NULL);


-- Kiểm tra kết quả


SELECT
    id,
    name,
    price,
    discount_percent
FROM products;