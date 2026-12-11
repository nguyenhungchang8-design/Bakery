package servlet;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.AdminUserRow;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return false;
        Object role = s.getAttribute("role");
        if (role != null && "admin".equalsIgnoreCase(role.toString())) return true;
        Object u = s.getAttribute("currentUser");
        if (u != null) {
            try {
                Object r = u.getClass().getMethod("getRole").invoke(u);
                return r != null && "admin".equalsIgnoreCase(r.toString());
            } catch (Exception ignored) {}
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem danh sách khách hàng.");
            return;
        }
        try {
            String keyword = req.getParameter("q");
            List<AdminUserRow> users = userDAO.getUsersForAdmin(keyword);
            req.setAttribute("users", users);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/manage-users.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải danh sách tài khoản", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý tài khoản.");
            return;
        }
        req.getSession().setAttribute("flashError",
                "Schema bảng users hiện tại chưa có cột trạng thái khóa tài khoản; hãy thêm cột is_active nếu cần khóa/mở khóa trên DB.");
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }
}