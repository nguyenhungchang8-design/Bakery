package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import model.User;

/**
 * UserDAO - lớp duy nhất làm việc với bảng `users` (Thành viên 1: Auth & Tài khoản).
 *
 * Cách dùng: UserDAO dao = new UserDAO();  rồi gọi các hàm bên dưới.
 * Kế thừa DBContext để có sẵn biến `connection` (kết nối tới BakeryDB).
 *
 * Quy ước: hàm lỗi SQL thì in lỗi ra console và trả về null / false
 * để Servlet chỉ cần kiểm tra kết quả, không phải try-catch SQL.
 */
public class UserDAO extends DBContext {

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
        String sql = "SELECT * FROM users WHERE (email = ? OR username = ?) AND password = ?";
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
        String sql = "SELECT 1 FROM users WHERE username = ?";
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
     * ĐĂNG KÝ - thêm user mới với role mặc định là 'user'.
     *
     * Luồng: 1) INSERT với các giá trị lấy từ đối tượng User + tên đăng nhập
     *        2) executeUpdate() trả về số dòng được thêm (1 = thành công)
     * Lưu ý: hệ thống chỉ dùng TÊN ĐĂNG NHẬP, nên full_name của User được gán = username
     * (cột full_name NOT NULL và các trang khác đang đọc nó để hiện tên).
     * username truyền riêng vì lớp User dùng chung của cả nhóm không có trường này.
     *
     * @return true nếu thêm thành công
     */
    public boolean register(User u, String username) {
        String sql = "INSERT INTO users (full_name, email, password, phone, role, username) "
                   + "VALUES (?, ?, ?, ?, 'user', ?)";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, u.getFullName());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getPassword());
            ps.setString(4, u.getPhone());
            ps.setString(5, username);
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
    public boolean updatePhone(long id, String phone) {
        String sql = "UPDATE users SET phone = ? WHERE id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, phone);
            ps.setLong(2, id);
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
