package dao;

import model.AdminUserRow;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public List<AdminUserRow> getUsersForAdmin(String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("""
            SELECT u.id, u.full_name, u.email, u.phone, u.role, u.created_at,
                   COUNT(o.id) AS order_count
            FROM users u
            LEFT JOIN orders o ON o.user_id = u.id
            WHERE 1 = 1
        """);

        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (u.full_name LIKE ? OR u.email LIKE ? OR COALESCE(u.phone, '') LIKE ?)");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }

        sql.append(" GROUP BY u.id, u.full_name, u.email, u.phone, u.role, u.created_at ORDER BY u.id ASC");

        List<AdminUserRow> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AdminUserRow u = new AdminUserRow();
                    u.setId(rs.getLong("id"));
                    u.setFullName(rs.getString("full_name"));
                    u.setEmail(rs.getString("email"));
                    u.setPhone(rs.getString("phone"));
                    u.setRole(rs.getString("role"));
                    u.setCreatedAt(rs.getTimestamp("created_at"));
                    u.setOrderCount(rs.getInt("order_count"));
                    list.add(u);
                }
            }
        }
        return list;
    }
}