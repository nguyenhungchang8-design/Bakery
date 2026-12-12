package servlet;

import dao.CategoryDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.AdminAuth;

import java.io.IOException;

/**
 * Thêm / sửa / xóa danh mục.
 * URL: POST /admin/categories  (action = create | update | delete). Xong thì quay lại tab Danh mục.
 */
@WebServlet("/admin/categories")
public class AdminCategoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/admin/products?tab=categories");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!AdminAuth.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý danh mục.");
            return;
        }
        HttpSession session = req.getSession();
        String action = req.getParameter("action");
        String name = trim(req.getParameter("name"));

        try (CategoryDAO dao = new CategoryDAO()) {
            if ("create".equals(action)) {
                String err = validateName(name);
                if (err == null && dao.nameExists(name, 0)) {
                    err = "Danh mục \"" + name + "\" đã tồn tại.";
                }
                if (err != null) {
                    session.setAttribute("flashError", err);
                } else {
                    dao.insert(name);
                    session.setAttribute("flashSuccess", "Đã thêm danh mục \"" + name + "\".");
                }
            } else if ("update".equals(action)) {
                long id = Long.parseLong(req.getParameter("id"));
                String err = validateName(name);
                if (err == null && dao.nameExists(name, id)) {
                    err = "Danh mục \"" + name + "\" đã tồn tại.";
                }
                if (err != null) {
                    session.setAttribute("flashError", err);
                } else if (dao.update(id, name)) {
                    session.setAttribute("flashSuccess", "Đã cập nhật danh mục \"" + name + "\".");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy danh mục #" + id + ".");
                }
            } else if ("delete".equals(action)) {
                long id = Long.parseLong(req.getParameter("id"));
                int used = dao.countProducts(id);
                if (used > 0) {
                    session.setAttribute("flashError", "Không thể xóa danh mục đang có " + used + " sản phẩm.");
                } else if (dao.delete(id)) {
                    session.setAttribute("flashSuccess", "Đã xóa danh mục #" + id + ".");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy danh mục #" + id + ".");
                }
            } else {
                session.setAttribute("flashError", "Hành động không hợp lệ.");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Mã danh mục không hợp lệ.");
        } catch (Exception e) {
            throw new ServletException("Lỗi xử lý danh mục", e);
        }
        resp.sendRedirect(req.getContextPath() + "/admin/products?tab=categories");
    }

    private static String validateName(String name) {
        if (name.isEmpty()) {
            return "Tên danh mục không được để trống.";
        }
        if (name.length() > 100) {
            return "Tên danh mục tối đa 100 ký tự.";
        }
        return null;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
