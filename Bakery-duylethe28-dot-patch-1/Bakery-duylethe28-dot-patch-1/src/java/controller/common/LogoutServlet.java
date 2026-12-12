package controller.common;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * LogoutServlet - đăng xuất tại địa chỉ /logout
 * (header.jsp và admin-sidebar.jsp đang trỏ link "Thoát" về đây).
 */
@WebServlet(name = "LogoutServlet", urlPatterns = {"/logout"})
public class LogoutServlet extends HttpServlet {

    /**
     * Phương thức GET (bấm link Thoát).
     *
     * Luồng: 1) Lấy session hiện tại (false: nếu chưa có thì không tạo mới)
     *        2) invalidate() xóa toàn bộ dữ liệu session (account, guest, thông báo...)
     *        3) Redirect về trang chủ index.jsp (giao diện khách)
     */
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
