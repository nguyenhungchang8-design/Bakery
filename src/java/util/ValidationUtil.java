package util;

import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV1 - Duy Le
 * ValidationUtil - các hàm kiểm tra định dạng dữ liệu nhập (dùng chung, chỉ gọi hàm static).
 *
 * Dùng ở: RegisterServlet, ProfileServlet (Thành viên 1) - tên đăng nhập, email, SĐT, mật khẩu.
 * Hàm isValidName / isValidAddress dành cho TÊN NGƯỜI NHẬN và ĐỊA CHỈ GIAO HÀNG ở bước thanh toán.
 * Thành viên khác gọi được, ví dụ trong PaymentServlet:
 *     if (!ValidationUtil.isValidName(receiverName)) { ...báo lỗi... }
 *     if (!ValidationUtil.isValidAddress(address))   { ...báo lỗi... }
 *
 * Ghi chú regex: \p{L} = mọi chữ cái (kể cả tiếng Việt có dấu), \p{M} = dấu kết hợp.
 */
public class ValidationUtil {

    // Tên đăng nhập không được trùng các từ này (tránh giả mạo admin / khách)
    private static final List<String> RESERVED_USERNAMES =
            Arrays.asList("admin", "administrator", "guest", "khach", "root", "system");

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * Gom nhiều khoảng trắng liên tiếp thành 1 và cắt khoảng trắng đầu/cuối.
     * Ví dụ: "  Nguyễn   Văn  A " -> "Nguyễn Văn A". null -> "".
     */
    public static String normalizeSpaces(String s) {
        return (s == null) ? "" : s.trim().replaceAll("\\s+", " ");
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * HỌ TÊN / TÊN NGƯỜI NHẬN: chỉ gồm chữ cái và khoảng trắng, 2-50 ký tự.
     * Không cho số hay ký tự đặc biệt. Đúng: "Nguyễn Văn A". Sai: "An123", "A@B".
     */
    public static boolean isValidName(String name) {
        String n = normalizeSpaces(name);
        return n.length() >= 2 && n.length() <= 50
                && n.matches("[\\p{L}\\p{M}]+( [\\p{L}\\p{M}]+)*");
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * TÊN ĐĂNG NHẬP: 4-20 ký tự, bắt đầu bằng chữ cái thường (a-z),
     * phần còn lại là a-z, 0-9 hoặc dấu gạch dưới. Không cho trùng tên dành riêng (admin, guest...).
     * Truyền vào chuỗi đã chuyển thường (toLowerCase).
     */
    public static boolean isValidUsername(String username) {
        return username != null
                && username.matches("[a-z][a-z0-9_]{3,19}")
                && !RESERVED_USERNAMES.contains(username);
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * EMAIL: dạng tên@miền.đuôi, ví dụ user@demo.vn.
     */
    public static boolean isValidEmail(String email) {
        return email != null
                && email.length() <= 100
                && email.matches("[A-Za-z0-9._%+\\-]+@[A-Za-z0-9\\-]+(\\.[A-Za-z0-9\\-]+)*\\.[A-Za-z]{2,}");
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * SỐ ĐIỆN THOẠI Việt Nam: đúng 10 chữ số, bắt đầu bằng 0. Ví dụ: 0901234567.
     */
    public static boolean isValidPhone(String phone) {
        return phone != null && phone.matches("0\\d{9}");
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * MẬT KHẨU MỚI: tối thiểu 6 ký tự, tối đa 50.
     */
    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= 6 && password.length() <= 50;
    }

    /**
 * Thành viên phụ trách: TV1 - Duy Le
     * ĐỊA CHỈ GIAO HÀNG: 5-200 ký tự, chỉ gồm chữ, số, khoảng trắng và , . / -
     * và bắt buộc có ít nhất 1 chữ cái (không cho địa chỉ toàn số như "12345").
     */
    public static boolean isValidAddress(String address) {
        String a = normalizeSpaces(address);
        return a.length() >= 5 && a.length() <= 200
                && a.matches("[\\p{L}\\p{M}\\d ,./\\-]+")
                && a.matches(".*\\p{L}.*");
    }
}
