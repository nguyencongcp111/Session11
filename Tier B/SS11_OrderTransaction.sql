CREATE TABLE products (
product_id SERIAL PRIMARY KEY,
product_name VARCHAR(100),
stock INT,
price NUMERIC (10,2)
);
CREATE TABLE orders (
order_id SERIAL PRIMARY KEY,
customer_name VARCHAR(100),
total_amount NUMERIC (10,2),
created_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE order_items (
order_item_id SERIAL PRIMARY KEY,
order_id INT REFERENCES orders (order_id),
product_id INT REFERENCES products (product_id),
quantity INT,
subtotal NUMERIC(10,2)
);

insert into products (product_name, stock, price) values
('CUKTECH 15 Ultra - Sạc dự phòng 20000mAh', 7, 1490000),
('CUKTECH 10 Mini - Sạc dự phòng', 15, 750000),
('CUKTECH GaN Mini - Củ sạc 30W', 35, 150000),
('ANKER ZOLO A1695 - Sạc dự phòng 25000mAh', 7, 1490000),
('soundcore R60i NC - Tai nghe không dây', 20, 640000);

insert into products (product_name, stock, price) values
('Belkin Mini - Củ sạc 45W', 0, 190000);



CREATE OR REPLACE PROCEDURE order_transaction(
    ot_customer_name VARCHAR(100),
    ot_product_id INT,
    ot_quantity INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_id INT;
    v_price NUMERIC(10,2);
    v_stock INT;
BEGIN
    SELECT stock, price INTO v_stock, v_price 
    FROM products 
    WHERE product_id = ot_product_id;

    IF v_stock IS NULL OR v_stock < ot_quantity THEN
        RAISE EXCEPTION 'Không đủ hàng hoặc sản phẩm không tồn tại';
    END IF;

    INSERT INTO orders (customer_name, total_amount) 
    VALUES (ot_customer_name, 0) -- Tạm thời để 0
    RETURNING order_id INTO v_order_id;

    INSERT INTO order_items (order_id, product_id, quantity, subtotal)
    VALUES (v_order_id, ot_product_id, ot_quantity, v_price * ot_quantity);

    UPDATE products 
    SET stock = stock - ot_quantity 
    WHERE product_id = ot_product_id;

    UPDATE orders 
    SET total_amount = (SELECT SUM(subtotal) FROM order_items WHERE order_id = v_order_id)
    WHERE order_id = v_order_id;

    RAISE NOTICE 'Giao dịch hoàn thành cho đơn hàng số: %', v_order_id;

EXCEPTION
    WHEN OTHERS THEN
        -- Tự động Rollback khi có lỗi xảy ra
        RAISE NOTICE 'Lỗi hệ thống: %. Giao dịch đã được hủy.', SQLERRM;
        ROLLBACK;
END;
$$;

call order_transaction ('Nguyễn Duy Anh', 3, 1);

select * from orders;

call order_transaction ('Nguyễn Duy Anh', 1, 1);

call order_transaction ('Nguyễn Duy Anh', 6, 1);

