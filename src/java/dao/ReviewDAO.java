package dao;

import model.AdminReviewRow;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    public List<AdminReviewRow> getAllReviewsForAdmin() throws SQLException {
        String sql = """
            SELECT r.id, r.user_id, r.product_id, r.rating, r.comment, r.is_visible, r.created_at,
                   u.full_name AS user_name, u.email AS user_email,
                   p.name AS product_name
            FROM reviews r
            JOIN users u ON r.user_id = u.id
            JOIN products p ON r.product_id = p.id
            ORDER BY r.created_at DESC, r.id DESC
        """;
        List<AdminReviewRow> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                AdminReviewRow row = new AdminReviewRow();
                row.setId(rs.getLong("id"));
                row.setUserId(rs.getLong("user_id"));
                row.setUserName(rs.getString("user_name"));
                row.setUserEmail(rs.getString("user_email"));
                row.setProductId(rs.getLong("product_id"));
                row.setProductName(rs.getString("product_name"));
                row.setRating(rs.getInt("rating"));
                row.setComment(rs.getString("comment"));
                row.setVisible(rs.getBoolean("is_visible"));
                row.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(row);
            }
        }
        return list;
    }

    public boolean setVisibility(long reviewId, boolean visible) throws SQLException {
        String sql = "UPDATE reviews SET is_visible = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, visible);
            ps.setLong(2, reviewId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteReview(long reviewId) throws SQLException {
        String sql = "DELETE FROM reviews WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, reviewId);
            return ps.executeUpdate() > 0;
        }
    }
}