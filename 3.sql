-- (Giả sử đã có bảng products và sales từ bài trước)
-- Nếu chưa có, tạo lại:
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT
);

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT
);

CREATE OR REPLACE FUNCTION update_stock()
RETURNS TRIGGER AS $$
BEGIN
    -- Giảm số lượng tồn kho sau khi thêm đơn hàng
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo trigger trg_update_stock
CREATE TRIGGER trg_update_stock
    AFTER INSERT ON sales
    FOR EACH ROW
    EXECUTE FUNCTION update_stock();

    -- Chèn dữ liệu mẫu vào bảng products
INSERT INTO products (name, stock) VALUES
('Sách Java', 50),
('Áo thun', 30);

-- Thêm đơn hàng
INSERT INTO sales (product_id, quantity) VALUES (1, 20); -- Giảm 20 từ 50 → còn 30

-- Kiểm tra kết quả
SELECT * FROM products;
SELECT * FROM sales;
