package util;

import jakarta.servlet.http.*;
import model.*;

/**
 * Thành viên phụ trách: TV5 - Ngoc Anh
 * Helper lấy thông tin User từ HttpSession.
 */
public final class SessionUtil {

    private SessionUtil() {
    }

    /** Lấy userId của tài khoản đang đăng nhập trong session (trả về null nếu chưa đăng nhập). */
    public static Long resolveUserId(HttpServletRequest req) {
        if (req == null) return null;
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        Object acc = session.getAttribute("account");
        if (acc instanceof User) {
            return ((User) acc).getId();
        }
        return null;
    }

    /** Kiểm tra người dùng hiện tại trong session có quyền Admin hay không. */
    public static boolean isAdmin(HttpServletRequest req) {
        if (req == null) return false;
        HttpSession session = req.getSession(false);
        if (session == null) return false;
        Object acc = session.getAttribute("account");
        if (acc instanceof User && ((User) acc).isAdmin()) return true;
        Object role = session.getAttribute("role");
        if (role != null && "admin".equalsIgnoreCase(role.toString())) return true;
        Object u = session.getAttribute("currentUser");
        if (u != null) {
            try {
                Object r = u.getClass().getMethod("getRole").invoke(u);
                return r != null && "admin".equalsIgnoreCase(r.toString());
            } catch (Exception ignored) {}
        }
        return false;
    }
}
