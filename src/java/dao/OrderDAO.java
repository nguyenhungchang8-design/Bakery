package dao;

import model.AdminOrderRow;
import model.OrderDetailItem;
import util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

public class OrderDAO {

    private static final Set<String> ALLOWED_STATUSES = Set.of(
            "pending", "confirmed", "shipping", "completed", "cancelled"
    );

    public List<AdminOrderRow> getAllOrdersForAdmin(String statusFilter, String keyword) throws SQLException {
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
            sql.append(" AND (CAST(o.id AS NVARCHAR(20)) LIKE ? OR u.full_name LIKE ? OR u.phone LIKE ? OR COALESCE(p.bill_code, '') LIKE ?)");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        sql.append(" ORDER BY o.created_at DESC, o.id DESC");

        List<AdminOrderRow> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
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

    public List<AdminOrderRow> getCompletedBills(String keyword) throws SQLException {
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

        List<AdminOrderRow> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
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

    public AdminOrderRow getOrderByIdForAdmin(long orderId) throws SQLException {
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
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapAdminOrderRow(rs) : null;
            }
        }
    }

    public List<OrderDetailItem> getOrderItems(long orderId) throws SQLException {
        String sql = """
            SELECT oi.id, oi.order_id, oi.product_id, oi.selected_option, oi.quantity, oi.unit_price,
                   p.name AS product_name, p.sku
            FROM order_items oi
            JOIN products p ON oi.product_id = p.id
            WHERE oi.order_id = ?
            ORDER BY oi.id ASC
        """;
        List<OrderDetailItem> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderDetailItem item = new OrderDetailItem();
                    item.setId(rs.getLong("id"));
                    item.setOrderId(rs.getLong("order_id"));
                    item.setProductId(rs.getLong("product_id"));
                    item.setSelectedOption(rs.getString("selected_option"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setUnitPrice(rs.getBigDecimal("unit_price"));
                    item.setProductName(rs.getString("product_name"));
                    item.setSku(rs.getString("sku"));
                    list.add(item);
                }
            }
        }
        return list;
    }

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

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String currentStatus;
                try (PreparedStatement ps = conn.prepareStatement(getCurrentSql)) {
                    ps.setLong(1, orderId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        currentStatus = rs.getString("status");
                    }
                }

                if ("cancelled".equals(currentStatus)) {
                    throw new IllegalStateException("Đơn hàng đã bị hủy, không thể đổi trạng thái.");
                }

                try (PreparedStatement ps = conn.prepareStatement(updateOrderSql)) {
                    ps.setString(1, normalized);
                    ps.setLong(2, orderId);
                    ps.executeUpdate();
                }

                // Nếu hủy đơn (chuyển sang cancelled), hoàn lại tồn kho
                if ("cancelled".equals(normalized)) {
                    try (PreparedStatement psSel = conn.prepareStatement(selectItemsSql);
                         PreparedStatement psRes = conn.prepareStatement(restoreStockSql)) {
                        psSel.setLong(1, orderId);
                        try (ResultSet rs = psSel.executeQuery()) {
                            while (rs.next()) {
                                psRes.setInt(1, rs.getInt("quantity"));
                                psRes.setLong(2, rs.getLong("product_id"));
                                psRes.addBatch();
                            }
                        }
                        psRes.executeBatch();
                    }
                }

                // Nếu hoàn tất đơn tiền mặt, cập nhật thanh toán paid nếu đang unpaid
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

    /**
     * Bán tại tiệm: kiểm tra & trừ kho ngay khi nhận đơn, tạo orders + order_items + payments (cash/payos) + bill_code.
     */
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
        String insertItemSql = """
            INSERT INTO order_items (order_id, product_id, selected_option, quantity, unit_price)
            VALUES (?, ?, ?, ?, ?)
        """;
        String insertPaymentSql = """
            INSERT INTO payments (order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at)
            OUTPUT INSERTED.id
            VALUES (?, NULL, NULL, ?, ?, ?, ?, ?)
        """;
        String updateBillSql = "UPDATE payments SET bill_code = ? WHERE id = ?";

        long targetUserId = customerUserId > 0 ? customerUserId : cashierUserId;
        String method = "payos".equalsIgnoreCase(paymentMethod) ? "payos" : "cash";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String productName;
                BigDecimal unitPrice;
                int stock;
                boolean active;

                try (PreparedStatement ps = conn.prepareStatement(prodSql)) {
                    ps.setLong(1, productId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Không tìm thấy sản phẩm.");
                        }
                        productName = rs.getString("name");
                        unitPrice = rs.getBigDecimal("price");
                        stock = rs.getInt("stock");
                        active = rs.getBoolean("is_active");
                    }
                }

                if (!active) {
                    throw new IllegalStateException("Sản phẩm '" + productName + "' đang tạm ẩn.");
                }
                if (quantity > stock) {
                    throw new IllegalStateException("Tồn kho '" + productName + "' chỉ còn " + stock + ".");
                }

                try (PreparedStatement ps = conn.prepareStatement(deductSql)) {
                    ps.setInt(1, quantity);
                    ps.setLong(2, productId);
                    ps.setInt(3, quantity);
                    if (ps.executeUpdate() == 0) {
                        throw new IllegalStateException("Không thể trừ kho cho '" + productName + "'.");
                    }
                }

                BigDecimal totalAmount = unitPrice.multiply(BigDecimal.valueOf(quantity));
                long orderId;
                try (PreparedStatement ps = conn.prepareStatement(insertOrderSql)) {
                    ps.setLong(1, targetUserId);
                    ps.setBigDecimal(2, totalAmount);
                    ps.setString(3, (note == null || note.isBlank()) ? N"Đơn bán tại tiệm" : note.trim());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Không tạo được đơn bán tại tiệm.");
                        }
                        orderId = rs.getLong(1);
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(insertItemSql)) {
                    ps.setLong(1, orderId);
                    ps.setLong(2, productId);
                    ps.setString(3, (selectedOption == null || selectedOption.isBlank()) ? null : selectedOption.trim());
                    ps.setInt(4, quantity);
                    ps.setBigDecimal(5, unitPrice);
                    ps.executeUpdate();
                }

                String payStatus = markPaidNow ? "paid" : "unpaid";
                Timestamp paidAt = markPaidNow ? new Timestamp(System.currentTimeMillis()) : null;
                String txCode = "payos".equals(method) ? "PAYOS-POS-" + orderId + "-" + System.currentTimeMillis() : null;

                long paymentId;
                try (PreparedStatement ps = conn.prepareStatement(insertPaymentSql)) {
                    ps.setLong(1, orderId);
                    ps.setString(2, method);
                    ps.setBigDecimal(3, totalAmount);
                    ps.setString(4, payStatus);
                    ps.setString(5, txCode);
                    ps.setTimestamp(6, paidAt);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Không tạo được thanh toán cho đơn tại tiệm.");
                        }
                        paymentId = rs.getLong(1);
                    }
                }

                String billCode = String.format("BILL-%s-%04d",
                        LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE), paymentId);
                try (PreparedStatement ps = conn.prepareStatement(updateBillSql)) {
                    ps.setString(1, billCode);
                    ps.setLong(2, paymentId);
                    ps.executeUpdate();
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

    private AdminOrderRow mapAdminOrderRow(ResultSet rs) throws SQLException {
        AdminOrderRow o = new AdminOrderRow();
        o.setId(rs.getLong("id"));
        o.setUserId(rs.getLong("user_id"));
        o.setTotalAmount(rs.getBigDecimal("total_amount"));
        o.setStatus(rs.getString("status"));
        o.setShippingAddress(rs.getString("shipping_address"));
        o.setNote(rs.getString("note"));
        o.setCreatedAt(rs.getTimestamp("created_at"));
        o.setCustomerName(rs.getString("full_name"));
        o.setCustomerPhone(rs.getString("phone"));
        o.setCustomerEmail(rs.getString("email"));

        long payId = rs.getLong("payment_id");
        if (!rs.wasNull()) {
            o.setPaymentId(payId);
        }
        o.setBillCode(rs.getString("bill_code"));
        o.setBillUrl(rs.getString("bill_url"));
        o.setPaymentMethod(rs.getString("method"));
        o.setPaymentStatus(rs.getString("payment_status"));
        o.setTransactionCode(rs.getString("transaction_code"));
        o.setPaidAt(rs.getTimestamp("paid_at"));
        return o;
    }
}