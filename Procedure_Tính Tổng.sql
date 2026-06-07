
CREATE DATABASE md01;
-- 1. Tạo schema bai1 (nếu chưa có)
CREATE SCHEMA IF NOT EXISTS bai1;

-- 2. Tạo bảng order_detail nằm trong schema bai1
CREATE TABLE bai1.order_detail (
                                   id SERIAL PRIMARY KEY,
                                   order_id INT,
                                   product_name VARCHAR(100),
                                   quantity INT,
                                   unit_price NUMERIC
);
/*

Yêu cầu:

Viết một Stored Procedure có tên calculate_order_total(order_id_input INT, OUT total NUMERIC)
Tham số order_id_input: mã đơn hàng cần tính
Tham số total: tổng giá trị đơn hàng
Trong Procedure:
Viết câu lệnh tính tổng tiền theo order_id
Gọi Procedure để kiểm tra hoạt động với một order_id cụ thể

 */
CREATE OR REPLACE PROCEDURE bai1.calculate_order_total(
    order_id_input INT,
    OUT total NUMERIC
)
    LANGUAGE plpgsql
AS $$
BEGIN
    -- Tính tổng (Số lượng * Đơn giá) của tất cả sản phẩm thuộc order_id_input
    -- Hàm COALESCE giúp trả về 0 nếu đơn hàng đó không tồn tại hoặc chưa có sản phẩm nào
    SELECT COALESCE(SUM(quantity * unit_price), 0) INTO total
    FROM bai1.order_detail
    WHERE order_id = order_id_input;
END;
$$;
-- Bước 1: Thêm dữ liệu mẫu vào đơn hàng số 1 (Tổng dự kiến: 2 * 500k + 1 * 300k = 1,300,000)
INSERT INTO bai1.order_detail (order_id, product_name, quantity, unit_price)
VALUES
    (1, 'Bàn phím cơ', 2, 500000),
    (1, 'Chuột không dây', 1, 300000);

-- Bước 2: Gọi Procedure để kiểm tra bằng một khối lệnh nặc danh (DO Block)
DO $$
    DECLARE
        v_total NUMERIC; -- Biến tạm để hứng kết quả trả về từ tham số OUT
    BEGIN
        -- Gọi hàm và truyền mã đơn hàng số 1
        CALL bai1.calculate_order_total(1, v_total);

        -- In kết quả ra màn hình Console
        RAISE NOTICE '💰 Tổng giá trị của đơn hàng số 1 là: % VNĐ', v_total;
    END;
$$;