package controller.common;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

/**
 * Thành viên phụ trách: TV1 - Duy Le
 * LogoutController - xử lý đăng xuất tại địa chỉ /logout.
 */
public class LogoutController extends HttpServlet {

    /** Hủy session hiện tại và chuyển hướng về trang chủ index.jsp. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }
}
