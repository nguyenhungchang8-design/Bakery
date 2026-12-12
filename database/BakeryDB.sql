-- ============================================================================
-- BAKERYDB - SCRIPT SQL HOÀN CHỈNH CHO NHÓM (MICROSOFT SQL SERVER / T-SQL)
-- Chạy trực tiếp trên SQL Server Management Studio (SSMS) hoặc Azure Data Studio
-- Có thể chạy lại nhiều lần (tự động reset sạch DB cũ nếu đã tồn tại)
--
-- Tài khoản test mặc định:
--   - Admin: Tên đăng nhập "Quản trị viên" (hoặc "admin@demo.vn") | Mật khẩu: 123
--   - User : Tên đăng nhập "Nguyễn Văn A"  (hoặc "user@demo.vn")  | Mật khẩu: 123
-- ============================================================================

USE master;
GO

IF DB_ID(N'BakeryDB') IS NOT NULL
BEGIN
    ALTER DATABASE BakeryDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BakeryDB;
END
GO

CREATE DATABASE BakeryDB;
GO

USE BakeryDB;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- ----------------------------------------------------------------------------
-- 1. BẢNG users (Người dùng & Phân quyền)
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    full_name   NVARCHAR(120) NOT NULL,
    email       NVARCHAR(150) NOT NULL UNIQUE,
    password    NVARCHAR(255) NOT NULL,
    phone       NVARCHAR(20)  NULL,
    role        NVARCHAR(10)  NOT NULL DEFAULT 'user'
                CHECK (role IN ('user', 'admin')),
    is_active   BIT           NOT NULL DEFAULT 1,
    created_at  DATETIME2     NOT NULL DEFAULT GETDATE()
);
GO

-- ----------------------------------------------------------------------------
-- 2. BẢNG categories (Danh mục sản phẩm)
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
    id    BIGINT IDENTITY(1,1) PRIMARY KEY,
    name  NVARCHAR(100) NOT NULL,
    slug  NVARCHAR(120) NOT NULL UNIQUE
);
GO

-- ----------------------------------------------------------------------------
-- 3. BẢNG products (Sản phẩm)
-- ----------------------------------------------------------------------------
CREATE TABLE products (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    category_id BIGINT        NOT NULL,
    name        NVARCHAR(200) NOT NULL,
    sku         NVARCHAR(60)  NULL UNIQUE,
    price       DECIMAL(12,0) NOT NULL CHECK (price >= 0),
    stock       INT           NOT NULL DEFAULT 0 CHECK (stock >= 0),
    description NVARCHAR(MAX) NULL,
    options     NVARCHAR(200) NULL,
    is_active   BIT           NOT NULL DEFAULT 1,
    created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id)
);
GO

-- ----------------------------------------------------------------------------
-- 4. BẢNG product_images (Album ảnh sản phẩm)
-- ----------------------------------------------------------------------------
CREATE TABLE product_images (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    product_id  BIGINT        NOT NULL,
    image_url   NVARCHAR(500) NOT NULL,
    is_primary  BIT           NOT NULL DEFAULT 0,
    sort_order  INT           NOT NULL DEFAULT 0,
    CONSTRAINT fk_images_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO

-- ----------------------------------------------------------------------------
-- 5. BẢNG cart_items (Giỏ hàng lưu trên Database)
-- ----------------------------------------------------------------------------
CREATE TABLE cart_items (
    id              BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id         BIGINT        NOT NULL,
    product_id      BIGINT        NOT NULL,
    selected_option NVARCHAR(100) NOT NULL DEFAULT N'',
    quantity        INT           NOT NULL DEFAULT 1 CHECK (quantity > 0),
    updated_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT uq_user_product UNIQUE (user_id, product_id, selected_option),
    CONSTRAINT fk_cart_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_cart_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO

-- ----------------------------------------------------------------------------
-- 6. BẢNG orders (Đơn hàng)
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    id               BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id          BIGINT        NOT NULL,
    total_amount     DECIMAL(12,0) NOT NULL CHECK (total_amount >= 0),
    status           NVARCHAR(20)  NOT NULL DEFAULT 'pending'
                     CHECK (status IN ('pending', 'confirmed', 'shipping', 'completed', 'cancelled')),
    shipping_address NVARCHAR(300) NOT NULL,
    note             NVARCHAR(300) NULL,
    created_at       DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id)
);
GO

-- ----------------------------------------------------------------------------
-- 7. BẢNG order_items (Chi tiết từng món trong đơn hàng)
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    id              BIGINT IDENTITY(1,1) PRIMARY KEY,
    order_id        BIGINT        NOT NULL,
    product_id      BIGINT        NOT NULL,
    selected_option NVARCHAR(100) NULL,
    quantity        INT           NOT NULL CHECK (quantity > 0),
    unit_price      DECIMAL(12,0) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT fk_orderitems_order   FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
    CONSTRAINT fk_orderitems_product FOREIGN KEY (product_id) REFERENCES products(id)
);
GO

-- ----------------------------------------------------------------------------
-- 8. BẢNG payments (Thanh toán, Đối soát PayOS & Thông tin Bill)
-- ----------------------------------------------------------------------------
CREATE TABLE payments (
    id               BIGINT IDENTITY(1,1) PRIMARY KEY,
    order_id         BIGINT        NOT NULL,
    bill_code        NVARCHAR(50)  NULL,
    bill_url         NVARCHAR(500) NULL,
    method           NVARCHAR(20)  NOT NULL DEFAULT 'cash'
                     CHECK (method IN ('cash', 'payos')),
    amount           DECIMAL(12,0) NOT NULL CHECK (amount >= 0),
    status           NVARCHAR(20)  NOT NULL DEFAULT 'unpaid'
                     CHECK (status IN ('unpaid', 'paid', 'failed', 'refunded')),
    transaction_code NVARCHAR(120) NULL,
    paid_at          DATETIME2     NULL,
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);
GO

CREATE UNIQUE INDEX uq_payments_bill_code ON payments(bill_code) WHERE bill_code IS NOT NULL;
GO

-- ----------------------------------------------------------------------------
-- 9. BẢNG reviews (Đánh giá & Bình luận sản phẩm)
-- ----------------------------------------------------------------------------
CREATE TABLE reviews (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id     BIGINT        NOT NULL,
    product_id  BIGINT        NOT NULL,
    rating      TINYINT       NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     NVARCHAR(MAX) NULL,
    is_visible  BIT           NOT NULL DEFAULT 1,
    created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_reviews_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO

-- Index hỗ trợ truy vấn nhanh cho User & Admin
CREATE INDEX ix_orders_user_created   ON orders(user_id, created_at DESC);
CREATE INDEX ix_order_items_order     ON order_items(order_id);
CREATE INDEX ix_payments_order        ON payments(order_id);
CREATE INDEX ix_reviews_product       ON reviews(product_id);
GO


-- ============================================================================
-- DỮ LIỆU MẪU ĐẦY ĐỦ CHO CẢ 5 THÀNH VIÊN TEST
-- ============================================================================

-- 1. Tài khoản mẫu (1 Admin + 2 User)
SET IDENTITY_INSERT users ON;
INSERT INTO users (id, full_name, email, password, phone, role) VALUES
(1, N'Quản trị viên', N'admin@demo.vn', N'123', N'0868385897', 'admin'),
(2, N'Nguyễn Văn A',  N'user@demo.vn',  N'123', N'0901234567', 'user'),
(3, N'Trần Minh Anh', N'minhanh@demo.vn', N'123', N'0912345678', 'user');
SET IDENTITY_INSERT users OFF;
GO

-- 2. Danh mục sản phẩm
SET IDENTITY_INSERT categories ON;
INSERT INTO categories (id, name, slug) VALUES
(1, N'Bánh Kem',         N'banh-kem'),
(2, N'Bánh Ngọt Pháp',   N'banh-ngot-phap'),
(3, N'Bánh Mì Thủ Công', N'banh-mi-thu-cong'),
(4, N'Set Quà Tết',      N'set-qua-tet');
SET IDENTITY_INSERT categories OFF;
GO

-- 3. Sản phẩm mẫu (khớp trực tiếp với ảnh thật có sẵn trong web/picture/products/)
SET IDENTITY_INSERT products ON;
INSERT INTO products (id, category_id, name, sku, price, stock, description, options, is_active) VALUES
(1, 1, N'Bánh Kem Hạt Dẻ Sô-cô-la',     N'DL-CAKE-01', 450000, 25, N'Cốt bánh sô-cô-la ẩm mịn kết hợp kem bơ hạt dẻ rang thơm béo.', N'Size 16cm,Size 20cm', 1),
(2, 1, N'Bánh Vani Cổ Điển',            N'DL-CAKE-02', 380000, 18, N'Bánh kem vani Madagascar thanh nhẹ, ít ngọt.',                  N'Kem bơ trắng,Kem hạt vani', 1),
(3, 2, N'Bánh Bông Lan Chanh Vàng',     N'DL-PAST-01', 220000, 30, N'Bông lan nướng mềm thấm sốt chanh vàng tươi mát.',              N'Nguyên ổ,Cắt lát 6 miếng', 1),
(4, 2, N'Bánh Su Dài Sô-cô-la',         N'DL-PAST-02',  55000, 50, N'Vỏ su giòn nhẹ, nhân kem sô-cô-la Bỉ đậm vị.',                N'Nhân sô-cô-la,Nhân vani', 1),
(5, 2, N'Bánh Sừng Bò Hạnh Nhân',       N'DL-PAST-03',  65000, 40, N'Croissant ngàn lớp bơ Pháp phủ hạnh nhân nướng giòn.',        N'Nướng giòn,Ít ngọt', 1),
(6, 2, N'Bánh Ngàn Lớp Berry Danish',   N'DL-PAST-04',  65000, 35, N'Bánh ngàn lớp kết hợp kem custard và quả mọng tươi.',         N'Tiêu chuẩn', 1),
(7, 4, N'Tết Kinh Đô - Lộc Phú Quý Đỏ', N'DL-TET-01',  150000, 60, N'Hộp thiếc đỏ truyền thống biếu tặng dịp lễ Tết.',             N'Hộp 350g,Hộp 700g', 1),
(8, 4, N'Thùng OREO Vani 270.6g',       N'DL-TET-02',  483600, 12, N'Quy cách nguyên thùng dành cho bán sỉ và gia đình.',          N'Vị Vani,Vị Sô-cô-la', 1);
SET IDENTITY_INSERT products OFF;
GO

-- 4. Ảnh sản phẩm (trỏ tới đúng file ảnh thật có sẵn trong web/picture/products/)
INSERT INTO product_images (product_id, image_url, is_primary, sort_order) VALUES
(1, N'/picture/products/chocolate-hazelnut-cake.png',       1, 1),
(1, N'/picture/products/chocolate-hazelnut-cake-hover.jpg', 0, 2),
(2, N'/picture/products/classic-vanilla-cake.png',          1, 1),
(2, N'/picture/products/classic-vanilla-cake-hover.png',    0, 2),
(3, N'/picture/products/lemon-loaf-cake.png',               1, 1),
(3, N'/picture/products/lemon-loaf-cake-hover.jpg',         0, 2),
(4, N'/picture/products/chocolate-eclair.png',              1, 1),
(4, N'/picture/products/chocolate-eclair-hover.png',        0, 2),
(5, N'/picture/products/almond-croissant.png',              1, 1),
(5, N'/picture/products/almond-croissant-hover.jpg',        0, 2),
(6, N'/picture/products/berry-danish.png',                  1, 1),
(6, N'/picture/products/berry-danish-hover.jpg',            0, 2),
(7, N'/picture/products/classic-vanilla-cake.png',          1, 1),
(8, N'/picture/products/chocolate-eclair.png',              1, 1);
GO

-- 5. Giỏ hàng mẫu cho tài khoản User (user_id = 2)
INSERT INTO cart_items (user_id, product_id, selected_option, quantity) VALUES
(2, 4, N'Nhân sô-cô-la', 2),
(2, 1, N'Size 16cm',     1);
GO

-- 6. Đơn hàng mẫu đủ cả 5 trạng thái (pending, confirmed, shipping, completed, cancelled)
SET IDENTITY_INSERT orders ON;
INSERT INTO orders (id, user_id, total_amount, status, shipping_address, note, created_at) VALUES
(1, 2, 760000, 'completed', N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Giao giờ hành chính',     DATEADD(DAY, -3, GETDATE())),
(2, 2, 440000, 'shipping',  N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Gọi trước khi giao',     DATEADD(DAY, -1, GETDATE())),
(3, 2, 110000, 'pending',   N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Ít đá, giao buổi sáng',  GETDATE()),
(4, 3, 450000, 'confirmed', N'12 Lê Lợi, Quận 1, TP.HCM',                   N'Kèm thiệp chúc mừng',     DATEADD(HOUR, -5, GETDATE())),
(5, 2, 130000, 'cancelled', N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Khách đổi ý đặt món khác', DATEADD(DAY, -4, GETDATE()));
SET IDENTITY_INSERT orders OFF;
GO

-- 7. Chi tiết món trong 5 đơn hàng trên
INSERT INTO order_items (order_id, product_id, selected_option, quantity, unit_price) VALUES
(1, 2, N'Kem hạt vani',   2, 380000),
(2, 3, N'Nguyên ổ',       2, 220000),
(3, 4, N'Nhân sô-cô-la',  2,  55000),
(4, 1, N'Size 16cm',      1, 450000),
(5, 6, N'Tiêu chuẩn',     2,  65000);
GO

-- 8. Thông tin thanh toán & mã Bill tương ứng cho 5 đơn hàng
INSERT INTO payments (order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at) VALUES
(1, N'BILL-20261209-0001', NULL, 'payos', 760000, 'paid',   N'PAYOS20261209001', DATEADD(DAY, -3, GETDATE())),
(2, N'BILL-20261211-0002', NULL, 'cash',  440000, 'unpaid', NULL,                NULL),
(3, N'BILL-20261212-0003', NULL, 'cash',  110000, 'unpaid', NULL,                NULL),
(4, N'BILL-20261212-0004', NULL, 'payos', 450000, 'paid',   N'PAYOS20261212004', DATEADD(HOUR, -5, GETDATE())),
(5, N'BILL-20261208-0005', NULL, 'cash',  130000, 'unpaid', NULL,                NULL);
GO

-- 9. Đánh giá sản phẩm mẫu
INSERT INTO reviews (user_id, product_id, rating, comment, is_visible) VALUES
(2, 1, 5, N'Bánh kem hạt dẻ thơm béo, không bị ngấy, giao hàng rất nhanh!', 1),
(2, 3, 4, N'Bánh bông lan chanh mềm ẩm, vị chua ngọt vừa miệng.', 1),
(3, 4, 5, N'Bánh su sô-cô-la ngon xuất sắc, vỏ vẫn giòn khi nhận hàng.', 1);
GO
