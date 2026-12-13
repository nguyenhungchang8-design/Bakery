package dal;

import dal.*;
import java.math.BigDecimal;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.Date;
import model.*;

/**
 * DAO thao tác đơn hàng (`orders`, `order_items`, `payments`).
 *   - Phần User (đặt hàng, theo dõi, hủy đơn): TV3 - Hung Chang
 *   - Phần Admin (quản lý đơn, hóa đơn, bán tại tiệm): TV5 - Ngoc Anh
 */
public class OrderDAO extends DBContext {

    // ==================== TV3 - HUNG CHANG: ĐƠN HÀNG KHÁCH HÀNG (USER) ====================

    /**
     * Tạo đơn hàng mới từ giỏ hàng trong 1 transaction (mặc định chưa đánh dấu đã thu tiền).
     */
    public long createOrderFromCart(long userId, String shippingAddress, String note,
                                    String paymentMethod, List<CartItem> cartItems) {
        return createOrderFromCart(userId, shippingAddress, note, paymentMethod, cartItems, false);
    }

    /**
     * Tạo đơn hàng mới từ giỏ hàng trong 1 transaction:
     * kiểm tra & trừ kho, lưu orders, order_items, payments và xóa giỏ hàng.
     *
     * @return orderId vừa tạo (> 0) nếu thành công, -1 nếu lỗi hoặc hết hàng.
     */
    public long createOrderFromCart(long userId, String shippingAddress, String note,
                                    String paymentMethod, List<CartItem> cartItems, boolean markPaidNow) {
        if (cartItems == null || cartItems.isEmpty()) {
            return -1;
        }
        String method = "payos".equalsIgnoreCase(paymentMethod) ? "payos" : "cash";

        try {
            connection.setAutoCommit(false);

            BigDecimal totalAmount = BigDecimal.ZERO;
            List<OrderItem> verifiedItems = new ArrayList<>();

            String checkProdSql = "SELECT price, stock, is_active FROM products WHERE id = ?";
            try (PreparedStatement psCheck = connection.prepareStatement(checkProdSql)) {
                for (CartItem c : cartItems) {
                    psCheck.setLong(1, c.getProductId());
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (!rs.next() || !rs.getBoolean("is_active")) {
                            connection.rollback();
                            return -1;
                        }
                        int stock = rs.getInt("stock");
                        if (stock < c.getQuantity()) {
                            connection.rollback();
                            return -1;
                        }
                        BigDecimal unitPrice = rs.getBigDecimal("price");
                        totalAmount = totalAmount.add(unitPrice.multiply(BigDecimal.valueOf(c.getQuantity())));

                        OrderItem oi = new OrderItem();
                        oi.setProductId(c.getProductId());
                        oi.setSelectedOption(c.getSelectedOption());
                        oi.setQuantity(c.getQuantity());
                        oi.setUnitPrice(unitPrice);
                        verifiedItems.add(oi);
                    }
                }
            }

            long orderId = -1;
            String insertOrderSql = "INSERT INTO orders (user_id, total_amount, status, shipping_address, note, created_at) "
                    + "VALUES (?, ?, 'pending', ?, ?, GETDATE())";
            try (PreparedStatement psOrder = connection.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setLong(1, userId);
                psOrder.setBigDecimal(2, totalAmount);
                psOrder.setString(3, shippingAddress);
                psOrder.setString(4, note);
                if (psOrder.executeUpdate() == 0) {
                    connection.rollback();
                    return -1;
                }
                try (ResultSet keys = psOrder.getGeneratedKeys()) {
                    if (keys.next()) {
                        orderId = keys.getLong(1);
                    }
                }
            }

            if (orderId <= 0) {
                connection.rollback();
                return -1;
            }

            String deductStockSql = "UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?";
            try (PreparedStatement psStock = connection.prepareStatement(deductStockSql)) {
                for (OrderItem oi : verifiedItems) {
                    psStock.setInt(1, oi.getQuantity());
                    psStock.setLong(2, oi.getProductId());
                    psStock.setInt(3, oi.getQuantity());
                    if (psStock.executeUpdate() == 0) {
                        connection.rollback();
                        return -1;
                    }
                }
            }
            new OrderItemDAO().insertOrderItems(connection, orderId, verifiedItems);

            String datePrefix = new SimpleDateFormat("yyyyMMdd").format(new Date());
            String billCode = "BILL-" + datePrefix + "-" + orderId;
            boolean isPaid = "payos".equals(method) && markPaidNow;

            String insertPaySql = "INSERT INTO payments (order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement psPay = connection.prepareStatement(insertPaySql)) {
                psPay.setLong(1, orderId);
                psPay.setString(2, billCode);
                psPay.setString(3, "/bill?orderId=" + orderId);
                psPay.setString(4, method);
                psPay.setBigDecimal(5, totalAmount);
                psPay.setString(6, isPaid ? "paid" : "unpaid");
                psPay.setString(7, isPaid ? ("DL" + orderId) : null);
                if (isPaid) {
                    psPay.setTimestamp(8, new Timestamp(System.currentTimeMillis()));
                } else {
                    psPay.setNull(8, java.sql.Types.TIMESTAMP);
                }
                psPay.executeUpdate();
            }

            String clearCartSql = "DELETE FROM cart_items WHERE user_id = ?";
            try (PreparedStatement psClear = connection.prepareStatement(clearCartSql)) {
                psClear.setLong(1, userId);
                psClear.executeUpdate();
            }

            connection.commit();
            return orderId;
        } catch (SQLException ex) {
            ex.printStackTrace();
            try {
                connection.rollback();
            } catch (SQLException ignored) {
            }
            return -1;
        } finally {
            try {
                connection.setAutoCommit(true);
            } catch (SQLException ignored) {
            }
        }
    }

    /**
     * Lấy danh sách đơn hàng của user kèm phương thức thanh toán, mã bill và tóm tắt sản phẩm.
     */
    public List<Order> getOrdersByUserId(long userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.id, o.user_id, o.total_amount, o.status, o.shipping_address, o.note, o.created_at, "
                + "p.method AS payment_method, p.status AS payment_status, p.bill_code "
                + "FROM orders o "
                + "LEFT JOIN payments p ON o.id = p.order_id "
                + "WHERE o.user_id = ? "
                + "ORDER BY o.created_at DESC, o.id DESC";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = new Order(
                            rs.getLong("id"),
                            rs.getLong("user_id"),
                            rs.getBigDecimal("total_amount"),
                            rs.getString("status"),
                            rs.getString("shipping_address"),
                            rs.getString("note"),
                            rs.getTimestamp("created_at")
                    );
                    o.setPaymentMethod(rs.getString("payment_method"));
                    o.setPaymentStatus(rs.getString("payment_status"));
                    o.setBillCode(rs.getString("bill_code"));
                    list.add(o);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        for (Order o : list) {
            o.setItemsSummary(buildItemsSummary(o.getId()));
        }
        return list;
    }

    /**
     * Lấy thông tin 1 đơn hàng thuộc về đúng user.
     */
    public Order getOrderByIdAndUser(long orderId, long userId) {
        String sql = "SELECT o.id, o.user_id, o.total_amount, o.status, o.shipping_address, o.note, o.created_at, "
                + "p.method AS payment_method, p.status AS payment_status, p.bill_code, "
                + "u.full_name AS customer_name, u.phone AS customer_phone "
                + "FROM orders o "
                + "JOIN users u ON o.user_id = u.id "
                + "LEFT JOIN payments p ON o.id = p.order_id "
                + "WHERE o.id = ? AND o.user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order o = new Order(
                            rs.getLong("id"),
                            rs.getLong("user_id"),
                            rs.getBigDecimal("total_amount"),
                            rs.getString("status"),
                            rs.getString("shipping_address"),
                            rs.getString("note"),
                            rs.getTimestamp("created_at")
                    );
                    o.setPaymentMethod(rs.getString("payment_method"));
                    o.setPaymentStatus(rs.getString("payment_status"));
                    o.setBillCode(rs.getString("bill_code"));
                    o.setCustomerName(rs.getString("customer_name"));
                    o.setCustomerPhone(rs.getString("customer_phone"));
                    return o;
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return null;
    }

    /**
     * Hủy đơn hàng khi đang ở trạng thái 'pending' và hoàn lại tồn kho sản phẩm.
     */
    public boolean cancelPendingOrder(long orderId, long userId) {
        try {
            connection.setAutoCommit(false);

            String updateOrderSql = "UPDATE orders SET status = 'cancelled' WHERE id = ? AND user_id = ? AND status = 'pending'";
            try (PreparedStatement psUp = connection.prepareStatement(updateOrderSql)) {
                psUp.setLong(1, orderId);
                psUp.setLong(2, userId);
                if (psUp.executeUpdate() == 0) {
                    connection.rollback();
                    return false;
                }
            }

            String getItemsSql = "SELECT product_id, quantity FROM order_items WHERE order_id = ?";
            String restoreStockSql = "UPDATE products SET stock = stock + ? WHERE id = ?";
            try (PreparedStatement psItems = connection.prepareStatement(getItemsSql);
                 PreparedStatement psRestore = connection.prepareStatement(restoreStockSql)) {
                psItems.setLong(1, orderId);
                try (ResultSet rs = psItems.executeQuery()) {
                    while (rs.next()) {
                        psRestore.setInt(1, rs.getInt("quantity"));
                        psRestore.setLong(2, rs.getLong("product_id"));
                        psRestore.addBatch();
                    }
                }
                psRestore.executeBatch();
            }

            connection.commit();
            return true;
        } catch (SQLException ex) {
            ex.printStackTrace();
            try {
                connection.rollback();
            } catch (SQLException ignored) {
            }
            return false;
        } finally {
            try {
                connection.setAutoCommit(true);
            } catch (SQLException ignored) {
            }
        }
    }

    /** Tạo chuỗi tóm tắt các món bánh trong đơn hàng để hiển thị nhanh trên bảng. */
    private String buildItemsSummary(long orderId) {
        List<OrderItem> items = new OrderItemDAO().getOrderItems(orderId);
        if (items.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < items.size(); i++) {
            OrderItem it = items.get(i);
            if (i > 0) {
                sb.append(", ");
            }
            sb.append(it.getProductName());
            if (it.getSelectedOption() != null && !it.getSelectedOption().isEmpty()) {
                sb.append(" (").append(it.getSelectedOption()).append(")");
            }
            sb.append(" x").append(it.getQuantity());
        }
        return sb.toString();
    }

    // ==================== TV5 - NGOC ANH: QUẢN TRỊ ĐƠN HÀNG & HÓA ĐƠN (ADMIN) ====================

    private static final Set<String> ALLOWED_STATUSES = Set.of(
            "pending", "confirmed", "shipping", "completed", "cancelled"
    );

    /** Lấy danh sách đơn hàng kèm thông tin khách & thanh toán cho trang Admin. */
    public List<Map<String, Object>> getAllOrdersForAdmin(String statusFilter, String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("""
            SELECT o.id, o.user_id, o.total_amount, o.status, o.shipping_address, o.note, o.created_at,
                   u.full_name, u.phone, u.email,
                   p.id AS payment_id, p.bill_code, p.bill_url, p.method, p.status AS payment_status,
                   p.transaction_code, p.paid_at
            FROM orders o
            JOIN users u ON o.user_id = u.id
            LEFT JOIN payments p ON p.order_id = o.id
            WHERE 1 = 1
        """);

        List<Object> params = new ArrayList<>();
        if (statusFilter != null && !statusFilter.isBlank() && !"all".equalsIgnoreCase(statusFilter)) {
            sql.append(" AND o.status = ?");
            params.add(statusFilter.trim().toLowerCase());
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (CAST(o.id AS NVARCHAR(20)) LIKE ? OR u.full_name LIKE ? OR COALESCE(u.phone, '') LIKE ? OR COALESCE(p.bill_code, '') LIKE ?)");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        sql.append(" ORDER BY o.created_at DESC, o.id DESC");

        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapAdminOrderRow(rs));
                }
            }
        }
        return list;
    }

    /** Lấy danh sách hóa đơn đã hoàn thành cho trang Admin. */
    public List<Map<String, Object>> getCompletedBills(String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("""
            SELECT o.id, o.user_id, o.total_amount, o.status, o.shipping_address, o.note, o.created_at,
                   u.full_name, u.phone, u.email,
                   p.id AS payment_id, p.bill_code, p.bill_url, p.method, p.status AS payment_status,
                   p.transaction_code, p.paid_at
            FROM orders o
            JOIN users u ON o.user_id = u.id
            LEFT JOIN payments p ON p.order_id = o.id
            WHERE o.status = 'completed'
        """);

        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (CAST(o.id AS NVARCHAR(20)) LIKE ? OR u.full_name LIKE ? OR COALESCE(p.bill_code, '') LIKE ?)");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        sql.append(" ORDER BY o.created_at DESC, o.id DESC");

        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapAdminOrderRow(rs));
                }
            }
        }
        return list;
    }

    /** Lấy chi tiết 1 đơn hàng / hóa đơn cho Admin. */
    public Map<String, Object> getOrderByIdForAdmin(long orderId) throws SQLException {
        String sql = """
            SELECT o.id, o.user_id, o.total_amount, o.status, o.shipping_address, o.note, o.created_at,
                   u.full_name, u.phone, u.email,
                   p.id AS payment_id, p.bill_code, p.bill_url, p.method, p.status AS payment_status,
                   p.transaction_code, p.paid_at
            FROM orders o
            JOIN users u ON o.user_id = u.id
            LEFT JOIN payments p ON p.order_id = o.id
            WHERE o.id = ?
        """;
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapAdminOrderRow(rs) : null;
            }
        }
    }

    /** Cập nhật trạng thái đơn hàng (tự động hoàn kho nếu hủy hoặc đánh dấu đã thu tiền nếu hoàn tất đơn tiền mặt). */
    public boolean updateOrderStatus(long orderId, String nextStatus) throws SQLException {
        if (nextStatus == null || !ALLOWED_STATUSES.contains(nextStatus.toLowerCase())) {
            throw new IllegalArgumentException("Trạng thái đơn hàng không hợp lệ.");
        }
        String normalized = nextStatus.toLowerCase();

        String getCurrentSql = "SELECT status FROM orders WHERE id = ?";
        String updateOrderSql = "UPDATE orders SET status = ? WHERE id = ?";
        String selectItemsSql = "SELECT product_id, quantity FROM order_items WHERE order_id = ?";
        String restoreStockSql = "UPDATE products SET stock = stock + ? WHERE id = ?";
        String markPaidCashSql = """
            UPDATE payments
            SET status = 'paid', paid_at = COALESCE(paid_at, GETDATE())
            WHERE order_id = ? AND method = 'cash' AND status = 'unpaid'
        """;

        try (Connection conn = new DBContext().connection) {
            conn.setAutoCommit(false);
            try {
                String currentStatus;
                try (PreparedStatement psCur = conn.prepareStatement(getCurrentSql)) {
                    psCur.setLong(1, orderId);
                    try (ResultSet rsCur = psCur.executeQuery()) {
                        if (!rsCur.next()) {
                            conn.rollback();
                            return false;
                        }
                        currentStatus = rsCur.getString("status");
                    }
                }

                if ("cancelled".equals(currentStatus)) {
                    throw new IllegalStateException("Đơn hàng đã bị hủy, không thể đổi trạng thái.");
                }

                try (PreparedStatement psUp = conn.prepareStatement(updateOrderSql)) {
                    psUp.setString(1, normalized);
                    psUp.setLong(2, orderId);
                    psUp.executeUpdate();
                }

                if ("cancelled".equals(normalized)) {
                    try (PreparedStatement psSel = conn.prepareStatement(selectItemsSql);
                         PreparedStatement psRes = conn.prepareStatement(restoreStockSql)) {
                        psSel.setLong(1, orderId);
                        try (ResultSet rsSel = psSel.executeQuery()) {
                            while (rsSel.next()) {
                                psRes.setInt(1, rsSel.getInt("quantity"));
                                psRes.setLong(2, rsSel.getLong("product_id"));
                                psRes.addBatch();
                            }
                        }
                        psRes.executeBatch();
                    }
                }

                if ("completed".equals(normalized)) {
                    try (PreparedStatement psPaid = conn.prepareStatement(markPaidCashSql)) {
                        psPaid.setLong(1, orderId);
                        psPaid.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    /** Tạo đơn bán trực tiếp tại tiệm (trừ kho ngay và tạo hóa đơn/thanh toán). */
    public long createInStoreOrder(long cashierUserId, long customerUserId, long productId,
                                   String selectedOption, int quantity, String paymentMethod,
                                   boolean markPaidNow, String note) throws SQLException {
        if (quantity <= 0) {
            throw new IllegalArgumentException("Số lượng bán tại tiệm phải lớn hơn 0.");
        }

        String prodSql = "SELECT name, price, stock, is_active FROM products WHERE id = ?";
        String deductSql = "UPDATE products SET stock = stock - ? WHERE id = ? AND is_active = 1 AND stock >= ?";
        String insertOrderSql = """
            INSERT INTO orders (user_id, total_amount, status, shipping_address, note, created_at)
            OUTPUT INSERTED.id
            VALUES (?, ?, 'confirmed', N'Bán trực tiếp tại tiệm', ?, GETDATE())
        """;
        String insertPaymentSql = """
            INSERT INTO payments (order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at)
            OUTPUT INSERTED.id
            VALUES (?, NULL, NULL, ?, ?, ?, ?, ?)
        """;
        String updateBillSql = "UPDATE payments SET bill_code = ? WHERE id = ?";

        long targetUserId = customerUserId > 0 ? customerUserId : cashierUserId;
        String method = "payos".equalsIgnoreCase(paymentMethod) ? "payos" : "cash";

        try (Connection conn = new DBContext().connection) {
            conn.setAutoCommit(false);
            try {
                String productName;
                BigDecimal unitPrice;
                int stock;
                boolean active;

                try (PreparedStatement psProd = conn.prepareStatement(prodSql)) {
                    psProd.setLong(1, productId);
                    try (ResultSet rsProd = psProd.executeQuery()) {
                        if (!rsProd.next()) {
                            throw new IllegalArgumentException("Không tìm thấy sản phẩm.");
                        }
                        productName = rsProd.getString("name");
                        unitPrice = rsProd.getBigDecimal("price");
                        stock = rsProd.getInt("stock");
                        active = rsProd.getBoolean("is_active");
                    }
                }

                if (!active) {
                    throw new IllegalStateException("Sản phẩm '" + productName + "' đang tạm ẩn.");
                }
                if (quantity > stock) {
                    throw new IllegalStateException("Tồn kho '" + productName + "' chỉ còn " + stock + ".");
                }

                try (PreparedStatement psDed = conn.prepareStatement(deductSql)) {
                    psDed.setInt(1, quantity);
                    psDed.setLong(2, productId);
                    psDed.setInt(3, quantity);
                    if (psDed.executeUpdate() == 0) {
                        throw new IllegalStateException("Không thể trừ kho cho '" + productName + "'.");
                    }
                }

                BigDecimal totalAmount = unitPrice.multiply(BigDecimal.valueOf(quantity));
                long orderId;
                try (PreparedStatement psOrd = conn.prepareStatement(insertOrderSql)) {
                    psOrd.setLong(1, targetUserId);
                    psOrd.setBigDecimal(2, totalAmount);
                    psOrd.setString(3, (note == null || note.isBlank()) ? "Đơn bán tại tiệm" : note.trim());
                    try (ResultSet rsOrd = psOrd.executeQuery()) {
                        if (!rsOrd.next()) {
                            throw new SQLException("Không tạo được đơn bán tại tiệm.");
                        }
                        orderId = rsOrd.getLong(1);
                    }
                }

                new OrderItemDAO().insertOrderItem(conn, orderId, productId, selectedOption, quantity, unitPrice);

                String payStatus = markPaidNow ? "paid" : "unpaid";
                Timestamp paidAt = markPaidNow ? new Timestamp(System.currentTimeMillis()) : null;
                String txCode = "payos".equals(method) ? "PAYOS-POS-" + orderId + "-" + System.currentTimeMillis() : null;

                long paymentId;
                try (PreparedStatement psPay = conn.prepareStatement(insertPaymentSql)) {
                    psPay.setLong(1, orderId);
                    psPay.setString(2, method);
                    psPay.setBigDecimal(3, totalAmount);
                    psPay.setString(4, payStatus);
                    psPay.setString(5, txCode);
                    psPay.setTimestamp(6, paidAt);
                    try (ResultSet rsPay = psPay.executeQuery()) {
                        if (!rsPay.next()) {
                            throw new SQLException("Không tạo được thanh toán cho đơn tại tiệm.");
                        }
                        paymentId = rsPay.getLong(1);
                    }
                }

                String billCode = String.format("BILL-%s-%04d",
                        LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE), paymentId);
                try (PreparedStatement psBill = conn.prepareStatement(updateBillSql)) {
                    psBill.setString(1, billCode);
                    psBill.setLong(2, paymentId);
                    psBill.executeUpdate();
                }

                conn.commit();
                return orderId;
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    /** Chuyển 1 dòng ResultSet đơn hàng + khách hàng + thanh toán thành Map cho Admin. */
    private Map<String, Object> mapAdminOrderRow(ResultSet rs) throws SQLException {
        Map<String, Object> row = new HashMap<>();
        row.put("id", rs.getLong("id"));
        row.put("userId", rs.getLong("user_id"));
        row.put("totalAmount", rs.getBigDecimal("total_amount"));
        row.put("status", rs.getString("status"));
        row.put("shippingAddress", rs.getString("shipping_address"));
        row.put("note", rs.getString("note"));
        row.put("createdAt", rs.getTimestamp("created_at"));
        row.put("customerName", rs.getString("full_name"));
        row.put("customerPhone", rs.getString("phone"));
        row.put("customerEmail", rs.getString("email"));

        long payId = rs.getLong("payment_id");
        row.put("paymentId", rs.wasNull() ? null : payId);
        row.put("billCode", rs.getString("bill_code"));
        row.put("billUrl", rs.getString("bill_url"));
        row.put("paymentMethod", rs.getString("method"));
        row.put("paymentStatus", rs.getString("payment_status"));
        row.put("transactionCode", rs.getString("transaction_code"));
        row.put("paidAt", rs.getTimestamp("paid_at"));
        return row;
    }

    /** Lấy danh sách sản phẩm đang bán để hiển thị form bán tại tiệm (POS). */
    public List<Map<String, Object>> loadProductsForPos() throws SQLException {
        String sql = "SELECT id, name, price, stock, options FROM products WHERE is_active = 1 ORDER BY name ASC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement psPos = conn.prepareStatement(sql);
             ResultSet rsPos = psPos.executeQuery()) {
            while (rsPos.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", rsPos.getLong("id"));
                m.put("name", rsPos.getString("name"));
                m.put("price", rsPos.getBigDecimal("price"));
                m.put("stock", rsPos.getInt("stock"));
                m.put("options", rsPos.getString("options"));
                list.add(m);
            }
        }
        return list;
    }

    // ==================== TV4 - HUY: THỐNG KÊ ĐƠN HÀNG DASHBOARD ====================

    /** Đếm số đơn theo từng trạng thái (pending, confirmed, shipping, completed, cancelled). */
    public Map<String, Integer> getOrderCountsByStatus() throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement psSt = conn.prepareStatement("SELECT status, COUNT(*) AS n FROM orders GROUP BY status");
             ResultSet rsSt = psSt.executeQuery()) {
            while (rsSt.next()) {
                map.put(rsSt.getString("status"), rsSt.getInt("n"));
            }
        }
        return map;
    }

    /** Lấy danh sách đơn hàng mới nhất cho bảng tổng quan Admin Dashboard. */
    public List<Map<String, Object>> getRecentOrders(int limit) throws SQLException {
        String sql = """
            SELECT TOP (?) o.id, o.total_amount, o.status, o.created_at, u.full_name,
                   p.method, p.status AS payment_status
            FROM orders o
            JOIN users u ON u.id = o.user_id
            LEFT JOIN payments p ON p.order_id = o.id
            ORDER BY o.created_at DESC, o.id DESC
        """;
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement psRec = conn.prepareStatement(sql)) {
            psRec.setInt(1, limit);
            try (ResultSet rsRec = psRec.executeQuery()) {
                while (rsRec.next()) {
                    Map<String, Object> o = new HashMap<>();
                    o.put("id", rsRec.getLong("id"));
                    o.put("totalAmount", rsRec.getBigDecimal("total_amount"));
                    o.put("status", rsRec.getString("status"));
                    o.put("createdAt", rsRec.getTimestamp("created_at"));
                    o.put("customerName", rsRec.getString("full_name"));
                    o.put("paymentMethod", rsRec.getString("method"));
                    o.put("paymentStatus", rsRec.getString("payment_status"));
                    list.add(o);
                }
            }
        }
        return list;
    }
}
