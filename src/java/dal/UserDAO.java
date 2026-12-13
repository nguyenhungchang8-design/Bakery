package dal;

import dal.*;
import java.sql.*;
import java.util.*;
import model.*;

/**
 * UserDAO - thao tác bảng `users`.
 *   - Phần Auth & Hồ sơ (đăng nhập, đăng ký, cập nhật thông tin, đổi mật khẩu): TV1 - Duy Le
 *   - Phần Admin (danh sách khách hàng & số đơn): TV5 - Ngoc Anh
 */
public class UserDAO extends DBContext {

    // ==================== TV1 - DUY LE: AUTH & TÀI KHOẢN ====================

    /**
     * ĐĂNG NHẬP - tìm user theo (email HOẶC tên đăng nhập) + mật khẩu.
     *
     * Luồng: 1) Tạo câu SELECT có 3 dấu ? (loginId dùng cho cả email lẫn username, password)
     *        2) PreparedStatement.setString gán giá trị (chống SQL Injection)
     *        3) executeQuery() chạy câu lệnh -> ResultSet
     *        4) rs.next() == true nghĩa là có dòng khớp -> map sang User
     *
     * @param loginId email hoặc tên đăng nhập người dùng gõ vào (đã trim + toLowerCase)
     * @return User nếu đúng tài khoản + mật khẩu, null nếu sai (hoặc lỗi DB)
     */
    public User login(String loginId, String password) {
        String sql = "SELECT * FROM users WHERE (full_name = ? OR email = ?) AND password = ? AND is_active = 1";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, loginId);
            ps.setString(2, loginId);
            ps.setString(3, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUser(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * KIỂM TRA EMAIL ĐÃ TỒN TẠI chưa (dùng khi đăng ký để không trùng email).
     *
     * Luồng: SELECT dòng có email này -> rs.next() có dòng nghĩa là đã tồn tại.
     *
     * @return true nếu email đã có trong bảng users
     */
    public boolean isEmailExist(String email) {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * KIỂM TRA TÊN ĐĂNG NHẬP ĐÃ TỒN TẠI chưa (dùng khi đăng ký).
     * Luồng giống isEmailExist(): SELECT theo username -> có dòng nghĩa là đã tồn tại.
     *
     * @return true nếu username đã có trong bảng users
     */
    public boolean isUsernameExist(String username) {
        String sql = "SELECT 1 FROM users WHERE full_name = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * ĐĂNG KÝ - thêm user mới với role mặc định là 'user' (khớp bảng users chuẩn 9 bảng).
     *
     * @return true nếu thêm thành công
     */
    public boolean register(User u, String username) {
        String sql = "INSERT INTO users (full_name, email, password, phone, role) "
                   + "VALUES (?, ?, ?, ?, 'user')";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, (u.getFullName() != null && !u.getFullName().isBlank()) ? u.getFullName() : username);
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getPassword());
            ps.setString(4, u.getPhone());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * CẬP NHẬT HỒ SƠ - đổi số điện thoại (tên đăng nhập, email, role không đổi).
     *
     * Luồng: UPDATE ... WHERE id = ? -> executeUpdate() trả về số dòng bị sửa.
     *
     * @return true nếu cập nhật thành công
     */
    /**
     * CẬP NHẬT HỌ TÊN & SỐ ĐIỆN THOẠI (dùng ở trang Hồ sơ cá nhân).
     *
     * @return true nếu cập nhật thành công
     */
    public boolean updateProfile(long id, String fullName, String phone) {
        String sql = "UPDATE users SET full_name = ?, phone = ? WHERE id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, phone);
            ps.setLong(3, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * KIỂM TRA MẬT KHẨU HIỆN TẠI của user (dùng trước khi cho đổi mật khẩu).
     *
     * Luồng: SELECT dòng có đúng id + password -> có dòng nghĩa là mật khẩu đúng.
     *
     * @return true nếu mật khẩu đúng
     */
    public boolean checkPassword(long id, String password) {
        String sql = "SELECT 1 FROM users WHERE id = ? AND password = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * ĐỔI MẬT KHẨU - ghi mật khẩu mới cho user.
     * (Servlet phải gọi checkPassword() trước để xác nhận mật khẩu cũ.)
     *
     * @return true nếu đổi thành công
     */
    public boolean changePassword(long id, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setLong(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ==================== TV5 - NGOC ANH: QUẢN TRỊ KHÁCH HÀNG (ADMIN) ====================

    /**
     * TV4 - Huy: Đếm tổng số khách hàng (tài khoản không phải admin) cho Dashboard.
     */
    public int getTotalCustomers() throws SQLException {
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM users WHERE LOWER(role) <> 'admin'");
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    /**
     * Lấy danh sách tài khoản kèm tổng số đơn hàng cho trang Quản trị (Admin).
     */
    public List<Map<String, Object>> getUsersForAdmin(String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("""
            SELECT u.id, u.full_name, u.email, u.phone, u.role, u.is_active, u.created_at,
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
        sql.append(" GROUP BY u.id, u.full_name, u.email, u.phone, u.role, u.is_active, u.created_at ORDER BY u.id ASC");

        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getLong("id"));
                    row.put("fullName", rs.getString("full_name"));
                    row.put("email", rs.getString("email"));
                    row.put("phone", rs.getString("phone"));
                    row.put("role", rs.getString("role"));
                    row.put("active", rs.getBoolean("is_active"));
                    row.put("createdAt", rs.getTimestamp("created_at"));
                    row.put("orderCount", rs.getInt("order_count"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    /** Đổi trạng thái khóa/mở khóa (is_active) của tài khoản khách hàng (không áp dụng cho Admin). */
    public boolean toggleUserActive(long userId) throws SQLException {
        String sql = "UPDATE users SET is_active = CASE WHEN is_active = 1 THEN 0 ELSE 1 END WHERE id = ? AND role <> 'admin'";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Chuyển 1 dòng ResultSet thành đối tượng User (hàm dùng nội bộ).
     * Cột trong bảng: id, full_name, email, password, phone, role, created_at.
     */
    private User mapUser(ResultSet rs) throws Exception {
        User u = new User();
        u.setId(rs.getLong("id"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setPhone(rs.getString("phone"));
        u.setRole(rs.getString("role"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}
