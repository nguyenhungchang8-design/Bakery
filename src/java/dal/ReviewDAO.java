package dal;

import dal.*;
import java.sql.*;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV5 - Ngoc Anh
 * DAO thao tác bảng `reviews` cho phần Quản trị (Admin).
 */
public class ReviewDAO extends DBContext {

    /** Lấy toàn bộ đánh giá kèm tên người dùng và tên sản phẩm để hiển thị trang Admin. */
    public List<Map<String, Object>> getAllReviewsForAdmin() throws SQLException {
        String sql = """
            SELECT r.id, r.user_id, r.product_id, r.rating, r.comment, r.is_visible, r.created_at,
                   u.full_name AS user_name, u.email AS user_email,
                   p.name AS product_name
            FROM reviews r
            JOIN users u ON r.user_id = u.id
            JOIN products p ON r.product_id = p.id
            ORDER BY r.created_at DESC, r.id DESC
        """;
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("id", rs.getLong("id"));
                row.put("userId", rs.getLong("user_id"));
                row.put("userName", rs.getString("user_name"));
                row.put("userEmail", rs.getString("user_email"));
                row.put("productId", rs.getLong("product_id"));
                row.put("productName", rs.getString("product_name"));
                row.put("rating", rs.getInt("rating"));
                row.put("comment", rs.getString("comment"));
                row.put("visible", rs.getBoolean("is_visible"));
                row.put("createdAt", rs.getTimestamp("created_at"));
                list.add(row);
            }
        }
        return list;
    }

    /** Ẩn hoặc hiện đánh giá trên trang sản phẩm. */
    public boolean setVisibility(long reviewId, boolean visible) throws SQLException {
        String sql = "UPDATE reviews SET is_visible = ? WHERE id = ?";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, visible);
            ps.setLong(2, reviewId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Xóa vĩnh viễn một đánh giá theo id. */
    public boolean deleteReview(long reviewId) throws SQLException {
        String sql = "DELETE FROM reviews WHERE id = ?";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, reviewId);
            return ps.executeUpdate() > 0;
        }
    }

    // ==================== TV2 - BACH: ĐÁNH GIÁ SẢN PHẨM PHÍA USER ====================

    /** Lấy danh sách đánh giá đang hiển thị của 1 sản phẩm cho trang chi tiết. */
    public List<Map<String, Object>> getVisibleReviewsByProductId(long productId) throws SQLException {
        String sql = """
            SELECT r.id, r.user_id, r.product_id, r.rating, r.comment, r.created_at,
                   u.full_name AS user_name
            FROM reviews r
            JOIN users u ON u.id = r.user_id
            WHERE r.product_id = ? AND r.is_visible = 1
            ORDER BY r.created_at DESC, r.id DESC
        """;
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getLong("id"));
                    row.put("userId", rs.getLong("user_id"));
                    row.put("userName", rs.getString("user_name"));
                    row.put("rating", rs.getInt("rating"));
                    row.put("comment", rs.getString("comment"));
                    row.put("createdAt", rs.getTimestamp("created_at"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    /** Lưu đánh giá mới của khách hàng vào bảng `reviews`. */
    public void addReview(long userId, long productId, int rating, String comment) throws SQLException {
        String sql = "INSERT INTO reviews (user_id, product_id, rating, comment, is_visible) VALUES (?, ?, ?, ?, 1)";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            ps.setInt(3, Math.max(1, Math.min(5, rating)));
            ps.setString(4, comment);
            ps.executeUpdate();
        }
    }
}
