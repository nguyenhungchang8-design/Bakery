package controller.admin;

import dal.AdminOrderDAO;
import java.io.IOException;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * AdminUserServlet - danh sách khách hàng / tài khoản cho Admin tại /admin/users.
 */
@WebServlet(name = "AdminUserServlet", urlPatterns = {"/admin/users"})
public class AdminUserServlet extends HttpServlet {

    /**
     * Phương thức GET.
     *
     * Luồng: AdminOrderDAO.listUsers() lấy mọi tài khoản (trừ tài khoản khách id 0)
     *        -> đặt vào request "users" -> forward sang manage-users.jsp
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("users", new AdminOrderDAO().listUsers());
        request.setAttribute("adminLoaded", true);
        RequestDispatcher rd = request.getRequestDispatcher("/views/admin/manage-users.jsp");
        rd.forward(request, response);
    }
}
