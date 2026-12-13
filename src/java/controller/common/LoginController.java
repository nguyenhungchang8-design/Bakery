package controller.common;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import model.*;

/**
 * Thành viên phụ trách: TV1 - Duy Le
 * LoginController - xử lý đăng nhập tại địa chỉ /login.
 *
 *   GET  /login -> hiện trang đăng nhập (login.jsp) hoặc chuyển về trang chủ nếu đã đăng nhập
 *   POST /login -> kiểm tra tên đăng nhập + mật khẩu, thành công thì lưu session "account"
 */
public class LoginController extends HttpServlet {

    private final String LOGIN_PAGE = "/views/common/login.jsp";
    private final String USER_HOME = "/home";
    private final String ADMIN_HOME = "/admin/dashboard";

    /** Hiển thị trang đăng nhập, hoặc chuyển về trang chủ nếu đã đăng nhập. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("account") != null) {
            User account = (User) session.getAttribute("account");
            redirectByRole(account, request, response);
            return;
        }

        RequestDispatcher rd = request.getRequestDispatcher(LOGIN_PAGE);
        rd.forward(request, response);
    }

    /** Xử lý form đăng nhập: kiểm tra tài khoản trong DB và lưu User vào session "account". */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String loginId = request.getParameter("loginId");
        String password = request.getParameter("password");

        if (loginId == null || loginId.trim().isEmpty() || password == null || password.isEmpty()) {
            showError("Vui lòng nhập tên đăng nhập và mật khẩu.", request, response);
            return;
        }

        UserDAO dao = new UserDAO();
        User user = dao.login(loginId.trim(), password);

        if (user == null || user.getId() <= 0) {
            showError("Tài khoản hoặc mật khẩu không đúng.", request, response);
            return;
        }

        user.setPassword(null);
        HttpSession session = request.getSession();
        request.changeSessionId();
        session.setAttribute("account", user);
        redirectByRole(user, request, response);
    }

    /** Chuyển trang theo vai trò: admin -> dashboard, user -> trang chủ. */
    private void redirectByRole(User user, HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = user.isAdmin() ? ADMIN_HOME : USER_HOME;
        response.sendRedirect(request.getContextPath() + target);
    }

    /** Quay lại trang đăng nhập kèm thông báo lỗi. */
    private void showError(String message, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("error", message);
        RequestDispatcher rd = request.getRequestDispatcher(LOGIN_PAGE);
        rd.forward(request, response);
    }
}
