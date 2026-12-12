-- ============================================================================
-- SCHEMA CƠ SỞ DỮ LIỆU 9 BẢNG CHO MICROSOFT SQL SERVER (T-SQL)
-- Chạy trực tiếp được trên SQL Server Management Studio (SSMS) / Azure Data Studio
-- ============================================================================

IF DB_ID(N'BakeryDB') IS NULL
    CREATE DATABASE BakeryDB;
GO

USE BakeryDB;
GO

-- ----------------------------------------------------------------------------
-- BẢNG 1: users (Người dùng & Phân quyền)
-- Công dụng: Lưu tài khoản đăng nhập và xác định quyền hạn (role).
-- Quyền hạn:
--   - Guest/User: Đăng ký (mặc định role='user'), đăng nhập, sửa thông tin cá nhân.
--   - Admin: Xem danh sách khách hàng, quản lý hệ thống.
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    id            BIGINT IDENTITY(1,1) PRIMARY KEY,
    full_name     NVARCHAR(120) NOT NULL,                       -- NVARCHAR để lưu tiếng Việt có dấu
    email         NVARCHAR(150) NOT NULL UNIQUE,                -- Email đăng nhập (không được trùng)
    password      NVARCHAR(255) NOT NULL,                       -- Mật khẩu (khi chạy thật nên mã hóa bằng bcrypt/argon2)
    phone         NVARCHAR(20)  NULL,                           -- SĐT liên hệ giao hàng
    role          NVARCHAR(10)  NOT NULL DEFAULT 'user'
                  CHECK (role IN ('user', 'admin')),            -- CỘT PHÂN QUYỀN: chỉ nhận 'user' hoặc 'admin'
    created_at    DATETIME2     NOT NULL DEFAULT GETDATE()
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 2: categories (Danh mục sản phẩm)
-- Công dụng: Phân loại sản phẩm (VD: Set Quà Tết, OREO, COSY...) để lọc/tìm kiếm.
-- Quyền hạn: User chỉ xem & lọc; Admin thêm/sửa/xóa.
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
    id    BIGINT IDENTITY(1,1) PRIMARY KEY,
    name  NVARCHAR(100) NOT NULL,                               -- Tên danh mục
    slug  NVARCHAR(120) NOT NULL UNIQUE                         -- Đường dẫn thân thiện URL (VD: set-qua-tet)
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 3: products (Sản phẩm)
-- Công dụng: Lưu thông tin cơ bản, giá bán, tồn kho của từng mặt hàng.
-- Quyền hạn: User xem sản phẩm có is_active = 1; Admin thêm/sửa/ẩn-hiện.
-- ----------------------------------------------------------------------------
CREATE TABLE products (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    category_id BIGINT        NOT NULL,                         -- Thuộc danh mục nào
    name        NVARCHAR(200) NOT NULL,                         -- Tên sản phẩm
    sku         NVARCHAR(60)  NULL UNIQUE,                      -- Mã quản lý kho (SKU)
    price       DECIMAL(12,0) NOT NULL,                         -- Giá bán hiện tại (VNĐ)
    stock       INT           NOT NULL DEFAULT 0,               -- Số lượng tồn kho
    description NVARCHAR(MAX) NULL,                             -- Mô tả chi tiết / thành phần hộp quà
    options     NVARCHAR(200) NULL,                             -- Tùy chọn của bánh, cách nhau bằng dấu phẩy (VD: N'Kem bơ trắng,Kem hạt vani')
    is_active   BIT           NOT NULL DEFAULT 1,               -- 1: đang bán | 0: Admin tạm ẩn
    created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id)
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 4: product_images (Album nhiều ảnh cho mỗi sản phẩm)
-- Công dụng: Chỉ lưu ĐƯỜNG DẪN ảnh (VD: /uploads/hop-qua-1.jpg), KHÔNG lưu file
--            ảnh thật vào DB. File ảnh thật lưu ở thư mục local hoặc Cloud/CDN.
-- Quyền hạn: User chỉ xem; Admin upload/xóa/chọn ảnh đại diện (is_primary).
-- ----------------------------------------------------------------------------
CREATE TABLE product_images (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    product_id  BIGINT        NOT NULL,                         -- Ảnh này thuộc sản phẩm nào
    image_url   NVARCHAR(500) NOT NULL,                         -- Đường dẫn tương đối (/uploads/sp1.jpg) hoặc URL CDN
    is_primary  BIT           NOT NULL DEFAULT 0,               -- 1 = ảnh đại diện hiển thị ngoài trang chủ
    sort_order  INT           NOT NULL DEFAULT 0,               -- Thứ tự hiển thị trong album ảnh chi tiết
    CONSTRAINT fk_images_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 5: cart_items (Giỏ hàng lưu trên Database)
-- Công dụng: Lưu các món User đã chọn vào giỏ để không bị mất khi F5 hay đổi máy.
-- Quyền hạn: User chỉ xem/thêm/sửa/xóa các dòng có user_id = ID của chính mình.
-- ----------------------------------------------------------------------------
CREATE TABLE cart_items (
    id              BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id         BIGINT        NOT NULL,                     -- Giỏ hàng của User nào
    product_id      BIGINT        NOT NULL,                     -- Sản phẩm nào
    selected_option NVARCHAR(100) NOT NULL DEFAULT N'',         -- Tùy chọn khách đã chọn (VD: N'Kem hạt vani')
    quantity        INT           NOT NULL DEFAULT 1,           -- Số lượng đang chọn mua
    updated_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT uq_user_product UNIQUE (user_id, product_id, selected_option), -- Cùng 1 bánh nhưng khác vị vẫn tách dòng riêng
    CONSTRAINT fk_cart_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_cart_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 6: orders (Đơn hàng)
-- Công dụng: Lưu thông tin tổng quan của một lần đặt hàng.
-- Quyền hạn & Bảo mật:
--   - User: Chỉ tạo đơn cho chính mình và chỉ xem đơn có user_id = ID của mình.
--   - Admin: Xem toàn bộ đơn của mọi khách và cập nhật cột status.
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    id               BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id          BIGINT        NOT NULL,                    -- Khách hàng đặt đơn
    total_amount     DECIMAL(12,0) NOT NULL,                    -- Tổng tiền thanh toán
    status           NVARCHAR(20)  NOT NULL DEFAULT 'pending'
                     CHECK (status IN ('pending', 'confirmed', 'shipping', 'completed', 'cancelled')),
    shipping_address NVARCHAR(300) NOT NULL,                    -- Địa chỉ nhận hàng
    note             NVARCHAR(300) NULL,                        -- Ghi chú giao hàng
    created_at       DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id)
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 7: order_items (Chi tiết từng món trong đơn hàng)
-- Công dụng: Lưu danh sách sản phẩm thuộc 1 đơn hàng và chốt cứng đơn giá lúc mua.
--            (Tránh việc sau này Admin đổi giá ở `products` làm sai lịch sử đơn cũ).
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    id              BIGINT IDENTITY(1,1) PRIMARY KEY,
    order_id        BIGINT        NOT NULL,                     -- Thuộc đơn hàng nào
    product_id      BIGINT        NOT NULL,                     -- Mua sản phẩm nào
    selected_option NVARCHAR(100) NULL,                         -- Lưu lại tùy chọn khách đã đặt để in lên Bill
    quantity        INT           NOT NULL,                     -- Số lượng mua
    unit_price      DECIMAL(12,0) NOT NULL,                     -- Giá 1 sản phẩm tại thời điểm đặt hàng
    CONSTRAINT fk_orderitems_order   FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
    CONSTRAINT fk_orderitems_product FOREIGN KEY (product_id) REFERENCES products(id)
);
GO

-- ----------------------------------------------------------------------------
-- BẢNG 8: payments (Thanh toán, Đối soát & Thông tin Bill)
-- Công dụng: Tách riêng thông tin thanh toán khỏi đơn hàng để theo dõi phương
--            thức ('cash': Tiền mặt/COD, 'payos': Chuyển khoản QR qua PayOS),
--            trạng thái tiền và mã hóa đơn (bill_code / bill_url).
-- Quyền hạn: User tạo/xem thanh toán & bill của đơn mình; Admin đối soát & xác nhận 'paid'.
-- ----------------------------------------------------------------------------
CREATE TABLE payments (
    id               BIGINT IDENTITY(1,1) PRIMARY KEY,
    order_id         BIGINT        NOT NULL,                    -- Thanh toán cho đơn hàng nào
    bill_code        NVARCHAR(50)  NULL,                        -- Mã hóa đơn in cho khách (VD: BILL-20261206-0001)
    bill_url         NVARCHAR(500) NULL,                        -- Đường dẫn file PDF hóa đơn / ảnh biên lai (nếu có)
    method           NVARCHAR(20)  NOT NULL DEFAULT 'cash'
                     CHECK (method IN ('cash', 'payos')),       -- 'cash' (Tiền mặt) hoặc 'payos' (Cổng PayOS QR)
    amount           DECIMAL(12,0) NOT NULL,                    -- Số tiền giao dịch
    status           NVARCHAR(20)  NOT NULL DEFAULT 'unpaid'
                     CHECK (status IN ('unpaid', 'paid', 'failed', 'refunded')),
    transaction_code NVARCHAR(120) NULL,                        -- Mã giao dịch / orderCode trả về từ PayOS (NULL nếu trả tiền mặt)
    paid_at          DATETIME2     NULL,                        -- Thời điểm tiền vào thành công (hoặc Admin thu tiền mặt)
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);
GO

-- Filtered Unique Index: Đảm bảo bill_code không trùng nhau nhưng vẫn cho phép nhiều dòng NULL
CREATE UNIQUE INDEX uq_payments_bill_code ON payments(bill_code) WHERE bill_code IS NOT NULL;
GO

-- ----------------------------------------------------------------------------
-- BẢNG 9: reviews (Đánh giá & Bình luận sản phẩm)
-- Công dụng: Cho phép User chấm sao (1-5) và viết nhận xét sau khi mua hàng.
-- Quyền hạn:
--   - User: Gửi đánh giá cho sản phẩm mình đã mua.
--   - Admin: Kiểm duyệt, đổi is_visible = 0 nếu phát hiện spam/vi phạm.
-- ----------------------------------------------------------------------------
CREATE TABLE reviews (
    id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id     BIGINT        NOT NULL,                         -- Người viết đánh giá
    product_id  BIGINT        NOT NULL,                         -- Đánh giá cho sản phẩm nào
    rating      TINYINT       NOT NULL CHECK (rating BETWEEN 1 AND 5), -- Điểm sao từ 1 đến 5
    comment     NVARCHAR(MAX) NULL,                             -- Nội dung bình luận
    is_visible  BIT           NOT NULL DEFAULT 1,               -- 1: hiển thị | 0: Admin ẩn bình luận xấu
    created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_reviews_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
GO


-- ============================================================================
-- DỮ LIỆU MẪU (SEED DATA) CHO TẤT CẢ 9 BẢNG - CHUẨN T-SQL
-- ============================================================================

-- 1. Thêm 2 tài khoản mẫu: admin & user (mật khẩu đều là '123')
-- Lưu ý: Để tiện test demo local nên để tạm '123'. Khi code Backend thật,
-- nhớ mã hóa '123' bằng bcrypt / password_hash() rồi mới lưu vào cột password!
SET IDENTITY_INSERT users ON;
INSERT INTO users (id, full_name, email, password, phone, role) VALUES
(1, N'Quản trị viên', N'admin@demo.vn', N'123', N'0896368684', 'admin'),
(2, N'Nguyễn Văn A',  N'user@demo.vn',  N'123', N'0901234567', 'user');
SET IDENTITY_INSERT users OFF;
GO

-- 2. Thêm danh mục sản phẩm
SET IDENTITY_INSERT categories ON;
INSERT INTO categories (id, name, slug) VALUES
(1, N'Set Quà Tết', N'set-qua-tet'),
(2, N'Tết Kinh Đô', N'tet-kinh-do'),
(3, N'OREO',        N'oreo'),
(4, N'COSY',        N'cosy');
SET IDENTITY_INSERT categories OFF;
GO

-- 3. Thêm sản phẩm mẫu
SET IDENTITY_INSERT products ON;
INSERT INTO products (id, category_id, name, sku, price, stock, description, options, is_active) VALUES
(1, 1, N'Hộp Quà Tết Xuân Phúc Lộc 2027', N'SQT-2027-01', 300000, 45, N'Gồm bánh Cosy bơ 135g, Nescafe, Kaskara, kẹo Kopiko, kèm hộp và túi quà Tết.', N'Hộp tiêu chuẩn,Kèm túi quà cao cấp', 1),
(2, 1, N'Hộp Quà Tết Xuân Tài Lộc 2027',  N'SQT-2027-02', 500000, 20, N'Set quà Tết cao cấp biếu tặng doanh nghiệp và gia đình.', N'Hộp tiêu chuẩn,Kèm thiệp chúc Tết', 1),
(3, 2, N'Tết Kinh Đô - Lộc Phú Quý Đỏ',   N'TKD-2027-01', 150000, 80, N'Hộp thiếc đỏ truyền thống Kinh Đô.', N'Hộp 350g,Hộp 700g', 1),
(4, 3, N'Thùng OREO Vani 270.6g',         N'ORE-270-01',  483600, 15, N'Quy cách nguyên thùng dành cho bán sỉ và đại lý.', N'Vị Vani,Vị Sô-cô-la', 1),
(5, 4, N'Thùng COSY Hạt Điều & Bơ 224g',  N'CSY-224-01',  564200, 12, N'Bánh quy bơ hạt điều giòn thơm, quy cách nguyên thùng.', N'Nguyên thùng 24 hộp', 1);
SET IDENTITY_INSERT products OFF;
GO

-- 4. Thêm đường dẫn nhiều ảnh cho mỗi sản phẩm (ảnh thật lưu ở thư mục /uploads/)
INSERT INTO product_images (product_id, image_url, is_primary, sort_order) VALUES
(1, N'/uploads/xuan-phuc-loc-chinh.jpg',     1, 1),
(1, N'/uploads/xuan-phuc-loc-ben-trong.jpg', 0, 2),
(2, N'/uploads/xuan-tai-loc-chinh.jpg',      1, 1),
(3, N'/uploads/loc-phu-quy-do.jpg',          1, 1),
(4, N'/uploads/thung-oreo-vani.jpg',         1, 1),
(5, N'/uploads/thung-cosy-hat-dieu.jpg',     1, 1);
GO

-- 5. Thêm giỏ hàng mẫu cho tài khoản User (user_id = 2)
INSERT INTO cart_items (user_id, product_id, quantity) VALUES
(2, 3, 2),  -- User đang để sẵn 2 hộp Lộc Phú Quý Đỏ trong giỏ
(2, 4, 1);  -- Và 1 thùng OREO Vani
GO

-- 6. Thêm đơn hàng mẫu cho tài khoản User (user_id = 2)
SET IDENTITY_INSERT orders ON;
INSERT INTO orders (id, user_id, total_amount, status, shipping_address, note) VALUES
(1, 2, 600000, 'completed', N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Giao giờ hành chính'),
(2, 2, 500000, 'pending',   N'52 đường 128, Phước Long A, Thủ Đức, TP.HCM', N'Gọi trước khi giao');
SET IDENTITY_INSERT orders OFF;
GO

-- 7. Thêm chi tiết từng món trong 2 đơn hàng trên
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 300000), -- Đơn #1 mua 2 Hộp Xuân Phúc Lộc giá 300.000đ
(2, 2, 1, 500000); -- Đơn #2 mua 1 Hộp Xuân Tài Lộc giá 500.000đ
GO

-- 8. Thêm thông tin thanh toán & mã Bill cho 2 đơn hàng (PayOS & Tiền mặt)
INSERT INTO payments (order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at) VALUES
(1, N'BILL-20261206-0001', N'/uploads/bills/bill-0001.pdf', 'payos', 600000, 'paid',   N'PAYOS20261206001', '2026-12-06T19:15:00'),
(2, N'BILL-20261206-0002', NULL,                            'cash',  500000, 'unpaid', NULL,                NULL);
GO

-- 9. Thêm đánh giá sản phẩm mẫu từ User (user_id = 2)
INSERT INTO reviews (user_id, product_id, rating, comment, is_visible) VALUES
(2, 1, 5, N'Hộp quà đẹp, đóng gói cẩn thận, giao hàng nhanh!', 1),
(2, 3, 4, N'Bánh ngon, giá hợp lý để biếu Tết.', 1);
GO

-- ############################################################################
-- #  PHẦN AUTH & TÀI KHOẢN (Thành viên 1)  -  từ đây trở xuống là phần thêm   #
-- #  Phần phía trên là schema + dữ liệu mẫu NGUYÊN BẢN của nhóm.             #
-- #  Phần này chạy lại nhiều lần vẫn an toàn (có kiểm tra tồn tại trước).    #
-- #  Nếu DB đã có sẵn: chỉ cần bôi đen từ dòng này xuống cuối rồi chạy.      #
-- #                                                                          #
-- #  Việc phần này làm:                                                      #
-- #   1) Thêm cột users.username (cho phép NULL để không phá INSERT của nhóm)#
-- #   2) Mỗi username là duy nhất                                            #
-- #   3) Tài khoản KHÁCH tượng trưng id = 0 (orders.user_id có khóa ngoại    #
-- #      tới users.id nên đơn của khách cũng cần trỏ tới 1 user thật)        #
-- #   4) Chủ cửa hàng: username admin / mật khẩu 123456 / role admin         #
-- #   5) Hệ thống chỉ dùng TÊN ĐĂNG NHẬP => full_name = username             #
-- ############################################################################
USE BakeryDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- 1) Cột tên đăng nhập
IF COL_LENGTH('users', 'username') IS NULL
    ALTER TABLE users ADD username NVARCHAR(30) NULL;
GO

-- 2) Username không trùng nhau (bỏ qua dòng chưa có username)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_users_username' AND object_id = OBJECT_ID('users'))
    CREATE UNIQUE INDEX UX_users_username ON users(username) WHERE username IS NOT NULL;
GO

-- 3) Tài khoản khách id = 0. Mật khẩu là chuỗi khóa, LoginServlet cũng chặn id = 0 nên không đăng nhập bằng form được.
IF NOT EXISTS (SELECT 1 FROM users WHERE id = 0)
BEGIN
    SET IDENTITY_INSERT users ON;
    INSERT INTO users (id, full_name, email, password, phone, role, username)
    VALUES (0, N'Khách', N'guest@bakery.local', N'!!khong-dang-nhap-duoc!!', NULL, 'user', N'guest');
    SET IDENTITY_INSERT users OFF;
END
GO

-- 4) Chủ cửa hàng (admin): có sẵn thì cập nhật, chưa có thì tạo mới. Mật khẩu 123456.
IF EXISTS (SELECT 1 FROM users WHERE email = N'admin@demo.vn')
    UPDATE users
    SET username = N'admin', full_name = N'admin', password = N'123456', role = 'admin'
    WHERE email = N'admin@demo.vn';
ELSE
    INSERT INTO users (full_name, email, password, phone, role, username)
    VALUES (N'admin', N'admin@demo.vn', N'123456', N'0896368684', 'admin', N'admin');
GO

-- 5) Tài khoản mẫu: username = user, tên hiển thị = username (chỉ gán lần đầu)
UPDATE users SET username = N'user', full_name = N'user'
WHERE email = N'user@demo.vn' AND username IS NULL;
GO
