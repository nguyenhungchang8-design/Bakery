package dal;

import java.math.BigDecimal;
import java.sql.*;
import java.util.*;
import model.*;

/**
 * DAO thao tác với bảng `order_items` trong BakeryDB.
 * Phụ trách: TV3 - Hung Chang (luồng User) & TV5 - Ngoc Anh (luồng Admin).
 */
public class OrderItemDAO extends DBContext {

    /**
     * [TV3 - Hung Chang] Lấy danh sách chi tiết món bánh thuộc một đơn hàng (kèm tên bánh và SKU).
     */
    public List<OrderItem> getOrderItems(long orderId) {
        List<OrderItem> items = new ArrayList<>();
        String sql = "SELECT oi.id, oi.order_id, oi.product_id, oi.selected_option, oi.quantity, oi.unit_price, "
                + "p.name AS product_name, p.sku "
                + "FROM order_items oi "
                + "JOIN products p ON oi.product_id = p.id "
                + "WHERE oi.order_id = ? "
                + "ORDER BY oi.id ASC";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem oi = new OrderItem(
                            rs.getLong("id"),
                            rs.getLong("order_id"),
                            rs.getLong("product_id"),
                            rs.getString("selected_option"),
                            rs.getInt("quantity"),
                            rs.getBigDecimal("unit_price")
                    );
                    oi.setProductName(rs.getString("product_name"));
                    oi.setSku(rs.getString("sku"));
                    items.add(oi);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return items;
    }

    /**
     * [TV5 - Ngoc Anh] Lấy danh sách sản phẩm trong đơn hàng (kèm SKU) cho Admin.
     */
    public List<OrderItem> getOrderItemsForAdmin(long orderId) throws SQLException {
        String sql = """
            SELECT oi.id, oi.order_id, oi.product_id, oi.selected_option, oi.quantity, oi.unit_price,
                   p.name AS product_name, p.sku
            FROM order_items oi
            JOIN products p ON oi.product_id = p.id
            WHERE oi.order_id = ?
            ORDER BY oi.id ASC
        """;
        List<OrderItem> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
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

    /**
     * [TV3 - Hung Chang] Chèn hàng loạt chi tiết đơn hàng vào bảng `order_items` trong cùng Transaction.
     */
    public void insertOrderItems(Connection conn, long orderId, List<OrderItem> items) throws SQLException {
        String sql = "INSERT INTO order_items (order_id, product_id, selected_option, quantity, unit_price) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (OrderItem oi : items) {
                ps.setLong(1, orderId);
                ps.setLong(2, oi.getProductId());
                ps.setString(3, oi.getSelectedOption());
                ps.setInt(4, oi.getQuantity());
                ps.setBigDecimal(5, oi.getUnitPrice());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    /**
     * [TV5 - Ngoc Anh] Chèn 1 dòng chi tiết đơn hàng bán tại tiệm vào bảng `order_items` trong cùng Transaction.
     */
    public void insertOrderItem(Connection conn, long orderId, long productId, String selectedOption,
            int quantity, BigDecimal unitPrice) throws SQLException {
        String sql = "INSERT INTO order_items (order_id, product_id, selected_option, quantity, unit_price) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            ps.setLong(2, productId);
            ps.setString(3, (selectedOption == null || selectedOption.isBlank()) ? null : selectedOption.trim());
            ps.setInt(4, quantity);
            ps.setBigDecimal(5, unitPrice);
            ps.executeUpdate();
        }
    }
}
