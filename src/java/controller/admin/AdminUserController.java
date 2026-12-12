package controller.admin;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import util.*;

/**
 * Thành viên phụ trách: TV5 - Ngoc Anh
 * Controller quản lý danh sách khách hàng Admin (/admin/users): tìm kiếm và thống kê số đơn theo tài khoản.
 */
public class AdminUserController extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    /** Tải danh sách tài khoản người dùng kèm tổng số đơn hàng (hỗ trợ tìm kiếm theo q). */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem danh sách khách hàng.");
            return;
        }
        try {
            String keyword = req.getParameter("q");
            List<Map<String, Object>> users = userDAO.getUsersForAdmin(keyword);
            req.setAttribute("users", users);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/views/admin/manage-users.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải danh sách tài khoản", e);
        }
    }

    /** Xử lý khóa hoặc mở khóa tài khoản khách hàng theo userId. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý tài khoản.");
            return;
        }
        HttpSession session = req.getSession();
        try {
            long userId = Long.parseLong(req.getParameter("userId"));
            if (userDAO.toggleUserActive(userId)) {
                session.setAttribute("flashSuccess", "Đã cập nhật trạng thái tài khoản #" + userId + ".");
            } else {
                session.setAttribute("flashError", "Không thể thay đổi trạng thái tài khoản #" + userId + ".");
            }
        } catch (NumberFormatException ex) {
            session.setAttribute("flashError", "Mã tài khoản không hợp lệ.");
        } catch (Exception e) {
            throw new ServletException("Lỗi cập nhật trạng thái tài khoản", e);
        }
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }
}
